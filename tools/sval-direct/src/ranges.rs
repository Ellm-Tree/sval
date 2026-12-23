// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Which addresses direct sync uses (direct sync spec, §3.2 and §3.3): the
//! private ones, and link-local ones between two machines on one link. The
//! helper never connects to a public address and refuses a connection from
//! one, whatever the settings document or an announcement says.

use std::net::{IpAddr, Ipv6Addr};

/// Which addresses this run uses. A test adds loopback, which needs no
/// network.
#[derive(Debug, Clone, Copy, Default)]
pub struct Ranges {
    pub loopback: bool,
}

impl Ranges {
    /// Whether another device may be at `address`.
    pub fn allow(&self, address: IpAddr) -> bool {
        let address = address.to_canonical();
        if address.is_loopback() {
            return self.loopback;
        }
        is_private(address) || is_link_local(address)
    }

    /// Whether `address`, one of this machine's own, is worth saving for
    /// another device to use later. A link-local one means nothing away from
    /// its link.
    pub fn keeps(&self, address: IpAddr) -> bool {
        self.allow(address) && !is_link_local(address)
    }
}

/// 10/8, 172.16/12, 192.168/16, 100.64/10 and fc00::/7.
fn is_private(address: IpAddr) -> bool {
    match address {
        IpAddr::V4(v4) => {
            let [a, b, ..] = v4.octets();
            v4.is_private() || (a == 100 && b & 0xc0 == 64)
        }
        IpAddr::V6(v6) => v6.segments()[0] & 0xfe00 == 0xfc00,
    }
}

fn is_link_local(address: IpAddr) -> bool {
    match address {
        IpAddr::V4(v4) => v4.is_link_local(),
        IpAddr::V6(v6) => is_unicast_link_local(v6),
    }
}

/// fe80::/10.
pub fn is_unicast_link_local(address: Ipv6Addr) -> bool {
    address.segments()[0] & 0xffc0 == 0xfe80
}

/// This machine's addresses that another device may save, sorted, so two
/// lists of the same addresses are equal.
pub fn own_addresses(ranges: Ranges) -> Vec<IpAddr> {
    let mut addresses: Vec<IpAddr> = if_addrs::get_if_addrs()
        .unwrap_or_default()
        .iter()
        .map(|interface| interface.ip())
        .filter(|address| ranges.keeps(*address))
        .collect();
    addresses.sort();
    addresses.dedup();
    addresses
}

#[cfg(test)]
mod tests {
    use super::*;

    const NETWORK: Ranges = Ranges { loopback: false };

    fn ip(text: &str) -> IpAddr {
        text.parse().unwrap()
    }

    #[test]
    fn private_addresses_are_used_and_saved() {
        for text in [
            "10.0.0.1",
            "172.16.0.1",
            "172.31.255.254",
            "192.168.1.2",
            "100.64.0.1",
            "100.127.255.254",
            "fd7a:115c:a1e0::1",
            "fc00::1",
        ] {
            assert!(NETWORK.allow(ip(text)), "{text}");
            assert!(NETWORK.keeps(ip(text)), "{text}");
        }
    }

    #[test]
    fn link_local_addresses_are_used_and_never_saved() {
        for text in ["169.254.1.2", "fe80::1", "febf::1"] {
            assert!(NETWORK.allow(ip(text)), "{text}");
            assert!(!NETWORK.keeps(ip(text)), "{text}");
        }
    }

    #[test]
    fn every_other_address_is_refused() {
        for text in [
            "8.8.8.8",
            "172.15.0.1",
            "172.32.0.1",
            "100.63.255.255",
            "100.128.0.1",
            "0.0.0.0",
            "255.255.255.255",
            "224.0.0.251",
            "2001:4860:4860::8888",
            "fec0::1",
            "ff02::fb",
            "::",
            "127.0.0.1",
            "::1",
        ] {
            assert!(!NETWORK.allow(ip(text)), "{text}");
            assert!(!NETWORK.keeps(ip(text)), "{text}");
        }
    }

    #[test]
    fn an_ipv4_address_inside_an_ipv6_one_is_judged_as_itself() {
        assert!(NETWORK.allow(ip("::ffff:192.168.1.2")));
        assert!(!NETWORK.allow(ip("::ffff:8.8.8.8")));
        assert!(!NETWORK.allow(ip("::ffff:127.0.0.1")));
    }

    #[test]
    fn a_test_adds_loopback() {
        let test = Ranges { loopback: true };
        assert!(test.allow(ip("127.0.0.1")) && test.allow(ip("::1")));
        assert!(!test.allow(ip("8.8.8.8")));
        assert!(own_addresses(test).contains(&ip("127.0.0.1")));
    }
}
