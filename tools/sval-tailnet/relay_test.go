// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"bufio"
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/tailcfg"
)

// With this variable set, the test binary is a fake sval-mcp: it answers
// each request with its own pid, its arguments, the caller it was given in
// tailnet mode and the number of notifications it has read.
const fakeShimEnv = "SVAL_TAILNET_FAKE_SHIM"

func TestMain(m *testing.M) {
	switch os.Getenv(fakeShimEnv) {
	case "1":
		fakeShim()
		return
	case echoShimMode:
		echoShim()
		return
	}
	os.Exit(m.Run())
}

func fakeShim() {
	var caller json.RawMessage
	if slices.Contains(os.Args, "--tailnet") {
		caller = json.RawMessage(os.Getenv(callerEnv))
	}
	in := bufio.NewScanner(os.Stdin)
	notifications := 0
	for in.Scan() {
		var msg struct {
			ID     json.RawMessage `json:"id"`
			Method string          `json:"method"`
		}
		if json.Unmarshal(in.Bytes(), &msg) != nil {
			os.Exit(3)
		}
		if msg.ID == nil {
			notifications++
			continue
		}
		if bytes.Contains(in.Bytes(), []byte(`"name":"silent"`)) {
			continue
		}
		out, _ := json.Marshal(map[string]any{
			"jsonrpc": "2.0",
			"id":      msg.ID,
			"result": map[string]any{
				"method":        msg.Method,
				"pid":           os.Getpid(),
				"args":          os.Args[1:],
				"caller":        caller,
				"notifications": notifications,
			},
		})
		fmt.Printf("%s\n", out)
	}
}

type fakeResult struct {
	Method        string          `json:"method"`
	PID           int             `json:"pid"`
	Args          []string        `json:"args"`
	Caller        json.RawMessage `json:"caller"`
	Notifications int             `json:"notifications"`
}

const (
	laptopAddr = "100.64.0.1:40000"
	phoneAddr  = "100.64.0.2:40000"
	strangerIP = "100.64.0.9:40000"
)

type harness struct {
	t       *testing.T
	relay   *Relay
	mu      sync.Mutex
	allowed []Entry
}

func newHarness(t *testing.T) *harness {
	t.Setenv(fakeShimEnv, "1")
	exe, err := os.Executable()
	if err != nil {
		t.Fatal(err)
	}
	h := &harness{t: t, allowed: []Entry{{Kind: KindOwner}, {Kind: KindTag, Tag: "tag:agents"}}}
	callers := map[string]*apitype.WhoIsResponse{
		laptopAddr: caller(owner, "owner@example.com", "laptop"),
		phoneAddr:  caller(owner, "owner@example.com", "phone"),
		strangerIP: caller(8, "other@example.com", "theirs"),
	}
	callers[laptopAddr].Node.StableID = "nLaptop"
	callers[phoneAddr].Node.StableID = "nPhone"
	callers[strangerIP].Node.StableID = "nTheirs"
	whois := func(_ context.Context, addr string) (*apitype.WhoIsResponse, error) {
		if who, ok := callers[addr]; ok {
			return who, nil
		}
		return nil, errors.New("unknown peer")
	}
	allowed := func() []Entry {
		h.mu.Lock()
		defer h.mu.Unlock()
		return h.allowed
	}
	h.relay = NewRelay(exe, t.TempDir(), whois, allowed, func() tailcfg.UserID { return owner })
	t.Cleanup(h.relay.Close)
	return h
}

func (h *harness) setAllowed(e []Entry) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.allowed = e
}

func (h *harness) do(method, addr, session, body string) *httptest.ResponseRecorder {
	h.t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	return h.doCtx(ctx, method, addr, session, body)
}

func (h *harness) doCtx(ctx context.Context, method, addr, session, body string) *httptest.ResponseRecorder {
	r := httptest.NewRequest(method, "/mcp", strings.NewReader(body))
	r.RemoteAddr = addr
	r.Header.Set("Content-Type", "application/json")
	r.Header.Set("Accept", "application/json, text/event-stream")
	if session != "" {
		r.Header.Set("Mcp-Session-Id", session)
	}
	w := httptest.NewRecorder()
	h.relay.ServeHTTP(w, r.WithContext(ctx))
	return w
}

const initialize = `{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"Claude Code","version":"1"}}}`

// initSession opens a session from addr and returns its id and the shim's
// answer.
func (h *harness) initSession(addr string) (string, fakeResult) {
	h.t.Helper()
	w := h.do("POST", addr, "", initialize)
	if w.Code != http.StatusOK {
		h.t.Fatalf("initialize answered %d", w.Code)
	}
	id := w.Header().Get("Mcp-Session-Id")
	if len(id) != 32 {
		h.t.Fatalf("session id %q is not 128 bits of hex", id)
	}
	return id, h.result(w)
}

func (h *harness) result(w *httptest.ResponseRecorder) fakeResult {
	h.t.Helper()
	if ct := w.Header().Get("Content-Type"); ct != "text/event-stream" {
		h.t.Fatalf("content type %q", ct)
	}
	var data []string
	for _, line := range strings.Split(w.Body.String(), "\n") {
		if d, ok := strings.CutPrefix(line, "data: "); ok {
			data = append(data, d)
		}
	}
	if len(data) != 1 {
		h.t.Fatalf("expected one message on the stream, got %d", len(data))
	}
	var msg struct {
		Result fakeResult `json:"result"`
	}
	if err := json.Unmarshal([]byte(data[0]), &msg); err != nil {
		h.t.Fatal(err)
	}
	return msg.Result
}

func (h *harness) session(id string) *session {
	h.relay.mu.Lock()
	defer h.relay.mu.Unlock()
	return h.relay.sessions[id]
}

func waitExit(t *testing.T, s *session) {
	t.Helper()
	select {
	case <-s.exited:
	case <-time.After(10 * time.Second):
		t.Fatal("the shim is still running")
	}
}

func TestInitializeStartsShim(t *testing.T) {
	h := newHarness(t)
	_, res := h.initSession(laptopAddr)
	if res.Method != "initialize" || res.PID == 0 {
		t.Fatalf("the shim did not answer initialize: %+v", res)
	}
	var c map[string]any
	if err := json.Unmarshal(res.Caller, &c); err != nil {
		t.Fatal(err)
	}
	want := map[string]any{"login": "owner@example.com", "node": "nLaptop", "device": "laptop", "tags": []any{}, "client": "Claude Code"}
	if fmt.Sprint(c) != fmt.Sprint(want) {
		t.Fatalf("caller %v, want %v", c, want)
	}
}

func TestTaggedCallerHasNoLogin(t *testing.T) {
	h := newHarness(t)
	tagged := caller(owner, "owner@example.com", "ci-runner", "tag:agents")
	tagged.Node.StableID = "nRunner"
	h.relay.whois = func(context.Context, string) (*apitype.WhoIsResponse, error) { return tagged, nil }
	_, res := h.initSession(laptopAddr)
	var c struct {
		Login string   `json:"login"`
		Node  string   `json:"node"`
		Tags  []string `json:"tags"`
	}
	if err := json.Unmarshal(res.Caller, &c); err != nil {
		t.Fatal(err)
	}
	if c.Login != "" || c.Node != "nRunner" || len(c.Tags) != 1 || c.Tags[0] != "tag:agents" {
		t.Fatalf("tagged caller passed as %s", res.Caller)
	}
}

func TestRefusedCallerGets403(t *testing.T) {
	h := newHarness(t)
	if w := h.do("POST", strangerIP, "", initialize); w.Code != http.StatusForbidden {
		t.Fatalf("a caller off the list got %d", w.Code)
	}
	if w := h.do("POST", "100.64.0.77:1", "", initialize); w.Code != http.StatusForbidden {
		t.Fatalf("a caller WhoIs cannot name got %d", w.Code)
	}
	if n := len(h.relay.sessions); n != 0 {
		t.Fatalf("%d sessions after refusals", n)
	}
}

func TestTwoSessionsTwoShims(t *testing.T) {
	h := newHarness(t)
	a, ra := h.initSession(laptopAddr)
	b, rb := h.initSession(phoneAddr)
	if a == b || ra.PID == rb.PID {
		t.Fatal("two sessions share a shim")
	}
	w := h.do("POST", laptopAddr, a, `{"jsonrpc":"2.0","id":2,"method":"tools/list"}`)
	if got := h.result(w); got.PID != ra.PID || got.Method != "tools/list" {
		t.Fatalf("session a reached pid %d, want %d", got.PID, ra.PID)
	}
	w = h.do("POST", phoneAddr, b, "{\n  \"jsonrpc\": \"2.0\",\n  \"id\": \"x\",\n  \"method\": \"tools/list\"\n}")
	if got := h.result(w); got.PID != rb.PID {
		t.Fatalf("session b reached pid %d, want %d", got.PID, rb.PID)
	}
	// A session belongs to the device that opened it.
	if w := h.do("POST", phoneAddr, a, `{"jsonrpc":"2.0","id":3,"method":"tools/list"}`); w.Code != http.StatusNotFound {
		t.Fatalf("another device used a session and got %d", w.Code)
	}
}

func TestNotificationGets202(t *testing.T) {
	h := newHarness(t)
	id, _ := h.initSession(laptopAddr)
	w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","method":"notifications/initialized"}`)
	if w.Code != http.StatusAccepted || w.Body.Len() != 0 {
		t.Fatalf("notification answered %d with %q", w.Code, w.Body.String())
	}
	w = h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"ping"}`)
	if got := h.result(w); got.Notifications != 1 {
		t.Fatalf("the shim read %d notifications", got.Notifications)
	}
}

func TestUnknownSessionGets404(t *testing.T) {
	h := newHarness(t)
	if w := h.do("POST", laptopAddr, "00000000000000000000000000000000", `{"jsonrpc":"2.0","id":2,"method":"ping"}`); w.Code != http.StatusNotFound {
		t.Fatalf("unknown session got %d", w.Code)
	}
}

func TestMalformedRequests(t *testing.T) {
	h := newHarness(t)
	id, _ := h.initSession(laptopAddr)
	cases := []struct {
		name, method, session, body string
		want                        int
	}{
		{"batch", "POST", id, `[{"jsonrpc":"2.0","id":2,"method":"ping"}]`, http.StatusBadRequest},
		{"no session", "POST", "", `{"jsonrpc":"2.0","id":2,"method":"ping"}`, http.StatusBadRequest},
		{"not JSON", "POST", id, `{`, http.StatusBadRequest},
		{"too large", "POST", id, `{"jsonrpc":"2.0","id":2,"method":"ping","params":{"x":"` + strings.Repeat("a", maxBody) + `"}}`, http.StatusRequestEntityTooLarge},
		{"GET", "GET", id, "", http.StatusMethodNotAllowed},
	}
	for _, c := range cases {
		if w := h.do(c.method, laptopAddr, c.session, c.body); w.Code != c.want {
			t.Errorf("%s: got %d, want %d", c.name, w.Code, c.want)
		}
	}
}

func TestDeleteEndsShim(t *testing.T) {
	h := newHarness(t)
	id, _ := h.initSession(laptopAddr)
	s := h.session(id)
	if w := h.do("DELETE", laptopAddr, id, ""); w.Code != http.StatusNoContent {
		t.Fatalf("DELETE answered %d", w.Code)
	}
	waitExit(t, s)
	if w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"ping"}`); w.Code != http.StatusNotFound {
		t.Fatalf("a deleted session got %d", w.Code)
	}
}

func TestShimExitEndsSession(t *testing.T) {
	h := newHarness(t)
	id, _ := h.initSession(laptopAddr)
	s := h.session(id)
	s.cmd.Process.Kill()
	waitExit(t, s)
	if w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"ping"}`); w.Code != http.StatusNotFound {
		t.Fatalf("a session whose shim exited got %d", w.Code)
	}
}

func TestRemovedDeviceLosesSession(t *testing.T) {
	h := newHarness(t)
	h.setAllowed([]Entry{{Kind: KindDevice, Name: "laptop", ID: "nLaptop"}})
	id, _ := h.initSession(laptopAddr)
	s := h.session(id)
	h.setAllowed([]Entry{{Kind: KindDevice, Name: "phone", ID: "nPhone"}})
	if w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"ping"}`); w.Code != http.StatusForbidden {
		t.Fatalf("a removed device got %d", w.Code)
	}
	waitExit(t, s)
	h.setAllowed([]Entry{{Kind: KindDevice, Name: "laptop", ID: "nLaptop"}})
	if w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":3,"method":"ping"}`); w.Code != http.StatusNotFound {
		t.Fatalf("a re-added device kept its old session: %d", w.Code)
	}
}

func TestAbandonedInitializeEndsShim(t *testing.T) {
	h := newHarness(t)
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan *httptest.ResponseRecorder)
	go func() {
		done <- h.doCtx(ctx, "POST", laptopAddr, "", strings.Replace(initialize, "Claude Code", "silent", 1))
	}()
	var s *session
	deadline := time.Now().Add(10 * time.Second)
	for s == nil {
		if time.Now().After(deadline) {
			t.Fatal("the shim never started")
		}
		h.relay.mu.Lock()
		for _, v := range h.relay.sessions {
			s = v
		}
		h.relay.mu.Unlock()
		time.Sleep(10 * time.Millisecond)
	}
	cancel()
	if w := <-done; w.Header().Get("Mcp-Session-Id") != "" {
		t.Fatal("an abandoned initialize handed out a session id")
	}
	waitExit(t, s)
	h.relay.mu.Lock()
	n := len(h.relay.sessions)
	h.relay.mu.Unlock()
	if n != 0 {
		t.Fatalf("%d sessions after the client left", n)
	}
}

func TestCallerNotOnCommandLine(t *testing.T) {
	h := newHarness(t)
	_, res := h.initSession(laptopAddr)
	if !slices.Contains(res.Args, "--tailnet") {
		t.Fatalf("the shim was not started in tailnet mode: %q", res.Args)
	}
	for _, a := range res.Args {
		if strings.Contains(a, "owner@example.com") || strings.Contains(a, "laptop") {
			t.Fatalf("the caller is on the shim's command line: %q", res.Args)
		}
	}
}

func TestEmptyClientNameRefused(t *testing.T) {
	h := newHarness(t)
	for _, name := range []string{`""`, `"   "`, `"\u0007"`} {
		w := h.do("POST", laptopAddr, "", strings.Replace(initialize, `"Claude Code"`, name, 1))
		if w.Code != http.StatusBadRequest || !strings.Contains(w.Body.String(), "sent no name") {
			t.Fatalf("clientInfo.name %s answered %d %q", name, w.Code, w.Body.String())
		}
	}
	if n := len(h.relay.sessions); n != 0 {
		t.Fatalf("%d sessions after refusals", n)
	}
}

func TestLongClientNameCapped(t *testing.T) {
	h := newHarness(t)
	long := strings.Repeat("é", maxClientChars+10)
	w := h.do("POST", laptopAddr, "", strings.Replace(initialize, "Claude Code", long, 1))
	if w.Code != http.StatusOK {
		t.Fatalf("a long clientInfo.name answered %d", w.Code)
	}
	var c struct {
		Client string `json:"client"`
	}
	if err := json.Unmarshal(h.result(w).Caller, &c); err != nil {
		t.Fatal(err)
	}
	if c.Client != strings.Repeat("é", maxClientChars) {
		t.Fatalf("client kept %d characters", len([]rune(c.Client)))
	}
}

// waitGone waits for the session to leave the relay's table.
func waitGone(t *testing.T, h *harness, id string) {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for h.session(id) != nil {
		if time.Now().After(deadline) {
			t.Fatal("the session is still open")
		}
		time.Sleep(10 * time.Millisecond)
	}
}

func TestIdleSessionEnds(t *testing.T) {
	h := newHarness(t)
	h.relay.idle = 200 * time.Millisecond
	id, _ := h.initSession(laptopAddr)
	s := h.session(id)
	waitExit(t, s)
	waitGone(t, h, id)
	if w := h.do("POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"ping"}`); w.Code != http.StatusNotFound {
		t.Fatalf("an idle session that ended got %d", w.Code)
	}
}

func TestActivityKeepsSession(t *testing.T) {
	h := newHarness(t)
	h.relay.idle = 400 * time.Millisecond
	id, _ := h.initSession(laptopAddr)
	for i := 0; i < 4; i++ {
		time.Sleep(200 * time.Millisecond)
		w := h.do("POST", laptopAddr, id, fmt.Sprintf(`{"jsonrpc":"2.0","id":%d,"method":"ping"}`, i+2))
		if w.Code != http.StatusOK {
			t.Fatalf("request %d to a busy session got %d", i, w.Code)
		}
	}
}

func TestPendingRequestKeepsSession(t *testing.T) {
	h := newHarness(t)
	h.relay.idle = 200 * time.Millisecond
	id, _ := h.initSession(laptopAddr)
	s := h.session(id)
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() {
		h.doCtx(ctx, "POST", laptopAddr, id, `{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"silent"}}`)
		close(done)
	}()
	time.Sleep(600 * time.Millisecond)
	if h.session(id) == nil {
		t.Fatal("a session with a request in flight ended as idle")
	}
	// Once the client gives up on its request, the session is idle again.
	cancel()
	<-done
	waitExit(t, s)
	waitGone(t, h, id)
}
