# 0106. Work inside a node is a touch, a stamp that holds no value

**Status:** Accepted on 2026-12-16. Specified in
`2026-09-24-sval-browser-design.md`, §5.1.

## Context

Closing a window deletes its workspace when nobody touched it
([0101](0101-closing-a-window-deletes-its-workspace-if-nobody-touched-it.md)).
Each device judges that from its own document, so whether a workspace was
touched has to sync. Filing a tab under a workspace is work in it, but no
edit to the workspace's own facts. Stamping one of its four fact groups
would rewrite a name, isolation, colour or emoji another device had changed
and this one had not seen yet, and lose the user's edit.

## Decision

A node carries a touch stamp, `touched`, a value of its own beside the fact
groups that holds a time and a device and nothing else. A host stamps it with
`touch(id, deviceId, now)` when work inside the node should count as using
it. Sval stamps a workspace when work in it first takes it from untouched to
touched. No fact group moves when a node is touched.

## Consequences

Every device reads a touched workspace as touched, and closing its window
keeps it. The touch decides nothing in a merge: a delete of the workspace
by a device that had not seen the touch stands, as any close does
([0017](0017-a-close-beats-a-concurrent-edit.md)), and the tabs filed
under it are written where the workspace stood (spec §5.2).
