# 2710. A tab syncs six pages back and forward

**Status:** Accepted on 2026-11-27.

## Context

A tab that reaches another device arrives at its current page alone. A page
reached through a redirect or a sign-in then has no way back to what led to
it. A Google Meet tab that ended at Google's sign-in page shows up on the
other device as that sign-in page, with Back unavailable and nothing to say
what the tab was.

Chrome syncs up to six entries each way around a tab's current page
(`kMaxSyncNavigationCount` in `components/sync_sessions`), dropping those
it would not open elsewhere. Firefox syncs no tab history. Its synced tabs
are a list the user picks from, so a stale page is one line in a menu,
where Sval opens the tab itself.

## Decision

- **A tab's node carries its Back and Forward lists**, up to six pages each
  way, nearest first, each with its address and title. The lists are the
  tab's content, written with the address on every page the tab commits, so
  they never disagree with it.
- **A page that stays on its device is left out**, by the same test as a
  tab's own address. The six are counted before the test.
- **The lists belong to the address they were read at.** A write that moves
  the tab to another address without lists clears them.
- **A device that keeps no history writes empty lists.** Clearing history
  clears the lists it covers, whatever its time range, since the lists
  record no times: this device's history clears the lists read from its tabs,
  every device's history clears them all. Deleting a page from history
  drops it from every list.
- **A tab opening from its node takes the lists as its history.** A tab
  already showing a page keeps its own.
- **The iPhone app steps through the lists itself**, since WebKit takes no
  history from outside. A step replaces the page's first entry, as a step
  through history leaves the list's length as it was.

## Consequences

Each tab adds at most twelve short entries to the workspace document, which
a navigation already rewrites. On one real profile of 58 open tabs that came
to 4 KB, against 1.4 MB for the document.

The lists are history kept in the workspace document, so a visit's
deletion reaches them through the history settings above, never through
the history documents.

Building the lists from synced history is rejected: a visit records no tab,
and history logs every load, so a tab's Back list cannot be rebuilt from
it.
