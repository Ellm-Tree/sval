# 0013. Closing a tab deletes the node; the tree keeps no closed-tab history

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A closed record, kept to out-argue a device that has not seen the close,
either expires, after which a device holding the node brings it back live,
or is kept forever, a permanent graveyard of everything every device ever
closed.

Prior art agrees. Firefox's tab engine has one writer per record and never
merges; remote tabs are a list you click. Chromium's saved tab groups keep
tombstones in a server, whose docs admit an entity "can be revived if it had
been deleted on another client". Sval has no server.

## Decision

`Document::remove` removes the record, and the pass writes the removal into
Loro as a delete, an operation every device imports (decision 0008). Sval
keeps no closed state and no marker of its own (engine/CLAUDE.md rule 5). A
close first clears every value of the node but its kind and placement, and
once every device holds the close, trimming removes it and the node from
every version a file keeps. Firefox's own recently-closed list is how a tab
the user closed comes back, locally. A tab Sval archives for being idle is
kept in the Archive, a separate synced list
([0136](0136-idle-tabs-are-archived-to-a-synced-list-that-expires-itself.md)).

## Consequences

Do not reintroduce a closed record or `retention` in the tree. A close holds
against an edit made without seeing it
([0017](0017-a-close-beats-a-concurrent-edit.md)), and what the user closed
leaves every file once every device has seen the close.
