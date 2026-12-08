# 3081. A synced extension is offered, never installed

**Status:** Accepted on 2026-12-07. Specified in
`docs/superpowers/specs/2026-12-07-extension-sync-design.md`.

## Context

A user who installs an extension on one device expects to find it on the
others, turned on or off as they left it, with its settings. Firefox Sync's
add-ons engine installs a synced extension on every device by itself.

Any device holding Sval's sync key can write the settings document, the
same threat decision 0133 answers for Safe Browsing. An extension can read
and change every site the user visits. If a synced entry installed itself,
a compromised device, or malware writing one device's prefs, could put
code with that reach on every device the user has.

## Decision

- **Which extensions the user has syncs, one setting per extension.** An
  extension qualifies on Firefox Sync's terms (`isAddonSyncable`): an
  extension in the profile, not sideloaded, installed from
  addons.mozilla.org. An enterprise policy's extensions and built-in
  extensions never sync. A theme qualifies on the same terms, as Firefox
  Sync carries themes with extensions.
- **A synced extension never installs itself.** Settings › Extensions lists
  the extensions on the user's other devices that this device lacks, each
  with Add. Add downloads the extension from addons.mozilla.org and installs
  it through Firefox's permission prompt, which names the extension and its
  permissions from the file that arrived. The synced name is another
  device's word, so the prompt is where the user consents.
- **The extensions menu says when there are extensions to add**, and
  Don't Show Again turns that notice off on the device for good. The list
  in Settings stays.
- **On and off follow the other devices**, for an extension that syncs. A
  sideloaded or policy-installed extension with the same id is never
  switched from another device. The theme that is on follows the same way:
  turning a theme on turns the one that was on off, so every device that
  has the theme ends on it.
- **Removing a synced extension asks where, while another device syncs:**
  from this device only, or from all devices. This device only leaves the
  other devices' copies and the extension's synced data alone. All devices
  removes the extension and its synced data from every device that has
  it, apart from a sideloaded or policy-installed copy, which another
  device's word never removes.
- **An extension's `storage.sync` data syncs, one setting per key.** Gecko's
  own store merges it, as it does for Firefox Sync, and tells the extension
  what changed. Two devices that change different keys of one extension
  both keep their change. `storage.local` stays on the device.

## Consequences

Adding an extension from another device takes one Add and one answer to the
permission prompt per device. A device that holds the sync key can list an
extension on the user's other devices, and can't install it. Changing an
extension's on/off from another device needs the extension to be the one
addons.mozilla.org signed for this profile.
