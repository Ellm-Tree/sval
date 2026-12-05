// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"bufio"
	"bytes"
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io"
	"log"
	"mime"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"time"
	"unicode"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/tailcfg"
)

// maxBody matches sval-mcp's MAX_FRAME_BYTES: a message any larger could
// never reach Sval in one frame.
const maxBody = 1 << 20

// callerEnv names the variable the caller reaches sval-mcp in. ps shows a
// process's command line to every local user, and its environment only to
// the process's own user and root (proc(5), /proc/pid/environ).
const callerEnv = "SVAL_MCP_CALLER"

// maxClientChars matches the most characters of a caller's client Sval
// keeps, so a longer name is cut here and the session goes on.
const maxClientChars = 256

// idleAfter is how long a session lives with no request in flight and none
// arriving. A client that exits without DELETE never says it has gone, and
// its shim would hold its Workspace until the helper stops.
const idleAfter = time.Hour

// WhoIsFunc names the tailnet node and user behind a connection's remote
// address, as tsnet's LocalClient.WhoIs does.
type WhoIsFunc func(ctx context.Context, remoteAddr string) (*apitype.WhoIsResponse, error)

// Relay serves MCP's Streamable HTTP transport at /mcp and hands each
// session to an sval-mcp of its own, started in tailnet mode (spec §3).
type Relay struct {
	shim    string
	profile string
	whois   WhoIsFunc
	allowed func() []Entry
	owner   func() tailcfg.UserID
	// idle is idleAfter, and shorter in tests.
	idle time.Duration

	mu       sync.Mutex
	sessions map[string]*session
}

type session struct {
	// node is the device that opened the session. A session id is a bearer
	// credential on the wire, so a request from any other device is
	// answered as if the id did not exist.
	node   tailcfg.StableNodeID
	cmd    *exec.Cmd
	exited chan struct{}

	writeMu sync.Mutex
	stdin   io.WriteCloser

	mu sync.Mutex
	// pending holds each request awaiting its response, keyed by the
	// request's JSON-RPC id as the client wrote it.
	pending map[string]*stream
	closed  bool
	// last is when the client last sent a message or a request left
	// pending, and idle ends the session once the relay's idle time has
	// passed from it with nothing pending.
	last time.Time
	idle *time.Timer
}

// stream carries the shim's messages to one POST's SSE response. The shim's
// reader alone sends on and closes msgs; the handler closes gone when its
// client leaves, so the reader never blocks on a stream nobody reads.
type stream struct {
	msgs chan []byte
	gone chan struct{}
}

// NewRelay serves sessions through the sval-mcp at shim, run against
// profile. allowed and owner are read on every request, so a change to the
// allowed list, or the owner learned at login, applies at once.
func NewRelay(shim, profile string, whois WhoIsFunc, allowed func() []Entry, owner func() tailcfg.UserID) *Relay {
	return &Relay{
		shim:     shim,
		profile:  profile,
		whois:    whois,
		allowed:  allowed,
		owner:    owner,
		idle:     idleAfter,
		sessions: map[string]*session{},
	}
}

// ShimPath is sval-mcp's path, which ships in the helper's own directory.
func ShimPath() (string, error) {
	exe, err := os.Executable()
	if err != nil {
		return "", err
	}
	name := "sval-mcp"
	if runtime.GOOS == "windows" {
		name += ".exe"
	}
	return filepath.Join(filepath.Dir(exe), name), nil
}

// Close ends every session's shim.
func (r *Relay) Close() {
	r.mu.Lock()
	all := r.sessions
	r.sessions = map[string]*session{}
	r.mu.Unlock()
	for _, s := range all {
		s.kill()
	}
}

// message is the part of a JSON-RPC message the relay routes on.
type message struct {
	ID     json.RawMessage `json:"id"`
	Method string          `json:"method"`
	Params struct {
		ClientInfo struct {
			Name *string `json:"name"`
		} `json:"clientInfo"`
	} `json:"params"`
}

func (r *Relay) ServeHTTP(w http.ResponseWriter, req *http.Request) {
	if req.URL.Path != "/mcp" {
		http.NotFound(w, req)
		return
	}
	// A browser page on an allowed device could otherwise drive Sval with
	// that device's identity. Agents send no Origin, and Sval serves no
	// page that would send its own.
	if o := req.Header.Get("Origin"); o != "" && o != "https://"+req.Host {
		http.Error(w, "origin refused", http.StatusForbidden)
		return
	}
	switch req.Method {
	case http.MethodPost, http.MethodDelete:
	default:
		w.Header().Set("Allow", "POST, DELETE")
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}

	who, err := r.whois(req.Context(), req.RemoteAddr)
	if err != nil || who == nil || who.Node == nil {
		http.Error(w, "caller unknown", http.StatusForbidden)
		return
	}
	id := req.Header.Get("Mcp-Session-Id")
	var s *session
	if id != "" {
		r.mu.Lock()
		s = r.sessions[id]
		r.mu.Unlock()
		if s != nil && s.node != who.Node.StableID {
			s = nil
		}
	}
	if !Match(r.allowed(), who, r.owner()) {
		if s != nil {
			r.end(id, s)
			log.Print("sval-tailnet: ended a session whose caller left the allowed list")
		}
		http.Error(w, "caller not allowed", http.StatusForbidden)
		return
	}
	if id != "" && s == nil {
		http.Error(w, "unknown session", http.StatusNotFound)
		return
	}

	if req.Method == http.MethodDelete {
		if s == nil {
			http.Error(w, "Mcp-Session-Id is required", http.StatusBadRequest)
			return
		}
		r.end(id, s)
		w.WriteHeader(http.StatusNoContent)
		return
	}
	r.post(w, req, who, id, s)
}

func (r *Relay) post(w http.ResponseWriter, req *http.Request, who *apitype.WhoIsResponse, id string, s *session) {
	if ct, _, _ := mime.ParseMediaType(req.Header.Get("Content-Type")); ct != "application/json" {
		http.Error(w, "Content-Type must be application/json", http.StatusUnsupportedMediaType)
		return
	}
	accept := req.Header.Get("Accept")
	if !strings.Contains(accept, "application/json") || !strings.Contains(accept, "text/event-stream") {
		http.Error(w, "Accept must list application/json and text/event-stream", http.StatusNotAcceptable)
		return
	}
	body, err := io.ReadAll(http.MaxBytesReader(w, req.Body, maxBody))
	if err != nil {
		var tooLarge *http.MaxBytesError
		if errors.As(err, &tooLarge) {
			http.Error(w, "message too large", http.StatusRequestEntityTooLarge)
		} else {
			http.Error(w, "cannot read the message", http.StatusBadRequest)
		}
		return
	}
	// The shim reads one message per line, so a client's pretty-printed
	// JSON is compacted onto one.
	var line bytes.Buffer
	if err := json.Compact(&line, body); err != nil {
		http.Error(w, "the body is not JSON", http.StatusBadRequest)
		return
	}
	if line.Len() == 0 || line.Bytes()[0] != '{' {
		http.Error(w, "the body must be one JSON-RPC message", http.StatusBadRequest)
		return
	}
	var msg message
	if err := json.Unmarshal(line.Bytes(), &msg); err != nil {
		http.Error(w, "the body is not a JSON-RPC message", http.StatusBadRequest)
		return
	}
	isRequest := msg.Method != "" && msg.ID != nil
	if isRequest && string(msg.ID) == "null" {
		http.Error(w, "a request's id cannot be null", http.StatusBadRequest)
		return
	}
	initialize := isRequest && msg.Method == "initialize"
	switch {
	case initialize && s != nil:
		http.Error(w, "initialize opens a new session", http.StatusBadRequest)
		return
	case !initialize && s == nil:
		http.Error(w, "Mcp-Session-Id is required", http.StatusBadRequest)
		return
	}
	line.WriteByte('\n')

	if !isRequest {
		// A notification, or a response to a request the shim sent.
		s.touch()
		if err := s.write(line.Bytes()); err != nil {
			http.Error(w, "session ended", http.StatusNotFound)
			return
		}
		w.WriteHeader(http.StatusAccepted)
		return
	}

	if initialize {
		name := msg.Params.ClientInfo.Name
		// Sval names each session's Workspace for its app, so a session
		// whose app gives no name it can show is refused here, where the
		// refusal can say so.
		if name == nil || !strings.ContainsFunc(*name, unicode.IsGraphic) || strings.TrimSpace(*name) == "" {
			http.Error(w, "the app sent no name: initialize needs params.clientInfo.name", http.StatusBadRequest)
			return
		}
		id, s, err = r.start(who, capRunes(*name, maxClientChars))
		if err != nil {
			log.Printf("sval-tailnet: cannot start sval-mcp: %T", err)
			http.Error(w, "cannot start the session", http.StatusBadGateway)
			return
		}
	}
	st, err := s.await(string(msg.ID))
	if err != nil {
		if initialize {
			r.end(id, s)
		}
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if err := s.write(line.Bytes()); err != nil {
		s.abandon(string(msg.ID), st)
		if initialize {
			r.end(id, s)
		}
		http.Error(w, "session ended", http.StatusNotFound)
		return
	}
	r.answer(w, req.Context(), s, string(msg.ID), st, id, initialize)
}

// answer writes the shim's messages for one request as an SSE stream, which
// ends with the request's response. Headers wait for the first message, so
// a shim that exits before answering gets a plain error status.
func (r *Relay) answer(w http.ResponseWriter, ctx context.Context, s *session, key string, st *stream, id string, initialize bool) {
	flusher, _ := w.(http.Flusher)
	started := false
	for {
		select {
		case m, ok := <-st.msgs:
			if !ok {
				if !started {
					if initialize {
						r.end(id, s)
					}
					http.Error(w, "session ended", http.StatusBadGateway)
				}
				return
			}
			if !started {
				started = true
				h := w.Header()
				h.Set("Content-Type", "text/event-stream")
				h.Set("Cache-Control", "no-cache")
				if initialize {
					h.Set("Mcp-Session-Id", id)
				}
				w.WriteHeader(http.StatusOK)
			}
			if _, err := io.WriteString(w, "event: message\ndata: "); err != nil {
				s.abandon(key, st)
				return
			}
			w.Write(bytes.TrimRight(m, "\r\n"))
			io.WriteString(w, "\n\n")
			if flusher != nil {
				flusher.Flush()
			}
		case <-ctx.Done():
			// The request goes on in the shim. Its response, when it comes,
			// has no stream to go to and is dropped. An initialize whose
			// client left never told it the session id, so nothing could
			// reach that shim again.
			s.abandon(key, st)
			if initialize && !started {
				r.end(id, s)
			}
			return
		}
	}
}

// capRunes keeps the first max characters of text.
func capRunes(text string, max int) string {
	n := 0
	for i := range text {
		if n == max {
			return text[:i]
		}
		n++
	}
	return text
}

func (r *Relay) start(who *apitype.WhoIsResponse, client string) (string, *session, error) {
	login := ""
	if !who.Node.IsTagged() && who.UserProfile != nil {
		login = who.UserProfile.LoginName
	}
	tags := who.Node.Tags
	if tags == nil {
		tags = []string{}
	}
	// node is the StableID, which the control plane never gives another
	// node, so Sval keeps each Workspace to the node that made it. A device
	// name can be renamed or pass to a new node, and names only the label.
	caller, err := json.Marshal(struct {
		Login  string   `json:"login"`
		Node   string   `json:"node"`
		Device string   `json:"device"`
		Tags   []string `json:"tags"`
		Client string   `json:"client"`
	}{login, string(who.Node.StableID), who.Node.ComputedName, tags, client})
	if err != nil {
		return "", nil, err
	}
	var raw [16]byte
	if _, err := rand.Read(raw[:]); err != nil {
		return "", nil, err
	}
	id := hex.EncodeToString(raw[:])

	cmd := exec.Command(r.shim, "--profile", r.profile, "--tailnet")
	cmd.Env = append(os.Environ(), callerEnv+"="+string(caller))
	stdin, err := cmd.StdinPipe()
	if err != nil {
		return "", nil, err
	}
	stdout, err := cmd.StdoutPipe()
	if err != nil {
		return "", nil, err
	}
	if err := cmd.Start(); err != nil {
		return "", nil, err
	}
	s := &session{
		node:    who.Node.StableID,
		cmd:     cmd,
		exited:  make(chan struct{}),
		stdin:   stdin,
		pending: map[string]*stream{},
		last:    time.Now(),
	}
	s.idle = time.AfterFunc(r.idle, func() { r.expire(id, s) })
	r.mu.Lock()
	r.sessions[id] = s
	n := len(r.sessions)
	r.mu.Unlock()
	log.Printf("sval-tailnet: session started, %d open", n)
	go r.read(id, s, stdout)
	return id, s, nil
}

// read routes each line the shim writes. A response goes to the stream of
// the request it answers. A request or notification from the shim goes to
// one stream in flight, as the transport sends each message on one stream
// only, and is dropped when none is.
func (r *Relay) read(id string, s *session, stdout io.Reader) {
	in := bufio.NewReader(stdout)
	for {
		line, err := in.ReadBytes('\n')
		if len(bytes.TrimSpace(line)) > 0 {
			s.route(line)
		}
		if err != nil {
			break
		}
	}
	s.cmd.Wait()
	s.mu.Lock()
	s.closed = true
	s.idle.Stop()
	pending := s.pending
	s.pending = nil
	s.mu.Unlock()
	for _, st := range pending {
		close(st.msgs)
	}
	r.mu.Lock()
	if r.sessions[id] == s {
		delete(r.sessions, id)
	}
	n := len(r.sessions)
	r.mu.Unlock()
	close(s.exited)
	log.Printf("sval-tailnet: session ended, %d open", n)
}

func (s *session) route(line []byte) {
	var msg message
	if json.Unmarshal(line, &msg) != nil {
		return
	}
	s.mu.Lock()
	var st *stream
	final := false
	// sval-mcp echoes each id verbatim, so its compacted bytes find the request.
	if msg.Method == "" && msg.ID != nil {
		var key bytes.Buffer
		if json.Compact(&key, msg.ID) == nil {
			st = s.pending[key.String()]
			if st != nil {
				delete(s.pending, key.String())
				s.settledLocked()
				final = true
			}
		}
	} else {
		for _, p := range s.pending {
			st = p
			break
		}
	}
	s.mu.Unlock()
	if st == nil {
		return
	}
	select {
	case st.msgs <- line:
	case <-st.gone:
	}
	if final {
		close(st.msgs)
	}
}

// await registers a stream for the request with this id. The id is
// compacted JSON, so 1 and "1" stay distinct as JSON-RPC keeps them.
func (s *session) await(key string) (*stream, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.closed {
		return nil, errors.New("session ended")
	}
	if _, dup := s.pending[key]; dup {
		return nil, errors.New("a request with this id is in flight")
	}
	st := &stream{msgs: make(chan []byte, 1), gone: make(chan struct{})}
	s.pending[key] = st
	s.last = time.Now()
	return st, nil
}

// touch records a message from the client.
func (s *session) touch() {
	s.mu.Lock()
	s.last = time.Now()
	s.mu.Unlock()
}

// settledLocked records that a request left pending, so the idle time
// counts from now.
func (s *session) settledLocked() {
	s.last = time.Now()
}

// expire ends the session once it has been idle for the relay's idle time,
// and otherwise looks again when that time would next pass. While a
// request is pending the session is never idle, and the request's end
// looks again.
func (r *Relay) expire(id string, s *session) {
	s.mu.Lock()
	if s.closed {
		s.mu.Unlock()
		return
	}
	left := r.idle - time.Since(s.last)
	if len(s.pending) > 0 || left > 0 {
		if left <= 0 {
			left = r.idle
		}
		s.idle.Reset(left)
		s.mu.Unlock()
		return
	}
	s.mu.Unlock()
	r.end(id, s)
	log.Print("sval-tailnet: ended a session idle past its limit")
}

func (s *session) abandon(key string, st *stream) {
	close(st.gone)
	s.mu.Lock()
	if s.pending[key] == st {
		delete(s.pending, key)
		s.settledLocked()
	}
	s.mu.Unlock()
}

func (s *session) write(line []byte) error {
	s.writeMu.Lock()
	defer s.writeMu.Unlock()
	_, err := s.stdin.Write(line)
	return err
}

func (s *session) kill() {
	s.stdin.Close()
	if s.cmd.Process != nil {
		s.cmd.Process.Kill()
	}
}

// end takes the session out at once, so its id answers 404 even before its
// shim has exited.
func (r *Relay) end(id string, s *session) {
	r.mu.Lock()
	if r.sessions[id] == s {
		delete(r.sessions, id)
	}
	r.mu.Unlock()
	s.kill()
}
