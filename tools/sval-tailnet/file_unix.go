// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//go:build unix

package main

import "os"

// replace renames from onto to, which may exist.
func replace(from, to string) error {
	return os.Rename(from, to)
}

// readFile reads a file the other process may be replacing.
func readFile(path string) ([]byte, error) {
	return os.ReadFile(path)
}
