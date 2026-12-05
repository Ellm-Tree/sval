// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"encoding/json"
	"sync"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/tailcfg"
)

// The states status.json reports, which SvalTailnet.status() reads.
const (
	StateOff        = "off"
	StateStarting   = "starting"
	StateNeedsLogin = "needs_login"
	StateRunning    = "running"
	StateFailed     = "failed"
)

// Status is what status.json holds. Login is the login of the Tailscale
// account the node is signed in as, which Settings names as the owner's.
type Status struct {
	State   string `json:"state"`
	AuthURL string `json:"authURL,omitempty"`
	DNSName string `json:"dnsName,omitempty"`
	Login   string `json:"login,omitempty"`
	Peers   []Peer `json:"peers,omitempty"`
}

// Peer is a device on the tailnet, for Settings to offer as a device, a tag
// or a person. User is empty for a tagged device, which runs as its tags and
// no person. UserName is the person's display name, when they have one.
// Owner says whether an owner entry covers the device (ownedBy).
type Peer struct {
	Name     string               `json:"name"`
	ID       tailcfg.StableNodeID `json:"id"`
	Tags     []string             `json:"tags"`
	User     string               `json:"user"`
	UserName string               `json:"userName,omitempty"`
	Owner    bool                 `json:"owner"`
}

// peersOf describes each device as Match sees it, so the name and id
// Settings stores are the ones a device entry is matched on, and a device
// reads as the owner's exactly where the owner entry matches it.
func peersOf(whos []*apitype.WhoIsResponse, owner tailcfg.UserID) []Peer {
	peers := make([]Peer, 0, len(whos))
	for _, who := range whos {
		n := who.Node
		p := Peer{
			Name:  n.ComputedName,
			ID:    n.StableID,
			Tags:  append([]string{}, n.Tags...),
			Owner: ownedBy(n, owner),
		}
		if !n.IsTagged() && who.UserProfile != nil {
			p.User = who.UserProfile.LoginName
			p.UserName = who.UserProfile.DisplayName
		}
		peers = append(peers, p)
	}
	return peers
}

// selfLogin is the login of the user who signed the node in, or "" when
// the status names none.
func selfLogin(st *ipnstate.Status) string {
	if st.Self == nil {
		return ""
	}
	return st.User[st.Self.UserID].LoginName
}

// StatusFile writes status.json whole through a rename, so Sval never reads
// half a file. The mutex keeps writes from the IPN bus watcher and from main
// in the order they were made.
type StatusFile struct {
	mu   sync.Mutex
	path string
}

func (f *StatusFile) Write(s Status) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	data, err := json.Marshal(s)
	if err != nil {
		return err
	}
	return writeAtomic(f.path, data)
}
