// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Sval's direct sync helper: the one process that talks to the user's other
//! devices over the network (direct sync spec, §8). Anyone on the network can
//! send it bytes, so it holds no key and reads nothing they say: it moves
//! sealed bytes between sockets and the browser, which starts it beside its
//! own binary and talks to it over stdin and stdout.

pub mod door;
pub mod find;
pub mod frame;
pub mod ranges;
pub mod serve;
