// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! One connection between two of a user's devices (direct sync spec, §4, §5
//! and §7).
//!
//! Bytes in, bytes out: the host moves them and passes the time in, as a
//! count of milliseconds that only goes forward. Nothing here opens a socket
//! or reads a clock.
//!
//! The two ends prove to each other that they hold the sync key, by a Noise
//! handshake keyed with a subkey of it. Then each says which version of each
//! document it holds, and sends the operations the other lacks. What to send
//! is always worked out from two versions, so nothing is queued for a slow
//! device and nothing goes back to the device it came from.
//!
//! On the wire each Noise message follows its length, as two bytes with the
//! greater first. A message of the protocol is split over as many as it
//! needs, each opening with a byte that says whether it is the last.

use std::collections::BTreeMap;

use loro::{ExportMode, VersionVector};
use serde::{Deserialize, Serialize};
use snow::{Builder, HandshakeState, TransportState};

use crate::crypto::{self, Key};
use crate::loro_file::version_vector;
use crate::store::DeviceId;
use crate::sync::FileCopies;
use crate::sync_loro::{Arrived, Offered, offered};

const PATTERN: &str = "Noise_NNpsk0_25519_AESGCM_SHA256";

/// What both ends mix into the handshake, so two major versions fail there.
const PROLOGUE: &[u8] = b"sval-direct 1";

/// The protocol's minor version. A build adds a message type by raising it,
/// and an end skips a type it doesn't know.
const MINOR: u32 = 1;

/// The longest message an end takes or sends.
pub const MAX_MESSAGE: usize = 8 * 1024 * 1024;

/// The most bytes of changes one document holds for its next profile pass,
/// from every connection together. A change past it is left for the folder
/// to bring, so a device that sends faster than the passes run fills no
/// memory.
pub const MAX_ARRIVED: usize = 4 * MAX_MESSAGE;

const MAX_NOISE: usize = 65535;
const TAG: usize = 16;
const CHUNK: usize = MAX_NOISE - TAG - 1;

/// Each handshake message is one public key and one tag. Any other length is
/// refused before it is held.
const HANDSHAKE_MESSAGE: usize = 32 + TAG;

/// How long, in milliseconds, a handshake may take, hellos included.
const HANDSHAKE_TIME: u64 = 5_000;
/// How long an end hears nothing before it asks whether the other is there.
const QUIET_TIME: u64 = 30_000;
/// How long it waits for an answer.
const ANSWER_TIME: u64 = 10_000;

const HELLO: u8 = 1;
const CHANGES: u8 = 2;
const HAVE: u8 = 3;
const BEHIND: u8 = 4;
const PING: u8 = 5;
const PONG: u8 = 6;
const PLACE: u8 = 7;

/// The longest place, as JSON (spec §7).
pub const MAX_PLACE: usize = 4 * 1024;
/// The most places one message carries: the most tabs a device keeps places
/// for (spec §6.2).
pub const MAX_PLACES: usize = 50;
/// How often an end sends places, in milliseconds.
const PLACE_TIME: u64 = 1_000;
/// How far ahead of that pace the other end's places may arrive, since the
/// network can bunch messages that were sent a second apart.
const PLACE_SLACK: u64 = 3_000;

/// Why a connection ended. The host closes its socket and says nothing to
/// the other end.
#[derive(Debug, Clone, Copy, PartialEq, Eq, thiserror::Error)]
pub enum Closed {
    /// The other end does not hold the sync key, or speaks another version.
    #[error("the handshake failed")]
    Handshake,
    /// The other end sent something the protocol does not allow.
    #[error("the other end broke the protocol")]
    Protocol,
    #[error("a message was too long")]
    TooLong,
    /// The other end sent places faster than the limit.
    #[error("the other end sent too often")]
    TooMany,
    #[error("the other end stopped answering")]
    Silent,
    /// The other end is this device.
    #[error("the connection leads back to this device")]
    Itself,
    /// The host's entropy source failed.
    #[error("no randomness for the handshake")]
    NoEntropy,
}

impl Closed {
    /// The stable code a host branches on (`docs/host-contract.md` §13).
    pub fn code(self) -> &'static str {
        match self {
            Closed::Handshake => "direct_handshake",
            Closed::Protocol => "direct_protocol",
            Closed::TooLong => "direct_too_long",
            Closed::TooMany => "direct_too_many",
            Closed::Silent => "direct_silent",
            Closed::Itself => "direct_itself",
            Closed::NoEntropy => "direct_no_entropy",
        }
    }
}

/// What the host is told of bytes it passed in.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Event {
    /// The other end proved it holds the sync key, and is this device.
    Joined(DeviceId),
    /// Changes wait for the next profile pass over this document.
    Changed(String),
    /// This document's two copies share too little history to exchange
    /// changes here, or more of its changes wait for a pass than
    /// [`MAX_ARRIVED`], so it waits for the folder.
    Behind(String),
    /// The other end sent places, which [`Connection::take_places`] gives.
    Placed,
}

/// A document the host syncs: its name, such as `workspaces`, and what its
/// passes share.
pub type Held<'a> = (&'a str, &'a mut FileCopies);

#[derive(Serialize, Deserialize)]
struct Version(#[serde(with = "version_vector")] VersionVector);

#[derive(Serialize, Deserialize)]
struct Hello {
    device: DeviceId,
    minor: u32,
    /// Each document's hashed name, with the version held.
    documents: BTreeMap<String, Version>,
}

/// Where a tab is being read (spec §6.1). A message only: it is never stored
/// in a document, and holds the page's text, so it is never logged.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Place {
    /// The tab's node id.
    pub tab: String,
    /// The page's address. A place for another page is dropped.
    pub url: String,
    /// The share of the page above the screen, from 0 to 1.
    pub at: f64,
    /// The device it was read on, in hex, which may not be the one that
    /// sent it: a computer passes places along.
    #[serde(default)]
    pub device: String,
    /// The text at the top of the screen, with the text around it.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub quote: Option<Quote>,
    /// How many milliseconds before it was sent the sender read it or took
    /// it in. A length of time, so no two clocks are compared.
    #[serde(default)]
    pub age: u64,
}

/// Text on a page, found again by its context (`SvalMarkupAnchors`).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Quote {
    pub exact: String,
    #[serde(default)]
    pub prefix: String,
    #[serde(default)]
    pub suffix: String,
}

impl Place {
    /// Whether this is a place any end sends or takes: within the limit,
    /// with a share of the page that is one.
    fn fits(&self) -> bool {
        (0.0..=1.0).contains(&self.at)
            && !self.tab.is_empty()
            && serde_json::to_vec(self).is_ok_and(|json| json.len() <= MAX_PLACE)
    }
}

/// What `have`, `behind` and the front of `changes` carry: a document's
/// hashed name and its sender's version.
#[derive(Serialize, Deserialize)]
struct About {
    document: String,
    #[serde(with = "version_vector")]
    version: VersionVector,
}

enum State {
    Shaking(Box<HandshakeState>),
    Open(Box<TransportState>),
    Ended(Closed),
}

/// What this end knows of the other's copy of one document.
#[derive(Debug, Default)]
struct Theirs {
    /// Whether it has named this document, so syncs it here.
    named: bool,
    /// The version it last said it holds.
    has: VersionVector,
    /// What it was sent, or sent here, whether or not it has said since that
    /// it holds it.
    passed: VersionVector,
    /// The version it last said it holds when it was told that its history
    /// ends too early.
    told_behind: Option<VersionVector>,
    /// The version this end last told it.
    told: VersionVector,
}

impl Theirs {
    fn says(&mut self, version: VersionVector) {
        // A version that lost something comes of a rebase, which may have
        // dropped what was passed too.
        if !version.includes_vv(&self.has) {
            self.passed = VersionVector::new();
        }
        self.has = version;
        self.named = true;
    }

    fn knows(&self) -> VersionVector {
        let mut known = self.has.clone();
        known.merge(&self.passed);
        known
    }
}

/// One end of a connection.
pub struct Connection {
    state: State,
    device: DeviceId,
    starts: bool,
    /// Bytes received that do not yet make a whole Noise message.
    partial: Vec<u8>,
    /// The chunks of a message whose last has not come.
    message: Vec<u8>,
    output: Vec<u8>,
    other: Option<DeviceId>,
    greeted: bool,
    documents: BTreeMap<String, Theirs>,
    began: u64,
    heard: u64,
    asked: Option<u64>,
    /// The newest place for each tab, waiting for the next send.
    places_out: BTreeMap<String, Place>,
    /// When places may next be sent.
    places_next: u64,
    /// Places the other end sent, for the host to take.
    places_in: Vec<Place>,
    /// When the other end's places would next be due at one a second.
    places_due: u64,
}

impl Connection {
    /// The end of a connection `device` opened, when `starts`, or accepted.
    pub fn new(key: &Key, device: DeviceId, starts: bool, now: u64) -> Result<Self, Closed> {
        let psk = key.direct_psk();
        let builder = PATTERN
            .parse()
            .map(Builder::new)
            .and_then(|builder| builder.prologue(PROLOGUE))
            .and_then(|builder| builder.psk(0, &psk))
            .map_err(|_| Closed::Handshake)?;
        let shaking = if starts {
            builder.build_initiator()
        } else {
            builder.build_responder()
        };
        let mut connection = Connection {
            state: State::Shaking(Box::new(shaking.map_err(|_| Closed::NoEntropy)?)),
            device,
            starts,
            partial: Vec::new(),
            message: Vec::new(),
            output: Vec::new(),
            other: None,
            greeted: false,
            documents: BTreeMap::new(),
            began: now,
            heard: now,
            asked: None,
            places_out: BTreeMap::new(),
            places_next: 0,
            places_in: Vec::new(),
            places_due: now,
        };
        if starts {
            connection.shake()?;
        }
        Ok(connection)
    }

    /// The device at the other end, once it has proved it holds the key.
    pub fn other(&self) -> Option<DeviceId> {
        self.other
    }

    /// Whether this is the connection two devices keep when each opened one
    /// to the other: both keep the one the lower id opened.
    pub fn is_kept(&self) -> bool {
        self.other
            .is_none_or(|other| self.starts == (self.device < other))
    }

    /// The bytes to send, which this hands over.
    pub fn take_output(&mut self) -> Vec<u8> {
        std::mem::take(&mut self.output)
    }

    /// Sends where a tab is being read, at most once a second. One that has
    /// not gone yet is replaced by a newer one for the same tab. Answers
    /// whether it waits, so the host ticks again a second later, and drops a
    /// place past the limit.
    pub fn place(&mut self, place: Place, now: u64) -> Result<bool, Closed> {
        if !place.fits() {
            return Ok(false);
        }
        if self.places_out.len() >= MAX_PLACES && !self.places_out.contains_key(&place.tab) {
            return Ok(false);
        }
        self.places_out.insert(place.tab.clone(), place);
        let sent = self.send_places(now);
        self.ending(sent).map(|()| !self.places_out.is_empty())
    }

    /// The places the other end has sent since this was last asked.
    pub fn take_places(&mut self) -> Vec<Place> {
        std::mem::take(&mut self.places_in)
    }

    /// Takes in bytes from the other end. `held` is every document this
    /// device syncs.
    ///
    /// Call [`Connection::advance`] afterwards, and run a profile pass over
    /// each document an [`Event::Changed`] names. After an error the
    /// connection is over, and gives nothing more to send.
    pub fn receive(
        &mut self,
        key: &Key,
        bytes: &[u8],
        held: &mut [Held<'_>],
        now: u64,
    ) -> Result<Vec<Event>, Closed> {
        let mut events = Vec::new();
        let taken = self.take_in(key, bytes, held, now, &mut events);
        self.ending(taken).map(|()| events)
    }

    /// Sends what the other end lacks: the hello when it is due, the version
    /// of each document this device now holds, and the operations the other
    /// end does not.
    ///
    /// Call it once the profile's write is on the disk, so a version is
    /// never claimed that a crash could lose.
    pub fn advance(&mut self, key: &Key, held: &[Held<'_>]) -> Result<(), Closed> {
        let sent = self.send_due(key, held);
        self.ending(sent)
    }

    /// Ends a connection whose other end is late or gone, and asks a quiet
    /// one whether it is there. Call it every few seconds.
    pub fn tick(&mut self, now: u64) -> Result<(), Closed> {
        let checked = self.check_time(now).and_then(|()| self.send_places(now));
        self.ending(checked)
    }

    fn send_places(&mut self, now: u64) -> Result<(), Closed> {
        let open = matches!(self.state, State::Open(_)) && self.greeted && self.other.is_some();
        if !open || self.places_out.is_empty() || now < self.places_next {
            return Ok(());
        }
        let places: Vec<Place> = std::mem::take(&mut self.places_out).into_values().collect();
        self.places_next = now + PLACE_TIME;
        self.send(PLACE, &json(&places)?)
    }

    /// Remembers the end of a connection, and drops all it held.
    fn ending<T>(&mut self, result: Result<T, Closed>) -> Result<T, Closed> {
        if let Err(closed) = &result {
            self.state = State::Ended(*closed);
            self.partial = Vec::new();
            self.message = Vec::new();
            self.output = Vec::new();
            self.documents = BTreeMap::new();
            self.places_out = BTreeMap::new();
            self.places_in = Vec::new();
        }
        result
    }

    fn check_time(&mut self, now: u64) -> Result<(), Closed> {
        if let State::Ended(closed) = self.state {
            return Err(closed);
        }
        if self.other.is_none() {
            return if now.saturating_sub(self.began) >= HANDSHAKE_TIME {
                Err(Closed::Silent)
            } else {
                Ok(())
            };
        }
        match self.asked {
            Some(at) if now.saturating_sub(at) >= ANSWER_TIME => Err(Closed::Silent),
            None if now.saturating_sub(self.heard) >= QUIET_TIME => {
                self.asked = Some(now);
                self.send(PING, &[])
            }
            _ => Ok(()),
        }
    }

    fn take_in(
        &mut self,
        key: &Key,
        bytes: &[u8],
        held: &mut [Held<'_>],
        now: u64,
        events: &mut Vec<Event>,
    ) -> Result<(), Closed> {
        if let State::Ended(closed) = self.state {
            return Err(closed);
        }
        let mut waiting = std::mem::take(&mut self.partial);
        waiting.extend_from_slice(bytes);
        let mut rest = &waiting[..];
        while let Some((length, after)) = rest.split_first_chunk::<2>() {
            let length = usize::from(u16::from_be_bytes(*length));
            if matches!(self.state, State::Shaking(_)) && length != HANDSHAKE_MESSAGE {
                return Err(Closed::Handshake);
            }
            if after.len() < length {
                break;
            }
            let (sealed, after) = after.split_at(length);
            rest = after;
            if let Some(message) = self.open(sealed)? {
                self.heard = now;
                self.asked = None;
                self.take_message(key, &message, held, now, events)?;
            }
        }
        self.partial = rest.to_vec();
        Ok(())
    }

    /// Opens one Noise message, and gives the protocol's message it ends.
    fn open(&mut self, sealed: &[u8]) -> Result<Option<Vec<u8>>, Closed> {
        let mut plain = vec![0; sealed.len()];
        match &mut self.state {
            State::Shaking(shaking) => {
                shaking
                    .read_message(sealed, &mut plain)
                    .map_err(|_| Closed::Handshake)?;
                if !self.starts {
                    self.shake()?;
                }
                self.finish_shaking()?;
                Ok(None)
            }
            State::Open(open) => {
                let length = open
                    .read_message(sealed, &mut plain)
                    .map_err(|_| Closed::Protocol)?;
                let (last, chunk) = match plain[..length].split_first() {
                    Some((0, chunk)) => (false, chunk),
                    Some((1, chunk)) => (true, chunk),
                    _ => return Err(Closed::Protocol),
                };
                if self.message.len() + chunk.len() > MAX_MESSAGE {
                    return Err(Closed::TooLong);
                }
                // An empty chunk that is not the last would let an end send
                // for ever and never reach the limit.
                if !last && chunk.is_empty() {
                    return Err(Closed::Protocol);
                }
                self.message.extend_from_slice(chunk);
                Ok(last.then(|| std::mem::take(&mut self.message)))
            }
            State::Ended(closed) => Err(*closed),
        }
    }

    /// Writes this end's handshake message.
    fn shake(&mut self) -> Result<(), Closed> {
        let State::Shaking(shaking) = &mut self.state else {
            return Err(Closed::Handshake);
        };
        let mut sealed = [0; HANDSHAKE_MESSAGE];
        let length = shaking
            .write_message(&[], &mut sealed)
            .map_err(|_| Closed::NoEntropy)?;
        self.put(&sealed[..length]);
        Ok(())
    }

    fn finish_shaking(&mut self) -> Result<(), Closed> {
        let placeholder = State::Ended(Closed::Handshake);
        let State::Shaking(shaking) = std::mem::replace(&mut self.state, placeholder) else {
            return Err(Closed::Handshake);
        };
        let open = shaking
            .into_transport_mode()
            .map_err(|_| Closed::Handshake)?;
        self.state = State::Open(Box::new(open));
        Ok(())
    }

    fn put(&mut self, sealed: &[u8]) {
        let length = u16::try_from(sealed.len()).expect("a Noise message fits its length");
        self.output.extend_from_slice(&length.to_be_bytes());
        self.output.extend_from_slice(sealed);
    }

    fn send(&mut self, kind: u8, body: &[u8]) -> Result<(), Closed> {
        let message = [&[kind], body].concat();
        if message.len() > MAX_MESSAGE {
            return Err(Closed::TooLong);
        }
        let mut chunks = message.chunks(CHUNK).peekable();
        while let Some(chunk) = chunks.next() {
            let State::Open(open) = &mut self.state else {
                return Err(Closed::Protocol);
            };
            let plain = [&[u8::from(chunks.peek().is_none())], chunk].concat();
            let mut sealed = vec![0; plain.len() + TAG];
            let length = open
                .write_message(&plain, &mut sealed)
                .map_err(|_| Closed::Protocol)?;
            self.put(&sealed[..length]);
        }
        Ok(())
    }

    fn take_message(
        &mut self,
        key: &Key,
        message: &[u8],
        held: &mut [Held<'_>],
        now: u64,
        events: &mut Vec<Event>,
    ) -> Result<(), Closed> {
        let (kind, body) = message.split_first().ok_or(Closed::Protocol)?;
        // The hello comes first, and once.
        if (*kind == HELLO) == self.other.is_some() {
            return Err(Closed::Protocol);
        }
        match *kind {
            HELLO => {
                let hello: Hello = parse(body)?;
                if hello.device == self.device {
                    return Err(Closed::Itself);
                }
                self.other = Some(hello.device);
                for (document, Version(version)) in hello.documents {
                    // A document only the other end syncs is none of this
                    // device's.
                    if name_of(key, held, &document).is_some() {
                        let theirs = self.documents.entry(document).or_default();
                        theirs.says(checked(version)?);
                    }
                }
                events.push(Event::Joined(hello.device));
            }
            HAVE => {
                let About { document, version } = parse(body)?;
                if name_of(key, held, &document).is_some() {
                    let theirs = self.documents.entry(document).or_default();
                    theirs.says(checked(version)?);
                }
            }
            CHANGES => {
                let (length, rest) = body.split_first_chunk::<4>().ok_or(Closed::Protocol)?;
                let length =
                    usize::try_from(u32::from_be_bytes(*length)).map_err(|_| Closed::Protocol)?;
                let (about, update) = rest.split_at_checked(length).ok_or(Closed::Protocol)?;
                let About { document, version } = parse(about)?;
                let version = checked(version)?;
                let Some(at) = name_of(key, held, &document) else {
                    return Ok(());
                };
                let (name, copies) = &mut held[at];
                let Some(Offered { floor, .. }) = offered(copies) else {
                    return Ok(());
                };
                if !version.includes_vv(&floor) {
                    events.push(Event::Behind((*name).to_string()));
                    return Ok(());
                }
                let waiting: usize = copies.arrived.iter().map(|one| one.update.len()).sum();
                if waiting + update.len() > MAX_ARRIVED {
                    events.push(Event::Behind((*name).to_string()));
                    return Ok(());
                }
                let theirs = self.documents.entry(document).or_default();
                theirs.passed.merge(&version);
                copies.arrived.push(Arrived {
                    update: update.to_vec(),
                    version,
                });
                events.push(Event::Changed((*name).to_string()));
            }
            BEHIND => {
                let About { document, .. } = parse(body)?;
                if let Some(at) = name_of(key, held, &document) {
                    events.push(Event::Behind(held[at].0.to_string()));
                }
            }
            PING => self.send(PONG, &[])?,
            PLACE => {
                // Each message may come a second after the last, and the
                // slack lets a few that were held up arrive together.
                self.places_due = self.places_due.max(now) + PLACE_TIME;
                if self.places_due > now + PLACE_SLACK {
                    return Err(Closed::TooMany);
                }
                let places: Vec<Place> = parse(body)?;
                if places.len() > MAX_PLACES || !places.iter().all(Place::fits) {
                    return Err(Closed::TooLong);
                }
                // Only the newest place for each tab counts, and the host
                // keeps no more than the limit.
                self.places_in.extend(places);
                let keep = self.places_in.len().saturating_sub(MAX_PLACES);
                self.places_in.drain(..keep);
                events.push(Event::Placed);
            }
            _ => {}
        }
        Ok(())
    }

    fn send_due(&mut self, key: &Key, held: &[Held<'_>]) -> Result<(), Closed> {
        match self.state {
            State::Ended(closed) => return Err(closed),
            State::Shaking(_) => return Ok(()),
            // A recorded start can be replayed to an end that accepts, so
            // that end says nothing of the user until the hello, which only
            // a live holder of the key can send.
            State::Open(_) if !self.starts && self.other.is_none() => return Ok(()),
            State::Open(_) => {}
        }
        let offers: Vec<(String, Offered<'_>)> = held
            .iter()
            .filter_map(|(name, copies)| Some((crypto::hashed_name(key, name), offered(copies)?)))
            .collect();
        if !self.greeted {
            self.greeted = true;
            let documents = offers
                .iter()
                .map(|(document, offer)| (document.clone(), Version(offer.written.clone())))
                .collect();
            let hello = Hello {
                device: self.device,
                minor: MINOR,
                documents,
            };
            self.send(HELLO, &json(&hello)?)?;
            for (document, offer) in &offers {
                let theirs = self.documents.entry(document.clone()).or_default();
                theirs.told = offer.written.clone();
            }
        }
        if self.other.is_none() {
            return Ok(());
        }
        for (document, offer) in offers {
            self.send_document(document, &offer)?;
        }
        Ok(())
    }

    fn send_document(&mut self, document: String, offer: &Offered<'_>) -> Result<(), Closed> {
        let theirs = self.documents.entry(document.clone()).or_default();
        if theirs.told != *offer.written {
            theirs.told = offer.written.clone();
            let about = json(&About {
                document: document.clone(),
                version: offer.written.clone(),
            })?;
            self.send(HAVE, &about)?;
        }
        let theirs = self.documents.entry(document.clone()).or_default();
        if !theirs.named {
            return Ok(());
        }
        let version = offer.doc.oplog_vv();
        let known = theirs.knows();
        if known.includes_vv(&version) {
            return Ok(());
        }
        let about = json(&About {
            document,
            version: version.clone(),
        })?;
        if known.includes_vv(&offer.floor)
            && let Ok(update) = offer.doc.export(ExportMode::updates(&known))
        {
            let length = u32::try_from(about.len()).map_err(|_| Closed::TooLong)?;
            let body = [&length.to_be_bytes()[..], &about, &update].concat();
            if body.len() < MAX_MESSAGE {
                theirs.passed.merge(&version);
                return self.send(CHANGES, &body);
            }
        }
        // Too little history in common, or too much to send: the folder
        // carries it.
        if theirs.told_behind.as_ref() != Some(&theirs.has) {
            theirs.told_behind = Some(theirs.has.clone());
            self.send(BEHIND, &about)?;
        }
        Ok(())
    }
}

/// Where in `held` the document hashed as `document` is.
fn name_of(key: &Key, held: &[Held<'_>], document: &str) -> Option<usize> {
    held.iter()
        .position(|(name, _)| crypto::hashed_name(key, name) == document)
}

fn parse<'a, T: Deserialize<'a>>(body: &'a [u8]) -> Result<T, Closed> {
    serde_json::from_slice(body).map_err(|_| Closed::Protocol)
}

fn json(value: &impl Serialize) -> Result<Vec<u8>, Closed> {
    serde_json::to_vec(value).map_err(|_| Closed::Protocol)
}

/// `version`, unless it counts fewer than no operations of some peer, which
/// Loro never gives.
fn checked(version: VersionVector) -> Result<VersionVector, Closed> {
    if version.iter().any(|(_, end)| *end < 0) {
        return Err(Closed::Protocol);
    }
    Ok(version)
}
