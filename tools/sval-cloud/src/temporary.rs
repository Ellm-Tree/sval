// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The names of the temporary files a write goes through on a store that
//! can't replace a file whole.

use std::time::Duration;

/// A temporary file older than this belongs to an app killed between its
/// write and its rename.
pub const STALE: Duration = Duration::from_secs(10 * 60);

/// The temporary name a write to `name` goes through: hidden, so the iPhone
/// app's listing passes it over, with a suffix no listing filter matches.
pub fn name_for(name: &str) -> String {
    let mut bytes = [0u8; 8];
    let _ = getrandom::fill(&mut bytes);
    let hex: String = bytes.iter().map(|b| format!("{b:02x}")).collect();
    format!(".{name}.{hex}.tmp")
}

/// Whether `candidate` is a name [`name_for`] gives for `name`.
pub fn is_for(candidate: &str, name: &str) -> bool {
    candidate
        .strip_prefix('.')
        .and_then(|rest| rest.strip_prefix(name))
        .and_then(|rest| rest.strip_prefix('.'))
        .and_then(|rest| rest.strip_suffix(".tmp"))
        .is_some_and(|hex| hex.len() == 16 && hex.bytes().all(|b| b.is_ascii_hexdigit()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn knows_its_own_names() {
        assert!(is_for(&name_for("a.loro"), "a.loro"));
        for other in ["a.loro", ".a.loro.tmp", ".b.loro.0123456789abcdef.tmp"] {
            assert!(!is_for(other, "a.loro"), "{other}");
        }
    }
}
