/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Satellite Feed half of New group (feeds spec §4): the Group or
 * Satellite Feed switch at the top of the dialog, and the service and its
 * fields that a Satellite Feed puts between Name and Color.
 *
 * The form only collects what was typed and chosen, and on Create says
 * which field the feed still lacks. A token typed here goes to the opener, which
 * keeps it in the system store; the form never stores one. A classic script
 * in a chrome document, so the modules come through `ChromeUtils`.
 */

"use strict";

const SvalFeedForm = (() => {
  const { iconURL } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
  );
  const { PRESETS } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeedServices.sys.mjs"
  );

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/feeds.ftl");

  /**
   * The services, in the order the switch shows them. Each is named by its
   * own product's name, which every language keeps.
   */
  const SERVICES = [
    { value: "rss", name: "RSS", icon: "feed-rss" },
    { value: "github", name: "GitHub", icon: "feed-github" },
    { value: "forgejo", name: "Forgejo", icon: "feed-forgejo" },
    { value: "gitlab", name: "GitLab", icon: "feed-gitlab" },
  ];

  /** The services on a server the user names, and the one each starts on. */
  const SERVERS = { forgejo: "", gitlab: "gitlab.com" };

  /**
   * Show's presets, each with the message that names it. The feed takes
   * that name until the user names it.
   */
  const PRESET_LABELS = {
    "review-requests": "feeds-preset-review-requests",
    "my-pull-requests": "feeds-preset-my-pull-requests",
    "assigned-to-me": "feeds-preset-assigned-to-me",
    mentions: "feeds-preset-mentions",
  };

  /** GitLab names a pull request a merge request, so its menu does too. */
  const GITLAB_LABELS = {
    "my-pull-requests": "feeds-preset-my-merge-requests",
  };

  /**
   * @param {string} service
   * @param {string} preset
   * @returns {?string} the preset's label as the service's own UI names it.
   */
  const presetLabel = (service, preset) => {
    const id =
      (service === "gitlab" && GITLAB_LABELS[preset]) || PRESET_LABELS[preset];
    return id ? text(id) : null;
  };

  /** How often a feed refreshes, in minutes, as Edit offers it. */
  const INTERVALS = [15, 30, 60, 180, 720];

  /**
   * @param {number} minutes One of {@link INTERVALS}.
   * @returns {string} The length of time, in hours from an hour up.
   */
  const intervalLabel = minutes =>
    minutes < 60
      ? text("feeds-every-minutes", { minutes })
      : text("feeds-every-hours", { hours: minutes / 60 });

  /** Where each service's user makes a token. */
  const TOKEN_PAGES = {
    github: () => "https://github.com/settings/personal-access-tokens/new",
    forgejo: host => `https://${host}/user/settings/applications`,
    gitlab: host =>
      `https://${host}/-/user_settings/personal_access_tokens?scopes=read_api&name=Sval`,
  };

  /** What each service's token needs, said under the token field. */
  /** Examples of what each service's Custom search takes. */
  const SEARCH_NOTES = {
    github: "feeds-search-note-github",
    forgejo: "feeds-search-note-words",
    gitlab: "feeds-search-note-words",
  };

  const TOKEN_NOTES = {
    github: "feeds-token-note-github",
    forgejo: "feeds-token-note-forgejo",
    gitlab: "feeds-token-note-gitlab",
  };

  const CUSTOM = "custom";

  function choice(doc, attrs, options) {
    return htmlElement(
      doc,
      "sval-choice",
      { attrs: { look: "segments", ...attrs } },
      ...options.map(({ value, label, icon }) =>
        htmlElement(
          doc,
          "sval-choice-option",
          { attrs: { value, icon: iconURL(icon) } },
          label
        )
      )
    );
  }

  function field(doc, cls, label, input) {
    const id = `sval-nw-${cls}`;
    input.id = id;
    return htmlElement(
      doc,
      "div",
      { attrs: { class: `sval-dialog-field sval-nw-${cls}-field` } },
      htmlElement(
        doc,
        "label",
        { attrs: { class: "sval-dialog-label", for: id } },
        label
      ),
      input
    );
  }

  /**
   * The words and the kind of item a Forgejo or GitLab Custom search finds.
   *
   * @param {string} query The feed's query.
   * @returns {{words: string, type: string}} `type` is `issues` or `pulls`.
   */
  function serverSearch(query) {
    const params = new URLSearchParams(query);
    return {
      words: params.get("q") ?? params.get("search") ?? "",
      type: params.get("type") === "issues" ? "issues" : "pulls",
    };
  }

  /**
   * A Forgejo or GitLab query for a Custom search. GitLab lists only what
   * the user made unless `scope` widens it to all they can see.
   *
   * @param {string} service `forgejo` or `gitlab`.
   * @param {string} words
   * @param {string} type `issues` or `pulls`.
   * @returns {string}
   */
  function serverQuery(service, words, type) {
    const params =
      service === "gitlab"
        ? {
            type: type === "issues" ? "issues" : "merge_requests",
            scope: "all",
            search: words,
          }
        : { type, q: words };
    return new URLSearchParams(params).toString();
  }

  /**
   * A feed address as typed, read as https when it names no scheme: a
   * bare `example.com/feed.xml` is the secure address the user meant.
   *
   * @param {string} typed
   * @returns {string}
   */
  function feedAddress(typed) {
    const trimmed = typed.trim();
    return !trimmed || /^[a-z][a-z0-9+.-]*:\/\//i.test(trimmed)
      ? trimmed
      : `https://${trimmed}`;
  }

  function isWebAddress(address) {
    try {
      return ["http:", "https:"].includes(new URL(address).protocol);
    } catch {
      return false;
    }
  }

  /**
   * An HTTP Basic credential, as `Authorization: Basic` carries it. The
   * text is UTF-8, which servers that take a non-ASCII password expect.
   *
   * @param {string} user
   * @param {string} password
   * @returns {string}
   */
  function basicCredential(user, password) {
    const bytes = new TextEncoder().encode(`${user}:${password}`);
    return btoa(String.fromCharCode(...bytes));
  }

  function isHost(host) {
    return /^[A-Za-z0-9.-]+(:\d{1,5})?$/.test(host);
  }

  return class {
    /**
     * The switch, drawn at the top of the dialog.
     *
     * @param {Document} doc
     * @returns {Element}
     */
    static kindSwitch(doc) {
      return choice(
        doc,
        { class: "sval-nw-kind", "aria-label": text("feeds-kind-label") },
        [
          { value: "group", label: text("feeds-kind-group"), icon: "folder" },
          {
            value: "feed",
            label: text("feeds-kind-feed"),
            icon: "satellite-feed",
          },
        ]
      );
    }

    /**
     * The line saying what a Satellite Feed is, drawn under the title.
     *
     * @param {Document} doc
     * @returns {Element}
     */
    static about(doc) {
      return htmlElement(
        doc,
        "p",
        { attrs: { class: "sval-nw-feed-about" } },
        text("feeds-about"),
        htmlElement(
          doc,
          "sval-link",
          {
            attrs: {
              href: `${Services.urlFormatter.formatURLPref(
                "app.support.baseURL"
              )}satellite-feeds`,
            },
          },
          text("feeds-about-learn-more")
        )
      );
    }

    /**
     * The service and its fields, drawn between Name and Color.
     *
     * @param {Document} doc
     * @returns {Element}
     */
    static fields(doc) {
      const presets = () =>
        htmlElement(
          doc,
          "sval-select",
          {},
          ...Object.entries(PRESET_LABELS).map(([value, id]) =>
            htmlElement(doc, "option", { attrs: { value } }, text(id))
          ),
          htmlElement(
            doc,
            "option",
            { attrs: { value: CUSTOM } },
            text("feeds-show-custom")
          )
        );
      return htmlElement(
        doc,
        "div",
        { attrs: { class: "sval-nw-feed" } },
        choice(
          doc,
          {
            class: "sval-nw-service",
            "aria-label": text("feeds-service-label"),
          },
          SERVICES.map(({ value, name, icon }) => ({
            value,
            label: name,
            icon,
          }))
        ),
        field(
          doc,
          "feed-address",
          text("feeds-address-label"),
          htmlElement(doc, "sval-field", {
            attrs: {
              type: "url",
              mono: "",
              autocomplete: "off",
              "data-service": "rss",
            },
          })
        ),
        field(
          doc,
          "feed-server",
          text("feeds-server-label"),
          htmlElement(doc, "sval-field", {
            attrs: {
              mono: "",
              autocomplete: "off",
              "data-service": "server",
            },
          })
        ),
        field(doc, "feed-show", text("feeds-show-label"), presets()),
        field(
          doc,
          "feed-type",
          text("feeds-type-label"),
          htmlElement(
            doc,
            "sval-select",
            {},
            htmlElement(
              doc,
              "option",
              { attrs: { value: "pulls" } },
              text("feeds-type-pulls")
            ),
            htmlElement(
              doc,
              "option",
              { attrs: { value: "issues" } },
              text("feeds-type-issues")
            )
          )
        ),
        field(
          doc,
          "feed-search",
          text("feeds-search-label"),
          htmlElement(doc, "sval-field", {
            attrs: {
              mono: "",
              autocomplete: "off",
              "data-service": "github",
            },
          })
        ),
        htmlElement(doc, "p", { attrs: { class: "sval-nw-feed-search-note" } }),
        field(
          doc,
          "feed-token",
          text("feeds-token-label"),
          htmlElement(doc, "sval-field", {
            attrs: {
              type: "password",
              mono: "",
              autocomplete: "off",
            },
          })
        ),
        htmlElement(doc, "p", { attrs: { class: "sval-nw-feed-note" } }),
        htmlElement(
          doc,
          "sval-button",
          { attrs: { class: "sval-nw-feed-token-page" } },
          text("feeds-token-page")
        ),
        field(
          doc,
          "feed-every",
          text("feeds-every-label"),
          htmlElement(
            doc,
            "sval-select",
            {},
            ...INTERVALS.map(minutes =>
              htmlElement(
                doc,
                "option",
                { attrs: { value: String(minutes) } },
                intervalLabel(minutes)
              )
            )
          )
        )
      );
    }

    /**
     * An RSS feed's sign-in, drawn closed at the bottom of the form: most
     * feeds ask for none.
     *
     * @param {Document} doc
     * @returns {Element}
     */
    static signInSection(doc) {
      return htmlElement(
        doc,
        "details",
        { attrs: { class: "sval-nw-feed-signin" } },
        htmlElement(
          doc,
          "summary",
          { attrs: { class: "sval-dialog-label" } },
          text("feeds-sign-in-heading")
        ),
        field(
          doc,
          "feed-user",
          text("feeds-user-label"),
          htmlElement(doc, "sval-field", { attrs: { autocomplete: "off" } })
        ),
        field(
          doc,
          "feed-password",
          text("feeds-password-label"),
          htmlElement(doc, "sval-field", {
            attrs: { type: "password", autocomplete: "off" },
          })
        ),
        htmlElement(
          doc,
          "p",
          { attrs: { class: "sval-nw-feed-insecure" } },
          text("feeds-sign-in-insecure")
        ),
        htmlElement(
          doc,
          "sval-button",
          { attrs: { class: "sval-nw-feed-forget" } },
          text("feeds-sign-in-forget")
        )
      );
    }

    /**
     * The RSS toggle, drawn at the bottom of the form, under Color.
     *
     * @param {Document} doc
     * @returns {Element}
     */
    static hideReadToggle(doc) {
      return htmlElement(
        doc,
        "label",
        { attrs: { class: "sval-dialog-check sval-nw-feed-hide-read" } },
        htmlElement(doc, "sval-checkbox", {
          attrs: {
            "aria-labelledby": "sval-nw-feed-hide-read-title",
          },
        }),
        htmlElement(
          doc,
          "span",
          { attrs: { class: "sval-dialog-check-words" } },
          htmlElement(
            doc,
            "span",
            {
              attrs: {
                class: "sval-dialog-check-title",
                id: "sval-nw-feed-hide-read-title",
              },
            },
            text("feeds-hide-read")
          )
        )
      );
    }

    /**
     * Binds what {@link kindSwitch} and {@link fields} drew inside `root`.
     *
     * @param {Element} root
     * @param {object} options
     * @param {boolean} [options.on] Whether the dialog opens on Satellite Feed.
     * @param {boolean} [options.locked] Whether the kind and service are
     *   fixed, as Edit fixes them.
     * @param {object} [options.source] The feed's source as the tree holds
     *   it, or the one a page offers: `{ service, host, query,
     *   every_minutes }`.
     * @param {boolean} [options.signedIn] Whether this device holds the
     *   feed's token.
     * @param {boolean} [options.hideRead] Whether the RSS toggle starts on:
     *   the feed's own choice, or for a new feed the Settings default.
     * @param {Function} [options.onChange] Called when the kind or a field
     *   changes.
     * @param {Function} [options.openPage] Opens an address in a tab of the
     *   Workspace.
     */
    constructor(
      root,
      {
        on = false,
        locked = false,
        source = null,
        signedIn = false,
        hideRead = false,
        onChange = () => {},
        openPage = () => {},
      } = {}
    ) {
      const q = selector => root.querySelector(selector);
      this.els = {
        root,
        kind: q(".sval-nw-kind"),
        feed: q(".sval-nw-feed"),
        about: q(".sval-nw-feed-about"),
        service: q(".sval-nw-service"),
        address: q(".sval-nw-feed-address-field"),
        signIn: q(".sval-nw-feed-signin"),
        user: q(".sval-nw-feed-user-field"),
        password: q(".sval-nw-feed-password-field"),
        forget: q(".sval-nw-feed-forget"),
        insecure: q(".sval-nw-feed-insecure"),
        server: q(".sval-nw-feed-server-field"),
        show: q(".sval-nw-feed-show-field"),
        search: q(".sval-nw-feed-search-field"),
        type: q(".sval-nw-feed-type-field"),
        searchNote: q(".sval-nw-feed-search-note"),
        token: q(".sval-nw-feed-token-field"),
        note: q(".sval-nw-feed-note"),
        tokenPage: q(".sval-nw-feed-token-page"),
        every: q(".sval-nw-feed-every-field"),
        hideRead: q(".sval-nw-feed-hide-read"),
      };
      this.els.hideRead.querySelector("sval-checkbox").checked =
        source?.hide_read ?? hideRead;
      this._input = el => el.querySelector("sval-field, sval-select");
      this._locked = locked;
      this._signedIn = signedIn;
      this._onChange = onChange;

      const service = source?.service ?? "rss";
      this.els.kind.value = on ? "feed" : "group";
      this.els.service.value = service;
      this._input(this.els.address).value =
        service === "rss" ? (source?.query ?? "") : "";
      this._input(this.els.server).value =
        service in SERVERS ? (source?.host ?? SERVERS[service]) : "";
      this._query = service === "rss" ? "" : (source?.query ?? "");
      this._input(this.els.show).value =
        this._presetOf(service, this._query) ??
        (source ? CUSTOM : "review-requests");
      if (service in SERVERS) {
        const { words, type } = serverSearch(this._query);
        this._input(this.els.search).value = words;
        this._input(this.els.type).value = type;
      } else {
        this._input(this.els.search).value = this._query;
      }
      this._input(this.els.every).value = String(source?.every_minutes ?? 30);
      for (const el of [this.els.token, this.els.password]) {
        this._input(el).placeholder = signedIn
          ? text("feeds-secret-saved")
          : "";
      }
      if (locked) {
        this.els.kind.disabled = true;
        this.els.service.disabled = true;
      }
      // Edit shows a saved sign-in, and the button that deletes it.
      this.els.signIn.open = service === "rss" && signedIn;
      this.els.every.hidden = !locked;

      this.els.kind.addEventListener("change", () => this._sync());
      this.els.service.addEventListener("change", () => {
        // A server typed for one service is no server of another's.
        this._input(this.els.server).value = SERVERS[this.service] ?? "";
        const show = this._input(this.els.show);
        if (!PRESETS[this.service]?.[show.value]) {
          show.value = "review-requests";
        }
        // A token or password is the typed service's alone, and goes to no
        // other's server.
        for (const el of [this.els.token, this.els.user, this.els.password]) {
          this._input(el).value = "";
          this._input(el).error = "";
        }
        this._clearSearch();
        this._sync();
      });
      this._input(this.els.show).addEventListener("change", () => {
        this._clearSearch();
        this._sync();
      });
      this._input(this.els.search).addEventListener("input", () => {
        this._input(this.els.search).error = "";
        this._sync();
      });
      this._input(this.els.type).addEventListener("change", () => this._sync());
      for (const el of [
        this.els.address,
        this.els.user,
        this.els.password,
        this.els.server,
        this.els.token,
      ]) {
        this._input(el).addEventListener("input", () => {
          this._input(el).error = "";
          this._sync();
        });
      }
      // The saved sign-in goes when the user saves, so Cancel keeps it.
      this.els.forget.addEventListener("click", () => {
        this.forgetSignIn = true;
        this._input(this.els.password).placeholder = "";
        this._sync();
      });
      const learnMore = this.els.about.querySelector("sval-link");
      learnMore.addEventListener("click", event => {
        event.preventDefault();
        openPage(learnMore.href);
      });
      this.els.tokenPage.addEventListener("click", () => {
        // A page on a server not yet named would go to a host the user
        // never typed.
        if (isHost(this._host())) {
          openPage(TOKEN_PAGES[this.service](this._host()));
        }
      });
      this._sync();
    }

    /** @returns {boolean} whether Satellite Feed is chosen. */
    get isFeed() {
      return this.els.kind.value === "feed";
    }

    /** @returns {string} the chosen service. */
    get service() {
      return this.els.service.value;
    }

    /**
     * @returns {?string} the name the feed's preset gives it, for the name
     *   field to take until the user types one.
     */
    get suggestedName() {
      if (!this.isFeed) {
        return null;
      }
      if (this.service === "rss") {
        try {
          return new URL(this._input(this.els.address).value).host || null;
        } catch {
          return null;
        }
      }
      return presetLabel(this.service, this._input(this.els.show).value);
    }

    /**
     * Refuses a feed that could not fetch, saying what the first field it
     * lacks needs under that field and putting focus there, as the name
     * field does. Create stays enabled so a keyboard user can reach it and
     * hear why it did not answer.
     *
     * @returns {boolean} whether the feed could fetch with what is typed.
     */
    check() {
      if (!this.isFeed) {
        return true;
      }
      const refuse = (el, error) => {
        const input = this._input(el);
        input.error = error;
        input.focus();
        return false;
      };
      if (this.service === "rss") {
        const address = feedAddress(this._input(this.els.address).value);
        if (!address) {
          return refuse(this.els.address, text("feeds-error-address-missing"));
        }
        if (!isWebAddress(address)) {
          return refuse(this.els.address, text("feeds-error-address-scheme"));
        }
        return true;
      }
      if (this.service in SERVERS && !isHost(this._host())) {
        return refuse(this.els.server, text("feeds-error-server"));
      }
      if (
        this._input(this.els.show).value === CUSTOM &&
        !this._input(this.els.search).value.trim()
      ) {
        return refuse(this.els.search, text("feeds-error-search"));
      }
      if (!this._signedIn && !this._input(this.els.token).value.trim()) {
        return refuse(this.els.token, text("feeds-error-token"));
      }
      return true;
    }

    /**
     * @returns {?object} The feed as submitted: `{ service, host, query,
     *   everyMinutes, secret }`, `secret` null when none was typed. An RSS
     *   feed adds `forgetSignIn`, set once the user deletes its saved
     *   sign-in. Null for a group.
     */
    get feed() {
      if (!this.isFeed) {
        return null;
      }
      const secret = this._input(this.els.token).value.trim() || null;
      const everyMinutes = Number(this._input(this.els.every).value) || 30;
      if (this.service === "rss") {
        const query = feedAddress(this._input(this.els.address).value);
        // A feed that asks for a sign-in takes a user name and a password;
        // with no user name typed, the feed keeps what it has.
        const user = this._isSecureAddress()
          ? this._input(this.els.user).value.trim()
          : "";
        return {
          service: "rss",
          // Cancel reads the form too, with whatever the field holds.
          host: URL.parse(query)?.host ?? "",
          query,
          everyMinutes,
          hideRead: this.els.hideRead.querySelector("sval-checkbox").checked,
          secret: user
            ? basicCredential(user, this._input(this.els.password).value)
            : null,
          forgetSignIn: !!this.forgetSignIn,
        };
      }
      return {
        service: this.service,
        host: this._host(),
        query: this._query.trim(),
        everyMinutes,
        hideRead: false,
        secret,
      };
    }

    /** @returns {boolean} whether the RSS address typed is an https one. */
    _isSecureAddress() {
      try {
        return (
          new URL(feedAddress(this._input(this.els.address).value)).protocol ===
          "https:"
        );
      } catch {
        return false;
      }
    }

    _host() {
      return this.service === "github"
        ? "github.com"
        : this._input(this.els.server).value.trim();
    }

    _presetOf(service, query) {
      return (
        Object.entries(PRESETS[service] ?? {}).find(
          ([, preset]) => preset === query
        )?.[0] ?? null
      );
    }

    /**
     * Empties Custom search, which starts blank whatever came before. Type
     * keeps the kind the user last chose.
     */
    _clearSearch() {
      this._input(this.els.search).value = "";
      this._input(this.els.search).error = "";
    }

    /** Shows the fields the kind and service ask for. */
    _sync() {
      const feed = this.isFeed;
      const service = this.service;
      this.els.feed.hidden = !feed;
      this.els.about.hidden = !feed;
      this.els.hideRead.hidden = !feed || service !== "rss";
      this.els.address.hidden = service !== "rss";
      this.els.signIn.hidden = !feed || service !== "rss";
      this.els.forget.hidden =
        service !== "rss" || !this._signedIn || !!this.forgetSignIn;
      // A password goes to an https feed alone (`requestFor`). An empty
      // address is read as https, like one typed without a scheme.
      const secure =
        !this._input(this.els.address).value.trim() || this._isSecureAddress();
      for (const el of [this.els.user, this.els.password]) {
        el.hidden = !secure;
      }
      this.els.insecure.hidden = secure;
      this.els.server.hidden = !(service in SERVERS);
      for (const option of this._input(this.els.show).querySelectorAll(
        "option"
      )) {
        option.hidden =
          option.value !== CUSTOM && !PRESETS[service]?.[option.value];
        if (option.value !== CUSTOM) {
          option.textContent = presetLabel(service, option.value);
        }
      }
      this.els.show.hidden = service === "rss";
      // A preset is the search itself, so Search shows for Custom search alone.
      const custom = this._input(this.els.show).value === CUSTOM;
      this.els.search.hidden = service === "rss" || !custom;
      this.els.type.hidden = !(service in SERVERS) || !custom;
      this.els.searchNote.hidden = this.els.search.hidden;
      this.els.searchNote.textContent =
        service in SEARCH_NOTES ? text(SEARCH_NOTES[service]) : "";
      this.els.type.querySelector('option[value="pulls"]').textContent =
        service === "gitlab"
          ? text("feeds-type-merge-requests")
          : text("feeds-type-pulls");
      this.els.token.hidden = service === "rss";
      this.els.tokenPage.hidden = service === "rss";
      this.els.note.hidden = service === "rss";
      if (service === "github") {
        this._query =
          PRESETS.github[this._input(this.els.show).value] ??
          this._input(this.els.search).value;
      } else if (service in SERVERS) {
        this._query = custom
          ? serverQuery(
              service,
              this._input(this.els.search).value.trim(),
              this._input(this.els.type).value
            )
          : PRESETS[service][this._input(this.els.show).value];
      }
      this.els.note.textContent =
        service in TOKEN_NOTES ? text(TOKEN_NOTES[service]) : "";
      this._onChange();
    }
  };
})();
