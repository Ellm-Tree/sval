/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What import offers and what the user chose (import spec §5): every browser
 * found on this computer, one row each however many profiles it keeps, what
 * each holds, and for a ticked one the workspaces it brings with their names
 * and contents, where its bookmarks go, and whether its history comes too.
 *
 * Shared by the import page (`import.js`) and first run's import step
 * (`first-run.js`), so both offer the same thing. It writes nothing: `plan()`
 * is what `SvalImport.runImport` takes.
 *
 * A ticked row opens in place, and folds to one line saying what it will
 * import: the names have to be seen before anything is written (0087), and
 * only the browser used last starts ticked, so only one row starts open.
 *
 * A classic script in a chrome document, so the modules come through
 * `ChromeUtils`. Its stylesheet is `import.css`, in the design system's
 * semantic tokens, which each page defines.
 */

"use strict";

const SvalImportPicker = (() => {
  const Color = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalColor.sys.mjs"
  );
  const Sources = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalImportSources.sys.mjs"
  );
  const Model = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalImportModel.sys.mjs"
  );
  const Files = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalImportFiles.sys.mjs"
  );
  const { iconURL } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
  );
  const { htmlElement, shadeScrollEdges } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { SvalLog } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalLog.sys.mjs"
  );
  const { SvalPasswordManager } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPasswordManager.sys.mjs"
  );
  const { ARCHIVE_TIMES, DEFAULT_CHOICE, NEVER } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/import.ftl");

  const { AppConstants } = ChromeUtils.importESModule(
    "resource://gre/modules/AppConstants.sys.mjs"
  );

  /**
   * Each browser's logo, beside its name. Firefox ships Chrome's, Opera's,
   * Edge's and Safari's for its own import, Edge's on macOS and Windows and
   * Safari's on macOS alone (its migration `jar.mn`); Sval carries the rest.
   * A logo a platform does not ship is left out, and a URL a build does not
   * register is fatal under test.
   */
  const MIGRATION_BRANDS = "chrome://browser/content/migration/brands/";
  const { platform } = AppConstants;
  const LOGOS = Object.freeze({
    chrome: `${MIGRATION_BRANDS}chrome.png`,
    opera: `${MIGRATION_BRANDS}opera.png`,
    ...((platform === "macosx" || platform === "win") && {
      edge: `${MIGRATION_BRANDS}edge.png`,
    }),
    ...(platform === "macosx" && { safari: `${MIGRATION_BRANDS}safari.png` }),
    brave: "chrome://browser/content/sval/import-brands/brave.png",
    vivaldi: "chrome://browser/content/sval/import-brands/vivaldi.png",
    arc: "chrome://browser/content/sval/import-brands/arc.png",
    dia: "chrome://browser/content/sval/import-brands/dia.png",
    orion: "chrome://browser/content/sval/import-brands/orion.png",
    firefox: "chrome://browser/content/sval/import-brands/firefox.png",
    zen: "chrome://browser/content/sval/import-brands/zen.png",
    html: iconURL("import-file"),
  });

  /** What a logo that is not shipped on this platform falls back to. */
  const NO_LOGO = iconURL("unknown-browser");

  /** The sources whose profiles each keep cookies of their own. */
  const PROFILE_JARS = new Set([
    "chrome",
    "edge",
    "brave",
    "vivaldi",
    "arc",
    "dia",
  ]);
  /**
   * The sources whose readers never count logins (`harvest.logins` is null),
   * so Sval cannot say whether they hold any (import spec §8).
   */
  const UNCOUNTED_LOGINS = new Set(["safari", "firefox", "zen"]);
  /** A preview lists this many tabs, then says how many more there are. */
  const PREVIEW_TABS = 5;

  /**
   * @param {string[]} names
   * @returns {string} the names as a list inside a sentence, built a name at
   *   a time so that a translation words each join.
   */
  const andList = names =>
    names.length > 1
      ? names.reduce((list, name, at) =>
          text(
            at === names.length - 1 ? "import-list-last" : "import-list-more",
            { list, name }
          )
        )
      : names[0];

  const capitalized = words => words.charAt(0).toUpperCase() + words.slice(1);

  /**
   * One of Sval's Lucide glyphs, drawn in its element's `fill`.
   *
   * @param {Document} doc
   * @param {string} name The icon's name in `SvalIcons`.
   * @param {string} className
   * @returns {Element}
   */
  function glyph(doc, name, className) {
    return htmlElement(doc, "img", {
      className,
      src: iconURL(name),
      alt: "",
    });
  }

  /**
   * A browser's logo, or a globe where the platform does not ship it.
   *
   * @param {Document} doc
   * @param {string} source A profile's `source`.
   * @param {string} className
   * @returns {Element}
   */
  function logo(doc, source, className) {
    const img = htmlElement(doc, "img", {
      className,
      src: LOGOS[source] ?? NO_LOGO,
      alt: "",
    });
    img.addEventListener(
      "error",
      () => {
        img.src = NO_LOGO;
        img.dataset.fallback = "true";
      },
      { once: true }
    );
    return img;
  }

  /** The picker, drawn into one element of a page. */
  class Picker {
    /**
     * @param {Element} root Where the picker draws itself.
     * @param {object} [options]
     * @param {object} [options.roots] Where the readers look, for tests.
     * @param {boolean} [options.logins] Whether to show the logins hand-off
     *   at the picker's foot, folded. First run shows it on its password
     *   manager step instead.
     * @param {boolean} [options.archive] Whether a browser that archived idle
     *   tabs, Arc, offers to keep doing so (idle-tab archive spec §7.5).
     *   First run's import step does.
     * @param {Function} [options.onChange] Called whenever the choices change,
     *   and once the browsers are read.
     */
    constructor(
      root,
      { roots, logins = true, archive = false, onChange = () => {} } = {}
    ) {
      this._root = root;
      this._roots = roots;
      this._showLogins = logins;
      this._offerArchive = archive;
      this._onChange = onChange;
      this._doc = root.ownerDocument;
      /** Whether every browser found has been read. */
      this.loaded = false;
      /**
       * One per browser found: `{ browser, harvest, error, needsAccess,
       * ticked, folded, windows, views, bookmarks, bookmarksName, history,
       * lastUsed, el }`. `windows` is the plan's choices, one per workspace
       * the harvest brings, `{ import, name, isolated }`, where `isolated`
       * is the user's answer on the workspace's line or null while
       * `_isolated` decides it; `views` holds each line's preview state,
       * `{ open, group }`.
       */
      this._rows = [];
      /** @type {Promise|null} The Full Disk Access recheck in flight. */
      this._rechecking = null;
      /** Whether the logins hand-off shows its steps. */
      this._stepsOpen = false;

      const doc = this._doc;
      const status = (className, icon, words) =>
        htmlElement(
          doc,
          "p",
          { className: `sval-im-status ${className}` },
          glyph(doc, icon, "sval-im-status-glyph"),
          words
        );
      this._els = {
        // The one live region: what the scan found, a browser Sval can read
        // once access is given, a file added. Its text is changed in place,
        // which a screen reader announces, and a picker on a step not yet
        // shown announces nothing.
        announce: htmlElement(doc, "p", {
          className: "sval-visually-hidden",
          attrs: { role: "status" },
        }),
        looking: status("sval-im-looking", "loading", text("import-looking")),
        none: status("sval-im-none", "info", text("import-none-found")),
        sources: htmlElement(doc, "ul", {
          className: "sval-im-sources",
          attrs: { "aria-label": text("import-sources-label") },
        }),
        addFile: htmlElement(
          doc,
          "sval-button",
          { className: "sval-im-add-file" },
          text("import-add-file")
        ),
        logins: htmlElement(doc, "div", {
          className: "sval-im-logins",
          hidden: true,
        }),
      };
      this._els.none.hidden = true;
      const term = (word, rest) => [
        htmlElement(doc, "dt", {}, word),
        htmlElement(doc, "dd", {}, rest),
      ];
      const defs = htmlElement(
        doc,
        "dl",
        { className: "sval-im-defs" },
        ...term(
          text("import-term-workspaces"),
          text("import-term-workspaces-meaning")
        ),
        ...term(
          text("import-term-favorites"),
          text("import-term-favorites-meaning")
        )
      );
      this._els.file = htmlElement(
        doc,
        "div",
        { className: "sval-im-file", hidden: true },
        this._els.addFile,
        htmlElement(
          doc,
          "p",
          { className: "sval-im-file-hint" },
          text("import-add-file-hint")
        )
      );
      const marker = () =>
        htmlElement(doc, "div", {
          className: "sval-im-end",
          attrs: { "aria-hidden": "true" },
        });
      const topMarker = marker();
      const bottomMarker = marker();
      const list = htmlElement(
        doc,
        "div",
        { className: "sval-im-list" },
        topMarker,
        this._els.looking,
        this._els.none,
        this._els.sources,
        this._els.file,
        bottomMarker
      );
      // The list's hairlines cast the shadows of the rows past them. Each
      // is a box of no height of its own, which a scroller's border cannot
      // be.
      const top = htmlElement(doc, "div", {
        className: "sval-im-edge sval-edge-above",
      });
      const bottom = htmlElement(doc, "div", {
        className: "sval-im-edge sval-edge-below",
      });
      shadeScrollEdges(list, { topMarker, bottomMarker, top, bottom });
      this._els.addFile.addEventListener("click", () =>
        this._pickFile().catch(err =>
          SvalLog.error(
            `import: could not add a file: ${SvalLog.errorName(err)}`
          )
        )
      );
      root.append(
        defs,
        top,
        list,
        bottom,
        this._els.logins,
        this._els.announce
      );
      // Full Disk Access is granted in System Settings, outside Sval, so a
      // row waiting on it looks again whenever Sval comes back to the front.
      doc.defaultView.addEventListener("focus", () => this._recheckAccess());
    }

    /**
     * Finds and reads every browser, and draws them.
     *
     * @returns {Promise<void>}
     */
    async load() {
      const browsers = await Sources.findBrowsers(this._roots);
      // A browser read whole and found to hold nothing is not offered.
      this._rows = (await Promise.all(browsers.map(b => this._read(b)))).filter(
        row => !row.harvest || !Model.holdsNothing(row.harvest)
      );
      this._preselect();
      this._els.looking.hidden = true;
      this._els.none.hidden = !!this._rows.length;
      this._els.sources.hidden = !this._rows.length;
      for (const row of this._rows) {
        row.el = this._renderRow(row);
        this._els.sources.append(row.el);
      }
      this.loaded = true;
      // A file's row joins the rows the scan found, so it is offered once
      // they are there.
      this._els.file.hidden = false;
      this._announce(
        this._rows.length
          ? text("import-found", { count: this._rows.length })
          : this._els.none.textContent,
        this._rows.length ? "found" : "none"
      );
      this._sync();
    }

    /**
     * Says `words` through the picker's live region.
     *
     * @param {string} words
     * @param {string} said What it says, as the region's `data-said`: `found`
     *   or `none` for the scan, `unreadable` for a file added, `readable`
     *   for a row access let Sval read.
     */
    _announce(words, said) {
      this._els.announce.dataset.said = said;
      this._els.announce.textContent = words;
    }

    /**
     * Adds a row for a bookmarks HTML file (favorites-native spec §15.3),
     * ticked and open. A file holds bookmarks alone, so its row offers no
     * history and no logins hand-off.
     *
     * @param {string} path
     * @returns {Promise<void>}
     */
    async addFile(path) {
      const already = this._rows.find(
        r => r.browser.source === "html" && r.browser.profiles[0].dir === path
      );
      if (already) {
        already.el.querySelector(".sval-im-tick")?.focus();
        return;
      }
      const name = PathUtils.filename(path);
      const file = Picker.fileBrowser(path);
      const row = await this._read(file.browser);
      row.ticked = !!row.harvest;
      row.history = false;
      row.bookmarksName = file.bookmarksName;
      // In `_rows` before it is drawn: its ids and its radios' group are
      // named by its place there.
      this._rows.push(row);
      row.el = this._renderRow(row);
      this._els.none.hidden = true;
      this._els.sources.hidden = false;
      this._els.sources.append(row.el);
      this._sync();
      // The file picker hands focus back to its button; the new row takes
      // it, or, for a file Sval could not read, the user is told.
      if (row.harvest) {
        row.el.querySelector(".sval-im-tick").focus();
      } else {
        this._announce(text("import-could-not-read", { name }), "unreadable");
      }
    }

    /** Asks for a bookmarks file and adds it. */
    async _pickFile() {
      const path = await Picker.pickBookmarksFile(this._doc.defaultView);
      if (path) {
        await this.addFile(path);
      }
    }

    /** @returns {boolean} whether any browser was found. */
    found() {
      return !!this._rows.length;
    }

    /** @returns {boolean} whether the user's choices import anything. */
    hasChoices() {
      return this._ticked().some(
        row =>
          row.windows.some(w => w.import) ||
          row.bookmarks !== Model.BOOKMARKS_TO.none ||
          row.history
      );
    }

    /** @returns {object[]} what `SvalImport.runImport` takes. */
    plan() {
      return this._ticked().map(row => ({
        browser: row.browser,
        harvest: row.harvest,
        windows: row.windows.map((choice, i) => ({
          import: choice.import,
          name: choice.name,
          isolated: this._windowIsolated(row, i),
        })),
        bookmarks: row.bookmarks,
        bookmarksName: row.bookmarksName,
        history: row.history,
        autoArchive: row.autoArchive?.on ? row.autoArchive.choice : null,
      }));
    }

    /**
     * @returns {string[]} the ticked sources Sval counted no logins in, once
     *   each, so the hand-off can say why they are not on it.
     */
    noLoginSources() {
      const listed = new Set(this.loginSources());
      return [
        ...new Set(
          this._ticked()
            .filter(row => !row.harvest.file)
            .map(row => row.browser.source)
            // A browser with no export steps offers no export at all, so
            // the hand-off neither lists it nor says it has none.
            .filter(
              source => !listed.has(source) && Sources.EXPORT_STEPS[source]
            )
        ),
      ];
    }

    /** @returns {string[]} the ticked sources holding logins, once each. */
    loginSources() {
      return [
        ...new Set(
          this._ticked()
            .filter(row => !row.harvest.file)
            .filter(row => Picker.hasLogins(row.browser.source, row.harvest))
            .map(row => row.browser.source)
        ),
      ];
    }

    /**
     * Whether a source holds logins worth moving: a Chromium source says how
     * many it has, and Safari's, Firefox's and Zen's are never counted, so
     * their hand-off is always offered (import spec §8).
     *
     * @param {string} source A profile's `source`.
     * @param {object} harvest Its harvest.
     * @returns {boolean}
     */
    static hasLogins(source, harvest) {
      return harvest.logins === null
        ? UNCOUNTED_LOGINS.has(source)
        : harvest.logins > 0;
    }

    /**
     * The logins hand-off (import spec §5.1): one notice for every browser
     * being imported. Only exporting differs between browsers, so step 1 has
     * a line for each, and steps 2 and 3 are written once.
     *
     * @param {Document} doc Where to make it.
     * @param {string[]} sources Profile `source`s, once each.
     * @param {object|null} manager The chosen password manager, if any.
     * @param {object} [options]
     * @param {string[]} [options.without] Ticked sources with no saved
     *   logins, named so their absence from the steps is explained.
     * @param {boolean} [options.open] Whether the steps show.
     * @param {Function} [options.onToggle] Given, the notice has a Show steps
     *   button that calls it.
     * @returns {Element} the notice.
     */
    static handoff(
      doc,
      sources,
      manager,
      { without = [], open = true, onToggle } = {}
    ) {
      const names = sources.map(source => Sources.SOURCE_NAMES[source]);
      const noneNames = without.map(w => Sources.SOURCE_NAMES[w]);
      // Every browser ticked has none: the notice says so, and there are no
      // steps to follow.
      if (!sources.length) {
        return htmlElement(
          doc,
          "div",
          {
            className: "sval-im-handoff",
            attrs: {
              role: "note",
              "data-logins": "none",
              "data-without": without.join(" "),
            },
          },
          htmlElement(
            doc,
            "div",
            { className: "sval-im-handoff-head" },
            glyph(doc, "password", "sval-im-handoff-glyph"),
            htmlElement(
              doc,
              "div",
              { className: "sval-im-handoff-words" },
              htmlElement(
                doc,
                "span",
                { className: "sval-im-handoff-title" },
                text("import-logins-none-title")
              ),
              htmlElement(
                doc,
                "span",
                { className: "sval-im-handoff-sub" },
                text("import-logins-none-sub", {
                  noneNames: andList(noneNames),
                  noneCount: noneNames.length,
                })
              )
            )
          )
        );
      }
      // Sval can say a browser has logins only when none of the sources
      // is one whose logins are never counted.
      const counted = !sources.some(source => UNCOUNTED_LOGINS.has(source));
      const note = htmlElement(doc, "div", {
        className: "sval-im-handoff",
        attrs: {
          role: "note",
          "data-logins": counted ? "counted" : "uncounted",
          "data-without": without.join(" "),
        },
      });
      const words = htmlElement(
        doc,
        "div",
        { className: "sval-im-handoff-words" },
        htmlElement(
          doc,
          "span",
          { className: "sval-im-handoff-title" },
          text("import-logins-title")
        ),
        htmlElement(
          doc,
          "span",
          { className: "sval-im-handoff-sub" },
          // One message for each of the sentences the line can hold.
          text(
            `import-logins-sub${counted ? "-have" : ""}${noneNames.length ? "-none" : ""}`,
            {
              names: andList(names),
              count: names.length,
              noneNames: andList(noneNames),
              noneCount: noneNames.length,
            }
          )
        )
      );
      const head = htmlElement(
        doc,
        "div",
        { className: "sval-im-handoff-head" },
        glyph(doc, "password", "sval-im-handoff-glyph"),
        words
      );
      note.append(head);
      if (onToggle) {
        const toggle = htmlElement(
          doc,
          "sval-button",
          {
            className: "sval-im-handoff-toggle",
            attrs: { "aria-expanded": String(open) },
          },
          text(open ? "import-logins-hide-steps" : "import-logins-show-steps")
        );
        toggle.addEventListener("click", onToggle);
        head.append(toggle);
      }
      if (!open) {
        return note;
      }

      const step = (n, ...content) =>
        htmlElement(
          doc,
          "li",
          {},
          htmlElement(
            doc,
            "span",
            {
              className: "sval-im-step-number",
              attrs: { "aria-hidden": "true" },
            },
            String(n)
          ),
          htmlElement(
            doc,
            "div",
            { className: "sval-im-step-words" },
            ...content
          )
        );
      const exports = sources.map(source =>
        htmlElement(
          doc,
          "div",
          { className: "sval-im-export" },
          logo(doc, source, "sval-im-export-logo"),
          htmlElement(
            doc,
            "span",
            {},
            htmlElement(doc, "strong", {}, Sources.SOURCE_NAMES[source]),
            ` ${text(Sources.EXPORT_STEPS[source])}`
          )
        )
      );
      const into = manager
        ? [
            text("import-logins-step-import-into", { manager: manager.name }),
            htmlElement(
              doc,
              "span",
              { className: "sval-im-step-detail" },
              `${capitalized(manager.importSteps)}.`
            ),
          ]
        : [text("import-logins-step-import")];
      const last = step(3, text("import-logins-step-delete"));
      last.dataset.tone = "warn";
      const second = step(2, ...into);
      second.dataset.manager = manager?.key ?? "";
      note.append(
        htmlElement(
          doc,
          "ol",
          { className: "sval-im-steps" },
          step(
            1,
            text("import-logins-step-export", { names: andList(names) }),
            ...exports
          ),
          second,
          last
        )
      );
      return note;
    }

    _ticked() {
      return this._rows.filter(row => row.ticked && row.harvest);
    }

    /**
     * Whether a workspace imports isolated unless the user says otherwise
     * (isolated workspaces spec §8). Each of a Chromium browser's profiles
     * is a cookie jar of its own, so when one import takes workspaces from
     * two or more profiles of one browser, those of every profile but its
     * `Default` keep their accounts apart.
     *
     * @param {object} row
     * @param {number} i The workspace's index.
     * @returns {boolean}
     */
    _isolated(row, i) {
      if (!PROFILE_JARS.has(row.browser.source)) {
        return false;
      }
      const importing = new Set(
        row.harvest.windows
          .filter((win, j) => row.windows[j].import)
          .map(win => win.profile)
      );
      return (
        importing.size > 1 &&
        row.harvest.windows[i].profile !== Model.DEFAULT_PROFILE
      );
    }

    /**
     * Whether one workspace imports isolated: the user's answer on its line,
     * or the default for its profile.
     *
     * @param {object} row
     * @param {number} i The workspace's index.
     * @returns {boolean}
     */
    _windowIsolated(row, i) {
      return row.windows[i].isolated ?? this._isolated(row, i);
    }

    /**
     * Shows each workspace's Isolated switch as it stands: which profiles
     * import can change the default of the others'.
     *
     * @param {object} row
     */
    _showIsolation(row) {
      row.el
        ?.querySelectorAll(".sval-im-window .sval-im-isolate")
        .forEach((button, i) =>
          button.setAttribute(
            "aria-pressed",
            String(this._windowIsolated(row, i))
          )
        );
    }

    /**
     * Reads one browser, all its profiles, so its row can say what it holds.
     *
     * @param {object} browser `{ source, profiles }`.
     * @returns {Promise<object>} the row.
     */
    async _read(browser) {
      const row = {
        browser,
        harvest: null,
        error: false,
        held: false,
        needsAccess: false,
        ticked: false,
        folded: false,
        windows: [],
        views: [],
        bookmarks: Model.BOOKMARKS_TO.favorites,
        bookmarksName: text("import-bookmarks-default-name", {
          browser: Sources.SOURCE_NAMES[browser.source],
        }),
        history: true,
        lastUsed: 0,
        el: null,
      };
      const reader = Sources.readerFor(browser.source);
      // Safari's profile directory is the home it was found under.
      if (
        reader.hasFullDiskAccess &&
        !(await reader.hasFullDiskAccess({ home: browser.profiles[0].dir }))
      ) {
        row.needsAccess = true;
        return row;
      }
      try {
        row.harvest = await Sources.harvestBrowser(browser);
      } catch (err) {
        row.needsAccess = Files.accessRefused(err);
        row.error = !row.needsAccess;
        row.held = Files.heldOpen(err);
        return row;
      }
      const names = Model.suggestNames(
        row.harvest.windows,
        this._words(browser)
      );
      row.windows = names.map(name => ({ import: true, name, isolated: null }));
      row.views = names.map(() => ({ open: false, group: null }));
      // Checked unless the browser's own choice was never to archive.
      const archived = row.harvest.autoArchive;
      if (this._offerArchive && archived) {
        row.autoArchive = {
          on: archived !== NEVER,
          choice: archived === NEVER ? DEFAULT_CHOICE : archived,
        };
      }
      for (const profile of browser.profiles) {
        try {
          const { lastModified } = await IOUtils.stat(
            profile.lastUsedPath ?? profile.dir
          );
          row.lastUsed = Math.max(row.lastUsed, lastModified);
        } catch {
          // Unreadable: it says nothing about when the browser was used.
        }
      }
      return row;
    }

    /**
     * The names Sval suggests for a window or workspace that has none, in
     * this source's name.
     *
     * @param {object} browser `{ source, profiles }`.
     * @returns {{window: Function, workspace: Function}}
     */
    _words(browser) {
      const name = Sources.SOURCE_NAMES[browser.source];
      return {
        window: number =>
          text("import-window-default-name", { browser: name, number }),
        workspace: number =>
          text("import-workspace-default-name", { browser: name, number }),
      };
    }

    /**
     * Ticks the browser used most recently, which is the one this person is
     * moving from (import spec §11). Every other row starts unticked.
     */
    _preselect() {
      const readable = this._rows.filter(row => row.harvest);
      if (!readable.length) {
        return;
      }
      readable.sort((a, b) => b.lastUsed - a.lastUsed);
      readable[0].ticked = true;
    }

    /**
     * A row's name: its browser's, or for a bookmarks file, the file's, since
     * two files' rows must be told apart.
     *
     * @param {object} row
     * @returns {string}
     */
    _rowTitle(row) {
      const browser = Sources.SOURCE_NAMES[row.browser.source];
      return row.browser.source === "html"
        ? text("import-file-row-title", {
            kind: browser,
            file: row.browser.profiles[0].name,
          })
        : browser;
    }

    /**
     * Whether a row's workspaces are called Spaces on it: every one is a
     * Space, as Arc's are.
     *
     * @param {object} row
     * @returns {boolean}
     */
    _spaces(row) {
      return (
        !!row.harvest?.windows.length &&
        row.harvest.windows.every(win => win.kind === "space")
      );
    }

    /**
     * @param {object} row
     * @returns {boolean} whether this source's groups are folders, as Arc's
     *   and Zen's are.
     */
    _folders(row) {
      return ["arc", "zen"].includes(row.browser.source);
    }

    /**
     * The line under a row's name: what is wrong, what a folded row will
     * import, or what the browser holds.
     *
     * @param {object} row
     * @returns {string}
     */
    _summary(row) {
      const browser = Sources.SOURCE_NAMES[row.browser.source];
      if (row.needsAccess) {
        return text("import-row-needs-access", { browser });
      }
      if (row.error) {
        if (row.browser.source === "html") {
          return text("import-row-unreadable-file");
        }
        return row.browser.source === "arc" || row.held
          ? this._quitFirst(row)
          : text("import-row-unreadable-browser");
      }
      const c = Model.countHarvest(row.harvest);
      const unit = this._spaces(row) ? "space" : "workspace";
      if (row.ticked && row.folded) {
        // The line lists up to three things. Each has a message for the
        // place it takes, since the line's first word is capitalized.
        const parts = [];
        const later = () => (parts.length ? "-later" : "");
        if (c.windows === 1) {
          parts.push(
            row.windows[0].import
              ? text("import-folded-one", { name: row.windows[0].name })
              : text(`import-folded-no-${unit}`)
          );
        } else if (c.windows) {
          parts.push(
            text(`import-folded-${unit}s`, {
              kept: row.windows.filter(w => w.import).length,
              total: c.windows,
            })
          );
        }
        if (c.bookmarks) {
          const where = {
            [Model.BOOKMARKS_TO.favorites]: "import-folded-bookmarks-favorites",
            [Model.BOOKMARKS_TO.workspace]: "import-folded-bookmarks-workspace",
            [Model.BOOKMARKS_TO.none]: "import-folded-no-bookmarks",
          }[row.bookmarks];
          parts.push(text(where + later(), { name: row.bookmarksName }));
        }
        parts.push(
          text(
            (row.history
              ? "import-folded-history"
              : "import-folded-no-history") + later()
          )
        );
        const [first, second, third] = parts;
        if (third) {
          return text("import-folded-three", { first, second, third });
        }
        return second ? text("import-folded-two", { first, second }) : first;
      }
      if (row.harvest.encryptedSession && !c.windows) {
        return text("import-summary-encrypted", { bookmarks: c.bookmarks });
      }
      let id = "import-summary-nothing";
      if (c.windows) {
        id = `import-summary-${unit}s${c.bookmarks ? "-bookmarks" : ""}`;
      } else if (c.bookmarks) {
        id = "import-summary-bookmarks";
      }
      let summary = text(id, {
        windows: c.windows,
        tabs: c.tabs,
        bookmarks: c.bookmarks,
      });
      // Each wraps the line so far, so that a translation places it.
      if (row.harvest.unread) {
        summary = text("import-summary-unread", {
          summary,
          count: row.harvest.unread,
        });
      }
      if (row.harvest.held) {
        summary = text("import-summary-held", { summary, browser });
      }
      return summary;
    }

    /**
     * The line for a browser that cannot be read while it runs.
     *
     * @param {object} row
     * @returns {string}
     */
    _quitFirst(row) {
      return text("import-row-quit-first", {
        browser: Sources.SOURCE_NAMES[row.browser.source],
      });
    }

    /**
     * Draws a row again, keeping focus on the control that had it.
     *
     * @param {object} row
     * @param {string} [focus] A selector inside the row to focus after.
     */
    _redraw(row, focus) {
      const el = this._renderRow(row);
      row.el.replaceWith(el);
      row.el = el;
      if (focus) {
        el.querySelector(focus)?.focus();
      }
    }

    /**
     * @param {object} row
     * @returns {Element} the `li` for one source row.
     */
    _renderRow(row) {
      const doc = this._doc;
      const problem = !row.harvest;
      const open = row.ticked && !row.folded && !problem;
      const li = htmlElement(this._doc, "li", { className: "sval-im-source" });
      li.toggleAttribute("data-ticked", row.ticked && !problem);
      li.toggleAttribute("data-problem", problem);
      li.dataset.source = row.browser.source;

      const box = htmlElement(this._doc, "sval-checkbox", {
        className: "sval-im-tick",
        checked: row.ticked && !problem,
        disabled: problem,
      });
      box.addEventListener("change", () => {
        row.ticked = box.checked;
        row.folded = false;
        this._redraw(row, ".sval-im-tick");
        this._sync();
      });
      const head = htmlElement(
        this._doc,
        "div",
        { className: "sval-im-source-head" },
        htmlElement(
          this._doc,
          "label",
          { className: "sval-im-source-label" },
          box,
          logo(doc, row.browser.source, "sval-im-logo"),
          htmlElement(
            this._doc,
            "span",
            { className: "sval-im-source-words" },
            htmlElement(
              this._doc,
              "span",
              {
                className: "sval-im-source-name",
                id: this._nameId(row),
              },
              this._rowTitle(row)
            ),
            htmlElement(
              this._doc,
              "span",
              { className: "sval-im-source-summary" },
              this._summary(row)
            )
          )
        )
      );
      if (row.ticked && !problem) {
        const fold = htmlElement(
          this._doc,
          "button",
          {
            type: "button",
            className: "sval-im-fold",
            attrs: {
              "aria-expanded": String(open),
              "aria-label": text(
                open ? "import-row-hide-details" : "import-row-show-details",
                { title: this._rowTitle(row) }
              ),
            },
          },
          glyph(doc, "expand", "sval-im-chevron")
        );
        fold.addEventListener("click", () => {
          row.folded = !row.folded;
          this._redraw(row, ".sval-im-fold");
        });
        head.append(fold);
      }
      li.append(head);

      if (row.needsAccess) {
        const button = htmlElement(
          this._doc,
          "sval-button",
          { className: "sval-im-access-open" },
          text("import-row-open-system-settings")
        );
        button.addEventListener("click", () => this._openFullDiskAccess());
        li.append(
          htmlElement(this._doc, "div", { className: "sval-im-access" }, button)
        );
      }
      if (open) {
        li.append(this._renderDetails(row));
      }
      return li;
    }

    /**
     * @param {object} row
     * @returns {string} the id of the row's name, which names its details.
     */
    _nameId(row) {
      return `sval-im-name-${this._rows.indexOf(row)}`;
    }

    _renderDetails(row) {
      const doc = this._doc;
      const { harvest } = row;
      // A group named for its browser, so two open rows' History boxes say
      // whose they are.
      const details = htmlElement(this._doc, "div", {
        className: "sval-im-details",
        attrs: { role: "group", "aria-labelledby": this._nameId(row) },
      });
      if (harvest.encryptedSession) {
        const browser = Sources.SOURCE_NAMES[row.browser.source];
        details.append(
          htmlElement(
            this._doc,
            "p",
            { className: "sval-im-note", attrs: { role: "note" } },
            glyph(doc, "info", "sval-im-note-glyph"),
            htmlElement(
              this._doc,
              "span",
              {},
              text("import-encrypted-note", { browser })
            )
          )
        );
      }
      if (harvest.windows.length) {
        const title = text(
          this._spaces(row)
            ? "import-windows-title-spaces"
            : "import-windows-title"
        );
        const list = htmlElement(this._doc, "ul", {
          className: "sval-im-windows",
          attrs: { "aria-label": title },
        });
        harvest.windows.forEach((win, i) => {
          list.append(this._renderWindow(row, win, i));
        });
        details.append(
          htmlElement(
            this._doc,
            "div",
            { className: "sval-im-section" },
            htmlElement(
              this._doc,
              "span",
              { className: "sval-im-label", attrs: { "aria-hidden": "true" } },
              title
            ),
            list,
            htmlElement(
              this._doc,
              "p",
              { className: "sval-im-hint" },
              text("import-isolated-hint")
            )
          )
        );
      }
      if (harvest.bookmarks && Model.countHarvest(harvest).bookmarks) {
        details.append(this._renderBookmarks(row));
      }
      if (harvest.file) {
        return details;
      }
      const historyBox = htmlElement(this._doc, "sval-checkbox", {
        checked: row.history,
      });
      historyBox.addEventListener("change", () => {
        row.history = historyBox.checked;
        this._sync();
      });
      details.append(
        htmlElement(
          this._doc,
          "label",
          { className: "sval-im-check" },
          historyBox,
          text("import-history", {
            browser: Sources.SOURCE_NAMES[row.browser.source],
          })
        )
      );
      if (row.autoArchive) {
        details.append(this._renderAutoArchive(row));
      }
      return details;
    }

    /**
     * "Archive tabs you haven't used, like Arc did", with the time beside it.
     *
     * @param {object} row
     * @returns {Element}
     */
    _renderAutoArchive(row) {
      const box = htmlElement(this._doc, "sval-checkbox", {
        className: "sval-im-archive",
        checked: row.autoArchive.on,
      });
      const browser = Sources.SOURCE_NAMES[row.browser.source];
      const after = htmlElement(this._doc, "sval-select", {
        className: "sval-im-archive-after",
        attrs: { "aria-label": text("import-archive-after") },
      });
      for (const time of ARCHIVE_TIMES) {
        const option = htmlElement(
          this._doc,
          "option",
          { value: time.value },
          time.label
        );
        option.selected = time.value === row.autoArchive.choice;
        after.append(option);
      }
      after.disabled = !row.autoArchive.on;
      box.addEventListener("change", () => {
        row.autoArchive.on = box.checked;
        after.disabled = !box.checked;
        this._sync();
      });
      after.addEventListener("change", () => {
        row.autoArchive.choice = after.value;
        this._sync();
      });
      return htmlElement(
        this._doc,
        "div",
        { className: "sval-im-archive-row" },
        htmlElement(
          this._doc,
          "label",
          { className: "sval-im-check" },
          box,
          text("import-archive", { browser })
        ),
        after
      );
    }

    _renderWindow(row, win, i) {
      const doc = this._doc;
      const choice = row.windows[i];
      const view = row.views[i];
      const li = htmlElement(this._doc, "li", { className: "sval-im-window" });
      const box = htmlElement(this._doc, "sval-checkbox", {
        checked: choice.import,
      });
      const name = htmlElement(this._doc, "sval-field", {
        size: "compact",
        value: choice.name,
        className: "sval-im-window-name",
        autocomplete: "off",
        spellcheck: false,
        disabled: !choice.import,
        attrs: {
          "aria-label": text(
            this._spaces(row)
              ? "import-window-name-label-space"
              : "import-window-name-label",
            { source: this._rowTitle(row), number: i + 1 }
          ),
        },
      });
      box.setAttribute(
        "aria-label",
        text("import-window-tick", { name: choice.name })
      );
      box.addEventListener("change", () => {
        choice.import = box.checked;
        name.disabled = !box.checked;
        this._showIsolation(row);
        this._sync();
      });
      name.addEventListener("input", () => {
        choice.name = name.value;
        box.setAttribute(
          "aria-label",
          text("import-window-tick", { name: choice.name })
        );
      });
      // The word the panel marks an isolated workspace with, so the user
      // meets it here first (isolated workspaces spec §8, §10).
      const isolate = htmlElement(
        this._doc,
        "sval-button",
        {
          className: "sval-im-isolate",
          disabled: !choice.import,
          // The inner button takes the title, which describes it.
          attrs: {
            "aria-pressed": String(this._windowIsolated(row, i)),
            title: text("import-isolated-title"),
          },
        },
        htmlElement(this._doc, "span", { className: "sval-im-isolate-mark" }),
        text("import-isolated")
      );
      isolate.addEventListener("click", () => {
        choice.isolated = !this._windowIsolated(row, i);
        isolate.setAttribute("aria-pressed", String(choice.isolated));
        this._sync();
      });
      box.addEventListener("change", () => {
        isolate.disabled = !box.checked;
      });

      const c = Model.countHarvest({ windows: [win], bookmarks: null });
      const folders = this._folders(row);
      const disclose = htmlElement(
        this._doc,
        "button",
        {
          type: "button",
          className: "sval-im-disclose",
          attrs: { "aria-expanded": String(view.open) },
        },
        c.groups
          ? text(
              folders
                ? "import-window-tabs-folders"
                : "import-window-tabs-groups",
              { count: c.tabs, groups: c.groups }
            )
          : text("import-window-tabs", { count: c.tabs }),
        glyph(doc, "expand", "sval-im-chevron")
      );
      const head = htmlElement(
        this._doc,
        "div",
        { className: "sval-im-window-head" },
        box,
        win.emoji
          ? htmlElement(
              this._doc,
              "span",
              { className: "sval-im-emoji", attrs: { "aria-hidden": "true" } },
              win.emoji
            )
          : "",
        name,
        isolate,
        disclose
      );
      li.append(head);
      let preview = view.open ? this._renderPreview(row, win, view) : null;
      if (preview) {
        li.append(preview);
      }
      disclose.addEventListener("click", () => {
        view.open = !view.open;
        disclose.setAttribute("aria-expanded", String(view.open));
        preview?.remove();
        preview = view.open ? this._renderPreview(row, win, view) : null;
        if (preview) {
          li.append(preview);
        }
      });
      return li;
    }

    /**
     * A read-only picture of a window (import spec §5): its groups as chips,
     * and the tabs of the chip picked, or the tabs in no group when none is.
     * It never scrolls on its own, so it lists a few tabs and counts the rest.
     *
     * @param {object} row
     * @param {object} win A harvest window.
     * @param {{open: boolean, group: number|null}} view Its preview state.
     * @returns {Element}
     */
    _renderPreview(row, win, view) {
      const doc = this._doc;
      const { groups, loose } = Model.windowPreview(win);
      const folders = this._folders(row);
      const box = htmlElement(this._doc, "div", {
        className: "sval-im-contents",
      });
      let list = this._renderTabs(groups, loose, view, folders);
      const chips = groups.map((group, i) => {
        const chip = htmlElement(this._doc, "sval-button", {
          className: "sval-im-group",
          attrs: { "aria-pressed": String(view.group === i) },
        });
        if (folders) {
          chip.append(glyph(doc, "bookmark-folder", "sval-im-group-folder"));
        } else if (Color.isPreset(group.color)) {
          chip.dataset.color = group.color;
          const dot = htmlElement(this._doc, "span", {
            className: "sval-im-group-dot",
          });
          dot.style.backgroundColor = Color.markOf(group.color);
          chip.append(dot);
        }
        chip.append(
          group.path.join(" › "),
          htmlElement(
            this._doc,
            "span",
            { className: "sval-im-group-count" },
            String(group.tabs.length)
          )
        );
        chip.addEventListener("click", () => {
          view.group = view.group === i ? null : i;
          chips.forEach((other, j) =>
            other.setAttribute("aria-pressed", String(view.group === j))
          );
          const fresh = this._renderTabs(groups, loose, view, folders);
          list.replaceWith(fresh);
          list = fresh;
        });
        return chip;
      });
      if (chips.length) {
        box.append(
          htmlElement(
            this._doc,
            "div",
            {
              className: "sval-im-nodes",
              attrs: {
                role: "group",
                "aria-label": text(
                  folders ? "import-preview-folders" : "import-preview-groups"
                ),
              },
            },
            ...chips
          )
        );
      }
      box.append(list);
      return box;
    }

    /**
     * The tabs a preview lists: the picked group's, or those in no group.
     *
     * @param {object[]} groups `windowPreview`'s groups.
     * @param {object[]} loose Its tabs in no group.
     * @param {{group: number|null}} view The preview's state.
     * @param {boolean} folders Whether the groups are folders.
     * @returns {Element}
     */
    _renderTabs(groups, loose, view, folders) {
      const picked = view.group === null ? null : groups[view.group];
      let title;
      let tabs;
      if (picked) {
        title = text("import-preview-picked", {
          path: picked.path.join(" › "),
          count: picked.tabs.length,
        });
        tabs = picked.tabs;
      } else if (loose.length) {
        title = groups.length
          ? text(
              folders
                ? "import-preview-loose-folder"
                : "import-preview-loose-group",
              { count: loose.length }
            )
          : text("import-window-tabs", { count: loose.length });
        tabs = loose;
      } else {
        title = text(
          folders ? "import-preview-pick-folder" : "import-preview-pick-group"
        );
        tabs = [];
      }
      const list = htmlElement(
        this._doc,
        "div",
        { className: "sval-im-tabs" },
        htmlElement(this._doc, "span", { className: "sval-im-label" }, title)
      );
      for (const tab of tabs.slice(0, PREVIEW_TABS)) {
        list.append(
          htmlElement(
            this._doc,
            "div",
            { className: "sval-im-tab" },
            htmlElement(this._doc, "span", {}, tab.title || tab.url)
          )
        );
      }
      if (tabs.length > PREVIEW_TABS) {
        list.append(
          htmlElement(
            this._doc,
            "span",
            { className: "sval-im-more" },
            text("import-preview-more", { count: tabs.length - PREVIEW_TABS })
          )
        );
      }
      return list;
    }

    _renderBookmarks(row) {
      const browser = Sources.SOURCE_NAMES[row.browser.source];
      const fieldset = htmlElement(this._doc, "fieldset", {
        className: "sval-im-bookmarks",
      });
      const count = Model.countHarvest(row.harvest).bookmarks;
      const group = `sval-im-bm-${this._rows.indexOf(row)}`;
      fieldset.append(
        htmlElement(
          this._doc,
          "legend",
          { id: `${group}-legend` },
          // A file is named by what it holds; a browser by its own name.
          row.browser.source === "html"
            ? text("import-bookmarks-legend-file", { count })
            : text("import-bookmarks-legend", { browser, count })
        )
      );
      const name = htmlElement(this._doc, "sval-field", {
        size: "compact",
        value: row.bookmarksName,
        className: "sval-im-bookmarks-name",
        autocomplete: "off",
        spellcheck: false,
        hidden: row.bookmarks !== Model.BOOKMARKS_TO.workspace,
        attrs: {
          "aria-label": text("import-bookmarks-name-label", { browser }),
        },
      });
      name.addEventListener("input", () => {
        row.bookmarksName = name.value;
      });
      const choices = htmlElement(
        this._doc,
        "sval-choice",
        {
          className: "sval-im-choices",
          name: group,
          look: "list",
          attrs: { "aria-labelledby": `${group}-legend` },
        },
        ...[
          [Model.BOOKMARKS_TO.favorites, "import-bookmarks-favorites"],
          [Model.BOOKMARKS_TO.workspace, "import-bookmarks-workspace"],
          [Model.BOOKMARKS_TO.none, "import-bookmarks-none"],
        ].map(([value, id]) =>
          htmlElement(this._doc, "sval-choice-option", { value }, text(id))
        )
      );
      choices.value = row.bookmarks;
      choices.addEventListener("change", () => {
        row.bookmarks = choices.value;
        name.hidden = choices.value !== Model.BOOKMARKS_TO.workspace;
        this._sync();
      });
      fieldset.append(choices, name);
      return fieldset;
    }

    /** Brings the logins hand-off in line with the rows, and says so. */
    _sync() {
      const sources = this._showLogins ? this.loginSources() : [];
      const without = this._showLogins ? this.noLoginSources() : [];
      const box = this._els.logins;
      box.hidden = !sources.length && !without.length;
      box.textContent = "";
      if (!box.hidden) {
        const manager = SvalPasswordManager.managerFor(
          SvalPasswordManager.current()
        );
        box.append(
          Picker.handoff(this._doc, sources, manager, {
            without,
            open: this._stepsOpen,
            onToggle: () => {
              this._stepsOpen = !this._stepsOpen;
              this._sync();
              box.querySelector(".sval-im-handoff-toggle")?.focus();
            },
          })
        );
      }
      this._onChange();
    }

    /**
     * Opens System Settings › Privacy & Security › Full Disk Access (spec
     * §4.3), through the macOS shell service Firefox's own Safari import uses.
     */
    _openFullDiskAccess() {
      Cc["@mozilla.org/browser/shell-service;1"]
        .getService(Ci.nsIMacShellService)
        .showSecurityPreferences("Privacy_AllFiles");
    }

    /**
     * Reads again every row still waiting on Full Disk Access. One recheck at
     * a time: two `focus` events while a read is in flight would each replace
     * the row, leaving a checkbox on screen that belongs to a row `_rows` has
     * replaced.
     *
     * @returns {Promise<void>}
     */
    _recheckAccess() {
      this._rechecking ??= this._recheckAccessOnce().finally(() => {
        this._rechecking = null;
      });
      return this._rechecking;
    }

    async _recheckAccessOnce() {
      for (const [i, row] of this._rows.entries()) {
        if (!row.needsAccess) {
          continue;
        }
        const fresh = await this._read(row.browser);
        if (fresh.needsAccess) {
          continue;
        }
        this._rows[i] = fresh;
        fresh.el = row.el;
        // Focus stays on the row as it is drawn again, and what Sval can read
        // with access given is said.
        const focused = row.el.contains(this._doc.activeElement);
        this._redraw(fresh, focused ? ".sval-im-tick" : undefined);
        this._announce(
          text("import-row-readable", {
            title: this._rowTitle(fresh),
            summary: this._summary(fresh),
          }),
          "readable"
        );
      }
      this._sync();
    }
  }

  /** A browser's logo, for the export page's targets and import's progress. */
  Picker.logo = logo;

  /**
   * Asks, with the native picker, for a bookmarks file to import.
   *
   * @param {Window} win The page's window.
   * @returns {Promise<string|null>} its path, or null when none was chosen.
   */
  Picker.pickBookmarksFile = async win => {
    const picker = Cc["@mozilla.org/filepicker;1"].createInstance(
      Ci.nsIFilePicker
    );
    picker.init(
      win.browsingContext,
      text("import-pick-file-title"),
      Ci.nsIFilePicker.modeOpen
    );
    picker.appendFilters(Ci.nsIFilePicker.filterHTML);
    picker.appendFilter(text("import-pick-file-arc"), "*.md");
    const result = await new Promise(resolve => picker.open(resolve));
    return result === Ci.nsIFilePicker.returnOK ? picker.file.path : null;
  };

  /**
   * A bookmarks file as the browser a row reads, and the name its bookmarks
   * are filed under.
   *
   * @param {string} path
   * @returns {{browser: object, bookmarksName: string}}
   */
  Picker.fileBrowser = path => {
    const name = PathUtils.filename(path);
    return {
      browser: {
        source: "html",
        profiles: [{ source: "html", id: path, name, dir: path }],
      },
      bookmarksName: name.replace(/\.(html?|md)$/i, ""),
    };
  };

  /**
   * The name a plan entry's browser goes by: a bookmarks file goes by its
   * file's name, as its picker row does.
   *
   * @param {object} entry A plan entry.
   * @returns {string}
   */
  Picker.entryName = entry => {
    const { source, profiles } = entry.browser;
    return source === "html"
      ? profiles[0].name
      : (Sources.SOURCE_NAMES[source] ?? source);
  };

  /**
   * A run's result lines (messages spec §9.6), as the import page shows
   * them and first run's welcome shows a run that failed: what arrived, when
   * anything did, then a line for each browser that failed, with what can be
   * done about it. With every browser failed and nothing arrived there is
   * nothing to sum up, and each failure has its own line. A browser that
   * failed part way still counts what it brought.
   *
   * @param {Document} doc
   * @param {object[]} items One per entry run, `{ entry, state, kind }`,
   *   `state` being `done` or `failed`.
   * @param {object} report What arrived, summed over the runs.
   * @param {Function} act Called with a line's command, its button and its
   *   item when a button is pressed: `retrySource`, `importBookmarksFile` or
   *   `sendReport`.
   * @returns {Element[]}
   */
  Picker.resultLines = (doc, items, report, act) => {
    const lines = [];
    const { workspaces, favorites } = report;
    if (
      items.some(item => item.state === "done") ||
      workspaces.length ||
      favorites
    ) {
      lines.push(
        resultLine(doc, "success", Model.importReportText(report), [], act)
      );
    }
    for (const item of items) {
      if (item.state === "failed") {
        lines.push(failureLine(doc, item, act));
      }
    }
    return lines;
  };

  /**
   * What Send Report… tells the feedback form of a failed item (feedback
   * spec §2). A bookmarks file is named by the user, often for themselves,
   * so the report names its kind (feedback spec §3.3).
   *
   * @param {object} item A failed item, `{ entry, error }`.
   * @returns {string}
   */
  Picker.reportContext = item =>
    `Import from ${
      item.entry.browser.source === "html"
        ? "a bookmarks file"
        : Picker.entryName(item.entry)
    } failed (${item.error ?? "Error"})`;

  /**
   * @param {Document} doc
   * @param {object} item A failed item.
   * @param {Function} act As {@link Picker.resultLines} takes it.
   * @returns {Element}
   */
  function failureLine(doc, item, act) {
    const name = Picker.entryName(item.entry);
    // A bookmarks file is what every other line suggests, so its own
    // failure says no more than the picker says of a file it cannot read.
    if (item.entry.browser.source === "html") {
      return resultLine(
        doc,
        "error",
        text("import-could-not-read", { name }),
        [],
        act
      );
    }
    const failure = Model.importFailureLine(name, item.kind);
    const line = resultLine(
      doc,
      "error",
      failure.text,
      failure.actions,
      act,
      item
    );
    line.dataset.kind = item.kind;
    line.dataset.source = item.entry.browser.source;
    return line;
  }

  /**
   * A result line: a glyph, the sentence, and its buttons on a row beneath.
   *
   * @param {Document} doc
   * @param {"success"|"error"} status
   * @param {string} sentence
   * @param {object[]} actions `{ label, command }`.
   * @param {Function} act As {@link Picker.resultLines} takes it.
   * @param {object} [item] The item the line is about.
   * @returns {Element}
   */
  function resultLine(doc, status, sentence, actions, act, item = null) {
    const line = htmlElement(doc, "div", { className: "sval-im-result-line" });
    line.dataset.status = status;
    line.append(
      htmlElement(doc, "p", { className: "sval-im-result-text" }, sentence)
    );
    if (actions.length) {
      const row = htmlElement(doc, "div", {
        className: "sval-im-result-actions",
      });
      for (const action of actions) {
        const button = htmlElement(doc, "sval-button", {}, action.label);
        button.dataset.command = action.command;
        button.addEventListener("click", () =>
          Promise.resolve(act(action.command, button, item)).catch(err =>
            SvalLog.error(`import: an action failed: ${SvalLog.errorName(err)}`)
          )
        );
        row.append(button);
      }
      line.append(row);
    }
    return line;
  }

  return Picker;
})();
