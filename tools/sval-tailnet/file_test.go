// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// A status written while Sval has status.json open still lands: the helper
// writes each state once, so a write that failed would leave Settings on the
// state before it.
func TestAStatusLandsWhileAReaderHoldsTheFile(t *testing.T) {
	path := filepath.Join(t.TempDir(), "status.json")
	f := &StatusFile{path: path}
	if err := f.Write(Status{State: StateNeedsLogin}); err != nil {
		t.Fatal(err)
	}
	reader, err := os.Open(path)
	if err != nil {
		t.Fatal(err)
	}
	letGo := time.AfterFunc(50*time.Millisecond, func() { reader.Close() })
	defer letGo.Stop()

	if err := f.Write(Status{State: StateRunning}); err != nil {
		t.Fatalf("the write failed while a reader held the file: %v", err)
	}
	if got := readSignIn(t, path).State; got != StateRunning {
		t.Fatalf("status.json holds %q", got)
	}
}

// A read that lands on a write gives a whole status, and costs no write.
func TestReadsAndWritesOfStatusCross(t *testing.T) {
	path := filepath.Join(t.TempDir(), "status.json")
	f := &StatusFile{path: path}
	if err := f.Write(Status{State: StateOff}); err != nil {
		t.Fatal(err)
	}
	stop := make(chan struct{})
	read := make(chan error, 1)
	go func() {
		for {
			select {
			case <-stop:
				read <- nil
				return
			default:
			}
			data, err := readFile(path)
			if err == nil {
				err = json.Unmarshal(data, new(Status))
			}
			if err != nil {
				read <- err
				return
			}
		}
	}()
	for i := 0; i < 200; i++ {
		if err := f.Write(Status{State: StateRunning, DNSName: "box-sval.example.ts.net."}); err != nil {
			t.Fatalf("write %d: %v", i, err)
		}
	}
	close(stop)
	if err := <-read; err != nil {
		t.Fatalf("a read failed: %v", err)
	}
}
