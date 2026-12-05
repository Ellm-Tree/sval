//go:build capture

// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/netip"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
	"testing"

	"tailscale.com/util/dnsname"
)

// kept are the JSON fields the helper and the replay read; the scrub drops
// every other one. The children of Peer, User and header are keyed by
// value, so each key is kept and its value filtered.
var kept = map[string]bool{}

func init() {
	for _, k := range strings.Fields(`t_ms kind notify status whois http nodeKey addr took_ms error response
		remote request method path header body events Node UserProfile State BrowseToURL LoginFinished
		SelfChange PeersChanged PeersRemoved BackendState AuthURL Self Peer User ID NodeID PublicKey Key
		HostName DNSName UserID AltSharerUserID Sharer TailscaleIPs Addresses Tags StableID Name
		ComputedName ComputedNameWithHost LoginName DisplayName`) {
		kept[k] = true
	}
}

var keyText = regexp.MustCompile(`\b(nodekey|mkey|discokey):[0-9a-f]{64}\b`)

// stand holds the stand-in each real value was given, so one value gets
// one stand-in across every file of a capture.
type stand map[string]string

func (s stand) get(kind, real string, make func(n int) string) string {
	k := kind + "\x00" + real
	if v, ok := s[k]; ok {
		return v
	}
	n := 1
	for k2 := range s {
		if strings.HasPrefix(k2, kind+"\x00") {
			n++
		}
	}
	s[k] = make(n)
	return s[k]
}

func (s stand) user(id string) string {
	return s.get("user", id, func(n int) string { return fmt.Sprint(n) })
}

func (s stand) host(real string) string {
	l := dnsname.SanitizeHostname(real)
	if l == captureHost || l == "" {
		return l
	}
	base, sval := strings.CutSuffix(l, "-sval")
	return s.get("host", base, func(n int) string { return fmt.Sprintf("device-%d", n) }) + map[bool]string{true: "-sval"}[sval]
}

func (s stand) addr(a netip.Addr) netip.Addr {
	switch a = a.Unmap(); {
	case a.IsLoopback() || a.IsUnspecified():
		return a
	case allowedPrefixes[0].Contains(a):
		return netip.MustParseAddr(s.get("v4", a.String(), func(n int) string { return fmt.Sprintf("100.64.%d.%d", n>>8, n&255) }))
	case allowedPrefixes[1].Contains(a):
		return netip.MustParseAddr(s.get("v6", a.String(), func(n int) string { return fmt.Sprintf("fd7a:115c:a1e0::%x", n) }))
	}
	return netip.MustParseAddr(s.get("ip", a.String(), func(n int) string { return fmt.Sprintf("192.0.2.%d", min(n, 254)) }))
}

// text gives a string's stand-in: an address, endpoint or prefix whole, and
// any key, sign-in link, email, ts.net name or address inside it.
func (s stand) text(v string) string {
	if a, err := netip.ParseAddr(v); err == nil {
		return s.addr(a).String()
	} else if ap, err := netip.ParseAddrPort(v); err == nil {
		return netip.AddrPortFrom(s.addr(ap.Addr()), ap.Port()).String()
	} else if p, err := netip.ParsePrefix(v); err == nil {
		a := s.addr(p.Addr())
		return netip.PrefixFrom(a, min(p.Bits(), a.BitLen())).String()
	}
	v = keyText.ReplaceAllStringFunc(v, func(m string) string {
		return s.get("key", m, func(n int) string { return fmt.Sprintf("%s:%064x", strings.Split(m, ":")[0], n) })
	})
	v = regexp.MustCompile(`https://login\.tailscale\.com/a/\w+`).ReplaceAllString(v, redactedURL)
	v = emailLike.ReplaceAllStringFunc(v, func(m string) string {
		return fmt.Sprintf("user%s@example.com", s.get("login", strings.ToLower(m), func(int) string { return s.user("login:" + m) }))
	})
	v = tsNetName.ReplaceAllStringFunc(v, func(m string) string {
		labels := strings.Split(m, ".")
		for i := range labels[:len(labels)-3] {
			labels[i] = s.host(labels[i])
		}
		return strings.Join(append(labels[:len(labels)-3], "example-tailnet.ts.net"), ".")
	})
	for _, re := range []*regexp.Regexp{ipv4Like, ipv6Like} {
		v = re.ReplaceAllStringFunc(v, func(m string) string {
			if a, err := netip.ParseAddr(m); err == nil {
				return s.addr(a).String()
			}
			return m
		})
	}
	return v
}

// profiles binds each profile's login to its user, so the login reads as
// the same user wherever free text holds it.
func (s stand) profiles(v any) {
	switch v := v.(type) {
	case map[string]any:
		if login, ok := v["LoginName"].(string); ok && v["ID"] != nil {
			s["login\x00"+strings.ToLower(login)] = s.user(fmt.Sprint(v["ID"]))
		}
		for _, vv := range v {
			s.profiles(vv)
		}
	case []any:
		for _, vv := range v {
			s.profiles(vv)
		}
	}
}

// walk gives the tree with only kept fields, every string through text,
// user and node ids renumbered, and each profile named for its user.
func (s stand) walk(v any, key string) any {
	switch v := v.(type) {
	case map[string]any:
		out := map[string]any{}
		_, profile := v["LoginName"]
		for k, vv := range v {
			switch {
			case key == "Peer" || key == "header":
				out[s.text(k)] = s.walk(vv, "")
			case key == "User":
				out[s.user(k)] = s.walk(vv, "")
			case !kept[k]:
			case profile && k == "ID":
				out[k] = json.Number(s.user(fmt.Sprint(vv)))
			case profile && k == "LoginName" && vv != "tagged-devices":
				out[k] = fmt.Sprintf("user%s@example.com", s.user(fmt.Sprint(v["ID"])))
			case profile && k == "DisplayName" && vv != "Tagged Devices":
				out[k] = "User " + s.user(fmt.Sprint(v["ID"]))
			default:
				out[k] = s.walk(vv, k)
			}
		}
		return out
	case []any:
		for i := range v {
			v[i] = s.walk(v[i], key)
		}
		return v
	case json.Number:
		switch key {
		case "UserID", "User", "Sharer", "AltSharerUserID":
			return json.Number(s.user(v.String()))
		case "ID", "NodeID", "PeersRemoved":
			return json.Number(s.get("node", v.String(), func(n int) string { return fmt.Sprint(n) }))
		}
	case string:
		switch key {
		case "HostName":
			return s.host(v)
		case "ComputedNameWithHost":
			name, host, ok := strings.Cut(v, " (")
			name = s.walk(name, "ComputedName").(string)
			if ok {
				name += " (" + s.host(strings.TrimSuffix(host, ")")) + ")"
			}
			return name
		case "ComputedName":
			if !strings.Contains(v, ".") {
				return s.host(v)
			}
		case "ID", "StableID":
			return s.get("stable", v, func(n int) string { return fmt.Sprintf("n%011dCNTRL", n) })
		}
		return s.text(v)
	}
	return v
}

// trim cuts a scrubbed capture to a sample: one of the owner's other devices, one
// other user's and one shared-in node; a status only where the helper's
// view changes; a peer's WhoIs only where its answer changes; and only the
// messages the helper acts on.
func trim(recs []any, owner string) []any {
	keep, ids, class := map[string]bool{}, map[string]bool{}, map[string]bool{}
	for _, r := range recs {
		w, _ := r.(map[string]any)["whois"].(map[string]any)
		n, _ := dig(w, "response", "Node").(map[string]any)
		if n == nil || w["nodeKey"] == nil || keep[w["nodeKey"].(string)] {
			continue
		}
		c := map[bool]string{true: "mine", false: "theirs"}[fmt.Sprint(n["User"]) == owner]
		if strings.Contains(fmt.Sprint(n["ComputedName"]), ".") {
			c = "shared"
		}
		if !class[c] {
			class[c], keep[w["nodeKey"].(string)], ids[fmt.Sprint(n["ID"])] = true, true, true
		}
	}
	var out []any
	seen := map[string]bool{}
	for i, r := range recs {
		rec := r.(map[string]any)
		if n, ok := rec["notify"].(map[string]any); ok {
			n["PeersChanged"] = filter(n["PeersChanged"], func(p any) bool { return keep[fmt.Sprint(p.(map[string]any)["Key"])] })
			n["PeersRemoved"] = filter(n["PeersRemoved"], func(id any) bool { return ids[fmt.Sprint(id)] })
			if i > 0 && n["State"] == nil && n["BrowseToURL"] == nil && n["LoginFinished"] == nil && n["SelfChange"] == nil && n["PeersChanged"] == nil && n["PeersRemoved"] == nil {
				continue
			}
		}
		if st, ok := rec["status"].(map[string]any); ok && st["BackendState"] != nil {
			peers, _ := st["Peer"].(map[string]any)
			for k := range peers {
				if !keep[k] {
					delete(peers, k)
				}
			}
			if view, _ := json.Marshal([]any{st["BackendState"], st["AuthURL"], st["Self"], peers}); seen[string(view)] {
				continue
			} else {
				seen[string(view)] = true
			}
		}
		if w, ok := rec["whois"].(map[string]any); ok && w["nodeKey"] != nil {
			answer, _ := json.Marshal([]any{w["nodeKey"], w["error"], w["response"]})
			if !keep[w["nodeKey"].(string)] || seen[string(answer)] {
				continue
			}
			seen[string(answer)] = true
		}
		out = append(out, rec)
	}
	return out
}

func dig(v any, path ...string) any {
	for _, p := range path {
		m, _ := v.(map[string]any)
		v = m[p]
	}
	return v
}

func filter(v any, ok func(any) bool) any {
	list, _ := v.([]any)
	var out []any
	for _, e := range list {
		if ok(e) {
			out = append(out, e)
		}
	}
	if out == nil {
		return nil
	}
	return out
}

// TestScrub writes each raw capture in -in to -out as a fixture: trimmed,
// with only the fields the helper reads, and every personal value a
// stand-in. The guard test is the check on what it writes, and it runs
// here before anything is written.
func TestScrub(t *testing.T) {
	version, err := tailscaleVersion()
	if err != nil {
		t.Fatal(err)
	}
	files, _ := filepath.Glob(filepath.Join(*flagIn, "*.json"))
	s := stand{}
	for _, f := range files {
		if strings.HasSuffix(f, "-status.json") {
			continue
		}
		data, err := os.ReadFile(f)
		if err != nil {
			t.Fatal(err)
		}
		var raw map[string]any
		dec := json.NewDecoder(bytes.NewReader(data))
		dec.UseNumber()
		if err := dec.Decode(&raw); err != nil {
			t.Fatal(err)
		}
		owner := ""
		for _, r := range raw["records"].([]any) {
			if id := dig(r, "status", "Self", "UserID"); owner == "" && id != nil && fmt.Sprint(id) != "0" {
				owner = fmt.Sprint(id)
			}
		}
		s.user(owner) // The owner is always user1.
		s.profiles(raw)
		raw["records"] = trim(s.walk(raw["records"], "").([]any), s.user(owner))
		clean, _ := json.Marshal(raw)
		var fx fixture
		if err := json.Unmarshal(clean, &fx); err != nil {
			t.Fatalf("%s: %v", f, err)
		}
		out, err := marshalFixture(&fx)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := parseFixture(out, version); err != nil {
			t.Fatalf("%s: %v", f, err)
		}
		if bad := unscrubbed(out); len(bad) > 0 || foreignURLs(&fx) > 0 {
			t.Fatalf("%s: the scrub left %v and %d foreign URLs", f, slices.Compact(bad), foreignURLs(&fx))
		}
		dest := filepath.Join(*flagOut, fx.Scenario+".json")
		if err := os.WriteFile(dest, out, 0o644); err != nil {
			t.Fatal(err)
		}
		fmt.Printf("wrote %s, %d records\n", dest, len(fx.Records))
	}
}
