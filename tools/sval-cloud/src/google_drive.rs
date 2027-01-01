// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A folder in the user's Google Drive, reached through the Drive API
//! (cloud connectors spec §7). Sval holds the `drive.file` permission, so
//! the only files Google shows it are the ones Sval made, on any device.
//!
//! Drive names items by id and lets one folder hold several of the same
//! name. The store keeps what Google last said of every file of Sval's,
//! works out paths from that, and asks the change feed what to alter in it.

use crate::http::{encoded, in_parallel, read_bytes, str_of, Account, Response};
use crate::{join, split, timestamp_ms, Child, Kind, RemoteError, Result, Store};
use serde_json::{json, Value};
use std::collections::{BTreeMap, BTreeSet, HashMap};

/// What Sval asks for: the files it makes, and no others in the drive.
pub const SCOPE: &str = "https://www.googleapis.com/auth/drive.file";

/// Where Google gives access tokens.
pub(crate) const TOKEN_URL: &str = "https://oauth2.googleapis.com/token";

/// The most pages of changes followed before everything is listed afresh.
const MAX_CHANGE_PAGES: usize = 5;

/// The largest file sent in one request with its name. Google has a larger
/// one sent in two ("Upload file data").
const MAX_MULTIPART_BYTES: usize = 5 * 1000 * 1000;

const FOLDER: &str = "application/vnd.google-apps.folder";

/// What is read of each file.
const FIELDS: &str = "id,name,mimeType,parents,size,md5Checksum,modifiedTime,createdTime,trashed";

/// An app registration with Google, which gives each platform its own. All
/// of Sval's are in one Google Cloud project, so each sees the files the
/// others made.
#[derive(Clone, Copy)]
pub struct Client {
    pub id: &'static str,
    /// Google gives one to a desktop app, and asks for it with each token
    /// though it says such an app can't keep it confidential.
    pub secret: Option<&'static str>,
}

/// The desktop's registration. `secret` comes from the build, which keeps it
/// out of the source, as Google's OAuth policies ask.
pub const fn desktop(secret: Option<&'static str>) -> Client {
    Client {
        id: "929884126485-jalol67uc8qa374jujdl6ge8l3vvrevl.apps.googleusercontent.com",
        secret,
    }
}

/// The iPhone app's registration.
pub const IOS: Client = Client {
    id: "929884126485-dhinebsbuk0ed5r4vt7r155cng17l7d1.apps.googleusercontent.com",
    secret: None,
};

/// Where calls go. Google's own, except in tests, which answer from a local
/// server.
#[derive(Clone)]
struct Endpoints {
    token: String,
    api: String,
    upload: String,
}

impl Endpoints {
    fn google() -> Self {
        Endpoints {
            token: TOKEN_URL.into(),
            api: "https://www.googleapis.com/drive/v3".into(),
            upload: "https://www.googleapis.com/upload/drive/v3".into(),
        }
    }
}

/// What Google says of one file.
#[derive(Debug, Clone, PartialEq, Eq)]
struct Item {
    name: String,
    parent: Option<String>,
    kind: Kind,
    size: u64,
    /// The MD5 of the file's bytes.
    version: String,
    modified_ms: i64,
    /// RFC 3339 in UTC, which sorts as text.
    created: String,
}

impl Item {
    fn read(file: &Value) -> Item {
        let mime = str_of(file, "mimeType");
        let kind = if mime == FOLDER {
            Kind::Dir
        } else if mime.starts_with("application/vnd.google-apps.") {
            // A shortcut, or a document of Google's that has no bytes.
            Kind::Link
        } else {
            Kind::File
        };
        Item {
            name: str_of(file, "name").to_owned(),
            parent: file["parents"][0].as_str().map(str::to_owned),
            kind,
            size: str_of(file, "size").parse().unwrap_or(0),
            version: str_of(file, "md5Checksum").to_owned(),
            modified_ms: timestamp_ms(str_of(file, "modifiedTime")).unwrap_or(0),
            created: str_of(file, "createdTime").to_owned(),
        }
    }
}

/// Every file of Sval's in the drive, and where each is.
#[derive(Default)]
struct Files {
    /// Where the next question of what changed starts.
    since: String,
    items: HashMap<String, Item>,
    /// The ids at each path, oldest first. Two devices that make one folder
    /// at the same moment make two, which read as one.
    at: HashMap<String, Vec<String>>,
    /// The names in each folder.
    inside: HashMap<String, BTreeSet<String>>,
}

impl Files {
    /// Works out every path. A file whose folder Google doesn't show Sval,
    /// as the drive's own root is not shown, is at the top.
    fn index(&mut self) {
        self.at.clear();
        self.inside.clear();
        let mut held: HashMap<&str, Vec<&String>> = HashMap::new();
        for (id, item) in &self.items {
            // No path can name one of these.
            if item.name.is_empty() || item.name.contains('/') {
                continue;
            }
            let parent = item.parent.as_deref().unwrap_or("");
            let parent = match self.items.contains_key(parent) {
                true => parent,
                false => "",
            };
            held.entry(parent).or_default().push(id);
        }
        let mut next = vec![("", String::new())];
        while let Some((folder, path)) = next.pop() {
            for id in held.remove(folder).into_iter().flatten() {
                let item = &self.items[id];
                let to = join(&path, &item.name);
                self.at.entry(to.clone()).or_default().push(id.clone());
                self.inside
                    .entry(path.clone())
                    .or_default()
                    .insert(item.name.clone());
                if item.kind == Kind::Dir {
                    next.push((id, to));
                }
            }
        }
        for ids in self.at.values_mut() {
            ids.sort_by_key(|id| (&self.items[id].created, id.clone()));
        }
    }

    /// The folder at `path` to write in: the oldest, so that every device
    /// writes in the same one. None when there is none.
    fn folder(&self, path: &str) -> Option<&str> {
        let ids = self.at.get(path)?;
        let is_dir = |id: &&String| self.items[*id].kind == Kind::Dir;
        ids.iter().find(is_dir).map(String::as_str)
    }

    /// The id and item at `path`. Of several files the newest is read, as if
    /// it had replaced the rest.
    fn get(&self, path: &str) -> Option<(&str, &Item)> {
        let id = match self.folder(path) {
            Some(id) => id,
            None => self.at.get(path)?.last()?,
        };
        Some((id, &self.items[id]))
    }

    fn kind(&self, path: &str) -> Option<Kind> {
        match path.is_empty() {
            true => Some(Kind::Dir),
            false => self.get(path).map(|(_, item)| item.kind),
        }
    }
}

/// One file to send: over the one with an id, or as a new one.
enum Target<'a> {
    Over(&'a str),
    New {
        folder: Option<&'a str>,
        name: &'a str,
    },
}

pub struct GoogleDriveStore {
    account: Account,
    ends: Endpoints,
    /// The folder's path. Empty for the top, where the folders Sval made are.
    root: String,
    files: Option<Files>,
    /// Whether this store wrote anything since [`Store::changed`] was asked.
    wrote: bool,
}

/// `text` as a string in a search query.
fn quoted(text: &str) -> String {
    format!("'{}'", text.replace('\\', "\\\\").replace('\'', "\\'"))
}

fn bearer(token: &str) -> String {
    format!("Bearer {token}")
}

impl GoogleDriveStore {
    pub fn new(client: Client, refresh_token: &str, root: &str) -> Self {
        Self::at(Endpoints::google(), client, refresh_token, root)
    }

    fn at(ends: Endpoints, client: Client, refresh_token: &str, root: &str) -> Self {
        let mut fields = vec![("client_id", client.id)];
        fields.extend(client.secret.map(|secret| ("client_secret", secret)));
        GoogleDriveStore {
            account: Account::new(ends.token.clone(), fields, refresh_token),
            ends,
            root: root.trim_matches('/').to_owned(),
            files: None,
            wrote: false,
        }
    }

    fn get(&mut self, path: &str, query: &[(&str, &str)]) -> Result<Response> {
        let url = address(&self.ends.api, path, query);
        self.account.call(|agent, token| {
            agent
                .get(&url)
                .header("Authorization", bearer(token))
                .call()
        })
    }

    fn get_json(&mut self, path: &str, query: &[(&str, &str)]) -> Result<Value> {
        let mut response = self.get(path, query)?;
        match response.status().as_u16() {
            200 => self.account.json(&mut response),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// Where a question of what changed from here on starts.
    fn present(&mut self) -> Result<String> {
        let answer = self.get_json("/changes/startPageToken", &[])?;
        match str_of(&answer, "startPageToken") {
            "" => Err(self.account.unexpected("no_start_page_token")),
            token => Ok(token.to_owned()),
        }
    }

    /// The files a search finds.
    fn search(&mut self, query: &str) -> Result<HashMap<String, Item>> {
        let fields = format!("nextPageToken,files({FIELDS})");
        let mut found = HashMap::new();
        let mut page = String::new();
        loop {
            let mut ask = vec![("q", query), ("fields", &fields), ("pageSize", "1000")];
            if !page.is_empty() {
                ask.push(("pageToken", &page));
            }
            let answer = self.get_json("/files", &ask)?;
            for file in answer["files"].as_array().into_iter().flatten() {
                found.insert(str_of(file, "id").to_owned(), Item::read(file));
            }
            page = str_of(&answer, "nextPageToken").to_owned();
            if page.is_empty() {
                return Ok(found);
            }
        }
    }

    /// Lists every file of Sval's, unless that is already held.
    fn ready(&mut self) -> Result<&Files> {
        if self.files.is_none() {
            // Asked first, so that a change made during the listing is
            // reported afterwards.
            let since = self.present()?;
            let mut files = Files {
                since,
                items: self.search("trashed=false")?,
                ..Files::default()
            };
            files.index();
            self.files = Some(files);
        }
        self.files.as_ref().ok_or(RemoteError::Other)
    }

    /// Takes in what Google answered to the writes it took: each file's id,
    /// and what it is, or None when it is gone.
    fn wrote(&mut self, written: Vec<(String, Option<Item>)>) {
        self.wrote |= !written.is_empty();
        if let Some(files) = &mut self.files {
            for (id, item) in written {
                match item {
                    Some(item) => files.items.insert(id, item),
                    None => files.items.remove(&id),
                };
            }
            files.index();
        }
    }

    /// The file in Google's answer to a call that made or altered one.
    fn answered(&self, mut response: Response) -> Result<(String, Option<Item>)> {
        match response.status().as_u16() {
            200 | 201 => {
                let file = self.account.json(&mut response)?;
                Ok((str_of(&file, "id").to_owned(), Some(Item::read(&file))))
            }
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// Sends one file's bytes.
    fn send(&self, token: &str, to: &Target, bytes: &[u8]) -> Result<(String, Option<Item>)> {
        let agent = &self.account.agent;
        let (path, about) = match to {
            Target::Over(id) => (format!("/files/{}", encoded(id)), json!({})),
            Target::New { folder, name } => ("/files".to_owned(), about(name, *folder)),
        };
        let parted = bytes.len() <= MAX_MULTIPART_BYTES;
        let how = if parted { "multipart" } else { "resumable" };
        let query = [("uploadType", how), ("fields", FIELDS)];
        let url = address(&self.ends.upload, &path, &query);
        let call = match to {
            Target::Over(_) => agent.patch(&url),
            Target::New { .. } => agent.post(&url),
        }
        .header("Authorization", bearer(token));
        if parted {
            // Nothing in the JSON part can hold the boundary, and the last
            // part is the file, so bytes that do hold it are the only hazard.
            let boundary = boundary_for(bytes);
            let mut body = format!(
                "--{boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n{about}\r\n\
                 --{boundary}\r\nContent-Type: application/octet-stream\r\n\r\n"
            )
            .into_bytes();
            body.extend_from_slice(bytes);
            body.extend_from_slice(format!("\r\n--{boundary}--").as_bytes());
            let kind = format!("multipart/related; boundary={boundary}");
            let response = call
                .header("Content-Type", kind)
                .send(&body[..])
                .map_err(|err| self.account.unanswered(err))?;
            return self.answered(response);
        }
        let mut begun = call
            .header("Content-Type", "application/json; charset=UTF-8")
            .header("X-Upload-Content-Type", "application/octet-stream")
            .send(about.to_string())
            .map_err(|err| self.account.unanswered(err))?;
        if begun.status().as_u16() != 200 {
            return Err(self.account.refused(&mut begun));
        }
        // The address is the permission to send the bytes, so it is followed
        // only to Google.
        let to = begun
            .headers()
            .get("location")
            .and_then(|to| to.to_str().ok())
            .filter(|to| to.starts_with(&format!("{}/", self.ends.upload)))
            .ok_or_else(|| self.account.unexpected("upload_elsewhere"))?;
        let response = agent
            .put(to)
            .send(bytes)
            .map_err(|err| self.account.unanswered(err))?;
        self.answered(response)
    }

    /// Makes every folder in `dirs` and each on the way to it, one depth at
    /// a time. The shared folder itself is never made: a folder the user
    /// moved or deleted stays gone.
    fn make_all(&mut self, token: &str, dirs: &[&str]) -> Result<()> {
        let root = self.root.clone();
        match self.ready()?.kind(&root) {
            Some(Kind::Dir) => {}
            _ => return Err(RemoteError::NotFound),
        }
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
            let files = self.ready()?;
            let mut wanted = Vec::new();
            for dir in at_depth {
                let at = join(&root, dir);
                match files.kind(&at) {
                    Some(Kind::Dir) => {}
                    Some(_) => return Err(RemoteError::Exists),
                    None => {
                        let (parent, name) = split(&at);
                        let folder = files.folder(parent).map(str::to_owned);
                        wanted.push((folder, name.to_owned()));
                    }
                }
            }
            let url = address(&self.ends.api, "/files", &[("fields", FIELDS)]);
            let made = in_parallel(&wanted, |(folder, name)| {
                let mut body = about(name, folder.as_deref());
                body["mimeType"] = FOLDER.into();
                let response = self
                    .account
                    .agent
                    .post(&url)
                    .header("Authorization", bearer(token))
                    .header("Content-Type", "application/json; charset=UTF-8")
                    .send(body.to_string())
                    .map_err(|err| self.account.unanswered(err))?;
                self.answered(response)
            });
            self.took(made)?;
        }
        Ok(())
    }

    /// Takes in the writes that worked, and answers the first failure. After
    /// one, what is held may be what led to it, so it is let go.
    fn took(&mut self, answers: Vec<Result<(String, Option<Item>)>>) -> Result<()> {
        let mut failed = None;
        let mut written = Vec::new();
        for answer in answers {
            match answer {
                Ok(one) => written.push(one),
                Err(err) => failed = failed.or(Some(err)),
            }
        }
        self.wrote(written);
        match failed {
            Some(err) => {
                self.files = None;
                Err(err)
            }
            None => Ok(()),
        }
    }

    fn write_once(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        let token = self.account.token(false)?;
        let root = self.root.clone();
        let held = self.ready()?;
        let homeless: Vec<&str> = files
            .iter()
            .map(|(path, _)| split(path).0)
            .filter(|dir| held.kind(&join(&root, dir)) != Some(Kind::Dir))
            .collect();
        if !homeless.is_empty() {
            self.make_all(&token, &homeless)?;
        }
        self.ready()?;
        let held = self.files.as_ref().ok_or(RemoteError::Other)?;
        let mut sends = Vec::new();
        let ats: Vec<String> = files.iter().map(|(path, _)| join(&root, path)).collect();
        for (at, (_, bytes)) in ats.iter().zip(files) {
            let to = match held.get(at) {
                Some((id, item)) if item.kind == Kind::File => Target::Over(id),
                Some(_) => return Err(RemoteError::Other),
                None => {
                    let (parent, name) = split(at);
                    let folder = held.folder(parent);
                    Target::New { folder, name }
                }
            };
            sends.push((to, *bytes));
        }
        let sent = in_parallel(&sends, |(to, bytes)| self.send(&token, to, bytes));
        self.took(sent)
    }

    /// Deletes the file with `id` for good, or puts it in the drive's trash.
    /// One already gone is not a failure.
    fn remove(&mut self, id: &str, for_good: bool) -> Result<()> {
        let url = address(&self.ends.api, &format!("/files/{}", encoded(id)), &[]);
        let mut response = self.account.call(|agent, token| match for_good {
            true => agent
                .delete(&url)
                .header("Authorization", bearer(token))
                .call(),
            false => agent
                .patch(&url)
                .header("Authorization", bearer(token))
                .header("Content-Type", "application/json; charset=UTF-8")
                .send(json!({ "trashed": true }).to_string()),
        })?;
        match response.status().as_u16() {
            200 | 204 | 404 => {
                self.wrote(vec![(id.to_owned(), None)]);
                Ok(())
            }
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// What is named `name` in the folder with `id`, asked of Google.
    fn named(&mut self, folder: Option<&str>, name: &str) -> Result<HashMap<String, Item>> {
        let folder = quoted(folder.unwrap_or("root"));
        self.search(&format!(
            "name={} and {folder} in parents and trashed=false",
            quoted(name)
        ))
    }

    /// Gives the file with `id` a new name, and moves it from one folder to
    /// another if they differ.
    fn rename(&mut self, id: &str, name: &str, from: Option<&str>, to: Option<&str>) -> Result<()> {
        let mut query = vec![("fields", FIELDS)];
        if from != to {
            query.push(("addParents", to.unwrap_or("root")));
            query.push(("removeParents", from.unwrap_or("root")));
        }
        let url = address(&self.ends.api, &format!("/files/{}", encoded(id)), &query);
        let response = self.account.call(|agent, token| {
            agent
                .patch(&url)
                .header("Authorization", bearer(token))
                .header("Content-Type", "application/json; charset=UTF-8")
                .send(json!({ "name": name }).to_string())
        })?;
        let answer = self.answered(response);
        self.took(vec![answer])
    }

    /// Takes in every change since the last question. None when the question
    /// is too old to answer, and only a fresh listing can tell.
    fn follow(&mut self) -> Result<Option<bool>> {
        let Some(files) = &self.files else {
            return Ok(None);
        };
        let mut page = files.since.clone();
        if self.present()? == page {
            return Ok(Some(false));
        }
        let fields =
            format!("nextPageToken,newStartPageToken,changes(fileId,removed,file({FIELDS}))");
        let mut told = Vec::new();
        for _ in 0..MAX_CHANGE_PAGES {
            let ask = [
                ("pageToken", page.as_str()),
                ("fields", &fields),
                ("pageSize", "1000"),
            ];
            let mut response = self.get("/changes", &ask)?;
            let answer = match response.status().as_u16() {
                200 => self.account.json(&mut response)?,
                400 | 404 | 410 => return Ok(None),
                _ => return Err(self.account.refused(&mut response)),
            };
            for change in answer["changes"].as_array().into_iter().flatten() {
                let file = &change["file"];
                let gone = change["removed"] == true || file["trashed"] == true;
                let now = (!gone && file.is_object()).then(|| Item::read(file));
                told.push((str_of(change, "fileId").to_owned(), now));
            }
            let since = str_of(&answer, "newStartPageToken");
            if !since.is_empty() {
                return self.take_in(told, since).map(Some);
            }
            page = str_of(&answer, "nextPageToken").to_owned();
            if page.is_empty() {
                return Ok(None);
            }
        }
        Ok(None)
    }

    /// Alters what is held by the changes `told`, and says whether any did.
    /// Google reports a folder that came, went or moved without what is in
    /// it, so one has everything listed again. The changes go over that
    /// listing too: they aren't told twice, and it may not show them yet.
    fn take_in(&mut self, told: Vec<(String, Option<Item>)>, since: &str) -> Result<bool> {
        let Some(files) = &self.files else {
            return Ok(true);
        };
        let is_dir = |item: Option<&Item>| item.is_some_and(|i| i.kind == Kind::Dir);
        let altered = |(id, now): &&(String, Option<Item>)| files.items.get(id) != now.as_ref();
        let changed = told.iter().any(|one| altered(&one));
        let moved = told
            .iter()
            .filter(altered)
            .any(|(id, now)| is_dir(files.items.get(id)) || is_dir(now.as_ref()));
        let listed = match moved {
            true => Some(self.search("trashed=false")?),
            false => None,
        };
        let Some(files) = &mut self.files else {
            return Ok(true);
        };
        if let Some(listed) = listed {
            files.items = listed;
        }
        for (id, now) in told {
            match now {
                Some(item) => files.items.insert(id, item),
                None => files.items.remove(&id),
            };
        }
        files.since = since.to_owned();
        files.index();
        Ok(changed)
    }
}

/// What a file about to be made is told to be.
fn about(name: &str, folder: Option<&str>) -> Value {
    match folder {
        Some(folder) => json!({ "name": name, "parents": [folder] }),
        None => json!({ "name": name }),
    }
}

/// A boundary that `bytes` don't hold.
fn boundary_for(bytes: &[u8]) -> String {
    let mut boundary = "sval-part".to_owned();
    while bytes
        .windows(boundary.len())
        .any(|part| part == boundary.as_bytes())
    {
        boundary.push('-');
        boundary.push_str(&bytes.len().to_string());
    }
    boundary
}

fn address(base: &str, path: &str, query: &[(&str, &str)]) -> String {
    let query: Vec<String> = query
        .iter()
        .map(|(name, value)| format!("{name}={}", encoded(value).replace('/', "%2F")))
        .collect();
    match query.is_empty() {
        true => format!("{base}{path}"),
        false => format!("{base}{path}?{}", query.join("&")),
    }
}

impl Store for GoogleDriveStore {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        let at = join(&self.root, path);
        Ok(self.ready()?.kind(&at))
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        let at = join(&self.root, dir);
        let files = self.ready()?;
        let names = files.inside.get(&at).into_iter().flatten();
        Ok(names
            .filter_map(|name| files.get(&join(&at, name)))
            .map(|(_, item)| Child {
                name: item.name.clone(),
                kind: item.kind,
                size: item.size,
                version: item.version.clone(),
                modified_ms: item.modified_ms,
            })
            .collect())
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        let all = |err: RemoteError| paths.iter().map(|_| Err(err.clone())).collect();
        let root = self.root.clone();
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return all(err),
        };
        let files = match self.ready() {
            Ok(files) => files,
            Err(err) => return all(err),
        };
        let wanted: Vec<(Option<String>, u64)> = paths
            .iter()
            .map(|(path, limit)| {
                let found = files.get(&join(&root, path));
                let file = found.filter(|(_, item)| item.kind == Kind::File);
                (file.map(|(id, _)| id.to_owned()), *limit)
            })
            .collect();
        let read = in_parallel(&wanted, |(id, limit)| {
            let id = id.as_deref().ok_or(RemoteError::NotFound)?;
            let path = format!("/files/{}", encoded(id));
            let mut response = self
                .account
                .agent
                .get(address(&self.ends.api, &path, &[("alt", "media")]))
                .header("Authorization", bearer(&token))
                .call()
                .map_err(|err| self.account.unanswered(err))?;
            match response.status().as_u16() {
                200 => read_bytes(&mut response, *limit),
                _ => Err(self.account.refused(&mut response)),
            }
        });
        if read.iter().any(Result::is_err) {
            self.files = None;
        }
        read
    }

    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        self.write_all(&[(path, bytes)])
    }

    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        match self.write_once(files) {
            // A file or folder held here is gone from the drive. What is
            // held was let go, so this looks again.
            Err(RemoteError::NotFound) => self.write_once(files),
            wrote => wrote,
        }
    }

    /// Drive lets two files have one name, so nothing it does refuses the
    /// second. This looks first, and looks again once the file is there: of
    /// two devices that got past the first look together, both see both
    /// files, and the one whose file has the higher id takes its own back.
    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        let (from, to) = (join(&self.root, from), join(&self.root, to));
        let (parent, name) = split(&to);
        let files = self.ready()?;
        let (id, item) = files.get(&from).ok_or(RemoteError::NotFound)?;
        if item.kind != Kind::File {
            return Err(RemoteError::Other);
        }
        let (id, old, source) = (id.to_owned(), item.name.clone(), item.parent.clone());
        let target = files.folder(parent).map(str::to_owned);
        if target.is_none() && !parent.is_empty() {
            return Err(RemoteError::Other);
        }
        if !self.named(target.as_deref(), name)?.is_empty() {
            return Err(RemoteError::Exists);
        }
        let (source, target) = (source.as_deref(), target.as_deref());
        self.rename(&id, name, source, target)?;
        let there = self.named(target, name)?;
        if there.keys().any(|other| *other < id) {
            self.rename(&id, &old, target, source)?;
            return Err(RemoteError::Exists);
        }
        Ok(())
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        let at = join(&self.root, path);
        let files = self.ready()?;
        if files.kind(&at) == Some(Kind::Dir) {
            return Err(RemoteError::Other);
        }
        let ids = files.at.get(&at).cloned().unwrap_or_default();
        ids.iter().try_for_each(|id| self.remove(id, true))
    }

    /// Google deletes a folder with everything in it, which can be files of
    /// the user's that Sval is never shown. So a folder goes to the trash,
    /// where the user can get them back.
    fn remove_dir(&mut self, path: &str) -> Result<()> {
        if !self.list(path)?.is_empty() {
            return Err(RemoteError::Other);
        }
        let at = join(&self.root, path);
        let ids = self.ready()?.at.get(&at).cloned().unwrap_or_default();
        for id in ids {
            let inside = format!("{} in parents and trashed=false", quoted(&id));
            if !self.search(&inside)?.is_empty() {
                self.files = None;
                return Err(RemoteError::Other);
            }
            self.remove(&id, false)?;
        }
        Ok(())
    }

    fn make_dirs(&mut self, path: &str) -> Result<()> {
        let token = self.account.token(false)?;
        self.make_all(&token, &[path])
    }

    fn changed(&mut self) -> Result<bool> {
        let wrote = std::mem::take(&mut self.wrote);
        match self.follow() {
            Ok(Some(changed)) => Ok(changed || wrote),
            Ok(None) => {
                self.files = None;
                self.ready()?;
                Ok(true)
            }
            Err(err) => {
                self.files = None;
                Err(err)
            }
        }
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
