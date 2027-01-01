// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A shared folder kept with a cloud provider, reached through the
//! provider's API (cloud connectors spec §2.1). The desktop's helper
//! (`tools/sval-folder`) and the phones' library (`mobile/sval-mobile`) both
//! link it, so each provider is written once.
//!
//! Every call blocks until the provider answers.

pub mod cached;
pub mod dropbox;
pub mod google_drive;
mod http;
pub mod nextcloud;
pub mod onedrive;
pub mod sign_in;
pub mod temporary;
#[cfg(test)]
mod test_server;
pub mod webdav;

/// What a remote store calls an entry.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    File,
    Dir,
    /// An entry that sends a path elsewhere, such as a symlink on a share or
    /// a shortcut to another person's folder.
    Link,
}

/// One entry of a remote directory.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Child {
    pub name: String,
    pub kind: Kind,
    pub size: u64,
    /// What changes whenever the file's bytes do, so bytes read earlier
    /// can be reused while it holds. Empty when the store has nothing that
    /// says so.
    pub version: String,
    /// When it last changed, in milliseconds since the Unix epoch, or 0 when
    /// the listing gives no time.
    pub modified_ms: i64,
}

/// Why a remote call failed.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteError {
    NotFound,
    /// Something is already at the path a call would create.
    Exists,
    /// The server or provider refused the sign-in.
    SignIn,
    /// Signed in, without access to the path.
    Denied,
    /// The server or provider could not be reached, asked Sval to wait, or
    /// the connection broke.
    Unreachable,
    /// The provider is making the account's storage, which it does once: the
    /// same call works a little later.
    SettingUp,
    Other,
}

impl RemoteError {
    /// The error name an answer carries for this failure. A refused access
    /// is named as `IOUtils` names one, so the browser reports both alike
    /// (`folderProblem` in `SvalSharedFolder.sys.mjs`).
    pub fn name(&self) -> &'static str {
        match self {
            RemoteError::NotFound => "NotFoundError",
            RemoteError::Exists => "Exists",
            RemoteError::SignIn => "SignInError",
            RemoteError::Denied => "NotAllowedError",
            RemoteError::Unreachable => "NetworkError",
            RemoteError::SettingUp => "SettingUpError",
            RemoteError::Other => "UnknownError",
        }
    }
}

pub type Result<T> = std::result::Result<T, RemoteError>;

/// The calls a sync makes of a remote folder. Paths are `/`-separated and
/// relative to the folder; the empty path is the folder.
pub trait Store {
    /// What is at `path`, or None when nothing is.
    fn kind(&mut self, path: &str) -> Result<Option<Kind>>;
    /// The entries of the directory `dir`. A directory that does not exist
    /// holds none.
    fn list(&mut self, dir: &str) -> Result<Vec<Child>>;
    /// The bytes of each file in `paths`, in order, each read for at most
    /// its limit: a file longer than its limit reads as its first `limit`
    /// bytes, so the caller tells a file that grew from one that didn't
    /// without holding more than it allows. A store may read them at once.
    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>>;
    /// What is at each of `paths`, in order. A store may look them up at
    /// once.
    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        paths.iter().map(|path| self.kind(path)).collect()
    }
    /// The entries of each of `dirs`, in order, as `list` answers. A store
    /// may ask for them at once.
    fn lists(&mut self, dirs: &[&str]) -> Vec<Result<Vec<Child>>> {
        dirs.iter().map(|dir| self.list(dir)).collect()
    }
    /// Told the directories about to be listed one after another, so a store
    /// that answers from memory can ask for them at once first.
    fn warm(&mut self, _dirs: &[&str]) {}
    /// Writes `bytes` at `path` so that no reader sees half of them, making
    /// the directories on the way.
    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()>;
    /// Writes each of `files` as `write` does, stopping after a failure. A
    /// store may write them at once.
    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        files
            .iter()
            .try_for_each(|(path, bytes)| self.write(path, bytes))
    }
    /// Renames the file at `from` to `to`, refusing with `Exists` when
    /// anything is at `to`.
    fn rename_new(&mut self, from: &str, to: &str) -> Result<()>;
    /// Removes the file at `path`; nothing there is not a failure.
    fn remove_file(&mut self, path: &str) -> Result<()>;
    /// Removes the empty directory at `path`; nothing there is not a
    /// failure.
    fn remove_dir(&mut self, path: &str) -> Result<()>;
    /// Makes the directory at `path` and every one on the way.
    fn make_dirs(&mut self, path: &str) -> Result<()>;

    /// Whether anything in the folder may have changed since the last call,
    /// this store's own writes included. The first call says yes, and so
    /// does every call to a store with no way to ask.
    fn changed(&mut self) -> Result<bool> {
        Ok(true)
    }

    /// Called as each step on the folder begins, before any other call. A
    /// store that answers from memory finds out here whether it may.
    fn begin_step(&mut self) {}

    /// The sign-in the provider gave in place of the one this store was
    /// made with, once for each it gives.
    fn take_renewed_sign_in(&mut self) -> Option<String> {
        None
    }

    /// What each call that failed since this was last asked came to, for the
    /// log: a status and the provider's error codes, or why nothing answered.
    fn take_failures(&mut self) -> Option<String> {
        None
    }
}

impl<S: Store + ?Sized> Store for Box<S> {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        (**self).kind(path)
    }
    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        (**self).list(dir)
    }
    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        (**self).read_all(paths)
    }
    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        (**self).kinds(paths)
    }
    fn lists(&mut self, dirs: &[&str]) -> Vec<Result<Vec<Child>>> {
        (**self).lists(dirs)
    }
    fn warm(&mut self, dirs: &[&str]) {
        (**self).warm(dirs)
    }
    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        (**self).write(path, bytes)
    }
    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        (**self).write_all(files)
    }
    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        (**self).rename_new(from, to)
    }
    fn remove_file(&mut self, path: &str) -> Result<()> {
        (**self).remove_file(path)
    }
    fn remove_dir(&mut self, path: &str) -> Result<()> {
        (**self).remove_dir(path)
    }
    fn make_dirs(&mut self, path: &str) -> Result<()> {
        (**self).make_dirs(path)
    }
    fn changed(&mut self) -> Result<bool> {
        (**self).changed()
    }
    fn begin_step(&mut self) {
        (**self).begin_step()
    }
    fn take_renewed_sign_in(&mut self) -> Option<String> {
        (**self).take_renewed_sign_in()
    }
    fn take_failures(&mut self) -> Option<String> {
        (**self).take_failures()
    }
}

/// `a/b` from `a` and `b`, either of which may be empty.
pub fn join(a: &str, b: &str) -> String {
    match (a.is_empty(), b.is_empty()) {
        (true, _) => b.to_owned(),
        (_, true) => a.to_owned(),
        _ => format!("{a}/{b}"),
    }
}

/// `path` as its parent directory and its last segment.
fn split(path: &str) -> (&str, &str) {
    path.rsplit_once('/').unwrap_or(("", path))
}

/// An RFC 3339 time in UTC, such as `2026-11-16T12:30:00.5Z`, in milliseconds
/// since the Unix epoch.
fn timestamp_ms(text: &str) -> Option<i64> {
    let (seconds, fraction) = match text.strip_suffix('Z')?.split_once('.') {
        Some((seconds, fraction)) => (seconds, fraction),
        None => (text.strip_suffix('Z')?, ""),
    };
    let b = seconds.as_bytes();
    if b.len() != 19 || b[4] != b'-' || b[7] != b'-' || b[10] != b'T' {
        return None;
    }
    let num = |from: usize, to: usize| seconds.get(from..to)?.parse::<i64>().ok();
    let (year, month, day) = (num(0, 4)?, num(5, 7)?, num(8, 10)?);
    let (hour, minute, second) = (num(11, 13)?, num(14, 16)?, num(17, 19)?);
    let millis = if fraction.is_empty() {
        0
    } else {
        let digits: String = fraction.chars().chain("000".chars()).take(3).collect();
        digits.parse::<i64>().ok()?
    };
    // Days from the civil date (Howard Hinnant's `days_from_civil`).
    let y = if month <= 2 { year - 1 } else { year };
    let era = y.div_euclid(400);
    let yoe = y - era * 400;
    let doy = (153 * ((month + 9) % 12) + 2) / 5 + day - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    let days = era * 146_097 + doe - 719_468;
    Some(((days * 24 + hour) * 60 + minute) * 60_000 + second * 1000 + millis)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_timestamps() {
        assert_eq!(timestamp_ms("1970-01-01T00:00:00Z"), Some(0));
        assert_eq!(timestamp_ms("2000-03-01T00:00:01Z"), Some(951_868_801_000));
        assert_eq!(
            timestamp_ms("2026-11-16T12:30:00.5Z"),
            Some(1_794_832_200_500)
        );
        assert_eq!(
            timestamp_ms("2026-11-16T12:30:00.1234567Z"),
            Some(1_794_832_200_123)
        );
        assert_eq!(timestamp_ms("2026-11-16 12:30:00"), None);
    }
}
