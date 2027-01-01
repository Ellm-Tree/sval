/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Downloads panel: a popover (`SvalPopover`) that grows from the
 * downloads button, listing a window's downloads newest first, one row
 * each (`SvalDownloadRow`), with the switch between This Workspace and All
 * Workspaces at its top (`SvalDownloadWorkspaces`), an empty state, Clear
 * list at its foot, a menu for each row, and a review of a held-back
 * download in place of the list.
 *
 * A window's panel is built the first time it opens, and from then on
 * follows the list of downloads it shows: every download history keeps
 * with the session's (`DownloadsCommon.getData` with history), or a
 * private window's session alone.
 *
 * A finished download's one record is its visit in history
 * (`DownloadHistory`): the session's list keeps a finished download only
 * until Sval quits (`DownloadIntegration.shouldPersistDownload`). Deleting a
 * row deletes that record, with the session's copy, so a restart brings
 * nothing back.
 */

import {
  listAll,
  labelOf,
  listed,
  listsAll,
} from "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs";
import * as Row from "moz-src:///browser/components/sval/SvalDownloadRow.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalMenu } from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/downloads.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  DownloadHistory: "resource://gre/modules/DownloadHistory.sys.mjs",
  Downloads: "resource://gre/modules/Downloads.sys.mjs",
  DownloadsCommon:
    "moz-src:///browser/components/downloads/DownloadsCommon.sys.mjs",
  FileUtils: "resource://gre/modules/FileUtils.sys.mjs",
  isPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalDownloadsButton:
    "moz-src:///browser/components/sval/SvalDownloadsButton.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  SvalAutoDownloads:
    "moz-src:///browser/components/sval/SvalAutoDownloads.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

export const PANEL_ID = "sval-downloads-panel";
export const MENU_ID = "sval-downloads-menu";
const STYLESHEET = "chrome://browser/content/sval/sval-downloads.css";

const VIEWS = Object.freeze([
  { all: false, label: "downloads-view-this-workspace" },
  { all: true, label: "downloads-view-all-workspaces" },
]);

/** A stopped site's choices, by action, each as its message. */
const STOPPED_CHOICES = Object.freeze({
  once: "downloads-stopped-allow-once",
  always: "downloads-stopped-always-allow",
  dont: "downloads-stopped-dont-allow",
  never: "downloads-stopped-never-allow",
  settings: "downloads-stopped-site-settings",
});

/** @type {WeakMap<Window, DownloadsPanel>} */
const panels = new WeakMap();

/**
 * @param {object} download
 * @returns {boolean} Whether Clear list takes `download`: a stopped one, by
 *   the rule of `DownloadList.removeFinished`, which keeps one that can
 *   resume.
 */
function clearable(download) {
  return download.stopped && (!download.hasPartialData || !!download.error);
}

/**
 * One window's panel: its popover, its rows, and the downloads it follows.
 * It is the view each of its lists tells of its downloads
 * (`DownloadList.addView`).
 */
class DownloadsPanel {
  /** @type {object[]} Every download it follows, newest first. */
  downloads = [];

  /** @type {Map<object, Row.DownloadRow>} The rows it shows. */
  rows = new Map();

  /**
   * @type {Map<string, Element>} The row of each site whose automatic
   *   downloads Sval stopped in the window (`SvalAutoDownloads`), by site.
   */
  stoppedRows = new Map();

  /** Whether its lists are telling it of their downloads all at once. */
  loading = false;

  /** Whether its lists have told it of the downloads they hold. */
  loaded = false;

  /**
   * How the open it is waiting to make was asked for, while it waits for
   * its lists.
   *
   * @type {?{manual: boolean, key: boolean}}
   */
  waiting = null;

  /** @type {?object} The download its row holds the keyboard's place. */
  current = null;

  /** @type {?object} The download its review shows. */
  reviewing = null;

  /** Whether its popup is to open on the next turn (`openIfReady`). */
  opening = false;

  /** The timer that ends the hold on its rows (`hold`). */
  holdTimer = null;

  /** Whether it is open because a download opened it, where the user did. */
  selfOpened = false;

  /** @param {Window} win */
  constructor(win) {
    this.win = win;
    this.isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
    // A private window is a session of its own, and a Peek is in no
    // Workspace: each lists its own downloads alone, with no other view.
    this.alone = this.isPrivate || lazy.isPeek(win);
    const doc = win.document;
    win.windowUtils.loadSheetUsingURIString(
      STYLESHEET,
      win.windowUtils.AUTHOR_SHEET
    );
    this.handle = SvalPopover.create(doc, {
      name: PANEL_ID,
      label: text("downloads-panel-label"),
      // A slide keeps the panel whole where an arrow panel's flip would
      // shrink it (`nsMenuPopupFrame::SlideOrResize`).
      attributes: { flip: "slide", orient: "vertical" },
      stem: { hang: true },
      onShown: () => this.onShown(),
      onHidden: () => this.onHidden(),
    });
    this.popup = this.handle.popup;
    this.build(doc);
    this.menu = SvalMenu.create(doc, {
      name: MENU_ID,
      build: () => this.menuItems(),
      onCommand: id => this.run(id, this.menuFor),
    });
    win.addEventListener("unload", () => this.detach(), { once: true });
    // A private window lists its session's downloads alone, which history
    // never holds; any other window lists history's with the session's.
    lazy.DownloadsCommon.initializeAllDataLinks();
    lazy.DownloadsCommon.getData(win, true).addView(this);
    lazy.SvalAutoDownloads.watch(win, () => {
      if (!this.loading) {
        this.relist();
      }
    });
    onLanguageChange(win, () => {
      this.label();
      for (const row of this.rows.values()) {
        row.update();
      }
      if (!this.loading) {
        this.relist();
      }
      if (this.reviewing) {
        this.drawReview(this.reviewing);
      }
    });
  }

  /** @param {Document} doc */
  build(doc) {
    this.list = htmlElement(doc, "div", {
      id: "sval-downloads-list",
      // The keyboard waits on the list itself while the rows are held.
      tabIndex: -1,
      attrs: { role: "list" },
    });
    this.swallowKey = event => this.onHeldKey(event);
    this.clearButton = htmlElement(doc, "sval-button", {
      id: "sval-downloads-clear",
    });
    this.clearButton.addEventListener("click", () => clear(this.win));
    this.footer = htmlElement(
      doc,
      "div",
      { id: "sval-downloads-footer" },
      this.clearButton
    );
    this.main = htmlElement(
      doc,
      "div",
      { id: "sval-downloads-main", className: "sval-downloads-view" },
      this.alone ? null : this.viewSwitch(doc),
      this.list,
      this.emptyState(doc),
      this.footer
    );
    this.review = this.reviewView(doc);
    this.popup.append(this.main, this.review);

    this.list.addEventListener("click", event => this.onClick(event));
    this.list.addEventListener("keydown", event => this.onKey(event));
    this.list.addEventListener("focusin", event => {
      const row = this.rowAt(event.target);
      if (row) {
        this.setCurrent(row.download);
      }
    });
    this.list.addEventListener("contextmenu", event => this.onMenu(event));
    this.list.addEventListener("dragstart", event => this.onDrag(event));
    this.label();
  }

  /**
   * Puts the words on the parts the panel keeps from one opening to the
   * next, in Sval's language, which can change while the window is open.
   */
  label() {
    const name = text("downloads-panel-label");
    this.popup.setAttribute("aria-label", name);
    this.list.setAttribute("aria-label", name);
    this.clearButton.textContent = text("downloads-clear-list");
    const views = this.main.querySelector("#sval-downloads-views");
    views?.setAttribute("aria-label", text("downloads-views-label"));
    for (const option of views?.children ?? []) {
      option.textContent = text(
        VIEWS.find(view => String(view.all) === option.value).label
      );
    }
    this.empty.querySelector(".sval-downloads-empty-show").textContent = text(
      "downloads-empty-show-all"
    );
    const back = this.review.querySelector("#sval-downloads-review-back");
    back.title = text("downloads-review-back");
    back.setAttribute("aria-label", text("downloads-review-back"));
    this.review.querySelector("#sval-downloads-review-learn-more").textContent =
      text("downloads-review-learn-more");
  }

  /**
   * The view switch, a `sval-choice` track: arrow keys move between its two
   * segments and choose as they move, and Tab moves on into the list.
   *
   * @param {Document} doc
   * @returns {Element}
   */
  viewSwitch(doc) {
    const group = htmlElement(
      doc,
      "sval-choice",
      {
        id: "sval-downloads-views",
        look: "segments",
      },
      ...VIEWS.map(view =>
        htmlElement(doc, "sval-choice-option", {
          className: "sval-downloads-view-option",
          value: String(view.all),
        })
      )
    );
    group.addEventListener("change", () =>
      listAll(this.win, group.value === "true")
    );
    return group;
  }

  /**
   * The empty states: nothing in this Workspace while others have
   * downloads, with a way to list them, and nothing anywhere.
   *
   * @param {Document} doc
   * @returns {Element}
   */
  emptyState(doc) {
    const show = htmlElement(doc, "sval-button", {
      className: "sval-downloads-empty-show",
    });
    show.addEventListener("click", () => {
      listAll(this.win, true);
      doc.getElementById("sval-downloads-views")?.focus();
    });
    this.empty = htmlElement(
      doc,
      "div",
      { id: "sval-downloads-empty", attrs: { role: "status" } },
      htmlElement(doc, "span", {
        className: "sval-downloads-empty-icon",
        attrs: { "aria-hidden": "true" },
      }),
      htmlElement(doc, "span", { className: "sval-downloads-empty-title" }),
      htmlElement(doc, "span", { className: "sval-downloads-empty-body" }),
      show
    );
    return this.empty;
  }

  /**
   * The review of a held-back download, shown in place of the list: why it
   * was held, and the choice to let it through or delete it.
   *
   * @param {Document} doc
   * @returns {Element}
   */
  reviewView(doc) {
    const back = htmlElement(doc, "button", {
      type: "button",
      id: "sval-downloads-review-back",
    });
    back.addEventListener("click", () => this.closeReview());
    const title = htmlElement(doc, "h2", { id: "sval-downloads-review-title" });
    const body = htmlElement(doc, "p", { id: "sval-downloads-review-body" });
    const learnMore = htmlElement(doc, "a", {
      id: "sval-downloads-review-learn-more",
      // A support topic, which sval.app sends to the docs page that says
      // how Sval knows a file is harmful and what it sends to know.
      href: `${Services.urlFormatter.formatURLPref(
        "app.support.baseURL"
      )}harmful-downloads`,
      hidden: true,
    });
    learnMore.addEventListener("click", event => {
      event.preventDefault();
      this.win.openTrustedLinkIn(learnMore.href, "tab");
      this.close();
    });
    const remove = htmlElement(doc, "sval-button", {
      id: "sval-downloads-review-remove",
      type: "primary",
    });
    const allow = htmlElement(doc, "sval-button", {
      id: "sval-downloads-review-allow",
    });
    remove.addEventListener("click", () => this.decide(false));
    allow.addEventListener("click", () => this.decide(true));
    const view = htmlElement(
      doc,
      "div",
      {
        id: "sval-downloads-review",
        className: "sval-downloads-view",
        hidden: true,
        attrs: {
          role: "group",
          "aria-labelledby": title.id,
          "aria-describedby": body.id,
        },
      },
      htmlElement(
        doc,
        "div",
        { className: "sval-downloads-review-head" },
        back,
        htmlElement(doc, "span", {
          className: "sval-downloads-review-icon",
          attrs: { "aria-hidden": "true" },
        })
      ),
      title,
      body,
      learnMore,
      htmlElement(
        doc,
        "div",
        { className: "sval-downloads-review-buttons" },
        allow,
        remove
      )
    );
    return view;
  }

  // The view each list tells of its downloads (`DownloadList.addView`).

  onDownloadBatchStarting() {
    this.loading = true;
  }

  onDownloadBatchEnded() {
    this.loading = false;
    this.loaded = true;
    this.relist();
    this.openIfReady();
  }

  /**
   * @param {object} download
   * @param {object} [options]
   * @param {object} [options.insertBefore] The download it comes before in
   *   history's list, oldest first, where this list is newest first.
   */
  onDownloadAdded(download, { insertBefore } = {}) {
    const older = this.downloads.indexOf(insertBefore);
    this.downloads.splice(older + 1, 0, download);
    if (!this.loading) {
      this.relist();
      // A download that joins a panel a download opened is held too, so a
      // page that starts a second one can't time a press to it.
      if (this.selfOpened && this.handle.isOpen()) {
        this.hold();
      }
    }
  }

  onDownloadChanged(download) {
    const row = this.rows.get(download);
    if (!row) {
      return;
    }
    row.update();
    if (this.reviewing === download && Row.stateOf(download) !== "review") {
      this.closeReview();
    }
    if (download === this.current) {
      this.setCurrent(download);
    }
    this.drawFooter();
  }

  onDownloadRemoved(download) {
    const index = this.downloads.indexOf(download);
    if (index !== -1) {
      this.downloads.splice(index, 1);
    }
    if (this.reviewing === download) {
      this.closeReview();
    }
    this.relist();
  }

  /** Stops following its lists, as its window closes. */
  detach() {
    lazy.DownloadsCommon.getData(this.win, true).removeView(this);
    this.release();
    panels.delete(this.win);
  }

  /**
   * Shows a row for every download the window's view lists, in order, the
   * Workspace each row is from under All Workspaces, and the empty state
   * and the footer that fit.
   */
  relist() {
    const shown = this.downloads.filter(download => listed(this.win, download));
    const keep = new Set(shown);
    for (const [download, row] of this.rows) {
      if (!keep.has(download)) {
        row.el.remove();
        this.rows.delete(download);
      }
    }
    const stopped = this.drawStopped();
    const all = listsAll(this.win);
    let before = this.list.children[stopped] ?? null;
    for (const download of shown) {
      let row = this.rows.get(download);
      if (!row) {
        row = new Row.DownloadRow(this.win.document, download);
        this.rows.set(download, row);
      }
      if (row.el !== before) {
        this.list.insertBefore(row.el, before);
      }
      before = row.el.nextElementSibling;
      row.drawFrom(all ? labelOf(this.win, download) : null);
    }
    if (!this.rows.has(this.current)) {
      this.current = shown[0] ?? null;
    }
    this.setCurrent(this.current);
    this.drawEmpty(shown.length + stopped);
    this.drawFooter();
  }

  /**
   * Shows, at the top of the list, a row for each site whose downloads
   * Sval stopped in the window, which waits for the user's answer
   * (`SvalAutoDownloads`).
   *
   * @returns {number} How many it shows.
   */
  drawStopped() {
    const entries = lazy.SvalAutoDownloads.stopped(this.win);
    const sites = new Set(entries.map(entry => entry.site));
    for (const [site, el] of this.stoppedRows) {
      if (!sites.has(site)) {
        el.remove();
        this.stoppedRows.delete(site);
      }
    }
    let before = this.list.firstElementChild;
    for (const entry of entries) {
      let el = this.stoppedRows.get(entry.site);
      if (!el) {
        el = this.stoppedRow(entry.site);
        this.stoppedRows.set(entry.site, el);
      }
      el.dataset.blocked = String(entry.blocked);
      // A site set to Block has only Allow Once and Site Settings: each of
      // the others answers a site at Ask.
      for (const action of ["always", "dont", "never"]) {
        el.querySelector(`[data-action="${action}"]`).hidden = entry.blocked;
      }
      for (const button of el.querySelectorAll("[data-action]")) {
        button.textContent = text(STOPPED_CHOICES[button.dataset.action]);
      }
      el.querySelector(".sval-download-name").textContent = entry.blocked
        ? text("downloads-stopped-never", { site: entry.site })
        : text("downloads-stopped-multiple", { site: entry.site });
      el.querySelector(".sval-download-status").textContent = text(
        "downloads-stopped-status"
      );
      if (el !== before) {
        this.list.insertBefore(el, before);
      }
      before = el.nextElementSibling;
    }
    return entries.length;
  }

  /**
   * A stopped site's row: what the site tried, why Sval stopped it, and
   * the user's choices.
   *
   * @param {string} site
   * @returns {Element}
   */
  stoppedRow(site) {
    const doc = this.win.document;
    const id = `sval-download-stopped-${this.stoppedRows.size}-${Date.now()}`;
    const choice = (action, type, run) => {
      const button = htmlElement(doc, "sval-button", {
        type,
        size: "small",
        dataset: { action },
      });
      button.addEventListener("click", () => {
        if (!this.held()) {
          run(this.win, site);
        }
      });
      return button;
    };
    const { SvalAutoDownloads } = lazy;
    return htmlElement(
      doc,
      "div",
      {
        className: "sval-download sval-download-stopped",
        dataset: { state: "stopped", site },
        tabIndex: -1,
        attrs: {
          role: "listitem",
          "aria-labelledby": `${id}-name`,
          "aria-describedby": `${id}-status`,
        },
      },
      htmlElement(doc, "span", {
        className: "sval-download-stopped-icon",
        attrs: { "aria-hidden": "true" },
      }),
      htmlElement(
        doc,
        "span",
        { className: "sval-download-text" },
        htmlElement(doc, "span", {
          id: `${id}-name`,
          className: "sval-download-name",
        }),
        htmlElement(doc, "span", {
          id: `${id}-status`,
          className: "sval-download-status",
        }),
        htmlElement(
          doc,
          "span",
          { className: "sval-download-stopped-choices" },
          choice("once", "primary", (win, name) =>
            SvalAutoDownloads.allowOnce(win, name)
          ),
          choice("always", "secondary", (win, name) =>
            SvalAutoDownloads.allowAlways(win, name)
          ),
          choice("dont", "secondary", (win, name) =>
            SvalAutoDownloads.dontAllow(win, name)
          ),
          choice("never", "secondary", (win, name) =>
            SvalAutoDownloads.neverAllow(win, name)
          ),
          choice("settings", "quiet", (win, name) =>
            SvalAutoDownloads.openSettings(win, name)
          )
        )
      )
    );
  }

  /**
   * Shows the switch's choice and the empty state that fits.
   *
   * @param {number} count How many downloads the view lists.
   */
  drawEmpty(count) {
    const all = listsAll(this.win);
    const views = this.main.querySelector("#sval-downloads-views");
    if (views) {
      views.value = String(all);
    }
    const elsewhere = !this.alone && !count && !!this.downloads.length && !all;
    this.list.hidden = !count;
    this.empty.hidden = count > 0;
    this.empty.toggleAttribute("elsewhere", elsewhere);
    this.empty.querySelector(".sval-downloads-empty-title").textContent =
      elsewhere
        ? text("downloads-empty-title-this-workspace")
        : text("downloads-empty-title");
    let body = text("downloads-empty-body-any-workspace");
    if (this.alone) {
      body = text("downloads-empty-body-this-window");
    } else if (elsewhere) {
      body = text("downloads-empty-body-elsewhere");
    }
    this.empty.querySelector(".sval-downloads-empty-body").textContent = body;
    this.empty.querySelector(".sval-downloads-empty-show").hidden = !elsewhere;
  }

  /** Shows Clear list while the view lists a download it takes. */
  drawFooter() {
    this.footer.hidden = !this.clearing().length;
  }

  /** @returns {object[]} The downloads Clear list takes from the view. */
  clearing() {
    return [...this.rows.keys()].filter(clearable);
  }

  /**
   * Gives the keyboard's place in the list to `download`'s row: its press
   * is the list's one stop for Tab, with its buttons after it, and every
   * other row's are reached by the arrow keys.
   *
   * @param {?object} download
   */
  setCurrent(download) {
    this.current = download;
    for (const [each, row] of this.rows) {
      const here = each === download;
      row.main.tabIndex = here ? 0 : -1;
      for (const button of [row.action, row.remove]) {
        button.tabIndex = here ? 0 : -1;
      }
    }
  }

  /**
   * @param {EventTarget} target
   * @returns {?Row.DownloadRow} The row `target` is in.
   */
  rowAt(target) {
    const el = target?.closest?.(".sval-download");
    return [...this.rows.values()].find(row => row.el === el) ?? null;
  }

  /**
   * Holds the rows of a panel that opened on its own, as a download
   * started, for `security.dialog_enable_delay`, so a page can't make the
   * user's next press, of a key or the pointer, open the file it just sent
   * (`DownloadsPanel._delayPopupItems` in Firefox). While held, the
   * keyboard waits on the list, no row takes a press, every key in the
   * window is swallowed, and a press of Enter or Space, or on a row, holds
   * the rows that long again.
   */
  hold() {
    if (!this.list.hasAttribute("data-held")) {
      this.list.setAttribute("data-held", "");
      for (const type of ["keydown", "keypress", "keyup"]) {
        this.win.addEventListener(type, this.swallowKey, true);
      }
    }
    this.win.clearTimeout(this.holdTimer);
    this.holdTimer = this.win.setTimeout(
      () => this.release(),
      Services.prefs.getIntPref("security.dialog_enable_delay", 1000)
    );
  }

  /**
   * Ends the hold, and moves the keyboard from the list to its place in
   * the list.
   */
  release() {
    this.win.clearTimeout(this.holdTimer);
    this.holdTimer = null;
    if (!this.list.hasAttribute("data-held")) {
      return;
    }
    this.list.removeAttribute("data-held");
    for (const type of ["keydown", "keypress", "keyup"]) {
      this.win.removeEventListener(type, this.swallowKey, true);
    }
    if (this.handle.isOpen() && this.win.document.activeElement === this.list) {
      this.focusTarget()?.focus({ focusVisible: false });
    }
  }

  /**
   * A key while the rows are held, which the window's capture sees before
   * the popup's own keys (`nsXULPopupManager`) and every element do.
   *
   * @param {KeyboardEvent} event
   */
  onHeldKey(event) {
    // Only a key bound for the panel can answer its rows, so the hold leaves
    // the rest of the window's keys alone.
    if (!this.main.contains(event.composedTarget)) {
      return;
    }
    event.preventDefault();
    event.stopImmediatePropagation();
    if (event.type === "keydown" && ["Enter", " "].includes(event.key)) {
      this.hold();
    }
  }

  /** @returns {boolean} Whether a press on a row is held back. */
  held() {
    if (!this.list.hasAttribute("data-held")) {
      return false;
    }
    this.hold();
    return true;
  }

  /** @param {MouseEvent} event */
  onClick(event) {
    if (event.button !== 0) {
      return;
    }
    const row = this.rowAt(event.target);
    if (!row || this.held()) {
      return;
    }
    if (event.target.closest(".sval-downloads-remove")) {
      this.run("remove", row.download);
    } else if (event.target.closest(".sval-download-action")) {
      this.run(row.action.dataset.command, row.download);
    } else if (event.target.closest(".sval-download-main")) {
      this.press(row);
    }
  }

  /**
   * Runs what a press of `row` runs in its download's state.
   *
   * @param {Row.DownloadRow} row
   */
  press(row) {
    const command = Row.mainCommandOf(row.download);
    if (command) {
      this.run(command, row.download);
    }
  }

  /** @param {KeyboardEvent} event */
  onKey(event) {
    const row = this.rowAt(event.target);
    if (!row || event.altKey || event.ctrlKey || event.metaKey) {
      return;
    }
    const onMain = event.target === row.main;
    const rows = [...this.list.children];
    const index = rows.indexOf(row.el);
    let to = null;
    switch (event.key) {
      case "ArrowDown":
        to = rows[index + 1];
        break;
      case "ArrowUp":
        to = rows[index - 1];
        break;
      case "Home":
        to = rows[0];
        break;
      case "End":
        to = rows.at(-1);
        break;
      case "Enter":
      case " ":
        if (onMain) {
          event.preventDefault();
          if (!this.held()) {
            this.press(row);
          }
        }
        return;
      case "Delete":
      case "Backspace":
        if (onMain && Row.canRemove(row.download)) {
          event.preventDefault();
          this.run("remove", row.download);
        }
        return;
      default:
        return;
    }
    event.preventDefault();
    if (to) {
      this.rowAt(to)?.main.focus();
    }
  }

  /** @param {MouseEvent} event */
  onMenu(event) {
    const row = this.rowAt(event.target);
    event.preventDefault();
    if (!row) {
      return;
    }
    this.menuFor = row.download;
    this.setCurrent(row.download);
    this.menu.openAt(event, row.main);
  }

  /**
   * The menu of the row it opened on, with the items its download's state
   * offers.
   *
   * @returns {Array<object|string>}
   */
  menuItems() {
    const download = this.menuFor;
    if (!download) {
      return [];
    }
    const state = Row.stateOf(download);
    return [
      {
        id: "pause",
        label: text("downloads-menu-pause"),
        hidden: state !== "downloading",
        disabled: !Row.canPause(download),
      },
      {
        id: "resume",
        label: text("downloads-menu-resume"),
        hidden: state !== "paused",
      },
      {
        id: "open",
        label: text("downloads-menu-open"),
        hidden: state !== "done",
      },
      {
        id: "show",
        label: text("downloads-action-show"),
        hidden: !Row.hasFile(download),
      },
      "separator",
      {
        id: "page",
        label: text("downloads-menu-go-to-page"),
        hidden: !Row.pageOf(download),
      },
      {
        id: "copy",
        label: text("downloads-menu-copy-link"),
        hidden: !download.source?.url,
      },
      "separator",
      {
        id: "delete",
        label: text("downloads-menu-delete-file"),
        hidden: !Row.hasFile(download),
      },
      {
        id: "remove",
        label: text("downloads-remove-from-list"),
        hidden: !Row.canRemove(download),
      },
    ];
  }

  /**
   * Hands a finished download's file to a drag, as a file another app can
   * take, or the address of it.
   *
   * @param {DragEvent} event
   */
  onDrag(event) {
    const row = this.rowAt(event.target);
    if (!row || Row.stateOf(row.download) !== "done") {
      event.preventDefault();
      return;
    }
    // A DOM event needs the file's existence now, where the download's own
    // record of it is read off the disk later.
    const file = new lazy.FileUtils.File(row.download.target.path);
    if (!file.exists()) {
      event.preventDefault();
      return;
    }
    const { dataTransfer } = event;
    dataTransfer.mozSetDataAt("application/x-moz-file", file, 0);
    dataTransfer.effectAllowed = "copyMove";
    dataTransfer.setData("text/uri-list", Services.io.newFileURI(file).spec);
    dataTransfer.addElement(row.el);
  }

  /**
   * Runs a row's command on `download`.
   *
   * @param {string} command
   * @param {object} download
   */
  run(command, download) {
    switch (command) {
      case "open":
        Row.open(download);
        // Closed at once, so the panel says the press landed before the
        // file's app takes its time to open.
        this.close();
        break;
      case "openWhenDone":
        download.launchWhenSucceeded = !download.launchWhenSucceeded;
        this.rows.get(download)?.update();
        break;
      case "show":
        Row.show(download);
        this.close();
        break;
      case "cancel":
        Row.cancel(download);
        break;
      case "pause":
        Row.pause(download);
        break;
      case "resume":
        Row.resume(download);
        break;
      case "retry":
        Row.retry(download, this.win);
        break;
      case "review":
        this.openReview(download);
        break;
      case "page":
        this.win.openURL(Row.pageOf(download));
        this.close();
        break;
      case "copy":
        lazy.DownloadsCommon.copyDownloadLink(download);
        break;
      case "delete":
        Row.deleteFile(download);
        break;
      case "remove":
        this.remove(download);
        break;
    }
  }

  /**
   * Takes `download` off the list, and keeps the keyboard's place in the
   * list on the row that takes its place.
   *
   * @param {object} download
   */
  remove(download) {
    const row = this.rows.get(download);
    if (row?.el.contains(this.win.document.activeElement)) {
      const next = row.el.nextElementSibling ?? row.el.previousElementSibling;
      (this.rowAt(next)?.main ?? this.clearButton).focus();
    }
    lazy.DownloadsCommon.deleteDownload(download).catch(console.error);
  }

  /**
   * Shows the review of the held-back `download` in place of the list.
   *
   * @param {object} download
   */
  openReview(download) {
    this.reviewing = download;
    this.drawReview(download);
    this.main.hidden = true;
    this.review.hidden = false;
    this.review.querySelector("#sval-downloads-review-remove").focus();
  }

  /**
   * Draws the review's words and choices for `download`.
   *
   * @param {object} download
   */
  drawReview(download) {
    const doc = this.win.document;
    const words = Row.blockedText(download);
    this.review.dataset.verdict = download.error?.reputationCheckVerdict ?? "";
    doc.getElementById("sval-downloads-review-title").textContent = words.title;
    doc.getElementById("sval-downloads-review-body").textContent = words.body;
    doc.getElementById("sval-downloads-review-learn-more").hidden =
      !words.learnMore;
    const remove = doc.getElementById("sval-downloads-review-remove");
    const allow = doc.getElementById("sval-downloads-review-allow");
    remove.textContent = text("downloads-review-delete");
    allow.textContent = download.launchWhenSucceeded
      ? text("downloads-review-open")
      : text("downloads-review-allow");
    // A file an organization's software blocks can't be let through, and
    // `browser.safebrowsing.allowOverride` takes the choice from the user.
    allow.hidden =
      (download.error?.becauseBlockedByContentAnalysis &&
        download.error.reputationCheckVerdict ===
          lazy.Downloads.Error.BLOCK_VERDICT_MALWARE) ||
      !Services.prefs.getBoolPref("browser.safebrowsing.allowOverride", true);
  }

  /** Shows the list again, with the keyboard on the row it left. */
  closeReview() {
    if (this.review.hidden) {
      return;
    }
    const download = this.reviewing;
    this.reviewing = null;
    this.review.hidden = true;
    this.main.hidden = false;
    if (this.handle.isOpen()) {
      (this.rows.get(download)?.main ?? this.focusTarget())?.focus();
    }
  }

  /**
   * The user's choice in the review: to let the download through, or to
   * delete what it fetched with its row.
   *
   * @param {boolean} allowing
   */
  decide(allowing) {
    const download = this.reviewing;
    if (!download) {
      return;
    }
    if (!allowing) {
      this.closeReview();
      this.remove(download);
      return;
    }
    const opening = download.launchWhenSucceeded;
    Row.allow(download, opening);
    if (opening) {
      this.close();
    } else {
      this.closeReview();
    }
  }

  /** @returns {?Element} Where the keyboard goes as the panel opens. */
  focusTarget() {
    if (this.list.hasAttribute("data-held") && !this.list.hidden) {
      return this.list;
    }
    // A site's download waiting for an answer comes first: its row, never
    // one of its answers, which a key the page timed for the panel's
    // opening would otherwise press.
    const waiting = this.list.querySelector(".sval-download-stopped");
    if (waiting) {
      return waiting;
    }
    if (!this.list.hidden && this.current) {
      return this.rows.get(this.current)?.main ?? null;
    }
    if (!this.footer.hidden) {
      return this.clearButton;
    }
    return (
      this.main.querySelector("#sval-downloads-views") ??
      this.empty.querySelector(".sval-downloads-empty-show:not([hidden])")
    );
  }

  /**
   * Opens the panel once its lists have told it of their downloads.
   *
   * @param {object} options
   * @param {boolean} options.manual Opened by the user, where one that
   *   opens itself as a download starts holds its rows (`hold`).
   * @param {boolean} options.key Opened from the keyboard, which shows the
   *   focus ring on the row it lands on.
   */
  open({ manual, key }) {
    if (this.handle.isOpen()) {
      // A download that announces itself in an open panel holds its rows
      // as one that opens it does.
      if (!manual) {
        this.hold();
      }
      this.focusTarget()?.focus();
      return;
    }
    // An opening already on its way takes this one's wishes.
    if (this.waiting) {
      this.waiting.manual ||= manual;
      this.waiting.key ||= key;
      return;
    }
    this.waiting = { manual, key };
    // Opened on a later turn: a download can start as another window, such
    // as the one asking where to save it, closes, which would close a popup
    // opened on the same turn.
    this.win.setTimeout(() => this.openIfReady(), 0);
  }

  openIfReady() {
    if (!this.waiting || !this.loaded || this.loading || this.opening) {
      return;
    }
    const { manual } = this.waiting;
    // A popup can't open over a minimized window, and one that tried would
    // stay half open.
    if (this.win.windowState === this.win.STATE_MINIMIZED) {
      this.waiting = null;
      return;
    }
    const place = lazy.SvalDownloadsButton.anchorOf(this.win);
    if (!place) {
      this.waiting = null;
      return;
    }
    // A finished file may have been moved or deleted since the list last
    // looked; each row reads the disk again as the panel opens.
    for (const download of this.rows.keys()) {
      download.refresh?.().catch(console.error);
    }
    this.selfOpened = !manual;
    if (!manual) {
      this.hold();
    }
    this.opening = true;
    this.win.setTimeout(() => {
      this.opening = false;
      // Closed before its turn came.
      if (!this.waiting) {
        this.release();
        lazy.SvalDownloadsButton.released(this.win);
        return;
      }
      this.handle.openFrom(place.anchor, "bottomright topright", {
        button: place.button,
      });
    }, 0);
  }

  onShown() {
    lazy.DownloadsCommon.getIndicatorData(this.win).attentionSuppressed |=
      lazy.DownloadsCommon.SUPPRESS_PANEL_OPEN;
    // The keyboard starts at the newest download each time it opens.
    this.setCurrent(this.rowAt(this.list.firstElementChild)?.download ?? null);
    const key = !!this.waiting?.key;
    this.waiting = null;
    this.focusTarget()?.focus({ focusVisible: key });
  }

  onHidden() {
    this.waiting = null;
    this.selfOpened = false;
    this.closeReview();
    this.release();
    lazy.DownloadsCommon.getIndicatorData(this.win).attentionSuppressed &=
      ~lazy.DownloadsCommon.SUPPRESS_PANEL_OPEN;
    lazy.SvalDownloadsButton.released(this.win);
  }

  close() {
    this.waiting = null;
    if (this.handle.isOpen()) {
      this.handle.close();
    }
  }

  /** @returns {boolean} Whether it is open, opening or waiting to. */
  isShowing() {
    return !!this.waiting || this.popup.state !== "closed";
  }
}

/**
 * @param {Window} win
 * @returns {DownloadsPanel} `win`'s panel, built the first time.
 */
function panelFor(win) {
  let panel = panels.get(win);
  if (!panel) {
    panel = new DownloadsPanel(win);
    panels.set(win, panel);
  }
  return panel;
}

/**
 * Opens `win`'s Downloads panel from its downloads button, or moves the
 * keyboard into it when it is open.
 *
 * @param {Window} win
 * @param {object} [options]
 * @param {boolean} [options.manual] The user opened it, where it opens
 *   itself as a download starts.
 * @param {boolean} [options.key] The user opened it from the keyboard.
 */
export function open(win, { manual = false, key = false } = {}) {
  panelFor(win).open({ manual, key });
}

/** @param {Window} win */
export function close(win) {
  panels.get(win)?.close();
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win`'s panel is open, opening or waiting to.
 */
export function isShowing(win) {
  return !!panels.get(win)?.isShowing();
}

/**
 * Shows in `win`'s panel, if it has been built, the downloads its view
 * lists now.
 *
 * @param {Window} win
 */
export function relist(win) {
  panels.get(win)?.relist();
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win`'s panel lists a download Clear list takes.
 */
export function canClear(win) {
  return !!panels.get(win)?.clearing().length;
}

/**
 * Deletes the stopped downloads `win`'s panel lists, and leaves other
 * views' downloads alone: their records in history first, so history's list
 * has nothing to show once the session's copies go
 * (`DownloadHistoryList.onDownloadRemoved`).
 *
 * @param {Window} win
 */
export async function clear(win) {
  const panel = panels.get(win);
  const downloads = panel?.clearing() ?? [];
  if (!downloads.length) {
    return;
  }
  if (!panel.isPrivate) {
    await lazy.PlacesUtils.history.remove([
      ...new Set(downloads.map(lazy.DownloadHistory.historyUrlOf)),
    ]);
  }
  const list = await lazy.Downloads.getList(
    panel.isPrivate ? lazy.Downloads.PRIVATE : lazy.Downloads.PUBLIC
  );
  list.removeFinished(download => downloads.includes(download));
}

/**
 * @param {Window} win
 * @returns {?Element} `win`'s panel, once built.
 */
export function popupOf(win) {
  return panels.get(win)?.popup ?? null;
}

export const SvalDownloadsPanel = {
  PANEL_ID,
  MENU_ID,
  open,
  close,
  isShowing,
  relist,
  canClear,
  clear,
  popupOf,
};
