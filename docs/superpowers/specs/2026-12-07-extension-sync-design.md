# Extension sync

**Status:** Built. Decision 3081.
**Date:** 2026-12-07
**Author:** John Postlethwait
**Builds on:** `2026-10-07-settings-sync-design.md` (§4.1 extra documents,
§4.4 settings with an entry each), decision 0133 (a device holding the key
is not trusted to weaken another).

## 1. What this is

The extensions a user installs follow them to every device that shares their
folder, as an offer: each other device lists them in Settings › Extensions
with an Add button, and says once on the extensions button that they are
there. On and off follow between devices that have the extension, and an
extension's own `storage.sync` data syncs, merged by Gecko's own store.

**Success looks like:** a user installs uBlock Origin on their laptop and
turns it off for a while. Their desktop's extensions button shows a notice;
Show Extensions opens Settings at "On your other devices"; Add shows
Firefox's permission prompt for uBlock Origin; once accepted, it installs
off, and the filters the extension keeps in `storage.sync` arrive with it.

## 2. Decisions and the reasons for them

| Decision | Reason |
|---|---|
| **Which extensions the user has is a synced branch, one pref per extension** (`browser.sval.extensions.installed.<id>`). | A list-shaped setting is a branch (settings-sync spec §4.4). Two devices that add different extensions both keep theirs, and a removal is a reset that stands. |
| **What qualifies is Firefox Sync's `isAddonSyncable`**, with its repository check made on the add-on's own `sourceURI`. | Mozilla decided which add-ons are a user's to carry. Sval sets `extensions.getAddons.cache.enabled` false, so the AddonRepository has no record to check; the add-on's `sourceURI` is the same fact, checked as `isSourceURITrusted` checks it. |
| **Themes sync as extensions do**, and the theme that is on follows as an extension's on/off does. | Firefox Sync carries both types (`AddonsStore._syncableTypes`). Turning a theme on turns the one that was on off, so each device ends on the same theme. A theme keeps no `storage.sync` data, so removing one from all devices deletes no settings and the question says none. |
| **A synced extension is offered and never installs itself.** Add installs through Firefox's permission prompt. | Decision 3081: any device holding the key writes entries, and an extension reaches every site. |
| **A device writes entries for the extensions it already has once, then only when an install finishes.** | A device that keeps an extension another device removed must not bring its entry back at its next launch. |
| **On/off follows an entry only for an extension that syncs.** | A sideloaded or policy-installed extension with the same id is not the user's synced extension, and another device must not switch it off. |
| **`storage.sync` data is a third document, `extension-storage`, one node per key of each extension**, carried by the same pass and key as settings (settings-sync spec §4.1). | Each node merges by its own timestamp, so changes to different keys on two devices both survive, as two settings do. One node per extension loses the earlier of two concurrent changes: the folder has no server to refuse an upload made before the newer record was read. |
| **Gecko's bridged engine does every merge**, driven as `BridgedEngine` drives it. | It already holds the data, merges it three ways against its mirror, and records what changed for `storage.onChanged` (CONTRIBUTING rule 12). |
| **Removing a synced extension while another device syncs asks where: this device only, or all devices.** This device only keeps the entry and the extension's `storage.sync` data on the others; all devices clears the entry, and each device with the extension removes it. | A user removing an extension on one computer may mean that computer alone, or every computer, and only the user knows which. A removal Sval doesn't start, such as `management.uninstallSelf`, is this device's alone. |
| **The notice is a line in the extensions panel's notices** (`SvalAppNotices.showNotice`). | It is the panel's mechanism for Sval's own notices: the bar, the button's badge and the buttons that answer it. |

### 2.1 Rejected approaches

- **Installing a synced extension automatically**, as Firefox Sync does
  (decision 3081).
- **Installing with Sval's own prompt or none.** The entry's name is another
  device's word. Firefox's prompt shows what actually downloaded.

## 3. Which extensions you have

`SvalExtensionSync.sys.mjs`, one instance per process, started by
`SvalSession` after settings sync.

- **An entry** is `browser.sval.extensions.installed.<id>`, a string pref
  holding `{id, type, name, enabled}` as JSON. `id` repeats the pref's
  suffix and must match it, and `type` is `extension` or `theme`.
  addons.mozilla.org's latest-release address,
  `/firefox/downloads/latest/<id>/latest.xpi`, takes an add-on's id as well
  as its slug, so the id is all another device needs to fetch it.
- **Qualifies:** type `extension` or `theme`, Firefox Sync's
  `_syncableTypes`, `SCOPE_PROFILE`, `isSyncable`, not
  `foreignInstall`, not installed by enterprise policy
  (`installTelemetryInfo.source`), and a `sourceURI` that is https on
  `addons.mozilla.org`.
- **Writes:** once per profile (recorded in `SvalLocalSettings` as
  `sval.extensions.installed`, beside settings sync's own seeds),
  an entry for each qualifying extension that lacks one. After that,
  `onInstallEnded` writes one for a new qualifying extension, and for an
  update only where the entry still stands. A fresh install writes
  `enabled: true`. Turning an extension on or off rewrites its entry when
  one stands. An uninstall leaves the entry alone (§6).
- **Follows:** a change to an entry turns this device's copy on or off to
  match, when the copy qualifies and its permissions allow it.
- **Settings sync** carries the branch like any other (settings-sync spec
  §4.4).

## 4. Offering them

- **Settings › Extensions › On your other devices** lists the entries no
  installed add-on answers, by name, each with Add. The section is hidden
  while the list is empty. `#extensions-otherDevices` opens Settings at it.
- **Add** fetches the latest release from addons.mozilla.org and installs it
  through `AddonManager.installAddonFromAOMWithOptions`, as Install from
  file does. Firefox's permission prompt names the extension and its
  permissions from the downloaded file. A file whose id is another add-on's
  is cancelled before the prompt. Declined, nothing installs and the row
  stays. A failed download says so in the section's status line.
- **The notice** shows on the extensions button while an entry lacks an
  add-on here, with Show Extensions and Don't Show Again. It names
  extensions, themes, or both, by the entries missing, and says Show Themes
  when only themes are. Either answer
  takes it away. Show Extensions opens Settings at the section, and the
  notice returns only for an extension it has not been shown for. Don't
  Show Again sets `browser.sval.extensions.otherDevicesNotice.off`, which is
  device-local and never reset.

## 5. `storage.sync` data

`SvalExtensionStorageSync.sys.mjs`, one instance per process.

- **The document** `extension-storage` is opened with this device's own file
  (`openDocument`), so a pass's report names only what other devices
  brought. It is in `SvalFolderUpkeep`'s list of published documents.
- **Nodes** are settings keyed by a JSON array: `[extId]` holds `{guid}`,
  the id of the extension's record in the bridge's mirror, written once by
  the first device to upload it; `[extId, key]` holds `{v: value}`, or no
  value for a removed key.
- **An exchange** runs after a pass that brought in a change, after a
  `storage.sync` change here (`ext.storage.sync-changed`,
  `extension-storage-sync-changed.patch`), and once at start. It runs
  `syncStarted`, `storeIncoming` with one record per extension the pass
  changed, built from all of that extension's nodes, `apply`, then writes
  the keys whose values differ from the document's as one batch, then
  `setUploaded`, then `getSyncedChanges` into `storage.onChanged`
  (`ExtensionStorageEngineBridge._notifyPendingChanges`), then
  `syncFinished`. A deletion of a record removes all of its extension's
  keys.
- **Only what a pass brought in is stored.** The bridge takes what it is
  handed as another device's news; a record handed again after a local
  `clear()` would bring the cleared data back. A failed exchange offers its
  nodes again at the next pass.
- **A session's first exchange stores every record.** The store may lack
  what the document holds: a pass that landed before the last quit and was
  never exchanged, or a store Gecko made again after finding its file
  damaged. An upload from such a store writes the keys it lacks as removed,
  on every device. So the first exchange asks the bridge what it has to
  upload, with nothing stored, and then stores the record of every
  extension but those the answer deletes, which were cleared here. A record
  the store has seen merges against the store's own copy and changes
  nothing.
- **An extension removed from this device alone keeps its data.** Firefox
  clears an extension's `storage.sync` as it uninstalls
  (`clearOnUninstall`). While the extension's entry stands and no add-on
  here answers it, every exchange hands the bridge the document's record
  for it, which the bridge takes over this device's cleared copy, and
  uploads nothing of it. Once the entry is cleared, the clear goes out and
  every device deletes the data.
- **Only an extension that syncs takes part** (§3's `isSyncable`). An
  extension installed here that doesn't, such as a sideloaded or
  policy-installed one sharing an id, neither takes another device's
  records nor uploads its own: any device holding the key writes the
  document. Records for an extension not installed here are held for when
  it is added.
- **`storage.local` stays on the device.**

## 6. Removing

- **The question** comes from `SvalExtensionSync.removeAsking`, for an
  extension that syncs while another computer syncs
  (`SvalDeviceNames.otherComputers()`: a device that hasn't said it is a
  phone or a tablet, since neither runs desktop extensions): one Sval dialog (`openSvalDialog`, state
  `remove-extension-where`) with Remove from This Device, Remove from All
  Devices and Cancel. With no other device, or for an extension that
  doesn't sync, removal asks as it always has.
- **Every way Sval removes an extension asks it:** Settings › Extensions'
  Remove, `BrowserAddonUI.removeAddon` for the extensions menu and an
  extension button's menu (`extension-remove-asks-where.patch`), addons.mozilla.org's Remove
  through `AddonManager.webAPI.addonUninstall` (`amo-remove-asks-where.patch`;
  Cancel answers the page that nothing was removed), and the Remove of
  Sval's extension notices. about:addons' own Remove is out of reach, since
  every extension view of about:addons opens in Settings
  (`SvalAddonsNav`). An extension's own `management.uninstall` or
  `uninstallSelf` is a removal Sval doesn't start, and is this device's
  alone.
- **This device only** uninstalls here and leaves the entry, so the other
  devices keep the extension and this device lists it under "On your other
  devices".
- **All devices** clears the entry, then uninstalls here. A device whose
  entry is cleared by sync uninstalls its copy when the copy qualifies
  (§3) and may be uninstalled. A sideloaded or policy-installed extension
  with the same id stays.

## 7. Failure handling

| Situation | Behaviour |
|---|---|
| An entry another build wrote in a shape this one doesn't read | Left out of the list and the notice; the pref stays. |
| Add fails to download or install | The status line says so; the row stays. |
| An exchange fails | Logged by error name; the store's change counters keep this device's changes, and the pass's nodes are offered again. |
| An extension's `onChanged` listener throws | Logged; the other extensions are still told. |

**Nothing logs an extension's id, its name or its data.**

## 8. Testing

- xpcshell `test_sval_extension_sync.js`: the branch is synced; what
  qualifies; what an entry holds; the first start's entries; a removed
  entry not coming back; install, update and removal; on/off both ways;
  a sideloaded extension never switched; the list of what is missing; an
  entry and its removal reaching another device; removing from this device
  or from every device, across two devices; a cleared entry removing only
  an extension that syncs.
- xpcshell `test_sval_extension_storage_sync.js`: two devices on one folder,
  each with its own Rust store: a value arriving with `storage.onChanged`;
  changes to different keys on two devices merging; a removed key and a
  cleared extension reaching the other device; a local clear standing; a
  device started again with a store made again, or after a pass it never
  exchanged, keeping what the others hold, and a clear made before the
  restart still clearing; an
  extension removed from one device keeping its data on the other, and
  removed from every device losing it.
- browser-chrome `browser_sval_extension_sync.js`: Add installs through the
  permission prompt, a declined prompt installs nothing, the notice and its
  badge, Show Extensions opening the section, and Don't Show Again.
- browser-chrome `browser_sval_extension_remove_where.js`: the question's
  three answers from Settings, the extensions menu asking too, and one
  device removing as before.

## 9. Out of scope

- Extensions from anywhere but addons.mozilla.org.
- `storage.local`, and an extension's IndexedDB.
