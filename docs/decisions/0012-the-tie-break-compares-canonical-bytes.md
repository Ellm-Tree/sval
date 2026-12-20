# 0012. The old format's tie-break compares canonical bytes

**Status:** Accepted on 2026-10-07.

## Context

This record holds for the old format, which the migration and the bridge
read. A Loro document orders two edits to one group by Lamport clock and peer
id, and compares no bytes (decision 0009). In the old format, on an equal
timestamp a group needs a deterministic winner on every device and
every build. Raw struct serialisation order differs between a build that
knows a field and one that keeps it in `extra`, and serde_json's text can
change between its releases, as its float printing has (`1e16` and `1e+16`).

## Decision

The tie-break compares the group's canonical encoding (`write_canonical`):
keys in byte order, minimal escaping, integers in decimal, floats as `f` plus
their IEEE bits in hex. Never the node id (engine/CLAUDE.md rule 9).

## Consequences

An older and a newer build pick the same winner on the same tie, whatever the
JSON library does to its output.
