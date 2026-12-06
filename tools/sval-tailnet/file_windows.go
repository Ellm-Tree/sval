// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"errors"
	"os"
	"time"

	"golang.org/x/sys/windows"
)

// busyWait is how long a rename or a read waits for the other process to
// let the file go.
const busyWait = 2 * time.Second

// Sval and the helper each read files the other replaces through a rename,
// and neither opens them with FILE_SHARE_DELETE (Gecko's OpenFile in
// nsLocalFileWin.cpp, Go's syscall.Open). So a rename onto a file being
// read fails, and so does a read that lands on a rename. Both end within
// the other's read or rename, and Go's own tools wait out the same errors
// (cmd/internal/robustio).

// replace renames from onto to, which may exist.
func replace(from, to string) error {
	return whileBusy(func() error { return os.Rename(from, to) },
		windows.ERROR_SHARING_VIOLATION, windows.ERROR_ACCESS_DENIED)
}

// readFile reads a file the other process may be replacing.
func readFile(path string) (data []byte, err error) {
	err = whileBusy(func() error {
		data, err = os.ReadFile(path)
		return err
	}, windows.ERROR_SHARING_VIOLATION)
	return data, err
}

// whileBusy runs f again while it fails with one of busy, until busyWait.
func whileBusy(f func() error, busy ...error) error {
	until := time.Now().Add(busyWait)
	for {
		err := f()
		if err == nil || time.Now().After(until) {
			return err
		}
		held := false
		for _, b := range busy {
			held = held || errors.Is(err, b)
		}
		if !held {
			return err
		}
		time.Sleep(time.Millisecond)
	}
}
