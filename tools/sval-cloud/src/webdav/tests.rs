// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The connector against a local server that answers as RFC 4918 says, and,
//! by hand, against a real one.

use super::*;
use crate::test_server::{status, Answer, Seen, Server};

/// One `response` of a listing.
fn entry(href: &str, dir: bool, etag: &str) -> String {
    let kind = if dir { "<x:collection/>" } else { "" };
    let found = format!(
        "<x:resourcetype>{kind}</x:resourcetype><x:getetag>{etag}</x:getetag>\
         <x:getcontentlength>7</x:getcontentlength>\
         <x:getlastmodified>Thu, 01 Jan 1970 00:00:05 GMT</x:getlastmodified>"
    );
    format!(
        "<x:response><x:href>{href}</x:href>\
         <x:propstat><x:prop><x:getcontentlength>99</x:getcontentlength></x:prop>\
         <x:status>HTTP/1.1 404 Not Found</x:status></x:propstat>\
         <x:propstat><x:prop>{found}</x:prop>\
         <x:status>HTTP/1.1 200 OK</x:status></x:propstat></x:response>"
    )
}

fn listing(entries: &[String]) -> Answer {
    let body = format!(
        "<?xml version=\"1.0\"?><x:multistatus xmlns:x=\"DAV:\">{}</x:multistatus>",
        entries.concat()
    );
    Answer::new(207, body.into_bytes()).with("Date", "Thu, 01 Jan 1970 00:00:09 GMT")
}

fn store(server: &Server, path: &str) -> WebDavStore {
    WebDavStore::at(&server.base, path, "me", "pass word")
}

fn answering(handler: impl Fn(&Seen) -> Answer + Send + Sync + 'static) -> Server {
    Server::start(move |request| Some(handler(request)))
}

#[test]
fn lists_a_directory() {
    let server = answering(|_| {
        listing(&[
            entry("/dav/Sval%20Sync/", true, ""),
            entry(
                "http://elsewhere/dav/Sval%20Sync/caf%C3%A9.loro",
                false,
                "&quot;e1&quot;",
            ),
            entry("/dav/Sval%20Sync/ws/", true, ""),
        ])
    });
    let listed = store(&server, "/dav/Sval Sync/").list("").unwrap();
    let file = Child {
        name: "café.loro".into(),
        kind: Kind::File,
        size: 7,
        version: "\"e1\"".into(),
        modified_ms: 5000,
    };
    assert_eq!(listed[0], file);
    assert_eq!((listed[1].name.as_str(), listed[1].kind), ("ws", Kind::Dir));
    assert_eq!(listed.len(), 2, "the directory itself is left out");
    let asked = &server.seen()[0];
    assert_eq!(asked.method, "PROPFIND");
    assert_eq!(asked.path, "/dav/Sval%20Sync/");
    assert_eq!(asked.headers["depth"], "1");
    assert_eq!(asked.headers["authorization"], "Basic bWU6cGFzcyB3b3Jk");
}

#[test]
fn lists_a_directory_a_proxy_renames() {
    let server = answering(|_| {
        listing(&[
            entry("/inside/a/", true, ""),
            entry("/inside/a/b/", true, ""),
        ])
    });
    let listed = store(&server, "outside").list("a").unwrap();
    assert_eq!(listed.len(), 1);
    assert_eq!(listed[0].name, "b");
}

#[test]
fn a_missing_directory_holds_nothing() {
    let server = answering(|_| status(404));
    let mut store = store(&server, "dav");
    assert_eq!(store.list("ws"), Ok(Vec::new()));
    assert_eq!(store.kind("ws"), Ok(None));
    assert_eq!(store.remove_file("a"), Ok(()));
}

#[test]
fn follows_only_the_redirect_that_adds_a_slash() {
    let server = answering(|request| match request.path.as_str() {
        "/dav/w%C3%A9" => status(301).with("Location", "http://nas/dav/w%c3%a9/"),
        "/dav/w%C3%A9/" => listing(&[entry("/dav/w%c3%a9/", true, "")]),
        _ => status(302).with("Location", "/dav/w%C3%A9/"),
    });
    let mut store = store(&server, "dav");
    assert_eq!(store.kind("wé"), Ok(Some(Kind::Dir)));
    assert_eq!(store.kind("other"), Err(RemoteError::Other));
    assert_eq!(store.take_failures().as_deref(), Some("302"));
    assert!(store.read_all(&[("other", 9)])[0].is_err());
}

#[test]
fn an_answer_that_is_not_webdav_is_a_failure() {
    let server = answering(|_| Answer::new(207, b"<html></html>".to_vec()));
    let mut store = store(&server, "");
    assert_eq!(store.list(""), Err(RemoteError::Other));
    assert_eq!(
        store.take_failures().as_deref(),
        Some("answer_not_multistatus")
    );
}

#[test]
fn a_write_goes_beside_the_file_and_moves_over_it() {
    let server = answering(|request| match request.method.as_str() {
        "PROPFIND" => listing(&[entry("/dav/ws/", true, "")]),
        _ => status(201),
    });
    store(&server, "dav").write("ws/a.loro", b"bytes").unwrap();
    let seen = server.seen();
    assert_eq!(seen[0].method, "PUT");
    assert!(seen[0].path.starts_with("/dav/ws/.a.loro."));
    assert!(seen[0].path.ends_with(".tmp"));
    assert_eq!(seen[0].body, b"bytes");
    assert_eq!(seen[1].method, "MOVE");
    assert_eq!(seen[1].path, seen[0].path);
    assert_eq!(seen[1].headers["overwrite"], "T");
    let to = format!("{}/dav/ws/a.loro", server.base);
    assert_eq!(seen[1].headers["destination"], to);
}

#[test]
fn a_nextcloud_takes_the_file_at_its_name() {
    let server = answering(|_| status(204));
    let mut store = store(&server, "remote.php/dav/files/me");
    store.write("ws/a.loro", b"bytes").unwrap();
    let seen = server.seen();
    assert_eq!(seen.len(), 1);
    assert_eq!(seen[0].path, "/remote.php/dav/files/me/ws/a.loro");
}

#[test]
fn missing_directories_are_made_once_before_the_files() {
    let made = std::sync::atomic::AtomicUsize::new(0);
    let server = answering(move |request| {
        use std::sync::atomic::Ordering::SeqCst;
        match request.method.as_str() {
            "MKCOL" => {
                made.fetch_add(1, SeqCst);
                status(201)
            }
            _ if made.load(SeqCst) < 2 => status(409),
            _ => status(201),
        }
    });
    let mut store = store(&server, "remote.php/dav");
    let files: [(&str, &[u8]); 3] = [("ws/1/a", b"a"), ("ws/1/b", b"b"), ("ws/1/c", b"c")];
    store.write_all(&files).unwrap();
    let seen = server.seen();
    let made: Vec<_> = seen.iter().filter(|s| s.method == "MKCOL").collect();
    assert_eq!(made.len(), 2);
    assert_eq!(made[0].path, "/remote.php/dav/ws/");
    assert_eq!(seen.len(), 3 + 2 + 3);
}

#[test]
fn a_failed_move_takes_its_temporary_file_away() {
    let server = answering(|request| match request.method.as_str() {
        "MOVE" => status(507),
        _ => status(201),
    });
    let written = store(&server, "dav").write("a", b"x");
    assert!(written.is_err());
    let seen = server.seen();
    assert_eq!(seen.last().unwrap().method, "DELETE");
    assert_eq!(seen.last().unwrap().path, seen[0].path);
}

/// A server behind a proxy that adds HTTPS, which takes no address for its
/// own, holding `files`.
fn unmovable(files: &'static [(&'static str, &'static [u8])]) -> Server {
    answering(move |request| {
        let held = files.iter().find(|(path, _)| *path == request.path);
        match (request.method.as_str(), held) {
            ("MOVE", _) => status(502),
            ("GET", Some((_, bytes))) => Answer::new(200, bytes.to_vec()),
            ("PROPFIND", Some((path, _))) => listing(&[entry(path, false, "")]),
            ("PROPFIND" | "GET", None) => status(404),
            _ => status(204),
        }
    })
}

#[test]
fn a_server_that_refuses_moves_takes_files_at_their_names() {
    let server = unmovable(&[]);
    let mut store = store(&server, "dav");
    store.write("a", b"one").unwrap();
    let seen = server.seen();
    let methods: Vec<&str> = seen.iter().map(|s| s.method.as_str()).collect();
    assert_eq!(methods, ["PUT", "MOVE", "DELETE", "PUT"]);
    assert_eq!(seen[2].path, seen[0].path, "the temporary file goes");
    assert_eq!(seen[3].path, "/dav/a");
    store.write("a", b"two").unwrap();
    let after = &server.seen()[4..];
    assert_eq!(after.len(), 1, "and it isn't asked to move again");
    assert_eq!(
        (after[0].path.as_str(), after[0].method.as_str()),
        ("/dav/a", "PUT")
    );
}

#[test]
fn a_move_the_server_refuses_is_a_copy_that_replaces_nothing() {
    let server = unmovable(&[("/dav/a", b"one"), ("/dav/b", b"two"), ("/dav/c", b"one")]);
    let mut store = store(&server, "dav");
    assert_eq!(store.rename_new("a", "b"), Err(RemoteError::Exists));
    assert!(server
        .seen()
        .iter()
        .all(|s| !matches!(s.method.as_str(), "PUT" | "DELETE")));
    store.rename_new("a", "new").unwrap();
    let (put, gone) = (server.to("/dav/new"), server.seen());
    assert_eq!(put.last().unwrap().body, b"one");
    assert_eq!(gone.last().unwrap().method, "DELETE");
    assert_eq!(gone.last().unwrap().path, "/dav/a");
    store.rename_new("a", "c").unwrap();
    assert!(
        server.to("/dav/c").iter().all(|s| s.method != "PUT"),
        "a try cut short is finished"
    );
}

#[test]
fn an_old_temporary_file_is_swept_and_no_other() {
    let server = answering(|request| match request.method.as_str() {
        "PROPFIND" => listing(&[
            entry("/dav/", true, ""),
            entry("/dav/.a.0123456789abcdef.tmp", false, ""),
            entry("/dav/.b.0123456789abcdef.tmp", false, ""),
        ]),
        _ => status(204),
    });
    let mut store = store(&server, "dav");
    store.write("a", b"x").unwrap();
    store.write("a", b"y").unwrap();
    let seen = server.seen();
    let gone: Vec<_> = seen.iter().filter(|s| s.method == "DELETE").collect();
    assert_eq!(gone.len(), 1, "looked for once, and only this file's");
    assert_eq!(gone[0].path, "/dav/.a.0123456789abcdef.tmp");
}

#[test]
fn a_move_replaces_nothing() {
    let server = answering(|_| status(412));
    let moved = store(&server, "dav").rename_new("a", "b");
    assert_eq!(moved, Err(RemoteError::Exists));
    assert_eq!(server.seen()[0].headers["overwrite"], "F");
}

#[test]
fn a_directory_with_something_in_it_is_kept() {
    let server =
        answering(|_| listing(&[entry("/dav/a/", true, ""), entry("/dav/a/b", false, "")]));
    assert!(store(&server, "dav").remove_dir("a").is_err());
    assert!(server.seen().iter().all(|s| s.method != "DELETE"));
}

#[test]
fn a_refused_sign_in_says_so() {
    let server = answering(|_| status(401));
    assert_eq!(store(&server, "").kind(""), Err(RemoteError::SignIn));
}

#[test]
fn an_etag_counts_once_its_second_has_passed() {
    let strong = "\"5-66\"";
    let at = |modified, answered| version_of(strong, modified, answered);
    assert_eq!(at(Some(5000), Some(7000)), strong);
    assert_eq!(at(Some(5000), Some(6000)), "");
    assert_eq!(at(Some(5000), Some(5000)), "");
    assert_eq!(at(None, Some(7000)), "");
    assert_eq!(at(Some(5000), None), "");
    assert_eq!(version_of("W/\"5-66\"", Some(5000), Some(9000)), "");
}

#[test]
fn reads_http_dates() {
    assert_eq!(http_date_ms("Thu, 01 Jan 1970 00:00:00 GMT"), Some(0));
    assert_eq!(
        http_date_ms("Wed, 01 Mar 2000 00:00:01 GMT"),
        Some(951_868_801_000)
    );
    assert_eq!(http_date_ms("yesterday"), None);
}

/// Every call against a real server, in a directory of its own that it
/// removes: `SVAL_WEBDAV="origin|path|user|password" cargo test real_server
/// -- --ignored --nocapture`.
#[test]
#[ignore = "needs a WebDAV server"]
fn real_server() {
    let at = std::env::var("SVAL_WEBDAV").expect("SVAL_WEBDAV names a server");
    let parts: Vec<&str> = at.split('|').collect();
    let mut store = WebDavStore::at(parts[0], parts[1], parts[2], parts[3]);
    let top = format!("sval test é {}", temporary::name_for("x").len());
    let path = |name: &str| join(&top, name);
    assert_eq!(store.kind(""), Ok(Some(Kind::Dir)), "the folder is there");
    assert_eq!(store.kind(&top), Ok(None), "nothing is left from before");

    let (a, b) = (path("ws/one/a#1%.loro"), path("ws/one/b.loro"));
    store.write_all(&[(&a, b"first"), (&b, b"other")]).unwrap();
    let before = store.list(&path("ws/one")).unwrap();
    assert_eq!(
        before.len(),
        2,
        "both files and no temporary one: {before:?}"
    );
    let of = |listed: &[Child]| {
        let child = listed.iter().find(|child| child.name == "a#1%.loro");
        child.expect("the name comes back as it was").clone()
    };
    assert_eq!((of(&before).size, of(&before).kind), (5, Kind::File));
    assert!(of(&before).modified_ms > 1_700_000_000_000);

    store.write(&a, b"newer").unwrap();
    let after = store.list(&path("ws/one")).unwrap();
    println!(
        "version {:?} then {:?}",
        of(&before).version,
        of(&after).version
    );
    assert!(of(&after).version.is_empty() || of(&after).version != of(&before).version);
    std::thread::sleep(std::time::Duration::from_secs(3));
    let settled = store.list(&path("ws/one")).unwrap();
    println!("and later {:?}", of(&settled).version);
    assert!(
        !of(&settled).version.is_empty(),
        "it is read once from then on"
    );
    let read = store.read_all(&[(&a, 99), (&b, 3), (&path("none"), 9)]);
    assert_eq!(read[0].as_deref(), Ok(&b"newer"[..]));
    assert_eq!(
        read[1].as_deref(),
        Ok(&b"oth"[..]),
        "no more than the limit"
    );
    assert_eq!(read[2], Err(RemoteError::NotFound));

    assert_eq!(store.rename_new(&a, &b), Err(RemoteError::Exists));
    assert_eq!(store.read_all(&[(&b, 99)])[0].as_deref(), Ok(&b"other"[..]));
    store.rename_new(&a, &path("ws/one/c")).unwrap();
    assert_eq!(store.kind(&a), Ok(None));

    store.make_dirs(&path("ws/two")).unwrap();
    store.make_dirs(&path("ws/two")).unwrap();
    assert_eq!(store.kind(&path("ws/two")), Ok(Some(Kind::Dir)));
    assert!(store.remove_dir(&path("ws/one")).is_err(), "it isn't empty");
    for file in [&b, &path("ws/one/c"), &path("ws/one/none")] {
        store.remove_file(file).unwrap();
    }
    for dir in ["ws/one", "ws/two", "ws", ""] {
        store.remove_dir(path(dir).trim_end_matches('/')).unwrap();
    }
    assert_eq!(store.kind(&top), Ok(None), "all of it is gone");
    println!("failures noted: {:?}", store.take_failures());
}
