// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

package main

import (
	"encoding/json"
	"errors"
	"os"

	"tailscale.com/tailcfg"
)

// The kinds of entry the allowed list holds (spec §4).
const (
	KindOwner  = "owner"
	KindDevice = "device"
	KindTag    = "tag"
	KindUser   = "user"
)

var (
	ErrUnknownKind  = errors.New("unknown allowed-list kind")
	ErrMissingValue = errors.New("allowed-list entry without its value")
	ErrInvalidJSON  = errors.New("config is not valid JSON")
)

// Entry is one item of the allowed list. Only the fields its Kind names are
// set. A device entry matches on ID, the node's StableID, which the control
// plane never reuses, even after the node is deleted (tailcfg.NodeID). Its
// Name is for display: a device can be renamed, and a removed device's name
// can pass to a new one.
type Entry struct {
	Kind  string               `json:"kind"`
	Name  string               `json:"name,omitempty"`
	ID    tailcfg.StableNodeID `json:"id,omitempty"`
	Tag   string               `json:"tag,omitempty"`
	Login string               `json:"login,omitempty"`
}

// Config is config.json, which Sval writes in <profile>/sval-agents/tailnet.
type Config struct {
	Hostname string  `json:"hostname"`
	Allowed  []Entry `json:"allowed"`
	Profile  string  `json:"profile"`
}

// ParseConfig refuses a whole file with any entry it cannot read, so a list
// written by a newer Sval never loses an entry and widens or narrows access
// by accident.
func ParseConfig(data []byte) (Config, error) {
	var c Config
	if err := json.Unmarshal(data, &c); err != nil {
		return Config{}, ErrInvalidJSON
	}
	for _, e := range c.Allowed {
		var value string
		switch e.Kind {
		case KindOwner:
			continue
		case KindDevice:
			value = string(e.ID)
		case KindTag:
			value = e.Tag
		case KindUser:
			value = e.Login
		default:
			return Config{}, ErrUnknownKind
		}
		if value == "" {
			return Config{}, ErrMissingValue
		}
	}
	return c, nil
}

func LoadConfig(path string) (Config, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return Config{}, err
	}
	return ParseConfig(data)
}
