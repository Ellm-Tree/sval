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
use sval_cloud::google_drive::{self, GoogleDriveStore};
use sval_cloud::nextcloud;
use sval_cloud::onedrive::OneDriveStore;
use sval_cloud::sign_in::{self, Provider};
use sval_cloud::webdav::WebDavStore;
use sval_cloud::{Kind, RemoteError, Store};

use crate::{ConnectorError, FileEntry, Stop};

/// What this app reaches through `sval_cloud`: a provider, or a server of the
/// user's own.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, uniffi::Enum)]
pub enum CloudService {
    OneDrive,
    GoogleDrive,
    Nextcloud,
    /// Any other WebDAV server.
    WebDav,
}

type FolderStore = Cached<Box<dyn Store + Send>>;

/// A folder on a WebDAV server, and the sign-in for it.
#[derive(Debug, Clone, PartialEq, Eq, uniffi::Record)]
pub struct WebDavLocation {
    /// `Nextcloud` or `WebDav`.
    pub service: CloudService,
    /// With `:port` when the server isn't on HTTPS's own.
    pub host: String,
    /// The folder's whole path on the server, `/`-separated.
    pub path: String,
    pub username: String,
    pub password: String,
}

impl WebDavLocation {
    fn store(&self) -> FolderStore {
        let store = WebDavStore::new(&self.host, &self.path, &self.username, &self.password);
        Cached::new(Box::new(store))
    }
}

/// Where a server the user typed is.
#[derive(Debug, Clone, PartialEq, Eq, uniffi::Record)]
pub struct ServerAddress {
    pub host: String,
    /// What follows the host, decoded, without a `/` at either end.
    pub path: String,
}

/// Reads a server's address as the user typed it, or gives none when it
/// can't be one.
#[uniffi::export]
pub fn server_address(typed: String) -> Option<ServerAddress> {
    let nextcloud::Address { host, path } = nextcloud::address(&typed)?;
    Some(ServerAddress { host, path })
}

/// A sign-in to a Nextcloud under way, on the server's own page.
#[derive(uniffi::Object)]
pub struct NextcloudSignIn {
    host: String,
    begun: nextcloud::SignIn,
}

#[uniffi::export]
impl NextcloudSignIn {
    /// Begins a sign-in. `NotFound` when the server isn't a Nextcloud.
    #[uniffi::constructor]
    pub fn begin(address: ServerAddress) -> Result<Arc<Self>, ConnectorError> {
        let ServerAddress { host, path } = address;
        let at = nextcloud::Address { host, path };
        let begun = nextcloud::begin(&at).map_err(|e| CloudService::Nextcloud.error(e))?;
        let host = at.host;
        Ok(Arc::new(Self { host, begun }))
    }

    /// The page to open, where the user allows Sval.
    pub fn page(&self) -> String {
        self.begun.page.clone()
    }

    /// The top of the user's files, with the password the server made for
    /// Sval, once the user has allowed Sval, or none until then. The server
    /// gives it once.
    pub fn finished(&self) -> Result<Option<WebDavLocation>, ConnectorError> {
        let account = self.begun.finished();
        let account = account.map_err(|e| CloudService::Nextcloud.error(e))?;
        Ok(account.map(|account| WebDavLocation {
            service: CloudService::Nextcloud,
            host: self.host.clone(),
            path: account.files,
            username: account.username,
            password: account.password,
        }))
    }
}

impl CloudService {
    /// How to sign in with OAuth, which only a provider's service does.
    fn provider(self) -> Result<Provider, ConnectorError> {
        match self {
            CloudService::OneDrive => Ok(sign_in::ONEDRIVE),
            CloudService::GoogleDrive => Ok(sign_in::google_drive(google_drive::IOS)),
            CloudService::Nextcloud | CloudService::WebDav => Err(self.error(RemoteError::Other)),
        }
    }

    fn store(self, refresh_token: &str, root: &str) -> Result<FolderStore, ConnectorError> {
        let root = root.trim_matches('/');
        match self {
            CloudService::OneDrive => {
                let store = Box::new(OneDriveStore::new(refresh_token, root));
                Ok(Cached::new(store))
            }
            CloudService::GoogleDrive => {
                let store = GoogleDriveStore::new(google_drive::IOS, refresh_token, root);
                Ok(Cached::new(Box::new(store)))
            }
            CloudService::Nextcloud | CloudService::WebDav => Err(self.error(RemoteError::Other)),
        }
    }

    fn error(self, error: RemoteError) -> ConnectorError {
        match error {
            RemoteError::NotFound => ConnectorError::NotFound,
            // A server the user typed a password for is named by its address,
            // so its failures are an SMB server's.
            RemoteError::SignIn if self == CloudService::WebDav => ConnectorError::SignIn,
            RemoteError::Unreachable if self == CloudService::WebDav => {
                ConnectorError::Unreachable {
                    message: error.name().into(),
                }
            }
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
    let begun = sign_in::begin(&service.provider()?, &redirect).map_err(|e| service.error(e))?;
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
    sign_in::finish(&service.provider()?, &verifier, &code, &redirect).map_err(|e| service.error(e))
}

/// A folder kept with a cloud provider. Every call asks the provider what
/// changed first, so no answer is from before the call. A sync pass makes
/// hundreds of calls and asks once for all of them
/// ([`CloudFolder::begin_pass`]).
#[derive(uniffi::Object)]
pub struct CloudFolder {
    service: CloudService,
    store: Arc<Mutex<FolderStore>>,
    /// Whether this is the folder as one pass sees it.
    in_pass: bool,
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
        Self::open(service, service.store(&refresh_token, &root)?)
    }

    /// Opens a folder on a WebDAV server.
    #[uniffi::constructor]
    pub fn connect_web_dav(location: WebDavLocation) -> Result<Arc<Self>, ConnectorError> {
        Self::open(location.service, location.store())
    }

    /// The folder for one pass to use, and to let go as it ends. This asks
    /// the provider what changed, and the pass's listings come from memory
    /// where nothing has.
    pub fn begin_pass(&self) -> Arc<Self> {
        self.held().begin_step();
        Arc::new(Self {
            service: self.service,
            store: Arc::clone(&self.store),
            in_pass: true,
        })
    }

    /// The refresh token the provider gave in place of the last, once, for
    /// the app to keep.
    pub fn renewed_sign_in(&self) -> Option<String> {
        self.held().take_renewed_sign_in()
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
    fn open(service: CloudService, mut store: FolderStore) -> Result<Arc<Self>, ConnectorError> {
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
            store: Arc::new(Mutex::new(store)),
            in_pass: false,
        }))
    }

    /// The store, as the last call left it.
    fn held(&self) -> MutexGuard<'_, FolderStore> {
        self.store.lock().unwrap_or_else(|e| e.into_inner())
    }

    /// The store for a call to use, which answers with the present.
    fn store(&self) -> MutexGuard<'_, FolderStore> {
        let mut store = self.held();
        if !self.in_pass {
            store.begin_step();
        }
        store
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
/// nor a WebDAV server holds a request until something does, and a WebDAV
/// server can't say, so each time counts as a change there.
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
        Self::start(service, service.store(&refresh_token, &root)?)
    }

    /// Starts watching a folder on a WebDAV server.
    #[uniffi::constructor]
    pub fn watch_web_dav(location: WebDavLocation) -> Result<Arc<Self>, ConnectorError> {
        Self::start(location.service, location.store())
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

impl CloudWatcher {
    fn start(service: CloudService, mut store: FolderStore) -> Result<Arc<Self>, ConnectorError> {
        store.changed().map_err(|e| service.error(e))?;
        // The change notice is told from the ids of the folders seen, so
        // the ones Sval's files are in are looked at first.
        see_folders(&mut store).map_err(|e| service.error(e))?;
        Ok(Arc::new(Self {
            service,
            store: Mutex::new(Box::new(store)),
            stop: Stop::new(),
        }))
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
    fn a_typed_servers_failure_is_a_servers() {
        let error = |e| CloudService::WebDav.error(e);
        assert!(matches!(error(RemoteError::SignIn), ConnectorError::SignIn));
        assert!(matches!(
            error(RemoteError::Unreachable),
            ConnectorError::Unreachable { .. }
        ));
        // It has no page to sign in on.
        assert!(cloud_sign_in(CloudService::WebDav, "x://y".into()).is_err());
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

    /// A provider's folder that another device writes in, and how often it
    /// was asked what changed.
    #[derive(Default)]
    struct Drive {
        files: Vec<String>,
        writes: usize,
        asked: usize,
    }

    struct Fake {
        drive: Arc<Mutex<Drive>>,
        told: Option<usize>,
    }

    impl Fake {
        fn store(drive: &Arc<Mutex<Drive>>) -> FolderStore {
            Cached::new(Box::new(Fake {
                drive: Arc::clone(drive),
                told: None,
            }))
        }
    }

    impl Store for Fake {
        fn kind(&mut self, path: &str) -> sval_cloud::Result<Option<Kind>> {
            let drive = self.drive.lock().unwrap();
            let file = drive.files.iter().any(|file| file == path);
            Ok(match path {
                "" => Some(Kind::Dir),
                _ => file.then_some(Kind::File),
            })
        }
        fn list(&mut self, dir: &str) -> sval_cloud::Result<Vec<sval_cloud::Child>> {
            let under = format!("{dir}/");
            let drive = self.drive.lock().unwrap();
            let names = drive.files.iter().filter_map(|f| f.strip_prefix(&under));
            Ok(names
                .map(|name| sval_cloud::Child {
                    name: name.into(),
                    kind: Kind::File,
                    size: 1,
                    version: String::new(),
                    modified_ms: 0,
                })
                .collect())
        }
        fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<sval_cloud::Result<Vec<u8>>> {
            paths.iter().map(|_| Err(RemoteError::Other)).collect()
        }
        fn write(&mut self, _: &str, _: &[u8]) -> sval_cloud::Result<()> {
            Err(RemoteError::Other)
        }
        fn rename_new(&mut self, _: &str, _: &str) -> sval_cloud::Result<()> {
            Err(RemoteError::Other)
        }
        fn remove_file(&mut self, _: &str) -> sval_cloud::Result<()> {
            Err(RemoteError::Other)
        }
        fn remove_dir(&mut self, _: &str) -> sval_cloud::Result<()> {
            Err(RemoteError::Other)
        }
        fn make_dirs(&mut self, _: &str) -> sval_cloud::Result<()> {
            Err(RemoteError::Other)
        }
        fn changed(&mut self) -> sval_cloud::Result<bool> {
            let mut drive = self.drive.lock().unwrap();
            drive.asked += 1;
            Ok(self.told.replace(drive.writes) != Some(drive.writes))
        }
    }

    fn other_device_writes(drive: &Mutex<Drive>, path: &str) {
        let mut drive = drive.lock().unwrap();
        drive.files.push(path.into());
        drive.writes += 1;
    }

    #[test]
    fn every_look_outside_a_pass_shows_what_another_device_just_wrote() {
        let drive = Arc::default();
        let folder = CloudFolder::open(CloudService::GoogleDrive, Fake::store(&drive)).unwrap();
        for n in 1..4 {
            let path = format!("sval/pair/{n}");
            assert!(!folder.exists(path.clone()).unwrap());
            other_device_writes(&drive, &path);
            assert!(folder.exists(path).unwrap());
            assert_eq!(folder.files("sval/pair".into()).unwrap().len(), n);
            assert_eq!(folder.list("sval/pair".into()).unwrap().len(), n);
        }
    }

    #[test]
    fn a_pass_asks_once_and_the_next_sees_what_came_during_it() {
        let drive = Arc::default();
        let folder = CloudFolder::open(CloudService::OneDrive, Fake::store(&drive)).unwrap();
        let pass = folder.begin_pass();
        let listed = |pass: &CloudFolder| pass.list("sval/ws".into()).unwrap().len();
        assert_eq!(listed(&pass), 0);
        other_device_writes(&drive, "sval/ws/1");
        assert_eq!(listed(&pass), 0);
        assert!(!pass.exists("sval".into()).unwrap());
        assert_eq!(drive.lock().unwrap().asked, 1);
        assert_eq!(listed(&folder.begin_pass()), 1);
    }
}
