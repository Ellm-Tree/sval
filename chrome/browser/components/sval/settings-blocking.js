/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Privacy and protection's Ad and tracker blocking section (blocking-engine
 * spec §3), declared as `svalBlocking`: the level, the lists and the allowed
 * domains, drawn here as the section's parts, and in its Advanced My
 * filters, its trust switch, page rules and trusted scriptlets. A level, a
 * trusted list and a synced trusted list each ask through `_confirm`. Every
 * change is `SvalBlocking`'s, and its topic redraws the parts.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, where it
 * is `SvalBlockingSettings`.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { prefSetting } = window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    BLOCKING_TOPIC: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    MY_FILTERS_LIST: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    MY_FILTERS_TRUSTED_PREF:
      "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    PAGE_RULES_PREF: "moz-src:///browser/components/sval/SvalPageRules.sys.mjs",
    SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    TRUSTED_SCRIPTLETS_PREF:
      "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
  });

  /** Each blocking level's name and what it does (protections spec §1.3). */
  const blockingLevels = () => ({
    off: {
      label: text("settings-blocking-level-off"),
      desc: text("settings-blocking-level-off-description"),
    },
    balanced: {
      label: text("settings-blocking-level-balanced"),
      desc: text("settings-blocking-level-balanced-description"),
    },
    strict: {
      label: text("settings-blocking-level-strict"),
      desc: text("settings-blocking-level-strict-description"),
    },
    custom: {
      label: text("settings-blocking-level-custom"),
      desc: text("settings-blocking-level-custom-description"),
    },
  });

  /**
   * Has `emitChange` run on each of `topics`, and returns what stops it, as
   * a setting's `setup` does.
   *
   * @param {string[]} topics
   * @param {function(): void} emitChange
   * @returns {function(): void}
   */
  function observeTopics(topics, emitChange) {
    const observer = () => emitChange();
    for (const topic of topics) {
      Services.obs.addObserver(observer, topic);
    }
    return () => {
      for (const topic of topics) {
        Services.obs.removeObserver(observer, topic);
      }
    };
  }

  const SvalBlockingSettings = {
    register() {
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;
      if (Preferences.getSetting("svalTrustedScriptlets")) {
        return;
      }
      prefSetting("svalPageRules", lazy.PAGE_RULES_PREF);
      // Written through `SvalBlocking`, which rebuilds the engines once.
      Preferences.addSetting({
        id: "svalTrustedScriptlets",
        get: () => lazy.SvalBlocking.trustedScriptlets,
        set: on => lazy.SvalBlocking.setTrustedScriptlets(on),
        visible: () =>
          !Services.prefs.prefIsLocked(lazy.TRUSTED_SCRIPTLETS_PREF),
        setup: emitChange => observeTopics([lazy.BLOCKING_TOPIC], emitChange),
      });
      // Trusting asks first, and trusts once the user says yes, which the
      // topic then shows; withdrawing trust does not ask.
      Preferences.addSetting({
        id: "svalMyFiltersTrusted",
        get: () => lazy.SvalBlocking.myFiltersTrusted,
        set: (on, deps, setting) => {
          if (on) {
            setting.onChange();
            SvalBlockingSettings._askTrustList(
              lazy.MY_FILTERS_LIST,
              text("settings-blocking-my-filters")
            );
            return;
          }
          SvalBlockingSettings._blockingChange(() =>
            lazy.SvalBlocking.setMyFiltersTrusted(false)
          );
        },
        visible: () =>
          !Services.prefs.prefIsLocked(lazy.MY_FILTERS_TRUSTED_PREF),
        setup: emitChange => observeTopics([lazy.BLOCKING_TOPIC], emitChange),
      });

      const part = (id, more) => SvalSettingsPage.partItem(id, id, more);
      SettingGroupManager.registerGroups({
        svalBlocking: {
          headingLevel: 2,
          icon: "ads",
          controlAttrs: {
            label: text("settings-blocking-label"),
            description: text("settings-blocking-description"),
            searchkeywords: text("settings-blocking-keywords"),
          },
          items: [
            part("svalBlockingLevel"),
            part("svalBlockingLists"),
            part("svalAllowedDomains", { advanced: true }),
            part("svalMyFilters", { advanced: true }),
            {
              id: "svalMyFiltersTrusted",
              advanced: true,
              controlAttrs: {
                id: "sval-my-filters-trusted",
                label: text("settings-blocking-my-filters-trusted"),
              },
            },
            {
              id: "svalPageRules",
              advanced: true,
              controlAttrs: {
                id: "sval-page-rules",
                label: text("settings-blocking-page-rules"),
              },
            },
            {
              id: "svalTrustedScriptlets",
              advanced: true,
              controlAttrs: {
                id: "sval-trusted-scriptlets",
                label: text("settings-blocking-trusted-scriptlets"),
              },
            },
          ],
        },
      });
    },

    /** The section's parts' elements, found by `init`. */
    _els: null,

    /**
     * The blocking section's view: the list being added, the last change
     * with its Undo, the level a confirmation is asking about, the domain
     * being added with its last change and Undo, the domains added while the
     * page has been open, and My filters' text as last shown.
     */
    _blockingView: {
      adding: null,
      msg: "",
      undo: null,
      confirm: null,
      alAdding: null,
      alMsg: "",
      alUndo: null,
      alRecent: [],
      mfShown: null,
    },

    /**
     * Asks `ask` through `_confirm`, with `hold` as its `hold`.
     *
     * @param {object} ask As `_confirm` takes it.
     * @param {?function(Element): boolean} [hold]
     * @returns {{answer: Promise<object>, dialog: Element}} `_confirm`'s
     *   answer, and the dialog, which shows until it settles.
     */
    _ask(ask, hold = null) {
      const answer = ui._confirm({ ...ask, hold });
      return { answer, dialog: answer.dialog };
    },

    /**
     * Finds, wires and draws the blocking section's parts.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        blockingLevelDesc: byId("sval-blocking-level-desc"),
        blockingLists: byId("sval-blocking-lists"),
        blockingStatus: byId("sval-blocking-status"),
        allowed: byId("sval-allowed"),
        allowedStatus: byId("sval-allowed-status"),
        myFiltersNote: byId("sval-my-filters-note"),
        myFiltersText: byId("sval-my-filters-text"),
        myFiltersSave: byId("sval-my-filters-save"),
        myFiltersStatus: byId("sval-my-filters-status"),
      };
      const level = byId("sval-blocking-level");
      level.addEventListener("change", () =>
        this.chooseBlockingLevel(level.value)
      );
      this._els.myFiltersText.addEventListener("input", () => {
        ui._say(this._els.myFiltersStatus, "");
        delete this._els.myFiltersStatus.dataset.state;
        this._describeMyFilters(lazy.SvalBlocking.level);
      });
      this._els.myFiltersSave.addEventListener("click", () =>
        this.saveMyFilters()
      );
      // Levels, lists and allowed domains move from sync, and a list's state
      // with each download.
      lifetime.topic(lazy.BLOCKING_TOPIC, () => this._describeBlocking());
      this._describeBlocking();
    },

    /**
     * The blocking section's parts (protections spec §1.5): the level, the
     * lists in it, read-only under a curated level and editable under
     * Custom, the allowed domains, editable at every level, and My filters.
     *
     * @param {?(string|string[])} [next] Where focus goes when the redraw
     *   takes away the control that had it (`_keepFocus`).
     * @param {boolean} [take] As for `_keepFocus`.
     */
    _describeBlocking(next = null, take = false) {
      const level = lazy.SvalBlocking.level;
      ui._keepFocus(
        this._els.blockingLists.closest(".sval-card"),
        () => {
          if (!this._blockingView.confirm) {
            ui._selectRadio("sval-blocking-level", level);
          }
          ui._setText(
            this._els.blockingLevelDesc,
            blockingLevels()[level]?.desc ?? ""
          );
          this._describeBlockingLists(level);
          this._describeAllowed(level);
          this._describeMyFilters(level);
        },
        next,
        take
      );
    },

    /**
     * Says what a switch to Custom started from, with an Undo back to it.
     *
     * @param {?string} from The curated level left, or null when the level
     *   was Custom already.
     * @param {string} [host] The host of the address of a list the change
     *   added.
     */
    _blockingSwitched(from, host = "") {
      const view = this._blockingView;
      if (from) {
        const level = blockingLevels()[from].label;
        view.msg = host
          ? text("settings-blocking-now-custom-added", { level, host })
          : text("settings-blocking-now-custom", { level });
        view.undo = { level: from };
      } else {
        view.msg = host ? text("settings-blocking-list-added", { host }) : "";
        view.undo = null;
      }
    },

    /**
     * Runs a change through `SvalBlocking` and redraws, logging a failure by
     * its name.
     *
     * @param {Function} change Returns what `SvalBlocking` returned.
     * @param {?(string|string[])} [next] Where focus goes when the change
     *   takes away the control that had it.
     * @param {boolean} [take] As for `_keepFocus`.
     * @returns {Promise<*>} that, or undefined when it threw.
     */
    async _blockingChange(change, next = null, take = false) {
      let result;
      try {
        result = await change();
      } catch (err) {
        lazy.SvalLog.warn(
          `a blocking change failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._blockingView.msg = text("settings-blocking-change-failed");
        this._blockingView.undo = null;
      }
      this._describeBlocking(next, take);
      return result;
    },

    /**
     * A level radio. Custom starts from the level's lists; leaving Custom for
     * a curated level asks first, since it replaces the custom set.
     *
     * @param {string} level One of `SvalBlocking.LEVELS`.
     */
    async chooseBlockingLevel(level) {
      const bb = lazy.SvalBlocking;
      const view = this._blockingView;
      const current = bb.level;
      if (level === current) {
        return;
      }
      view.adding = null;
      if (level === "custom") {
        await this._blockingChange(async () => {
          const { switchedFrom } = await bb.customize();
          this._blockingSwitched(switchedFrom);
        }, ["blocking-undo", "level:custom"]);
        return;
      }
      if (current === "custom") {
        await this._askBlockingLevel(level);
        return;
      }
      view.msg = "";
      view.undo = null;
      await this._blockingChange(() => bb.setLevel(level));
    },

    /**
     * Asks before leaving Custom, which replaces the custom set, and
     * applies the level on a yes. Custom stays chosen until then.
     *
     * @param {string} level A curated level.
     */
    async _askBlockingLevel(level) {
      const bb = lazy.SvalBlocking;
      const label = blockingLevels()[level].label;
      const added = bb.catalog().filter(list => list.user).length;
      const opener = document.activeElement?.dataset?.svalKey ?? null;
      this._blockingView.confirm = level;
      const { answer } = this._ask({
        title: text("settings-blocking-leave-custom-title", { level: label }),
        body: text("settings-blocking-leave-custom-body", {
          level: label,
          added,
        }),
        ok: text("settings-blocking-leave-custom-ok", { level: label }),
        state: "leave-custom",
      });
      const { ok } = await answer;
      this._blockingView.confirm = null;
      if (!ok) {
        this._describeBlocking(opener);
        return;
      }
      this._blockingView.msg = text("settings-blocking-switched", {
        level: label,
      });
      this._blockingView.undo = null;
      await this._blockingChange(() => bb.setLevel(level), opener);
    },

    /**
     * Asks before trusting a list the user added, or My filters, and trusts
     * it on a yes. My filters changed on another device while the question
     * was open are not the rules the user was asked about, so the question
     * stays, about the rules there are now.
     *
     * @param {string} id
     * @param {string} name
     */
    async _askTrustList(id, name) {
      const bb = lazy.SvalBlocking;
      const mine = id === lazy.MY_FILTERS_LIST;
      const opener = document.activeElement?.dataset?.svalKey ?? null;
      // What My filters held when asked, which is what a yes trusts.
      let shown = mine ? bb.myFilters : null;
      const { answer } = this._ask(
        {
          title: text("settings-blocking-trust-title", { name }),
          body: text(
            mine
              ? "settings-blocking-trust-warning-filters"
              : "settings-blocking-trust-warning"
          ),
          ok: mine
            ? text("settings-blocking-trust-ok-filters")
            : text("settings-blocking-trust-ok-list"),
          state: "trust",
        },
        dialog => {
          if (!mine || shown === bb.myFilters) {
            return false;
          }
          shown = bb.myFilters;
          dialog.dataset.state = "trust-changed";
          dialog.querySelector('[slot="body"]').textContent = text(
            "settings-blocking-trust-changed"
          );
          return true;
        }
      );
      const { ok } = await answer;
      if (!ok) {
        this._describeBlocking(opener);
        return;
      }
      await this._blockingChange(
        () =>
          mine
            ? bb.setMyFiltersTrusted(true, shown)
            : bb.setListTrusted(id, true),
        mine ? opener : `trust:${id}`
      );
    },

    /**
     * Asks before allowing, on this device, a list trusted on another.
     * Allowing it trusts it here too, so the question says so. Trust is
     * part of the synced list, so allowing it untrusted takes the trust
     * away on every device, and the question says that as well.
     *
     * @param {string} id
     * @param {string} name
     */
    async _askAllowList(id, name) {
      const opener = document.activeElement?.dataset?.svalKey ?? null;
      const { answer } = this._ask({
        title: text("settings-blocking-allow-title", { name }),
        body: text("settings-blocking-allow-body"),
        ok: text("settings-blocking-allow-ok"),
        extra: text("settings-blocking-allow-untrusted"),
        state: "allow",
      });
      const { ok, extra } = await answer;
      if (!ok && !extra) {
        this._describeBlocking(opener);
        return;
      }
      await this._blockingChange(() => {
        lazy.SvalBlocking.setListTrusted(id, ok);
        lazy.SvalBlocking.confirmList(id);
      }, [`list:${id}`, `trust:${id}`, "add-list"]);
    },

    /**
     * The lists: under a curated level its lists, read-only and folded
     * shut; under Custom every list Sval knows, by category, each with a
     * switch.
     *
     * @param {string} level
     */
    _describeBlockingLists(level) {
      const bb = lazy.SvalBlocking;
      const view = this._blockingView;
      const custom = level === "custom";
      const catalog = bb.catalog();
      const active = new Set(bb.activeListIds());
      const shown = custom
        ? catalog
        : catalog.filter(list => active.has(list.id));
      const order = bb.CATEGORIES.map(c => c.id);
      const rank = list => {
        const i = order.indexOf(list.category);
        return i < 0 ? order.length : i;
      };
      shown.sort((a, b) => rank(a) - rank(b));

      const body = this._els.blockingLists;
      body.textContent = "";

      // A level chooses its own lists, which only Custom shows and changes.
      if (custom) {
        const add = htmlElement(
          document,
          "sval-button",
          { size: "small", dataset: { svalKey: "add-list" } },
          text("settings-blocking-lists-add")
        );
        add.disabled = !!view.adding;
        add.addEventListener("click", () => {
          this._blockingView.adding = { text: "", category: "other" };
          this._describeBlocking();
          body.querySelector(".sval-add-input")?.focus();
        });
        body.append(
          htmlElement(
            document,
            "div",
            { className: "sval-blocking-head" },
            htmlElement(
              document,
              "h3",
              {},
              text("settings-blocking-lists-heading")
            ),
            add
          )
        );
        if (view.adding) {
          body.append(this._blockingAddRow(catalog));
        }
        if (!shown.length) {
          body.append(
            ui._emptyState(
              text("settings-blocking-lists-empty-title"),
              text("settings-blocking-lists-empty-body")
            )
          );
        }
        // One list per category, named by its heading.
        const lists = htmlElement(document, "div", {
          className: "sval-blocking-lists",
        });
        let list = null;
        const labels = new Map(bb.CATEGORIES.map(c => [c.id, text(c.label)]));
        for (const entry of shown) {
          if (entry.category !== list?.dataset.category) {
            const id = `sval-blocking-category-${entry.category}`;
            list = htmlElement(document, "sval-list", {
              className: "sval-blocking-list",
              dataset: { category: entry.category },
              attrs: { "aria-labelledby": id },
            });
            lists.append(
              htmlElement(
                document,
                "h4",
                { className: "sval-eyebrow sval-blocking-category", id },
                labels.get(entry.category) ??
                  text("settings-blocking-category-other")
              ),
              list
            );
          }
          list.append(this._blockingRow(entry, custom, active.has(entry.id)));
        }
        body.append(lists);
      }

      const undo = view.undo;
      this._els.blockingStatus.dataset.customFrom = undo?.level ?? "";
      ui._say(
        this._els.blockingStatus,
        view.msg,
        undo &&
          (() => {
            this._blockingView.msg = "";
            this._blockingView.undo = null;
            if (undo.level) {
              return this._blockingChange(
                () => lazy.SvalBlocking.setLevel(undo.level),
                `level:${undo.level}`
              );
            }
            return this._blockingChange(
              () => lazy.SvalBlocking.addList(undo.url, undo.category),
              "add-list"
            );
          }),
        "blocking-undo"
      );
    },

    /**
     * One list: its name, what licenses it, and its last download's trouble,
     * with its switch: one to turn it on or off under Custom, and one that
     * shows it on, which a curated level decides, under that level.
     *
     * @param {object} entry From `SvalBlocking.catalog()`.
     * @param {boolean} custom
     * @param {boolean} on
     * @returns {Element}
     */
    _blockingRow(entry, custom, on) {
      const bb = lazy.SvalBlocking;
      const status = bb.listStatus(entry.id);
      // A list added on another device has no title until it is downloaded
      // here, so its address names it.
      const name = status?.title || entry.title || entry.url;
      const head = htmlElement(
        document,
        "span",
        { className: "sval-blocking-name" },
        htmlElement(
          document,
          "span",
          { className: "sval-blocking-label" },
          name
        )
      );
      if (entry.user) {
        head.append(
          htmlElement(
            document,
            "span",
            { className: "sval-agent-new" },
            text("settings-blocking-list-added-by-you")
          )
        );
      }
      const words = htmlElement(
        document,
        "span",
        { className: "sval-blocking-words" },
        head
      );
      const source = entry.license || entry.url || "";
      if (source) {
        words.append(
          htmlElement(
            document,
            "span",
            { className: "sval-note sval-blocking-source", title: source },
            source
          )
        );
      }
      // Only a list in use is downloaded, so only its trouble is news.
      let trouble = "";
      if (on && status?.state === "stale") {
        trouble = text("settings-blocking-list-stale", {
          days: status.ageDays ?? 0,
        });
      } else if (on && status?.state === "never") {
        trouble = text("settings-blocking-list-never-loaded");
      }
      const troubleId = `sval-blocking-trouble-${entry.id}`;
      if (trouble) {
        words.append(
          htmlElement(
            document,
            "span",
            { className: "sval-blocking-trouble", id: troubleId },
            ui._glyph("circle-alert"),
            htmlElement(document, "span", {}, trouble)
          )
        );
      }
      // A list added on another device downloads here only once the user
      // allows it on this one (SvalBlockingLists.CONFIRMED_LISTS_PREF).
      if (status?.state === "unconfirmed") {
        const allow = htmlElement(
          document,
          "sval-button",
          {
            type: "quiet",
            size: "small",
            dataset: { svalKey: `allow-list:${entry.id}` },
          },
          text("settings-blocking-list-allow")
        );
        allow.addEventListener("click", () => {
          if (entry.trusted || entry.trustedElsewhere) {
            this._askAllowList(entry.id, name);
          } else {
            this._blockingChange(
              () => bb.confirmList(entry.id),
              [`list:${entry.id}`, `trust:${entry.id}`, "add-list"]
            );
          }
        });
        words.append(
          htmlElement(
            document,
            "span",
            { className: "sval-note" },
            text("settings-blocking-list-unconfirmed"),
            " ",
            allow
          )
        );
      }

      // Trust another device gave is this device's to give too (spec §10.3),
      // through the same switch and confirmation.
      if (entry.trustedElsewhere && status?.state !== "unconfirmed") {
        words.append(
          htmlElement(
            document,
            "span",
            { className: "sval-note", dataset: { note: "trusted-elsewhere" } },
            text("settings-blocking-list-trusted-elsewhere")
          )
        );
      }

      // Trusting asks first; withdrawing trust does not.
      if (entry.user) {
        const trust = htmlElement(document, "sval-switch", {
          checked: !!entry.trusted,
          dataset: { svalTrust: entry.id, svalKey: `trust:${entry.id}` },
          attrs: {
            "aria-label": text("settings-blocking-list-trust-named", { name }),
          },
        });
        trust.addEventListener("change", () => {
          if (trust.checked) {
            trust.checked = false;
            this._askTrustList(entry.id, name);
          } else {
            this._blockingChange(() => bb.setListTrusted(entry.id, false));
          }
        });
        words.append(
          htmlElement(
            document,
            "label",
            { className: "sval-switch-row" },
            htmlElement(
              document,
              "span",
              { className: "sval-note" },
              text("settings-blocking-list-trust")
            ),
            trust
          )
        );
      }

      const control = htmlElement(document, "sval-switch", {
        checked: on,
        disabled: !custom,
        dataset: { svalList: entry.id, svalKey: `list:${entry.id}` },
        attrs: { "aria-label": name },
      });
      if (trouble) {
        control.setAttribute("aria-describedby", troubleId);
      }
      control.addEventListener("change", () =>
        this._blockingChange(async () => {
          const { switchedFrom } = await bb.setListEnabled(
            entry.id,
            control.checked
          );
          this._blockingSwitched(switchedFrom);
        })
      );
      const row = htmlElement(
        document,
        "sval-row",
        {
          className: "sval-blocking-row",
          dataset: { svalList: entry.id },
        },
        control,
        words
      );
      if (custom && entry.user) {
        const remove = ui._iconButton(
          "close",
          text("settings-blocking-list-remove", { name }),
          {
            className: "sval-agent-remove",
            dataset: { svalKey: `remove-list:${entry.id}` },
          }
        );
        remove.addEventListener("click", () =>
          this._blockingChange(
            async () => {
              await bb.removeList(entry.id);
              this._blockingView.msg = text("settings-blocking-list-removed", {
                name,
              });
              this._blockingView.undo = {
                url: entry.url,
                category: entry.category,
              };
            },
            "blocking-undo",
            true
          )
        );
        row.append(remove);
      }
      return row;
    },

    /**
     * The row that adds a list by its https address, and what it blocks.
     *
     * @param {object[]} catalog Every list Sval knows.
     * @returns {Element}
     */
    _blockingAddRow(catalog) {
      const bb = lazy.SvalBlocking;
      const adding = this._blockingView.adding;
      const category = htmlElement(document, "sval-select", {
        dataset: { svalKey: "adding-list-category" },
        attrs: { "aria-label": text("settings-blocking-add-list-category") },
      });
      category.options = bb.CATEGORIES.map(({ id, label }) => [
        id,
        text(label),
      ]);
      category.value = adding.category;
      const close = () => {
        this._blockingView.adding = null;
        this._describeBlocking("add-list");
      };
      const read = value => {
        const typed = value.trim();
        if (!typed) {
          return {
            can: false,
            words: text("settings-blocking-add-list-empty"),
          };
        }
        let url = null;
        try {
          url = new URL(typed);
        } catch {}
        // What keeps a typed address from being added shows on the field.
        if (url?.protocol !== "https:" || !url.hostname) {
          return {
            can: false,
            error: text("settings-blocking-add-list-not-https"),
          };
        }
        if (catalog.some(list => list.url === url.href)) {
          return {
            can: false,
            error: text("settings-blocking-add-list-known"),
          };
        }
        const chosen = bb.CATEGORIES.find(
          c => c.id === this._blockingView.adding.category
        );
        return {
          can: true,
          words: text("settings-blocking-add-list-preview", {
            category: text(chosen.label),
          }),
        };
      };
      const row = ui._addRow({
        id: "sval-blocking-add-input",
        key: "adding-list",
        label: text("settings-blocking-add-list-label"),
        name: text("settings-blocking-add-list-name"),
        placeholder: "https://example.org/list.txt",
        text: adding.text,
        inputs: [category],
        read,
        onInput: typed => {
          this._blockingView.adding = {
            ...this._blockingView.adding,
            text: typed,
          };
        },
        onAdd: async typed => {
          const chosen = this._blockingView.adding.category;
          this._blockingView.adding = null;
          await this._blockingChange(async () => {
            try {
              const { switchedFrom } = await bb.addList(typed, chosen);
              this._blockingSwitched(switchedFrom, new URL(typed).hostname);
            } catch (err) {
              this._blockingView.adding = { text: typed, category: chosen };
              this._blockingView.msg =
                err?.message === "not-https"
                  ? text("settings-blocking-add-list-not-https")
                  : text("settings-blocking-add-list-failed");
              this._blockingView.undo = null;
            }
          }, ["adding-list", "blocking-undo", "add-list"]);
        },
        onCancel: close,
      });
      category.addEventListener("change", () => {
        this._blockingView.adding = {
          ...this._blockingView.adding,
          category: category.value,
        };
        row.describe();
      });
      return row;
    },

    /**
     * My filters: the user's own rules, one per line, used with the level's
     * lists. A change from sync replaces the box's text only while the user
     * has not edited it, so a redraw never takes away unsaved rules.
     *
     * @param {string} level
     */
    _describeMyFilters(level) {
      const bb = lazy.SvalBlocking;
      const view = this._blockingView;
      const els = this._els;
      const stored = bb.myFilters;
      if (view.mfShown === null || els.myFiltersText.value === view.mfShown) {
        els.myFiltersText.value = stored;
        view.mfShown = stored;
      }
      els.myFiltersNote.dataset.changedElsewhere = String(
        bb.myFiltersChangedElsewhere
      );
      // One message for each pairing of the level being off and the rules
      // having changed on another device.
      ui._setText(
        els.myFiltersNote,
        text(
          `settings-blocking-my-filters-note${level === "off" ? "-off" : ""}${
            bb.myFiltersChangedElsewhere ? "-changed" : ""
          }`
        )
      );
      els.myFiltersSave.disabled = els.myFiltersText.value === stored;
    },

    /** Saves the box's rules, which rebuilds the engine with them. */
    async saveMyFilters() {
      const els = this._els;
      const rules = els.myFiltersText.value;
      try {
        lazy.SvalBlocking.setMyFilters(rules);
      } catch (err) {
        const tooLarge = err?.message === "too-large";
        els.myFiltersStatus.dataset.state = tooLarge ? "too-large" : "not-text";
        ui._say(
          els.myFiltersStatus,
          tooLarge
            ? text("settings-blocking-my-filters-too-long")
            : text("settings-blocking-my-filters-not-text")
        );
        return;
      }
      this._blockingView.mfShown = null;
      this._describeBlocking();
      els.myFiltersStatus.dataset.state = "saved";
      ui._say(els.myFiltersStatus, text("settings-blocking-my-filters-saved"));
    },

    /**
     * The allowed domains: requests to them, and to every address under
     * them, are never blocked, on any site (protections spec §1.2).
     *
     * @param {string} level
     */
    _describeAllowed(level) {
      const bb = lazy.SvalBlocking;
      const view = this._blockingView;
      const domains = bb.allowedDomains();
      const body = this._els.allowed;
      body.textContent = "";

      const add = htmlElement(
        document,
        "sval-button",
        { size: "small", dataset: { svalKey: "add-domain" } },
        text("settings-blocking-allowed-add")
      );
      add.disabled = !!view.alAdding;
      add.addEventListener("click", () => {
        this._blockingView.alAdding = { text: "" };
        this._blockingView.alMsg = "";
        this._blockingView.alUndo = null;
        this._describeBlocking();
        body.querySelector(".sval-add-input")?.focus();
      });
      body.append(
        htmlElement(
          document,
          "div",
          { className: "sval-blocking-head" },
          htmlElement(
            document,
            "h3",
            {},
            text("settings-blocking-allowed-heading")
          ),
          add
        ),
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          text(
            level === "off"
              ? "settings-blocking-allowed-note-off"
              : "settings-blocking-allowed-note"
          )
        )
      );
      if (view.alAdding) {
        body.append(this._allowedAddRow(domains));
      }
      if (!domains.length && !view.alAdding) {
        body.append(
          ui._emptyState(
            text("settings-blocking-allowed-empty-title"),
            text("settings-blocking-allowed-empty-body")
          )
        );
      }

      const recent = view.alRecent.filter(d => domains.includes(d));
      const order = [
        ...recent,
        ...domains.filter(d => !recent.includes(d)).sort(),
      ];
      const list = htmlElement(document, "sval-list", {
        className: "sval-blocking-list",
        id: "sval-allowed-list",
        attrs: { "aria-label": text("settings-blocking-allowed-heading") },
      });
      for (const domain of order) {
        const remove = ui._iconButton(
          "close",
          text("settings-blocking-allowed-remove", { domain }),
          {
            className: "sval-agent-remove",
            dataset: { svalKey: `remove-domain:${domain}` },
          }
        );
        remove.addEventListener("click", async () => {
          this._blockingView.alMsg = text("settings-blocking-allowed-removed", {
            domain,
          });
          this._blockingView.alUndo = domain;
          this._blockingView.alRecent = this._blockingView.alRecent.filter(
            d => d !== domain
          );
          await this._blockingChange(
            () => bb.removeAllowedDomain(domain),
            "allowed-undo",
            true
          );
        });
        const words = htmlElement(
          document,
          "span",
          { className: "sval-blocking-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-site", title: domain },
            domain
          ),
          recent.includes(domain)
            ? htmlElement(
                document,
                "span",
                { className: "sval-agent-new" },
                text("settings-blocking-allowed-just-added")
              )
            : null
        );
        list.append(
          htmlElement(
            document,
            "sval-row",
            {
              className: "sval-blocking-row",
              dataset: { svalDomain: domain },
            },
            words,
            remove
          )
        );
      }
      body.append(list);

      const domain = view.alUndo;
      ui._say(
        this._els.allowedStatus,
        view.alMsg,
        domain &&
          (() => {
            this._blockingView.alMsg = "";
            this._blockingView.alUndo = null;
            return this._blockingChange(
              () => bb.addAllowedDomain(domain),
              [`remove-domain:${domain}`, "add-domain"]
            );
          }),
        "allowed-undo"
      );
    },

    /**
     * The row that adds an allowed domain. `SvalBlocking.addAllowedDomain`
     * decides what a domain is; the line under the row only says what Add
     * will do.
     *
     * @param {string[]} domains The domains allowed now.
     * @returns {Element}
     */
    _allowedAddRow(domains) {
      const bb = lazy.SvalBlocking;
      const close = () => {
        this._blockingView.alAdding = null;
        this._describeBlocking("add-domain");
      };
      const row = ui._addRow({
        id: "sval-allowed-add-input",
        key: "adding-domain",
        label: text("settings-blocking-allowed-add-label"),
        name: text("settings-blocking-allowed-add-name"),
        placeholder: "cdn.example.com",
        text: this._blockingView.alAdding.text,
        read: value =>
          value.trim()
            ? {
                can: true,
                words: text("settings-blocking-allowed-add-preview"),
              }
            : {
                can: false,
                words: text("settings-blocking-allowed-add-empty"),
              },
        onInput: typed => {
          this._blockingView.alAdding = { text: typed };
        },
        onAdd: async typed => {
          let domain;
          try {
            domain = await bb.addAllowedDomain(typed);
          } catch {
            row.querySelector(".sval-add-input").error = text(
              "settings-blocking-allowed-add-invalid"
            );
            row.querySelector("#sval-allowed-add-input-preview").textContent =
              "";
            return;
          }
          const view = this._blockingView;
          view.alAdding = null;
          view.alMsg = domains.includes(domain)
            ? text("settings-blocking-allowed-already", { domain })
            : text("settings-blocking-allowed-added", { domain });
          view.alUndo = null;
          view.alRecent = [domain, ...view.alRecent.filter(d => d !== domain)];
          this._describeBlocking("add-domain");
        },
        onCancel: close,
      });
      return row;
    },
  };

  window.SvalBlockingSettings = SvalBlockingSettings;
}
