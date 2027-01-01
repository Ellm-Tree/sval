/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The pins row at the top of the panel (pins spec §4–§8, §12), one per
 * window. It draws the pins the favorites document holds for the workspace
 * the window shows (`SvalPinsModel`), and selects, resets and closes their
 * pages through the window's `SvalPinPages`.
 *
 * Everything it knows of the pins it reads from `SvalFavoritesStore.home()`,
 * again on every change of Favorites; what it knows of a page it asks the
 * pages. It keeps nothing of either between draws but what is on screen. A
 * page closes only for a change the store names (favorites-native spec
 * §5.5), never because its pin is missing from a read.
 *
 * **Names and addresses are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { SvalFirefox } from "moz-src:///browser/components/sval/SvalFirefox.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  pinPages,
  SvalPinPages,
} from "moz-src:///browser/components/sval/SvalPinPages.sys.mjs";
import { SvalScope } from "moz-src:///browser/components/sval/SvalScope.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  isPin,
  pinGuidOf,
} from "moz-src:///browser/components/sval/SvalPinTab.sys.mjs";
import {
  ISOLATED_PIN_TEXT,
  NARROW_PANEL_PX,
  PINS_LINES_PREF,
  PINS_QUICK_PEEK_PREF,
  guidsOf,
  layout,
  perLine,
  pinOf,
  pinsInFolder,
  scopeFor,
  slotOf,
  slotsIn,
  numberedSlot,
} from "moz-src:///browser/components/sval/SvalPinsModel.sys.mjs";
import * as SvalPanelModel from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import * as SvalTree from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";
import {
  ariaShortcut,
  keyCapElement,
  keyOf,
  shortcutText,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  FAVORITES_CHANGED_TOPIC:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  PINS_ROOT: "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  FAVORITE_ICONS_CHANGED_TOPIC:
    "moz-src:///browser/components/sval/SvalFavoriteIcons.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  SvalFavoriteIcons:
    "moz-src:///browser/components/sval/SvalFavoriteIcons.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  localTooltip: "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
  SvalFavoritesMenu:
    "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalPins: "moz-src:///browser/components/sval/SvalPins.sys.mjs",
  SvalPanelReveal: "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  canUnload: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  copyMarkdownLink: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  copyText: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  isKeptLoaded: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  markdownLink: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  setKeptLoaded: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  unloadTabs: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
});

/** A pin dragged along the row, or out of a pin folder's popover. */
const PIN_DRAG_TYPE = "application/x-sval-pin";

const text = textFrom("sval/panel.ftl");

/**
 * The message for the name a pin folder made in the row takes (pins-root
 * spec §5).
 */
const NEW_PIN_FOLDER_NAME = "panel-pins-untitled-folder";

/** How long ⌘ is held before the slots show their shortcuts (§12.3). */
const SHORTCUTS_AFTER_MS = 400;

const STYLESHEET = "chrome://browser/content/sval/sval-pins.css";

/** The windows `sval-pins.css` is loaded in, which a window takes once. */
const styled = new WeakSet();

/** The menus' ids, one of each per window. */
export const PIN_MENU_ID = "sval-pin-context-menu";
export const ROW_MENU_ID = "sval-pins-row-context-menu";
const POPOVER_ID = "sval-pins-popover";

/**
 * The workspaces "Show in" lists (§7): the user's own, in the switcher's
 * order. An agent's is never one, so a pin the user is signed in to never
 * opens where an agent acts.
 *
 * @param {object} nodes The tree's nodes, by id.
 * @returns {{id: string, name: string}[]}
 */
export function showInWorkspaces(nodes) {
  return SvalTree.workspaceIds(nodes)
    .filter(id => SvalPanelModel.agentLabelOf(nodes, id) === null)
    .map(id => ({
      id,
      name: nodes[id]?.content?.name || text("panel-untitled-workspace"),
    }));
}

/** The ids a "Show in" submenu's items carry (`showInItem`). */
const SHOW_IN_ALL = "showInAll";
const SHOW_IN_NONE = "showInNone";
const SHOW_IN_BOX = "showIn:";

/** The selector of a "Show in" submenu's boxes. */
const SHOW_IN_BOXES = `[${MENU_ID_ATTR}^="${SHOW_IN_BOX}"]`;

/**
 * A context menu's "Show in" submenu (§7), for SvalMenu: Select all,
 * Deselect all, then one checkbox per workspace, ticked where the pin
 * shows, each `showIn:` and the workspace's id. The items leave the menu
 * open while the user ticks (`closemenu="none"`), and what they hold is
 * written as the submenu closes.
 *
 * @param {() => string} guidOf The pin the menu is open on.
 * @param {() => {id: string, name: string}[]} workspacesOf
 * @param {(err: Error) => void} onError A scope that was not saved.
 * @returns {object} the submenu's item.
 */
export function showInItem(guidOf, workspacesOf, onError) {
  return {
    id: "showIn",
    label: text("panel-pins-show-pin-in"),
    fill: popup => fillShowIn(popup, guidOf(), workspacesOf()),
    onHidden: popup => applyShowIn(popup).catch(onError),
  };
}

/**
 * @param {Element} popup The submenu's `menupopup`.
 * @param {string} guid
 * @param {{id: string, name: string}[]} workspaces
 * @returns {Array<object|string>} its items.
 */
function fillShowIn(popup, guid, workspaces) {
  const scope = lazy.SvalFavoritesStore.readyInstance?.pinScopeOf(guid) ?? null;
  const live = (scope ?? []).filter(id => workspaces.some(w => w.id === id));
  popup._svalShowIn = {
    guid,
    before: scope,
    workspaces: workspaces.map(w => w.id),
  };
  return [
    {
      id: SHOW_IN_ALL,
      label: text("panel-pins-show-in-all"),
      closemenu: "none",
    },
    {
      id: SHOW_IN_NONE,
      label: text("panel-pins-show-in-none"),
      closemenu: "none",
    },
    "separator",
    ...workspaces.map(({ id, name }) => ({
      id: `${SHOW_IN_BOX}${id}`,
      label: name,
      type: "checkbox",
      // Ticked by `onShowInCommand`, so every way a box is chosen ticks it
      // once.
      autocheck: false,
      closemenu: "none",
      checked: !live.length || live.includes(id),
      data: id,
    })),
  ];
}

/**
 * Handles a command in a "Show in" submenu, if it is one: a box ticks or
 * unticks, and Select all and Deselect all tick every box or none.
 *
 * @param {string} id The item's id in the menu.
 * @param {Event} event Its `command`.
 * @returns {boolean} Whether it was the submenu's.
 */
export function onShowInCommand(id, event) {
  const item = event.target;
  if (id.startsWith(SHOW_IN_BOX)) {
    if (item.getAttribute("checked") === "true") {
      item.removeAttribute("checked");
    } else {
      item.setAttribute("checked", "true");
    }
    return true;
  }
  if (id !== SHOW_IN_ALL && id !== SHOW_IN_NONE) {
    return false;
  }
  for (const box of item.parentElement.querySelectorAll(SHOW_IN_BOXES)) {
    if (id === SHOW_IN_ALL) {
      box.setAttribute("checked", "true");
    } else {
      box.removeAttribute("checked");
    }
  }
  return true;
}

/**
 * Writes what a "Show in" submenu holds as it closes (§7). Every box ticked
 * is every workspace; none ticked drops the change. The Favorites menu's
 * Undo puts the scope back (`SvalFavoritesStore.setPinScope`).
 *
 * @param {Element} popup
 * @returns {Promise<void>}
 */
async function applyShowIn(popup) {
  const state = popup._svalShowIn;
  popup._svalShowIn = null;
  const store = lazy.SvalFavoritesStore.readyInstance;
  if (!state || !store) {
    return;
  }
  const ticked = [...popup.querySelectorAll(SHOW_IN_BOXES)]
    .filter(box => box.getAttribute("checked") === "true")
    .map(box => SvalMenu.dataOf(box));
  const scope = scopeFor(ticked, state.workspaces);
  if (scope === undefined) {
    return;
  }
  const same = (a, b) =>
    JSON.stringify(a ?? null) === JSON.stringify(b ?? null);
  // Every workspace that exists ticked reads back as the same as before when
  // the pin was in every workspace already.
  if (same(scope, state.before) || (scope === null && !state.before)) {
    return;
  }
  await store.setPinScope(state.guid, scope);
}

/**
 * Deletes the pin or pin folder `guid` (pins-root spec §7). The
 * Favorites menu's Undo brings it back at its place in the row with its
 * scope (`SvalFavoritesStore.delete`).
 *
 * @param {string} guid
 * @returns {Promise<void>}
 */
export async function deletePin(guid) {
  await lazy.SvalFavorites.delete(guid);
}

/**
 * Marks an isolated pin's tile as an isolated tab's row is marked
 * (isolated tabs spec §5): the isolated Workspace's box at the tile's
 * corner, which the tile's description and tooltip put in words.
 *
 * @param {Element} slot The tile's `.sval-pin-slot`.
 * @param {Element} tile Its `button.sval-pin`.
 * @param {object|null} pin The pin the tile shows, which may be isolated.
 */
function markIsolated(slot, tile, pin) {
  if (!pin?.isolated) {
    return;
  }
  const mark = htmlElement(slot.ownerDocument, "span", {
    className: "sval-pin-isolated",
  });
  mark.setAttribute("aria-hidden", "true");
  slot.append(mark);
  const said = tile.getAttribute("aria-description");
  tile.setAttribute(
    "aria-description",
    said
      ? text("panel-pins-described-isolated", { description: said })
      : text("panel-pins-isolated")
  );
  tile.title += `\n${ISOLATED_PIN_TEXT}`;
}

/**
 * The caption a folder's tile, wide with one of its pins, names the folder
 * by over the pin's name, as a named split names itself over its panes.
 *
 * @param {Document} doc
 * @param {object} folder The pin folder.
 * @returns {Element}
 */
function pinFolderCaption(doc, folder) {
  const caption = htmlElement(doc, "span", {
    className: "sval-pin-folder-name",
  });
  caption.textContent = folder.name || text(NEW_PIN_FOLDER_NAME);
  return caption;
}

/**
 * The key held for Firefox's numbered tab keys, which pins take over: its
 * `key_selectTab1` names the modifier, `accel` on most platforms and `alt` on
 * GNOME (`NUM_SELECT_TAB_MODIFIER`, browser-sets.inc.xhtml).
 *
 * @param {Document} doc A browser window's document.
 * @returns {string} A `KeyboardEvent.key` value.
 */
function numberModifierKey(doc) {
  const modifier = doc
    .getElementById("key_selectTab1")
    ?.getAttribute("modifiers");
  if (modifier === "alt") {
    return "Alt";
  }
  return AppConstants.platform === "macosx" ? "Meta" : "Control";
}

/** One window's pins row. */
export class SvalPinsRow {
  #window;
  #panel;
  #pages;

  /** The block in the panel: the lines, then the hairline. */
  #block;
  #linesEl;
  #dropZone;

  /** The pin a tab's drop is making, until the drag's end takes it. */
  #dropped = null;
  #dropLine;

  /** `home()` as last read, and whether it has been. */
  #tiles = [];
  #loaded = false;

  /** The store the row listens to, and how to stop. */
  #store = null;
  #stopStore = null;

  /** What the last draw drew: the slots, and the laid-out lines. */
  #slots = [];
  #drawn = { lines: [], hidden: [] };

  /** Slot elements by key, kept across draws so a widening animates. */
  #els = new Map();

  #width = 0;
  #resize = null;
  #favicons = new Map();

  /** The item holding the row's roving focus, by key. */
  #focusKey = null;

  /** The pin the pointer pressed on was already selected. */
  #pressedSelected = false;

  #shortcutsTimer = null;
  /** The pin menu and the row's menu, as `SvalMenu.create` gave them. */
  #menu = null;
  #rowMenu = null;
  /** What the pin menu is open on: `{ pin, top }`. */
  #menuPin = null;
  #popover = null;
  /** The pins' popover, as `SvalPopover.create` gave it, once made. */
  #popoverHandle = null;
  #observer = {
    observe: (subject, topic, data) => {
      if (data === PINS_QUICK_PEEK_PREF) {
        // Each page holds the setting it was told; tell them again.
        for (const tab of lazy.SvalTabBrowser.of(this.#window).tabs) {
          if (SvalPinPages.pageOfTab(tab)) {
            lazy.SvalPins.tellPage(tab);
          }
        }
        return;
      }
      this.refresh();
    },
  };

  /** The pin dragged from the row. A tab's drag is the panel's (`draggedId`). */
  #drag = null;

  /** What the row listens to on anything other than its own block. */
  #listening = new SvalScope();

  /**
   * @param {Window} win A browser window.
   * @param {object} panel The window's `SvalPanel`.
   * @param {Element} block The element the panel put where the row goes.
   */
  constructor(win, panel, block) {
    this.#window = win;
    this.#panel = panel;
    this.#block = block;
    const doc = win.document;
    if (!styled.has(win)) {
      styled.add(win);
      win.windowUtils.loadSheetUsingURIString(
        STYLESHEET,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    block.classList.add("sval-pins");
    block.setAttribute("role", "toolbar");
    this.#linesEl = htmlElement(doc, "div", { className: "sval-pins-lines" });
    this.#dropZone = htmlElement(doc, "div", { className: "sval-pins-drop" });
    this.#dropZone.setAttribute("aria-hidden", "true");
    this.label();
    this.#dropLine = htmlElement(doc, "div", {
      className: "sval-pins-drop-line",
    });
    this.#dropLine.hidden = true;
    const hairline = htmlElement(doc, "div", {
      className: "sval-pins-hairline",
    });
    block.append(this.#linesEl, this.#dropZone, this.#dropLine, hairline);
    block.hidden = true;

    this.#pages = SvalPinPages.for(win, {
      workspaceId: () => lazy.SvalWindowWorkspace.of(this.#window).id,
      jar: pin =>
        lazy.SvalWorkspaceJar.pinJar(
          pin,
          lazy.SvalTabBrowser.of(win).defaultUserContextId ?? 0
        ),
      pinOf: guid => this.pinOf(guid),
      onChange: () => this.#pagesChanged(),
      onViewed: (workspaceId, guid) =>
        this.#panel.notePinViewed(workspaceId, guid),
      observer: () => this.#panel.observer,
      goTo: tab => this.#panel.goToPinPage(tab),
    });

    for (const type of [
      "click",
      "mousedown",
      "keydown",
      "contextmenu",
      "dragstart",
      "dragend",
      "dragover",
      "dragleave",
      "drop",
    ]) {
      block.addEventListener(type, this);
    }
    // The panel's own drags show the drop zone while they last (§4). The
    // panel ends them through `dragEnded`.
    const root = block.closest(".sval-panel") ?? block.parentNode;
    const listen = (target, type, capture = false) => {
      if (target) {
        this.#listening.listen(target, type, this, capture);
      }
    };
    listen(root, "dragstart");
    listen(win, "keydown", true);
    listen(win, "keyup", true);
    listen(win, "blur");
    listen(win, "command", true);

    this.#resize = new win.ResizeObserver(entries => {
      const width = entries.at(-1)?.contentRect?.width ?? 0;
      if (Math.round(width) !== Math.round(this.#width)) {
        this.#width = width;
        this.render();
      }
    });
    this.#resize.observe(panel.container);

    this.#listening.topic(lazy.FAVORITES_CHANGED_TOPIC, this.#observer);
    this.#listening.topic(lazy.FAVORITE_ICONS_CHANGED_TOPIC, this.#observer);
    this.#listening.pref(PINS_LINES_PREF, this.#observer);
    this.#listening.pref(PINS_QUICK_PEEK_PREF, this.#observer);
    win.addEventListener("unload", () => this.stop(), { once: true });
    this.refresh();
  }

  stop() {
    this.#listening.end();
    this.#stopStore?.();
    this.#stopStore = null;
    this.#store = null;
    this.#resize?.disconnect();
  }

  /** The window's pin pages. */
  get pages() {
    return this.#pages;
  }

  /**
   * Whether this window shows pins at all (§7): never in a private window or
   * an agent's workspace.
   *
   * @returns {boolean}
   */
  get #enabled() {
    const panel = this.#panel;
    return (
      !panel.inMemory &&
      !panel.isPrivate &&
      !!panel.drawnWorkspaceId &&
      !panel.agentLabel
    );
  }

  /**
   * Reads the pins again from the store's last read, and draws them.
   *
   * @returns {Promise<void>}
   */
  async refresh() {
    const store = lazy.SvalFavoritesStore.readyInstance;
    this.#listenTo(store);
    if (this.#window.closed) {
      return;
    }
    this.#tiles = store ? store.home() : [];
    this.#loaded = !!store;
    this.render();
  }

  /**
   * Listens to the store the row reads, which tests and a profile's restart
   * can replace, for the changes it names.
   *
   * @param {object|null} store
   */
  #listenTo(store) {
    if (store === this.#store) {
      return;
    }
    this.#stopStore?.();
    this.#store = store;
    this.#stopStore = store?.addChangeListener(change =>
      this.#closeForChange(change)
    );
  }

  /**
   * Closes the pages a change takes from this window (spec §5.5): those of a
   * favorite removed, here or by a pass, and those of a favorite changed so
   * that its pin no longer shows in the page's workspace, such as an unpin,
   * a "Show in" change, or a move out of a pin folder. A folder's change
   * reaches the pages of everything inside it. A page whose favorite is
   * simply missing from a read is left alone. A page a pass takes is asked
   * first (`SvalPinPages.closeWhere`).
   *
   * @param {{changed: string[], removed: string[], fromPass?: boolean}} change
   */
  #closeForChange({ changed, removed, fromPass = false }) {
    const store = this.#store;
    if (!store || this.#window.closed || (!changed.length && !removed.length)) {
      return;
    }
    const named = new Set(removed);
    const within = guid => {
      named.add(guid);
      for (const child of store.children(guid)) {
        within(child.guid);
      }
    };
    changed.forEach(within);
    const removedHere = new Set(removed);
    const gone = (guid, jar) =>
      (removedHere.has(guid) && !store.get(guid)) ||
      !this.workspacesShowing(guid, jar).length;
    this.#pages.closeWhere(named, gone, { unasked: fromPass });
  }

  /**
   * The workspaces where selecting pin `guid` shows its page in jar `jar`:
   * those that show the pin and give its page that jar
   * (`SvalWorkspaceJar.pinJar`), this window's first.
   *
   * @param {string} guid
   * @param {number} jar A `userContextId`.
   * @returns {string[]} workspace ids.
   */
  workspacesShowing(guid, jar) {
    const { workspaces, shows } = this.#placement();
    const here = lazy.SvalWindowWorkspace.of(this.#window).id;
    return workspaces
      .filter(id => shows(id, guid, jar))
      .sort((a, b) => (b === here) - (a === here));
  }

  /**
   * Where the pins show, as the store and the tree have them at this moment.
   * The store's pins are read once for all that is asked of the answer, since
   * reading them parses every pin's address.
   *
   * @returns {{workspaces: string[], shows: Function}} The workspace ids, and
   *   whether workspace `id` shows pin `guid`'s page in `jar`.
   */
  #placement() {
    const store = this.#store;
    const nodes = this.#panel.nodes ?? {};
    const { WORKSPACE } = SvalTree;
    const workspaces = Object.keys(nodes).filter(
      id => nodes[id]?.kind === WORKSPACE
    );
    const known = new Set(workspaces);
    let home = null;
    const guids = new Map();
    const guidsIn = id => {
      if (!guids.has(id)) {
        home ??= store.home();
        guids.set(id, new Set(slotsIn(home, id, known).flatMap(guidsOf)));
      }
      return guids.get(id);
    };
    const inJar = (pin, id, jar) => {
      const owner = lazy.SvalWorkspaceJar.identityOf(jar);
      if (pin.isolated) {
        return owner?.pinId === pin.id;
      }
      return lazy.SvalWorkspaceJar.isIsolated(nodes, id)
        ? owner?.workspaceId === id
        : !jar;
    };
    return {
      workspaces,
      shows: (id, guid, jar) => {
        const pin = store?.get(guid);
        return (
          !!pin && known.has(id) && inJar(pin, id, jar) && guidsIn(id).has(guid)
        );
      },
    };
  }

  /**
   * The pages workspace `id`'s pins show, in any window: those of its pins
   * in the jar the workspace gives them ({@link workspacesShowing}).
   *
   * @param {string} id A workspace id.
   * @returns {object[]} Firefox tabs.
   */
  pagesOf(id) {
    const { shows } = this.#placement();
    return pinPages(this.#window).filter(tab =>
      shows(id, pinGuidOf(tab), tab.userContextId)
    );
  }

  /** The pins that show in this window's workspace, in the row's order. */
  get slots() {
    if (!this.#enabled) {
      return [];
    }
    const { WORKSPACE } = SvalTree;
    const nodes = this.#panel.nodes ?? {};
    const workspaces = new Set(
      Object.keys(nodes).filter(id => nodes[id]?.kind === WORKSPACE)
    );
    // A pin whose delete waits on any window's Undo message is left out
    // (`SvalPanelUndo.pinGuids`).
    const deleting = this.#panel.undo.pinGuids();
    return slotsIn(
      this.#tiles,
      this.#panel.drawnWorkspaceId,
      workspaces
    ).filter(slot => !deleting.has(slot.guid));
  }

  /**
   * @param {string} guid
   * @returns {object|null} the pin of that guid among {@link slots}, or null
   *   when it does not show in this window's workspace.
   */
  pinOf(guid) {
    return pinOf(this.slots, guid);
  }

  /**
   * The pin selected in this window, or null.
   *
   * @returns {object|null} `{ guid, name, url }`.
   */
  get selectedPin() {
    const guid = this.#pages.selectedGuid;
    return guid ? pinOf(this.#slots, guid) : null;
  }

  #pagesChanged() {
    this.render();
    this.#panel.onPinSelectionChanged?.();
  }

  // ------------------------------------------------------------------ draw

  /**
   * Writes the row's own text, which {@link render} leaves as built: its
   * name and what its drop zone says. The panel calls it again when Sval's
   * language changes.
   */
  label() {
    this.#block.setAttribute("aria-label", text("panel-pins-label"));
    this.#dropZone.textContent = text("panel-pins-drop");
  }

  render() {
    const win = this.#window;
    const doc = win.document;
    const slots = this.slots;
    this.#slots = slots;
    // Pin pages follow the Workspace the window shows, which a window drawn
    // as it loads has yet to take.
    if (this.#loaded && this.#enabled && lazy.SvalWindowWorkspace.of(win).id) {
      this.#pages.follow(
        slots.flatMap(slot =>
          slot.kind === "folder" ? pinsInFolder(slot) : [slot]
        )
      );
    }
    const nodes = this.#panel.nodes ?? {};
    this.#pages.tidy(
      new Set(
        Object.keys(nodes).filter(id => nodes[id]?.kind === SvalTree.WORKSPACE)
      ),
      (guid, jar) =>
        this.#store?.get(guid)
          ? !!this.workspacesShowing(guid, jar).length
          : null
    );

    const dragging = !!this.#drag || !!this.#draggedTab();
    this.#block.hidden = !this.#enabled || (!slots.length && !dragging);
    this.#block.toggleAttribute("data-empty", !slots.length);
    if (this.#block.hidden || !slots.length) {
      this.#linesEl.replaceChildren();
      this.#els = new Map();
      this.#drawn = { lines: [], hidden: [] };
      return;
    }
    const width =
      this.#width || this.#panel.container.getBoundingClientRect().width;
    const narrow = width <= NARROW_PANEL_PX;
    const columns = perLine(width);
    const lines = Math.max(1, Services.prefs.getIntPref(PINS_LINES_PREF, 4));
    this.#drawn = layout(slots, { columns, lines, narrow });
    this.#block.toggleAttribute("data-narrow", narrow);

    const selectedGuid = this.#pages.selectedGuid ?? this.#panel.landingPin;
    const selectedSlot = slotOf(slots, selectedGuid);
    const hiddenSelected =
      !!selectedSlot && this.#drawn.hidden.includes(selectedSlot);

    const hadFocus = this.#block.contains(doc.activeElement);
    const lineEls = [...this.#linesEl.children];
    const wanted = new Map();
    this.#drawn.lines.forEach((line, i) => {
      let lineEl = lineEls[i];
      if (!lineEl) {
        lineEl = htmlElement(doc, "div", { className: "sval-pins-line" });
        this.#linesEl.append(lineEl);
      }
      // A pin past the line limit widens nothing: "+N" looks selected.
      const wide = narrow
        ? -1
        : line.findIndex(slot => !!slot && slot === selectedSlot);
      const cols = Array.from({ length: narrow ? 1 : columns }, (_, c) =>
        c === wide ? "3fr" : "1fr"
      );
      lineEl.style.gridTemplateColumns = cols.join(" ");
      const children = line.map(slot => {
        const key = slot ? `pin:${slot.guid}` : "more";
        const el = this.#slotElement(
          key,
          slot,
          {
            selected: slot ? slot === selectedSlot : hiddenSelected,
            wide: !narrow && !!slot && slot === selectedSlot,
            selectedGuid,
            index: slot ? slots.indexOf(slot) : -1,
          },
          { kept: this.#els, openKey: this.#popover?.key, more: this.#drawn }
        );
        // A drag can end without a `dragend` at its tile, so each draw
        // takes the drag look from the drag the row holds.
        el.toggleAttribute(
          "data-dragging",
          !!slot && this.#drag?.pin === slot.guid
        );
        wanted.set(key, el);
        return el;
      });
      lineEl.replaceChildren(...children);
    });
    for (const extra of lineEls.slice(this.#drawn.lines.length)) {
      extra.remove();
    }
    this.#els = wanted;
    this.#paintFocus(hadFocus);
    this.#paintPopover();
  }

  /**
   * The row as it would draw workspace `workspaceId`'s pins, detached from
   * the panel and drawn once, for a swipe's preview of that workspace
   * (`SvalPanel._pageOf`): the same lines at the same width, so the
   * preview stands as tall as the row will once the window shows that
   * workspace. No pin in it shows selected. Hidden where that workspace
   * shows no pins.
   *
   * @param {string} workspaceId
   * @returns {Element}
   */
  previewOf(workspaceId) {
    const block = this.#block.cloneNode(true);
    const nodes = this.#panel.nodes ?? {};
    const workspaces = new Set(
      Object.keys(nodes).filter(id => nodes[id]?.kind === SvalTree.WORKSPACE)
    );
    const deleting = this.#panel.undo.pinGuids();
    const slots = this.#enabled
      ? slotsIn(this.#tiles, workspaceId, workspaces).filter(
          slot => !deleting.has(slot.guid)
        )
      : [];
    block.hidden = !slots.length;
    if (!slots.length) {
      return block;
    }
    const width =
      this.#width || this.#panel.container.getBoundingClientRect().width;
    const narrow = width <= NARROW_PANEL_PX;
    const columns = perLine(width);
    const lines = Math.max(1, Services.prefs.getIntPref(PINS_LINES_PREF, 4));
    const drawn = layout(slots, { columns, lines, narrow });
    block.toggleAttribute("data-narrow", narrow);
    block.toggleAttribute("data-empty", false);
    const linesEl = block.querySelector(".sval-pins-lines");
    // Built as `render` builds them, with nothing of the drawn row's own:
    // its tiles, its open popover and its "+N" count.
    const drawing = { kept: new Map(), openKey: null, more: drawn };
    linesEl.replaceChildren(
      ...drawn.lines.map(line => {
        const lineEl = htmlElement(this.#window.document, "div", {
          className: "sval-pins-line",
        });
        lineEl.style.gridTemplateColumns = Array.from(
          { length: narrow ? 1 : columns },
          () => "1fr"
        ).join(" ");
        lineEl.append(
          ...line.map(slot =>
            this.#slotElement(
              slot ? `pin:${slot.guid}` : "more",
              slot,
              {
                selected: false,
                wide: false,
                selectedGuid: null,
                index: slot ? slots.indexOf(slot) : -1,
              },
              drawing
            )
          )
        );
        return lineEl;
      })
    );
    return block;
  }

  /**
   * The slot's tile, emptied and set up again as a plain pin tile. The tile
   * is kept from one draw to the next: an open popover is anchored to it,
   * and Gecko places a popup whose anchor has no frame against the whole
   * window (`nsMenuPopupFrame`).
   *
   * @param {Element} el The slot.
   * @param {string} key
   * @returns {Element}
   */
  #emptyTile(el, key) {
    const tile =
      el.querySelector(":scope > button.sval-pin") ??
      htmlElement(this.#window.document, "button");
    // The stem's marks stay: the tile is its open popover's face, which
    // `SvalStem` draws in the popover's fill while they are on it.
    for (const { name } of [...tile.attributes]) {
      if (!name.startsWith("sval-stem")) {
        tile.removeAttribute(name);
      }
    }
    tile.replaceChildren();
    el.replaceChildren(tile);
    tile.className = "sval-pin";
    tile.dataset.key = key;
    tile.type = "button";
    tile.setAttribute("tabindex", "-1");
    return tile;
  }

  /**
   * The element for one slot, kept from the last draw when it had one.
   *
   * @param {string} key
   * @param {object|null} slot A pin or a pin folder; null for "+N".
   * @param {object} state
   * @param {boolean} state.selected Whether it shows selected.
   * @param {boolean} state.wide Whether it is the selected pin's wide tile.
   * @param {string|null} state.selectedGuid The pin selected in the window.
   * @param {number} state.index Its place among the slots, or -1 for "+N".
   * @param {object} drawing What the slot is drawn for: the row's own
   *   tiles, which a slot keeps from one draw to the next, the key of its
   *   open popover and its layout, or another workspace's ({@link
   *   previewOf}).
   * @param {Map} drawing.kept
   * @param {?string} drawing.openKey
   * @param {object} drawing.more The layout whose hidden pins "+N" counts.
   * @returns {Element}
   */
  #slotElement(
    key,
    slot,
    { selected, wide, selectedGuid, index },
    { kept, openKey, more }
  ) {
    const doc = this.#window.document;
    let el = kept.get(key);
    if (!el) {
      el = htmlElement(doc, "div", { className: "sval-pin-slot" });
      el.dataset.key = key;
    }
    const tile = this.#emptyTile(el, key);
    el.toggleAttribute("data-selected", selected);
    el.toggleAttribute("data-wide", wide);
    el.toggleAttribute("data-open", openKey === key);

    if (!slot) {
      const n = more.hidden.length;
      tile.classList.add("sval-pin-more");
      tile.textContent = `+${n}`;
      const morePins = text("panel-pins-more", { count: n });
      tile.setAttribute("aria-label", morePins);
      tile.setAttribute("aria-haspopup", "dialog");
      tile.title = morePins;
      for (const attr of [
        "data-off",
        "data-unloaded",
        "data-folder",
        "data-media",
      ]) {
        el.removeAttribute(attr);
      }
      return el;
    }

    const folder = slot.kind === "folder";
    el.toggleAttribute("data-folder", folder);
    // The pin this slot shows as wide: itself, or its folder's selected pin.
    const pin = folder
      ? (pinsInFolder(slot).find(p => p.guid === selectedGuid) ?? null)
      : slot;
    const state = pin ? this.#pages.stateOf(pin.guid) : null;
    el.toggleAttribute("data-unloaded", !folder && !state?.loaded);
    el.toggleAttribute("data-off", !!state?.off);
    el.toggleAttribute("data-attention", !!state?.attention && !selected);

    if (folder) {
      tile.append(this.#plateElement(slot));
      tile.setAttribute("aria-haspopup", "dialog");
    } else {
      tile.append(this.#iconElement(slot, "sval-pin-icon"));
    }
    tile.draggable = true;
    const name = folder && wide && pin ? pin.name : slot.name;
    tile.title = folder && pin ? `${slot.name}: ${pin.name}` : name;
    tile.setAttribute("aria-label", name || text("panel-pins-untitled"));
    if (!folder) {
      tile.setAttribute("aria-pressed", selected ? "true" : "false");
    }
    if (wide) {
      const label = htmlElement(doc, "span", { className: "sval-pin-label" });
      const nameEl = htmlElement(doc, "span", { className: "sval-pin-name" });
      const pinName =
        (folder ? pin?.name : slot.name) || text("panel-pins-untitled");
      // Off its saved page the tile has room for one name, and the favicon
      // already says whose page it is, so it names the page; the tooltip
      // keeps both.
      if (state?.off && state.title) {
        nameEl.textContent = state.title;
        tile.title = `${pinName} / ${state.title}`;
        tile.setAttribute("aria-description", state.title);
      } else {
        nameEl.textContent = pinName;
      }
      if (folder && pin) {
        label.append(pinFolderCaption(doc, slot));
      }
      label.append(nameEl);
      tile.append(label);
      if (state?.off && pin) {
        const refresh = htmlElement(doc, "button", {
          className: "sval-pin-refresh",
        });
        refresh.type = "button";
        refresh.dataset.key = `refresh:${pin.guid}`;
        refresh.setAttribute("tabindex", "-1");
        const back = pin.name
          ? text("panel-pins-back-to", { name: pin.name })
          : text("panel-pins-back-to-saved-page");
        refresh.setAttribute("aria-label", back);
        refresh.title = back;
        el.append(refresh);
      }
    }
    // The numbered tab key that selects the slot (`#onCommand`), as the user
    // has it.
    const numberKey =
      index >= 0 && index < 9
        ? doc.getElementById(
            index < 8 ? `key_selectTab${index + 1}` : "key_selectLastTab"
          )
        : null;
    if (numberKey?.hasAttribute("key") || numberKey?.hasAttribute("keycode")) {
      const shortcut = shortcutText(keyOf(numberKey));
      tile.title += ` (${shortcut})`;
      tile.setAttribute("aria-keyshortcuts", ariaShortcut(keyOf(numberKey)));
      // The key cap on a pill of its own (`sval-pins.css`).
      const badge = htmlElement(doc, "span", {
        className: "sval-pin-shortcut",
      });
      badge.setAttribute("aria-hidden", "true");
      badge.append(keyCapElement(doc, shortcut));
      el.append(badge);
    }
    if (pin?.local) {
      tile.title += `\n${lazy.localTooltip()}`;
    }
    // The slot itself: a pin folder is no pin and wears no mark, as on the
    // home page.
    markIsolated(el, tile, slot);
    this.#paintSlotSound(el, slot);
    return el;
  }

  /**
   * Shows or hides one slot's media button, for its pin or for every pin in
   * its folder (`SvalFirefox.soundActionOf`). A button already there stays,
   * since a click needs its press and its release on one element.
   *
   * @param {Element} el The slot.
   * @param {object} slot A pin or a pin folder.
   */
  #paintSlotSound(el, slot) {
    const tabs = this.#tabsOfSlot(slot);
    const sound = SvalFirefox.soundActionOf(tabs);
    let audio = el.querySelector(":scope > .sval-pin-audio");
    if (!sound) {
      el.removeAttribute("data-media");
      audio?.remove();
      return;
    }
    el.setAttribute("data-media", sound);
    if (!audio) {
      audio = htmlElement(this.#window.document, "button", {
        className: "sval-pin-audio",
      });
      audio.type = "button";
      audio.dataset.key = `audio:${slot.guid}`;
      audio.setAttribute("tabindex", "-1");
      el.append(audio);
    }
    audio.title = this.#panel._mediaTooltip(tabs);
    audio.setAttribute("aria-label", audio.title);
  }

  /**
   * Paints every drawn slot's media button after media changed, and leaves
   * the rest of the row as it stands.
   */
  paintSound() {
    for (const [key, el] of this.#els) {
      const slot = this.#slotByKey(key);
      if (slot) {
        this.#paintSlotSound(el, slot);
      }
    }
  }

  /**
   * A pin folder's plate: the favicons of its first four pins, each grey
   * while its pin's page sleeps, as the pin's own tile is.
   *
   * @param {object} folder
   * @returns {Element}
   */
  #plateElement(folder) {
    const plate = htmlElement(this.#window.document, "span", {
      className: "sval-pin-plate",
    });
    for (const inner of pinsInFolder(folder).slice(0, 4)) {
      const icon = this.#iconElement(inner, "sval-pin-plate-icon");
      icon.toggleAttribute(
        "data-unloaded",
        !this.#pages.stateOf(inner.guid)?.loaded
      );
      plate.append(icon);
    }
    return plate;
  }

  /**
   * A pin's favicon: its page's own while it has one, else the one Firefox
   * keeps for the saved address, else its first letter.
   *
   * @param {object} pin
   * @param {string} className
   * @returns {Element}
   */
  #iconElement(pin, className) {
    const doc = this.#window.document;
    const live = this.#pages.tabOf(pin.guid)?.getAttribute("image");
    const img = htmlElement(doc, "img", { className });
    img.setAttribute("alt", "");
    img.setAttribute("aria-hidden", "true");
    const cached =
      live ||
      lazy.SvalFavoriteIcons.iconFor(pin.url) ||
      this.#favicons.get(pin.url);
    if (cached) {
      img.setAttribute("src", cached);
      return img;
    }
    const letter = htmlElement(doc, "span", {
      className: `${className} sval-pin-letter`,
    });
    letter.setAttribute("aria-hidden", "true");
    letter.textContent = (pin.name || pin.url || "?")
      .trim()
      .charAt(0)
      .toUpperCase();
    this.#fetchIcon(pin.url);
    return letter;
  }

  async #fetchIcon(url) {
    if (!url || this.#favicons.has(url) || !/^https?:/i.test(url)) {
      return;
    }
    this.#favicons.set(url, null);
    try {
      const favicon = await lazy.PlacesUtils.favicons.getFaviconForPage(
        Services.io.newURI(url)
      );
      if (favicon) {
        this.#favicons.set(url, favicon.dataURI.spec);
        if (!this.#window.closed) {
          this.render();
        }
      }
    } catch {
      // No favicon kept for it: the letter stays.
    }
  }

  // ------------------------------------------------------------- selecting

  /**
   * Selects a pin's page (§5).
   *
   * @param {object} pin
   */
  select(pin) {
    if (!pin?.url) {
      return;
    }
    this.#closePopover();
    this.#pages.select(pin);
    lazy.SvalPanelReveal.dismiss(this.#window);
  }

  /**
   * ⌘1–9 (§3): the `n`th slot in this workspace. A pin folder opens its
   * popover.
   *
   * @param {number} n
   * @returns {boolean} whether a slot was there.
   */
  selectNumber(n) {
    const slot = numberedSlot(this.#slots, n);
    if (!slot) {
      return false;
    }
    if (slot.kind === "folder") {
      this.render();
      const el = this.#els.get(`pin:${slot.guid}`);
      this.#openPopover(
        el?.firstChild ?? this.#block,
        slot.name,
        pinsAndFolders(slot),
        slot
      );
    } else {
      this.select(slot);
    }
    return true;
  }

  /**
   * @param {object} slot A pin or a pin folder.
   * @returns {object[]} the open page of the pin, or of each pin in the
   *   folder.
   */
  #tabsOfSlot(slot) {
    const pins = slot.kind === "folder" ? pinsInFolder(slot) : [slot];
    return pins.map(pin => this.#pages.tabOf(pin.guid)).filter(Boolean);
  }

  /** @param {string} key */
  #slotByKey(key) {
    if (key === "more") {
      return null;
    }
    const guid = key.slice(key.indexOf(":") + 1);
    return this.#slots.find(slot => slot.guid === guid) ?? null;
  }

  #activate(target) {
    const key = target.dataset.key;
    if (!key) {
      return;
    }
    this.#focusKey = key;
    if (key === "more") {
      this.#openPopover(
        target,
        `${this.#drawn.hidden.length} more pins`,
        this.#drawn.hidden,
        null
      );
      return;
    }
    if (key.startsWith("refresh:")) {
      const guid = key.slice("refresh:".length);
      const pin = pinOf(this.#slots, guid);
      if (pin && this.#pressedSelected) {
        this.#pages.reset(guid, pin.url);
      }
      return;
    }
    if (key.startsWith("audio:")) {
      const slot = this.#slotByKey(key);
      if (slot) {
        SvalFirefox.actOnMedia(this.#tabsOfSlot(slot));
      }
      return;
    }
    const slot = this.#slotByKey(key);
    if (!slot) {
      return;
    }
    if (slot.kind === "folder") {
      this.#openPopover(target, slot.name, pinsAndFolders(slot), slot);
      return;
    }
    // A click on the rest of a selected pin's tile does nothing (§5).
    if (this.#pages.selectedGuid !== slot.guid) {
      this.select(slot);
    }
  }

  // ---------------------------------------------------------------- events

  handleEvent(event) {
    switch (event.type) {
      case "mousedown":
        if (event.currentTarget === this.#block) {
          // The refresh button acts only on a pin already selected when the
          // press began, so a double-click from another tab only selects.
          const slotEl = event.target.closest?.(".sval-pin-slot");
          const key = slotEl?.querySelector(".sval-pin")?.dataset.key ?? "";
          const slot = this.#slotByKey(key);
          const selected = this.#pages.selectedGuid;
          // A press that continues a double-click keeps what its first
          // press found, which is what the user saw when they began.
          if (event.detail <= 1) {
            this.#pressedSelected =
              !!slot && !!selected && guidsOf(slot).includes(selected);
          }
        }
        break;
      case "click": {
        const target = event.target.closest?.("button[data-key]");
        if (target && event.button === 0) {
          if (event.detail === 0) {
            // A key press: the selection it acts on is the one there is.
            const selected = this.#pages.selectedGuid;
            const slot = this.#slotByKey(
              target.closest(".sval-pin-slot")?.querySelector(".sval-pin")
                ?.dataset.key ?? ""
            );
            this.#pressedSelected =
              !!slot && !!selected && guidsOf(slot).includes(selected);
          }
          event.stopPropagation();
          this.#activate(target);
        }
        break;
      }
      case "contextmenu":
        this.#onContextMenu(event);
        break;
      case "keydown":
        if (event.currentTarget === this.#block) {
          this.#onRowKey(event);
        } else {
          this.#onWindowKey(event);
        }
        break;
      case "keyup":
      case "blur":
        this.#hideShortcuts();
        break;
      case "command":
        this.#onCommand(event);
        break;
      case "dragstart":
        this.#onDragStart(event);
        break;
      case "dragend":
        this.#pinDragEnded();
        break;
      case "dragover":
        this.#onDragOver(event);
        break;
      case "dragleave":
        if (!this.#block.contains(event.relatedTarget)) {
          this.#dropLine.hidden = true;
          this.#block.removeAttribute("data-drop-over");
        }
        break;
      case "drop":
        this.#onDrop(event);
        break;
    }
  }

  /**
   * ⌘1–9 select pins in place of Firefox's tabs (§3). Its
   * keys run as `command` events on `<key>` elements in `mainKeyset`, whose
   * own listener selects tabs (`browser-sets.js`); this captures them first.
   * A private window and an agent's workspace keep Firefox's.
   *
   * @param {Event} event
   */
  #onCommand(event) {
    const id = event.target?.id ?? "";
    const match = /^key_selectTab([1-8])$/.exec(id);
    let n = match ? Number(match[1]) : 0;
    if (id === "key_selectLastTab") {
      n = 9;
    }
    if (!n || !this.#enabled) {
      return;
    }
    event.stopPropagation();
    event.preventDefault();
    this.render();
    this.selectNumber(n);
  }

  /**
   * ⌘ held shows the slots' shortcuts (§12.3).
   *
   * @param {KeyboardEvent} event
   */
  #onWindowKey(event) {
    const held = numberModifierKey(this.#window.document);
    if (event.key !== held || event.repeat) {
      if (event.key !== held) {
        this.#hideShortcuts();
      }
      return;
    }
    lazy.clearTimeout(this.#shortcutsTimer);
    this.#shortcutsTimer = lazy.setTimeout(() => {
      this.#block.setAttribute("data-shortcuts", "true");
    }, SHORTCUTS_AFTER_MS);
  }

  #hideShortcuts() {
    lazy.clearTimeout(this.#shortcutsTimer);
    this.#shortcutsTimer = null;
    this.#block.removeAttribute("data-shortcuts");
  }

  // -------------------------------------------------------------- keyboard

  /** The row's focusable items in reading order. */
  #items() {
    return [...this.#block.querySelectorAll("button[data-key]")];
  }

  #paintFocus(hadFocus) {
    const items = this.#items();
    if (!items.length) {
      return;
    }
    let current = items.find(el => el.dataset.key === this.#focusKey);
    if (!current) {
      current =
        items.find(el =>
          el.closest(".sval-pin-slot")?.hasAttribute("data-selected")
        ) ?? items[0];
      this.#focusKey = current.dataset.key;
    }
    for (const el of items) {
      el.setAttribute("tabindex", el === current ? "0" : "-1");
    }
    if (hadFocus) {
      current.focus();
    }
  }

  #focus(el) {
    if (!el) {
      return;
    }
    this.#focusKey = el.dataset.key;
    for (const item of this.#items()) {
      item.setAttribute("tabindex", item === el ? "0" : "-1");
    }
    el.focus();
  }

  /**
   * The row is one tab stop (§12.3): the arrows move between its items, Up
   * and Down by line, Down from the last line into the tab list; Enter and
   * Space press, as a button's own keys do.
   *
   * @param {KeyboardEvent} event
   */
  #onRowKey(event) {
    const items = this.#items();
    const current = event.target.closest?.("button[data-key]");
    const at = items.indexOf(current);
    if (at < 0) {
      return;
    }
    const lineOf = el => el.closest(".sval-pins-line");
    let next = null;
    switch (event.key) {
      case "ArrowRight":
        next = items[at + 1];
        break;
      case "ArrowLeft":
        next = items[at - 1];
        break;
      case "Home":
        next = items[0];
        break;
      case "End":
        next = items.at(-1);
        break;
      case "ArrowDown":
      case "ArrowUp": {
        const lines = [...this.#linesEl.children];
        const line = lines.indexOf(lineOf(current));
        const column = [...lineOf(current).children].indexOf(
          current.closest(".sval-pin-slot")
        );
        const target = lines[line + (event.key === "ArrowDown" ? 1 : -1)];
        if (!target) {
          if (event.key === "ArrowDown") {
            event.preventDefault();
            this.#panel.focusTreeFromPins?.();
          }
          return;
        }
        const slots = [...target.children];
        next =
          slots[Math.min(column, slots.length - 1)]?.querySelector(
            "button.sval-pin"
          );
        break;
      }
      case "ContextMenu":
        event.preventDefault();
        this.#openMenuFor(current, null);
        return;
      default:
        if (event.key === "F10" && event.shiftKey) {
          event.preventDefault();
          this.#openMenuFor(current, null);
        }
        return;
    }
    if (next) {
      event.preventDefault();
      this.#focus(next);
    }
  }

  /** Focus enters the row from the panel, on its roving item. */
  focus() {
    const items = this.#items();
    const current =
      items.find(el => el.dataset.key === this.#focusKey) ?? items[0];
    this.#focus(current);
    return !!current;
  }

  // --------------------------------------------------------------- popover

  /**
   * Opens the popover of a pin folder, or of the pins past the line
   * limit (§6, §12.4), under the tile it opened from.
   *
   * @param {Element} anchor
   * @param {string} caption
   * @param {object[]} items Pins and folders, in order.
   * @param {object|null} folder The pin folder, or null for "+N".
   */
  #openPopover(anchor, caption, items, folder) {
    const panel = this.popoverHandle.popup;
    const key = anchor?.dataset?.key ?? null;
    this.#popover = { anchor, key, stack: [{ caption, items, folder }] };
    this.#drawPopover(panel);
    anchor?.closest(".sval-pin-slot")?.setAttribute("data-open", "true");
    const narrow = this.#block.hasAttribute("data-narrow");
    // Beside the 48px panel's column the popover opens at the tile's end,
    // and its stem grows from that side (`SvalStem`).
    const end =
      this.#window.getComputedStyle(anchor).direction === "rtl"
        ? "left"
        : "right";
    panel.setAttribute("sval-stem-side", narrow ? end : "bottom");
    this.popoverHandle.openFrom(anchor, narrow ? "end_before" : "after_start", {
      button: null,
    });
  }

  /** The pins' popover, as `SvalPopover.create` gave it, made once. */
  get popoverHandle() {
    if (this.#popoverHandle?.popup.isConnected) {
      return this.#popoverHandle;
    }
    const handle = SvalPopover.create(this.#window.document, {
      name: POPOVER_ID,
      arrow: false,
      className: "sval-pins-popover",
      attributes: { noautofocus: "true" },
      stem: {},
      onShown: () => handle.popup.querySelector("button[data-guid]")?.focus(),
      onHidden: () => {
        this.#popover = null;
        for (const el of this.#block.querySelectorAll("[data-open]")) {
          el.removeAttribute("data-open");
        }
      },
    });
    const panel = handle.popup;
    // The popover's window reaches past what it draws, over the row, so a
    // pin dragged out of it would never reach the row. It closes once the
    // drag leaves what it draws, as Firefox's bookmark menus close
    // (`places-menupopup.js`), except where closing the drag's source popup
    // ends the drag.
    panel.addEventListener("dragover", event => {
      if (
        this.#drag &&
        !event.target.closest?.(".sval-pins-popover-box") &&
        !panel.isWaylandDragSource
      ) {
        this.#closePopover();
      }
    });
    this.#popoverHandle = handle;
    return handle;
  }

  #closePopover() {
    this.#popoverHandle?.close();
  }

  /**
   * Shows each pin in the open popover as the row shows it: selected,
   * asleep or off its saved page. Its tiles stay where they are, so a
   * focused tile keeps the focus.
   */
  #paintPopover() {
    const panel = this.#popoverHandle?.popup;
    if (!this.#popover || panel?.state !== "open") {
      return;
    }
    const selected = this.#pages.selectedGuid;
    for (const tile of panel.querySelectorAll("button[data-guid]")) {
      const cell = tile.closest(".sval-pin-slot");
      const { guid } = tile.dataset;
      if (cell.hasAttribute("data-folder")) {
        const folder = folderIn(this.#slots, guid);
        if (folder) {
          tile.querySelector(".sval-pin-plate")?.remove();
          tile.append(this.#plateElement(folder));
        }
        continue;
      }
      const st = this.#pages.stateOf(guid);
      cell.toggleAttribute("data-selected", guid === selected);
      cell.toggleAttribute("data-unloaded", !st?.loaded);
      cell.toggleAttribute("data-off", !!st?.off);
      tile.setAttribute("aria-pressed", guid === selected ? "true" : "false");
    }
  }

  #drawPopover(panel) {
    const doc = this.#window.document;
    const state = this.#popover;
    const level = state.stack.at(-1);
    panel.replaceChildren();
    const box = htmlElement(doc, "div", { className: "sval-pins-popover-box" });
    const head = htmlElement(doc, "div", {
      className: "sval-pins-popover-head",
    });
    if (state.stack.length > 1) {
      const back = htmlElement(doc, "button", {
        className: "sval-pins-popover-back",
      });
      back.type = "button";
      const parent = state.stack.at(-2).caption;
      back.setAttribute(
        "aria-label",
        text("panel-pins-back-to", { name: parent })
      );
      back.addEventListener("click", () => {
        state.stack.pop();
        this.#drawPopover(panel);
        panel.querySelector("button[data-guid]")?.focus();
      });
      head.append(back);
    }
    const title = htmlElement(doc, "span", {
      className: "sval-pins-popover-title",
    });
    title.textContent = level.caption || text(NEW_PIN_FOLDER_NAME);
    head.append(title);
    panel.setAttribute("aria-label", level.caption || text("panel-pins-label"));
    const grid = htmlElement(doc, "div", {
      className: "sval-pins-popover-grid",
    });
    const selected = this.#pages.selectedGuid;
    const entries = [];
    for (const [index, item] of level.items.entries()) {
      const cell = htmlElement(doc, "div", { className: "sval-pin-slot" });
      entries.push({ el: cell, item, index });
      const tile = htmlElement(doc, "button", { className: "sval-pin" });
      tile.type = "button";
      tile.dataset.guid = item.guid;
      tile.title = item.name;
      tile.setAttribute("aria-label", item.name || text("panel-pins-untitled"));
      // Dragged onto the row, a pin leaves its pin folder (pins-root spec §5).
      tile.draggable = true;
      tile.addEventListener("dragstart", event => {
        event.dataTransfer.setData(PIN_DRAG_TYPE, item.guid);
        event.dataTransfer.effectAllowed = "move";
        this.#drag = { pin: item.guid, kind: item.kind };
        cell.setAttribute("data-dragging", "true");
        this.#pinDragStarted(item);
      });
      tile.addEventListener("dragend", () => this.#pinDragEnded());
      if (item.kind === "folder") {
        cell.setAttribute("data-folder", "true");
        tile.append(this.#plateElement(item));
        tile.addEventListener("click", () => {
          state.stack.push({
            caption: item.name,
            items: pinsAndFolders(item),
            folder: item,
          });
          this.#drawPopover(panel);
          panel.querySelector("button[data-guid]")?.focus();
        });
      } else {
        const st = this.#pages.stateOf(item.guid);
        cell.toggleAttribute("data-selected", item.guid === selected);
        cell.toggleAttribute("data-unloaded", !st?.loaded);
        cell.toggleAttribute("data-off", !!st?.off);
        tile.setAttribute(
          "aria-pressed",
          item.guid === selected ? "true" : "false"
        );
        tile.append(this.#iconElement(item, "sval-pin-icon"));
        tile.addEventListener("click", () => this.select(item));
        markIsolated(cell, tile, item);
      }
      tile.addEventListener("contextmenu", event => {
        event.preventDefault();
        this.#openMenuFor(tile, event, item);
      });
      cell.append(tile);
      grid.append(cell);
    }
    grid.addEventListener("keydown", event => {
      const tiles = [...grid.querySelectorAll("button[data-guid]")];
      const at = tiles.indexOf(event.target);
      const step = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: 4, ArrowUp: -4 }[
        event.key
      ];
      if (at >= 0 && step) {
        event.preventDefault();
        tiles[Math.max(0, Math.min(tiles.length - 1, at + step))]?.focus();
      }
    });
    const line = htmlElement(doc, "div", { className: "sval-pins-drop-line" });
    line.hidden = true;
    box.append(head, grid, line);
    panel.append(box);
    // A pin dragged within the grid moves among the popover's pins as it
    // moves along the row (pins-root spec §5).
    const place = event =>
      dropPlaceAmong(entries, level.items.length, event, {
        pin: this.#drag?.pin ?? null,
        kind: this.#drag?.kind ?? null,
        tab: false,
      });
    const clear = () => showDropMarker(grid, line, box, null);
    grid.addEventListener("dragover", event => {
      if (
        !event.dataTransfer?.types?.includes(PIN_DRAG_TYPE) ||
        !this.#drag?.pin
      ) {
        return;
      }
      event.preventDefault();
      event.dataTransfer.dropEffect = "move";
      showDropMarker(grid, line, box, place(event));
    });
    // A drag crossing from one tile to the next fires `dragleave` too, so
    // the marker goes only once the pointer is outside the box.
    box.addEventListener("dragleave", event => {
      const rect = box.getBoundingClientRect();
      if (
        event.clientX < rect.left ||
        event.clientX >= rect.right ||
        event.clientY < rect.top ||
        event.clientY >= rect.bottom
      ) {
        clear();
      }
    });
    grid.addEventListener("drop", async event => {
      const guid = event.dataTransfer?.types?.includes(PIN_DRAG_TYPE)
        ? this.#drag?.pin
        : null;
      if (!guid) {
        return;
      }
      event.preventDefault();
      event.stopPropagation();
      const at = place(event);
      clear();
      this.#drag = null;
      try {
        await this.#dropPin(guid, at, {
          parentGuid: level.folder?.guid ?? lazy.PINS_ROOT,
          ...neighboursAt(level.items, at.index, guid),
        });
      } catch (err) {
        SvalLog.warn(`pins: a drop was not moved: ${SvalLog.errorName(err)}`);
      }
      await this.refresh();
      this.#redrawPopover(panel, state);
    });
  }

  /**
   * Draws the popover `state` again from the row's last read, after a drop
   * in it moved its pins. It closes when a pin folder it shows is gone.
   *
   * @param {Element} panel
   * @param {object} state
   */
  #redrawPopover(panel, state) {
    if (this.#popover !== state || panel.state !== "open") {
      return;
    }
    for (const level of state.stack) {
      if (!level.folder) {
        level.items = this.#drawn.hidden;
        continue;
      }
      const folder = folderIn(this.#slots, level.folder.guid);
      if (!folder) {
        this.#closePopover();
        return;
      }
      level.folder = folder;
      level.items = pinsAndFolders(folder);
    }
    this.#drawPopover(panel);
  }

  // ------------------------------------------------------------------ menu

  #onContextMenu(event) {
    const target = event.target.closest?.("button[data-key]");
    event.preventDefault();
    event.stopPropagation();
    if (!target) {
      this.#openRowMenu(event);
      return;
    }
    this.#openMenuFor(target, event);
  }

  /**
   * The row's own menu, on the row outside its tiles: New Pin Folder…
   * (pins-root spec §5).
   *
   * @param {MouseEvent} event
   */
  #openRowMenu(event) {
    this.rowMenu.openAt(event, this.#block);
  }

  /** The row's own menu, as `SvalMenu.create` gave it. */
  get rowMenu() {
    if (this.#rowMenu?.popup.isConnected) {
      return this.#rowMenu;
    }
    this.#rowMenu = SvalMenu.create(this.#window.document, {
      name: ROW_MENU_ID,
      build: () => [
        { id: "newPinFolder", label: text("panel-pins-new-folder") },
      ],
      onCommand: () =>
        lazy.SvalFavoritesMenu._newFolder(this.#window, {
          guid: lazy.PINS_ROOT,
          kind: "folder",
        }).catch(err =>
          SvalLog.warn(
            `pins: a pin folder was not made: ${SvalLog.errorName(err)}`
          )
        ),
    });
    return this.#rowMenu;
  }

  /**
   * @param {Element} anchor
   * @param {MouseEvent|null} event
   * @param {object} [item] A pin or folder from a popover.
   */
  #openMenuFor(anchor, event, item = null) {
    let slot = item;
    if (!slot) {
      const key =
        anchor.closest(".sval-pin-slot")?.querySelector(".sval-pin")?.dataset
          .key ?? "";
      slot = this.#slotByKey(key);
    }
    if (!slot) {
      return;
    }
    // A folder's selected pin is what its wide tile shows, so its menu is
    // that pin's.
    if (!item && slot.kind === "folder" && anchor.closest("[data-wide]")) {
      const selected = this.#pages.selectedGuid;
      slot = pinsInFolder(slot).find(p => p.guid === selected) ?? slot;
    }
    this.#menuPin = {
      pin: slot,
      top:
        this.#slots.includes(slot) ||
        this.#slots.some(s => s.guid === slot.guid),
    };
    this.pinMenu.openAt(event, anchor);
  }

  /** A pin's menu, as `SvalMenu.create` gave it. */
  get pinMenu() {
    if (this.#menu?.popup.isConnected) {
      return this.#menu;
    }
    this.#menu = SvalMenu.create(this.#window.document, {
      name: PIN_MENU_ID,
      build: () => this.#pinMenuItems(),
      onCommand: (id, folder, event) => {
        if (onShowInCommand(id, event)) {
          return;
        }
        const { pin } = this.#menuPin;
        const done = id.startsWith("folder:")
          ? lazy.SvalFavoritesStore.readyInstance?.movePin(pin.guid, {
              parentGuid: folder,
            })
          : this.#run(id, pin);
        Promise.resolve(done).catch(err =>
          SvalLog.warn(`pins: a menu command failed: ${SvalLog.errorName(err)}`)
        );
      },
    });
    return this.#menu;
  }

  /**
   * Lists the row's pin folders in "Move to Pin Folder" (pins-root spec
   * §5), the pin's own disabled.
   *
   * @param {object} pin
   * @returns {object[]}
   */
  #moveToItems(pin) {
    const store = lazy.SvalFavoritesStore.readyInstance;
    const current = store?.get(pin.guid)?.parentGuid;
    return this.#pinFolders().map(folder => ({
      id: `folder:${folder.guid}`,
      label: folder.name || text(NEW_PIN_FOLDER_NAME),
      disabled: folder.guid === current,
      data: folder.guid,
    }));
  }

  /**
   * The pin folders this window's row shows, in its order: a folder limited
   * to another workspace is not one a pin here can move into (pins spec §7).
   *
   * @returns {object[]}
   */
  #pinFolders() {
    return this.#slots.filter(slot => slot.kind === "folder");
  }

  /**
   * The pin menu's items for the pin it opens on.
   *
   * @returns {Array<object|string>}
   */
  #pinMenuItems() {
    const { pin, top } = this.#menuPin;
    const folder = pin.kind === "folder";
    const state = folder ? null : this.#pages.stateOf(pin.guid);
    const offSaved = !state?.off;
    const tab = folder ? null : this.#pages.tabOf(pin.guid);
    const showIn = showInItem(
      () => this.#menuPin.pin.guid,
      () => showInWorkspaces(this.#panel.nodes ?? {}),
      err =>
        SvalLog.warn(`pins: a scope was not saved: ${SvalLog.errorName(err)}`)
    );
    const media = tab && SvalFirefox.mediaActionOf([tab]);
    return [
      {
        id: "reset",
        label: text("panel-pins-menu-reset"),
        hidden: folder,
        disabled: offSaved,
      },
      {
        id: "saveCurrent",
        label: text("panel-pins-menu-save-current"),
        hidden: folder,
        disabled: offSaved,
      },
      "separator",
      { id: "rename", label: text("panel-pins-menu-rename") },
      {
        id: "editAddress",
        label: text("panel-pins-menu-edit-address"),
        hidden: folder,
      },
      {
        id: "duplicate",
        label: text("panel-pins-menu-duplicate"),
        hidden: folder,
        disabled: !tab,
      },
      {
        id: "copyMarkdownLink",
        label: text("panel-pins-menu-copy-markdown-link"),
        hidden: folder,
      },
      "separator",
      // A pin inside a pin folder goes where its folder goes (§7).
      {
        ...showIn,
        label: text(
          folder ? "panel-pins-show-folder-in" : "panel-pins-show-pin-in"
        ),
        hidden: !top,
      },
      {
        id: "moveToPinFolder",
        label: text("panel-pins-menu-move-to-folder"),
        hidden: folder || !this.#pinFolders().length,
        fill: () => this.#moveToItems(this.#menuPin.pin),
      },
      "separator",
      {
        id: "media",
        label: this.#panel._mediaLabel(media),
        hidden: !media,
      },
      {
        id: "unload",
        label: text("panel-pins-menu-unload"),
        hidden: folder,
        disabled: !tab || !lazy.canUnload(tab),
      },
      {
        id: "keepLoaded",
        label: text("panel-pins-menu-keep-loaded"),
        type: "checkbox",
        hidden: folder,
        disabled: !tab,
        checked: !!tab && lazy.isKeptLoaded(tab),
      },
      // What ⌘W does to a selected pin (§5), named so it can't be read as
      // removing the pin.
      {
        id: "closePage",
        label: text("panel-pins-menu-close-page"),
        hidden: folder,
        disabled: !tab,
        key: { id: "key_close" },
      },
      "separator",
      // A folder in a folder's popover has the row only beyond its parent.
      {
        id: "moveContents",
        label: text("panel-pins-menu-move-contents"),
        hidden: !(folder && top),
      },
      { id: "unpin", label: text("panel-pins-menu-unpin"), hidden: folder },
      {
        id: "moveToFavorites",
        label: text("panel-pins-menu-move-to-favorites"),
        hidden: !top,
      },
      { id: "delete", label: text("panel-pins-menu-delete") },
    ];
  }

  async #run(command, pin) {
    const win = this.#window;
    const menuApi = lazy.SvalFavoritesMenu;
    const target = {
      guid: pin.guid,
      kind: pin.kind === "folder" ? "folder" : "favorite",
      title: pin.name,
      url: pin.url,
    };
    switch (command) {
      case "reset":
        this.#pages.reset(pin.guid, pin.url);
        return;
      case "saveCurrent": {
        const url = this.#pages.currentUrl(pin.guid);
        if (url) {
          await lazy.SvalFavorites.setAddress(pin.guid, url);
          this.#pages.saved(pin.guid, url);
        }
        return;
      }
      case "rename":
        await menuApi._rename(win, target);
        return;
      case "editAddress":
        await menuApi._editAddress(win, target);
        return;
      case "copyMarkdownLink": {
        const tab = this.#pages.tabOf(pin.guid);
        if (tab) {
          lazy.copyMarkdownLink(tab);
        } else {
          lazy.copyText(win, lazy.markdownLink(pin.name, pin.url));
        }
        return;
      }
      case "duplicate": {
        const tab = this.#pages.tabOf(pin.guid);
        if (tab) {
          win.duplicateTabIn(tab, "tab");
        }
        return;
      }
      case "media": {
        const tab = this.#pages.tabOf(pin.guid);
        if (tab) {
          SvalFirefox.actOnMedia([tab]);
        }
        return;
      }
      case "unload": {
        const tab = this.#pages.tabOf(pin.guid);
        if (tab) {
          await lazy.unloadTabs(win, [tab]);
        }
        return;
      }
      case "keepLoaded": {
        const tab = this.#pages.tabOf(pin.guid);
        if (tab) {
          lazy.setKeptLoaded(tab, !lazy.isKeptLoaded(tab));
        }
        return;
      }
      case "closePage":
        this.#pages.close(pin.guid);
        return;
      case "moveContents":
        await lazy.SvalFavoritesStore.readyInstance?.moveContentsOut(pin.guid);
        return;
      case "unpin":
        await this.unpin(pin);
        return;
      case "moveToFavorites":
        await this.moveToFavorites(pin);
        return;
      case "delete":
        await this.#deleteHeld(pin);
    }
  }

  /**
   * Deletes a pin or a pin folder once the panel's Undo message goes
   * (`SvalPanelUndo.defer`). Its tile leaves every window's row at once,
   * and its pages in this window close at once, as closing a pin's page
   * does: a page holds nothing a pin keeps.
   *
   * @param {object} pin
   */
  async #deleteHeld(pin) {
    const { guid } = pin;
    await this.#panel.undo.defer(
      text("panel-pins-deleted", { name: pin.name }),
      {
        pins: [guid],
        undo: () => this.#panel.renderPinsEverywhere(),
        commit: () => deletePin(guid),
      },
      () => {
        for (const each of pin.kind === "folder" ? guidsOf(pin) : [guid]) {
          this.#pages.close(each);
        }
        this.#panel.renderPinsEverywhere();
      }
    );
  }

  /**
   * Moves the pin or pin folder `guid` to Favorites, as
   * {@link moveToFavorites}.
   *
   * @param {string} guid
   * @returns {Promise<void>}
   */
  moveToFavoritesGuid(guid) {
    const pin = this.#tiles.find(tile => tile.guid === guid) ?? {
      guid,
      kind: "favorite",
    };
    return this.moveToFavorites(pin);
  }

  /**
   * Moves a pin or a pin folder to the end of Favorites (pins-root spec
   * §6). An open page becomes a normal tab at the top of the tab list.
   *
   * @param {object} pin
   * @returns {Promise<void>}
   */
  moveToFavorites(pin) {
    const name =
      pin.name ?? lazy.SvalFavoritesStore.readyInstance?.get(pin.guid)?.name;
    return this.#takeOut(
      pin,
      store => store.moveToFavorites(pin.guid),
      text("panel-pins-moved-to-favorites", { name })
    );
  }

  /**
   * Unpins the pin `guid`, in the row or a pin folder, as {@link unpin}.
   *
   * @param {string} guid
   * @param {object|null} [place] As {@link unpin} takes it.
   * @returns {Promise<void>}
   */
  unpinGuid(guid, place = null) {
    const pin = pinOf(this.slots, guid);
    return pin ? this.unpin(pin, place) : Promise.resolve();
  }

  /**
   * Unpin (pins-root spec §6): the pin goes, and its page becomes a tab
   * of this window's Workspace, opened at the pin's address when the pin had
   * no page here. An isolated pin's page becomes an isolated tab that keeps
   * the pin's sign-ins.
   *
   * @param {object} pin A pin, in the row or a pin folder.
   * @param {object|null} [place] Where a drop on the tab list put it, as
   *   `SvalPanelModel.dropTarget` names a place; the top of the list
   *   without one.
   * @returns {Promise<void>}
   */
  async unpin(pin, place = null) {
    if (pin.kind === "folder" || !pin.url) {
      return;
    }
    const had = !!this.#pages.tabOf(pin.guid);
    this.#pages.open(pin);
    await this.#takeOut(
      pin,
      store => store.unpin(pin.guid),
      text("panel-pins-unpinned", { name: pin.name || pin.url }),
      { place, opened: !had }
    );
  }

  /**
   * Takes a pin or a pin folder out of the row with `write`, the store's
   * one change. Each open page in this Workspace becomes a tab, filed at
   * `place` or at the top of the tab list. The change is made at once, and
   * the panel's Undo message offers to take it back
   * ({@link #undoTakeOut}), so its commit has nothing left to make. A
   * change the store did not make, as when another device deleted the
   * pin first, leaves each page its pin's, closes the page `opened` for
   * it, and offers nothing to take back.
   *
   * @param {object} pin
   * @param {(store: object) => Promise<object|null>} write Makes the change
   *   and answers its Undo entry, or null when it made none.
   * @param {string} message The Undo message's text.
   * @param {object} [options]
   * @param {object|null} [options.place]
   * @param {boolean} [options.opened] Whether the caller opened the pin's
   *   page for the change.
   */
  async #takeOut(pin, write, message, { place = null, opened = false } = {}) {
    const released = [];
    for (const guid of guidsOf(pin)) {
      const was = SvalPinPages.pageOfTab(this.#pages.tabOf(guid));
      const tab = this.#pages.release(guid);
      if (tab && was) {
        released.push({ tab, was: { ...was } });
      }
    }
    const store = lazy.SvalFavoritesStore.readyInstance;
    let entry = null;
    try {
      entry = store ? ((await write(store)) ?? null) : null;
    } finally {
      if (entry) {
        // Released, each page is a tab no node describes until it is filed.
        // An isolated pin's page becomes an isolated tab, signed in.
        const observer = this.#panel.observer;
        for (const { tab } of released.toReversed()) {
          lazy.SvalWorkspaceJar.givePinJarToTab(tab.userContextId);
          await observer?.fileTab(tab, { place });
        }
      } else {
        // The pin stayed as it was, so its pages stay its pages.
        for (const { tab, was } of released) {
          if (!tab.closing) {
            this.#pages.take(tab, was, was);
            lazy.SvalPins.tellPage(tab);
          }
        }
        if (opened) {
          this.#pages.close(pin.guid);
        }
      }
    }
    if (!entry) {
      return;
    }
    await this.#panel.undo.defer(
      message,
      {
        undo: () => this.#undoTakeOut(pin.guid, entry, released),
        commit: () => [],
      },
      () => {}
    );
  }

  /**
   * The panel's Undo of {@link #takeOut}: the pin is back at its place in
   * the row with its scope, and each page the change made a tab leaves the
   * tree and is the pin's page again, as it was. A tab closed or moved to
   * another window meanwhile stays where it is.
   *
   * @param {string} guid The pin or pin folder taken out.
   * @param {object|null} entry The change's Undo entry in the store.
   * @param {Array<{tab: object, was: object}>} released
   */
  async #undoTakeOut(guid, entry, released) {
    const store = lazy.SvalFavoritesStore.readyInstance;
    if (entry) {
      await store?.undoChange(entry);
    }
    if (!store?.isPinned(guid)) {
      return;
    }
    await this.refresh();
    const observer = this.#panel.observer;
    for (const { tab, was } of released) {
      if (tab.closing || tab.documentGlobal !== this.#window || isPin(tab)) {
        continue;
      }
      this.#pages.take(tab, was, was);
      lazy.SvalPins.tellPage(tab);
      const tabId = lazy.SvalWorkspaceJar.identityOf(tab.userContextId)?.tabId;
      // The pin, isolated again, takes back the sign-ins its page kept as a
      // tab, once the tab carries no node id (`pinTab`).
      const pin = store.get(was.guid);
      const unfiled = await observer?.unfile(tab, () => {
        if (tabId && pin?.isolated) {
          lazy.SvalWorkspaceJar.giveTabJarToPin(tabId, pin.id);
        }
      });
      // Refused, the tab stays a tab of the Workspace, as it was.
      if (unfiled === false) {
        this.#pages.release(was.guid);
      }
    }
  }

  // ---------------------------------------------------------- drag and drop

  /**
   * Whether the tab `id` can be pinned (§8.1): a web page's tab that is no
   * split's pane, in a window that shows pins.
   *
   * @param {string} id A tab's node id.
   * @returns {boolean}
   */
  canPin(id) {
    const panel = this.#panel;
    const { isPane, keepableTab } = SvalPanelModel;
    return (
      this.#enabled &&
      !!id &&
      keepableTab(panel.nodes?.[id]) &&
      !isPane(panel.nodes, id)
    );
  }

  /**
   * Whether the group `id` can be pinned, as a pin folder holding its
   * contents: in a window that shows pins.
   *
   * @param {string} id A group's node id.
   * @returns {boolean}
   */
  canPinGroup(id) {
    return this.#enabled && this.#panel.nodes?.[id]?.kind === SvalTree.GROUP;
  }

  /** The tab node the panel's drag carries, when it can be pinned. */
  #draggedTab() {
    const id = this.#panel.draggedId;
    return id && this.canPin(id) ? id : null;
  }

  #onDragStart(event) {
    if (event.currentTarget === this.#block) {
      const tile = event.target.closest?.("button.sval-pin[data-key^='pin:']");
      const slot = tile && this.#slotByKey(tile.dataset.key);
      if (!slot) {
        return;
      }
      event.stopPropagation();
      event.dataTransfer.setData(PIN_DRAG_TYPE, slot.guid);
      event.dataTransfer.effectAllowed = "move";
      this.#drag = { pin: slot.guid, kind: slot.kind };
      tile.closest(".sval-pin-slot").setAttribute("data-dragging", "true");
      this.#pinDragStarted(slot);
      return;
    }
    // A drag from the tree, which the panel's own listener on the tree has
    // recorded by the time it bubbles here.
    if (
      event.dataTransfer?.types?.includes(SvalPanelModel.NODE_DRAG_TYPE) &&
      this.#draggedTab()
    ) {
      this.render();
    }
  }

  /**
   * Tells the tab list a pin's drag has started, so a drop there unpins it
   * (`SvalPanelDrag.pinDragStarted`). A pin folder unpins nothing.
   *
   * @param {object} slot The pin or pin folder dragged.
   */
  #pinDragStarted(slot) {
    if (slot.kind !== "folder") {
      this.#panel.drag?.pinDragStarted(slot.guid);
    }
  }

  /** Ends a pin's drag, from its tile's `dragend`, here and in the tab list. */
  #pinDragEnded() {
    this.#panel.drag?.pageDragEnded();
    this.dragEnded();
  }

  /**
   * Ends a drag over the row: a pin's, from its tile's `dragend`, or a tab's,
   * which the panel ends from the dragged row itself (`SvalPanelDrag.end`), since a
   * redraw can take that row out of the panel before its `dragend`.
   */
  dragEnded() {
    const popover = this.#popoverHandle?.popup;
    for (const el of [
      ...this.#linesEl.querySelectorAll("[data-dragging]"),
      ...(popover?.querySelectorAll("[data-dragging], [data-drop-into]") ?? []),
    ]) {
      el.removeAttribute("data-dragging");
      el.removeAttribute("data-drop-into");
    }
    popover?.querySelector(".sval-pins-drop-line")?.setAttribute("hidden", "");
    this.#drag = null;
    this.#dropped = null;
    this.#dropLine.hidden = true;
    this.#block.removeAttribute("data-drop-over");
    this.render();
  }

  /**
   * The tile of the pin the ending drag's drop made, for the dragged card
   * to land in, or null when no drop here made one. Called from the drag's
   * end, before {@link dragEnded}.
   *
   * @returns {?Promise<?Element>} the tile once drawn, or null in the end
   *   for a pin the row does not show, as one in a pin folder.
   */
  takeDropped() {
    const dropped = this.#dropped;
    this.#dropped = null;
    return (
      dropped?.then(
        guid => this.#els.get(`pin:${guid}`)?.querySelector(".sval-pin") ?? null
      ) ?? null
    );
  }

  /**
   * Where a drop at the pointer lands: into a pin folder tile's middle, onto
   * a pin's middle to make a pin folder of the two (pins-root spec §5), or
   * before the slot index the gap nearest the pointer opens on.
   *
   * @param {DragEvent} event
   * @returns {{index: number, folder: object|null, onto: object|null, el:
   *   Element|null}}
   */
  #dropPlace(event) {
    const entries = [];
    for (const el of this.#linesEl.querySelectorAll(".sval-pin-slot")) {
      const tile = el.querySelector(".sval-pin");
      const item = this.#slotByKey(tile?.dataset.key ?? "");
      if (item) {
        entries.push({ el, item, index: this.#slots.indexOf(item) });
      }
    }
    return dropPlaceAmong(entries, this.#slots.length, event, {
      pin: this.#drag?.pin ?? null,
      kind: this.#drag?.kind ?? null,
      tab: !!this.#draggedTab(),
    });
  }

  #onDragOver(event) {
    const types = event.dataTransfer?.types ?? [];
    const ours = types.includes(PIN_DRAG_TYPE) && this.#drag?.pin;
    const tab =
      types.includes(SvalPanelModel.NODE_DRAG_TYPE) && this.#draggedTab();
    if (!ours && !tab) {
      return;
    }
    event.preventDefault();
    event.dataTransfer.dropEffect = "move";
    this.#block.setAttribute("data-drop-over", "true");
    showDropMarker(
      this.#linesEl,
      this.#dropLine,
      this.#block,
      this.#dropPlace(event)
    );
  }

  async #onDrop(event) {
    const types = event.dataTransfer?.types ?? [];
    const place = this.#dropPlace(event);
    const tabId = types.includes(SvalPanelModel.NODE_DRAG_TYPE)
      ? this.#draggedTab()
      : null;
    const pinGuid = types.includes(PIN_DRAG_TYPE) ? this.#drag?.pin : null;
    if (!tabId && !pinGuid) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    this.#dropLine.hidden = true;
    const slots = this.#slots;
    const neighbours = (index, except) => neighboursAt(slots, index, except);
    for (const el of this.#linesEl.querySelectorAll("[data-drop-into]")) {
      el.removeAttribute("data-drop-into");
    }
    try {
      if (pinGuid) {
        this.#drag = null;
        this.#closePopover();
        await this.#dropPin(pinGuid, place, neighbours(place.index, pinGuid));
        return;
      }
      const pinned = this.pinTab(
        tabId,
        place.folder
          ? { folderGuid: place.folder.guid }
          : neighbours(place.index, null)
      );
      this.#dropped = pinned.catch(() => null);
      await pinned;
    } catch (err) {
      SvalLog.warn(`pins: a drop was not pinned: ${SvalLog.errorName(err)}`);
    } finally {
      this.render();
    }
  }

  /**
   * Drops the pin `guid`, from the row or a pin folder's popover, where
   * `place` says (pins-root spec §5): into a pin folder, onto a pin to make a
   * pin folder of the two once the Create Pin Folder dialog names it, or
   * into the row or the pin folder `where.parentGuid` between `where`'s
   * pins. Cancelling the dialog leaves both pins as they were. A pin moved
   * within the row or its pin folder is not taken back by Undo; one taken
   * out of a pin folder is.
   *
   * @param {string} guid
   * @param {object} place As {@link dropPlaceAmong} answers it.
   * @param {{parentGuid?: string, afterGuid: string|null, beforeGuid:
   *   string|null}} where
   */
  async #dropPin(guid, place, where) {
    const store = lazy.SvalFavoritesStore.readyInstance;
    if (!store) {
      return;
    }
    if (place.folder) {
      await store.movePin(guid, { parentGuid: place.folder.guid });
      return;
    }
    if (place.onto) {
      const answer = await lazy.openSvalDialog(this.#window, {
        icon: "pencil",
        title: text("panel-pins-create-folder-title"),
        field: {
          label: text("panel-pins-create-folder-name"),
          value: text(NEW_PIN_FOLDER_NAME),
        },
        primary: text("panel-pins-create-folder-confirm"),
      });
      if (answer.ok) {
        await store.folderOf(
          place.onto.guid,
          guid,
          answer.value.trim() || text(NEW_PIN_FOLDER_NAME)
        );
      }
      return;
    }
    await store.movePin(guid, where, {
      undoable:
        store.get(guid)?.parentGuid !== (where.parentGuid ?? lazy.PINS_ROOT),
    });
  }

  /**
   * Pins a tab (pins-root spec §6): a pin of its address and title in the
   * row between `afterGuid` and `beforeGuid` or at its end, or at the end of
   * `folderGuid`, and no favorite. The tab leaves the tab list and becomes
   * the pin's page in this workspace, as it was.
   *
   * @param {string} id The tab's node id.
   * @param {object} [where]
   * @param {string|null} [where.folderGuid]
   * @param {string|null} [where.afterGuid]
   * @param {string|null} [where.beforeGuid]
   * @param {boolean} [where.thisWorkspace] Whether the pin shows in this
   *   workspace alone (pins spec §7), a pin in the row only.
   * @returns {Promise<string|null>} the new pin's guid.
   */
  async pinTab(
    id,
    {
      folderGuid = null,
      afterGuid = null,
      beforeGuid = null,
      thisWorkspace = false,
    } = {}
  ) {
    const panel = this.#panel;
    const store = lazy.SvalFavoritesStore.readyInstance;
    const node = panel.nodes?.[id];
    let url = node?.content?.url;
    if (!url || !this.canPin(id) || !store) {
      return null;
    }
    const observer = panel.observer;
    const tab = observer?.tabFor(id) ?? null;
    // The tab's own address: the node's follows it a moment behind. An
    // address read from the node keeps the node's mark.
    let local = node.content.local === true;
    if (tab && !tab.closing) {
      url = SvalFirefox.isLazy(tab)
        ? (SvalFirefox.lazyUrl(tab) ?? url)
        : Services.io.createExposableURI(tab.linkedBrowser.currentURI).spec;
      local = undefined;
    }
    const name = (tab?.label || node.content?.name || url).trim();
    // Undo takes the pin back; the page goes back to being a tab first, as
    // Move to Favorites leaves it, so the tab the user pinned is kept.
    let made = null;
    const beforeUndo = async () => {
      const page = made && this.#pages.release(made);
      if (page) {
        // An isolated pin's page goes back an isolated tab, signed in.
        lazy.SvalWorkspaceJar.givePinJarToTab(page.userContextId);
        await this.#panel.observer?.fileTab(page);
      }
    };
    const parentGuid = folderGuid ?? lazy.PINS_ROOT;
    // The row's slots leave out pins limited elsewhere, so the place is
    // found among the pins root's children.
    const siblings = store.children(parentGuid);
    const at = guid => siblings.findIndex(row => row.guid === guid);
    let index = null;
    if (!folderGuid && beforeGuid && at(beforeGuid) >= 0) {
      index = at(beforeGuid);
    } else if (!folderGuid && afterGuid && at(afterGuid) >= 0) {
      index = at(afterGuid) + 1;
    }
    const guid = await store.add({
      url,
      title: name,
      parentGuid,
      index,
      scope:
        !folderGuid && thisWorkspace
          ? [lazy.SvalWindowWorkspace.of(this.#window).id]
          : null,
      duplicate: true,
      beforeUndo,
      local,
      // An isolated tab makes an isolated pin.
      isolated: node.lifecycle?.isolated === true,
    });
    // A folder another device deleted takes nothing, and the tab stays one.
    if (!guid) {
      return null;
    }
    made = guid;
    // The row holds the pin before the page is its.
    await this.refresh();
    if (tab && !tab.closing) {
      this.#pages.take(tab, { guid, url, name: name || url });
      lazy.SvalPins.tellPage(tab);
      // The pin keeps the tab's sign-ins. Handed over once the tab carries
      // no node id, so `keepTabsInJar` never makes the tab a new jar.
      const pinId = store.get(guid)?.id;
      const unfiled = await observer.unfile(tab, () => {
        if (node.lifecycle?.isolated === true && pinId) {
          lazy.SvalWorkspaceJar.giveTabJarToPin(id, pinId);
        }
      });
      // Refused, the tab stays a tab of the Workspace beside the new pin.
      if (!unfiled) {
        this.#pages.release(guid);
      }
    }
    return guid;
  }
}

/**
 * A folder's pins and subfolders, in folder order, as its popover lists
 * them (§6).
 *
 * @param {object} folder
 * @returns {object[]}
 */
function pinsAndFolders(folder) {
  return (folder.children ?? []).filter(
    child => child.kind === "folder" || !!child.url
  );
}

/**
 * The pin folder `guid` among `slots` and the pin folders they hold.
 *
 * @param {object[]} slots
 * @param {string} guid
 * @returns {object|null}
 */
function folderIn(slots, guid) {
  for (const slot of slots) {
    if (slot.kind !== "folder") {
      continue;
    }
    if (slot.guid === guid) {
      return slot;
    }
    const inner = folderIn(slot.children ?? [], guid);
    if (inner) {
      return inner;
    }
  }
  return null;
}

/**
 * Where a drop at the pointer lands among the pin tiles `entries`, in the
 * row or a popover's grid (pins-root spec §5): into a pin folder tile's
 * middle, onto a pin's middle to make a pin folder of the two, or before the
 * index the gap nearest the pointer opens on, in the pointer's line.
 *
 * @param {{el: Element, item: object, index: number}[]} entries
 * @param {number} end The index past the last item.
 * @param {DragEvent} event
 * @param {{pin: string|null, kind: string|null, tab: boolean}} drag The
 *   pin dragged and its kind, and whether a pinnable tab is dragged.
 * @returns {{index: number, folder: object|null, onto: object|null, el:
 *   Element|null, before: boolean}}
 */
function dropPlaceAmong(entries, end, event, { pin, kind, tab }) {
  let best = { index: end, folder: null, onto: null, el: null, before: true };
  // A pin folder dragged only moves among its siblings.
  const pinDrag = !!pin && kind !== "folder";
  let bestDistance = Infinity;
  for (const { el, item, index } of entries) {
    const rect = el.getBoundingClientRect();
    if (event.clientY < rect.top || event.clientY > rect.bottom) {
      continue;
    }
    const third = rect.width / 3;
    const middle =
      event.clientX > rect.left + third && event.clientX < rect.right - third;
    if (middle && item.guid !== pin) {
      if (item.kind === "folder" && (pinDrag || tab)) {
        return { index, folder: item, onto: null, el, before: true };
      }
      if (item.kind !== "folder" && pinDrag) {
        return { index, folder: null, onto: item, el, before: true };
      }
    }
    const before = event.clientX < rect.left + rect.width / 2;
    const distance = Math.abs(
      event.clientX - (before ? rect.left : rect.right)
    );
    if (distance < bestDistance) {
      bestDistance = distance;
      best = {
        index: before ? index : index + 1,
        folder: null,
        onto: null,
        el,
        before,
      };
    }
  }
  return best;
}

/**
 * Marks where the drop `at` lands among the tiles in `container`: the tile
 * it drops into, or the gap `line` stands in, placed against `host`. Each
 * `dragover` repeats the same place while the pointer rests, so only a
 * change is written, and the marker is never redrawn in between.
 *
 * @param {Element} container
 * @param {Element} line
 * @param {Element} host The line's containing block.
 * @param {object|null} at As {@link dropPlaceAmong} answers it, or null to
 *   clear the marker.
 */
function showDropMarker(container, line, host, at) {
  const into = at?.folder || at?.onto ? at.el : null;
  for (const el of container.querySelectorAll("[data-drop-into]")) {
    if (el !== into) {
      el.removeAttribute("data-drop-into");
    }
  }
  if (into) {
    if (!into.hasAttribute("data-drop-into")) {
      into.setAttribute("data-drop-into", "true");
    }
    line.hidden = true;
    return;
  }
  if (!at?.el) {
    line.hidden = true;
    return;
  }
  const rect = at.el.getBoundingClientRect();
  const box = host.getBoundingClientRect();
  const x = (at.before ? rect.left - 2 : rect.right + 2) - box.left - 1;
  const set = (prop, value) => {
    if (line.style[prop] !== value) {
      line.style[prop] = value;
    }
  };
  set("insetInlineStart", `${x}px`);
  set("top", `${rect.top - box.top}px`);
  set("height", `${rect.height}px`);
  line.hidden = false;
}

/**
 * The pins either side of a drop before `index` among `items`, with the
 * dragged pin `except` left out.
 *
 * @param {object[]} items
 * @param {number} index
 * @param {string|null} except
 * @returns {{afterGuid: string|null, beforeGuid: string|null}}
 */
function neighboursAt(items, index, except) {
  const others = items.filter(item => item.guid !== except);
  const at = items.slice(0, index).filter(item => item.guid !== except).length;
  return {
    afterGuid: others[at - 1]?.guid ?? null,
    beforeGuid: others[at]?.guid ?? null,
  };
}
