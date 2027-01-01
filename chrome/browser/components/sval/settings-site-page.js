/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A site's page in Settings › Sites (site page spec): everything Sval keeps
 * for one site, at `about:preferences#sites-site?host=<site>`. The host is
 * a site as `siteOfEntry` cuts one; any other host shows the Sites list
 * instead. `&scope=<address>` shows one address of the site: a host, with
 * its port where it has one. The Permissions card is that address's alone,
 * and the cards of choices follow the host under the site the address is on
 * (host-scoped rules spec §5). `_siteCardsOf` orders the cards by what each
 * covers.
 *
 * The page is a part of the Sites category (`SvalSettingsPage.registerParts`):
 * opened from inside Settings it is a history entry of its own, which the
 * browser's Back leaves, and opened by an address it takes that entry.
 *
 * Each card is drawn by a method `CHOICE_CARDS` or `WHOLE_CARDS` names, or
 * by `_siteCardPermissions`, from the stores the Sites card and the site
 * menu write.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, where it
 * is `SvalSitePageSettings`, after the Sites list's script, whose rows say
 * what this one finds stored for each site.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { currentSiteSession, inPrivateWindow, profilePanel } =
    window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings-sites.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    DownloadUtils: "resource://gre/modules/DownloadUtils.sys.mjs",
    MARKUP_CHANGED_TOPIC:
      "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
    SvalMarkupStore: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
    OriginControls: "resource://gre/modules/ExtensionPermissions.sys.mjs",
    SvalExtensionSites:
      "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
    PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
    SvalForgetSite: "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    failedReason: "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    LABELS: "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    figureOf: "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    hostsWithChoices:
      "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    notForgottenTitle:
      "moz-src:///browser/components/sval/SvalForgetSite.sys.mjs",
    SvalJavascript: "moz-src:///browser/components/sval/SvalJavascript.sys.mjs",
    SvalIdentifyAsChrome:
      "moz-src:///browser/components/sval/SvalIdentifyAsChrome.sys.mjs",
    SvalKeepLinks: "moz-src:///browser/components/sval/SvalKeepLinks.sys.mjs",
    APPLIED_TOPIC: "moz-src:///browser/components/sval/SvalJavascript.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalSiteData: "moz-src:///browser/components/sval/SvalSiteData.sys.mjs",
    SvalSiteProtections:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    MEDIA_CHOICES:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    MEDIA_DEFAULT_PREF:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    SITE_BRANCH:
      "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
    BLOCKING_TOPIC: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    addressOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    coversWords: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
    followsWords: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
    hostOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    compareAddresses: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    siteOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    siteOrigins: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    siteForURI: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    STYLES_PREF: "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs",
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
    describeStyle:
      "moz-src:///browser/components/sval/SvalSiteStylePanel.sys.mjs",
    removeStyles: "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs",
    setStyle: "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs",
    styleFor: "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs",
    SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
    linesForScope:
      "moz-src:///browser/components/sval/SvalElementRules.sys.mjs",
    scopeOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    SitePermissions: "resource:///modules/SitePermissions.sys.mjs",
    addressesWithPermissions:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    permissionsAt:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    savedPermissions:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    setPermission:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    clearPermission:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    permissionWords:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    permissionLabel:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
    PERMISSION_ICONS:
      "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
  });
  // `SvalFingerprinting.sys.mjs` exports functions rather than one object of that
  // name, so it is imported as a namespace.
  ChromeUtils.defineLazyGetter(lazy, "SvalFingerprinting", () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFingerprinting.sys.mjs"
    )
  );
  // The module exports its branch as `SITE_BRANCH`, a name the stores
  // above export too.
  ChromeUtils.defineLazyGetter(
    lazy,
    "EXTENSION_SITE_BRANCH",
    () =>
      ChromeUtils.importESModule(
        "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs"
      ).SITE_BRANCH
  );

  const CATEGORY = "sites";

  /**
   * The content prefs Gecko keeps for a site, by the key the Sites list
   * names each by: `FullZoom`'s zoom, the spellchecker's language
   * (`EditorSpellCheck`) and the file picker's last upload folder
   * (`HTMLInputElement`). `ClearDataService` clears them with the site.
   */
  const CONTENT_PREFS = {
    zoom: "browser.content.full-zoom",
    spellcheck: "spellcheck.lang",
    upload: "browser.upload.lastDir",
  };
  ChromeUtils.defineLazyGetter(lazy, "contentPrefs", () =>
    Cc["@mozilla.org/content-pref/service;1"].getService(
      Ci.nsIContentPrefService2
    )
  );

  /** How a site's page's part of the address starts. */
  const SUBCATEGORY = "site?";

  /**
   * The cards of choices, top to bottom, each a method returning its card or
   * null. They show the choices of the site, or of the host in view.
   */
  const CHOICE_CARDS = [
    "_siteCardProtections",
    "_siteCardJavascript",
    "_siteCardKeepLinks",
    "_siteCardIdentifyAsChrome",
    "_siteCardHidden",
    "_siteCardStyle",
    "_siteCardMarkup",
    "_siteCardExtensions",
  ];

  /** The cards that cover the whole site, whatever address is in view. */
  const WHOLE_CARDS = ["_siteCardData", "_siteCardForget"];

  /** The "Applies to" select's value for the whole site. */
  const ALL = "+all";

  /** The "Applies to" select's value for Add an address. */
  const ADD_HOST = "+add-host";

  /** The topic the permission manager notifies of every change. */
  const PERM_CHANGED = "perm-changed";

  /** The JavaScript card's choices, as `SvalJavascript.rules()` holds them. */
  const javascriptChoices = () => [
    ["", text("settings-sites-page-choice-default")],
    ["allow", text("settings-sites-page-javascript-allowed")],
    ["block", text("settings-sites-page-javascript-blocked")],
  ];

  /**
   * @param {string} site
   * @param {object} [options]
   * @param {string} [options.section]
   * @param {?string} [options.scope] A host under the site.
   * @returns {string} The subcategory that shows the site's page.
   */
  const subcategoryOf = (site, { section, scope } = {}) =>
    `${SUBCATEGORY}${new URLSearchParams({
      host: site,
      ...(scope ? { scope } : {}),
      ...(section ? { section } : {}),
    })}`;

  /**
   * @param {string} hash An address's hash, with its `#`.
   * @returns {boolean} Whether it is a site page's.
   */
  const isSiteHash = hash => hash.startsWith(`#${CATEGORY}-${SUBCATEGORY}`);

  /**
   * @param {string[]} words
   * @returns {string} The words as a list, in English "A", "A and B" or
   *   "A, B, and C".
   */
  const listed = words =>
    new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
      type: "conjunction",
    }).format(words);

  /**
   * @param {number} bytes
   * @returns {string} The size as Firefox's Manage Data dialog writes it.
   */
  const sizeOf = bytes => lazy.DownloadUtils.convertByteUnits(bytes).join(" ");

  /** What a workspace with no name reads as, as the panel draws it. */
  const untitledText = () => text("settings-sites-page-data-untitled");

  /** Why a jar did not clear: the only failure `SvalSiteData` reports. */
  const notClearedText = () => text("settings-sites-page-data-not-cleared");

  const SvalSitePageSettings = {
    /**
     * The page's view: the site it shows, or null; the address of the site
     * in view, or null for the whole site; the host under the site whose
     * choices the cards of choices show, which is the address's host where
     * that host can hold choices of its own, or null for the site's; the Add
     * an address field's text while it is open; a Colorshift style removed here, `{ name, values }`,
     * which Undo puts back; whether the site holds anything Forget would
     * clear (null until counted); the site whose icon `icon` is; a failed
     * Forget, and whether stored data is still being read.
     */
    _sitePage: {
      site: null,
      address: null,
      scope: null,
      addingHost: null,
      removedStyle: null,
      held: null,
      icon: null,
      iconFor: null,
      failed: null,
      loading: false,
      slow: false,
      failedJars: new Set(),
    },

    /** How long stored data reads before the card says it is slow. */
    _siteDataSlowMs: 10_000,

    /**
     * The rows whose Clear is running, by site and key, which ignore a second
     * press.
     */
    _siteDataClearing: new Set(),

    /** The timer that says stored data is slow to read, while it runs. */
    _siteDataTimer: null,

    /** The reads of stored data the page asked for that have not ended. */
    _siteDataReading: 0,

    /** The counts `_countSite` began that have not ended. */
    _siteCounting: 0,

    /**
     * Marks the site page `data-busy` while a read of stored data or a count
     * it began is unanswered, since each redraws cards as it answers.
     */
    _markSiteBusy() {
      this._siteEls?.page.toggleAttribute(
        "data-busy",
        this._siteDataReading > 0 || this._siteCounting > 0
      );
    },

    /**
     * The reads of stored data the page asked for that have ended, which
     * dates a count: one begun before the last read ended may predate its
     * answer.
     */
    _siteDataReads: 0,

    /** Counts begun, so an earlier one answering later is dropped. */
    _siteCounts: 0,

    /** Whether a Forget or its Try again is running. */
    _siteForgetting: false,

    /**
     * Every site's content prefs (`CONTENT_PREFS`), by site and then by key,
     * as last read, or null before the first read.
     *
     * @type {?Map<string, object>}
     */
    _sitePrefs: null,

    /** What sites store as the Sites list last drew it (`_storedKey`). */
    _storedDrawn: null,

    /**
     * Each site's stored parts as `_storedSites` last worked them out.
     *
     * @type {?Map<string, Array<[string, string]>>}
     */
    _storedParts: null,

    /**
     * Wires the page's own controls and follows what its cards read.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      const page = byId("sval-site-page");
      const head = ui._subPageHead({
        id: "sval-site",
        back: text("settings-sites-page-back"),
        onBack: () => this._backToSites(),
      });
      // Holds Add an address while the page has no "Applies to" select
      // (host-scoped rules spec §5).
      const more = htmlElement(document, "moz-button", {
        id: "sval-site-more",
        className: "sval-site-more",
        type: "icon ghost",
        iconSrc: "chrome://global/skin/icons/more.svg",
        title: text("settings-sites-page-more"),
        hidden: true,
        attrs: {
          "aria-label": text("settings-sites-page-more-label"),
          "aria-haspopup": "menu",
        },
      });
      const addHost = htmlElement(
        document,
        "panel-item",
        { id: "sval-site-add-host" },
        text("settings-sites-page-add-address-item")
      );
      const moreMenu = htmlElement(
        document,
        "panel-list",
        { id: "sval-site-more-menu" },
        addHost
      );
      head.append(more, moreMenu);
      page.prepend(head);
      // A private window's choices last only as long as the window.
      const note = ui._notice("note", {
        title: text("settings-sites-page-private-note"),
      });
      note.id = "sval-site-note";
      note.hidden = true;
      const alert = ui._notice("error", {});
      alert.id = "sval-site-alert";
      alert.hidden = true;
      byId("sval-site-notices").append(note, alert);
      this._siteEls = {
        page,
        title: byId("sval-site-title"),
        nothing: byId("sval-site-nothing"),
        note,
        alert,
        cards: byId("sval-site-cards"),
        status: byId("sval-site-status"),
        scope: byId("sval-site-scope"),
        more,
        moreMenu,
      };
      more.addEventListener("click", event => moreMenu.toggle(event));
      addHost.addEventListener("click", () => this._openAddHost());
      window.SvalSettingsPage.registerParts(CATEGORY, {
        show: part => {
          if (part?.startsWith(SUBCATEGORY)) {
            this._openSitePage(part);
          } else if (part === "sites") {
            this._leaveSitePage();
            window.SvalSitesSettings.showSites();
          } else if (this._sitePage.site) {
            this._showSitesCard(this._leaveSitePage());
          }
        },
        hide: () => this._leaveSitePage(),
      });

      const redraw = () => this._drawSitePage();
      for (const name of [
        lazy.SITE_BRANCH,
        lazy.MEDIA_DEFAULT_PREF,
        ...lazy.SvalJavascript.PREFS,
        ...lazy.SvalKeepLinks.PREFS,
        ...lazy.SvalIdentifyAsChrome.PREFS,
      ]) {
        lifetime.pref(name, redraw);
      }
      lifetime.topic(lazy.SvalSiteProtections.PRIVATE_TOPIC, redraw);
      // What the site holds is counted from the stores once they have taken
      // a change: the choices and JavaScript rules from what each module
      // applied, which libpref's observers can reach after this page's.
      const count = () => {
        if (this._sitePage.site) {
          this._countSite(this._sitePage.site);
        }
      };
      const recount = () => {
        this._drawSitePage();
        count();
      };
      lifetime.topic(lazy.SvalSiteProtections.APPLIED_TOPIC, recount);
      lifetime.topic(lazy.APPLIED_TOPIC, recount);
      lifetime.topic(lazy.BLOCKING_TOPIC, recount);
      // Of the cards, only the data card reads stored data, and what the
      // site holds counts it.
      lifetime.topic(lazy.SvalSiteData.TOPIC, () => {
        this._stopSiteDataWait();
        this._redrawSiteCard("data");
        count();
        this._redrawStoredSites();
      });
      lifetime.topic(lazy.MARKUP_CHANGED_TOPIC, () => {
        if (this._sitePage.site) {
          this._readSiteMarkup(this._sitePage.site);
        }
      });
      const extensionSites = () => {
        this._redrawSiteCard("extensions");
        this._drawSiteScope();
      };
      lifetime.pref(lazy.EXTENSION_SITE_BRANCH, extensionSites);
      lifetime.pref(lazy.STYLES_PREF, () => {
        this._redrawSiteCard("style");
        this._drawSiteScope();
        count();
      });
      window.addEventListener("pagehide", () => this._stopSiteDataWait());
      // A content pref set or forgotten anywhere moves the Sites list's
      // rows.
      const changed = {
        onContentPrefSet: () => this._readSitePrefs(),
        onContentPrefRemoved: () => this._readSitePrefs(),
      };
      for (const name of Object.values(CONTENT_PREFS)) {
        lazy.contentPrefs.addObserverForName(name, changed);
        lifetime.add(() =>
          lazy.contentPrefs.removeObserverForName(name, changed)
        );
      }
      // A permission change elsewhere would close a select the person has
      // open, so only the site's own, or the whole list cleared, redraws.
      lifetime.topic(PERM_CHANGED, (subject, topic, data) => {
        if (data === "cleared" || this._isSitePermission(subject)) {
          recount();
        }
      });
    },

    /**
     * @param {?nsISupports} subject A `perm-changed` notification's.
     * @returns {boolean} Whether it is a permission of the page's site.
     */
    _isSitePermission(subject) {
      const site = this._sitePage.site;
      if (!site || !subject) {
        return false;
      }
      const perm = subject.QueryInterface(Ci.nsIPermission);
      return lazy.siteForURI(perm.principal.URI) === site;
    },

    /**
     * The Sites list's count of the rows that match, said only while the
     * list is narrowed.
     *
     * @param {Map<string, object>} rules The list's sites.
     */
    _placeSiteResults(rules) {
      const view = window.SvalSitesSettings._sitesView;
      ui._found(
        window.SvalSitesSettings._els.sitesFound,
        window.SvalSitesSettings._siteListMatches,
        window.SvalSitesSettings._siteListTotal,
        !!rules.size && (!!view.q.trim() || view.filt !== "all")
      );
    },

    /**
     * Every site something is stored for on this device, choice or none:
     * cookies and data (`SvalSiteData`) and a zoom, each read once Sites
     * shows and again as it changes. A private window's list is that
     * window's choices alone.
     *
     * @returns {string[]}
     */
    _storedSites() {
      if (inPrivateWindow()) {
        return [];
      }
      if (window.SvalSitesSettings._els.sitesBody?.checkVisibility()) {
        if (!lazy.SvalSiteData.ready && !this._siteDataReading) {
          this._readSiteData();
        }
        if (!this._sitePrefs) {
          this._sitePrefs = new Map();
          this._readSitePrefs();
        }
      }
      const sites = new Set(this._sitePrefs?.keys());
      if (lazy.SvalSiteData.ready) {
        for (const site of lazy.SvalSiteData.sitesWithData()) {
          sites.add(site);
        }
      }
      // Each site's parts are worked out once a read, for its row and for
      // `_storedKey`: a site's jars take a walk of the panel's Workspaces.
      const parts = new Map();
      for (const site of sites) {
        const found = this._readStoredParts(site);
        if (found.length) {
          parts.set(site, found);
        }
      }
      this._storedParts = parts;
      return [...parts.keys()];
    },

    /** Reads every site's content prefs, then redraws the Sites list. */
    async _readSitePrefs() {
      const prefs = new Map();
      const read = (key, name) =>
        new Promise(resolve =>
          lazy.contentPrefs.getByName(name, null, {
            handleResult: pref => {
              const site =
                pref.domain &&
                lazy.siteForURI(lazy.siteOrigins(pref.domain, ["https"])[0]);
              if (site && pref.value) {
                prefs.set(site, { ...prefs.get(site), [key]: pref.value });
              }
            },
            handleCompletion: resolve,
            handleError: err => {
              lazy.SvalLog.warn(
                `reading site content prefs failed: ${lazy.SvalLog.errorName(err)}`
              );
              resolve();
            },
          })
        );
      await Promise.all(
        Object.entries(CONTENT_PREFS).map(([key, name]) => read(key, name))
      );
      this._sitePrefs = prefs;
      this._redrawStoredSites();
    },

    /**
     * Redraws the Sites list as what sites store changes. A read that finds
     * what the list shows already leaves the rows in place, so a row a
     * person is on is not drawn again under them.
     */
    _redrawStoredSites() {
      if (!window.SvalSitesSettings._els?.sitesBody?.checkVisibility()) {
        return;
      }
      this._storedSites();
      if (this._storedKey() !== this._storedDrawn) {
        window.SvalSitesSettings._describeSites();
      }
    },

    /**
     * @returns {string} What every site stores, as the list's rows say it,
     *   so two reads that find the same give the same key.
     */
    _storedKey() {
      return [...(this._storedParts ?? [])]
        .sort(([a], [b]) => a.localeCompare(b))
        .map(([site, parts]) => `${site}:${parts.flat().join(",")}`)
        .join(" ");
    },

    /**
     * @param {string} site
     * @returns {?{total: number}} What the site stores in every Workspace, in
     *   bytes, once read; null for a site storing nothing.
     */
    _siteStored(site) {
      if (!lazy.SvalSiteData.ready) {
        return null;
      }
      const jars = lazy.SvalSiteData.jarsFor(site, this._siteNodes());
      if (!jars.length) {
        return null;
      }
      return { total: jars.reduce((sum, jar) => sum + jar.usage, 0) };
    },

    /**
     * What a site stores on this device, for its row in the Sites list, as
     * `_storedSites` last worked it out.
     *
     * @param {string} site
     * @returns {Array<[string, string, string]>} As `_readStoredParts`.
     */
    _siteStoredParts(site) {
      return this._storedParts?.get(site) ?? [];
    },

    /**
     * What a site stores on this device: its zoom, its spellcheck language,
     * its last upload folder, and its data with its size, or its cookies
     * alone.
     *
     * @param {string} site
     * @returns {Array<[string, string, string]>} Each part's key, its words
     *   where they open the row's line, and its words later in the line.
     */
    _readStoredParts(site) {
      const parts = [];
      const add = (key, first, later, args) =>
        parts.push([key, text(first, args), text(later, args)]);
      const prefs = this._sitePrefs?.get(site) ?? {};
      if (prefs.zoom) {
        add(
          "zoom",
          "settings-sites-page-stored-zoom-first",
          "settings-sites-page-stored-zoom-later",
          { percent: Math.round(prefs.zoom * 100) }
        );
      }
      if (prefs.spellcheck) {
        const [language] = Services.intl.getLocaleDisplayNames(undefined, [
          prefs.spellcheck,
        ]);
        add(
          "spellcheck",
          "settings-sites-page-stored-spellcheck-first",
          "settings-sites-page-stored-spellcheck-later",
          { language }
        );
      }
      if (prefs.upload) {
        add(
          "upload",
          "settings-sites-page-stored-upload-first",
          "settings-sites-page-stored-upload-later"
        );
      }
      const stored = this._siteStored(site);
      if (stored?.total) {
        add(
          "data",
          "settings-sites-page-stored-data-first",
          "settings-sites-page-stored-data-later",
          { size: sizeOf(stored.total) }
        );
      } else if (stored) {
        add(
          "cookies",
          "settings-sites-page-stored-cookies-first",
          "settings-sites-page-stored-cookies-later"
        );
      }
      return parts;
    },

    /**
     * A row's line: its first choice, with how many more, then its zoom and
     * what it stores, as in "JavaScript blocked and 2 more choices, zoomed to
     * 120%, with 312 MB stored".
     *
     * @param {Array<[string, string]>} differences From `_siteDifferences`.
     * @param {Array<[string, string, string]>} stored From
     *   `_siteStoredParts`.
     * @returns {string} "" for a row with nothing to say.
     */
    _siteRowWords(differences, stored) {
      const parts = [];
      if (differences.length) {
        const [[, first]] = differences;
        const more = differences.length - 1;
        parts.push(
          more
            ? text("settings-sites-page-row-more-choices", {
                first,
                count: more,
              })
            : first
        );
      }
      for (const [, first, later] of stored) {
        parts.push(parts.length ? later : first);
      }
      return parts.length
        ? parts.reduce((line, part) =>
            text("settings-sites-page-row-join", { line, part })
          )
        : "";
    },

    /**
     * Shows a site's page from inside Settings, as a new history entry.
     *
     * @param {string} site
     * @param {object} [options]
     * @param {"hidden"} [options.section] The card to scroll to, if the page
     *   has it.
     * @param {string} [options.scope] An address of the site, which the
     *   page shows.
     */
    showSite(site, { section, scope } = {}) {
      if (this._sitePage.site === site) {
        if ((scope ?? null) !== this._sitePage.address) {
          this._setSiteScope(scope ?? null);
        }
        this._scrollSitePage(section);
        return;
      }
      window.SvalSettingsPage.open(
        CATEGORY,
        subcategoryOf(site, { section, scope })
      );
    },

    /**
     * Opens the site page the address names.
     *
     * @param {string} subcategory `site?host=…`, with `&scope=…` and
     *   `&section=…`.
     */
    _openSitePage(subcategory) {
      const params = new URLSearchParams(subcategory.slice(SUBCATEGORY.length));
      const site = params.get("host") ?? "";
      if (!site || lazy.siteOfEntry(site).site !== site) {
        this._leaveSitePage();
        window.SvalSitesSettings.showSites();
        return;
      }
      // A scope that is no address of the site shows the whole site.
      const { address, scope } = this._placeOf(site, params.get("scope") ?? "");
      const hash = `#${CATEGORY}-${subcategoryOf(site, { scope: address })}`;
      if (location.hash !== hash) {
        history.replaceState(history.state, "", hash);
      }
      const page = this._sitePage;
      if (page.site !== site) {
        this._sitePage = {
          ...page,
          site,
          address,
          scope,
          addingHost: null,
          removedStyle: null,
          held: null,
          failed: null,
          loading: false,
          slow: false,
          failedJars: new Set(),
        };
      } else if (page.address !== address) {
        this._sitePage = {
          ...page,
          address,
          scope,
          addingHost: null,
          removedStyle: null,
        };
      }
      const els = this._siteEls;
      ui._showSubPage(els.page, true);
      const title = document.querySelector("title");
      title.removeAttribute("data-l10n-id");
      document.title = text("settings-sites-page-document-title", {
        site: address ?? site,
      });
      this._readSiteData();
      this._readSiteMarkup(site);
      this._countSite(site);
      this._drawSitePage();
      els.title.focus({ preventScroll: true });
      this._scrollSitePage(params.get("section"));
    },

    /**
     * @param {?string} section A card's name, or nothing for the top.
     */
    _scrollSitePage(section) {
      const card =
        section &&
        this._siteEls.cards.querySelector(
          `[data-site-card="${CSS.escape(section)}"]`
        );
      (card || this._siteEls.page).scrollIntoView({ block: "start" });
    },

    /**
     * @param {string} label The permission's name.
     * @param {object} row One of the permissions card's rows.
     * @param {boolean} named Whether the name says which address it is for.
     * @returns {string} The accessible name of the row's control.
     */
    _permissionName(label, row, named) {
      const { scheme, address } = row;
      if (scheme && named) {
        return text("settings-sites-page-permission-name-scheme-address", {
          label,
          scheme,
          address,
        });
      }
      if (scheme) {
        return text("settings-sites-page-permission-name-scheme", {
          label,
          scheme,
        });
      }
      return named
        ? text("settings-sites-page-permission-name-address", {
            label,
            address,
          })
        : label;
    },

    /**
     * @param {string} site
     * @param {string} typed An address or a host, as typed or in `&scope=`.
     * @returns {?string} The name it has choices of its own under, when it
     *   is narrower than `site`: a host under it, or either on one port
     *   (`scopeOfName`). Null for any other text.
     */
    _hostOf(site, typed) {
      const { address } = lazy.addressOfEntry(typed);
      const scope = address ? lazy.scopeOfName(address) : null;
      return scope?.choice && scope.site === site ? scope.host : null;
    },

    /**
     * @param {string} site
     * @param {string} typed An address, as typed or in `&scope=`.
     * @returns {{address: ?string, scope: ?string}} The address it names
     *   when that is one of `site`, and the host whose choices the address
     *   follows where that host can hold choices of its own (`_hostOf`).
     */
    _placeOf(site, typed) {
      const read = lazy.addressOfEntry(typed);
      return read.site === site
        ? { address: read.address, scope: this._hostOf(site, typed) }
        : { address: null, scope: null };
    },

    /**
     * @param {string} site
     * @returns {string[]} The hosts under `site` holding a choice of their
     *   own in any store the scoped cards read, by name.
     */
    _siteHosts(site) {
      return lazy.hostsWithChoices(site, currentSiteSession());
    },

    /**
     * Shows one address of the site, or the whole site with null, in place,
     * and keeps the address in the page's own so a reload comes back to it.
     *
     * @param {?string} place An address of the site.
     */
    _setSiteScope(place) {
      const site = this._sitePage.site;
      if (!site) {
        return;
      }
      const { address, scope } = this._placeOf(site, place ?? "");
      this._sitePage = {
        ...this._sitePage,
        address,
        scope,
        addingHost: null,
        removedStyle: null,
      };
      history.replaceState(
        history.state,
        "",
        `#${CATEGORY}-${subcategoryOf(site, { scope: address })}`
      );
      document.title = text("settings-sites-page-document-title", {
        site: address ?? site,
      });
      const els = this._siteEls;
      const fromBar = els.scope.contains(document.activeElement);
      this._drawSitePage();
      if (fromBar) {
        this._focusScopeSelect();
      }
    },

    /** Focuses the "Applies to" select. */
    _focusScopeSelect() {
      this._siteEls.scope.querySelector("sval-select")?.focus();
    },

    /**
     * Opens the Add an address field, from the select, the ⋯ menu or the
     * Permissions card.
     */
    _openAddHost() {
      if (!this._sitePage.site) {
        return;
      }
      this._sitePage.addingHost = { text: "" };
      this._drawSiteScope();
      this._siteEls.scope.querySelector("sval-field")?.focus();
    },

    /**
     * @param {string} site
     * @returns {string[]} The addresses "Applies to" lists: each host with
     *   choices of its own, each address holding a permission, and the
     *   address in view.
     */
    _siteAddresses(site) {
      const { address } = this._sitePage;
      return [
        ...new Set([
          ...this._siteHosts(site),
          ...lazy.addressesWithPermissions(site),
          ...(address ? [address] : []),
        ]),
      ].sort(lazy.compareAddresses);
    },

    /**
     * The "Applies to" select, with the hint at a host's scope and the Add
     * an address field while it is open, or nothing while the site has no
     * address to list; then Add an address is in the ⋯ menu.
     */
    _drawSiteScope() {
      const page = this._sitePage;
      const els = this._siteEls;
      const site = page.site;
      if (!site || !els) {
        return;
      }
      const hosts = this._siteAddresses(site);
      const shown = !!hosts.length || !!page.addingHost;
      els.more.hidden = shown;
      els.scope.hidden = !shown;
      if (!shown) {
        els.scope.replaceChildren();
        return;
      }
      ui._keepFocus(els.scope, () =>
        els.scope.replaceChildren(...this._siteScopeParts(site, hosts))
      );
    },

    /**
     * @param {string} site
     * @param {string[]} hosts The addresses the select lists.
     * @returns {Element[]} The select's row, then the Add an address field.
     */
    _siteScopeParts(site, hosts) {
      const page = this._sitePage;
      const current = page.address ?? ALL;
      const select = htmlElement(document, "sval-select", {
        id: "sval-site-scope-select",
        className: "sval-site-scope-select",
        dataset: { svalKey: "site-scope" },
        attrs: { "aria-label": text("settings-sites-page-scope-label") },
      });
      select.options = [
        [ALL, text("settings-sites-page-scope-whole")],
        ...hosts.map(host => [host, host]),
        [ADD_HOST, text("settings-sites-page-scope-add-address")],
      ];
      select.value = current;
      select.addEventListener("change", () => {
        if (select.value === ADD_HOST) {
          select.value = current;
          this._openAddHost();
          return;
        }
        this._setSiteScope(select.value === ALL ? null : select.value);
      });

      const row = htmlElement(
        document,
        "div",
        { className: "sval-site-scope-row" },
        htmlElement(
          document,
          "span",
          {
            className: "sval-site-scope-label",
            attrs: { "aria-hidden": "true" },
          },
          text("settings-sites-page-scope-label")
        ),
        select,
        // An address that is a host with choices of its own; any other
        // address has the heading over the cards of choices to say whose
        // they are.
        page.scope && page.scope === page.address
          ? htmlElement(
              document,
              "span",
              { className: "sval-site-scope-hint" },
              lazy.followsWords(page.scope)
            )
          : null
      );
      return page.addingHost ? [row, this._siteAddHostRow(site)] : [row];
    },

    /**
     * The Add an address field: an address of the site, which the page then
     * shows.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteAddHostRow(site) {
      const close = () => {
        this._sitePage.addingHost = null;
        this._drawSiteScope();
        if (this._siteEls.scope.hidden) {
          this._siteEls.more.focus();
        } else {
          this._focusScopeSelect();
        }
      };
      const row = ui._addRow({
        id: "sval-site-add-host-input",
        key: "site-add-host",
        label: text("settings-sites-page-add-address-field", { site }),
        name: text("settings-sites-page-add-address-name"),
        placeholder: this._siteAddressExample(site),
        text: this._sitePage.addingHost.text,
        read: typed => {
          const { address, scope } = this._placeOf(site, typed);
          if (address && address === scope) {
            return {
              can: true,
              words: lazy.coversWords(scope),
            };
          }
          if (address) {
            return {
              can: true,
              words: scope
                ? text("settings-sites-page-add-address-covers-host", {
                    address,
                    host: scope,
                  })
                : text("settings-sites-page-add-address-covers-site", {
                    address,
                  }),
            };
          }
          if (!typed.trim()) {
            return {
              can: false,
              words: text("settings-sites-page-add-address-empty", { site }),
            };
          }
          return {
            can: false,
            error: text("settings-sites-page-add-address-invalid", { site }),
          };
        },
        onInput: typed => {
          this._sitePage.addingHost = { text: typed };
        },
        onAdd: typed => {
          const { address } = this._placeOf(site, typed);
          if (address) {
            this._setSiteScope(address);
          }
        },
        onCancel: close,
      });
      row.classList.add("sval-site-add-host");
      return row;
    },

    /**
     * @param {string} site
     * @returns {string} An address of the site to show in the empty Add an
     *   address field: a name under the site where the site can have one,
     *   and a port of the site otherwise, as for an IP address.
     */
    _siteAddressExample(site) {
      const under = `app.${site}`;
      return this._hostOf(site, under) === under
        ? under
        : `${site.includes(":") ? `[${site}]` : site}:8080`;
    },

    /**
     * The rule and heading that lead the cards covering more than the
     * address in view.
     *
     * @param {string} name The site, or the host, the cards after it cover.
     * @param {string} key The heading's `data-site-card`.
     * @returns {Element}
     */
    _siteWhole(name, key) {
      const { site } = this._sitePage;
      return htmlElement(
        document,
        "div",
        {
          className: "sval-site-whole",
          dataset: { siteCard: key },
        },
        htmlElement(
          document,
          "h2",
          { className: "sval-eyebrow sval-site-whole-title" },
          name === site
            ? text("settings-sites-page-whole-title")
            : text("settings-sites-page-host-title", { host: name })
        ),
        htmlElement(
          document,
          "p",
          { className: "sval-site-whole-note" },
          name === site
            ? text("settings-sites-page-whole-note", { site })
            : text("settings-sites-page-host-note", { host: name })
        )
      );
    },

    /**
     * The page's cards in order, by what each covers, narrowest first: the
     * address in view, the host its choices follow, then the whole site. A
     * heading leads each run of cards that covers more than the address.
     *
     * Permissions are the address's alone. At an address that is a host
     * with choices of its own, the cards of choices cover that same name
     * and stand with Permissions. At any other address, a port or the
     * site's own name, the cards of choices cover the host or the site, so
     * Permissions stands first and a heading names what the rest cover.
     *
     * @param {string} site
     * @returns {Element[]}
     */
    _siteCardsOf(site) {
      const { address, scope } = this._sitePage;
      const draw = names => names.map(name => this[name](site));
      const permissions = this._siteCardPermissions(site);
      const cards =
        address && address !== scope
          ? [
              permissions,
              this._siteWhole(scope ?? site, "choices"),
              ...draw(CHOICE_CARDS),
              scope ? this._siteWhole(site, "whole") : null,
              ...draw(WHOLE_CARDS),
            ]
          : [
              ...draw(CHOICE_CARDS),
              permissions,
              this._siteEls.scope.hidden
                ? null
                : this._siteWhole(site, "whole"),
              ...draw(WHOLE_CARDS),
            ];
      return cards.filter(Boolean);
    },

    /**
     * Hides the page, if it shows, and gives the pane its cards back.
     *
     * @returns {?string} The host the page showed, or its site.
     */
    _leaveSitePage() {
      const els = this._siteEls;
      const site = this._sitePage.scope ?? this._sitePage.site;
      if (!els || !site) {
        return null;
      }
      this._sitePage = {
        ...this._sitePage,
        site: null,
        address: null,
        scope: null,
        addingHost: null,
        removedStyle: null,
        held: null,
      };
      this._stopSiteDataWait();
      ui._showSubPage(els.page, false);
      if (isSiteHash(location.hash)) {
        history.replaceState(history.state, "", `#${CATEGORY}`);
      }
      document.l10n.setAttributes(
        document.querySelector("title"),
        "settings-page-title"
      );
      return site;
    },

    /**
     * Back: to the entry before when the page made one, whose `hashchange`
     * leaves the page; otherwise straight to the Sites card.
     */
    _backToSites() {
      window.SvalSettingsPage.back(CATEGORY);
    },

    /**
     * The Sites card as it was left, in view, with focus on the site's link
     * when the card still lists it.
     *
     * @param {?string} site The site the page showed.
     */
    _showSitesCard(site) {
      window.SvalSitesSettings._describeSites();
      document.getElementById("sval-sites").scrollIntoView();
      (
        (site &&
          window.SvalSitesSettings._els.sitesBody.querySelector(
            `[data-site="${CSS.escape(site)}"] .sval-sites-link`
          )) ||
        document.getElementById("sval-sites-search")
      )?.focus();
    },

    /**
     * Counts what the site holds, for the line saying it holds nothing, the
     * Forget card, and 8a's list while it shows. Until stored data is read,
     * a site holding nothing else is not yet known to hold nothing.
     *
     * @param {string} site
     */
    async _countSite(site) {
      this._siteCounting++;
      this._markSiteBusy();
      try {
        await this._countSiteNow(site);
      } finally {
        this._siteCounting--;
        this._markSiteBusy();
      }
    },

    /** @param {string} site */
    async _countSiteNow(site) {
      const ticket = ++this._siteCounts;
      const at = this._siteDataReads;
      let counts;
      try {
        counts = await lazy.SvalForgetSite.countsFor(site);
      } catch (err) {
        lazy.SvalLog.warn(
          `counting a site's holdings failed: ${lazy.SvalLog.errorName(err)}`
        );
        return;
      }
      if (ticket !== this._siteCounts || this._sitePage.site !== site) {
        return;
      }
      let held = lazy.SvalForgetSite.holdsAnything(counts);
      if (!held && counts.dataJars === null) {
        held = null;
      }
      const view = this._forgetAsked;
      if (view?.site === site) {
        view.counts = counts;
        view.at = at;
        view.redraw();
      }
      // Only what reads `held` is redrawn: a whole page's redraw would
      // close a select the person has open.
      if (held !== this._sitePage.held) {
        this._sitePage.held = held;
        this._drawSiteHead();
        this._redrawSiteCard("forget");
      }
    },

    /**
     * @returns {?object} The document's nodes, from the profile's panel, or
     *   null while no window has one started.
     */
    _siteNodes() {
      return profilePanel()?.nodes ?? null;
    },

    /**
     * Redraws one card of the page in place, keeping focus, or the whole
     * page when the card comes or goes.
     *
     * @param {string} name The card's `data-site-card`, after which its
     *   method is named.
     */
    _redrawSiteCard(name) {
      const site = this._sitePage.site;
      if (!site || !this._siteEls) {
        return;
      }
      const cards = this._siteEls.cards;
      const old = cards.querySelector(`[data-site-card="${name}"]`);
      const card =
        this[`_siteCard${name[0].toUpperCase()}${name.slice(1)}`](site);
      if (!old || !card) {
        if (old || card) {
          this._drawSitePage();
        }
        return;
      }
      ui._keepFocus(cards, () => old.replaceWith(card));
    },

    /**
     * Redraws the page, if it shows, keeping focus.
     *
     * @param {?(string|string[])} [next] As for `_keepFocus`.
     * @param {boolean} [take] As for `_keepFocus`.
     */
    _drawSitePage(next = null, take = false) {
      const site = this._sitePage.site;
      if (!site || !this._siteEls) {
        return;
      }
      this._drawSiteHead();
      this._drawSiteScope();
      const cards = this._siteEls.cards;
      ui._keepFocus(
        cards,
        () => cards.replaceChildren(...this._siteCardsOf(site)),
        next,
        take
      );
    },

    /**
     * The name wearing the site's icon, the line under it, and the private
     * note.
     */
    _drawSiteHead() {
      const page = this._sitePage;
      const els = this._siteEls;
      ui._setText(els.title, page.site);
      // The line is written only while it shows: a draw can come before the
      // page has its site, and a message can't be formatted without one.
      const nothing = page.held === false;
      ui._setText(
        els.nothing,
        nothing
          ? text("settings-sites-page-nothing-saved", { site: page.site })
          : ""
      );
      els.nothing.hidden = !nothing;
      els.note.hidden = !inPrivateWindow();
      els.alert.hidden = !page.failed;
      if (page.iconFor !== page.site) {
        page.iconFor = page.site;
        page.icon = null;
        this._findSiteIcon(page.site);
      }
      els.title.style.setProperty(
        "--sval-pane-icon",
        `url("${page.icon ?? lazy.iconURL("sites")}")`
      );
    },

    /**
     * Asks Places for the icon of the site's https origin, which falls back
     * to the root domain's icon (`nsIFaviconService.getFaviconForPage`).
     *
     * @param {string} site
     */
    async _findSiteIcon(site) {
      let favicon = null;
      try {
        favicon = await lazy.PlacesUtils.favicons.getFaviconForPage(
          Services.io.newURI(`https://${site}/`)
        );
      } catch (err) {
        lazy.SvalLog.warn(
          `a site's icon did not load: ${lazy.SvalLog.errorName(err)}`
        );
      }
      const page = this._sitePage;
      if (favicon && page.iconFor === site) {
        page.icon = favicon.dataURI.spec;
        this._drawSiteHead();
      }
    },

    /**
     * A card's or a row's name behind the icon the site menu and the toolbar
     * draw for the same thing.
     *
     * @param {string} icon A glyph of `settings.css`.
     * @param {string} name
     * @param {object} [options]
     * @param {boolean} [options.heading] Whether it is the card's heading.
     * @returns {Element}
     */
    _siteName(icon, name, { heading = false } = {}) {
      const words = htmlElement(document, "span", {}, name);
      return htmlElement(
        document,
        heading ? "h2" : "span",
        {
          className: `${heading ? "sval-site-card-title" : "sval-site-row-label"} sval-site-named`,
        },
        ui._glyph(icon, "sval-site-perm-icon"),
        words
      );
    },

    /**
     * One row: a label, the line under it, and its control.
     *
     * @param {string} key The row's name, for ids.
     * @param {string|Element} label
     * @param {string} sub
     * @param {Element} control
     * @returns {Element}
     */
    _sitePageRow(key, label, sub, control) {
      const labelId = `sval-site-${key}-label`;
      const subId = `sval-site-${key}-sub`;
      const words =
        typeof label === "string"
          ? htmlElement(
              document,
              "span",
              { className: "sval-site-row-label" },
              label
            )
          : label;
      words.id = labelId;
      if (control.localName === "sval-select") {
        if (!control.hasAttribute("aria-label")) {
          control.setAttribute("aria-labelledby", labelId);
        }
        if (sub) {
          control.setAttribute("aria-describedby", subId);
        }
      }
      return htmlElement(
        document,
        "sval-row",
        { className: "sval-site-row", dataset: { row: key } },
        htmlElement(
          document,
          "div",
          { className: "sval-site-row-words" },
          words,
          ...(sub
            ? [
                htmlElement(
                  document,
                  "span",
                  { className: "sval-site-row-sub", id: subId },
                  sub
                ),
              ]
            : [])
        ),
        control
      );
    },

    /**
     * A choice as plain text, for a private window, where it can't be
     * changed.
     *
     * @param {string} key
     * @param {string} words
     * @param {string} value The choice's value, "" for the default.
     * @returns {Element}
     */
    _sitePageValue(key, words, value) {
      return htmlElement(
        document,
        "span",
        {
          className: "sval-site-value",
          dataset: { svalKey: `site-${key}`, value },
        },
        words
      );
    },

    /**
     * @param {string} key
     * @param {Array<[string, string]>} choices
     * @param {string} value
     * @param {Function} onChange Given the chosen value.
     * @returns {Element}
     */
    _sitePageSelect(key, choices, value, onChange) {
      const select = htmlElement(document, "sval-select", {
        className: "sval-site-select",
        options: choices,
        value,
        dataset: { svalKey: `site-${key}` },
      });
      if (!value) {
        select.dataset.default = "";
      }
      select.addEventListener("change", () => onChange(select.value));
      return select;
    },

    /**
     * Protections, Video and audio, and fingerprinting exceptions: the
     * stored rule of the site or the host in view, or the private window's
     * own, written through the Sites card's setters. At a host's scope a
     * field it has not set shows what it inherits, marked as a default is.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardProtections(site) {
      const sp = lazy.SvalSiteProtections;
      const session = currentSiteSession();
      const view = this._sitePage;
      const name = view.scope ?? site;
      // The stored rules, as the Sites card reads them: `ruleFor` answers
      // from what Gecko was last given, which a pref observer can run ahead
      // of.
      const own = sp.rules(session).get(name) ?? {};
      const shown = field =>
        own[field] ??
        (view.scope ? sp.inheritedFor(name, field, session) : undefined);
      const rule = {
        protections: shown("protections"),
        media: shown("media"),
        exceptions: shown("exceptions"),
      };

      // Every protection on is what a site gets with no choice of its own,
      // so Default stands for it.
      const protections = this._sitePageSelect(
        "protections",
        [
          ["", text("settings-sites-page-choice-default")],
          ...window.SvalSitesSettings._siteProtectionChoices().filter(
            ([value]) => value !== "on"
          ),
        ],
        rule.protections === "on" ? "" : (rule.protections ?? ""),
        value => sp.setProtections(name, value || "on", session)
      );
      if (own.protections) {
        delete protections.dataset.default;
      } else {
        protections.dataset.default = "";
      }

      const media = this._sitePageSelect(
        "media",
        [
          ["", text("settings-sites-page-choice-default")],
          ...lazy.MEDIA_CHOICES,
        ],
        rule.media ?? "",
        value => sp.setMedia(name, value, session)
      );
      if (own.media) {
        delete media.dataset.default;
      } else {
        media.dataset.default = "";
      }
      const mediaRow = this._sitePageRow(
        "media",
        this._siteName("media", text("settings-sites-page-media")),
        text("settings-sites-page-media-default", {
          choice: sp.mediaDefault(),
        }),
        media
      );
      mediaRow.dataset.fallback = sp.mediaDefault();

      const card = htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "protections" },
          attrs: { "aria-labelledby": "sval-site-protections-label" },
        },
        this._sitePageRow(
          "protections",
          this._siteName("pr-shield", text("settings-sites-page-protections"), {
            heading: true,
          }),
          text("settings-sites-page-protections-description"),
          protections
        ),
        mediaRow,
        ...this._siteExceptions(name, rule, !own.exceptions)
      );
      return card;
    },

    /**
     * The fingerprinting exceptions: a heading row, then a switch for each,
     * which can't be changed while fingerprinting protection is off for
     * the site, in a private window, or where the store can't write the
     * site's; the heading row's line says which.
     *
     * @param {string} site The site or host in view.
     * @param {object} rule
     * @param {boolean} inherited Whether the exceptions are not its own.
     * @returns {Element[]}
     */
    _siteExceptions(site, rule, inherited) {
      const sp = lazy.SvalSiteProtections;
      const off =
        rule.protections === "off" || rule.protections === "fingerprinting";
      let why = "";
      let sub = text("settings-sites-page-exceptions-description");
      if (off) {
        why = "protection-off";
        sub = text("settings-sites-page-exceptions-protection-off");
      } else if (inPrivateWindow()) {
        why = "private";
        sub = text("settings-sites-page-exceptions-private");
      } else if (!sp.canWriteFor(site)) {
        why = "unwritable";
        sub = sp.UNWRITABLE_NOTE;
      }
      const ids = rule.exceptions ?? [];
      const head = htmlElement(
        document,
        "div",
        {
          className: "sval-site-exceptions-head",
          id: "sval-site-exceptions",
          dataset: { why },
        },
        this._siteName(
          "pr-fingerprint",
          text("settings-sites-page-exceptions")
        ),
        htmlElement(document, "span", { className: "sval-site-row-sub" }, sub)
      );
      return [
        head,
        ...lazy.SvalFingerprinting.SITE_EXCEPTIONS.map(exception => {
          const row = this._siteSwitchRow({
            key: `exception-${exception.id}`,
            svalKey: `exception:${site}:${exception.id}`,
            label: exception.label,
            sub: exception.note,
            on: ids.includes(exception.id),
            inherited,
            disabled: !!why,
            onChange: on => {
              const chosen = new Set(sp.exceptionsFor(site));
              if (on) {
                chosen.add(exception.id);
              } else {
                chosen.delete(exception.id);
              }
              sp.setExceptions(site, [...chosen]);
            },
          });
          row.querySelector("sval-switch").dataset.exception = exception.id;
          return row;
        }),
      ];
    },

    /**
     * A choice that is on or off for the site or the host in view: a
     * switch at the row's end, which a private window shows and can't
     * change. A host's row whose choice comes from its site is marked as a
     * default is (`data-default`).
     *
     * @param {object} row
     * @param {string} row.key The row's name, for ids.
     * @param {string} [row.svalKey] The switch's `data-sval-key`, which
     *   finds it again after a redraw (`_keepFocus`).
     * @param {string|Element} row.label
     * @param {string} [row.sub]
     * @param {boolean} row.on
     * @param {boolean} [row.inherited]
     * @param {boolean} [row.disabled]
     * @param {function(boolean): void} row.onChange
     * @returns {Element}
     */
    _siteSwitchRow({
      key,
      svalKey = `site-${key}`,
      label,
      sub = "",
      on,
      inherited = false,
      disabled = false,
      onChange,
    }) {
      const input = htmlElement(document, "sval-switch", {
        checked: on,
        disabled: disabled || inPrivateWindow(),
        dataset: { svalKey },
      });
      input.setAttribute("aria-labelledby", `sval-site-${key}-label`);
      if (sub) {
        input.setAttribute("aria-describedby", `sval-site-${key}-sub`);
      }
      input.addEventListener("change", () => onChange(input.checked));
      const row = this._sitePageRow(key, label, sub, input);
      if (inherited) {
        row.dataset.default = "";
      }
      return row;
    },

    /**
     * JavaScript, the rule the JavaScript button and the site menu's switch
     * write, for the site or the host in view. A host without a rule shows
     * what it inherits, marked as a default is. Plain text in a private
     * window.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardJavascript(site) {
      const js = lazy.SvalJavascript;
      const scope = this._sitePage.scope;
      const name = scope ?? site;
      const own = js.rules().get(name);
      let value = own ?? "";
      if (scope && !own) {
        value = js.inheritedFor(name) ? "allow" : "block";
      }
      const control = inPrivateWindow()
        ? this._sitePageValue(
            "javascript",
            new Map(javascriptChoices()).get(value),
            value
          )
        : this._sitePageSelect(
            "javascript",
            javascriptChoices(),
            value,
            chosen => {
              if (chosen) {
                js.setEnabled(name, chosen === "allow");
              } else {
                js.removeRule(name);
              }
            }
          );
      if (!own) {
        control.dataset.default = "";
      }
      const byDefault = js.defaultEnabled()
        ? text("settings-sites-page-javascript-default-allowed")
        : text("settings-sites-page-javascript-default-blocked");
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "javascript" },
          attrs: { "aria-labelledby": "sval-site-javascript-label" },
        },
        this._sitePageRow(
          "javascript",
          this._siteName("javascript", text("settings-sites-page-javascript"), {
            heading: true,
          }),
          scope ? "" : byDefault,
          control
        )
      );
    },

    /**
     * Keep links in this tab, the rule the site menu's switch writes, for the
     * site or the host in view. A host without a rule shows what it
     * inherits, marked as a default is.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardKeepLinks(site) {
      const store = lazy.SvalKeepLinks;
      const scope = this._sitePage.scope;
      const name = scope ?? site;
      const own = store.ruleFor(name);
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "keepLinks" },
          attrs: { "aria-labelledby": "sval-site-keep-links-label" },
        },
        this._siteSwitchRow({
          key: "keep-links",
          label: this._siteName(
            "external-link",
            text("settings-sites-page-keep-links"),
            {
              heading: true,
            }
          ),
          sub: text("settings-sites-page-keep-links-description", {
            site: name,
          }),
          on: own === undefined ? store.inheritedFor(name) : own === "on",
          inherited: !!scope && own === undefined,
          onChange: on => store.setOn(name, on),
        })
      );
    },

    /**
     * Identify as Chrome, the rule the site menu's switch writes, for the
     * site or the host in view. A host without a rule shows what it
     * inherits, marked as a default is.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardIdentifyAsChrome(site) {
      const store = lazy.SvalIdentifyAsChrome;
      const scope = this._sitePage.scope;
      const name = scope ?? site;
      const own = store.ruleFor(name);
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "identifyAsChrome" },
          attrs: { "aria-labelledby": "sval-site-identify-as-chrome-label" },
        },
        this._siteSwitchRow({
          key: "identify-as-chrome",
          label: this._siteName(
            "globe",
            text("settings-sites-page-identify-as-chrome"),
            {
              heading: true,
            }
          ),
          sub: text("settings-sites-page-identify-as-chrome-description"),
          on: store.onFor(name),
          inherited: !!scope && own === undefined,
          onChange: on => {
            store.setOn(name, on);
            store.reloadSite(name);
          },
        })
      );
    },

    /**
     * Permissions. At an address, a row for every permission the address
     * can hold, written to that address alone through `SitePermissions`. At
     * the whole site, only the permissions its addresses hold, under the
     * address each is saved for, since no one address stands for the site.
     * Plain text in a private window.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardPermissions(site) {
      const { address } = this._sitePage;
      const parts = address
        ? lazy.permissionsAt(address).map(row => this._sitePermissionRow(row))
        : this._sitePermissionGroups(site);
      return htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "permissions" },
          attrs: { "aria-labelledby": "sval-site-permissions-label" },
        },
        this._siteCardHead(
          "permissions",
          text("settings-sites-page-permissions"),
          text("settings-sites-page-permissions-description")
        ),
        ...parts
      );
    },

    /**
     * @param {string} site
     * @returns {Element[]} Each address holding a permission, as a heading
     *   that shows the address and the rows of what it holds, or a line
     *   saying no address holds any.
     */
    _sitePermissionGroups(site) {
      const groups = lazy.savedPermissions(site);
      const parts = groups.flatMap(({ address, rows }) => {
        const link = htmlElement(
          document,
          "sval-link",
          {
            look: "plain",
            href: `#${CATEGORY}-${subcategoryOf(site, { scope: address })}`,
            dataset: { svalKey: `site-address:${address}` },
          },
          address
        );
        link.addEventListener("click", event => {
          event.preventDefault();
          this._setSiteScope(address);
          this._focusScopeSelect();
        });
        return [
          htmlElement(
            document,
            "h3",
            { className: "sval-site-address-head" },
            link
          ),
          ...rows.map(row => this._sitePermissionRow(row, { named: true })),
        ];
      });
      if (!groups.length) {
        parts.push(
          htmlElement(
            document,
            "p",
            {
              className: "sval-site-perm-none",
              dataset: { svalKey: "site-perm-none" },
            },
            text("settings-sites-page-permissions-none", { site })
          )
        );
      }
      return parts;
    },

    /**
     * A card's heading, with the line under it.
     *
     * @param {string} key
     * @param {string} title
     * @param {string} [sub]
     * @param {string} [icon] A glyph of `settings.css`, drawn before the
     *   title.
     * @returns {Element}
     */
    _siteCardHead(key, title, sub = "", icon = "") {
      const heading = icon
        ? this._siteName(icon, title, { heading: true })
        : htmlElement(
            document,
            "h2",
            { className: "sval-site-card-title" },
            title
          );
      heading.id = `sval-site-${key}-label`;
      return htmlElement(
        document,
        "div",
        { className: "sval-site-card-head" },
        heading,
        ...(sub
          ? [
              htmlElement(
                document,
                "span",
                { className: "sval-site-row-sub" },
                sub
              ),
            ]
          : [])
      );
    },

    /**
     * One permission at one address. Default is the address holding no
     * choice of the user's: the default for every site, or the defaults
     * file's grant for the address, which removing the user's choice
     * restores (`PermissionManager::AddInternal`). A choice equal to the
     * default for every site is kept only for cookies
     * (`SitePermissions.setForPrincipal`), so any other reads Default.
     *
     * @param {object} row From `permissionsAt` or `savedPermissions`.
     * @param {object} [options]
     * @param {boolean} [options.named] Whether the row stands among other
     *   addresses' rows, so its control's name says which address it is for.
     * @returns {Element}
     */
    _sitePermissionRow(row, { named = false } = {}) {
      const SP = lazy.SitePermissions;
      const cookie = row.id === "cookie";
      const label = lazy.permissionLabel(row.id);
      const key = ["perm", row.address, row.id, row.scheme]
        .filter(Boolean)
        .join(":");
      const name = this._permissionName(label, row, named);

      const words = cookie
        ? new Map([
            [SP.ALLOW, text("settings-sites-page-cookie-allow")],
            [
              SP.ALLOW_COOKIES_FOR_SESSION,
              lazy.permissionWords().get(SP.ALLOW_COOKIES_FOR_SESSION),
            ],
            [SP.BLOCK, text("settings-sites-page-cookie-block")],
          ])
        : lazy.permissionWords();
      const byDefault = row.isDefault ? row.state : SP.getDefault(row.id);
      const choices = [
        [
          "",
          text("settings-sites-page-permission-default", {
            state: words.get(byDefault) ?? words.get(SP.UNKNOWN),
          }),
        ],
        ...SP.getAvailableStates(row.id)
          .filter(state => state !== SP.UNKNOWN && words.has(state))
          .map(state => [String(state), words.get(state)]),
      ];
      let value = row.held ? String(row.state) : "";
      if (!choices.some(([choice]) => choice === value)) {
        value = "";
      }

      let control;
      if (inPrivateWindow()) {
        control = this._sitePageValue(key, new Map(choices).get(value), value);
      } else {
        control = this._sitePageSelect(key, choices, value, chosen => {
          if (chosen) {
            lazy.setPermission(row, Number(chosen));
          } else {
            lazy.clearPermission(row);
          }
        });
      }

      const shown = htmlElement(
        document,
        "span",
        { className: "sval-site-row-label sval-site-perm-name" },
        ui._glyph(
          lazy.PERMISSION_ICONS[row.id] ??
            (cookie ? "sc-cookie" : "sc-storage"),
          "sval-site-perm-icon"
        ),
        label
      );
      // The address's http and https origins hold different answers, so
      // each row says which of the two it is.
      if (row.scheme) {
        shown.append(
          htmlElement(
            document,
            "span",
            { className: "sval-site-host" },
            row.scheme
          )
        );
      }
      let sub = "";
      if (row.isDefault) {
        sub = text("settings-sites-page-permission-granted-by-default");
      } else if (cookie) {
        sub = text("settings-sites-page-permission-cookie-exception");
      }
      if (control.localName === "sval-select") {
        control.setAttribute("aria-label", name);
      }
      const line = this._sitePageRow(key, shown, sub, control);
      line.dataset.byDefault = String(byDefault);
      return line;
    },

    /**
     * Every extension that can reach the site, with its switch for the site
     * (`SvalExtensionSites`), or null where none can. A switch is saved, so
     * a private window can't change it.
     *
     * @param {string} site
     * @returns {?Element}
     */
    _siteCardExtensions(site) {
      const scope = this._sitePage.scope;
      const name = scope ?? site;
      const uri = Services.io.newURI(`https://${name}/`);
      const policies = WebExtensionPolicy.getActiveExtensions()
        .filter(
          // The extensions Settings › Extensions lists: not hidden.
          policy =>
            policy.extension?.type === "extension" &&
            !policy.extension.isHidden &&
            !lazy.OriginControls._getStateInternal(policy, { uri }).noAccess
        )
        .sort((a, b) => a.name.localeCompare(b.name));
      if (!policies.length) {
        return null;
      }
      const card = htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "extensions" },
          attrs: { "aria-labelledby": "sval-site-extensions-label" },
        },
        this._siteCardHead(
          "extensions",
          text("settings-sites-page-extensions"),
          "",
          "puzzle"
        )
      );
      policies.forEach((policy, at) => {
        const row = this._siteSwitchRow({
          key: `extension-${at}`,
          svalKey: `site-extension:${policy.id}`,
          label: policy.name,
          on: !lazy.SvalExtensionSites.isOff(policy.id, name),
          inherited:
            !!scope &&
            lazy.SvalExtensionSites.ruleFor(policy.id, name) === undefined,
          onChange: on =>
            lazy.SvalExtensionSites.setOff(policy.id, name, !on)
              .then(() => lazy.SvalExtensionSites.reloadSite(name))
              .catch(err =>
                lazy.SvalLog.warn(
                  `an extension's site switch did not apply: ${lazy.SvalLog.errorName(err)}`
                )
              ),
        });
        row.dataset.extensionId = policy.id;
        card.append(row);
      });
      return card;
    },

    /**
     * Removed elements: every line of My filters saved for the site or the
     * host in view, newest first, as the Sites card lists them. At a host's
     * scope a line under it says how many of the site's own apply there too.
     * A line names a host and has no way to name a port, so at a port the
     * card lists its host's lines and says they cover every port.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardHidden(site) {
      const named = this._sitePage.scope;
      const bare = named ? lazy.hostOfName(named) : site;
      const scope = bare === site ? null : bare;
      const filters = lazy.SvalBlocking.myFilters;
      const lines = lazy.linesForScope(filters, scope ?? site);
      const inherited = scope ? lazy.linesForScope(filters, site).length : 0;
      const foot = inherited
        ? [
            htmlElement(
              document,
              "p",
              { className: "sval-site-hidden-foot" },
              text("settings-sites-page-hidden-inherited", {
                host: scope,
                count: inherited,
              })
            ),
          ]
        : [];
      const card = htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "hidden" },
          attrs: { "aria-labelledby": "sval-site-hidden-label" },
        },
        this._siteCardHead(
          "hidden",
          text("settings-sites-page-hidden"),
          named && named !== bare
            ? text("settings-sites-page-hidden-every-port", { host: bare })
            : "",
          "eraser"
        )
      );
      if (!lines.length) {
        card.append(
          ui._emptyState(
            text("settings-sites-page-hidden-empty-title"),
            text("settings-sites-page-hidden-empty-body")
          ),
          ...foot
        );
        return card;
      }
      const list = htmlElement(document, "sval-list", {
        className: "sval-site-hidden-list",
        attrs: { "aria-labelledby": "sval-site-hidden-label" },
      });
      lines.forEach((entry, at) =>
        list.append(
          window.SvalSitesSettings._hiddenRow(site, entry, at, () =>
            window.SvalSitesSettings._showAgain(site, entry, at, next => {
              this._drawSitePage(next, true);
              if (!this._siteEls.cards.contains(document.activeElement)) {
                this._siteEls.title.focus({ preventScroll: true });
              }
            })
          )
        )
      );
      card.append(list, ...foot);
      if (!inPrivateWindow()) {
        card.append(
          window.SvalSitesSettings._hiddenOpenLink(() => {
            this._leaveSitePage();
            window.SvalSitesSettings._openMyFilters(lines[0].line);
          })
        );
      }
      return card;
    },

    /**
     * Reads the pages of `site` with Markup Notes, then redraws their card.
     *
     * @param {string} site
     */
    async _readSiteMarkup(site) {
      let pages = [];
      try {
        const store = lazy.SvalMarkupStore.instance;
        pages = store ? await store.pagesOn(site) : [];
      } catch (err) {
        lazy.SvalLog.warn(
          `reading a site's Markup Notes failed: ${lazy.SvalLog.errorName(err)}`
        );
      }
      if (this._sitePage.site !== site) {
        return;
      }
      this._sitePage.markup = pages;
      this._redrawSiteCard("markup");
    },

    /**
     * Markup Notes: each page of the site with notes, how many, a way to
     * open it, and Clear Markup Notes for the site. Absent in a private window,
     * which takes no notes.
     *
     * @param {string} site
     * @returns {?Element}
     */
    _siteCardMarkup(site) {
      if (inPrivateWindow()) {
        return null;
      }
      const pages = this._sitePage.markup ?? [];
      const card = htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "markup" },
          attrs: { "aria-labelledby": "sval-site-markup-label" },
        },
        this._siteCardHead(
          "markup",
          text("settings-sites-page-markup"),
          "",
          "markup"
        )
      );
      if (!pages.length) {
        card.append(
          ui._emptyState(
            text("settings-sites-page-markup-empty-title"),
            text("settings-sites-page-markup-empty-body")
          )
        );
        return card;
      }
      const list = htmlElement(document, "sval-list", {
        className: "sval-site-markup-list",
        attrs: { "aria-labelledby": "sval-site-markup-label" },
      });
      for (const { page, notes } of pages) {
        const open = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            dataset: { svalKey: `markup-open:${page}` },
            attrs: {
              "aria-label": text("settings-sites-page-markup-open-label", {
                page,
              }),
            },
          },
          text("settings-sites-page-markup-open")
        );
        open.addEventListener("click", () =>
          window.browsingContext.topChromeWindow?.openTrustedLinkIn(page, "tab")
        );
        list.append(
          htmlElement(
            document,
            "sval-row",
            { className: "sval-site-markup-row" },
            htmlElement(
              document,
              "span",
              { className: "sval-sites-hidden-words-col" },
              htmlElement(
                document,
                "span",
                { className: "sval-site-markup-page", title: page },
                page.replace(/^https?:\/\//, "")
              ),
              htmlElement(
                document,
                "span",
                { className: "sval-note sval-sites-hidden-sub" },
                text("settings-sites-page-markup-notes", { count: notes })
              )
            ),
            open
          )
        );
      }
      const all = htmlElement(
        document,
        "sval-button",
        {
          type: "quiet",
          size: "small",
          className: "sval-site-markup-clear",
          dataset: { svalKey: "markup-clear" },
        },
        text("settings-sites-page-markup-clear")
      );
      all.addEventListener("click", () => this._askDeleteMarkup(site));
      card.append(
        list,
        htmlElement(
          document,
          "div",
          { className: "sval-site-markup-foot" },
          all
        )
      );
      return card;
    },

    /**
     * Asks, then deletes every note on every page of `site`.
     *
     * @param {string} site
     */
    async _askDeleteMarkup(site) {
      const total = (this._sitePage.markup ?? []).reduce(
        (sum, row) => sum + row.notes,
        0
      );
      const { answer } = window.SvalBlockingSettings._ask({
        title: text("settings-sites-page-markup-clear-title", { site }),
        body: text("settings-sites-page-markup-clear-body", { count: total }),
        ok: text("settings-sites-page-markup-clear-confirm"),
        tone: "danger",
        icon: "trash",
        state: "markup-clear",
      });
      if (!(await answer).ok) {
        return;
      }
      try {
        await lazy.SvalMarkupStore.instance.removeOn(site);
      } catch (err) {
        lazy.SvalLog.warn(
          `deleting a site's Markup Notes failed: ${lazy.SvalLog.errorName(err)}`
        );
      }
    },

    /**
     * Colorshift: what the style saved for the site or the host in view
     * changes, in the site menu's words, and Remove. A host with none of its
     * own shows the one it takes from a wider name. A style removed here can
     * be put back until the page shows another name. The card's
     * `data-style` says which of these it shows.
     *
     * @param {string} site
     * @returns {?Element} null in a private window.
     */
    _siteCardStyle(site) {
      if (inPrivateWindow()) {
        return null;
      }
      const name = this._sitePage.scope ?? site;
      const applied = lazy.styleFor(name);
      const own = applied?.scope === name ? applied.values : null;
      const removed = this._sitePage.removedStyle;
      const section = (state, ...children) =>
        htmlElement(
          document,
          "section",
          {
            className: "sval-card sval-site-card",
            dataset: { siteCard: "style", style: state },
            attrs: { "aria-labelledby": "sval-site-style-label" },
          },
          ...children
        );
      const row = (state, sub, label, act) => {
        const button = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            dataset: { svalKey: "site-style-action" },
          },
          label
        );
        button.addEventListener("click", act);
        return section(
          state,
          this._sitePageRow(
            "style",
            this._siteName("palette", text("settings-sites-page-style"), {
              heading: true,
            }),
            sub,
            button
          )
        );
      };
      if (own) {
        return row(
          "own",
          lazy.describeStyle(own),
          text("settings-sites-page-style-remove"),
          () => {
            // Before the write, whose observer redraws this card.
            this._sitePage.removedStyle = { name, values: own };
            lazy.removeStyles([name]);
          }
        );
      }
      if (removed?.name === name) {
        return row(
          "removed",
          text("settings-sites-page-style-removed"),
          text("settings-sites-page-style-undo"),
          () => {
            this._sitePage.removedStyle = null;
            lazy.setStyle(name, removed.values);
          }
        );
      }
      if (applied) {
        return section(
          "inherited",
          this._siteCardHead(
            "style",
            text("settings-sites-page-style"),
            applied.scope === site
              ? text("settings-sites-page-style-inherited-site", {
                  style: lazy.describeStyle(applied.values),
                })
              : text("settings-sites-page-style-inherited-host", {
                  style: lazy.describeStyle(applied.values),
                  host: applied.scope,
                }),
            "palette"
          )
        );
      }
      return section(
        "none",
        this._siteCardHead(
          "style",
          text("settings-sites-page-style"),
          "",
          "palette"
        ),
        ui._emptyState(
          text("settings-sites-page-style-empty-title"),
          text("settings-sites-page-style-empty-body")
        )
      );
    },

    /**
     * Reads stored data again, and, while no read has answered yet, starts
     * the timer after which the card says the read is slow. Until it ends,
     * the page draws the last answer, and 8a waits for this one.
     */
    _readSiteData() {
      const data = lazy.SvalSiteData;
      this._siteDataReading++;
      this._markSiteBusy();
      // A read rejects only once Gecko can make no quota manager actor
      // (`QuotaManagerService::EnsureBackgroundActor`), as it shuts down, so
      // the page keeps its last answer.
      data
        .update()
        .catch(err =>
          lazy.SvalLog.warn(
            `reading stored site data failed: ${lazy.SvalLog.errorName(err)}`
          )
        )
        .then(() => this._siteDataRead());
      if (data.ready || this._siteDataTimer !== null) {
        return;
      }
      this._sitePage.slow = false;
      this._siteDataTimer = setTimeout(() => {
        this._siteDataTimer = null;
        this._sitePage.slow = true;
        this._redrawSiteCard("data");
      }, this._siteDataSlowMs);
    },

    /**
     * Ends a read `_readSiteData` began. 8a counts again, since it waits for
     * the read; the read has redrawn the rest already, through
     * `SvalSiteData.TOPIC`.
     */
    _siteDataRead() {
      this._siteDataReading--;
      this._siteDataReads++;
      const site = this._sitePage.site;
      if (site && this._forgetAsked?.site === site) {
        this._countSite(site);
      }
      this._markSiteBusy();
    },

    /** Stops the slow-read timer, if it runs. */
    _stopSiteDataWait() {
      clearTimeout(this._siteDataTimer);
      this._siteDataTimer = null;
    },

    /**
     * Site data: the site's total, a row per jar holding the site's data,
     * as `SvalSiteData.jarsFor` lists them, each cleared on its own, and
     * Clear everywhere under them. Read-only in a private window.
     *
     * @param {string} site
     * @returns {Element}
     */
    _siteCardData(site) {
      const data = lazy.SvalSiteData;
      const ready = data.ready;
      const rows = ready ? data.jarsFor(site, this._siteNodes()) : [];
      const total = rows.reduce((sum, row) => sum + row.usage, 0);
      const live = !inPrivateWindow();

      const head = htmlElement(
        document,
        "div",
        { className: "sval-site-data-head" },
        this._siteCardHead(
          "data",
          text("settings-sites-page-data"),
          total ? sizeOf(total) : "",
          "sc-cookie"
        )
      );
      let everywhere = null;
      if (live && (!ready || rows.length)) {
        everywhere = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            className: "sval-site-data-everywhere",
            dataset: { svalKey: "site-data-everywhere" },
          },
          text("settings-sites-page-data-clear-everywhere")
        );
        if (!ready) {
          everywhere.setAttribute("aria-disabled", "true");
        }
        everywhere.addEventListener("click", () => {
          if (lazy.SvalSiteData.ready) {
            this._askClearEverywhere(site);
          }
        });
      }

      const card = htmlElement(
        document,
        "section",
        {
          className: "sval-card sval-site-card",
          dataset: { siteCard: "data" },
          attrs: { "aria-labelledby": "sval-site-data-label" },
        },
        head
      );
      if (!ready) {
        card.setAttribute("aria-busy", "true");
        card.append(
          htmlElement(
            document,
            "p",
            {
              className: "sval-site-data-status",
              dataset: { state: this._sitePage.slow ? "slow" : "reading" },
              attrs: { role: "status" },
            },
            htmlElement(document, "span", {
              className: "sval-site-spinner",
              attrs: { "aria-hidden": "true" },
            }),
            this._sitePage.slow
              ? text("settings-sites-page-data-reading-slow")
              : text("settings-sites-page-data-reading")
          ),
          ...Array.from({ length: 3 }, () =>
            htmlElement(document, "div", {
              className: "sval-site-skeleton",
              attrs: { "aria-hidden": "true" },
            })
          )
        );
      } else if (!rows.length) {
        card.append(
          ui._emptyState(
            text("settings-sites-page-data-empty-title"),
            text("settings-sites-page-data-empty-body")
          )
        );
      } else {
        rows.forEach((row, at) =>
          card.append(this._siteDataRow(site, row, rows, at))
        );
      }
      if (everywhere) {
        card.append(
          htmlElement(
            document,
            "div",
            { className: "sval-site-data-foot" },
            everywhere
          )
        );
      }

      return card;
    },

    /**
     * @param {object} row From `jarsFor`.
     * @returns {string} The row's key, the same across reads.
     */
    _siteDataKey(row) {
      return row.kind === "isolated" ? `isolated:${row.workspaceId}` : row.kind;
    },

    /**
     * @param {object} row From `jarsFor`.
     * @returns {string} Where the row's data is, for 8c's sentence.
     */
    _siteDataPlace(row) {
      if (row.kind === "shared") {
        return text("settings-sites-page-data-place-shared");
      }
      return row.kind === "isolated"
        ? row.name || untitledText()
        : text("settings-sites-page-data-place-removed");
    },

    /**
     * One jar's row: where the data is, its size, and Clear, or the reason
     * its last clear failed and Try again.
     *
     * @param {string} site
     * @param {object} row From `jarsFor`.
     * @param {object[]} rows Every row, for where focus goes after a clear.
     * @param {number} at The row's place in `rows`.
     * @returns {Element}
     */
    _siteDataRow(site, row, rows, at) {
      const key = this._siteDataKey(row);
      const clearKey = k => `site-data-clear:${k}`;
      const failed = row.userContextIds.some(id =>
        this._sitePage.failedJars.has(id)
      );

      let name;
      let label;
      let sub = "";
      if (row.kind === "shared") {
        name = text("settings-sites-page-data-shared");
        label = name;
      } else if (row.kind === "isolated") {
        name = row.name || untitledText();
        label = htmlElement(
          document,
          "span",
          { className: "sval-site-row-label sval-site-data-name" },
          name,
          htmlElement(
            document,
            "span",
            { className: "sval-iso-pill" },
            text("settings-sites-page-data-isolated")
          )
        );
      } else {
        name = text("settings-sites-page-data-removed");
        label = name;
        sub = text("settings-sites-page-data-removed-description");
      }
      if (failed) {
        sub = htmlElement(
          document,
          "span",
          { className: "sval-site-data-failed" },
          ui._glyph("sc-alert"),
          notClearedText()
        );
      }

      const control = htmlElement(
        document,
        "div",
        { className: "sval-site-data-controls" },
        htmlElement(
          document,
          "span",
          {
            className: "sval-site-data-size",
            dataset: { usage: String(row.usage) },
          },
          // A jar with cookies and no stored data has no size to show.
          row.usage
            ? sizeOf(row.usage)
            : text("settings-sites-page-data-cookies-only")
        )
      );
      if (!inPrivateWindow()) {
        const clear = htmlElement(
          document,
          "sval-button",
          {
            size: "small",
            className: "sval-site-data-clear",
            dataset: { svalKey: clearKey(key) },
            attrs: {
              "aria-label": failed
                ? text("settings-sites-page-data-clear-again-label", { name })
                : text("settings-sites-page-data-clear-label", { name }),
            },
          },
          failed
            ? text("settings-sites-page-data-clear-again")
            : text("settings-sites-page-data-clear")
        );
        // Focus goes to the row taking this one's place, the one before it,
        // or Clear everywhere.
        const next = [
          ...[rows[at + 1], rows[at - 1]]
            .filter(Boolean)
            .map(other => clearKey(this._siteDataKey(other))),
          "site-data-everywhere",
        ];
        clear.addEventListener("click", () =>
          this._clearSiteJar(site, row, clearKey(key), next)
        );
        control.append(clear);
      }

      const line = this._sitePageRow(`data-${key}`, label, sub, control);
      line.classList.add("sval-site-data-row");
      line.dataset.jar = row.kind;
      line.dataset.failed = String(failed);
      return line;
    },

    /**
     * Clears one row's jars for the site. A jar that did not clear keeps
     * its row, which says so.
     *
     * @param {string} site
     * @param {object} row From `jarsFor`.
     * @param {string} own The row's button's key.
     * @param {string[]} next Where focus goes once the row is gone.
     */
    async _clearSiteJar(site, row, own, next) {
      const running = `${site} ${own}`;
      if (this._siteDataClearing.has(running)) {
        return;
      }
      this._siteDataClearing.add(running);
      let failed;
      try {
        ({ failed } = await lazy.SvalSiteData.clearJars(
          site,
          row.userContextIds
        ));
      } catch (err) {
        lazy.SvalLog.warn(
          `clearing a site's jar failed: ${lazy.SvalLog.errorName(err)}`
        );
        failed = row.userContextIds;
      } finally {
        this._siteDataClearing.delete(running);
      }
      if (this._sitePage.site !== site) {
        return;
      }
      const marks = this._sitePage.failedJars;
      for (const id of row.userContextIds) {
        marks.delete(id);
      }
      for (const id of failed) {
        marks.add(id);
      }
      this._afterSiteDataClear(failed.length ? [own, ...next] : next);
    },

    /**
     * Redraws after a clear, with focus on `next`, or on the page's name
     * when the card has nothing left to take it.
     *
     * @param {string[]} next
     */
    _afterSiteDataClear(next) {
      this._drawSitePage(next, true);
      if (!this._siteEls.cards.contains(document.activeElement)) {
        this._siteEls.title.focus({ preventScroll: true });
      }
    },

    /**
     * Asks 8c, the confirm for clearing the site's data in every jar, and
     * clears it on a yes. When part of it fails, the rows still holding
     * data after the read say so.
     *
     * @param {string} site
     */
    async _askClearEverywhere(site) {
      const rows = lazy.SvalSiteData.jarsFor(site, this._siteNodes());
      const total = rows.reduce((sum, row) => sum + row.usage, 0);
      // Past three places the card above lists them, so the sentence names
      // none.
      const places =
        rows.length && rows.length <= 3
          ? listed(rows.map(row => this._siteDataPlace(row)))
          : "";
      const size = total ? sizeOf(total) : "";
      let body = text("settings-sites-page-clear-everywhere-body-nothing", {
        site,
      });
      if (size && places) {
        body = text("settings-sites-page-clear-everywhere-body-size-places", {
          site,
          size,
          places,
        });
      } else if (size) {
        body = text("settings-sites-page-clear-everywhere-body-size", {
          site,
          size,
        });
      } else if (places) {
        body = text("settings-sites-page-clear-everywhere-body-places", {
          site,
          places,
        });
      } else if (rows.length) {
        body = text("settings-sites-page-clear-everywhere-body", { site });
      }
      const { answer } = window.SvalBlockingSettings._ask({
        title: text("settings-sites-page-clear-everywhere-title", { site }),
        body,
        ok: text("settings-sites-page-clear-everywhere-confirm"),
        tone: "danger",
        icon: "cookie",
        state: "clear-everywhere",
      });
      if (!(await answer).ok) {
        return;
      }
      let failed;
      try {
        ({ failed } = await lazy.SvalSiteData.clearEverywhere(site));
      } catch (err) {
        lazy.SvalLog.warn(
          `clearing a site everywhere failed: ${lazy.SvalLog.errorName(err)}`
        );
        failed = true;
      }
      if (this._sitePage.site !== site) {
        return;
      }
      const marks = this._sitePage.failedJars;
      marks.clear();
      if (failed) {
        for (const row of lazy.SvalSiteData.jarsFor(site, this._siteNodes())) {
          for (const id of row.userContextIds) {
            marks.add(id);
          }
        }
      }
      this._afterSiteDataClear(["site-data-everywhere"]);
    },

    /**
     * Forget this site: what it does, and Forget…, which opens 8a. Dimmed
     * when the site holds nothing; absent in a private window, whose state
     * Forget never touches.
     *
     * @param {string} site
     * @returns {?Element}
     */
    _siteCardForget(site) {
      if (inPrivateWindow()) {
        return null;
      }
      const none = this._sitePage.held === false;
      const button = htmlElement(
        document,
        "sval-button",
        {
          className: "sval-site-forget",
          disabled: none,
          dataset: { svalKey: "site-forget" },
        },
        ui._glyph("trash-2"),
        text("settings-sites-page-forget-button")
      );
      // A Forget still running would drop the next one.
      if (this._siteForgetting) {
        button.setAttribute("aria-disabled", "true");
      }
      button.addEventListener("click", () => {
        if (!this._siteForgetting) {
          this._askForgetSite(site);
        }
      });
      return htmlElement(
        document,
        "section",
        {
          className: `sval-card sval-site-card${none ? " sval-site-forget-none" : ""}`,
          dataset: { siteCard: "forget" },
          attrs: { "aria-labelledby": "sval-site-forget-label" },
        },
        this._sitePageRow(
          "forget",
          htmlElement(
            document,
            "h2",
            { className: "sval-site-card-title" },
            text("settings-sites-page-forget")
          ),
          none
            ? text("settings-sites-page-forget-nothing")
            : text("settings-sites-page-forget-description", { site }),
          button
        )
      );
    },

    /**
     * 8a, the confirm for forgetting the site while it shows
     * (`SvalForgetSite.confirm`), with the read of stored data its counts
     * date from; or null.
     */
    _forgetAsked: null,

    /**
     * Asks 8a, the confirm for forgetting the site, in the page, once its
     * parts are counted, and forgets the site on a yes, from the press
     * itself, so a second press of Forget… finds it running. The confirm
     * waits while stored data is still being counted, so Forget never runs
     * on figures it does not have.
     *
     * @param {string} site
     */
    async _askForgetSite(site) {
      this._readSiteData();
      const at = this._siteDataReads;
      const view = await lazy.SvalForgetSite.confirm(window, site, {
        count: async () => {
          const counts = await lazy.SvalForgetSite.countsFor(site);
          return this._sitePage.site !== site || this._forgetAsked
            ? null
            : counts;
        },
        hosts: this._siteHosts(site),
        waiting: asked => this._forgetWaiting(asked),
        extra: { at },
        ask: ({ hold, ...spec }) => {
          const details = htmlElement(document, "div", {
            className: "sval-forget-details",
          });
          const { answer, dialog } = window.SvalBlockingSettings._ask(
            { ...spec, details },
            hold
          );
          return {
            answer: answer.then(({ ok }) => ok),
            details,
            ok: dialog.querySelector('[data-button="ok"]'),
          };
        },
        run: asked => {
          this._forgetAsked = null;
          this._runForget(asked.site, asked.counts, lazy.SvalForgetSite.PARTS);
        },
        shown: asked => {
          this._forgetAsked = asked;
          // A read that ended while this count ran found no 8a to count
          // for.
          if (at !== this._siteDataReads) {
            this._countSite(site);
          }
        },
      });
      if (view && this._forgetAsked === view) {
        this._forgetAsked = null;
      }
    },

    /**
     * @param {object} view The confirm's, `_forgetAsked`.
     * @returns {boolean} Whether 8a's data figures wait for a read: one not
     *   yet answered, one the page asked for still running, or one that
     *   ended after the count began.
     */
    _forgetWaiting(view) {
      return (
        view.counts.dataJars === null ||
        this._siteDataReading > 0 ||
        view.at !== this._siteDataReads
      );
    },

    /**
     * Forgets the named parts of the site. What failed goes in the note
     * above the cards, which offers to try those again; when nothing
     * failed, the page says the site is forgotten and focus goes to its
     * name.
     *
     * @param {string} site
     * @param {object} counts From `countsFor`, for the note's figures.
     * @param {string[]} parts
     */
    async _runForget(site, counts, parts) {
      if (this._siteForgetting) {
        return;
      }
      this._siteForgetting = true;
      this._drawSitePage();
      let failed;
      try {
        ({ failed } = await lazy.SvalForgetSite.retry(site, parts));
      } catch (err) {
        lazy.SvalLog.warn(
          `forgetting a site failed: ${lazy.SvalLog.errorName(err)}`
        );
        failed = parts.map(part => ({ part, reason: "disk" }));
      } finally {
        this._siteForgetting = false;
      }
      if (this._sitePage.site !== site) {
        return;
      }
      this._sitePage.failed = failed.length ? { failed, counts } : null;
      this._drawForgetAlert();
      this._countSite(site);
      this._drawSitePage();
      const els = this._siteEls;
      if (failed.length) {
        els.alert.querySelector("sval-button").focus();
        return;
      }
      els.title.focus({ preventScroll: true });
      // Emptied first, in a task of its own, so the same words are read
      // again after a second Forget.
      ui._say(els.status, "");
      setTimeout(() =>
        ui._say(els.status, text("settings-sites-page-forgotten", { site }))
      );
    },

    /** The note above the cards naming each part a Forget left. */
    _drawForgetAlert() {
      const page = this._sitePage;
      const els = this._siteEls;
      let alert;
      if (page.failed) {
        const { failed, counts } = page.failed;
        const n = failed.length;
        const again = htmlElement(
          document,
          "sval-button",
          { size: "small", className: "sval-site-alert-again" },
          text("settings-sites-page-forget-try-again")
        );
        const site = page.site;
        again.addEventListener("click", () =>
          this._runForget(
            site,
            counts,
            failed.map(({ part }) => part)
          )
        );
        alert = ui._notice(
          "error",
          {
            title: lazy.notForgottenTitle(site, n),
          },
          ...failed.map(({ part }) => {
            const figure = lazy.figureOf(part, counts);
            return htmlElement(
              document,
              "p",
              { className: "sval-site-alert-line", dataset: { part } },
              htmlElement(document, "span", {}, lazy.LABELS[part]),
              figure ? htmlElement(document, "span", {}, figure) : null,
              htmlElement(
                document,
                "span",
                { className: "sval-site-alert-reason" },
                lazy.failedReason()
              )
            );
          }),
          again
        );
      } else {
        alert = ui._notice("error", {});
      }
      alert.id = "sval-site-alert";
      alert.hidden = !page.failed;
      els.alert.replaceWith(alert);
      els.alert = alert;
    },
  };

  window.SvalSitePageSettings = SvalSitePageSettings;
}
