// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The Google Drive client against a local HTTP server that keeps files as
//! the Drive API's documentation says Drive does: by id, with names that can
//! repeat, and with a feed of changes.

use super::*;
use crate::test_server::{ok, status, Answer, Seen, Server};
use std::sync::{Arc, Mutex};

const CLIENT: Client = Client {
    id: "client-1",
    secret: Some("secret-1"),
};

#[derive(Clone)]
struct File {
    name: String,
    parent: String,
    mime: String,
    bytes: Vec<u8>,
    created: usize,
    trashed: bool,
}

/// A drive: its files by id, and the id each change was to.
#[derive(Default)]
struct Drive {
    files: BTreeMap<String, File>,
    changes: Vec<String>,
    /// Ids the listing doesn't show yet.
    unlisted: BTreeSet<String>,
}

impl Drive {
    /// Puts a file in the drive, in the folder with id `parent`.
    fn add(&mut self, parent: &str, name: &str, mime: &str, bytes: &[u8]) -> String {
        let id = format!("id{:03}", self.changes.len());
        let file = File {
            name: name.into(),
            parent: parent.into(),
            mime: mime.into(),
            bytes: bytes.into(),
            created: self.changes.len(),
            trashed: false,
        };
        self.files.insert(id.clone(), file);
        self.changes.push(id.clone());
        id
    }

    fn folder(&mut self, parent: &str, name: &str) -> String {
        self.add(parent, name, FOLDER, b"")
    }

    fn file(&mut self, parent: &str, name: &str, bytes: &[u8]) -> String {
        self.add(parent, name, "application/octet-stream", bytes)
    }

    fn told(&self, id: &str) -> Value {
        let file = &self.files[id];
        let mut told = json!({
            "id": id, "name": file.name, "mimeType": file.mime, "parents": [file.parent],
            "trashed": file.trashed, "modifiedTime": "1970-01-01T00:00:01.000Z",
            "createdTime": format!("2026-01-01T00:00:{:02}.000Z", file.created),
        });
        if file.mime != FOLDER {
            told["size"] = file.bytes.len().to_string().into();
            told["md5Checksum"] = format!("md5 {:?}", file.bytes).into();
        }
        told
    }

    fn named(&self, name: &str) -> Vec<&File> {
        self.files.values().filter(|f| f.name == name).collect()
    }
}

fn decoded(text: &str) -> String {
    let mut out = Vec::new();
    let mut bytes = text.bytes();
    while let Some(byte) = bytes.next() {
        out.push(match byte {
            b'%' => {
                let hex = [bytes.next().unwrap(), bytes.next().unwrap()];
                u8::from_str_radix(std::str::from_utf8(&hex).unwrap(), 16).unwrap()
            }
            byte => byte,
        });
    }
    String::from_utf8(out).unwrap()
}

/// A request's path, and its query decoded.
fn asked(request: &Seen) -> (String, HashMap<String, String>) {
    let (path, query) = request.path.split_once('?').unwrap_or((&request.path, ""));
    let pairs = query.split('&').filter_map(|pair| pair.split_once('='));
    (
        path.to_owned(),
        pairs.map(|(k, v)| (k.to_owned(), decoded(v))).collect(),
    )
}

/// The JSON and the bytes of a multipart upload.
fn parts(request: &Seen) -> (Value, Vec<u8>) {
    let boundary = request.headers["content-type"]
        .split_once("boundary=")
        .unwrap()
        .1;
    let find = |from: usize, what: &[u8]| {
        let at = request.body[from..]
            .windows(what.len())
            .position(|w| w == what);
        from + at.unwrap()
    };
    let json_from = find(0, b"\r\n\r\n") + 4;
    let json_to = find(json_from, format!("\r\n--{boundary}").as_bytes());
    let from = find(json_to, b"\r\n\r\n") + 4;
    let to = find(from, format!("\r\n--{boundary}--").as_bytes());
    (
        serde_json::from_slice(&request.body[json_from..json_to]).unwrap(),
        request.body[from..to].to_vec(),
    )
}

/// What a search leaves: the parts of a query Sval uses.
fn matches(file: &File, query: &str) -> bool {
    query.split(" and ").all(|part| {
        if part == "trashed=false" {
            !file.trashed
        } else if let Some(name) = part.strip_prefix("name=") {
            quoted(&file.name) == name
        } else {
            quoted(&file.parent) == part.strip_suffix(" in parents").unwrap()
        }
    })
}

fn answer(drive: &mut Drive, request: &Seen) -> Option<Answer> {
    let (path, query) = asked(request);
    let id = path.rsplit('/').next().unwrap().to_owned();
    let uploading = path.starts_with("/upload/");
    match (request.method.as_str(), path.as_str()) {
        ("GET", "/api/changes/startPageToken") => Some(ok(
            json!({ "startPageToken": drive.changes.len().to_string() }),
        )),
        ("GET", "/api/changes") => {
            let from: usize = query["pageToken"].parse().unwrap();
            let ids: BTreeSet<&String> = drive.changes[from..].iter().collect();
            let told = ids
                .into_iter()
                .map(|id| match drive.files.contains_key(id) {
                    true => json!({ "fileId": id, "removed": false, "file": drive.told(id) }),
                    false => json!({ "fileId": id, "removed": true }),
                });
            Some(ok(json!({
                "changes": told.collect::<Vec<_>>(),
                "newStartPageToken": drive.changes.len().to_string(),
            })))
        }
        ("GET", "/api/files") => {
            let mut found: Vec<Value> = drive
                .files
                .iter()
                .filter(|(id, file)| !drive.unlisted.contains(*id) && matches(file, &query["q"]))
                .map(|(id, _)| drive.told(id))
                .collect();
            // Two to a page.
            let from: usize = query
                .get("pageToken")
                .map_or(0, |page| page.parse().unwrap());
            let rest = found.split_off(from.min(found.len()));
            let mut page = json!({ "files": rest.iter().take(2).collect::<Vec<_>>() });
            if rest.len() > 2 {
                page["nextPageToken"] = (from + 2).to_string().into();
            }
            Some(ok(page))
        }
        ("POST", "/api/files" | "/upload/files") => {
            let (about, bytes) = match uploading {
                true => parts(request),
                false => (request.json(), Vec::new()),
            };
            let parent = about["parents"][0].as_str().unwrap_or("root");
            if parent != "root" && !drive.files.contains_key(parent) {
                return Some(status(404));
            }
            let mime = about["mimeType"]
                .as_str()
                .unwrap_or("application/octet-stream");
            let id = drive.add(parent, about["name"].as_str().unwrap(), mime, &bytes);
            Some(ok(drive.told(&id)))
        }
        ("POST" | "PATCH", "/token") => None,
        _ if !drive.files.contains_key(&id) => Some(status(404)),
        ("GET", _) => Some(Answer::new(200, drive.files[&id].bytes.clone())),
        ("DELETE", _) => {
            drive.files.remove(&id);
            drive.changes.push(id);
            Some(status(204))
        }
        ("PATCH", _) => {
            let file = drive.files.get_mut(&id).unwrap();
            if uploading {
                file.bytes = parts(request).1;
            } else {
                let about = request.json();
                if let Some(name) = about["name"].as_str() {
                    file.name = name.to_owned();
                }
                file.trashed |= about["trashed"] == true;
                if let Some(parent) = query.get("addParents") {
                    assert_eq!(query["removeParents"], file.parent);
                    file.parent = parent.clone();
                }
            }
            drive.changes.push(id.clone());
            Some(ok(drive.told(&id)))
        }
        _ => None,
    }
}

fn store_at(base: &str, root: &str) -> GoogleDriveStore {
    let ends = Endpoints {
        token: format!("{base}/token"),
        api: format!("{base}/api"),
        upload: format!("{base}/upload"),
    };
    GoogleDriveStore::at(ends, CLIENT, "refresh-1", root)
}

/// A drive holding the folder `Sval`, whose id comes with it, and a server
/// that answers from it.
fn drive() -> (Server, Arc<Mutex<Drive>>, String) {
    let drive = Arc::new(Mutex::new(Drive::default()));
    let sval = drive.lock().unwrap().folder("root", "Sval");
    let kept = Arc::clone(&drive);
    let server = Server::start(move |request| answer(&mut kept.lock().unwrap(), request));
    (server, drive, sval)
}

fn names(listed: &[Child]) -> Vec<&str> {
    listed.iter().map(|child| child.name.as_str()).collect()
}

/// The calls made, without the token requests.
fn calls(server: &Server) -> Vec<String> {
    let seen = server.seen();
    let calls = seen.iter().filter(|s| s.path != "/token");
    calls
        .map(|s| format!("{} {}", s.method, asked(s).0))
        .collect()
}

#[test]
fn what_is_written_is_listed_and_read_by_another_device() {
    let (server, _, _) = drive();
    let mut store = store_at(&server.base, "Sval");
    let files: [(&str, &[u8]); 3] = [("ws/a/one", b"1"), ("ws/a/two", b"22"), ("top", b"t")];
    store.write_all(&files).unwrap();
    store.write("ws/a/one", b"111").unwrap();

    let mut other = store_at(&server.base, "Sval");
    assert_eq!(names(&other.list("").unwrap()), ["top", "ws"]);
    let listed = other.list("ws/a").unwrap();
    assert_eq!(names(&listed), ["one", "two"]);
    assert_eq!((listed[0].size, listed[0].modified_ms), (3, 1000));
    assert_eq!(listed, store.list("ws/a").unwrap());
    assert_eq!(
        other.read_all(&[("ws/a/one", 2), ("ws/a/two", 9), ("no", 9)]),
        [
            Ok(b"11".to_vec()),
            Ok(b"22".to_vec()),
            Err(RemoteError::NotFound)
        ]
    );
    assert_eq!(other.list("missing"), Ok(vec![]));
    assert_eq!(
        other.kinds(&["ws", "top", "no"]),
        [Ok(Some(Kind::Dir)), Ok(Some(Kind::File)), Ok(None)]
    );
}

#[test]
fn a_desktop_sends_its_secret_for_a_token() {
    let (server, _, _) = drive();
    store_at(&server.base, "").list("").unwrap();
    let form = server.to("/token")[0].form();
    assert_eq!(form["client_id"], "client-1");
    assert_eq!(form["client_secret"], "secret-1");
}

#[test]
fn nothing_changed_costs_one_call_and_keeps_every_answer() {
    let (server, drive, sval) = drive();
    drive.lock().unwrap().file(&sval, "a", b"1");
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.changed(), Ok(true), "the first time");
    let before = calls(&server).len();
    assert_eq!(store.changed(), Ok(false));
    assert_eq!(names(&store.list("").unwrap()), ["a"]);
    assert_eq!(
        calls(&server)[before..],
        ["GET /api/changes/startPageToken"]
    );
}

#[test]
fn another_devices_files_arrive_without_a_fresh_listing() {
    let (server, drive, sval) = drive();
    let old = drive.lock().unwrap().file(&sval, "old", b"1");
    let kept = drive.lock().unwrap().file(&sval, "kept", b"1");
    let mut store = store_at(&server.base, "Sval");
    store.changed().unwrap();
    {
        let mut drive = drive.lock().unwrap();
        drive.file(&sval, "new", b"2");
        drive.files.remove(&old);
        drive.changes.push(old);
        drive.files.get_mut(&kept).unwrap().bytes = b"longer".to_vec();
        drive.changes.push(kept);
    }
    let before = calls(&server).len();
    assert_eq!(store.changed(), Ok(true));
    let listed = store.list("").unwrap();
    assert_eq!(names(&listed), ["kept", "new"]);
    assert_eq!(listed[0].size, 6);
    assert!(!calls(&server)[before..].contains(&"GET /api/files".to_owned()));
    assert_eq!(store.changed(), Ok(false));
}

#[test]
fn a_folder_that_goes_to_the_trash_takes_its_files_with_it() {
    let (server, drive, sval) = drive();
    let ws = drive.lock().unwrap().folder(&sval, "ws");
    let a = drive.lock().unwrap().file(&ws, "a", b"1");
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(names(&store.list("ws").unwrap()), ["a"]);
    {
        // Drive marks what is inside as trashed too, and reports the folder.
        let mut drive = drive.lock().unwrap();
        drive.files.get_mut(&ws).unwrap().trashed = true;
        drive.files.get_mut(&a).unwrap().trashed = true;
        drive.changes.push(ws);
    }
    assert_eq!(store.changed(), Ok(true));
    assert_eq!(store.list(""), Ok(vec![]));
    let mut top = store_at(&server.base, "");
    assert_eq!(names(&top.list("").unwrap()), ["Sval"]);
}

#[test]
fn a_folder_the_user_moved_out_of_sight_is_still_found() {
    let (server, drive, sval) = drive();
    drive.lock().unwrap().files.get_mut(&sval).unwrap().parent = "documents".into();
    drive.lock().unwrap().file(&sval, "a", b"1");
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(names(&store.list("").unwrap()), ["a"]);
}

#[test]
fn two_folders_of_one_name_read_as_one_and_take_writes_in_the_older() {
    let (server, drive, sval) = drive();
    let first = drive.lock().unwrap().folder(&sval, "ws");
    let second = drive.lock().unwrap().folder(&sval, "ws");
    drive.lock().unwrap().file(&second, "b", b"b");
    drive.lock().unwrap().file(&first, "a", b"a");
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(names(&store.list("").unwrap()), ["ws"]);
    assert_eq!(names(&store.list("ws").unwrap()), ["a", "b"]);
    store.write("ws/c", b"c").unwrap();
    assert_eq!(drive.lock().unwrap().named("c")[0].parent, first);
}

#[test]
fn of_two_files_of_one_name_the_newer_is_read_and_both_are_removed() {
    let (server, drive, sval) = drive();
    drive.lock().unwrap().file(&sval, "a", b"older");
    drive.lock().unwrap().file(&sval, "a", b"newer");
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.list("").unwrap().len(), 1);
    assert_eq!(store.read_all(&[("a", 9)]), [Ok(b"newer".to_vec())]);
    store.remove_file("a").unwrap();
    assert!(drive.lock().unwrap().named("a").is_empty());
    assert_eq!(store.remove_file("a"), Ok(()), "nothing there");
}

#[test]
fn a_write_to_a_file_deleted_since_makes_it_again() {
    let (server, drive, sval) = drive();
    let ws = drive.lock().unwrap().folder(&sval, "ws");
    let a = drive.lock().unwrap().file(&ws, "a", b"1");
    let mut store = store_at(&server.base, "Sval");
    store.list("ws").unwrap();
    drive.lock().unwrap().files.remove(&a);
    drive.lock().unwrap().files.remove(&ws);
    store.write("ws/a", b"2").unwrap();
    assert_eq!(drive.lock().unwrap().named("a")[0].bytes, b"2");
}

#[test]
fn the_shared_folder_itself_is_never_made() {
    let (server, drive, _) = drive();
    let mut store = store_at(&server.base, "Gone");
    assert_eq!(store.write("a", b"1"), Err(RemoteError::NotFound));
    assert_eq!(store.make_dirs("ws"), Err(RemoteError::NotFound));
    assert_eq!(drive.lock().unwrap().files.len(), 1);
    // At the top, the user names a new one.
    let mut top = store_at(&server.base, "");
    top.make_dirs("It's \\new").unwrap();
    assert_eq!(names(&top.list("").unwrap()), ["It's \\new", "Sval"]);
    assert_eq!(drive.lock().unwrap().named("It's \\new")[0].parent, "root");
}

#[test]
fn a_move_replaces_nothing() {
    let (server, drive, sval) = drive();
    let to = drive.lock().unwrap().folder(&sval, "to");
    drive.lock().unwrap().file(&sval, "a", b"a");
    drive.lock().unwrap().file(&sval, "b", b"b");
    let mut store = store_at(&server.base, "Sval");
    store.list("").unwrap();
    // Made since the listing.
    drive.lock().unwrap().file(&to, "it's", b"theirs");
    assert_eq!(store.rename_new("a", "to/it's"), Err(RemoteError::Exists));
    store.rename_new("a", "to/c").unwrap();
    assert_eq!(names(&store.list("to").unwrap()), ["c"]);
    assert_eq!(drive.lock().unwrap().named("c")[0].parent, to);
    assert_eq!(store.rename_new("a", "d"), Err(RemoteError::NotFound));
    assert_eq!(store.rename_new("b", "no/d"), Err(RemoteError::Other));
}

#[test]
fn of_two_devices_moving_to_one_name_the_later_id_goes_back() {
    let drive = Arc::new(Mutex::new(Drive::default()));
    let sval = drive.lock().unwrap().folder("root", "Sval");
    let theirs = drive.lock().unwrap().file(&sval, "theirs", b"t");
    drive.lock().unwrap().file(&sval, "ours", b"o");
    let kept = Arc::clone(&drive);
    let server = Server::start(move |request| {
        let drive = &mut kept.lock().unwrap();
        let answered = answer(drive, request);
        if request.method == "PATCH" {
            // The other device's move lands between this one's two looks.
            drive.files.get_mut(&theirs).unwrap().name = "to".into();
        }
        answered
    });
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.rename_new("ours", "to"), Err(RemoteError::Exists));
    let drive = drive.lock().unwrap();
    assert_eq!(drive.named("to").len(), 1);
    assert_eq!(drive.named("ours").len(), 1);
}

#[test]
fn a_folder_filled_since_it_was_listed_is_kept() {
    let (server, drive, sval) = drive();
    let ws = drive.lock().unwrap().folder(&sval, "ws");
    let empty = drive.lock().unwrap().folder(&sval, "empty");
    let mut store = store_at(&server.base, "Sval");
    store.list("ws").unwrap();
    drive.lock().unwrap().file(&ws, "since", b"1");
    assert_eq!(store.remove_dir("ws"), Err(RemoteError::Other));
    assert!(!drive.lock().unwrap().files[&ws].trashed);
    store.remove_dir("empty").unwrap();
    assert!(
        drive.lock().unwrap().files[&empty].trashed,
        "never deleted for good"
    );
    assert_eq!(names(&store.list("").unwrap()), ["ws"]);
}

#[test]
fn a_large_file_goes_to_the_address_google_gives_and_nowhere_else() {
    for (elsewhere, sent) in [(false, Ok(())), (true, Err(RemoteError::Other))] {
        let base = Arc::new(Mutex::new(String::new()));
        let at = Arc::clone(&base);
        let server = Server::start(move |request| {
            let (path, query) = asked(request);
            match (request.method.as_str(), path.as_str()) {
                ("GET", "/api/changes/startPageToken") => {
                    Some(ok(json!({ "startPageToken": "1" })))
                }
                ("GET", "/api/files") => Some(ok(json!({ "files": [] }))),
                ("POST", "/upload/files") => {
                    assert_eq!(query["uploadType"], "resumable");
                    assert_eq!(request.json(), json!({ "name": "big" }));
                    let base = at.lock().unwrap();
                    let to = if elsewhere {
                        "http://127.0.0.1:9"
                    } else {
                        base.as_str()
                    };
                    Some(status(200).with("Location", format!("{to}/upload/session")))
                }
                ("PUT", "/upload/session") => Some(ok(json!({ "id": "1", "name": "big" }))),
                _ => None,
            }
        });
        *base.lock().unwrap() = server.base.clone();
        let bytes = vec![7; MAX_MULTIPART_BYTES + 1];
        assert_eq!(store_at(&server.base, "").write("big", &bytes), sent);
        let put = server.to("/upload/session");
        assert_eq!(
            put.iter().map(|s| s.body.len()).sum::<usize>(),
            if elsewhere { 0 } else { bytes.len() }
        );
    }
}

#[test]
fn bytes_that_hold_the_boundary_arrive_whole() {
    let (server, drive, _) = drive();
    let bytes = b"x\r\n--sval-part--\r\n\r\ny";
    store_at(&server.base, "Sval").write("a", bytes).unwrap();
    assert_eq!(drive.lock().unwrap().named("a")[0].bytes, bytes);
}

#[test]
fn a_busy_google_is_not_a_refused_sign_in() {
    for (reason, means) in [
        ("rateLimitExceeded", RemoteError::Unreachable),
        ("userRateLimitExceeded", RemoteError::Unreachable),
        ("storageQuotaExceeded", RemoteError::Other),
        ("insufficientFilePermissions", RemoteError::Denied),
    ] {
        let server = Server::start(move |request| {
            (request.path != "/token").then(|| {
                let body = json!({ "error": { "code": 403, "errors": [{ "reason": reason }] } });
                Answer::new(403, body.to_string().into_bytes())
            })
        });
        let mut store = store_at(&server.base, "Sval");
        assert_eq!(store.list(""), Err(means));
        assert_eq!(store.take_failures(), Some(format!("403 {reason}")));
    }
}

#[test]
fn a_file_the_listing_does_not_show_yet_is_kept_from_the_feed() {
    let (server, drive, sval) = drive();
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.list("pair").unwrap(), []);
    {
        let mut drive = drive.lock().unwrap();
        let pair = drive.folder(&sval, "pair");
        let offer = drive.file(&pair, "offer.json", b"{}");
        drive.unlisted.insert(offer);
    }
    assert_eq!(store.changed(), Ok(true));
    assert_eq!(names(&store.list("pair").unwrap()), ["offer.json"]);
    assert_eq!(store.changed(), Ok(false));
}
