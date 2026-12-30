/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' Links category (link routing spec §7), drawn by
 * `sval-settings-section`: links from other apps and the Peek they open in,
 * links in pages and the Quick Peek, and Link Docking, whose rules
 * (`SvalLinkRules`) the user adds, edits, reorders and deletes here and
 * nowhere else. The rules are Sval's own part of that section, which this
 * script draws.
 *
 * The workspaces a rule may name are the ones a Peek offers
 * (`SvalPeek.destinationChoices`), read from the profile's panel each
 * time the rules draw, so a workspace deleted or renamed elsewhere shows as
 * such when the page is next looked at. Which rule a rule above always
 * matches first is worked out as it draws, so the marks follow every
 * reorder and edit; no rule is ever removed for one.
 *
 * `settings-page.mjs` loads this as a classic script into Settings. It
 * draws with `SvalSettingsUI`, so its rows, add row and status line behave
 * as the Sites list's do.
 */

"use strict";

{
  const { prefSetting, profilePanel } = window.SvalSettingsHelpers;
  const { SvalRow } = ChromeUtils.importESModule(
    "chrome://browser/content/sval/elements/sval-list.mjs",
    { global: "current" }
  );

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    ENABLED_PREF: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
    WARN_RELOAD_PREF: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
    PINS_QUICK_PEEK_PREF:
      "moz-src:///browser/components/sval/SvalPinsModel.sys.mjs",
    QUICK_PEEK_CLICK_PREF:
      "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
    QUICK_PEEK_PREF: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
    clickCaps: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
    quickPeekClick: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
    SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
    SvalLinkRules: "moz-src:///browser/components/sval/SvalLinkRules.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
    workspaceTitle: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  });

  const ISOLATED_TEXT =
    "Isolated: sites here can't see sign-ins from other Workspaces";

  /** @returns {object} The shared parts every section draws with. */
  const ui = () => window.SvalSettingsUI;

  /**
   * `config` with `description` as the line under its label, and `label`
   * as its label when given.
   *
   * @param {object} config
   * @param {string} description
   * @param {?string} [label]
   * @returns {object}
   */
  const describedAs = (config, description, label = null) => ({
    ...config,
    controlAttrs: {
      ...config.controlAttrs,
      description,
      ...(label ? { label } : {}),
    },
  });

  /**
   * Has `emitChange` run whenever `pref` changes, as a setting's `setup`
   * does, and returns what stops it.
   *
   * @param {string} pref
   * @param {function(): void} emitChange
   * @returns {function(): void}
   */
  function observe(pref, emitChange) {
    Services.prefs.addObserver(pref, emitChange);
    return () => Services.prefs.removeObserver(pref, emitChange);
  }

  const SvalLinksSettings = {
    /**
     * The rules' view: the rule being added or edited, as typed, the last
     * change's words with its Undo, and the row being dragged.
     */
    _view: {
      adding: null,
      editing: null,
      msg: "",
      undo: null,
      drag: null,
    },

    _els: null,

    /** True while this page writes the rules, which redraws on its own. */
    _writing: false,

    register() {
      const { SettingGroupManager, SvalSettingsPage } = window;
      const peekOn = () => Services.prefs.getBoolPref(lazy.ENABLED_PREF, true);
      prefSetting("svalPeek", lazy.ENABLED_PREF, {
        getControlConfig: config =>
          describedAs(
            config,
            peekOn()
              ? "A Peek opens in a small window over the app and isn't part of any Workspace. To keep the page, open the page in a Workspace."
              : "Links from other apps open as a new tab in the frontmost window."
          ),
      });
      prefSetting("svalPeekWarnReload", lazy.WARN_RELOAD_PREF);
      prefSetting("svalQuickPeek", lazy.QUICK_PEEK_PREF, {
        // The click is the Keyboard shortcuts category's to choose.
        setup: emitChange => observe(lazy.QUICK_PEEK_CLICK_PREF, emitChange),
        getControlConfig: (config, _deps, setting) => {
          const click = lazy.clickCaps(lazy.quickPeekClick());
          return describedAs(
            config,
            setting.value
              ? "The link opens over the current tab, with the tab's sign-ins. To change the click, go to Settings › Keyboard shortcuts."
              : `When this switch is off, ${click} works the way it does without Sval.`,
            `Open a link in a Quick Peek with ${click}`
          );
        },
      });
      prefSetting("svalPinsQuickPeek", lazy.PINS_QUICK_PEEK_PREF);

      SettingGroupManager.registerGroups({
        svalLinksApps: {
          headingLevel: 2,
          icon: "open-external",
          controlAttrs: {
            label: "Links from other apps",
            searchkeywords:
              "peek external links warn reload isolated archive idle",
          },
          items: [
            {
              id: "svalPeek",
              controlAttrs: {
                id: "sval-peek",
                label: "Open links from other apps in a Peek",
              },
              items: [
                {
                  id: "svalPeekWarnReload",
                  controlAttrs: {
                    id: "sval-peek-warn-reload",
                    label: "Warn before a Peek's page reloads",
                    description:
                      "A Peek's page has to reload to open in a Workspace with different sign-ins, such as an Isolated Workspace. The page loses what you typed, and you may need to sign in again.",
                  },
                },
              ],
            },
            window.SvalArchiveSettings.peekItem,
          ],
        },
        svalLinksInPages: {
          headingLevel: 2,
          icon: "link",
          controlAttrs: {
            label: "Links in pages",
            searchkeywords: "quick peek pins new tab background focus",
          },
          items: [
            { id: "svalQuickPeek", controlAttrs: { id: "sval-quick-peek" } },
            {
              id: "svalPinsQuickPeek",
              controlAttrs: {
                id: "sval-pins-quick-peek",
                label:
                  "Open a pin's links in a Quick Peek when a link leads to another site or opens a new tab",
              },
            },
            // Firefox's own setting, over `browser.tabs.loadInBackground`,
            // which it inverts.
            {
              id: "switchToNewTabs",
              controlAttrs: {
                id: "sval-switch-to-new-tabs",
                label: "When a link opens in a new tab, switch to the new tab",
              },
            },
          ],
        },
        svalLinkRules: {
          headingLevel: 2,
          subcategory: "linkDocking",
          icon: "links",
          controlAttrs: {
            label: "Link Docking",
            description:
              "A rule sends a site's links from other apps to the Workspace you choose. A matching link opens in a Peek with the Workspace's sign-ins, and the Peek's button moves the page into the Workspace. When Peeks are off or the rule has Skip the Peek on, the link opens as a new tab in the Workspace. Sval uses the first rule that matches.",
            searchkeywords: "rules routing dock workspace",
          },
          items: [
            SvalSettingsPage.partItem("svalLinkRules", "svalLinkRulesList"),
          ],
        },
      });
    },

    /**
     * Wires the rules once the page has drawn.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        add: byId("sval-link-rules-add"),
        body: byId("sval-link-rules-body"),
        status: byId("sval-link-rules-status"),
      };
      this._els.add.addEventListener("click", () => {
        this._view = {
          ...this._view,
          adding: {
            kind: lazy.SvalLinkRules.SITE,
            text: "",
            workspace: this._choices()[0]?.id ?? "",
            tab: false,
          },
          editing: null,
          msg: "",
          undo: null,
        };
        this.drawRules();
        this._els.body.querySelector(".sval-add-input")?.focus();
      });
      // A sync can move the rules while the page is on screen. A change made
      // here redraws once it is written, with focus where it belongs.
      lifetime.pref(lazy.SvalLinkRules.RULES_PREF, () => {
        if (!this._writing) {
          this.drawRules();
        }
      });
      // Skip the Peek is off limits while Peeks are off.
      lifetime.pref(lazy.ENABLED_PREF, () => this.drawRules());
      // Workspaces are deleted and renamed in a browser window, so coming
      // back to this one is when they may have changed.
      window.addEventListener("focus", () => this.drawRules());
      this.drawRules();
    },

    /**
     * @returns {object[]} the workspaces a rule may name, from the profile's
     *   panel, as a Peek offers them.
     */
    _choices() {
      const nodes = profilePanel()?.nodes;
      return nodes ? lazy.SvalPeek.destinationChoices(nodes) : [];
    },

    /**
     * Redraws the rules, keeping the keyboard's place in them.
     *
     * @param {?(string|string[])} [next] Where focus goes when the redraw
     *   takes away the control that had it (`SvalSettingsUI._keepFocus`).
     * @param {boolean} [take] As for `SvalSettingsUI._keepFocus`.
     */
    drawRules(next = null, take = false) {
      if (this._view.drag !== null) {
        return;
      }
      ui()._keepFocus(
        this._els.body.closest("sval-settings-section"),
        () => this._drawRules(),
        next,
        take
      );
    },

    _drawRules() {
      const view = this._view;
      const els = this._els;
      const rules = lazy.SvalLinkRules.rules();
      const choices = this._choices();
      const byId = new Map(choices.map(choice => [choice.id, choice]));
      els.add.disabled = !!view.adding;

      // The rule being edited is found by what it is, since a sync or a
      // reorder can move it; one that is gone takes its form with it.
      if (
        view.editing &&
        !rules.some(rule => this._key("edit", rule) === view.editing.key)
      ) {
        view.editing = null;
      }

      els.body.replaceChildren(
        ...[
          view.adding &&
            this._form(rules, byId, view.adding, rules.length, true),
          !rules.length &&
            !view.adding &&
            ui()._emptyState(
              "No rules yet",
              "Add a rule to dock a site's links from other apps in a Workspace."
            ),
          rules.length && this._list(rules, byId),
        ].filter(Boolean)
      );

      const undo = view.undo;
      ui()._say(
        els.status,
        view.msg,
        undo &&
          (() => {
            const list = lazy.SvalLinkRules.rules();
            list.splice(Math.min(undo.at, list.length), 0, undo.rule);
            this._view = { ...this._view, msg: "", undo: null };
            this._write(list, [this._key("edit", undo.rule), "add-rule"]);
          }),
        "rule-undo"
      );
    },

    /**
     * Saves the rules and redraws, with focus on the first of `next`.
     *
     * @param {object[]} list
     * @param {?(string|string[])} next
     */
    _write(list, next) {
      this._writing = true;
      try {
        lazy.SvalLinkRules.setRules(list);
      } catch (err) {
        lazy.SvalLog.warn(
          `could not save the link rules: ${lazy.SvalLog.errorName(err)}`
        );
      } finally {
        this._writing = false;
      }
      this.drawRules(next, true);
    },

    /**
     * A key for a rule's control that follows the rule as it moves.
     *
     * @param {string} what
     * @param {object} rule
     * @returns {string}
     */
    _key(what, rule) {
      return `${what}:${rule.kind}:${rule.value}`;
    },

    /**
     * A workspace's tile, as the Peek draws it: its icon, or the
     * workspace glyph, on its colour, read from a browser window, where the
     * colours are defined.
     *
     * @param {object} choice From `destinationChoices`.
     * @returns {Element}
     */
    _tile(choice) {
      const tile = htmlElement(document, "span", {
        className: "sval-links-tile",
        attrs: { "aria-hidden": "true" },
      });
      if (choice.mark) {
        tile.style.setProperty("--sval-tile-mark", `url("${choice.mark}")`);
      } else if (choice.emoji) {
        tile.textContent = choice.emoji;
      }
      if (choice.color) {
        tile.style.setProperty(
          "--sval-links-tile",
          lazy.SvalColor.markOf(choice.color)
        );
      }
      return tile;
    },

    /**
     * The rules, in order, one row each: its place, what it matches, its
     * workspace, and what to do with it. The rule being edited is its form,
     * in its place.
     *
     * @param {object[]} rules
     * @param {Map<string, object>} byId The workspaces a rule may name.
     * @returns {Element}
     */
    _list(rules, byId) {
      const list = htmlElement(document, "sval-list", {
        className: "sval-links-rules",
        attrs: { "aria-label": "Rules, in order" },
      });
      const ids = new Set(byId.keys());
      const rows = [];
      rules.forEach((rule, at) => {
        if (this._key("edit", rule) === this._view.editing?.key) {
          list.append(
            htmlElement(
              document,
              "sval-row",
              { className: "sval-links-editing" },
              this._form(rules, byId, this._view.editing, at, false)
            )
          );
          rows.push(null);
          return;
        }
        const row = this._row(rules, at, byId, ids, rows);
        rows.push(row);
        list.append(row);
      });
      return list;
    },

    /**
     * A small button that is its icon alone, named by `label`.
     *
     * @param {string} icon
     * @param {string} label
     * @param {string} key Its `data-sval-key`.
     * @param {object} [more] As `htmlElement` takes them.
     * @returns {Element}
     */
    _iconButton(icon, label, key, more = {}) {
      return ui()._iconButton(icon, label, {
        dataset: { svalKey: key },
        ...more,
      });
    },

    /**
     * One rule's row.
     *
     * @param {object[]} rules
     * @param {number} at
     * @param {Map<string, object>} byId
     * @param {Set<string>} ids
     * @param {Element[]} rows The rows above, for the mark to light the rule
     *   that wins.
     * @returns {Element}
     */
    _row(rules, at, byId, ids, rows) {
      const lr = lazy.SvalLinkRules;
      const rule = rules[at];
      const n = at + 1;
      const choice = byId.get(rule.workspace);
      const by = choice ? lr.coveredBy(rules, at, ids) : -1;

      const grip = this._iconButton(
        "drag",
        `Move rule ${n}, ${rule.value}`,
        this._key("grip", rule),
        {
          className: "sval-links-grip",
          title: SvalRow.GRIP_TITLE,
        }
      );
      grip.addEventListener("keydown", event => {
        const step = { ArrowUp: -1, ArrowDown: 1 }[event.key];
        const to = step ? at + step : -1;
        if (to < 0 || to >= rules.length) {
          return;
        }
        event.preventDefault();
        this._move(at, to, this._key("grip", rule));
      });

      const value = htmlElement(
        document,
        "span",
        { className: "sval-agent-site" },
        rule.value
      );
      value.title = rule.value;
      const what = htmlElement(
        document,
        "span",
        { className: "sval-links-value" },
        value
      );
      if (by >= 0) {
        const mark = htmlElement(
          document,
          "span",
          { className: "sval-links-mark" },
          ui()._glyph("triangle-alert"),
          htmlElement(
            document,
            "span",
            {},
            htmlElement(document, "strong", {}, "This rule never applies."),
            ` Rule ${by + 1}, ${lr.describe(rules[by])}, always matches first.`
          )
        );
        mark.addEventListener("mouseover", () =>
          rows[by]?.classList.add("sval-links-wins")
        );
        mark.addEventListener("mouseout", () =>
          rows[by]?.classList.remove("sval-links-wins")
        );
        what.append(mark);
      }

      const where = htmlElement(document, "span", {
        className: "sval-links-workspace",
        dataset: { workspace: choice?.id ?? "" },
      });
      if (choice) {
        const name = htmlElement(
          document,
          "span",
          { className: "sval-links-workspace-name" },
          lazy.workspaceTitle(choice.name)
        );
        where.append(
          this._tile(choice),
          rule.tab
            ? htmlElement(
                document,
                "span",
                { className: "sval-agent-words" },
                name,
                htmlElement(
                  document,
                  "span",
                  { className: "sval-note sval-links-tab" },
                  "Opens as a tab"
                )
              )
            : name
        );
        if (choice.isolated) {
          where.append(
            htmlElement(document, "span", {
              className: "sval-links-isolated",
              title: ISOLATED_TEXT,
            })
          );
        }
      } else {
        const peekOn = Services.prefs.getBoolPref(lazy.ENABLED_PREF, true);
        where.classList.add("sval-links-none");
        where.append(
          htmlElement(document, "span", {
            className: "sval-links-tile-none",
            attrs: { "aria-hidden": "true" },
          }),
          htmlElement(
            document,
            "span",
            { className: "sval-agent-words" },
            htmlElement(
              document,
              "span",
              { className: "sval-links-none-title" },
              "No Workspace"
            ),
            htmlElement(
              document,
              "span",
              { className: "sval-note" },
              `Its Workspace was deleted. Choose another, or links open ${
                peekOn ? "in a Peek" : "as a new tab in the frontmost window"
              }.`
            )
          )
        );
      }

      const edit = this._iconButton(
        "edit",
        `Edit rule ${n}`,
        this._key("edit", rule),
        { slot: "end", title: "Edit rule" }
      );
      edit.addEventListener("click", () => {
        this._view = {
          ...this._view,
          editing: {
            key: this._key("edit", rule),
            kind: rule.kind,
            text: rule.value,
            workspace: choice ? rule.workspace : "",
            tab: !!rule.tab,
          },
          adding: null,
          msg: "",
          undo: null,
        };
        this.drawRules();
        this._els.body.querySelector(".sval-add-input")?.focus();
      });
      const remove = this._iconButton(
        "close",
        `Delete rule ${n}`,
        this._key("remove", rule),
        { slot: "end", title: "Delete rule" }
      );
      remove.addEventListener("click", () => {
        const list = lr.rules();
        list.splice(at, 1);
        this._view = {
          ...this._view,
          editing: null,
          msg: `Rule ${n}, ${lr.describe(rule)}, deleted.`,
          undo: { rule, at },
        };
        this._write(list, "rule-undo");
      });

      const row = htmlElement(
        document,
        "sval-row",
        { className: "sval-links-rule", draggable: true },
        grip,
        htmlElement(
          document,
          "span",
          { className: "sval-links-number" },
          String(n)
        ),
        htmlElement(
          document,
          "span",
          { className: "sval-links-kind" },
          rule.kind === lr.SITE ? "Site" : "Address contains"
        ),
        what,
        where,
        edit,
        remove
      );
      row.classList.toggle("sval-links-covered", by >= 0);
      this._dragging(row, rule);
      return row;
    },

    /**
     * Moves the rule at `from` to `to`, as one write.
     *
     * @param {number} from
     * @param {number} to Its place once moved.
     * @param {string} [focus] The key that takes focus after.
     */
    _move(from, to, focus = null) {
      const list = lazy.SvalLinkRules.rules();
      const [rule] = list.splice(from, 1);
      list.splice(to, 0, rule);
      this._view = { ...this._view, msg: "", undo: null };
      this._write(list, focus ?? this._key("grip", rule));
    },

    /**
     * Lets a row be dragged by its grip, or anywhere on it, to a new place:
     * a line shows where it lands, and the row dragged fades. Rules are found
     * by what they are when the row lands, since a sync can move them while
     * the row is in flight.
     *
     * @param {Element} row
     * @param {object} rule The row's rule.
     */
    _dragging(row, rule) {
      const key = this._key("grip", rule);
      const clear = () => {
        for (const each of this._els.body.querySelectorAll(
          ".sval-links-drop-before, .sval-links-drop-after"
        )) {
          each.classList.remove(
            "sval-links-drop-before",
            "sval-links-drop-after"
          );
        }
      };
      const after = event => {
        const box = row.getBoundingClientRect();
        return event.clientY > box.top + box.height / 2;
      };
      row.addEventListener("dragstart", event => {
        event.dataTransfer.effectAllowed = "move";
        event.dataTransfer.setData("text/plain", rule.value);
        this._view.drag = key;
        row.classList.add("sval-links-dragged");
      });
      row.addEventListener("dragover", event => {
        if (this._view.drag === null) {
          return;
        }
        event.preventDefault();
        clear();
        row.classList.add(
          after(event) ? "sval-links-drop-after" : "sval-links-drop-before"
        );
      });
      row.addEventListener("drop", event => {
        const dragged = this._view.drag;
        if (dragged === null) {
          return;
        }
        event.preventDefault();
        this._view.drag = null;
        clear();
        const list = lazy.SvalLinkRules.rules();
        const from = list.findIndex(
          each => this._key("grip", each) === dragged
        );
        const over = list.findIndex(each => this._key("grip", each) === key);
        if (from < 0 || over < 0) {
          this.drawRules();
          return;
        }
        const to = over + (after(event) ? 1 : 0);
        // The place it lands, counted once it has left its own.
        const place = Math.min(to > from ? to - 1 : to, list.length - 1);
        if (place !== from) {
          this._move(from, place);
        } else {
          this.drawRules();
        }
      });
      row.addEventListener("dragend", () => {
        if (this._view.drag !== null) {
          this._view.drag = null;
          this.drawRules();
        }
      });
    },

    /**
     * The row that adds a rule, or edits one in its place: what it matches,
     * the workspace, and a line saying what it will do or why it cannot be
     * saved, with a warning when another rule would always win over it or
     * it would always win over one below.
     *
     * @param {object[]} rules
     * @param {Map<string, object>} byId
     * @param {object} draft `{ kind, text, workspace, tab }`, as typed.
     * @param {number} at Where the rule is or will be.
     * @param {boolean} isAdd
     * @returns {Element}
     */
    _form(rules, byId, draft, at, isAdd) {
      const lr = lazy.SvalLinkRules;
      const which = isAdd ? "adding" : "editing";
      // Apart from the Add rule button's `add-rule`, so the keyboard's place
      // in the row is found again after a redraw.
      const prefix = isAdd ? "adding-rule" : "editing-rule";

      const kind = htmlElement(document, "sval-select", {
        dataset: { svalKey: `${prefix}-kind` },
        attrs: { "aria-label": "Match by" },
      });
      kind.options = [
        [lr.SITE, "Site"],
        [lr.CONTAINS, "Address contains"],
      ];
      kind.value = draft.kind;
      const workspace = htmlElement(document, "sval-select", {
        className: "sval-links-workspace-select",
        dataset: { svalKey: `${prefix}-workspace` },
        attrs: { "aria-label": "Workspace" },
      });
      workspace.options = [
        ...(draft.workspace ? [] : [["", "Choose a Workspace", true]]),
        ...[...byId.values()].map(choice => [
          choice.id,
          `${lazy.workspaceTitle(choice.name)}${
            choice.isolated ? " (isolated)" : ""
          }`,
        ]),
      ];
      workspace.value = draft.workspace;
      const peekOn = Services.prefs.getBoolPref(lazy.ENABLED_PREF, true);
      const tab = htmlElement(document, "sval-switch", {
        label: "Skip the Peek",
        checked: draft.tab,
        disabled: !peekOn,
        dataset: { svalKey: `${prefix}-tab` },
      });
      const ids = new Set(byId.keys());

      /**
       * The rule `text` makes with the selects' choices, and what the row
       * says of it.
       *
       * @param {string} text
       * @returns {{saving: ?object, error: string, words: string}}
       */
      const judge = text => {
        const site = kind.value === lr.SITE;
        const typed = text.trim();
        const value = lr.ruleValue(kind.value, typed);
        if (!typed) {
          return {
            saving: null,
            error: "",
            words: site
              ? "Type a site, like notion.so, or paste an address."
              : "Type part of an address, like github.com/acme.",
          };
        }
        if (!value) {
          return {
            saving: null,
            error: site
              ? "Enter a site like notion.so, or paste an address."
              : "Use at least 3 characters, with no spaces.",
            words: "",
          };
        }
        const same = rules.findIndex(
          (rule, i) =>
            (isAdd || i !== at) &&
            rule.kind === kind.value &&
            rule.value === value
        );
        if (same >= 0) {
          return {
            saving: null,
            error: `Rule ${same + 1} is already for ${lr.describe(
              rules[same]
            )}.`,
            words: "",
          };
        }
        const choice = byId.get(workspace.value);
        if (!choice) {
          return { saving: null, error: "", words: "Choose a Workspace." };
        }
        const saving = {
          kind: kind.value,
          value,
          workspace: workspace.value,
          tab: tab.checked,
        };
        const name = lazy.workspaceTitle(choice.name);
        let opens = `in a Peek signed in as ${name}`;
        if (!peekOn) {
          opens = `as a new tab in ${name}`;
        } else if (tab.checked) {
          opens = `as a new tab in ${name}, bypassing the usual Peek window`;
        }
        const parts = [
          `When another app opens ${
            site
              ? `a link to ${value} or a subdomain of ${value}`
              : `a link with "${value}" in the address`
          }, Sval opens the page ${opens}.`,
        ];
        if (choice.isolated) {
          parts.push(`${name} is isolated.`);
        }
        const above = rules
          .slice(0, at)
          .findIndex(
            rule =>
              ids.has(rule.workspace) && lr.alwaysMatchesFirst(rule, saving)
          );
        const below = [];
        rules.forEach((rule, i) => {
          if (
            i >= at &&
            (isAdd || i !== at) &&
            lr.alwaysMatchesFirst(saving, rule) &&
            lr.coveredBy(rules, i, ids) < 0
          ) {
            below.push(i + 1);
          }
        });
        if (above >= 0) {
          parts.push(
            `Rule ${above + 1}, ${lr.describe(
              rules[above]
            )}, always matches first, so this rule would never apply. You can still save it, then drag it above rule ${
              above + 1
            }.`
          );
        }
        if (below.length) {
          parts.push(
            `${
              below.length === 1
                ? `Rule ${below[0]}`
                : `Rules ${below.join(" and ")}`
            } would never apply after this.`
          );
        }
        return { saving, error: "", words: parts.join(" ") };
      };

      const keep = text => {
        this._view[which] = {
          ...this._view[which],
          kind: kind.value,
          text,
          workspace: workspace.value,
          tab: tab.checked,
        };
      };
      const row = ui()._addRow({
        id: `sval-${prefix}`,
        key: prefix,
        label: "Site or part of an address",
        name: isAdd ? "Add a rule" : `Edit rule ${at + 1}`,
        placeholder: "notion.so",
        text: draft.text,
        inputs: [kind, { label: "Open in", input: workspace }, { input: tab }],
        read: text => {
          const { saving, error, words } = judge(text);
          return { can: !!saving, error, words };
        },
        onInput: keep,
        onAdd: text => {
          const { saving } = judge(text);
          if (!saving) {
            return;
          }
          const list = lr.rules();
          const place = isAdd
            ? list.length
            : list.findIndex(rule => this._key("edit", rule) === draft.key);
          if (place < 0) {
            this._view = { ...this._view, [which]: null };
            this.drawRules("add-rule", true);
            return;
          }
          list[place] = saving;
          this._view = {
            ...this._view,
            [which]: null,
            msg: isAdd
              ? `Added rule ${list.length}.`
              : `Rule ${place + 1} saved.`,
            undo: null,
          };
          this._write(list, [this._key("edit", saving), "add-rule"]);
        },
        onCancel: () => {
          this._view = { ...this._view, [which]: null };
          this.drawRules(
            isAdd ? "add-rule" : this._key("edit", rules[at]),
            true
          );
        },
      });
      row.dataset.form = which;
      const field = row.querySelector(".sval-add-input");
      const describeKind = () => {
        field.placeholder =
          kind.value === lr.SITE ? "notion.so" : "github.com/acme";
      };
      for (const control of [kind, workspace, tab]) {
        control.addEventListener("change", () => {
          describeKind();
          keep(field.value);
          row.describe();
        });
        // Escape in a select or the switch leaves the row, as it does from
        // the field.
        control.addEventListener("keydown", event => {
          if (event.key === "Escape") {
            event.preventDefault();
            event.stopPropagation();
            this._view = { ...this._view, [which]: null };
            this.drawRules(
              isAdd ? "add-rule" : this._key("edit", rules[at]),
              true
            );
          }
        });
      }
      describeKind();
      if (!isAdd) {
        // The row saves the rule it edits in its place.
        row.querySelector(`[data-sval-key="${prefix}-add"]`).textContent =
          "Save";
      }
      return row;
    },
  };

  window.SvalLinksSettings = SvalLinksSettings;
}
