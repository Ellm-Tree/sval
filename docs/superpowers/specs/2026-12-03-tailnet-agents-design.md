# Sval — Agents over Tailscale

**Status:** Approved, being built.
**Date:** 2026-12-03
**Author:** John Postlethwait
**Extends:** `2026-10-06-agent-control-design.md` (agent control). Its rules
hold here except where this spec says otherwise.

---

## 1. What this is

Sval can join the owner's Tailscale network (tailnet) as a device of its own
and serve its MCP tools over it. An agent on another of the owner's machines,
such as a coding agent on a home server or a cloud VM, then drives Sval as a
local agent does, in its own Workspace.

The host Sval runs on usually has nobody at it. Every question Sval asks a
person today therefore has an answer the owner decides in advance, and an
agent on the tailnet never waits for a person.

**Success looks like:** the owner turns on Tailscale access on the host, signs
in, picks who may connect and what they may do, and copies one line into an
agent on another machine. That agent's first call works, with no alert on the
host.

## 2. Decisions and the reasons for them

| Decision | Reason |
|---|---|
| **A helper of its own, `sval-tailnet`, holds the tailnet node.** Gecko never links Tailscale. | The node takes traffic from other machines. In a separate process a flaw reaches the helper alone, never the parent process that holds cookies, passwords and sync keys. libtailscale starts a Go runtime inside its host, which fights Gecko's threads, signal handlers and crash reporter. A helper also keeps Tailscale out of the Gecko key. |
| **The helper is written in Go on `tsnet`.** | `tsnet` is Tailscale's supported embedding, with `WhoIs`, `*.ts.net` certificates and auth keys. `tailscale-rs` (0.7.1) is marked unstable and unaudited by Tailscale, has no `WhoIs` or certificates, and does not run on Intel Macs. Rex's server embeds `tsnet` the same way. |
| **Sval runs its own node.** The host needs no Tailscale app. | One setup path on every platform, and the node's identity is Sval's alone. |
| **The tailnet identity is the credential.** Each connection is checked with `WhoIs` against the allowed list (§4) before anything reaches Sval. | WireGuard's per-device keys prove the device, which is stronger than the port file's same-user check. |
| **Fixed rules replace every question** (§5). Anything outside them is refused at once. | Nobody is at the host to answer. A question nobody answers is a hung agent. |
| **The rules are set on the host, in Settings, and nowhere else.** | An agent, or a page steering it, can never widen them. |
| **By default agents read and act on every site** (§5). Downloads, uploads, developer tools and the owner's sign-ins stay off until they are turned on. | Owners connect agents to get work done, and an agent that can only read does little. Files, developer tools and sign-ins reach past the page, so each starts off. |
| **The helper relays to `sval-mcp`**, one process per MCP session (§3). | `sval-mcp` already speaks MCP's versions, performs the port-file handshake, starts a closed Sval and replaces itself on update. |
| **Tailscale access is itself one paired agent.** It pairs when the owner turns it on, and its secret is a file only the owner can read. | A local process that merely claimed to relay a tailnet caller would otherwise reach Sval under the tailnet rules with no alert. |
| **Agents connect over MCP's HTTP transport. Sval ships no bridge.** | Claude Code, Cursor and Codex speak HTTP. A stdio-only client uses an existing stdio-to-HTTP bridge, which needs no Sval code on the remote machine. |
| **The helper runs as a login item while Tailscale access is on and agent access is on**, and a call that finds Sval closed starts it silently, with none of the owner's windows. | An unattended host reboots and Sval quits. The address must answer anyway. On a computer the owner uses, an agent's work opens only the agent's own window. |
| **Agent access off pauses Tailscale access.** The login item goes and the helper stops, and the pairing, its rules and the node's sign-in stay for when agent access is on again. | One switch says whether any agent can reach Sval, and with agent access off no session could reach Sval's listener anyway. |
| **A connection never starts Sval.** Each tailnet session saves the last tool list Sval gave, and a session that starts while Sval is closed answers the agent's list from it. Only a first list, with none saved, starts Sval. | An agent lists its tools when it connects, and a client that connects at its own start would otherwise open Sval every time it starts. |
| **Each launch writes the login item again when it names another copy's helper.** | A Sval moved or reinstalled elsewhere, such as a tarball replaced by a package, would otherwise go on starting the old copy's helper at every login. |
| **Off by default.** | Main spec principle 3. |

### 2.1 Rejected approaches

- **Tailscale inside Gecko**, through libtailscale or `tailscale-rs`. See §2's
  first row.
- **The system's Tailscale app with `tailscale serve`.** It needs the app
  installed and signed in on the host, and the identity headers Serve adds
  are trusted only as far as nothing else on the host can reach the port.
- **Questions sent to the agent's machine through MCP elicitation.** A Claude
  Code hook can answer them, so Sval could never tell a person answered.
  Claude Desktop and claude.ai do not show them.
- **Questions sent to the owner's other devices.** Sval has no channel
  between devices for it. It may come later; nothing here rules it out.
- **A pairing alert per app.** Nobody is at the host to see it.

## 3. How it fits together

```
remote agent ──HTTPS over the tailnet──▶ sval-tailnet ──stdio──▶ sval-mcp ──loopback──▶ Sval
                                          (one sval-mcp per MCP session)
```

1. `sval-tailnet` joins the tailnet as `<device>-sval`, or `sval` where the
   device's name leaves nothing, and serves MCP's Streamable HTTP at
   `https://<device>-sval.<tailnet>.ts.net/mcp`, with the node's own
   `*.ts.net` certificate. The device's name comes first, so the owner
   finds Sval's node beside the computer's own in Tailscale's lists.
2. For each new connection it calls `WhoIs` and matches the caller against the
   allowed list. A caller that matches nothing gets HTTP 403 and reaches
   neither `sval-mcp` nor Sval.
3. Each MCP session (`Mcp-Session-Id`) gets its own `sval-mcp`, started in
   tailnet mode. It authenticates as the Tailscale access pairing and passes
   along the caller: tailnet user, device name, tags, and the client name the
   agent reports, and the device's node id (`StableID`). Each Workspace
   belongs to the node that made it, by its node id, since a device name
   can be renamed or pass to a new node. A tagged device runs as its tags
   and has no user. The caller reaches `sval-mcp` in its environment,
   which other local users can't read. A session ends on DELETE, when its
   caller leaves the allowed list, or after an hour with no request, since
   a client that exits without DELETE never says it has gone.
4. Sval gives the connection the tailnet rules (§5) in place of the usual
   asks, and a Workspace of its own, labelled with the app and device.

An agent's session that finds Sval closed starts it silently
(`MOZ_APP_SILENT_START`): Sval opens no window at launch, and the agent's
first call that needs one opens the agent's own window. SessionStore holds
the owner's session back while that window is the first, and restores it
into the first window of the owner's, which opens when the owner opens
Sval: from the Dock on macOS, which looks past agents' windows, or from
Sval's icon on Windows and Linux, where an agent's window has a taskbar
group or a window class of its own.

`sval-mcp` changes only by gaining the tailnet mode. The handshake gains an
optional `caller` field. Only the Tailscale access pairing's connections send
it, and a Sval without that pairing has none to send it under, so the wire's
`hello` version stays.

The Tailscale access pairing is an agent record like any other, marked
`unattended`. Its policy holds the rules of §5, and wherever Sval would ask
the user for it, the answer is a refusal (§5).

## 4. Who may connect

The allowed list holds any mix of:

- **The owner:** any of the owner's untagged devices. The default.
- **A device:** one machine by name, tagged or not.
- **A tag:** every device carrying it, such as `tag:agents`.
- **Another tailnet user:** every device of that person, shared devices
  included.

A tagged device has no user, so "the owner" never matches it (§9). Settings warns
beside the entries that widen access:

- A tag: any device with the tag can connect, including ones added later.
- Another user: their devices get the same access as the owner's, within
  these rules.

Settings builds the list from the tailnet once the node is signed in. It
offers two dropdowns side by side, and a caller either one picks can
connect:

- **Devices of these people**, on the left: the owner, as "You" and the
  login the node signed in as, picked by default; each other person found
  among the tailnet's devices, by display name and login; and each tag
  with its device count, since a tagged device has no person.
- **Plus these devices**, on the right: each device by name, matched by
  its node id. None is picked by default.

Each menu starts with Select All and None, then a checkbox per entry, and
stays open while the owner picks. Each pick is one write, and the button
follows each press at once. The button shows the one entry picked by its
label ("You (<login>)"), or counts several ("3 people", "2 people and 1
tag", "3 devices"). With none picked the left reads "None" and the right
"None added". The warnings above show under the dropdowns while a tag or
another person is picked. The helper reports the login in `status.json`.
Nothing is typed. An entry for a tag, person or device the tailnet no
longer has still shows, picked, so the owner can unpick it.

Everyone on the list gets the same rules.

## 5. What they may do

The switch turns Tailscale access on at once, with the defaults below, and
every rule is changed in the card itself. Each change is saved at once, in
one write. Each place a local agent would ask gets a fixed answer:

| Question today | Tailnet rule |
|---|---|
| Sign-ins | An Isolated Workspace with its own sign-ins and cookies (default), or the owner's |
| Visiting a site and acting on it | Read and act on every site (default), or only read |
| Downloads, uploads, developer tools | Each is off by default, or on for every site agents can open. Uploads come from one folder the owner picks. |
| A site of its own (Advanced) | Its own access, Read and act or Only read, and Allow or Deny for downloads, uploads and developer tools |
| A site agents can't open (Advanced) | Blocked |
| Site tools (WebMCP) | Always refused |
| Markup Notes | Always refused: the notes are the owner's |
| Reaching a device on the local network | Only a device whose address is a site of its own |
| Opening an app | Always refused |
| Camera, microphone, screen, location | Always refused |

The every-site access sets Every site's Open pages to Allow, and its Make changes to Allow for Read and act or Deny for Only read (agent-control §5.2). Make changes and the every-site downloads, uploads, developer tools and Markup Notes answers are the policy's `fileDefaults`,
which a site's own entries decide over. A switch that is off is recorded as
a refusal, so the policy states each answer rather than leaving one
unanswered. A site of its own always holds an answer
for each. A site agents can't open holds Open pages: Deny alone. Only the answers that never ask are offered, since an unattended agent's question is
a refusal.

Advanced, collapsed at first, holds the two site lists. Add Site opens a
dialog with the site field ready to type, and for a site of its own, its
four choices. Edit opens the same dialog filled in. Sval suggests no site
from history or bookmarks.

While agents act with the owner's sign-ins, the card states plainly what
that allows: any page the agent reads could trick it into doing things in
the owner's accounts, with nobody watching. Sval does not forbid the combination.

A request outside the rules fails at once with an error naming the rule, so
the agent can tell its person what to change. Nothing waits for an answer.

## 6. What the owner sees

- **Settings › Agents › Agent access**: "Let AI agents on your tailnet use
  Sval" is a second switch under the agent access switch, below "Let sites
  offer tools to agents", with Tailscale's mark. Directly under it are only
  the status line and, until the node is signed in, a Sign In to Tailscale
  button. Everything else is in a disclosure, "Tailscale details", closed
  until the user opens it, which Settings search opens when it finds what
  is in it. Until the node is signed in, the details hold Sign In with an
  Auth Key File in Advanced, which restarts the helper with the key. A
  helper that failed to connect offers the same.
- **A node that never signed in** shows Sign In to Tailscale as soon as
  the switch is on, with no "Connecting" first. Settings knows it from the
  node's state: tsnet keeps it in `state/tailscaled.state`, and the login
  profile (`_current-profile`) is written there only once a sign-in gives
  the node an id and a user. A node with a saved login shows "Connecting
  to your tailnet…" while the helper starts. Turning access off deletes
  the state, so turning it on again needs a new sign-in.
- **Sign In to Tailscale** waits for the helper's sign-in link, busy, for
  up to 30 seconds, then opens it in a page's popup window: a window of its
  own with the page's address and no toolbar, as a site's Continue with
  Google opens. It is not a Peek, a Quick Peek or a tab. Once the status
  reads signed in, Sval closes that window and brings the Settings window
  forward.
- **While it is signed in**, a line under the heading in Agent control's
  status look says "On. Connected to <tailnet> as <login>.", the tailnet
  being the node's DNS name after its own label.
- **Turning the switch off asks first.** The dialog says Sval leaves the
  tailnet and erases the sign-in and every setting of the card; its button is
  Turn Off and Erase, and Cancel leaves access on. Turning off unpairs,
  which removes the pairing record with its rules and allowed list and, in
  the same write, the callers each kept Workspace recorded, and ends its
  sessions. It deletes the secret, `config.json` and `authkey`. The helper,
  finding its config gone, logs the node out (bounded at three seconds),
  which expires the node's key, and leaves; Sval waits for that before it
  removes the login item and ends the helper. Then `status.json`,
  `helper.pid` and the node's `state/` directory (its sign-in) go. The
  Workspaces the apps used stay, and the Tailscale admin console keeps the
  device, marked expired, until it is removed there. Turning on always
  deletes any `config.json` left, so a helper left running for the profile
  logs out and leaves (or is stopped), and a node still signed in with no
  helper running is logged out by `sval-tailnet --logout`, bounded at ten
  seconds; then `state/` goes. So it starts from the defaults and a new
  sign-in even after a turn-off that failed partway, and the old key is
  expired wherever the control server answered.
- **Once it is signed in**, Tailscale details hold the node's address with a Copy button; Setup
  instructions for AI apps, collapsed, its summary showing the Claude
  Code, Cursor and Codex marks, holding the config line for each supported
  app and the `mcp-remote` line for other apps, each after its app's mark
  (Sval's robot for other apps); who can connect (§4); what agents can do
  (§5), whose every-site switches read "Agents can download files",
  "Agents can upload files from a selected folder" and "Agents can use developer tools"; the entries below; and Advanced's
  site lists. Turning the switch off, once confirmed, takes the node off
  the tailnet at once.
- **One entry per app and device** that has connected, such as "Cursor on
  devbox", made on its first connection. The device name comes from
  Tailscale. The app name is the client's own claim, as it is locally. An
  entry offers Stop and deleting its Workspaces. Removing an entry does not
  block the app; taking its device off the allowed list does.
- **The switcher** lists each entry's Workspaces as it lists a local agent's.
- **The login item** is named in Settings while it runs.
- **While agent access is off**, the Tailscale switch is disabled in its
  place, as the switch for sites' tools is, and Tailscale details are
  hidden. With Tailscale access on, its description reads "Sval keeps your
  Tailscale sign-in and settings. Turn on agent access to change this
  setting." Turning agent access on writes the login item again and
  starts the helper on the same sign-in.

## 7. Network contact (main spec §10.9)

The node contacts only Tailscale and Let's Encrypt, and only while Tailscale
access is on. Each goes in `scripts/network-contact/allowed-hosts.txt` as
`opt-in`:

- `controlplane.tailscale.com`, `login.tailscale.com`: the coordination
  server, for the node's keys and peers.
- `derp*.tailscale.com`: relays, when two devices cannot connect
  directly. Tailscale publishes the live list at
  `controlplane.tailscale.com/derpmap/default`, whose relays are named
  like `derp1c.tailscale.com`, and changes it without a Sval release, so
  the list names them by one pattern.
- `acme-v02.api.letsencrypt.org`: the node's `*.ts.net` certificate.
  Tailscale's ACME client uses Let's Encrypt's directory by default.

`log.tailscale.com` is never contacted. `sval-tailnet` is built with the
`ts_omit_logtail` tag, which removes `tsnet`'s log upload from the binary
(main spec hard rule 4).

## 8. Build and packaging

- `sval-tailnet` is its own Go module under `tools/sval-tailnet/`, BSD-3
  dependencies under Sval's AGPL. Packaging builds it beside `sval-mcp`, so
  each package carries it and each platform signs it.
- The node's state lives in `<profile>/sval-agents/tailnet/`, created 0700.
- An auth key enrolls a host with no screen. Settings takes it from a file,
  never pasted into a field that stays on screen.

## 9. Matching a caller

`WhoIs` answers with `apitype.WhoIsResponse`, whose `Node` and `UserProfile`
decide each entry of §4:

- **Tags:** `Node.Tags`, such as `tag:prod`. `Node.IsTagged()` is true when
  it holds any. A tagged node's `UserProfile` names no person, so a tagged
  caller matches only a device or tag entry.
- **Device:** `Node.ComputedName`, the MagicDNS name. For a device shared in
  from another tailnet it is the full name.
- **User:** `UserProfile.LoginName`. A device shared in from another tailnet
  also carries `Node.Sharer`, the user who shared it when that differs from
  `Node.User`. `WhoIs` always returns `Node.User`'s profile
  (`LocalBackend.WhoIs` in `ipn/ipnlocal`), so a shared-in device matches a
  user entry for the person who owns it, never the person who shared it.

## 10. Stdio-only clients

The docs name `mcp-remote` (`npx mcp-remote <address>`) for a client that
speaks only stdio, such as Claude Desktop. Its default transport strategy,
`http-first`, tries Streamable HTTP before the older SSE transport, and its
code sends `Mcp-Session-Id`. It refuses plain HTTP off loopback, which the
node's `*.ts.net` certificate satisfies. The package moved from Glen
Maddern's repository to `punkpeye/mcp-remote`, which publishes it on npm.
