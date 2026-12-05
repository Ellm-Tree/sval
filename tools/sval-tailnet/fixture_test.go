// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"fmt"
	"net/netip"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"tailscale.com/client/tailscale/apitype"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/types/key"
)

// fixtureDir holds the scrubbed recordings the replay tests run against.
const fixtureDir = "testdata/tailnet"

// fixture is one recorded scenario, in order. Tailscale is the tailscale.com
// version that recorded it, since the records are its own types as
// encoding/json writes them.
type fixture struct {
	Tailscale string   `json:"tailscale"`
	Scenario  string   `json:"scenario"`
	Records   []record `json:"records"`
}

// record is one thing the node or a client said. TMS is milliseconds since
// the capture started, and Kind names the one payload field that is set.
type record struct {
	TMS    int64            `json:"t_ms"`
	Kind   string           `json:"kind"`
	Notify *ipn.Notify      `json:"notify,omitempty"`
	Status *ipnstate.Status `json:"status,omitempty"`
	WhoIs  *whoisRecord     `json:"whois,omitempty"`
	HTTP   *exchange        `json:"http,omitempty"`
}

const (
	kindNotify = "notify"
	kindStatus = "status"
	kindWhoIs  = "whois"
	kindHTTP   = "http"
)

// whoisRecord is one WhoIs answer: by node key for a peer in a status, or
// by remote address for a relay request.
type whoisRecord struct {
	NodeKey  key.NodePublic         `json:"nodeKey,omitzero"`
	Addr     string                 `json:"addr,omitempty"`
	TookMS   int64                  `json:"took_ms"`
	Error    string                 `json:"error,omitempty"`
	Response *apitype.WhoIsResponse `json:"response,omitempty"`
}

// exchange is one request to the relay and its response, with only the
// headers MCP's transport uses.
type exchange struct {
	Remote   string       `json:"remote"`
	Request  httpRequest  `json:"request"`
	Response httpResponse `json:"response"`
}

type httpRequest struct {
	Method string            `json:"method"`
	Path   string            `json:"path"`
	Header map[string]string `json:"header,omitempty"`
	Body   string            `json:"body,omitempty"`
}

type httpResponse struct {
	Status int               `json:"status"`
	Header map[string]string `json:"header,omitempty"`
	Body   string            `json:"body,omitempty"`
	Events []string          `json:"events,omitempty"`
}

const redactedURL = "https://login.tailscale.com/a/REDACTED"

// tailscaleVersion is the tailscale.com version go.mod requires.
func tailscaleVersion() (string, error) {
	data, err := os.ReadFile("go.mod")
	if err != nil {
		return "", err
	}
	sc := bufio.NewScanner(bytes.NewReader(data))
	for sc.Scan() {
		if f := strings.Fields(sc.Text()); len(f) >= 2 && f[0] == "tailscale.com" {
			return f[1], nil
		}
	}
	return "", fmt.Errorf("go.mod requires no tailscale.com")
}

// marshalFixture writes the header, then one compact record a line.
func marshalFixture(fx *fixture) ([]byte, error) {
	var buf bytes.Buffer
	fmt.Fprintf(&buf, "{\n  \"tailscale\": %q,\n  \"scenario\": %q,\n  \"records\": [", fx.Tailscale, fx.Scenario)
	for i, r := range fx.Records {
		var b bytes.Buffer
		enc := json.NewEncoder(&b)
		enc.SetEscapeHTML(false)
		if err := enc.Encode(r); err != nil {
			return nil, err
		}
		if i > 0 {
			buf.WriteByte(',')
		}
		buf.WriteString("\n    ")
		buf.Write(bytes.TrimRight(b.Bytes(), "\n"))
	}
	buf.WriteString("\n  ]\n}\n")
	return buf.Bytes(), nil
}

// parseFixture reads a fixture strictly: a record whose fields its type no
// longer has fails, as does one recorded by another tailscale.com.
func parseFixture(data []byte, module string) (*fixture, error) {
	var raw struct {
		Tailscale string            `json:"tailscale"`
		Scenario  string            `json:"scenario"`
		Records   []json.RawMessage `json:"records"`
	}
	if err := json.Unmarshal(data, &raw); err != nil {
		return nil, fmt.Errorf("not a fixture: %w", err)
	}
	if raw.Tailscale != module {
		return nil, fmt.Errorf("re-record: fixture is from tailscale.com %s, module is %s", raw.Tailscale, module)
	}
	fx := &fixture{Tailscale: raw.Tailscale, Scenario: raw.Scenario}
	for i, r := range raw.Records {
		dec := json.NewDecoder(bytes.NewReader(r))
		dec.DisallowUnknownFields()
		var rec record
		if err := dec.Decode(&rec); err != nil {
			return nil, fmt.Errorf("re-record: record %d no longer unmarshals with tailscale.com %s: %w", i, module, err)
		}
		fx.Records = append(fx.Records, rec)
	}
	return fx, nil
}

// loadFixture reads testdata/tailnet/<name>.json.
func loadFixture(t *testing.T, name string) *fixture {
	t.Helper()
	module, err := tailscaleVersion()
	if err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(filepath.Join(fixtureDir, name+".json"))
	if err != nil {
		t.Fatal(err)
	}
	fx, err := parseFixture(data, module)
	if err != nil {
		t.Fatalf("%s: %v", name, err)
	}
	return fx
}

// The stand-ins the scrub writes. A fixture holds no other login, name,
// address or MagicDNS name.
var (
	emailLike     = regexp.MustCompile(`[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*`)
	standInEmail  = regexp.MustCompile(`^user\d+@example\.com$`)
	tsNetName     = regexp.MustCompile(`(?i)[a-z0-9\-]+(?:\.[a-z0-9\-]+)*\.ts\.net\b`)
	standInTSNet  = regexp.MustCompile(`^(?:(?:device-\d+(?:-sval)?|sval-capture)\.)*example-tailnet\.ts\.net$`)
	standInHost   = regexp.MustCompile(`^(?:device-\d+(?:-sval)?|sval-capture)$`)
	standInPerson = regexp.MustCompile(`^User \d+$`)
	ipv4Like      = regexp.MustCompile(`\b\d{1,3}(?:\.\d{1,3}){3}\b`)
	ipv6Like      = regexp.MustCompile(`[0-9A-Fa-f]{0,4}(?::[0-9A-Fa-f]{0,4}){2,7}`)
	urlText       = regexp.MustCompile(`(?i)\bhttps?://[^\s"'<>\\]+`)
)

var allowedPrefixes = []netip.Prefix{
	netip.MustParsePrefix("100.64.0.0/10"),
	netip.MustParsePrefix("fd7a:115c:a1e0::/48"),
	netip.MustParsePrefix("192.0.2.0/24"),
}

func allowedAddr(a netip.Addr) bool {
	a = a.Unmap()
	ok := a.IsLoopback() || a.IsUnspecified()
	for _, p := range allowedPrefixes {
		ok = ok || p.Contains(a)
	}
	return ok
}

// unscrubbed lists, by kind alone, what in a fixture is not a stand-in.
func unscrubbed(data []byte) []string {
	var bad []string
	text := string(data)
	for _, m := range emailLike.FindAllString(text, -1) {
		if !standInEmail.MatchString(m) {
			bad = append(bad, "email")
		}
	}
	for _, m := range tsNetName.FindAllString(text, -1) {
		if !standInTSNet.MatchString(m) {
			bad = append(bad, "ts.net name")
		}
	}
	for _, re := range []*regexp.Regexp{ipv4Like, ipv6Like} {
		for _, m := range re.FindAllString(text, -1) {
			if a, err := netip.ParseAddr(m); err == nil && (re == ipv4Like || a.Is6()) && !allowedAddr(a) {
				bad = append(bad, "address")
			}
		}
	}
	var tree any
	if err := json.Unmarshal(data, &tree); err != nil {
		return append(bad, "not JSON")
	}
	standIn := func(v string) bool {
		v = strings.TrimSuffix(v, ".")
		return v == "" || standInHost.MatchString(v) || standInTSNet.MatchString(v)
	}
	walkJSON(tree, func(k, v string) {
		name, host, _ := strings.Cut(v, " (")
		switch {
		case k == "LoginName" && v != "tagged-devices" && !standInEmail.MatchString(v),
			k == "DisplayName" && v != "Tagged Devices" && !standInPerson.MatchString(v),
			(k == "HostName" || k == "ComputedName" || k == "Name" || k == "DNSName") && !standIn(v),
			k == "ComputedNameWithHost" && (!standIn(name) || !standIn(strings.TrimSuffix(host, ")"))):
			bad = append(bad, k)
		}
	})
	return bad
}

// walkJSON calls f with each string in the tree and the key it is under.
func walkJSON(v any, f func(key, s string)) {
	var walk func(k string, v any)
	walk = func(k string, v any) {
		switch v := v.(type) {
		case map[string]any:
			for kk, vv := range v {
				walk(kk, vv)
			}
		case []any:
			for _, vv := range v {
				walk(k, vv)
			}
		case string:
			f(k, v)
		}
	}
	walk("", v)
}

// foreignURLs counts the URLs in a fixture's HTTP bodies outside
// example.com, claude.com, which the client names in its initialize, and
// the sign-in host. The relay's echo shim names no site, so any other URL
// came from what the owner's client held.
func foreignURLs(fx *fixture) int {
	n := 0
	for _, r := range fx.Records {
		if r.HTTP == nil {
			continue
		}
		for _, text := range append([]string{r.HTTP.Request.Body, r.HTTP.Response.Body}, r.HTTP.Response.Events...) {
			for _, u := range urlText.FindAllString(text, -1) {
				p, err := url.Parse(u)
				h := ""
				if err == nil {
					h = strings.ToLower(p.Hostname())
				}
				ok := false
				for _, allowed := range []string{"example.com", "claude.com", "login.tailscale.com"} {
					ok = ok || h == allowed || strings.HasSuffix(h, "."+allowed)
				}
				if !ok {
					n++
				}
			}
		}
	}
	return n
}

// Every committed fixture loads with this module's tailscale.com and holds
// no real login, name, address or browsed URL.
func TestFixtures(t *testing.T) {
	module, err := tailscaleVersion()
	if err != nil {
		t.Fatal(err)
	}
	files, _ := filepath.Glob(filepath.Join(fixtureDir, "*.json"))
	if len(files) == 0 {
		t.Fatalf("no fixtures in %s", fixtureDir)
	}
	for _, f := range files {
		data, err := os.ReadFile(f)
		if err != nil {
			t.Fatal(err)
		}
		for _, b := range unscrubbed(data) {
			t.Errorf("%s: unscrubbed %s", f, b)
		}
		fx, err := parseFixture(data, module)
		if err != nil {
			t.Errorf("%s: %v", f, err)
			continue
		}
		if n := foreignURLs(fx); n != 0 {
			t.Errorf("%s: %d URLs outside example.com in its HTTP bodies", f, n)
		}
	}
}
