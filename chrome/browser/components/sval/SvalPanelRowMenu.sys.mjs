/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Workspace panel's row menu: the context menu of a row of the tree,
 * whose entries also fill the menu bar's Tab menu (`SvalMenuBar`) and the
 * menu of a split's footers and toolbar button (`SvalWindow`). It is
 * built once, shows the entries that fit what it was opened on, and runs
 * them through the panel's `run`, as a key does.
 *
 * Each entry's id in the menu is the command it runs. A submenu's entries
 * are `moveParent:`, `joinSplit:` or `moveWorkspace:` and the node they
 * name, which is their data, and `newGroup`.
 *
 * The panel makes one of these for its window.
 */

import {
  COPY_CLEAN_ADDRESS_KEY,
  MENU_KEYS,
  REOPEN_TAB_KEY,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
  tidySeparators,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  SELECTION_COMMANDS,
  addToSplitChoices,
  agentLabelOf,
  archiveTabs,
  archiveTakes,
  contextMenuItems,
  groupSelectionTarget,
  isPane,
  moveTarget,
  moveToGroupChoices,
  neverArchived,
  splitHasRoom,
  splitPanes,
  splitTabs,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  GROUP,
  TAB,
  WORKSPACE,
  childrenByParent,
  displayName,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalFeeds: "moz-src:///browser/components/sval/SvalFeeds.sys.mjs",
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  canUnload: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  isKeptLoaded: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
});

const text = textFrom("sval/panel.ftl");

/**
 * The message for Archive's label, by what it takes
 * (`SvalPanelModel.archiveTakes`).
 */
const ARCHIVE_LABELS = Object.freeze({
  tab: "panel-row-archive-tab",
  split: "panel-row-archive-split",
  tabs: "panel-row-archive-tabs",
});

/**
 * The menu bar's Tab menu's entries, in its order, by the row menu's command,
 * each with the message for its menu bar label. A separator has none.
 */
const TAB_MENU_LABELS = {
  duplicate: "panel-tab-menu-duplicate",
  rename: "panel-tab-menu-rename",
  clearLabel: "panel-tab-menu-clear-label",
  pin: "panel-tab-menu-pin",
  unpin: "panel-tab-menu-unpin",
  pinHere: "panel-tab-menu-pin-here",
  moveBefore: "panel-tab-menu-move-before",
  moveAfter: "panel-tab-menu-move-after",
  moveToGroup: "panel-row-move-to-group",
  moveToWorkspace: "panel-row-move-to-workspace",
  moveToPeek: "panel-row-move-to-peek",
  copyMarkdownLink: "panel-row-copy-markdown-link",
  isolateSeparator: "",
  isolateTab: "panel-row-isolate-tab",
  shareTab: "panel-row-share-tab",
  unload: "panel-tab-menu-unload",
  keepLoaded: "panel-tab-menu-keep-loaded",
  splitSeparator: "",
  createSplit: "panel-row-create-split",
  addToSplit: "panel-row-add-to-split",
  addTabToSplit: "panel-row-add-tab-to-split",
  separate: "panel-row-separate",
  movePaneLeft: "panel-row-move-pane-left",
  movePaneRight: "panel-row-move-pane-right",
  renameSplit: "panel-row-rename-split",
  archiveSeparator: "",
  archive: ARCHIVE_LABELS.tab,
  neverArchive: "panel-row-never-archive",
};

/** The Tab menu's own separators, which no row's menu has. */
const BAR_SEPARATORS = [
  "isolateSeparator",
  "splitSeparator",
  "archiveSeparator",
];

/**
 * One item per command a row's menu can offer, in the row menu's order,
 * for the row menu and the menu bar's Tab menu.
 *
 * @param {object} [labels] The messages for labels by command, over the row
 *   menu's own.
 * @returns {Array<object>}
 */
function rowItems(labels = {}) {
  // An item a row's key also runs names that key (`SvalShortcuts`). A key
  // of Firefox's, given by its id alone, can be remapped, so its
  // accelerator is left to the item's accessible
  // (`XULMenuitemAccessible::KeyboardShortcut`), which reads the key as it
  // is.
  const item = (command, label, key) => ({
    id: command,
    label: text(labels[command] ?? label),
    key,
  });
  const checkItem = (command, label) => ({
    ...item(command, label),
    type: "checkbox",
  });
  const submenu = (command, label) => ({
    ...item(command, label),
    items: [],
  });
  const keys = MENU_KEYS;
  const splitKey = { id: "key_addTabSplitView" };

  // Each block of like entries follows a separator, in the order
  // `SvalPanelModel.contextMenuItems` lists them.
  const separator = command => ({ id: command, type: "separator" });

  return [
    item("refresh", "panel-row-refresh"),
    checkItem("showHidden", "panel-row-show-hidden"),
    item("openFeedSite", "panel-row-open-feed-site"),
    item("backToItem", "panel-row-back-to-item"),
    item("openInNewTab", "panel-row-open-in-new-tab"),
    item("markUnread", "panel-row-mark-unread"),
    // Names no key: Accel+T opens its tab at the top of the Workspace, and
    // this one opens inside the row.
    item("addTab", "panel-row-add-tab"),
    item("addGroup", "panel-row-add-group"),
    separator("nameSeparator"),
    item("rename", "panel-row-rename", keys.rename),
    // Shown on a tab that has a label (`sync`).
    item("clearLabel", "panel-row-clear-label"),
    item("edit", "panel-row-edit"),
    item("duplicate", "panel-row-duplicate"),
    item("copyMarkdownLink", "panel-row-copy-markdown-link"),
    item("copyCleanAddress", "panel-row-copy-clean-address", {
      id: COPY_CLEAN_ADDRESS_KEY,
    }),
    separator("keepSeparator"),
    // Firefox's "Pin Tab", which is a pin of Sval's (pins spec §8.1).
    item("pin", "panel-row-pin"),
    item("pinHere", "panel-row-pin-here"),
    // Labelled for the row's page on every `popupshowing`, as the favorite
    // button is (`#syncFavorite`).
    item("favorite", "panel-row-favorite-add"),
    item("moveGroupToFavorites", "panel-row-move-group-to-favorites"),
    separator("moveSeparator"),
    item("moveBefore", "panel-row-move-before", keys.moveUp),
    item("moveAfter", "panel-row-move-after", keys.moveDown),
    // "Move to Group" is filled on every `popupshowing`, because which
    // groups it lists depends on the row and on a document another
    // device may have changed since the last time it opened.
    submenu("moveToGroup", "panel-row-move-to-group"),
    item("groupSelection", "panel-row-group-selection"),
    // "Move to Workspace" is filled the same way, because the workspaces it
    // lists change whenever a peer adds or removes one.
    submenu("moveToWorkspace", "panel-row-move-to-workspace"),
    item("moveToPeek", "panel-row-move-to-peek"),
    item("createSplit", "panel-row-create-split", splitKey),
    // Filled each time the menu opens, with the splits that have room.
    submenu("addToSplit", "panel-row-add-to-split"),
    item("addTabToSplit", "panel-row-add-tab-to-split", splitKey),
    item("separate", "panel-row-separate", { id: "key_separateTabSplitView" }),
    item("movePaneLeft", "panel-row-move-pane-left", keys.movePaneLeft),
    item("movePaneRight", "panel-row-move-pane-right", keys.movePaneRight),
    item("renameSplit", "panel-row-rename-split"),
    separator("loadSeparator"),
    // Labelled, and hidden while nothing plays, on every `popupshowing`
    // (`#syncMedia`).
    item("media", "panel-media-pause"),
    item("unload", "panel-row-unload"),
    checkItem("keepLoaded", "panel-row-keep-loaded"),
    checkItem("neverArchive", "panel-row-never-archive"),
    // One of the two shows, for whether the tab has a jar of its own
    // (`#syncIsolation`).
    item("isolateTab", "panel-row-isolate-tab"),
    item("shareTab", "panel-row-share-tab"),
    separator("closeSeparator"),
    // Labelled for what it takes on every `popupshowing` (`#syncArchive`).
    item("archive", ARCHIVE_LABELS.tab),
    item("close", "panel-row-close", keys.delete),
    item("closeSplit", "panel-row-close-all"),
    item("reopenTab", "panel-row-reopen-tab", {
      id: REOPEN_TAB_KEY,
    }),
    item("deleteGroup", "panel-row-delete-group", keys.delete),
    item("deleteWorkspace", "panel-row-delete-workspace"),
  ];
}

/**
 * The menu bar's Tab menu's entries (`SvalMenuBar`): the row menu's that act
 * on one tab, labelled as the menu bar labels its items, for
 * `SvalPanelRowMenu.syncBar` to fit to the selected tab. Unpin is the
 * Tab menu's alone: a selected pin has no row, and the pin's own menu has
 * the entry (`SvalPinsRow`).
 *
 * @returns {Array<object>}
 */
export function tabMenuItems() {
  const items = new Map(rowItems(TAB_MENU_LABELS).map(item => [item.id, item]));
  return Object.keys(TAB_MENU_LABELS).map(
    command =>
      items.get(command) ??
      (BAR_SEPARATORS.includes(command)
        ? { id: command, type: "separator" }
        : { id: command, label: text(TAB_MENU_LABELS[command]) })
  );
}

/** The row menu's commands that act on a split from any of its panes. */
const SPLIT_COMMANDS = [
  "addTabToSplit",
  "separate",
  "movePaneLeft",
  "movePaneRight",
  "renameSplit",
];

/**
 * The row menu's entries that act on a split, for the menu a pane's footer
 * and the toolbar's split button open (`SvalWindow`), which
 * `SvalPanelRowMenu.syncSplitMenu` fits to a pane.
 *
 * @returns {{[command: string]: object}} each entry by its command.
 */
export function splitMenuItems() {
  return Object.fromEntries(
    rowItems()
      .filter(item => SPLIT_COMMANDS.includes(item.id))
      .map(item => [item.id, item])
  );
}

/**
 * What the row menu reads of its panel, and asks of it.
 *
 * @typedef {object} PanelView
 * @property {object} nodes The document's `nodes` map as the panel draws it.
 * @property {object} workspace The window's `SvalWindowWorkspace`.
 * @property {object} selection The window's `SvalPanelSelection`.
 * @property {object|null} pins The window's pins row.
 * @property {object|null} observer The window's `SvalTabObserver`.
 * @property {boolean} inMemory Whether the window's tree is in memory.
 * @property {boolean} isPrivate Whether the window is private.
 * @property {boolean} built Whether the panel's frame is built.
 * @property {(id: string) => object|null} rowFor A drawn row.
 * @property {(id: string) => Element|null} rowElementFor A drawn row's element.
 * @property {(id: string) => void} focusRow Focuses a row.
 * @property {(row: object) => string} movingId The node a move of a row moves.
 * @property {(row: object) => object[]} tabsUnder The window's tabs for a
 *   row and what is inside it.
 * @property {(action: string|null) => string} mediaLabel What a media
 *   action is called.
 * @property {(kind: string) => string} untitled What a node with no name
 *   is called.
 * @property {(ids: string[]) => boolean} closesSelection Whether Close
 *   closes a selection.
 * @property {() => Set<string>} transparentIds Groups drawn as their
 *   contents.
 * @property {(ids: string[]) => Array<object|string>} moveToWorkspaceItems
 *   The Workspaces rows can move to, as `SvalMenu` items.
 * @property {(what: string, action: Function) => Promise} guard Runs a
 *   command, as a key's runs.
 * @property {(command: string, row: object) => void} run Runs a row's
 *   command.
 * @property {Function} moveInto Moves nodes into a group.
 * @property {Function} newGroupWith Makes a group of nodes.
 * @property {Function} joinSplit Adds a tab to a split.
 * @property {Function} moveToWorkspace Moves nodes to a Workspace.
 * @property {(ids: string[]) => Promise} archive Archives tabs now.
 * @property {() => boolean} canReopenTab Whether a closed tab can be
 *   reopened.
 * @property {(ids: string[], on: boolean) => Promise} setNeverArchive Sets
 *   or clears tabs' Never Archive.
 */

/** One window's row menu. */
export class SvalPanelRowMenu {
  #window;

  /** @type {PanelView} */
  #view;

  /** The row menu, as `SvalMenu.create` gave it, once built. */
  #menu = null;

  /** The row the menu was last opened on, as a node id. */
  #rowId = null;

  /**
   * @param {Window} win The panel's chrome window.
   * @param {PanelView} view
   */
  constructor(win, view) {
    this.#window = win;
    this.#view = view;
  }

  /** The row the menu was last opened on, as a node id. */
  get rowId() {
    return this.#rowId;
  }

  /** The row menu, as `SvalMenu.create` gave it. */
  get menu() {
    return this.#menu;
  }

  /**
   * Builds the row context menu once in `#mainPopupSet`. A `<menupopup>` is
   * what gives the menu keyboard navigation, dismissal and platform
   * placement for free, which is why Firefox's own context menus are XUL
   * popups too.
   *
   * One item per possible command, shown or hidden per row kind on
   * `popupshowing` (`#onShowing`) rather than rebuilt each time: the menu's
   * own `command` event is what runs the action, so there is nothing to
   * rebuild.
   *
   * @returns {Element} the `menupopup`.
   */
  build() {
    this.#menu = SvalMenu.create(this.#window.document, {
      name: "sval-row-context-menu",
      items: rowItems(),
      onShowing: () => this.#onShowing(),
      onCommand: (id, data, event) => this.#onCommand(event),
    });
    return this.#menu.popup;
  }

  /**
   * Opens the row context menu for `row`: at the pointer for a mouse
   * `contextmenu`, and under the row for a key, as `SvalFavoritesMenu._onKey`
   * opens the Favorites menu's.
   *
   * The row is selected before the menu opens, so "New Group" below files
   * inside the row the menu is for rather than whatever the tree's selection
   * happened to be already. A row of a selection keeps the
   * selection, and the menu acts on all of it (spec §10.5); any other row
   * clears it.
   *
   * @param {object} row A row from `SvalPanelModel.rows`.
   * @param {MouseEvent} [event] The `contextmenu`, when there is one.
   */
  open(row, event) {
    this.#view.focusRow(row.id);
    if (!this.#view.selection.around(row)) {
      this.#view.selection.clear(row.id);
      this.#view.selection.select(row.id);
    }
    this.#rowId = row.id;
    this.#menu.openAt(event, this.#view.rowElementFor(row.id));
  }

  /**
   * Shows only the commands {@link SvalPanelModel.contextMenuItems} names for
   * the row the menu was opened on, then extensions' items for its tab. An
   * entry the row's list names can still be hidden here, as a pin is where
   * `canPin` refuses, and SvalMenu hides its block's separator with it.
   */
  #onShowing() {
    const row = this.#view.rowFor(this.#rowId);
    this.sync(this.#menu.popup, row, this.#view.selection.around(row));
    this.#addExtensionItems(row);
  }

  /**
   * Has the menus API add extensions' `tab` items for `row`'s tab, the one
   * the menu was opened on. Its builder hears `on-build-contextmenu`
   * (`menuTracker.observe` in ext-menus.js) as a page's context menu sends
   * it: it adds the items at the menu's end, fires `menus.onShown`, hands
   * `menus.onClicked` this tab, and takes the items out as the menu hides.
   * A row this window holds no tab for, such as a group's, gets none.
   *
   * @param {object|null} row
   */
  #addExtensionItems(row) {
    const tab = row && this.#view.observer?.tabFor(row.id);
    if (!tab) {
      return;
    }
    const subject = {
      menu: this.#menu.popup,
      tab,
      pageUrl: tab.linkedBrowser.currentURI.spec,
      onTab: true,
    };
    subject.wrappedJSObject = subject;
    Services.obs.notifyObservers(subject, "on-build-contextmenu");
  }

  /**
   * Shows the entries of a menu built from `rowItems` that
   * {@link SvalPanelModel.contextMenuItems} names for `row`, and fits them to
   * it, or to the selection it is one of.
   *
   * @param {Element} menu
   * @param {object|null} row
   * @param {string[]|null} [several] The selection the menu acts on.
   * @param {boolean} [bar] Whether `menu` is the menu bar's Tab menu.
   */
  sync(menu, row, several = null, bar = false) {
    const shown = new Set(
      row
        ? contextMenuItems(row.kind, {
            temporary: !!this.#view.inMemory,
            showsFavorites: !this.#view.inMemory || !!this.#view.isPrivate,
            pane: !!row.split,
            several: !!several,
            bar,
            agent: !!agentLabelOf(this.#view.nodes, this.#view.workspace.id),
            feed: !!row.feed,
            feedItem: !!row.feedItem,
          })
        : []
    );
    for (const child of menu.querySelectorAll(`:scope > [${MENU_ID_ATTR}]`)) {
      child.hidden = !shown.has(child.getAttribute(MENU_ID_ATTR));
      child.removeAttribute("disabled");
    }
    const item = command => itemOf(menu, command);
    // An agent's workspace shows no pins (pins spec §7), and a pin is a web
    // page's.
    for (const command of ["pin", "pinHere"]) {
      const pin = item(command);
      if (pin && !pin.hidden && row) {
        pin.hidden =
          row.kind === GROUP
            ? !this.#view.pins?.canPinGroup(row.id)
            : !this.#view.pins?.canPin(row.id);
      }
    }
    const clearLabel = item("clearLabel");
    if (clearLabel && !clearLabel.hidden) {
      clearLabel.hidden = !this.#view.nodes[row?.id]?.appearance?.label;
    }
    this.#syncArchive(menu, row, several);
    // Offered while the item's tab is off its item's page, as a pin's Back
    // to saved page is.
    const backToItem = item("backToItem");
    if (backToItem && !backToItem.hidden) {
      const url = lazy.SvalFeeds.current?.itemOf(row.feedItem, row.id)?.url;
      const at = this.#view.nodes[row.id]?.content?.url;
      backToItem.hidden = !url || !at || url === at;
    }
    const showHidden = item("showHidden");
    if (showHidden && !showHidden.hidden) {
      showHidden.toggleAttribute(
        "checked",
        !!lazy.SvalFeeds.current?.showsHidden(row.id)
      );
    }
    if (row) {
      this.#syncIsolation(menu, row);
    }
    item("reopenTab")?.toggleAttribute("disabled", !this.#view.canReopenTab());
    if (several) {
      this.#syncSelection(menu, several);
      return;
    }
    if (row) {
      this.#syncMoves(menu, row);
      item("unload")?.toggleAttribute(
        "disabled",
        !this.#view.tabsUnder(row).some(lazy.canUnload)
      );
      this.#syncKeepLoaded(menu, row);
      this.#syncMedia(menu, row);
      this.#syncFavorite(menu, row);
    }
    if (row?.split) {
      this.#syncSplit(menu, row);
    } else if (row?.kind === TAB) {
      this.#fillAddToSplit(menu, row);
    }
  }

  /**
   * Fits Archive and Never Archive to the tabs they act on
   * (`SvalPanelModel.archiveTabs`): hidden for a selection holding anything
   * but tabs, Archive labelled for what it takes, and Never Archive checked
   * when every tab carries the mark. Archive waits for the Archive to load.
   *
   * @param {Element} menu
   * @param {object|null} row
   * @param {string[]|null} several The selection the menu acts on.
   */
  #syncArchive(menu, row, several) {
    const archive = itemOf(menu, "archive");
    const never = itemOf(menu, "neverArchive");
    if (!archive || archive.hidden) {
      return;
    }
    const ids = archiveTabs(this.#view.nodes, row.id, several);
    archive.hidden = never.hidden = !ids;
    if (!ids) {
      return;
    }
    const takes = archiveTakes(this.#view.nodes, ids);
    archive.setAttribute("label", text(ARCHIVE_LABELS[takes]));
    archive.dataset.takes = takes;
    archive.toggleAttribute("disabled", !lazy.SvalArchive.instance?.ready);
    never.toggleAttribute("checked", neverArchived(this.#view.nodes, ids));
  }

  /**
   * Shows Isolate Tab… on a tab that shares its Workspace's jar, and Stop
   * Isolating Tab… on one with a jar of its own.
   *
   * @param {Element} menu
   * @param {object} row
   */
  #syncIsolation(menu, row) {
    const isolate = itemOf(menu, "isolateTab");
    const share = itemOf(menu, "shareTab");
    if (!isolate || isolate.hidden) {
      return;
    }
    const isolated = this.#view.nodes[row.id]?.lifecycle?.isolated === true;
    isolate.hidden = isolated;
    share.hidden = !isolated;
  }

  /**
   * Checks Keep Awake when `row`'s tab is kept loaded, and disables it when
   * this window holds no tab for the row.
   *
   * @param {Element} menu
   * @param {object} row
   */
  #syncKeepLoaded(menu, row) {
    const item = itemOf(menu, "keepLoaded");
    if (!item) {
      return;
    }
    const tab = this.#view.observer?.tabFor(row.id);
    item.toggleAttribute("disabled", !tab);
    item.toggleAttribute("checked", !!tab && lazy.isKeptLoaded(tab));
  }

  /**
   * Shows the media entry while `row`'s media button does, labelled for what
   * it does ({@link _rowMedia}).
   *
   * @param {Element} menu
   * @param {object} row
   */
  #syncMedia(menu, row) {
    const item = itemOf(menu, "media");
    if (!item || item.hidden) {
      return;
    }
    const action = lazy.SvalFirefox.mediaActionOf(this.#view.tabsUnder(row));
    item.hidden = !action;
    item.setAttribute("label", this.#view.mediaLabel(action));
  }

  /**
   * Names what Add to Favorites does for `row`'s page, adding it or taking
   * it out as the favorite button does (`SvalFavorites.toggle`), and
   * disables it when this window holds no tab for the row.
   *
   * @param {Element} menu
   * @param {object} row
   */
  #syncFavorite(menu, row) {
    const item = itemOf(menu, "favorite");
    if (!item || item.hidden) {
      return;
    }
    const tab = this.#view.observer?.tabFor(row.id);
    const starred =
      !!tab &&
      lazy.SvalFavorites.isCurrentFavorite(this.#window, tab.linkedBrowser);
    item.toggleAttribute("disabled", !tab);
    item.setAttribute(
      "label",
      text(starred ? "panel-row-favorite-remove" : "panel-row-favorite-add")
    );
    item.dataset.favorite = String(starred);
    // Accel+D adds the shown tab's page and never removes one
    // (`SvalFavorites.addPage`). A menu names the key of the command on
    // whichever tab it was opened for, so adding names it on every row.
    if (!starred) {
      item.setAttribute("key", "addBookmarkAsKb");
    } else {
      item.removeAttribute("key");
    }
  }

  /**
   * Fills "Add to Split" with the splits in this window's workspace that have
   * room for `row`'s tab, each named as its row is: its name, or its pages'
   * titles.
   *
   * @param {Element} menu
   * @param {object} row A tab's row, not a pane's.
   */
  #fillAddToSplit(menu, row) {
    const parent = itemOf(menu, "addToSplit");
    const choices = addToSplitChoices(
      this.#view.nodes,
      row.id,
      this.#view.workspace.id
    );
    const byParent = childrenByParent(this.#view.nodes);
    SvalMenu.fill(
      parent.menupopup,
      choices.map(split => {
        const titles = splitTabs(this.#view.nodes, split, byParent).map(
          id => displayName(this.#view.nodes[id]) || this.#view.untitled(TAB)
        );
        return {
          id: `joinSplit:${split}`,
          data: split,
          label:
            this.#view.nodes[split].content?.name ||
            new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
              type: "unit",
              style: "short",
            }).format(titles),
        };
      })
    );
    parent.toggleAttribute("disabled", !choices.length);
  }

  /**
   * Fits a pane's split entries to its place: Add Tab to Split… is disabled
   * on a full split, Move Pane Left on the first pane and Move Pane Right on
   * the last, and Close All reads Close Both when there are two (split-view
   * spec §6.3).
   *
   * @param {Element} menu
   * @param {object} pane A pane's row.
   */
  #syncSplit(menu, pane) {
    itemOf(menu, "addTabToSplit").toggleAttribute(
      "disabled",
      !splitHasRoom(this.#view.nodes, pane.split)
    );
    itemOf(menu, "movePaneLeft").toggleAttribute(
      "disabled",
      pane.posinset === 1
    );
    itemOf(menu, "movePaneRight").toggleAttribute(
      "disabled",
      pane.posinset === pane.setsize
    );
    // Close All closes the split's every tab, more than one run's when a
    // merge left it holding more than four.
    const tabs = splitTabs(this.#view.nodes, pane.split);
    // The Tab menu has no Close All.
    const closeAll = itemOf(menu, "closeSplit");
    closeAll?.setAttribute(
      "label",
      text(tabs.length === 2 ? "panel-row-close-both" : "panel-row-close-all")
    );
    closeAll?.toggleAttribute("data-both", tabs.length === 2);
  }

  /**
   * Disables the moves `row` has nowhere to make, and fills "Move to Group"
   * and "Move to Workspace" with the places it can go.
   *
   * Asked of the same model functions the keyboard and a drop use, so the
   * menu never offers a move one of those would refuse.
   *
   * @param {Element} menu
   * @param {object} row The row the menu was opened on.
   */
  #syncMoves(menu, row) {
    // A pane's moves move its split (split-view spec §6.3).
    const id = this.#view.movingId(row);
    for (const command of ["moveBefore", "moveAfter"]) {
      const possible = moveTarget(this.#view.nodes, id, command);
      itemOf(menu, command).toggleAttribute("disabled", !possible);
    }
    this.#fillMoveToGroup(menu, [id]);
    this.#fillMoveToWorkspace(menu, [row.id]);
  }

  /**
   * Fits a menu opened on a selection to it (spec §10.5): the entries that
   * act on one row are disabled, Close is disabled unless every selected row
   * is a tab, and the moves list where the whole selection can go.
   *
   * @param {Element} menu
   * @param {string[]} several The selected rows.
   */
  #syncSelection(menu, several) {
    const roots = this.#view.selection.roots(several);
    for (const child of menu.querySelectorAll(`:scope > [${MENU_ID_ATTR}]`)) {
      if (
        child.localName !== "menuseparator" &&
        !SELECTION_COMMANDS.has(child.getAttribute(MENU_ID_ATTR))
      ) {
        child.setAttribute("disabled", "true");
      }
    }
    itemOf(menu, "close")?.toggleAttribute(
      "disabled",
      !this.#view.closesSelection(several)
    );
    itemOf(menu, "groupSelection")?.toggleAttribute(
      "disabled",
      !groupSelectionTarget(this.#view.nodes, roots)
    );
    this.#fillMoveToGroup(menu, roots);
    this.#fillMoveToWorkspace(menu, roots);
  }

  /**
   * Fills "Move to Group" with the places `ids` can go, then "New Group…",
   * which makes a group in the first one's place and moves them all into it.
   *
   * The submenu's entries are indented by depth with em spaces. A native
   * `NSMenu` draws labels and nothing else, so indentation in the label is the
   * one way to show nesting there, and an em space survives where leading
   * ordinary spaces may be trimmed.
   *
   * @param {Element} menu
   * @param {string[]} ids The nodes a move moves.
   */
  #fillMoveToGroup(menu, ids) {
    const choices = moveToGroupChoices(
      this.#view.nodes,
      ids,
      this.#view.workspace.id,
      {
        transparent: this.#view.transparentIds(),
      }
    );
    const items = [];
    for (const choice of choices) {
      const entry = { id: `moveParent:${choice.id}`, data: choice.id };
      if (choice.kind === WORKSPACE) {
        entry.label = text("panel-row-no-group");
      } else {
        const node = this.#view.nodes[choice.id];
        const name = node?.content?.name || this.#view.untitled(choice.kind);
        const emoji = node?.appearance?.emoji;
        entry.label =
          " ".repeat(choice.depth) + (emoji ? `${emoji} ${name}` : name);
        // The indent shows nesting only to the eye.
        const outer = this.#view.nodes[node?.placement?.parent];
        if (choice.depth > 0 && outer) {
          entry.attributes = {
            "aria-description": text("panel-row-in-group", {
              name: outer.content?.name || this.#view.untitled(outer.kind),
            }),
          };
        }
      }
      items.push(entry);
      if (choice.kind === WORKSPACE && choices.length > 1) {
        items.push("separator");
      }
    }
    items.push("separator", {
      id: "newGroup",
      label: text("panel-row-new-group-named"),
    });
    SvalMenu.fill(itemOf(menu, "moveToGroup").menupopup, items);
  }

  /**
   * Runs the clicked menu item through the same `run` every keyboard command
   * and header button already goes through, so a menu entry is never a second
   * implementation of the action it names.
   *
   * @param {Event} event `command` from a `menuitem`.
   */
  #onCommand(event) {
    const row = this.#view.rowFor(this.#rowId);
    this.#run(event, row, this.#view.selection.around(row));
  }

  /**
   * Runs an entry of a menu built from `rowItems` on `row`, or on
   * the selection it is one of. A command `run` takes finds the selection
   * from `row` itself.
   *
   * @param {Event} event `command` from a `menuitem`.
   * @param {object|null} row
   * @param {string[]|null} [several] The selection the menu acts on.
   */
  #run(event, row, several = null) {
    const id = event.target.getAttribute(MENU_ID_ATTR);
    if (!row || !id) {
      return;
    }
    const data = SvalMenu.dataOf(event.target);
    // A pane's moves move its split (split-view spec §6.3).
    const moving = several
      ? this.#view.selection.roots(several)
      : this.#view.movingId(row);
    if (id.startsWith("moveParent:")) {
      this.#view.guard("moveInto", () =>
        this.#view.moveInto(moving, data, row.id)
      );
      return;
    }
    if (id === "newGroup") {
      this.#view.guard("newGroup", () =>
        this.#view.newGroupWith([moving].flat())
      );
      return;
    }
    if (id.startsWith("joinSplit:")) {
      this.#view.guard("joinSplit", () => this.#view.joinSplit(data, row.id));
      return;
    }
    if (id.startsWith("moveWorkspace:")) {
      this.#view.guard("moveToWorkspace", () =>
        this.#view.moveToWorkspace(moving, data)
      );
      return;
    }
    // On the tabs the menu was fitted to, so what it does is what its label
    // and check said.
    if (id === "archive" || id === "neverArchive") {
      const tabs = archiveTabs(this.#view.nodes, row.id, several);
      if (!tabs) {
        return;
      }
      this.#view.guard(id, () =>
        id === "archive"
          ? this.#view.archive(tabs)
          : this.#view.setNeverArchive(
              tabs,
              !neverArchived(this.#view.nodes, tabs)
            )
      );
      return;
    }
    this.#view.run(id, row);
  }

  /**
   * Fits the Tab menu's entries to the selected tab: its row's, or for a
   * selected pin, which has no row (pins spec §4), Move Pin to Favorites
   * and Unpin alone.
   *
   * @param {Element} menu The Tab menu's `menupopup`.
   */
  syncBar(menu) {
    const pin = this.#view.built ? this.#view.pins?.selectedPin : null;
    const row = pin ? null : this.#selectedTabRow();
    this.sync(menu, row, null, true);
    const pinItem = itemOf(menu, "pin");
    pinItem.setAttribute(
      "label",
      text(pin ? "panel-tab-menu-move-pin-to-favorites" : TAB_MENU_LABELS.pin)
    );
    pinItem.dataset.pinned = String(!!pin);
    itemOf(menu, "unpin").hidden = !pin;
    if (pin) {
      pinItem.hidden = false;
      itemOf(menu, "pinHere").hidden = true;
    }
    // The Tab menu's blocks are its own (`TAB_MENU_LABELS`), so the row
    // menu's list names none of their separators.
    for (const command of BAR_SEPARATORS) {
      itemOf(menu, command).hidden = !row;
    }
    tidySeparators(menu);
  }

  /**
   * @param {Event} event `command` in the menu bar's Tab menu.
   */
  runBarCommand(event) {
    if (!this.#view.built) {
      return;
    }
    const pin = this.#view.pins?.selectedPin;
    if (pin) {
      const command = event.target.getAttribute(MENU_ID_ATTR);
      if (command === "pin") {
        this.#view.guard("moveToFavorites", () =>
          this.#view.pins.moveToFavoritesGuid(pin.guid)
        );
      } else if (command === "unpin") {
        this.#view.guard("unpin", () => this.#view.pins.unpin(pin));
      }
      return;
    }
    this.#run(event, this.#selectedTabRow());
  }

  /**
   * Fits a menu holding {@link splitMenuItems} to the split `tab` is in. Its
   * entries are dimmed until the tree holds the split.
   *
   * @param {Element} menu
   * @param {object|null} tab A tab in a split.
   */
  syncSplitMenu(menu, tab) {
    const pane = this.#paneOf(tab);
    for (const command of SPLIT_COMMANDS) {
      itemOf(menu, command).toggleAttribute("disabled", !pane);
    }
    if (pane) {
      this.#syncSplit(menu, pane);
    }
  }

  /**
   * Runs one of {@link splitMenuItems} on the split `tab` is in.
   *
   * @param {string} command
   * @param {object|null} tab A tab in a split.
   */
  runSplitCommand(command, tab) {
    const pane = this.#paneOf(tab);
    if (pane) {
      this.#view.run(command, pane);
    }
  }

  /**
   * What a pane's row tells its split's commands, read from the tree: a
   * split on screen has no row while a group around it is collapsed.
   *
   * @param {object|null} tab
   * @returns {object|null} null when the tree holds `tab` in no split.
   */
  #paneOf(tab) {
    const id =
      tab && this.#view.built ? this.#view.observer?.nodeIdFor(tab) : null;
    const { nodes } = this.#view;
    if (!id || !isPane(nodes, id)) {
      return null;
    }
    const split = nodes[id].placement.parent;
    const run = splitPanes(nodes, split).find(panes => panes.includes(id));
    return {
      id,
      kind: TAB,
      split,
      posinset: run.indexOf(id) + 1,
      setsize: run.length,
    };
  }

  /** @returns {object|null} the selected tab's row, while the tree shows it. */
  #selectedTabRow() {
    if (!this.#view.built) {
      return null;
    }
    const id = this.#view.observer?.nodeIdFor(
      lazy.SvalTabBrowser.of(this.#window).selectedTab
    );
    return id ? this.#view.rowFor(id) : null;
  }

  /**
   * Fills "Move to Workspace" with the Workspaces `ids` can go to, as the
   * panel lists them.
   *
   * @param {Element} menu
   * @param {string[]} ids The rows the menu is for.
   */
  #fillMoveToWorkspace(menu, ids) {
    SvalMenu.fill(
      itemOf(menu, "moveToWorkspace").menupopup,
      this.#view.moveToWorkspaceItems(ids)
    );
  }
}

/**
 * @param {Element} menu A menu built from the row menu's items.
 * @param {string} command
 * @returns {Element|null} the item that runs `command`.
 */
function itemOf(menu, command) {
  return menu.querySelector(`:scope > [${MENU_ID_ATTR}="${command}"]`);
}
