# 0116. Only a device's file in a document's directory is a peer

**Status:** Accepted on 2026-10-17. Specified in
2026-09-24-sval-browser-design.md, §6.2.

## Context

Listing peers by string prefix on the document's directory name, which has
no trailing `/`, fails. A cloud client that makes `<hashed> (1)/` or
`<hashed>-DESKTOP/` beside it puts those files in the listing, and a stray
file in the directory itself (`.DS_Store`, `<device> (1).json`) is opened too.
Each fails to decrypt and is reported as an error on every pass, forever.

## Decision

The engine lists `<directory>/`, and opens only a device's files: a
`<device>.json` directly in that directory, `<device>` being 32 lowercase hex
characters, or the same name with groups in parentheses before `.json`, as
in `<device> (1).json` or `<device>(1)(2).json`. Everything else there is
passed over without a report. A device file that will not open is still
reported, because it is a peer's state that this key cannot read or that is
damaged.

Sval never puts parentheses in a name, so a name with them is a cloud
client's copy of that device's file. iCloud for Windows can keep a device's
current file only under such a name, with nothing at `<device>.json`;
passing it over would leave that device's changes unread for as long as the
copy stays. A copy is opened against the device's own path, which its bytes
are sealed to, so it opens only if that device wrote it. Every copy of a
device's file is merged: an older copy beside a newer one changes nothing,
because the newer one's watermark covers everything the older one holds.

A host reads the files directly in `syncPrefix`'s directory, and reports a
file it could not read only when `isDeviceFile` says it is one.

## Consequences

- A copy of this device's own file is passed over. This device reads its
  own file by its exact name, and its document already holds what any copy
  of that file holds.
