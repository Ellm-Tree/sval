// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"bufio"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"net/http/httptest"
	"os"
	"strings"
	"sync"
	"testing"
	"time"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
	"tailscale.com/types/key"
)

// replayNode plays a fixture's node back to the helper, each message as
// soon as the helper reads the last. It stands just before the next message
// not yet sent: Status answers with the last status recorded before it, and
// WhoIsNodeKey with the last answer recorded before it for that key, or the
// first one recorded at all. A message and the status taken after it may
// share a millisecond, so the order of the records places them.
type replayNode struct {
	fx *fixture

	mu       sync.Mutex
	notifies []int // indexes of the notify records
	sent     int
}

func newReplayNode(fx *fixture) *replayNode {
	r := &replayNode{fx: fx}
	for i, rec := range fx.Records {
		if rec.Kind == kindNotify {
			r.notifies = append(r.notifies, i)
		}
	}
	return r
}

func (r *replayNode) position() int {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.sent < len(r.notifies) {
		return r.notifies[r.sent]
	}
	return math.MaxInt
}

func (r *replayNode) watch(ctx context.Context, _ ipn.NotifyWatchOpt) (busWatcher, error) {
	return &replayBus{r: r, ctx: ctx}, nil
}

type replayBus struct {
	r   *replayNode
	ctx context.Context
}

// Next waits, as a quiet node's bus does, once every message is sent.
func (b *replayBus) Next() (ipn.Notify, error) {
	r := b.r
	r.mu.Lock()
	if r.sent >= len(r.notifies) {
		r.mu.Unlock()
		<-b.ctx.Done()
		return ipn.Notify{}, b.ctx.Err()
	}
	msg := *r.fx.Records[r.notifies[r.sent]].Notify
	r.sent++
	r.mu.Unlock()
	return msg, nil
}

func (*replayBus) Close() error { return nil }

func (r *replayNode) Status(ctx context.Context) (*ipnstate.Status, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	st := &ipnstate.Status{BackendState: ipn.NoState.String()}
	for i, rec := range r.fx.Records[:min(r.position(), len(r.fx.Records))] {
		if rec.Kind == kindStatus {
			st = r.fx.Records[i].Status
		}
	}
	return st, nil
}

func (r *replayNode) WhoIsNodeKey(ctx context.Context, k key.NodePublic) (*apitype.WhoIsResponse, error) {
	pos := r.position()
	var w *whoisRecord
	for i, rec := range r.fx.Records {
		if rec.Kind == kindWhoIs && rec.WhoIs.NodeKey == k && (w == nil || i < pos) {
			w = rec.WhoIs
		}
	}
	if w == nil {
		return nil, errors.New("no WhoIs recorded for this key")
	}
	return whoisAnswer(w)
}

func whoisAnswer(w *whoisRecord) (*apitype.WhoIsResponse, error) {
	if w.Error != "" {
		return nil, errors.New(w.Error)
	}
	return w.Response, nil
}

// runBus runs the helper's watch of lc until cleanup, which ends the watch
// and waits until nothing it started can write status.json, so the test's
// temporary directory can be removed. A peers refresh holds peersMu across
// its write, and one that starts later finds the context done at its first
// Status.
func runBus(t *testing.T, n *node, lc nodeClient) {
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() {
		n.watchBus(ctx, lc)
		close(done)
	}()
	t.Cleanup(func() {
		cancel()
		<-done
		n.peersMu.Lock()
		n.peersMu.Unlock()
	})
}

// fixtureOwner is the user the fixture's node is signed in as.
func fixtureOwner(fx *fixture) tailcfg.UserID {
	for i := len(fx.Records) - 1; i >= 0; i-- {
		if st := fx.Records[i].Status; st != nil && st.Self != nil && st.Self.UserID != 0 {
			return st.Self.UserID
		}
	}
	return 0
}

// replayClient sends a fixture's recorded requests to a Relay whose
// sessions reach the echo shim, with WhoIs answered by remote address from
// the last answer recorded before each request. It checks each status
// code, the session id the relay hands out, and that each SSE stream ends
// with the response to its request.
type replayClient struct {
	t        *testing.T
	fx       *fixture
	relay    *Relay
	pos      int
	sessions map[string]string // recorded id to the id this relay gave
}

func newReplayClient(t *testing.T, fx *fixture, allowed []Entry) *replayClient {
	t.Setenv(fakeShimEnv, echoShimMode)
	exe, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	c := &replayClient{t: t, fx: fx, sessions: map[string]string{}}
	whois := func(_ context.Context, addr string) (*apitype.WhoIsResponse, error) {
		var w *whoisRecord
		for _, rec := range fx.Records[:c.pos] {
			if rec.Kind == kindWhoIs && rec.WhoIs.Addr == addr {
				w = rec.WhoIs
			}
		}
		if w == nil {
			return nil, errors.New("no WhoIs recorded for this address")
		}
		return whoisAnswer(w)
	}
	owner := fixtureOwner(fx)
	c.relay = NewRelay(exe, t.TempDir(), whois, func() []Entry { return allowed }, func() tailcfg.UserID { return owner })
	t.Cleanup(c.relay.Close)
	return c
}

// run replays every exchange in order and reports how many it sent.
func (c *replayClient) run() int {
	c.t.Helper()
	n := 0
	for i, rec := range c.fx.Records {
		if rec.Kind == kindHTTP {
			c.pos = i
			c.replay(i, rec.HTTP)
			n++
		}
	}
	return n
}

func (c *replayClient) replay(i int, ex *exchange) {
	t := c.t
	t.Helper()
	req := httptest.NewRequest(ex.Request.Method, ex.Request.Path, strings.NewReader(ex.Request.Body))
	req.RemoteAddr = ex.Remote
	for name, v := range ex.Request.Header {
		if live, ok := c.sessions[v]; ok && name == "Mcp-Session-Id" {
			v = live
		}
		req.Header.Set(name, v)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	w := httptest.NewRecorder()
	c.relay.ServeHTTP(w, req.WithContext(ctx))
	what := fmt.Sprintf("record %d (%s %s)", i, ex.Request.Method, ex.Request.Path)
	if w.Code != ex.Response.Status {
		t.Fatalf("%s: the relay answered %d, recorded %d: %s", what, w.Code, ex.Response.Status, w.Body.String())
	}
	if recorded := ex.Response.Header["Mcp-Session-Id"]; recorded != "" {
		c.sessions[recorded] = w.Header().Get("Mcp-Session-Id")
	}
	if ex.Response.Header["Content-Type"] != "text/event-stream" {
		return
	}
	var sent, got struct {
		ID json.RawMessage `json:"id"`
	}
	events := sseData(w.Body.String())
	if len(events) == 0 || json.Unmarshal([]byte(ex.Request.Body), &sent) != nil || json.Unmarshal([]byte(events[len(events)-1]), &got) != nil || string(sent.ID) != string(got.ID) {
		t.Fatalf("%s: the stream %q does not end with the response to %s", what, w.Body.String(), sent.ID)
	}
}

// sseData is the data of each event in an SSE body.
func sseData(body string) []string {
	var events []string
	for _, line := range strings.Split(body, "\n") {
		if d, ok := strings.CutPrefix(line, "data: "); ok {
			events = append(events, d)
		}
	}
	return events
}

// With fakeShimEnv set to echoShimMode, the test binary is the shim relay
// sessions reach in a capture and in replay: a server named "sval" with one
// tool, echo, which returns its text. Any other request gets a JSON-RPC
// error.
const echoShimMode = "echo"

func echoShim() {
	in := bufio.NewScanner(os.Stdin)
	in.Buffer(make([]byte, 0, 64*1024), maxBody+1)
	for in.Scan() {
		var msg struct {
			ID     json.RawMessage `json:"id"`
			Method string          `json:"method"`
			Params struct {
				Name      string `json:"name"`
				Arguments struct {
					Text string `json:"text"`
				} `json:"arguments"`
			} `json:"params"`
		}
		if json.Unmarshal(in.Bytes(), &msg) != nil || msg.ID == nil {
			continue
		}
		reply := map[string]any{"jsonrpc": "2.0", "id": msg.ID}
		switch {
		case msg.Method == "initialize":
			reply["result"] = map[string]any{
				"protocolVersion": "2025-11-25",
				"capabilities":    map[string]any{"tools": map[string]any{}},
				"serverInfo":      map[string]any{"name": "sval", "version": "0"},
			}
		case msg.Method == "tools/list":
			reply["result"] = map[string]any{"tools": []any{map[string]any{
				"name":        "echo",
				"description": "Returns the text it is given.",
				"inputSchema": map[string]any{
					"type":       "object",
					"properties": map[string]any{"text": map[string]any{"type": "string"}},
					"required":   []string{"text"},
				},
			}}}
		case msg.Method == "tools/call" && msg.Params.Name == "echo":
			reply["result"] = map[string]any{"content": []any{map[string]any{"type": "text", "text": msg.Params.Arguments.Text}}}
		default:
			reply["error"] = map[string]any{"code": -32601, "message": "not supported by the echo shim"}
		}
		out, _ := json.Marshal(reply)
		fmt.Printf("%s\n", out)
	}
}
