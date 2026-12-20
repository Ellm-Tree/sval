# Sync on Loro: design

**Status:** Accepted, 2026-12-16.

## The problem

Sval decides two things from wall-clock timestamps: whether a tab missing on
one device was closed there or is new elsewhere, and which of two conflicting
edits wins. Any device whose clock, or whose correction of it, is off breaks
both. A user's Mac published a file stamped four days in the future. Every
other device then dropped that Mac's watermark, so every tab the Mac had ever
touched read as new and came back after each close, silently, until real time
would pass the bad stamp.

**The assumption this design makes permanent:** any device's clock may be off
by any amount, in either direction, at any time. No clock reading decides any
merge.

## The decision

Each synced document becomes a [Loro](https://loro.dev) document. Loro is a
Rust CRDT library: conflicts are ordered by Lamport clocks, deletion is an
operation in its log, and its history can be trimmed. It compiles into
`sval-core` (the engine crate), so the desktop reaches it through the
existing WASM build and the iPhone app through the existing FFI build. No
separate Swift or JavaScript binding is involved.

Devices move to Loro one at a time, whenever each one updates. Devices still on
an older build keep syncing with each other in the old format, and are told to
update.

The trial in `.scratch/loro-spike` (Loro 1.21.1) checked the four behaviours
this design rests on:

1. A tab created under the same Sval UUID on two devices merges into one tab,
   keeping both devices' fields (`LoroMap::ensure_mergeable_map`).
2. A closed tab's UUID stays known after the close, and after trimming
   (`LoroMap::get_last_editor`).
3. Trimming at a version removes a closed tab from every version the document
   can still open.
4. Trimming only to a version every Loro device holds keeps a lagging
   device's edits importable. Trimming past one refuses its edits
   (`ImportUpdatesThatDependsOnOutdatedVersion`).

## The data model

One Loro document per synced document (`workspaces`, `favorites`, `markup`,
`archive`, the history shards, settings), with these root maps:

```
nodes: Map {
  <Sval UUID>: mergeable Map {
    kind:       "tab" | "group" | "workspace" | ...
    content:    { name, url, icon, ... }        one value
    placement:  { parent, order, offset, ... }  one value
    lifecycle:  { pinned, isolated, ... }       one value
    appearance: { color, emoji, label, ... }    one value
    source, agent, device_home                  one value each
    touched:    { at, by }                       one value
    extra:      fields this build doesn't know   kept as written
    used_at:    wall-clock ms                    display only
    native:     true                             set by a local edit after migration
    legacy:     { <group>: [by, at], ... }       old-format stamps, bridge only
    old:<group>:<by>:<at>  true                  marks an old-format stamp
  }
}
doc:             document-level fields
seeds:           { <peer>: <operations> }        the seeds' peers
views:           { <peer>: <old view> }          each moved device's old view
```

- **Tabs keep their Sval UUIDs.** A UUID is the map key, and `ensure_mergeable_map`
  gives the same key the same container on every device. So devices that
  convert or bridge the same tab at the same time never create two tabs.
- **Each group is one value.** It replaces as a whole, as today, so a rename
  and a move on two devices are separate fields and both survive. Two edits to
  one group keep the edit with the higher Lamport clock, with the device as the
  tie-break.
- **The tree stays a parent field with a fractional order.** Loro's movable
  tree assigns its own node ids, which would duplicate tabs that two devices
  create under one UUID. Concurrent moves can therefore still form a cycle, and
  the existing read-path repair (`tree::repair_unreachable_ancestry`) keeps
  handling it.
- **`used_at` is data, never a merge input.** The idle-tab archive reads it. A
  wrong clock there only moves when a tab is archived.
- **`legacy` holds the old-format stamp each group last took from an
  old-format file,** by seed or bridge. Only the migration and the bridge
  read it, with the `old:` marks, `seeds` and `views` (under "Moving one device to Loro" and "The bridge").

## What changes in behaviour

- **A close beats a concurrent edit.** A tab closed on one device stays closed,
  even if another device edited it without having seen the close. Today the
  edit brings it back.
- **Closed tabs never come back because of a clock.** No timestamp takes part.
- **Concurrent edits to one field get a fixed winner.** It is the same on every
  device, and a device's clock cannot make its edits win.

## Files, and the two stores

Sval keeps its two stores (`2026-10-06-local-copy-shared-folder-design.md`).
The profile holds this device's own file and Sval works from it; the shared
folder is where devices exchange files. The pass is unchanged: local, then
shared through `sval-folder`, then local again if peers changed anything. The
helper still only moves bytes, and the own file keeps its flushed write, its
`.bak` copy and its damaged-file handling.

- **Where:** `sval/ws/<hashed document>/<device>.loro`, beside the old
  `<device>.json` files, in the profile and the shared folder alike. Every
  shipped build lists a document's files by the `.json` suffix
  (`store::device_of`), so it never sees a `.loro` file. This build's
  `isDeviceFile` accepts all three kinds, and the hosts read every file it
  accepts. Each host treats the `.loro` file (`loroPath`) as this device's
  own beside the `.json` file: a read that fails stops the pass, a damaged
  one is set aside, and once the profile holds it, it is the file the
  second copy and the backups of the Workspaces are taken of. The backups
  of both are this device's, and Forget deletes both.
- **What:** sealed as today, with format byte 2. Inside: the Loro export (a
  shallow snapshot at the trim version plus everything since), and, in the
  profile copy only, the device's local nodes (`Content::local`), which never
  enter the Loro document.
- **One write per pass,** as today. The pass that migrates writes the
  `.loro` file. A later pass replaces the old `<device>.json` with the stub
  that old builds read as newer (step 6 of the migration), or, for a
  device with no `.json` file in the folder, such as one born in Loro,
  writes the stub there.
- **Importing is idempotent,** so reading a peer's file twice changes nothing.
  The write decision compares the Loro version vector with the one the own
  file held, so an idle device writes nothing.
- **Peer ids:** a random 64-bit number drawn at every start and never stored.
  A profile restored from a backup can then never reuse operation counters
  already in the folder. For Loro's operations this replaces `began_at`
  and `earlier_to`, which the migration and the bridge still read in
  old-format files.

## The host's interface stays

`SvalDocument`, `apply`, every operation in `ops.rs`, the views and the FFI
keep their shape. The host still edits a `Document` and calls `sync`. The
engine turns the edit into Loro operations by comparing the `Document` with
the one it last handed the host (the base, kept in `FileCopies` beside the
document): a group that differs is set, a node that is new is added, a node
that is gone is deleted. A peer's change that arrived since the base is
already in Loro, so a local edit never overwrites it by accident.

- **A group's value includes its `_at` and `_by`,** as plain data. They no
  longer decide anything in a Loro merge. `ops.rs` keeps stamping them, and
  the bridge reads them.
- **`native`** is set on a node by the first local edit after migration, and
  never by a seed or the bridge. No rule reads it, and it goes with the old
  format. A node born in Loro has no `legacy` stamps,
  so the migration's close rule (step 5) never closes it, and no clock can
  make a migration close a tab created on a Loro device.

## Time decides nothing that syncs

No merge reads a time, so a time is never held back or left unknown.

- **Synced times are labels.** "Last touched", "archived at" and the other
  stamps are written with the device's own estimate, today's corrected
  clock, and published at once. A wrong clock can only make a label wrong.
- **Timers never read a synced time.** The idle-tab auto-archive, the
  Archive's expiry and the sweep of idle agent Workspaces each read a private
  record this device keeps and never syncs: the timer time at which it
  last saw each item change. An item it learns of from another
  device is recorded when it arrives, so a late arrival only delays. An
  item's entry goes at the first pass that no longer holds the item,
  with timer time or without, and a backup's goes with the backup, so Forget and
  Clear Recent History leave no record of what they delete.
- **Timer time:** on the desktop, the corrected clock that stamps labels
  (main spec §5.3), once Remote Settings has measured the clock in this
  session. The measurement saved from the last session is no timer time,
  since the computer's clock may have moved while Sval was closed. Until
  the session's first measurement, timers wait. The iPhone contacts no
  time server, so its timer time is its own clock.
- **Backups of the Workspaces age on timer time too.** A backup is
  deleted seven days after this device first saw it, in timer time. Until
  there is timer time, backups go only by their count limit, so a device
  that never measures its clock keeps its newest backups and deletes older
  ones as new ones are taken. On the desktop, damaged files set
  aside age the same way, and each start's session backup replaces the
  last. A document's `.premigration` copy is the only way back to before
  the update: each document holds one copy, kept until its 30 days run
  out.
- **Closed devices don't delay.** Timer time moves on while a device is
  off, so its records age correctly. No synced stamp, and no other
  device's clock, archives, expires or sweeps anything early.
- **Old-format documents still weigh stamps** until they move. The pass
  with a device's first time reading pulls back the stamps that device
  took ahead of it, on an old-format pass, the waiting one included, and
  never in Loro, where rewriting a group to pull its stamp back would be
  an edit that beats a concurrent one. No document holds anything back
  for the time.
- **Each device keeps its private timer records** in its profile, under
  `sval/timers/<device>/`, and never in a synced file.

## Trimming, and "deleted is gone"

A device trims to the newest version that every Loro device's file shows it
holds. Trimming removes closed tabs, and every earlier value, from every
version that is kept. Devices on old builds hold nothing back.

A Loro device whose file hasn't changed in 30 days stops holding trimming back.
If it returns, its import is refused as outdated. It then rebases: it opens
a fresh document from the peer's file under a new peer id. Where every
operation it holds beyond that file follows the file's trim, they import
there as they are, under their own ids, so an add made before a close stays
before it wherever either has travelled. Where some do not, because they
were made beside the trim, it takes `diff` from the last version it shared
to its head and applies that diff instead. The diff writes again, under
the new peer, operations it already shared, below their place in Loro's
order, so each close it writes again is recorded in the document: an
import that holds the node open from a version that never saw that close
closes it again, and a restore made after seeing it stands. Its own opens,
edits and closes all carry over either way (trial checks 5 and 6). The new peer id is
required: its old counters are already in the peer's history.

Files trimmed at versions every Loro device holds import into each other in
either order (trial check 4). A file trimmed past a quiet peer that changed
since imports only after the peer's file; a fresh device tries each file
first until one order imports them all. A file no order joins to the
others, but that imports on its own, holds history beside another
file's trim: the reconcile goes on without it, and the folder's pass
then rebases onto it or waits for its writer to rebase, as for a file
that arrives after the move. A file that does not import even on its
own waits as an unreadable file does.

- **Each file states what it holds:** its version vector. Each device keeps
  its own record, in its profile's file and never synced, of the version
  each peer's file last showed and the timer time it saw that version
  change. A peer is quiet once timer time is 30 days past that. No other
  device's clock and no time in a file takes part, and with no timer time
  nobody is quiet. A peer left out of one listing keeps its
  place in the record; only the quiet rule ends its hold.
- **A device never trims away its own changes that no peer's file has shown
  it holds.** A quiet peer stops holding back other devices' changes, and
  the trim stays within what some peer, quiet or not, was seen to hold. A
  peer quiet for 90 days stops bounding it too; its record stays for a
  rebase. A device with no shared folder, or with no other device's entry of
  any kind in its folder and no peer ever seen, trims to its head.
- **A rebase loses nothing it can place.** When the device's history starts
  past every version the peer's file holds, no clock may say whose value is
  newer. The peer's history stands wherever it holds a node. The rebase
  carries the tabs only this device holds, unless the peer's history closed
  them, each with every value it holds, its `legacy` stamps and their marks
  among them, and records again every old view only this device's history
  records, so the absence rule weighs both as it did before the rebase. It
  closes there every node the peer holds that it holds as closed: a restore
  closed again can be restored again, and a closed tab coming back is the
  failure trimming exists to prevent. It reports how
  many nodes both held differently.
- **Loro trims only at a version every kept operation is before or after.**
  It moves the asked-for version back to the newest such one, so a close is
  trimmed away once some device edits after holding every device's changes.
- **A close clears the node first.** Loro keeps a deleted node's map, as it
  stood at the delete, in every export, and refuses edits to it. Closing a
  node removes every value but its kind and placement, then deletes it. The
  placement stays, because a node filed under a closed group goes where the
  group stood. An edit another device made before it saw the close still
  lands in that map.
- **A pass empties a closed node's map once nothing can need it,** with
  Loro's `try_delete_root_container`, an edit that syncs, so a trim past it
  drops the map and every value in it, a crossed edit's included. Nothing
  can need it once the close is at the version the pass trims to, this
  device holds every operation each peer's file was seen to hold, and no
  node is filed under it. Each device's edits from before it held the close
  are then here, so no device files a node under it later.
  Without a shared folder the close is at the head, and the map is emptied
  at the next pass. An emptied map takes the node again when it is
  restored.
- **A node filed under a closed group is written where the group stood.**
  The read-path repair places it there, and the pass writes that place into
  Loro as an edit. Every device holding the same operations reads the same
  place, and the repair keeps the node's stamps, so devices that write it
  at once write one value, and the node moves once. Nothing is then filed
  under the group, and its map is emptied like any other. A repair that
  breaks a ring stays on the read path. The repair's write is an edit like
  any other, so a move the user makes on another device before that device
  reads it can lose to it, Loro ordering the two.
- **A restore crossed with a clear is mended.** A clear made at the same
  time as a restore under the same id can outrank some of the keys the
  restore wrote. A node missing its kind or a group reads as no node, and
  every device whose host holds it writes the missing keys again.
- **The profile's file is trimmed as far as the folder's file,** never
  further, so a device started from it can import every file trimmed to
  what it published.
- **A file with changes made beside this device's trim** is rebased onto
  when it holds that trim, since its device holds everything the trim
  dropped. Otherwise it waits, and the pass reports it: its writer did not
  hold the trim, rebases when it reads a file trimmed past it, and its file
  imports then.
- **A pass that cannot read, open or import this device's own file rebases
  onto nothing.** A rebase drops the history below the file it rebases
  onto, and the own file may hold this device's earlier operations that
  only that history joins to. The own file would then never import. The
  engine never writes over an own file that does not import, so the device
  would publish again only once its host sets the file aside, after the file
  has stayed unreadable for ten minutes. A file that needs a rebase waits
  for a pass that reads the own file.

## Moving one device to Loro

Each document moves on its own, in two halves, so a device with no shared
folder, or one out of reach, still moves.

A document with no data in either format, no `.loro` file, no `.json`
file and no `.premigration` copy in the profile, is born in Loro: it has
no old view, spends no pass on a move, and meets the folder as any Loro
device does. It leaves the stub at its `.json` path in the folder too, as
a moved device does and under the same rule, so devices still on an older
build say that this device runs a newer Sval. A reader with no profile, such as one that reads what the
folder publishes, reads the folder the same way.

**In a profile pass, from what the device holds (the seed):**

1. Back up the own `<device>.json` (below).
2. Build a Loro document from the device's document as it stands: every node,
   with its `legacy` stamps. Keep beside it, in the profile's `.loro` file,
   the old view: the document's watermarks (`seen`) and its node ids.
3. Write `<device>.loro` to the profile: the commit point.

**At its first exchange with the shared folder (the reconcile):**

4. Back up the shared folder's own `<device>.json` (below), in its own
   pass.
5. Build the document again: a fresh document imports this device's own
   `.loro` file in the folder and every peer's, and this device's view is
   carried onto it as new operations, under a peer id of its own (the
   seed). The profile's seeded document is dropped, so its operations are
   never published. Every file the folder lists has to read, open and
   import first, each at least on its own (a file that imports only on
   its own holds history beside a trim, under "Trimming"). Until one does, the pass reports it, keeps the old view
   and tries again on a later pass: a file left out could hold a close the
   carried values would outrank. Meanwhile every folder pass runs the old
   format's, as before the update, so the device keeps syncing with the
   devices still on it, and the backup waits until every file reads. What
   that pass brings is written into the Loro document with its old-format
   stamps in `legacy`, and the old view takes the watermarks and node ids
   it reached. The pass starts from the old view's watermarks,
   which the document Loro hands back lacks, so a session started while
   the move waits weighs absence as the last one did.
   Decide by UUID:
   - **Closed on a Loro peer:** it stays closed. The peer closed it, and
     this device kept it only because it hadn't seen the close.
   - **Closed here since the move:** close it. A node opened and closed
     here since the move is in no file the reconcile reads, and the
     reconcile writes its close all the same: a device that stops before
     its profile keeps the reconcile starts again from a profile that
     holds the node open, and reconciles again.
   - **Closed by a device before it updated:** the old views are this
     device's and every one the documents in the folder record (step 6).
     A node an old view lacks, whose `legacy` stamps, as each side holds
     them, are all covered by that view's watermarks, is one that device
     saw and closed before updating, so close it, whatever was edited in
     Loro since: a close beats an edit. A node with no `legacy` stamps,
     born in Loro, is in no old view, so no absence closes it.
     Only old-format stamps and watermarks are compared.
   - **In both:** a group this device edited in Loro is set, and one the
     peer edited in Loro stands. A group's value is from an old-format file
     when its stamp is one the node's marks record: every seed, settling
     and old-format pass that writes a `legacy` stamp also adds a mark for
     it, a key that is only ever added, so concurrent writers add to one
     set. Any other value is an edit made in Loro. When neither side edited
     it, the old-format stamps decide, and the value carried takes its
     `legacy` stamp with it, so a later device's newer old-format edit
     still wins.
   - **Here only:** add it. **On a peer only:** keep it.

   A node this device writes also takes every value these rules don't
   weigh as this device holds it: the marks of old-format stamps.
6. Record the seed's peer id, with how many operations it made, and this
   device's old view, in the document, write `<device>.loro` to the
   folder, and drop the old view from the profile's file. The recorded
   view holds the watermarks and the node ids, packed as their 16 bytes
   each: the least its absence rule needs. Whenever the views a document
   records change, every recorded view's absence rule runs over every
   node it holds, so a close a device made before updating reaches every
   device whatever order the files arrive in, and no `.premigration` file
   is needed for it. They change when an import brings a view the
   document lacked, this device's own file written by a session that went
   further among them, and when a rebase meets a file that records views
   this device lacked, or lacks views this device records. A rebase's
   replay is no import, and can add again, under a peer no seed's, a
   node such a view closes; the rule runs after the replay, so the close
   follows the add in the history every device imports.
   What the old format gave this device, and every close an old view
   decides, goes under the seed's peer id. What this device did in Loro
   since it moved goes under the next one, which every later edit uses, so
   a seed's values all carry old-format stamps. A later pass replaces
   `<device>.json` with the stub that old builds read as newer and skip.
   Every release from rc.3 checks the format byte before decrypting
   (`crypto::open`), skips such a file as `schema_too_new`, and keeps
   syncing the other files. The desktop names the device and says to update
   Sval. The iPhone app says only that a file couldn't be read, so this
   release also gives it the desktop's message.

The reconcile decides on a document that already holds every peer's file,
and carries this device's view on top as new operations, because Loro
would settle a concurrent seed and close by Lamport order, which could
bring a closed tab back.

**A seed against a file it never saw.** Two devices can reconcile at once,
or a peer's file can reach the folder only after a reconcile. Whenever a
device imports a peer's file, it compares the version before the import and
the file's version with each recorded seed: a version whose version vector
lacks the seed's operations never saw it. Where the seed's add of a node won
over a close in such a version, the node closes again. Where the seed's value
won over a value that such a version holds from an edit made in Loro, that
value is set again. Once a seed is in play, both versions are read, and of
two old-format values that differ, the one with the newer old-format stamp
stands, old against old, whoever wrote either. Each is a new operation,
after both sides, so every device settles alike. No device clock is
compared with anything but another old-format stamp. A rebase's replay adds this
device's keys to a node both hold as changes, and never empties the map of keys only the file wrote. For a node
the replay opens again, a restore, it also removes each key this device's
history held that the restored node lacks, as the restore did, a value
the file wrote there beside the close included.

The close rule in step 5, and the bridge's, still use old-format
timestamps: once per device that moves, and on every pass while an old
device remains. They apply only to old-format data, as the old format
applies them to its own files.

## Keeping the old data safe

The migration never changes or deletes old-format data until the Loro copy
is written, and it can always fall back.

- **Backup first.** Before anything else, each store's own `<device>.json`
  is copied byte for byte to `<device>.premigration` beside it, in its own
  pass. The next pass reads the copy back and compares it before going on.
  Old builds never list it. The profile's copy is kept for 30 days of
  timer time from when this device first saw it, and is then deleted;
  with no timer time it is not old. The iPhone counts the 30 days from
  when it wrote the copy. The copies are looked at
  with the backups of the Workspaces, at the day's backup, so the 30 days
  can start up to a day after the copy was taken. Forget, Clear Recent
  History and any page deleted from history delete every such copy, in the
  profile and in the folder, under any sync key: each holds every tab open
  at the update, closed since or not, and a copy is not opened to tell
  which pages it holds. The profile's go at once. Whenever the profile's
  copy of a document that has moved goes, its `<device>.json` file there
  and that file's second copy go with it, first: the file the move began
  from holds what the copy holds. Before the move the `.json` file is the
  document itself, and stays. The folder's go with the
  next shared step that reaches the folder, once, so no request waits on a
  folder out of reach. The folder's copy is a backup only: the document records each
  device's old view (step 6). It is kept while any device's `.json` in the
  folder is still in the old format, and the pass offers it to the host
  for deletion once none is (`staleBackups`). The host deletes it only once
  its own copy no longer holds the same document's `.premigration`: until
  then Restore Sync Data From Before the Update can put the document back,
  and a folder without its copy would keep this device's `.loro` file and
  stub after the restore.
- **The old data is only read.** Until the commit point, a migrating document
  writes nothing but the backup.
  The old profile copy is never rewritten, until it goes with the profile's
  `.premigration` copy.
- **A document moves once.** Once the profile holds its `<device>.loro`,
  it never moves again.
  A `.loro` file that goes missing is put back from its second copy
  before a pass reads the profile. A damaged one is put back from its second copy, or the pass
  stops and offers the backups, as for any own file. Neither is moved again
  from the `.json` file, and a `.json` file that has gone moves nothing: a
  document is moved only while the profile holds no `.loro` file.
- **One commit point, per document.** The profile's `<device>.loro` is
  written, by flushed temp file and rename. Until it exists, the document is in the old format. A crash, a quit or an
  error at any earlier moment leaves it syncing exactly as before, and the
  migration runs again at the next pass. Step 5 runs only after the commit
  point.
- **An error fails the pass.** The document stays on the old format, and
  the next pass tries the move again.
- **A way back.** Settings › Sync gets Restore Sync Data From Before the
  Update while a backup exists. It removes this device's `.loro` files, puts
  each `.premigration` back as `<device>.json`, and syncs again as an
  old-format device, which then migrates again. What other Loro devices
  already imported from this one stays with them.

## The bridge: old devices' changes into Loro

While old devices remain, each Loro device reads their old-format files on
every pass over the folder: every `.json` file there that is not a stub,
its own included until the stub replaces it. A file's
watermarks are bounded as the old format bounds them, by the newest write
of each device the files and the recorded old views show, so a claim past
every write closes nothing.

- **A tab an old device closes** closes in Loro by that file's absence
  rule, the one a recorded old view runs (step 6): a node the file lacks,
  whose `legacy` stamps its watermarks all cover, is one its device saw
  and closed. A node born in Loro has no `legacy` stamps, so no old file's
  absence rule closes it. The rule runs on
  every pass, before anything the pass adds.
- **A tab an old device adds** is added to Loro, with its stamps in `legacy`
  and their marks, unless Loro has closed that UUID, or the absence rule of
  a recorded old view or of another old file closes it: a device saw it and
  closed it, and the file's device never heard of the close.
- **A group an old device edits** is set in Loro when the old device's stamp
  is newer than the old-format stamp of the value Loro holds, the value
  text breaking a tie, and `legacy` takes it. A value edited in Loro, whose
  stamp no mark records, stands, and so does a value removed in Loro. Only
  old-format stamps are compared with each other, so a Loro device's clock
  never takes part.
- **Nothing the bridge writes is `native`.**
- **The marks go once no device can need them.** Each old-format stamp a
  node takes adds a mark, so while an old device remains its every
  navigation and move adds one to the node it touches. A mark tells the
  bridge and an old device's reconcile which values an old-format file
  gave. Once the folder lists no file in the old format, this device's own
  `.json` file there included, so the stub goes out first, and every device
  the marks name has moved, its `.json` file a stub or a `.loro` file of
  its own listed, a pass deletes every mark. A device the marks name with
  no file listed may still bring one, so the marks stay.

What the bridge writes goes under a peer of its own, recorded as a seed
(step 6). Two Loro devices can take in one old device's tab before either
sees the other's file, one of them after closing it, and Loro would settle
the add and the close by Lamport order. The settling every import runs
("A seed against a file it never saw") closes it again, and takes an edit
made in Loro back over an old value written beside it. Several Loro devices
bridging the same change set the same value under the same UUID, and once
they hold each other's files a pass writes nothing.

Old devices don't see Loro devices' changes. A device's `.json` file that
its move began from, the one its `.premigration` copy matches, is older
than the view the move recorded, which holds everything it showed and
reaches every device in its `.loro` file. Its watermarks cover what the
device wrote after the move, which the file lacks, so the bridge on any
device reads it for no close by its absence rule. A moved device replaces its
own `<device>.json` in the folder with the stub once its `<device>.loro`
is there, the folder lists the `.json`, so the bridge has read it, and the
`.premigration` copy matches the `.json`. A device with no `.json` file in
the folder, born in Loro or never there before its move, writes the stub
once its `<device>.loro` is there. The stub is the
pass's one write, so it waits until the folder's `.loro` file holds what
the document held when the stub first came due: a change made in Loro
reaches the other Loro devices first, and a device that publishes on every
pass still leaves it. Old devices skip the stub and show the update message
instead.

## Removing the old format

The old format stays only as the reader for old-format files: the
migration, the bridge, and the pass that runs while a move waits. It is
deleted in a later release, once no old-format `.json` file remains in
users' folders. What that release does with an old-format file it still
finds is decided with it.

What goes then:

- **The migration** (`migrate.rs`) and its hooks in the passes: the
  profile's seed, the reconcile, the backups it takes and the stub it writes.
- **The bridge** (`bridge.rs`): reading old devices' `.json` files and
  their absence rule.
- **The old engine**: the old format's merge and its absence rule,
  watermarks, `seen`, `began_at` and `earlier_to`, the corrected-time clamp
  of a device's first reading, the watermark margins and the fast-clock
  warning (`harmedByClock`).
- **The recorded views and the seed record** in each Loro document, with the
  settling that reads them. Each device's view takes about 80 KB at 5000
  tabs, and the seed record gains an entry per bridging session or rebase
  while old devices remain, so the removal also shrinks every file.
- **`legacy` stamps** on each node, which only the migration and the bridge
  read, and any marks a pass has not yet deleted (under "The bridge").
- **The `.premigration` copies** in the profile and the folder, and Restore
  Sync Data From Before the Update with them, and the profile's `.json`
  files the moves began from, which go with the copies.
- **The fleet test** (`tools/engine-fleet`, `scripts/vendor-old-engine.sh`
  and its step in `ci.yml`).

Engine rules 1, 5, 10 and 13 and decisions 0008, 0009, 0013, 0014, 0015,
0017, 0018, 0106, 0134, 0135, 1714 and 2232 say what holds for a Loro
document. Rule 9, rule 13's second half, decisions 0011, 0012 and 0016, and
the old-format parts of main spec §5.3 and §5.4 go with the old format.

## Open questions

1. **Size and speed.** The WASM build is 3.83 MB (1.20 MB gzipped), where
   `main`'s is 1.04 MB (0.32 MB gzipped). On a native release build with
   5000 tabs in one Workspace, a pass that changes nothing takes about
   24 ms, where `main`'s takes about 15 ms, and a pass after a rename about
   95 ms, where `main`'s takes about 65 ms. A pass decodes the document from
   Loro again only when Loro's version has moved. The folder's `.loro` file is
   0.83 MB, where the `.json` file is 2.7 MB. These were measured on a busy
   host. Memory with a long history document is not yet measured.
2. **The undo journal and backups** are in the old format. They either convert
   or keep a reader.

## How it is tested

**A simulated folder with real old builds.** A test crate,
`tools/engine-fleet`, depends on `sval-core` twice: this branch, and the
rc.14 engine's source, vendored by `scripts/vendor-old-engine.sh` from its
tag. Each simulated device runs one of them against one in-memory shared
folder, with its own clock offset. The old devices run the shipped code, so
the bridge is tested against what users actually have. rc.14 is the only
old engine vendored: the iPhone's rc.10 engine is not tested against the
bridge, because no device runs rc.10.

1. **Scenario tests**, one per case, written first:
   - the owner's six conditions, each as a test: any device updates first;
     two update at once; one updates weeks after the others; old devices keep
     opening, editing, moving and closing throughout; a device updates, then
     a still-old device's edits must reach it;
   - the friend's case: a Mac clock four days fast, then closes on every
     device must hold;
   - closes on a device before it updates, carried by its migration;
   - a close against a concurrent edit; a close of a group with tabs in it;
   - restored-from-backup and empty copies taking a new peer id;
   - trims at different versions; a device quiet past 30 days rebasing;
   - every synced document (Workspaces, Favorites, Markup, the archive,
     history shards, settings), the iPhone's FFI path included.
2. **Fleet property test** (proptest): 2 to 4 devices, a random mix of old
   and new, random clock offsets up to decades either way and jumping at
   random, random ops,
   random sync and update orders, crashes between steps. Invariants after
   everyone updates and syncs twice: all devices identical; no tab
   duplicated; a tab closed on a Loro device never returns; no tab whose
   last act was an open on any device is lost; no tree cycle or orphan.
   The judge excuses what the shipped release decides among its own
   devices, and counts each kind of excuse (`Ledger` in
   `tools/engine-fleet/src/sim.rs`): an open or close a crash or reinstall
   may have undone; a close rc.14, left to itself, keeps open; rc.14's
   close of a write stamped before its writer's copy began, of one its
   watermarks miss, of one beside an edit it never saw, one its own
   restart forgets or takes back, or one a copy installed again lost the
   take-back of; a node rc.14 lost among its own devices before Loro held
   it, or after, which the bridge followed; a write rc.14 stamped below a
   watermark its files held; a node rc.14 did not take back from its own
   file after a crash or a reinstall; a node rc.14 left to itself loses,
   after every write made in Loro; and a node left with no Workspace when
   rc.14 lost the Workspace. These excuses are part of the invariants. A
   loss in the pass that commits a move is this build's, and a close in
   Loro that a crash lost before any write explains no absence.
3. **Clock invariance:** each Loro scenario replayed with every clock moved
   by seconds, days, years and decades either way, including the epoch,
   negative times and dates past 2100, gives byte-identical state. Clocks
   also jump mid-scenario, and differ between devices by years.
4. **Migration from real files:** fixtures written by the rc.14 engine
   itself (never a user's data), migrated and compared node by node.
5. **Migration safety:** the migration is stopped at every step, by crash
   and by error, and restarted. Each time the old files are byte-identical
   to before, the backup matches them, and the device ends either on the
   old format, syncing as before, or migrated. Restore returns the device to
   its pre-update state, and it then migrates cleanly. An rc.14 engine
   opened on a migrated profile still reads its old copy.
6. **The browser and the iPhone:** the xpcshell sync tests on a Loro
   profile and a migrating one; the iPhone's message for a newer file.
7. **Mutation testing** over every changed function, as CI already runs.
8. **By hand, two real machines** (this Mac and the Omarchy XPS) through
   Dropbox: update one first and keep using the other, then update it.
   `docs/acceptance-two-devices.md` covers the rest.
