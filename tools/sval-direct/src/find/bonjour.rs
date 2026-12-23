// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Multicast DNS by macOS's own Bonjour (`dns_sd.h`), so one responder on the
//! machine answers for every app. The announcement names the machine's own
//! host name, which macOS already publishes at the same address.

use super::{Announcement, Sighting, Sightings};
use crate::ranges::Ranges;
use std::collections::BTreeMap;
use std::ffi::{c_char, c_int, c_void, CStr, CString};
use std::net::{Ipv4Addr, Ipv6Addr, SocketAddr, SocketAddrV6};
use std::os::fd::{AsRawFd, FromRawFd, OwnedFd};
use std::ptr::null_mut;
use std::time::{Duration, Instant};

type ServiceRef = *mut c_void;
type BrowseReply = extern "C" fn(
    ServiceRef,
    u32,
    u32,
    i32,
    *const c_char,
    *const c_char,
    *const c_char,
    *mut c_void,
);
type ResolveReply = extern "C" fn(
    ServiceRef,
    u32,
    u32,
    i32,
    *const c_char,
    *const c_char,
    u16,
    u16,
    *const u8,
    *mut c_void,
);

type AddressReply = extern "C" fn(
    ServiceRef,
    u32,
    u32,
    i32,
    *const c_char,
    *const libc::sockaddr,
    u32,
    *mut c_void,
);

const FLAG_ADD: u32 = 0x2;
/// Asks this link alone. Without it Bonjour takes a name outside `.local` to
/// the machine's DNS servers, and a stranger's announcement picks the name.
const FLAG_FORCE_MULTICAST: u32 = 0x400;
const IPV4_AND_IPV6: u32 = 0x1 | 0x2;
/// `kDNSServiceInterfaceIndexLocalOnly`: this machine alone.
const LOCAL_ONLY: u32 = u32::MAX;
const ANY_INTERFACE: u32 = 0;

// libSystem holds these.
extern "C" {
    #[allow(clippy::too_many_arguments)]
    fn DNSServiceRegister(
        service: *mut ServiceRef,
        flags: u32,
        interface: u32,
        name: *const c_char,
        regtype: *const c_char,
        domain: *const c_char,
        host: *const c_char,
        port: u16,
        txt_len: u16,
        txt: *const c_void,
        // Optional, and the callback only reports a rename.
        reply: *const c_void,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceBrowse(
        service: *mut ServiceRef,
        flags: u32,
        interface: u32,
        regtype: *const c_char,
        domain: *const c_char,
        reply: BrowseReply,
        context: *mut c_void,
    ) -> i32;
    #[allow(clippy::too_many_arguments)]
    fn DNSServiceResolve(
        service: *mut ServiceRef,
        flags: u32,
        interface: u32,
        name: *const c_char,
        regtype: *const c_char,
        domain: *const c_char,
        reply: ResolveReply,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceGetAddrInfo(
        service: *mut ServiceRef,
        flags: u32,
        interface: u32,
        protocol: u32,
        host: *const c_char,
        reply: AddressReply,
        context: *mut c_void,
    ) -> i32;
    fn DNSServiceRefSockFD(service: ServiceRef) -> c_int;
    fn DNSServiceProcessResult(service: ServiceRef) -> i32;
    fn DNSServiceRefDeallocate(service: ServiceRef);
}

const SERVICE: &CStr = c"_sval-sync._tcp";

/// How many announcements are resolved at once.
const MOST_RESOLVING: usize = 16;
/// How long one may take.
const RESOLVING_TIME: Duration = Duration::from_secs(10);
/// How long after a computer's first address to wait for its others.
const MORE_ADDRESSES: Duration = Duration::from_millis(300);
/// How long after Bonjour stops answering to ask it again.
const AGAIN: Duration = Duration::from_secs(10);

/// One question to Bonjour, or one announcement, which ends when dropped.
struct Service(ServiceRef);

impl Drop for Service {
    fn drop(&mut self) {
        // SAFETY: a reference Bonjour gave, released once.
        unsafe { DNSServiceRefDeallocate(self.0) }
    }
}

/// What a callback heard. Each runs inside `DNSServiceProcessResult`, on the
/// thread that called it.
#[derive(Default)]
struct Heard {
    browsed: Vec<Browsed>,
    resolved: Vec<Resolved>,
    addresses: Vec<SocketAddr>,
    failed: bool,
}

struct Browsed {
    here: bool,
    interface: u32,
    name: CString,
    domain: CString,
}

struct Resolved {
    host: CString,
    port: u16,
    txt: Vec<u8>,
}

extern "C" fn browsed(
    _service: ServiceRef,
    flags: u32,
    interface: u32,
    error: i32,
    name: *const c_char,
    _regtype: *const c_char,
    domain: *const c_char,
    context: *mut c_void,
) {
    // SAFETY: `context` is the `Heard` the caller of
    // `DNSServiceProcessResult` holds, and the strings are Bonjour's, whole
    // for this call.
    unsafe {
        let heard = &mut *context.cast::<Heard>();
        if error != 0 || name.is_null() || domain.is_null() {
            heard.failed |= error != 0;
            return;
        }
        heard.browsed.push(Browsed {
            here: flags & FLAG_ADD != 0,
            interface,
            name: CStr::from_ptr(name).to_owned(),
            domain: CStr::from_ptr(domain).to_owned(),
        });
    }
}

extern "C" fn resolved(
    _service: ServiceRef,
    _flags: u32,
    _interface: u32,
    error: i32,
    _fullname: *const c_char,
    host: *const c_char,
    port: u16,
    txt_len: u16,
    txt: *const u8,
    context: *mut c_void,
) {
    // SAFETY: as in `browsed`, and `txt` holds `txt_len` bytes.
    unsafe {
        let heard = &mut *context.cast::<Heard>();
        if error != 0 || host.is_null() {
            return;
        }
        heard.resolved.push(Resolved {
            host: CStr::from_ptr(host).to_owned(),
            port: u16::from_be(port),
            txt: if txt.is_null() {
                Vec::new()
            } else {
                std::slice::from_raw_parts(txt, usize::from(txt_len)).to_vec()
            },
        });
    }
}

extern "C" fn addressed(
    _service: ServiceRef,
    flags: u32,
    _interface: u32,
    error: i32,
    _host: *const c_char,
    address: *const libc::sockaddr,
    _ttl: u32,
    context: *mut c_void,
) {
    // SAFETY: as in `browsed`, and `address` is whole for its family.
    unsafe {
        let heard = &mut *context.cast::<Heard>();
        if error != 0 || address.is_null() || flags & FLAG_ADD == 0 {
            return;
        }
        // The port comes from the service.
        let at = match i32::from((*address).sa_family) {
            libc::AF_INET => {
                let v4 = &*address.cast::<libc::sockaddr_in>();
                let ip = Ipv4Addr::from(u32::from_be(v4.sin_addr.s_addr));
                SocketAddr::from((ip, 0))
            }
            libc::AF_INET6 => {
                let v6 = &*address.cast::<libc::sockaddr_in6>();
                let ip = Ipv6Addr::from(v6.sin6_addr.s6_addr);
                SocketAddrV6::new(ip, 0, 0, v6.sin6_scope_id).into()
            }
            _ => return,
        };
        heard.addresses.push(at);
    }
}

/// Whether `host` is one name on this link, as every computer's is.
fn is_local_host(host: &CStr) -> bool {
    host.to_str()
        .ok()
        .and_then(|host| host.strip_suffix(".local."))
        .is_some_and(|label| !label.is_empty() && !label.replace("\\.", "").contains('.'))
}

/// `pairs` as a TXT record: each `key=value` after its length.
fn txt_record(pairs: &[(&str, &str)]) -> Vec<u8> {
    let mut record = Vec::new();
    for (key, value) in pairs {
        let entry = format!("{key}={value}");
        record.push(u8::try_from(entry.len()).expect("a short entry"));
        record.extend_from_slice(entry.as_bytes());
    }
    record
}

/// The value of `key` in a TXT record from the network.
fn txt_value<'a>(mut record: &'a [u8], key: &str) -> Option<&'a str> {
    while let Some((&length, rest)) = record.split_first() {
        let entry = rest.get(..usize::from(length))?;
        record = &rest[usize::from(length)..];
        let value = entry
            .strip_prefix(key.as_bytes())
            .and_then(|entry| entry.strip_prefix(b"="));
        if let Some(value) = value {
            return std::str::from_utf8(value).ok();
        }
    }
    None
}

/// Announces this computer at `port` and watches for others until the answer
/// is dropped.
pub fn start(
    own: Announcement,
    port: u16,
    ranges: Ranges,
    tell: impl Fn(Sighting) + Send + 'static,
) -> Result<Finding, String> {
    let mut ends = [0; 2];
    // SAFETY: `pipe` fills the two descriptors, owned from here on.
    let (wake, stop) = unsafe {
        if libc::pipe(ends.as_mut_ptr()) != 0 {
            return Err("PipeError".to_string());
        }
        (OwnedFd::from_raw_fd(ends[0]), OwnedFd::from_raw_fd(ends[1]))
    };
    let thread = std::thread::spawn(move || {
        let mut sightings = Sightings::new(&own, ranges, tell);
        while watch(&own, port, ranges, &mut sightings, &wake) == Ended::Failed {
            // Bonjour's daemon restarts after a crash or an update.
            if wait(&[wake.as_raw_fd()], Some(AGAIN)).first() == Some(&true) {
                return;
            }
        }
    });
    Ok(Finding {
        stop: Some(stop),
        thread: Some(thread),
    })
}

#[derive(PartialEq, Eq)]
enum Ended {
    Stopped,
    Failed,
}

/// One announcement being resolved, for the name it was seen under: first
/// what it says, then its host's addresses.
struct Resolving {
    service: Service,
    since: Instant,
    interface: u32,
    found: Option<Addressing>,
}

struct Addressing {
    port: u16,
    announcement: Announcement,
    at: Vec<SocketAddr>,
    first: Option<Instant>,
}

impl Resolving {
    /// When to stop waiting for more.
    fn until(&self) -> Instant {
        let first = self.found.as_ref().and_then(|found| found.first);
        first.map_or(self.since + RESOLVING_TIME, |first| first + MORE_ADDRESSES)
    }
}

/// Announces and watches until `wake` closes or Bonjour stops answering.
fn watch<F: Fn(Sighting)>(
    own: &Announcement,
    port: u16,
    ranges: Ranges,
    sightings: &mut Sightings<F>,
    wake: &OwnedFd,
) -> Ended {
    let interface = if ranges.loopback {
        LOCAL_ONLY
    } else {
        ANY_INTERFACE
    };
    let mut heard = Box::<Heard>::default();
    let context: *mut Heard = &mut *heard;

    let name = CString::new(own.name()).expect("hex holds no zero");
    let txt = txt_record(&[("n", &own.nonce), ("t", &own.tag)]);
    let mut announced: ServiceRef = null_mut();
    let mut browsing: ServiceRef = null_mut();
    // SAFETY: every pointer is whole for the call, null where Bonjour takes
    // null, and `context` outlives both services, which are dropped first.
    let (announced, browsing) = unsafe {
        let error = DNSServiceRegister(
            &mut announced,
            0,
            interface,
            name.as_ptr(),
            SERVICE.as_ptr(),
            std::ptr::null(),
            std::ptr::null(),
            port.to_be(),
            txt.len() as u16,
            txt.as_ptr().cast(),
            std::ptr::null(),
            null_mut(),
        );
        if error != 0 {
            return Ended::Failed;
        }
        let announced = Service(announced);
        let error = DNSServiceBrowse(
            &mut browsing,
            0,
            interface,
            SERVICE.as_ptr(),
            std::ptr::null(),
            browsed,
            context.cast(),
        );
        if error != 0 {
            return Ended::Failed;
        }
        (announced, Service(browsing))
    };

    let mut resolving: BTreeMap<String, Resolving> = BTreeMap::new();
    // The interfaces each name was seen on: it is lost once none is left.
    let mut seen_on: BTreeMap<String, Vec<u32>> = BTreeMap::new();
    loop {
        let names: Vec<String> = resolving.keys().cloned().collect();
        let mut refs = vec![announced.0, browsing.0];
        refs.extend(resolving.values().map(|one| one.service.0));
        let mut fds = vec![wake.as_raw_fd()];
        // SAFETY: each is a live reference.
        fds.extend(refs.iter().map(|one| unsafe { DNSServiceRefSockFD(*one) }));
        let limit = resolving
            .values()
            .map(|one| one.until().saturating_duration_since(Instant::now()))
            .min();
        let ready = wait(&fds, limit);
        if ready[0] {
            return Ended::Stopped;
        }
        let mut done = Vec::new();
        for (index, service) in refs.iter().enumerate() {
            if !ready[index + 1] {
                continue;
            }
            // SAFETY: a live reference with something to read, whose callback
            // writes to `heard` through `context` before this returns.
            let error = unsafe { DNSServiceProcessResult(*service) };
            // SAFETY: no callback runs outside the call above.
            let heard = unsafe { &mut *context };
            if index < 2 && (error != 0 || heard.failed) {
                for name in seen_on.keys() {
                    sightings.lost(name);
                }
                return Ended::Failed;
            }
            if index < 2 {
                continue;
            }
            let name = &names[index - 2];
            let said = heard.resolved.pop();
            heard.resolved.clear();
            let addresses = std::mem::take(&mut heard.addresses);
            let Some(one) = resolving.get_mut(name) else {
                continue;
            };
            if let Some(found) = &mut one.found {
                for mut at in addresses {
                    at.set_port(found.port);
                    found.at.push(at);
                    found.first.get_or_insert_with(Instant::now);
                }
            } else if let Some(said) = said {
                match look_up(name, &said, one.interface, ranges, context) {
                    Some((service, found)) => {
                        one.service = service;
                        one.found = Some(found);
                    }
                    None => done.push(name.clone()),
                }
            }
            if error != 0 {
                done.push(name.clone());
            }
        }
        for name in done {
            resolving.remove(&name);
        }
        let now = Instant::now();
        resolving.retain(|name, one| {
            if now < one.until() {
                return true;
            }
            if let Some(found) = &one.found {
                let Announcement { nonce, tag } = &found.announcement;
                sightings.found(name, Some(nonce), Some(tag), found.at.iter().copied());
            }
            false
        });

        // SAFETY: as above.
        let news = std::mem::take(unsafe { &mut (*context).browsed });
        for one in news {
            let Ok(name) = one.name.to_str().map(str::to_string) else {
                continue;
            };
            if !one.here {
                if let Some(on) = seen_on.get_mut(&name) {
                    on.retain(|interface| *interface != one.interface);
                    if on.is_empty() {
                        seen_on.remove(&name);
                        resolving.remove(&name);
                        sightings.lost(&name);
                    }
                }
                continue;
            }
            if !sightings.wants(&name)
                || (!seen_on.contains_key(&name) && seen_on.len() >= super::MOST_SIGHTINGS)
            {
                continue;
            }
            let on = seen_on.entry(name.clone()).or_default();
            if !on.contains(&one.interface) {
                on.push(one.interface);
            }
            if resolving.len() >= MOST_RESOLVING || resolving.contains_key(&name) {
                continue;
            }
            let mut service: ServiceRef = null_mut();
            // SAFETY: as for the browse above.
            let error = unsafe {
                DNSServiceResolve(
                    &mut service,
                    0,
                    one.interface,
                    one.name.as_ptr(),
                    SERVICE.as_ptr(),
                    one.domain.as_ptr(),
                    resolved,
                    context.cast(),
                )
            };
            if error == 0 {
                let since = Instant::now();
                let service = Service(service);
                let one = Resolving {
                    service,
                    since,
                    interface: one.interface,
                    found: None,
                };
                resolving.insert(name, one);
            }
        }
    }
}

/// Starts looking up the host `said` names, if it says what Sval's
/// announcements say. Anyone on the network can make one up.
fn look_up(
    name: &str,
    said: &Resolved,
    interface: u32,
    ranges: Ranges,
    context: *mut Heard,
) -> Option<(Service, Addressing)> {
    let announcement = Announcement::new(txt_value(&said.txt, "n")?, txt_value(&said.txt, "t")?)?;
    // What a service kept to this machine names as its host.
    let here = ranges.loopback && said.host.as_c_str() == c"localhost.";
    if announcement.name() != name || !(here || is_local_host(&said.host)) {
        return None;
    }
    let mut service: ServiceRef = null_mut();
    // SAFETY: as for the browse in `watch`, which drops this before the
    // context goes.
    let error = unsafe {
        DNSServiceGetAddrInfo(
            &mut service,
            FLAG_FORCE_MULTICAST,
            interface,
            IPV4_AND_IPV6,
            said.host.as_ptr(),
            addressed,
            context.cast(),
        )
    };
    (error == 0).then(|| {
        let found = Addressing {
            port: said.port,
            announcement,
            at: Vec::new(),
            first: None,
        };
        (Service(service), found)
    })
}

/// Waits until one of `fds` has something to read or has closed, and answers
/// which.
fn wait(fds: &[c_int], limit: Option<Duration>) -> Vec<bool> {
    let mut polled: Vec<libc::pollfd> = fds
        .iter()
        .map(|fd| libc::pollfd {
            fd: *fd,
            events: libc::POLLIN,
            revents: 0,
        })
        .collect();
    let limit = limit.map_or(-1, |limit| limit.as_millis() as c_int);
    // SAFETY: `polled` holds as many entries as it says.
    let ready = unsafe { libc::poll(polled.as_mut_ptr(), polled.len() as libc::nfds_t, limit) };
    polled
        .iter()
        .map(|one| ready > 0 && one.revents != 0)
        .collect()
}

/// The announcement and the watch, which end when this is dropped.
pub struct Finding {
    stop: Option<OwnedFd>,
    thread: Option<std::thread::JoinHandle<()>>,
}

impl Drop for Finding {
    fn drop(&mut self) {
        // Closing this end wakes the thread.
        self.stop.take();
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::mpsc;

    #[test]
    fn only_a_name_on_this_link_is_looked_up() {
        for host in [
            c"mac.local.",
            c"John\xe2\x80\x99s-Mac.local.",
            c"a\\.b.local.",
        ] {
            assert!(is_local_host(host), "{host:?}");
        }
        for host in [
            c"",
            c".local.",
            c"local.",
            c"mac.local",
            c"example.com.",
            c"secret.example.com.",
            c"mac.local.example.com.",
            c"example.com.local.",
        ] {
            assert!(!is_local_host(host), "{host:?}");
        }
    }

    #[test]
    fn a_txt_record_reads_back_and_a_damaged_one_reads_as_nothing() {
        let record = txt_record(&[("n", "12"), ("t", "34")]);
        assert_eq!(record, b"\x04n=12\x04t=34");
        assert_eq!(txt_value(&record, "n"), Some("12"));
        assert_eq!(txt_value(&record, "t"), Some("34"));
        assert_eq!(txt_value(&record, "x"), None);
        assert_eq!(txt_value(&record[..7], "t"), None, "cut short");
        assert_eq!(txt_value(b"\xffn=1", "n"), None, "a length past the end");
        assert_eq!(txt_value(b"\x04n=\xff\xff", "n"), None, "not text");
        assert_eq!(txt_value(b"", "n"), None);
        assert_eq!(txt_value(b"\x00\x04n=12", "n"), Some("12"));
    }

    /// Bonjour keeps a service registered for this machine alone off every
    /// network.
    #[test]
    fn two_computers_find_each_other_on_this_machine() {
        let ranges = Ranges { loopback: true };
        let nonce = |digit: char| {
            // A name of its own for each run, since every run on this
            // machine shares one Bonjour.
            let id = format!("{digit}{:015x}", std::process::id());
            format!("{id}{id}")
        };
        let one = Announcement::new(&nonce('1'), &"a".repeat(32)).unwrap();
        let two = Announcement::new(&nonce('2'), &"b".repeat(32)).unwrap();
        let (tell, told) = mpsc::channel();
        let first = start(one, 1111, ranges, move |sighting| {
            let _ = tell.send(sighting);
        })
        .unwrap();
        let second = start(two.clone(), 2222, ranges, |_| {}).unwrap();
        let wait = Duration::from_secs(20);
        loop {
            match told.recv_timeout(wait).expect("a sighting") {
                Sighting::Found {
                    name, announcement, ..
                } if name == two.name() => {
                    assert_eq!(announcement, two);
                    break;
                }
                _ => {}
            }
        }
        drop(second);
        let gone = Sighting::Lost { name: two.name() };
        while told.recv_timeout(wait).expect("the end of it") != gone {}
        drop(first);
    }
}
