# 0135. No clock reading decides a merge

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

Any device's clock may be off by any amount, in either direction, at any
time: set by hand, dual-booted, never synchronised, or corrected against a
server that answered wrongly. A merge that compares times inherits every one
of those errors, and a correction applied later leaves the wrong stamps in
the files.

## Decision

No merge of a Loro document reads a time. Loro orders operations by Lamport
clocks, and a stamp in a synced value is a label. Where the migration and
the bridge weigh old-format data, they compare an old-format stamp only with
another old-format stamp, never with this device's clock.

## Consequences

The same operations give the same document on every device, whatever any
clock reads. A wrong clock makes a label wrong, such as when a tab was last
touched, and nothing else. Every timer reads a time this device confirmed
with a server (decision 1714).
