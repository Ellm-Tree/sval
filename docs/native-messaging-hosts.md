# Connect an extension to a desktop app

Some extensions talk to an app on your computer. A password manager's
extension, for example, asks its desktop app to unlock with Touch ID or
Windows Hello. The desktop app makes this possible by installing a small
file, called a native messaging manifest, where the browser looks for it.

Sval looks for these files in its own folders first, then in the folders
Firefox uses. A desktop app that sets itself up for Firefox works in Sval
with nothing to copy. When both places have a file for the same app, Sval
uses the file in its own folder.

## Where Sval looks

Sval looks in these places, in this order:

- **macOS:** `~/Library/Application Support/Sval/NativeMessagingHosts`,
  `/Library/Application Support/Sval/NativeMessagingHosts`,
  `~/Library/Application Support/Mozilla/NativeMessagingHosts`, then
  `/Library/Application Support/Mozilla/NativeMessagingHosts`.
- **Linux:** `~/.sval/native-messaging-hosts`,
  `/etc/sval/native-messaging-hosts`, `~/.mozilla/native-messaging-hosts`,
  `/usr/lib64/mozilla/native-messaging-hosts`, then
  `/usr/lib/mozilla/native-messaging-hosts`.
- **Windows:** Sval reads the registry key
  `Software\Sval\NativeMessagingHosts`, then
  `Software\Mozilla\NativeMessagingHosts`, first under `HKEY_CURRENT_USER`
  and then under `HKEY_LOCAL_MACHINE`. Each key inside names an app, and the
  key's default value is the path to the app's manifest.

## 1Password

1Password's desktop app connects only to browsers on its own list. Add Sval
to that list:

- **macOS and Windows:**
  1. Open and unlock 1Password.
  2. At the top of the sidebar, select your account or collection, then
     select **Settings**.
  3. In the sidebar, select **Browser**.
  4. Select **Add Browser**, then choose Sval.
- **Linux:** As root, add the line `sval` to
  `/etc/1password/custom_allowed_browsers`, then quit and reopen 1Password.

## When the app installed no file

Some apps install the file only when Firefox is on the computer. Without
Firefox, copy the file's text from the app's own help and save the text in
a file named after the app, such as `com.8bit.bitwarden.json`, in Sval's
folder:

- **macOS:** `~/Library/Application Support/Sval/NativeMessagingHosts`
- **Linux:** `~/.sval/native-messaging-hosts`
- **Windows:** Create the key
  `HKEY_CURRENT_USER\Software\Sval\NativeMessagingHosts\<name>`, named after
  the app, and set the key's default value to the path of the file.

If the folder is missing, create the folder.

## For administrators

To install a manifest for every user on a computer, put the manifest in
Sval's folder for all users:

- **macOS:** `/Library/Application Support/Sval/NativeMessagingHosts`
- **Linux:** `/etc/sval/native-messaging-hosts`
- **Windows:** `HKEY_LOCAL_MACHINE\Software\Sval\NativeMessagingHosts\<name>`

Sval reads managed storage files for extensions and PKCS#11 security module
files from the same places, in folders or keys named `ManagedStorage` and
`PKCS11Modules` (`managed-storage` and `pkcs11-modules` on Linux).
