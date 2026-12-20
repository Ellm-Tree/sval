# 0014. Only a delete closes a node, never an absence

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A node one device holds and another lacks is either news to the second or a
close it made. Reading the answer off the files needs a watermark per device
and a clock behind each watermark, and a wrong clock then turns a new tab into
a closed one or a closed tab into a new one.

## Decision

In a Loro document a node closes only by a delete in Loro's log. A device
that lacks a node it never held has nothing to say about it, and a device
that closed it says so with the delete. No watermark and no time takes part
(engine/CLAUDE.md rule 13).

## Consequences

A tab created on a device while it was offline reaches every other device,
whatever either clock reads. A close reaches a device when the file holding
it does, never before.
