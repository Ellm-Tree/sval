# 0017. A close beats a concurrent edit

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

One device closes a tab while another, not yet seeing the close, renames or
moves it. Either the close or the edit has to stand. Letting the edit bring
the tab back made every unseen edit, and with a wrong clock every stamp a fast
device had written, a way for a closed tab to return.

## Decision

A tab closed on one device stays closed, even if another device edited it
without having seen the close. A close clears the node's map, Loro refuses
edits to a deleted container, and an edit made before the device saw the
close lands in that map and shows nowhere.

## Consequences

An edit made concurrently with a close is lost with the tab, the same on
every device. A closed tab never comes back on its own, which is the failure
this decision ends. Restoring a closed tab, from the Archive or a backup,
opens it again as a new act after the close, which stands.
