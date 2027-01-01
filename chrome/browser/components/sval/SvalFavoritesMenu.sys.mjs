/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Favorites context menu (favorites-native spec §15.2): the one place a
 * favorite or folder is managed. It is a XUL `menupopup`, so the keyboard
 * (Shift+F10, the context-menu key) and assistive technology reach it as
 * they reach every native menu.
 *
 * Firefox's `placesContext` is not used: it carries Firefox's bookmark
 * dialog, tags, the Library and container items, none of which Sval has.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  FAVORITES_ROOT:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  ROOT_GUIDS: "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalFavoritesEditor:
    "moz-src:///browser/components/sval/SvalFavoritesEditor.sys.mjs",
  openIn: "moz-src:///browser/components/sval/SvalFavoritesOpenIn.sys.mjs",
  openInItems: "moz-src:///browser/components/sval/SvalFavoritesOpenIn.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  MENU_KEYS: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  PINS_ROOT: "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  showInItem: "moz-src:///browser/components/sval/SvalPinsRow.sys.mjs",
  onShowInCommand: "moz-src:///browser/components/sval/SvalPinsRow.sys.mjs",
  showInWorkspaces: "moz-src:///browser/components/sval/SvalPinsRow.sys.mjs",
});

const text = textFrom("sval/window.ftl");

export const FAVORITES_CONTEXT_MENU_ID = "sval-favorites-context-menu";

/** The prefs `OpenInTabsUtils.confirmOpenInTabs` reads. */
const WARN_ON_OPEN_PREF = "browser.tabs.warnOnOpen";
const MAX_OPEN_PREF = "browser.tabs.maxOpenBeforeWarn";

/**
 * Per window, what takes the last {@link SvalFavoritesMenu.attach} away. The
 * panel builds itself again when its document changes, and each build
 * attaches to a new Favorites menu.
 *
 * @type {WeakMap<Window, Function>}
 */
const detachers = new WeakMap();

/** @type {WeakMap<Window, object>} Each window's menu, as SvalMenu gave it. */
const handles = new WeakMap();

/**
 * What the menu is about, for the favorite, folder or separator `guid`.
 *
 * @param {string} guid
 * @returns {{guid: string, kind: "favorite"|"folder"|"separator", root:
 *   boolean, title: string, url: string|null, item: object}|null} `item`
 *   is the store's row.
 */
function targetOfGuid(guid) {
  const row = lazy.SvalFavoritesStore.readyInstance?.get(guid) ?? null;
  if (!row) {
    return null;
  }
  return {
    guid,
    kind: row.kind,
    root: lazy.ROOT_GUIDS.includes(guid),
    title: row.name,
    url: row.url,
    item: row,
  };
}

/**
 * The items of `item`'s folder, as the panel's Favorites menu draws them.
 *
 * @param {object} item A store row.
 * @returns {object[]}
 */
function shownSiblings(item) {
  return lazy.SvalFavoritesStore.readyInstance?.children(item.parentGuid) ?? [];
}

/**
 * The item a right-click or the context-menu key landed on: a favorite, a
 * folder, a separator, or the folder whose empty area it was. Each item of
 * a Favorites menu carries its guid, and each folder's popup the folder's
 * (`SvalFavoritesView`).
 *
 * @param {Element} trigger The menu's `triggerNode`.
 * @returns {object|null} As {@link targetOfGuid} describes it.
 */
function targetOf(trigger) {
  for (let el = trigger; el; el = el.parentNode) {
    if (el.dataset?.guid) {
      return targetOfGuid(el.dataset.guid);
    }
    if (el.localName === "menupopup" && el.dataset?.folderGuid) {
      return targetOfGuid(el.dataset.folderGuid);
    }
  }
  return null;
}

/**
 * Whether `event` is the undo key Gecko's editor answers
 * (`ShortcutKeyDefinitions`' `cmd_undo`): Z with the accel key alone.
 *
 * @param {KeyboardEvent} event
 * @returns {boolean}
 */
function isUndoKey(event) {
  return (
    event.key.toLowerCase() === "z" &&
    event.getModifierState("Accel") &&
    !event.shiftKey &&
    !event.altKey
  );
}

/**
 * The Favorites commands, in the order both the Favorites menu's context
 * menu and Manage Favorites list them, like commands together between
 * separators that SvalMenu hides wherever a run shows nothing. Each surface
 * leaves out what it has no use for and dresses the rest. Each command's
 * label is a message id.
 */
const FAVORITE_COMMANDS = [
  ["undo", "favorites-menu-undo"],
  ["redo", "favorites-menu-redo"],
  "separator",
  ["open", "favorites-menu-open"],
  ["openIn", "favorites-menu-open-in"],
  ["openWindow", "favorites-menu-open-window"],
  ["openPrivate", "favorites-menu-open-private"],
  ["openAll", "favorites-menu-open-all"],
  "separator",
  ["pinHome", "favorites-menu-pin-home"],
  ["pinHere", "favorites-menu-pin-here"],
  ["showIn", "favorites-menu-show-in"],
  "separator",
  ["rename", "favorites-menu-rename"],
  ["editAddress", "favorites-menu-edit-address"],
  ["delete", "favorites-menu-delete"],
  ["cut", "favorites-menu-cut"],
  ["copy", "favorites-menu-copy"],
  ["paste", "favorites-menu-paste"],
  "separator",
  ["moveTo", "favorites-menu-move-to"],
  ["moveUp", "favorites-menu-move-up"],
  ["moveDown", "favorites-menu-move-down"],
  ["moveLeft", "favorites-menu-move-left"],
  ["moveRight", "favorites-menu-move-right"],
  ["sortByName", "favorites-menu-sort-by-name"],
  "separator",
  ["newFolder", "favorites-menu-new-folder"],
  ["newSeparator", "favorites-menu-new-separator"],
  "separator",
  ["export", "favorites-menu-export"],
  ["manage", "favorites-menu-manage"],
];

/**
 * The Favorites commands as `SvalMenu` items.
 *
 * @param {(id: string, label: string) => object|null} dress Gives each
 *   command its item, or null to leave it out.
 * @returns {Array<object|string>}
 */
export function favoriteMenuItems(dress) {
  return FAVORITE_COMMANDS.map(entry =>
    entry === "separator" ? entry : dress(entry[0], text(entry[1]))
  ).filter(Boolean);
}

export const SvalFavoritesMenu = {
  /**
   * Builds the context menu in `win`'s `#mainPopupSet`, in place of one an
   * earlier build attached, and makes it the context menu of `popup` and
   * every menu inside it.
   *
   * @param {Window} win A browser window.
   * @param {Element} popup The panel's Favorites `menupopup`.
   * @returns {Element} The context menu.
   */
  attach(win, popup) {
    detachers.get(win)?.();
    const doc = win.document;
    /** The menu's popup, which holds what it is open on. */
    let menu = null;
    // The home page's row is in pin order, not its favorites' order in
    // their folders, so a tile there moves along the row. Each carries the
    // row's own key for the same move (`home/favorites.js`).
    const rowMove = direction => ({
      id: direction === "left" ? "moveLeft" : "moveRight",
      label: text(
        direction === "left"
          ? "favorites-menu-move-left"
          : "favorites-menu-move-right"
      ),
      key: lazy.MENU_KEYS[direction === "left" ? "moveLeft" : "moveRight"],
    });
    // The commands Manage Favorites offers too, in the same order
    // ({@link favoriteMenuItems}), with what only this menu has: where a pin
    // shows, a pin's moves along the row, and Manage Favorites itself. Each
    // opening names them in Sval's language then.
    const build = () =>
      favoriteMenuItems((id, label) => {
        switch (id) {
          case "cut":
          case "paste":
            // This menu has no selection to cut from or paste into.
            return null;
          case "undo":
            // Undo names Firefox's undo key, which {@link _onKey} answers here.
            return {
              id,
              label,
              key: { id: "key_undo", modifiers: "accel", key: "z" },
            };
          case "openIn":
            return {
              id,
              label,
              fill: () => lazy.openInItems(win),
            };
          case "showIn":
            // Where a pin shows (pins spec §7), for a pin in the row.
            return lazy.showInItem(
              () => menu._svalTarget.guid,
              () => {
                const panel = win.SvalPanel;
                return panel?.nodes ? lazy.showInWorkspaces(panel.nodes) : [];
              },
              err =>
                SvalLog.error(
                  `favorites: a pin's scope was not saved: ${SvalLog.errorName(err)}`
                )
            );
          // Each asks in a dialog here, where Manage Favorites edits in place.
          case "rename":
            return { id, label: text("favorites-menu-rename-dialog") };
          case "editAddress":
            return { id, label: text("favorites-menu-edit-address-dialog") };
          case "newFolder":
            return { id, label: text("favorites-menu-new-folder-dialog") };
          case "moveTo":
            return { id, label, fill: () => this._moveToItems(menu) };
          case "moveUp":
          case "moveDown":
            return { id, label, key: lazy.MENU_KEYS[id] };
          case "moveLeft":
            return rowMove("left");
          case "moveRight":
            return rowMove("right");
          case "manage":
            return { id, label, key: { id: "manBookmarkKb" } };
        }
        return { id, label };
      });
    const handle = SvalMenu.create(doc, {
      name: FAVORITES_CONTEXT_MENU_ID,
      build,
      onShowing: () => this._showing(win, menu),
      onCommand: (id, folder, event) => {
        if (lazy.onShowInCommand(id, event)) {
          return;
        }
        this._run(win, menu, id, folder).catch(err =>
          SvalLog.error(
            `favorites: a menu command failed: ${SvalLog.errorName(err)}`
          )
        );
      },
      onHidden: () => {
        menu._svalTrigger = null;
        menu._svalGuid = null;
        menu._svalRow = null;
      },
    });
    menu = handle.popup;
    handles.set(win, handle);
    popup.setAttribute("context", FAVORITES_CONTEXT_MENU_ID);
    const onKey = event => this._onKey(popup, menu, event);
    win.addEventListener("keydown", onKey, true);
    win.addEventListener("keypress", onKey, true);
    detachers.set(win, () => {
      win.removeEventListener("keydown", onKey, true);
      win.removeEventListener("keypress", onKey, true);
      menu.remove();
    });
    return menu;
  },

  /**
   * @param {Window} win A browser window.
   * @returns {object|undefined} its menu, as `SvalMenu.create` gave it.
   */
  menuOf(win) {
    return handles.get(win);
  },

  /**
   * Shift+F10 and the context-menu key, while the Favorites menu is open,
   * open this menu on its highlighted item. Gecko's menu keyboard handling
   * (`nsXULPopupManager::HandleKeyboardEventWithKeyCode`) has no context
   * menu key: it closes the menus on F10 and ignores the other. It listens on
   * the document, so this listener, on the window and capturing, sees the
   * key first.
   *
   * The undo key, while either menu is open, is this menu's Undo
   * (favorites-native spec §15.1). With both closed it stays the focused
   * field's or page's.
   *
   * @param {Element} popup The Favorites menu.
   * @param {Element} menu This context menu.
   * @param {KeyboardEvent} event
   */
  _onKey(popup, menu, event) {
    if (isUndoKey(event) && (popup.state === "open" || menu.state === "open")) {
      event.preventDefault();
      event.stopImmediatePropagation();
      if (event.type === "keydown" && lazy.SvalFavorites.canUndo()) {
        lazy.SvalFavorites.undo().catch(err =>
          SvalLog.error(`favorites: could not undo: ${SvalLog.errorName(err)}`)
        );
      }
      return;
    }
    const wanted =
      event.key === "ContextMenu" || (event.key === "F10" && event.shiftKey);
    if (!wanted || popup.state !== "open" || menu.state !== "closed") {
      return;
    }
    event.preventDefault();
    event.stopImmediatePropagation();
    if (event.type !== "keydown") {
      return;
    }
    let current = popup;
    for (;;) {
      const open = Array.from(
        current.querySelectorAll(":scope > menu[open]")
      ).find(m => m.menupopup?.state === "open");
      if (!open) {
        break;
      }
      current = open.menupopup;
    }
    const anchor =
      current.querySelector(":scope > [_moz-menuactive]") ?? current;
    menu._svalTrigger = anchor;
    menu.openPopup(anchor, { position: "after_start", isContextMenu: true });
  },

  /**
   * Opens the menu on Favorites as a whole, from a right-click or the
   * context-menu key on the panel's Favorites button, at the pointer or
   * under the button.
   *
   * @param {Window} win A browser window.
   * @param {MouseEvent} event The `contextmenu`.
   * @returns {boolean} Whether the menu opened.
   */
  openOnRoot(win, event) {
    const menu = win.document.getElementById(FAVORITES_CONTEXT_MENU_ID);
    if (!menu || menu.state !== "closed") {
      return false;
    }
    menu._svalTrigger = null;
    menu._svalGuid = lazy.FAVORITES_ROOT;
    menu._svalRow = null;
    if (event.screenX) {
      menu.openPopupAtScreen(event.screenX, event.screenY, true, event);
    } else {
      menu.openPopup(event.target, {
        position: "before_start",
        isContextMenu: true,
      });
    }
    return true;
  },

  /**
   * Opens the menu on a favorite or folder at a point on the screen, for a
   * view that draws favorites outside the Favorites menu: the home page's
   * row and its folders' panels.
   *
   * @param {Window} win A browser window.
   * @param {string} guid The favorite or folder.
   * @param {object} where
   * @param {number} where.screenX In `win`'s CSS pixels.
   * @param {number} where.screenY
   * @param {object|null} [where.row] For a tile of the home page's row,
   *   `{ left, right, move(direction) }`: which ways it can move along the
   *   row, and the move.
   * @returns {boolean} Whether the menu opened.
   */
  openAt(win, guid, { screenX, screenY, row = null }) {
    const menu = win.document.getElementById(FAVORITES_CONTEXT_MENU_ID);
    if (
      !menu ||
      menu.state !== "closed" ||
      !lazy.SvalFavoritesStore.readyInstance?.get(guid)
    ) {
      return false;
    }
    menu._svalTrigger = null;
    menu._svalGuid = guid;
    menu._svalRow = row;
    menu.openPopupAtScreen(screenX, screenY, true);
    return true;
  },

  /**
   * Shows the items that apply to what the menu opened on (§3).
   *
   * @param {Window} win
   * @param {Element} menu
   */
  _showing(win, menu) {
    const target = menu._svalGuid
      ? targetOfGuid(menu._svalGuid)
      : targetOf(menu._svalTrigger ?? menu.triggerNode);
    if (target) {
      target.row = menu._svalRow ?? null;
    }
    menu._svalTarget = target;
    const kind = target?.kind;
    const movable = !!target && !target.root;
    const { SvalFavorites } = lazy;
    const inMemory = !!win.SvalPanel?.inMemory;
    // A bookmarklet runs on the selected tab's page however it is opened
    // (`SvalFavorites.open`), so it has one Open, and none when it can't run.
    const bookmarklet =
      kind === "favorite" && SvalFavorites.isBookmarklet(target.url);
    const siblings = movable ? shownSiblings(target.item) : [];
    const at = siblings.findIndex(row => row.guid === target?.guid);
    const store = lazy.SvalFavoritesStore.readyInstance;
    // A pin, as the home page's tiles show one. Its Move to
    // Favorites is the pin menu's, offered where that menu offers it.
    const pin = movable && !!store?.isPinned(target.guid);
    const inRow = pin && target.item.parentGuid === lazy.PINS_ROOT;
    const openable = !!target && kind !== "separator" && !bookmarklet;
    const show = {
      undo: SvalFavorites.canUndo(),
      redo: SvalFavorites.canRedo(),
      openIn:
        openable &&
        !pin &&
        !inMemory &&
        (kind !== "folder" || !!store?.favoritesIn(target.guid).length),
      copy: openable && kind === "favorite",
      sortByName: kind === "folder" && !pin,
      open:
        kind === "favorite" &&
        (!bookmarklet || SvalFavorites.bookmarkletsRun()),
      openWindow: kind === "favorite" && !bookmarklet,
      openPrivate: kind === "favorite" && !bookmarklet,
      openAll: kind === "folder",
      // A bookmarklet acts on the selected tab's page, which on the home
      // page is the home page itself, so it is not offered there.
      // A favorite whose address a pin has already is not offered "Pin".
      // A window with its tree in memory shows no pins (pins spec §7), so a
      // pin made there would seem to do nothing.
      pinHome: pin
        ? inRow
        : movable &&
          !inMemory &&
          kind !== "separator" &&
          !bookmarklet &&
          !!store &&
          !(kind === "favorite" && store.pinsWithUrl(target.url).length),
      rename: movable && kind !== "separator",
      editAddress: kind === "favorite",
      // Move to lists the folders of Favorites, which hold no pins.
      moveTo: movable && !pin,
      moveUp: movable && !target.row && at > 0,
      moveDown: movable && !target.row && at >= 0 && at < siblings.length - 1,
      moveLeft: !!target?.row,
      moveRight: !!target?.row,
      delete: movable,
      newFolder: true,
      // The row draws no separator (pins-root spec §4).
      newSeparator: !pin,
      // Export is of the profile's Workspaces too, which a window with its
      // tree in memory does not have.
      export: !inMemory,
      // The editor shows Favorites, which hold no pins.
      manage: !pin,
    };
    // Another device's address that no device opens can only be deleted.
    if (target?.item.refused) {
      for (const command of Object.keys(show)) {
        show[command] = command === "delete";
      }
    }
    const item = id => menu.querySelector(`:scope > [${MENU_ID_ATTR}="${id}"]`);
    for (const el of menu.querySelectorAll(`:scope > [${MENU_ID_ATTR}]`)) {
      el.hidden = !show[el.getAttribute(MENU_ID_ATTR)];
    }
    // At either end of the row one way is closed: the item stays, disabled,
    // so the pair keeps its place.
    if (target?.row) {
      item("moveLeft").disabled = !target.row.left;
      item("moveRight").disabled = !target.row.right;
    }
    if (show.pinHome) {
      const pinHome = item("pinHome");
      pinHome.setAttribute(
        "label",
        text(
          pin ? "favorites-menu-move-to-favorites" : "favorites-menu-pin-home"
        )
      );
      pinHome.dataset.pinned = String(pin);
    }
    // No pins in a private window (pins spec §7), so nowhere to show one.
    item("showIn").hidden = !inRow || inMemory;
    item("pinHere").hidden =
      !show.pinHome || pin || !lazy.SvalWindowWorkspace.of(win).id || inMemory;
    this._addExtensionItems(menu, target);
  },

  /**
   * Has the menus API add extensions' `bookmark` items for the favorite,
   * folder or separator the menu opened on, as Firefox's bookmark menus
   * have it do (`menuTracker.handleEvent` in ext-menus.js). Its builder
   * hears `on-build-contextmenu`, adds the items at the menu's end, fires
   * `menus.onShown`, hands `menus.onClicked` the guid as `bookmarkId`, and
   * takes the items out as the menu hides. The guid is the id the
   * `bookmarks` API gives the item, and a pin, which that API never shows,
   * gets none.
   *
   * @param {Element} menu
   * @param {object|null} target What the menu opened on (`targetOf`).
   */
  _addExtensionItems(menu, target) {
    if (
      !target ||
      lazy.SvalFavoritesStore.readyInstance?.isWithin(
        target.guid,
        lazy.PINS_ROOT
      )
    ) {
      return;
    }
    const subject = { menu, bookmarkId: target.guid, onBookmark: true };
    subject.wrappedJSObject = subject;
    Services.obs.notifyObservers(subject, "on-build-contextmenu");
  },

  /**
   * Lists every folder the target can move into, its own folder disabled,
   * and never the target or anything inside it, each `folder:` and its guid.
   *
   * @param {Element} menu
   * @returns {object[]} the items of Move to.
   */
  _moveToItems(menu) {
    const target = menu._svalTarget;
    const items = [];
    if (!target) {
      return items;
    }
    const current = target.item.parentGuid;
    const folders = lazy.SvalFavorites.folders();
    let skipBelow = null;
    // The titles of the folders above the one being listed, by depth: the
    // label's indent shows nesting only to the eye.
    const above = [];
    for (const folder of folders) {
      const title = folder.title || text("favorites-menu-untitled-folder");
      above[folder.depth] = title;
      if (skipBelow !== null) {
        if (folder.depth > skipBelow) {
          continue;
        }
        skipBelow = null;
      }
      if (folder.guid === target.guid) {
        skipBelow = folder.depth;
        continue;
      }
      items.push({
        id: `folder:${folder.guid}`,
        label: `${" ".repeat(folder.depth)}${title}`,
        attributes: {
          "aria-label": title,
          "aria-description":
            folder.depth > 0
              ? text("favorites-menu-folder-in", {
                  folder: above[folder.depth - 1],
                })
              : null,
        },
        disabled: folder.guid === current,
        data: folder.guid,
      });
    }
    return items;
  },

  /**
   * @param {Window} win
   * @param {Element} menu
   * @param {string} id The chosen item's id.
   * @param {string} [folder] The folder a Move to item names.
   * @returns {Promise<void>}
   */
  _run(win, menu, id, folder) {
    const { SvalFavorites } = lazy;
    const target = menu._svalTarget;
    if (id.startsWith("folder:")) {
      return SvalFavorites.move(target.guid, folder);
    }
    if (id === "openIn") {
      return lazy.openIn(win, [target.guid], folder);
    }
    const open = (where, isPrivate = false) =>
      SvalFavorites.open(win, target.item, { where, isPrivate });
    const commands = {
      undo: () => SvalFavorites.undo(),
      redo: () => SvalFavorites.redo(),
      copy: () => SvalFavorites.copyAddresses([target.item]),
      sortByName: () => SvalFavorites.sortByName(target.guid),
      open: () => open("tab"),
      openWindow: () => open("window"),
      openPrivate: () => open("window", true),
      openAll: () => this._openAll(win, target),
      pinHome: () => {
        const store = lazy.SvalFavoritesStore.readyInstance;
        if (!store?.isPinned(target.guid)) {
          return store?.pin(target.guid);
        }
        // An open pin moved here keeps its page, as a tab, as the pin's
        // own menu does (pins-root spec §6).
        const row = win.SvalPanel?.pins;
        return row
          ? row.moveToFavoritesGuid(target.guid)
          : store.moveToFavorites(target.guid);
      },
      pinHere: () =>
        lazy.SvalFavoritesStore.readyInstance?.pin(target.guid, {
          scope: [lazy.SvalWindowWorkspace.of(win).id],
        }),
      rename: () => this._rename(win, target),
      editAddress: () => this._editAddress(win, target),
      moveUp: () => this._moveBy(target, -1),
      moveDown: () => this._moveBy(target, 1),
      moveLeft: () => target.row?.move("left"),
      moveRight: () => target.row?.move("right"),
      delete: () => this._delete(win, target),
      newFolder: () => this._newFolder(win, target),
      newSeparator: () => this._newSeparator(target),
      export: () => win.SvalPanel?.openExport(),
      manage: () =>
        lazy.SvalFavoritesEditor.open(win, {
          select: target && !target.root ? target.guid : null,
        }),
    };
    return Promise.resolve(commands[id]?.());
  },

  /**
   * Moves a favorite, folder or separator past the item drawn next to it in
   * its folder.
   *
   * @param {object} target What the menu opened on (`targetOf`).
   * @param {number} by -1 for up, 1 for down.
   * @returns {Promise<void>}
   */
  async _moveBy(target, by) {
    const { item } = target;
    const siblings = shownSiblings(item);
    const next = siblings[siblings.findIndex(r => r.guid === item.guid) + by];
    if (!next) {
      return;
    }
    // `move` takes the place to insert before, counted with the item still
    // where it is.
    await lazy.SvalFavorites.move(
      target.guid,
      item.parentGuid,
      by > 0 ? next.index + 1 : next.index
    );
  },

  /**
   * Opens every favorite directly in the folder, each a new tab in this
   * window's workspace, the first selected. It asks first when
   * `OpenInTabsUtils.confirmOpenInTabs` would, in Sval's own dialog, and
   * offers that prompt's choice to stop asking.
   *
   * @param {Window} win
   * @param {object} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _openAll(win, target) {
    await this.openAll(
      win,
      (
        lazy.SvalFavoritesStore.readyInstance?.favoritesIn(target.guid) ?? []
      ).map(row => row.url)
    );
  },

  /**
   * Opens `urls`, each a new tab in this window's workspace, the first
   * selected, asking first as {@link _openAll} does. The Favorites editor's
   * Open opens many this way too.
   *
   * @param {Window} win
   * @param {string[]} urls
   * @param {object} [options]
   * @param {string} [options.parent] The group the tabs are filed in.
   * @returns {Promise<void>}
   */
  async openAll(win, urls, { parent = null } = {}) {
    if (!urls.length) {
      return;
    }
    if (
      Services.prefs.getBoolPref(WARN_ON_OPEN_PREF) &&
      urls.length >= Services.prefs.getIntPref(MAX_OPEN_PREF)
    ) {
      const answer = await lazy.openSvalDialog(win, {
        title: text("favorites-menu-open-tabs-title", { count: urls.length }),
        body: text("favorites-menu-open-tabs-body"),
        checkboxes: [
          {
            id: "warn",
            label: text("favorites-menu-open-tabs-warn"),
            checked: true,
          },
        ],
        primary: text("favorites-menu-open-tabs-confirm"),
      });
      if (!answer.ok) {
        return;
      }
      if (!answer.checked.warn) {
        Services.prefs.setBoolPref(WARN_ON_OPEN_PREF, false);
      }
    }
    const load = () =>
      urls.forEach((url, i) =>
        win.openTrustedLinkIn(url, "tab", { inBackground: i > 0 })
      );
    const observer = win.SvalPanel?.observer;
    if (parent && observer) {
      observer.openingIn(parent, load);
    } else {
      load();
    }
  },

  /**
   * @param {Window} win
   * @param {object} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _rename(win, target) {
    const folder = target.kind === "folder";
    let heading = folder
      ? "favorites-menu-rename-folder-title"
      : "favorites-menu-rename-favorite-title";
    if (lazy.SvalFavoritesStore.readyInstance?.isPinned(target.guid)) {
      heading = folder
        ? "favorites-menu-rename-pin-folder-title"
        : "favorites-menu-rename-pin-title";
    }
    const answer = await lazy.openSvalDialog(win, {
      icon: "pencil",
      title: text(heading),
      field: { label: text("favorites-menu-name-field"), value: target.title },
      primary: text("favorites-menu-rename-confirm"),
    });
    const title = answer.ok ? answer.value.trim() : "";
    if (title) {
      await lazy.SvalFavorites.rename(target.guid, title);
    }
  },

  /**
   * @param {Window} win
   * @param {object} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _editAddress(win, target) {
    const { SvalFavorites } = lazy;
    const answer = await lazy.openSvalDialog(win, {
      icon: "pencil",
      title: text("favorites-menu-edit-address-title"),
      field: {
        label: text("favorites-menu-address-field"),
        value: target.url,
        validate: value =>
          SvalFavorites.addressOf(value)
            ? ""
            : text("favorites-menu-address-invalid"),
      },
      primary: text("favorites-menu-edit-address-confirm"),
    });
    if (answer.ok) {
      await SvalFavorites.setAddress(target.guid, answer.value);
    }
  },

  /**
   * @param {Window} win
   * @param {object} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _delete(win, target) {
    if (target.kind === "folder") {
      const n =
        lazy.SvalFavoritesStore.readyInstance?.countIn(target.guid) ?? 0;
      if (n) {
        const answer = await lazy.openSvalDialog(win, {
          icon: "trash",
          tone: "danger",
          title: text("favorites-menu-delete-folder-title", {
            name: target.title,
          }),
          body: text("favorites-menu-delete-folder-body", { count: n }),
          primary: text("favorites-menu-delete-folder-confirm"),
        });
        if (!answer.ok) {
          return;
        }
      }
    }
    await lazy.SvalFavorites.delete(target.guid);
  },

  /**
   * Makes a folder inside the folder the menu opened in, or beside the item
   * it opened on: a pin folder when that is the pins row or one of its pin
   * folders.
   *
   * @param {Window} win
   * @param {object|null} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _newFolder(win, target) {
    let parent = lazy.FAVORITES_ROOT;
    if (target?.kind === "folder") {
      parent = target.guid;
    } else if (target) {
      parent = target.item.parentGuid ?? parent;
    }
    const pins =
      parent === lazy.PINS_ROOT ||
      !!lazy.SvalFavoritesStore.readyInstance?.isPinned(parent);
    const answer = await lazy.openSvalDialog(win, {
      icon: "pencil",
      title: text(
        pins
          ? "favorites-menu-new-pin-folder-title"
          : "favorites-menu-new-folder-title"
      ),
      field: { label: text("favorites-menu-name-field") },
      primary: text("favorites-menu-new-folder-confirm"),
    });
    const title = answer.ok ? answer.value.trim() : "";
    if (title) {
      await lazy.SvalFavorites.newFolder(parent, title);
    }
  },

  /**
   * Puts a separator before the item the menu opened on, or at the end of
   * the folder whose empty area it opened in, as Firefox's own New Separator
   * does (`PlacesViewBase.insertionPoint`).
   *
   * @param {object|null} target What the menu opened on (`targetOf`).
   * @returns {Promise<void>}
   */
  async _newSeparator(target) {
    if (!target || target.root) {
      await lazy.SvalFavorites.newSeparator(
        target?.guid ?? lazy.FAVORITES_ROOT
      );
      return;
    }
    await lazy.SvalFavorites.newSeparator(
      target.item.parentGuid,
      target.item.index
    );
  },
};
