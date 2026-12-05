//go:build capture

// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

// The capture records what a real tailnet says, for the replay tests. It
// enrolls a node and contacts Tailscale, so it builds only with the capture
// tag, which CI never sets, and runs by hand on the owner's own tailnet.
package main

import (
	"bytes"
	"context"
	"flag"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"strings"
	"sync"
	"syscall"
	"testing"
	"time"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
	"tailscale.com/tsnet"
	"tailscale.com/types/logger"
)

var (
	flagOut      = flag.String("out", "", "capture: the raw capture's directory; scrub: the fixture directory")
	flagScenario = flag.String("scenario", "", "signin-fresh, restart, peers, relay or logout")
	flagState    = flag.String("state", "", "the state directory of an earlier capture")
	flagIn       = flag.String("in", "", "scrub: the raw capture's directory")
)

// captureHost is the capture node's name, which the scrub keeps.
const captureHost = "sval-capture"

func TestCapture(t *testing.T) {
	scenario, out := *flagScenario, *flagOut
	if out == "" || scenario == "" {
		t.Fatal("give -out <dir> and -scenario <name>")
	}
	state := *flagState
	if state == "" {
		state = filepath.Join(out, "state")
	}
	if err := os.MkdirAll(state, 0o700); err != nil {
		t.Fatal(err)
	}
	version, err := tailscaleVersion()
	if err != nil {
		t.Fatal(err)
	}
	rec := &recorder{start: time.Now(), path: filepath.Join(out, scenario+".json"), fx: fixture{Tailscale: version, Scenario: scenario}}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	// The node logs in as the helper's does: an ephemeral node would be a
	// different kind of login, and control would delete it between the
	// scenarios that reuse its state.
	srv := &tsnet.Server{Dir: state, Hostname: captureHost, Logf: logger.Discard, UserLogf: logger.Discard}
	lc, err := srv.LocalClient()
	if err != nil {
		t.Fatal(err)
	}
	defer srv.Close()

	n := &node{status: &StatusFile{path: filepath.Join(out, scenario+"-status.json")}}
	var once sync.Once
	running := make(chan *ipnstate.Status, 1)
	loggedOut := make(chan struct{}, 1)
	seen := func(msg ipn.Notify, st *ipnstate.Status) {
		if msg.BrowseToURL != nil {
			fmt.Printf("sign in at: %s\n", *msg.BrowseToURL)
		}
		if msg.State != nil && *msg.State == ipn.Running {
			once.Do(func() { running <- st })
		}
		if msg.State != nil && *msg.State == ipn.NeedsLogin {
			select {
			case loggedOut <- struct{}{}:
			default:
			}
		}
	}
	go n.watchBus(ctx, &recordingClient{nodeClient: localNode{lc}, rec: rec, seen: seen})
	go srv.Up(ctx)

	var st *ipnstate.Status
	select {
	case st = <-running:
	case <-ctx.Done():
		return
	}
	wait := func(d time.Duration) {
		select {
		case <-time.After(d):
		case <-ctx.Done():
		}
	}
	switch scenario {
	case "signin-fresh", "restart":
		// The peer refreshes that follow Running are part of the sample.
		wait(15 * time.Second)
	case "logout":
		wait(5 * time.Second)
		select {
		case <-loggedOut:
		default:
		}
		if err := lc.Logout(ctx); err != nil {
			t.Fatal(err)
		}
		select {
		case <-loggedOut:
		case <-ctx.Done():
		}
	case "relay":
		// The relay's sessions reach the echo shim, this test binary run
		// again: the capture is of the client's side.
		exe, err := os.Executable()
		if err != nil {
			t.Fatal(err)
		}
		t.Setenv(fakeShimEnv, echoShimMode)
		owner := st.Self.UserID
		relay := NewRelay(exe, t.TempDir(), recordWhoIs(rec, lc.WhoIs), func() []Entry { return []Entry{{Kind: KindOwner}} }, func() tailcfg.UserID { return owner })
		defer relay.Close()
		ln, err := srv.ListenTLS("tcp", ":443")
		if err != nil {
			t.Fatal(err)
		}
		web := &http.Server{Handler: recordHTTP(rec, relay), ReadHeaderTimeout: 10 * time.Second}
		go web.Serve(ln)
		fmt.Printf("serving https://%s/mcp until Ctrl-C\n", strings.TrimSuffix(st.Self.DNSName, "."))
		<-ctx.Done()
		web.Close()
	}
}

// recorder collects a capture's records, and rewrites the raw file after
// each one, so a capture cut short keeps what it saw.
type recorder struct {
	start time.Time
	path  string
	mu    sync.Mutex
	fx    fixture
}

func (r *recorder) add(rec record) {
	r.mu.Lock()
	defer r.mu.Unlock()
	rec.TMS = time.Since(r.start).Milliseconds()
	r.fx.Records = append(r.fx.Records, rec)
	if data, err := marshalFixture(&r.fx); err == nil {
		os.WriteFile(r.path, data, 0o600)
	}
}

// recordingClient passes the helper's own calls through to the node and
// records every message the helper's watch reads, under the helper's own
// mask. After each one it records the node's status and every peer's WhoIs.
type recordingClient struct {
	nodeClient
	rec  *recorder
	seen func(ipn.Notify, *ipnstate.Status)
}

func (c *recordingClient) watch(ctx context.Context, mask ipn.NotifyWatchOpt) (busWatcher, error) {
	w, err := c.nodeClient.watch(ctx, mask)
	return &recordingBus{w, c, ctx}, err
}

type recordingBus struct {
	busWatcher
	c   *recordingClient
	ctx context.Context
}

func (b *recordingBus) Next() (ipn.Notify, error) {
	msg, err := b.busWatcher.Next()
	if err != nil {
		return msg, err
	}
	b.c.rec.add(record{Kind: kindNotify, Notify: &msg})
	st, err := b.c.nodeClient.Status(b.ctx)
	if err == nil {
		b.c.rec.add(record{Kind: kindStatus, Status: st})
		for k := range st.Peer {
			start := time.Now()
			who, err := b.c.nodeClient.WhoIsNodeKey(b.ctx, k)
			w := whoisOf(who, err, start)
			w.NodeKey = k
			b.c.rec.add(record{Kind: kindWhoIs, WhoIs: w})
		}
	}
	b.c.seen(msg, st)
	return msg, nil
}

func whoisOf(who *apitype.WhoIsResponse, err error, start time.Time) *whoisRecord {
	w := &whoisRecord{TookMS: time.Since(start).Milliseconds(), Response: who}
	if err != nil {
		w.Error, w.Response = err.Error(), nil
	}
	return w
}

// recordWhoIs records each answer a relay's WhoIs gives, by remote address.
func recordWhoIs(rec *recorder, whois WhoIsFunc) WhoIsFunc {
	return func(ctx context.Context, addr string) (*apitype.WhoIsResponse, error) {
		start := time.Now()
		who, err := whois(ctx, addr)
		w := whoisOf(who, err, start)
		w.Addr = addr
		rec.add(record{Kind: kindWhoIs, WhoIs: w})
		return who, err
	}
}

// recordHTTP records each exchange once its response is written, with only
// the headers MCP's transport reads.
func recordHTTP(rec *recorder, next http.Handler) http.Handler {
	pick := func(h http.Header) map[string]string {
		out := map[string]string{}
		for _, name := range []string{"Mcp-Session-Id", "Content-Type", "Accept", "Mcp-Protocol-Version"} {
			if v := h.Get(name); v != "" {
				out[name] = v
			}
		}
		return out
	}
	return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
		body, _ := io.ReadAll(req.Body)
		req.Body = io.NopCloser(bytes.NewReader(body))
		cw := &captureWriter{ResponseWriter: w, status: http.StatusOK}
		next.ServeHTTP(cw, req)
		rec.add(record{Kind: kindHTTP, HTTP: &exchange{
			Remote:   req.RemoteAddr,
			Request:  httpRequest{Method: req.Method, Path: req.URL.Path, Header: pick(req.Header), Body: string(body)},
			Response: httpResponse{Status: cw.status, Header: pick(cw.Header()), Body: cw.body.String(), Events: sseData(cw.body.String())},
		}})
	})
}

// captureWriter keeps a copy of the response, and passes each flush on,
// since the relay streams SSE.
type captureWriter struct {
	http.ResponseWriter
	status int
	body   bytes.Buffer
}

func (c *captureWriter) WriteHeader(code int) {
	c.status = code
	c.ResponseWriter.WriteHeader(code)
}

func (c *captureWriter) Write(p []byte) (int, error) {
	c.body.Write(p)
	return c.ResponseWriter.Write(p)
}

func (c *captureWriter) Flush() { c.ResponseWriter.(http.Flusher).Flush() }
