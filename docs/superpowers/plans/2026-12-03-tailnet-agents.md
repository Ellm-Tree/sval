# Agents over Tailscale Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let agents on the owner's tailnet drive an unattended Sval, under rules set on the host.

**Architecture:** A Go helper, `sval-tailnet`, runs a `tsnet` node and serves MCP's Streamable HTTP. It checks each caller with `WhoIs` and relays each MCP session to its own `sval-mcp --tailnet`. That shim connects as the one "Tailscale access" pairing, an agent record marked `unattended`, whose policy holds the host's rules. Sval refuses wherever it would otherwise ask.

**Tech Stack:** Go (`tailscale.com/tsnet`, build tag `ts_omit_logtail`), Rust (`tools/sval-mcp`), privileged JS modules (`chrome/browser/components/sval/`), xpcshell and browser-chrome tests, `go test`, `cargo test`.

**Spec:** `docs/superpowers/specs/2026-12-03-tailnet-agents-design.md`

SV below means `chrome/browser/components/sval/`.

## Global Constraints

- The helper never links into Gecko. Sval talks to it through files in `<profile>/sval-agents/tailnet/` (0700) and by starting it.
- `sval-tailnet` is always built with `-tags ts_omit_logtail`. `log.tailscale.com` is never contacted.
- The listener path is `/mcp` on port 443 of the node's `*.ts.net` name, served with `ListenTLS`.
- Node hostname: `sval-<device>`, where `<device>` is the host's name lowercased, with anything outside `[a-z0-9-]` dropped.
- The secret file is mode 0600. An auth key is read from a file and deleted once the node is enrolled.
- Every new file carries the AGPL SPDX line and `Copyright 2026 Ellm Tree, Inc.`.
- UI strings follow `docs/writing-style.md`. Each popup goes through `SvalDialogBox`, and its test checks it stays inside a small window.
- Rule 10: log calls never interpolate a login, device name, tag, URL or secret. Ids, counts and error names only.
- The default rules: owner-only callers, an isolated Workspace, no allowed sites, writes never, files/console/apps/local network refused, site tools off.

## Review Focus

1. **A local process forges a tailnet caller.** It must get nothing without the Tailscale access secret. Test: a `caller` field on a connection paired as an ordinary agent is ignored, and an unpaired `caller` connection is refused (Task 3).
2. **A tagged device when only the owner is allowed.** It must be refused. Test: `TestMatchTaggedNotOwner` (Task 6).
3. **An agent asks for a local-network address or the camera.** It must be refused at once, never left waiting. Tests: `test_unattended_local_place_refused` (Task 2), `browser_sval_tailnet_device_prompts.js` (Task 2).
4. **Two MCP sessions from one device at once.** Each needs its own `sval-mcp` and Workspace. Test: `TestTwoSessionsTwoShims` (Task 7).
5. **Turning the setting off mid-session.** The node leaves the tailnet and open sessions end. Test: `browser_sval_tailnet_settings.js` "off ends sessions" (Task 9).

---

### Task 1: Unattended pairings in the store

**Files:**
- Modify: `SV/SvalAgentStore.sys.mjs`
- Test: `SV/test/xpcshell/test_sval_agent_store.js`

**Interfaces:**
- Produces:
  - `store.pairUnattended({label: string, isolated: boolean, policy: object}) -> Promise<{agentId: string, secret: string}>`: one write.
  - Record field `unattended: true`.
  - `store.isUnattended(agentId) -> boolean`.
  - `store.unattendedAgent() -> {agentId}|null`: at most one exists. Pairing a second replaces the first in the same write.
  - Workspace records gain an optional `caller: {login: string, device: string, tags: string[], client: string}`.

- [ ] **Step 1:** Write the failing tests:
  - `test_pair_unattended_writes_one_record`: the policy is stored as given, `isUnattended` is true, and `verify(agentId, secret)` succeeds.
  - `test_pair_unattended_replaces_previous`: the old id fails `verify`, and its workspaces are kept under the new record.
  - `test_workspace_keeps_caller`
- [ ] **Step 2:** Run `./scripts/test.sh browser/components/sval/test/xpcshell/test_sval_agent_store.js`. Expect FAIL.
- [ ] **Step 3:** Implement. `FILE_VERSION` stays at 1 (no users, no migration).
- [ ] **Step 4:** Re-run the tests. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Keep an unattended pairing for Tailscale access`.

### Task 2: Refuse where Sval would ask an unattended agent

**Files:**
- Modify: `SV/SvalAgentPermissions.sys.mjs` (`createAsker.decision`), `SV/SvalAgentWrites.sys.mjs` (the ActionWindow hold, `askAboutWrites`), `SV/SvalAgentGate.sys.mjs` (`decideApp`), `SV/SvalAgentErrors.sys.mjs`
- Modify: `patches/agent-tab-device-prompts.patch`. Follow the patch workflow, and regenerate with `make-patch.sh`.
- Test: `SV/test/xpcshell/test_sval_agent_gate.js`, `SV/test/browser/browser_sval_tailnet_device_prompts.js`

**Interfaces:**
- Consumes: `store.isUnattended(agentId)` (Task 1).
- Produces:
  - `decision()` returns `"deny"` wherever the policy says `"ask"` and the agent is unattended.
  - Refusals carry `policy_denied` with `{reason: "host_rules"}`. The message is "This host's rules for agents on its tailnet don't allow this."
  - Writes held for an unattended agent resolve `{writes: "denied"}` at once.
  - The device prompts deny without showing, for a tab whose Workspace belongs to an unattended agent.

- [ ] **Step 1:** Write the failing tests:
  - `test_unattended_ask_becomes_refusal`, one case each for SITE, DOWNLOADS, UPLOADS, CONSOLE, APP and SITE_TOOL_CALL. Each asserts `reason: "host_rules"`, and that `ask` was never called (a stub that throws).
  - `test_unattended_local_place_refused`: a `192.168.1.7` site with no rule is refused, never asked.
  - `test_unattended_writes_denied_without_alert`
  - `browser_sval_tailnet_device_prompts.js`: `getUserMedia` and geolocation in an unattended agent's tab reject, and no prompt appears.
- [ ] **Step 2:** Run them. Expect FAIL.
- [ ] **Step 3:** Implement. Put the check in `decision` alone, so every `permit` path inherits it. The write gate and `decideApp` call the same `store.isUnattended`. The patch marks the tab: `browsingContext.top.svalAgentUnattended`, set where `svalAgentTab` is set.
- [ ] **Step 4:** Run them. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Refuse what an unattended agent's rules don't allow`.

### Task 3: The handshake's `caller`

**Files:**
- Modify: `SV/SvalAgents.sys.mjs` (`#handshake`), `SV/SvalAgentSession.sys.mjs` (`callerFrom`, workspace creation and labels)
- Test: `SV/test/xpcshell/test_sval_agents_listener.js`, `SV/test/xpcshell/test_sval_agent_session.js`

**Interfaces:**
- Consumes: Task 1's `caller` on workspace records.
- Produces: `callerFrom(frame) -> {login, device, tags, client}|null` in SvalAgentSession.
  - It returns a value only when the verified agent `isUnattended`, and is ignored otherwise.
  - Each string is capped at 256 characters, and `tags` holds at most 32 entries, each matching `/^tag:[a-z0-9-]+$/`.
  - The Workspace label is `"<client> on <device>"`.
  - An unattended pairing never reaches `#pair`. A `pair: true` hello carrying `caller` is refused `unknown_agent`.

- [ ] **Step 1:** Write the failing tests:
  - `test_caller_ignored_for_attended_agent`
  - `test_caller_labels_workspace`
  - `test_caller_without_secret_refused`
  - `test_caller_fields_capped`
- [ ] **Step 2:** Run them. Expect FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run them. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Name each tailnet session's app and device`.

### Task 4: `sval-mcp --tailnet`

**Files:**
- Modify: `tools/sval-mcp/src/main.rs` (`parse_args`, `Command`), `tools/sval-mcp/src/bridge.rs` (`connect`, `session_frame`)
- Test: `tools/sval-mcp/tests/bridge.rs`

**Interfaces:**
- Produces:
  - `Command::Serve { profile: Option<PathBuf>, tailnet: Option<Caller> }`, with `struct Caller { login, device, tags: Vec<String>, client }`.
  - It reads `--tailnet <json>` from argv, and the helper passes it.
  - In tailnet mode the account is `account_for(profile, "tailnet")`. It never sends `pair: true`. With no stored secret, or on `unknown_agent`, it answers each MCP request with the error `tailnet_off` and stays up.
  - `session_frame` adds `"caller": {...}`.

- [ ] **Step 1:** Write the failing tests:
  - `tailnet_mode_sends_caller_with_stored_secret`
  - `tailnet_mode_never_pairs`
  - `tailnet_mode_answers_tailnet_off_without_secret`
  - `parse_args_reads_tailnet_caller`
- [ ] **Step 2:** Run `cd tools/sval-mcp && cargo test`. Expect FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `cargo test`. Expect PASS.
- [ ] **Step 5:** Commit with `feat(sval-mcp): Pass tailnet sessions to Sval as Tailscale access`.

### Task 5: Turning Tailscale access on in Sval

**Files:**
- Create: `SV/SvalTailnet.sys.mjs` and add it to the jar/`MOZ_SRC_FILES`, with a full rebuild before its tests.
- Test: `SV/test/xpcshell/test_sval_tailnet.js`

**Interfaces:**
- Consumes: `store.pairUnattended` (Task 1), the `sval-mcp` secret file format (`secrets.rs` `FileStore`: `secret-<sha256(account)[..32]>.json`, `{agent_id, secret}`).
- Produces:
  - `SvalTailnet.turnOn({rules, allowed, authKeyFile?}) -> Promise<void>`. It takes these steps:
    1. Pairs unattended.
    2. Writes the secret file for account `[profile, "tailnet"]`.
    3. Writes `tailnet/config.json` = `{hostname, allowed, profile}`.
    4. Copies any auth key to `tailnet/authkey` (0600).
    5. Installs the login item (Task 8) and starts the helper.
  - `SvalTailnet.turnOff()` stops the helper, removes the login item and the secret file, and unpairs. Workspaces follow the existing unpair choice.
  - `SvalTailnet.status() -> {state: "off"|"starting"|"needs_login"|"running"|"failed", authURL?, dnsName?}`, read from `tailnet/status.json`, which the helper writes.
  - `SvalTailnet.setRules(rules)` and `setAllowed(allowed)` each make one store write or file write. The helper rereads `config.json` on change.
  - Shapes:
    - `allowed`: `[{kind: "owner"} | {kind: "device", name} | {kind: "tag", tag} | {kind: "user", login}]`
    - `rules`: `{isolated, sites: "listed"|"all", siteList: string[], writes: "listed"|"never", downloads, uploads, console, apps, localNetwork: boolean, pageTools: "on"|"off"}`
  - `policyFromRules(rules) -> policy` maps onto `DEFAULT_POLICY`'s shape:
    - `default: "blocked"` or `"full"`/`"read-only"`
    - listed sites at `"full"` or `"read-only"`
    - files, console and apps as `"allow"`/`"deny"` defaults

- [ ] **Step 1:** Write the failing tests:
  - `test_turn_on_writes_secret_the_shim_reads`: match the Rust hash with a fixed vector, added to `scripts/check-agent-wire.py`'s `SHARED` as the secret file name for account `["/p","tailnet"]`.
  - `test_policy_from_default_rules`: the result equals the defaults in Global Constraints.
  - `test_turn_off_removes_secret_and_pairing`
  - `test_set_allowed_rewrites_config_once`
- [ ] **Step 2:** Run them. Expect FAIL.
- [ ] **Step 3:** Implement. Start the helper with `Subprocess` from beside `XREExeF`, as `SvalSharedFolder` finds `sval-folder`.
- [ ] **Step 4:** Run them. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Turn Tailscale access on and off`.

### Task 6: `sval-tailnet`: node, config and caller matching

**Files:**
- Create: `tools/sval-tailnet/go.mod`, `main.go`, `config.go`, `match.go`, `status.go`, and `match_test.go`, `config_test.go`.
- Pin `tailscale.com` to the latest release, and record the version in `go.mod` only.

**Interfaces:**
- Produces:
  - `sval-tailnet --profile <dir>` reads `<dir>/sval-agents/tailnet/config.json`.
  - `func Match(allowed []Entry, who *apitype.WhoIsResponse, owner tailcfg.UserID) bool`:
    - `owner` matches an untagged node whose `Node.User == owner`.
    - `device` matches `Node.ComputedName`.
    - `tag` matches any entry of `Node.Tags`.
    - `user` matches `UserProfile.LoginName`.
  - The owner is the user who logged the node in, from `LocalClient().Status()`'s `Self.UserID`.
  - `status.json` holds `{state, authURL, dnsName}`. The auth URL comes from the IPN bus `BrowseToURL`, via `LocalClient().WatchIPNBus`.
  - `tsnet.Server{Dir: <profile>/sval-agents/tailnet/state, Hostname, AuthKey: <authkey file>}`. The auth key file is deleted once `Up` succeeds.

- [ ] **Step 1:** Write the failing tests:
  - `TestMatchOwner`
  - `TestMatchTaggedNotOwner`
  - `TestMatchTag`
  - `TestMatchDevice`
  - `TestMatchUser`
  - `TestMatchEmptyAllowsNobody`
  - `TestConfigRejectsUnknownKind`
- [ ] **Step 2:** Run `cd tools/sval-tailnet && go test ./...`. Expect FAIL.
- [ ] **Step 3:** Implement. Before relying on them, check `tailcfg.Node` and `ipn.Notify.BrowseToURL` against the pinned module source. Settle the spec §9 open item (which `UserProfile` a shared-in node reports) from that source, and record the answer in the spec.
- [ ] **Step 4:** Run `go test ./...` and `go vet -tags ts_omit_logtail ./...`. Expect PASS.
- [ ] **Step 5:** Commit with `feat(sval-tailnet): Match tailnet callers against the allowed list`.

### Task 7: `sval-tailnet`: the Streamable HTTP relay

**Files:**
- Create: `tools/sval-tailnet/relay.go`, `relay_test.go`

**Interfaces:**
- Consumes: `Match` (Task 6), `sval-mcp --tailnet <json>` (Task 4).
- Produces: `func NewRelay(shim string, profile string, whois WhoIsFunc, allowed func() []Entry) http.Handler`.
  - `POST /mcp` with `initialize` and no `Mcp-Session-Id`: calls `whois` and `Match`. It answers 403 on no match. Otherwise it starts `sval-mcp --profile <p> --tailnet <caller json>` (`client` from `params.clientInfo.name`), mints a random 128-bit session id, writes the request to the shim's stdin, and answers with an SSE stream until the response with that id.
  - `POST` with a known session: the same as above, without a new shim. A notification gets 202. An unknown session gets 404.
  - `GET /mcp` gets 405. `DELETE /mcp` ends the shim.
  - Every request re-checks `Match` against the current `allowed`, so taking a device off the list ends its sessions.

- [ ] **Step 1:** Write the failing tests against a fake shim, a small Go test binary that echoes JSON-RPC:
  - `TestInitializeStartsShim`
  - `TestRefusedCallerGets403`
  - `TestTwoSessionsTwoShims`
  - `TestNotificationGets202`
  - `TestDeleteEndsShim`
  - `TestRemovedDeviceLosesSession`
- [ ] **Step 2:** Run `go test ./...`. Expect FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run `go test ./...`. Expect PASS.
- [ ] **Step 5:** Commit with `feat(sval-tailnet): Serve each MCP session through its own sval-mcp`.

### Task 8: Login item

**Files:**
- Create: `SV/SvalLoginItem.sys.mjs`
- Test: `SV/test/xpcshell/test_sval_login_item.js`

**Interfaces:**
- Produces: `SvalLoginItem.install({program, args})`, `SvalLoginItem.remove()` and `SvalLoginItem.installed() -> boolean`. Each platform uses:
  - **macOS:** `~/Library/LaunchAgents/app.sval.tailnet.plist`, `RunAtLoad`, `KeepAlive`, loaded with `launchctl bootstrap gui/<uid>`.
  - **Windows:** HKCU `Software\Microsoft\Windows\CurrentVersion\Run`, value `SvalTailnet`.
  - **Linux:** `~/.config/systemd/user/sval-tailnet.service`, enabled with `systemctl --user enable --now`. Before writing the platform code, look up each mechanism's current documented form and whether it needs a user approval step (macOS Ventura's background items notice).

- [ ] **Step 1:** Write the failing tests against a temp home directory (override the platform dirs with `Services.dirsvc` keys):
  - `test_install_writes_platform_entry`
  - `test_remove_leaves_nothing`
- [ ] **Step 2:** Run them. Expect FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run them. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Keep Tailscale access running after Sval quits`. This task needs `full-ci`.

### Task 9: Settings › Agents › Tailscale

**Files:**
- Modify: `SV/settings-panes.html` (a `sval-agents-tailnet` section), `SV/settings-agents.js`
- Create: `SV/settings-agents-tailnet.js`
- Test: `SV/test/browser/browser_sval_tailnet_settings.js`

**Interfaces:**
- Consumes: `SvalTailnet` (Task 5), `store.agents()` workspace `caller`s (Tasks 1 and 3).
- Produces the UI the spec §6 describes:
  - **The switch.** Turning it on opens one `SvalDialogBox` holding the sign-in, the allowed list and the rules, each with the defaults from Global Constraints. The modal states what every site, sign-ins and sending allow together. It warns beside tag and user entries, in the spec's §4 wording.
  - **The address** with a Copy button, and a config line per app:
    - Claude Code: `claude mcp add --transport http sval <url>`
    - Cursor and Codex: their JSON/TOML forms, looked up in their docs at build time
    - stdio-only clients: `npx mcp-remote <url>`
  - **One row per `"<client> on <device>"`.** Each row offers Stop and Delete Workspaces.
  - **Turning the switch off** calls `turnOff()`.

- [ ] **Step 1:** Write the failing tests:
  - "on opens the modal with defaults"
  - "the modal stays inside a small window"
  - "a tag entry shows its warning"
  - "rows group workspaces by app and device"
  - "off ends sessions": stub the helper and assert `turnOff` stops it
- [ ] **Step 2:** Run `./scripts/test.sh browser/components/sval/test/browser/browser_sval_tailnet_settings.js`. Expect FAIL.
- [ ] **Step 3:** Implement. Run the `prose-reviewer` agent on every new string, and fix what it finds.
- [ ] **Step 4:** Run the tests. Expect PASS.
- [ ] **Step 5:** Commit with `feat(agents): Set up Tailscale access in Settings`.

### Task 10: Build, package, licences, network list, docs

**Files:**
- Modify:
  - `scripts/stage-program.py`: add a Go branch for `sval-tailnet`, mapping `RUST_TARGET` to `GOOS`/`GOARCH`, with `CGO_ENABLED=0`, `-tags ts_omit_logtail` and `-trimpath`.
  - `scripts/check-package.sh` (the program loop)
  - `scripts/build.sh` (stage beside `sval-folder`)
  - `ci.yml`: a `sval-tailnet` job running `go test ./...`, plus the gate's `needs`
  - `nightly.yml`
  - `scripts/generate-app-license.py`: Go module notices, from `go list -m -json all` and each module's LICENSE
  - `scripts/network-contact/allowed-hosts.txt`
  - `docs/features.md` (Agents)
  - `tools/sval-mcp/CLAUDE.md` (the tailnet mode)
- Create: `patches/package-sval-tailnet.patch` (manifest entry, as in `package-sval-folder.patch`), added to `patches/series`. Create `scripts/stage-sval-tailnet.sh` and `tools/sval-tailnet/CLAUDE.md`.

**Interfaces:**
- `allowed-hosts.txt` gains `opt-in` lines with the reason "Tailscale access, once the user turns it on":
  - `controlplane.tailscale.com`
  - `login.tailscale.com`
  - `derpN-all.tailscale.com`, N 1 to 28. Check whether the test takes a pattern first, and otherwise list each.
  - `acme-v02.api.letsencrypt.org`

- [ ] **Step 1:** Run `scripts/check-package.sh` locally on macOS. Expect FAIL until `sval-tailnet` is staged.
- [ ] **Step 2:** Implement the staging, the manifest patch and the CI job. Prove `./scripts/apply-patches.sh` applies from pristine.
- [ ] **Step 3:** Run `scripts/check-package.sh` again. Expect PASS. Run `strings dist/bin/sval-tailnet | grep -c log.tailscale.com`. Expect `0`, proving the tag held.
- [ ] **Step 4:** Run `python3 -I scripts/generate-app-license.py`, `./scripts/lint.sh` and `scripts/network-contact-test.sh` with `SVAL_NETWORK_ALL_SWITCHES`. Expect PASS.
- [ ] **Step 5:** Update `docs/features.md` with one Agents bullet, prose-reviewed. Commit with `build(sval-tailnet): Package the Tailscale helper with Sval`. This task needs `full-ci`.

### Task 11: End to end on two real machines

Not a CI test. It runs by hand.

- [ ] **Step 1:** Run a packaged build on this Mac, and turn on Tailscale access with the defaults plus one allowed site.
- [ ] **Step 2:** From another tailnet machine, add the server with `claude mcp add --transport http`. Confirm `set_task` opens a Workspace labelled "Claude Code on <device>", an allowed site loads, and an unlisted site fails with `host_rules`.
- [ ] **Step 3:** Repeat Step 2 through `npx mcp-remote` from a stdio-only client.
- [ ] **Step 4:** Quit Sval, call a tool, and confirm the helper starts Sval. Reboot, and confirm the address answers.
- [ ] **Step 5:** Record the result in the pull request body.
