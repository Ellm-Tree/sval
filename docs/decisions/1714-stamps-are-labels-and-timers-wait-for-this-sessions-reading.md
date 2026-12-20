# 1714. Stamps are labels, and timers wait for this session's reading

**Status:** Accepted on 2026-12-16. Specified in
`2026-12-16-loro-sync-design.md`.

## Context

Sval uses time in two ways. Synced data carries stamps, such as when a tab
was last touched or archived, which people read. Timers act on data: the
idle-tab archive, the Archive's expiry, the sweep of idle agent Workspaces
and the expiry of backups. A wrong clock in a stamp shows a wrong time. A
wrong clock in a timer archives or deletes something early, on this device
and through sync on every other. Any device's clock may be off by any
amount, in either direction, at any time (decision 0135).

Other browsers that sync take time from their sync server: Firefox Sync from
`X-Weave-Timestamp`, Chromium from server-assigned versions. Sval syncs
through a folder and has no server of its own.

## Decision

- **A synced stamp is a label.** It is written with corrected time: the wall
  clock minus the difference Remote Settings measures against its server's
  `Date` header on every poll (`services.settings.clock_skew_seconds`),
  following the monotonic clock between readings. A device's stamps only move
  forward. No merge reads one.
- **A timer reads corrected time and a record this device keeps.** Each
  timer reads this device's private record of the corrected time at which
  it saw each item change, which never syncs. An item learnt from another
  device is recorded when it arrives. No timer reads a synced stamp, so no
  other device's clock makes a timer act.
- **Until Remote Settings has measured the clock in this session, no timer
  acts.** The difference saved from the last session is stale when the
  computer's clock moved while Sval was closed. Nothing is archived,
  expired, swept or deleted by age. Backups still go by their count limit.
- **The iPhone's timers read its own clock.** It contacts no time server.
  A phone clock off by days moves its timers only when another rare event
  meets it, such as a peer offline for a month, and that pair is accepted.
- **Nothing waits for a reading but the timers.** A device that has none
  stamps its labels with its wall clock and publishes and merges at once,
  since no merge reads a label. When its first reading arrives, it pulls its
  own labels later than corrected time back to corrected time. Until the
  session's first reading Sval polls Remote Settings itself at startup, after 30 seconds, then at
  doubling intervals up to 30 minutes, and at once when the network comes
  back or the computer wakes. It never polls inside a backoff the server
  asked for.

## Consequences

A wrong clock on another device never archives, expires or sweeps anything
early here, and a computer clock moved while Sval was closed acts on
nothing until the next reading corrects it. A device that is off ages
correctly, since corrected time moves on while it is closed. A device that
can never reach the server syncs
as every other does, and keeps everything its timers would remove: its timers
wait. Fact stamps are never a logical clock, because a
person reads them.
