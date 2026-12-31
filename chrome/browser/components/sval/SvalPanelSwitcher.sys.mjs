/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Workspace switcher: the menu of Workspaces to go to, the workspace
 * menu that acts on one, the menu bar's Workspaces menu, and going from one
 * Workspace to another by a pick, a swipe over the panel or a drag that
 * reorders them.
 *
 * The switcher's button, which names the Workspace the window shows, is the
 * panel's: it is drawn with the window's colour and title
 * (`SvalPanel._renderSwitcher`).
 *
 * The panel makes one of these for its window.
 */

import * as SvalPanelModel from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import * as SvalTree from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import * as SvalWorkspaceEntries from "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs";
import {
  MENU_ID_ATTR,
  SvalMenu,
  tidySeparators,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";

const text = textFrom("sval/panel.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  NEW_WORKSPACE_KEY: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  SWIPE_WORKSPACES_PREF: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
  SvalDeviceNames: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  clickText: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  dropSide: "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
  shortcutText: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  showDropLine: "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs",
});
// A namespace: the module exports functions, and no object of its name.
ChromeUtils.defineLazyGetter(lazy, "SvalAgentControl", () =>
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  )
);

/** A workspace entry of the switcher being dragged, by id. */
const WORKSPACE_DRAG_TYPE = "application/x-sval-workspace";

/**
 * How far a sideways scroll over the panel goes, in CSS pixels, before it
 * moves the window one workspace. A wheel's line or page reaches it at once.
 */
const SWIPE_THRESHOLD_PX = 50;

/**
 * How long the wheel rests before a sideways scroll counts as a new one.
 * A DOM `wheel` event carries no gesture phase, and macOS goes on sending a
 * swipe's momentum as wheel events at the display's rate after the fingers
 * lift, so a rest is the only end of a gesture the panel can see.
 */
const SWIPE_REST_MS = 250;

/**
 * How long the fingers of a trackpad swipe that drags the tab list rest
 * before the swipe counts as let go, where they lift without momentum. A
 * DOM `wheel` event marks no lift, and fingers dragging slowly pause for up
 * to about 200 ms between events.
 */
const SWIPE_LIFT_MS = 300;

/**
 * What the window tells as a touchpad's fingers lift, on Linux, which sends
 * a swipe no momentum (`SvalHostedWidget::OnPan`).
 */
const LIFT_TOPIC = "sval-touchpad-lift";

/**
 * Fingers that moved this many CSS pixels, this many ms or less before they
 * lifted, flicked the page.
 */
const FLICK_PX = 2;
const FLICK_MS = 50;

/**
 * How far a gesture travels, in CSS pixels on either axis, before it is
 * locked sideways or upright (`SvalPanelSwitcher`). A
 * trackpad's first events wander, and a few pixels is enough to read
 * which way the fingers mean to go.
 */
const SWIPE_DEAD_ZONE_PX = 6;

/** The most rows the switcher's menu shows before it scrolls. */
const MENU_ROWS = 12;

/** The narrowest the switcher's menu opens over the strip. */
const STRIP_LIST_MIN_PX = 220;

/**
 * What the switcher reads of its panel, and asks of it: its tree, settings
 * and elements, its strip, and the commands, redraws and media labels the
 * rows share.
 *
 * @typedef {object} PanelView
 * @property {object} nodes The document's `nodes` map as the panel draws it.
 * @property {object} workspace The window's `SvalWindowWorkspace`.
 * @property {object|null} engine The window's engine.
 * @property {object} settings The window's `SvalLocalSettings` store.
 * @property {object|null} pins The window's pins row.
 * @property {object|null} agentMarking The layer over an agent's window.
 * @property {boolean} inMemory Whether the window's tree is in memory.
 * @property {boolean} built Whether the panel's frame is built.
 * @property {object} els The panel's elements.
 * @property {object} strip The window's `SvalPanelStrip`.
 * @property {Function} guard Runs a command, as a key's runs.
 * @property {Function} run Runs a command.
 * @property {Function} refresh Reads the tree again and redraws.
 * @property {Function} render Redraws the rows.
 * @property {object} slide The panel's page turn (`SvalPanelSlide`).
 * @property {Function} mediaLabel What a media action is called.
 * @property {Function} mediaTooltip A media button's tooltip.
 * @property {Function} tabsOfNodes Every window's tabs for nodes.
 */

/** One window's Workspace switcher. */
export class SvalPanelSwitcher {
  /**
   * How long the wheel rests before its next event starts a gesture of its
   * own, and how far a gesture travels before it counts, for the strip's
   * wheel as for the panel's swipe.
   */
  wheelRestMs = SWIPE_REST_MS;
  wheelGesturePx = SWIPE_THRESHOLD_PX;

  #window;

  /** @type {PanelView} */
  #view;

  /**
   * The wheel gesture over the panel in progress, or null:
   * `{ at, axis, held, travelX, travelY, before, turn, travel, dragging,
   * done, lift, movedAt }`. The `timeStamp` of its last event; `"x"` or
   * `"y"` once locked, null before; whether its first event held the tree
   * still; its travel on each axis and its sideways travel before the
   * lock; its swipes as `SvalPanelModel.wheelTurn` reads them; and for a
   * trackpad's drag (`#drag`), the fingers' travel, whether they have
   * moved the page, whether they have let go, the timer that reads their
   * rest and when they last moved.
   */
  #swipe = null;

  /** The places {@link step} has been asked for and no switch has gone. */
  #steps = 0;

  /** Whether switches {@link step} started are still running. */
  #stepping = false;

  /** What opened the switcher's menu, when the strip did. */
  #opener = null;

  /** The entry a dragged Workspace would drop beside. */
  #dropOn = null;

  /** The Workspace the workspace menu was last opened on. */
  #menuWorkspace = null;

  /** Whether the workspace menu was last opened on the strip. */
  #menuOnStrip = false;

  /** The workspace menu, as `SvalMenu.create` gave it. */
  #workspaceMenu = null;

  /**
   * The workspace entry the pointer last moved or pressed on, and whether
   * on its caret (`#onSwitcherPointer`); null once a key is pressed.
   */
  #pointer = null;

  /**
   * @param {Window} win The panel's chrome window.
   * @param {PanelView} view
   */
  constructor(win, view) {
    this.#window = win;
    this.#view = view;
  }

  /**
   * Listens on the panel's frame and the switcher's button, once built.
   *
   * @param {Element} root The panel's root, whose wheel a swipe is.
   * @param {Element} switcher The switcher's button.
   */
  listen(root, switcher) {
    // Not passive: a gesture locked sideways holds the tree still.
    root.addEventListener("wheel", event => this.#onPanelWheel(event), {
      passive: false,
    });
    const onLift = () => this.#onLift();
    Services.obs.addObserver(onLift, LIFT_TOPIC);
    this.#window.addEventListener(
      "unload",
      () => Services.obs.removeObserver(onLift, LIFT_TOPIC),
      { once: true }
    );
    switcher.addEventListener("keydown", event =>
      this.#onSwitcherKeyDown(event)
    );
    switcher.addEventListener("contextmenu", event => {
      if (!this.#workspaceMenuUp()) {
        this.openWorkspaceMenu(event);
      }
    });
  }

  /** @returns {boolean} whether the workspace menu is opening or open. */
  #workspaceMenuUp() {
    const { state } = this.#view.els.workspaceMenu;
    return state === "showing" || state === "open";
  }

  /**
   * A right-click on an entry of the switcher's menu, or inside its submenu,
   * is for its Workspace; elsewhere in the list there is none to act on.
   *
   * @param {MouseEvent} event `contextmenu` in a list of Workspaces.
   */
  #onMenuContextMenu(event) {
    if (this.#workspaceMenuUp()) {
      return;
    }
    event.preventDefault();
    const id = event.target.closest("[data-workspace-id]")?.dataset.workspaceId;
    if (id) {
      this.openWorkspaceMenu(event, id);
    }
  }

  /**
   * @param {Event} event `popuphidden` in the switcher's menu.
   */
  #onMenuHidden(event) {
    const menu = this.#view.els.switcherMenu;
    if (event.target !== menu) {
      return;
    }
    (this.#opener ?? this.#view.els.switcher).setAttribute(
      "aria-expanded",
      "false"
    );
    this.#opener = null;
  }

  /**
   * @returns {Element|null} the list of Workspaces that is opening or open:
   *   the switcher's menu, or an agent app's under the strip.
   */
  #openList() {
    const lists = [this.#view.els?.switcherMenu, this.#view.strip.appMenu];
    return (
      lists.find(el => el?.state === "open" || el?.state === "showing") ?? null
    );
  }

  /**
   * Notes where the pointer is on a workspace entry, and fills the caret
   * it is over. The caret takes no pointer events, so Gecko's own hover
   * and press still reach the entry and open its submenu
   * (`XULButtonElement::PostHandleEventForMenus` answers only an event
   * aimed at the `menu` itself); `#onEntrySubmenuShowing` lets that open
   * through from the caret alone.
   *
   * @param {MouseEvent} event `mousemove` or `mousedown` in a list of
   *   Workspaces.
   */
  #onSwitcherPointer(event) {
    const entry = event.target.closest?.("menu[data-workspace-id]");
    // A move inside the entry's own submenu leaves the entry as it was.
    if (entry && event.target.closest("menupopup") !== entry.parentElement) {
      return;
    }
    const caret = entry?.querySelector(":scope > .sval-switcher-caret");
    let onCaret = false;
    if (caret) {
      const box = caret.getBoundingClientRect();
      onCaret = caret.matches(":-moz-locale-dir(rtl)")
        ? event.clientX <= box.right
        : event.clientX >= box.left;
    }
    const list = event.currentTarget;
    for (const el of list.querySelectorAll("menu[sval-caret-hover]")) {
      if (el !== entry || !onCaret) {
        el.removeAttribute("sval-caret-hover");
      }
    }
    if (onCaret) {
      entry.setAttribute("sval-caret-hover", "");
    }
    this.#pointer = entry ? { entry, onCaret } : null;
  }

  /**
   * A workspace entry's submenu opens from its caret, by hover or press,
   * or from the keyboard. The pointer on the rest of the entry picks the
   * workspace (`#onSwitcherMouseUp`), so Gecko's open from there is
   * cancelled before anything fills the submenu.
   *
   * @param {Event} event `popupshowing` in a list of Workspaces, in the
   *   capture phase.
   */
  #onEntrySubmenuShowing(event) {
    const entry = event.target.parentElement;
    if (
      entry?.localName === "menu" &&
      entry.dataset.workspaceId &&
      this.#pointer?.entry === entry &&
      !this.#pointer.onCaret
    ) {
      event.preventDefault();
      event.stopPropagation();
    }
  }

  /**
   * Makes a list of Workspaces act on its entries (`#workspaceEntry`): a
   * click or a command on one, its caret and submenu, and a right-click.
   *
   * @param {Element} list The switcher's menu, or an agent app's under the
   *   strip.
   */
  #listenToEntries(list) {
    list.addEventListener("contextmenu", event =>
      this.#onMenuContextMenu(event)
    );
    list.addEventListener(
      "popupshowing",
      event => this.#onEntrySubmenuShowing(event),
      true
    );
    for (const type of ["mousemove", "mousedown"]) {
      list.addEventListener(type, event => this.#onSwitcherPointer(event));
    }
    list.addEventListener("command", event => this.#onSwitcherCommand(event));
    list.addEventListener("mouseup", event => this.#onSwitcherMouseUp(event));
    // The keyboard's ring shows from the first key pressed in the menu,
    // and the pointer takes it away (`sval-panel.css`, menus).
    list.addEventListener("mousemove", () => list.removeAttribute("sval-keys"));
    list.addEventListener("popuphidden", event => {
      if (event.target === list) {
        this.#pointer = null;
        list.removeAttribute("sval-keys");
      }
    });
  }

  /**
   * The entries of an agent app's Workspaces, for the strip's list of them:
   * the ones the switcher's menu shows for the app.
   *
   * @param {object[]} items The app's `switcherItems` entries.
   * @returns {object[]} `SvalMenu` items.
   */
  agentAppEntries(items) {
    return SvalWorkspaceEntries.agentAppEntries(items, item =>
      this.#agentWorkspaceRow(item)
    );
  }

  /**
   * Makes the strip's list of an agent app's Workspaces, filled with
   * `agentAppEntries`, act as the switcher's menu does.
   *
   * @param {Element} list
   */
  adoptList(list) {
    this.#listenToEntries(list);
    this.#finishEntries(list);
  }

  /**
   * Builds the workspace switcher's popup, parked beside the row menu in
   * `#mainPopupSet` for the same reasons.
   *
   * Its items *are* rebuilt on every `popupshowing`, unlike the row menu's:
   * what a workspace menu offers is one entry per workspace, and that list
   * changes whenever a peer's pass brings one in or takes one away. A fixed
   * set of items toggled by `hidden` would need a cap on how many workspaces
   * a person may own.
   *
   * It is drawn as the Favorites menu is (`SvalPanel._buildFavoritesMenu`).
   *
   * @returns {Element} the `menupopup`.
   */
  buildMenu() {
    const menu = this.#window.document.createXULElement("menupopup");
    menu.id = "sval-workspace-menu";
    this.#window.document.getElementById(menu.id)?.remove();
    // Windows passes on the press that closes a menu in a `popupset`
    // (`nsMenuPopupFrame::ConsumeOutsideClicks`), and that press on the
    // switcher would open it again.
    menu.setAttribute("consumeoutsideclicks", "true");
    // A panel's look from the start, which Gecko asks before `popupshowing`
    // fills it (`fill`), so it is never handed to a native menu.
    SvalMenu.fill(menu, [], { look: "panel" });
    this.#listenToEntries(menu);
    menu.addEventListener("popupshowing", event =>
      this.#onSwitcherShowing(event)
    );
    menu.addEventListener("popuphidden", event => this.#onMenuHidden(event));
    for (const type of [
      "dragstart",
      "dragover",
      "dragleave",
      "drop",
      "dragend",
    ]) {
      menu.addEventListener(type, event => this.onDrag(event));
    }
    this.#window.addEventListener(
      "keydown",
      event => this.#onSwitcherMenuKeyDown(event),
      true
    );
    this.#window.document.getElementById("mainPopupSet").append(menu);
    return menu;
  }

  /**
   * Opens the switcher's menu over its button, the menu's top-left corner
   * on the button's and at least as wide, so the list starts where the
   * button is and nothing opens above it: a window at the top of the screen
   * would have the menu over the macOS menu bar, which Gecko does not allow
   * a menu to cover (`MenusCanOverlapOSBar`). Where the strip stands in for
   * the button, the menu opens over the strip's track, at least
   * {@link STRIP_LIST_MIN_PX} wide, since the column's track is narrower
   * than any name.
   */
  open() {
    const { switcher, switcherMenu: menu, strip } = this.#view.els;
    const onStrip = this.#view.strip.shown();
    const anchor = onStrip
      ? strip.querySelector(".sval-strip-track")
      : switcher;
    const width = anchor.getBoundingClientRect().width;
    menu.style.setProperty(
      "--sval-switcher-width",
      `${onStrip ? Math.max(STRIP_LIST_MIN_PX, width) : width}px`
    );
    // What says the list is open: the button, or the current Workspace's
    // tab on the strip.
    this.#opener = onStrip
      ? strip.querySelector(".sval-strip-item[data-current]")
      : switcher;
    menu.openPopup(anchor, "overlap", 0, 0, false, false);
  }

  /**
   * Shows at most {@link MENU_ROWS} of the switcher's menu's rows, scrolled
   * so the current Workspace's is as near their middle as the ends allow.
   * Run on the frame the menu is first drawn, once it has a layout and
   * before it is painted.
   */
  #scrollSwitcherMenu() {
    const menu = this.#view.els.switcherMenu;
    if (menu.state !== "showing" && menu.state !== "open") {
      return;
    }
    const current = menu.querySelector(':scope > menu[aria-current="true"]');
    const entry = current ?? menu.querySelector(":scope > menu");
    const rowHeight = entry?.getBoundingClientRect().height ?? 0;
    if (rowHeight) {
      menu.style.setProperty(
        "--sval-menu-rows-max",
        `${MENU_ROWS * rowHeight}px`
      );
    }
    if (!current) {
      return;
    }
    const scrollbox = menu.scrollBox.scrollbox;
    const view = scrollbox.clientHeight;
    const top =
      current.getBoundingClientRect().top -
      scrollbox.getBoundingClientRect().top +
      scrollbox.scrollTop;
    scrollbox.scrollTop = Math.max(
      0,
      Math.min(scrollbox.scrollHeight - view, top + rowHeight / 2 - view / 2)
    );
  }

  /**
   * Fills the switcher with one entry per workspace, the one the window
   * shows marked `aria-current` in its place.
   *
   * Below the list is "New Workspace…", the one place a workspace is made.
   *
   * **Each entry's submenu acts on its workspace**: "Open in New Window",
   * then the workspace menu's own entries, which the arrow keys reach as the
   * mouse does (spec §10.5). The mouse opens it from the caret at the
   * entry's end, past a divider, so the rest of the entry only picks the
   * workspace (`#onEntrySubmenuShowing`). A right-click on an entry opens the workspace
   * menu for it. An entry is a `menu`, which Gecko opens and never runs as a
   * command (`XULButtonElement::PostHandleEventForMenus`,
   * `HandleEnterKeyPress`), so `#onSwitcherMouseUp` and
   * `#onSwitcherMenuKeyDown` give its click and Enter the switch a
   * `menuitem`'s would run. Shift opens the workspace in a new window
   * instead.
   *
   * @param {Event} event `popupshowing` on `#sval-workspace-menu`.
   */
  #onSwitcherShowing(event) {
    const menu = this.#view.els.switcherMenu;
    if (event.target !== menu) {
      return;
    }
    this.fill();
    (this.#opener ?? this.#view.els.switcher).setAttribute(
      "aria-expanded",
      "true"
    );
    this.#window.requestAnimationFrame(() => this.#scrollSwitcherMenu());
  }

  /**
   * Fills the switcher's popup from the document as it stands now.
   *
   * Reached from `popupshowing` and from `SvalPanel._renderSwitcher` while the
   * popup is open, which is what keeps the two in step; see
   * `refillOpen`.
   */
  fill() {
    const menu = this.#view.els.switcherMenu;
    // The window's own workspace keeps its place, so the list reads the same
    // from every window and in the order a swipe goes ({@link
    // _stepWorkspace}).
    const items = this.list();
    const entries = [];
    for (const item of items.filter(entry =>
      SvalWorkspaceEntries.usersOwn(entry)
    )) {
      const entry = this.#workspaceEntry(item);
      // The user's own workspaces are put in order by dragging, as
      // Favorites are in theirs; the devices' and agents' lists keep
      // their own order.
      if (!this.#view.inMemory) {
        entry.attributes.draggable = "true";
      }
      entries.push(entry);
    }
    const devices = items.filter(entry => entry.device);
    if (devices.length) {
      entries.push(...SvalWorkspaceEntries.devicesCaption());
    }
    for (const item of devices) {
      const entry = this.#workspaceEntry(item);
      SvalWorkspaceEntries.countDeviceTabs(entry, item, this.#view.nodes);
      entries.push(entry);
    }
    const agents = items.filter(entry => entry.agent);
    if (agents.length) {
      entries.push(
        ...SvalWorkspaceEntries.agentsCaption(),
        // Each is a workspace's entry, as the user's own are
        // (`#agentWorkspaceRow`), its app's submenu drawn as the switcher.
        ...SvalWorkspaceEntries.agentApps(
          agents,
          item => this.#agentWorkspaceRow(item),
          "sval-agent-app-popup"
        )
      );
    }
    entries.push(
      "separator",
      SvalWorkspaceEntries.labelMenuEntry(
        // Draws nothing until the user gives the key one in Settings.
        { id: "newWorkspace", key: { id: lazy.NEW_WORKSPACE_KEY } },
        text("panel-workspace-new")
      )
    );
    SvalMenu.fill(menu, entries, { look: "panel" });
    this.#finishEntries(menu);
  }

  /**
   * Gives each entry of a filled list of Workspaces its window badge, media
   * button, isolated box and caret, and its submenu the commands that apply.
   *
   * @param {Element} list
   */
  #finishEntries(list) {
    for (const el of list.querySelectorAll("menu[data-workspace-id]")) {
      // Shown while another window shows the workspace
      // (`markElsewhereItem`), before the media button.
      if (!el.querySelector(":scope > .sval-switcher-elsewhere")) {
        const badge = this.#window.document.createElementNS(
          "http://www.w3.org/1999/xhtml",
          "span"
        );
        badge.className = "sval-switcher-elsewhere";
        badge.setAttribute("aria-hidden", "true");
        el.append(badge);
      }
      // Pressed without picking the workspace (`#onSwitcherMouseUp`); the
      // submenu's media entry is the keyboard's way to it. `SvalMenu.fill`
      // keeps an entry's element from the last fill, button included.
      if (!el.querySelector(":scope > .sval-switcher-audio")) {
        const audio = this.#window.document.createElementNS(
          "http://www.w3.org/1999/xhtml",
          "button"
        );
        audio.className = "sval-switcher-audio";
        audio.setAttribute("tabindex", "-1");
        audio.setAttribute("aria-hidden", "true");
        el.append(audio);
      }
      // Shown while the workspace is isolated (`markIsolatedItem`).
      if (!el.querySelector(":scope > .sval-switcher-isolated")) {
        const box = this.#window.document.createElementNS(
          "http://www.w3.org/1999/xhtml",
          "span"
        );
        box.className = "sval-switcher-isolated";
        box.setAttribute("aria-hidden", "true");
        el.append(box);
      }
      // After the isolated box, at the entry's end: the submenu opens
      // from here alone (`#onEntrySubmenuShowing`).
      if (!el.querySelector(":scope > .sval-switcher-caret")) {
        const caret = this.#window.document.createElementNS(
          "http://www.w3.org/1999/xhtml",
          "span"
        );
        caret.className = "sval-switcher-caret";
        caret.setAttribute("aria-hidden", "true");
        el.append(caret);
      }
      this.#paintEntrySound(el);
    }
  }

  /**
   * Rebuilds an open switcher when the document no longer holds the entries it
   * is showing.
   *
   * A popup is a picture of the document as it was when it opened, and a sync
   * pass can take a workspace away while that picture is on screen. Rebuilding
   * on the same redraw that moves the window is what makes a vanished entry
   * unpressable: the entry disappears, which is the answer, and the panel
   * follows the document rather than the click (spec §10.7).
   *
   * **Only when the entries themselves would differ.** Every change the
   * document sees redraws, a tab's title arriving from a peer among them, and
   * rebuilding the popup under someone's cursor takes away whatever they had
   * highlighted. Which workspaces are offered and what each is called is the
   * whole of what a stale entry can be wrong about.
   */
  refillOpen() {
    const menu = this.#view.els.switcherMenu;
    if (menu.state !== "open" && menu.state !== "showing") {
      return;
    }
    const items = this.list();
    const wanted = items.map(
      item =>
        `${item.id}\t${SvalWorkspaceEntries.switcherItemLabel(item)}\t${item.current}`
    );
    const drawn = Array.from(
      menu.querySelectorAll("[data-workspace-id]"),
      el =>
        `${el.dataset.workspaceId}\t${el.dataset.entryName}\t${el.getAttribute("aria-current") === "true"}`
    );
    const wantedOpenable = items
      .filter(item => !item.current && !item.elsewhere)
      .map(item => item.id);
    const drawnOpenable = Array.from(
      menu.querySelectorAll("[data-open-workspace-id]"),
      el => el.dataset.openWorkspaceId
    );
    if (
      wanted.join("\n") !== drawn.join("\n") ||
      wantedOpenable.join("\n") !== drawnOpenable.join("\n")
    ) {
      this.fill();
    }
  }

  /**
   * This device and every device's name, for an agent workspace's label.
   *
   * @returns {object|null} As `SvalPanelModel.agentLabelOf` takes it.
   */
  devices() {
    const self = this.#view.engine?.deviceIdHex;
    if (!self) {
      return null;
    }
    return { self, nameOf: device => lazy.SvalDeviceNames.nameOf(device) };
  }

  /**
   * Shows or hides one switcher entry's media button, for every tab of its
   * workspace (`workspaceSound`).
   *
   * @param {Element} el A `menu[data-workspace-id]`.
   */
  #paintEntrySound(el) {
    const action = this.workspaceSound(el.dataset.workspaceId);
    if (action) {
      el.setAttribute("data-media", action);
    } else {
      el.removeAttribute("data-media");
    }
    const button = el.querySelector(":scope > .sval-switcher-audio");
    if (button && action) {
      button.title = this.#view.mediaTooltip(
        this.workspaceTabs(el.dataset.workspaceId)
      );
    }
    const submenu = el.querySelector(":scope > menupopup");
    if (submenu) {
      this.#syncWorkspaceCommands(submenu, el.dataset.workspaceId);
    }
  }

  /**
   * Paints every entry's media button in an open list of Workspaces, and
   * the strip's sound badges.
   */
  paintSound() {
    this.#view.strip.paintSounds();
    const entries =
      this.#openList()?.querySelectorAll(":scope > menu[data-workspace-id]") ??
      [];
    for (const el of entries) {
      this.#paintEntrySound(el);
    }
  }

  /**
   * The switcher's entries: the user's own workspaces, then the phones'
   * and tablets', then the agents' (agent-control spec
   * §3.5), each part in sibling order. The devices' and the agents' each
   * come under a caption of their own (`appendDevicesCaption`,
   * `appendAgentsCaption`), so the list the user works from is never
   * interleaved with places another device or an agent works.
   *
   * @returns {object[]} `SvalPanelModel.switcherItems` entries.
   */
  list() {
    const items = SvalPanelModel.switcherItems(
      this.#view.nodes,
      this.#view.drawnId,
      this.#view.workspace.shownElsewhere(),
      this.devices()
    );
    return [
      ...items.filter(i => SvalWorkspaceEntries.usersOwn(i)),
      ...items.filter(i => i.device),
      ...items.filter(i => i.agent),
    ];
  }

  /**
   * One workspace's entry: a `menu` that goes to the workspace
   * (`#onSwitcherMouseUp`), whose submenu acts on it.
   *
   * @param {object} item Its `switcherItems` entry.
   * @returns {object} its `SvalMenu` item.
   */
  #workspaceEntry(item) {
    const items = [];
    // A workspace has one window (spec §10.7), so only a workspace no
    // window shows is offered a new one.
    if (!item.current && !item.elsewhere) {
      // Shift+Enter and a Shift-click on the workspace's entry do the
      // same (`#onSwitcherMenuKeyDown`, `#onSwitcherMouseUp`).
      const shiftEnter = { keycode: "VK_RETURN", modifiers: "shift" };
      const shiftClick = lazy.clickText("shift");
      items.push(
        SvalWorkspaceEntries.labelMenuEntry(
          {
            id: "openWorkspace",
            data: item.id,
            key: shiftEnter,
            acceltext: text("panel-workspace-open-keys", {
              shortcut: lazy.shortcutText(shiftEnter),
              click: shiftClick,
            }),
            attributes: { "data-open-workspace-id": item.id },
          },
          text("panel-workspace-open-in-new-window")
        ),
        "separator"
      );
    }
    items.push(...this.#workspaceCommandItems());
    const entry = {
      id: `workspace:${item.id}`,
      data: item.id,
      items,
      attributes: {
        "data-workspace-id": item.id,
        // What `refillOpen` compares. An agent's entry is labelled with
        // its last use too (`labelAgentEntry`), which changes as time
        // passes.
        "data-entry-name": SvalWorkspaceEntries.switcherItemLabel(item),
        "aria-current": item.current ? "true" : null,
      },
    };
    // The emoji leads the label as it leads the switcher's own name, so an
    // entry reads, and is announced, as the button does once chosen.
    SvalWorkspaceEntries.labelWorkspaceEntry(entry, item);
    SvalWorkspaceEntries.markWorkspaceItem(entry, item, this.#view.nodes);
    SvalWorkspaceEntries.markIsolatedItem(entry, item, this.#view.nodes);
    SvalWorkspaceEntries.markElsewhereItem(entry, item);
    return entry;
  }

  /**
   * One agent workspace's switcher entry (`labelAgentEntry`). It
   * sits in its app's menu, which carries the app's mark, and wears the
   * mark of the model its session said it runs on, when Sval knows it.
   *
   * @param {object} item Its `switcherItems` entry.
   * @returns {object}
   */
  #agentWorkspaceRow(item) {
    const entry = this.#workspaceEntry(item);
    SvalWorkspaceEntries.labelAgentEntry(entry, item);
    return entry;
  }

  /**
   * @param {Event} event `command` from a list of Workspaces: an entry's "Open in
   *   New Window" or one of its commands, or "New Workspace…".
   */
  #onSwitcherCommand(event) {
    if (this.#view.inMemory) {
      return;
    }
    const id = event.target.getAttribute(MENU_ID_ATTR);
    if (id === "newWorkspace") {
      this.#view.run("addWorkspace", null);
      return;
    }
    if (id === "openWorkspace") {
      this.openInNewWindow(SvalMenu.dataOf(event.target));
      return;
    }
    // An entry chosen as an item is, as `activateItem` and a native menu
    // choose one, is the switch its click makes (`#onSwitcherMouseUp`).
    if (id?.startsWith("workspace:")) {
      this.pick(SvalMenu.dataOf(event.target), event.shiftKey);
      return;
    }
    const workspace = event.target.closest("menu[data-workspace-id]")?.dataset
      .workspaceId;
    if (id && workspace) {
      this.#runWorkspaceCommand(id, workspace);
    }
  }

  /**
   * A press released on a workspace entry that is a `menu`
   * (`fill`): the switch, or with Shift the new window.
   *
   * @param {MouseEvent} event `mouseup` in a list of Workspaces.
   */
  #onSwitcherMouseUp(event) {
    if (event.button !== 0) {
      return;
    }
    const audio = event.target.closest?.(".sval-switcher-audio");
    if (audio) {
      const entry = audio.closest("menu[data-workspace-id]");
      lazy.SvalFirefox.actOnMedia(
        this.workspaceTabs(entry.dataset.workspaceId)
      );
      return;
    }
    // A press on the caret opens the entry's submenu, and its release
    // stays in the menu.
    if (this.#pointer?.onCaret) {
      return;
    }
    // A release inside an entry's submenu is that item's own `command`.
    // An app's menu of agent workspaces holds entries of its own.
    const list = event.currentTarget;
    const popup = event.target.closest?.("menupopup");
    if (popup !== list && !popup?.classList.contains("sval-agent-app-popup")) {
      return;
    }
    const el = event.target.closest("menu[data-workspace-id]");
    if (!el) {
      return;
    }
    list.hidePopup();
    this.pick(el.dataset.workspaceId, event.shiftKey);
  }

  /**
   * Enter on a workspace entry that is a `menu` (`fill`).
   * Gecko's popup manager takes a menu's keys in the capture phase at the
   * document (`nsXULPopupManager::UpdateKeyboardListeners`), so this listens
   * at the window, ahead of it. An entry whose submenu has an active item
   * leaves Enter to that item.
   *
   * @param {KeyboardEvent} event `keydown` at the window.
   */
  #onSwitcherMenuKeyDown(event) {
    const menu = this.#openList();
    if (menu?.state === "open") {
      menu.setAttribute("sval-keys", "");
      // The keyboard opens an entry's submenu wherever the pointer is.
      this.#pointer = null;
    }
    if (event.key !== "Enter" || menu?.state !== "open") {
      return;
    }
    // A popup has no `activeChild` of its own (`XULMenuElement` is a
    // `menu`'s), and Gecko marks its active item `_moz-menuactive`.
    // The innermost active entry: an agent workspace's is inside its app's
    // menu, under the app's own active entry.
    const el = [
      ...menu.querySelectorAll("menu[_moz-menuactive][data-workspace-id]"),
    ].at(-1);
    if (!el || el.activeChild) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    menu.hidePopup();
    this.pick(el.dataset.workspaceId, event.shiftKey);
  }

  /**
   * Goes to a workspace chosen in the switcher, or opens it in a window of
   * its own.
   *
   * @param {string} id
   * @param {boolean} inNewWindow
   * @param {{step: number}} [swipe] The swipe that made the switch
   *   (`SvalWindowWorkspace.switchTo`).
   * @returns {Promise<void>} settled once the switch has run.
   */
  pick(id, inNewWindow, swipe) {
    if (this.#view.inMemory) {
      return Promise.resolve();
    }
    if (inNewWindow) {
      this.openInNewWindow(id);
      return Promise.resolve();
    }
    // Caught here rather than left to float: this is an event handler, so
    // there is nobody above it to reject to, and a switch that fails silently
    // would leave the panel drawing one workspace while the window believed
    // it was in another.
    return this.#view.workspace.switchTo(id, swipe).then(
      () => {},
      err => {
        lazy.SvalLog.error(
          `switching workspace failed: ${lazy.describeError(err)}`
        );
      }
    );
  }

  /**
   * A wheel over the panel. A sideways scroll moves the window one place
   * along the switcher's list (`#stepWorkspace`), once per swipe, as
   * `SvalPanelModel.wheelTurn` reads one: the travel adds up to
   * {@link SWIPE_THRESHOLD_PX}, and the rest of the swipe, its momentum
   * included, does nothing more.
   *
   * A positive `deltaX` goes to the next workspace. Firefox's page swipe
   * reads the same sign as `browser.gesture.swipe.right`, Forward
   * (`nsIWidget::SendMayStartSwipe`), and the tree's rows go down for a
   * positive `deltaY`. The page swipe reads the same delta, so a gesture
   * that goes Forward over a page goes to the next workspace over the
   * panel, whichever way the system's scroll direction setting turns it.
   *
   * Where Shift turns a wheel sideways (`mousewheel.with_shift.action` 4,
   * `WheelDeltaHorizontalizer`), the event keeps its vertical delta and
   * only its default action scrolls sideways, so the delta is turned here
   * too. macOS turns Shift with a one-axis wheel sideways itself, and
   * the event arrives with a `deltaX`.
   *
   * **Each gesture is locked to one axis**, so a swipe that drifts upright
   * still moves the window and a scroll that drifts sideways still only
   * scrolls. The first {@link SWIPE_DEAD_ZONE_PX} of travel decide it: a
   * gesture locked sideways holds the tree still with `preventDefault`,
   * and one locked upright scrolls it and moves no workspace. Gecko's own
   * lock (`apz.axis_lock.mode`) picks the dominant axis event by event,
   * which lets a diagonal swipe scroll the tree on its upright events.
   *
   * The listener is not passive, so APZ waits for it before scrolling the
   * tree, and it does no more than add up deltas. APZ takes the first
   * wheel event of a gesture's input block as its answer for the whole
   * block (`CancelableBlockState::SetContentResponse`), so on that event a
   * gesture that starts sideways holds the tree still, before its lock is
   * read. One that goes on upright then leaves the tree where it was until
   * the next gesture. Firefox's swipe gesture listens on `gBrowser.tabbox`
   * alone (`gGestureSupport.init`), which the panel is a sibling of, and
   * the tree never scrolls sideways (`sval-panel.css`).
   *
   * @param {WheelEvent} event
   */
  #onPanelWheel(event) {
    if (
      event.ctrlKey ||
      event.altKey ||
      event.metaKey ||
      !Services.prefs.getBoolPref(lazy.SWIPE_WORKSPACES_PREF)
    ) {
      return;
    }
    const perUnit =
      event.deltaMode === event.DOM_DELTA_PIXEL ? 1 : SWIPE_THRESHOLD_PX;
    let dx = event.deltaX * perUnit;
    let dy = event.deltaY * perUnit;
    if (
      event.shiftKey &&
      Services.prefs.getIntPref("mousewheel.with_shift.action", 0) === 4
    ) {
      [dx, dy] = [dy, dx];
    }
    const at = event.timeStamp;
    let swipe = this.#swipe;
    if (
      !swipe ||
      event.isGestureStart ||
      // A drag waiting for its fingers to let go keeps its gesture
      // through their pauses (`#drag`).
      (at - swipe.at > SWIPE_REST_MS && (swipe.done || !swipe.dragging))
    ) {
      this.#letGo(swipe);
      swipe = this.#swipe = {
        at,
        axis: null,
        held: Math.abs(dx) > Math.abs(dy),
        travelX: 0,
        travelY: 0,
        before: 0,
        turn: null,
        travel: 0,
        dragging: false,
        done: false,
      };
    }
    swipe.at = at;
    let delta = dx;
    if (swipe.axis === null) {
      swipe.travelX += Math.abs(dx);
      swipe.travelY += Math.abs(dy);
      swipe.before += dx;
      if (Math.max(swipe.travelX, swipe.travelY) >= SWIPE_DEAD_ZONE_PX) {
        swipe.axis = swipe.travelX > swipe.travelY ? "x" : "y";
      }
      if (swipe.held || swipe.axis === "x") {
        event.preventDefault();
      }
      if (swipe.axis !== "x") {
        return;
      }
      // The travel that decided the lock counts toward the move.
      delta = swipe.before;
    } else {
      if (swipe.axis !== "x") {
        return;
      }
      event.preventDefault();
    }
    if (event.deltaMode === event.DOM_DELTA_PIXEL) {
      this.#drag(swipe, delta, event.isMomentum);
      return;
    }
    const { gesture, step } = SvalPanelModel.wheelTurn(
      swipe.turn,
      {
        at,
        delta,
        momentum: event.isMomentum,
        start: event.isGestureStart,
      },
      { restMs: SWIPE_REST_MS, stepPx: SWIPE_THRESHOLD_PX }
    );
    swipe.turn = gesture;
    if (step) {
      this.#stepWorkspace(step);
    }
  }

  /**
   * A trackpad's sideways swipe over the panel, once it is locked sideways:
   * the tab list moves with the fingers, and the switch is decided as they
   * let go ({@link #letGo}), never before. They let go as the momentum of a
   * flick starts, which macOS sends within a frame of the lift, as the
   * window says they lifted ({@link #onLift}), or after a rest of
   * {@link SWIPE_LIFT_MS} where nothing marks it. The rest of a decided
   * swipe, its momentum included, moves nothing.
   *
   * @param {object} swipe The gesture, as {@link #onPanelWheel} keeps it.
   * @param {number} delta This event's sideways travel, in CSS pixels.
   * @param {boolean} momentum Whether this event is momentum.
   */
  #drag(swipe, delta, momentum) {
    if (swipe.done) {
      return;
    }
    // A swipe that starts while a switch's slide or a let-go page's way
    // back is still under way would draw a page over the one moving: it
    // moves nothing, and the next swipe does.
    if (!swipe.dragging && this.#view.slide.settling) {
      swipe.done = true;
      return;
    }
    if (momentum) {
      this.#letGo(swipe, Math.sign(delta));
      return;
    }
    swipe.travel += delta;
    swipe.dragging = true;
    swipe.movedAt = this.#window.performance.now();
    swipe.moved = delta;
    this.#follow(swipe.travel);
    this.#awaitLift(swipe);
  }

  /**
   * The touchpad's fingers lifted: lets go of this window's drag, flicked
   * where they were still moving.
   */
  #onLift() {
    const swipe = this.#swipe;
    if (!swipe?.dragging || swipe.done) {
      return;
    }
    const flicked =
      Math.abs(swipe.moved) >= FLICK_PX &&
      this.#window.performance.now() - swipe.movedAt <= FLICK_MS;
    this.#letGo(swipe, flicked ? Math.sign(swipe.moved) : 0);
  }

  /**
   * Lets go of a drag once its fingers have rested {@link SWIPE_LIFT_MS}.
   * A rest is read from when the panel last heard them, a frame after the
   * timer runs: a frame the window spends drawing, as when it takes on the
   * next workspace's look half way across (`SvalPanelSlide.drag`),
   * holds their events back, and the timer would run before them and let
   * go of fingers still moving.
   *
   * @param {object} swipe The gesture, as {@link #onPanelWheel} keeps it.
   * @param {number} [wait] How long until the rest is read, in ms.
   */
  #awaitLift(swipe, wait = SWIPE_LIFT_MS) {
    this.#window.clearTimeout(swipe.lift);
    swipe.lift = this.#window.setTimeout(() => {
      const read = () => {
        if (swipe.done) {
          return;
        }
        const rested = this.#window.performance.now() - swipe.movedAt;
        if (rested >= SWIPE_LIFT_MS) {
          this.#letGo(swipe);
        } else {
          this.#awaitLift(swipe, SWIPE_LIFT_MS - rested);
        }
      };
      // A hidden window draws no frame, and takes no fingers either.
      if (this.#window.document.hidden) {
        read();
      } else {
        this.#window.requestAnimationFrame(read);
      }
    }, wait);
  }

  /**
   * Moves the panel's page with a swipe's fingers, as far as they go, up to
   * the panel's width. A positive `deltaX` goes to the next workspace, which
   * comes in from the end, so the page moves toward the start.
   *
   * @param {number} travel The fingers' travel, signed as `deltaX`.
   */
  #follow(travel) {
    const width = this.#view.els.root.offsetWidth;
    const offset = -Math.max(-width, Math.min(width, travel));
    // The panel's page moves, and the workspace the swipe would go to
    // comes in beside it.
    this.#view.slide.drag(
      this.#neighbour(Math.sign(travel))?.id ?? null,
      this.#window.document.dir === "rtl" ? -offset : offset
    );
  }

  /**
   * The user's own workspace `steps` places along the switcher's list from
   * the one this window shows, wrapping from either end to the other, or
   * null where that is the one it shows. A workspace has one window (spec
   * §10.7), so the places leave out those other windows show.
   *
   * @param {number} steps Positive for the next, negative for the previous.
   * @returns {?object} a `list` entry.
   */
  #neighbour(steps) {
    const items = this.list().filter(
      item =>
        SvalWorkspaceEntries.usersOwn(item) && (item.current || !item.elsewhere)
    );
    const here = items.findIndex(item => item.current);
    if (here === -1) {
      return null;
    }
    const count = items.length;
    const next = items[(((here + steps) % count) + count) % count];
    return next.current ? null : next;
  }

  /**
   * Ends a swipe's drag as its fingers let go: switches the way they went
   * when `SvalPanelModel.swipeSwitch` says so, the slide going on from
   * where they left the page, and otherwise puts the page back where it
   * rests (`SvalPanelSlide.letGo`).
   *
   * @param {?object} swipe The gesture, as {@link #onPanelWheel} keeps it.
   * @param {number} [flick] The sign of the travel the fingers lifted with
   *   into momentum, or 0.
   */
  #letGo(swipe, flick = 0) {
    if (!swipe || swipe.done) {
      return;
    }
    swipe.done = true;
    this.#window.clearTimeout(swipe.lift);
    if (!swipe.dragging) {
      return;
    }
    const step = SvalPanelModel.swipeSwitch(
      swipe.travel,
      this.#view.els.root.offsetWidth,
      flick
    );
    if (step && this.#stepWorkspace(step, true)) {
      return;
    }
    this.#view.slide.letGo(
      !this.#window.matchMedia("(prefers-reduced-motion: reduce)").matches
    );
  }

  /**
   * Moves the window `step` places along the switcher's list of the user's
   * own workspaces, through the switcher's own switch, wrapping from either
   * end to the other. The devices' and the agents' workspaces are lists of
   * their own in the switcher (`list`), and one an agent
   * controls lays its overlay
   * over the whole window, panel included (`SvalAgentMarking`), so a swipe
   * into it could not swipe back out.
   *
   * @param {number} step 1 for the next workspace, -1 for the previous.
   * @param {boolean} [dragged] Whether a swipe's fingers dragged the page,
   *   which then slides on from where they let go of it
   *   (`SvalPanelSlide.release`).
   * @returns {boolean} whether the window goes to another workspace.
   */
  #stepWorkspace(step, dragged = false) {
    const next = this.#neighbour(step);
    if (!next) {
      return false;
    }
    if (dragged) {
      this.#view.slide.release(next.id);
    }
    this.pick(next.id, false, { step }).then(() => this.#view.slide.done());
    return true;
  }

  /** Whether {@link step} has another workspace to go to. */
  get canStep() {
    return !!this.#neighbour(1);
  }

  /**
   * Moves the window one place for the next or previous Workspace command:
   * its key, its menu bar item or its row in the Launcher. Presses made while a switch runs add up, and one switch
   * then goes to where they lead: a switch takes as long as its slide, and
   * a held key repeats far faster.
   *
   * @param {number} step 1 for the next workspace, -1 for the previous.
   */
  step(step) {
    this.#steps += step;
    if (!this.#stepping) {
      this.#stepping = true;
      this.#takeSteps().finally(() => {
        this.#stepping = false;
      });
    }
  }

  async #takeSteps() {
    await this.#view.workspace.switchesSettled();
    while (this.#steps) {
      const steps = this.#steps;
      this.#steps = 0;
      const next = this.#neighbour(steps);
      if (next) {
        await this.pick(next.id, false, { step: Math.sign(steps) });
      }
    }
  }

  /**
   * The user's own workspaces in the switcher's order, the one order the
   * switcher, a swipe and the Launcher list them in.
   *
   * @returns {string[]}
   */
  #workspaceOrder() {
    return this.list()
      .filter(item => SvalWorkspaceEntries.usersOwn(item))
      .map(item => item.id);
  }

  /**
   * Moves workspace `id` to `side` of workspace `target` in that order,
   * as one placement change to the document, which syncs as any move
   * does (`SvalPanelModel.moveWorkspaceOp`).
   *
   * @param {string} id
   * @param {string} target
   * @param {string} side `"before"` or `"after"`.
   * @returns {Promise<void>}
   */
  #moveWorkspace(id, target, side) {
    const op = this.#view.inMemory
      ? null
      : SvalPanelModel.moveWorkspaceOp(
          this.#workspaceOrder(),
          id,
          target,
          side
        );
    if (!op) {
      return Promise.resolve();
    }
    return this.#view.guard("moving a workspace", async () => {
      await this.#view.engine.mutate(op);
      await this.#view.refresh();
    });
  }

  /**
   * Drag and drop in the switcher's menu or along the strip, which
   * reorders the user's workspaces as the Favorites menu reorders favorites
   * (`SvalFavoritesView`), with its drop side and its drop line.
   *
   * @param {DragEvent} event On the menu or the strip's tablist.
   */
  onDrag(event) {
    const list = event.currentTarget;
    switch (event.type) {
      case "dragstart": {
        const el = event.target.closest?.("[data-workspace-id]");
        if (el?.getAttribute("draggable") !== "true") {
          return;
        }
        event.dataTransfer.mozSetDataAt(
          WORKSPACE_DRAG_TYPE,
          el.dataset.workspaceId,
          0
        );
        event.dataTransfer.effectAllowed = "move";
        event.stopPropagation();
        break;
      }
      case "dragover": {
        event.stopPropagation();
        this.#view.strip.scrollForDrag(event);
        const point = this.#workspaceDropPoint(event);
        this.#showWorkspaceDrop(point?.el ?? null, point?.side);
        if (point) {
          event.preventDefault();
          event.dataTransfer.dropEffect = "move";
        }
        break;
      }
      case "dragleave":
        if (!event.relatedTarget || !list.contains(event.relatedTarget)) {
          this.#showWorkspaceDrop(null);
        }
        break;
      case "drop": {
        event.stopPropagation();
        const point = this.#workspaceDropPoint(event);
        this.#showWorkspaceDrop(null);
        if (!point) {
          return;
        }
        event.preventDefault();
        this.#moveWorkspace(
          event.dataTransfer.mozGetDataAt(WORKSPACE_DRAG_TYPE, 0),
          point.el.dataset.workspaceId,
          point.side
        );
        break;
      }
      case "dragend":
        this.#showWorkspaceDrop(null);
        if (list !== this.#view.els.switcherMenu) {
          this.#view.strip.release();
        }
        break;
    }
  }

  /**
   * Where a drop at `event` puts the dragged workspace: the entry under
   * the pointer and the side of it by Favorites' rule
   * (`SvalFavoritesView.dropSide`), along the row on the strip. Null for
   * anything but a workspace entry of the user's being dragged over one.
   *
   * @param {DragEvent} event
   * @returns {?{el: Element, side: string}}
   */
  #workspaceDropPoint(event) {
    if (!event.dataTransfer?.types.includes(WORKSPACE_DRAG_TYPE)) {
      return null;
    }
    const el = event.target.closest?.("[data-workspace-id]");
    const onStrip = el?.classList.contains("sval-strip-item");
    // The strip's row is split by halves along it, the column's as the
    // menu's rows are.
    const alongRow =
      onStrip && this.#view.els.strip.dataset.layout !== "column";
    if (
      (el?.parentNode !== this.#view.els.switcherMenu && !onStrip) ||
      el.getAttribute("draggable") !== "true"
    ) {
      return null;
    }
    return {
      el,
      side: lazy.dropSide(el, event.clientY, alongRow ? event.clientX : null),
    };
  }

  /**
   * Draws the drop line on `el`'s `side`, with the Favorites menu's own
   * line (`SvalFavoritesView.showDropLine`).
   *
   * @param {?Element} el
   * @param {string} [side]
   */
  #showWorkspaceDrop(el, side) {
    this.#dropOn = lazy.showDropLine(this.#dropOn, el, side);
  }

  /**
   * Tears a workspace off into its own window (spec §10.7): a browser window
   * whose current workspace is `id`.
   *
   * **A workspace has one window.** The switcher offers only workspaces no
   * window shows, and a request for one that a window does show, this one
   * included, brings that window forward and opens nothing. This window does
   * not move, no node moves, no tab is released and nothing is deleted: the
   * new window materialises the workspace's tabs for itself, matching by the
   * node id each tab carries.
   *
   * **The workspace reaches the new window as a hand-off it consumes at
   * startup**, and the new window then records it under the same
   * `CURRENT_WORKSPACE_KEY` a restart reads, so there is one answer to "which
   * workspace does this window show" rather than a second mechanism for a
   * torn-off one, and nothing in the new window's panel needs to know it was
   * torn off. `SvalPanelModel.handWorkspaceTo` carries why it cannot simply be
   * written onto the new window from here.
   *
   * `OpenBrowserWindow` returns before the new window has run any of its own
   * startup: `nsWindowWatcher::OpenWindow` is synchronous, but `SvalPanel.init`
   * runs only once the window's delayed startup has finished
   * (`SvalWindow.delayedStartup`), which waits for its first paint, so the
   * hand-off is in place before anything reads it.
   *
   * @param {string} id A workspace id.
   * @returns {DOMWindow|null} the new window, or null if `id` is not a
   *   workspace this document holds or a window already shows it.
   */
  openInNewWindow(id) {
    if (this.#view.inMemory) {
      return null;
    }
    const { handWorkspaceTo } = SvalPanelModel;
    const { WORKSPACE } = SvalTree;
    if (this.#view.nodes[id]?.kind !== WORKSPACE) {
      // A workspace another device deleted between the menu being built and an
      // entry being pressed. The redraw takes the entry away, which is the
      // answer (spec §10.7).
      this.#view.render();
      return null;
    }
    if (id === this.#view.workspace.id) {
      this.#window.focus();
      return null;
    }
    const shownBy = this.#view.workspace.shownElsewhere().get(id);
    if (shownBy) {
      shownBy.focus();
      return null;
    }

    // A Workspace shows in a normal window, whatever New Window opens.
    const opened = this.#window.OpenBrowserWindow({ private: false });
    handWorkspaceTo(opened, id);
    return opened;
  }

  /**
   * Builds the menu a right-click on the switcher opens: the commands that act
   * on the workspace this window shows, or on the switcher entry it was
   * right-clicked on.
   *
   * The workspace is not a row (spec §10.7), so it has no row menu to
   * right-click; the switcher button is what names it, and so is where its
   * context menu is. A left-click on the same button opens the list of
   * workspaces to go to, which is a different question.
   *
   * Fixed items, built once, like the row menu: the entries do not depend on
   * how many workspaces there are.
   *
   * @returns {Element} the `menupopup`.
   */
  buildWorkspaceMenu() {
    this.#workspaceMenu = SvalMenu.create(this.#window.document, {
      name: "sval-workspace-context-menu",
      items: [
        // First, so a new Workspace is one right-click and one choice away
        // wherever a Workspace is shown.
        { id: "newWorkspace", label: text("panel-workspace-new") },
        "separator",
        // A Workspace no window shows can have one of its own, as the
        // switcher menu's entries offer; `#onWorkspaceMenuShowing` shows it
        // on the strip.
        {
          id: "openWorkspace",
          label: text("panel-workspace-open-in-new-window"),
        },
        "separator",
        ...this.#workspaceCommandItems(),
        ...this.#stripNamesItems(),
      ],
      onShowing: () => this.#onWorkspaceMenuShowing(),
      onCommand: (id, names) => this.#onWorkspaceMenuCommand(id, names),
    });
    return this.#workspaceMenu.popup;
  }

  /** The workspace menu, as `SvalMenu.create` gave it. */
  get workspaceMenu() {
    return this.#workspaceMenu;
  }

  /**
   * The strip's names controls, which the Workspace menu shows under its
   * commands when it opens on the strip (`#syncStripNamesItems`).
   * Each sets what Settings › Appearance sets, "The strip shows"
   * (`SvalPanelModel.STRIP_NAMES_PREF`), the value its data.
   *
   * @returns {Array<object|string>}
   */
  #stripNamesItems() {
    return [
      "separator",
      {
        id: "stripNamesAll",
        label: text("panel-strip-names-all"),
        data: "all",
      },
      {
        id: "stripNamesNone",
        label: text("panel-strip-names-none"),
        data: "none",
      },
      {
        id: "stripNamesMenu",
        label: text("panel-strip-names-show"),
        items: [
          {
            id: "stripNamesShowAll",
            label: text("panel-strip-names-show-all"),
            data: "all",
          },
          {
            id: "stripNamesShowCurrent",
            label: text("panel-strip-names-show-current"),
            data: "current",
          },
        ],
      },
    ];
  }

  /**
   * Shows the names controls that change what the strip shows now, and
   * only on the strip: names on every Workspace can be hidden; only the
   * current name can be shown on every Workspace or hidden; with none, the
   * submenu offers both ways to show them.
   *
   * @param {boolean} onStrip
   */
  #syncStripNamesItems(onStrip) {
    const names = this.#view.strip.names();
    const item = id => this.#workspaceMenu.item(id);
    item("stripNamesAll").hidden = !onStrip || names !== "current";
    item("stripNamesNone").hidden = !onStrip || names === "none";
    item("stripNamesMenu").hidden = !onStrip || names !== "none";
  }

  /**
   * The entries that act on one workspace, as the workspace menu and each
   * switcher entry's submenu list them. `#syncWorkspaceCommands` shows
   * the ones that apply.
   *
   * @returns {Array<object|string>}
   */
  #workspaceCommandItems() {
    return [
      // Labelled, and shown only for this device's agents, by
      // `#syncWorkspaceCommands`.
      { id: "stopAgent", label: text("panel-workspace-stop-agent") },
      // Labelled with the agent's name, and shown with Stop, by
      // `#syncWorkspaceCommands`.
      {
        id: "agentPermissions",
        label: text("panel-workspace-permissions"),
      },
      "separator",
      // Labelled, and hidden while nothing plays, by
      // `#syncWorkspaceCommands`.
      { id: "media", label: text("panel-media-pause") },
      "separator",
      { id: "edit", label: text("panel-workspace-edit") },
      { id: "isolateWorkspace", label: text("panel-workspace-isolate") },
      { id: "shareWorkspace", label: text("panel-workspace-share") },
      "separator",
      { id: "deleteWorkspace", label: text("panel-workspace-delete") },
    ];
  }

  /**
   * Shows the entries of `#workspaceCommandItems` that apply to
   * workspace `id`. "Delete workspace" is offered only where there is one to
   * delete: never in a private window, and never for the last workspace.
   *
   * @param {Element} popup The `menupopup` holding them.
   * @param {string} id A workspace id.
   */
  #syncWorkspaceCommands(popup, id) {
    const command = name =>
      popup.querySelector(`:scope > [${MENU_ID_ATTR}="${name}"]`);
    // A window's one temporary workspace on a tree in memory is not the
    // user's to delete (`SvalPanelModel.contextMenuItems`).
    const remove = command("deleteWorkspace");
    remove.hidden = !!this.#view.inMemory;
    // The last workspace stays: a window always shows one (spec §5.4).
    remove.toggleAttribute(
      "disabled",
      SvalTree.workspaceIds(this.#view.nodes).length < 2
    );
    // A private window's workspace already has a jar of its own, and goes
    // with the window.
    const isolated = lazy.SvalWorkspaceJar.isIsolated(this.#view.nodes, id);
    command("isolateWorkspace").hidden = !!this.#view.inMemory || isolated;
    command("shareWorkspace").hidden = !!this.#view.inMemory || !isolated;
    // A Stop holds where its agent's session runs, so only an agent this
    // device paired is offered one (`SvalAgentControl.stopWorkspace`).
    const stop = command("stopAgent");
    const agent = lazy.SvalAgents.store?.agentOfWorkspace(id);
    stop.hidden = !agent;
    const permissions = command("agentPermissions");
    permissions.hidden = !agent;
    if (agent) {
      permissions.setAttribute(
        "label",
        text("panel-workspace-agent-permissions", { agent: agent.label })
      );
    }
    stop.setAttribute(
      "label",
      text(
        this.#view.settings.isAgentStopped(id)
          ? "panel-workspace-resume-agent"
          : "panel-workspace-stop-agent"
      )
    );
    const media = command("media");
    const action = this.workspaceMedia(id);
    media.hidden = !action;
    media.setAttribute("label", this.#view.mediaLabel(action));
    tidySeparators(popup);
  }

  /**
   * Every tab of workspace `id` in any window, the pages its pins show
   * included, as the switcher's media button stands for them (spec §10.7).
   *
   * @param {string} id A workspace id.
   * @returns {object[]} Firefox tabs.
   */
  workspaceTabs(id) {
    const { descendantIds } = SvalTree;
    return [
      ...this.#view.tabsOfNodes(descendantIds(this.#view.nodes, id)),
      ...(this.#view.pins?.pagesOf(id) ?? []),
    ];
  }

  /**
   * @param {string} id A workspace id.
   * @returns {?string} what its menu offers (`SvalFirefox.mediaActionOf`).
   */
  workspaceMedia(id) {
    return lazy.SvalFirefox.mediaActionOf(this.workspaceTabs(id));
  }

  /**
   * @param {string} id A workspace id.
   * @returns {?string} what its media button offers
   *   (`SvalFirefox.soundActionOf`).
   */
  workspaceSound(id) {
    return lazy.SvalFirefox.soundActionOf(this.workspaceTabs(id));
  }

  /**
   * Opens the workspace menu, for the workspace this window shows or a
   * switcher entry's. Nothing opens when the document holds no workspace,
   * because every entry acts on one.
   *
   * @param {MouseEvent} [event] The `contextmenu` on the switcher or an
   *   entry; none for the context-menu key or Shift+F10 there.
   * @param {string} [id] The workspace it acts on.
   * @param {Element} [anchor] What a key opened it on.
   * @param {boolean} [onStrip] Whether it opened on the strip, which adds
   *   the names controls (`#stripNamesItems`).
   */
  openWorkspaceMenu(
    event,
    id = this.#view.workspace.id,
    anchor = this.#view.els.switcher,
    onStrip = false
  ) {
    if (!id) {
      return;
    }
    this.#menuWorkspace = id;
    this.#menuOnStrip = onStrip;
    this.#workspaceMenu.openAt(event, anchor);
  }

  /**
   * The context-menu key and Shift+F10 on the switcher open the workspace
   * menu, for the reason `keyCommand` gives for a row.
   *
   * @param {KeyboardEvent} event `keydown` on the switcher.
   */
  #onSwitcherKeyDown(event) {
    if (SvalPanelModel.keyCommand(event, {}) !== "contextMenu") {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    this.openWorkspaceMenu();
  }

  /**
   * Shows the workspace menu's entries for the workspace it opened on
   * (`openWorkspaceMenu`).
   */
  #onWorkspaceMenuShowing() {
    const menu = this.#view.els.workspaceMenu;
    const id = this.#menuWorkspace;
    this.#syncWorkspaceCommands(menu, id);
    const item = SvalPanelModel.switcherItemOf(
      this.#view.nodes,
      id,
      this.#view.workspace.id
    );
    // A window's tree in memory holds its one temporary Workspace, as the
    // switcher's own New Workspace… refuses (`#onSwitcherCommand`).
    this.#workspaceMenu.item("newWorkspace").hidden = !!this.#view.inMemory;
    // A Workspace has one window (spec §10.7). The switcher's menu offers
    // a new one in each entry's submenu, and the strip here.
    this.#workspaceMenu.item("openWorkspace").hidden =
      !this.#menuOnStrip ||
      !!this.#view.inMemory ||
      !item ||
      item.current ||
      this.#view.workspace.shownElsewhere().has(id);
    // The column shows no names whatever the choice, so it offers no names
    // controls.
    this.#syncStripNamesItems(
      this.#menuOnStrip && this.#view.els.strip.dataset.layout !== "column"
    );
  }

  /**
   * @param {string} id The workspace menu's item chosen.
   * @param {string} [names] What a names control sets the strip to show.
   */
  #onWorkspaceMenuCommand(id, names) {
    if (id.startsWith("stripNames")) {
      Services.prefs.setStringPref(SvalPanelModel.STRIP_NAMES_PREF, names);
      return;
    }
    if (id === "newWorkspace") {
      this.#view.run("addWorkspace", null);
      return;
    }
    if (!this.#menuWorkspace) {
      return;
    }
    if (id === "openWorkspace") {
      this.openInNewWindow(this.#menuWorkspace);
      return;
    }
    this.#runWorkspaceCommand(id, this.#menuWorkspace);
  }

  /**
   * Runs one of `#workspaceCommandItems` through `run`, closing the
   * open list of Workspaces first, since each opens a dialog. Each command
   * reads only the id from its row, and the workspace is not one.
   *
   * @param {string} command
   * @param {string} id A workspace id.
   */
  #runWorkspaceCommand(command, id) {
    if (command === "media") {
      lazy.SvalFirefox.actOnMedia(this.workspaceTabs(id));
      return;
    }
    if (command === "agentPermissions") {
      const agent = lazy.SvalAgents.store?.agentOfWorkspace(id);
      if (agent) {
        this.#openList()?.hidePopup();
        this.#window.openPreferences(
          `agents-agent?${new URLSearchParams({ id: agent.agentId })}`
        );
      }
      return;
    }
    if (command === "stopAgent") {
      lazy.SvalAgentControl.stopWorkspace(
        id,
        !this.#view.settings.isAgentStopped(id)
      );
      return;
    }
    if (
      command !== "edit" &&
      command !== "deleteWorkspace" &&
      command !== "isolateWorkspace" &&
      command !== "shareWorkspace"
    ) {
      return;
    }
    this.#openList()?.hidePopup();
    this.#view.run(command, { id });
  }

  /**
   * "Move to workspace": every workspace of the user's but this window's,
   * then "New workspace…" (import spec §6), then the devices' workspaces
   * and the agents' after a caption each, the agents'
   * grouped by app (`agentApps`). A row moved into an agent's workspace is
   * handed to the agent, once the user has agreed (`moveToWorkspace`), so
   * those entries never mix with the user's. Each is `moveWorkspace:` and
   * its id, the id its data, and New Workspace's data is empty.
   *
   * The row menu's entries also fill the menu bar's Tab menu
   * (`SvalPanelRowMenu.barItems`), so the caption is the one the menu bar's
   * Workspaces menu draws (`agentsMenuCaption`).
   *
   * @param {string[]} ids The rows the menu is for.
   * @returns {Array<object|string>} the submenu's items.
   */
  moveToWorkspaceItems(ids) {
    const others = this.list().filter(
      item => !item.current && !ids.includes(item.id)
    );
    const entry = item => ({
      id: `moveWorkspace:${item.id}`,
      data: item.id,
      attributes: {},
    });
    const items = [];
    for (const item of others.filter(i => SvalWorkspaceEntries.usersOwn(i))) {
      const el = entry(item);
      SvalWorkspaceEntries.labelWorkspaceEntry(el, item);
      items.push(el);
    }
    items.push(
      "separator",
      SvalWorkspaceEntries.labelMenuEntry(
        { id: "moveWorkspace:", data: "" },
        text("panel-workspace-new")
      )
    );
    const devices = others.filter(item => item.device);
    if (devices.length) {
      items.push(...SvalWorkspaceEntries.devicesCaption({ native: true }));
    }
    for (const item of devices) {
      const el = entry(item);
      SvalWorkspaceEntries.labelWorkspaceEntry(el, item);
      SvalWorkspaceEntries.markWorkspaceItem(el, item, this.#view.nodes);
      items.push(el);
    }
    const agents = others.filter(item => item.agent);
    if (agents.length) {
      items.push(
        ...SvalWorkspaceEntries.agentsMenuCaption(),
        ...SvalWorkspaceEntries.agentApps(agents, item => {
          const el = entry(item);
          el.attributes["data-agent"] = "true";
          SvalWorkspaceEntries.labelAgentEntry(el, item);
          return el;
        })
      );
    }
    return items;
  }

  /**
   * The page menu's Open Link in Workspace › (`SvalIsolatedTabs`): every
   * Workspace of the user's, this window's included, each with its isolated
   * mark (`markIsolatedItem`), its id as its data. A device's and an
   * agent's Workspace take no link: a link from another app passes them
   * over too (`SvalPeek.openInFirstWorkspace`).
   *
   * @returns {Array<object>}
   */
  openLinkItems() {
    return this.list()
      .filter(item => SvalWorkspaceEntries.usersOwn(item))
      .map(item => {
        const el = {
          id: `openLinkWorkspace:${item.id}`,
          data: item.id,
          attributes: {},
        };
        SvalWorkspaceEntries.labelWorkspaceEntry(el, item);
        SvalWorkspaceEntries.markIsolatedItem(el, item, this.#view.nodes, {
          asImage: true,
        });
        return el;
      });
  }

  /**
   * Fills the menu bar's Workspaces menu (`SvalMenuBar`): its own items,
   * then every workspace the switcher lists, this window's checked, each
   * `workspace:` and its id, then the workspace menu's commands on this
   * window's workspace.
   *
   * A native menu bar draws no submenu style, so the devices' workspaces
   * follow `devicesCaption`'s caption, and the agents'
   * `agentsMenuCaption`'s, grouped by app (`agentApps`). Each entry wears
   * its mark (`markWorkspaceItem`), or the user's emoji in its label.
   *
   * @param {Element} popup
   * @param {Array<object|string>} fixed The menu bar's own items, first.
   */
  fillMenuBar(popup, fixed) {
    if (!this.#view.built) {
      SvalMenu.fill(popup, fixed);
      return;
    }
    const entry = item => ({
      id: `workspace:${item.id}`,
      data: item.id,
      type: "checkbox",
      checked: item.current,
    });
    const items = this.list();
    const entries = [];
    for (const item of items.filter(i => SvalWorkspaceEntries.usersOwn(i))) {
      const el = entry(item);
      SvalWorkspaceEntries.labelWorkspaceEntry(el, item);
      entries.push(el);
    }
    const devices = items.filter(i => i.device);
    if (devices.length) {
      entries.push(...SvalWorkspaceEntries.devicesCaption({ native: true }));
    }
    for (const item of devices) {
      const el = entry(item);
      SvalWorkspaceEntries.labelWorkspaceEntry(el, item);
      SvalWorkspaceEntries.markWorkspaceItem(el, item, this.#view.nodes);
      entries.push(el);
    }
    const agents = items.filter(i => i.agent);
    if (agents.length) {
      entries.push(
        ...SvalWorkspaceEntries.agentsMenuCaption(),
        ...SvalWorkspaceEntries.agentApps(agents, item => {
          const el = entry(item);
          SvalWorkspaceEntries.labelAgentEntry(el, item);
          return el;
        })
      );
    }
    SvalMenu.fill(popup, [
      ...fixed,
      "separator",
      ...entries,
      "separator",
      ...this.#workspaceCommandItems(),
    ]);
    this.#syncWorkspaceCommands(popup, this.#view.workspace.id);
  }

  /**
   * @param {Event} event `command` in the menu bar's Workspaces menu.
   */
  runMenuBarCommand(event) {
    if (!this.#view.built) {
      return;
    }
    const id = event.target.getAttribute(MENU_ID_ATTR) ?? "";
    const workspace = id.startsWith("workspace:")
      ? SvalMenu.dataOf(event.target)
      : null;
    if (!workspace) {
      this.#runWorkspaceCommand(id, this.#view.workspace.id);
    } else if (workspace !== this.#view.workspace.id) {
      // The agent's window stays the agent's while it holds it, so the
      // workspace opens in a window of its own (`SvalAgentMarking`).
      this.pick(workspace, !!this.#view.agentMarking?.blocking);
    }
  }
}
