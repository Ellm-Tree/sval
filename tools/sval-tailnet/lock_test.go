// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"os"
	"path/filepath"
	"strconv"
	"testing"
)

func TestPidFileWritten(t *testing.T) {
	dir := t.TempDir()
	release, err := claim(dir)
	if err != nil {
		t.Fatal(err)
	}
	pidPath := filepath.Join(dir, "helper.pid")
	data, err := os.ReadFile(pidPath)
	if err != nil {
		t.Fatal(err)
	}
	if string(data) != strconv.Itoa(os.Getpid()) {
		t.Fatalf("helper.pid holds %q", data)
	}
	if fi, err := os.Stat(pidPath); err != nil || (os.PathSeparator == '/' && fi.Mode().Perm() != 0o600) {
		t.Fatalf("helper.pid mode %v, err %v", fi.Mode().Perm(), err)
	}
	release()
	if _, err := os.Stat(pidPath); !os.IsNotExist(err) {
		t.Fatal("helper.pid outlived the helper")
	}
	again, err := claim(dir)
	if err != nil {
		t.Fatalf("the lock was not released: %v", err)
	}
	again()
}

func TestSecondInstanceExits(t *testing.T) {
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
	if err := run(profile); err != nil {
		t.Fatalf("a second helper failed: %v", err)
	}
	for _, name := range []string{"status.json", "state"} {
		if _, err := os.Stat(filepath.Join(dir, name)); !os.IsNotExist(err) {
			t.Fatalf("a second helper made %s", name)
		}
	}
	data, err := os.ReadFile(filepath.Join(dir, "helper.pid"))
	if err != nil || string(data) != strconv.Itoa(os.Getpid()) {
		t.Fatal("a second helper touched the first one's pid file")
	}
}
