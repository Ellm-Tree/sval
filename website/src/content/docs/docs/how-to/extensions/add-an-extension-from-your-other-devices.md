---
title: Add an extension from your other devices
description: Install an extension you already use on another device, from the list Sval keeps in Settings › Extensions.
since: 0.1.0-rc.13
---

You can add the extensions you use on your other devices to this device,
from a list in Settings › Extensions. Sval installs an extension from the
list only when you add the extension.

You set up uBlock Origin on your laptop and want the same blocking on your
desktop.

## Steps

1. Open Settings › Extensions.
2. Under On your other devices, select **Add** next to the extension.
3. In the prompt that lists what the extension can do, select **Add**.

The extension moves to the Installed extensions list with the settings the
extension keeps in sync storage, and turns on or off to match your other
devices.

## Details

- The list shows only the extensions you installed from
  addons.mozilla.org, and leaves out extensions installed from a file or by
  your workplace.
- The extensions menu shows a notice when the list gains an extension you
  haven't been told about. **Don't Show Again** turns the notice off on
  this device, and the list stays in Settings › Extensions.
- When you turn an extension off or on, the extension follows on each
  device that has the extension.
- The list shows your themes from addons.mozilla.org too. A theme's prompt
  has only the **Add** button, with no list of what the theme can do. The
  theme you turn on is on for each device that has the theme. When you
  remove a theme while another device is syncing, Sval asks whether to
  remove the theme from this device only or from all your devices.
- When you remove an extension while another device is syncing, Sval asks
  whether to remove the extension from this device only or from all your
  devices. An extension you remove from this device alone is listed under
  On your other devices on this device.

## If something goes wrong

- **Sval couldn't add the extension.** Sval couldn't download the
  extension from addons.mozilla.org. Check your internet connection, then
  select **Add** again.

## Related pages

- [Install an extension](/docs/how-to/extensions/install-an-extension/)
- [Remove an extension](/docs/how-to/extensions/remove-an-extension/)
- [How sync works](/docs/explanation/sync/)
- [Extension settings and controls](/docs/reference/extensions/)
