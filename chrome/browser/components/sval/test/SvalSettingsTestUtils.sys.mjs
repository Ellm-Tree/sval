/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings as a browser test drives and reads it: open the page, show a
 * category, read the nav and the sections a category shows, find a setting's
 * control, and search. A browser test that uses Settings goes through this
 * module, which alone knows how the page is put together. The browser tests'
 * `head.js` loads it for each file and gives it the file's scope and window:
 *
 *   SvalSettingsTestUtils.init(this, window);
 *
 * A category is named by the name `SvalSettingsTestUtils.PANES` lists, the
 * same on every version of the page. A section is named by its id, and a
 * setting by its id. What a control inside a section shows, such as a Sync
 * card's buttons, stays the test's to read by the element's own id.
 */

import { BrowserTestUtils } from "resource://testing-common/BrowserTestUtils.sys.mjs";
import {
  waitForCondition,
  within,
} from "resource://testing-common/SvalTestWait.sys.mjs";

/**
 * Each category by the name a test uses, and the id the page's address
 * names it by. `homepage` is Workspaces' page of home page addresses.
 */
const PANES = Object.freeze({
  general: "general",
  workspaces: "workspaces",
  homepage: "customHomepage",
  links: "links",
  sync: "devices",
  appearance: "appearance",
  search: "search",
  privacy: "privacy",
  sites: "sites",
  extensions: "extensions",
  agents: "agents",
  keyboard: "keyboard",
  about: "about",
});

/**
 * What marks a section: one drawn from a config, or one of Sval's drawn
 * from markup.
 */
const SECTION = "sval-settings-section[group-id], [data-sval-pane]";

/**
 * @param {string} id
 * @returns {string} the selector for section `id`.
 */
function sectionSelector(id) {
  return `sval-settings-section[group-id="${id}"], [data-sval-pane="${id}"]`;
}

/** The test file's scope, which `init` takes. */
let gScope = null;

/** The test file's browser window, which `init` takes. */
let gWindow = null;

/**
 * @param {string} pane A name from `PANES`.
 * @returns {string} the page's own name for it.
 */
function internalName(pane) {
  const name = PANES[pane];
  if (!name) {
    throw new Error(`No settings category "${pane}"`);
  }
  return name;
}

/**
 * @param {string} name The page's own name for a category.
 * @returns {?string} the name from `PANES`, or null for one Sval does not
 *   show.
 */
function friendlyName(name) {
  return Object.keys(PANES).find(pane => PANES[pane] === name) ?? null;
}

/**
 * @param {string} pane A name from `PANES`.
 * @param {string} [section]
 * @returns {string} the address that opens Settings at `pane`, and at
 *   `section` when one is named.
 */
function address(pane, section) {
  return `about:preferences#${internalName(pane)}${section ? `-${section}` : ""}`;
}

/**
 * Whether `spec` is the settings page, whatever its hash or query.
 *
 * @param {?string} spec
 * @returns {boolean}
 */
function isSettingsURL(spec) {
  return /^about:(preferences|settings)([#?]|$)/.test(spec ?? "");
}

/** One open settings page. */
class SettingsPage {
  /** @param {Element} tab The tab the page is in. */
  constructor(tab) {
    this.tab = tab;
  }

  /** @returns {Window} The page's window. */
  get window() {
    return this.tab.linkedBrowser.contentWindow;
  }

  /** @returns {Document} */
  get document() {
    return this.window.document;
  }

  /**
   * @param {string} id
   * @returns {?Element}
   */
  byId(id) {
    return this.document.getElementById(id);
  }

  /**
   * Shows category `pane`, at `section` when one is named, and resolves once
   * it shows.
   *
   * @param {string} pane A name from `PANES`.
   * @param {string} [section] A part of the category its address can name,
   *   such as `"secureDns"` or `"site?host=example.com"`.
   * @returns {Promise<void>}
   */
  async show(pane, section) {
    const name = internalName(pane);
    await within(
      this.window.SvalSettingsPage.go(section ? `${name}-${section}` : name),
      10_000,
      `the ${pane} category showing`
    );
  }

  /**
   * Goes to `about:preferences#<hash>`, as a link or a bookmark of that
   * address does, and resolves once category `pane` shows.
   *
   * @param {string} hash What follows the address's `#`, such as an older
   *   address's.
   * @param {string} pane A name from `PANES`.
   * @returns {Promise<void>}
   */
  async visit(hash, pane) {
    const name = internalName(pane);
    // The page goes to the address on its hashchange, which comes on a
    // later task.
    const shown = BrowserTestUtils.waitForEvent(
      this.document,
      "sval-settings-shown",
      false,
      event => event.detail.pane === name
    );
    this.window.location.hash = hash;
    await within(shown, 10_000, `#${hash} going to ${pane}`);
    await waitForCondition(
      () => this.isShown(pane),
      `#${hash} showing ${pane}`
    );
  }

  /** @returns {string} The page's address. */
  get address() {
    return this.window.location.href;
  }

  /** @returns {?string} The category showing, as `PANES` names it. */
  get shownPane() {
    return friendlyName(this.window.SvalSettingsPage?.shown);
  }

  /** @returns {boolean} Whether the page is showing search results. */
  get showsSearchResults() {
    return !!this.window.SvalSettingsPage?.query;
  }

  /**
   * The element that holds category `pane`'s sections.
   *
   * @param {string} pane A name from `PANES`.
   * @returns {?Element}
   */
  paneElement(pane) {
    return this.document.getElementById(`sval-pane-${internalName(pane)}`);
  }

  /**
   * Whether category `pane` is the one showing.
   *
   * @param {string} pane
   * @returns {boolean}
   */
  isShown(pane) {
    const el = this.paneElement(pane);
    return !!el && !el.hidden && el.checkVisibility();
  }

  /**
   * Category `pane`'s title as the page shows it.
   *
   * @param {string} pane
   * @returns {?Element}
   */
  paneTitle(pane) {
    const el = this.paneElement(pane);
    return el?.querySelector(".sval-pane-title") ?? null;
  }

  /**
   * The nav's entries, top to bottom, as a user sees them.
   *
   * @returns {object[]} `{ pane, label, element }` for each category, with
   *   `pane` null for an entry `PANES` does not name, and
   *   `{ separator: true }` for each separator.
   */
  nav() {
    const list = this.document.querySelector(
      "#sval-settings-nav .sval-settings-nav-list"
    );
    const entries = [];
    for (const item of list.children) {
      if (!item.checkVisibility()) {
        continue;
      }
      if (item.getAttribute("role") === "separator") {
        entries.push({ separator: true, element: item });
        continue;
      }
      const link = item.querySelector("[data-pane]");
      entries.push({
        pane: friendlyName(link.dataset.pane),
        label: link.textContent.trim(),
        element: link,
      });
    }
    return entries;
  }

  /**
   * Chooses category `pane` in the nav, as a user's click does.
   *
   * @param {string} pane
   */
  clickNav(pane) {
    this.navEntry(pane).click();
  }

  /**
   * The nav's entry for category `pane`.
   *
   * @param {string} pane
   * @returns {?Element}
   */
  navEntry(pane) {
    return this.document.querySelector(
      `#sval-settings-nav [data-pane="${internalName(pane)}"]`
    );
  }

  /**
   * A section of the page by its id, wherever it is.
   *
   * @param {string} id
   * @returns {?Element}
   */
  section(id) {
    return this.document.querySelector(sectionSelector(id));
  }

  /**
   * How many sections with id `id` the page holds, to tell one from two.
   * Sval's section around a setting group of the same id is one section.
   *
   * @param {string} id
   * @returns {number}
   */
  sectionCount(id) {
    const selector = sectionSelector(id);
    return [...this.document.querySelectorAll(selector)].filter(
      section => !section.parentElement.closest(selector)
    ).length;
  }

  /**
   * The sections in `where`, top to bottom, leaving out a section inside
   * another one there.
   *
   * @param {string|Element} where A name from `PANES`, or an element, such
   *   as an Advanced, that holds sections.
   * @param {object} [options]
   * @param {boolean} [options.hidden] Whether to count a section a user
   *   cannot see, such as one in a closed Advanced.
   * @returns {Element[]}
   */
  sections(where, { hidden = false } = {}) {
    const root = typeof where == "string" ? this.paneElement(where) : where;
    if (!root) {
      return [];
    }
    return [...root.querySelectorAll(SECTION)].filter(section => {
      const outer = section.parentElement.closest(SECTION);
      return (
        (!outer || outer === root || !root.contains(outer)) &&
        (hidden || section.checkVisibility())
      );
    });
  }

  /**
   * The headings category `pane` shows over several of its sections, top
   * to bottom.
   *
   * @param {string} pane A name from `PANES`.
   * @returns {Element[]}
   */
  headings(pane) {
    return [
      ...(this.paneElement(pane)?.querySelectorAll(".sval-settings-heading") ??
        []),
    ];
  }

  /**
   * The ids of the sections in `where`, top to bottom, as `sections` finds
   * them.
   *
   * @param {string|Element} where
   * @param {object} [options] As `sections` takes them.
   * @returns {string[]}
   */
  sectionIds(where, options) {
    return this.sections(where, options).map(section =>
      this.sectionId(section)
    );
  }

  /**
   * @param {Element} section A section, as `sections` gives it.
   * @returns {string} its id.
   */
  sectionId(section) {
    return section.getAttribute("group-id") ?? section.dataset.svalPane;
  }

  /**
   * The id of the section `el` is in.
   *
   * @param {Element} el
   * @returns {?string}
   */
  sectionOf(el) {
    const section = el.closest(SECTION);
    return section ? this.sectionId(section) : null;
  }

  /**
   * The heading of section `id` and the line under it, as a user reads
   * them.
   *
   * @param {string} id
   * @returns {Promise<object>} `{ label, description }`, each null where the
   *   section shows none.
   */
  async sectionHeading(id) {
    const section = this.section(id);
    if (section.localName === "sval-settings-section") {
      await within(section.updateComplete, 5_000, `section ${id}'s heading`);
    }
    return {
      label: section.querySelector("h2")?.textContent.trim() || null,
      description:
        section
          .querySelector(".sval-settings-section-description")
          ?.textContent.trim() || null,
    };
  }

  /**
   * The category a section is in, as `PANES` names it.
   *
   * @param {Element} el Any element inside the section.
   * @returns {?string}
   */
  paneOf(el) {
    return friendlyName(el.closest(".sval-settings-pane")?.dataset.pane);
  }

  /**
   * The control of setting `id`: the element a user turns, picks or types
   * in.
   *
   * @param {string} id
   * @returns {?Element}
   */
  setting(id) {
    const row = this.document.getElementById(`sval-setting-${id}`);
    // A hidden setting's row draws no control, so the row stands for it.
    return row?.controlEl ?? this.document.getElementById(id) ?? row;
  }

  /**
   * The label setting `id`'s row shows for its control.
   *
   * @param {string} id
   * @returns {?Element}
   */
  settingLabel(id) {
    return (
      this.document
        .getElementById(`sval-setting-${id}`)
        ?.querySelector(":scope > .sval-setting-row .sval-setting-label") ??
      null
    );
  }

  /**
   * Where link setting `id` leads: its address, and whether a press opens
   * it in a tab of its own.
   *
   * @param {string} id
   * @returns {{href: ?string, newTab: boolean}}
   */
  link(id) {
    const row = this.document.getElementById(id);
    // A link's row opens its address in a new tab (`SvalSetting`'s click).
    return { href: row?.dataset.href ?? null, newTab: !!row?.dataset.href };
  }

  /**
   * The ids of the settings section `id` shows, top to bottom, a setting
   * nested in another included.
   *
   * @param {string} id
   * @returns {string[]}
   */
  settingIds(id) {
    return [...(this.section(id)?.querySelectorAll("sval-setting") ?? [])]
      .filter(row => row.checkVisibility())
      .map(row => row.dataset.settingId);
  }

  /**
   * The rows of list setting `id`, top to bottom, each with the `label` and
   * `description` it shows.
   *
   * @param {string} id
   * @returns {Element[]}
   */
  rows(id) {
    // A list's row is a row element, or a setting's row drawn as one.
    return [...(this.setting(id)?.children ?? [])].flatMap(child => {
      if (child.localName === "sval-setting") {
        return child.hidden || !child.controlEl ? [] : [child.controlEl];
      }
      return child.localName === "sval-row" ? [child] : [];
    });
  }

  /**
   * The rows of reorderable list setting `id` that move, top to bottom:
   * its rows less its heading and closing rows and those that keep their
   * place.
   *
   * @param {string} id
   * @returns {Element[]}
   */
  movableRows(id) {
    return this.setting(id)?.movableRows ?? [];
  }

  /**
   * The words row `row` of a list shows.
   *
   * @param {Element} row
   * @returns {{label: string, description: string}}
   */
  rowWords(row) {
    const text = selector =>
      row
        .querySelector(`:scope > .sval-setting-text > ${selector}`)
        ?.textContent.trim() ?? "";
    return {
      label: text(".sval-setting-label"),
      description: text(".sval-setting-description"),
    };
  }

  /**
   * The row of list setting `id` that holds the focus, on its grip or on a
   * control of its own.
   *
   * @param {string} id
   * @returns {?Element}
   */
  focusedRow(id) {
    const active = this.document.activeElement;
    return (
      this.rows(id).find(
        row => row.shadowRoot?.activeElement || row.contains(active)
      ) ?? null
    );
  }

  /**
   * Moves the row at `index` of reorderable list setting `id` by `step`
   * places with the keyboard, as a user does: focuses the row's grip and
   * presses Ctrl+Shift with Up or Down once a place.
   *
   * @param {string} id
   * @param {number} index Among the rows that move.
   * @param {number} step Up for less than 0, down for more.
   */
  async moveRowByKeys(id, index, step) {
    const row = this.movableRows(id)[index];
    await waitForCondition(() => row.gripEl, `row ${index}'s grip`);
    // The keys go to the focused element of the focused browser.
    this.tab.linkedBrowser.focus();
    row.gripEl.focus();
    await waitForCondition(
      () => this.focusedRow(id) === row,
      `row ${index}'s grip taking the focus`
    );
    const key = step < 0 ? "KEY_ArrowUp" : "KEY_ArrowDown";
    for (let i = 0; i < Math.abs(step); i++) {
      gScope.EventUtils.synthesizeKey(
        key,
        { ctrlKey: true, shiftKey: true },
        this.window
      );
    }
  }

  /**
   * Drags the row at `from` of reorderable list setting `id` by its grip
   * with the mouse and drops it on the row at `to`, over that row's top
   * half to land before it or its bottom half to land after it. The press
   * and the moves are mouse events at the grip's place, from which Gecko
   * starts the drag and fires `dragstart` itself; the `dragover` and the
   * `drop` come at the point over the target row.
   *
   * @param {string} id
   * @param {number} from Among the rows that move.
   * @param {number} to
   * @param {"before"|"after"} where
   */
  async dragRow(id, from, to, where) {
    const { EventUtils } = gScope;
    const win = this.window;
    const rows = this.movableRows(id);
    const grip = rows[from].gripEl;
    const target = rows[to];
    // A user drags between two points the window shows, so the grip and
    // the target row are both brought into view, or the drag cannot be
    // made without scrolling.
    target.scrollIntoView({ block: "center" });
    grip.scrollIntoView({ block: "nearest" });
    const inView = el => {
      const { top, bottom } = el.getBoundingClientRect();
      return top >= 0 && bottom <= win.innerHeight;
    };
    if (!inView(grip) || !inView(target)) {
      throw new Error(`rows ${from} and ${to} of ${id} do not fit in view`);
    }
    const box = target.getBoundingClientRect();
    const y = box.height * (where === "before" ? 0.25 : 0.75);
    EventUtils.synthesizeDrop(grip, target, null, "move", win, win, {
      clientX: box.left + box.width / 2,
      clientY: box.top + y,
    });
    // synthesizeDrop presses the button and never lets it go. While a press
    // is held, a script's move or resize of any window suppresses the drag
    // service until a mouseup (`nsGlobalWindowOuter::CanMoveResizeWindows`),
    // so a later drag in the run would start without a session.
    EventUtils.synthesizeMouse(
      target,
      box.width / 2,
      y,
      { type: "mouseup" },
      win
    );
  }

  /**
   * Whether the page holds setting `id` at all, shown or kept out of sight.
   *
   * @param {string} id
   * @returns {boolean}
   */
  holds(id) {
    return !!this.window.Preferences.getSetting(id);
  }

  /**
   * Whether the page offers setting `id`: a setting it holds, shown where
   * its category shows it.
   *
   * @param {string} id
   * @returns {boolean}
   */
  offers(id) {
    return !!this.window.Preferences.getSetting(id)?.visible;
  }

  /**
   * Picks the option labelled `label` from setting `id`'s list with the
   * mouse, as a user does.
   *
   * @param {string} id
   * @param {string} label
   * @returns {Promise<void>}
   */
  async choose(id, label) {
    const control = await this.settingDrawn(id);
    if (control.hasIcons) {
      // A select whose options show icons lists them in a Sval dropdown of
      // its own, opened with a click.
      const list = await this.openList(id);
      const item = [...list.children].find(
        el => el.getAttribute("label") === label
      );
      const hidden = BrowserTestUtils.waitForPopupEvent(list, "hidden");
      // As a click on the item does (`XULPopupElement.activateItem`).
      list.activateItem(item);
      await within(hidden, 5_000, `setting ${id}'s list closing`);
      return;
    }
    // A native select's list is a popup the browser window draws
    // (`SelectParent`), which sets the select's choice and, as it closes,
    // calls `userFinishedInteracting` (`SelectChild`'s
    // `Forms:DismissedDropDown`), so the pick starts where it hands back.
    const select = control.nativeControl;
    const optionOf = () =>
      [...select.options].find(el => el.textContent.trim() === label);
    // The element copies its options into its select as they draw.
    await waitForCondition(optionOf, `setting ${id}'s option ${label}`);
    const option = optionOf();
    select.focus();
    const before = select.selectedIndex;
    select.value = option.value;
    select.userFinishedInteracting(select.selectedIndex !== before);
  }

  /**
   * Opens the list of select setting `id`, whose options show icons, with
   * a click, as a user does, and resolves with the list's popup once it
   * shows.
   *
   * @param {string} id
   * @returns {Promise<Element>}
   */
  async openList(id) {
    const control = await this.settingDrawn(id);
    const shown = BrowserTestUtils.waitForEvent(control, "sval-select-shown");
    control.scrollIntoView({ block: "center" });
    gScope.EventUtils.synthesizeMouseAtCenter(
      control.nativeControl,
      {},
      this.window
    );
    await within(shown, 5_000, `setting ${id}'s list showing`);
    return control.listPopup;
  }

  /**
   * Waits for setting `id`'s control to be drawn, and returns it.
   *
   * @param {string} id
   * @returns {Promise<Element>}
   */
  async settingDrawn(id) {
    await waitForCondition(() => this.setting(id), `setting ${id} drawn`);
    const control = this.setting(id);
    await within(
      control.updateComplete ?? Promise.resolve(),
      5_000,
      `setting ${id} rendering`
    );
    return control;
  }

  /** @returns {Element} The page's search field. */
  get searchField() {
    return this.document.getElementById("sval-settings-search-field");
  }

  /**
   * Resolves once the page shows what it found for `query`, however it was
   * typed. Ask before typing it.
   *
   * @param {string} query The empty string for an emptied search.
   * @returns {Promise<void>}
   */
  searched(query) {
    return within(
      BrowserTestUtils.waitForEvent(
        this.document,
        "sval-settings-searched",
        false,
        event => event.detail.query == query
      ),
      10_000,
      `the search for "${query}"`
    );
  }

  /**
   * Types `query` into the page's search field, and resolves once the page
   * shows what it found.
   *
   * @param {string} query
   * @returns {Promise<void>}
   */
  async search(query) {
    const done = this.searched(query);
    const field = this.searchField;
    field.value = query;
    field.dispatchEvent(new this.window.Event("input"));
    await done;
  }

  /** Gives the search field the focus, as Find in Settings does. */
  findInSettings() {
    gScope.EventUtils.synthesizeKey("f", { accelKey: true }, this.window);
  }

  /** @returns {boolean} Whether the search shows that it found nothing. */
  get foundNothing() {
    return this.byId("sval-settings-no-results").checkVisibility();
  }

  /**
   * The page around the nav and the categories, which never scrolls.
   *
   * @returns {Element}
   */
  get frame() {
    return this.byId("sval-settings-layout");
  }

  /**
   * The element that scrolls the categories' sections.
   *
   * @returns {Element}
   */
  get scroller() {
    return this.byId("sval-settings-main");
  }

  /**
   * The Advanced at the foot of category `pane`, which holds the category's
   * advanced sections.
   *
   * @param {string} pane A name from `PANES`.
   * @returns {?Element}
   */
  advanced(pane) {
    return this.byId(`sval-${internalName(pane)}-advanced`);
  }

  /**
   * The Advanced that holds `el`, nearest first.
   *
   * @param {Element} el
   * @returns {?Element}
   */
  advancedOf(el) {
    return el.closest("sval-advanced");
  }

  /**
   * What a user presses to open or close `advanced`.
   *
   * @param {Element} advanced A `sval-advanced`.
   * @returns {Element}
   */
  summaryOf(advanced) {
    return advanced.shadowRoot.querySelector("summary");
  }

  /**
   * The name `advanced` shows.
   *
   * @param {Element} advanced A `sval-advanced`.
   * @returns {string}
   */
  advancedName(advanced) {
    return advanced.shadowRoot.querySelector(".label").textContent.trim();
  }

  /**
   * The confirmation the page shows, once it shows one: a modal dialog
   * around a `sval-dialog` card, whose answers carry `data-button` `ok`,
   * `cancel` and `extra`.
   *
   * @param {string} [state] The case it asks, as its `data-state`.
   * @returns {Promise<Element>} The dialog.
   */
  async confirmation(state) {
    const selector = `dialog.sval-confirm[open]${
      state ? `[data-state="${state}"]` : ""
    }`;
    await waitForCondition(
      () => this.document.querySelector(selector),
      `a confirmation${state ? ` to ${state}` : ""}`
    );
    return this.document.querySelector(selector);
  }

  /**
   * Presses answer `button` of the confirmation showing.
   *
   * @param {"ok"|"cancel"|"extra"} button
   * @param {string} [state] The case it asks, as its `data-state`.
   * @returns {Promise<void>} Settles once the confirmation has closed.
   */
  async answer(button, state) {
    const dialog = await this.confirmation(state);
    const closed = BrowserTestUtils.waitForEvent(dialog, "close");
    dialog.querySelector(`[data-button="${button}"]`).click();
    await within(closed, 5_000, `the confirmation closing on ${button}`);
  }

  /** @returns {Promise<void>} Settles once the tab is gone. */
  close() {
    return closeTab(this.tab);
  }
}

/**
 * Closes `tab`, and settles once it has left its window. `removeTab` only
 * starts the close (`gBrowser.removeTab`), so a task that goes on at once
 * can still find the tab.
 *
 * @param {Element} tab
 * @returns {Promise<void>}
 */
async function closeTab(tab) {
  if (!tab.isConnected) {
    return;
  }
  BrowserTestUtils.removeTab(tab);
  await within(
    waitForCondition(() => !tab.isConnected, "a settings tab closing"),
    10_000,
    "a settings tab closing"
  );
}

export const SvalSettingsTestUtils = {
  PANES,

  /**
   * @param {object} scope The test file's global scope.
   * @param {Window} win The test file's browser window, which a method that
   *   takes a window uses when given none.
   */
  init(scope, win) {
    gScope = scope;
    gWindow = win;
    scope.registerCleanupFunction(() => {
      gScope = null;
      gWindow = null;
    });
  },

  /**
   * Whether `spec` is the settings page's address.
   *
   * @param {?string} spec
   * @returns {boolean}
   */
  isSettingsURL,

  /**
   * The address that opens Settings at category `pane`, and at `section`
   * when one is named, such as `"site?host=example.com"`.
   *
   * @param {string} pane A name from `PANES`.
   * @param {string} [section]
   * @returns {string}
   */
  address,

  /**
   * Waits for the page in `tab` to have every category in place and bound,
   * and returns it.
   *
   * @param {Element} tab
   * @returns {Promise<SettingsPage>}
   */
  async ready(tab) {
    // The step loads a new tab's whole settings page, its sections' markup
    // and their stylesheet, so it is bounded as a page's load is.
    await waitForCondition(
      () =>
        isSettingsURL(tab.linkedBrowser.currentURI?.spec) &&
        tab.linkedBrowser.contentDocument?.documentElement?.dataset
          .svalSettings === "ready",
      "Settings loaded",
      100,
      100
    );
    return new SettingsPage(tab);
  },

  /**
   * Opens Settings the way the Workspace panel's Settings does, and waits for
   * the page.
   *
   * @param {object} [options]
   * @param {string} [options.section] What the panel names: `"offer"`,
   *   `"claim"`, `"storage"`, `"change"`, `"choose"` or `"top"`.
   * @param {Window} [options.win] The browser window; the test's by default.
   * @returns {Promise<SettingsPage>}
   */
  async open({ section, win = gWindow } = {}) {
    const tab = gScope.expectOpened(win.SvalPanel.openSettingsPage(section));
    gScope.registerCleanupFunction(() => {
      if (tab.parentNode) {
        BrowserTestUtils.removeTab(tab);
      }
    });
    return this.ready(tab);
  },

  /**
   * Opens Settings at category `pane`, and `section` when one is named,
   * through the address other code opens it with, as Firefox does: in the
   * selected tab when that tab is empty, and in a new tab otherwise.
   *
   * @param {string} pane A name from `PANES`.
   * @param {object} [options]
   * @param {string} [options.section]
   * @param {Window} [options.win]
   * @returns {Promise<SettingsPage>}
   */
  async openAt(pane, { section, win = gWindow } = {}) {
    const name = internalName(pane);
    // Settings loads in the selected tab when that tab is empty, and in a
    // tab of its own otherwise (`URILoadingHelper.switchToTabHavingURI`).
    const empty = win.gBrowser.selectedTab.isEmpty
      ? win.gBrowser.selectedTab
      : null;
    const opened =
      !empty &&
      BrowserTestUtils.waitForNewTab(
        win.gBrowser,
        spec => isSettingsURL(spec),
        true
      );
    win.openPreferences(section ? `${name}-${section}` : name);
    const tab =
      empty ??
      gScope.expectOpened(await within(opened, 15_000, "Settings opening"));
    if (!empty) {
      gScope.registerCleanupFunction(() => {
        if (tab.parentNode) {
          BrowserTestUtils.removeTab(tab);
        }
      });
    }
    const page = await this.ready(tab);
    await waitForCondition(
      () => page.shownPane === pane,
      `the ${pane} category showing`
    );
    return page;
  },

  /**
   * The settings page in `tab`, already loaded.
   *
   * @param {Element} tab
   * @returns {SettingsPage}
   */
  pageIn(tab) {
    return new SettingsPage(tab);
  },

  /**
   * Closes every settings tab in `win`, so a task starts from a page of its
   * own, and settles once they are gone.
   *
   * @param {Window} [win]
   */
  async closeAll(win = gWindow) {
    await Promise.all(
      [...win.gBrowser.tabs]
        .filter(tab => isSettingsURL(tab.linkedBrowser.currentURI?.spec))
        .map(closeTab)
    );
  },
};
