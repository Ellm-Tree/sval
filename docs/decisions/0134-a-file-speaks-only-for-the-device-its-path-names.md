# 0134. A file speaks only for the device its path names

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

A sealed file's path is authenticated (decision 0028), but what the file says
about who wrote it is not. Trimming waits for the version each device's file
shows it holds, and a file under one device's name that spoke for another
could hold trimming back for good, or let it run past what that device
holds. Only a holder of the key can write such a file, but a key can leak.

## Decision

A device's file is that device's: the version vector it shows is recorded as
what the device its path names holds, and nothing in it speaks for any other
device. An old-format `.json` file whose `written_by` names a device other
than its path's is refused as a damaged file, and its watermarks are bounded
by the newest write of each device the folder shows, so a claim past every
write closes nothing.

## Consequences

One planted file can hold back or speed up only the trim of the device whose
name it takes. A key holder can still close what any device can, by writing
the delete that device would.
