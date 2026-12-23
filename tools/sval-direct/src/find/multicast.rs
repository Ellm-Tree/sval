// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Multicast DNS by the `mdns-sd` crate, on Windows and Linux, where the
//! system has no Bonjour an app can count on.

use super::{Announcement, Sighting, Sightings};
use crate::ranges::Ranges;
use mdns_sd::{IfKind, ScopedIp, ServiceDaemon, ServiceEvent, ServiceInfo};
use std::net::{SocketAddr, SocketAddrV4, SocketAddrV6};
use std::time::Duration;

const SERVICE: &str = "_sval-sync._tcp.local.";

/// How often the crate looks for interfaces that came or went, in seconds.
const INTERFACE_CHECK: u32 = 30;

/// Announces this computer at `port` and watches for others until the answer
/// is dropped.
pub fn start(
    own: Announcement,
    port: u16,
    ranges: Ranges,
    tell: impl Fn(Sighting) + Send + 'static,
) -> Result<Finding, String> {
    let name = |err: mdns_sd::Error| match err {
        mdns_sd::Error::Again => "Again".to_string(),
        mdns_sd::Error::DaemonShutdown => "DaemonShutdown".to_string(),
        // The crate's message can hold an address.
        _ => "MulticastError".to_string(),
    };
    let daemon = ServiceDaemon::new().map_err(name)?;
    let finding = Finding {
        daemon: daemon.clone(),
        fullname: format!("{}.{SERVICE}", own.name()),
    };
    if ranges.loopback {
        daemon.disable_interface(IfKind::All).map_err(name)?;
        daemon.enable_interface(IfKind::LoopbackV4).map_err(name)?;
    } else {
        daemon
            .disable_interface(vec![IfKind::LoopbackV4, IfKind::LoopbackV6])
            .map_err(name)?;
    }
    daemon
        .set_ip_check_interval(INTERFACE_CHECK)
        .map_err(name)?;
    // A host name of its own, so the announcement never carries the
    // machine's.
    let host = format!("{}.local.", own.name());
    let txt = [("n", own.nonce.as_str()), ("t", own.tag.as_str())];
    let service = ServiceInfo::new(SERVICE, &own.name(), &host, "", port, &txt[..])
        .map_err(name)?
        .enable_addr_auto();
    let events = daemon.browse(SERVICE).map_err(name)?;
    daemon.register(service).map_err(name)?;

    std::thread::spawn(move || {
        let mut sightings = Sightings::new(&own, ranges, tell);
        // Ends when the daemon does.
        while let Ok(event) = events.recv() {
            match event {
                ServiceEvent::ServiceResolved(service) => {
                    let at = service.addresses.iter().map(|ip| place(ip, service.port));
                    sightings.found(
                        instance(&service.fullname),
                        service.get_property_val_str("n"),
                        service.get_property_val_str("t"),
                        at,
                    );
                }
                ServiceEvent::ServiceRemoved(_, fullname) => sightings.lost(instance(&fullname)),
                _ => {}
            }
        }
    });
    Ok(finding)
}

/// The instance's own name. Sval's hold no dot, and one that does is no
/// name of Sval's.
fn instance(fullname: &str) -> &str {
    fullname.split('.').next().unwrap_or("")
}

/// An address with its port, and for a link-local one the interface it is
/// reached through.
fn place(ip: &ScopedIp, port: u16) -> SocketAddr {
    match ip {
        ScopedIp::V6(v6) => {
            let scope = if crate::ranges::is_unicast_link_local(*v6.addr()) {
                v6.scope_id().index
            } else {
                0
            };
            SocketAddrV6::new(*v6.addr(), port, 0, scope).into()
        }
        _ => match ip.to_ip_addr() {
            std::net::IpAddr::V4(v4) => SocketAddrV4::new(v4, port).into(),
            v6 => SocketAddr::new(v6, port),
        },
    }
}

/// The announcement and the watch, which end when this is dropped.
pub struct Finding {
    daemon: ServiceDaemon,
    fullname: String,
}

impl Drop for Finding {
    fn drop(&mut self) {
        // The goodbye that tells other computers this one has gone. Without
        // it they go on trying until the announcement expires.
        if let Ok(gone) = self.daemon.unregister(&self.fullname) {
            let _ = gone.recv_timeout(Duration::from_millis(200));
        }
        if let Ok(ended) = self.daemon.shutdown() {
            let _ = ended.recv_timeout(Duration::from_millis(200));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::mpsc;

    #[test]
    fn two_computers_find_each_other_on_loopback() {
        let ranges = Ranges { loopback: true };
        let one = Announcement::new(&"1".repeat(32), &"a".repeat(32)).unwrap();
        let two = Announcement::new(&"2".repeat(32), &"b".repeat(32)).unwrap();
        let (tell_one, told_one) = mpsc::channel();
        let (tell_two, told_two) = mpsc::channel();
        let first = start(one.clone(), 1111, ranges, move |s| {
            let _ = tell_one.send(s);
        })
        .unwrap();
        let second = start(two.clone(), 2222, ranges, move |s| {
            let _ = tell_two.send(s);
        })
        .unwrap();
        let wait = Duration::from_secs(20);
        for (told, other, port) in [(&told_one, &two, 2222), (&told_two, &one, 1111)] {
            let Sighting::Found {
                name,
                announcement,
                at,
            } = told.recv_timeout(wait).expect("a sighting")
            else {
                panic!("found comes first");
            };
            assert_eq!((&name, &announcement), (&other.name(), other));
            assert!(at
                .iter()
                .all(|at| at.ip().is_loopback() && at.port() == port));
        }
        drop(second);
        let gone = Sighting::Lost { name: two.name() };
        assert_eq!(told_one.recv_timeout(wait), Ok(gone));
        drop(first);
    }
}
