// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The helper's life: the handshake, then the browser's requests from stdin
//! and the network's events to stdout, until stdin closes.
//!
//! The browser asks, each frame with an `op`:
//!
//! - `listen` `{ port }`: listen at `port`, or at one the system picks when
//!   it is 0 or taken, and at a second port the system picks, which is the
//!   one announced. Answers `listening` `{ port, announced }`, or
//!   `not-listening` `{ error }`.
//! - `find` `{ nonce, tag }`: announce this computer with them and watch for
//!   others, once listening. The announcement carries the second port, drawn
//!   at each start, so the networks a computer joins see no port that ties
//!   its starts together. The first stays the same from start to start, for
//!   the addresses the other devices keep.
//! - `look`: answers `addresses` `{ addresses }`, this machine's own.
//! - `connect` `{ id, at }`: connect to `at`, an address with its port,
//!   under an id the browser picks, which opens with `o`.
//! - `send` `{ id, data }`: send these bytes, as base64.
//! - `proved` `{ id }`: the other device has shown that it holds the key. A
//!   connection that ends before this counts against its address.
//! - `close` `{ id }`: close it.
//!
//! The helper tells, each frame with an `event`, besides those answers:
//!
//! - `found` `{ name, nonce, tag, at }` and `lost` `{ name }`.
//! - `opened` `{ id }`: a connection the browser asked for is open, or
//!   another device opened one and has sent its first bytes, under an id
//!   that opens with `i`.
//! - `data` `{ id, data }`.
//! - `closed` `{ id, error }`: it ended, or never opened. The browser hears
//!   nothing more of a connection it closed itself.

use crate::door::{Door, MOST_OPENING, MOST_OPENING_FROM, MOST_SHAKING};
use crate::find::{self, Announcement, Sighting};
use crate::frame::{encode_frame, read_frame};
use crate::ranges::{own_addresses, Ranges};
use base64::prelude::{Engine as _, BASE64_STANDARD};
use serde_json::{json, Value};
use socket2::{Domain, Protocol, Socket, Type};
use std::collections::BTreeMap;
use std::io::{self, Read, Write};
use std::net::{
    IpAddr, Ipv4Addr, Ipv6Addr, Shutdown, SocketAddr, SocketAddrV6, TcpListener, TcpStream,
};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{mpsc, Arc, Mutex, MutexGuard};
use std::time::{Duration, Instant};

/// The protocol this helper speaks, the handshake's `hello`. The browser
/// accepts a helper that speaks its own version or the one before, whatever
/// its build, so the version moves only for a change an older helper cannot
/// speak, on both sides at once.
pub const HELLO: u64 = 1;

/// The build of Sval this helper was packaged with. The packaged build sets
/// `SVAL_BUILD_ID` to Sval's build id, and any other build reports the crate
/// version. The browser logs it and never matches it.
pub const BUILD: &str = match option_env!("SVAL_BUILD_ID") {
    Some(build) => build,
    None => concat!(env!("CARGO_PKG_VERSION"), "-dev"),
};

/// What a helper exits with once its stdin has closed.
pub const EXIT_CLOSED: i32 = 0;
/// What a helper exits with when its command line, or the browser's first
/// frame, is not one it can work with.
pub const EXIT_USAGE: i32 = 2;
/// What a helper exits with when a frame from the browser does not parse, or
/// it cannot write to stdout.
pub const EXIT_PIPE: i32 = 3;

/// How long a connection may take to open.
const OPENING_TIME: Duration = Duration::from_secs(5);
/// How long a device that connected may take to send its first bytes.
const FIRST_BYTES_TIME: Duration = Duration::from_secs(5);
/// How long one write may wait on a device that reads nothing.
const WRITING_TIME: Duration = Duration::from_secs(30);
/// How many bytes may wait to be sent on one connection. Over the engine's
/// longest message with its framing, twice.
const MOST_WAITING: usize = 20 * 1024 * 1024;
/// How many connections of the browser's own may be opening or open.
const MOST_OUTGOING: usize = 64;
/// How many bytes one `data` event carries.
const READ: usize = 64 * 1024;
/// How every device's first message opens: its length, two bytes big-endian,
/// and a Noise handshake message is 48 bytes long.
const FIRST_BYTES: [u8; 2] = [0, 48];

struct Connection {
    /// `None` while it is opening.
    stream: Option<TcpStream>,
    queue: Option<mpsc::Sender<Vec<u8>>>,
    waiting: Arc<AtomicUsize>,
    /// Where another device connected from, and `None` for one the browser
    /// asked for.
    from: Option<IpAddr>,
    shaking: bool,
    /// Whether it opened as a handshake does. One that opened any other way
    /// is dropped unanswered, and counts against nobody, since a web page
    /// can open such a connection from another of the user's own devices.
    counts: bool,
}

impl Connection {
    fn end(self) {
        if let Some(stream) = self.stream {
            let _ = stream.shutdown(Shutdown::Both);
        }
    }
}

#[derive(Default)]
struct Table {
    /// Every connection neither side has closed. Whoever takes one out is
    /// the one that ends it, so its end is told once.
    connections: BTreeMap<String, Connection>,
    door: Door,
    accepted: u64,
}

impl Table {
    fn count(&self, pick: impl Fn(&Connection) -> bool) -> usize {
        self.connections.values().filter(|one| pick(one)).count()
    }
}

/// What every thread shares.
struct Helper {
    ranges: Ranges,
    table: Mutex<Table>,
    out: Mutex<io::Stdout>,
}

impl Helper {
    fn table(&self) -> MutexGuard<'_, Table> {
        self.table.lock().unwrap()
    }

    /// Tells the browser. A browser slow to read holds up the thread that
    /// tells, which stops reading its socket, so nothing piles up here.
    fn tell(&self, event: &Value) {
        let frame = encode_frame(event).expect("every event is far below the limit");
        let mut out = self.out.lock().unwrap();
        if out.write_all(&frame).and_then(|()| out.flush()).is_err() {
            std::process::exit(EXIT_PIPE);
        }
    }

    /// Takes `id` out, if it is still held. One that another device opened
    /// with a handshake and never proved counts against its address,
    /// whichever end closed it: it has used a place and the browser's time.
    fn take(&self, id: &str) -> Option<Connection> {
        let mut table = self.table();
        let connection = table.connections.remove(id)?;
        if let (Some(from), true) = (connection.from, connection.shaking && connection.counts) {
            table.door.note_failure(from, Instant::now());
        }
        Some(connection)
    }

    /// Ends `id` if it is still held, and tells the browser.
    fn lose(&self, id: &str, error: Option<io::ErrorKind>) {
        if let Some(connection) = self.take(id) {
            connection.end();
            self.tell(&json!({
                "event": "closed",
                "id": id,
                "error": error.map(|kind| format!("{kind:?}")),
            }));
        }
    }

    /// Starts sending on `stream`, the connection `id`, whose entry the
    /// caller has in hand.
    fn attach(self: &Arc<Self>, id: &str, connection: &mut Connection, stream: &TcpStream) -> bool {
        // A keystroke's change is far below a segment, and waits on no other.
        let _ = stream.set_nodelay(true);
        let _ = stream.set_write_timeout(Some(WRITING_TIME));
        let (Ok(held), Ok(mut writing)) = (stream.try_clone(), stream.try_clone()) else {
            return false;
        };
        let (queue, queued) = mpsc::channel::<Vec<u8>>();
        connection.stream = Some(held);
        connection.queue = Some(queue);
        let waiting = Arc::clone(&connection.waiting);
        let helper = Arc::clone(self);
        let id = id.to_string();
        std::thread::spawn(move || {
            // Ends once the entry, which holds the sender, is gone.
            for bytes in queued {
                if let Err(err) = writing.write_all(&bytes) {
                    helper.lose(&id, Some(err.kind()));
                    return;
                }
                waiting.fetch_sub(bytes.len(), Ordering::Relaxed);
            }
        });
        true
    }

    /// Passes on what `stream` receives until it ends.
    fn read(&self, id: &str, mut stream: TcpStream) {
        let mut buffer = vec![0; READ];
        loop {
            match stream.read(&mut buffer) {
                Ok(0) => return self.lose(id, None),
                Ok(length) => self.tell_data(id, &buffer[..length]),
                Err(err) if err.kind() == io::ErrorKind::Interrupted => {}
                Err(err) => return self.lose(id, Some(err.kind())),
            }
        }
    }

    fn tell_data(&self, id: &str, bytes: &[u8]) {
        let data = BASE64_STANDARD.encode(bytes);
        self.tell(&json!({ "event": "data", "id": id, "data": data }));
    }

    fn connect(self: &Arc<Self>, id: &str, at: &str) {
        let refused = |error: &str| {
            self.tell(&json!({ "event": "closed", "id": id, "error": error }));
        };
        let at = match at.parse::<SocketAddr>() {
            Ok(at) if at.port() != 0 && self.ranges.allow(at.ip()) => at,
            _ => return refused("AddressRefused"),
        };
        {
            let mut table = self.table();
            let full = table.count(|one| one.from.is_none()) >= MOST_OUTGOING;
            if full || !id.starts_with('o') || table.connections.contains_key(id) {
                drop(table);
                return refused("ConnectionRefusedHere");
            }
            table
                .connections
                .insert(id.to_string(), Connection::new(None));
        }
        let helper = Arc::clone(self);
        let id = id.to_string();
        std::thread::spawn(move || {
            let stream = match TcpStream::connect_timeout(&at, OPENING_TIME) {
                Ok(stream) => stream,
                Err(err) => return helper.lose(&id, Some(err.kind())),
            };
            {
                let mut table = helper.table();
                // The browser may have closed it while it opened.
                let Some(connection) = table.connections.get_mut(&id) else {
                    return;
                };
                if !helper.attach(&id, connection, &stream) {
                    drop(table);
                    return helper.lose(&id, Some(io::ErrorKind::Other));
                }
            }
            helper.tell(&json!({ "event": "opened", "id": id }));
            helper.read(&id, stream);
        });
    }

    /// Takes or refuses a connection another device opened.
    fn admit(self: &Arc<Self>, mut stream: TcpStream, from: IpAddr) {
        let from = from.to_canonical();
        // Dropping the stream closes it, with nothing read and nothing said.
        if !self.ranges.allow(from) {
            return;
        }
        let id = {
            let mut table = self.table();
            let open = table.count(|one| one.from.is_some());
            let shaking = table.count(Connection::is_counted_shaking);
            let opening = table.count(|one| one.from.is_some() && !one.counts);
            let opening_here = table.count(|one| one.from == Some(from) && !one.counts);
            if opening >= MOST_OPENING
                || opening_here >= MOST_OPENING_FROM
                || !table.door.admits(from, open, shaking, Instant::now())
            {
                return;
            }
            table.accepted += 1;
            let id = format!("i{}", table.accepted);
            let mut connection = Connection::new(Some(from));
            if !self.attach(&id, &mut connection, &stream) {
                return;
            }
            table.connections.insert(id.clone(), connection);
            id
        };
        let helper = Arc::clone(self);
        std::thread::spawn(move || {
            // The browser hears of it once it has opened as a handshake does,
            // so one that only connects, or sends anything else, costs the
            // browser nothing.
            let mut buffer = vec![0; READ];
            let _ = stream.set_read_timeout(Some(FIRST_BYTES_TIME));
            let length = match first_bytes(&mut stream, &mut buffer) {
                Some(length) if buffer[..2] == FIRST_BYTES => length,
                _ => {
                    if let Some(connection) = helper.take(&id) {
                        connection.end();
                    }
                    return;
                }
            };
            {
                let mut table = helper.table();
                let full = table.count(Connection::is_counted_shaking) >= MOST_SHAKING;
                match table.connections.get_mut(&id) {
                    Some(connection) if !full => connection.counts = true,
                    Some(_) => {
                        drop(table);
                        if let Some(connection) = helper.take(&id) {
                            connection.end();
                        }
                        return;
                    }
                    None => return,
                }
            }
            let _ = stream.set_read_timeout(None);
            helper.tell(&json!({ "event": "opened", "id": id }));
            helper.tell_data(&id, &buffer[..length]);
            drop(buffer);
            helper.read(&id, stream);
        });
    }

    fn send(&self, id: &str, data: &str) {
        let Ok(bytes) = BASE64_STANDARD.decode(data) else {
            std::process::exit(EXIT_PIPE);
        };
        let over = {
            let table = self.table();
            let Some(connection) = table.connections.get(id) else {
                // It ended while the browser was sending.
                return;
            };
            let Some(queue) = &connection.queue else {
                return;
            };
            let length = bytes.len();
            let waiting = connection.waiting.fetch_add(length, Ordering::Relaxed) + length;
            waiting > MOST_WAITING || queue.send(bytes).is_err()
        };
        if over {
            self.lose(id, Some(io::ErrorKind::TimedOut));
        }
    }

    fn close(&self, id: &str) {
        if let Some(connection) = self.take(id) {
            connection.end();
        }
    }

    /// Listens, and answers the port kept from start to start and the one
    /// announced.
    fn listen(self: &Arc<Self>, port: u16) -> Option<(u16, u16)> {
        let mut listeners = match bind(port, self.ranges) {
            Ok(listeners) => listeners,
            Err(err) => {
                let error = format!("{:?}", err.kind());
                self.tell(&json!({ "event": "not-listening", "error": error }));
                return None;
            }
        };
        let port = listeners[0].local_addr().ok()?.port();
        // Without a second port, the first is announced.
        let mut announced = port;
        if let Ok(more) = bind(0, self.ranges) {
            if let Some(at) = more.first().and_then(|one| one.local_addr().ok()) {
                announced = at.port();
                listeners.extend(more);
            }
        }
        for listener in listeners {
            let helper = Arc::clone(self);
            std::thread::spawn(move || loop {
                match listener.accept() {
                    Ok((stream, from)) => helper.admit(stream, from.ip()),
                    // Out of descriptors, or a connection that ended before
                    // it was taken. The wait keeps the first from spinning.
                    Err(_) => std::thread::sleep(Duration::from_millis(100)),
                }
            });
        }
        self.tell(&json!({ "event": "listening", "port": port, "announced": announced }));
        Some((port, announced))
    }

    fn see(&self, sighting: Sighting) {
        self.tell(&match sighting {
            Sighting::Found {
                name,
                announcement,
                at,
            } => json!({
                "event": "found",
                "name": name,
                "nonce": announcement.nonce,
                "tag": announcement.tag,
                "at": at.iter().map(SocketAddr::to_string).collect::<Vec<_>>(),
            }),
            Sighting::Lost { name } => json!({ "event": "lost", "name": name }),
        });
    }
}

impl Connection {
    /// Whether another device opened it with a handshake and has yet to
    /// prove that it holds the key.
    fn is_counted_shaking(&self) -> bool {
        self.from.is_some() && self.shaking && self.counts
    }

    fn new(from: Option<IpAddr>) -> Self {
        Connection {
            stream: None,
            queue: None,
            waiting: Arc::default(),
            from,
            shaking: true,
            counts: false,
        }
    }
}

/// Reads into `buffer` until it holds at least the first two bytes, and
/// answers how many it holds, or `None` when the stream ends or waits too
/// long first.
fn first_bytes(stream: &mut TcpStream, buffer: &mut [u8]) -> Option<usize> {
    let mut length = 0;
    while length < FIRST_BYTES.len() {
        match stream.read(&mut buffer[length..]) {
            Ok(0) => return None,
            Ok(more) => length += more,
            Err(err) if err.kind() == io::ErrorKind::Interrupted => {}
            Err(_) => return None,
        }
    }
    Some(length)
}

/// Listeners for IPv4 and IPv6 at one port: `port`, or one the system picks
/// when it is 0 or taken. IPv6 is left out on a machine without it.
fn bind(port: u16, ranges: Ranges) -> io::Result<Vec<TcpListener>> {
    let (v4, v6) = if ranges.loopback {
        (Ipv4Addr::LOCALHOST, Ipv6Addr::LOCALHOST)
    } else {
        (Ipv4Addr::UNSPECIFIED, Ipv6Addr::UNSPECIFIED)
    };
    let first = match TcpListener::bind((v4, port)) {
        Err(_) if port != 0 => TcpListener::bind((v4, 0))?,
        bound => bound?,
    };
    let port = first.local_addr()?.port();
    let second = || -> io::Result<TcpListener> {
        let socket = Socket::new(Domain::IPV6, Type::STREAM, Some(Protocol::TCP))?;
        socket.set_only_v6(true)?;
        // As std's own listeners do on Unix, so a restart takes the port
        // back at once. On Windows it would let another program share it.
        #[cfg(unix)]
        socket.set_reuse_address(true)?;
        socket.bind(&SocketAddrV6::new(v6, port, 0, 0).into())?;
        socket.listen(128)?;
        Ok(socket.into())
    };
    Ok(std::iter::once(first).chain(second().ok()).collect())
}

/// Serves the browser on stdin and stdout until stdin closes, and answers
/// what to exit with.
pub fn run() -> i32 {
    let mut stdin = io::stdin().lock();
    let hello = match read_frame(&mut stdin) {
        Ok(Some(hello)) if hello["hello"].as_u64().is_some_and(|version| version >= 1) => hello,
        _ => return EXIT_USAGE,
    };
    let helper = Arc::new(Helper {
        ranges: Ranges {
            loopback: hello["loopback"] == true,
        },
        table: Mutex::default(),
        out: Mutex::new(io::stdout()),
    });
    helper.tell(&json!({ "hello": HELLO, "build": BUILD }));

    let mut port = None;
    // Held for its end, which takes the announcement back.
    let mut finding: Option<find::Finding> = None;
    loop {
        let request = match read_frame(&mut stdin) {
            Ok(Some(request)) => request,
            Ok(None) => {
                drop(finding);
                return EXIT_CLOSED;
            }
            Err(_) => return EXIT_PIPE,
        };
        let text = |key: &str| request[key].as_str().unwrap_or("");
        match text("op") {
            "listen" if port.is_none() => {
                let wanted = request["port"].as_u64().unwrap_or(0);
                port = helper.listen(u16::try_from(wanted).unwrap_or(0));
            }
            "find" => {
                let own = Announcement::new(text("nonce"), text("tag"));
                if let (Some(own), Some((_, port)), None) = (own, port, &finding) {
                    let seeing = Arc::clone(&helper);
                    let started = find::start(own, port, helper.ranges, move |one| seeing.see(one));
                    match started {
                        Ok(started) => finding = Some(started),
                        Err(error) => {
                            helper.tell(&json!({ "event": "not-finding", "error": error }));
                        }
                    }
                }
            }
            "look" => {
                let addresses: Vec<String> = own_addresses(helper.ranges)
                    .iter()
                    .map(IpAddr::to_string)
                    .collect();
                helper.tell(&json!({ "event": "addresses", "addresses": addresses }));
            }
            "connect" => helper.connect(text("id"), text("at")),
            "send" => helper.send(text("id"), text("data")),
            "proved" => {
                if let Some(connection) = helper.table().connections.get_mut(text("id")) {
                    connection.shaking = false;
                }
            }
            "close" => helper.close(text("id")),
            // An op a newer browser adds.
            _ => {}
        }
    }
}
