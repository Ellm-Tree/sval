// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A folder in the user's OneDrive, reached through Microsoft Graph (cloud
//! connectors spec §4), for a personal, work or school account. The app
//! signs in and keeps the refresh token; this turns it into access tokens
//! and never writes it down. Microsoft gives a new refresh token with each
//! access token, which [`Store::take_renewed_sign_in`] hands to the app.
//!
//! Items are named by path under the user's drive, as Graph's
//! `/me/drive/root:/path` does.

use crate::http::{encoded, in_parallel, read_bytes, status_error, str_of, Account, Response};
use crate::{join, split, timestamp_ms, Child, Kind, RemoteError, Result, Store};
use serde_json::{json, Value};
use std::collections::{BTreeMap, BTreeSet, HashMap};

/// Sval's app registration with Microsoft. The id is public: the app signs
/// in with PKCE and holds no secret.
pub const CLIENT_ID: &str = "b6eed83f-43d0-427b-a529-36f3320ae31b";

/// What Sval asks for: the user's own files, since the shared folder may be
/// any folder a computer's OneDrive app syncs, and a sign-in that lasts.
pub const SCOPE: &str = "Files.ReadWrite offline_access";

/// Where Microsoft gives access tokens, for an account of any kind.
pub(crate) const TOKEN_URL: &str = "https://login.microsoftonline.com/common/oauth2/v2.0/token";

/// The most pages of changes followed before the watch starts over from the
/// present, which costs one call however much changed.
const MAX_CHANGE_PAGES: usize = 5;

/// The largest file Graph takes in one request ("Upload or replace the
/// contents of a driveItem").
const MAX_PUT_BYTES: u64 = 250 * 1000 * 1000;

/// What [`kind_of`] and the watch read of one item.
const ITEM_FIELDS: &str = "?$select=id,file,folder,remoteItem";

/// A page of a listing, and what is read of each item in it.
const LIST_FIELDS: &str = "?$top=200&$select=id,name,size,cTag,file,folder,remoteItem,\
lastModifiedDateTime,parentReference";

/// Where calls go. Microsoft's own, except in tests, which answer from a
/// local server.
#[derive(Clone)]
struct Endpoints {
    token: String,
    /// The user's drive, without a trailing `/`.
    drive: String,
}

impl Endpoints {
    fn microsoft() -> Self {
        Endpoints {
            token: TOKEN_URL.into(),
            drive: "https://graph.microsoft.com/v1.0/me/drive".into(),
        }
    }
}

/// What a write does when a file is already at its name.
#[derive(Clone, Copy, PartialEq)]
enum OnConflict {
    Replace,
    Fail,
}

pub struct OneDriveStore {
    account: Account,
    ends: Endpoints,
    /// The folder's path in the drive. Empty for the drive's root.
    root: String,
    /// Where the next question of what changed starts, a link Graph gave.
    since: Option<String>,
    /// The id of the folder, of each folder on the way to it and of every
    /// folder seen in it, by drive path. Graph reports changes to the whole
    /// drive by id, without paths, and these tell which are this folder's.
    folders: HashMap<String, String>,
}

/// The kind an item names. A shortcut to another person's folder is a link,
/// and so is anything Graph calls neither a file nor a folder, such as a
/// OneNote notebook.
fn kind_of(item: &Value) -> Kind {
    if item.get("remoteItem").is_some() {
        Kind::Link
    } else if item.get("folder").is_some() {
        Kind::Dir
    } else if item.get("file").is_some() {
        Kind::File
    } else {
        Kind::Link
    }
}

/// The drive path of the folder that holds `at`, or None at the drive's root.
fn above(at: &str) -> Option<String> {
    (!at.is_empty()).then(|| split(at).0.to_owned())
}

fn download(account: &Account, token: &str, url: &str, limit: u64) -> Result<Vec<u8>> {
    let mut response = account
        .agent
        .get(url)
        .config()
        .max_redirects(0)
        .max_redirects_will_error(false)
        .build()
        .header("Authorization", format!("Bearer {token}"))
        .call()
        .map_err(|err| account.unanswered(err))?;
    if response.status().as_u16() == 302 {
        // The file is at an address of its own on another host, signed for a
        // few minutes. The access token stays with Graph.
        let to = response
            .headers()
            .get("location")
            .and_then(|to| to.to_str().ok())
            .filter(|to| to.starts_with("https://") || url.starts_with("http://"))
            .ok_or(RemoteError::Other)?;
        response = account
            .agent
            .get(to)
            .call()
            .map_err(|err| account.unanswered(err))?;
        return match response.status().as_u16() {
            200 => read_bytes(&mut response, limit),
            // The signed address is what this refuses, so signing in again
            // would change nothing.
            401 | 403 => Err(RemoteError::Unreachable),
            status => Err(status_error(status)),
        };
    }
    match response.status().as_u16() {
        200 => read_bytes(&mut response, limit),
        _ => Err(account.refused(&mut response)),
    }
}

impl OneDriveStore {
    pub fn new(refresh_token: &str, root: &str) -> Self {
        Self::at(Endpoints::microsoft(), refresh_token, root)
    }

    fn at(ends: Endpoints, refresh_token: &str, root: &str) -> Self {
        OneDriveStore {
            account: Account::new(
                ends.token.clone(),
                vec![("client_id", CLIENT_ID), ("scope", SCOPE)],
                refresh_token,
            ),
            ends,
            root: root.trim_matches('/').to_owned(),
            since: None,
            folders: HashMap::new(),
        }
    }

    /// The address of the item at drive path `at`, or of `part` of it, such
    /// as `/children`.
    fn url_at(&self, at: &str, part: &str) -> String {
        let drive = &self.ends.drive;
        match (at.is_empty(), part.is_empty()) {
            (true, _) => format!("{drive}/root{part}"),
            (false, true) => format!("{drive}/root:/{}", encoded(at)),
            (false, false) => format!("{drive}/root:/{}:{part}", encoded(at)),
        }
    }

    fn url(&self, path: &str, part: &str) -> String {
        self.url_at(&join(&self.root, path), part)
    }

    fn get(&mut self, url: &str) -> Result<Response> {
        self.account.call(|agent, token| {
            agent
                .get(url)
                .header("Authorization", format!("Bearer {token}"))
                .call()
        })
    }

    fn get_json(&mut self, url: &str) -> Result<Value> {
        let mut response = self.get(url)?;
        match response.status().as_u16() {
            200 => self.account.json(&mut response),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// The item at drive path `at`, or None when nothing is there. An account
    /// that has never used OneDrive has no drive until one is asked for, so a
    /// drive without a root is asked for here. `SettingUp` is a drive not yet
    /// made: the caller asks again.
    fn item_at(&mut self, at: &str) -> Result<Option<Value>> {
        let found = self.find_at(at)?;
        if found.is_some() || !at.is_empty() {
            return Ok(found);
        }
        // Asking for the drive has Graph make one for an account that has
        // none (Graph's "Get drive"), and answers "not found" for an account
        // that can't have one.
        let url = self.ends.drive.clone();
        match self.get_json(&url) {
            Ok(_) => {}
            Err(RemoteError::NotFound) => return Ok(None),
            Err(RemoteError::Unreachable) => return Err(RemoteError::SettingUp),
            Err(err) => return Err(err),
        }
        match self.find_at("")? {
            Some(root) => Ok(Some(root)),
            None => Err(RemoteError::SettingUp),
        }
    }

    fn find_at(&mut self, at: &str) -> Result<Option<Value>> {
        let url = self.url_at(at, "") + ITEM_FIELDS;
        match self.get_json(&url) {
            Ok(item) => Ok(Some(item)),
            Err(RemoteError::NotFound) => Ok(None),
            Err(err) => Err(err),
        }
    }

    /// The JSON of a GET made with an access token already had, or None when
    /// nothing is there. For calls made several at once.
    fn get_with(&self, token: &str, url: &str) -> Result<Option<Value>> {
        let mut response = self
            .account
            .agent
            .get(url)
            .header("Authorization", format!("Bearer {token}"))
            .call()
            .map_err(|err| self.account.unanswered(err))?;
        match response.status().as_u16() {
            200 => Ok(Some(self.account.json(&mut response)?)),
            404 => Ok(None),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// The item at each drive path in `ats`, or None where nothing is.
    fn look_up(&self, token: &str, ats: &[String]) -> Vec<Result<Option<Value>>> {
        in_parallel(ats, |at| {
            self.get_with(token, &(self.url_at(at, "") + ITEM_FIELDS))
        })
    }

    /// A link Graph gave to more of an answer, which is followed only to
    /// Graph, since the access token goes with it.
    fn link(&self, page: &Value, name: &str) -> Result<Option<String>> {
        let link = str_of(page, name);
        if link.is_empty() {
            return Ok(None);
        }
        let host = self.ends.drive.split('/').take(3).collect::<Vec<_>>();
        if link.starts_with(&format!("{}/", host.join("/"))) {
            Ok(Some(link.to_owned()))
        } else {
            Err(self.account.unexpected("link_elsewhere"))
        }
    }

    /// Makes the folder `name` in the one at `parent`, and answers its item.
    fn post_folder(&self, token: &str, parent: &str, name: &str) -> Result<Value> {
        let body = json!({
            "name": name,
            "folder": {},
            "@microsoft.graph.conflictBehavior": "fail",
        });
        let mut response = self
            .account
            .agent
            .post(self.url(parent, "/children"))
            .header("Authorization", format!("Bearer {token}"))
            .header("Content-Type", "application/json")
            .send(body.to_string())
            .map_err(|err| self.account.unanswered(err))?;
        match response.status().as_u16() {
            200 | 201 => self.account.json(&mut response),
            409 => Err(RemoteError::Exists),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// Writes one file in one request.
    fn put(&self, token: &str, path: &str, bytes: &[u8], taken: OnConflict) -> Result<()> {
        // Graph replaces unless told otherwise.
        let conflict = match taken {
            OnConflict::Replace => "",
            OnConflict::Fail => "?@microsoft.graph.conflictBehavior=fail",
        };
        let mut response = self
            .account
            .agent
            .put(self.url(path, "/content") + conflict)
            .header("Authorization", format!("Bearer {token}"))
            .header("Content-Type", "application/octet-stream")
            .send(bytes)
            .map_err(|err| self.account.unanswered(err))?;
        match response.status().as_u16() {
            200 | 201 => Ok(()),
            409 if taken == OnConflict::Fail => Err(RemoteError::Exists),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// Makes every folder in `dirs` and each on the way to it, one depth at a
    /// time. One already there is left as it is.
    fn make_all(&mut self, token: &str, dirs: &[&str]) -> Result<()> {
        let mut depths: BTreeMap<usize, BTreeSet<&str>> = BTreeMap::new();
        for dir in dirs {
            let ends = dir.match_indices('/').map(|(end, _)| end);
            for (depth, end) in ends.chain([dir.len()]).enumerate() {
                if end > 0 {
                    depths.entry(depth).or_default().insert(&dir[..end]);
                }
            }
        }
        for at_depth in depths.into_values() {
            let at_depth: Vec<&str> = at_depth.into_iter().collect();
            let made = in_parallel(&at_depth, |dir| {
                let (parent, name) = split(dir);
                self.post_folder(token, parent, name)
            });
            for (dir, made) in at_depth.iter().zip(made) {
                match made {
                    Ok(item) => self.learn(&join(&self.root, dir), &item),
                    Err(RemoteError::Exists) => {}
                    Err(err) => return Err(err),
                }
            }
        }
        Ok(())
    }

    /// Starts the watch from the present.
    fn watch_from_here(&mut self) -> Result<()> {
        let url = self.url_at("", "/delta") + "?token=latest";
        let page = self.get_json(&url)?;
        let since = self.link(&page, "@odata.deltaLink")?;
        self.watch_from(since)
    }

    /// Asks from `since` next, knowing only the ids of the folder and of
    /// those on the way to it, since renaming any of them moves the folder.
    /// Whatever is asked of the folder from here on teaches the rest. While
    /// one on the way is missing, no change could be told to be its return,
    /// so there is no watch.
    fn watch_from(&mut self, since: Option<String>) -> Result<()> {
        self.since = None;
        self.folders.clear();
        let root = self.root.clone();
        let mut way = vec![root.as_str()];
        way.extend(root.match_indices('/').map(|(end, _)| &root[..end]));
        for at in way {
            match self.item_at(at)? {
                Some(item) => self.learn(at, &item),
                None => return Ok(()),
            }
        }
        self.since = since;
        Ok(())
    }

    fn learn(&mut self, at: &str, folder: &Value) {
        self.folders
            .insert(at.to_owned(), str_of(folder, "id").to_owned());
    }

    /// Learns the nearest folder above each of `ats`, where nothing is: what
    /// appears there later is reported as a change in it.
    fn learn_above(&mut self, token: &str, ats: &[String]) -> Result<()> {
        let mut above: BTreeSet<String> = ats.iter().filter_map(|at| above(at)).collect();
        while !above.is_empty() {
            let unknown: Vec<String> = above
                .into_iter()
                .filter(|at| at.len() >= self.root.len() && !self.folders.contains_key(at))
                .collect();
            let found = self.look_up(token, &unknown);
            above = BTreeSet::new();
            for (at, item) in unknown.iter().zip(found) {
                match item? {
                    Some(item) => self.learn(at, &item),
                    None => above.extend(self::above(at)),
                }
            }
        }
        Ok(())
    }

    /// The kind of what [`Self::item_at`] found at `at`, learnt for the
    /// watch.
    fn seen(&mut self, at: &str, item: Option<Value>) -> Result<Option<Kind>> {
        let Some(item) = item else {
            let token = self.account.token(false)?;
            self.learn_above(&token, &[at.to_owned()])?;
            return Ok(None);
        };
        let kind = kind_of(&item);
        if kind == Kind::Dir {
            self.learn(at, &item);
        }
        Ok(Some(kind))
    }

    /// The entries of the folder at `at`, from the first page of them on.
    fn children(&mut self, at: &str, first: Value) -> Result<Vec<Child>> {
        let mut listed = Vec::new();
        let mut page = first;
        loop {
            for item in page
                .get("value")
                .and_then(Value::as_array)
                .into_iter()
                .flatten()
            {
                let kind = kind_of(item);
                if kind == Kind::Dir {
                    self.learn(&join(at, str_of(item, "name")), item);
                }
                if let Some(folder) = item.get("parentReference") {
                    self.learn(at, folder);
                }
                listed.push(Child {
                    name: str_of(item, "name").to_owned(),
                    kind,
                    size: item.get("size").and_then(Value::as_u64).unwrap_or(0),
                    // Changes with the file's content alone.
                    version: str_of(item, "cTag").to_owned(),
                    modified_ms: timestamp_ms(str_of(item, "lastModifiedDateTime")).unwrap_or(0),
                });
            }
            match self.link(&page, "@odata.nextLink")? {
                Some(next) => page = self.get_json(&next)?,
                None => return Ok(listed),
            }
        }
    }

    /// Whether a changed item is one of the folder's, or directly in one.
    /// The drive's own root is reported with every change in it, so it
    /// counts only as the folder an item is in.
    fn is_ours(&self, item: &Value) -> bool {
        let known = |id: &str| self.folders.values().any(|folder| folder == id);
        let parent = item.get("parentReference").map_or("", |p| str_of(p, "id"));
        (known(str_of(item, "id")) && item.get("root").is_none()) || known(parent)
    }
}

impl Store for OneDriveStore {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        let at = join(&self.root, path);
        let item = self.item_at(&at)?;
        self.seen(&at, item)
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        self.lists(&[dir]).pop().unwrap_or(Err(RemoteError::Other))
    }

    fn lists(&mut self, dirs: &[&str]) -> Vec<Result<Vec<Child>>> {
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return dirs.iter().map(|_| Err(err.clone())).collect(),
        };
        let pages = in_parallel(dirs, |dir| {
            let url = self.url(dir, "/children") + LIST_FIELDS;
            self.get_with(&token, &url)
        });
        let mut missing = Vec::new();
        let mut unnamed = Vec::new();
        let listed: Vec<Result<Vec<Child>>> = dirs
            .iter()
            .zip(pages)
            .map(|(dir, page)| {
                let at = join(&self.root, dir);
                let Some(page) = page? else {
                    missing.push(at);
                    return Ok(Vec::new());
                };
                let listed = self.children(&at, page)?;
                if listed.is_empty() {
                    // No item in it named its id.
                    unnamed.push(at);
                }
                Ok(listed)
            })
            .collect();
        for (at, item) in unnamed.iter().zip(self.look_up(&token, &unnamed)) {
            match item {
                Ok(Some(item)) => self.learn(at, &item),
                Ok(None) => missing.push(at.clone()),
                Err(err) => return dirs.iter().map(|_| Err(err.clone())).collect(),
            }
        }
        match self.learn_above(&token, &missing) {
            Ok(()) => listed,
            Err(err) => dirs.iter().map(|_| Err(err.clone())).collect(),
        }
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return paths.iter().map(|_| Err(err.clone())).collect(),
        };
        let account = &self.account;
        in_parallel(paths, |&(path, limit)| {
            download(account, &token, &self.url(path, "/content"), limit)
        })
    }

    /// Each lookup is its own request, so they run at once: one after
    /// another, a folder of many entries outlasts the request's deadline.
    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return paths.iter().map(|_| Err(err.clone())).collect(),
        };
        let ats: Vec<String> = paths.iter().map(|path| join(&self.root, path)).collect();
        let mut missing = Vec::new();
        let kinds: Vec<Result<Option<Kind>>> = ats
            .iter()
            .zip(self.look_up(&token, &ats))
            .map(|(at, item)| match item? {
                Some(item) => self.seen(at, Some(item)),
                None => {
                    missing.push(at.clone());
                    Ok(None)
                }
            })
            .collect();
        match self.learn_above(&token, &missing) {
            Ok(()) => kinds,
            Err(err) => paths.iter().map(|_| Err(err.clone())).collect(),
        }
    }

    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        self.write_all(&[(path, bytes)])
    }

    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        let token = self.account.token(false)?;
        let wrote = in_parallel(files, |(path, bytes)| {
            self.put(&token, path, bytes, OnConflict::Replace)
        });
        let mut homeless = Vec::new();
        for (file, wrote) in files.iter().zip(wrote) {
            match wrote {
                Ok(()) => {}
                Err(RemoteError::NotFound) => homeless.push(*file),
                Err(err) => return Err(err),
            }
        }
        if homeless.is_empty() {
            return Ok(());
        }
        let dirs: Vec<&str> = homeless.iter().map(|(path, _)| split(path).0).collect();
        self.make_all(&token, &dirs)?;
        in_parallel(&homeless, |(path, bytes)| {
            self.put(&token, path, bytes, OnConflict::Replace)
        })
        .into_iter()
        .collect()
    }

    /// Graph documents no refusal to replace for a move, only for making an
    /// item. So the file is copied to a new one and then deleted, and only
    /// while it is still the version copied. A move cut short between the two
    /// leaves both, and the next try finds its own copy and goes on.
    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        let token = self.account.token(false)?;
        let fields = "?$select=id,size,eTag,file";
        let item = self
            .get_with(&token, &(self.url(from, "") + fields))?
            .ok_or(RemoteError::NotFound)?;
        let size = item.get("size").and_then(Value::as_u64).unwrap_or(0);
        if kind_of(&item) != Kind::File || size > MAX_PUT_BYTES {
            return Err(RemoteError::Other);
        }
        let read =
            |path: &str| download(&self.account, &token, &self.url(path, "/content"), size + 1);
        let bytes = read(from)?;
        if bytes.len() as u64 != size {
            // It changed as it was read.
            return Err(RemoteError::Unreachable);
        }
        match self.put(&token, to, &bytes, OnConflict::Fail) {
            Ok(()) => {}
            Err(RemoteError::Exists) if read(to).as_ref() == Ok(&bytes) => {}
            // The file is there, so what is missing is the folder it goes to.
            Err(RemoteError::NotFound) => return Err(RemoteError::Other),
            Err(err) => return Err(err),
        }
        let mut response = self
            .account
            .agent
            .delete(self.url(from, ""))
            .header("Authorization", format!("Bearer {token}"))
            .header("If-Match", str_of(&item, "eTag"))
            .call()
            .map_err(|err| self.account.unanswered(err))?;
        match response.status().as_u16() {
            // 412 is a file written since, which is a new one at the old name.
            200 | 204 | 404 | 412 => Ok(()),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        let url = self.url(path, "");
        let mut response = self.account.call(|agent, token| {
            agent
                .delete(&url)
                .header("Authorization", format!("Bearer {token}"))
                .call()
        })?;
        match response.status().as_u16() {
            200 | 204 | 404 => Ok(()),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// OneDrive deletes a folder with everything in it, so a folder that
    /// still holds anything is refused here, as a local `rmdir` refuses it.
    fn remove_dir(&mut self, path: &str) -> Result<()> {
        if !self.list(path)?.is_empty() {
            return Err(RemoteError::Other);
        }
        self.remove_file(path)
    }

    /// The shared folder itself is never made: a folder the user moved or
    /// deleted stays gone.
    fn make_dirs(&mut self, path: &str) -> Result<()> {
        let token = self.account.token(false)?;
        self.make_all(&token, &[path])?;
        if self.folders.contains_key(&join(&self.root, path)) {
            return Ok(());
        }
        // Something was there already, which may be a file.
        match self.kind(path)? {
            Some(Kind::Dir) => Ok(()),
            _ => Err(RemoteError::Exists),
        }
    }

    fn changed(&mut self) -> Result<bool> {
        let Some(mut url) = self.since.clone() else {
            self.watch_from_here()?;
            return Ok(true);
        };
        let mut ours = false;
        for _ in 0..MAX_CHANGE_PAGES {
            let mut response = self.get(&url)?;
            let page = match response.status().as_u16() {
                200 => self.account.json(&mut response)?,
                // The link is too old to answer from.
                410 => break,
                _ => return Err(self.account.refused(&mut response)),
            };
            ours |= page
                .get("value")
                .and_then(Value::as_array)
                .into_iter()
                .flatten()
                .any(|item| self.is_ours(item));
            if let Some(since) = self.link(&page, "@odata.deltaLink")? {
                if ours {
                    self.watch_from(Some(since))?;
                } else {
                    self.since = Some(since);
                }
                return Ok(ours);
            }
            match self.link(&page, "@odata.nextLink")? {
                Some(next) => url = next,
                None => break,
            }
        }
        self.watch_from_here()?;
        Ok(true)
    }

    fn take_renewed_sign_in(&mut self) -> Option<String> {
        self.account.take_renewed()
    }

    fn take_failures(&mut self) -> Option<String> {
        self.account.take_failures()
    }
}

#[cfg(test)]
mod tests;
