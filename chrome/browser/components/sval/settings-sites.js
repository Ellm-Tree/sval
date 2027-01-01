/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Sites category's list: every site with a choice, in
 * `SvalSiteProtections`, a JavaScript rule of its own, a permission, an
 * extension switch or a line in My filters, each row saying what differs
 * from the defaults, with search, a filter, Add site and a reset per site. A
 * row leads to the site's own page (`settings-site-page.js`), where its
 * choices are made.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, where it
 * is `SvalSitesSettings`.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { currentSiteSession, inPrivateWindow } = window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings-sites.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    BLOCKING_TOPIC: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    MEDIA_CHOICES:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    permissionPhrase:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    siteOrigins: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalSiteChoices:
      "moz-src:///browser/components/sval/SvalSiteChoices.sys.mjs",
    SvalSiteProtections:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    linesForScope:
      "moz-src:///browser/components/sval/SvalElementRules.sys.mjs",
    showAgain: "moz-src:///browser/components/sval/SvalElementRules.sys.mjs",
    addressOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    coversWords: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
    hostOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    scopeOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    siteOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  });
  // `SvalFingerprinting.sys.mjs` exports functions rather than one object of that
  // name, so it is imported as a namespace.
  ChromeUtils.defineLazyGetter(lazy, "SvalFingerprinting", () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFingerprinting.sys.mjs"
    )
  );

  /** How many sites the Sites card shows before "Show N more". */
  const SITES_SHOWN = 8;

  /** The Sites card's filter. */
  const siteFilters = () => [
    ["all", text("settings-sites-filter-all")],
    ["off", text("settings-sites-filter-off")],
    ["fingerprinting", text("settings-sites-filter-fingerprinting")],
    ["exceptions", text("settings-sites-filter-exceptions")],
    ["hidden", text("settings-sites-filter-hidden")],
    ["js-allow", text("settings-sites-filter-js-allow")],
    ["js-block", text("settings-sites-filter-js-block")],
    ["permissions", text("settings-sites-filter-permissions")],
    ["extensions", text("settings-sites-filter-extensions")],
  ];

  /** A site's Protections choice. */
  const siteProtections = () => [
    ["on", text("settings-sites-protections-on")],
    ["full", text("settings-sites-protections-full")],
    ["fingerprinting", text("settings-sites-protections-fingerprinting")],
    ["off", text("settings-sites-protections-off")],
  ];

  const SvalSitesSettings = {
    /** The Sites card's elements, found by `init`. */
    _els: null,

    /** My filters as the list last read them, for the Removed elements rows. */
    _sitesFilters: null,

    /**
     * The Sites card's view: its search and filter, whether the add row is
     * open and what it holds, how many rows show, and the last change with
     * its Undo.
     */
    _sitesView: {
      q: "",
      filt: "all",
      showAll: false,
      adding: null,
      msg: "",
      undo: null,
    },

    /**
     * Finds, wires and draws the Sites card.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        sitesPrivate: byId("sval-sites-private"),
        sitesTools: byId("sval-sites-tools"),
        sitesBody: byId("sval-sites-body"),
        sitesStatus: byId("sval-sites-status"),
        sitesFound: byId("sval-sites-found"),
      };
      // The site choices move from the protection button, the JavaScript
      // button and from sync. These are the prefs the list reads.
      const sitesPref = () => this._describeSites();
      for (const name of lazy.SvalSiteChoices.PREFS) {
        lifetime.pref(name, sitesPref);
      }
      for (const topic of lazy.SvalSiteChoices.TOPICS) {
        lifetime.topic(topic, sitesPref);
      }
      // A permission a private window holds is never listed.
      lifetime.topic("perm-changed", (subject, topic, data) => {
        if (
          data === "cleared" ||
          !subject?.QueryInterface(Ci.nsIPermission).principal.privateBrowsingId
        ) {
          sitesPref();
        }
      });
      // Sites with hidden elements are the sites My filters names.
      lifetime.topic(lazy.BLOCKING_TOPIC, () => {
        if (lazy.SvalBlocking.myFilters !== this._sitesFilters) {
          this._describeSites();
        }
      });
      this._describeSites();
    },

    /**
     * The Sites list: one row per site with a choice, saying what differs
     * from the defaults, each leading to the site's page, where the choices
     * are made. In a private window it shows that window's choices
     * (`currentSiteSession`), as the protection button does there.
     *
     * @param {?(string|string[])} [next] Where focus goes when the redraw
     *   takes away the control that had it (`_keepFocus`).
     * @param {boolean} [take] As for `_keepFocus`.
     */
    _describeSites(next = null, take = false) {
      // A private window's choices are its own, and go with it.
      if (inPrivateWindow() && !this._els.sitesPrivate.firstChild) {
        this._els.sitesPrivate.append(
          ui._notice("note", {}, text("settings-sites-private-note"))
        );
      }

      const rules = this._siteRules();
      window.SvalSitePageSettings._storedDrawn =
        window.SvalSitePageSettings._storedKey();
      ui._keepFocus(
        this._els.sitesBody.closest(".sval-card"),
        () => this._drawSites(rules),
        next,
        take
      );
    },

    /**
     * Every site and host the list shows: those holding a choice
     * (`SvalSiteChoices`), and every site something is stored for on this
     * device. A host's site is listed too, since its row holds the host's.
     *
     * @returns {Map<string, object>} What each holds itself, by site or
     *   host, as `SiteChoiceReading.at` answers.
     */
    _siteRules() {
      this._sitesFilters = lazy.SvalBlocking.myFilters;
      const reading = lazy.SvalSiteChoices.read(currentSiteSession());
      const all = new Map();
      for (const name of reading.names()) {
        const { site } = lazy.siteOfEntry(name);
        if (site) {
          all.set(name, reading.at(name));
          if (!all.has(site)) {
            all.set(site, reading.at(site));
          }
        }
      }
      // And every site something is stored for on this device, choice or
      // none: its cookies, its data, its zoom (`_storedSites`).
      for (const site of window.SvalSitePageSettings._storedSites()) {
        if (!all.has(site)) {
          all.set(site, reading.at(site));
        }
      }
      return all;
    },

    /**
     * @param {Map<string, object>} rules From `_siteRules`.
     * @returns {{sites: string[], hostsOf: Map<string, string[]>}} The
     *   sites by name, and each site's hosts by name.
     */
    _siteGroups(rules) {
      const sites = [];
      const hostsOf = new Map();
      for (const name of [...rules.keys()].sort()) {
        const { site } = lazy.siteOfEntry(name);
        if (site === name) {
          sites.push(name);
        } else {
          hostsOf.set(site, [...(hostsOf.get(site) ?? []), name]);
        }
      }
      return { sites, hostsOf };
    },

    /**
     * The Sites card: its tools, then the add row, the list and the status
     * line.
     *
     * @param {Map<string, object>} rules
     */
    _drawSites(rules) {
      const view = this._sitesView;
      const body = this._els.sitesBody;
      this._els.sitesTools.replaceChildren(this._siteTools());
      body.textContent = "";
      if (view.adding) {
        body.append(this._siteAddRow());
      }

      if (!rules.size) {
        body.append(
          ui._emptyState(
            text("settings-sites-empty-title"),
            inPrivateWindow()
              ? text("settings-sites-empty-body-private")
              : text("settings-sites-empty-body")
          )
        );
      } else {
        body.append(this._siteList(rules));
      }
      window.SvalSitePageSettings._placeSiteResults(rules);

      const undo = view.undo;
      ui._say(
        this._els.sitesStatus,
        view.msg,
        undo &&
          (() => {
            this._sitesView = { ...this._sitesView, msg: "", undo: null };
            lazy.SvalSiteChoices.restore(undo, currentSiteSession());
            this._describeSites([
              `site-link:${undo.name}`,
              "sval-sites-search",
            ]);
          }),
        "sites-undo"
      );
    },

    /** @returns {Element} The search field, the filter and Add site. */
    _siteTools() {
      const view = this._sitesView;
      const add = htmlElement(
        document,
        "sval-button",
        { size: "small", dataset: { svalKey: "add-site" } },
        text("settings-sites-add")
      );
      add.addEventListener("click", () => {
        this._sitesView.adding = { text: "" };
        this._describeSites();
        this._els.sitesBody.querySelector(".sval-add-input")?.focus();
      });
      return ui._listTools({
        search: {
          id: "sval-sites-search",
          label: text("settings-sites-search"),
          value: view.q,
          // Only the list redraws, so the field keeps its caret.
          onInput: typed => {
            this._sitesView.q = typed;
            const rules = this._siteRules();
            const list = this._els.sitesBody.querySelector(".sval-sites-list");
            list?.replaceWith(this._siteList(rules));
            window.SvalSitePageSettings._placeSiteResults(rules);
          },
        },
        filter: {
          id: "sval-sites-filter",
          label: text("settings-sites-filter-label"),
          options: [
            ...siteFilters(),
            ...lazy.MEDIA_CHOICES.map(([choice]) => [
              choice,
              text("settings-sites-filter-media", { choice }),
            ]),
          ],
          value: view.filt,
          onChange: value => {
            this._sitesView.filt = value;
            this._describeSites();
          },
        },
        button: add,
      });
    },

    /**
     * @param {Map<string, object>} rules
     * @returns {Element} The rows that match the search and filter, by name.
     */
    _siteList(rules) {
      const view = this._sitesView;
      const q = view.q.trim().toLowerCase();
      const { sites, hostsOf } = this._siteGroups(rules);
      const kept = site => {
        const own = rules.get(site);
        const rule = own.protections ?? {};
        switch (view.filt) {
          case "hidden":
            return !!own.removed;
          case "off":
          case "fingerprinting":
            return rule.protections === view.filt;
          case "exceptions":
            return (
              (!rule.protections || rule.protections === "full") &&
              !!rule.exceptions
            );
          case "ask":
          case "allow":
          case "block":
            return rule.media === view.filt;
          case "js-allow":
          case "js-block":
            return own.javascript === view.filt.slice(3);
          case "permissions":
            return !!own.permissions;
          case "extensions":
            return !!own.switches;
          default:
            return true;
        }
      };
      const matching = name => (!q || name.includes(q)) && kept(name);
      // A site shows when it or one of its hosts matches, and a host under
      // its site when it matches itself.
      const hostsShown = new Map(
        sites.map(site => [site, (hostsOf.get(site) ?? []).filter(matching)])
      );
      const matches = sites.filter(
        site => matching(site) || hostsShown.get(site).length
      );
      const filtering = !!q || view.filt !== "all";
      // `_placeSiteResults` says how many sites match, of how many.
      this._siteListMatches = matches.length;
      this._siteListTotal = sites.length;
      const shown =
        filtering || view.showAll ? matches : matches.slice(0, SITES_SHOWN);

      const wrap = htmlElement(document, "div", {
        className: "sval-sites-list",
      });
      // A plain list, as Firefox's own preference lists are
      // (`moz-box-group`): every row's controls are reached by Tab, and a
      // host's level tells assistive technology it sits under its site.
      const list = htmlElement(document, "sval-list", {
        className: "sval-sites-rows",
        attrs: { "aria-label": text("settings-sites-list-label") },
      });
      for (const site of shown) {
        const hosts = hostsOf.get(site) ?? [];
        list.append(
          this._siteRow(site, rules.get(site), { hosts: hosts.length })
        );
        for (const host of hostsShown.get(site)) {
          list.append(this._siteRow(host, rules.get(host), { site }));
        }
      }
      wrap.append(list);
      if (!matches.length) {
        const clear = htmlElement(
          document,
          "sval-button",
          {
            type: "quiet",
            size: "small",
            dataset: { svalKey: "sites-clear" },
          },
          text("settings-sites-show-all")
        );
        clear.addEventListener("click", () => {
          this._sitesView = { ...this._sitesView, q: "", filt: "all" };
          this._describeSites("sval-sites-search");
        });
        const empty = ui._emptyState(
          q
            ? text("settings-sites-no-match-title", { typed: view.q.trim() })
            : text("settings-sites-no-kind-title"),
          q
            ? text("settings-sites-no-match-body")
            : text("settings-sites-no-kind-body")
        );
        empty.append(clear);
        wrap.append(empty);
      }
      if (matches.length > shown.length) {
        const more = htmlElement(
          document,
          "sval-button",
          {
            type: "quiet",
            size: "small",
            className: "sval-agent-more",
            dataset: { svalKey: "sites-more" },
          },
          text("settings-sites-show-more", {
            count: matches.length - shown.length,
          })
        );
        // The first row it shows takes its place.
        const first = matches[shown.length];
        more.addEventListener("click", () => {
          this._sitesView.showAll = true;
          this._describeSites([`site-link:${first}`, "sval-sites-search"]);
        });
        wrap.append(more);
      }
      return wrap;
    },

    /**
     * @param {string} site
     * @param {string} key The link's `data-sval-key`.
     * @returns {Element} The site's name, leading to its page.
     */
    _siteLink(site, key) {
      const link = htmlElement(
        document,
        "sval-link",
        {
          className: "sval-sites-link",
          look: "plain",
          href: `#sites-site?${new URLSearchParams({ host: site })}`,
          dataset: { svalKey: key },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-site", title: site },
          site
        )
      );
      link.addEventListener("click", event => {
        event.preventDefault();
        window.SvalSitePageSettings.showSite(site);
      });
      return link;
    },

    /**
     * @param {string} host A name narrower than its site: a host under it,
     *   or either on one port.
     * @param {string} site The host's site.
     * @param {string} key The link's `data-sval-key`.
     * @returns {Element} The host's name, its site's part muted, leading to
     *   its site's page at the host's scope.
     */
    _hostLink(host, site, key) {
      const bare = lazy.hostOfName(host);
      const port = bare === host ? "" : host.slice(host.lastIndexOf(":"));
      const under = bare === site ? "" : bare.slice(0, -site.length - 1);
      // An IPv6 literal is in brackets before a port, as an address has it.
      const shownSite = port && site.includes(":") ? `[${site}]` : site;
      const link = htmlElement(
        document,
        "sval-link",
        {
          className: "sval-sites-link",
          look: "plain",
          href: `#sites-site?${new URLSearchParams({ host: site, scope: host })}`,
          dataset: { svalKey: key },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-site", title: host },
          under,
          htmlElement(
            document,
            "span",
            { className: "sval-sites-host-site" },
            under ? `.${site}` : shownSite
          ),
          port
        )
      );
      link.addEventListener("click", event => {
        event.preventDefault();
        window.SvalSitePageSettings.showSite(site, { scope: host });
      });
      return link;
    },

    /**
     * One site's row: its name, which leads to its page, a line saying what
     * differs from the defaults, and Reset. The rest of the row opens the
     * page too.
     *
     * A host's row sits under its site's and says only what the host
     * chose itself; its Reset takes those alone, and a site's Reset leaves
     * its hosts' choices (host-scoped rules spec §5).
     *
     * @param {string} name A site, or a host under one.
     * @param {object} own What `name` holds itself (`_siteRules`).
     * @param {object} where
     * @param {string} [where.site] For a host, its site.
     * @param {number} [where.hosts] For a site, how many hosts it lists.
     * @returns {Element}
     */
    _siteRow(name, own, { site = null, hosts = 0 }) {
      const isPrivate = inPrivateWindow();
      const summaryId = `sval-sites-summary-${name}`;
      const differences = this._siteDifferences(name, own);
      const link = site
        ? this._hostLink(name, site, `site-link:${name}`)
        : this._siteLink(name, `site-link:${name}`);
      link.setAttribute("aria-describedby", summaryId);
      // What a site stores is its own; a host's row says only its choices.
      const stored = site
        ? []
        : window.SvalSitePageSettings._siteStoredParts(name);
      const differs = differences.length || stored.length || !hosts;
      const row = htmlElement(
        document,
        "sval-row",
        {
          className: "sval-sites-row",
          level: site ? 2 : 1,
          clickable: true,
          dataset: site ? { site: name, parent: site } : { site: name },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          link,
          htmlElement(
            document,
            "span",
            {
              className: "sval-note sval-sites-summary",
              id: summaryId,
              dataset: {
                differs: differences.map(([key]) => key).join(" "),
                stored: stored.map(([key]) => key).join(" "),
                ...(differs ? {} : { own: "none" }),
              },
            },
            window.SvalSitePageSettings._siteRowWords(differences, stored) ||
              text("settings-sites-row-hosts-only")
          )
        )
      );
      // A private window's choices are its own, and the stored ones show
      // there and are not reset from it.
      const resettable = lazy.SvalSiteChoices.resettable(
        own,
        currentSiteSession()
      );
      const cell = htmlElement(document, "span", {
        className: "sval-sites-reset-cell",
      });
      if (resettable) {
        let title = text("settings-sites-remove-title", { site: name });
        if (site) {
          title = text("settings-sites-remove-title-host", {
            host: name,
            site,
          });
        } else if (hosts) {
          title = text("settings-sites-remove-title-with-hosts", {
            site: name,
          });
        }
        const reset = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            className: "sval-sites-reset",
            title,
            dataset: { svalKey: `remove-site:${name}` },
            attrs: {
              "aria-label": text("settings-sites-remove-label", { site: name }),
            },
          },
          text("settings-sites-remove")
        );
        reset.addEventListener("click", () => {
          if (own.removed && !isPrivate) {
            this._askResetSite(name);
            return;
          }
          this._resetChoices(name);
        });
        cell.append(reset);
      }
      row.append(cell, ui._glyph("sc-next", "sval-sites-chevron"));
      row.addEventListener("click", event => {
        if (!event.target.closest("button, sval-button, a, sval-link")) {
          link.click();
        }
      });
      return row;
    },

    /**
     * @param {string} site
     * @param {object} own What it holds itself (`_siteRules`).
     * @returns {Array<[string, string]>} What differs from the defaults on
     *   the site, each as a key naming the setting and its value, and a
     *   phrase: protections, fingerprinting exceptions, video and audio,
     *   JavaScript, Colorshift, each permission, removed elements, each
     *   extension switch,
     *   then elements shown again. A permission held by another origin under the site names its
     *   host.
     */
    _siteDifferences(site, own) {
      const words = [];
      const rule = own.protections ?? {};
      const lines = own.removed ?? [];
      const shown = own.shown ?? [];
      const protections = new Map(siteProtections()).get(rule.protections);
      if (protections && rule.protections !== "on") {
        words.push([`protections:${rule.protections}`, protections]);
      }
      if (rule.exceptions?.length) {
        const chosen = lazy.SvalFingerprinting.SITE_EXCEPTIONS.filter(e =>
          rule.exceptions.includes(e.id)
        );
        words.push([
          `exceptions:${chosen.map(e => e.id).join(",")}`,
          text("settings-sites-differs-exceptions", {
            list: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
              type: "unit",
              style: "short",
            }).format(chosen.map(e => e.label)),
          }),
        ]);
      }
      if (rule.insecure) {
        words.push(["insecure", text("settings-sites-differs-insecure")]);
      }
      if (rule.media) {
        words.push([
          `media:${rule.media}`,
          text("settings-sites-differs-media", { choice: rule.media }),
        ]);
      }
      const js = own.javascript;
      if (js) {
        words.push([
          `javascript:${js}`,
          js === "allow"
            ? text("settings-sites-differs-js-allow")
            : text("settings-sites-differs-js-block"),
        ]);
      }
      if (own.style) {
        words.push(["style", text("settings-sites-differs-colorshift")]);
      }
      const origins = new Set(
        lazy.siteOrigins(site, ["https", "http"]).map(uri => uri.prePath)
      );
      for (const perm of own.permissions ?? []) {
        const principal = perm.principal;
        const host = origins.has(principal.originNoSuffix)
          ? null
          : principal.hostPort;
        words.push([
          `${perm.type}:${perm.capability}${host ? `@${host}` : ""}${
            perm.isDefault ? ":default" : ""
          }`,
          lazy.permissionPhrase(perm, host),
        ]);
      }
      if (lines.length) {
        words.push([
          `removed:${lines.length}`,
          text("settings-sites-differs-removed", { count: lines.length }),
        ]);
      }
      for (const [id, state] of own.switches ?? []) {
        const extension = WebExtensionPolicy.getByID(id)?.name ?? id;
        words.push([
          `extension:${id}:${state}`,
          text("settings-sites-differs-extension", { name: extension, state }),
        ]);
      }
      if (shown.length) {
        words.push([
          `shown:${shown.length}`,
          text("settings-sites-differs-shown", { count: shown.length }),
        ]);
      }
      return words;
    },

    /**
     * The row that adds a site: it asks for the address, read as a site
     * (`siteOfEntry`), and opens that site's page, where its choices are
     * made.
     *
     * @returns {Element}
     */
    _siteAddRow() {
      return ui._addRow({
        id: "sval-sites-add-input",
        key: "adding-site",
        label: text("settings-sites-add-field"),
        name: text("settings-sites-add-name"),
        placeholder: "ebay.co.uk",
        text: this._sitesView.adding.text,
        read: typed => {
          const read = lazy.addressOfEntry(typed);
          if (read.error === "empty") {
            return { can: false, words: text("settings-sites-add-empty") };
          }
          if (!read.site) {
            return {
              can: false,
              error: text("settings-sites-add-invalid"),
            };
          }
          const scope = lazy.scopeOfName(read.address);
          return {
            can: true,
            words: scope.choice
              ? lazy.coversWords(scope.host)
              : text("settings-sites-add-covers", { site: read.site }),
          };
        },
        onInput: typed => {
          this._sitesView.adding = { text: typed };
        },
        onAdd: typed => {
          const read = lazy.addressOfEntry(typed);
          this._sitesView = { ...this._sitesView, adding: null };
          this._describeSites();
          // A host or a port with a choice of its own opens at its scope on
          // its site's page (host-scoped rules spec §5).
          const scope = lazy.scopeOfName(read.address);
          window.SvalSitePageSettings.showSite(
            read.site,
            scope.choice ? { scope: scope.host } : {}
          );
        },
        onCancel: () => {
          this._sitesView.adding = null;
          this._describeSites("add-site", true);
        },
      });
    },

    /**
     * One of a site's lines in My filters: the rule, what it does when it
     * stops a download, and Show again, which a private window leaves out.
     *
     * @param {string} site
     * @param {{line: string, kind: string, shown: string}} entry
     * @param {number} at The row's place in the list.
     * @param {Function} showAgain Takes the site out of the line.
     * @returns {Element}
     */
    _hiddenRow(site, entry, at, showAgain) {
      const words = htmlElement(
        document,
        "span",
        { className: "sval-sites-hidden-words-col" },
        htmlElement(
          document,
          "span",
          { className: "sval-sites-hidden-rule", title: entry.line },
          entry.shown
        )
      );
      if (entry.kind === "network") {
        words.append(
          htmlElement(
            document,
            "span",
            { className: "sval-note sval-sites-hidden-sub" },
            text("settings-sites-hidden-network")
          )
        );
      }
      const row = htmlElement(
        document,
        "sval-row",
        { className: "sval-sites-hidden-row", dataset: { kind: entry.kind } },
        words
      );
      if (!inPrivateWindow()) {
        const show = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            className: "sval-sites-hidden-show",
            dataset: { svalKey: `hidden-show:${site}:${at}` },
            attrs: {
              "aria-label": text("settings-sites-hidden-show-label", {
                rule: entry.shown,
              }),
            },
          },
          text("settings-sites-hidden-show")
        );
        show.addEventListener("click", showAgain);
        row.append(show);
      }
      return row;
    },

    /**
     * @param {Function} open
     * @returns {Element} The link to My filters, in Privacy and protection.
     */
    _hiddenOpenLink(open) {
      const link = htmlElement(
        document,
        "sval-link",
        { className: "sval-sites-hidden-open", href: "#privacy" },
        text("settings-sites-hidden-open")
      );
      link.addEventListener("click", event => {
        event.preventDefault();
        open();
      });
      return link;
    },

    /**
     * Takes the entry's site or host out of one of its lines in My
     * filters. The line is found again by its text, so a change made
     * elsewhere since the card drew cannot make this delete another line.
     * Focus goes to the row that takes the deleted one's place, the one
     * before it, or the disclosure.
     *
     * @param {string} site The name the row's keys carry.
     * @param {{line: string, scope: string}} entry
     * @param {number} at The row's place in the list.
     * @param {Function} redraw Redraws the list the row was in, given the
     *   keys of the rows focus may go to (`_keepFocus`).
     */
    _showAgain(site, entry, at, redraw) {
      const next = lazy.showAgain(
        lazy.SvalBlocking.myFilters,
        entry.line,
        entry.scope
      );
      if (next !== null) {
        try {
          lazy.SvalBlocking.setMyFilters(next);
        } catch (err) {
          lazy.SvalLog.warn(
            `could not show a rule again: ${lazy.SvalLog.errorName(err)}`
          );
          return;
        }
      }
      redraw([`hidden-show:${site}:${at}`, `hidden-show:${site}:${at - 1}`]);
    },

    /**
     * Shows My filters, in Privacy and protection, where the lines can be
     * edited.
     *
     * @param {string} [line] A line to select, if the field holds it.
     */
    async _openMyFilters(line) {
      await window.SvalSettingsPage.go("privacy");
      const field = window.SvalBlockingSettings._els.myFiltersText;
      ui._openAdvanced(field);
      field.scrollIntoView();
      field.focus();
      const start = line ? `\n${field.value}\n`.indexOf(`\n${line}\n`) : -1;
      if (start !== -1) {
        field.setSelectionRange(start, start + line.length);
      }
    },

    /**
     * Asks before resetting a site that has lines in My filters (site page
     * design 8b), and resets it, lines and all, on a yes; with none, resets
     * it at once.
     *
     * @param {string} site
     */
    async _askResetSite(site) {
      const count = lazy.linesForScope(
        lazy.SvalBlocking.myFilters,
        site
      ).length;
      if (!count) {
        this._resetChoices(site);
        return;
      }
      const exceptions =
        lazy.SvalSiteProtections.rules(currentSiteSession()).get(site)
          ?.exceptions?.length ?? 0;
      const { answer } = window.SvalBlockingSettings._ask({
        title: text("settings-sites-reset-title", { site }),
        body: exceptions
          ? text("settings-sites-reset-body-exceptions", { site, count })
          : text("settings-sites-reset-body", { site, count }),
        ok: text("settings-sites-reset-confirm", { count }),
        tone: "danger",
        icon: "trash",
        state: exceptions ? "reset-with-exceptions" : "reset",
        details: htmlElement(
          document,
          "p",
          { className: "sval-reset-keep" },
          ui._glyph("check"),
          text("settings-sites-reset-keeps")
        ),
      });
      if (!(await answer).ok) {
        return;
      }
      const removed = lazy.linesForScope(
        lazy.SvalBlocking.myFilters,
        site
      ).length;
      try {
        lazy.SvalSiteChoices.clear("removed", site);
      } catch (err) {
        lazy.SvalLog.warn(
          `could not delete a site's rules: ${lazy.SvalLog.errorName(err)}`
        );
        return;
      }
      this._resetChoices(site, removed > 0);
    },

    /**
     * Puts a site's or a host's choices back to the defaults
     * (`SvalSiteChoices.reset`). The status line offers Undo, which takes
     * the focus.
     *
     * @param {string} site
     * @param {boolean} [deletedLines] Whether its lines went too, which
     *   Undo cannot bring back, so there is no Undo.
     */
    _resetChoices(site, deletedLines = false) {
      const before = lazy.SvalSiteChoices.reset(site, currentSiteSession());
      this._sitesView = {
        ...this._sitesView,
        msg: text("settings-sites-removed", { site }),
        undo: deletedLines ? null : before,
      };
      this._describeSites(["sites-undo", "sval-sites-search"], true);
    },

    /**
     * @returns {Array<[string, string, boolean]>} The protections choices,
     *   each with whether it is disabled. In a private window,
     *   fingerprinting protection can't be turned off on its own, nor
     *   Mozilla's fix overridden, as in a private window's protection button.
     */
    _siteProtectionChoices() {
      return siteProtections().map(([value, words]) => [
        value,
        words,
        (value === "fingerprinting" || value === "full") && inPrivateWindow(),
      ]);
    },

    /**
     * Shows the Sites card, filtered to the site the protection button's
     * "Manage sites" named, if any.
     */
    async showSites() {
      const site = lazy.SvalSiteProtections.manageFilter;
      lazy.SvalSiteProtections.manageFilter = null;
      if (site) {
        this._sitesView = {
          ...this._sitesView,
          q: site,
          filt: "all",
          adding: null,
        };
      }
      window.SvalSitePageSettings._leaveSitePage();
      await window.SvalSettingsPage.go("sites");
      this._describeSites();
      document.getElementById("sval-sites").scrollIntoView();
      // The search holds the site the user came to manage.
      document.getElementById("sval-sites-search")?.focus();
    },
  };

  window.SvalSitesSettings = SvalSitesSettings;
}
