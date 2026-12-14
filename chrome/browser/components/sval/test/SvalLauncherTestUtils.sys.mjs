/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Launcher as a browser test drives and reads it: open it, type, read
 * its rows and the line under them, select and pick a row, close it, and
 * use the engine menu beside the field. A browser test that uses the
 * Launcher's list goes through this module, which alone knows the list's
 * DOM and calls `UrlbarTestUtils`. A file loads it and gives it its scope
 * once:
 *
 *   const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
 *     "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
 *   );
 *   SvalLauncherTestUtils.init(this);
 *
 * Every method takes the window whose Launcher it uses first. The address
 * field itself (`gURLBar.value`, its focus, `inputField`) stays the test's
 * to read.
 */

import { BrowserTestUtils } from "resource://testing-common/BrowserTestUtils.sys.mjs";
import { UrlbarTestUtils } from "resource://testing-common/UrlbarTestUtils.sys.mjs";
import { UrlbarUtils } from "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs";
import { UrlbarSearchUtils } from "moz-src:///browser/components/urlbar/UrlbarSearchUtils.sys.mjs";
import { SearchService } from "moz-src:///toolkit/components/search/SearchService.sys.mjs";
import { SvalLauncher } from "moz-src:///browser/components/sval/SvalLauncher.sys.mjs";
import { waitForCondition } from "resource://testing-common/SvalTestWait.sys.mjs";

const { RESULT_TYPE, RESULT_SOURCE } = UrlbarUtils;

/** A row's kind, by the type of the result it shows. */
const KINDS = new Map([
  [RESULT_TYPE.TAB_SWITCH, "tab"],
  [RESULT_TYPE.SEARCH, "search"],
  [RESULT_TYPE.URL, "url"],
  [RESULT_TYPE.KEYWORD, "keyword"],
  [RESULT_TYPE.OMNIBOX, "omnibox"],
  [RESULT_TYPE.REMOTE_TAB, "remote-tab"],
  [RESULT_TYPE.TIP, "tip"],
  [RESULT_TYPE.DYNAMIC, "dynamic"],
  [RESULT_TYPE.RESTRICT, "restrict"],
]);

/** Where a row's result comes from, by its source. */
const SOURCES = new Map([
  [RESULT_SOURCE.BOOKMARKS, "favorites"],
  [RESULT_SOURCE.HISTORY, "history"],
  [RESULT_SOURCE.SEARCH, "search"],
  [RESULT_SOURCE.TABS, "tabs"],
  [RESULT_SOURCE.OTHER_LOCAL, "other-local"],
  [RESULT_SOURCE.OTHER_NETWORK, "other-network"],
  [RESULT_SOURCE.ADDON, "addon"],
  [RESULT_SOURCE.ACTIONS, "actions"],
]);

/** The test file's `EventUtils`, which `init` takes from its scope. */
let EventUtils = null;
/** The test file's `Assert`, which `init` takes from its scope. */
let Assert = null;

/**
 * The elements `root` holds, in its light DOM and in the shadow roots of
 * the elements in it, in tree order.
 *
 * @param {Node} root
 * @returns {Element[]}
 */
function deepElements(root) {
  const out = [];
  const walk = node => {
    for (const el of node.children) {
      out.push(el);
      if (el.shadowRoot) {
        walk(el.shadowRoot);
      }
      walk(el);
    }
  };
  walk(root);
  return out;
}

/**
 * One row of the Launcher's list. What the row stands for is read from its
 * result as it was when the row was read; what it draws is read from the
 * row as it is at each read, so a test can wait for it to change.
 */
class LauncherRow {
  #result;
  #row;

  /**
   * @param {object} result The row's result.
   * @param {Element} row The row's element.
   * @param {number} index Its place among the rows it was read with.
   */
  constructor(result, row, index) {
    this.#result = result;
    this.#row = row;
    this.index = index;
  }

  /** The element that is the row's option, which the keys select. */
  get #option() {
    return this.#row.querySelector(":scope > sval-launcher-option");
  }

  /** The shadow root the option draws its parts in. */
  get #parts() {
    return this.#option.shadowRoot;
  }

  /**
   * @returns {?Element} the section the row heads, null when it shows no
   *   heading.
   */
  get #headedSection() {
    const section = this.#row.parentElement;
    return section?.localName === "sval-launcher-section" &&
      section.firstElementChild === this.#row
      ? section
      : null;
  }

  // What the row stands for.

  /**
   * @returns {string} "tab", "search", "url", "keyword", "tip", "dynamic"
   *   (a row a provider draws from its own template, Sval's commands
   *   among them), "omnibox", "remote-tab" or "restrict".
   */
  get kind() {
    return KINDS.get(this.#result.type);
  }

  /**
   * @returns {string} "favorites", "history", "search", "tabs", "actions",
   *   "addon", "other-local" or "other-network".
   */
  get source() {
    return SOURCES.get(this.#result.source);
  }

  /** @returns {string} the name of the provider that offers the row. */
  get provider() {
    return this.#result.providerName;
  }

  /** @returns {boolean} whether Enter in the field takes this row. */
  get takesEnter() {
    return this.#result.heuristic;
  }

  /** @returns {boolean} whether the field is filled in from this row. */
  get fillsIn() {
    return !!this.#result.autofill;
  }

  /** @returns {string|undefined} the address the row stands for. */
  get url() {
    return this.#result.payload.url;
  }

  /** @returns {string} the address a pick of the row loads. */
  get opens() {
    return UrlbarUtils.getUrlFromResult(this.#result).url;
  }

  /** @returns {string} the row's address as the row shows it. */
  get address() {
    return this.#result.getDisplayableValueAndHighlights("url", {
      isURL: true,
    }).value;
  }

  /** @returns {string|undefined} the title the row is given. */
  get title() {
    return this.#result.payload.title;
  }

  /** @returns {string|undefined} the tree node of the tab the row is. */
  get nodeId() {
    return this.#result.payload.svalNodeId;
  }

  /** @returns {string|undefined} the name of the tab's workspace. */
  get workspaceName() {
    return this.#result.payload.svalWorkspaceName;
  }

  /** @returns {string|undefined} the command the row runs. */
  get commandId() {
    return this.#result.payload.commandId;
  }

  /** @returns {string|undefined} the choice the row is, in a command's list. */
  get choiceId() {
    return this.#result.payload.choiceId;
  }

  /** @returns {boolean|undefined} whether the choice makes a new one. */
  get isNewChoice() {
    return this.#result.payload.isNew;
  }

  /** @returns {boolean|undefined} whether the choice is the current one. */
  get isCurrentChoice() {
    return this.#result.payload.current;
  }

  /** @returns {string|undefined} the name of a command's icon. */
  get icon() {
    return this.#result.payload.icon;
  }

  /** @returns {object|null|undefined} the key a command's row shows. */
  get shortcut() {
    return this.#result.payload.shortcut;
  }

  /** @returns {string|undefined} a search row's engine. */
  get engine() {
    return this.#result.type == RESULT_TYPE.SEARCH
      ? this.#result.payload.engine
      : undefined;
  }

  /** @returns {string|undefined} the keyword a row names. */
  get keyword() {
    return this.#result.payload.keyword;
  }

  /** @returns {string|undefined} what a search row searches for. */
  get query() {
    return this.#result.payload.query;
  }

  /** @returns {string|undefined} a search suggestion's words. */
  get suggestion() {
    return this.#result.payload.suggestion;
  }

  /** @returns {string|undefined} the type a tip's row says it is. */
  get tipType() {
    return this.#result.payload.type;
  }

  /** @returns {boolean} whether the row puts the field in a search mode. */
  get offersSearchMode() {
    return !!this.#result.payload.providesSearchMode;
  }

  // What the row draws.

  /**
   * @param {LauncherRow} other A row read before.
   * @returns {boolean} whether this row is drawn by the same element as
   *   `other`, which the list kept for a new result.
   */
  sameRowAs(other) {
    return other.#row === this.#row;
  }

  /** @returns {boolean} whether the row is hidden. */
  get hidden() {
    return this.#row.hasAttribute("hidden");
  }

  /** @returns {boolean} whether the row shows. */
  get visible() {
    return this.#row.checkVisibility();
  }

  /** @returns {boolean} whether the row is the selected one. */
  get selected() {
    return this.#row.hasAttribute("selected");
  }

  /**
   * @returns {boolean} whether the row or one of its buttons other than its
   *   menu's is selected.
   */
  get holdsSelection() {
    return (
      this.selected ||
      !!this.#row.querySelector("[selected]:not(.urlbarView-button-menu)")
    );
  }

  /** @returns {string|undefined} the title the row draws. */
  get shownTitle() {
    return this.#parts.querySelector(".urlbarView-title")?.textContent;
  }

  /** @returns {string|undefined} the address the row draws. */
  get shownUrl() {
    return this.#parts.querySelector(".urlbarView-url")?.textContent;
  }

  /**
   * @returns {?string} the words under a rich suggestion's title, null on a
   *   row that has none.
   */
  get shownDescription() {
    return (
      this.#parts.querySelector(".urlbarView-row-body-description")
        ?.textContent ?? null
    );
  }

  /**
   * @returns {?string} the mark a tail suggestion shows before its ending,
   *   null when the row shows none.
   */
  get shownTailMark() {
    const mark = this.#parts.querySelector(".urlbarView-tail-prefix-char");
    return mark?.checkVisibility() ? mark.textContent : null;
  }

  /** @returns {?string} the image the row's icon shows, by its address. */
  get iconSrc() {
    return (
      this.#parts.querySelector(".urlbarView-favicon")?.getAttribute("src") ??
      null
    );
  }

  /**
   * The answer card as it draws itself (`SvalCalculatorProvider`), or null
   * on another row: what was typed, the answer and its unit, the line
   * under it, whether it is the last answer kept while the text is
   * unfinished, and its other forms, each by its button's name, with
   * whether Tab has selected it. The echo and each form list the fractions
   * they draw, each with whether its numerator stands above its
   * denominator.
   *
   * @returns {?{expr: string, exprFractions: object[], value: string, unit:
   *   string, meta: string, unfinished: boolean, forms: object[]}}
   */
  get answer() {
    if (this.#result.payload.dynamicType !== "svalAnswer") {
      return null;
    }
    const text = selector =>
      this.#parts.querySelector(selector)?.textContent ?? "";
    const fractionsIn = el =>
      [...(el?.querySelectorAll(".sval-fraction") ?? [])].map(fraction => {
        const [top, , bottom] = fraction.children;
        return {
          text: fraction.textContent,
          raised:
            top.getBoundingClientRect().bottom <
            bottom.getBoundingClientRect().bottom,
        };
      });
    return {
      expr: text(".sval-answer-expr"),
      exprFractions: fractionsIn(
        this.#parts.querySelector(".sval-answer-expr")
      ),
      value: text("[name=number]"),
      unit: text("[name=unit]"),
      meta: text("[name=meta]"),
      unfinished: this.#option.hasAttribute("unfinished"),
      forms: [...this.#row.querySelectorAll(":scope > .sval-answer-form")].map(
        el => ({
          name: el.dataset.name,
          label: el.querySelector(".sval-answer-form-label").textContent,
          value: el.lastChild.textContent,
          fractions: fractionsIn(el),
          selected: el.hasAttribute("selected"),
        })
      ),
    };
  }

  /**
   * @param {string} name A button's `data-name`, as the answer card's
   *   "copy".
   * @returns {?Element} the row's button of that name, for a click.
   */
  button(name) {
    return (
      [...this.#row.querySelectorAll(":scope > .urlbarView-button")].find(
        el => el.dataset.name === name
      ) ?? null
    );
  }

  /**
   * The texts a row a provider draws from its own template shows: each
   * named part's text but its action's, in order, then the action's.
   *
   * @returns {{title: string, action: string}}
   */
  get partTexts() {
    const title = [];
    let action = "";
    const named = [
      ...deepElements(this.#parts),
      ...deepElements(this.#option),
    ].filter(el => el.hasAttribute("name"));
    for (const part of named) {
      if (
        named.some(other => other !== part && part.contains(other)) ||
        !part.checkVisibility()
      ) {
        continue;
      }
      const text = part.textContent;
      if (!text) {
        continue;
      }
      if (part.getAttribute("name") == "action") {
        action = text;
      } else {
        title.push(text);
      }
    }
    return { title: title.join(" "), action };
  }

  /** @returns {string|undefined} the words of a tip's first button. */
  get tipButtonText() {
    return this.#row.querySelector(".urlbarView-button-0")?.textContent;
  }

  /**
   * @returns {string|null} the words of the section heading drawn above
   *   the row.
   */
  get heading() {
    return this.#headedSection?.getAttribute("label") ?? null;
  }

  /**
   * @returns {string|null} the Fluent id of the row's section heading, set
   *   before its words arrive.
   */
  get headingId() {
    return this.#headedSection?.getAttribute("data-l10n-id") ?? null;
  }

  /**
   * @returns {string|null} the Fluent id of the section heading drawn above
   *   the row, null when none is.
   */
  get section() {
    return this.heading !== null ? this.headingId : null;
  }

  /** @returns {boolean} whether the row has a menu button. */
  get hasMenu() {
    return !!this.#row.querySelector(".urlbarView-button-menu");
  }

  /** @returns {boolean} whether the row shows a favorite's star. */
  get starred() {
    return this.#row.getAttribute("type") === "bookmark";
  }

  /**
   * The chip naming an open tab's workspace, or null.
   *
   * @returns {?{text: string, name: ?string, emoji: ?string,
   *   color: ?string, agent: boolean}}
   */
  get chip() {
    const chip = this.#parts.querySelector(".sval-chip");
    if (!chip) {
      return null;
    }
    return {
      text: chip.textContent,
      name: chip.querySelector(".sval-chip-name")?.textContent ?? null,
      emoji: chip.querySelector(".sval-chip-emoji")?.textContent ?? null,
      color: chip.dataset.color ?? null,
      agent: chip.hasAttribute("data-agent"),
    };
  }

  /**
   * What the row says Enter does, or null when it has no hint.
   *
   * @returns {?{shown: boolean, text: string, verb: ?object,
   *   keycap: ?string}} `verb` the Fluent id and arguments of its words.
   */
  get hint() {
    const hint = this.#parts.querySelector(".sval-launcher-hint");
    if (!hint) {
      return null;
    }
    return {
      shown: hint.checkVisibility(),
      text: hint.textContent,
      verb: this.hintVerb,
      keycap: hint.querySelector(".sval-keycap")?.textContent ?? null,
    };
  }

  /**
   * @returns {?object} the Fluent id and arguments of what the row says
   *   Enter does.
   */
  get hintVerb() {
    const verb = this.#parts.querySelector(".sval-launcher-hint-verb");
    return verb ? verb.ownerDocument.l10n.getAttributes(verb) : null;
  }

  /**
   * @returns {boolean} whether the words of what the row says Enter does
   *   show, as `BrowserTestUtils.isVisible` tells.
   */
  get hintVerbVisible() {
    return BrowserTestUtils.isVisible(
      this.#parts.querySelector(".sval-launcher-hint-verb")
    );
  }

  /**
   * The mark at the row's end, such as a pin's, or null.
   *
   * @returns {?{kind: string, width: number}}
   */
  get mark() {
    const mark = this.#parts.querySelector(".sval-mark");
    return mark
      ? { kind: mark.dataset.mark, width: mark.getBoundingClientRect().width }
      : null;
  }

  /**
   * The key a command's row shows, or null when it has no place for one.
   *
   * @returns {?{text: string, hidden: boolean}}
   */
  get commandKey() {
    const keycap = this.#parts.querySelector(
      ".urlbarView-dynamic-svalCommand-shortcut"
    );
    return keycap ? { text: keycap.textContent, hidden: keycap.hidden } : null;
  }

  /**
   * What a command's row says the command does, after its name, or null
   * when it has no place for it.
   *
   * @returns {?{text: string, hidden: boolean, cut: boolean,
   *   nameCut: boolean}} `cut` whether it is cut short, `nameCut` whether
   *   the name is.
   */
  get commandDescription() {
    const el = this.#parts.querySelector(
      ".urlbarView-dynamic-svalCommand-description"
    );
    const title = this.#parts.querySelector(
      ".urlbarView-dynamic-svalCommand-title"
    );
    return el
      ? {
          text: el.textContent,
          hidden: el.hidden,
          cut: el.scrollWidth > el.clientWidth,
          nameCut: !!title && title.scrollWidth > title.clientWidth,
        }
      : null;
  }

  /** @returns {boolean} whether the row's icon has an image to draw. */
  get iconHasImage() {
    return !!this.#parts
      .querySelector(".urlbarView-favicon")
      ?.hasAttribute("src");
  }

  /** @returns {string} the image the row's icon draws, as CSS `content`. */
  get iconDrawn() {
    const icon = this.#parts.querySelector(".urlbarView-favicon");
    return icon.documentGlobal.getComputedStyle(icon).content;
  }

  // What a screen reader hears.

  /** @returns {string} the id of the row's option. */
  get optionId() {
    return this.#option.id;
  }

  /** @returns {string|null} the option's accessible name. */
  get accessibleName() {
    return this.#option.getAttribute("aria-label");
  }

  /** @returns {object} the Fluent id and arguments of the option's name. */
  get accessibleNameL10n() {
    return this.#option.ownerDocument.l10n.getAttributes(this.#option);
  }

  /** @returns {string|null} the option's accessible description. */
  get description() {
    return this.#option.getAttribute("aria-description");
  }

  /** @returns {string|null} the keys the option names. */
  get keyShortcuts() {
    return this.#option.getAttribute("aria-keyshortcuts");
  }

  /** @returns {boolean} whether the option says it is disabled. */
  get disabled() {
    return this.#option.getAttribute("aria-disabled") === "true";
  }

  /** @returns {boolean} whether the keys can select the row. */
  get selectable() {
    return this.#option.hasAttribute("selectable");
  }

  /**
   * @returns {string|null} the role of the row, or of the section it
   *   heads: "group" when it heads a section.
   */
  get role() {
    return (this.#headedSection ?? this.#row).getAttribute("role");
  }

  /** @returns {string|null} the group's accessible name. */
  get groupName() {
    return this.#headedSection?.getAttribute("aria-label") ?? null;
  }

  /** @returns {string[]} the ids of the options the group holds. */
  get groupOwns() {
    const section = this.#headedSection;
    if (!section) {
      return [];
    }
    return [...section.children]
      .filter(row => row !== this.#row && !row.hasAttribute("hidden"))
      .map(row => row.querySelector(":scope > sval-launcher-option").id);
  }

  /**
   * @returns {boolean} whether a screen reader hears the heading once: as
   *   the group's name, never again in the option.
   */
  get headingSaidOnce() {
    const heading = this.heading;
    return (
      !!heading &&
      ![...deepElements(this.#parts), ...deepElements(this.#option)].some(el =>
        el.getAttribute("aria-label")?.includes(heading)
      ) &&
      !(this.accessibleName ?? "").includes(heading)
    );
  }

  /**
   * @returns {Element} the element whose accessible is the row's, or the
   *   section's it heads, for head.js's `accessibleOf`.
   */
  get accessibleNode() {
    return this.#headedSection ?? this.#row;
  }

  /**
   * Whether the parts the row shows, and the words of its name, its
   * heading and its keys, are in.
   *
   * @returns {boolean}
   */
  get hasItsWords() {
    const row = this.#row;
    const option = this.#option;
    const section = this.#headedSection;
    return (
      ![...this.#parts.querySelectorAll(".sval-launcher-hint-verb")].some(
        el => !el.textContent && el.hasAttribute("data-l10n-id")
      ) &&
      (!section || !!section.getAttribute("label")) &&
      (!option.hasAttribute("data-l10n-id") ||
        option.hasAttribute("aria-label")) &&
      // A page's, a search's or a tree tab's row names its keys.
      (this.#result.type === RESULT_TYPE.DYNAMIC ||
        !row.hasAttribute("sval-kind") ||
        (row.getAttribute("sval-kind") === "tab" &&
          !this.#result.payload.svalNodeId) ||
        option.hasAttribute("aria-description"))
    );
  }
}

/**
 * @param {Window} win
 * @returns {object} the window's Launcher.
 */
function urlbar(win) {
  return win.gURLBar;
}

/**
 * @param {Window} win
 * @returns {Element[]} the list's rows, hidden ones included, in their
 *   results' order.
 */
function rowElements(win) {
  return [...urlbar(win).view.panel.querySelectorAll("sval-launcher-row")];
}

export const SvalLauncherTestUtils = {
  /**
   * Takes the test file's scope, as `UrlbarTestUtils.init` does.
   *
   * @param {object} scope The test file's `this`.
   */
  init(scope) {
    UrlbarTestUtils.init(scope);
    EventUtils = scope.EventUtils;
    Assert = scope.Assert;
    scope.registerCleanupFunction(() => {
      EventUtils = null;
      Assert = null;
    });
  },

  /** A provider of fixed results, to register with the providers manager. */
  TestProvider: UrlbarTestUtils.TestProvider,

  // Opening, typing and closing.

  /**
   * Types `text` into the address bar as a person does, and resolves once
   * the list answers it.
   *
   * @param {Window} win
   * @param {string} text
   * @param {object} [options] The other options
   *   `UrlbarTestUtils.promiseAutocompleteResultPopup` takes, such as
   *   `fireInputEvent`.
   * @returns {Promise<void>}
   */
  async search(win, text, options = {}) {
    await UrlbarTestUtils.promiseAutocompleteResultPopup({
      ...options,
      window: win,
      value: text,
    });
  },

  /**
   * Runs `open`, and resolves once the list shows.
   *
   * @param {Window} win
   * @param {Function} open What the user does, such as Accel+L.
   * @returns {Promise<void>}
   */
  opened(win, open) {
    return UrlbarTestUtils.promisePopupOpen(win, open);
  },

  /**
   * Resolves once the list shows and has answered what the field holds.
   *
   * @param {Window} win
   * @returns {Promise<void>}
   */
  async answered(win) {
    await UrlbarTestUtils.promiseSearchComplete(win);
  },

  /**
   * Closes the list with `how`, or directly with none, and resolves once it
   * has closed.
   *
   * @param {Window} win
   * @param {Function} [how] What the user does, such as Escape.
   * @returns {Promise<void>}
   */
  close(win, how = null) {
    return UrlbarTestUtils.promisePopupClose(win, how);
  },

  /**
   * @param {Window} win
   * @returns {boolean} whether the list shows.
   */
  isOpen(win) {
    return urlbar(win).view.isOpen;
  },

  // The rows.

  /**
   * @param {Window} win
   * @returns {number} how many rows the list holds, hidden ones included.
   */
  rowCount(win) {
    return rowElements(win).length;
  },

  /**
   * The row at `index`, once the list has answered and the row's words
   * are in.
   *
   * @param {Window} win
   * @param {number} index
   * @returns {Promise<LauncherRow>}
   */
  async row(win, index) {
    await UrlbarTestUtils.promiseSearchComplete(win);
    const element = rowElements(win)[index];
    if (!element) {
      throw new Error("Not enough results");
    }
    // The row's words, which Fluent may not have written yet, as
    // `UrlbarTestUtils.getDetailsOfResultAt` waits for them: its section's
    // heading, the row's own and its parts' in each shadow root.
    const { l10n } = win.document;
    const section = element.parentElement;
    if (section.localName === "sval-launcher-section") {
      await l10n.translateElements([section]);
    }
    await l10n.translateFragment(element);
    for (const el of deepElements(element)) {
      if (el.shadowRoot) {
        await l10n.translateFragment(el.shadowRoot);
      }
    }
    return new LauncherRow(element.result, element, index);
  },

  /**
   * Every row the list holds, hidden ones included, each read as
   * {@link SvalLauncherTestUtils.row} reads it.
   *
   * @param {Window} win
   * @returns {Promise<LauncherRow[]>}
   */
  async rows(win) {
    const rows = [];
    for (let i = 0; i < this.rowCount(win); i++) {
      rows.push(await this.row(win, i));
    }
    return rows;
  },

  /**
   * The rows the list shows now, each `index` its place among them, which
   * {@link SvalLauncherTestUtils.select} takes.
   *
   * @param {Window} win
   * @returns {LauncherRow[]}
   */
  shownRows(win) {
    const { view } = urlbar(win);
    const elements = rowElements(win);
    return view.visibleResults.map(
      (result, i) =>
        new LauncherRow(
          result,
          elements.find(row => row.result === result),
          i
        )
    );
  },

  /**
   * @param {Window} win
   * @returns {number} the place of the selected row, -1 for none.
   */
  selectedIndex(win) {
    return UrlbarTestUtils.getSelectedRowIndex(win);
  },

  /**
   * @param {Window} win
   * @returns {?LauncherRow} the selected row, null when the list is closed
   *   or none is selected.
   */
  selectedRow(win) {
    const { view } = urlbar(win);
    const result = view.selectedResult;
    if (!result) {
      return null;
    }
    return new LauncherRow(
      result,
      view.selectedElement.closest("sval-launcher-row"),
      this.selectedIndex(win)
    );
  },

  /**
   * Selects the row at `index` among the rows the list shows.
   *
   * @param {Window} win
   * @param {number} index
   */
  select(win, index) {
    UrlbarTestUtils.setSelectedRowIndex(win, index);
  },

  /**
   * Clicks the row at `index`, once the list has answered.
   *
   * @param {Window} win
   * @param {number} index
   * @param {object} [event] The click's modifiers, as `EventUtils` takes them.
   * @returns {Promise<void>}
   */
  async pick(win, index, event = {}) {
    await UrlbarTestUtils.promiseSearchComplete(win);
    const row = rowElements(win)[index];
    if (!row) {
      throw new Error("Not enough results");
    }
    await this.atRest(win);
    EventUtils.synthesizeMouseAtCenter(row, event, win);
  },

  /**
   * Resolves once the list's card has finished growing, which uncovers its
   * rows as it goes: a click on one still covered lands on the page.
   *
   * @param {Window} win
   * @returns {Promise<void>}
   */
  async atRest(win) {
    const input = urlbar(win);
    await Promise.allSettled(
      [input, input.view.panel.card]
        .flatMap(el => el.getAnimations())
        .map(animation => animation.finished)
    );
  },

  /**
   * {@link atRest} for the list under Home's field.
   *
   * @param {object} browser Home's browser.
   * @returns {Promise<void>}
   */
  async homeAtRest(browser) {
    const { windowGlobalChild } = browser.documentGlobal;
    const actor = windowGlobalChild.getActor("SpecialPowers");
    await actor.spawn(browser, [], async () => {
      /* global content */
      const card = content.document.querySelector(".suggestions-card");
      await Promise.allSettled(
        card.getAnimations().map(animation => animation.finished)
      );
    });
  },

  /**
   * @param {Window} win
   * @returns {boolean} whether the list shows Firefox's row of quick
   *   action buttons.
   */
  showsActionButtons(win) {
    return !!urlbar(win).view.panel.querySelector(".urlbarView-action-btn");
  },

  /**
   * @param {Window} win
   * @returns {Element} the element the list draws in, for a test that reads
   *   every image or style it shows.
   */
  listElement(win) {
    return urlbar(win).view.panel;
  },

  /**
   * @param {Window} win
   * @returns {Element} the element that paints the open Launcher's card:
   *   the whole float when it floats, the list's card when docked.
   */
  card(win) {
    const input = urlbar(win);
    return input.hasAttribute("sval-launcher-floating")
      ? input
      : input.view.panel.card;
  },

  /**
   * The line under the rows as it is now.
   *
   * @param {Window} win
   * @returns {{count: number, ids: string[], items: string[],
   *   hasWords: boolean, hiddenFromScreenReaders: boolean}} `count` its
   *   items, `ids` the Fluent ids of its words, `items` each item's words
   *   as their Fluent ids or, without one, their text, a key's then its
   *   meaning's.
   */
  foot(win) {
    const line = urlbar(win).view.panel.foot;
    const word = el => el.getAttribute("data-l10n-id") ?? el.textContent;
    const words = [...line.querySelectorAll("[data-l10n-id]")];
    return {
      count: line.children.length,
      ids: words.map(el => el.getAttribute("data-l10n-id")),
      items: [...line.children].map(item =>
        [...item.children].length
          ? [...item.children].map(word).join(" ")
          : word(item)
      ),
      hasWords: words.every(el => el.textContent),
      hiddenFromScreenReaders: line.getAttribute("aria-hidden") === "true",
    };
  },

  // The engine button and its menu, at the field's start.

  /**
   * @param {Window} win
   * @returns {Element} the engine button.
   */
  engineButton(win) {
    return urlbar(win).querySelector(".searchmode-switcher");
  },

  /**
   * @param {Window} win
   * @returns {Element} the engine button's name of the search mode, which
   *   shows only in one.
   */
  engineTitle(win) {
    return urlbar(win).querySelector(".searchmode-switcher-title");
  },

  /**
   * @param {Window} win
   * @returns {Element} the popup that holds the engine menu.
   */
  enginePopup(win) {
    return urlbar(win).querySelector(".searchmode-switcher-panel");
  },

  /**
   * @param {Window} win
   * @returns {Element} the engine menu, a `panel-list`.
   */
  engineMenu(win) {
    return UrlbarTestUtils.searchModeSwitcherPopup(win);
  },

  /**
   * Clicks the engine button, and resolves with the menu once it shows.
   *
   * @param {Window} win
   * @returns {Promise<Element>}
   */
  openEngineMenu(win) {
    return UrlbarTestUtils.openSearchModeSwitcher(win);
  },

  /**
   * @param {Window} win
   * @returns {Promise<void>} resolved once the engine menu closes.
   */
  engineMenuClosed(win) {
    return UrlbarTestUtils.searchModeSwitcherPopupClosed(win);
  },

  /**
   * @param {Element} el
   * @returns {boolean} whether `el` is an engine menu, the address bar's or
   *   the one Home's engine button opens.
   */
  isEngineMenu(el) {
    return !!el.matches?.(".searchmode-switcher-panel-list");
  },

  /**
   * @param {Element} menu
   * @returns {boolean} whether `menu` shows in the address bar's engine
   *   popup.
   */
  inEnginePopup(menu) {
    return menu.parentElement.matches(
      ".searchmode-switcher-panel.toolbar-menupopup"
    );
  },

  /**
   * @param {Element} menu An engine menu.
   * @returns {string[]} its items: each engine's name, a local search
   *   mode's `@` and restriction token, and "settings".
   */
  engineMenuItems(menu) {
    return [...menu.querySelectorAll("panel-item")].map(
      item =>
        item.dataset.engineName ??
        (item.dataset.restrict ? `@${item.dataset.restrict}` : "settings")
    );
  },

  /**
   * @param {Element} menu An engine menu.
   * @returns {Array<{item: Element, name: string}>} its engines' items, each
   *   with its engine's name, in the menu's order.
   */
  engineItems(menu) {
    return [...menu.querySelectorAll("panel-item[data-engine-name]")].map(
      item => ({ item, name: item.dataset.engineName })
    );
  },

  /**
   * @param {Element} menu An engine menu.
   * @returns {{item: Element, name: string}} its first installed engine's
   *   item, with the engine's name.
   */
  installedEngine(menu) {
    const item = menu.querySelector(".searchmode-switcher-installed");
    return { item, name: item.dataset.engineName };
  },

  /**
   * Asserts the field's search mode, as `UrlbarTestUtils.assertSearchMode`
   * does: its attribute, the field's placeholder
   * and indicator, and that an engine's search mode lists only that
   * engine's searches and pages of its site.
   *
   * @param {Window} win
   * @param {?object} expected
   * @returns {Promise<void>}
   */
  async assertSearchMode(win, expected) {
    const input = urlbar(win);
    Assert.equal(
      !!input.searchMode,
      input.hasAttribute("searchmode"),
      "The field is in a search mode exactly when it has the attribute"
    );
    Assert.equal(!!input.searchMode, !!expected, "Whether a search mode is on");

    if (!expected) {
      const keywordEnabled = Services.prefs.getBoolPref("keyword.enabled");
      const expectedId = keywordEnabled
        ? SvalLauncher.placeholder(win).id
        : "urlbar-placeholder-keyword-disabled";
      await waitForCondition(
        () =>
          win.document.l10n.getAttributes(input.inputField).id == expectedId,
        "the placeholder outside a search mode"
      );
      return;
    }

    expected = { isPreview: false, ...expected };
    let isGeneralPurposeEngine = false;
    if (expected.engineName) {
      isGeneralPurposeEngine = SearchService.getEngineByName(
        expected.engineName
      ).isGeneralPurposeEngine;
      expected.isGeneralPurposeEngine = isGeneralPurposeEngine;
    }
    // A search mode from `UrlbarUtils.LOCAL_SEARCH_MODES` carries metadata
    // the field's own search mode leaves out.
    for (const prop of [
      "icon",
      "pref",
      "restrict",
      "telemetryLabel",
      "uiLabel",
    ]) {
      if (prop in expected && !(prop in input.searchMode)) {
        delete expected[prop];
      }
    }
    Assert.deepEqual(input.searchMode, expected, "The search mode");

    let expectedL10n = { id: null, args: null };
    if (expected.source && !expected.engineName) {
      const name = UrlbarUtils.getResultSourceName(expected.source);
      expectedL10n = { id: `urlbar-search-mode-${name}`, args: null };
    }
    if (expected.engineName) {
      Assert.equal(
        input._searchModeIndicatorTitle.textContent,
        expected.engineName,
        "The indicator names the engine"
      );
    }
    Assert.deepEqual(
      win.document.l10n.getAttributes(input._searchModeIndicatorTitle),
      expectedL10n,
      "The indicator's words"
    );

    let placeholder;
    if (expected.engineName) {
      placeholder = {
        id: isGeneralPurposeEngine
          ? "urlbar-placeholder-search-mode-web-2"
          : "urlbar-placeholder-search-mode-other-engine",
        args: { name: expected.engineName },
      };
    } else {
      const name = UrlbarUtils.getResultSourceName(expected.source);
      placeholder = {
        id: `urlbar-placeholder-search-mode-other-${name}`,
        args: null,
      };
    }
    Assert.deepEqual(
      win.document.l10n.getAttributes(input.inputField),
      placeholder,
      "The placeholder in the search mode"
    );

    if (expected.engineName && !expected.isPreview && input.view.isOpen) {
      const engine = SearchService.getEngineByName(expected.engineName);
      for (const row of await this.rows(win)) {
        if (row.source == "search") {
          Assert.equal(row.engine, expected.engineName, "The engine's search");
        } else {
          Assert.ok(
            new URL(row.opens).hostname.includes(
              UrlbarSearchUtils.getRootDomainFromEngine(engine)
            ),
            "A page of the engine's site"
          );
        }
      }
    }
  },

  /**
   * Leaves the field's search mode with Backspace at its start, as
   * `UrlbarTestUtils.exitSearchMode` does, and resolves once the list has
   * answered.
   *
   * @param {Window} win
   * @param {object} [options]
   * @param {boolean} [options.waitForSearch] Whether to wait for the list.
   * @returns {Promise<void>}
   */
  async exitSearchMode(win, { waitForSearch = true } = {}) {
    const input = urlbar(win);
    input.focus();
    const value = input.value;
    input.selectionStart = input.selectionEnd = 0;
    const searched = waitForSearch
      ? UrlbarTestUtils.promiseSearchComplete(win)
      : null;
    EventUtils.synthesizeKey("KEY_Backspace", {}, win);
    await searched;
    Assert.equal(input.value, value, "The field keeps its words");
    await this.assertSearchMode(win, null);
  },
};
