# 0015. A peer id is drawn at every start

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

Loro names each operation by its peer id and a counter. A copy that starts
from a profile restored from a backup, or begins empty under a device id that
has written before, would count again from where its earlier self had
stopped, under the same peer id, and make operations whose names the folder
already holds for different edits.

## Decision

Each session draws a random 64-bit peer id and never stores it. A device's
Sval device id names its files; its peer ids name its operations.

## Consequences

No two sessions ever write under one peer id, so a restored or reinstalled
copy can't collide with operations already in the folder. A version vector
gains an entry per session, which trimming drops once every device holds the
session's operations.
