/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Launcher's list (launcher spec §5, §6, §7): the address bar's results,
 * drawn with Sval's elements (`elements/sval-launcher.mjs`).
 *
 * `UrlbarInput` builds one per address bar as its `view`, and the view is a
 * listener of the input's `UrlbarController`. It answers what they and the
 * providers ask of a view: whether it is open, the rows and the selection,
 * Tab and the arrows through them, a pick by the mouse, a row's menu, and
 * reopening on what was typed.
 *
 * **Rows.** A query's results arrive in batches. A row still showing the
 * last batch's result of the same provider takes the new one in place, so
 * the list does not blink while the user types; the rest are marked stale
 * and go when the query is done, or after `removeStaleRowsTimeout` if it
 * takes longer. A new row past the query's `maxResults` waits hidden until
 * then. The rows are kept in one array in their results' order, which every
 * index the controller and the providers use counts in, and laid out in
 * their sections once each update is done ({@link
 * SvalLauncherView#layOut}).
 *
 * **What a row shows** is its option's parts in the option's shadow root:
 * the icon, the title with what was typed in bold, the address or what Enter
 * does, and Sval's parts at its end (`SvalLauncherRows.describeRow`). A
 * provider that draws its own row gives a template (`getViewTemplate`) and
 * its words (`getViewUpdate`).
 *
 * **Screen readers.** The field is the combobox and names the selected
 * option or button as its `aria-activedescendant`, which Gecko looks up in
 * the field's own tree, so every part a key selects is light DOM. Each
 * section is a group named by its heading.
 *
 * **No address, title or query is ever logged** (Sval `CONTRIBUTING.md`
 * rule 10).
 */

import { SvalLauncherOption } from "chrome://browser/content/sval/elements/sval-launcher.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  ANSWER_PROVIDER:
    "moz-src:///browser/components/sval/SvalCalculatorProvider.sys.mjs",
  COMMON_WORDS: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  L10nCache: "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs",
  ObjectUtils: "resource://gre/modules/ObjectUtils.sys.mjs",
  SearchService: "moz-src:///toolkit/components/search/SearchService.sys.mjs",
  SvalFavoritesProvider:
    "moz-src:///browser/components/sval/SvalFavoritesProvider.sys.mjs",
  SvalLauncherCommands:
    "moz-src:///browser/components/sval/SvalLauncherCommands.sys.mjs",
  SvalLauncherSections:
    "moz-src:///browser/components/sval/SvalLauncherSections.sys.mjs",
  SvalLauncherTabs:
    "moz-src:///browser/components/sval/SvalLauncherTabs.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  UrlbarPrefs: "moz-src:///browser/components/urlbar/UrlbarPrefs.sys.mjs",
  UrlbarProviderTopSites:
    "moz-src:///browser/components/urlbar/UrlbarProviderTopSites.sys.mjs",
  UrlbarUtils: "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs",
  accessOf: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  chipElement: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  describeError: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  describeRow: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  drawFoot: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  shadeScrollEdges: "moz-src:///browser/components/sval/SvalDom.sys.mjs",
  footFor: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  keycap: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  meaningIds: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  paintColor: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
});

const XHTML = "http://www.w3.org/1999/xhtml";

/** What a key can select: an option, and a button not left to the mouse. */
const KEY_SELECTABLE =
  "[selectable], [role=button]:not([keyboard-inaccessible])";
/** What the mouse can pick. */
const MOUSE_SELECTABLE = "[selectable], [role=button]";

/** The menu command that removes a row's page or search from history. */
const DISMISS = "dismiss";

/** How many queries' results reopening on typed text can show at once. */
const CACHED_QUERIES = 5;

/** A row's attributes that outlive the result it shows. */
const ROW_KEEPS = new Set(["role", "id", "stale", "hidden"]);

let lastId = 0;

/**
 * @param {string} prefix
 * @returns {string} an id no element of the window has.
 */
function newId(prefix) {
  lastId = (lastId + 1) % 1e6;
  return `${prefix}-${lastId}`;
}

/**
 * @param {Element} el
 * @returns {DOMRect} `el`'s box as last laid out, without a new layout.
 */
function lastBox(el) {
  return el.documentGlobal.windowUtils.getBoundsWithoutFlushing(el);
}

/**
 * @param {UrlbarResult} result
 * @returns {boolean} whether `result` is a search engine's suggestion.
 */
function isSuggestion(result) {
  return (
    result?.type == lazy.UrlbarUtils.RESULT_TYPE.SEARCH &&
    !!result.payload.suggestion
  );
}

/**
 * @param {UrlbarResult} result
 * @returns {boolean} whether `result` is one of the user's recent searches,
 *   which the empty address bar lists under a heading of their own.
 */
function isRecentSearch(result) {
  return result.providerName == "UrlbarProviderRecentSearches";
}

/**
 * Draws each "n/d" that `fractions` names in `el`'s text as a fraction, as
 * Home's page draws it (`home.js`). The fraction keeps its text, so a screen
 * reader reads it as it was typed.
 *
 * @param {Element} el Whose text holds the fractions, in its own text nodes.
 * @param {Array<[number, number]>} [fractions] `[start, length]` pairs, in
 *   `el`'s text.
 */
function drawFractions(el, fractions = []) {
  for (const [start, size] of fractions) {
    let offset = 0;
    for (const node of el.childNodes) {
      const chars = node.textContent.length;
      if (
        node.nodeType == node.TEXT_NODE &&
        start >= offset &&
        start + size <= offset + chars
      ) {
        const words = node.splitText(start - offset);
        words.splitText(size);
        const [n, d] = words.data.split("/");
        const fraction = el.ownerDocument.createElement("span");
        fraction.className = "sval-fraction";
        const numerator = el.ownerDocument.createElement("span");
        numerator.textContent = n;
        const slash = el.ownerDocument.createElement("span");
        slash.textContent = "/";
        const denominator = el.ownerDocument.createElement("span");
        denominator.textContent = d;
        fraction.append(numerator, slash, denominator);
        words.replaceWith(fraction);
        break;
      }
      offset += chars;
    }
  }
}

/**
 * One address bar's list, its `UrlbarInput`'s `view`.
 */
export class SvalLauncherView {
  /** @type {Element[]} the rows, in their results' order. */
  #rows = [];
  #list;
  #l10n;
  #context = null;
  #selected = null;
  #pressed = null;
  #updated = false;
  #cancelled = false;
  #staleTimer = null;
  /** What shades the list's edges over rows past them, once it has opened. */
  #edges = null;
  /** The close that still draws the docked card, if any. */
  #leaving = null;
  #menuResult = null;
  #menuCommands = new WeakMap();
  #widthOnClose = 0;
  /** @type {UrlbarQueryContext[]} recent queries' results, newest first. */
  #recent = [];
  #topSites = null;

  /**
   * @param {UrlbarInput} input The address bar.
   */
  constructor(input) {
    Object.assign(this, {
      input,
      panel: input.panel,
      controller: input.controller,
      document: input.ownerDocument,
      window: input.documentGlobal,
    });
    this.resultMenu = this.panel.querySelector(".urlbarView-result-menu");
    this.visibleResults = [];
    this.#list = this.panel.querySelector("sval-launcher-list");
    this.#l10n = new lazy.L10nCache(this.document.l10n);

    this.#list.addEventListener("mousedown", this);
    this.resultMenu.addEventListener("popupshowing", this);
    this.resultMenu.addEventListener("command", this);
    this.input.addEventListener("contextmenu", this);
    this.input.toggleAttribute("noresults", true);
    // Top sites change only when the user's browsing does, so the empty
    // field's rows are kept until the provider says they changed.
    lazy.UrlbarProviderTopSites.addTopSitesListener(
      () => (this.#topSites = null)
    );

    this.controller.setView(this);
    this.controller.addListener(this);
  }

  // ------------------------------------------------------------ state

  /**
   * The address bar's search-mode switcher stands for one-off buttons
   * (`scotchBonnet.enableOverride`), so the list has none.
   *
   * @returns {null}
   */
  get oneOffSearchButtons() {
    return null;
  }

  /** @returns {boolean} whether the list shows. */
  get isOpen() {
    return this.input.hasAttribute("open");
  }

  /**
   * @returns {boolean} whether the keys may leave no row selected: when
   *   nothing is the row Enter takes.
   */
  get allowEmptySelection() {
    return !this.#context?.heuristicResult;
  }

  /** @returns {?Element} the selected option or button. */
  get selectedElement() {
    return this.isOpen ? this.#current() : null;
  }

  /** @returns {?UrlbarResult} the selected row's result. */
  get selectedResult() {
    return this.isOpen ? (this.#rowOf(this.#current())?.result ?? null) : null;
  }

  /** @returns {number} the selected row's index, -1 for none. */
  get selectedRowIndex() {
    return this.selectedResult?.rowIndex ?? -1;
  }

  /**
   * Selects the row at `index` among those shown, or none for a negative
   * index.
   *
   * @param {number} index
   */
  set selectedRowIndex(index) {
    this.#needOpen();
    if (index < 0) {
      this.#select(null);
      return;
    }
    const row = this.#rows.filter(r => this.#shows(r))[index];
    if (!row) {
      throw new Error(`SvalLauncherView: no row at ${index}`);
    }
    const first = this.#selectablesIn(row)[0] ?? null;
    this.#select(first);
  }

  /** @returns {number} how many rows show, stale ones included. */
  get visibleRowCount() {
    return this.#rows.filter(r => this.#shows(r)).length;
  }

  /**
   * @param {?Element} element A part of a row, or an item of a row's menu.
   * @returns {?UrlbarResult} its row's result.
   */
  getResultFromElement(element) {
    if (element?.classList.contains("urlbarView-result-menuitem")) {
      return this.#menuResult;
    }
    return this.#rowOf(element)?.result ?? null;
  }

  /**
   * @param {number} index
   * @returns {?UrlbarResult} the result of the row at `index`.
   */
  getResultAtIndex(index) {
    return this.isOpen ? (this.#rows[index]?.result ?? null) : null;
  }

  /**
   * @param {UrlbarResult} result
   * @returns {boolean} whether `result`'s row is selected.
   */
  resultIsSelected(result) {
    const index = this.selectedRowIndex;
    return index >= 0 && result.rowIndex == index;
  }

  /** @returns {?Element} the first part a key can select. */
  getFirstSelectableElement() {
    return this.#keySelectables()[0] ?? null;
  }

  /** @returns {?Element} the last part a key can select. */
  getLastSelectableElement() {
    return this.#keySelectables().at(-1) ?? null;
  }

  /**
   * @returns {boolean} whether Space presses the selected part: a row's menu
   *   button, or another button while the field is empty.
   */
  shouldSpaceActivateSelectedElement() {
    const element = this.selectedElement;
    if (element?.dataset.name == "result-menu") {
      return true;
    }
    return element?.getAttribute("role") == "button" && !this.input.value;
  }

  // ------------------------------------------------------------ selection

  /**
   * Moves the selection: by row with the arrows, by part with Tab, which
   * also reaches a row's buttons. Past either end it wraps, through no
   * selection when nothing is the row Enter takes.
   *
   * @param {number} amount
   * @param {object} [options]
   * @param {boolean} [options.reverse]
   * @param {boolean} [options.userPressedTab]
   */
  selectBy(amount, { reverse = false, userPressedTab = false } = {}) {
    this.#needOpen();
    // The rows hold still while the user moves among them, unless the
    // event bufferer holds the keys for the row Enter is waiting for.
    if (!this.input.eventBufferer.isDeferringEvents) {
      this.controller.cancelQuery();
    }
    const stops = userPressedTab
      ? this.#keySelectables()
      : this.#rows
          .filter(r => this.#shows(r))
          .map(r => this.#selectablesIn(r)[0] ?? null);
    const current = userPressedTab
      ? this.#current()
      : (this.#selectablesIn(this.#rowOf(this.#current()))[0] ?? null);
    let at = stops.indexOf(current);
    if (current && at < 0 && !userPressedTab) {
      at = stops.findIndex(s => this.#rowOf(s) == this.#rowOf(current));
    }
    const last = stops.length - 1;
    let next;
    if (at < 0) {
      next = reverse ? last : 0;
    } else if (at == (reverse ? 0 : last)) {
      const wrapTo = reverse ? last : 0;
      next = this.allowEmptySelection ? -1 : wrapTo;
    } else {
      next = Math.max(0, Math.min(last, at + (reverse ? -amount : amount)));
    }
    this.#select(next < 0 ? null : stops[next]);
  }

  /** Leaves no row selected, and the field's text as it is. */
  clearSelection() {
    this.#select(null, { updateInput: false });
  }

  /** Stops naming a part as the field's active one. */
  removeAccessibleFocus() {
    this.#name(null);
  }

  /** @returns {?Element} the selected part, while it is in the list. */
  #current() {
    return this.#selected?.isConnected ? this.#selected : null;
  }

  /**
   * Selects `element`, a part a key can select, or nothing.
   *
   * @param {?Element} element
   * @param {object} [options]
   * @param {boolean} [options.updateInput] Whether the field shows the row's
   *   value; otherwise the field keeps its text and takes the row as what
   *   Enter acts on.
   * @param {boolean} [options.accessible] Whether the field names it as its
   *   active part.
   */
  #select(element, { updateInput = true, accessible = true } = {}) {
    const before = this.#current();
    if (before) {
      before.removeAttribute("selected");
      before.removeAttribute("aria-selected");
      const row = this.#rowOf(before);
      row?.removeAttribute("selected");
      row?.removeAttribute("descendant-selected");
    }
    const row = this.#rowOf(element);
    if (element) {
      element.setAttribute("selected", "");
      element.setAttribute("aria-selected", "true");
      row.toggleAttribute("selected", row.hasAttribute("row-selectable"));
      row.toggleAttribute("descendant-selected", element != row.option);
    }
    this.#selected = element;
    this.#name(accessible ? element : null);
    const result = row?.result ?? null;
    if (updateInput) {
      this.input.setValueFromResult({
        result,
        element,
        // A button stands for no address of its own.
        urlOverride: element?.classList.contains("urlbarView-button")
          ? ""
          : null,
      });
    } else {
      this.input.setResultForCurrentValue(result);
    }
    this.#drawFoot();
  }

  /**
   * Names `element` as the field's active part, for a screen reader.
   *
   * @param {?Element} element
   */
  #name(element) {
    const field = this.input.inputField;
    if (element) {
      element.id ||= newId("sval-launcher-part");
      field.setAttribute("aria-activedescendant", element.id);
    } else {
      field.removeAttribute("aria-activedescendant");
    }
  }

  /** @returns {Element[]} every part a key can select, in order. */
  #keySelectables() {
    return this.#rows
      .filter(r => this.#shows(r))
      .flatMap(r => this.#selectablesIn(r));
  }

  /**
   * @param {?Element} row
   * @returns {Element[]} the parts of `row` a key can select: its option,
   *   then its buttons and a provider's light parts.
   */
  #selectablesIn(row) {
    return row
      ? [...row.querySelectorAll(KEY_SELECTABLE)].filter(
          el => el.style.display != "none"
        )
      : [];
  }

  /**
   * @param {?Element} element
   * @returns {?Element} the row `element` is in.
   */
  #rowOf(element) {
    return element?.closest("sval-launcher-row") ?? null;
  }

  /**
   * @param {Element} row
   * @returns {boolean} whether `row` shows.
   */
  #shows(row) {
    return !row.hasAttribute("hidden");
  }

  #needOpen() {
    if (!this.isOpen) {
      throw new Error("SvalLauncherView: the list is closed");
    }
  }

  // ------------------------------------------------------------ open and close

  /**
   * Reopens the list for a click or the Launcher's command on the field:
   * on the empty field's rows, or, on text the user typed and left, the
   * rows it last showed while a new query refreshes them.
   *
   * @param {object} options
   * @param {Event} options.event What opens it.
   * @param {boolean} [options.suppressFocusBorder] Whether the field's focus
   *   ring stays off while the list shows.
   * @returns {boolean} whether it opened.
   */
  autoOpen({ event, suppressFocusBorder = true }) {
    if (!event || this.input.readOnly || this.input.inOverflowPanel) {
      return false;
    }
    const options = { event };
    const emptyOrAddress =
      !this.input.value || this.input.getAttribute("pageproxystate") == "valid";
    if (emptyOrAddress) {
      if (this.isOpen || !["mousedown", "command"].includes(event.type)) {
        return false;
      }
      if (!this.input.searchMode && this.#topSites) {
        this.onQueryResults(this.#topSites);
      }
    } else {
      if (!this.input.focused) {
        return false;
      }
      // A tab switch leaves the list open on another tab's text.
      if (this.isOpen && event.type != "tabswitch") {
        return false;
      }
      const sameText = this.#context?.searchString == this.input.value;
      const sameWidth =
        this.#widthOnClose == lastBox(this.input.parentElement).width;
      if (this.#rows.length && sameText && sameWidth) {
        options.allowAutofill = this.#context.allowAutofill;
      } else {
        const cached = this.#recent.find(
          c => c.searchString == this.input.value
        );
        if (cached) {
          this.onQueryResults(cached);
        }
      }
      // A results page's search terms are being refined, not left for an
      // address.
      const state = this.input.getBrowserState(
        lazy.SvalTabBrowser.of(this.window).selectedBrowser
      );
      if (state.persist?.shouldPersist) {
        options.allowAutofill = false;
      }
      this.controller.engagementEvent.discard();
      Object.assign(options, {
        searchString: this.input.value,
        autofillIgnoresSelection: true,
      });
      event.interactionType = "returned";
      const results = this.#context?.results;
      if (
        results?.length &&
        sameText &&
        results[0].type != lazy.UrlbarUtils.RESULT_TYPE.TIP
      ) {
        this.#open();
      }
    }
    this.input.startQuery(options);
    // The field's ring would flash before the list covers it.
    if (suppressFocusBorder) {
      this.input.setAttribute("suppress-focus-border", "");
    }
    return true;
  }

  #open() {
    const { input, panel } = this;
    if (input.hasAttribute("open")) {
      input.updateLayoutExtend();
      return;
    }
    this.controller.userSelectionBehavior = "none";
    panel.removeAttribute("action-override");
    this.#leaving = null;
    panel.removeAttribute("leaving");
    input.inputField.setAttribute("aria-expanded", "true");
    for (const el of [panel, input]) {
      el.setAttribute("open", "");
    }
    input.setAttribute("suppress-focus-border", "");
    this.toTop();
    if (!this.#edges) {
      const [topMarker, bottomMarker] = this.#list.ends;
      this.#edges = lazy.shadeScrollEdges(this.#list, {
        topMarker,
        bottomMarker,
        top: panel.top,
        bottom: panel.foot,
      });
    }
    this.window.addEventListener("blur", this);
    this.controller.notify(this.controller.NOTIFICATIONS.VIEW_OPEN);
    this.maybeRollupPopups();
  }

  /** Scrolls the list back to its first row, where each opening starts. */
  toTop() {
    this.#list.scrollTop = 0;
  }

  /** Closes the window's other popups as the list opens over them. */
  maybeRollupPopups() {
    if (
      this.input.inOverflowPanel ||
      !lazy.UrlbarPrefs.get("closeOtherPanelsOnOpen")
    ) {
      return;
    }
    const owner = this.window.docShell.treeOwner.QueryInterface(
      Ci.nsIInterfaceRequestor
    );
    owner.getInterface(Ci.nsIAppWindow).rollupAllPopups();
  }

  /**
   * Closes the list and ends its query.
   *
   * @param {object} [options]
   * @param {boolean} [options.elementPicked] Whether a pick closes it, which
   *   the floating Launcher closes on (`SvalLauncher`).
   * @param {boolean} [options.showFocusBorder] Whether the field's focus
   *   ring comes back.
   */
  close({ elementPicked = false, showFocusBorder = true } = {}) {
    this.controller.cancelQuery();
    // A pick blurs the field next, which takes the ring away.
    if (!elementPicked && showFocusBorder) {
      this.input.removeAttribute("suppress-focus-border");
    }
    if (!this.input.hasAttribute("open")) {
      // Closing a closed list ends its query and lets the field shrink.
      this.input.updateLayoutExtend();
      return;
    }
    this.#widthOnClose = lastBox(this.input.parentElement).width;
    // A search mode a selected row previewed ends with the selection.
    if (this.input.searchMode?.isPreview) {
      this.input.searchMode = null;
      lazy.SvalTabBrowser.of(this.window).userTypedValue = null;
    }
    this.resultMenu.hidePopup();
    this.#name(null);
    this.input.inputField.setAttribute("aria-expanded", "false");
    for (const el of [this.panel, this.input]) {
      el.removeAttribute("open");
    }
    // Closed without the field focused, as the page or another window took
    // the focus: the engagement it opened for is over without a pick.
    const { engagementEvent } = this.controller;
    if (!elementPicked && !this.input.focused) {
      engagementEvent.discard();
      engagementEvent.record(null, {});
    }
    this.window.removeEventListener("blur", this);
    this.controller.notify(this.controller.NOTIFICATIONS.VIEW_CLOSE, {
      elementPicked,
    });
    this.#leave();
  }

  /**
   * Keeps a docked list that closed showing until its card has shrunk
   * back into the pill (`sval-launcher.css`). A floating one leaves with the
   * float (`SvalLauncher`).
   */
  #leave() {
    const { panel } = this;
    panel.setAttribute("leaving", "");
    const slides = panel.card.getAnimations().map(slide => slide.finished);
    const leaving = Promise.allSettled(slides);
    this.#leaving = leaving;
    leaving.then(() => {
      if (this.#leaving === leaving) {
        this.#leaving = null;
        panel.removeAttribute("leaving");
      }
    });
  }

  /** Takes every row out. */
  clear() {
    for (const row of this.#rows) {
      this.#forget(row);
    }
    this.#rows = [];
    this.#list.replaceChildren();
    this.visibleResults = [];
    this.input.toggleAttribute("noresults", true);
    this.clearSelection();
  }

  // ------------------------------------------------------------ the controller

  onQueryStarted() {
    this.#warmWords();
    this.#cancelled = false;
    this.#updated = false;
    this.window.clearTimeout(this.#staleTimer);
    this.#staleTimer = this.window.setTimeout(() => {
      this.#staleTimer = null;
      this.#dropStale();
    }, lazy.UrlbarPrefs.get("removeStaleRowsTimeout"));
  }

  /**
   * Has the words most rows show, and the line under them, ready before
   * the rows are drawn, so a row shows them in its first frame.
   */
  #warmWords() {
    const words = [
      { id: "urlbar-result-action-visit" },
      { id: "urlbar-result-action-switch-tab" },
      { id: "urlbar-result-action-move-tab-to-split-view" },
      { id: "urlbar-result-action-search-in-private" },
      ...lazy.COMMON_WORDS.map(id => ({ id })),
    ];
    // Before the search service is up, its engines are not known; a later
    // query has them ready.
    if (lazy.SearchService.hasSuccessfullyInitialized) {
      const { defaultEngine, defaultPrivateEngine } = lazy.SearchService;
      for (const engine of new Set([defaultEngine, defaultPrivateEngine])) {
        if (engine) {
          words.push({
            id: "urlbar-result-action-search-w-engine",
            args: { engine: engine.name },
          });
        }
      }
    }
    this.#l10n
      .ensureAll(words)
      .catch(err =>
        lazy.SvalLog.error(
          `the list's words failed: ${lazy.describeError(err)}`
        )
      );
  }

  onQueryCancelled() {
    this.#cancelled = true;
    this.window.clearTimeout(this.#staleTimer);
    this.#staleTimer = null;
  }

  onQueryFinished() {
    this.window.clearTimeout(this.#staleTimer);
    this.#staleTimer = null;
    if (this.#cancelled) {
      return;
    }
    if (this.#updated) {
      this.#dropStale();
      return;
    }
    this.clear();
    // A search mode with nothing found keeps the list open on its field.
    if (!this.input.searchMode) {
      this.close();
    }
  }

  /**
   * Draws a batch of the query's results.
   *
   * @param {UrlbarQueryContext} context
   */
  onQueryResults(context) {
    this.#remember(context);
    this.#context = context;
    if (!this.isOpen) {
      this.clear();
    }
    this.#updated = true;
    this.#draw(context.results);

    const [first] = context.results;
    if (context.lastResultCount == 0) {
      this.#select(null, { updateInput: false });
    }
    if (!this.#current()) {
      if (first.heuristic || first.providerName == lazy.ANSWER_PROVIDER) {
        // Enter's row, the heuristic or the answer card above it, is
        // selected for the keys, and named for a screen reader only once
        // the user has moved with the arrows.
        this.#select(this.getFirstSelectableElement(), {
          updateInput: false,
          accessible: this.controller._userSelectionBehavior == "arrow",
        });
      } else if (
        first.payload.providesSearchMode &&
        context.trimmedSearchString != "@"
      ) {
        // A search mode's offer typed in full is what Tab enters, while
        // Enter still acts on the text.
        this.input.setResultForCurrentValue(first);
      }
    }
    // A row drawn again takes a new id, which the field's active part
    // follows.
    const current = this.#current();
    const named = this.input.inputField.getAttribute("aria-activedescendant");
    if (current && named && named != current.id) {
      this.#name(current);
    }
    this.#open();
    if (first.heuristic) {
      // The field's text shows a search alias as one, or stops showing one.
      this.input.formatValue();
    }
    // A provider that holds the keys back until its rows show is released
    // once they do.
    for (const result of context.results) {
      context.deferUserSelectionProviders.delete(result.providerName);
    }
  }

  /**
   * Takes out the row of a result the query dropped, as ⇧Delete or a row's
   * menu does, and selects the row that takes its place.
   *
   * @param {number} index
   */
  onQueryResultRemoved(index) {
    const row = this.#rows[index];
    const wasSelected = row == this.#rowOf(this.#current());
    this.#forget(row);
    this.#rows.splice(index, 1);
    row.remove();
    this.#finish();
    if (wasSelected) {
      const left = this.#context.results.length;
      if (left) {
        this.selectedRowIndex = Math.min(index, left - 1);
      }
    }
  }

  /**
   * Keeps `context` for reopening on its text, or as the empty field's
   * rows when the top sites answered it.
   *
   * @param {UrlbarQueryContext} context
   */
  #remember(context) {
    if (!context.results.length) {
      return;
    }
    if (!context.searchString) {
      if (
        context.results.some(r => r.providerName == "UrlbarProviderTopSites")
      ) {
        this.#topSites = context;
      }
      return;
    }
    this.#recent = [
      context,
      ...this.#recent.filter(c => c.searchString != context.searchString),
    ].slice(0, CACHED_QUERIES);
  }

  // ------------------------------------------------------------ drawing rows

  /**
   * Draws `results` over the rows: each row the same provider answered last
   * time takes its new result in place, in order, while the rest are
   * stale. A result whose place `suggestedIndex` fixes waits hidden, with
   * every new row after it, if its row could not stand at that place yet.
   *
   * @param {UrlbarResult[]} results
   */
  #draw(results) {
    const queue = [...results];
    let shownSpan = 0;
    let waiting = false;
    let sawSuggestion = false;
    for (const row of this.#rows) {
      if (this.#shows(row)) {
        shownSpan += lazy.UrlbarUtils.getSpanForResult(row.result);
      }
      const next = queue[0];
      sawSuggestion ||= !row.result.heuristic && isSuggestion(row.result);
      if (!waiting && next && this.#canTake(row.result, next, sawSuggestion)) {
        queue.shift();
        this.#fill(row, next);
        continue;
      }
      if (next?.hasSuggestedIndex || row.result.hasSuggestedIndex) {
        waiting = true;
      }
      row.setAttribute("stale", "true");
    }
    for (const result of queue) {
      if (!waiting && result.hasSuggestedIndex) {
        // A group's place is known only once the rest are; a fixed place
        // is right only if the row lands on it now.
        const place =
          result.suggestedIndex >= 0
            ? Math.min(results.length - 1, result.suggestedIndex)
            : Math.max(0, results.length + result.suggestedIndex);
        waiting =
          result.isSuggestedIndexRelativeToGroup || this.#rows.length != place;
      }
      const row = this.#createRow();
      this.#rows.push(row);
      this.#list.append(row);
      this.#fill(row, result);
      const span = shownSpan + lazy.UrlbarUtils.getSpanForResult(result);
      if (!waiting && span <= this.#context.maxResults) {
        shownSpan = span;
      } else {
        row.toggleAttribute("hidden", true);
      }
    }
    this.#finish();
  }

  /**
   * Whether a row showing `old` takes `next` in place: Enter's row always
   * does, as does the answer card above it, which is always the first row;
   * another only from the same provider, at the same fixed place, and a
   * search suggestion over a row that is not one only once a suggestion has
   * been seen above.
   *
   * @param {UrlbarResult} old
   * @param {UrlbarResult} next
   * @param {boolean} sawSuggestion
   * @returns {boolean}
   */
  #canTake(old, next, sawSuggestion) {
    if (next.heuristic || next.providerName == lazy.ANSWER_PROVIDER) {
      return true;
    }
    if (
      old.providerName != next.providerName ||
      old.hasSuggestedIndex != next.hasSuggestedIndex ||
      (next.hasSuggestedIndex && old.suggestedIndex != next.suggestedIndex)
    ) {
      return false;
    }
    return (
      isSuggestion(old) == isSuggestion(next) ||
      (isSuggestion(next) && sawSuggestion)
    );
  }

  /** Takes out the stale rows and shows the ones that waited. */
  #dropStale() {
    this.#rows = this.#rows.filter(row => {
      if (row.hasAttribute("stale")) {
        this.#forget(row);
        row.remove();
        return false;
      }
      row.removeAttribute("hidden");
      return true;
    });
    this.#finish();
  }

  /**
   * What every change of the rows ends with: their indexes, the results
   * shown, their headings and sections, Sval's parts, and the line under
   * the list.
   */
  #finish() {
    this.visibleResults = [];
    let heading = null;
    let onlySearches = true;
    this.#rows.forEach((row, index) => {
      const { result } = row;
      result.rowIndex = index;
      const shown = this.#shows(row);
      if (shown) {
        this.visibleResults.push(result);
        onlySearches &&= result.heuristic || isSuggestion(result);
      }
      // A section shows its heading once, over its first row shown; Search
      // suggestions has none until something else is listed above it.
      let label = null;
      if (
        shown &&
        !(isSuggestion(result) && !isRecentSearch(result) && onlySearches)
      ) {
        label = this.#headingOf(result);
      }
      if (
        label &&
        !result.hideRowLabel &&
        !lazy.ObjectUtils.deepEqual(label, heading)
      ) {
        row.heading = label;
        heading = label;
      } else {
        row.heading = null;
      }
      this.#drawParts(row);
    });
    this.input.toggleAttribute("noresults", !this.visibleResults.length);
    this.#layOut();
    this.#drawFoot();
  }

  /**
   * @param {UrlbarResult} result
   * @returns {?object} the heading of `result`'s section, as `{id, args}`.
   */
  #headingOf(result) {
    if (!lazy.UrlbarPrefs.get("groupLabels.enabled")) {
      return null;
    }
    const sval = lazy.SvalLauncherSections.rowLabel(result, this.#context);
    if (sval !== undefined) {
      return sval;
    }
    return result.rowLabel ?? null;
  }

  /**
   * Lays the rows out in their sections: each row with a heading starts a
   * section, which holds it and the rows after it up to the next heading,
   * and the rows before the first heading are the list's own. An element
   * already in its place stays.
   */
  #layOut() {
    const loose = [];
    const sections = [];
    for (const row of this.#rows) {
      if (row.heading) {
        sections.push({ heading: row.heading, rows: [row] });
      } else {
        (sections.at(-1)?.rows ?? loose).push(row);
      }
    }
    const kept = [...this.#list.children].filter(
      el => el.localName == "sval-launcher-section"
    );
    const sectionElements = sections.map(({ heading, rows }, i) => {
      let section = kept[i];
      if (!section) {
        section = this.#element("sval-launcher-section");
        section.setAttribute("role", "group");
      }
      if (!lazy.ObjectUtils.deepEqual(section.heading, heading)) {
        section.heading = heading;
        this.#l10n.setElementL10n(section, { ...heading, attribute: "label" });
      }
      this.#place(section, rows);
      return section;
    });
    this.#place(this.#list, [...loose, ...sectionElements]);
  }

  /**
   * Makes `children` the children of `container`, in order, moving only
   * those out of place.
   *
   * @param {Element} container
   * @param {Element[]} children
   */
  #place(container, children) {
    children.forEach((child, i) => {
      if (container.children[i] !== child) {
        container.insertBefore(child, container.children[i] ?? null);
      }
    });
    while (container.children.length > children.length) {
      container.lastElementChild.remove();
    }
  }

  /** @returns {Element} a new row, with no option yet. */
  #createRow() {
    const row = this.#element("sval-launcher-row");
    // The row is a frame: its option and buttons are the list's items.
    row.setAttribute("role", "presentation");
    row.parts = new Map();
    row.buttons = new Map();
    row.roots = [];
    return row;
  }

  /**
   * Takes `row`'s shadow roots out of the document's translation.
   *
   * @param {Element} row
   */
  #forget(row) {
    for (const root of row.roots) {
      this.document.l10n.disconnectRoot(root);
    }
    row.roots = [];
  }

  /**
   * @param {string} tag
   * @param {string} [className]
   * @param {Node} [into]
   * @returns {Element} a new element, appended to `into`.
   */
  #element(tag, className = "", into = null) {
    const el = this.document.createElementNS(XHTML, tag);
    if (className) {
      el.className = className;
    }
    into?.append(el);
    return el;
  }

  /**
   * @param {UrlbarResult} result
   * @returns {string} how `result`'s row is built: by its provider's
   *   template, with a body, or as a line.
   */
  #shapeOf(result) {
    if (result.type == lazy.UrlbarUtils.RESULT_TYPE.DYNAMIC) {
      return `dynamic:${result.providerName}:${result.payload.dynamicType}`;
    }
    return result.isRichSuggestion ? "rich" : "line";
  }

  /**
   * Whether `row`, showing `old`, needs new parts for `next`: another
   * shape or template, Enter's row for another, or an open tab's row for
   * another kind.
   *
   * @param {UrlbarResult} old
   * @param {UrlbarResult} next
   * @returns {boolean}
   */
  #needsParts(old, next) {
    if (
      !old ||
      this.#shapeOf(old) != this.#shapeOf(next) ||
      old.heuristic != next.heuristic ||
      (old.type == lazy.UrlbarUtils.RESULT_TYPE.TAB_SWITCH &&
        next.type != old.type)
    ) {
      return true;
    }
    if (next.type == lazy.UrlbarUtils.RESULT_TYPE.DYNAMIC) {
      const provider = this.controller.manager.getProvider(next.providerName);
      return !lazy.ObjectUtils.deepEqual(
        provider.getViewTemplate(old),
        provider.getViewTemplate(next)
      );
    }
    return false;
  }

  /**
   * Shows `result` in `row`.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  #fill(row, result) {
    const old = row.result;
    row.result = result;
    row.removeAttribute("stale");
    row.id = newId("sval-launcher-row");
    if (this.#needsParts(old, result)) {
      this.#newOption(row, result);
    }
    row.option.id = `${row.id}-option`;
    this.#fillButtons(row, old, result);
    if (result.type == lazy.UrlbarUtils.RESULT_TYPE.DYNAMIC) {
      this.#mark(row, "type", "dynamic");
      this.#fillDynamic(row, result).catch(err =>
        lazy.SvalLog.error(`a row failed: ${lazy.describeError(err)}`)
      );
      return;
    }
    this.#fillLine(row, result);
  }

  /**
   * Gives `row` a new option with the parts `result`'s shape has.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  #newOption(row, result) {
    this.#forget(row);
    row.option?.remove();
    row.parts.clear();
    row.sval = null;
    for (const attr of [...row.attributes]) {
      if (!ROW_KEEPS.has(attr.name)) {
        row.removeAttribute(attr.name);
      }
    }
    const option = new SvalLauncherOption();
    row.option = option;
    row.prepend(option);
    // A row moves into its section after it is drawn; the root stays in
    // the document's translation through the move (`sval-launcher.mjs`).
    this.document.l10n.connectRoot(option.shadowRoot);
    row.roots.push(option.shadowRoot);
    // Overflow events stay in the shadow root they start in.
    option.shadowRoot.addEventListener("overflow", this);
    option.shadowRoot.addEventListener("underflow", this);

    if (result.type == lazy.UrlbarUtils.RESULT_TYPE.DYNAMIC) {
      this.#buildTemplate(row, result);
      return;
    }
    const root = option.shadowRoot;
    const rich = result.isRichSuggestion;
    let line = root;
    if (rich) {
      // An icon, then a body: the line, a description, and a bottom line.
      this.#part(row, "favicon", "img", "urlbarView-favicon", root);
      this.#element("span", "urlbarView-type-icon", root);
      const body = this.#element("span", "urlbarView-row-body", root);
      const bodyTop = this.#element("div", "urlbarView-row-body-top", body);
      line = this.#element("div", "urlbarView-row-body-top-no-wrap", bodyTop);
      this.#lineParts(row, line);
      this.#part(row, "url", "span", "urlbarView-url", bodyTop);
      this.#part(
        row,
        "description",
        "div",
        "urlbarView-row-body-description",
        body
      );
      this.#part(row, "bottom", "div", "urlbarView-row-body-bottom", body);
      return;
    }
    line = this.#element("span", "urlbarView-no-wrap", root);
    this.#part(row, "favicon", "img", "urlbarView-favicon", line);
    this.#element("span", "urlbarView-type-icon", line);
    this.#lineParts(row, line);
    this.#part(row, "url", "span", "urlbarView-url", root);
  }

  /**
   * The parts of a row's first line after its icon: a tail suggestion's
   * spacer, the title, the tags, the separator and what Enter does.
   *
   * @param {Element} row
   * @param {Element} line
   */
  #lineParts(row, line) {
    // A tail suggestion's start: the engine's mark, after room as wide as
    // what was typed, so the ending lines up under it.
    const tail = this.#part(
      row,
      "tail",
      "span",
      "urlbarView-tail-prefix",
      line
    );
    // The title's label is the whole suggestion, so a screen reader hears
    // no mark before it.
    tail.setAttribute("aria-hidden", "true");
    this.#part(row, "tailText", "span", "urlbarView-tail-prefix-string", tail);
    this.#part(row, "tailChar", "span", "urlbarView-tail-prefix-char", tail);
    this.#part(
      row,
      "title",
      "span",
      "urlbarView-title urlbarView-overflowable",
      line
    );
    this.#element("span", "urlbarView-tags urlbarView-overflowable", line);
    this.#element("span", "urlbarView-title-separator", line);
    this.#part(row, "action", "span", "urlbarView-action", line);
  }

  /**
   * @param {Element} row
   * @param {string} key
   * @param {string} tag
   * @param {string} className
   * @param {Node} into
   * @returns {Element} a new part of `row`, kept by `key`.
   */
  #part(row, key, tag, className, into) {
    const el = this.#element(tag, className, into);
    row.parts.set(key, el);
    return el;
  }

  /**
   * Sets an attribute of what a row shows on the row, which draws its
   * frame, and on its option, which draws its parts.
   *
   * @param {Element} row
   * @param {string} attr
   * @param {string|boolean} value A string, or whether the attribute is on.
   */
  #mark(row, attr, value) {
    for (const el of [row, row.option]) {
      if (typeof value == "string") {
        el.setAttribute(attr, value);
      } else {
        el.toggleAttribute(attr, value);
      }
    }
  }

  /**
   * @param {Element} row
   * @param {boolean} selectable Whether a key and the mouse select it.
   */
  #setSelectable(row, selectable) {
    row.toggleAttribute("row-selectable", selectable);
    row.option.toggleAttribute("selectable", selectable);
    if (selectable) {
      row.option.setAttribute("role", "option");
    } else if (row.option.getAttribute("role") == "option") {
      row.option.removeAttribute("role");
    }
  }

  /**
   * Fills a row that is not a provider's own: its kind, icon, title, and
   * the address or what Enter does.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  #fillLine(row, result) {
    const { RESULT_TYPE, RESULT_SOURCE, ICON } = lazy.UrlbarUtils;
    const { payload } = result;
    const parts = row.parts;

    let type;
    if (
      result.type == RESULT_TYPE.SEARCH &&
      !payload.providesSearchMode &&
      !payload.inPrivateWindow
    ) {
      type = result.isRichSuggestion ? "rich-search" : "search";
    } else if (result.type == RESULT_TYPE.TAB_SWITCH) {
      type = "switchtab";
    } else if (result.type == RESULT_TYPE.TIP) {
      type = "tip";
      this.#mark(row, "tip-type", payload.type);
    } else if (result.source == RESULT_SOURCE.BOOKMARKS) {
      type = "bookmark";
    } else if (result.providerName == "UrlbarProviderInputHistory") {
      type = "adaptive-history";
    } else {
      type = lazy.UrlbarUtils.searchEngagementTelemetryType(result);
    }
    this.#mark(row, "type", type);

    let icon = payload.icon;
    if (
      result.source == RESULT_SOURCE.HISTORY &&
      result.type == RESULT_TYPE.SEARCH
    ) {
      icon = ICON.HISTORY;
    }
    icon ||=
      result.type == RESULT_TYPE.SEARCH ? ICON.SEARCH_GLASS : ICON.DEFAULT;
    parts.get("favicon").src = icon;

    const title = parts.get("title");
    this.#fillTitle(title, result);
    const tail = payload.tail && payload.tailOffsetIndex > 0;
    this.#mark(row, "tail-suggestion", !!tail);
    if (tail) {
      parts.get("tailText").textContent = payload.suggestion.slice(
        0,
        payload.tailOffsetIndex
      );
      parts.get("tailChar").textContent = payload.tailPrefix;
      // The title holds the tail alone; a screen reader hears the whole.
      title.setAttribute("aria-label", payload.suggestion);
    } else {
      title.removeAttribute("aria-label");
    }
    this.#tooltip(
      title,
      result.getDisplayableValueAndHighlights("title").value
    );

    // What Enter does, and whether the address shows.
    const action = parts.get("action");
    let actionL10n = null;
    let actionText = null;
    let visit = false;
    let showUrl = false;
    if (result.type == RESULT_TYPE.TAB_SWITCH) {
      action.classList.add("urlbarView-switchToTab");
      // Into a split whose panes do not show the page, the tab moves.
      const split = lazy.SvalTabBrowser.of(this.window).selectedTab.splitview;
      const moves =
        split &&
        !split.tabs.some(
          tab => tab.linkedBrowser.currentURI.spec === payload.url
        );
      actionL10n = {
        id: moves
          ? "urlbar-result-action-move-tab-to-split-view"
          : "urlbar-result-action-switch-tab",
      };
      showUrl = true;
    } else if (result.type == RESULT_TYPE.SEARCH) {
      if (payload.inPrivateWindow) {
        actionL10n = payload.isPrivateEngine
          ? {
              id: "urlbar-result-action-search-in-private-w-engine",
              args: { engine: payload.engine },
            }
          : { id: "urlbar-result-action-search-in-private" };
      } else if (!payload.providesSearchMode && !result.isRichSuggestion) {
        // A suggestion's card names no engine: the hint teaches Enter.
        actionL10n = {
          id: "urlbar-result-action-search-w-engine",
          args: { engine: payload.engine },
        };
      }
    } else if (result.type == RESULT_TYPE.OMNIBOX) {
      actionText = payload.content;
    } else if (result.type != RESULT_TYPE.TIP) {
      visit =
        result.heuristic &&
        !!payload.url &&
        result.providerName != "UrlbarProviderHistoryUrlHeuristic" &&
        !result.autofill?.noVisitAction;
      showUrl = !visit && !payload.providesSearchMode;
    }
    if (visit) {
      actionL10n = { id: "urlbar-result-action-visit" };
    }
    if (actionL10n) {
      this.#l10n.setElementL10n(action, actionL10n);
    } else {
      this.#l10n.removeElementL10n(action);
      action.textContent = actionText ?? "";
    }
    this.#mark(row, "has-action", !!(actionL10n || actionText));
    title.toggleAttribute("is-url", visit);
    if (visit) {
      title.removeAttribute("dir");
    } else {
      title.setAttribute("dir", "auto");
    }

    this.#setSelectable(row, result.type != RESULT_TYPE.TIP);
    // A Favorite's page open in a tab is Firefox's switch-to-tab row, which
    // wears the star the Favorite's other rows do. Favorites are not in
    // Places, so `SvalFavoritesProvider` says which pages are.
    this.#mark(
      row,
      "sval-favorite",
      result.type == RESULT_TYPE.TAB_SWITCH &&
        lazy.SvalFavoritesProvider.nameOf(payload.url) !== null
    );

    if (result.isRichSuggestion) {
      this.#fillRich(row, result);
    }

    this.#mark(row, "has-url", showUrl);
    const url = parts.get("url");
    if (showUrl) {
      let { value, highlights } = result.getDisplayableValueAndHighlights(
        "url",
        { tokens: this.#context.tokens, isURL: true }
      );
      this.#tooltip(url, value);
      if (lazy.UrlbarUtils.isTextDirectionRTL(value, this.window)) {
        // An address with its scheme cut reads right to left from its
        // first strong character, so a left-to-right mark leads it.
        value = `‎${value}`;
        highlights = highlights.map(([start, count]) => [start + 1, count]);
      }
      lazy.UrlbarUtils.addTextContentWithHighlights(url, value, highlights);
    } else {
      url.textContent = "";
      this.#tooltip(url, "");
    }
  }

  /**
   * Writes `result`'s title: its own words, a search mode's offer, or its
   * title with what was typed in bold.
   *
   * @param {Element} title
   * @param {UrlbarResult} result
   */
  #fillTitle(title, result) {
    const { payload } = result;
    if (payload.titleL10n) {
      this.#l10n.setElementL10n(title, payload.titleL10n);
      return;
    }
    if (payload.text) {
      title.textContent = payload.text;
      return;
    }
    if (payload.providesSearchMode) {
      let l10n;
      if (result.type == lazy.UrlbarUtils.RESULT_TYPE.RESTRICT) {
        const words = payload.l10nRestrictKeywords;
        l10n = {
          id: "urlbar-result-search-with-local-search-mode",
          args: {
            keywords: words.map(w => `@${w.toLowerCase()}`).join(", "),
            localSearchMode: words[0].toLowerCase(),
          },
        };
      } else if (
        result.providerName == "UrlbarProviderTokenAliasEngines" &&
        this.#engineKeywordsNamed()
      ) {
        l10n = {
          id: "urlbar-result-search-with-engine-keywords",
          args: { keywords: payload.keywords, engine: payload.engine },
        };
      } else {
        l10n = {
          id: "urlbar-result-action-search-w-engine",
          args: { engine: payload.engine },
        };
      }
      this.#l10n.setElementL10n(title, l10n);
      return;
    }
    this.#l10n.removeElementL10n(title);
    const { value, highlights } = result.getDisplayableValueAndHighlights(
      "title",
      { tokens: this.#context.tokens }
    );
    lazy.UrlbarUtils.addTextContentWithHighlights(title, value, highlights);
  }

  /**
   * @returns {boolean} whether an engine's offer names its keywords
   *   (`searchRestrictKeywords.featureGate`).
   */
  #engineKeywordsNamed() {
    return lazy.UrlbarPrefs.getScotchBonnetPref(
      "searchRestrictKeywords.featureGate"
    );
  }

  /**
   * Fills the body of a row that has one: its image's size, its
   * description and its bottom line.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  #fillRich(row, result) {
    const { payload } = result;
    this.#mark(row, "rich-suggestion", true);
    const favicon = row.parts.get("favicon");
    const size = result.richSuggestionIconSize;
    for (const el of [row, row.option, favicon]) {
      if (size) {
        el.setAttribute("icon-size", size);
      } else {
        el.removeAttribute("icon-size");
      }
    }
    const description = row.parts.get("description");
    if (payload.descriptionL10n) {
      this.#l10n.setElementL10n(description, payload.descriptionL10n);
    } else {
      this.#l10n.removeElementL10n(description);
      description.textContent = payload.description ?? "";
    }
    const bottom = row.parts.get("bottom");
    if (payload.bottomTextL10n) {
      this.#l10n.setElementL10n(bottom, payload.bottomTextL10n);
    } else {
      this.#l10n.removeElementL10n(bottom);
    }
  }

  /**
   * Builds a provider's row from its template: its root is the option, and
   * the rest are the option's parts.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  #buildTemplate(row, result) {
    const provider = this.controller.manager.getProvider(result.providerName);
    const { dynamicType } = result.payload;
    const classes = new Set();
    const build = (el, node, parts) => {
      this.#applyUpdate(el, node);
      for (const c of node.classList ?? []) {
        classes.add(c);
      }
      if (node.overflowable) {
        el.classList.add("urlbarView-overflowable");
      }
      if (node.name) {
        el.setAttribute("name", node.name);
        el.classList.add(`urlbarView-dynamic-${dynamicType}-${node.name}`);
        row.parts.set(node.name, el);
      }
      for (const childNode of node.children ?? []) {
        const child = this.#element(childNode.tag, "", parts);
        build(child, childNode, child);
      }
    };
    build(row.option, provider.getViewTemplate(result), row.option.shadowRoot);
    this.#mark(row, "has-url", classes.has("urlbarView-url"));
    this.#mark(row, "has-action", classes.has("urlbarView-action"));
    this.#setSelectable(row, row.option.hasAttribute("selectable"));
    // The row draws the divider above "New workspace…".
    row.toggleAttribute("sval-new", row.option.hasAttribute("sval-new"));
  }

  /**
   * Fills a provider's row from its update: each named part's attributes,
   * style and words.
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   */
  async #fillDynamic(row, result) {
    this.#mark(row, "dynamicType", result.payload.dynamicType);
    const ids = new Map();
    for (const [key, el] of row.parts) {
      el.id = `${row.id}-${key}`;
      ids.set(key, el.id);
    }
    const provider = this.controller.manager.getProvider(result.providerName);
    const update = await provider.getViewUpdate(result, ids);
    if (row.result != result) {
      return;
    }
    for (const [key, change] of Object.entries(update)) {
      const el = row.parts.get(key);
      if (!change || !el) {
        continue;
      }
      this.#applyUpdate(el, change);
      for (const [property, value] of Object.entries(change.style ?? {})) {
        if (property.includes("-")) {
          el.style.setProperty(property, value);
        } else {
          el.style[property] = value;
        }
      }
      if (change.l10n) {
        this.#l10n.setElementL10n(el, change.l10n);
      } else if ("textContent" in change) {
        this.#l10n.removeElementL10n(el);
        lazy.UrlbarUtils.addTextContentWithHighlights(
          el,
          change.textContent,
          change.highlights
        );
        drawFractions(el, change.fractions);
      }
    }
  }

  /**
   * Sets a template's or an update's attributes, dataset and classes on
   * `el`. A null attribute or dataset value takes it away, and an id is the
   * view's alone.
   *
   * @param {Element} el
   * @param {object} change
   */
  #applyUpdate(el, change) {
    for (const [attr, value] of Object.entries(change.attributes ?? {})) {
      if (attr == "id" || value === undefined) {
        continue;
      }
      if (value === null) {
        el.removeAttribute(attr);
      } else if (typeof value == "boolean") {
        el.toggleAttribute(attr, value);
      } else {
        el.setAttribute(attr, value);
      }
    }
    for (const [key, value] of Object.entries(change.dataset ?? {})) {
      if (value === null) {
        delete el.dataset[key];
      } else if (value !== undefined) {
        el.dataset[key] = value;
      }
    }
    if (change.classList) {
      el.className = change.classList.join(" ");
    }
  }

  /**
   * Gives `row` the buttons beside its option: a tip's, and the menu's
   * when its result has commands. A row keeps its buttons while they stay
   * the same.
   *
   * @param {Element} row
   * @param {?UrlbarResult} old
   * @param {UrlbarResult} result
   */
  #fillButtons(row, old, result) {
    const tips = result.payload.buttons ?? [];
    tips.forEach((button, i) => (button.name ??= String(i)));
    const menu = !!this.#commandsOf(result);
    if (
      old &&
      menu == row.buttons.has("result-menu") &&
      lazy.ObjectUtils.deepEqual(old.payload.buttons, result.payload.buttons)
    ) {
      return;
    }
    for (const button of row.buttons.values()) {
      button.remove();
    }
    row.buttons.clear();
    for (const button of tips) {
      this.#button(row, button.name, button);
    }
    if (menu) {
      const button = this.#button(row, "result-menu", {
        l10n: { id: "urlbar-result-menu-button" },
      });
      button.classList.add("urlbarView-button-menu");
      button.toggleAttribute(
        "keyboard-inaccessible",
        !lazy.UrlbarPrefs.get("resultMenu.keyboardAccessible")
      );
    }
  }

  /**
   * @param {Element} row
   * @param {string} key
   * @param {object} button A tip's button (`payload.buttons`), or the menu's.
   * @param {object} [button.l10n] Its words.
   * @param {string} [button.url] What it opens.
   * @param {string} [button.command] What it runs.
   * @param {string} [button.input] What it types.
   * @param {string} [button.label] The small label of a form of the answer
   *   card (`SvalCalculatorProvider`), drawn before its `value`.
   * @param {string} [button.value] A form's words.
   * @param {Array<[number, number]>} [button.fractions] Where `value`'s
   *   fractions sit, which the button draws as fractions.
   * @param {boolean} [button.keyboardInaccessible] Whether only the mouse
   *   reaches it.
   * @returns {Element} a new button of `row`, after its option.
   */
  #button(
    row,
    key,
    {
      l10n,
      url,
      command,
      input,
      label,
      value: words,
      fractions = [],
      keyboardInaccessible,
    }
  ) {
    const button = this.#element(
      "span",
      `urlbarView-button urlbarView-button-${key}`,
      row
    );
    button.setAttribute("role", "button");
    button.toggleAttribute("keyboard-inaccessible", !!keyboardInaccessible);
    if (words !== undefined) {
      button.classList.add("sval-answer-form");
      this.#element("span", "sval-answer-form-label", button).textContent =
        label;
      const value = this.#element("span", "sval-answer-form-value", button);
      value.textContent = words;
      drawFractions(value, fractions);
    }
    button.id = `${row.id}-button-${key}`;
    button.dataset.name = key;
    for (const [field, value] of Object.entries({ url, command, input })) {
      if (value) {
        button.dataset[field] = value;
      }
    }
    if (l10n) {
      this.#l10n.setElementL10n(button, l10n);
    }
    row.buttons.set(key, button);
    return button;
  }

  // ------------------------------------------------------------ Sval's parts

  /**
   * Draws the parts a row shows at its end, the chip, mark and hint, and
   * names its option for a screen reader, once for each result it shows.
   *
   * @param {Element} row
   */
  #drawParts(row) {
    const { result, option } = row;
    const root = option.shadowRoot;
    if (row.sval?.result === result && root.contains(row.sval.end)) {
      return;
    }
    row.sval?.end.remove();
    const described = lazy.describeRow(result, this.window);
    this.#mark(row, "sval-tab", lazy.SvalLauncherTabs.isTab(result));
    for (const attr of ["sval-kind", "sval-icon", "sval-swatch", "sval-mark"]) {
      row.removeAttribute(attr);
      option.removeAttribute(attr);
    }
    option.style.removeProperty("--sval-row-icon");
    lazy.paintColor(option, null);
    const dynamic = result.type == lazy.UrlbarUtils.RESULT_TYPE.DYNAMIC;
    if (!dynamic) {
      for (const attr of [
        "aria-description",
        "aria-keyshortcuts",
        "aria-label",
        "data-l10n-id",
        "data-l10n-args",
      ]) {
        option.removeAttribute(attr);
      }
    }
    if (!described) {
      row.sval = null;
      return;
    }
    this.#mark(row, "sval-kind", described.kind);
    if (described.icon) {
      option.setAttribute("sval-icon", described.icon);
      option.style.setProperty(
        "--sval-row-icon",
        `var(--sval-icon-${described.icon})`
      );
    }
    if (described.swatch !== null) {
      option.setAttribute("sval-swatch", "");
      if (described.swatch) {
        lazy.paintColor(option, described.swatch);
      }
    }
    if (described.kind == "split-choice") {
      // The tab's favicon, found as its row in the panel finds it.
      this.window.SvalPanel?.fillTabIcon(
        row.parts.get("icon") ?? row.parts.get("favicon"),
        result.payload.choiceId,
        result.payload.choiceUrl
      );
    }

    const end = this.#element("span", "sval-launcher-end", root);
    end.setAttribute("aria-hidden", "true");
    if (described.chip) {
      end.append(lazy.chipElement(this.document, described.chip));
    }
    if (described.mark) {
      // Sval's marks stand for the favicon's badge.
      option.setAttribute("sval-mark", described.mark);
      this.#element("span", "sval-mark", end).dataset.mark = described.mark;
    }
    const hint = this.#element("span", "sval-launcher-hint", end);
    const verb = this.#element("span", "sval-launcher-hint-verb", hint);
    // From the cache: a row is drawn again on every key, and words that
    // come in a frame later would flicker.
    this.#l10n.setElementL10n(verb, described.hint);
    this.#element("kbd", "sval-keycap", hint).textContent =
      lazy.keycap("VK_RETURN");
    row.sval = { result, end };

    if (!dynamic) {
      this.#nameOption(row, result, described).catch(err =>
        lazy.SvalLog.error(`naming a row failed: ${lazy.describeError(err)}`)
      );
    }
  }

  /**
   * Names a row's option for a screen reader (`SvalLauncherRows.accessOf`):
   * an open tab with its workspace (launcher spec §7), and every row with
   * the keys the line under the list shows for it, once their words are in,
   * if the row still shows the same result. A command's row names its own
   * key (`SvalLauncherCommands`).
   *
   * @param {Element} row
   * @param {UrlbarResult} result
   * @param {object} described
   */
  async #nameOption(row, result, described) {
    const ids = lazy.meaningIds(described);
    const meanings = ids.length
      ? await this.document.l10n.formatValues(ids.map(id => ({ id })))
      : [];
    if (row.sval?.result !== result) {
      return;
    }
    const { option } = row;
    const { keyshortcuts, description } = lazy.accessOf(described, meanings);
    if (keyshortcuts) {
      option.setAttribute("aria-keyshortcuts", keyshortcuts);
    }
    if (described.name) {
      // Fluent writes the description too: it takes away an attribute it may
      // write that a translation leaves out (`L10nOverlays`).
      this.document.l10n.setAttributes(option, described.name.id, {
        ...described.name.args,
        description: description ?? "",
      });
    } else if (description) {
      option.setAttribute("aria-description", description);
    }
  }

  /**
   * The line under the rows follows the selected row, which scrolls into
   * the list's view.
   */
  #drawFoot() {
    const foot = this.panel.foot;
    if (!foot) {
      return;
    }
    const row = this.#rowOf(this.#current());
    const described = row ? lazy.describeRow(row.result, this.window) : null;
    lazy.drawFoot(
      foot,
      lazy.footFor(described, {
        choosing: !!lazy.SvalLauncherCommands.providersFor(this.input),
      }),
      (el, id) => this.#l10n.setElementL10n(el, { id })
    );
    row?.scrollIntoView({ block: "nearest" });
  }

  // ------------------------------------------------------------ a row's menu

  /**
   * @param {UrlbarResult} result
   * @returns {?object[]} the commands of `result`'s menu: its provider's,
   *   or Remove from history for a page or search history holds.
   */
  #commandsOf(result) {
    if (!this.#menuCommands.has(result)) {
      const provider = this.controller.manager.getProvider(result.providerName);
      let commands = provider?.tryMethod(
        "getResultCommands",
        result,
        this.#context?.isPrivate
      );
      if (!commands && result.payload.isBlockable) {
        commands = [
          {
            name: DISMISS,
            l10n: result.payload.blockL10n ?? {
              id: "urlbar-result-menu-dismiss-suggestion",
            },
          },
        ];
      }
      this.#menuCommands.set(result, commands ?? null);
    }
    return this.#menuCommands.get(result);
  }

  /**
   * Opens `result`'s menu under `anchor`, its row's menu button.
   *
   * @param {UrlbarResult} result
   * @param {Element} anchor
   */
  openResultMenu(result, anchor) {
    this.#menuResult = result;
    this.resultMenu.openPopup(anchor, {
      position: "bottomright topright",
      triggerEvent: new CustomEvent("ResultMenuTriggered", {
        detail: { target: anchor },
      }),
    });
    anchor.toggleAttribute("open", true);
    const onHidden = event => {
      if (event.target == this.resultMenu) {
        anchor.removeAttribute("open");
        this.resultMenu.removeEventListener("popuphidden", onHidden);
      }
    };
    this.resultMenu.addEventListener("popuphidden", onHidden);
  }

  /**
   * @param {XULElement} menu
   * @param {object[]} commands
   */
  #fillMenu(menu, commands) {
    menu.replaceChildren();
    for (const command of commands) {
      if (command.name == "separator") {
        menu.append(this.document.createXULElement("menuseparator"));
      } else if (command.children) {
        const submenu = this.document.createXULElement("menu");
        const popup = this.document.createXULElement("menupopup");
        this.#l10n.setElementL10n(submenu, command.l10n);
        this.#fillMenu(popup, command.children);
        submenu.append(popup);
        menu.append(submenu);
      } else {
        const item = this.document.createXULElement("menuitem");
        item.classList.add("urlbarView-result-menuitem");
        item.dataset.command = command.name;
        this.#l10n.setElementL10n(item, command.l10n);
        menu.append(item);
      }
    }
  }

  // ------------------------------------------------------------ events

  handleEvent(event) {
    switch (event.type) {
      case "mousedown":
        this.#pressDown(event);
        break;
      case "mouseup":
        this.#pressUp(event);
        break;
      case "overflow":
      case "underflow":
        this.#overflowed(event);
        break;
      case "blur":
        if (!lazy.UrlbarPrefs.get("ui.popup.disable_autohide")) {
          this.close();
        }
        break;
      case "contextmenu":
        // Only the field has a context menu; the rows have none.
        if (!event.target.closest(".urlbar-input-container")) {
          event.preventDefault();
        }
        break;
      case "popupshowing":
        if (event.target == this.resultMenu) {
          this.#fillMenu(this.resultMenu, this.#commandsOf(this.#menuResult));
        }
        break;
      case "command": {
        const result = this.#menuResult;
        this.#menuResult = null;
        this.input.pickResult(result, event, event.target);
        break;
      }
    }
  }

  /**
   * A press selects the row under it, so the field shows what a release
   * would pick. A button is left alone until the release, since some, as
   * the menu's, keep the list open.
   *
   * @param {MouseEvent} event
   */
  #pressDown(event) {
    if (event.button == 2) {
      return;
    }
    const element = this.#pickable(event.target);
    if (!element) {
      return;
    }
    // On the window, for a release dragged out of the list.
    this.window.addEventListener("mouseup", this);
    if (!element.classList.contains("urlbarView-button")) {
      this.#pressed = element;
      this.#select(element, { updateInput: false });
    }
  }

  /**
   * A release picks what it is over.
   *
   * @param {MouseEvent} event
   */
  #pressUp(event) {
    if (event.button == 2) {
      return;
    }
    this.window.removeEventListener("mouseup", this);
    // On the window the target is retargeted out of every shadow root; what
    // a mouse picks is in the document's own tree.
    const target = event
      .composedPath()
      .find(
        node =>
          node.nodeType == node.ELEMENT_NODE &&
          node.getRootNode() == this.document
      );
    const element = target ? this.#pickable(target) : null;
    if (element) {
      this.input.pickElement(element, event);
    }
    // The pick may have taken the row out, and selected the next.
    if (this.#pressed?.isConnected) {
      this.clearSelection();
    }
    this.#pressed = null;
  }

  /**
   * @param {Element} target
   * @returns {?Element} what a press on `target` picks: the part a mouse
   *   can select it is in, or for a press on a row's frame, its option.
   */
  #pickable(target) {
    const element = target.closest(MOUSE_SELECTABLE);
    if (element && this.#shows(this.#rowOf(element))) {
      return element;
    }
    if (
      target.localName == "sval-launcher-row" &&
      target.hasAttribute("row-selectable")
    ) {
      return target.option;
    }
    return null;
  }

  /**
   * A part whose words do not fit fades out at its end, and its tooltip
   * says them whole.
   *
   * @param {Event} event
   */
  #overflowed(event) {
    const { target } = event;
    // 0 is the vertical axis alone.
    if (
      event.detail == 0 ||
      !target.matches(".urlbarView-overflowable, .urlbarView-url")
    ) {
      return;
    }
    target.toggleAttribute("overflow", event.type == "overflow");
    this.#tooltip(target);
  }

  /**
   * Sets an overflowing part's tooltip, keeping `words` for it.
   *
   * @param {Element} el
   * @param {string} [words]
   */
  #tooltip(el, words) {
    if (typeof words == "string") {
      el.tooltipWords = words;
    }
    if (el.hasAttribute("overflow") && el.tooltipWords) {
      el.setAttribute("title", el.tooltipWords);
    } else {
      el.removeAttribute("title");
    }
  }
}
