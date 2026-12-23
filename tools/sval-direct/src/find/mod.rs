// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Finding the user's computers on the local network, by multicast DNS
//! (direct sync spec, §3.1). Each computer announces a random number and a
//! tag over it. The browser holds the key that says whether a tag is one of
//! the user's devices', so every announcement in the right form goes to it.

#[cfg(target_os = "macos")]
mod bonjour;
#[cfg(any(not(target_os = "macos"), test))]
mod multicast;

#[cfg(target_os = "macos")]
pub use bonjour::{start, Finding};
#[cfg(not(target_os = "macos"))]
pub use multicast::{start, Finding};

use crate::ranges::Ranges;
use std::collections::BTreeMap;
use std::net::SocketAddr;

/// How many announcements are remembered. Anyone on the network can make
/// them up.
const MOST_SIGHTINGS: usize = 64;
/// How many addresses of one computer are passed on.
const MOST_ADDRESSES: usize = 8;

/// What a computer announces, each 16 bytes as lowercase hex.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Announcement {
    pub nonce: String,
    pub tag: String,
}

impl Announcement {
    /// The announcement these texts make, or `None` when either is in
    /// another form.
    pub fn new(nonce: &str, tag: &str) -> Option<Self> {
        (is_hex16(nonce) && is_hex16(tag)).then(|| Announcement {
            nonce: nonce.to_string(),
            tag: tag.to_string(),
        })
    }

    /// The name the service is announced under. It is random, as the nonce
    /// is, so it ties no two starts together.
    pub fn name(&self) -> String {
        format!("sval-{}", &self.nonce[..16])
    }
}

fn is_hex16(text: &str) -> bool {
    text.len() == 32
        && text
            .bytes()
            .all(|byte| matches!(byte, b'0'..=b'9' | b'a'..=b'f'))
}

/// Another computer's announcement, or the end of one.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Sighting {
    Found {
        name: String,
        announcement: Announcement,
        at: Vec<SocketAddr>,
    },
    Lost {
        name: String,
    },
}

/// Passes on what the network says, held to the limits above and without
/// this computer's own announcement.
pub struct Sightings<F> {
    own: String,
    ranges: Ranges,
    seen: BTreeMap<String, (Announcement, Vec<SocketAddr>)>,
    tell: F,
}

impl<F: Fn(Sighting)> Sightings<F> {
    pub fn new(own: &Announcement, ranges: Ranges, tell: F) -> Self {
        Sightings {
            own: own.name(),
            ranges,
            seen: BTreeMap::new(),
            tell,
        }
    }

    /// Whether `name` is worth resolving.
    pub fn wants(&self, name: &str) -> bool {
        name != self.own
            && name.len() <= 63
            && (self.seen.contains_key(name) || self.seen.len() < MOST_SIGHTINGS)
    }

    pub fn found(
        &mut self,
        name: &str,
        nonce: Option<&str>,
        tag: Option<&str>,
        at: impl IntoIterator<Item = SocketAddr>,
    ) {
        let Some(announcement) = Announcement::new(nonce.unwrap_or(""), tag.unwrap_or("")) else {
            return;
        };
        // A computer announces itself under its nonce's own name, so another's
        // nonce and tag, copied, can't stand under a second one.
        if !self.wants(name) || name != announcement.name() {
            return;
        }
        // Each sighting passes on the addresses it gave. A copied
        // announcement can give others under the same name, so the browser,
        // which knows which of them answered, keeps the ones that did. Those
        // already passed on go first, so a copy that names many addresses
        // can't push them past the limit.
        let mut at: Vec<SocketAddr> = at
            .into_iter()
            .filter(|at| at.port() != 0 && self.ranges.allow(at.ip()))
            .collect();
        at.sort();
        at.dedup();
        if let Some((had, passed)) = self.seen.get(name) {
            if *had == announcement {
                at.sort_by_key(|place| !passed.contains(place));
            }
        }
        at.truncate(MOST_ADDRESSES);
        if at.is_empty() {
            return;
        }
        let sighting = (announcement, at);
        if self.seen.get(name) == Some(&sighting) {
            return;
        }
        self.seen.insert(name.to_string(), sighting.clone());
        let (announcement, at) = sighting;
        (self.tell)(Sighting::Found {
            name: name.to_string(),
            announcement,
            at,
        });
    }

    pub fn lost(&mut self, name: &str) {
        if self.seen.remove(name).is_some() {
            (self.tell)(Sighting::Lost {
                name: name.to_string(),
            });
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::cell::RefCell;

    const NONCE: &str = "00112233445566778899aabbccddeeff";
    const TAG: &str = "ffeeddccbbaa99887766554433221100";

    fn own() -> Announcement {
        Announcement::new(TAG, NONCE).unwrap()
    }

    /// The name the computer that drew [`NONCE`] announces itself under.
    fn theirs() -> String {
        Announcement::new(NONCE, TAG).unwrap().name()
    }

    fn at(text: &str) -> SocketAddr {
        text.parse().unwrap()
    }

    #[test]
    fn an_announcement_is_two_times_sixteen_bytes_of_lowercase_hex() {
        assert!(Announcement::new(NONCE, TAG).is_some());
        for bad in [
            "",
            "00",
            "00112233445566778899AABBCCDDEEFF",
            "00112233445566778899aabbccddeef\u{e9}",
            "00112233445566778899aabbccddeeff00",
        ] {
            assert!(Announcement::new(bad, TAG).is_none(), "{bad}");
            assert!(Announcement::new(NONCE, bad).is_none(), "{bad}");
        }
    }

    #[test]
    fn it_passes_on_only_news() {
        let told = RefCell::new(Vec::new());
        let mut sightings = Sightings::new(&own(), Ranges::default(), |sighting| {
            told.borrow_mut().push(sighting)
        });
        let places = [at("8.8.8.8:5"), at("10.0.0.2:5"), at("10.0.0.2:5")];
        sightings.found(&theirs(), Some(NONCE), Some(TAG), places);
        sightings.found(&theirs(), Some(NONCE), Some(TAG), [at("10.0.0.2:5")]);
        assert_eq!(told.borrow().len(), 1, "the same news once");
        let Sighting::Found { at: places, .. } = told.borrow()[0].clone() else {
            panic!("found");
        };
        assert_eq!(places, [at("10.0.0.2:5")], "a public address is left out");

        sightings.found(&theirs(), Some(NONCE), Some(TAG), [at("10.0.0.3:5")]);
        assert_eq!(told.borrow().len(), 2, "a new address is news");
        sightings.lost(&theirs());
        sightings.lost(&theirs());
        assert_eq!(told.borrow().len(), 3);
    }

    #[test]
    fn it_leaves_out_its_own_and_what_it_cannot_use() {
        let told = RefCell::new(0);
        let mut sightings = Sightings::new(&own(), Ranges::default(), |_| *told.borrow_mut() += 1);
        let place = || [at("10.0.0.2:5")];
        sightings.found(&own().name(), Some(TAG), Some(NONCE), place());
        sightings.found("a", Some(NONCE), Some(TAG), place());
        sightings.found(&theirs(), None, Some(TAG), place());
        sightings.found(&theirs(), Some(NONCE), Some("x"), place());
        sightings.found(&theirs(), Some(NONCE), Some(TAG), [at("10.0.0.2:0")]);
        sightings.found(&theirs(), Some(NONCE), Some(TAG), [at("1.1.1.1:5")]);
        sightings.found(&"a".repeat(64), Some(NONCE), Some(TAG), place());
        assert_eq!(*told.borrow(), 0);
    }

    #[test]
    fn a_copy_naming_many_addresses_never_pushes_out_one_passed_on() {
        let told = RefCell::new(Vec::new());
        let mut sightings = Sightings::new(&own(), Ranges::default(), |sighting| {
            told.borrow_mut().push(sighting)
        });
        let real = at("10.0.0.200:5");
        sightings.found(&theirs(), Some(NONCE), Some(TAG), [real]);
        let low = (1..=20).map(|n| at(&format!("10.0.0.{n}:5")));
        sightings.found(&theirs(), Some(NONCE), Some(TAG), low.chain([real]));
        let Some(Sighting::Found { at: places, .. }) = told.borrow().last().cloned() else {
            panic!("found");
        };
        assert_eq!(places.len(), MOST_ADDRESSES);
        assert_eq!(places[0], real);
    }

    #[test]
    fn made_up_announcements_fill_nothing() {
        let told = RefCell::new(0);
        let mut sightings = Sightings::new(&own(), Ranges::default(), |_| *told.borrow_mut() += 1);
        let mut found = |n: u32| {
            let nonce = format!("{n:08x}").repeat(4);
            let name = Announcement::new(&nonce, TAG).unwrap().name();
            sightings.found(&name, Some(&nonce), Some(TAG), [at("10.0.0.2:5")]);
            name
        };
        let first = found(0);
        for n in 1..1000 {
            found(n);
        }
        assert_eq!(*told.borrow(), MOST_SIGHTINGS);
        sightings.lost(&first);
        sightings.found(&theirs(), Some(NONCE), Some(TAG), [at("10.0.0.2:5")]);
        assert_eq!(*told.borrow(), MOST_SIGHTINGS + 2, "room again");
    }
}
