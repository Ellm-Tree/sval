# 0018. A pass writes only when the version vector moves

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A cloud folder syncs every write to every device. A pass that wrote whenever
it read a peer's file would have two idle devices writing forever, each
write making the other's next pass differ.

## Decision

A pass writes a document's file only when what the file would hold differs
from what it holds: Loro's version vector, the version the file is trimmed
at, or the bookkeeping the file carries beside the export. Importing a file
twice changes nothing, so reading an unchanged folder moves none of them.

## Consequences

Two idle devices write nothing. Every edit, and every operation imported
from a peer, reaches the file at the next pass, so a device publishes what
it learned without waiting for an edit of its own.
