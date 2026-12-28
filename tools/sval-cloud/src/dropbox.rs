// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A folder in the user's Dropbox, reached through Dropbox's HTTP API, so no
//! Dropbox client needs to run on this computer. The browser signs in and
//! holds the refresh token (desktop connectors spec §3); this turns it into access
//! tokens and never writes it down.
//!
//! The calls are Dropbox's v2 API as its documentation gives them: JSON
//! arguments in the body for an RPC call, in the `Dropbox-API-Arg` header
//! for a content call, and a 409 whose `error_summary` names the failure.

use crate::http::{self, in_parallel, read_json, str_of, Account, Response};
use crate::{join, timestamp_ms, Child, Kind, RemoteError, Result, Store};
use serde_json::{json, Value};

/// Sval's app on Dropbox, the one the phone apps sign in to
/// (`DropboxApp` in `mobile/ios/Sval/Shared.swift`). The key is public: the
/// app signs in with PKCE and holds no secret.
pub const APP_KEY: &str = "94ncbej3k9vjzo7";

/// Where each kind of call goes. Dropbox's own, except in tests, which
/// answer from a local server.
#[derive(Clone)]
struct Endpoints {
    token: String,
    rpc: String,
    content: String,
}

impl Endpoints {
    fn dropbox() -> Self {
        Endpoints {
            token: "https://api.dropboxapi.com/oauth2/token".into(),
            rpc: "https://api.dropboxapi.com/2/files/".into(),
            content: "https://content.dropboxapi.com/2/files/".into(),
        }
    }
}

pub struct DropboxStore {
    account: Account,
    ends: Endpoints,
    /// The folder, as a Dropbox path without its leading `/`. Empty for the
    /// root of the user's Dropbox.
    root: String,
}

/// How a call failed: Dropbox's answer for a 409, or the failure it maps to.
enum CallError {
    /// The `error_summary` of a 409, which says which failure of the call's
    /// own this is, such as `path/not_found/..`.
    Api(String),
    Remote(RemoteError),
}

impl From<RemoteError> for CallError {
    fn from(err: RemoteError) -> Self {
        CallError::Remote(err)
    }
}

/// The most files one commit may name.
const MAX_COMMITS: usize = 1000;

/// `err` with an API failure the caller did not expect as `Other`.
fn plain(err: CallError) -> RemoteError {
    match err {
        CallError::Api(_) => RemoteError::Other,
        CallError::Remote(err) => err,
    }
}

/// `value` as JSON for an HTTP header, which carries ASCII alone: every other
/// character is escaped, as Dropbox's documentation asks of
/// `Dropbox-API-Arg`.
fn header_json(value: &Value) -> String {
    let mut out = String::new();
    for ch in value.to_string().chars() {
        if ch.is_ascii() {
            out.push(ch);
        } else {
            let mut units = [0u16; 2];
            for unit in ch.encode_utf16(&mut units) {
                out.push_str(&format!("\\u{unit:04x}"));
            }
        }
    }
    out
}

/// The `error_summary` of a 409's body.
fn summary(response: &mut Response) -> CallError {
    match read_json(response) {
        Ok(body) => CallError::Api(
            body.get("error_summary")
                .and_then(Value::as_str)
                .unwrap_or("")
                .to_owned(),
        ),
        Err(err) => CallError::Remote(err),
    }
}

fn download(
    account: &Account,
    ends: &Endpoints,
    token: &str,
    path: &str,
    limit: u64,
) -> Result<Vec<u8>> {
    let mut response = account
        .agent
        .post(format!("{}download", ends.content))
        .header("Authorization", format!("Bearer {token}"))
        .header("Dropbox-API-Arg", header_json(&json!({ "path": path })))
        .send_empty()
        .map_err(|err| account.unanswered(err))?;
    match response.status().as_u16() {
        200 => http::read_bytes(&mut response, limit),
        409 => Err(match summary(&mut response) {
            CallError::Api(s) if s.starts_with("path/not_found") => RemoteError::NotFound,
            other => plain(other),
        }),
        _ => Err(account.refused(&mut response)),
    }
}

/// What is at `path`, from its metadata.
fn metadata(account: &Account, ends: &Endpoints, token: &str, path: &str) -> Result<Option<Kind>> {
    let mut response = account
        .agent
        .post(format!("{}get_metadata", ends.rpc))
        .header("Authorization", format!("Bearer {token}"))
        .header("Content-Type", "application/json")
        .send(json!({ "path": path }).to_string())
        .map_err(|err| account.unanswered(err))?;
    match response.status().as_u16() {
        200 => Ok(kind_of(&account.json(&mut response)?)),
        409 => match summary(&mut response) {
            CallError::Api(s) if s.starts_with("path/not_found") => Ok(None),
            other => Err(plain(other)),
        },
        _ => Err(account.refused(&mut response)),
    }
}

/// The kind a metadata entry names.
fn kind_of(entry: &Value) -> Option<Kind> {
    match str_of(entry, ".tag") {
        "folder" => Some(Kind::Dir),
        "file" => Some(Kind::File),
        _ => None,
    }
}

impl DropboxStore {
    pub fn new(refresh_token: &str, root: &str) -> Self {
        Self::at(Endpoints::dropbox(), refresh_token, root)
    }

    fn at(ends: Endpoints, refresh_token: &str, root: &str) -> Self {
        DropboxStore {
            account: Account::new(
                ends.token.clone(),
                vec![("client_id", APP_KEY)],
                refresh_token,
            ),
            ends,
            root: root.to_owned(),
        }
    }

    /// `path` as Dropbox writes it: from a leading `/`, or empty for the
    /// root of the user's Dropbox.
    fn full(&self, path: &str) -> String {
        let joined = join(&self.root, path);
        if joined.is_empty() {
            joined
        } else {
            format!("/{joined}")
        }
    }

    /// Calls the RPC endpoint `name` with `arg`.
    fn rpc(&mut self, name: &str, arg: &Value) -> std::result::Result<Value, CallError> {
        let url = format!("{}{name}", self.ends.rpc);
        let mut response = self.account.call(|agent, token| {
            agent
                .post(&url)
                .header("Authorization", format!("Bearer {token}"))
                .header("Content-Type", "application/json")
                .send(arg.to_string())
        })?;
        match response.status().as_u16() {
            200 => Ok(self.account.json(&mut response)?),
            409 => Err(summary(&mut response)),
            _ => Err(self.account.refused(&mut response).into()),
        }
    }

    /// Uploads the contents of one file to a session of its own, for a commit
    /// to name.
    fn upload(&self, token: &str, bytes: &[u8]) -> Result<String> {
        let mut response = self
            .account
            .agent
            .post(format!("{}upload_session/start", self.ends.content))
            .header("Authorization", format!("Bearer {token}"))
            .header("Dropbox-API-Arg", r#"{"close":true}"#)
            .header("Content-Type", "application/octet-stream")
            .send(bytes)
            .map_err(|err| self.account.unanswered(err))?;
        match response.status().as_u16() {
            200 => Ok(str_of(&self.account.json(&mut response)?, "session_id").to_owned()),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    fn write_batch(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        let token = self.account.token(false)?;
        let sessions = in_parallel(files, |(_, bytes)| self.upload(&token, bytes));
        let mut entries = Vec::with_capacity(files.len());
        for ((path, bytes), session) in files.iter().zip(sessions) {
            entries.push(json!({
                "cursor": { "session_id": session?, "offset": bytes.len() },
                "commit": { "path": self.full(path), "mode": "overwrite", "mute": true },
            }));
        }
        let answer = self
            .rpc(
                "upload_session/finish_batch_v2",
                &json!({ "entries": entries }),
            )
            .map_err(plain)?;
        let done = answer.get("entries").and_then(Value::as_array);
        let failure = match done {
            Some(done) if done.len() == files.len() => {
                match done.iter().find(|entry| str_of(entry, ".tag") != "success") {
                    Some(entry) => entry.get("failure").map_or("", |why| str_of(why, ".tag")),
                    None => return Ok(()),
                }
            }
            _ => "",
        };
        match failure {
            // Another commit to the account was under way: the next step
            // writes the files again.
            "too_many_write_operations" => Err(RemoteError::Unreachable),
            _ => Err(self.account.unexpected("commit_failed")),
        }
    }

    fn entries(&mut self, at: String) -> Result<Vec<Value>> {
        let mut page = match self.rpc("list_folder", &json!({ "path": at })) {
            Ok(page) => page,
            Err(CallError::Api(s)) if s.starts_with("path/not_found") => return Ok(Vec::new()),
            Err(err) => return Err(plain(err)),
        };
        let mut entries = Vec::new();
        loop {
            if let Some(Value::Array(more)) = page.get_mut("entries").map(Value::take) {
                entries.extend(more);
            }
            if page.get("has_more") != Some(&Value::Bool(true)) {
                return Ok(entries);
            }
            let cursor = page.get("cursor").cloned().unwrap_or(Value::Null);
            page = self
                .rpc("list_folder/continue", &json!({ "cursor": cursor }))
                .map_err(plain)?;
        }
    }
}

impl Store for DropboxStore {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        let full = self.full(path);
        if full.is_empty() {
            // The root of a Dropbox has no metadata; listing it says the
            // sign-in works.
            self.rpc("list_folder", &json!({ "path": "", "limit": 1 }))
                .map_err(plain)?;
            return Ok(Some(Kind::Dir));
        }
        match self.rpc("get_metadata", &json!({ "path": full })) {
            Ok(entry) => Ok(kind_of(&entry)),
            Err(CallError::Api(s)) if s.starts_with("path/not_found") => Ok(None),
            Err(err) => Err(plain(err)),
        }
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        let at = self.full(dir);
        Ok(self
            .entries(at)?
            .iter()
            .filter_map(|entry| {
                let name = str_of(entry, "name").to_owned();
                match str_of(entry, ".tag") {
                    "file" => Some(Child {
                        name,
                        kind: Kind::File,
                        size: entry.get("size").and_then(Value::as_u64).unwrap_or(0),
                        // Dropbox gives each revision of a file its own `rev`.
                        version: str_of(entry, "rev").to_owned(),
                        modified_ms: timestamp_ms(str_of(entry, "server_modified")).unwrap_or(0),
                    }),
                    "folder" => Some(Child {
                        name,
                        kind: Kind::Dir,
                        size: 0,
                        version: String::new(),
                        modified_ms: 0,
                    }),
                    _ => None,
                }
            })
            .collect())
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return paths.iter().map(|_| Err(err.clone())).collect(),
        };
        let (account, ends) = (&self.account, &self.ends);
        in_parallel(paths, |&(path, limit)| {
            download(account, ends, &token, &self.full(path), limit)
        })
    }

    /// Each lookup is its own request, so they run as many at a time as
    /// downloads do: one after another, a folder of many entries outlasts
    /// the request's deadline.
    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        let token = match self.account.token(false) {
            Ok(token) => token,
            Err(err) => return paths.iter().map(|_| Err(err.clone())).collect(),
        };
        let (account, ends) = (&self.account, &self.ends);
        in_parallel(paths, |path| {
            metadata(account, ends, &token, &self.full(path))
        })
    }

    /// Dropbox commits an upload whole, so no reader sees half of it, and
    /// makes the folders on the way.
    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        let arg = json!({ "path": self.full(path), "mode": "overwrite", "mute": true });
        let url = format!("{}upload", self.ends.content);
        let mut response = self.account.call(|agent, token| {
            agent
                .post(&url)
                .header("Authorization", format!("Bearer {token}"))
                .header("Dropbox-API-Arg", header_json(&arg))
                .header("Content-Type", "application/octet-stream")
                .send(bytes)
        })?;
        match response.status().as_u16() {
            200 => Ok(()),
            _ => Err(self.account.refused(&mut response)),
        }
    }

    /// Dropbox refuses commits made to one account at once, and takes the
    /// contents of many files at once, so the contents go up first and one
    /// call commits them all.
    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        if let [(path, bytes)] = files {
            return self.write(path, bytes);
        }
        for files in files.chunks(MAX_COMMITS) {
            self.write_batch(files)?;
        }
        Ok(())
    }

    /// Dropbox refuses a move onto anything already at `to` unless asked to
    /// rename around it, which this never asks.
    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        let arg = json!({ "from_path": self.full(from), "to_path": self.full(to) });
        match self.rpc("move_v2", &arg) {
            Ok(_) => Ok(()),
            Err(CallError::Api(s)) if s.starts_with("from_lookup/not_found") => {
                Err(RemoteError::NotFound)
            }
            Err(CallError::Api(s)) if s.starts_with("to/conflict") => Err(RemoteError::Exists),
            Err(err) => Err(plain(err)),
        }
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        match self.rpc("delete_v2", &json!({ "path": self.full(path) })) {
            Ok(_) => Ok(()),
            Err(CallError::Api(s)) if s.starts_with("path_lookup/not_found") => Ok(()),
            Err(err) => Err(plain(err)),
        }
    }

    /// Dropbox deletes a folder with everything in it, so a folder that
    /// still holds anything is refused here, as a local `rmdir` refuses it.
    fn remove_dir(&mut self, path: &str) -> Result<()> {
        if !self.list(path)?.is_empty() {
            return Err(RemoteError::Other);
        }
        self.remove_file(path)
    }

    fn make_dirs(&mut self, path: &str) -> Result<()> {
        if path.is_empty() {
            return Ok(());
        }
        // Dropbox makes the folders on the way to the one it is asked for.
        match self.rpc("create_folder_v2", &json!({ "path": self.full(path) })) {
            Ok(_) => Ok(()),
            Err(CallError::Api(s)) if s.starts_with("path/conflict/folder") => Ok(()),
            Err(CallError::Api(s)) if s.starts_with("path/conflict") => Err(RemoteError::Exists),
            Err(err) => Err(plain(err)),
        }
    }

    fn take_failures(&mut self) -> Option<String> {
        self.account.take_failures()
    }
}

#[cfg(test)]
mod tests;
