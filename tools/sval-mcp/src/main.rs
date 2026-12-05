// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

use std::ffi::OsString;
use std::path::PathBuf;
use std::sync::Arc;
use sval_mcp::bridge::{agent_dir, run_stdio, Caller, Launch, BUILD};
use sval_mcp::secrets::{remove_account_lock_files, FileStore};

const USAGE: &str =
    "usage: sval-mcp [--profile <Sval profile directory>] [--tailnet] | --version | --help";

/// The variable `sval-tailnet` names the caller in, for `--tailnet`. The
/// environment keeps it off the command line, which other local users can
/// read. `exec` passes the environment on, so a shim an update executes in
/// place keeps its caller.
const CALLER_ENV: &str = "SVAL_MCP_CALLER";

/// What the command line asks for.
#[derive(Debug, PartialEq)]
enum Command {
    Version,
    Help,
    Serve {
        profile: Option<PathBuf>,
        /// Who the Tailscale helper started this shim for.
        tailnet: Option<Caller>,
    },
}

/// Reads the arguments after the program's name. An argument it does not
/// know, or a `--profile` with no directory, is an error: without one the
/// shim would drive Sval's own data directory in place of the profile meant.
/// `--tailnet` takes `caller`, the value of `CALLER_ENV`: a JSON object
/// naming all five of the caller's `login`, `node`, `device`, `tags` and
/// `client`. A
/// caller Sval cannot name in full is one it cannot apply its tailnet rules
/// to.
fn parse_args(
    args: impl IntoIterator<Item = OsString>,
    caller: Option<OsString>,
) -> Result<Command, String> {
    let mut args = args.into_iter();
    let mut profile = None;
    let mut tailnet = None;
    while let Some(arg) = args.next() {
        match arg.to_str() {
            Some("--version") => return Ok(Command::Version),
            Some("--help" | "-h") => return Ok(Command::Help),
            Some("--profile") => match args.next() {
                Some(dir) if !dir.is_empty() => profile = Some(PathBuf::from(dir)),
                _ => return Err("--profile needs a directory".into()),
            },
            Some("--tailnet") => {
                let named = caller
                    .as_ref()
                    .and_then(|json| serde_json::from_str::<Caller>(&json.to_string_lossy()).ok());
                match named {
                    Some(named) => tailnet = Some(named),
                    None => {
                        return Err(format!(
                            "--tailnet needs {CALLER_ENV} to hold a JSON object with login, node, device, tags and client"
                        ))
                    }
                }
            }
            _ => return Err(format!("unknown argument {}", arg.to_string_lossy())),
        }
    }
    Ok(Command::Serve { profile, tailnet })
}

fn main() {
    let (profile, tailnet) =
        match parse_args(std::env::args_os().skip(1), std::env::var_os(CALLER_ENV)) {
            Ok(Command::Version) => {
                println!("sval-mcp {BUILD}");
                return;
            }
            Ok(Command::Help) => {
                println!("{USAGE}");
                return;
            }
            Ok(Command::Serve { profile, tailnet }) => (profile, tailnet),
            Err(err) => {
                eprintln!("{USAGE}\nsval-mcp: {err}");
                std::process::exit(2);
            }
        };
    // Without the flag, the directory Sval starts on without one.
    let Some(profile) = profile.or_else(sval_mcp::install::default_profile) else {
        eprintln!(
            "{USAGE}\nsval-mcp found no home directory to find Sval's data in: give --profile"
        );
        std::process::exit(2);
    };
    let profile = sval_mcp::install::profile_spelling(&profile);
    remove_account_lock_files(&agent_dir(&profile));
    let store = Arc::new(FileStore::new(agent_dir(&profile)));
    let launch = Launch {
        tailnet,
        ..Launch::current()
    };
    if let Err(err) = run_stdio(&profile, launch, store) {
        eprintln!("sval-mcp: {err}");
        std::process::exit(1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn parse(args: &[&str]) -> Result<Command, String> {
        parse_args(args.iter().map(OsString::from), None)
    }

    fn parse_with_caller(args: &[&str], caller: &str) -> Result<Command, String> {
        parse_args(args.iter().map(OsString::from), Some(caller.into()))
    }

    #[test]
    fn the_known_arguments_are_read() {
        assert_eq!(
            parse(&[]),
            Ok(Command::Serve {
                profile: None,
                tailnet: None
            })
        );
        assert_eq!(
            parse(&["--profile", "/p"]),
            Ok(Command::Serve {
                profile: Some(PathBuf::from("/p")),
                tailnet: None
            })
        );
        assert_eq!(parse(&["--version"]), Ok(Command::Version));
        assert_eq!(
            parse(&["--profile", "/p", "--version"]),
            Ok(Command::Version)
        );
        assert_eq!(parse(&["--help"]), Ok(Command::Help));
    }

    const CALLER: &str = r#"{"login":"ann@example.com","node":"nAnn","device":"ann-laptop","tags":["tag:agent","tag:dev"],"client":"claude-code"}"#;

    #[test]
    fn parse_args_reads_tailnet_caller() {
        let caller = Caller {
            login: "ann@example.com".into(),
            node: "nAnn".into(),
            device: "ann-laptop".into(),
            tags: vec!["tag:agent".into(), "tag:dev".into()],
            client: "claude-code".into(),
        };
        assert_eq!(
            parse_with_caller(&["--profile", "/p", "--tailnet"], CALLER),
            Ok(Command::Serve {
                profile: Some(PathBuf::from("/p")),
                tailnet: Some(caller.clone())
            })
        );
        assert_eq!(
            parse_with_caller(&["--tailnet", "--profile", "/p"], CALLER),
            Ok(Command::Serve {
                profile: Some(PathBuf::from("/p")),
                tailnet: Some(caller)
            })
        );
    }

    #[test]
    fn a_caller_without_the_tailnet_flag_is_ignored() {
        assert_eq!(
            parse_with_caller(&["--profile", "/p"], CALLER),
            Ok(Command::Serve {
                profile: Some(PathBuf::from("/p")),
                tailnet: None
            })
        );
    }

    #[test]
    fn the_caller_is_never_read_from_the_command_line() {
        assert!(parse(&["--tailnet", CALLER]).is_err());
    }

    #[test]
    fn a_tailnet_flag_without_a_whole_caller_is_refused() {
        assert!(parse(&["--tailnet"]).is_err());
        assert!(parse_with_caller(&["--tailnet"], "not json").is_err());
        assert!(
            parse_with_caller(&["--tailnet"], r#"{"login":"a","device":"b","tags":[]}"#).is_err()
        );
        assert!(parse_with_caller(
            &["--tailnet"],
            r#"{"login":"a","device":"b","tags":[],"client":"c"}"#
        )
        .is_err());
        assert!(parse_with_caller(
            &["--tailnet"],
            r#"{"login":"a","device":"b","tags":"x","client":"c"}"#
        )
        .is_err());
    }

    #[test]
    fn a_profile_flag_with_no_directory_is_refused() {
        assert!(parse(&["--profile"]).is_err());
        assert!(parse(&["--profile", ""]).is_err());
    }

    #[test]
    fn an_unknown_argument_is_refused() {
        assert!(parse(&["--profle", "/p"]).is_err());
        assert!(parse(&["/p"]).is_err());
    }
}
