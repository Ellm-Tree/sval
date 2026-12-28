// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A folder kept with a cloud provider, through the connectors the desktop's
//! helper uses too (`tools/sval-cloud`, cloud connectors spec §2.1). Paths
//! are relative to the folder, as the engine names them (`sval/ws/...`).
//!
//! Sign-in is OAuth 2 with PKCE: the app holds no secret, only the
//! provider's refresh token, which it keeps with the sync key. Every call
//! blocks until the provider answers, so an app calls in from a thread of
//! its own.

use std::sync::{Arc, Mutex, MutexGuard};
use std::time::Duration;

use sval_cloud::cached::Cached;
use sval_cloud::onedrive::OneDriveStore;
use sval_cloud::sign_in::{self, Provider};
use sval_cloud::{Kind, RemoteError, Store};

use crate::{ConnectorError, FileEntry, Stop};

/// A provider this app reaches through `sval_cloud`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, uniffi::Enum)]
pub enum CloudService {
    OneDrive,
}

impl CloudService {
    fn provider(self) -> Provider {
        match self {
            CloudService::OneDrive => sign_in::ONEDRIVE,
        }
    }

    fn store(self, refresh_token: &str, root: &str) -> Cached<Box<dyn Store + Send>> {
        let root = root.trim_matches('/');
        Cached::new(match self {
            CloudService::OneDrive => Box::new(OneDriveStore::new(refresh_token, root)),
        })
    }

    fn error(self, error: RemoteError) -> ConnectorError {
        match error {
            RemoteError::NotFound => ConnectorError::NotFound,
            RemoteError::SignIn => ConnectorError::CloudSignIn { service: self },
            RemoteError::Denied => ConnectorError::AccessDenied,
            RemoteError::Unreachable => ConnectorError::CloudUnreachable { service: self },
            RemoteError::SettingUp => ConnectorError::CloudSettingUp { service: self },
            RemoteError::Exists | RemoteError::Other => ConnectorError::Other {
                message: error.name().into(),
            },
        }
    }
}

/// A sign-in begun: the page to open, and what finishing it needs.
#[derive(uniffi::Record)]
pub struct CloudSignIn {
    /// The provider's sign-in page, which sends the user back to `redirect`
    /// with this `state`.
    pub url: String,
    /// What the address the user comes back to must carry.
    pub state: String,
    /// The PKCE verifier, handed back to [`cloud_finish_sign_in`].
    pub verifier: String,
}

/// The page that signs the user in to `service` and asks them to let Sval in.
#[uniffi::export]
pub fn cloud_sign_in(
    service: CloudService,
    redirect: String,
) -> Result<CloudSignIn, ConnectorError> {
    let begun = sign_in::begin(&service.provider(), &redirect).map_err(|e| service.error(e))?;
    Ok(CloudSignIn {
        url: begun.url,
        state: begun.state,
        verifier: begun.verifier,
    })
}

/// Trades the code the provider sent back for a refresh token, which the app
/// keeps and passes to [`CloudFolder::connect`].
#[uniffi::export]
pub fn cloud_finish_sign_in(
    service: CloudService,
    verifier: String,
    code: String,
    redirect: String,
) -> Result<String, ConnectorError> {
    sign_in::finish(&service.provider(), &verifier, &code, &redirect).map_err(|e| service.error(e))
}

#[derive(uniffi::Object)]
pub struct CloudFolder {
    service: CloudService,
    store: Mutex<Cached<Box<dyn Store + Send>>>,
}

#[uniffi::export]
impl CloudFolder {
    /// Opens `root`, a folder in the user's files with `service`, with the
    /// refresh token sign-in gave. An expired or revoked token is reported
    /// here.
    #[uniffi::constructor]
    pub fn connect(
        service: CloudService,
        refresh_token: String,
        root: String,
    ) -> Result<Arc<Self>, ConnectorError> {
        let mut store = service.store(&refresh_token, &root);
        let mut found = store.kind("");
        for _ in 0..SET_UP_TRIES {
            if found != Err(RemoteError::SettingUp) {
                break;
            }
            std::thread::sleep(SET_UP_WAIT);
            found = store.kind("");
        }
        match found.map_err(|e| service.error(e))? {
            Some(Kind::Dir) => {}
            _ => return Err(ConnectorError::NotFound),
        }
        Ok(Arc::new(Self {
            service,
            store: Mutex::new(store),
        }))
    }

    /// Called as each pass begins, before any other call: it asks the
    /// provider what changed, and the pass's listings come from memory while
    /// nothing has.
    pub fn begin_pass(&self) {
        self.store().begin_step();
    }

    /// The refresh token the provider gave in place of the last, once, for
    /// the app to keep.
    pub fn renewed_sign_in(&self) -> Option<String> {
        self.store().take_renewed_sign_in()
    }

    /// The entries directly in `directory`, by path relative to the folder.
    /// A directory that does not exist holds none.
    pub fn list(&self, directory: String) -> Result<Vec<String>, ConnectorError> {
        let listed = self.store().list(trimmed(&directory));
        Ok(self
            .checked(listed)?
            .into_iter()
            .map(|child| sval_cloud::join(trimmed(&directory), &child.name))
            .collect())
    }

    /// The files directly in `directory`, with their sizes and times. A
    /// directory that does not exist holds none.
    pub fn files(&self, directory: String) -> Result<Vec<FileEntry>, ConnectorError> {
        let listed = self.store().list(trimmed(&directory));
        Ok(self
            .checked(listed)?
            .into_iter()
            .filter(|child| child.kind == Kind::File)
            .map(|child| FileEntry {
                path: sval_cloud::join(trimmed(&directory), &child.name),
                size: child.size,
                modified_ms: child.modified_ms,
            })
            .collect())
    }

    pub fn exists(&self, path: String) -> Result<bool, ConnectorError> {
        let kind = self.store().kind(trimmed(&path));
        Ok(self.checked(kind)?.is_some())
    }

    pub fn read(&self, path: String) -> Result<Vec<u8>, ConnectorError> {
        let read = self
            .store()
            .read_all(&[(trimmed(&path), u64::MAX)])
            .pop()
            .unwrap_or(Err(RemoteError::Other));
        self.checked(read)
    }

    /// Writes `bytes` at `path`, replacing the file there and making the
    /// folders on the way.
    pub fn write(&self, path: String, bytes: Vec<u8>) -> Result<(), ConnectorError> {
        let written = self.store().write(trimmed(&path), &bytes);
        self.checked(written)
    }

    /// Removes the file at `path`; nothing there is not a failure.
    pub fn delete(&self, path: String) -> Result<(), ConnectorError> {
        let removed = self.store().remove_file(trimmed(&path));
        self.checked(removed)
    }

    /// Renames the file at `from` to `to`, and refuses when anything is at
    /// `to`, so nothing there is ever replaced.
    pub fn move_file(&self, from: String, to: String) -> Result<(), ConnectorError> {
        let moved = self.store().rename_new(trimmed(&from), trimmed(&to));
        self.checked(moved)
    }

    /// The folders directly in `directory`, by path relative to this folder,
    /// for choosing the Sval folder. Empty is this folder.
    pub fn folders(&self, directory: String) -> Result<Vec<String>, ConnectorError> {
        let listed = self.store().list(trimmed(&directory));
        let mut names: Vec<String> = self
            .checked(listed)?
            .into_iter()
            .filter(|child| child.kind == Kind::Dir)
            .map(|child| sval_cloud::join(trimmed(&directory), &child.name))
            .collect();
        names.sort_by_key(|name| name.to_lowercase());
        Ok(names)
    }

    /// Makes the folder at `path`, relative to this folder, and any missing
    /// on the way. One already there is left as it is.
    pub fn make_folder(&self, path: String) -> Result<(), ConnectorError> {
        let made = self.store().make_dirs(trimmed(&path));
        self.checked(made)
    }
}

impl CloudFolder {
    fn store(&self) -> MutexGuard<'_, Cached<Box<dyn Store + Send>>> {
        self.store.lock().unwrap_or_else(|e| e.into_inner())
    }

    fn checked<T>(&self, answer: sval_cloud::Result<T>) -> Result<T, ConnectorError> {
        answer.map_err(|e| self.service.error(e))
    }
}

fn trimmed(path: &str) -> &str {
    path.trim_matches('/')
}

/// How often, and how far apart, storage the provider is still making for a
/// new account is looked for.
const SET_UP_TRIES: usize = 30;
const SET_UP_WAIT: Duration = Duration::from_secs(3);

/// How long the watch rests between asking what changed. Neither OneDrive
/// nor Google Drive holds a request until something does.
const ASK_EVERY: Duration = Duration::from_secs(10);

/// A watch on a folder kept with a cloud provider and everything in it.
#[derive(uniffi::Object)]
pub struct CloudWatcher {
    service: CloudService,
    store: Mutex<Box<dyn Store + Send>>,
    stop: Stop,
}

#[uniffi::export]
impl CloudWatcher {
    /// Starts watching from the present.
    #[uniffi::constructor]
    pub fn watch(
        service: CloudService,
        refresh_token: String,
        root: String,
    ) -> Result<Arc<Self>, ConnectorError> {
        let mut store: Box<dyn Store + Send> = Box::new(service.store(&refresh_token, &root));
        store.changed().map_err(|e| service.error(e))?;
        // The change notice is told from the ids of the folders seen, so
        // the ones Sval's files are in are looked at first.
        see_folders(store.as_mut()).map_err(|e| service.error(e))?;
        Ok(Arc::new(Self {
            service,
            store: Mutex::new(store),
            stop: Stop::new(),
        }))
    }

    /// Waits until something in the folder changes, and says true, or false
    /// once the watch is cancelled. An error means the watch is over, and
    /// the app makes a new one when it wants to go on watching.
    pub fn wait(&self) -> Result<bool, ConnectorError> {
        let mut store = self.store.lock().unwrap_or_else(|e| e.into_inner());
        loop {
            if self.stop.sleep(ASK_EVERY) {
                return Ok(false);
            }
            if store.changed().map_err(|e| self.service.error(e))? {
                see_folders(store.as_mut()).map_err(|e| self.service.error(e))?;
                return Ok(true);
            }
        }
    }

    /// Ends the wait under way, and every wait after it, with false.
    pub fn cancel(&self) {
        self.stop.stop();
    }
}

/// Lists the folder and the two levels of folders in it that Sval's files are
/// below (`sval/ws/<document>/`).
fn see_folders(store: &mut dyn Store) -> sval_cloud::Result<()> {
    let top = sval_core::ffi::top_dir_name();
    store.kind("")?;
    store.list(&top)?;
    store.list(&sval_cloud::join(&top, "ws"))?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_failure_names_its_provider() {
        let error = |e| CloudService::OneDrive.error(e);
        assert!(matches!(
            error(RemoteError::SignIn),
            ConnectorError::CloudSignIn {
                service: CloudService::OneDrive
            }
        ));
        assert!(matches!(
            error(RemoteError::Unreachable),
            ConnectorError::CloudUnreachable {
                service: CloudService::OneDrive
            }
        ));
        assert!(matches!(
            error(RemoteError::NotFound),
            ConnectorError::NotFound
        ));
    }

    #[test]
    fn a_cancelled_watcher_waits_no_more() {
        // Built by hand, since `watch` asks the provider first.
        let watcher = CloudWatcher {
            service: CloudService::OneDrive,
            store: Mutex::new(Box::new(OneDriveStore::new("token", ""))),
            stop: Stop::new(),
        };
        watcher.cancel();
        assert_eq!(watcher.wait().ok(), Some(false));
    }
}
