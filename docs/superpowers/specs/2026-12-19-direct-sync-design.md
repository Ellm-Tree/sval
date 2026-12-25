# Direct sync: design

**Status:** Accepted, 2026-12-19. §11's checks are done, and the engine's part
is being built.
**Builds on:** `2026-12-16-loro-sync-design.md` (the Loro documents and the
pass), `2026-10-06-local-copy-shared-folder-design.md` (the two stores),
`2026-10-26-native-shared-folder-helper-design.md` (the helper's shape), and
`2026-10-20-quick-window-peek-and-link-routing-design.md` §3.1 (Handoff, whose
way of finding a place on a page this reuses).

## 1. The problem

Sval's devices meet in a folder a cloud service syncs. Some services take half
an hour to carry a file, so a tab opened on an iPhone is not on the Mac beside
it until long after the user has sat down there.

When two of the user's devices can reach each other over a network, Sval
connects them and sends changes straight across. A change on one shows on the
other within about two seconds. The folder keeps working as it does, for
devices that are never awake together.

This is fast enough to carry one thing the folder cannot: where the user is
reading. Going to a tab on one device picks up where another left off.

### 1.1 What the user gets

- A tab opened, closed, moved or renamed on one device changes on the others
  while the user looks.
- A tab read on the iPhone opens on the Mac at the same place, and the other
  way round.
- It works on the same Wi-Fi or Ethernet, and on a private network that joins
  the devices, such as a tailnet, WireGuard or a VPN.
- Sval runs no server, and no device registers with anyone.

### 1.2 What it does not do

- **It does not replace the folder.** A change made while no other device is
  awake has nowhere else to wait.
- **It does not reach a device across the internet** with no private network
  between them. That needs a relay, and Sval runs no servers.
- **It does not connect two iPhones or iPads.** iOS suspends an app soon after
  the user leaves it, so a phone can't be relied on to listen.
- **It does not replace Apple's Handoff,** which puts an item in the Dock and
  ⌘Tab and opens Sval when it is closed.

## 2. Decisions

| Decision | Why |
|---|---|
| **Both paths run at once.** Every device goes on reading and writing the folder while it is connected directly. | Loro's imports are idempotent and take any order, so a change that arrives twice changes nothing. Neither path has to know what the other carried. |
| **An address is never proof of anything.** Only the sync key is. | Anyone on a Wi-Fi network can claim an address, and the same private address is a different machine on another network. |
| **The sync key alone admits a device. Devices have no keys of their own.** | Every holder of the key can already write any device's file in the folder. A key per device would let one be refused here and nowhere else, and the main spec dropped device revocation (§3.4): setting up sync again with a new key shuts out a lost device, on this path too. It also lets a device connect as soon as it has joined, with nothing to wait for from the folder. |
| **Computers listen. iPhones and iPads only connect.** | iOS suspends the app in the background. |
| **The protocol lives in the engine and the network outside it.** The helper moves sealed bytes and never holds the key. | One implementation and one set of tests for every platform. It is the rule the folder's helper keeps (decision 0031). |
| **A place on a page is a message, never data.** It is never in Loro, the folder or the profile. | It is worth something only while it is fresh, and it changes every few seconds. |
| **Sval never scrolls a page the user is looking at.** | That is what would make it disruptive. |
| **Sval says when it has moved a page, and offers the way back** (§6.3). | Otherwise a page jumps for a reason the user can't see, with no way to undo it. |
| **The first release carries Workspaces and places together.** | Picking up where they were reading is what the user will notice. |
| **It needs a sync folder set up.** | The folder is how a device gets the sync key, and how changes reach a device that is asleep. |

**Rejected:**

- **Joining the tailnet as a device of its own,** as `sval-tailnet` does for
  agents. The user would sign in once per device and see each Sval listed
  beside the machine it runs on. A machine already on a tailnet has an
  address there, which is all Sval needs.
- **A relay or a rendezvous server.** Sval runs no servers (main spec §2).
- **TLS with certificates.** It brings certificates to make, store and check,
  for two ends that already share a secret.
- **Syncing scroll position through the folder.** A place half an hour old
  moves the user somewhere they have already left.

## 3. Finding a device

A computer is found in two ways, and a device tries both.

### 3.1 On the same local network

Each computer advertises the service `_sval-sync._tcp` by multicast DNS
(Bonjour). The name is random at each start, and the record holds only a
random number and a tag:

    n = 16 random bytes, drawn at each start
    t = first 16 bytes of HMAC-SHA256(discovery key, n)

A device that holds the sync key works out the tag and knows the computer is
one of the user's. Anyone else sees that some computer runs Sval, and the
announcement itself doesn't say whose or match it to an earlier start. The port
it names is drawn at each start too, and the computer listens there beside the
port of §3.2, which stays the same and is never announced. The address it comes
from is the machine's, and macOS names the machine at that address whether or
not Sval runs.

The announcement's name holds the start of its random number, so a copied
number and tag can't stand under a second name. Finding a computer asks this
link alone: an announcement whose host is not a name under `.local` is dropped,
so a stranger can't make Sval look a name up on the internet.

### 3.2 At a saved address

A multicast announcement doesn't cross a VPN, so each computer also writes
where it can be reached into the settings document, which is encrypted and
syncs as the device's name does:

    sval.device.direct.<device id> = { port, addresses: [...] }

- **Which addresses:** the private ones its network interfaces hold. They are
  10/8, 172.16/12, 192.168/16, 100.64/10 (which Tailscale uses), and fc00::/7.
  Public, loopback and link-local addresses are left out.
- **When it is written:** when the set has changed and then held still for a
  minute, so a laptop moving between networks costs one write for each. Turning
  direct sync off takes the entry out.
- **The port** is drawn at random when direct sync first starts and kept, so a
  firewall rule the user makes goes on working. It is the one saved, and the
  computer never announces it (§3.1), since a port kept from start to start
  would let any network the computer joins tell it from the others. A device
  on the same network reaches it through the saved addresses as well, so a
  firewall that lets only this port through still works there.

A Tailscale address stays the same for as long as the machine stays in the
tailnet, so a saved one keeps working from any network. The first one a device
learns comes through the folder, or over a local connection if that is sooner.

### 3.3 Connecting

A device tries every address it knows at once and keeps the first connection
that completes the handshake (§4). It tries again when the network changes,
when the computer wakes, when the app comes to the front, and otherwise after
5 seconds, doubling to 5 minutes.

Two computers may each connect to the other. Both keep the connection opened by
the device with the lower id and close the other. A device that reached one
computer at several addresses keeps the first connection that proved itself,
and the computer leaves that choice to it.

A computer refuses a connection from an address outside §3.2's ranges and
link-local ones, before it reads a byte. It never connects to one either,
whatever a saved address or an announcement says.

## 4. Proving who is there

### 4.1 The handshake

The connection uses the Noise Protocol Framework, with the pattern
`Noise_NNpsk0_25519_AESGCM_SHA256`:

    -> psk, e
    <- e, ee

Both ends mix in the same pre-shared key, and each draws a new key pair for the
connection.

- **The pre-shared key** is derived from the sync key by HKDF-SHA256 under a
  label of its own, as the engine derives its other subkeys (`crypto.rs`). The
  discovery key is a third. The sync key itself is never used directly and
  never sent.
- **An end without the sync key learns nothing.** The first message can't be
  made or read without it. The computer drops the connection with no answer.
- **The computer says nothing about the user until it has read the other end's
  first message after the handshake.** A recorded first handshake message can
  be replayed, and the reply to it can't be read by whoever replays it, but
  only a live holder of the key can send the message that follows.
- **Recording traffic and stealing the key later reveals nothing,** because the
  connection's keys come from the pairs drawn for it.
- **The prologue** holds `sval-direct` and the protocol's major version, so two
  major versions fail at the handshake. Two sync folders have two keys, so they
  fail there too.
- **Each end then states its device id.** An end that sees its own id closes
  the connection, which covers a message reflected back to its sender.

A holder of the sync key could state another device's id. It can already write
that device's file in the folder, so this adds nothing to what a stolen key
gives.

The library is `snow` 0.10 (Apache-2.0 or MIT), in the engine. §11 has what was
checked about it.

### 4.2 What an attacker can do

| Attacker | Gets | Doesn't get |
|---|---|---|
| On the same Wi-Fi | That Sval runs on a computer, when its devices talk and how much | Anything the connection carries, or whose devices they are |
| Claims a device's address, or advertises a fake Sval | A connection that ends at the handshake | The sync key, or any reply |
| Relays between two real devices | What the first one gets | Reading or changing a message |
| Blocks or floods the port | Direct sync stops, and the folder carries on | Anything else. §7 bounds the cost |
| Holds the sync key, from a stolen device | Everything, as with the folder | Anything once the user sets up sync again with a new key |

Web pages can send requests to private addresses. Nothing a page can send is a
valid first message, so the computer drops it unanswered. A connection that
doesn't open as a handshake message does, with its length, counts against no
address, since a page on another of the user's devices would otherwise get that
device refused for ten minutes. Until it does, it holds none of the places kept
for handshakes. At most 16 such connections are held, two from any one address,
each for five seconds.

**What is left, accepted:**

- **A copied announcement adds addresses.** Anyone on the network can repeat a
  computer's announcement with addresses of its own. A device keeps every
  address heard under a name, up to eight, and a new one takes the place of
  the oldest whose last try failed and that has never proved itself, so a copy
  can't push out an address that works. A copy heard before a computer's own
  announcement, or one naming many addresses at once, can still fill the eight,
  and then a new address of the computer's waits until one of them fails. The
  saved addresses and the folder are untouched by it. A device then also tries the wrong addresses, each a connection that
  sends one handshake message and ends at the handshake.
- **A forged goodbye drops a found computer after a minute.** Word that a
  computer has gone can come from anyone, so a found computer is kept for a
  minute after it, and one that announces itself again in that time is never
  dropped. A saved address still reaches it.
- **100.64/10 is allowed on every network.** It is Tailscale's range, and also
  the one many internet providers use for their shared addresses. On such a
  network the provider's other customers can reach the port. They reach the
  handshake and nothing past it: what the table above gives someone on the
  same Wi-Fi.

### 4.3 Review

The protocol gets a security review by someone who did not write it before any
build offers direct sync. The review covers §3, §4 and §7, and the code that
reads bytes from the network.

## 5. Sending changes

### 5.1 The messages

Every message after the handshake is one of these, in a Noise transport frame.
A message longer than a frame is split over several.

| Message | Carries |
|---|---|
| `hello` | Device id, protocol minor version, and for each document its hashed name and Loro version vector |
| `changes` | One document's name, the version its sender holds and a Loro update |
| `have` | One document's name and the version vector the sender now holds in its profile |
| `behind` | One document's name: the receiver is missing history the sender has trimmed |
| `place` | Where a tab is being read (§6) |
| `ping` | Nothing. Sent after 30 quiet seconds, and a connection with no answer in 10 is closed |
| `pong` | Nothing. The answer to `ping` |

A message type an end doesn't know is skipped, so a newer build can add one.

### 5.2 Catching up, then staying live

1. Each end sends `hello`.
2. For each document both hold, each sends the operations the other lacks:
   `export(ExportMode::updates(their version))`.
3. After that, each end remembers the version the other last said it holds, and
   sends what is new since then whenever its own document moves.

**Nothing is queued.** What to send is always worked out from two versions, so a
slow or sleeping device costs one combined update when it is ready.

**Nothing is echoed.** A device that passes a change along sends it only to a
device whose version lacks it. So one computer that is always on keeps the
others current: the iPhone's changes reach it, and the laptop takes them from
it later.

### 5.3 Taking a change in

A change from a connection goes through the pass that runs now. The engine
imports the update into the Loro document the pass holds (`FileCopies`), and a
pass over the profile alone carries it to the host, the own file and the
windows. Everything a pass already does holds for it: the read-path repair, the
local nodes set aside, the flushed write and its `.bak`.

- `have` is sent only after the profile's write, so it never claims a change
  that a crash could lose.
- An update that doesn't join the document's history, or that Loro refuses, is
  left out, and the folder brings what it held.
- The folder's shared step keeps its 30-second interval and publishes what
  arrived, as it publishes any change.

### 5.4 Trimming

Trimming goes on reading the files in the folder and nothing else. It decides
what can never be recovered, and a file is durable evidence where a message is
not. Direct sync therefore neither speeds up nor holds back the removal of
closed tabs.

When one end has trimmed past what the other holds, Loro can't bring it up to
date by an update. The end that is ahead sends `behind`, and that document waits
for the folder, whose pass already handles it by rebasing (Loro sync spec,
"Trimming"). The connection goes on for the other documents.

**One closed tab can come back, after more than 90 days without the folder.**
A tab is opened on one device, sent to a second over a connection, and closed
there, and the first device never hears of the close. Both have been cut off
from the folder for over 90 days, while a third device went on using it and
trimmed without them. When both return, each rebases onto the third's file. The
second carries only what differs between two versions, and a tab it both
received and closed is in neither, so the first device's open stands. Nothing
is lost, and closing the tab again ends it. Carrying the close would change how
every rebase works, for a case this rare.

### 5.5 Which documents, and when

1. **Workspaces,** first and alone, with places.
2. **Settings, Favorites, Markup and the Archive.** The messages name a
   document, so these need no new protocol.
3. **History.** It is the largest, and the one whose delay matters least.

A device whose document has not moved to Loro leaves that document out of
`hello`. The old format is never sent on a connection.

## 6. Picking up where the user was reading

### 6.1 What is sent

When a page in front has been still for 400 ms, its device sends `place`: the
tab's id, the page's address, the first text on screen with the text around it,
and the share of the page above it. This is what the Handoff link carries.

- At most one a second, and only the newest. One that hasn't gone yet is
  replaced.
- Only once the user has used the tab since coming to it. A page Sval opened or
  scrolled says nothing new, and would replace a newer place elsewhere.
- Never for a private tab, a local node (`Content::local`), or a tab of an
  agent's Workspace that only the agent is using.
- A page's text is in it, so it is held in memory alone and never logged.

### 6.2 What is done with it

The receiving device keeps the newest place for each tab, for the 50 tabs most
recently heard about. It uses one when the user comes to that tab, and only
when both of these hold:

1. **The user is coming to the tab.** A tab already on screen never moves.
2. **The place is newer than the user's own last use of the tab here:** the last
   time they came to it, scrolled it, pressed something in it or opened a page in
   it. Leaving a tab is no use of it, so one left in front while the user read it
   on another device still picks up. Both times are measured on this device's own
   clock, the place's from when it arrived.

**A place on another page** opens that page in the tab first, as a page of its
own in the tab's history, and Go Back returns to the one the tab was on. A tab
stays on its page when leaving it would lose something: what the user typed,
sound, a call, or a page that asks to stay.

The place is then used up, so coming back a second time leaves the page where
it is.

**A page that has to load** scrolls once it is parsed, and again once its images
have loaded, unless the user has touched it, as a handed-over page does
(`SvalHandoffChild`).

**A page made from its saved state** is scrolled to its old place by the browser
engine too, which would undo this. The desktop scrolls to the other device's
place once the tab is restored. WebKit gives no such sign, so the iPhone holds
the page at the place until five seconds after its load, and lets go when the
user touches it.

**A page that hides the text here,** as a phone layout's collapsed sections do,
scrolls to the last text it shows before it, which is the section's heading. The
share of the page stands in only where the page has neither. The message then
says "near" in place of "to" (§6.3).

**Passing places along.** A computer also gives the places it holds to a device
that connects later, each with its age, counted from when it arrived. So a page
read on the phone in the morning is at the right place on the laptop that
evening, if a computer at home was on in between. Ages are lengths of time, so
no two clocks are compared.

### 6.3 When the page moves by itself

The main spec's design rules say the same input gives the same UI, and here
selecting a tab scrolls it or doesn't depending on another device. So Sval says
when it has: a message names the device, "Picked up from John's iPhone", with a
**Go Back** button that returns to this device's own place.

### 6.4 Where each app reads and scrolls

| | Reads a place | Scrolls to one |
|---|---|---|
| iPhone | `MarkupScript.place`, as Handoff reads it | `MarkupScript.go`, with `back` for Go Back |
| Desktop | `SvalHandoffChild`'s `readingOf` | `SvalHandoffChild`, as for Handoff |

## 7. Limits

| What | Limit |
|---|---|
| Local edits | Sent when the pass that saves them in the profile ends, and before that pass goes on to the folder |
| Passes run for arriving changes | 1 every 0.75 s, joining all that arrived (`SvalEngine.requestArrivalPass`) |
| One message | 8 MiB. A larger one closes the connection |
| Places | 1 a second from each device, 4 KiB each |
| Connections | 16, with 4 of them still in the handshake |
| Handshake | 5 s to finish |
| Failed handshakes from one address | 5 a minute, then refused for 10 minutes |

The helper holds the limits on connections and handshakes, so a flood stops
there and never reaches the browser. It tells the browser of a connection once
that has sent its first bytes, and closes one that sends none for 5 seconds. A
connection that ends before its device has proved itself counts as a failed
handshake, whichever end closed it.

A device over a limit is disconnected, and the folder goes on carrying its
changes. A page that keeps changing its title is already held to one write every
30 seconds (`SvalTitleHold`).

**Loro's history grows with edits and not with connections.** The same edit
makes the same operations however it travels.

## 8. Where the code lives

| Piece | Where | Does |
|---|---|---|
| The protocol | `engine/src/direct.rs` | The handshake, the messages, the limits, what to send. Bytes in, bytes out, with no sockets and no clock: the host passes time in, as it does for a pass |
| The desktop's network | `tools/sval-direct`, a Rust helper beside `sval-folder` | Listens, connects, advertises, finds, lists interface addresses. Talks to the browser over stdin and stdout in `sval-folder`'s frames, and exits when stdin closes |
| The desktop's host | `SvalDirect.sys.mjs` | Starts the helper, and joins it to the engine's worker |
| The desktop's places | `SvalDirectPlaces.sys.mjs` | Holds the places, sends this device's, and scrolls a tab the user comes to |
| The iPhone's places | `mobile/ios/Sval/AppModel+Places.swift` | The same, with `Browser` scrolling the tab |
| The iPhone's network | `mobile/ios/Sval/Direct.swift` and `DirectFinder.swift` | `NWBrowser` and `NWConnection` from Apple's Network framework, while the app is open, and `dnssd` to look a computer up on the local link alone (§3.1) |

**Why a helper and not the browser's own sockets:** reading bytes from a network
that anyone can send to happens in a small process with no key in it. It can
also list the machine's own addresses and use the system's Bonjour, where Gecko
gives the chrome only raw sockets (`nsIServerSocket`, `nsIUDPSocket`).

**Finding on each system:** the system's own Bonjour on macOS (`dns_sd`) and iOS,
and the `mdns-sd` crate on Windows and Linux.

## 9. Permission and settings

- **macOS and iOS ask before an app uses the local network.** The alert comes
  from advertising, browsing, and connecting to a local address (Apple TN3179).
  macOS counts a helper's use as its app's. Listening needs no permission, and a
  VPN's addresses are not the local network, so a tailnet works when the user
  has said no.
- **The iPhone app** already states why it uses the local network. That text
  names the shared folder's server and gains direct sync, and
  `NSBonjourServices` lists `_sval-sync._tcp`.
- **Windows** may ask to let the helper through its firewall. A Linux firewall
  drops connections silently, so the docs give the port and how to open it.

**Settings › Sync and devices** gains a Crosslink Sync card with two switches,
shown while a sync folder is set up, and each device in the Devices list says whether it is connected now.
Final wording goes through the owner.

1. **Crosslink Sync,** the name users see for direct sync. On or off at
   any time, whatever the user chose in first run. Turning it off closes every
   connection at once.
2. **Picking up where the user was reading** (§6), under the first and usable
   only while the first is on. It starts on. With it off, this device neither
   sends a place nor takes one, and drops the ones it holds, and its Workspaces
   go on syncing directly. It is in Settings alone: first run asks one question.
   Handoff is not covered by it, because there the user picks the page to open.

**Both switches are this device's own. Sval asks about the first once,** at the
moment the device gets a sync folder:

- **First run, for a user with Sval on another device:** a choice on the last
  step of questions (`more`), beside the panel's side, agents and the default
  browser, which are this device's own as well. It is preset to on, as every
  first-run answer is preset, so Continue keeps it.
- **First run, for a new user:** nothing. That user has no sync folder and no
  other device, so the choice would mean nothing yet.
- **Settings › Sync and devices,** when the user chooses a sync folder there: the
  same choice, preset the same way.
- **The iPhone:** the same choice on the last step of setup (`ArrivalStep`).

The system's permission alert comes once the user has continued with the choice
on. A device that already syncs when it updates gets the switch off, and one
notice on the header's notices button that offers it (messages spec §5): Turn
on or Not now, and either is the answer. It shows as Sval starts, once the
device knows of another.

Nothing listens, advertises or browses while the first switch is off, or while
this is the only device in the sync folder.

## 10. What changes in the main spec

- **§5.1:** "Scroll position does not sync" becomes: it is
  never in the tree, the folder or the profile, and connected devices tell each
  other where a tab is being read.
- **§5.7 Never synced** lists a place beside form data, with the same note.
- **§6** gains direct sync beside the folder.
- **§10.9 Network contact** gains the user's own devices, at private addresses
  and by multicast DNS, only while direct sync is on. The helper makes these
  contacts outside Gecko's network stack, where the network contact test can't
  see them, so the helper's own tests hold it to those addresses.
- **§14 "Handoff semantics"** says live mirroring is impossible because of the
  folder's latency. That holds for the folder alone.
- The decisions stay in §2's table, which gives each one its reason.

## 11. What to prove first

These come before any of the build, because each could change the design.

1. **What a pass costs.** Every arriving change runs one. On a native build with
   5000 tabs, a pass after a rename takes about 95 ms (Loro sync spec, "Open
   questions"), and the desktop runs WASM. Measure the worker's CPU time for one
   arriving change at 100, 1000 and 5000 tabs, on the desktop and an iPhone, on
   an idle machine. **If one change at 1000 tabs costs more than 50 ms,** the
   engine applies Loro's own events for the nodes that moved, in place of
   decoding the whole document, before anything else is built.

   **The desktop is within the limit once the engine is compiled for speed, so
   the engine change is not needed first.** The engine was compiled for the
   smallest file (`opt-level = "z"`), which put one change at 1000 tabs at 63 ms.
   `opt-level = 3` brings it to 36 ms. Taking in one change, WASM on an Apple M5
   in light use, the middle of three runs of 40 rounds:

   | Tabs | Smallest file | Speed |
   |---|---|---|
   | 100 | 7.5 ms | 4.4 ms |
   | 1000 | 63 ms | 36 ms |
   | 5000 | 345 ms | 225 ms |

   Loro's import takes 0.1 ms at every size. The rest grows with the number of
   tabs, because a pass decodes and exports the whole document. Decoding only
   the nodes that moved would save about 9 ms at 1000 tabs, and a change it
   missed could leave a tab stale or sync a wrong edit, so it waits until real
   use shows a need. The iPhone is not measured.
2. **`snow` in the engine: it works.** `snow` 0.10.3 builds into the engine for
   WASM and iOS with the AES-GCM and SHA-256 crates the engine already has, and
   adds one crate of its own, `curve25519-dalek` 5.1. It adds 63 KB to the
   desktop's WASM (22 KB gzipped) and 33 KB to the iPhone's library (29 KB
   compressed). NNpsk0's handshake matches the published Cacophony vector, and
   a WASM end completes one with a native end. A wrong key, another prologue
   and garbage are refused at the first message. A replayed first message gets
   a reply, and what followed it is refused. A changed, repeated, reordered or
   reflected message is refused. The iPhone build was compiled and not run.
   **`snow` has had no formal audit,** which its README says. The review in §4.3
   covers how Sval uses it and reads the parts of it that NNpsk0 runs.
3. **The local network alert for a helper on macOS: it works.** A signed test
   app whose helper did all the networking ran in a macOS 26.6 VM. The alert
   named the app and showed its `NSLocalNetworkUsageDescription`. Until Allow
   was clicked, the helper's connection to a local address failed with
   `EHOSTUNREACH`, and afterwards it went out. Apple's TN3179 says the same: the
   app that starts a helper is the responsible code, and the choice is recorded
   for the whole app. Advertising and browsing reported no error before the
   click, so `EHOSTUNREACH` from a connection is the sign that access is
   missing. Whether Bonjour alone brings up the alert is not settled: on macOS
   27.3 it did not within ten seconds, and the VM's test also connected.
4. **A tailnet: settled from the documentation, with no trial run.** Tailscale's
   docs say a device keeps its 100.x address when it moves from Wi-Fi to
   cellular, that a device accepts incoming connections by default, and that a
   new tailnet lets every device reach every other. When two devices can't
   connect directly, Tailscale relays the traffic, so a connection can be slower
   but still opens. Apple's TN3179 says a VPN is not a local network, so neither
   system asks for permission. A connection fails when a tailnet's access rules
   forbid it, when the computer's "Allow incoming connections" is off, when
   either device is signed out or its key has expired, or when a firewall blocks
   the helper. The folder still syncs then. "How it is tested" runs it on an
   iPhone on cellular once the feature exists.

## 12. How it is tested

- **The protocol, with no network.** Two to four engines joined by in-memory
  pipes: changes both ways, a change passed along by a third, a drop at every
  point, messages repeated, and the folder carrying the same changes at once.
  Every device ends identical, and no closed tab returns.
- **Hostile input.** Every reader of network bytes is fuzzed. Tests cover a
  wrong key, a replayed first message, a reflected one, another version, an
  oversized message, and each limit in §7.
- **Places.** One test for each rule in §6.2, one that a private tab sends
  nothing, and one that a device with the second switch off neither sends nor
  takes a place.
- **The helper,** on loopback, on each platform, started with no key.
- **By hand,** since CI has no second real device: a Mac and an iPhone on one
  Wi-Fi, on a tailnet with the phone on cellular, on a guest network that keeps
  devices apart, and with the local network permission refused. These join
  `docs/acceptance-two-devices.md`.

## 13. Order of work

1. §11's four checks. The Loro work lands meanwhile.
2. The protocol in the engine, tested with no network.
3. The desktop helper, and Workspaces between two computers.
4. The iPhone.
5. Places, both ways.
6. The security review (§4.3), the settings and the docs.
7. The other documents (§5.5).

"Continue from iPhone", a button for the tab another device has in front,
would follow. It needs only the places this already sends.
