// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A shared folder the helper reaches over the network: a folder on an SMB
//! share, in the user's Dropbox (desktop connectors spec §2), in their
//! OneDrive (cloud connectors spec §4) or Google Drive (§7 there), or on a
//! WebDAV server (§8 there). The browser names one by a root of its own form,
//! `smb://`, `dropbox:`, `onedrive:`, `googledrive:` or `webdav://`, and sends
//! the sign-in with each request, so a helper that was killed and started
//! again needs nothing from the one before.

pub mod smb;

use serde_json::Value;
use std::collections::HashMap;
use sval_cloud::{cached::Cached, dropbox, google_drive, onedrive, sign_in, webdav};

pub use sval_cloud::{join, Child, Kind, RemoteError, Result, Store};

/// Where a remote shared folder is, from a request's `root`.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub enum Location {
    /// `smb://[user@]host[:port]/share[/folder...]`.
    Smb {
        host: String,
        port: u16,
        share: String,
        path: String,
        username: String,
    },
    /// `dropbox:/folder...`, the folder's Dropbox path. `dropbox:/` is the
    /// root of the user's Dropbox.
    Dropbox { path: String },
    /// `onedrive:/folder...`, as `dropbox:` names a folder.
    OneDrive { path: String },
    /// `googledrive:/folder...`, where the top holds the folders Sval made.
    GoogleDrive { path: String },
    /// `webdav://[user@]host[:port][/folder...]`, reached over HTTPS, or
    /// `nextcloud://` in the same form.
    WebDav {
        /// With `:port` when the root names one.
        host: String,
        path: String,
        username: String,
    },
}

/// Each `/`-separated segment of `path` percent-decoded, rejoined with `/`,
/// or None when a segment is empty, `.` or `..`, or decodes to a `/`, a
/// backslash or a NUL.
fn decoded_segments(path: &str) -> Option<String> {
    let mut out = Vec::new();
    for raw in path.split('/').filter(|s| !s.is_empty()) {
        let segment = percent_decode(raw)?;
        if segment == "." || segment == ".." || segment.contains(['/', '\\', '\0']) {
            return None;
        }
        out.push(segment);
    }
    Some(out.join("/"))
}

fn percent_decode(text: &str) -> Option<String> {
    let bytes = text.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'%' {
            let hex = text.get(i + 1..i + 3)?;
            out.push(u8::from_str_radix(hex, 16).ok()?);
            i += 3;
        } else {
            out.push(bytes[i]);
            i += 1;
        }
    }
    String::from_utf8(out).ok()
}

impl Location {
    /// The location `root` names, or None when it is not a well-formed
    /// remote root.
    pub fn parse(root: &str) -> Option<Location> {
        if let Some(rest) = root.strip_prefix("smb://") {
            let (authority, path) = rest.split_once('/')?;
            let (username, hostport) = match authority.rsplit_once('@') {
                Some((user, hostport)) => (percent_decode(user)?, hostport),
                None => (String::new(), authority),
            };
            let (host, port) = match hostport.rsplit_once(':') {
                // An IPv6 address is bracketed, and its colons are inside.
                Some((host, port)) if !port.contains(']') => (host, port.parse().ok()?),
                _ => (hostport, 445),
            };
            if host.is_empty() || host.contains(['/', '\\', '\0', ' ']) {
                return None;
            }
            let path = decoded_segments(path)?;
            let (share, path) = match path.split_once('/') {
                Some((share, path)) => (share.to_owned(), path.to_owned()),
                None => (path, String::new()),
            };
            if share.is_empty() {
                return None;
            }
            return Some(Location::Smb {
                host: host.to_owned(),
                port,
                share,
                path,
                username,
            });
        }
        let over_webdav = ["webdav://", "nextcloud://"];
        if let Some(rest) = over_webdav.iter().find_map(|s| root.strip_prefix(s)) {
            let (authority, path) = rest.split_once('/').unwrap_or((rest, ""));
            let (username, host) = match authority.rsplit_once('@') {
                Some((user, host)) => (percent_decode(user)?, host),
                None => (String::new(), authority),
            };
            // What is left goes into an address as it is.
            let named = |b: u8| b.is_ascii_alphanumeric() || b"-._:[]".contains(&b);
            if host.is_empty() || !host.bytes().all(named) {
                return None;
            }
            return Some(Location::WebDav {
                host: host.to_owned(),
                path: decoded_segments(path)?,
                username,
            });
        }
        let (scheme, rest) = root.split_once(':')?;
        if !rest.starts_with('/') {
            return None;
        }
        match scheme {
            "dropbox" => Some(Location::Dropbox {
                path: decoded_segments(rest)?,
            }),
            "onedrive" => Some(Location::OneDrive {
                path: decoded_segments(rest)?,
            }),
            "googledrive" => Some(Location::GoogleDrive {
                path: decoded_segments(rest)?,
            }),
            _ => None,
        }
    }
}

/// The sign-in a request carries for a remote root, from its `auth`: a server's
/// password, or a cloud provider's refresh token. None when the field is missing or
/// does not suit the location.
pub fn auth_for(location: &Location, request: &Value) -> Option<String> {
    let auth = request.get("auth")?;
    let field = match location {
        Location::Smb { .. } | Location::WebDav { .. } => "password",
        Location::Dropbox { .. } | Location::OneDrive { .. } | Location::GoogleDrive { .. } => {
            "refreshToken"
        }
    };
    auth.get(field)?.as_str().map(str::to_owned)
}

/// Sval's desktop registration with Google. `scripts/stage-program.py` gives
/// the build its secret. A build without one can't sign in to Google Drive.
const GOOGLE: google_drive::Client = google_drive::desktop(option_env!("SVAL_GOOGLE_DRIVE_SECRET"));

/// Trades the code `location`'s provider sent back for a refresh token.
pub fn finish_sign_in(
    location: &Location,
    verifier: &str,
    code: &str,
    redirect: &str,
) -> Result<String> {
    match location {
        Location::GoogleDrive { .. } if GOOGLE.secret.is_some() => {
            sign_in::finish(&sign_in::google_drive(GOOGLE), verifier, code, redirect)
        }
        _ => Err(RemoteError::Other),
    }
}

/// A store the helper has opened, with every sign-in it answers to: the one
/// it was made with, and each the provider gave in its place.
struct Open {
    auths: Vec<String>,
    store: Box<dyn Store + Send>,
}

/// The stores this helper has opened, one per location, kept for the browser
/// run so each request reuses a connection and the bytes it read before.
#[derive(Default)]
pub struct Stores {
    open: HashMap<Location, Open>,
}

impl Stores {
    /// Puts `store` in place for `location` and `auth`, as a test's fake.
    #[cfg(test)]
    pub(crate) fn insert(&mut self, location: &Location, auth: &str, store: Box<dyn Store + Send>) {
        let auths = vec![auth.to_owned()];
        self.open.insert(location.clone(), Open { auths, store });
    }

    /// The store for `location` signed in with `auth`. A store is made once
    /// and kept. A new password or token makes a new one and drops the old,
    /// unless the token is one the provider gave this store.
    pub fn get(&mut self, location: &Location, auth: &str) -> &mut (dyn Store + Send) {
        let known = self
            .open
            .get(location)
            .is_some_and(|open| open.auths.iter().any(|had| had == auth));
        if !known {
            let auths = vec![auth.to_owned()];
            let store = open(location, auth);
            self.open.insert(location.clone(), Open { auths, store });
        }
        let open = self.open.get_mut(location).expect("inserted above");
        open.store.as_mut()
    }

    /// The sign-in the provider gave in place of the one `location`'s store
    /// was using, once for each.
    pub fn take_renewed(&mut self, location: &Location) -> Option<String> {
        let open = self.open.get_mut(location)?;
        let renewed = open.store.take_renewed_sign_in()?;
        open.auths.push(renewed.clone());
        Some(renewed)
    }
}

fn open(location: &Location, auth: &str) -> Box<dyn Store + Send> {
    match location {
        Location::Smb {
            host,
            port,
            share,
            path,
            username,
        } => Box::new(smb::SmbStore::new(smb::SmbTarget {
            addr: format!("{host}:{port}"),
            share: share.clone(),
            path: path.clone(),
            username: username.clone(),
            password: auth.to_owned(),
        })),
        Location::Dropbox { path } => Box::new(dropbox::DropboxStore::new(auth, path)),
        Location::OneDrive { path } => {
            Box::new(Cached::new(onedrive::OneDriveStore::new(auth, path)))
        }
        Location::GoogleDrive { path } => Box::new(Cached::new(
            google_drive::GoogleDriveStore::new(GOOGLE, auth, path),
        )),
        Location::WebDav {
            host,
            path,
            username,
        } => Box::new(webdav::WebDavStore::new(host, path, username, auth)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    fn smb(host: &str, port: u16, share: &str, path: &str, user: &str) -> Location {
        Location::Smb {
            host: host.into(),
            port,
            share: share.into(),
            path: path.into(),
            username: user.into(),
        }
    }

    #[test]
    fn reads_an_smb_root() {
        assert_eq!(
            Location::parse("smb://nas.local/Shared/Sval%20Sync"),
            Some(smb("nas.local", 445, "Shared", "Sval Sync", ""))
        );
        assert_eq!(
            Location::parse("smb://me%40home@192.168.1.5:4445/share/a/b/"),
            Some(smb("192.168.1.5", 4445, "share", "a/b", "me@home"))
        );
        assert_eq!(
            Location::parse("smb://[fe80::1]/share"),
            Some(smb("[fe80::1]", 445, "share", "", ""))
        );
        assert_eq!(
            Location::parse("smb://[fe80::1]:139/share"),
            Some(smb("[fe80::1]", 139, "share", "", ""))
        );
        for refused in [
            "smb://",
            "smb://host",
            "smb://host/",
            "smb:///share",
            "smb://host:notaport/share",
            "smb://host/share/../up",
            "smb://host/share/%2Fslash",
            "smb://host/share/%5Cback",
            "smb://host/share/%00",
            "smb://host/share/%zz",
        ] {
            assert_eq!(Location::parse(refused), None, "{refused:?} is refused");
        }
    }

    #[test]
    fn reads_a_cloud_root() {
        assert_eq!(
            Location::parse("dropbox:/"),
            Some(Location::Dropbox { path: "".into() })
        );
        assert_eq!(
            Location::parse("dropbox:/Apps/Sval%20Sync"),
            Some(Location::Dropbox {
                path: "Apps/Sval Sync".into()
            })
        );
        assert_eq!(
            Location::parse("googledrive:/Sval%20Sync"),
            Some(Location::GoogleDrive {
                path: "Sval Sync".into()
            })
        );
        assert_eq!(
            Location::parse("onedrive:/Apps/Sval%20Sync"),
            Some(Location::OneDrive {
                path: "Apps/Sval Sync".into()
            })
        );
        assert_eq!(Location::parse("box:/Sval"), None);
        assert_eq!(Location::parse("dropbox:Sval"), None);
        assert_eq!(Location::parse("dropbox:/a/../b"), None);
    }

    #[test]
    fn reads_a_webdav_root() {
        let at = |host: &str, path: &str, username: &str| {
            Some(Location::WebDav {
                host: host.into(),
                path: path.into(),
                username: username.into(),
            })
        };
        assert_eq!(
            Location::parse("webdav://me%40home@cloud.example:8443/remote.php/dav/Sval%20Sync"),
            at("cloud.example:8443", "remote.php/dav/Sval Sync", "me@home")
        );
        assert_eq!(Location::parse("webdav://nas"), at("nas", "", ""));
        assert_eq!(Location::parse("nextcloud://me@c/a"), at("c", "a", "me"));
        assert_eq!(
            Location::parse("webdav://[fe80::1]:5006/a"),
            at("[fe80::1]:5006", "a", "")
        );
        for refused in [
            "webdav://",
            "webdav:///a",
            "webdav://a b/c",
            "webdav://h?x/c",
            "webdav://h/a/../b",
        ] {
            assert_eq!(Location::parse(refused), None, "{refused:?} is refused");
        }
    }

    #[test]
    fn a_remote_root_is_never_a_local_one() {
        assert!(!crate::paths::is_root("smb://host/share"));
        assert!(!crate::paths::is_root("dropbox:/"));
        assert!(!crate::paths::is_root("onedrive:/"));
        assert!(!crate::paths::is_root("googledrive:/"));
        assert!(!crate::paths::is_root("webdav://nas/a"));
    }

    #[test]
    fn the_sign_in_suits_the_location() {
        let at = smb("h", 445, "s", "", "u");
        assert_eq!(
            auth_for(&at, &json!({ "auth": { "password": "pw" } })),
            Some("pw".into())
        );
        assert_eq!(
            auth_for(&at, &json!({ "auth": { "refreshToken": "t" } })),
            None
        );
        assert_eq!(auth_for(&at, &json!({})), None);
        let dropbox = Location::Dropbox { path: "".into() };
        assert_eq!(
            auth_for(&dropbox, &json!({ "auth": { "refreshToken": "t" } })),
            Some("t".into())
        );
    }
}
