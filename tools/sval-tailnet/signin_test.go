// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
	"tailscale.com/types/key"
)

// fakeNode stands in for a node signing in on a tailnet of peers: each
// message on its bus is sent after its delay, and each WhoIs takes whoIsTook.
type fakeNode struct {
	bus       chan ipn.Notify
	self      *ipnstate.PeerStatus
	peers     map[key.NodePublic]*ipnstate.PeerStatus
	whoIsTook time.Duration
}

func (f *fakeNode) watch(ctx context.Context, _ ipn.NotifyWatchOpt) (busWatcher, error) {
	return fakeBus{ctx, f.bus}, nil
}

type fakeBus struct {
	ctx context.Context
	bus chan ipn.Notify
}

func (b fakeBus) Next() (ipn.Notify, error) {
	select {
	case msg := <-b.bus:
		return msg, nil
	case <-b.ctx.Done():
		return ipn.Notify{}, b.ctx.Err()
	}
}

func (fakeBus) Close() error { return nil }

func (f *fakeNode) Status(ctx context.Context) (*ipnstate.Status, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	return &ipnstate.Status{
		Self: f.self,
		Peer: f.peers,
		User: map[tailcfg.UserID]tailcfg.UserProfile{owner: {LoginName: "owner@example.com"}},
	}, nil
}

func (f *fakeNode) WhoIsNodeKey(ctx context.Context, k key.NodePublic) (*apitype.WhoIsResponse, error) {
	select {
	case <-time.After(f.whoIsTook):
	case <-ctx.Done():
		return nil, ctx.Err()
	}
	p := f.peers[k]
	return caller(owner, "owner@example.com", p.HostName), nil
}

func statePtr(s ipn.State) *ipn.State { return &s }

// newFakeNode is a node on a tailnet of n peers.
func newFakeNode(n int, whoIsTook time.Duration) *fakeNode {
	f := &fakeNode{
		bus:       make(chan ipn.Notify, 8),
		self:      &ipnstate.PeerStatus{UserID: owner},
		peers:     map[key.NodePublic]*ipnstate.PeerStatus{},
		whoIsTook: whoIsTook,
	}
	for i := 0; i < n; i++ {
		k := key.NewNode().Public()
		f.peers[k] = &ipnstate.PeerStatus{HostName: "peer"}
	}
	return f
}

// readStatus is status.json as Sval reads it, or the zero Status.
func readSignIn(t *testing.T, path string) Status {
	t.Helper()
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return Status{}
	}
	if err != nil {
		t.Fatal(err)
	}
	var s Status
	if err := json.Unmarshal(data, &s); err != nil {
		t.Fatal(err)
	}
	return s
}

// waitForStatus waits for status.json to match, and gives how long it took.
func waitForStatus(t *testing.T, path string, within time.Duration, ok func(Status) bool) time.Duration {
	t.Helper()
	start := time.Now()
	for time.Since(start) < within {
		if ok(readSignIn(t, path)) {
			return time.Since(start)
		}
		time.Sleep(10 * time.Millisecond)
	}
	t.Fatalf("status.json never matched within %v: %+v", within, readSignIn(t, path))
	return 0
}

// The node reports signed in as soon as Tailscale has authorized it and
// given it its name, before its connections are live and before each peer
// is looked up.
func TestSignedInIsReportedOnceTheNodeIsAuthorized(t *testing.T) {
	path := filepath.Join(t.TempDir(), "status.json")
	n := &node{status: &StatusFile{path: path}}
	f := newFakeNode(25, 100*time.Millisecond)
	runBus(t, n, f)

	f.bus <- ipn.Notify{State: statePtr(ipn.NeedsLogin), BrowseToURL: ptrTo("https://login.example/a/1")}
	waitForStatus(t, path, 5*time.Second, func(s Status) bool { return s.State == StateNeedsLogin })

	// Authorized: the node has its name, and its connections come up later.
	f.self = &ipnstate.PeerStatus{UserID: owner, DNSName: "box-sval.example.ts.net."}
	f.bus <- ipn.Notify{State: statePtr(ipn.Starting)}
	took := waitForStatus(t, path, 10*time.Second, func(s Status) bool {
		return s.State == StateRunning && s.DNSName != ""
	})
	t.Logf("signed in reported %v after Tailscale authorized the node", took)
	if took > time.Second {
		t.Fatalf("signed in took %v", took)
	}
	peers := waitForStatus(t, path, 10*time.Second, func(s Status) bool { return len(s.Peers) == 25 })
	t.Logf("peers reported %v after that", peers)

	f.bus <- ipn.Notify{State: statePtr(ipn.Running)}
	waitForStatus(t, path, 10*time.Second, func(s Status) bool { return s.State == StateRunning && len(s.Peers) == 25 })
}

func ptrTo(s string) *string { return &s }
