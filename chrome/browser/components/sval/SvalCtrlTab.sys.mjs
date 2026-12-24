/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Ctrl+Tab in order of use, one per browser window. This keeps the window's
 * tabs in the order the user used them and answers the keys while Ctrl is
 * held; `SvalTabSwitcher` draws the list.
 *
 * - **On with `browser.ctrlTab.sortByRecentlyUsed`** (Settings › Keyboard
 *   shortcuts), unless `browser.ctrlTab.disallowForScreenReaders` is set.
 *   While it is on, the tab box leaves Ctrl+Tab to this
 *   (`MozTabbox.handleCtrlTab`). While it is off, the tab box's Ctrl+Tab and
 *   Ctrl+Shift+Tab select the next and previous tab by place.
 * - **The order of use** holds the tabs the window shows, the selected one
 *   first. A tab opened goes second, and a tab shown again goes where its
 *   `lastAccessed` puts it.
 * - **A quick press flips back.** The switcher shows once Ctrl+Tab has been
 *   held for `QUICK_FLIP_MS`, and letting Ctrl go picks the card selected,
 *   the tab used before at first. A wheel or a swipe over the switcher
 *   latches it open (`SvalTabSwitcher.latched`), and Ctrl's release then
 *   picks nothing.
 * - **Ctrl+Shift+Tab selects the previous tab** while the switcher is
 *   closed. Sval has no tab strip to open a list of all tabs from.
 * - **While it shows,** Ctrl+Tab and Ctrl+Shift+Tab step through it, and so
 *   does Ctrl and the key above Tab (`Backquote`), backwards. Ctrl and the
 *   Close Tab key, or Ctrl+Delete, close the selected card. Ctrl and the
 *   Find or Select All key cancel, and every other key with Ctrl does
 *   nothing.
 *
 * Gecko does not treat the release of Ctrl as user input
 * (`CanTreatAsUserInput`), so a tab this selects is marked with
 * {@link SvalCtrlTab#selecting} for `SvalTabs`' idle-tab archive, which
 * counts it as the user's.
 */

import { SvalTabSwitcher } from "moz-src:///browser/components/sval/SvalTabSwitcher.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  KeyboardLockUtils: "resource://gre/modules/KeyboardLockUtils.sys.mjs",
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
});

const RECENT_PREF = "browser.ctrlTab.sortByRecentlyUsed";
const SCREEN_READER_PREF = "browser.ctrlTab.disallowForScreenReaders";

/** How long Ctrl+Tab is held before the switcher shows. */
const QUICK_FLIP_MS = 200;

/** The `<key>`s whose letters the switcher answers with Ctrl. */
const CLOSE_KEY = "key_close";
const FIND_KEY = "key_find";
const SELECT_ALL_KEY = "key_selectAll";

const TAB_EVENTS = [
  "TabOpen",
  "TabAttrModified",
  "TabSelect",
  "TabClose",
  "TabHide",
  "TabShow",
];

/** @type {WeakMap<Window, SvalCtrlTab>} */
const byWindow = new WeakMap();

/** One window's Ctrl+Tab, made at its delayed startup. */
export class SvalCtrlTab {
  #win;
  /** The window's shown tabs in order of use, or null while it is off. */
  #used = null;
  /** The quick flip's wait, until the switcher shows. */
  #timer = 0;
  /** Each key's letter, read from its `<key>` once and kept. */
  #letters = null;
  #selecting = false;

  /** The window's switcher, which draws the list. */
  view;

  /**
   * `browser-window-delayed-startup`: starts a window's Ctrl+Tab, after the
   * tab box has put its own key listener on the document, so the tab box
   * hears Ctrl+Tab first and records that it was used.
   *
   * @param {Window} win A browser window.
   */
  static start(win) {
    const ctrlTab = new SvalCtrlTab(win);
    byWindow.set(win, ctrlTab);
    ctrlTab.#readPrefs();
    Services.prefs.addObserver(RECENT_PREF, ctrlTab);
    win.addEventListener(
      "unload",
      () => Services.prefs.removeObserver(RECENT_PREF, ctrlTab),
      { once: true }
    );
  }

  /**
   * @param {Window} win A browser window.
   * @returns {?SvalCtrlTab} the window's Ctrl+Tab, once it has started.
   */
  static of(win) {
    return byWindow.get(win) ?? null;
  }

  /**
   * @param {Window} win A browser window.
   */
  constructor(win) {
    this.#win = win;
    this.view = new SvalTabSwitcher(win, this);
  }

  /** Whether Ctrl+Tab goes in order of use. */
  get inOrderOfUse() {
    return !!this.#used;
  }

  /**
   * Whether the switcher shows, or Ctrl+Tab is held and it is about to.
   */
  get isOpen() {
    return this.view.isOpen || !!this.#timer;
  }

  /**
   * Whether the tab being selected is the one the user picked here. True
   * only while the selection runs, for a `TabSelect` listener.
   */
  get selecting() {
    return this.#selecting;
  }

  /** The tab the switcher has selected, or null. */
  get selected() {
    return this.view.selectedTab;
  }

  /**
   * What Ctrl+Tab lists, most recently used first: the order of use, with
   * the pages of the Workspace's pins (`SvalTabSwitcher.recentTabs`).
   *
   * @returns {Element[]}
   */
  get tabList() {
    return this.view.recentTabs(this.#used ?? []);
  }

  /** `nsIObserver`: the order-of-use pref changed. */
  observe() {
    this.#readPrefs();
  }

  /**
   * Moves the switcher's selection a card on, or back, and shows the
   * switcher if Ctrl+Tab was pressed again before it showed.
   *
   * @param {boolean} forward
   */
  step(forward) {
    const tab = this.view.move(forward ? 1 : -1);
    if (tab) {
      lazy.SvalTabBrowser.of(this.#win).warmupTab(tab);
    }
    if (this.#timer) {
      this.#win.clearTimeout(this.#timer);
      this.#timer = 0;
      this.view.show();
    }
  }

  /**
   * Closes the switcher and selects `tab`, or the card it has selected.
   *
   * @param {Element} [tab]
   */
  pick(tab) {
    if (!this.tabList.length) {
      return;
    }
    this.close(tab || this.selected);
  }

  /**
   * Closes the tabs a card stands for: a Split's panes, which the panel's
   * Undo message brings back, or the tab alone.
   *
   * @param {?Element} tab
   */
  closeCard(tab) {
    if (tab?.splitview && this.#win.SvalPanel) {
      this.#win.SvalPanel.closeSplitOf(tab);
    } else if (tab) {
      // `removeTabs` animates unless told not to, and the card goes at once.
      lazy.SvalTabBrowser.of(this.#win).removeTabs(this.view.tabsOf(tab), {
        animate: false,
      });
    }
  }

  /**
   * Closes the switcher, and selects `tab` if one is given.
   *
   * @param {Element} [tab]
   */
  close(tab) {
    if (!this.isOpen) {
      return;
    }
    if (this.#timer) {
      this.#win.clearTimeout(this.#timer);
      this.#timer = 0;
    }
    // The switcher gives focus back before the pick moves it to the tab.
    this.view.hide();
    if (tab) {
      this.#select(tab);
    }
  }

  /** @param {Event} event */
  handleEvent(event) {
    switch (event.type) {
      case "SSWindowRestored":
        this.#collect();
        break;
      case "TabAttrModified":
        if (
          this.isOpen &&
          event.detail.changed.some(name =>
            ["label", "busy", "image"].includes(name)
          )
        ) {
          this.view.updateTab(event.target);
        }
        break;
      case "TabSelect": {
        this.#attach(event.target, 0);
        // A hidden tab is listed only while it is selected.
        const { previousTab } = event.detail;
        if (previousTab.hidden) {
          this.#detach(previousTab);
        }
        break;
      }
      case "TabOpen":
        this.#attach(event.target, 1);
        break;
      case "TabClose":
        this.#detach(event.target);
        if (this.isOpen) {
          if (this.tabList.length) {
            this.view.removeTab(event.target);
          } else {
            this.close();
          }
        }
        break;
      case "TabHide":
        this.#detach(event.target);
        // A tab hidden while the switcher shows, as one moved to another
        // Workspace, is no longer the list's to offer.
        if (this.isOpen) {
          this.view.removeTab(event.target);
        }
        break;
      case "TabShow":
        this.#attach(event.target);
        this.#sort();
        break;
      case "keydown":
        this.#onKeyDown(event);
        break;
      case "keypress":
        this.#onKeyPress(event);
        break;
      case "keyup":
        this.#onKeyUp(event);
        break;
    }
  }

  #readPrefs() {
    const on =
      Services.prefs.getBoolPref(RECENT_PREF) &&
      !Services.prefs.getBoolPref(SCREEN_READER_PREF, false);
    if (on && !this.#used) {
      this.#collect();
      this.#listen(true);
    } else if (!on && this.#used) {
      this.#used = null;
      this.#listen(false);
    }
  }

  /**
   * Starts or stops answering the window's tabs and keys. Ctrl+Tab's keydown
   * is heard in the system group, after a page has had it, as the tab box
   * hears it, and the Ctrl keys of the open switcher in the default group.
   *
   * @param {boolean} on
   */
  #listen(on) {
    const win = this.#win;
    const doc = win.document;
    const toggle = on ? "addEventListener" : "removeEventListener";
    win[toggle]("SSWindowRestored", this);
    for (const type of TAB_EVENTS) {
      if (on) {
        lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(type, this);
      } else {
        lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(
          type,
          this
        );
      }
    }
    doc[toggle]("keydown", this, { mozSystemGroup: true });
    doc[toggle]("keypress", this);
    lazy.SvalTabBrowser.of(win).tabbox.handleCtrlTab = !on;
  }

  /** Lists the window's shown tabs afresh, most recently used first. */
  #collect() {
    this.#used = Array.prototype.filter.call(
      lazy.SvalTabBrowser.of(this.#win).tabs,
      tab => !tab.closing && !tab.hidden
    );
    this.#sort();
  }

  #sort() {
    this.#used.sort((a, b) => b.lastAccessed - a.lastAccessed);
  }

  /**
   * Puts `tab` in the order of use at `place`, or last. A closing tab, and a
   * hidden one that is not selected, stay out.
   *
   * @param {Element} tab
   * @param {number} [place]
   */
  #attach(tab, place) {
    if (tab.closing || (tab.hidden && !tab.selected)) {
      return;
    }
    this.#detach(tab);
    if (place === undefined) {
      this.#used.push(tab);
    } else {
      this.#used.splice(place, 0, tab);
    }
  }

  /** @param {Element} tab */
  #detach(tab) {
    const index = this.#used.indexOf(tab);
    if (index >= 0) {
      this.#used.splice(index, 1);
    }
  }

  /**
   * Readies the list with the tab used before selected, and shows the
   * switcher once Ctrl+Tab has been held for `QUICK_FLIP_MS`.
   */
  #open() {
    if (this.isOpen) {
      return;
    }
    this.view.prepare(this.tabList, 1);
    lazy.SvalTabBrowser.of(this.#win).warmupTab(this.selected);
    this.#timer = this.#win.setTimeout(() => {
      this.#timer = 0;
      this.view.show();
    }, QUICK_FLIP_MS);
  }

  /** @param {Element} tab */
  #select(tab) {
    this.#selecting = true;
    try {
      lazy.SvalTabBrowser.of(this.#win).selectedTab = tab;
    } finally {
      this.#selecting = false;
    }
  }

  /** @param {KeyboardEvent} event */
  #onKeyDown(event) {
    if (
      this.isOpen &&
      event.ctrlKey &&
      !event.altKey &&
      !event.metaKey &&
      event.code === "Backquote"
    ) {
      event.preventDefault();
      event.stopPropagation();
      this.step(false);
      return;
    }
    if (
      lazy.ShortcutUtils.getSystemActionForEvent(event) !==
      lazy.ShortcutUtils.CYCLE_TABS
    ) {
      return;
    }
    // A page in full screen with the keyboard locked has Ctrl+Tab first.
    if (
      event.defaultPrevented ||
      lazy.KeyboardLockUtils.mustWaitForKeyboardLockRequestedReply(event)
    ) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    if (this.isOpen) {
      this.step(!event.shiftKey);
      return;
    }
    if (event.shiftKey) {
      lazy.SvalTabBrowser.of(this.#win).tabContainer.advanceSelectedTab(
        -1,
        true
      );
      return;
    }
    // Removed again when Ctrl comes up, so other keys' releases reach the
    // page.
    this.#win.document.addEventListener("keyup", this, {
      mozSystemGroup: true,
    });
    if (this.tabList.length) {
      this.#open();
    }
  }

  /** @param {KeyboardEvent} event */
  #onKeyPress(event) {
    if (!this.isOpen || !event.ctrlKey) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    if (event.keyCode === event.DOM_VK_DELETE) {
      this.closeCard(this.selected);
      return;
    }
    const letters = this.#keyLetters();
    switch (event.charCode) {
      case letters.close:
        this.closeCard(this.selected);
        break;
      case letters.find:
      case letters.selectAll:
        this.close();
        break;
    }
  }

  /**
   * The keyup of every key while Ctrl+Tab is held stays out of the page.
   *
   * @param {KeyboardEvent} event
   */
  #onKeyUp(event) {
    event.preventDefault();
    event.stopPropagation();
    if (event.keyCode !== event.DOM_VK_CONTROL) {
      return;
    }
    this.#win.document.removeEventListener("keyup", this, {
      mozSystemGroup: true,
    });
    if (this.isOpen && !this.view.latched) {
      this.pick();
    }
  }

  /**
   * The lower-case letter of the Close Tab, Find and Select All keys, as
   * char codes, read the first time the switcher hears one. A key bound to
   * no letter matches no char code.
   *
   * @returns {{close: ?number, find: ?number, selectAll: ?number}}
   */
  #keyLetters() {
    if (!this.#letters) {
      const doc = this.#win.document;
      const letter = id => {
        const key = doc.getElementById(id)?.getAttribute("key");
        return key ? key.toLocaleLowerCase().charCodeAt(0) : null;
      };
      this.#letters = {
        close: letter(CLOSE_KEY),
        find: letter(FIND_KEY),
        selectAll: letter(SELECT_ALL_KEY),
      };
    }
    return this.#letters;
  }
}
