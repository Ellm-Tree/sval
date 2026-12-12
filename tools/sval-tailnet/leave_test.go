// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"context"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// A control server that never answers holds the logout no longer than the
// wait, so turning off never hangs on it.
func TestLogOutGivesUpAfterItsWait(t *testing.T) {
	start := time.Now()
	err := logOut(func(ctx context.Context) error {
		<-ctx.Done()
		return ctx.Err()
	}, 50*time.Millisecond)
	if !errors.Is(err, context.DeadlineExceeded) {
		t.Fatalf("logOut = %v, want the deadline", err)
	}
	if took := time.Since(start); took > 2*time.Second {
		t.Fatalf("logOut took %v", took)
	}
	if err := logOut(func(context.Context) error { return nil }, time.Second); err != nil {
		t.Fatalf("a logout that answers: %v", err)
	}
}

// The helper leaves once config.json is gone, as turning access off
// deletes it.
func TestAGoneConfigEndsTheRun(t *testing.T) {
	path := filepath.Join(t.TempDir(), "config.json")
	if err := os.WriteFile(path, []byte(`{"hostname":"box-sval","allowed":[],"profile":"/p"}`), 0o600); err != nil {
		t.Fatal(err)
	}
	n := &node{configPath: path, status: &StatusFile{path: filepath.Join(filepath.Dir(path), "status.json")}}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	left := make(chan struct{})
	last, err := stamp(path)
	if err != nil {
		t.Fatal(err)
	}
	go n.watchConfig(ctx, last, func() { close(left) })
	if err := os.Remove(path); err != nil {
		t.Fatal(err)
	}
	select {
	case <-left:
	case <-ctx.Done():
		t.Fatal("the helper did not leave once its config was gone")
	}
}

// With no state left, there is no node to log out, and nothing starts.
func TestLogOutLeftoverWithNoStateDoesNothing(t *testing.T) {
	profile := t.TempDir()
	if err := os.MkdirAll(filepath.Join(profile, "sval-agents", "tailnet"), 0o700); err != nil {
		t.Fatal(err)
	}
	if err := logOutLeftover(profile, "box-sval"); err != nil {
		t.Fatalf("logOutLeftover = %v", err)
	}
}

// A helper running for the profile holds the lock, and the logout run
// leaves the state to it.
func TestLogOutLeftoverWaitsForNoHelper(t *testing.T) {
	profile := t.TempDir()
	dir := filepath.Join(profile, "sval-agents", "tailnet")
	if err := os.MkdirAll(dir, 0o700); err != nil {
		t.Fatal(err)
	}
	release, err := claim(dir)
	if err != nil {
		t.Fatal(err)
	}
	defer release()
	if err := logOutLeftover(profile, "box-sval"); err == nil {
		t.Fatal("logOutLeftover ran beside a helper")
	}
}
