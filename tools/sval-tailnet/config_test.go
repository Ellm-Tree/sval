// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"testing"
)

func TestConfigRejectsUnknownKind(t *testing.T) {
	_, err := ParseConfig([]byte(`{"hostname":"sval-mac","profile":"/p","allowed":[{"kind":"owner"},{"kind":"everyone"}]}`))
	if !errors.Is(err, ErrUnknownKind) {
		t.Fatalf("got %v, want ErrUnknownKind", err)
	}

	c, err := ParseConfig([]byte(`{"hostname":"sval-mac","profile":"/p","allowed":[{"kind":"owner"},{"kind":"device","name":"devbox","id":"nDevbox"},{"kind":"tag","tag":"tag:agents"},{"kind":"user","login":"friend@example.com"}]}`))
	if err != nil {
		t.Fatal(err)
	}
	want := []Entry{{Kind: KindOwner}, {Kind: KindDevice, Name: "devbox", ID: "nDevbox"}, {Kind: KindTag, Tag: "tag:agents"}, {Kind: KindUser, Login: "friend@example.com"}}
	if c.Hostname != "sval-mac" || c.Profile != "/p" || len(c.Allowed) != len(want) {
		t.Fatalf("parsed %+v", c)
	}
	for i := range want {
		if c.Allowed[i] != want[i] {
			t.Fatalf("entry %d: got %+v, want %+v", i, c.Allowed[i], want[i])
		}
	}
}

func TestConfigRejectsMissingValue(t *testing.T) {
	for _, entry := range []string{`{"kind":"device","name":"devbox"}`, `{"kind":"tag"}`, `{"kind":"user","login":""}`} {
		_, err := ParseConfig([]byte(`{"hostname":"h","allowed":[` + entry + `]}`))
		if !errors.Is(err, ErrMissingValue) {
			t.Fatalf("%s: got %v, want ErrMissingValue", entry, err)
		}
	}
}

func newReloadNode(t *testing.T) *node {
	t.Helper()
	dir := t.TempDir()
	n := &node{
		configPath: filepath.Join(dir, "config.json"),
		status:     &StatusFile{path: filepath.Join(dir, "status.json")},
	}
	writeConfig(t, n, `{"hostname":"h","allowed":[{"kind":"owner"}]}`)
	n.reload()
	n.setLive(Status{State: StateRunning, DNSName: "sval-h.example.ts.net"})
	return n
}

func writeConfig(t *testing.T, n *node, body string) {
	t.Helper()
	if err := os.WriteFile(n.configPath, []byte(body), 0o600); err != nil {
		t.Fatal(err)
	}
}

func readStatus(t *testing.T, n *node) Status {
	t.Helper()
	data, err := readFile(n.status.path)
	if err != nil {
		t.Fatal(err)
	}
	var s Status
	if err := json.Unmarshal(data, &s); err != nil {
		t.Fatal(err)
	}
	return s
}

func TestBadRereadDeniesEveryone(t *testing.T) {
	for name, body := range map[string]string{
		"unknown kind":  `{"hostname":"h","allowed":[{"kind":"owner"},{"kind":"everyone"}]}`,
		"missing value": `{"hostname":"h","allowed":[{"kind":"owner"},{"kind":"device","name":"devbox"}]}`,
		"invalid JSON":  `{"hostname":"h","allowed":[{"kind":"owner"}`,
	} {
		n := newReloadNode(t)
		writeConfig(t, n, body)
		n.reload()
		if len(n.allowed()) != 0 {
			t.Fatalf("%s: a bad reread left %d entries in force", name, len(n.allowed()))
		}
		if s := readStatus(t, n); s.State != StateFailed {
			t.Fatalf("%s: status is %q after a bad reread", name, s.State)
		}
		// The node's own state changing does not hide the bad config.
		n.setLive(Status{State: StateRunning})
		if s := readStatus(t, n); s.State != StateFailed {
			t.Fatalf("%s: status is %q while the config is still bad", name, s.State)
		}
	}
}

func TestGoodRereadRestores(t *testing.T) {
	n := newReloadNode(t)
	writeConfig(t, n, `not json`)
	n.reload()
	writeConfig(t, n, `{"hostname":"h","allowed":[{"kind":"tag","tag":"tag:agents"}]}`)
	n.reload()
	if got := n.allowed(); len(got) != 1 || got[0] != (Entry{Kind: KindTag, Tag: "tag:agents"}) {
		t.Fatalf("allowed after a good reread: %+v", got)
	}
	if s := readStatus(t, n); s.State != StateRunning || s.DNSName != "sval-h.example.ts.net" {
		t.Fatalf("status after a good reread: %+v", s)
	}
}

func TestStampSeesSameSizeRewrite(t *testing.T) {
	path := filepath.Join(t.TempDir(), "config.json")
	if err := os.WriteFile(path, []byte(`{"allowed":[{"kind":"tag","tag":"tag:aa"}]}`), 0o600); err != nil {
		t.Fatal(err)
	}
	fi, err := os.Stat(path)
	if err != nil {
		t.Fatal(err)
	}
	before, err := stamp(path)
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, []byte(`{"allowed":[{"kind":"tag","tag":"tag:bb"}]}`), 0o600); err != nil {
		t.Fatal(err)
	}
	// The rewrite lands within one tick of the clock that stamps files.
	if err := os.Chtimes(path, fi.ModTime(), fi.ModTime()); err != nil {
		t.Fatal(err)
	}
	after, err := stamp(path)
	if err != nil {
		t.Fatal(err)
	}
	if after == before {
		t.Fatal("a same-size rewrite within one tick went unseen")
	}
}

func TestRunWithoutConfigExitsCleanly(t *testing.T) {
	// A login item that outlived its config, as after a turn-off that
	// stopped partway, ends with success, which the login item does not
	// restart.
	if err := run(t.TempDir()); err != nil {
		t.Fatalf("run without config.json returned %v", err)
	}
}

func TestRunWithBadConfigFails(t *testing.T) {
	profile := t.TempDir()
	dir := filepath.Join(profile, "sval-agents", "tailnet")
	if err := os.MkdirAll(dir, 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "config.json"), []byte(`not json`), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := run(profile); err == nil {
		t.Fatal("run with an unreadable config.json succeeded")
	}
}
