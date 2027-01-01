# A shared folder in OneDrive, Google Drive or on a WebDAV server

**Status:** Approved, being built.
**Date:** 2026-12-26
**Author:** John Postlethwait
**Builds on:** `2026-11-25-desktop-connectors-design.md` (SMB and Dropbox on the
desktop), mobile spec §8.1, decision 2650.

## 1. What this is

Sval reaches a folder on an SMB share or in Dropbox by itself. This adds three
more places, built and shipped in this order:

1. **OneDrive**, designed in full here (§3 to §6).
2. **Google Drive** (§7).
3. **WebDAV** (§8), which covers Nextcloud, ownCloud and many NASes.

Each works on the desktop, the iPhone and Android. The engine, the sync passes
and the files in the folder don't change. A folder that one device reaches
through a provider's API and another through that provider's desktop app is
the same folder, except in Google Drive (§7.1).

Statements marked **(check)** come from no document that settles them. §9's
first step tests each against a real account before code depends on it.

## 2. What the three share

### 2.1 One Rust crate

The helper and the phones each have their own Dropbox and SMB code today.
Three more providers would mean six more connectors, so new ones are written
once, in a crate both link: `tools/sval-cloud`.

- **The interface is the helper's `Store` trait** (`remote/mod.rs`), moved into
  the crate with `Child`, `Kind` and `RemoteError`. It already has what both
  callers need: list, read, write, rename without replacing, and remove.
- **One HTTP layer:** `ureq`, with the TLS choice each platform has today,
  the timeout, JSON reading, parallel reads, renewing an access token once
  on a 401, and waiting out `Retry-After` (§4.4).
- **The helper's Dropbox store moves in** as the first user of that layer.
- **SMB stays in the helper, and the phones keep their SMB and Dropbox
  connectors.** They work, and rewriting them adds nothing for a user.

`sval-folder` uses the crate directly. `sval-mobile` wraps it in one UniFFI
object, `CloudFolder`, with the calls `DropboxFolder` has, so a new provider
adds no new Swift or Kotlin folder type.

### 2.2 Sign-ins that renew themselves

Dropbox's refresh token stays the same for good. Microsoft returns a new one
at each use, and one lasts 90 days for most accounts. A device that kept only
its first token would be signed out after 90 days, even if it synced daily.

- **The crate reports a renewed token**, and the app that keeps the sign-in
  saves it. On the desktop, the helper's answer carries `renewedAuth`, and
  `SvalSharedFolder` hands it to `SvalRemoteFolder`. On the phones, the app
  asks `CloudFolder.renewedSignIn()` after a pass.
- **Sval saves one at most once a week.** Microsoft says using a refresh token
  doesn't revoke it, so the saved one stays good, and a Mac's Keychain isn't
  written every hour.
- **It's saved only over the sign-in it came from**, so a pass that ends after
  the user changes folders can't bring the old sign-in back.
- **`Stores` keeps a connection across a renewal**, so its cache survives.

A device that hasn't synced for 90 days asks the user to sign in again, through
the message a refused sign-in shows today. An organization can set a shorter
time.

### 2.3 Asking what changed before listing

Each shared step lists every document's directory, every 30 seconds. Dropbox
allows that. Microsoft and Google both limit the total for all of an app's
users together, so it doesn't scale there:

| | Limit | One device today | Asking first |
|---|---|---|---|
| OneDrive for work | 1,250 units a minute per organization of up to 1,000 licenses | about 25 units a minute, so about 50 devices | 2 units a minute, so about 600 devices |
| Google Drive | 1,000,000 units a minute for all of Sval | about 1,000 units a minute, so about 1,000 devices | 10 units a minute, so about 100,000 devices |

The estimates assume five documents and two steps a minute, with nothing
changed. They are arithmetic from the published costs, to be measured in §9.

So `Store` gains `changed()`. A step asks it once. If nothing changed, the
crate answers the step's listings from the ones it holds. Every pass still
runs, at the same times and with the same result, and a test runs the same
history with and without this and compares every answer. Sval's own write drops
the listings it holds, and any error drops all of them.

### 2.4 Sign-in

Each provider uses OAuth 2 with PKCE. Sval's app ids are public, and Sval runs
no server. WebDAV has no OAuth and is covered in §8.

`SvalDropbox.sys.mjs` becomes `SvalCloudSignIn.sys.mjs`: the Peek, the page
watch, the state check and the code exchange, with a small record per provider
for its addresses, scopes and redirect.

| | Where the page opens | How Sval gets the code |
|---|---|---|
| Desktop | a Peek | Sval stops the load of the redirect address and reads the code from it |
| iPhone | `ASWebAuthenticationSession` | the system hands back the custom-scheme address |
| Android | a GeckoView session, as Dropbox's | `onLoadRequest` refuses the redirect address and reads the code |

On the desktop and Android the redirect address is `http://localhost/...`,
which Microsoft allows for native apps. Sval never opens that address, so
nothing has to listen on a port. Dropbox's redirect always arrives as a 302. A
provider's page may instead navigate there itself, so the desktop also checks
each request as it starts **(check)**.

### 2.5 Errors

`RemoteError` stays as it is. The phones' `ConnectorError` gains `CloudSignIn`
and `CloudUnreachable`, each naming its service, so a later provider adds no
cases. Android's `is_unreachable` and the iPhone's two matches in `Sync.swift`
take the new case.

## 3. OneDrive: the account and the permission

- **One app registration** in Microsoft Entra, for personal, work and school
  accounts, as a public client with no secret. Sign-in uses the `common`
  endpoint.
- **Scopes: `Files.ReadWrite` and `offline_access`.** This lets Sval read and
  change all of the user's own files, as Dropbox's does, and Sval uses only
  the folder they choose.
- **The app-folder scope is rejected.** `Files.ReadWrite.AppFolder` would limit
  Sval to `Apps/Sval`. A user whose computers already sync through another
  OneDrive folder couldn't join from a phone.
- **Publisher verification** is free and needs a verified Microsoft partner
  account. Without it, many organizations' users can't approve Sval
  themselves. Some organizations require an administrator either way, and
  Microsoft's page says so when it happens.
- **Only the user's own OneDrive.** SharePoint libraries and folders shared by
  someone else are left out. A shortcut to a shared folder is treated as a
  link, which every connector already refuses.

## 4. OneDrive: the connector

The root is `onedrive:/folder...`, with each segment percent-encoded as in
Dropbox's. The sign-in is `{ refreshToken, savedAt }`.

### 4.1 Calls

All are Microsoft Graph v1.0 under `/me/drive`, by path.

| `Store` | Graph |
|---|---|
| `kind` | `GET root:/path`, where a 404 means nothing is there |
| `list` | `GET root:/path:/children`, following `@odata.nextLink` |
| `read_all` | `GET root:/path:/content`, eight at a time |
| `write` | `PUT root:/path:/content`, which replaces by default |
| `rename_new` | `PATCH root:/path` with the new parent and name |
| `remove_file`, `remove_dir` | `DELETE root:/path`, after checking a directory is empty |
| `make_dirs` | `POST .../children` for each missing folder |
| `changed` | `GET root/delta` with the last token |

- **A file's version is its `cTag`**, which changes only with its content.
- **Size is no problem.** A single `PUT` takes 250 MB, and Sval's largest file
  is 32 MB.
- **A download is a redirect** to a short-lived address on another host. The
  crate follows it itself, over HTTPS only, and leaves out the access token.
- **Names are safe.** Sval's are hex and a few fixed words. The folder chooser
  never offers a name OneDrive refuses, since it lists folders that exist.

### 4.2 Never replacing on a move

Sval's set-aside copies depend on a move that refuses to overwrite. Graph
documents `conflictBehavior=fail` for creating items and doesn't mention moves.
So the connector uploads a copy to the new name with `fail`, then deletes the
old file with `If-Match`, which Graph refuses if the file has changed since. A
move cut short leaves both files. The next try finds its own bytes at the new
name and only deletes the old file.

### 4.3 What changed

`delta?token=latest` gives a starting token without reading the drive. Later
calls return what changed since. OneDrive reports the whole drive, by item id
and with no paths, so the connector keeps the ids of the folders it has
listed. A change counts when the item, or its parent, is one of them. A user
working on other files in OneDrive causes no extra listing. A 410 means the
token is too old, so the connector lists afresh and takes a new one. The
answer names the user's other files too. Sval reads only the ids from it, and
keeps and logs nothing else.

### 4.4 Limits

A 429 or 503 carries `Retry-After`. The crate makes no call to that account
until the time has passed, and answers `Unreachable` meanwhile. The indicator
stays quiet for one missed step, as it does today.

### 4.5 What stays in OneDrive

A file Sval deletes goes to the OneDrive recycle bin, and OneDrive may keep
older versions of a file. Both are sealed with the sync key. The same is true
of a OneDrive folder synced by its desktop app today.

## 5. OneDrive on each platform

### 5.1 Desktop

- Settings' Sync card and first run's join step gain **A folder in OneDrive…**,
  with OneDrive's blue cloud beside the name, as Microsoft's OneDrive branding
  guidelines allow.
- Dropbox's folder browser becomes one dialog for every cloud provider. It
  takes the provider's name. **New folder…** stands above the list, at its
  right, and Back at the start of the row of buttons. Loading, an empty
  folder, a failure and the row that names a new folder all show inside the
  list.
- An SMB folder is chosen in the same dialog. The SMB form asks for the
  server, the share and the sign-in, **Connect** opens the dialog on the
  share, and Back at its top returns to the form.
- **New folder…** makes a folder in the one shown, for every service. The
  list stays where it is, with the new folder in it, and the user opens it.
- A first sync that runs out of time shows as syncing for up to five minutes,
  and goes on from what the last step wrote. OneDrive's files are looked up,
  listed and written several at a time. Dropbox refuses commits made at once,
  so its files are uploaded together and committed in one call.
- A provider that answers with a refusal is never reported as a lost
  connection. The log keeps the status and the provider's error code, and
  leaves out its message, which can name the user's files.
- `SvalRemoteFolder` gets one table of cloud providers, keyed by root prefix,
  in place of its Dropbox branches.
- The helper's protocol goes to 3, so an older helper refuses the new root.

### 5.2 iPhone and iPad

- `Source` gains `.cloud(service, root)`. `CloudShared` and `CloudSettings`
  follow the Dropbox types, and the refresh token is kept in the Keychain.
- `DropboxStep` becomes `CloudStep`, used for both, with sign-in, folder
  chooser and errors as they are.
- The redirect is `msauth.app.sval.ios://auth`, Microsoft's format for iOS.
- **Noticing changes:** Graph has no long poll like Dropbox's. While Sval is
  open, `CloudWatcher` calls `changed()` every 10 seconds and starts a pass on
  a yes. `ChangeWatcher` runs it like the other two. In the background,
  nothing polls, as today.

Graph also offers change notices over Socket.IO, with no server of Sval's. That
needs a WebSocket client in the crate, so it waits until 10 seconds proves too
slow.

### 5.3 Android

- `CloudFolder` and `CloudWatcher` are the same Rust objects, through the
  Kotlin bindings. `Source.Cloud` joins `Dropbox`, `Server` and `Device`.
- `DropboxIntro`, `DropboxSignIn` and `ChooseFolder` in `FirstRun.kt` take the
  provider as a parameter. The token goes in `Secrets.kt`.
- `CloudFolder` gets one line in `shared_folder.rs` to become a `SharedFolder`,
  and its `shared_folder` call joins the Swift exclusions in `uniffi.toml`.
- A Microsoft account that signs in only with a passkey may not work until
  Google approves Sval as a browser that can use passkeys on Android.

**Working beside the Android branch.** `android-geckoview` isn't merged, and it
owns `shared_folder.rs`, `syncer.rs` and `uniffi.toml`. The crate and
`CloudFolder` land on `main` with the iPhone work, touching none of those
files. The Android session merges `main` and adds the Kotlin side on its own
branch.

## 6. OneDrive: privacy, hosts and docs

- **Hosts, all opt-in** in `allowed-hosts.txt` and spec §10.9:
  `login.microsoftonline.com`, `graph.microsoft.com`, and the hosts downloads
  come from. Those are `my.microsoftpersonalcontent.com` and
  `*.files.1drv.com` for a personal account, and `*.sharepoint.com` for a work
  or school one. The sign-in page loads others, such as `login.live.com`.
- **Logs** hold status codes and error names, never a path, address, account or
  token.
- **Text that changes:** the sync docs pages, the privacy page, the features
  page, and the App Store listing and privacy answers. Each is gated on the
  release that ships it.

## 7. Google Drive

### 7.1 The permission

Sval asks for `drive.file` alone. It reaches the files Sval made and the ones
the user hands to Sval, and nothing else in their Drive. Google classes it as
non-sensitive, so the restricted-scope review and the yearly security
assessment don't apply. The full `drive` scope is out: Google allows it only
for certain kinds of app, and bans using it for "Backup of user or app content
from a developer's app or project to Drive".

What follows from it:

- **Sval makes the folder.** The list shows the folders Sval made, on any
  device, and New Folder makes another. Google's own picker can hand over an
  existing folder, and Sval can then write there, but the files already in it
  stay hidden. A folder that Google's desktop app syncs for another device
  would look empty and start a second, separate sync, so Sval doesn't offer
  the picker.
- **Every device goes through Sval's connector.** Sval can't see files that
  Google's desktop app uploaded, so a device can't share the folder by
  syncing through that app's copy of it.

Tested on 2026-12-31 against a Google Workspace account, with a desktop and an
iOS client id from one Google Cloud project: each lists, reads and removes the
files the other made, and the desktop reads what the iPhone replaced.

`drive.item`, which the Cloud console describes as specific folders "including
their contents", would lift both limits. Google grants it, but on that date the
Drive API refused every call made with it, and no Google document mentioned it.

Google refuses sign-in inside an "embedded user-agent" the developer controls.
On 2026-12-31 its sign-in page worked in a Peek on a Mac.

### 7.2 What differs from OneDrive

- **Files have ids, and names can repeat.** Two devices that create the same
  folder at once make two folders with one name. The connector lists both as
  one directory, and writes to the older. Every device picks the same one, by
  creation time and then id. The root stays a path, `googledrive:/folder`.
- **What changed:** `getStartPageToken` costs 5 units, against 100 for a list.
  If the token it returns hasn't moved, nothing changed. On 2027-01-01 a new
  file was listed after about half a second and in the change feed after about
  one.
- **A phone's every look asks what changed**, and a sync pass asks once for all
  of its own (`CloudFolder::begin_pass`). Every provider on the phone works so.
- **The refresh token doesn't change**, but stops working after six months
  unused, and past 100 sign-ins for one account.
- **Desktop** redirects to a loopback address, which Sval stops as in §2.4.
- **The desktop's client secret is added at build time.** Google refuses a
  desktop app's token requests without one, and its OAuth policies bar it from
  a public repository. `scripts/stage-program.py` reads it from
  `~/.config/sval/google-drive-client.secret` and compiles it into
  `sval-folder` alone, so the helper also trades the sign-in's code. A build
  without the file can't sign in to Google Drive. **iPhone** uses a custom scheme, which Google still supports on iOS.
- **Android can't use the web sign-in.** Google has ended custom schemes there
  and deprecated the local address for phones. The supported way is Google
  Play services, which gives the app short-lived access tokens and no refresh
  token. The crate therefore accepts access tokens from the app as well. The
  Play services library isn't open source, so the F-Droid build would need a
  replacement or would ship without Google Drive.

## 8. WebDAV

- **The root** is `webdav://user@host[:port]/path`, and the sign-in is a
  password. The connection dialog is SMB's, with one address field in place of
  server, share and folder. A Nextcloud's root has the scheme `nextcloud://`,
  so Sval knows to name it and to open its page again when a sign-in ends.
- **HTTPS only**, because the password travels with each request. The crate
  trusts the certificates the device trusts, so a home server with its own
  certificate authority works once the device has that authority installed. On Android
  the crate trusts only the public authorities until the app hands it the JVM
  that Android's own check needs.
- **Redirects aren't followed**, since one could take the password to another
  host. The exception is a server that wants a `/` after a directory's name.
- **Nextcloud** gives each app its own password through its login flow, which
  also handles two-factor sign-in. It's a choice of its own beside the WebDAV
  one, and asks only for the server's address before that page opens. Telling
  a Nextcloud by its address instead would swap the form's fields on something
  the user can't see. ownCloud has no such flow and uses the WebDAV form.
- **Writes** go to a temporary file, then `MOVE` with `Overwrite: T`, because
  WebDAV doesn't promise that a `PUT` lands whole. The server deletes the old
  file before that move (RFC 4918 §9.9.3), so a reader can find none for an
  instant. A sync passes over a missing file, and a device writes its own
  again, where a damaged one of its own would stay. A move that must not
  replace uses `Overwrite: F`.
- **Nextcloud and ownCloud take a plain `PUT`**, told by `remote.php` in the
  path. They write it beside the old file and rename it into place themselves.
- **A server behind a proxy that adds HTTPS** can refuse every move. It knows
  itself by another scheme and port, so it takes the address a file is moved to
  for another server's and answers 502. From then on Sval uploads each file to
  its own name, which Apache stores whole, and moves by a copy and a delete.
- **Missing directories are made one at a time**, before the files in them. A
  Nextcloud locks a directory while it's made and refuses every other call for
  it.
- **A file's version** is its `ETag`, once the file's last change is more than
  a second old by the server's clock. Apache and Nextcloud make theirs from
  the time in whole seconds, so two writes in one second can share one. Until
  then, and with a weak `ETag` or none, the file is read each time.
- **`changed()` always says yes**, since WebDAV has no standard way to ask. The
  server is the user's own, so no shared limit applies.
- The user names the server, so no host joins the allowed list.

## 9. Order of work

| | What lands | Needs first |
|---|---|---|
| 0 | Nothing. A test program checks each **(check)** for OneDrive | The Entra app registration, and a test Microsoft account, personal and, if possible, work |
| 1 | `tools/sval-cloud`, with the helper's Dropbox store moved in. No change a user sees | |
| 2 | OneDrive on the desktop, with its docs | A look at the built UI before the pull request |
| 3 | OneDrive on the iPhone and iPad | The same |
| 4 | OneDrive on Android, on the Android branch | The same |
| 5 | Google Drive, on all three | A look at the built UI before the pull request |
| 6 | WebDAV, on all three | |

Publisher verification starts with step 0 and must be done before step 2
ships.

## 10. Tests

- **One suite for every `Store`**, run against a local server that answers as
  each provider does: a missing folder, paging, a renewal, a 401, a 429, a
  move onto an existing file, and a file that grew while being read.
- **Listings from memory** match fresh ones over the same random history of
  writes by two devices (§2.3).
- **Renewed sign-ins:** saved once a week, never over another folder's, and a
  refused one asks the user to sign in.
- **Sign-in on the desktop** against a local page that redirects with a 302, and
  one that navigates by script.
- **By hand, with real accounts**, since no CI can: `acceptance-two-devices.md`
  gains a run with one device on the API and another on the OneDrive desktop
  app, sharing one folder.

## 11. Sources

- Microsoft: [refresh tokens](https://learn.microsoft.com/en-us/entra/identity-platform/refresh-tokens),
  [redirect addresses](https://learn.microsoft.com/en-us/entra/identity-platform/reply-url),
  [publisher verification](https://learn.microsoft.com/en-us/entra/identity-platform/publisher-verification-overview),
  [upload](https://learn.microsoft.com/en-us/graph/api/driveitem-put-content?view=graph-rest-1.0),
  [delta](https://learn.microsoft.com/en-us/graph/api/driveitem-delta?view=graph-rest-1.0),
  [throttling](https://learn.microsoft.com/en-us/sharepoint/dev/general-development/how-to-avoid-getting-throttled-or-blocked-in-sharepoint-online).
- Google: [scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth),
  [allowed uses](https://developers.google.com/workspace/workspace-api-user-data-developer-policy),
  [picker](https://developers.google.com/workspace/drive/picker/guides/overview-desktop),
  [native apps](https://developers.google.com/identity/protocols/oauth2/native-app),
  [sign-in policy](https://developers.google.com/identity/protocols/oauth2/policies),
  [quotas](https://developers.google.com/workspace/drive/api/guides/limits).
- Nextcloud: [login flow](https://docs.nextcloud.com/server/latest/developer_manual/client_apis/LoginFlow/index.html),
  [WebDAV](https://docs.nextcloud.com/server/latest/developer_manual/client_apis/WebDAV/basic.html).
