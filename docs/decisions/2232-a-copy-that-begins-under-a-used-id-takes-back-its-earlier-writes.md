# 2232. A copy that begins under a used id takes back its earlier writes

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A host can lose its copy and keep its device id: an app that keeps its id in
the iOS Keychain and its copy in its container, a profile whose `sval/`
folder is deleted, or a profile restored only in part. The copy then begins
empty under an id whose earlier writes are in the folder, in that id's own
file and in every peer's.

## Decision

- **The copy imports what the folder holds, its own file there included.**
  Every operation the id made before, and every close, comes back with it,
  under the peer ids that made them. The copy writes under a peer id of its
  own (decision 0015), so nothing it writes claims to hold what it has not
  imported.
- **Nothing it lacks reads as closed.** A device closes a node only with a
  delete (decision 0014), so a copy that begins empty closes nothing by
  beginning.
- **A host keeps its id when its copy starts empty again**, wherever the id
  outlives the copy. A new id leaves the device's own Workspace (decision
  2254) behind under the old one: a second Workspace of the same name that
  no device writes. The id never leaves the device that made it, so two
  devices never share one.

## Consequences

A phone that leaves the folder and joins again, or is installed again, comes
back to its own Workspace and its tabs. Its own file in the folder is
replaced only by a write that holds everything that file held.
