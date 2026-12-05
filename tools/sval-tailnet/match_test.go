// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"testing"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/tailcfg"
)

const owner tailcfg.UserID = 7

func caller(user tailcfg.UserID, login, name string, tags ...string) *apitype.WhoIsResponse {
	return &apitype.WhoIsResponse{
		Node:        &tailcfg.Node{User: user, ComputedName: name, Tags: tags},
		UserProfile: &tailcfg.UserProfile{ID: user, LoginName: login},
	}
}

func TestMatchOwner(t *testing.T) {
	allowed := []Entry{{Kind: KindOwner}}
	if !Match(allowed, caller(owner, "owner@example.com", "laptop"), owner) {
		t.Fatal("the owner's untagged device was refused")
	}
	if Match(allowed, caller(8, "other@example.com", "theirs"), owner) {
		t.Fatal("another user's device matched the owner entry")
	}
	shared := caller(owner, "owner@example.com", "laptop.other.ts.net")
	shared.Node.Sharer = 9
	if Match(allowed, shared, owner) {
		t.Fatal("a shared-in device matched the owner entry")
	}
	if Match(allowed, caller(owner, "owner@example.com", "laptop"), 0) {
		t.Fatal("the owner entry matched before the owner is known")
	}
}

func TestMatchTaggedNotOwner(t *testing.T) {
	allowed := []Entry{{Kind: KindOwner}}
	if Match(allowed, caller(owner, "tagged-devices", "server", "tag:agents"), owner) {
		t.Fatal("a tagged device matched the owner entry")
	}
}

func TestMatchTag(t *testing.T) {
	allowed := []Entry{{Kind: KindTag, Tag: "tag:agents"}}
	if !Match(allowed, caller(3, "tagged-devices", "server", "tag:prod", "tag:agents"), owner) {
		t.Fatal("a device carrying the tag was refused")
	}
	if Match(allowed, caller(3, "tagged-devices", "server", "tag:prod"), owner) {
		t.Fatal("a device without the tag matched")
	}
	if Match(allowed, caller(owner, "owner@example.com", "laptop"), owner) {
		t.Fatal("an untagged device matched a tag entry")
	}
}

func device(id tailcfg.StableNodeID, who *apitype.WhoIsResponse) *apitype.WhoIsResponse {
	who.Node.StableID = id
	return who
}

func TestMatchDeviceByID(t *testing.T) {
	allowed := []Entry{{Kind: KindDevice, Name: "devbox", ID: "nDevbox"}}
	if !Match(allowed, device("nDevbox", caller(3, "tagged-devices", "devbox", "tag:prod")), owner) {
		t.Fatal("the named tagged device was refused")
	}
	if !Match(allowed, device("nDevbox", caller(8, "other@example.com", "renamed")), owner) {
		t.Fatal("the device was refused after a rename")
	}
	if Match(allowed, device("nOther", caller(owner, "owner@example.com", "devbox2")), owner) {
		t.Fatal("another device matched a device entry")
	}
}

func TestMatchDeviceRenamedOther(t *testing.T) {
	allowed := []Entry{{Kind: KindDevice, Name: "devbox", ID: "nDevbox"}}
	if Match(allowed, device("nNewcomer", caller(8, "other@example.com", "devbox")), owner) {
		t.Fatal("a different device carrying the entry's name matched")
	}
}

func TestMatchUser(t *testing.T) {
	allowed := []Entry{{Kind: KindUser, Login: "friend@example.com"}}
	if !Match(allowed, caller(8, "friend@example.com", "theirs"), owner) {
		t.Fatal("the named user's device was refused")
	}
	if Match(allowed, caller(8, "Friend@example.com", "theirs"), owner) {
		t.Fatal("a login differing in case matched")
	}
	if Match(allowed, caller(owner, "owner@example.com", "laptop"), owner) {
		t.Fatal("the owner matched a user entry for someone else")
	}
}

func TestMatchEmptyAllowsNobody(t *testing.T) {
	if Match(nil, caller(owner, "owner@example.com", "laptop"), owner) {
		t.Fatal("an empty list let the owner in")
	}
	if Match([]Entry{{Kind: KindOwner}}, nil, owner) {
		t.Fatal("a missing WhoIs answer matched")
	}
}

func TestMatchUserNotTagged(t *testing.T) {
	// Every tagged device's UserProfile is the shared tagged-devices one, so
	// a user entry naming it would let every tagged device in.
	allowed := []Entry{{Kind: KindUser, Login: "tagged-devices"}}
	if Match(allowed, caller(3, "tagged-devices", "server", "tag:agents"), owner) {
		t.Fatal("a tagged device matched a user entry")
	}
}

func TestMatchTagKeepsCase(t *testing.T) {
	// tailcfg.CheckTag accepts capitals, so a tag entry spells its tag as
	// the node carries it.
	allowed := []Entry{{Kind: KindTag, Tag: "tag:CI"}}
	if !Match(allowed, caller(3, "tagged-devices", "runner", "tag:CI"), owner) {
		t.Fatal("a device carrying tag:CI was refused")
	}
}
