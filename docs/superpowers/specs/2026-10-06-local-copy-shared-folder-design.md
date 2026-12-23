# Sval — A local copy, and a shared folder that comes and goes

**Status:** Built.
**Date:** 2026-10-06
**Author:** John Postlethwait

---

## 1. What this is

Sval keeps this device's copy of the workspaces in the profile, always, and works
from it (decision 0030). The folder the user chooses for sync is only where
devices exchange changes. Sval assumes that folder is volatile: an SMB or NFS
share that drops, an iCloud folder whose files were evicted, a USB drive that is
unplugged. Not reaching it is an expected state, and Sval treats it as one.

**Success looks like:** with the shared folder unplugged, Sval launches with every
workspace and tab, edits and quits without losing anything, and says the folder
is missing and when it last synced. When the folder returns, the devices
converge with nobody pressing anything.

## 2. Rejected approaches

- **Engine-level local and remote roots.** A `StorageProvider` with two locations
  inside `sval-core`. Rejected because the browser-run two-pass approach needs no
  engine change and gets the same behaviour.
- **Mirroring the whole shared folder into the profile.** Rejected per the "one
  file is enough" rule (§3).

## 3. Rules

- **This device's file always lives in the profile.** Same encrypted format,
  same layout (`sval/ws/<hashed>/<deviceId>.json`), under
  `PathUtils.profileDir`. The profile is per-user, writable, and already holds
  Sval's identity and settings. The application directory is read-only once
  installed, shared by every OS user, and replaced on update.
- **One file is enough.** The profile holds only this device's own file. Each
  device's file carries the whole merged tree (main spec §6.2), so it alone
  restores every workspace and tab.
- **The browser runs two passes; the engine has one location per call.** `sync`
  judges what to write against the own file in whatever snapshot it is handed,
  and treats a stale copy of its own file correctly
  (`sync::tests::a_device_restored_from_backup_recovers_its_own_offline_writes`).
  Two locations in the engine would change a contract iOS and Android inherit.
- **The browser process never touches the shared folder. A helper process does**
  (decision 0031). Firefox runs every `IOUtils` call through one serial queue
  per process (`IOUtils::EventQueue`), so one read stuck on a hung NFS mount
  would stall every file operation in the browser. An OS thread stuck in that
  read cannot be interrupted. A separate process can be abandoned, and the
  browser quits without it.
- **The helper is `sval-folder`, a native program beside the browser binary**
  (decision 1437, `2026-10-26-native-shared-folder-helper-design.md`). The
  browser talks to it over its stdin and stdout, and one helper serves the
  browser run until its stdin closes.
- **The helper only moves bytes.** Sval computes the directory (`syncPrefix`)
  and merges; the helper lists, reads and writes files. The document key never
  leaves the browser.
- **The shared step has 20 seconds, runs every 30 seconds, and at most one
  helper is alive** (decisions 0032 and 0033). Local saves are immediate; only
  the exchange with the folder runs on the slower clock.
- **One failed reach is retried within seconds and says nothing. A second
  failure in a row is a neutral notice, and a folder that is not there is one
  from the first step** (decision 0032).
- **A shared folder Sval has used before counts as reachable only if its `sval/`
  directory is there.** An NFS mount point that is not mounted is an empty
  local directory. Without this rule Sval would write into it, report "synced",
  and leave a file hidden under the mount when it returns.
- **Sval never recreates a missing folder on its own; the user does, in one
  click** (decision 0036).

## 4. Design

### 4.1 Two locations

- **Local:** `PathUtils.profileDir`. Always present.
- **Shared:** the folder the user chose, or none: the local settings'
  `sharedFolder`, null for none. With no shared folder, local is the only
  location and there is one pass.

### 4.2 A pass

Every pass, whether the engine's clock runs it after a local change or for
a shared step that fell due, or "Sync now" asks for it:

1. **Local.** Read the profile's own file, merge, and write it if the merged
   shared state differs. Always runs, and runs first, so a local edit is on disk
   before anything touches the network. A background pass returns here, and
   the shared step's result arrives through `addSharedListener` (decision 0034).
2. **Shared, if there is a shared folder, at least 30 seconds have passed
   since the last shared step (or the user pressed "Sync now"), and no helper is
   still busy.** Sval asks the helper, starting one if none is alive. It
   checks the folder (§4.3) and copies every file under this document's
   directory into a private directory in the profile. Sval merges what it read
   inside the worker's queue. If this device's file needs writing, the helper
   writes it to the folder, atomically. The whole step has **20 seconds**.
   If it overruns, or a helper fails, Sval kills the helper without waiting for it
   to die, discards anything it later reports, and marks the folder unreachable.
   A step reads at most 256 MiB from the folder; a folder holding more is too
   large and is not synced (decision 0032).
3. **Local again, only if step 2 changed the document,** so what arrived from
   peers is on disk locally too.

A helper stuck in a hung mount cannot die until the mount answers. It is outside
Sval, so it holds up nothing, and Sval starts no other helper while it is alive.
When the mount returns, the helper exits and the next shared step runs. When the
browser quits, Sval sends any live helper `SIGKILL` and does not wait. The
browser's own shutdown never waits for a child (`toolkit/modules/subprocess/`).

### 4.3 Reachable, unreachable, and first use

- The shared folder is **reachable** when the helper finds its root is a
  directory within the limit and, if Sval has published there before, `sval/`
  exists in it.
- **First use:** when the user chooses a folder, Sval has not published there. The
  first pass that reaches it creates `sval/` and writes this device's file, and
  `SvalLocalSettings` records that this folder has been published to.
- **Unreachable** is any other outcome of step 2: missing root, a root without
  `sval/` after first use, a timeout, a permission error, an I/O error.
- A file Sval cannot decrypt, or one from a newer build, leaves the folder
  reachable. It is reported as a problem with that file.
- **Moved or deleted looks the same as unmounted.** A folder the user moved, or a
  `sval/` deleted here or on another device and synced here, is unreachable by
  these rules. Sval keeps working from the profile and never recreates the folder
  by itself. The way out is in settings (§4.6).
- **Recovery spreads by itself.** Once any device republishes, with "Use this
  folder again" on one device, `sval/` exists again, and every other device
  finds the folder reachable on its next pass with nothing pressed.
- **Deleted device files inside an existing `sval/`** are not an outage. The folder
  is reachable, and each device rewrites its own file on its next pass.

### 4.4 Launch

Decision 0039 holds the rule.

1. The local pass runs first. If the profile copy holds workspaces, the panel
   draws them and restores the tabs at once, online or not. The shared pass
   then runs in the background.
2. If the profile copy holds none and there is a shared folder, as on a fresh
   install pointed at an existing share, Sval creates no workspace until the
   shared folder has answered, and retries silently until it does. Creating
   one without that answer is how two devices end up with two.
3. If the profile copy holds none and there is no shared folder, this is a
   first run, and Sval creates the first workspace.

### 4.5 Choosing and changing the folder

- **Choosing a folder** stores the setting and marks it not yet published to.
  Nothing is moved: the next pass that reaches it publishes there. An empty
  folder receives this device's file; one that holds Sval files merges with it.
- **Choosing "none"** stops syncing. The profile copy carries on. This device's
  file stays in the old folder, where peers keep its last state.
- **Changing from one folder to another** is both of the above.

### 4.6 What the user sees

- **One step that did not reach a folder that is there:** nothing. The next
  step runs 5 seconds later (decision 0032).
- **Two such steps in a row, or one a person waited on (Sync now):** the
  footer's sync indicator shows its offline state: the moon dimmed, labelled
  with how long ago the last sync was, and a tooltip saying Sval can't reach
  the sync folder (`2026-10-21-messages-design.md` §3). It is a state of the
  indicator with no error styling and no `role="alert"`. It clears on the
  first pass that reaches the folder. While the folder is reachable the
  last-synced time is the indicator's tooltip and has no label (decision
  0037).
- **A chosen folder that is not there, or holds no `sval/`:** shown from the
  first step that finds it so, because a retry finds the same until someone
  acts. A path that is not there offers Sync now and Change…, with the last
  sync. A folder without `sval/` offers the two actions below.
- **The last-synced time survives a restart.** It is kept in the profile's
  device-local settings with the folder it is about, and forgotten when the
  profile chooses another folder or none.
- **The indicator leads to settings.** There, the folder section says what Sval
  can see, that it can't find its files in the folder, and offers two actions:
  - **Use this folder again:** creates `sval/` and publishes this device's file,
    treating the folder as first use (§4.3). For a folder that was deleted, or a
    share that is back but empty.
  - **Choose a different folder:** for a folder that was moved. Choosing it is
    first use; Sval merges with whatever copy is already there.
  Neither action is offered while the folder is reachable.
- **"Sync now"** in settings says what happened, including that the shared
  folder is unavailable, because the user asked.
- **Pairing** needs the shared folder at that moment. It waits for a slow folder
  rather than failing, and goes through the helper (decision 0031).
- **Per-file problems** (cannot decrypt, newer build) are reported per file.

### 4.7 A second copy of the own file

The profile's own file is the copy Sval works from, and with no shared folder
it is the only one. A power cut, a failing disk or another program can leave it
holding bytes that do not open.

- **The write is flushed.** The local pass writes to a temp file with
  `flush: true`, then renames, so the bytes are on disk before the file has its
  name. Without the flush, a power cut after the rename can leave the name on a
  file of zeros (`IOUtils::WriteSync` syncs only when asked). The device-local
  settings file, which holds the shared folder's path, is written the same way.
- **The device-local settings file has a second copy too,**
  `sval-local-settings.json.bak`, written after every write of the file, so
  the two hold the same state and nothing removed from one stays in the
  other. A settings file that is missing or does not read is set aside as
  `.corrupt` and read from the copy. Without it the device forgot its shared
  folder, which is asked for once, and stopped syncing with nothing said.
- **Each write is made twice.** The pass writes the same bytes to
  `<device>.json.bak` first, unflushed, and then to the own file. The copy
  ends past the suffix every device file shares, so no pass lists it. The first
  pass of a session that reads the own file writes the copy again if the two
  differ.
- **The copy holds nothing the own file has dropped.** It always holds the
  own file's bytes, so a tab the user closed or a site they forgot is gone
  from it in the same pass. A copy that could not be written is
  removed once the own file has been, so it cannot fall behind. Earlier
  states of the Workspaces are the backups' to keep (§4.8).
- **An own file that does not open at launch** is renamed
  `<device>.json.damaged-<time>`, the time being the pass's, and the second
  copy is written in its place. The pass then runs as usual. The user is told
  nothing.
- **An own file that is missing at launch while its copy is there** is a
  crash between the two writes. The copy is written in its place. Read as a
  first run, the device would begin again with nothing.
- **With no copy that opens, the pass fails** with the reason
  `own_file_damaged` and nothing on disk changes. The panel shows "Sval can't
  open your Workspaces" (`2026-10-21-messages-design.md` §4) and creates no
  Workspace. Going on would show an empty Sval that never saves, because the
  engine writes nothing over an own file it could not read.
- **An own file that stops opening while Sval runs** is behind the document in
  memory. It is set aside the same way and the pass writes a fresh one.
- **A file a newer build wrote** (`schemaTooNew`) is intact. It is never moved
  or replaced, and the device is told to update.

Whether an own file opens is asked of the engine: a pass over that one file
into a fresh document, which reports `refusedWrite`.

### 4.8 Backups of the Workspaces

The second copy covers a file that stops opening. It cannot undo a state that
was saved as written: a merge that removed tabs, or a mistake made by hand.
A backup is an earlier state the user can go back to.

- **A save takes a backup of the file it replaces** when the newest backup is
  more than a day old, or there is none. The check is on the save, so a Sval
  left running for weeks still takes one a day, and a day with no change takes
  none. The file copied is one a pass of the session read or wrote, so a
  backup always opens.
- **Each session keeps one more: the file as it first read it,**
  `<device>.json.session-<time>`, in place of the last session's. A daily
  backup can be a day behind, and this one is the Workspaces as they were
  when Sval opened. The dialog lists it with the others and says which it
  is.
- **Deleting a group or a Workspace with what is inside it takes one more,**
  `<device>.json.delete-<time>`, when the delete is made once its Undo has
  gone. A save runs first, so the backup holds every edit before the delete.
  The profile keeps the newest three of these apart from the daily ones, so
  a day of deletes never pushes out the week's days, and none more than
  seven days old. The dialog lists each one as taken before a delete.
- **A file that holds no Workspace is never backed up,** and a backup that
  holds none is neither listed nor restored. A first run saves before it
  has made a Workspace, and restoring that would leave nothing to show.
- **A backup is `<device>.json.backup-<time>`** beside the own file, sealed
  as the own file is. The name ends past the suffix every device file shares,
  so no pass lists it. Only the Workspaces document has backups. They never
  leave the device.
- **The profile keeps the newest seven, and none more than seven days old.**
  A save that takes a backup deletes the rest, and so does listing them. The
  age bounds how long a closed tab stays in a backup.
- **Restore Workspaces from Backup…** is in the File menu, next to Import
  from Another Browser…. It lists the backups by when each was taken, with how many
  Workspaces and tabs each holds, and restores the one chosen.
- **Restoring puts the tree back as the backup holds it**
  (`Document::revert_to`): every node the backup has, with the backup's
  values, and no other node. Every fact group is stamped at the restore, so
  the backup's values win over each edit made since, and a tab every device
  had dropped is news to each of them and comes back (main spec §5.4). A node
  the backup lacks leaves the tree, which each device reads as a deletion. So
  every synced device follows the restore, with no change to what a file
  holds.
- **The Workspaces as they were are backed up first,** whatever the newest
  backup's age, so restoring that backup undoes the restore. A save runs
  before it, so the backup holds an edit made a moment earlier, and a restore
  whose backup cannot be written is refused with the tree unchanged.
- **"Sval can't open your Workspaces" offers the same** (§4.7,
  `2026-10-21-messages-design.md` §4). No backup is taken first, since no
  copy opens. The damaged own file is renamed
  `<device>.json.damaged-<time>`, the backup is restored into an empty
  document and saved, and Sval restarts, so every window starts from it as at
  any launch.
- **Forget and deleting history delete every backup.** A backup holds the
  tabs of its day, a tab of the forgotten site among them. Forget deletes
  them with the site's archived tabs or its history. Clear Recent History
  and Settings' Clear Data delete them when they clear browsing history,
  whatever the range and whether or not history held a page in it. A page
  deleted from history any other way, heard from Places
  (`SvalBackups.watchHistory`), deletes each backup that holds the page as a
  tab's address or in its trail, fragments aside: Delete Page, a clear on shutdown, a policy,
  another device's clear arriving. A clear of all history deletes every
  backup. A page that expires deletes none, and neither does a page no backup
  holds, such as a download's.
- **What else may hold a forgotten tab goes the same way.** Deleting backups
  for what they hold also deletes the damaged files set aside from this
  device's file of every document (§4.7): the Workspaces, the Archive, each
  week of history and the rest. They are deleted once seven days old in any
  case, when a save backs up the Workspaces. The own
  file on disk may hold a tab closed since its last save, so the tree is
  saved at once, with no backup of the file that save replaces. A crash
  then leaves no file from before the request. If that save fails, nothing
  copies the file until a save replaces it, a restore's own backup and a
  session's included. A request no engine was running to meet stays owed,
  in the pref `browser.sval.backups.owed`: the next request, the next page
  deleted from history, the dialog and the profile's engine before its first
  pass each meet it first, so a backup owed a deleting is never offered and
  does not outlast a restart. A backup is
  written in place, never through a temp file, whose name no listing would
  know. Until then a closed tab stays in the
  backups for their seven days, as an archived tab stays in the Archive for
  its retention.
  Rewriting each backup without the forgotten tabs is rejected: a backup would
  then be a file no pass ever wrote.
- **Restoring a backup under another name, as a copy beside the present
  Workspaces, is rejected.** What a person restoring wants is their
  Workspaces back as they were, and a second set to sort through is not that.

## 5. Components

- **`tools/sval-folder`:** the helper. It checks the folder, reads a
  directory's files or writes files atomically, as each request on its stdin
  says, and answers on its stdout. It never sees the key.
- **`SvalSharedFolder.sys.mjs`:** starts and supervises the helper from
  the browser: the private request directory, the 20-second limit, at most one
  live helper, kill without waiting, `SIGKILL` at quit. Nothing in it calls
  `IOUtils` on a shared-folder path.
- **`SvalSync.worker.mjs`:** the local pass, and a merge entry point that takes a
  snapshot the browser hands it. It never touches the shared folder.
- **`SvalBackups.sys.mjs`:** Restore from Backup…: the dialog that offers the
  backups, and the restore (§4.8). The worker takes, lists, restores and
  deletes the backups.
- **`SvalEngine.sys.mjs`:** carries both locations; `sync()` runs the local pass,
  the shared step through `SvalSharedFolder` on its 30-second clock, and the
  second local pass, and reports whether the shared folder was reached.
- **`patches/package-sval-folder.patch`:** the package carries the helper beside
  the browser binary.
- **`SvalLocalSettings.sys.mjs`:** records whether the chosen folder has been
  published to.
- **`sval-panel.js` and `sval-panel-folder.js`:** the launch order of §4.4, the
  status rules of §4.6, and choosing a folder as a stored choice with no move.
- **`settings.js`:** "Sync now" reports an unavailable folder in words; the
  folder section says what Sval can see and offers "Use this folder again" and
  "Choose a different folder" while the folder is unreachable.
- **`sval-core` (engine):** takes one location per call; the browser runs the
  two passes. `docs/host-contract.md` notes that a host may run one document
  against more than one location.

## 6. Testing

Browser-chrome and xpcshell, all against real folders:

1. **Launch with the shared folder missing** restores every workspace and tab
   from the profile.
2. **Edit offline, quit, relaunch with the folder still missing:** nothing is
   lost.
3. **Edit offline, then the folder returns:** a peer sees the edits with nothing
   pressed.
4. **A shared folder that hangs** does not delay the write to the profile, and
   Sval gives up on it at 20 seconds and starts no second helper while the first
   is alive. A named pipe (`mkfifo`) in place of a peer file blocks the
   helper's read for real. macOS and Linux only; Windows has no `mkfifo`.
   A nightly CI job hangs real NFS and SMB shares.
4a. **Quitting with a stuck helper alive** finishes promptly, and the change made
   just before quitting is in the profile copy at the next launch.
5. **An unmounted NFS mount point**, a used folder whose `sval/` has gone,
   counts as unreachable, and Sval writes nothing into it.
6. **A deleted `sval/` stays unreachable and is not recreated;** "Use this folder
   again" recreates it and publishes; a second device pointed at the same folder
   then finds it reachable on its next pass with nothing pressed.
7. **Deleting one device's file inside `sval/`** shows nothing, and that device's
   file is back after its next pass.
8. **Status timing:** a 30-second outage shows nothing; a 3-minute outage shows
   the neutral notice, without `role="alert"`; reconnecting clears it. Driven by
   an injected clock.
9. **No local copy and an unreachable shared folder:** no workspace is created
   until the folder answers.
10. **Choosing an empty folder** publishes there on the next pass; **choosing one
   that holds a peer's files** merges; **choosing "none"** keeps every workspace.
11. **Two idle devices write nothing** to either location.
12. **A damaged own file** (other bytes, zeros, or empty) opens from its
   second copy at the next launch, and the device saves again. A missing own
   file does the same. What the user deleted before the damage stays deleted.
13. **With no copy that opens,** the pass fails, the files are untouched, no
   Workspace is created and the critical dialog shows.
14. **An own file damaged while Sval runs** is written again from memory, and
   the damaged file is kept beside it.
   **A device-local settings file** that is zeros, empty, cut short or gone
   is read from its second copy, shared folder included, and a folder the
   device stopped using is in neither copy.
15. **Backups:** the save after a first one backs up the file it replaces, saves
   within a day of a backup take none, a device left running takes one a day,
   the two oldest of nine are gone, and one a week old is deleted. A session
   keeps the file it opened, in place of the last session's. A file with no
   Workspace is never backed up.
16. **Restoring a backup** brings back what was deleted since and removes what
   was made since, in an open window and after a restart, and restoring the
   backup the restore took undoes it, an edit no save had reached included. A
   restore that cannot take that backup changes nothing. A second device
   follows (engine tests).
17. **With no copy that opens,** restoring a backup saves again and keeps the
   damaged file. **A backup that does not open** is not offered.
18. **Forget and Clear Recent History** leave no backup.

## 7. Out of scope

- Cloud provider APIs (main spec §6.4).
- Reading iCloud-evicted files in a way that triggers their download.
- Removing this device's file from a folder the user stopped using.
