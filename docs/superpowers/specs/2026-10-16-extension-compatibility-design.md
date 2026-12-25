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
| Sval draws its own chrome (decisions 0093, 0093b) | A theme colours Sval's own roles, and only its colours (§3). |
| Containers are isolated workspaces (decision 2137) | `contextualIdentities` makes, lists, changes and deletes the user's isolated workspaces (isolated tabs spec §6). `cookieStoreId` names a workspace's jar, as `firefox-container-<id>`, and `tabs.query` and `tabs.create` find and open a workspace's tabs by it. |
| Each private window has cookies of its own (private windows spec) | Each private window is a cookie store of its own, `firefox-private-<id>`, to an extension allowed in private windows. `cookies` reads and writes the store named alone. One copy of an extension runs for every window, as in Firefox, so an extension allowed in two stores can see both. |
| Sval owns the tabs (decisions 0049–0051) | `browser.tabs` works. Switching workspace hides the outgoing workspace's loaded tabs, as `tabs.hide` does, and they keep running: queries list them with `hidden: true`, their `index` counts in the window's, and switching back shows the same tabs with the same ids. A tab holding no page closes at the switch, and a hidden tab closes once its workspace has been out of sight three hours, sooner under Battery Saver (main spec §10.7). Either comes back as a new tab, with a new id, when a window shows its workspace again. |
| Sval's tab panel | Draws its own rows, so it must honour `tabs.hide` itself (§5). An extension's highlighted tabs are the tab on screen and the rows selected beside it (main spec §10.5): `tabs.highlight` and `tabs.update({highlighted})` select rows, and `tabs.onHighlighted` fires at each switch and each change of the rows selected. |
| Sval's pins (pins spec) | A pinned tab is a pin's page. `tabs.update({pinned: true})` and `tabs.create({pinned: true})` are the tab's Pin (pins spec §8.1), a pin at the end of the row, synced as any pin is, and `pinned: false` is the pin's Unpin. Pin is offered for a web page's tab only, so a call for any other tab changes nothing. A pin's page stands first in its window's tab order, as Firefox's pinned tabs do. |
| Sval's groups | `tabGroups`, `tabs.group` and a tab's `groupId` read and edit Sval's groups, and Firefox's tab groups are gone (§9). |
| History sidebar restyle | Hides the sidebar switcher, the usual way into an extension's `sidebar_action` panel (§6). |

## 2. Rule

Sval decides from what an extension asks for, never from a list of extension
ids. Sval keeps no list of known extensions.

1. **Installed, with a warning.** Any extension whose manifest asks for the
   `tabHide` permission: such extensions manage tabs as groups or sets, and
   Sval's workspaces change what they see.
2. **Installed, silently.** Everything else, theme add-ons and an extension
   asking for `contextualIdentities` included: its containers are isolated
   workspaces. Its startup turns Firefox's containers on, which the pref lock
   from isolated workspaces §9 ignores, so no workspace's tab or jar is
   touched.

Tab-strip replacements that ask for neither permission (Tree Style Tab,
Sidebery) fall in tier 2. They work, alongside Sval's panel.

`SvalExtensionCompat.sys.mjs` implements these rules.

## 3. Themes

A theme add-on's colours, and those an extension sets with `theme.update`,
colour Sval's own roles as a layer over the window's look on this device
(decision 0093b). `theme-colours-drawn-by-sval.patch` has
`LightweightThemeConsumer` hand each window's theme to
`SvalExtensionTheme.take`, which keeps it and answers with no theme, so
Firefox writes none of its variables, pictures or scheme into the window.
The consumer still picks a theme add-on's `dark_theme` variant by Settings ›
Theme and drops the theme under forced colours, and its
`windowlwthemeupdate` event has the panel draw the window again.

`SvalPanel.windowLookOf` lays the theme over the Workspace's look
(`SvalColor.extensionLook`): `frame` is the window's colour, exactly, in
place of the Workspace's (`{rgb}`, `SvalColor.windowTint`), and every
surface that follows a Workspace's colour follows it, a see-through window
staying see-through. A window in Sval's own palette keeps it unless the
theme sets a key that changes the look itself, when it takes the look of
Sval's own colour. The Edit dialog's card, the home page and the group
blocks follow the window's look.

| Key | Sval's role | Used when |
|---|---|---|
| `frame` | The window's colour | Always, alpha dropped |
| `tab_background_text` | The window's ink | It meets the body target on the window |
| `toolbar` | The header's button clusters | It stands off the window by the line target; else the solved wash |
| `toolbar_text`, `bookmark_text` | Ink in the clusters | It meets the body target on the cluster |
| `icons` | The header's controls' icons | It meets 3:1 on the window, the clusters and the address bar; else the text's ink |
| `icons_attention` | The downloads accent | It meets 3:1 on the window and the popups |
| `toolbar_field`, `toolbar_field_text` | The address bar and its text | Text that meets the body target on the field, else solved |
| `toolbar_field_text_focus` | The address bar's text while it has the focus | It meets the body target on the field |
| `toolbar_field_border` | The address bar's edge | It meets 3:1 on the window |
| `toolbar_field_border_focus` | The focus ring | It meets 3:1 on the window |
| `toolbar_field_highlight` (+ `_text`) | Selected text in the address bar | Text that meets the body target, else solved |
| `tab_selected`, `tab_text` | The selected row and its text | The colour differs from the window's; text that meets the body target, else solved |
| `tab_line` | The "you are here" accent | It meets 3:1 on the window |
| `button_background_hover`, `_active` | The washes of a hovered and a pressed control | Its wash differs from the selected row; alpha kept |
| `popup`, `popup_text`, `popup_border` | Every popup: menus, popovers, the Launcher's card | Opaque, on the window's ink side; text that meets the body target, else solved |
| `popup_highlight` (+ `_text`) | A menu's hovered item | Text that meets the body target, else solved |

Left out: `sidebar` and its keys, since Sval's sidebars and the Workspace
panel show the window through them and an extension's own sidebar page
paints itself; the separators; `ntp_*`; `frame_inactive`; `tab_loading` and
`tab_background_separator`, which Sval draws no part for; `color_scheme`
and `content_color_scheme`; and the pictures, `theme_frame` and
`additional_backgrounds`. A popup whose text would sit on the other side
from the window's keeps the window's popup colour, since what a popup
holds, the Launcher's rows and the system's own controls, takes the
window's scheme.

Private windows and agents' windows take no extension's colours.

The Workspace's and the group's Edit dialogs name the extension whose
colours show in place of the Workspace's or the group's, in a bubble above
the colours (`new-workspace.js`). The dialog saves the colour chosen and its
card shows it, and the window keeps the extension's colours.

Settings' Extensions category lists the theme add-ons the user installed
under the extensions, at `#extensions-themes`, each with a switch and
Remove. One theme is on at a time, as the add-on manager keeps it: turning
one on turns the others off, and turning the last off puts back the default
theme, which shows the Workspace's look. The add-on manager's built-in
themes are not listed: its default theme can be neither turned off nor
removed, and the others are Firefox's. about:addons' Themes list and a
theme's details lead to the section, and Settings › Appearance › Theme's
Manage themes opens it.

## 4. Warned

The install completes as usual, including Firefox's permission prompt. Then
Sval opens the extensions panel on a notice (messages spec §6) with
**Remove** and **Keep** buttons. It says the extension sees only the current
workspace's tabs. Remove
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

The sidebar shows one panel at a time (`SvalSidebar.sys.mjs`). Its top row,
a pill naming the sidebar showing and a circle that closes it, shows while
at least one installed, enabled extension declares a `sidebar_action`, over
every sidebar but Markup's, whose page has a head of its own. The pill's
menu lists:

- History, so the user can get back to Sval's history sidebar;
- every extension sidebar.

View → Sidebar (hidden until Alt on Windows and Linux) lists the same, and
shows only while an extension has a sidebar. Bookmarks stays out (Favorites
replaces it, decision 0099) and so does Synced Tabs. The row hides again
when the last such extension is disabled or removed. An extension's own
toolbar button menu, its row in the extensions menu and its shortcut also
open its sidebar.

## 7. Tests

- A theme set with `theme.update`, light and dark, colours each mapped
  surface with text that reads; text that would not read is solved; a
  partial theme keeps the Workspace's look elsewhere; a reset or removal
  gives the Workspace's look back; Settings › Theme still picks light or
  dark; private and agents' windows take none of it; the Edit dialogs
  name the extension; a theme add-on installs and its dark colours follow
  Settings › Theme.
- Settings' Themes lists an installed theme; its switch turns the theme on
  and the others off; with every theme off the window takes its
  Workspace's look; Remove asks and removes; about:addons' Themes and a
  theme's details, and Appearance's Manage themes, open the section.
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
  renames, recolours on this device and folds, a custom colour named back stays,
  `tabGroups.move` moves a group last, the events fire for each, and a tree
  edit from outside the API fires them too. Another Workspace's groups stay
  hidden until a window shows it, and a closing window removes its groups.
  Grouping a tab that is in a group, again and again, leaves one flat group
  and deletes each old one.

## 8. Not in scope

- A theme's pictures.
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
- `tabGroups.update` renames and folds a group. Its colour is drawn over
  the group's own on this device and never written into the tree
  (`SvalExtensionGroupColors`): the group reports it, and it goes when its
  extension is removed (decision 0093b). A colour the group already
  reports sets nothing, so a custom colour stays when an extension names
  back the colour it read.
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
