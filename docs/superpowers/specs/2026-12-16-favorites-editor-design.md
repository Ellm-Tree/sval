# Sval — The Favorites editor

**Status:** Proposed.
**Date:** 2026-12-16
**Author:** John Postlethwait
**Decisions:** 0099 (edited by this spec), 0108, 0123, 0137.
**Builds on:** `2026-10-21-favorites-native-design.md` (the store, its Undo
stack and the Favorites menu), the browser spec §10.5 (the panel's
selection), `SvalPanelDrag`'s drag marks.

---

## 1. What this is

A dialog in the browser window, Manage Favorites, for managing many
favorites at once. It shows Favorites as one outline, with Name and Address
columns. The user can select many rows, drag them, cut and paste them,
delete them, and undo each of those as one step.

The panel's Favorites menu stays as it is, for opening a favorite and
editing one. The editor is for reorganising.

**Success looks like:** a user with 600 favorites imported from another
browser selects 40 of them across three folders with Cmd-click, drags them
into a new folder, deletes a folder of dead links, finds they deleted the
wrong one, and presses Cmd+Z once to get it back, with no question asked
along the way.

## 2. Why

- **Feedback says the menu doesn't scale.** A native menu edits one item
  per right-click. It has no selection, so moving 40 favorites takes 40
  trips through Move to ›.
- **Firefox's Library is the wrong base.** It reads and writes Places
  through `PlacesTreeView`, `PlacesController` and `PlacesTransactions`,
  and Places holds no favorites (0108). Using it means either a second copy
  of Favorites in Places, or replacing its data layer, which is most of
  this editor's work. It also brings back tags, keywords, its import wizard
  and its own macOS menu bar, which 0099 removed.
- **Sval already has the parts.** The store writes batches and has one Undo
  stack. The panel has range selection (`SvalPanelModel.rangeIds`), the
  outermost-node rule (`outermostIds`), drag marks (`SvalPanelDrag`) and the
  Undo message (`SvalUndoMessage`). Import and Export already open as
  Sval dialog pages in the window (`openSvalDialogPage`).

## 3. Rules and the reasons for them

| Decision | Reason |
|---|---|
| **The editor is a window-modal dialog**, `chrome://browser/content/sval/favorites-editor.xhtml` opened by `openSvalDialogPage` in the window's `gDialogBox`, as Import and Export open. It has a title, Manage Favorites, and a Done pill. Escape closes it when no field is being edited or searched. | Reorganising is a task the user starts and finishes. A dialog needs no address, no tab and no patch to Firefox. A Library-style window is a second kind of window with its own menu bar. A Settings pane is a column of cards, too narrow for an outline with two columns. |
| **The dialog takes most of the window**: as wide as the window's content area less a margin, up to a cap, and as tall as `SubDialog` allows (`resizeDialog` caps the frame at the window's height). | An outline of hundreds of rows needs the room. Design rule "every popup stays inside the Sval window". |
| **The dialog handles its own keys.** | `gDialogBox` turns off the window's menus and shortcuts while it is open (`_updateMenuAndCommandState`), so Cmd+Z, Cmd+X, Cmd+C, Cmd+V, Cmd+A and Delete are the dialog document's own `keydown` handling. |
| **Nothing the editor does opens a second dialog while it shows.** Open closes the editor first, and Open All's count question then shows as it does from the Favorites menu. Import and Export are left to their existing routes. | `gDialogBox` queues a second dialog until the first closes, so a dialog opened from the editor would never show while it is open. |
| **One outline of the Favorites root**, folders with disclosure triangles, as Safari's Edit Bookmarks shows them. No folder pane. | One tree means one selection, one drag model and one keyboard model, all the panel's. A folder pane plus a list splits the selection in two and makes a drag between folders a drag between panes. |
| **Pins are not shown.** | A pin is its own tab, kept apart from Favorites (0137). The pins row manages pins. |
| **Every multi-item change is one store write and one Undo entry**: `moveMany`, `deleteMany`. | Design rule "a change to several pieces of state is one write". Undoing a 200-item delete is one Cmd+Z. `#deleteOps` already takes many guids and keeps only the outermost. |
| **Delete acts at once and shows the Undo message.** It never asks first in the editor, even for a folder with contents. | The Undo message and Cmd+Z take it back. A confirmation on each delete is the clunkiness this editor exists to remove. The panel's menu keeps its question, since it has no message to show. |
| **Cmd+Z and Cmd+Shift+Z in the editor reach the store's stack** unless a text field has focus. | A field's own undo comes first, as everywhere. Redo is new to the stack (§5.2). |
| **The editor reads only through `SvalFavoritesStore` and redraws on `FAVORITES_CHANGED_TOPIC`.** It keeps no copy of the tree beyond the snapshot it draws. | Design rule "the tree is the one source of truth". A change from another device lands in the open editor like a change made in it. |
| **Cmd+Shift+O opens the editor**, titled Manage Favorites. | That key was Firefox's Library key. The panel's Favorites button still opens the menu. |
| **One list of Favorites commands, in one order, for both context menus** (`favoriteMenuItems`): the Favorites menu's and the editor's. Each leaves out only what it has no use for: Cut and Paste need the editor's selection; Show in ›, Move Left and Move Right act on pins, which the editor does not show. | The two menus act on the same things, so they read the same. |
| **Move Up and Move Down are in both menus,** with the panel's Alt+Up and Alt+Down, which move the editor's whole selection. | Every move a drag makes is also reachable from the keyboard and a screen reader. |
| **A favorite opened as a new tab is filed where the keyboard's new tab is**, at the end of the Workspace, never in the group of the tab in front. Open in › files it in the place chosen. | A favorite is a page the user chose to open, which says nothing of the tab they were on. |

## 4. The editor

### 4.1 Layout

From the top:

- **A header:** the title, Manage Favorites, a search field and a New
  Folder pill.
- **The outline:** a column header with Name and Address, then the rows.
  A favorite shows its icon (`SvalFavoriteIcons`), name and address. A
  folder shows its icon, its name and its count of favorites
  (`SvalFavoritesStore.countIn`). A separator is a thin line across both
  columns. Rows are a fixed height and virtualised, so 5,000 favorites
  draw as fast as 50.
- **The Undo message** (`SvalUndoMessage`), over the foot of the outline, so
  no row moves as it comes and goes.
- **A footer:** the keys the outline answers, each with what it does, as the
  tab switcher's footer shows its own, and the Done pill. A window too short
  for the keys leaves them out.

An open folder's rows hang from a rail under its twisty, as a group's rows
do in the Workspace panel. Folders start collapsed. Which folders are open is kept per device in
`SvalLocalSettings`, as the panel keeps collapsed groups.

### 4.2 Selecting

The panel's rules (browser spec §10.5):

- Click selects one row. Cmd-click (Ctrl-click on Windows and Linux) adds
  or removes a row. Shift-click selects the range from the anchor
  (`rangeIds`). Cmd+A selects every drawn row.
- Up and Down move the focus. With Shift they extend the range. Left
  collapses a folder or goes to its parent. Right opens a folder or goes
  to its first child. Home and End go to the first and last row.
- A selection that holds a folder and something inside it acts on the
  folder alone (`outermostIds`).

### 4.3 Acting on the selection

Each action works on one row or many, from the keyboard, the context menu
and the header alike.

| Action | Key | Result |
|---|---|---|
| Open, Open All | Return, double-click | Open on favorites, Open All when the selection holds a folder, as the Favorites menu names them. The editor closes. One favorite then opens as the Favorites menu's Open does, as a new tab. Several, a folder's direct children included, open as Open All opens them (`SvalFavoritesMenu.openAll`), which asks first over `browser.tabs.maxOpenBeforeWarn`. |
| Rename | F2, context menu | The row's name becomes a field in place, focused with its text selected. Return saves, Escape cancels. One row at a time. |
| Edit Address | context menu | The same, on the Address column, checked by `SvalFavorites.addressOf`. |
| Delete | Delete, Backspace | `deleteMany`, then the Undo message. |
| Cut, Copy, Paste | Cmd+X, Cmd+C, Cmd+V | Cut marks the rows. Paste moves them before the focused row, or into a focused open folder, with `moveMany`. Copy puts the addresses on the clipboard as text and as `text/x-moz-url`, so they paste into other apps. Pasting addresses copied from elsewhere adds them with `addAll`. |
| New Folder | header, context menu | A folder named "New Folder" lands before the focused row, its name field open. With rows selected, they move into it, in the same write. |
| Move to › | context menu | As the Favorites menu's Move to ›, for the whole selection. |
| Move Up, Move Down | Alt+Up, Alt+Down, context menu | Moves the whole selection one place along its folder, when every row of it is in the same folder, as one `moveMany`. |
| Open in › | context menu | Each of the user's Workspaces, as Open Link in Workspace lists them. A Workspace that holds groups is a submenu: the Workspace first, then its groups, a group of groups again a submenu. The editor closes, the window shows that Workspace, and the favorites open as new tabs in the place chosen. |
| Open in New Window, Open in Private Window, Pin, Pin to This Workspace, New Separator, Export… | context menu | As in the Favorites menu. What opens a window or a dialog closes the editor first. |
| Sort by Name | context menu on a folder | Orders the folder's direct children by name, folders first, as one write. |

The context menu is a `SvalMenu`, built from the same list as the
Favorites menu's (§3). It shows only the items that apply to the
selection.

### 4.4 Dragging

- Dragging a selected row drags the whole selection. Dragging an
  unselected row selects it first.
- The marks are `SvalPanelDrag`'s: the dragged rows stay in place,
  dimmed; a line with a dot at its start, indented to the depth the rows
  will land at, marks a drop between rows; an outline marks a folder the
  rows will go into. Hovering over a closed folder for 700 ms opens it.
- The drop is one `moveMany`. A drop into the selection itself or into
  one of its own folders is refused, and the mark does not show.
- Rows dragged out of the editor carry their addresses, as a dragged
  favorite does from the menu, so they drop into other apps.
- Near the top or bottom edge the outline scrolls.

### 4.5 Search

Typing in the search field shows matching favorites as a flat list, with
a Folder column beside the address: those whose name or address holds
every word typed, ignoring case. Every action in §4.3 works on the
results. Drag is off while searching, since a flat list has no places to
drop into. Escape clears the field and returns to the outline, with the
selection kept.

## 5. Changes to the store

### 5.1 New writes

- **`moveMany(guids, parentGuid, index)`.** Moves the outermost of
  `guids`, in drawn order, before the item now at `index`, as one batch.
  Each lands after the last. Its undo is each row's `#placeOp`, in
  reverse. A root, or a move into the moved rows themselves, is left out.
- **`deleteMany(guids)`.** `#deleteOps(guids)` as one write. `removeUrl`
  already writes it this way.
- **`sortByName(guid)`.** One batch of `moveNode` ops. Its undo restores
  the old order.
- **`newFolder` takes `{ moving }`:** guids to move into the new folder in
  the same batch.

### 5.2 Redo

The stack gains a redo side. An entry keeps the change's own batch beside
the batch that undoes it, and Undo moves the entry to the redo side. Redo
writes the change's batch again and moves the entry back. Any new write
clears the redo side. A redo whose rows another device changed meanwhile
fails as an undo does, and the entry goes. A change that does work of its
own before Undo (`beforeUndo`, such as giving a pin's page back to its
tab) did more than its batch, so it has no redo.

The Favorites menu's first item stays Undo alone.

## 6. Entry points

- **Manage Favorites (Cmd+Shift+O)**, the `manBookmarkKb` key, calls
  `SvalFavoritesEditor.open(win)`. Its title in `SvalShortcuts`'
  `RENAMED_KEYS` becomes Manage Favorites, the name every route to the
  editor uses. `_replaceLibrary` sends Firefox's other bookmark routes there
  too.
- **The Favorites menu** ends with a separator and Manage Favorites….
- **The Favorites menu's context menu** ends with Manage Favorites…. It
  opens the editor with the item it was opened on selected and scrolled
  into view.
- **A right-click on the panel's Favorites button** opens that context menu
  on Favorites as a whole, with the Favorites menu closed, as a
  right-click on the open menu's empty area does.
- **The launcher** gains a Manage Favorites command, beside its Settings
  commands (`SvalLauncherCommands`).
- A private window opens the editor as any window does, without Open in ›,
  Pin, Pin to This Workspace and Export….

## 7. What stays the same

- The Favorites menu, its context menu, the star, Cmd+D, the address bar
  and the extensions' `bookmarks` API.
- Tags and keywords stay out of Sval. The editor has no field for them.
- The Library stays unreachable.

## 8. Accessibility

The outline is a `role="tree"` with `aria-multiselectable`, as the
Workspace panel's is, one `treeitem` per row carrying `aria-level`,
`aria-expanded`, `aria-selected`, `aria-setsize` and `aria-posinset`, since
only the rows in view are drawn. Focus is a roving `tabindex`, as in the
panel: the focused row holds the focus, and the virtualised rows keep it
drawn. The Undo message is a status region, as it is over the page. A move or
delete by keyboard is announced by the Undo message's own text, so no extra
announcement is added.

## 9. Building it

1. **The empty dialog.** Open it from the key and check, by running it,
   that it takes the size of §3, follows the window when the window is
   resized, and that its keys reach its own handlers while
   `gDialogBox` holds the window's.
2. Store: `moveMany`, `deleteMany`, `sortByName`, `newFolder({ moving })`,
   redo. xpcshell tests for each, with undo and redo, and for a move or
   delete crossed by another device's change.
3. The editor: outline, selection, keyboard, context menu, rename in place.
4. Drag, cut and paste, search.
5. Entry points, the website's docs page
   (`how-to/tabs/manage-favorites.mdx`), and decision 0099 and §15 of the
   favorites-native spec updated in the same pull request.

## 10. Tests

- **xpcshell** (`test_sval_favorites_store.js`): each new write as one
  batch and one Undo entry; Undo and Redo of a 500-item delete; `moveMany`
  keeps drawn order; a move into the moved rows is refused; redo cleared
  by a new write.
- **browser-chrome** (`browser_sval_favorites_editor.js`): Cmd+Shift+O and
  Firefox's bookmark routes open the editor, and no Library; click, Cmd-click and Shift-click select as the panel
  does; Delete then Cmd+Z restores every row and its place; a drag of a
  multi-folder selection lands as one move; rename in place opens with the
  text selected; the editor and its context menu lie inside a small window;
  a favorite added elsewhere shows in the open editor.

## 11. Hazards

- **Huge folders.** Virtualisation draws only visible rows. Expanding a
  folder of 5,000 must not build 5,000 elements.
- **A sync landing mid-drag.** The drop target is resolved against the
  store's read at drop time. A target another device deleted refuses the
  drop, and the mark clears.
- **Undo across devices.** An undo whose rows another device moved or
  deleted does what the store's undo does: restores what it can into
  the current tree, or drops the entry and logs it.
