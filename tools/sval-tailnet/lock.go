// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"errors"
	"os"
	"path/filepath"
	"strconv"
)

// errLocked means another helper holds the profile's lock and serves it.
var errLocked = errors.New("another helper holds the lock")

// claim makes this process the profile's one helper. Two helpers on one
// node state would fight over the node, and on Windows Sval cannot stop a
// helper it did not start itself, such as one started at login, so a second
// helper leaves. The OS releases the lock when the process dies, however it
// ends. helper.pid names the holder for Sval to stop. release removes the
// pid file before it lets the lock go, so a pid file never outlives its lock.
func claim(dir string) (release func(), err error) {
	f, err := os.OpenFile(filepath.Join(dir, "helper.lock"), os.O_RDWR|os.O_CREATE, 0o600)
	if err != nil {
		return nil, err
	}
	if err := lockFile(f); err != nil {
		f.Close()
		return nil, err
	}
	pidPath := filepath.Join(dir, "helper.pid")
	if err := writeAtomic(pidPath, []byte(strconv.Itoa(os.Getpid()))); err != nil {
		f.Close()
		return nil, err
	}
	return func() {
		os.Remove(pidPath)
		f.Close()
	}, nil
}

// writeAtomic writes path whole through a rename, so a reader never sees
// half a file. os.CreateTemp makes the file readable by its owner alone.
func writeAtomic(path string, data []byte) error {
	tmp, err := os.CreateTemp(filepath.Dir(path), "."+filepath.Base(path)+"-*")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name())
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmp.Name(), path)
}
