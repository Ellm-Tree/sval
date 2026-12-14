# Sval — Archive controls: Peeks, groups and splits, by hand, and Never Archive

**Status:** Approved, being built.
**Date:** 2026-12-02
**Author:** John Postlethwait
**Rests on:** `2026-10-19-idle-tab-archive-design.md` (decision 0136), which
this changes where it says so. Link routing spec §4 and §7 (the Peek).

---

## 1. What this is

Four changes to archiving:

1. Idle Peeks go to the Archive instead of closing, under a setting of their
   own.
2. The sweep stops archiving splits. A new setting, off by default, lets it
   archive tabs in groups and splits.
3. A tab's menu gets **Archive Tab** (also **Archive Split** and **Archive
   Tabs**), which archives at once, wherever the tab is.
4. A tab's menu gets **Never Archive**, a checked item. The sweep never
   archives a tab carrying it.

**What matters most:** nothing leaves a Workspace or a Peek that the user did
not expect to. Every path that removes a tab is tested against the settings
and marks that should stop it (§8).

## 2. Settings

Settings › Workspaces & Tabs › Idle tabs:

```
Idle tabs
[x] Archive idle tabs in Workspaces          After [7 days ▾]
    [ ] Also archive tabs in groups and splits
    You can always set tabs to "Never archive" so they don't get auto-archived.
[x] Archive idle Peeks                       After [6 hours ▾]
Keep archived tabs for [30 days ▾]
```

| Setting | Pref | Default | Choices |
|---|---|---|---|
| Archive idle tabs in Workspaces | `browser.sval.tabs.autoArchive`, synced, as today | `never` | `12h`, `24h`, `7d`, `30d`, `never` |
| Also archive tabs in groups and splits | `browser.sval.tabs.archiveGroupsAndSplits`, bool, synced | `false` | on, off |
| Archive idle Peeks | `browser.sval.peek.autoArchiveMinutes`, int, synced | `360` | 60, 360, 1440, 10080, 0 (off) |
| Keep archived tabs for | `browser.sval.tabs.archiveRetentionDays`, as today | 30 | 7, 30, 90 |

- The Workspaces checkbox and its time behave as today: checking sets 7 days.
  "Also archive tabs in groups and splits" is a sub-item of it, disabled while
  it is clear. The sub-item applies to a Workspace whose own choice archives
  while the global box is clear too, so it stays a synced global pref.
- The Peek pref takes the place of `browser.sval.peek.idleCloseMinutes`,
  which is removed, with its row in Settings › Links. The Peek's checkbox
  clear stores 0; checking it stores 360. Its choices are the ones the Links
  row offered.
- The sub-item's line under it is the owner's wording (with "they" for
  "it", to agree with "tabs"), naming the menu item as the menu does.
- A Workspace's own choice (its Edit Workspace dialog and menu) is
  unchanged.

## 3. The sweep (changes idle-tab archive spec §4.2, §4.3)

The engine's sweep takes one more input, `groups_and_splits`, from the new
pref.

- **Off:** the units are the loose tabs at a Workspace's top level. A split
  is never a unit. Tabs in groups, at any depth, are never units. This
  replaces "a split is archived whole" in idle-tab archive spec §2.
- **On:** every tab in the Workspace is in a unit, at any depth. A tab not in
  a split is a unit of its own. A split, wherever it is, is one unit, as
  today: archived only when every pane is idle. A group is never archived
  itself; a group whose tabs all leave stays, empty.
- **Never Archive** (§5): a unit any of whose tabs carries the mark is
  skipped, in either mode.
- The host's live exemptions (spec §4.3) and agent and Never Workspaces are
  unchanged.

## 4. The Archive entry (changes idle-tab archive spec §3.1)

`Archived` gains two optional fields:

| Field | What it is |
|---|---|
| `archived.group` | The group the tab, or its split, was in. Absent at a Workspace's top level. |
| `archived.peek` | Present for a Peek: `{ jar }`, the Workspace whose cookie jar the Peek used, absent for the shared jar. |

- `before` and `after` name siblings under the same parent: the group when
  there is one.
- **A restore** goes into `group` while it is still a group in the entry's
  Workspace, between the neighbours as today. With the group gone it goes at
  the end of the Workspace's top level; with the Workspace gone, at the end of
  the current Workspace, as today.
- **A Peek entry** has no tab in the tree. Its `tab` is a fresh id the host
  makes when it archives the Peek, so `archived_id` still derives the entry's
  id. `workspace` is the nil id and `workspace_name` is "Peek", which the
  Archived tabs view shows in its Workspace column. Restoring it opens a new
  Peek on the entry's URL, in the jar of `peek.jar` when that Workspace still
  exists and the shared jar otherwise, and marks the entry restored. Nothing
  is written to the tree.

## 5. Never Archive (a tab's mark)

- `Lifecycle::never_archive: bool` on a tab, absent reading as false.
  Lifecycle, as `auto_archive` is on a Workspace, so it merges by its own
  timestamp and syncs. A new engine call, `set_never_archive(tree, ids, on,
  by, now)`, sets or clears it on tabs and refuses any id that is not a tab.
- The sweep skips any unit holding a marked tab (§3). Archive Tab by hand
  still archives a marked tab: the user asked.
- A restored tab does not carry the mark: an archived tab never had it, or
  only a hand archive took it, and a restore makes a new tab.
- The tab's row shows nothing for the mark. The menu item's check is where it
  shows.

## 6. The tab menu

Two items in the Workspace panel's row menu, and in the menu bar's Tab menu,
which shares its entries (`SvalPanelRowMenu`). In the row menu, Archive Tab
stands just before Close, and Never Archive stands with Keep Awake, the other
lasting choice about a tab:

- **Archive Tab**, **Archive Split** or **Archive Tabs.** "Archive Split"
  when the menu is on a pane of a split and only that split is selected;
  "Archive Tabs" when the selection holds more than one tab or split; "Archive
  Tab" otherwise. It archives at once, wherever the tabs are, in a group or
  not, whatever the settings and the marks. A pane takes its whole split.
  Not shown in an agent's Workspace or a private window.
- **Never Archive**, a checkbox item. Checked when every selected tab carries
  the mark. Choosing it sets the mark on every selected tab, or clears it on
  all of them when all carried it. Not shown in an agent's Workspace or a
  private window.

The engine's `archive_now` takes a list of ids and archives each one's unit
in one call, so a selection is one write. It refuses an agent's Workspace's
tab and anything that is not a tab. The Launcher's Archive command uses the
same call, for any tab of the user's.

## 7. Peeks (changes link routing spec §4 and §7)

- A Peek that goes its Archive idle Peeks time without focus is archived:
  its page gets an Archive entry (§4), then the window closes. The idle clock
  is today's (`lastFocused`, rechecked at each wake).
- A Peek is kept, and checked again at its next time, while its page is
  playing sound, in picture-in-picture or a call, holding form data, or set
  to Keep Awake: the same checks `liveExemptions` makes for a tab.
- With Archive idle Peeks off, Peeks stay open until the user closes them.
- An empty Peek (New Peek with no page loaded) closes without an entry.
- A private Peek never writes an entry. It closes at the same idle time, as
  today, and with its private window.
- The Peek tag's tooltip says the Peek moves to Archived tabs, not that it
  closes.
- Closing a Peek by hand writes no entry, as today.

## 8. Tests

The owner's bar: nobody loses a tab they didn't expect to lose. Every
removal path is tested against what must stop it.

**Engine** (`engine/src/archive.rs` tests, `engine/tests/`):

- Groups-and-splits off: a loose idle tab goes; an idle split stays; an idle
  tab in a group, and in a nested group, stays.
- Groups-and-splits on: an idle tab in a group and in a nested group goes,
  with `group` set; a split in a group goes whole; a split with one pane in
  use stays whole; the emptied group stays.
- Never Archive: a marked loose tab stays; a split with one marked pane
  stays; a marked tab in a group with groups-and-splits on stays; the mark
  survives a merge with a peer that never saw it, in both orders; clearing
  it lets the next sweep archive the tab.
- A peer sets the mark while this device sweeps without having seen it:
  after both sync the tab is back (the mark's lifecycle write beats the
  delete, as a touch does).
- Restore into a group: between neighbours; at the group's end without them;
  at the Workspace's top level when the group is gone; in the current
  Workspace when the Workspace is gone.
- `archive_now` on a list: a tab in a group, a pane (whole split), a marked
  tab, several at once in one write; refuses an agent's tab and a non-tab and
  changes nothing when it refuses.
- Peek entries: added with the nil Workspace and "Peek"; listed; marked
  restored without touching the tree; expire like any entry; round-trip
  through a build that does not know `peek` or `group`.
- `set_never_archive` refuses a non-tab and changes nothing.

**Browser** (browser-chrome, xpcshell where it needs no window):

- Settings: each control writes its pref; the sub-item is disabled while
  Workspaces archiving is clear; the Peek row is gone from Links.
- The sweep with each setting: the live tree, both modes, a marked tab kept,
  a group left empty and still there.
- Row menu: the label on a tab, a pane, a multi-selection; Archive removes
  them and they appear in Archived tabs; restore puts a grouped tab back in
  its group; Never Archive's check state for one tab, a mixed selection and
  an all-marked selection; neither item in an agent's Workspace or a private
  window.
- Menu bar Tab menu shows the same items.
- Peek: archived after its idle time with an entry named "Peek"; kept while
  playing sound or holding form data; kept with the setting off; an empty
  Peek closes without an entry; a private Peek closes without an entry;
  restoring a Peek entry opens a Peek on its URL.
- Launcher Archive on a grouped tab.

## 9. Out of scope

- A Never Archive mark on a Peek.
- Any mark on a tab's row for Never Archive.
- Archiving a whole group as one entry.
