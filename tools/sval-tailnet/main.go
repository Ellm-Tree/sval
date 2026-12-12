// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

// sval-tailnet holds Sval's own node on the owner's tailnet (spec
// 2026-12-03-tailnet-agents-design.md). Sval talks to it only through files
// in <profile>/sval-agents/tailnet: it writes config.json and an optional
// authkey, and reads status.json.
//
// Logs carry stage and error names alone. A login, device name, tag, URL,
// auth URL or key never reaches one (CONTRIBUTING.md rule 10), so tsnet's
// own user log, which prints the auth URL, is discarded.
package main

import (
	"bytes"
	"context"
	"crypto/sha256"
	"errors"
	"flag"
	"io/fs"
	"log"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
	"syscall"
	"time"

	"tailscale.com/client/local"
	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
	"tailscale.com/tsnet"
	"tailscale.com/types/key"
	"tailscale.com/types/logger"
)

// build is the build of Sval this helper was packaged with, which
// scripts/stage-program.py sets through the linker. The helper logs it, so a
// log names the build it came from.
var build = "dev"

// Sval rewrites config.json when the owner changes the allowed list, and
// the helper notices within this interval.
const configPoll = time.Second

// Turning Tailscale access off deletes config.json, and the helper then
// logs the node out before it leaves. It gives the control server this
// long to answer, so the helper leaves within the time Sval waits for it
// (SvalTailnet's STOP_WAIT_MS) with its config poll included.
const logoutWait = 3 * time.Second

type node struct {
	configPath string
	status     *StatusFile
	config     atomic.Pointer[Config]
	owner      atomic.Int64

	// mu guards live, the node's own state, and configBad. status.json
	// shows failed while configBad holds, and live otherwise.
	mu        sync.Mutex
	live      Status
	configBad bool

	// peersMu keeps peer refreshes one at a time.
	peersMu sync.Mutex
}

// allowed is the list every caller is matched against.
func (n *node) allowed() []Entry {
	return n.config.Load().Allowed
}

func (n *node) ownerID() tailcfg.UserID {
	return tailcfg.UserID(n.owner.Load())
}

func main() {
	profile := flag.String("profile", "", "the Sval profile directory")
	logoutOnly := flag.Bool("logout", false, "log out the node the profile's state holds, then leave")
	hostname := flag.String("hostname", "", "with --logout, the node's name on the tailnet")
	flag.Parse()
	if *profile == "" {
		log.Fatal("sval-tailnet: --profile is required")
	}
	log.Printf("sval-tailnet: build %s", build)
	if *logoutOnly {
		if err := logOutLeftover(*profile, *hostname); err != nil {
			os.Exit(1)
		}
		return
	}
	if err := run(*profile); err != nil {
		os.Exit(1)
	}
}

func run(profile string) error {
	dir := filepath.Join(profile, "sval-agents", "tailnet")
	if err := os.MkdirAll(dir, 0o700); err != nil {
		log.Print("sval-tailnet: cannot create its directory")
		return err
	}
	release, err := claim(dir)
	if errors.Is(err, errLocked) {
		log.Print("sval-tailnet: another helper serves this profile")
		return nil
	}
	if err != nil {
		log.Print("sval-tailnet: cannot take the helper lock")
		return err
	}
	defer release()
	stateDir := filepath.Join(dir, "state")
	if err := os.MkdirAll(stateDir, 0o700); err != nil {
		log.Print("sval-tailnet: cannot create the state directory")
		return err
	}
	n := &node{
		configPath: filepath.Join(dir, "config.json"),
		status:     &StatusFile{path: filepath.Join(dir, "status.json")},
	}
	fail := func(stage string, err error) error {
		log.Printf("sval-tailnet: %s failed", stage)
		n.setLive(Status{State: StateFailed})
		return err
	}

	// The stamp is taken before the load, so a rewrite between the two is
	// seen as a change.
	configStamp, _ := stamp(n.configPath)
	c, err := LoadConfig(n.configPath)
	if errors.Is(err, fs.ErrNotExist) {
		// Turning Tailscale access off deletes config.json before the login
		// item, so a helper started without one has nothing to serve. It
		// ends with success, which its login item does not restart.
		log.Print("sval-tailnet: config.json is missing, so there is nothing to serve")
		return nil
	}
	if err != nil {
		logConfigError(err)
		return fail("reading the config", err)
	}
	n.config.Store(&c)
	n.setLive(Status{State: StateStarting})

	authKeyPath := filepath.Join(dir, "authkey")
	authKey, err := os.ReadFile(authKeyPath)
	if err != nil && !errors.Is(err, fs.ErrNotExist) {
		return fail("reading the auth key", err)
	}

	srv := &tsnet.Server{
		Dir:      stateDir,
		Hostname: c.Hostname,
		AuthKey:  string(bytes.TrimSpace(authKey)),
		UserLogf: logger.Discard,
	}
	signalled, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	// leave ends the run once config.json is gone.
	ctx, leave := context.WithCancel(signalled)
	defer leave()

	// tsnet.Server.Close must not run before Start, which LocalClient calls.
	lc, err := srv.LocalClient()
	if err != nil {
		return fail("starting the node", err)
	}
	defer srv.Close()
	go n.watchBus(ctx, localNode{lc})
	go n.watchConfig(ctx, configStamp, leave)
	// A run that ends because access was turned off logs the node out, so
	// its key is expired and a copy of its state can't rejoin the tailnet.
	logOutIfTurnedOff := func() {
		if _, err := os.Stat(n.configPath); !errors.Is(err, fs.ErrNotExist) {
			return
		}
		if err := logOut(lc.Logout, logoutWait); err != nil {
			log.Print("sval-tailnet: logging the node out failed")
		}
	}

	if _, err := srv.Up(ctx); err != nil {
		if ctx.Err() != nil {
			logOutIfTurnedOff()
			n.setLive(Status{State: StateOff})
			return nil
		}
		return fail("bringing the node up", err)
	}
	// A key enrolls the node once. Its state directory holds the node's
	// identity from here on, so the key is no use and is removed.
	if err := os.Remove(authKeyPath); err != nil && !errors.Is(err, fs.ErrNotExist) {
		log.Print("sval-tailnet: cannot remove the auth key")
	}

	shim, err := ShimPath()
	if err != nil {
		return fail("finding sval-mcp", err)
	}
	// ListenTLS serves with the node's own *.ts.net certificate.
	ln, err := srv.ListenTLS("tcp", ":443")
	if err != nil {
		return fail("listening on the tailnet", err)
	}
	relay := NewRelay(shim, profile, lc.WhoIs, n.allowed, n.ownerID)
	defer relay.Close()
	// WhoIs runs only once a request's headers are in, so a peer off the
	// list could otherwise hold connections open without limit.
	web := &http.Server{Handler: relay, ReadHeaderTimeout: 10 * time.Second}
	served := make(chan error, 1)
	go func() { served <- web.Serve(ln) }()

	select {
	case <-ctx.Done():
	case err := <-served:
		log.Printf("sval-tailnet: serving MCP stopped: %T", err)
		return fail("serving MCP", err)
	}
	web.Close()
	logOutIfTurnedOff()
	n.setLive(Status{State: StateOff})
	return nil
}

// setLive records the node's own state and writes status.json.
func (n *node) setLive(s Status) {
	n.mu.Lock()
	defer n.mu.Unlock()
	n.live = s
	n.publishLocked()
}

// updateLive changes the node's own state in place, so a peers refresh
// keeps the state and address the bus last reported.
func (n *node) updateLive(f func(*Status)) {
	n.mu.Lock()
	defer n.mu.Unlock()
	f(&n.live)
	n.publishLocked()
}

func (n *node) publishLocked() {
	s := n.live
	if n.configBad {
		s = Status{State: StateFailed}
	}
	if err := n.status.Write(s); err != nil {
		log.Print("sval-tailnet: cannot write status.json")
	}
}

// watchBus keeps status.json in step with the node. The first message
// carries the current state and, while the node needs a login, the URL
// to sign in at. ipn.Notify.BrowseToURL carries each later URL.
// NotifyPeerPatches sends changes to a peer's online state and endpoints as
// patches, which leave PeersChanged for the changes the peers list shows,
// such as a new device, a rename or new tags.
//
// The node is reported signed in once Tailscale has authorized it and named
// it: in Starting, when its status has a DNS name, or on a SelfChange whose
// status has one. Tailscale sends the authorized node's SelfChange before
// the Starting state, while the last state the bus gave is still NeedsLogin
// at a sign-in or NoState at a restart, so a SelfChange counts in any state
// but NeedsLogin with no LoginFinished since, which is a logged-out node.
// Running waits further for a live DERP connection or peer
// (LocalBackend.nextStateLocked), which can take many seconds, and nothing
// the owner does next needs it.
func (n *node) watchBus(ctx context.Context, lc nodeClient) {
	w, err := lc.watch(ctx, ipn.NotifyInitialState|ipn.NotifyPeerPatches)
	if err != nil {
		if ctx.Err() == nil {
			log.Print("sval-tailnet: cannot watch the node")
			n.setLive(Status{State: StateFailed})
		}
		return
	}
	defer w.Close()
	var state ipn.State
	var authURL string
	var loginFinished bool
	for {
		msg, err := w.Next()
		if err != nil {
			if ctx.Err() == nil {
				log.Print("sval-tailnet: watching the node stopped")
				n.setLive(Status{State: StateFailed})
			}
			return
		}
		if msg.BrowseToURL != nil {
			authURL = *msg.BrowseToURL
		}
		if msg.LoginFinished != nil {
			loginFinished = true
		}
		if msg.State != nil {
			state = *msg.State
			if state == ipn.NeedsLogin {
				loginFinished = false
			}
		} else if msg.BrowseToURL == nil {
			loggedOut := state == ipn.NeedsLogin && !loginFinished
			switch {
			case msg.SelfChange != nil && !loggedOut:
				n.markRunning(ctx, lc, false)
			case n.liveState() == StateRunning && (len(msg.PeersChanged) > 0 || len(msg.PeersRemoved) > 0):
				go n.refreshPeers(ctx, lc)
			}
			continue
		}
		// A sign-in link belongs to the NeedsLogin state that issued it.
		if state != ipn.NeedsLogin {
			authURL = ""
		}
		switch state {
		case ipn.NeedsLogin, ipn.NeedsMachineAuth:
			n.setLive(Status{State: StateNeedsLogin, AuthURL: authURL})
		case ipn.Running:
			n.markRunning(ctx, lc, true)
		case ipn.Starting:
			n.markRunning(ctx, lc, false)
		case ipn.InUseOtherUser:
			n.setLive(Status{State: StateFailed})
		default:
			n.setLive(Status{State: StateStarting})
		}
	}
}

// markRunning records the user who logged the node in as the owner, whom
// an owner entry matches, and reports the node signed in, with its address
// and the owner's login, at once. The peers follow, since each takes a
// WhoIs. A node in Starting that has no name yet is still starting, and a
// Running one with no status has failed.
func (n *node) markRunning(ctx context.Context, lc nodeClient, running bool) {
	st, err := lc.Status(ctx)
	if err != nil || st.Self == nil {
		if running {
			log.Print("sval-tailnet: cannot read the node's status")
			n.setLive(Status{State: StateFailed})
		} else {
			n.setLive(Status{State: StateStarting})
		}
		return
	}
	if !running && st.Self.DNSName == "" {
		n.setLive(Status{State: StateStarting})
		return
	}
	n.owner.Store(int64(st.Self.UserID))
	n.updateLive(func(s *Status) {
		var peers []Peer
		if s.State == StateRunning {
			peers = s.Peers
		}
		*s = Status{
			State:   StateRunning,
			DNSName: strings.TrimSuffix(st.Self.DNSName, "."),
			Login:   selfLogin(st),
			Peers:   peers,
		}
	})
	go n.refreshPeers(ctx, lc)
}

// liveState is the state status.json reports.
func (n *node) liveState() string {
	n.mu.Lock()
	defer n.mu.Unlock()
	return n.live.State
}

// refreshPeers reads the peers again and reports them. Refreshes run one at
// a time, so an older list never lands after a newer one.
func (n *node) refreshPeers(ctx context.Context, lc nodeClient) {
	n.peersMu.Lock()
	defer n.peersMu.Unlock()
	st, err := lc.Status(ctx)
	if err != nil {
		log.Print("sval-tailnet: cannot read the node's peers")
		return
	}
	peers := peersFrom(ctx, lc, st)
	n.updateLive(func(s *Status) {
		if s.State == StateRunning {
			s.Peers = peers
		}
	})
}

// peersFrom asks WhoIs about each peer, which gives the tailcfg.Node and
// UserProfile Match reads. ipnstate.PeerStatus carries the DNS name, which
// differs from Node.ComputedName for a device of this tailnet.
func peersFrom(ctx context.Context, lc nodeClient, st *ipnstate.Status) []Peer {
	whos := make([]*apitype.WhoIsResponse, 0, len(st.Peer))
	for k := range st.Peer {
		who, err := lc.WhoIsNodeKey(ctx, k)
		if err != nil || who.Node == nil {
			continue
		}
		whos = append(whos, who)
	}
	var owner tailcfg.UserID
	if st.Self != nil {
		owner = st.Self.UserID
	}
	peers := peersOf(whos, owner)
	slices.SortFunc(peers, func(a, b Peer) int { return strings.Compare(a.Name, b.Name) })
	return peers
}

// watchConfig rereads config.json each time its stamp moves from last, and
// calls leave once the file is gone, which turning access off does.
func (n *node) watchConfig(ctx context.Context, last fileStamp, leave func()) {
	t := time.NewTicker(configPoll)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
		}
		// stamp reads through readFile, which waits out the moment a rewrite
		// leaves the file without its name on Windows. Leaving logs the node
		// out, so a file only being replaced must never read as gone.
		now, err := stamp(n.configPath)
		if errors.Is(err, fs.ErrNotExist) {
			log.Print("sval-tailnet: config.json is gone, so access was turned off")
			leave()
			return
		}
		if now == last {
			continue
		}
		last = now
		n.reload()
	}
}

// reload reads config.json again. A file that fails to parse leaves nobody
// allowed and status.json at failed until a good one loads, so a list Sval
// meant to narrow is never left wider than intended.
func (n *node) reload() {
	c, err := LoadConfig(n.configPath)
	n.mu.Lock()
	defer n.mu.Unlock()
	if err != nil {
		logConfigError(err)
		denied := Config{}
		if prev := n.config.Load(); prev != nil {
			denied.Hostname, denied.Profile = prev.Hostname, prev.Profile
		}
		n.config.Store(&denied)
		n.configBad = true
	} else {
		n.config.Store(&c)
		n.configBad = false
		log.Printf("sval-tailnet: allowed list reread, %d entries", len(c.Allowed))
	}
	n.publishLocked()
}

// fileStamp is a hash of the file's content. A file's mtime keeps the
// clock's tick, so a rewrite of the same size within one tick would leave
// its mtime and size alike. config.json is small enough to hash each poll.
type fileStamp [sha256.Size]byte

// stamp is the zero stamp and the error for a file it cannot read.
func stamp(path string) (fileStamp, error) {
	data, err := readFile(path)
	if err != nil {
		return fileStamp{}, err
	}
	return sha256.Sum256(data), nil
}

func logConfigError(err error) {
	switch {
	case errors.Is(err, ErrUnknownKind), errors.Is(err, ErrMissingValue), errors.Is(err, ErrInvalidJSON):
		log.Printf("sval-tailnet: config refused: %v", err)
	case errors.Is(err, fs.ErrNotExist):
		log.Print("sval-tailnet: config.json is missing")
	default:
		log.Print("sval-tailnet: cannot read config.json")
	}
}

// logOutLeftover logs out the node a turn-off left signed in, when no
// helper runs to do it: Sval runs it before turning access on deletes the
// state, so the old node's key is expired rather than left valid. It holds
// the helper lock, as a helper does, so no helper uses the state meanwhile.
// The node starts under hostname, its own name, since tsnet otherwise names
// it after this program and the expired device would carry that name.
func logOutLeftover(profile, hostname string) error {
	dir := filepath.Join(profile, "sval-agents", "tailnet")
	release, err := claim(dir)
	if err != nil {
		log.Print("sval-tailnet: cannot take the helper lock to log out")
		return err
	}
	defer release()
	stateDir := filepath.Join(dir, "state")
	if _, err := os.Stat(filepath.Join(stateDir, "tailscaled.state")); err != nil {
		return nil
	}
	srv := &tsnet.Server{Dir: stateDir, Hostname: hostname, UserLogf: logger.Discard}
	// tsnet.Server.Close must not run before Start, which LocalClient calls.
	lc, err := srv.LocalClient()
	if err != nil {
		log.Print("sval-tailnet: starting the node to log it out failed")
		return err
	}
	defer srv.Close()
	if err := logOut(lc.Logout, logoutWait); err != nil {
		log.Print("sval-tailnet: logging the node out failed")
		return err
	}
	return nil
}

// logOut asks the node's local client to log out, which expires the node's
// key on the control server. It gives up after within, since the control
// server may not answer.
func logOut(logout func(context.Context) error, within time.Duration) error {
	ctx, cancel := context.WithTimeout(context.Background(), within)
	defer cancel()
	return logout(ctx)
}

// nodeClient is what the helper asks the node's local client, so a test can
// stand in for the node.
type nodeClient interface {
	watch(ctx context.Context, mask ipn.NotifyWatchOpt) (busWatcher, error)
	Status(ctx context.Context) (*ipnstate.Status, error)
	WhoIsNodeKey(ctx context.Context, k key.NodePublic) (*apitype.WhoIsResponse, error)
}

// busWatcher reads the node's IPN bus, as local.IPNBusWatcher does.
type busWatcher interface {
	Next() (ipn.Notify, error)
	Close() error
}

// localNode is the node's own local client.
type localNode struct{ *local.Client }

func (l localNode) watch(ctx context.Context, mask ipn.NotifyWatchOpt) (busWatcher, error) {
	w, err := l.WatchIPNBus(ctx, mask)
	if err != nil {
		return nil, err
	}
	return w, nil
}
