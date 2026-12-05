// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"path/filepath"
	"slices"
	"strings"
	"testing"
	"time"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
)

// The tests here replay what a real tailnet said. They assert only what
// the recordings show.

// until is the fixture cut just before the first message match accepts, so
// a fast-forwarded replay ends with the node as it stood then.
func until(t *testing.T, fx *fixture, match func(ipn.Notify) bool) *fixture {
	t.Helper()
	for i, r := range fx.Records {
		if r.Kind == kindNotify && match(*r.Notify) {
			cut := *fx
			cut.Records = fx.Records[:i]
			return &cut
		}
	}
	t.Fatalf("%s has no such message", fx.Scenario)
	return nil
}

func stateIs(s ipn.State) func(ipn.Notify) bool {
	return func(m ipn.Notify) bool { return m.State != nil && *m.State == s }
}

// replayStatus runs the helper's watch over the fixture, fast-forwarded,
// and gives the path of its status.json.
func replayStatus(t *testing.T, fx *fixture) string {
	t.Helper()
	path := filepath.Join(t.TempDir(), "status.json")
	runBus(t, &node{status: &StatusFile{path: path}}, newReplayNode(fx))
	return path
}

func signedInAsOwner(s Status) bool {
	return s.State == StateRunning && s.Login == "user1@example.com" && s.DNSName == "sval-capture.example-tailnet.ts.net"
}

// A fresh sign-in asks for a login with the sign-in link, then reports
// signed in, with the login and name, before the node reaches Running.
func TestRealSignInIsReportedBeforeRunning(t *testing.T) {
	fx := loadFixture(t, "signin-fresh")
	path := replayStatus(t, until(t, fx, func(m ipn.Notify) bool { return m.LoginFinished != nil }))
	waitForStatus(t, path, 5*time.Second, func(s Status) bool {
		return s.State == StateNeedsLogin && s.AuthURL == redactedURL
	})
	path = replayStatus(t, until(t, fx, stateIs(ipn.Running)))
	waitForStatus(t, path, 5*time.Second, signedInAsOwner)
}

// Tailscale sends the authorized node's SelfChange before the Starting
// state, and the node already has its name then, so the helper reports
// signed in on it.
func TestRealSignInIsReportedOnSelfChange(t *testing.T) {
	fx := loadFixture(t, "signin-fresh")
	path := replayStatus(t, until(t, fx, stateIs(ipn.Starting)))
	waitForStatus(t, path, 5*time.Second, signedInAsOwner)
}

// A node with saved state signs in without asking for a login.
func TestRealRestartSkipsSignIn(t *testing.T) {
	fx := loadFixture(t, "restart")
	for _, r := range fx.Records {
		if r.Kind == kindNotify && (r.Notify.BrowseToURL != nil || r.Notify.State != nil && *r.Notify.State == ipn.NeedsLogin) {
			t.Fatal("the restart recording asked for a login")
		}
	}
	path := filepath.Join(t.TempDir(), "status.json")
	runBus(t, &node{status: &StatusFile{path: path}}, newReplayNode(fx))
	var seen []string
	deadline := time.Now().Add(5 * time.Second)
	for {
		s := readSignIn(t, path)
		if s.State != "" && !slices.Contains(seen, s.State) {
			seen = append(seen, s.State)
		}
		if signedInAsOwner(s) {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("never signed in: %+v", s)
		}
		time.Sleep(5 * time.Millisecond)
	}
	if slices.Contains(seen, StateNeedsLogin) {
		t.Fatalf("a restart reported %v", seen)
	}
}

// The peers list names every peer, marks the owner's own devices and no
// one else's, and the allowed list matches each kind of caller.
func TestRealPeersAndMatching(t *testing.T) {
	fx := loadFixture(t, "peers")
	path := replayStatus(t, fx)
	s := waitForStatus2(t, path, func(s Status) bool { return signedInAsOwner(s) && len(s.Peers) == 3 })
	owned := 0
	for _, p := range s.Peers {
		if p.Owner != (p.User == "user1@example.com") {
			t.Errorf("peer %+v: owner %v", p, p.Owner)
		}
		if len(p.Tags) == 0 && p.User == "" {
			t.Errorf("untagged peer %s has no person", p.Name)
		}
		if len(p.Tags) > 0 && p.User != "" {
			t.Errorf("tagged peer %s names a person", p.Name)
		}
		if p.Owner {
			owned++
		}
	}
	if owned == 0 || owned == len(s.Peers) {
		t.Fatalf("%d of %d peers are the owner's", owned, len(s.Peers))
	}

	var mine, theirs, shared *apitype.WhoIsResponse
	for _, r := range fx.Records {
		w := r.WhoIs
		if w == nil || w.Response == nil {
			continue
		}
		n := w.Response.Node
		switch {
		case n.User == 1 && mine == nil:
			mine = w.Response
		case n.User != 1 && strings.Contains(n.ComputedName, ".") && shared == nil:
			shared = w.Response
		case n.User != 1 && theirs == nil:
			theirs = w.Response
		}
	}
	if mine == nil || theirs == nil || shared == nil {
		t.Fatal("the recording lacks an owner's, another user's or a shared-in device")
	}
	ownerOnly := []Entry{{Kind: KindOwner}}
	if !Match(ownerOnly, mine, 1) || Match(ownerOnly, theirs, 1) || Match(ownerOnly, shared, 1) {
		t.Fatal("the owner entry matched the wrong devices")
	}
	other := []Entry{{Kind: KindUser, Login: theirs.UserProfile.LoginName}}
	if !Match(other, theirs, 1) || Match(other, mine, 1) {
		t.Fatal("a user entry matched the wrong devices")
	}
	device := []Entry{{Kind: KindDevice, Name: theirs.Node.ComputedName, ID: theirs.Node.StableID}}
	if !Match(device, theirs, 1) || Match(device, mine, 1) {
		t.Fatal("a device entry matched the wrong devices")
	}
}

// waitForStatus2 is waitForStatus that gives the status it matched.
func waitForStatus2(t *testing.T, path string, ok func(Status) bool) Status {
	t.Helper()
	var got Status
	waitForStatus(t, path, 5*time.Second, func(s Status) bool {
		got = s
		return ok(s)
	})
	return got
}

// Claude Code's real sequence goes through the relay: a discovery probe it
// recovers from, initialize, the notification, a GET the relay refuses,
// the tool list and the echo call. It never sends DELETE, so the session
// lives until it is idle.
func TestRealRelaySession(t *testing.T) {
	fx := loadFixture(t, "relay")
	c := newReplayClient(t, fx, []Entry{{Kind: KindOwner}})
	c.relay.idle = 500 * time.Millisecond
	if n := c.run(); n != 6 {
		t.Fatalf("replayed %d exchanges", n)
	}
	for _, r := range fx.Records {
		if r.HTTP != nil && r.HTTP.Request.Method == "DELETE" {
			t.Fatal("the recording holds a DELETE")
		}
	}
	if len(c.sessions) != 1 {
		t.Fatalf("%d sessions opened", len(c.sessions))
	}
	var live string
	for _, id := range c.sessions {
		live = id
	}
	c.relay.mu.Lock()
	s := c.relay.sessions[live]
	c.relay.mu.Unlock()
	if s == nil {
		t.Fatal("the session ended with no DELETE and before it was idle")
	}
	waitExit(t, s)
}

// Logging out reports the node signed out.
func TestRealLogoutReportsSignedOut(t *testing.T) {
	fx := loadFixture(t, "logout")
	path := replayStatus(t, fx)
	waitForStatus(t, path, 5*time.Second, func(s Status) bool {
		return s.State == StateNeedsLogin && s.DNSName == "" && s.Login == "" && len(s.Peers) == 0
	})
}
