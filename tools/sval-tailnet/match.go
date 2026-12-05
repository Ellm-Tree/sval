// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"slices"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/tailcfg"
)

// Match reports whether the caller WhoIs describes may connect (spec §4, §9).
// owner is the user who logged this node in, and zero until it is known.
func Match(allowed []Entry, who *apitype.WhoIsResponse, owner tailcfg.UserID) bool {
	if who == nil || who.Node == nil {
		return false
	}
	n := who.Node
	for _, e := range allowed {
		switch e.Kind {
		case KindOwner:
			if ownedBy(n, owner) {
				return true
			}
		case KindDevice:
			if n.StableID == e.ID {
				return true
			}
		case KindTag:
			if slices.Contains(n.Tags, e.Tag) {
				return true
			}
		case KindUser:
			// Every tagged node shares one UserProfile, so a user entry
			// covers untagged nodes alone, and a tagged node is let in by a
			// device or tag entry.
			if !n.IsTagged() && who.UserProfile != nil && who.UserProfile.LoginName == e.Login {
				return true
			}
		}
	}
	return false
}

// ownedBy reports whether n is one of owner's own devices, which an owner
// entry covers. A tagged node's User is whoever created it, which is not the
// identity it runs as, and a node shared in carries Sharer, so neither is.
// owner is zero until it is known, and owns nothing then.
func ownedBy(n *tailcfg.Node, owner tailcfg.UserID) bool {
	return owner != 0 && !n.IsTagged() && n.Sharer == 0 && n.User == owner
}
