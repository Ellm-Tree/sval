# Sval — Isolated tabs

**Status:** Built: `SvalWorkspaceJar`, `SvalIsolatedTabs`, `SvalContainers`.
**Date:** 2026-12-07
**Author:** John Postlethwait

---

## 1. What this is

An isolated tab is one tab with a cookie jar of its own, inside any
Workspace (decision 2137). Two accounts on one site sit side by side, and a
sign-in made for one task goes when the tab does. An isolated pin is a pin
with a jar of its own. An isolated tab has no name or colour: naming is
grouping, and Sval's group is a Workspace, isolated or not
(isolated workspaces spec).

## 2. The model

- **A tab node carries the `isolated` lifecycle flag** a Workspace carries.
  The flag syncs. The jar is each device's own, made the first time it is
  needed, as an isolated Workspace's is (decision 0006).
- **The jar is a non-public identity named `sval.tab.<node id>`**
  (`SvalWorkspaceJar.tabJar`). A pin's is `sval.pin.<node id>`. Every path
  asks `SvalWorkspaceJar.userContextIdOfTab`: an isolated tab's own jar,
  else its Workspace's. Restore asks it per tab. `SvalTabs`' `#keepInJar`
  reopens a tab in any other jar at its address.
- **An isolated tab keeps its jar in every Workspace.** Moving it asks
  nothing, and inside an isolated Workspace it still has its own jar.
- **The island.** What a page in an isolated tab opens with a live opener
  stays in its jar, because Gecko gives such a window its opener's origin
  attributes and the page talks to it:
  - a window asked for with window features opens as Firefox's minimal
    popup window, as from any tab;
  - `window.open` with no window features, which opens a tab from any other
    tab, opens as the same popup window (`isolated-tab-popups.patch`);
  - a Quick Peek of one of its links (`svalKeepJar`).

  Such a popup window files no tab (`SvalPanel._startLoose`): it is
  ephemeral, and closes with the page it serves.
- **Everything else goes to the window's jar:** a link the user opens in a
  new tab (Cmd-click, middle-click, the page menu), a `target="_blank"` link,
  Open Link in Split View, a kept Quick Peek and a Peek.
  `isolated-tab-children.patch` has tabbrowser's `addTab` ask
  `SvalIsolatedTabs.jarOfNewTab`, which hands such a tab the window's jar in
  place of the one tabbrowser would inherit from its opener. A tab a page
  opens with no opener is made in the page's process with the page's origin
  attributes before the chrome is asked (`ContentChild::ProvideWindowCommon`),
  so `SvalIsolatedTabs.routeNewTab` refuses it and opens its address again as
  a new tab in the window's jar. A form that posts to a new tab opens its
  address without the post.
- **Agents and private windows.** An agent's tab keeps its Workspace's jar,
  and a private window's tabs keep the session's.

## 3. The engine

- `setIsolation` takes a tab or a pin as well as a Workspace.
- `addTab` takes `isolated`, so a tab is isolated in the write that adds it.
- An Archive entry records `isolated`, and a restore makes its new tab
  isolated.
- `favorites_json` reports a pin's `isolated`.

`docs/host-contract.md` documents each.

## 4. Lifecycle

- **Isolate Tab…** asks first, in one dialog, "Isolate this tab?", what
  becomes of the sign-ins on the tab's site (`siteOf`, its registrable
  domain, subdomains included). Each choice names the site: "Move
  google.com sign-ins to the tab" (the default), "Copy google.com sign-ins
  to the tab", or "Start signed out of google.com". A page with no site
  shows the title and the one-line body alone. The dialog's text names
  things and uses no pronouns. Then it writes the flag, and once the
  write lands it puts the site's cookies into the tab's jar
  (`SvalIsolatedTabs.carrySignIns`), a move taking them out of the
  Workspace's jar. The tab reloads at its address in its new jar, here
  and on every other device, from the redraw after. Another device's copy
  of the tab starts signed out: sign-ins stay on the device.
  **Stop Isolating Tab…** asks first, in a danger dialog, since the tab's
  own sign-ins go; then it writes the flag back and the tab reloads in its
  Workspace's jar.
- **Duplicating.** A jar is one tab's alone, named for its node. A copy of
  an isolated tab, or of an isolated pin's page, by Duplicate, a copying
  drag or a middle-click on Back, Forward or Reload
  (`SessionStore.duplicateTab`), gets a jar of its own named for the id
  its node takes, filled with every cookie of the original's jar before
  the copy opens (`SvalIsolatedTabs.jarOfCopy`,
  `isolated-tab-duplicates.patch`). The copy is filed isolated in the
  write that adds it, as Open Link in Isolated Tab's tab is, and opens
  signed in as the original was. The two jars hold copies of one
  server-side session, so a site that ends the session on sign-out, as
  Google does, signs both tabs out. A sign-in made after the copy stays
  in its own tab's jar.
- **Closing, archiving or unisolating** removes the node or its flag, and the
  next jar pass (`SvalWorkspaceJar.prune`) removes the jar with its cookies
  and site data once no tab uses it. A tab on its way out does not count. A
  pass never removes a jar a tab uses, so a pass on a tree read before the
  tab was isolated, here or on a peer, leaves its jar alone.
- **Closing holds the delete.** Closing an isolated tab from the panel
  (its row's Close, the row menu, the Delete key) or with Close Tab
  (`cmd_close`, from its key and the menu bar) holds the delete behind the
  panel's Undo message, as closing several tabs does
  (`SvalPanel._closeTab`, `_deferRemoval`). The node stays in the tree
  meanwhile, so no pass removes the jar, and Undo brings the tab back
  signed in. When the message goes (its timeout, Dismiss, a new message,
  the window closing or quit) the delete is made and the jar goes at the
  pass after. A pane closes at once, with its split's change. The window's
  last tab is left to Firefox, since closing it closes the window, which
  keeps the node. A close that reaches tabbrowser's `removeTab` without
  `cmd_close` closes at once: Ctrl+F4 (tabbrowser's own keydown), the
  system's Close app command, a page's `window.close()`, an extension's
  `tabs.remove` and an agent's close.
- **Restore.** An Archive restore and a Workspace restore bring the tab back
  isolated, in a jar of its own, signed out. Firefox forgets a jar's closed
  tabs as the jar's data goes (`SessionStore._forgetTabsWithUserContextId`),
  so Undo Close Tab has no closed isolated tab to reopen once the pass after
  the close has run. Before then it reopens the tab isolated, in an empty
  jar. The panel's Undo message is what brings a closed isolated tab back
  signed in.
- **Pins.** Pinning an isolated tab makes an isolated pin, whose pages open
  in the pin's jar in every Workspace. The pin takes the tab's jar, signed in
  as the tab was: the identity is renamed from the tab's to the pin's
  (`SvalWorkspaceJar.giveTabJarToPin`), so its `userContextId` and data stay,
  once the pin is isolated in the favorites document and the tab carries no
  node id. Moving the pin to Favorites clears the flag, and the pin's page in
  the window becomes an isolated tab that takes the jar back the same way
  (`givePinJarToTab`); Undo gives it to the pin again. Unpin makes the
  pin's page an isolated tab the same way, opening the page in the pin's jar
  first when it has none here, and its Undo gives the jar back. Undo of Pin
  Tab makes the page an isolated tab the same way. Deleting the pin, or
  moving it with no page open, removes the jar with its data
  (`SvalWorkspaceJar.prunePins`).

## 5. The UI

- The tab row menu, and the menu bar's Tab menu, have **Isolate Tab…** on a
  tab that shares its Workspace's jar and **Stop Isolating Tab…** on an
  isolated one.
- The page menu has **Open Link in Workspace ›**, listing the user's own
  Workspaces with the isolated ones marked, which opens the link as a new tab
  there (`SvalPeek.openInFirstWorkspace`), and **Open Link in Isolated
  Tab**, which opens it in a new tab with a jar of its own. Both are entries
  of the page menu after Open Link in Quick Peek (`SvalPageMenu`'s
  `linkItems`).
- An isolated tab's row shows the isolated Workspace's box in ink after its
  name, with no name or colour, and its description says "isolated". An
  isolated pin's tile wears the same box at its corner, in the pins row and
  on the home page, and its description says "isolated" too.
- Link Docking is unchanged: links from other apps only.

## 6. Extensions

A container is an isolated Workspace of the user's own (`SvalContainers`,
`containers-are-isolated-workspaces.patch`). Agents' and devices'
Workspaces are none.

| API | On Sval |
|---|---|
| `contextualIdentities.create` | Makes an isolated Workspace with the name and the Sval colour nearest the container colour |
| `query`, `get` | The isolated Workspaces, in Workspace order. Every container shows the circle icon, and its colour is the container colour nearest the Workspace's |
| `update` | Renames or recolours the Workspace. An icon is checked and kept nowhere |
| `move` | Orders the Workspaces among the containers |
| `remove` | Deletes the Workspace through the document's delete, as a peer's deletion is. The last Workspace stays |
| `onCreated`, `onUpdated`, `onRemoved` | Follow the tree, a peer's changes included |
| A container's `cookieStoreId` | `firefox-container-<id>` of the Workspace's jar on this device, which the `cookies` API reads |
| A tab's `cookieStoreId` | Its Workspace's. An isolated tab reports its Workspace's, and is never a container |
| `tabs.create({cookieStoreId})` | Opens the tab in the window showing that Workspace, or the frontmost one switched to it |
| `tabs.query({cookieStoreId})` | Finds the Workspace's tabs |

`privacy.userContext.enabled` stays locked off: the API reads Sval's answer.
Firefox's own identities, its four default containers among them, are no
container. Multi-Account Containers makes its four defaults as four
Workspaces, and Temporary Containers makes a Workspace for each temporary
container.

## 7. Out of scope

- Names, colours or a shared jar for isolated tabs.
- The iPhone, which reads the flag and ignores it here.
- Site permissions and Sval's site choices per jar: they stay shared, as an
  isolated Workspace's do.
