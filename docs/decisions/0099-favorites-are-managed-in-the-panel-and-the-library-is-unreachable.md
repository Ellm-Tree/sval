# 0099. Favorites are managed in the panel and in Sval's Favorites editor, and the Library is unreachable

**Status:** Accepted on 2026-10-13. Specified in
2026-12-16-favorites-editor-design.md, §3.

## Context

Workspaces and Favorites are Sval's two ways to keep a link (import spec §2).
Favorites live in the engine's favorites document (0108). Firefox's Library
window reads and writes Places, which holds no favorites, and it brings back
Firefox's bookmark folders, tags, keywords, its import wizard, and on macOS
its own copy of Firefox's menu bar. Editing hundreds of favorites one
right-click at a time does not scale.

## Decision

- **One favorite is managed from a right-click menu on the panel's
  Favorites menu**: open, rename, edit address, move, delete, new folder,
  open all, export, and undo. It is a native menu, so assistive technology
  and the keyboard reach it.
- **Many favorites are managed in Manage Favorites**, Sval's own dialog in
  the browser window: one outline with multi-select, drag, cut and paste,
  delete, and Undo and Redo, each change one write. Firefox's Library is not
  its base, because it reads and writes Places. A dialog needs no address
  and no tab, so Sval adds no `about:` page for it.
- **No Sval command, key or menu item opens the Library.** History goes to
  the History sidebar, downloads to `about:downloads`, bookmarks to the
  Favorites editor.
- **Tags and keywords are not part of sval.** Nothing creates them and import
  ignores them.
- Extensions' `browser.bookmarks` reads and writes Favorites.

Spec: `2026-10-21-favorites-native-design.md` §15,
`2026-12-16-favorites-editor-design.md`.

## Consequences

- Places holds no favorites and keeps no backups of them. Export and import
  of a bookmarks HTML file are the user's way to move or keep Favorites.
