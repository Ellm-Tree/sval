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
| Sval's groups | `tabGroups`, `tabs.group` and a tab's `groupId` read and edit Sval's groups, and Firefox's tab groups are gone (§9). |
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
- xpcshell: the colour each group reports, the innermost group of a nested
  tab and of a split's tab, the order of a Workspace's groups, stable ids,
  the changes between two views of a window, and which groups a move
  leaves empty.
- browser-chrome: `tabs.group` makes a group in the first tab's place with
  its tabs in order, `tabs.group` with a `groupId` adds a tab at the end,
  `tabs.ungroup` moves a tab to just after its group, a group an
  extension's move leaves empty is deleted, `tabGroups.update`
  renames, recolours and folds, a custom colour named back stays,
  `tabGroups.move` moves a group last, the events fire for each, and a tree
  edit from outside the API fires them too. Another Workspace's groups stay
  hidden until a window shows it, and a closing window removes its groups.
  Grouping a tab that is in a group, again and again, leaves one flat group
  and deletes each old one.

## 8. Not in scope

- Theme accent colours.
- Reordering extension buttons in the fixed toolbar.
- `sessions.getRecentlyClosed`, which Sval degrades by keeping no closed-tab
  history (decision 0013).

## 9. Tab groups

Firefox's tab groups live in the tab strip, which Sval hides, so a group an
extension made there was one the user never saw. Firefox's `tabGroups` API
and the group parts of `tabs` (`tabs.group`, `tabs.ungroup`, `Tab.groupId`,
`tabs.query({groupId})` and `tabs.onUpdated`'s `groupId`) work on Sval's
groups instead (`SvalExtensionGroups.sys.mjs`, `ext-tabGroups.js`,
`extension-tab-groups.patch`). Firefox's schema and permission stay.

**What an extension sees.**

- A window's groups are every group in the Workspace the window shows,
  groups inside groups included. Other Workspaces' groups stay hidden, as
  their tabs are (§1).
- A tab's group is the innermost group that holds it. A tab in a split is
  in the split's group.
- A group's `title` is its name, and `collapsed` is whether the Workspace
  panel on this device folds it.
- Firefox's nine colours are Sval's presets, Firefox's "grey" being Sval's
  "gray". Black, a custom colour or no colour reports the nearest of the
  nine by hue and chroma (`SvalColor.nearestPreset`), and no colour reports
  grey.
- A group's id is an integer handed out the first time the API meets the
  group, and stays the same while Sval runs.

**What an extension changes.** Each change is one batch of the Workspace
tree, the batch the panel writes for the same act (`SvalPanelModel`'s
`newGroupOps` and `moveOps`), so it syncs to the user's other devices.

- `tabs.group({tabIds})` makes a group holding the tabs in the order given.
  For a first tab in no group, the group takes the tab's place. For a first
  tab in a group, the new group goes right after that group, beside it and
  never inside it, since Firefox's groups never nest and grouping a tab
  takes it out of its old group. The group has no name, so the panel shows
  it as "Untitled group", and it starts open. A tab in a split brings the
  whole split.
- `tabs.group({tabIds, groupId})` moves the tabs into the group, at its end,
  where Move to group files them.
- `tabs.ungroup` moves each tab out of its group to just after the group,
  in the order the panel draws them. A tab of a group inside a group lands
  in the outer group.
- A group an extension's `tabs.group` or `tabs.ungroup` leaves with no
  children at all is deleted in the same batch, and `onRemoved` reports it,
  as Firefox removes a tab group the moment it holds no tab. A group left
  holding only a group stays, and so does the group the tabs go into. A
  group the user empties in the panel stays.
- `tabGroups.update` renames, recolours and folds a group. A colour the
  group already reports writes nothing, so a custom colour stays when an
  extension names back the colour it read.
- `tabGroups.move` moves a group among the nodes of its parent, ahead of
  the tab at `index` among the Workspace's other tabs in the order the
  panel draws them, or last for -1.
- Tabs and groups stay in their window, since another window shows another
  Workspace. `tabs.group` refuses tabs of more than one window or a
  `windowId` other than their own, and `tabGroups.move` refuses another
  window.

**Events.** `tabGroups.onCreated`, `onUpdated`, `onMoved` and `onRemoved`,
and `tabs.onUpdated`'s `groupId`, fire for a change from any source: the
extension, the panel, an edit another device synced, or a fold. Each
compares a window's groups as last reported with its groups now, whenever
the tree is read anew, the window shows another Workspace, or a fold
changes. A window that shows another Workspace reports the old one's groups
removed and the new one's created, as its tabs close and open. A closing
window reports its groups removed with `isWindowClosing`.
