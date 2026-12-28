// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The OneDrive client against a local HTTP server that answers as
//! Microsoft Graph's documentation says Graph does.

use super::*;
use crate::test_server::{ok, status, Answer, Seen, Server};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};

fn store_at(base: &str, root: &str) -> OneDriveStore {
    OneDriveStore::at(
        Endpoints {
            token: format!("{base}/token"),
            drive: format!("{base}/v1.0/me/drive"),
        },
        "refresh-1",
        root,
    )
}

/// A request's path without its query.
fn place(request: &Seen) -> &str {
    let path = request.path.strip_prefix("/v1.0/me/drive/").unwrap_or("");
    path.split('?').next().unwrap()
}

fn conflict() -> Answer {
    Answer::new(
        409,
        json!({ "error": { "code": "nameAlreadyExists" } })
            .to_string()
            .into_bytes(),
    )
}

#[test]
fn addresses_items_by_encoded_path() {
    let store = store_at("http://h", "My Files/Sval #1");
    assert_eq!(
        store.url("sval/ws", "/children"),
        "http://h/v1.0/me/drive/root:/My%20Files/Sval%20%231/sval/ws:/children"
    );
    assert_eq!(
        store.url("", ""),
        "http://h/v1.0/me/drive/root:/My%20Files/Sval%20%231"
    );
    let whole = store_at("http://h", "");
    assert_eq!(
        whole.url("", "/children"),
        "http://h/v1.0/me/drive/root/children"
    );
    assert_eq!(whole.url("", ""), "http://h/v1.0/me/drive/root");
}

#[test]
fn a_listing_reads_every_page_and_names_each_kind() {
    let base = Arc::new(Mutex::new(String::new()));
    let at = Arc::clone(&base);
    let server = Server::start(move |request| {
        if request.path.contains("page=2") {
            return Some(ok(json!({ "value": [
                { "id": "3", "name": "shared", "remoteItem": {}, "folder": {} },
                { "id": "4", "name": "notes", "package": { "type": "oneNote" } },
            ] })));
        }
        (place(request) == "root:/Sval/sval:/children").then(|| {
            let base = at.lock().unwrap();
            ok(json!({
                "value": [
                    { "id": "1", "name": "a.json", "size": 12, "cTag": "c1", "file": {},
                      "lastModifiedDateTime": "1970-01-01T00:00:01Z" },
                    { "id": "2", "name": "ws", "size": 99, "folder": {} },
                ],
                "@odata.nextLink": format!("{base}/v1.0/me/drive/items?page=2"),
            }))
        })
    });
    *base.lock().unwrap() = server.base.clone();
    let listed = store_at(&server.base, "Sval").list("sval").unwrap();
    let kinds: Vec<_> = listed.iter().map(|c| (c.name.as_str(), c.kind)).collect();
    assert_eq!(
        kinds,
        [
            ("a.json", Kind::File),
            ("ws", Kind::Dir),
            ("shared", Kind::Link),
            ("notes", Kind::Link),
        ]
    );
    assert_eq!(
        (
            listed[0].size,
            listed[0].version.as_str(),
            listed[0].modified_ms
        ),
        (12, "c1", 1000)
    );
}

#[test]
fn the_access_token_goes_to_graph_alone() {
    let other = Server::start(|_| Some(Answer::new(200, b"stolen".to_vec())));
    let link = format!("{}/more", other.base);
    let server = Server::start(move |request| {
        request
            .path
            .contains("children")
            .then(|| ok(json!({ "value": [], "@odata.nextLink": link })))
    });
    assert_eq!(
        store_at(&server.base, "Sval").list("sval"),
        Err(RemoteError::Other)
    );
    assert!(other.seen().is_empty());
}

#[test]
fn a_download_follows_its_address_without_the_token() {
    let files = Server::start(|_| Some(Answer::new(200, vec![b'x'; 100])));
    let address = format!("{}/signed", files.base);
    let server = Server::start(move |request| match place(request) {
        "root:/Sval/big:/content" => Some(status(302).with("Location", address.clone())),
        "root:/Sval/gone:/content" => Some(status(404)),
        _ => None,
    });
    let read = store_at(&server.base, "Sval").read_all(&[("big", 10), ("gone", 10)]);
    assert_eq!(read, [Ok(vec![b'x'; 10]), Err(RemoteError::NotFound)]);
    assert_eq!(server.seen()[1].headers["authorization"], "Bearer access-1");
    let signed = &files.seen()[0];
    assert_eq!(signed.path, "/signed");
    assert!(!signed.headers.contains_key("authorization"));
}

#[test]
fn a_renewed_sign_in_is_used_and_handed_over_once() {
    let count = Arc::new(AtomicUsize::new(1));
    let server = Server::start(move |request| match request.path.as_str() {
        "/token" => {
            let n = count.fetch_add(1, Ordering::SeqCst);
            Some(ok(json!({
                "access_token": format!("access-{n}"),
                "expires_in": 0,
                "refresh_token": format!("refresh-{}", n + 1),
            })))
        }
        _ => Some(ok(json!({ "id": "1", "folder": {} }))),
    });
    let mut store = store_at(&server.base, "Sval");
    store.kind("").unwrap();
    assert_eq!(store.take_renewed_sign_in().as_deref(), Some("refresh-2"));
    assert_eq!(store.take_renewed_sign_in(), None);
    store.kind("").unwrap();
    let asked: Vec<_> = server
        .to("/token")
        .iter()
        .map(|request| request.form()["refresh_token"].clone())
        .collect();
    assert_eq!(asked, ["refresh-1", "refresh-2"]);
    assert_eq!(server.to("/token")[0].form()["client_id"], CLIENT_ID);
}

#[test]
fn an_expired_sign_in_is_refused() {
    let server = Server::start(|request| (request.path == "/token").then(|| status(400)));
    assert_eq!(
        store_at(&server.base, "Sval").kind(""),
        Err(RemoteError::SignIn)
    );
}

#[test]
fn a_wait_microsoft_asks_for_is_kept() {
    let server = Server::start(|request| {
        (request.path != "/token").then(|| status(429).with("Retry-After", "60"))
    });
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.kind(""), Err(RemoteError::Unreachable));
    let asked = server.seen().len();
    assert_eq!(store.kind(""), Err(RemoteError::Unreachable));
    assert_eq!(store.read_all(&[("a", 1)]), [Err(RemoteError::Unreachable)]);
    assert_eq!(server.seen().len(), asked, "nothing is asked meanwhile");
}

#[test]
fn a_write_makes_the_folders_it_needs() {
    let made = Arc::new(Mutex::new(Vec::new()));
    let kept = Arc::clone(&made);
    let server = Server::start(move |request| {
        let mut made = kept.lock().unwrap();
        match (request.method.as_str(), place(request)) {
            ("PUT", _) if made.len() < 2 => Some(status(404)),
            ("PUT", "root:/Sval/sval/ws/me.json:/content") => Some(ok(json!({}))),
            ("POST", at) if request.path != "/token" => {
                made.push((at.to_owned(), request.json()["name"].clone()));
                Some(if made.len() == 1 {
                    conflict()
                } else {
                    ok(json!({}))
                })
            }
            ("GET", "root:/Sval/sval") => Some(ok(json!({ "id": "1", "folder": {} }))),
            _ => None,
        }
    });
    store_at(&server.base, "Sval")
        .write("sval/ws/me.json", b"bytes")
        .unwrap();
    assert_eq!(
        *made.lock().unwrap(),
        [
            ("root:/Sval:/children".to_owned(), json!("sval")),
            ("root:/Sval/sval:/children".to_owned(), json!("ws")),
        ]
    );
    assert_eq!(server.seen().last().unwrap().body, b"bytes");
}

#[test]
fn a_shared_folder_that_is_gone_is_never_made() {
    let server = Server::start(|request| (request.path != "/token").then(|| status(404)));
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.write("sval/a", b"x"), Err(RemoteError::NotFound));
    assert!(server
        .seen()
        .iter()
        .filter(|request| request.method == "POST" && request.path != "/token")
        .all(|request| place(request) == "root:/Sval:/children"));
}

/// The bytes of each file, by name.
type Files = Mutex<HashMap<String, Vec<u8>>>;

/// A drive of files by name in `Sval/sval`, each at version `v1`. A PUT that
/// says `fail` is refused where a file is, and a DELETE that names another
/// version is refused.
fn files_at(
    files: &[(&str, &str)],
    also: impl Fn(&Seen) -> Option<Answer> + Send + Sync + 'static,
) -> (Server, Arc<Files>) {
    let held: HashMap<String, Vec<u8>> = files
        .iter()
        .map(|(name, bytes)| (name.to_string(), bytes.as_bytes().to_vec()))
        .collect();
    let held = Arc::new(Mutex::new(held));
    let files = Arc::clone(&held);
    let server = Server::start(move |request| {
        if let Some(answer) = also(request) {
            return Some(answer);
        }
        let name = place(request).strip_prefix("root:/Sval/sval/")?;
        let mut files = files.lock().unwrap();
        Some(
            match (request.method.as_str(), name.strip_suffix(":/content")) {
                ("GET", Some(name)) => match files.get(name) {
                    Some(bytes) => Answer::new(200, bytes.clone()),
                    None => status(404),
                },
                ("PUT", Some(name)) => {
                    if files.contains_key(name) && request.path.ends_with("conflictBehavior=fail") {
                        return Some(conflict());
                    }
                    files.insert(name.to_owned(), request.body.clone());
                    status(201)
                }
                ("GET", None) => match files.get(name) {
                    Some(bytes) => {
                        ok(json!({ "id": name, "file": {}, "size": bytes.len(), "eTag": "v1" }))
                    }
                    None => status(404),
                },
                ("DELETE", None) if request.headers.get("if-match").is_some_and(|v| v != "v1") => {
                    status(412)
                }
                ("DELETE", None) => status(files.remove(name).map_or(404, |_| 204)),
                _ => return None,
            },
        )
    });
    (server, held)
}

/// What each file holds, by name.
fn holds(files: &Files) -> Vec<(String, String)> {
    let mut all: Vec<_> = files
        .lock()
        .unwrap()
        .iter()
        .map(|(name, bytes)| (name.clone(), String::from_utf8(bytes.clone()).unwrap()))
        .collect();
    all.sort();
    all
}

fn pairs(files: &[(&str, &str)]) -> Vec<(String, String)> {
    files
        .iter()
        .map(|(a, b)| (a.to_string(), b.to_string()))
        .collect()
}

#[test]
fn a_move_never_replaces() {
    let (server, files) = files_at(&[("a", "mine"), ("taken", "theirs")], |_| None);
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(
        store.rename_new("sval/a", "sval/taken"),
        Err(RemoteError::Exists)
    );
    assert_eq!(holds(&files), pairs(&[("a", "mine"), ("taken", "theirs")]));
    assert_eq!(store.rename_new("sval/a", "sval/b"), Ok(()));
    assert_eq!(holds(&files), pairs(&[("b", "mine"), ("taken", "theirs")]));
    let deleted = server.seen().pop().unwrap();
    assert_eq!(deleted.method, "DELETE");
    assert_eq!(deleted.headers["if-match"], "v1");
    assert_eq!(
        store.rename_new("sval/gone", "sval/c"),
        Err(RemoteError::NotFound)
    );
}

#[test]
fn a_move_cut_short_is_finished_by_the_next_try() {
    let refusals = AtomicUsize::new(0);
    let (server, files) = files_at(&[("a", "mine")], move |request| {
        (request.method == "DELETE" && refusals.fetch_add(1, Ordering::SeqCst) == 0)
            .then(|| status(500))
    });
    let mut store = store_at(&server.base, "Sval");
    assert!(store.rename_new("sval/a", "sval/b").is_err());
    assert_eq!(holds(&files), pairs(&[("a", "mine"), ("b", "mine")]));
    assert_eq!(store.rename_new("sval/a", "sval/b"), Ok(()));
    assert_eq!(holds(&files), pairs(&[("b", "mine")]));
}

#[test]
fn a_move_keeps_a_file_written_meanwhile() {
    let (server, files) = files_at(&[("a", "mine")], |request| {
        (request.method == "DELETE").then(|| status(412))
    });
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.rename_new("sval/a", "sval/b"), Ok(()));
    assert_eq!(holds(&files), pairs(&[("a", "mine"), ("b", "mine")]));
}

#[test]
fn removing_leaves_a_folder_that_holds_anything() {
    let server = Server::start(|request| match (request.method.as_str(), place(request)) {
        ("GET", "root:/Sval/full:/children") => Some(ok(
            json!({ "value": [{ "id": "1", "name": "a", "file": {} }] }),
        )),
        ("GET", _) => Some(ok(json!({ "value": [] }))),
        ("DELETE", "root:/Sval/empty") => Some(status(204)),
        ("DELETE", _) => Some(status(404)),
        _ => None,
    });
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.remove_dir("full"), Err(RemoteError::Other));
    assert_eq!(store.remove_dir("empty"), Ok(()));
    assert_eq!(store.remove_file("gone"), Ok(()));
}

/// A drive whose changes a test sets: each question of what changed is
/// answered with the next list, and `410` stands for a link too old.
fn watched(changes: Vec<Option<Value>>) -> (Server, OneDriveStore) {
    let base = Arc::new(Mutex::new(String::new()));
    let at = Arc::clone(&base);
    let changes = Mutex::new(changes.into_iter());
    let server = Server::start(move |request| {
        let base = at.lock().unwrap().clone();
        let link = format!("{base}/v1.0/me/drive/root/delta?token=next");
        match place(request) {
            "root/delta" if request.path.ends_with("latest") => {
                Some(ok(json!({ "value": [], "@odata.deltaLink": link })))
            }
            "root/delta" => Some(match changes.lock().unwrap().next().unwrap() {
                Some(value) => ok(json!({ "value": value, "@odata.deltaLink": link })),
                None => status(410),
            }),
            "root:/Apps" => Some(ok(json!({ "id": "apps", "folder": {} }))),
            "root:/Apps/Sval" => Some(ok(json!({ "id": "sval", "folder": {} }))),
            "root:/Apps/Sval:/children" => Some(ok(json!({ "value": [
                { "id": "ws", "name": "ws", "folder": {}, "parentReference": { "id": "sval" } },
            ] }))),
            "root:/Apps/Sval/ws" => Some(ok(json!({ "id": "ws", "folder": {} }))),
            at if at.starts_with("root:/") => Some(status(404)),
            _ => None,
        }
    });
    *base.lock().unwrap() = server.base.clone();
    let store = store_at(&server.base, "Apps/Sval");
    (server, store)
}

#[test]
fn only_this_folders_changes_count() {
    let item = |id: &str, parent: &str| json!({ "id": id, "parentReference": { "id": parent } });
    let (_server, mut store) = watched(vec![
        Some(json!([])),
        Some(json!([{ "id": "drive", "root": {} }, item("photo", "pictures")])),
        Some(json!([item("file", "ws")])),
        Some(json!([item("new", "sval")])),
        Some(json!([item("apps", "drive")])),
        Some(json!([item("ws", "elsewhere")])),
        None,
        Some(json!([])),
    ]);
    assert_eq!(store.changed(), Ok(true), "the first question");
    store.list("").unwrap();
    assert_eq!(store.changed(), Ok(false), "nothing");
    assert_eq!(store.changed(), Ok(false), "another folder's file");
    assert_eq!(store.changed(), Ok(true), "a file in a folder listed");
    store.list("").unwrap();
    assert_eq!(store.changed(), Ok(true), "a file in the folder itself");
    assert_eq!(store.changed(), Ok(true), "a folder on the way renamed");
    store.list("").unwrap();
    assert_eq!(store.changed(), Ok(true), "a folder moved out");
    assert_eq!(store.changed(), Ok(true), "a link too old to answer");
    assert_eq!(store.changed(), Ok(false), "which starts the watch again");
}

#[test]
fn what_appears_where_nothing_was_counts() {
    let item = |id: &str, parent: &str| json!({ "id": id, "parentReference": { "id": parent } });
    let (_server, mut store) = watched(vec![
        Some(json!([item("new", "ws")])),
        Some(json!([item("new", "sval")])),
    ]);
    assert_eq!(store.changed(), Ok(true));
    assert_eq!(store.list("ws/hash"), Ok(Vec::new()));
    assert_eq!(store.changed(), Ok(true), "a folder in one never listed");
    assert_eq!(store.kind("gone/deeper/file"), Ok(None));
    assert_eq!(store.changed(), Ok(true), "a folder two levels up");
}

#[test]
fn a_missing_shared_folder_is_looked_for_every_time() {
    let there = Arc::new(Mutex::new(false));
    let shown = Arc::clone(&there);
    let base = Arc::new(Mutex::new(String::new()));
    let at = Arc::clone(&base);
    let server = Server::start(move |request| match place(request) {
        "root/delta" => {
            let link = format!("{}/v1.0/me/drive/root/delta", at.lock().unwrap());
            Some(ok(json!({ "value": [], "@odata.deltaLink": link })))
        }
        "root:/Sval" if *shown.lock().unwrap() => Some(ok(json!({ "id": "1", "folder": {} }))),
        "root:/Sval" => Some(status(404)),
        _ => None,
    });
    *base.lock().unwrap() = server.base.clone();
    let mut store = store_at(&server.base, "Sval");
    assert_eq!(store.changed(), Ok(true));
    assert_eq!(store.kind(""), Ok(None));
    assert_eq!(store.changed(), Ok(true));
    *there.lock().unwrap() = true;
    assert_eq!(store.changed(), Ok(true));
    assert_eq!(store.kind(""), Ok(Some(Kind::Dir)));
    assert_eq!(store.changed(), Ok(false));
}

#[test]
fn a_refusal_is_told_by_its_status_and_codes_alone() {
    let server = Server::start(|request| {
        request.path.starts_with("/v1.0/me/drive").then(|| {
            Answer::new(
                404,
                json!({ "error": {
                    "code": "itemNotFound",
                    "message": "/Taxes/2025 is not here",
                    "innerError": { "code": "mysite_not_found", "date": "2026-01-01" },
                } })
                .to_string()
                .into_bytes(),
            )
        })
    });
    let mut store = store_at(&server.base, "");
    assert_eq!(store.kind(""), Ok(None));
    assert_eq!(
        store.take_failures().as_deref(),
        Some("404 itemNotFound mysite_not_found, 404 itemNotFound mysite_not_found")
    );
    assert_eq!(store.take_failures(), None);
}

#[test]
fn an_account_with_no_drive_is_given_one() {
    let asked = Arc::new(AtomicUsize::new(0));
    let looks = Arc::new(AtomicUsize::new(0));
    let (drives, roots) = (Arc::clone(&asked), Arc::clone(&looks));
    let server = Server::start(move |request| {
        if request.path == "/v1.0/me/drive" {
            drives.fetch_add(1, Ordering::SeqCst);
            return Some(ok(json!({ "id": "d", "driveType": "personal" })));
        }
        if place(request) == "root/children" {
            return Some(ok(json!({ "id": "2", "name": "Sval", "folder": {} })));
        }
        // The new drive's root appears a moment after the drive does.
        let ready = drives.load(Ordering::SeqCst) > 0 && roots.fetch_add(1, Ordering::SeqCst) > 0;
        match place(request) {
            "root" if ready => Some(ok(json!({ "id": "1", "folder": {} }))),
            "root" => Some(status(404)),
            _ => None,
        }
    });
    let mut store = store_at(&server.base, "");
    assert_eq!(store.kind(""), Err(RemoteError::SettingUp));
    assert_eq!(store.kind(""), Ok(Some(Kind::Dir)));
    assert_eq!(asked.load(Ordering::SeqCst), 1);
    assert_eq!(store.make_dirs("Sval"), Ok(()));
}

#[test]
fn a_first_sync_asks_for_little_and_writes_every_file() {
    use std::collections::HashSet;
    let made = Arc::new(Mutex::new(HashSet::from([
        "root".to_owned(),
        "root:/Sval".to_owned(),
    ])));
    let count = Arc::new(AtomicUsize::new(0));
    let (m, c) = (Arc::clone(&made), Arc::clone(&count));
    let server = Server::start(move |r| {
        if r.path.ends_with("/token") {
            return None;
        }
        c.fetch_add(1, Ordering::SeqCst);
        let at = place(r).to_owned();
        let mut made = m.lock().unwrap();
        if at.starts_with("root/delta") {
            return Some(status(404));
        }
        if let Some(p) = at.strip_suffix(":/content") {
            let up = p.rsplit_once('/').unwrap().0.to_owned();
            if !made.contains(&up) {
                return Some(status(404));
            }
            made.insert(p.to_owned());
            return Some(ok(json!({ "id": p, "file": {} })));
        }
        if let Some(p) = at.strip_suffix(":/children") {
            if r.method == "POST" {
                let new = format!("{p}/{}", r.json()["name"].as_str().unwrap());
                return Some(if made.insert(new.clone()) {
                    ok(json!({ "id": new, "folder": {} }))
                } else {
                    conflict()
                });
            }
            return Some(if made.contains(p) {
                ok(json!({ "value": [] }))
            } else {
                status(404)
            });
        }
        Some(if made.contains(&at) {
            ok(json!({ "id": at, "folder": {} }))
        } else {
            status(404)
        })
    });
    let mut store = crate::cached::Cached::new(store_at(&server.base, "Sval"));
    let dirs: Vec<String> = (0..10).map(|i| format!("sval/ws/{i}")).collect();
    let files: Vec<String> = dirs.iter().map(|dir| format!("{dir}/me.loro")).collect();
    store.warm(&dirs.iter().map(String::as_str).collect::<Vec<_>>());
    for dir in &dirs {
        assert_eq!(store.list(dir).unwrap().len(), 0);
    }
    let paths: Vec<&str> = files.iter().map(String::as_str).collect();
    assert!(store.kinds(&paths).iter().all(|kind| kind == &Ok(None)));
    let bytes: Vec<(&str, &[u8])> = paths.iter().map(|path| (*path, &b"x"[..])).collect();
    store.write_all(&bytes).unwrap();
    // A step has 20 s, and one request to Graph can take half a second.
    assert!(count.load(Ordering::SeqCst) <= 70);
    let made = made.lock().unwrap();
    assert!(files
        .iter()
        .all(|file| made.contains(&format!("root:/Sval/{file}"))));
}
