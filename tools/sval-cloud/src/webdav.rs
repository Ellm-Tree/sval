// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A folder on a WebDAV server (RFC 4918), such as a Nextcloud or a NAS
//! (cloud connectors spec §8). Each request carries the user name and
//! password, so Sval reaches the server over HTTPS alone and follows no
//! redirect, which could take the password to another host.

use crate::http::{encoded, in_parallel, read_bytes, Contact, Response, Trust};
use crate::{join, split, temporary, Child, Kind, RemoteError, Result, Store};
use base64::Engine;
use roxmltree::{Document, Node};
use std::collections::{BTreeSet, HashSet};
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};
use std::time::{SystemTime, UNIX_EPOCH};
use ureq::http::Request;

/// The properties a listing asks for.
const PROPFIND: &str = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\
<d:propfind xmlns:d=\"DAV:\"><d:prop><d:resourcetype/><d:getcontentlength/>\
<d:getetag/><d:getlastmodified/></d:prop></d:propfind>";

const DAV: &str = "DAV:";

/// How long after a change a file's `ETag` is taken to be its own. Both times
/// are whole seconds, so more than one apart is a later second.
const SETTLED_MS: i64 = 1000;

/// The largest file moved by a copy, which is held in memory. It is the
/// largest the desktop's helper reads or writes (`MAX_FILE_BYTES` there).
const MAX_COPY_BYTES: u64 = 32 * 1024 * 1024;

/// The largest listing read.
const MAX_LISTING_BYTES: u64 = 16 * 1024 * 1024;

pub struct WebDavStore {
    contact: Contact,
    /// `https://host[:port]`.
    origin: String,
    /// The folder's path on the server, without a `/` at either end.
    root: String,
    authorization: String,
    /// The directories looked through for temporary files left behind.
    swept: HashSet<String>,
    /// Whether the server can't move a file: see [`WebDavStore::rename`].
    no_moves: AtomicBool,
}

/// One `response` of a multistatus answer.
struct Entry {
    /// The decoded path its address names, without a `/` at either end.
    path: String,
    kind: Kind,
    size: u64,
    version: String,
    modified_ms: i64,
}

impl WebDavStore {
    /// The folder at `path` on `host`, which may end in `:port`.
    pub fn new(host: &str, path: &str, username: &str, password: &str) -> Self {
        Self::at(&format!("https://{host}"), path, username, password)
    }

    fn at(origin: &str, path: &str, username: &str, password: &str) -> Self {
        WebDavStore {
            contact: Contact::new(Trust::Device),
            origin: origin.to_owned(),
            root: path.trim_matches('/').to_owned(),
            authorization: basic(username, password),
            swept: HashSet::new(),
            no_moves: AtomicBool::new(false),
        }
    }

    fn url(&self, path: &str) -> String {
        format!("{}/{}", self.origin, encoded(&join(&self.root, path)))
    }

    /// The address of the directory `path`. Some servers redirect one that
    /// doesn't end in `/`.
    fn dir_url(&self, path: &str) -> String {
        let url = self.url(path);
        if url.ends_with('/') {
            url
        } else {
            url + "/"
        }
    }

    fn call(
        &self,
        method: &str,
        url: &str,
        headers: &[(&str, &str)],
        body: Option<&[u8]>,
    ) -> Result<Response> {
        self.contact.may_call()?;
        let mut request = Request::builder()
            .method(method)
            .uri(url)
            .header("Authorization", &self.authorization);
        for (name, value) in headers {
            request = request.header(*name, *value);
        }
        let agent = &self.contact.agent;
        let bad = |_| self.contact.unexpected("bad_address");
        let answer = match body {
            Some(body) => {
                let request = request.body(body).map_err(bad)?;
                agent.run(
                    agent
                        .configure_request(request)
                        .max_redirects(0)
                        .max_redirects_will_error(false)
                        .build(),
                )
            }
            None => {
                let request = request.body(()).map_err(bad)?;
                agent.run(
                    agent
                        .configure_request(request)
                        .max_redirects(0)
                        .max_redirects_will_error(false)
                        .build(),
                )
            }
        };
        answer.map_err(|err| self.contact.unanswered(err))
    }

    /// The failure `response` means.
    fn refused(&self, mut response: Response) -> RemoteError {
        let error = self.contact.refused(&mut response);
        match response.status().as_u16() {
            // Another client holds a lock on it, for a while.
            423 => RemoteError::Unreachable,
            _ => error,
        }
    }

    /// Asks for the properties of what is at `url` and, for `depth` 1, of
    /// what is directly in it. None when nothing is there.
    fn propfind(&self, url: &str, depth: &str) -> Result<Option<Vec<Entry>>> {
        let headers = [
            ("Depth", depth),
            ("Content-Type", "application/xml; charset=utf-8"),
        ];
        let mut response = self.call("PROPFIND", url, &headers, Some(PROPFIND.as_bytes()))?;
        match response.status().as_u16() {
            207 => {}
            404 => return Ok(None),
            // A server that wants a directory's address to end in `/`.
            301 | 308 if !url.ends_with('/') && wants_slash(&response, url) => {
                return self.propfind(&format!("{url}/"), depth);
            }
            _ => return Err(self.refused(response)),
        }
        let answered = response.headers().get("date");
        let answered = answered.and_then(|date| http_date_ms(date.to_str().ok()?));
        let body = read_bytes(&mut response, MAX_LISTING_BYTES)?;
        entries(&body, answered)
            .map(Some)
            .ok_or_else(|| self.contact.unexpected("answer_not_multistatus"))
    }

    fn look(&self, path: &str) -> Result<Option<Kind>> {
        let url = if path.is_empty() {
            self.dir_url("")
        } else {
            self.url(path)
        };
        match self.propfind(&url, "0")? {
            None => Ok(None),
            Some(found) => match found.first() {
                Some(entry) => Ok(Some(entry.kind)),
                None => Err(self.contact.unexpected("answer_empty")),
            },
        }
    }

    fn children(&self, dir: &str) -> Result<Vec<Child>> {
        let Some(found) = self.propfind(&self.dir_url(dir), "1")? else {
            return Ok(Vec::new());
        };
        // The directory answers for itself as well as for what is in it. A
        // proxy may serve it below another path than the one the server
        // names, and then the directory is the shallowest answer.
        let asked = join(&self.root, dir);
        let itself = if found.iter().any(|entry| entry.path == asked) {
            asked
        } else {
            let shallowest = found.iter().min_by_key(|entry| depth_of(&entry.path));
            shallowest.map_or(asked, |entry| entry.path.clone())
        };
        Ok(found
            .into_iter()
            .filter(|entry| entry.path != itself)
            .map(|entry| Child {
                name: split(&entry.path).1.to_owned(),
                kind: entry.kind,
                size: entry.size,
                version: entry.version,
                modified_ms: entry.modified_ms,
            })
            .collect())
    }

    fn download(&self, path: &str, limit: u64) -> Result<Vec<u8>> {
        let mut response = self.call("GET", &self.url(path), &[], None)?;
        match response.status().as_u16() {
            200 => read_bytes(&mut response, limit),
            _ => Err(self.refused(response)),
        }
    }

    /// Uploads a file, or fails with `NotFound` when its directory is
    /// missing.
    fn put(&self, path: &str, bytes: &[u8]) -> Result<()> {
        let headers = [("Content-Type", "application/octet-stream")];
        let response = self.call("PUT", &self.url(path), &headers, Some(bytes))?;
        match response.status().as_u16() {
            // RFC 4918 §9.7.1 has a server answer 409 where the directory is
            // missing, and some answer 404.
            404 | 409 => Err(RemoteError::NotFound),
            200 | 201 | 204 => Ok(()),
            _ => Err(self.refused(response)),
        }
    }

    fn mkcols(&self, path: &str) -> Result<()> {
        let mut so_far = String::new();
        for part in path.split('/').filter(|part| !part.is_empty()) {
            so_far = join(&so_far, part);
            let response = self.call("MKCOL", &self.dir_url(&so_far), &[], None)?;
            match response.status().as_u16() {
                200 | 201 => {}
                // 405 is a server's answer for a name already in use. One
                // that may not be written to can answer otherwise for a
                // directory that is there.
                405 => {}
                _ => match self.look(&so_far) {
                    Ok(Some(Kind::Dir)) => {}
                    _ => return Err(self.refused(response)),
                },
            }
        }
        Ok(())
    }

    /// Moves a file, or says false when the server takes the address it is
    /// moved to for another server's (RFC 4918 §9.9.4). One behind a proxy
    /// that adds HTTPS does: it knows itself by another scheme and port, and
    /// Apache takes no address without them.
    fn rename(&self, from: &str, to: &str, replace: bool) -> Result<bool> {
        if self.no_moves.load(Relaxed) {
            return Ok(false);
        }
        let to = self.url(to);
        let headers = [
            ("Destination", to.as_str()),
            ("Overwrite", if replace { "T" } else { "F" }),
        ];
        let response = self.call("MOVE", &self.url(from), &headers, None)?;
        match response.status().as_u16() {
            200 | 201 | 204 => Ok(true),
            412 if !replace => Err(RemoteError::Exists),
            502 => {
                self.no_moves.store(true, Relaxed);
                Ok(false)
            }
            _ => Err(self.refused(response)),
        }
    }

    /// Moves a file on a server that can't, by a copy and a delete. A copy
    /// already there with the same bytes is what a try cut short left.
    fn copy_over(&self, from: &str, to: &str) -> Result<()> {
        let bytes = self.download(from, MAX_COPY_BYTES + 1)?;
        if bytes.len() as u64 > MAX_COPY_BYTES {
            return Err(self.contact.unexpected("file_too_large"));
        }
        match self.look(to)? {
            None => self.put(to, &bytes)?,
            Some(Kind::File) if self.download(to, bytes.len() as u64 + 1)? == bytes => {}
            Some(_) => return Err(RemoteError::Exists),
        }
        self.delete(&self.url(from))
    }

    fn delete(&self, url: &str) -> Result<()> {
        let response = self.call("DELETE", url, &[], None)?;
        match response.status().as_u16() {
            200 | 202 | 204 | 404 => Ok(()),
            _ => Err(self.refused(response)),
        }
    }

    /// Whether an upload replaces a file whole. Nextcloud and ownCloud,
    /// whose files are all below `remote.php`, write it beside the old one
    /// and rename it into place. So does Apache, the server most often found
    /// to refuse a move, and there is no other way left on one that does.
    fn puts_whole(&self) -> bool {
        self.root.split('/').any(|segment| segment == "remote.php") || self.no_moves.load(Relaxed)
    }

    fn put_whole(&self, path: &str, bytes: &[u8]) -> Result<()> {
        if self.puts_whole() {
            return self.put(path, bytes);
        }
        // Elsewhere an upload cut short can leave half a file, so it goes to
        // a name of its own first. A server deletes the old file before it
        // moves the new one there (RFC 4918 §9.9.3), so a reader may find
        // none for an instant, which a sync passes over.
        let (parent, name) = split(path);
        let beside = join(parent, &temporary::name_for(name));
        let moved = self
            .put(&beside, bytes)
            .and_then(|()| self.rename(&beside, path, true));
        if !matches!(moved, Ok(true) | Err(RemoteError::NotFound)) {
            let _ = self.delete(&self.url(&beside));
        }
        if moved? {
            Ok(())
        } else {
            self.put(path, bytes)
        }
    }

    /// Removes the temporary files for `name` in `parent` that an app killed
    /// mid-write left. The write has already succeeded, so nothing here may
    /// fail it.
    fn sweep(&self, parent: &str, names: &[&str]) {
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map_or(0, |now| now.as_millis() as i64);
        for child in self.children(parent).unwrap_or_default() {
            let stale = child.modified_ms > 0
                && now - child.modified_ms > temporary::STALE.as_millis() as i64;
            let ours = names
                .iter()
                .any(|name| temporary::is_for(&child.name, name));
            if child.kind == Kind::File && stale && ours {
                let _ = self.delete(&self.url(&join(parent, &child.name)));
            }
        }
    }
}

/// The `Authorization` header that signs in with a password (RFC 7617).
pub(crate) fn basic(username: &str, password: &str) -> String {
    let pair = format!("{username}:{password}");
    let pair = base64::engine::general_purpose::STANDARD.encode(pair);
    format!("Basic {pair}")
}

/// Whether `response` redirects to the path of `url` with a `/` after it.
/// Servers differ in which characters they encode and how, so the decoded
/// paths are compared.
fn wants_slash(response: &Response, url: &str) -> bool {
    let to = response.headers().get("location");
    to.and_then(|to| to.to_str().ok())
        .is_some_and(|to| to.ends_with('/') && path_of(to) == path_of(url))
}

fn depth_of(path: &str) -> usize {
    path.split('/').filter(|part| !part.is_empty()).count()
}

/// The entries of a multistatus answer (RFC 4918 §13), or None when `body`
/// is not one. `answered` is when the server sent it, by its own clock.
fn entries(body: &[u8], answered: Option<i64>) -> Option<Vec<Entry>> {
    let text = std::str::from_utf8(body).ok()?;
    let document = Document::parse(text.trim_start_matches('\u{feff}')).ok()?;
    let root = document.root_element();
    if !root.has_tag_name((DAV, "multistatus")) {
        return None;
    }
    children_named(root, "response")
        .map(|response| {
            let href = children_named(response, "href").next()?.text()?;
            // Each propstat holds the properties that came to one status,
            // and those that were found are under 200.
            let found: Vec<Node> = children_named(response, "propstat")
                .filter(|stat| {
                    children_named(*stat, "status")
                        .next()
                        .and_then(|status| status.text())
                        .is_some_and(|status| status.split_whitespace().nth(1) == Some("200"))
                })
                .flat_map(|stat| children_named(stat, "prop"))
                .collect();
            let property = |name: &'static str| {
                found
                    .iter()
                    .find_map(|prop| children_named(*prop, name).next())
            };
            let text = |name| {
                property(name)
                    .and_then(|node| node.text())
                    .unwrap_or("")
                    .trim()
            };
            let is_dir = property("resourcetype")
                .is_some_and(|kind| children_named(kind, "collection").next().is_some());
            let modified_ms = http_date_ms(text("getlastmodified"));
            Some(Entry {
                path: path_of(href.trim())?,
                kind: if is_dir { Kind::Dir } else { Kind::File },
                size: text("getcontentlength").parse().unwrap_or(0),
                version: version_of(text("getetag"), modified_ms, answered),
                modified_ms: modified_ms.unwrap_or(0),
            })
        })
        .collect()
}

/// The version an `ETag` gives a file, or none, so the file is read again.
/// Apache and Nextcloud make theirs from the time of the last change in whole
/// seconds, so two writes in one second can share one. It counts once that
/// second has passed by the server's clock. A weak one, which starts `W/`,
/// may stay the same when the bytes change at any time (RFC 9110 §8.8.1).
fn version_of(etag: &str, modified: Option<i64>, answered: Option<i64>) -> String {
    let settled = match (modified, answered) {
        (Some(modified), Some(answered)) => answered - modified > SETTLED_MS,
        _ => false,
    };
    if settled && !etag.starts_with("W/") {
        etag.to_owned()
    } else {
        String::new()
    }
}

fn children_named<'a, 'i>(
    node: Node<'a, 'i>,
    name: &'static str,
) -> impl Iterator<Item = Node<'a, 'i>> {
    node.children()
        .filter(move |child| child.has_tag_name((DAV, name)))
}

/// The decoded path of an address, whole or from its path on, without a `/`
/// at either end.
fn path_of(href: &str) -> Option<String> {
    let path = match href.split_once("://") {
        Some((_, rest)) => rest.split_once('/').map_or("", |(_, path)| path),
        None => href,
    };
    decoded_path(path)
}

/// `path` percent-decoded, without a `/` at either end.
pub(crate) fn decoded_path(path: &str) -> Option<String> {
    let bytes = path.trim_matches('/').as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut at = 0;
    while at < bytes.len() {
        if bytes[at] == b'%' {
            let hex = std::str::from_utf8(bytes.get(at + 1..at + 3)?).ok()?;
            out.push(u8::from_str_radix(hex, 16).ok()?);
            at += 3;
        } else {
            out.push(bytes[at]);
            at += 1;
        }
    }
    String::from_utf8(out).ok()
}

/// An HTTP date in the form servers send, such as `Wed, 20 Jul 2022 05:12:23
/// GMT` (RFC 9110 §5.6.7), in milliseconds since the Unix epoch.
fn http_date_ms(text: &str) -> Option<i64> {
    const MONTHS: &str = "JanFebMarAprMayJunJulAugSepOctNovDec";
    let mut words = text.split(' ').skip(1);
    let (day, month, year, time) = (words.next()?, words.next()?, words.next()?, words.next()?);
    let month = MONTHS
        .find(month)
        .filter(|at| at % 3 == 0 && month.len() == 3)?
        / 3
        + 1;
    crate::timestamp_ms(&format!("{year}-{month:02}-{day:0>2}T{time}Z"))
}

impl Store for WebDavStore {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        self.look(path)
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        self.children(dir)
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        in_parallel(paths, |&(path, limit)| self.download(path, limit))
    }

    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        in_parallel(paths, |path| self.look(path))
    }

    fn lists(&mut self, dirs: &[&str]) -> Vec<Result<Vec<Child>>> {
        in_parallel(dirs, |dir| self.children(dir))
    }

    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        self.write_all(&[(path, bytes)])
    }

    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        let written = in_parallel(files, |&(path, bytes)| self.put_whole(path, bytes));
        let mut homeless = Vec::new();
        for (file, written) in files.iter().zip(written) {
            match written {
                Err(RemoteError::NotFound) => homeless.push(*file),
                written => written?,
            }
        }
        // The missing directories are made one at a time: a server may lock
        // one while it is made, and refuse every other call for it.
        let parents: BTreeSet<&str> = homeless.iter().map(|(path, _)| split(path).0).collect();
        for parent in parents {
            self.mkcols(parent)?;
        }
        in_parallel(&homeless, |&(path, bytes)| self.put_whole(path, bytes))
            .into_iter()
            .collect::<Result<Vec<()>>>()?;
        if !self.puts_whole() {
            for parent in files.iter().map(|(path, _)| split(path).0) {
                if self.swept.insert(parent.to_owned()) {
                    let names: Vec<&str> = files
                        .iter()
                        .map(|(path, _)| split(path))
                        .filter(|(at, _)| *at == parent)
                        .map(|(_, name)| name)
                        .collect();
                    self.sweep(parent, &names);
                }
            }
        }
        Ok(())
    }

    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        if self.rename(from, to, false)? {
            Ok(())
        } else {
            self.copy_over(from, to)
        }
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        self.delete(&self.url(path))
    }

    /// A server deletes a directory with everything in it (RFC 4918 §9.6.1),
    /// so one that isn't empty is left.
    fn remove_dir(&mut self, path: &str) -> Result<()> {
        if !self.children(path)?.is_empty() {
            return Err(RemoteError::Other);
        }
        self.delete(&self.dir_url(path))
    }

    fn make_dirs(&mut self, path: &str) -> Result<()> {
        self.mkcols(path)
    }

    fn take_failures(&mut self) -> Option<String> {
        self.contact.take_failures()
    }
}

#[cfg(test)]
mod tests;
