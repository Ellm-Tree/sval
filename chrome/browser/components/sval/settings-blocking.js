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
  const { counted, prefSetting } = window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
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

  /**
   * What trusting a list allows, said wherever trust is granted: by the Trust
   * this list switch and by allowing a trusted list that arrived by sync.
   */
  const TRUST_WARNING =
    "Its publisher could then set cookies, click buttons, and rewrite responses on any site.";

  /** Each blocking level's name and what it does (protections spec §1.3). */
  const BLOCKING_LEVELS = {
    off: {
      label: "No Blocking",
      desc: "Sval's ad and tracker blocking is off.",
    },
    balanced: {
      label: "Balanced Blocking",
      desc: "Blocks ads and trackers, and rarely breaks a site.",
    },
    strict: {
      label: "Strict Blocking",
      desc: "Blocks more, such as social media buttons and scam sites. Some sites may break.",
    },
    custom: {
      label: "Custom",
      desc: "You choose which lists of ads and trackers Sval blocks, and can add your own.",
    },
  };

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
              "My filters"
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
            label: "Ad and tracker blocking",
            description:
              "Sval blocks ads and the trackers that follow you from site to site. Changes apply the next time a page loads.",
            searchkeywords:
              "ads adblock trackers filter lists ublock allowed domains",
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
                label: "Let My filters use trusted scriptlets",
              },
            },
            {
              id: "svalPageRules",
              advanced: true,
              controlAttrs: {
                id: "sval-page-rules",
                label: "Hide page elements and apply site fixes from the lists",
              },
            },
            {
              id: "svalTrustedScriptlets",
              advanced: true,
              controlAttrs: {
                id: "sval-trusted-scriptlets",
                label:
                  "Use trusted scriptlets from uBlock Origin's lists and the lists you trust",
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
            BLOCKING_LEVELS[level]?.desc ?? ""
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
     * @param {string} [more] What else happened, after it.
     */
    _blockingSwitched(from, more = "") {
      const view = this._blockingView;
      if (from) {
        const label = BLOCKING_LEVELS[from].label;
        view.msg =
          `Now Custom, starting from ${label}'s lists. ${more}`.trimEnd();
        view.undo = { level: from };
      } else {
        view.msg = more;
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
        this._blockingView.msg = "Couldn't change blocking.";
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
      const label = BLOCKING_LEVELS[level].label;
      const added = bb.catalog().filter(list => list.user).length;
      let body = `${label}'s lists replace your custom set.`;
      if (added === 1) {
        body += " The list you added is removed.";
      } else if (added) {
        body += ` The ${added} lists you added are removed.`;
      }
      const opener = document.activeElement?.dataset?.svalKey ?? null;
      this._blockingView.confirm = level;
      const { answer } = this._ask({
        title: `Switch to ${label}?`,
        body,
        ok: `Use ${label}`,
        state: "leave-custom",
      });
      const { ok } = await answer;
      this._blockingView.confirm = null;
      if (!ok) {
        this._describeBlocking(opener);
        return;
      }
      this._blockingView.msg = `Switched to ${label}.`;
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
          title: `Trust ${name}?`,
          body: TRUST_WARNING,
          ok: mine ? "Trust filters" : "Trust list",
          state: "trust",
        },
        dialog => {
          if (!mine || shown === bb.myFilters) {
            return false;
          }
          shown = bb.myFilters;
          dialog.dataset.state = "trust-changed";
          dialog.querySelector('[slot="body"]').textContent =
            `My filters changed on another device while you were asked. ${TRUST_WARNING}`;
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
        title: `Allow and trust ${name}?`,
        body: `It's trusted on another device. ${TRUST_WARNING} If you allow it untrusted, it loses its trust on every device.`,
        ok: "Allow and trust",
        extra: "Allow untrusted",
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
          "Add list"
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
            htmlElement(document, "h3", {}, "Filter lists"),
            add
          )
        );
        if (view.adding) {
          body.append(this._blockingAddRow(catalog));
        }
        if (!shown.length) {
          body.append(
            ui._emptyState(
              "No lists yet",
              "Nothing is blocked until you add a list by its address."
            )
          );
        }
        // One list per category, named by its heading.
        const lists = htmlElement(document, "div", {
          className: "sval-blocking-lists",
        });
        let list = null;
        const labels = new Map(bb.CATEGORIES.map(c => [c.id, c.label]));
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
                labels.get(entry.category) ?? "Other"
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
      const name = status?.title || entry.title;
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
            "Added by you"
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
        trouble = `Couldn't load this list today. Sval is using the copy from ${counted(
          status.ageDays ?? 0,
          "day"
        )} ago.`;
      } else if (on && status?.state === "never") {
        trouble = "Couldn't load this list. Nothing from it is blocked yet.";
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
          "Allow on this device"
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
            "You added this list on another device. Sval downloads it here once you allow it. ",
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
            "You trusted this list on another device. Trust it here too to let it run trusted scriptlets on this device."
          )
        );
      }

      // Trusting asks first; withdrawing trust does not.
      if (entry.user) {
        const trust = htmlElement(document, "sval-switch", {
          checked: !!entry.trusted,
          dataset: { svalTrust: entry.id, svalKey: `trust:${entry.id}` },
          attrs: { "aria-label": `Trust this list: ${name}` },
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
              "Trust this list"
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
        const remove = ui._iconButton("close", `Remove ${name}`, {
          className: "sval-agent-remove",
          dataset: { svalKey: `remove-list:${entry.id}` },
        });
        remove.addEventListener("click", () =>
          this._blockingChange(
            async () => {
              await bb.removeList(entry.id);
              this._blockingView.msg = `${name} removed.`;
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
        attrs: { "aria-label": "What the list blocks" },
      });
      category.options = bb.CATEGORIES.map(({ id, label }) => [id, label]);
      category.value = adding.category;
      const close = () => {
        this._blockingView.adding = null;
        this._describeBlocking("add-list");
      };
      const read = value => {
        const text = value.trim();
        if (!text) {
          return { can: false, words: "Paste the address of a filter list." };
        }
        let url = null;
        try {
          url = new URL(text);
        } catch {}
        // What keeps a typed address from being added shows on the field.
        if (url?.protocol !== "https:" || !url.hostname) {
          return {
            can: false,
            error: "Enter a list address starting with https://.",
          };
        }
        if (catalog.some(list => list.url === url.href)) {
          return {
            can: false,
            error: "Sval already knows this list. Switch the list on below.",
          };
        }
        const label = bb.CATEGORIES.find(
          c => c.id === this._blockingView.adding.category
        )?.label;
        return {
          can: true,
          words: `Sval fetches the list from this address, names it from its title, and keeps it updated. It goes under ${label}.`,
        };
      };
      const row = ui._addRow({
        id: "sval-blocking-add-input",
        key: "adding-list",
        label: "List address",
        name: "Add a filter list",
        placeholder: "https://example.org/list.txt",
        text: adding.text,
        inputs: [category],
        read,
        onInput: text => {
          this._blockingView.adding = { ...this._blockingView.adding, text };
        },
        onAdd: async text => {
          const chosen = this._blockingView.adding.category;
          this._blockingView.adding = null;
          await this._blockingChange(async () => {
            try {
              const { switchedFrom } = await bb.addList(text, chosen);
              const host = new URL(text).hostname;
              this._blockingSwitched(switchedFrom, `Added ${host}.`);
            } catch (err) {
              this._blockingView.adding = { text, category: chosen };
              this._blockingView.msg =
                err?.message === "not-https"
                  ? "Enter a list address starting with https://."
                  : "That address isn't a list Sval can add.";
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
      ui._setText(
        els.myFiltersNote,
        `${
          level === "off"
            ? "Blocking is off, so My filters have no effect now. "
            : ""
        }Write your own rules here, one per line, in uBlock Origin's syntax. Sval uses them with the lists.${
          bb.myFiltersChangedElsewhere
            ? " They changed on another device, so trust them here again to let them run trusted scriptlets."
            : ""
        }`
      );
      els.myFiltersSave.disabled = els.myFiltersText.value === stored;
    },

    /** Saves the box's rules, which rebuilds the engine with them. */
    async saveMyFilters() {
      const els = this._els;
      const text = els.myFiltersText.value;
      try {
        lazy.SvalBlocking.setMyFilters(text);
      } catch (err) {
        const tooLarge = err?.message === "too-large";
        els.myFiltersStatus.dataset.state = tooLarge ? "too-large" : "not-text";
        ui._say(
          els.myFiltersStatus,
          tooLarge
            ? "These filters are too long to save."
            : "Filters can only hold plain text."
        );
        return;
      }
      this._blockingView.mfShown = null;
      this._describeBlocking();
      els.myFiltersStatus.dataset.state = "saved";
      ui._say(els.myFiltersStatus, "Saved.");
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
        "Add domain"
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
          htmlElement(document, "h3", {}, "Allowed domains"),
          add
        ),
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          `${
            level === "off"
              ? "Blocking is off, so allowed domains have no effect now. "
              : ""
          }Sval lets through everything from the domains on this list, whichever site you're on. To turn blocking off for one site, go to Settings › Sites and open the site.`
        )
      );
      if (view.alAdding) {
        body.append(this._allowedAddRow(domains));
      }
      if (!domains.length && !view.alAdding) {
        body.append(
          ui._emptyState(
            "No allowed domains yet",
            "Add a domain when blocking breaks something a site needs."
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
        attrs: { "aria-label": "Allowed domains" },
      });
      for (const domain of order) {
        const remove = ui._iconButton("close", `Remove ${domain}`, {
          className: "sval-agent-remove",
          dataset: { svalKey: `remove-domain:${domain}` },
        });
        remove.addEventListener("click", async () => {
          this._blockingView.alMsg = `${domain} removed. Lists can block it again.`;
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
                "Just added"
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
        label: "Domain",
        name: "Add an allowed domain",
        placeholder: "cdn.example.com",
        text: this._blockingView.alAdding.text,
        read: value =>
          value.trim()
            ? {
                can: true,
                words:
                  "Sval never blocks requests to this domain or any address under the domain.",
              }
            : { can: false, words: "Type a domain, or paste an address." },
        onInput: text => {
          this._blockingView.alAdding = { text };
        },
        onAdd: async text => {
          let domain;
          try {
            domain = await bb.addAllowedDomain(text);
          } catch {
            row.querySelector(".sval-add-input").error =
              "Enter a domain like cdn.example.com.";
            row.querySelector("#sval-allowed-add-input-preview").textContent =
              "";
            return;
          }
          const view = this._blockingView;
          view.alAdding = null;
          view.alMsg = domains.includes(domain)
            ? `${domain} is already allowed.`
            : `Allowed ${domain}.`;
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
