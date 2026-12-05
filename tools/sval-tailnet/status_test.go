// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"encoding/json"
	"testing"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
)

func TestStatusListsPeers(t *testing.T) {
	theirs := caller(8, "other@example.com", "desk")
	theirs.UserProfile.DisplayName = "Other Person"
	shared := caller(owner, "owner@example.com", "laptop.other.ts.net")
	shared.Node.Sharer = 9
	peers := peersOf([]*apitype.WhoIsResponse{
		device("nLaptop", caller(owner, "owner@example.com", "laptop")),
		device("nServer", caller(3, "tagged-devices", "server", "tag:agents")),
		device("nDesk", theirs),
		device("nShared", shared),
	}, owner)
	data, err := json.Marshal(Status{State: StateRunning, Peers: peers})
	if err != nil {
		t.Fatal(err)
	}
	want := `{"state":"running","peers":[` +
		`{"name":"laptop","id":"nLaptop","tags":[],"user":"owner@example.com","owner":true},` +
		`{"name":"server","id":"nServer","tags":["tag:agents"],"user":"","owner":false},` +
		`{"name":"desk","id":"nDesk","tags":[],"user":"other@example.com","userName":"Other Person","owner":false},` +
		`{"name":"laptop.other.ts.net","id":"nShared","tags":[],"user":"owner@example.com","owner":false}]}`
	if string(data) != want {
		t.Fatalf("got  %s\nwant %s", data, want)
	}
}

func TestStatusNamesTheSignedInLogin(t *testing.T) {
	st := &ipnstate.Status{
		Self: &ipnstate.PeerStatus{UserID: owner},
		User: map[tailcfg.UserID]tailcfg.UserProfile{
			owner: {LoginName: "owner@example.com"},
			8:     {LoginName: "other@example.com"},
		},
	}
	if got := selfLogin(st); got != "owner@example.com" {
		t.Fatalf("selfLogin = %q", got)
	}
	if got := selfLogin(&ipnstate.Status{}); got != "" {
		t.Fatalf("selfLogin with no self = %q", got)
	}
	data, err := json.Marshal(Status{State: StateRunning, Login: selfLogin(st)})
	if err != nil {
		t.Fatal(err)
	}
	if want := `{"state":"running","login":"owner@example.com"}`; string(data) != want {
		t.Fatalf("got  %s\nwant %s", data, want)
	}
}
