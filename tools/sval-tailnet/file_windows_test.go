// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"testing"
	"time"
)

// A rename onto a file can leave its name missing for a moment, and a read
// that lands there waits for the new file.
func TestAReadWaitsForAFileBeingReplaced(t *testing.T) {
	path := filepath.Join(t.TempDir(), "config.json")
	next := path + ".tmp"
	if err := os.WriteFile(next, []byte("{}"), 0o600); err != nil {
		t.Fatal(err)
	}
	named := make(chan error, 1)
	time.AfterFunc(missingWait/4, func() { named <- os.Rename(next, path) })
	data, err := readFile(path)
	if nerr := <-named; nerr != nil {
		t.Fatal(nerr)
	}
	if err != nil || string(data) != "{}" {
		t.Fatalf("the read gave %q, %v", data, err)
	}
}

// A file that is gone for good still reads as missing, which is how the
// helper learns that access was turned off.
func TestAReadOfAFileThatIsGoneSaysSo(t *testing.T) {
	_, err := readFile(filepath.Join(t.TempDir(), "config.json"))
	if !errors.Is(err, fs.ErrNotExist) {
		t.Fatalf("got %v", err)
	}
}
