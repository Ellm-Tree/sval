// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Which connections this computer accepts, by the limits of the direct sync
//! spec, §7. It is decided here, so a flood stops at this process and never
//! reaches the browser.

use std::collections::BTreeMap;
use std::net::IpAddr;
use std::time::{Duration, Instant};

/// How many connections from other devices are held at once.
pub const MOST_CONNECTIONS: usize = 16;
/// How many of those may still be proving that they hold the key.
pub const MOST_SHAKING: usize = 4;
/// How many connections may be open with nothing yet read that opens a
/// handshake, from every address together and from any one. They hold no
/// place among [`MOST_SHAKING`], since a web page can open such connections
/// from another of the user's own devices.
pub const MOST_OPENING: usize = 16;
pub const MOST_OPENING_FROM: usize = 2;
/// How many handshakes from one address may fail within [`FAILING_TIME`].
pub const MOST_FAILED: usize = 5;
pub const FAILING_TIME: Duration = Duration::from_secs(60);
pub const REFUSED_TIME: Duration = Duration::from_secs(600);
/// How many addresses are remembered, so one that takes new addresses can't
/// fill the memory.
const MOST_ADDRESSES: usize = 256;

#[derive(Debug, Default)]
pub struct Door {
    addresses: BTreeMap<IpAddr, Failures>,
}

/// One address's failed handshakes.
#[derive(Debug, Default)]
struct Failures {
    /// Those that count toward a refusal, oldest first.
    recent: Vec<Instant>,
    /// When a refusal ends. It is kept apart from the failures, so one that
    /// comes in while it lasts can't shorten it.
    refused_until: Option<Instant>,
}

impl Failures {
    fn refuses(&self, now: Instant) -> bool {
        self.refused_until.is_some_and(|until| now < until)
    }

    /// The last moment this entry says anything about.
    fn last(&self) -> Option<Instant> {
        self.refused_until.max(self.recent.last().copied())
    }
}

impl Door {
    /// Whether to accept a connection from `address`, with `open`
    /// connections held and `shaking` of them not yet proved.
    pub fn admits(&self, address: IpAddr, open: usize, shaking: usize, now: Instant) -> bool {
        open < MOST_CONNECTIONS
            && shaking < MOST_SHAKING
            && !self
                .addresses
                .get(&address)
                .is_some_and(|failures| failures.refuses(now))
    }

    /// Counts a connection from `address` that ended before its device
    /// proved that it holds the key.
    pub fn note_failure(&mut self, address: IpAddr, now: Instant) {
        if !self.addresses.contains_key(&address) && self.addresses.len() >= MOST_ADDRESSES {
            let oldest = self
                .addresses
                .iter()
                .min_by_key(|(_, failures)| failures.last())
                .map(|(address, _)| *address);
            if let Some(oldest) = oldest {
                self.addresses.remove(&oldest);
            }
        }
        let failures = self.addresses.entry(address).or_default();
        if failures.refuses(now) {
            return;
        }
        failures
            .recent
            .retain(|at| now.saturating_duration_since(*at) < FAILING_TIME);
        failures.recent.push(now);
        if failures.recent.len() >= MOST_FAILED {
            failures.recent.clear();
            failures.refused_until = Some(now + REFUSED_TIME);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn ip(last: u8) -> IpAddr {
        IpAddr::from([10, 0, 0, last])
    }

    #[test]
    fn it_holds_to_its_limits() {
        let start = Instant::now();
        let at = |ms: u64| start + Duration::from_millis(ms);
        let mut door = Door::default();
        assert!(door.admits(ip(2), 15, 3, start));
        assert!(!door.admits(ip(2), 16, 0, start));
        assert!(!door.admits(ip(2), 4, 4, start));
        for ms in 0..5 {
            assert!(door.admits(ip(2), 0, 0, at(ms)));
            door.note_failure(ip(2), at(ms));
        }
        assert!(!door.admits(ip(2), 0, 0, at(5)));
        assert!(door.admits(ip(3), 0, 0, at(5)), "another address");
        assert!(!door.admits(ip(2), 0, 0, at(600_003)));
        assert!(door.admits(ip(2), 0, 0, at(600_004)));
    }

    #[test]
    fn a_late_failure_never_shortens_a_refusal() {
        let start = Instant::now();
        let at = |seconds: u64| start + Duration::from_secs(seconds);
        let mut door = Door::default();
        for _ in 0..MOST_FAILED {
            door.note_failure(ip(2), start);
        }
        // One admitted before the refusal, which fails after the others
        // have stopped counting.
        door.note_failure(ip(2), at(70));
        assert!(!door.admits(ip(2), 0, 0, at(71)));
        assert!(!door.admits(ip(2), 0, 0, at(599)));
        assert!(door.admits(ip(2), 0, 0, at(600)));
    }

    #[test]
    fn failures_spread_over_more_than_a_minute_refuse_nothing() {
        let start = Instant::now();
        let mut door = Door::default();
        for n in 0..20 {
            let now = start + Duration::from_secs(20 * n);
            assert!(door.admits(ip(4), 0, 0, now));
            door.note_failure(ip(4), now);
        }
    }

    #[test]
    fn it_remembers_a_bounded_number_of_addresses() {
        let start = Instant::now();
        let mut door = Door::default();
        for n in 0..1000u32 {
            let address = IpAddr::from((0x0a00_0000 + n).to_be_bytes());
            door.note_failure(address, start + Duration::from_millis(u64::from(n)));
        }
        assert_eq!(door.addresses.len(), MOST_ADDRESSES);
    }
}
