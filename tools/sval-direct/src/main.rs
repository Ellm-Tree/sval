// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

use sval_direct::serve::{run, BUILD, EXIT_USAGE};

const USAGE: &str = "usage: sval-direct [--version]";

fn main() {
    let args: Vec<_> = std::env::args_os().skip(1).collect();
    match args.as_slice() {
        [] => std::process::exit(run()),
        [arg] if arg == "--version" => println!("sval-direct {BUILD}"),
        _ => {
            eprintln!("{USAGE}");
            std::process::exit(EXIT_USAGE);
        }
    }
}
