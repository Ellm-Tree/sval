/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Clear Recent History (`clear-history.xhtml`): a time range and the kinds
 * of data to clear, each kept in its pref branch, cleared through Firefox's
 * `Sanitizer` as its own dialog cleared them.
 *
 * `window.arguments[0]` is what the opener passes, as `Sanitizer.showUI`
 * and Settings pass it to Firefox's dialog: `mode`, `inBrowserWindow`,
 * and `onAccept` and `onCancel`, one of which is called once the dialog
 * closes. Each mode keeps its choices in a pref branch of its own:
 * - none: Clear Recent History, from a browser window.
 * - `clearSiteData`: Settings' Clear Data.
 * - `clearOnShutdown`: what Sval clears as it closes, saved and not cleared.
 *
 * Browsing history comes with the choice of whose history to clear
 * (history-sync spec §4.2): this device's, the default every time, or
 * every device's, which `SvalHistorySync` applies to the clear this runs.
 */

"use strict";

const { Sanitizer } = ChromeUtils.importESModule(
  "resource:///modules/Sanitizer.sys.mjs"
);

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  DownloadUtils: "resource://gre/modules/DownloadUtils.sys.mjs",
  SiteDataManager: "resource:///modules/SiteDataManager.sys.mjs",
  SvalBackups: "moz-src:///browser/components/sval/SvalBackups.sys.mjs",
  SvalHistorySync: "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
});

/** Each mode's title, its answer, its pref branch, and whether it clears. */
const MODES = {
  browser: {
    title: text("history-clear-recent-title"),
    ok: text("history-clear-confirm"),
    branch: "privacy.clearHistory.",
    clears: true,
  },
  clearSiteData: {
    title: text("history-clear-data-title"),
    ok: text("history-clear-confirm"),
    branch: "privacy.clearSiteData.",
    clears: true,
  },
  clearOnShutdown: {
    title: text("history-clear-on-close-title"),
    ok: text("history-clear-on-close-confirm"),
    branch: "privacy.clearOnShutdown_v2.",
    clears: false,
  },
};

/**
 * What can be cleared, each by its `Sanitizer` item name, which is its pref
 * in each mode's branch. `size` names a kind whose size the dialog shows.
 * `rangeNote` takes the note's place over a range shorter than Everything,
 * for a kind that leaves part of itself to a clear of Everything.
 */
const ITEMS = [
  {
    id: "browsingHistoryAndDownloads",
    title: text("history-clear-history"),
    note: text("history-clear-history-note"),
  },
  {
    id: "cookiesAndStorage",
    title: text("history-clear-cookies"),
    note: text("history-clear-cookies-note"),
    size: "site",
  },
  {
    id: "cache",
    title: text("history-clear-cache"),
    note: text("history-clear-cache-note"),
    size: "cache",
  },
  {
    id: "formdata",
    title: text("history-clear-forms"),
    note: text("history-clear-forms-note"),
  },
  {
    id: "siteSettings",
    title: text("history-clear-site-settings"),
    note: text("history-clear-site-settings-note"),
    // A site's choices sync and carry no time, so only a clear of
    // Everything resets them (`Sanitizer.items.siteSettings`).
    rangeNote: text("history-clear-site-settings-range-note"),
  },
];

/** The time ranges, by `Sanitizer`'s timespan. */
function timeRanges() {
  const midnight = new Intl.DateTimeFormat(undefined, {
    hour: "numeric",
    minute: "numeric",
  }).format(new Date().setHours(0, 0, 0, 0));
  return [
    [Sanitizer.TIMESPAN_HOUR, text("history-clear-range-hour")],
    [Sanitizer.TIMESPAN_2HOURS, text("history-clear-range-two-hours")],
    [Sanitizer.TIMESPAN_4HOURS, text("history-clear-range-four-hours")],
    [
      Sanitizer.TIMESPAN_TODAY,
      text("history-clear-range-today", { time: midnight }),
    ],
    [Sanitizer.TIMESPAN_EVERYTHING, text("history-clear-range-everything")],
  ];
}

/** `SiteDataManager`'s name for each timespan the list offers. */
const SPAN_NAMES = new Map([
  [Sanitizer.TIMESPAN_EVERYTHING, "TIMESPAN_EVERYTHING"],
  [Sanitizer.TIMESPAN_HOUR, "TIMESPAN_HOUR"],
  [Sanitizer.TIMESPAN_2HOURS, "TIMESPAN_2HOURS"],
  [Sanitizer.TIMESPAN_4HOURS, "TIMESPAN_4HOURS"],
  [Sanitizer.TIMESPAN_TODAY, "TIMESPAN_TODAY"],
]);

const SvalClearHistory = {
  /** @type {object} What the opener passed. */
  args: {},

  /** Whether `onAccept` or `onCancel` has been called. */
  answered: false,

  /** Each kind's size, once read: `site` by timespan, and `cache`. */
  sizes: null,

  start() {
    const arg = window.arguments?.[0];
    this.args = arg?.wrappedJSObject ?? arg ?? {};
    this.mode = MODES[this.args.mode] ?? MODES.browser;
    Sanitizer.maybeMigratePrefs(
      this.args.mode === "clearOnShutdown" ? "clearOnShutdown" : "cpd"
    );
    const title = document.getElementById("sval-ch-title");
    title.textContent = this.mode.title;
    // `SubDialog` names the frame for the page's title.
    document.title = this.mode.title;
    document.documentElement.dataset.mode = this.args.mode ?? "browser";

    this.span = document.getElementById("sval-ch-span");
    this.span.options = timeRanges().map(([value, label]) => [
      String(value),
      label,
    ]);
    this.span.value = String(
      Services.prefs.getIntPref(Sanitizer.PREF_TIMESPAN, 1)
    );
    this.span.addEventListener("change", () => this.update());
    document.getElementById("sval-ch-range").hidden = !this.mode.clears;

    this.drawItems();

    this.ok = document.getElementById("sval-ch-ok");
    this.ok.textContent = this.mode.ok;
    this.ok.addEventListener("click", () => this.accept());
    const cancel = document.getElementById("sval-ch-cancel");
    cancel.addEventListener("click", () => window.close());
    window.addEventListener("unload", () => this.answer(false));

    const card = document.querySelector("sval-dialog");
    // The sizes arrive and the warning comes and goes while the card is up,
    // and `SubDialog` measured the page once, at load.
    new ResizeObserver(() => {
      if (document.readyState === "complete") {
        const focused = document.activeElement;
        window.resizeDialog?.();
        focused?.focus();
      }
    }).observe(card);
    this.update();
    if (!window.frameElement) {
      // `Sanitizer.showUI` opens a window of its own where no browser window
      // holds a modal box. The window opens at the page's narrowest, which
      // the card's cap to the viewport would keep, so the window takes the
      // card's size once it is drawn.
      card.style.setProperty("--sval-dialog-max-width", "none");
      card.updateComplete.then(() =>
        window.requestAnimationFrame(() => window.sizeToContent())
      );
    }
    card.focusDefault();
    if (this.mode.clears) {
      this.readSizes().catch(console.error);
    }
  },

  /** Draws a checkbox for each kind, and the history's scope under it. */
  drawItems() {
    const list = document.getElementById("sval-ch-items");
    this.boxes = new Map();
    for (const item of ITEMS) {
      const row = document.createElement("label");
      row.className = "sval-dialog-check sval-ch-item";
      row.dataset.item = item.id;
      const box = document.createElement("sval-checkbox");
      box.id = `sval-ch-${item.id}`;
      box.checked = Services.prefs.getBoolPref(
        this.mode.branch + item.id,
        false
      );
      box.setAttribute("aria-labelledby", `${box.id}-title`);
      box.setAttribute("aria-describedby", `${box.id}-note`);
      box.addEventListener("change", () => this.update());
      const words = document.createElement("span");
      words.className = "sval-dialog-check-words";
      const title = document.createElement("span");
      title.className = "sval-dialog-check-title";
      title.id = `${box.id}-title`;
      title.textContent = item.title;
      const note = document.createElement("span");
      note.className = "sval-dialog-check-note";
      note.id = `${box.id}-note`;
      note.textContent = item.note;
      words.append(title, note);
      row.append(box, words);
      list.append(row);
      this.boxes.set(item.id, { box, title, note, row, item });
      if (item.id === "browsingHistoryAndDownloads" && this.mode.clears) {
        list.append(this.drawScope());
      }
    }
  },

  /**
   * The choice of whose history to clear, under the history's checkbox,
   * and the line that says what a clear leaves on other devices. A clear of
   * this device's history leaves the other devices' visits, and one of
   * every device's removes the visits this device holds, so a visit another
   * device has not published yet outlives either.
   *
   * @returns {Element}
   */
  drawScope() {
    const scope = document.createElement("div");
    scope.className = "sval-ch-scope";
    this.scope = document.createElement("sval-choice");
    this.scope.id = "sval-ch-scope";
    this.scope.setAttribute("aria-label", text("history-clear-scope-label"));
    this.scope.setAttribute("aria-describedby", "sval-ch-scope-note");
    for (const [value, label] of [
      ["device", text("history-clear-scope-device")],
      ["all", text("history-clear-scope-all")],
    ]) {
      const option = document.createElement("sval-choice-option");
      option.setAttribute("value", value);
      option.textContent = label;
      this.scope.append(option);
    }
    this.scope.value = "device";
    const note = document.createElement("p");
    note.className = "sval-dialog-check-note";
    note.id = "sval-ch-scope-note";
    note.textContent = text("history-clear-scope-note");
    scope.append(this.scope, note);
    return scope;
  },

  /** @returns {number} The chosen timespan. */
  get timespan() {
    return parseInt(this.span.value, 10);
  },

  /** @returns {string[]} The kinds checked. */
  get chosen() {
    return [...this.boxes]
      .filter(([, { box }]) => box.checked)
      .map(([id]) => id);
  },

  /**
   * Follows the choices: the answer needs a kind to clear, the scope
   * applies only to history, and clearing everything says so.
   */
  update() {
    const chosen = this.chosen;
    this.ok.disabled = !chosen.length;
    if (this.scope) {
      this.scope.disabled = !chosen.includes("browsingHistoryAndDownloads");
    }
    const warning = document.getElementById("sval-ch-warning");
    const everything =
      this.mode.clears && this.timespan === Sanitizer.TIMESPAN_EVERYTHING;
    warning.hidden = !everything;
    warning.textContent = text("history-clear-everything-warning");
    for (const { note, row, item } of this.boxes.values()) {
      if (item.rangeNote) {
        const ranged = this.mode.clears && !everything;
        note.textContent = ranged ? item.rangeNote : item.note;
        row.dataset.note = ranged ? "range" : "all";
      }
    }
    this.showSizes();
  },

  /** Reads how much each sized kind holds, for every timespan. */
  async readSizes() {
    // Settings reads the sites as it opens. A browser window has not.
    if (this.args.inBrowserWindow) {
      await lazy.SiteDataManager.updateSites();
    }
    const [site, cache] = await Promise.all([
      lazy.SiteDataManager.getQuotaUsageForTimeRanges([...SPAN_NAMES.values()]),
      lazy.SiteDataManager.getCacheSize(),
    ]);
    this.sizes = { site, cache };
    this.showSizes();
  },

  /** Puts each sized kind's size, for the chosen timespan, in its title. */
  showSizes() {
    for (const { title, item } of this.boxes.values()) {
      if (!item.size) {
        continue;
      }
      const bytes =
        item.size === "site"
          ? this.sizes?.site[SPAN_NAMES.get(this.timespan)]
          : this.sizes?.cache;
      if (bytes === undefined || !this.mode.clears) {
        title.textContent = item.title;
        continue;
      }
      const [size, unit] = lazy.DownloadUtils.convertByteUnits(bytes);
      title.textContent = text("history-clear-item-size", {
        title: item.title,
        size,
        unit,
      });
    }
  },

  /** Keeps the choices in the mode's prefs. */
  savePrefs() {
    if (this.mode.clears) {
      Services.prefs.setIntPref(Sanitizer.PREF_TIMESPAN, this.timespan);
    }
    for (const [id, { box }] of this.boxes) {
      Services.prefs.setBoolPref(this.mode.branch + id, box.checked);
    }
  },

  /** The answer: clears what is checked, or saves it for quitting. */
  async accept() {
    if (this.ok.disabled) {
      return;
    }
    this.savePrefs();
    if (!this.mode.clears) {
      this.answer(true);
      window.close();
      return;
    }
    const items = this.chosen;
    lazy.SvalHistorySync.nextClearScope =
      items.includes("browsingHistoryAndDownloads") &&
      this.scope.value === "all"
        ? "all"
        : "device";
    this.ok.disabled = true;
    this.ok.textContent = text("history-clearing");
    document.getElementById("sval-ch-cancel").disabled = true;
    const range = Sanitizer.getClearRange(this.timespan);
    try {
      await Sanitizer.sanitize(items, { ignoreTimespan: !range, range });
      if (items.includes("browsingHistoryAndDownloads")) {
        // A backup of the Workspaces holds the tabs of its day, whatever
        // the range cleared and whether or not history held a page of it.
        if (!(await lazy.SvalBackups.forget())) {
          lazy.SvalLog.warn("clear history: the backups stay owed a deleting");
        }
      }
      if (!this.args.inBrowserWindow) {
        // Settings shows each site's data, which the clear changed.
        lazy.SiteDataManager.updateSites();
      }
    } catch (err) {
      lazy.SvalLog.warn(
        `clear history: the clear failed: ${lazy.SvalLog.errorName(err)}`
      );
    }
    this.answer(true);
    window.close();
  },

  /**
   * Tells the opener how the dialog ended, once.
   *
   * @param {boolean} accepted
   */
  answer(accepted) {
    if (this.answered) {
      return;
    }
    this.answered = true;
    const done = accepted ? this.args.onAccept : this.args.onCancel;
    if (typeof done === "function") {
      done();
    }
  },
};

if (document.readyState === "loading") {
  document.addEventListener(
    "DOMContentLoaded",
    () => SvalClearHistory.start(),
    { once: true }
  );
} else {
  SvalClearHistory.start();
}
