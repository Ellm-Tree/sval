// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The helper as the browser runs it: the program, over its stdin and stdout,
//! on loopback alone.

use base64::prelude::{Engine as _, BASE64_STANDARD};
use serde_json::{json, Value};
use std::io::{Read, Write};
use std::net::{Ipv6Addr, TcpListener, TcpStream};
use std::process::{Child, ChildStdin, Command, Stdio};
use std::sync::mpsc::{self, Receiver};
use std::time::Duration;
use sval_direct::door::{MOST_CONNECTIONS, MOST_FAILED, MOST_OPENING_FROM, MOST_SHAKING};
use sval_direct::frame::{read_frame, write_frame};
use sval_direct::serve::{EXIT_CLOSED, EXIT_PIPE, EXIT_USAGE, HELLO};

/// How long a test waits for what must come.
const COMES: Duration = Duration::from_secs(20);
/// How long a test waits for what must not.
const NOTHING: Duration = Duration::from_millis(300);

struct Helper {
    child: Child,
    stdin: Option<ChildStdin>,
    told: Receiver<Value>,
}

impl Helper {
    fn spawn() -> Self {
        let mut child = Command::new(env!("CARGO_BIN_EXE_sval-direct"))
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let stdin = child.stdin.take();
        let mut stdout = child.stdout.take().unwrap();
        let (tell, told) = mpsc::channel();
        std::thread::spawn(move || {
            while let Ok(Some(event)) = read_frame(&mut stdout) {
                if tell.send(event).is_err() {
                    return;
                }
            }
        });
        Helper { child, stdin, told }
    }

    fn start() -> Self {
        let mut helper = Self::spawn();
        helper.ask(json!({ "hello": HELLO, "build": "test", "loopback": true }));
        assert_eq!(helper.hears()["hello"], HELLO);
        helper
    }

    /// Started and listening, with its port.
    fn listening() -> (Self, u16) {
        let mut helper = Self::start();
        helper.ask(json!({ "op": "listen", "port": 0 }));
        let port = helper.hears_event("listening")["port"].as_u64().unwrap();
        (helper, port as u16)
    }

    fn ask(&mut self, frame: Value) {
        write_frame(self.stdin.as_mut().unwrap(), &frame).unwrap();
    }

    fn hears(&self) -> Value {
        self.told.recv_timeout(COMES).expect("an event")
    }

    fn hears_event(&self, event: &str) -> Value {
        let heard = self.hears();
        assert_eq!(heard["event"], event, "{heard}");
        heard
    }

    fn hears_nothing(&self) {
        if let Ok(heard) = self.told.recv_timeout(NOTHING) {
            panic!("heard {heard}");
        }
    }

    fn send(&mut self, id: &str, bytes: &[u8]) {
        self.ask(json!({ "op": "send", "id": id, "data": BASE64_STANDARD.encode(bytes) }));
    }

    /// The next `length` bytes `id` receives.
    fn receives(&self, id: &str, length: usize) -> Vec<u8> {
        let mut bytes = Vec::new();
        while bytes.len() < length {
            let heard = self.hears_event("data");
            assert_eq!(heard["id"], id);
            bytes.extend(
                BASE64_STANDARD
                    .decode(heard["data"].as_str().unwrap())
                    .unwrap(),
            );
        }
        assert_eq!(bytes.len(), length);
        bytes
    }

    /// The id of a connection a device opens by sending `bytes`.
    fn takes(&self, bytes: &[u8]) -> String {
        let id = self.hears_event("opened")["id"]
            .as_str()
            .unwrap()
            .to_string();
        assert_eq!(self.receives(&id, bytes.len()), bytes);
        id
    }

    fn exit_code(&mut self) -> Option<i32> {
        self.stdin.take();
        self.child.wait().unwrap().code()
    }
}

impl Drop for Helper {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

fn dial(port: u16) -> TcpStream {
    let stream = TcpStream::connect(("127.0.0.1", port)).unwrap();
    stream.set_read_timeout(Some(COMES)).unwrap();
    stream
}

/// Whether the helper hung up on `stream`.
fn hung_up(mut stream: &TcpStream) -> bool {
    // A socket closed with bytes it never read resets the connection, which
    // Windows can report as aborted.
    match stream.read(&mut [0]) {
        Ok(0) => true,
        Err(err)
            if matches!(
                err.kind(),
                std::io::ErrorKind::ConnectionReset | std::io::ErrorKind::ConnectionAborted
            ) =>
        {
            true
        }
        other => {
            eprintln!("still open: {other:?}");
            false
        }
    }
}

#[test]
fn it_exits_when_stdin_closes_and_refuses_what_is_no_hello() {
    assert_eq!(Helper::start().exit_code(), Some(EXIT_CLOSED));

    let (mut busy, port) = Helper::listening();
    let _open = dial(port);
    assert_eq!(
        busy.exit_code(),
        Some(EXIT_CLOSED),
        "with a connection open"
    );

    let mut stranger = Helper::spawn();
    stranger.ask(json!({ "op": "look" }));
    assert_eq!(stranger.exit_code(), Some(EXIT_USAGE));

    let mut garbled = Helper::start();
    let stdin = garbled.stdin.as_mut().unwrap();
    stdin.write_all(&u32::MAX.to_be_bytes()).unwrap();
    assert_eq!(garbled.child.wait().unwrap().code(), Some(EXIT_PIPE));
}

#[test]
fn two_helpers_carry_bytes_both_ways() {
    let (mut here, port) = Helper::listening();
    let mut there = Helper::start();
    there.ask(json!({ "op": "connect", "id": "o1", "at": format!("127.0.0.1:{port}") }));
    assert_eq!(there.hears_event("opened")["id"], "o1");
    here.hears_nothing();

    there.send("o1", b"\0\x30first");
    let id = here.takes(b"\0\x30first");
    here.ask(json!({ "op": "proved", "id": id }));

    let big: Vec<u8> = (0..3_000_000u32).map(|n| n as u8).collect();
    for chunk in big.chunks(500_000) {
        here.send(&id, chunk);
    }
    assert_eq!(there.receives("o1", big.len()), big);

    here.ask(json!({ "op": "close", "id": id }));
    let closed = there.hears_event("closed");
    assert_eq!(
        (&closed["id"], &closed["error"]),
        (&json!("o1"), &Value::Null)
    );
    here.hears_nothing();
}

#[test]
fn it_listens_on_ipv6_at_the_same_port() {
    // A container may have no IPv6.
    if TcpListener::bind((Ipv6Addr::LOCALHOST, 0)).is_err() {
        return;
    }
    let (here, port) = Helper::listening();
    let mut there = Helper::start();
    there.ask(json!({ "op": "connect", "id": "o1", "at": format!("[::1]:{port}") }));
    there.hears_event("opened");
    there.send("o1", b"\0\x30hello");
    here.takes(b"\0\x30hello");
}

#[test]
fn a_taken_port_gives_another() {
    let taken = TcpListener::bind(("127.0.0.1", 0)).unwrap();
    let port = taken.local_addr().unwrap().port();
    let mut helper = Helper::start();
    helper.ask(json!({ "op": "listen", "port": port }));
    let got = helper.hears_event("listening")["port"].as_u64().unwrap();
    assert_ne!(got, u64::from(port));
    dial(got as u16);
}

#[test]
fn it_announces_a_port_of_its_own_and_takes_connections_at_both() {
    let (_first, kept) = Helper::listening();
    drop(_first);
    let mut helper = Helper::start();
    helper.ask(json!({ "op": "listen", "port": kept }));
    let listening = helper.hears_event("listening");
    assert_eq!(listening["port"], kept, "the kept port is taken again");
    let announced = listening["announced"].as_u64().unwrap() as u16;
    assert_ne!(announced, kept, "the announced port is another");
    let mut open = Vec::new();
    for port in [kept, announced] {
        let mut stream = dial(port);
        stream.write_all(b"\0\x30hello").unwrap();
        helper.takes(b"\0\x30hello");
        open.push(stream);
    }
}

#[test]
fn it_never_connects_to_a_public_address() {
    let mut helper = Helper::start();
    for at in [
        "8.8.8.8:443",
        "[2001:4860:4860::8888]:443",
        "example.com:80",
        "127.0.0.1:0",
        "",
    ] {
        helper.ask(json!({ "op": "connect", "id": "o1", "at": at }));
        assert_eq!(
            helper.hears_event("closed")["error"],
            "AddressRefused",
            "{at}"
        );
    }
}

#[test]
fn a_connection_that_cannot_open_is_told_once() {
    // The near end of an open connection holds its port and listens for
    // nothing, so a connection there is refused, and no test running beside
    // this one can be given the port to listen at.
    let listener = TcpListener::bind(("127.0.0.1", 0)).unwrap();
    let holder = TcpStream::connect(listener.local_addr().unwrap()).unwrap();
    let at = holder.local_addr().unwrap().to_string();
    let mut helper = Helper::start();
    helper.ask(json!({ "op": "connect", "id": "o1", "at": at }));
    let closed = helper.hears_event("closed");
    assert_eq!(
        (&closed["id"], &closed["error"]),
        (&json!("o1"), &json!("ConnectionRefused"))
    );
    helper.send("o1", b"late");
    helper.ask(json!({ "op": "close", "id": "o1" }));
    helper.hears_nothing();
}

#[test]
fn only_so_many_devices_prove_themselves_at_once() {
    let (mut helper, port) = Helper::listening();
    let mut open = Vec::new();
    let mut ids = Vec::new();
    for _ in 0..MOST_SHAKING {
        let mut stream = dial(port);
        stream.write_all(b"\0\x30x").unwrap();
        ids.push(helper.takes(b"\0\x30x"));
        open.push(stream);
    }
    let mut extra = dial(port);
    extra.write_all(b"\0\x30x").unwrap();
    assert!(hung_up(&extra), "one too many");

    while open.len() < MOST_CONNECTIONS {
        for id in ids.drain(..) {
            helper.ask(json!({ "op": "proved", "id": id }));
        }
        // `look` is answered after the frames before it.
        helper.ask(json!({ "op": "look" }));
        helper.hears_event("addresses");
        let mut stream = dial(port);
        stream.write_all(b"\0\x30x").unwrap();
        ids.push(helper.takes(b"\0\x30x"));
        open.push(stream);
    }
    for id in ids.drain(..) {
        helper.ask(json!({ "op": "proved", "id": id }));
    }
    helper.ask(json!({ "op": "look" }));
    helper.hears_event("addresses");
    assert!(hung_up(&dial(port)), "every place is taken");

    drop(open.pop());
    helper.hears_event("closed");
    dial(port).write_all(b"\0\x30again").unwrap();
    helper.takes(b"\0\x30again");
}

#[test]
fn an_address_that_keeps_failing_is_refused() {
    let (mut helper, port) = Helper::listening();
    for _ in 0..MOST_FAILED {
        let mut stream = dial(port);
        stream.write_all(b"\0\x30garbage").unwrap();
        let id = helper.takes(b"\0\x30garbage");
        helper.ask(json!({ "op": "close", "id": id }));
        assert!(hung_up(&stream));
    }
    assert!(hung_up(&dial(port)));
    helper.hears_nothing();
}

#[test]
fn an_address_that_sends_garbage_and_hangs_up_is_refused() {
    let (helper, port) = Helper::listening();
    for _ in 0..MOST_FAILED {
        dial(port).write_all(b"\0\x30garbage").unwrap();
        helper.takes(b"\0\x30garbage");
        helper.hears_event("closed");
    }
    assert!(hung_up(&dial(port)));
    helper.hears_nothing();
}

#[test]
fn one_that_opens_as_no_handshake_is_dropped_and_counts_against_nobody() {
    let (helper, port) = Helper::listening();
    // What a web page on another of the user's devices can send, and an
    // empty connection, as a page's preconnect makes.
    for _ in 0..MOST_FAILED * 2 {
        let mut page = dial(port);
        page.write_all(b"GET / HTTP/1.1\r\n\r\n").unwrap();
        assert!(hung_up(&page));
        drop(dial(port));
    }
    // The hang-ups are read by threads of their own.
    std::thread::sleep(Duration::from_millis(100));
    helper.hears_nothing();
    dial(port).write_all(b"\0\x30hello").unwrap();
    helper.takes(b"\0\x30hello");
}

#[test]
fn one_address_holds_few_connections_that_say_nothing() {
    let (helper, port) = Helper::listening();
    let silent: Vec<TcpStream> = (0..MOST_OPENING_FROM).map(|_| dial(port)).collect();
    // The listener takes each on a thread of its own.
    std::thread::sleep(Duration::from_millis(100));
    let refused = dial(port);
    refused
        .set_read_timeout(Some(Duration::from_secs(1)))
        .unwrap();
    assert!(hung_up(&refused), "one more is refused at once");
    drop(silent);
    std::thread::sleep(Duration::from_millis(100));
    dial(port).write_all(b"\0\x30hello").unwrap();
    helper.takes(b"\0\x30hello");
}

#[test]
fn a_first_message_split_after_one_byte_is_taken() {
    let (helper, port) = Helper::listening();
    let mut stream = dial(port);
    stream.write_all(b"\0").unwrap();
    std::thread::sleep(Duration::from_millis(100));
    stream.write_all(b"\x30rest").unwrap();
    let id = helper.hears_event("opened")["id"]
        .as_str()
        .unwrap()
        .to_string();
    let mut bytes = Vec::new();
    while bytes.len() < 6 {
        let heard = helper.hears_event("data");
        assert_eq!(heard["id"], id.as_str());
        bytes.extend(
            BASE64_STANDARD
                .decode(heard["data"].as_str().unwrap())
                .unwrap(),
        );
    }
    assert_eq!(bytes, b"\0\x30rest");
}

#[test]
fn a_proved_device_that_hangs_up_is_never_refused() {
    let (mut helper, port) = Helper::listening();
    for _ in 0..MOST_FAILED + 2 {
        let mut stream = dial(port);
        stream.write_all(b"\0\x30hello").unwrap();
        let id = helper.takes(b"\0\x30hello");
        helper.ask(json!({ "op": "proved", "id": id }));
        // `look` is answered after the frame before it.
        helper.ask(json!({ "op": "look" }));
        helper.hears_event("addresses");
        drop(stream);
        helper.hears_event("closed");
    }
}

#[test]
fn one_that_says_nothing_is_dropped_untold() {
    let (helper, port) = Helper::listening();
    drop(dial(port));
    let silent = dial(port);
    assert!(hung_up(&silent));
    helper.hears_nothing();
}

#[test]
fn a_device_that_reads_nothing_is_let_go() {
    let (mut helper, port) = Helper::listening();
    let mut stream = dial(port);
    stream.write_all(b"\0\x30x").unwrap();
    let id = helper.takes(b"\0\x30x");
    let chunk = vec![0; 700_000];
    for _ in 0..40 {
        helper.send(&id, &chunk);
    }
    assert_eq!(helper.hears_event("closed")["id"], json!(id));
}
