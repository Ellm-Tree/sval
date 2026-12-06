# Sval — Extensions that Sval's changes break

**Status:** Built.
**Date:** 2026-10-16
**Author:** John Postlethwait

---

## 1. What this is

Sval keeps Firefox's front end so WebExtensions keep working (main spec §2).
It also replaces parts of that front end. Most extensions do not notice. Some
lose the thing they exist to do:

| Sval change | Effect on the extensions API |
|---|---|
| No themes (decision 0093) | A theme cannot change Sval's colours. |
| No containers (isolated workspaces §9) | `contextualIdentities` calls reject, because `privacy.userContext.enabled` is locked off. `create` checks no pref, so it still makes a container. `cookieStoreId` shows Sval's private workspace jars, as `firefox-container-<id>`, and `tabs.query` finds a workspace's tabs by it. |
| Sval owns the tabs (decisions 0049–0051) | `browser.tabs` works, but switching workspace closes the outgoing tabs and they come back with new ids. Tabs of inactive workspaces are not Firefox tabs, so queries never see them. |
| Sval's tab panel | Draws its own rows, so it must honour `tabs.hide` itself (§5). |
| History sidebar restyle | Hides the sidebar switcher, the usual way into an extension's `sidebar_action` panel (§6). |

## 2. Rule

Sval decides from what an extension asks for, never from a list of extension
ids. Sval keeps no list of known extensions.

1. **Refused.** Themes.
2. **Installed, with a warning.** Any extension whose manifest asks for the
   `tabHide` or the `contextualIdentities` permission.
   - `tabHide`: such extensions manage tabs as groups or sets, and Sval's
     workspaces change what they see.
   - `contextualIdentities`: Sval has no containers, so the extension's
     containers calls fail. Many extensions use containers only as an extra,
     such as one that copies a tab's container name when the API exists and
     catches the error. The rest of such an extension works. The add-on's
     startup turns containers on, which the pref lock from isolated
     workspaces §9 ignores, so no isolated workspace's tab or jar is touched.
3. **Installed, silently.** Everything else.

Tab-strip replacements that ask for neither permission (Tree Style Tab,
Sidebery) fall in tier 3. They work, alongside Sval's panel.

`SvalExtensionCompat.sys.mjs` implements these rules.

## 3. Refused

The add-on manager's install listener cancels the install: in
`onDownloadEnded`, before Firefox's install prompt, for a download, and in
`onInstallStarted` for an install from a file. A doorhanger on the extensions
button says why (messages spec §6). An update check for an extension the user
already turned off is cancelled without one.

No `ExtensionSettings` policy, for the reason in decision 0093.

## 4. Warned

The install completes as usual, including Firefox's permission prompt. Then
Sval opens the extensions panel on a notice (messages spec §6) with
**Remove** and **Keep** buttons. For `tabHide` it says the extension sees
only the current workspace's tabs, and for `contextualIdentities` that Sval
has no containers, so the parts of the extension that use them won't work.
An extension asking for both gets one notice that says both. Remove
uninstalls it. The answer is recorded per extension id. An unanswered
warning shows again at the next start, which also warns of an extension a
profile imported from Firefox brought with it.

## 5. Hidden tabs

`browser.tabs.hide()` hides a tab without closing it; it keeps running.
Firefox's tab strip drops it, and so does Sval's panel.

- A tab with `hidden` set does not render in the panel. Its tree node stays.
- `TabHide` and `TabShow` re-render the affected row.
- A hidden tab is not offered by tab switching, search over open tabs, or
  "next tab" navigation in the panel, matching Firefox's strip.
- Selecting a tab shows it, as in Firefox (`gBrowser` unhides a tab on
  selection).
- Firefox shows every tab an extension hid when that extension is disabled or
  removed. Sval relies on that and adds nothing.

## 6. Extension sidebars

Firefox's sidebar shows one panel at a time; a dropdown in its header (the
switcher) moves between them. Sval hides that switcher
(`SvalHistorySidebar.sys.mjs`), which leaves an extension's sidebar reachable
only through its own toolbar button, its own shortcut, or View → Sidebar
(hidden until Alt on Windows and Linux).

The switcher shows while at least one installed, enabled extension declares a
`sidebar_action`. It lists:

- History, so the user can get back to Sval's history sidebar;
- every extension sidebar.

Bookmarks stays out (Favorites replaces it, decision 0099) and so does Synced
Tabs. The switcher hides again when the last such extension is disabled or
removed.

## 7. Tests

- A theme install is cancelled, from a file and from a download, and shows
  its doorhanger.
- A `contextualIdentities` install completes and shows its warning, and an
  installed one stays on and is warned of at startup. An extension asking
  for both permissions gets one warning.
- With an isolated workspace open, a `contextualIdentities` extension's
  `contextualIdentities.query` rejects inside the extension, and the
  workspace's tab, jar and cookie stay.
- A `tabHide` install completes and shows the warning once. Remove uninstalls.
- An ordinary extension installs with no notice.
- `tabs.hide` removes the row from the panel; `tabs.show` and disabling the
  extension bring it back; selecting the hidden tab shows it.
- With a `sidebar_action` extension enabled the switcher shows History and the
  extension's panel, with no Bookmarks or Synced Tabs; disabling it hides the
  switcher.

## 8. Not in scope

- Theme accent colours.
- Reordering extension buttons in the fixed toolbar.
- `sessions.getRecentlyClosed`, which Sval degrades by keeping no closed-tab
  history (decision 0013).
