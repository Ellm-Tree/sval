/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Settings' Agents category: agent access and what keeps it from listening,
 * with the site tools, polite rate, wait and Workspace retention settings
 * (`svalAgentAccess`), the AI apps Sval can connect itself to, the list of
 * paired agents, unpairing, and in the category's Advanced, WebDriver
 * (`svalWebDriver`). Each agent's row and permissions editor are
 * `settings-agent-policy.js`'s, which adds to this script's global.
 *
 * An agent's page, `about:preferences#agents-agent?id=<id>`, holds its
 * permissions editor. It is a part of the Agents category
 * (`SvalSettingsPage.registerParts`), as a site's page is of Sites. While it
 * shows, the category's `data-sub-page` hides every section of the category
 * but the page's own.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { prefSetting, profilePanel } = window.SvalSettingsHelpers;
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/agents.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    APPROVAL_WAIT_PREF:
      "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs",
    approvalWaitMs:
      "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs",
    POLITE_RATE_PREF:
      "moz-src:///browser/components/sval/SvalAgentPolite.sys.mjs",
    workspaceRetentionDays:
      "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
    CLIENTS: "moz-src:///browser/components/sval/SvalAgentClients.sys.mjs",
    SvalAgentClients:
      "moz-src:///browser/components/sval/SvalAgentClients.sys.mjs",
    SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
    agentBrandOf: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
    brandURL: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
    agentMarkURL:
      "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
    SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    politeRate: "moz-src:///browser/components/sval/SvalAgentPolite.sys.mjs",
    WEBDRIVER_COOKIES_PREF:
      "moz-src:///browser/components/sval/SvalWebDriver.sys.mjs",
  });
  // `SvalPanelModel.sys.mjs` exports functions rather than one object of that
  // name, so it is imported as a namespace.
  ChromeUtils.defineLazyGetter(lazy, "SvalPanelModel", () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
    )
  );

  /** The category's id in the address. */
  const CATEGORY = "agents";

  /** How an agent's page's part of the address starts. */
  const AGENT_SUBCATEGORY = "agent?";

  /**
   * @param {string} hash An address's hash, with its `#`.
   * @returns {boolean} Whether it is an agent page's.
   */
  const isAgentHash = hash =>
    hash.startsWith(`#${CATEGORY}-${AGENT_SUBCATEGORY}`);

  /** The confirmation that asks to unpair an agent, by its `data-state`. */
  const UNPAIR_STATE = "unpair";

  /** How long an agent waits for the user's answer, in seconds. */
  const waitChoices = () => [
    ["300", text("agents-wait-minutes", { count: 5 })],
    ["900", text("agents-wait-minutes", { count: 15 })],
    ["1800", text("agents-wait-minutes", { count: 30 })],
    ["3600", text("agents-wait-hours", { count: 1 })],
    ["14400", text("agents-wait-hours", { count: 4 })],
    ["43200", text("agents-wait-hours", { count: 12 })],
  ];

  /** How long an unused agent Workspace is kept, in days; 0 keeps it. */
  const retentionChoices = () => [
    ["7", text("agents-retention-days", { count: 7 })],
    ["30", text("agents-retention-days", { count: 30 })],
    ["90", text("agents-retention-days", { count: 90 })],
    ["0", text("agents-retention-never")],
  ];

  /**
   * What changes an AI app's entry: the button's text, and its name with
   * the app's.
   */
  const CLIENT_ACTIONS = {
    connect: ["agents-client-connect", "agents-client-connect-label"],
    disconnect: ["agents-client-disconnect", "agents-client-disconnect-label"],
    fix: ["agents-client-fix", "agents-client-fix-label"],
  };

  /**
   * Why agent access is switched on with nothing listening, by
   * `SvalAgents.problem`.
   *
   * @param {string|null} problem
   * @returns {string}
   */
  function agentsProblemText(problem) {
    switch (problem) {
      case null:
        return "";
      case "agents-file":
        return text("agents-problem-file");
      case "agent-directory":
        return text("agents-problem-directory");
      default:
        return text("agents-problem");
    }
  }

  /**
   * @param {object[]} choices `[value, label]` pairs.
   * @returns {object[]} A select's options, as a setting's config gives them.
   */
  const optionsOf = choices =>
    choices.map(([value, label]) => ({ value, controlAttrs: { label } }));

  /**
   * Adds setting `id` over integer pref `pref`, chosen from a select. It
   * shows `read()`, which holds Sval's default while the pref has no value.
   *
   * @param {string} id
   * @param {string} pref
   * @param {function(): number} read
   */
  function intChoice(id, pref, read) {
    prefSetting(id, pref, {
      type: "int",
      get: () => String(read()),
      set: value => Number(value),
    });
  }

  /**
   * Adds the polite rate's setting: a whole number of actions a second from
   * 1 to 100 (`SvalAgentPolite`). Anything else stays in the field, marked
   * with what to type, and leaves the pref as it was.
   */
  function addPoliteRate() {
    const { Preferences } = window;
    if (Preferences.getSetting("svalPoliteRate")) {
      return;
    }
    // What the field holds while it is not a rate Sval keeps.
    let typed = null;
    Preferences.addSetting({
      id: "svalPoliteRate",
      get: () => typed ?? String(lazy.politeRate()),
      set: (value, deps, setting) => {
        const rate = Number(value);
        const valid = Number.isInteger(rate) && rate >= 1 && rate <= 100;
        typed = valid ? null : String(value);
        if (valid) {
          Services.prefs.setIntPref(lazy.POLITE_RATE_PREF, rate);
        }
        setting.onChange();
        return value;
      },
      getControlConfig: config => ({
        ...config,
        controlAttrs: {
          ...config.controlAttrs,
          ".error": typed === null ? "" : text("agents-polite-rate-error"),
        },
      }),
      visible: () => !Services.prefs.prefIsLocked(lazy.POLITE_RATE_PREF),
      setup: emitChange => {
        Services.prefs.addObserver(lazy.POLITE_RATE_PREF, emitChange);
        return () =>
          Services.prefs.removeObserver(lazy.POLITE_RATE_PREF, emitChange);
      },
    });
  }

  const SvalAgentsSettings = {
    /**
     * What the agents section shows that is not in the store: the agent
     * whose page shows, its search, filter and add row, the rules open on
     * it, the last change and its Undo, and the sites added while the page
     * has been open, which pin to the top of their agent's rules.
     */
    _agentView: {
      open: null,
      q: "",
      filt: "all",
      showAll: false,
      expanded: new Set(),
      adding: null,
      msg: "",
      said: "",
      undo: null,
      listMsg: "",
      recent: new Map(),
    },

    /** What the list was last drawn from, so a redraw that changes nothing is skipped. */
    _agentsDrawn: null,

    /**
     * What takes the focus once the agent's page has gone, in place of the
     * agent's row, or null.
     */
    _afterLeave: null,

    /** Declares Agent access, Limits and WebDriver. */
    register() {
      const { SettingGroupManager, SvalSettingsPage } = window;
      prefSetting("svalAgentsEnabled", lazy.SvalAgents.PREF);
      // Site-tools spec §4.1, layer A. Nested under agent access, so it can be
      // changed only while access is on, and keeps its value while it is off.
      prefSetting("svalPageTools", lazy.SvalAgents.PAGE_TOOLS_PREF, {
        deps: ["svalAgentsEnabled"],
        getControlConfig: (config, { svalAgentsEnabled }) =>
          svalAgentsEnabled.value
            ? config
            : {
                ...config,
                controlAttrs: {
                  ...config.controlAttrs,
                  description: text("agents-page-tools-description-off"),
                },
              },
      });
      this._addTailnetSetting();
      addPoliteRate();
      intChoice("svalAgentsWait", lazy.APPROVAL_WAIT_PREF, () =>
        Math.round(lazy.approvalWaitMs() / 1000)
      );
      intChoice(
        "svalAgentsRetention",
        lazy.SvalAgents.WORKSPACE_RETENTION_PREF,
        () => lazy.workspaceRetentionDays()
      );
      // This device's alone: a pref no sync list names.
      prefSetting("svalWebDriverCookies", lazy.WEBDRIVER_COOKIES_PREF);

      SettingGroupManager.registerGroups({
        // Agent-control spec §7.2: off by default, and while it is off
        // nothing listens, here or through Tailscale (tailnet agents spec
        // §6).
        svalAgentAccess: {
          headingLevel: 2,
          icon: "agents",
          controlAttrs: {
            label: text("agents-access-heading"),
            searchkeywords: "ai agents mcp automation access",
          },
          items: [
            {
              id: "svalAgentsEnabled",
              controlAttrs: {
                id: "sval-agents-enabled",
                label: text("agents-access-switch"),
              },
              items: [
                // Whether access is on and how many agents are paired, or why
                // access is switched on with nothing listening.
                SvalSettingsPage.partItem(
                  "svalAgentsStatus",
                  "svalAgentsStatus"
                ),
                {
                  id: "svalPageTools",
                  controlAttrs: {
                    id: "sval-page-tools-enabled",
                    label: text("agents-page-tools-switch"),
                    description: text("agents-page-tools-description"),
                  },
                },
                // Tailscale access (tailnet agents spec §6): its status and
                // sign-in under the switch, and the rest in its details.
                {
                  id: "svalTailnet",
                  logoSrc:
                    "chrome://browser/content/sval/tailnet/tailscale.svg",
                  controlAttrs: {
                    id: "sval-tailnet-switch",
                    label: text("agents-tailnet-switch"),
                    searchkeywords: "tailscale tailnet remote server",
                  },
                  items: [
                    SvalSettingsPage.partItem(
                      "svalTailnetPart",
                      "svalAgentsTailnet"
                    ),
                  ],
                },
              ],
            },
          ],
        },
        // What holds every agent: its pace, how long it waits for an
        // answer, and when its unused Workspace goes.
        svalAgentLimits: {
          headingLevel: 2,
          icon: "performance",
          controlAttrs: {
            label: text("agents-limits-heading"),
            searchkeywords: "agents polite speed wait answer delete workspaces",
          },
          items: [
            // "Be polite" on an agent's overlay holds the agent to this many
            // actions a second on each site. The user can untick it there.
            {
              id: "svalPoliteRate",
              control: "moz-input-number",
              controlAttrs: {
                id: "sval-agents-polite-rate",
                label: text("agents-polite-rate-label"),
                description: text("agents-polite-rate-description"),
                min: "1",
                max: "100",
                step: "1",
              },
            },
            // Agent-control spec §5.6: how long a call that reports progress
            // waits for the user's answer to an alert.
            {
              id: "svalAgentsWait",
              control: "sval-select",
              controlAttrs: {
                id: "sval-agents-wait",
                label: text("agents-wait-label"),
                description: text("agents-wait-description"),
              },
              options: optionsOf(waitChoices()),
            },
            {
              id: "svalAgentsRetention",
              control: "sval-select",
              controlAttrs: {
                id: "sval-agents-retention",
                label: text("agents-retention-label"),
                description: text("agents-retention-description"),
              },
              options: optionsOf(retentionChoices()),
            },
          ],
        },
        // What a WebDriver client opens gets a Workspace and cookie jar of
        // its own (`SvalWebDriver`).
        svalWebDriver: {
          headingLevel: 2,
          icon: "command",
          controlAttrs: {
            label: text("agents-webdriver-heading"),
            searchkeywords: "webdriver automation cookies logins",
          },
          items: [
            {
              id: "svalWebDriverCookies",
              controlAttrs: {
                id: "sval-webdriver-cookies",
                label: text("agents-webdriver-cookies-switch"),
                description: text("agents-webdriver-cookies-description"),
              },
            },
          ],
        },
      });
    },

    /**
     * Wires the category once the page has drawn.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      const els = (this._els = {
        agentsStatus: this._agentsStatusLine("sval-agents-status"),
        agentsOff: byId("sval-agents-off"),
        agentsLoading: byId("sval-agents-loading"),
        agentsEmpty: this._emptyState(
          text("agents-list-empty-title"),
          text("agents-list-empty-body")
        ),
        agentsMessage: this._statusLine({ id: "sval-agents-message" }),
        agentsList: byId("sval-agents-list"),
        clientsList: byId("sval-agent-clients-list"),
        clientsGnome: this._gnomeNote(),
        clientsMessage: this._statusLine({ id: "sval-agent-clients-message" }),
        clientsPath: byId("sval-agent-clients-path"),
        clientsJson: byId("sval-agent-clients-json"),
        agentPage: byId("sval-agent-page"),
        agentCards: byId("sval-agent-cards"),
        // The editor is drawn afresh on each change, so its status line and
        // its search's count are kept across draws, and speak each message
        // once.
        agentSaid: this._statusLine({ id: "sval-agent-said" }),
        agentFound: this._statusLine({ id: "sval-agent-rules-found" }),
      });
      window.SvalSettingsPage.markupParts
        .get("svalAgentsStatus")
        .append(els.agentsStatus);
      els.agentsEmpty.id = "sval-agents-empty";
      els.agentsEmpty.hidden = true;
      els.agentsList.before(els.agentsEmpty, els.agentsMessage);
      els.clientsGnome.id = "sval-agent-clients-gnome";
      els.clientsGnome.hidden = true;
      els.clientsList.before(els.clientsGnome, els.clientsMessage);
      // The setup instructions' summary shows the mark of each app they
      // cover.
      byId("sval-agent-clients-setup").marks = [
        ...new Set(
          lazy.CLIENTS.map(client =>
            lazy.brandURL(lazy.agentBrandOf(client.label))
          ).filter(Boolean)
        ),
      ];

      this._initAgentPage();
      this._initTailnet(lifetime);
      for (const [id, field] of [
        ["sval-agent-clients-copy-path", els.clientsPath],
        ["sval-agent-clients-copy-json", els.clientsJson],
      ]) {
        const button = byId(id);
        button.addEventListener("click", () =>
          this._copyClientText(field, button)
        );
      }
      // A pref observer rather than a read on focus: about:config can move
      // access while this page is on screen.
      const redraw = () => this._describeAgents();
      lifetime.pref(lazy.SvalAgents.PREF, redraw);
      lifetime.pref(lazy.SvalAgents.PAGE_TOOLS_PREF, redraw);
      // And whether the listener could start, which it says once it has tried.
      lifetime.topic(lazy.SvalAgents.STATE_TOPIC, redraw);

      this._describeAgents();
      // The setup instructions open with the page while it lists no agent.
      byId("sval-agent-clients-setup").open = !this._pairedAgents(
        lazy.SvalAgents.store
      ).length;
      this._drawClients();
    },

    /**
     * The note about windows on GNOME: one sentence, with the command it
     * names as code.
     *
     * @returns {Element}
     */
    _gnomeNote() {
      const command =
        "gsettings set org.gnome.desktop.wm.preferences focus-new-windows strict";
      const [before, after] = text("agents-clients-gnome", { command }).split(
        command
      );
      return this._notice(
        "note",
        {},
        htmlElement(
          document,
          "p",
          {},
          before,
          htmlElement(document, "code", {}, command),
          after
        )
      );
    },

    /**
     * A status line in Agent access's look: a mark of whether agents can
     * connect, then the words.
     *
     * @param {string} id
     * @returns {Element}
     */
    _agentsStatusLine(id) {
      const line = this._statusLine({ id });
      line.classList.add("sval-agents-status");
      return line;
    },

    /**
     * Says `words` on a line `_agentsStatusLine` made, with its mark for
     * `state`.
     *
     * @param {Element} line
     * @param {"on"|"off"|"problem"} state
     * @param {string} words
     */
    _sayAgentsStatus(line, state, words) {
      line.dataset.state = state;
      this._say(line, words);
    },

    /**
     * @param {SvalAgentStore|null} store
     * @returns {object[]} The agents the list shows: every pairing but
     *   Tailscale access's, which its own card shows.
     */
    _pairedAgents(store) {
      const tailnet = store?.unattendedAgent()?.agentId;
      return (store?.agents() ?? []).filter(a => a.agentId !== tailnet);
    },

    /**
     * The AI apps Sval can add itself to, each with what its entry holds and
     * the one action that changes it, and the shim's path and JSON for any
     * other app. An entry Sval wrote for an install that has moved is shown
     * as moved, and only its Connect rewrites it, as only Fix rewrites a
     * broken one: another app's settings change only when the user asks.
     */
    async _drawClients() {
      const els = this._els;
      const shim = lazy.SvalAgentClients.shimPath();
      els.clientsPath.value = shim;
      els.clientsJson.value = lazy.SvalAgentClients.snippet(shim);
      els.clientsGnome.hidden = !lazy.SvalAgentClients.opensInFrontOnGnome();
      const list = els.clientsList;
      // Each app has its row before its settings are read, so the cards
      // below the list keep their place when the answer comes.
      if (!list.children.length) {
        list.replaceChildren(
          ...lazy.CLIENTS.map(({ id, label }) =>
            this._clientRow({ id, label, state: "reading" })
          )
        );
      }
      let clients;
      try {
        clients = await lazy.SvalAgentClients.list();
      } catch (err) {
        lazy.SvalLog.warn(
          `reading AI apps' settings failed: ${lazy.SvalLog.errorName(err)}`
        );
        clients = [];
      }
      this._keepFocus(list, () =>
        list.replaceChildren(...clients.map(client => this._clientRow(client)))
      );
    },

    /**
     * @param {object} client As `SvalAgentClients.list` gives it.
     * @returns {Element}
     */
    _clientRow(client) {
      const words = {
        none: text("agents-client-none"),
        connected: text("agents-client-connected"),
        changed: text("agents-client-changed"),
        moved: text("agents-client-moved"),
        broken: text("agents-client-broken"),
      };
      let note = words[client.state];
      let state = client.state;
      const reading = state === "reading";
      if (reading) {
        note = "";
      } else if (!client.available) {
        note = text("agents-client-missing");
        state = "missing";
      } else if (client.problem) {
        note = text("agents-client-unreadable");
        state = "unreadable";
      }
      const row = htmlElement(
        document,
        "sval-row",
        { className: "sval-agent-client", dataset: { state } },
        this._appMark(client.label),
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-label" },
            client.label
          ),
          htmlElement(document, "span", { className: "sval-note" }, note)
        )
      );
      if (!reading && client.available && !client.problem) {
        const connected = client.state === "connected";
        let action = connected ? "disconnect" : "connect";
        if (client.state === "broken") {
          action = "fix";
        }
        const [word, named] = CLIENT_ACTIONS[action];
        const button = htmlElement(
          document,
          "sval-button",
          {
            slot: "end",
            type: connected ? "secondary" : "primary",
            size: "small",
            dataset: { svalKey: `client:${client.id}` },
            attrs: {
              "aria-label": text(named, { app: client.label }),
            },
          },
          text(word)
        );
        button.addEventListener("click", () =>
          this._changeClient(client, connected ? "disconnect" : "connect")
        );
        row.append(button);
      }
      return row;
    },

    /**
     * The mark of the app `label` names, or Sval's robot for an app with no
     * mark of its own, before the app's name. It is decorative, since the
     * name follows.
     *
     * @param {string} label
     * @returns {Element}
     */
    _appMark(label) {
      return htmlElement(document, "img", {
        className: "sval-app-mark",
        src: lazy.agentMarkURL(lazy.agentBrandOf(label)),
        alt: "",
      });
    },

    /**
     * Says `words` in the clients card's status line, and which message it
     * is as the line's `data-state`.
     *
     * @param {string} state
     * @param {string} words
     */
    _sayClients(state, words) {
      this._els.clientsMessage.dataset.state = state;
      this._say(this._els.clientsMessage, words);
    },

    /**
     * Connects or disconnects one app, and says what to do next.
     *
     * @param {object} client
     * @param {"connect"|"disconnect"} action
     */
    async _changeClient(client, action) {
      try {
        await lazy.SvalAgentClients[action](client.id);
        this._sayClients(
          `${action}ed`,
          text(
            action === "connect"
              ? client.saysConnected
              : client.saysDisconnected
          )
        );
      } catch (err) {
        lazy.SvalLog.warn(
          `changing an AI app's settings failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._sayClients(
          "not-changed",
          text("agents-client-not-changed", { app: client.label })
        );
      }
      await this._drawClients();
    },

    /**
     * Copies a read-only field's text, which its button says it did, or
     * selects the text when copying fails.
     *
     * @param {Element} field A `sval-field`.
     * @param {Element} button The `sval-button` that copies it.
     */
    _copyClientText(field, button) {
      try {
        Cc["@mozilla.org/widget/clipboardhelper;1"]
          .getService(Ci.nsIClipboardHelper)
          .copyString(field.value);
        button.showDone(text("agents-copied"));
      } catch (err) {
        lazy.SvalLog.warn(
          `copying sval-mcp's configuration failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._sayClients("not-copied", text("agents-copy-failed"));
        field.focus();
        field.select();
      }
    },

    /**
     * Redraws what agent access decides: the status line, and the paired
     * agents while a store is open.
     */
    _describeAgents() {
      const els = this._els;
      const enabled = Services.prefs.getBoolPref(lazy.SvalAgents.PREF, false);
      const problem = enabled ? lazy.SvalAgents.problem : null;
      const store = enabled ? lazy.SvalAgents.store : null;
      const agents = this._pairedAgents(store);

      const status = els.agentsStatus;
      status.dataset.problem = problem ?? "";
      if (problem) {
        this._sayAgentsStatus(status, "problem", agentsProblemText(problem));
      } else if (!enabled) {
        this._sayAgentsStatus(status, "off", text("agents-status-off"));
      } else {
        let words = text("agents-status-on");
        if (store) {
          words = agents.length
            ? text("agents-status-on-paired", { count: agents.length })
            : text("agents-status-on-none");
        }
        this._sayAgentsStatus(status, "on", words);
      }

      if (!store) {
        // Nothing is open to edit, so nothing stays open.
        this._leaveAgentPage();
        this._agentView = {
          ...this._agentView,
          open: null,
          adding: null,
          msg: "",
          undo: null,
          listMsg: "",
          recent: new Map(),
        };
        document
          .querySelector(
            `dialog.sval-confirm[data-state="${UNPAIR_STATE}"][open]`
          )
          ?.close();
      }
      els.agentsOff.hidden = enabled;
      els.agentsLoading.hidden = !enabled || !!store || !!problem;
      els.agentsEmpty.hidden = !store || !!agents.length;
      this._say(els.agentsMessage, store ? this._agentView.listMsg : "");
      this._drawAgents(store, agents);
      this._drawTailnet();
    },

    /**
     * Draws one row per agent, and the page of the agent whose page shows.
     * The focused control is found again by its `data-sval-key` after the
     * redraw, so a change made from it keeps the caret where it was.
     *
     * @param {SvalAgentStore|null} store
     * @param {object[]} agents `store.agents()`.
     * @param {boolean} [force] Redraw even if nothing the list shows changed.
     */
    _drawAgents(store, agents, force = false) {
      const list = this._els.agentsList;
      const workspaces = this._agentWorkspaces();
      const policies = agents.map(a => store.policyOf(a.agentId));
      const drawn = JSON.stringify([
        agents,
        policies,
        workspaces,
        this._pageToolsOn(),
      ]);
      if (!force && drawn === this._agentsDrawn) {
        return;
      }
      this._agentsDrawn = drawn;

      this._keepFocus(list, () =>
        list.replaceChildren(
          ...agents.map((agent, i) =>
            this._agentRow(agent, policies[i], workspaces)
          )
        )
      );
      this._drawAgentPage(agents, policies);
    },

    /**
     * Wires the agent page's own controls, and leaves it when the address,
     * the category or the category's button does.
     */
    _initAgentPage() {
      const head = this._subPageHead({
        id: "sval-agent",
        back: text("agents-page-back"),
        onBack: () => this._backToAgents(),
      });
      this._els.agentPage.prepend(head);
      this._els.agentTitle = head.querySelector("h1");
      window.SvalSettingsPage.registerParts(CATEGORY, {
        show: part => {
          if (part) {
            this._openAgentPage(part);
          } else if (this._agentView.open) {
            this._showAgentList(this._leaveAgentPage());
          }
        },
        hide: () => this._leaveAgentPage(),
      });
    },

    /**
     * @param {string} agentId
     * @returns {string} The subcategory that shows the agent's page.
     */
    _agentSubcategory(agentId) {
      return `${AGENT_SUBCATEGORY}${new URLSearchParams({ id: agentId })}`;
    },

    /**
     * Shows an agent's page from inside Settings, as a new history entry.
     *
     * @param {string} agentId
     */
    showAgent(agentId) {
      if (this._agentView.open === agentId) {
        return;
      }
      window.SvalSettingsPage.open(CATEGORY, this._agentSubcategory(agentId));
    },

    /**
     * Opens the agent's page the address names. An agent no open store
     * lists shows the list.
     *
     * @param {string} subcategory `agent?id=…`.
     */
    _openAgentPage(subcategory) {
      const id = subcategory.startsWith(AGENT_SUBCATEGORY)
        ? new URLSearchParams(subcategory.slice(AGENT_SUBCATEGORY.length)).get(
            "id"
          )
        : null;
      const store = lazy.SvalAgents.store;
      const agent = id && store?.agents().find(a => a.agentId === id);
      if (!agent) {
        this._showAgentList(this._leaveAgentPage());
        return;
      }
      const hash = `#${CATEGORY}-${this._agentSubcategory(id)}`;
      if (location.hash !== hash) {
        history.replaceState(history.state, "", hash);
      }
      this._afterLeave = null;
      if (this._agentView.open !== id) {
        this._agentView = {
          ...this._agentView,
          open: id,
          expanded: new Set(),
          q: "",
          filt: "all",
          showAll: false,
          adding: null,
          msg: "",
          said: "",
          undo: null,
        };
      }
      const els = this._els;
      els.agentPage.hidden = false;
      els.agentPage.closest(".sval-settings-pane").dataset.subPage = "";
      document.querySelector("title").removeAttribute("data-l10n-id");
      document.title = text("agents-page-title", { agent: agent.label });
      this._redrawAgents();
      els.agentTitle.focus({ preventScroll: true });
      els.agentPage.scrollIntoView({ block: "start" });
    },

    /**
     * Hides the agent's page, if it shows, and gives the category its
     * sections back.
     *
     * @returns {?string} The agent the page showed.
     */
    _leaveAgentPage() {
      const els = this._els;
      const id = this._agentView.open;
      if (!els?.agentPage || !id) {
        return null;
      }
      this._agentView = {
        ...this._agentView,
        open: null,
        adding: null,
        msg: "",
        undo: null,
      };
      els.agentPage.hidden = true;
      delete els.agentPage.closest(".sval-settings-pane").dataset.subPage;
      els.agentCards.replaceChildren();
      this._say(els.agentSaid, "");
      this._say(els.agentFound, "");
      if (isAgentHash(location.hash)) {
        history.replaceState(history.state, "", `#${CATEGORY}`);
      }
      document.l10n.setAttributes(
        document.querySelector("title"),
        "settings-page-title"
      );
      return id;
    },

    /**
     * Back, from the button or the breadcrumb: to the entry before when the
     * page made one, whose `hashchange` leaves the page; otherwise straight
     * to the list.
     */
    _backToAgents() {
      window.SvalSettingsPage.back(CATEGORY);
    },

    /**
     * The category, with focus on what asked to leave the page for it, or on
     * the agent's link when the list still has it.
     *
     * @param {?string} agentId The agent the page showed.
     */
    _showAgentList(agentId) {
      const after = this._afterLeave;
      this._afterLeave = null;
      if (after) {
        after();
        return;
      }
      const els = this._els;
      (
        (agentId &&
          els.agentsList.querySelector(
            `[data-agent-id="${CSS.escape(agentId)}"]`
          )) ||
        els.agentPage
          .closest(".sval-settings-pane")
          .querySelector(".sval-pane-title")
      )?.focus();
    },

    /**
     * The page of the agent whose page shows: its name and its
     * permissions. An agent unpaired while its page shows takes
     * the page with it.
     *
     * @param {object[]} agents
     * @param {object[]} policies
     */
    _drawAgentPage(agents, policies) {
      const id = this._agentView.open;
      if (!id) {
        return;
      }
      const at = agents.findIndex(a => a.agentId === id);
      if (at === -1) {
        this._showAgentList(this._leaveAgentPage());
        return;
      }
      const agent = agents[at];
      const els = this._els;
      this._setText(els.agentTitle, agent.label);
      els.agentTitle.style.setProperty(
        "--sval-pane-icon",
        `url("${lazy.agentMarkURL(lazy.agentBrandOf(agent.label))}")`
      );
      const unpair = htmlElement(
        document,
        "sval-button",
        { type: "danger", dataset: { svalKey: `page-unpair:${id}` } },
        text("agents-page-unpair", { agent: agent.label })
      );
      unpair.addEventListener("click", () => this.askToUnpair(agent));
      this._keepFocus(els.agentCards, () =>
        els.agentCards.replaceChildren(
          htmlElement(
            document,
            "section",
            {
              className: "sval-card sval-site-card",
              attrs: { "aria-label": text("agents-page-permissions") },
            },
            this._agentEditor(agent, policies[at])
          ),
          htmlElement(
            document,
            "section",
            {
              className: "sval-card sval-site-card",
              attrs: { "aria-label": text("agents-page-unpair-section") },
            },
            htmlElement(
              document,
              "p",
              { className: "sval-note" },
              text("agents-page-unpair-note")
            ),
            unpair
          )
        )
      );
    },

    /** Redraws the list from the open store, whatever it was drawn from. */
    _redrawAgents() {
      const store = lazy.SvalAgents.store;
      this._drawAgents(store, this._pairedAgents(store), true);
    },

    /**
     * Each workspace's name and colour, by id, from the profile's panel. An
     * agent's workspace has no colour of its own (agent-control spec §6), so
     * it draws in the muted ink.
     *
     * @returns {object} `{[id]: {name, color}}`, `color` a CSS colour or null.
     */
    _agentWorkspaces() {
      const panel = profilePanel();
      if (!panel) {
        return {};
      }
      const workspaces = {};
      for (const item of lazy.SvalPanelModel.switcherItems(panel.nodes, null)) {
        const color =
          item.color && !item.agent ? lazy.SvalColor.markOf(item.color) : null;
        workspaces[item.id] = {
          name: item.name || text("agents-workspace-untitled"),
          color,
        };
      }
      return workspaces;
    },

    /**
     * Asks whether to unpair `agent`, and with it, when it has Workspaces,
     * whether to delete them. `SvalAgents.unpair` removes its record and
     * policy and closes its connections.
     *
     * @param {object} agent
     */
    async askToUnpair(agent) {
      this._agentView = {
        ...this._agentView,
        adding: null,
        listMsg: "",
      };
      this._say(this._els.agentsMessage, "");
      this._redrawAgents();
      const workspaces = this._agentWorkspaces();
      const held = agent.workspaces.filter(w => workspaces[w.workspaceId]);
      const { ok, checked } = await this._confirm({
        title: text("agents-unpair-title", { agent: agent.label }),
        body: text("agents-unpair-body", { agent: agent.label }),
        ok: text("agents-unpair-ok"),
        tone: "danger",
        state: UNPAIR_STATE,
        checkbox: held.length
          ? {
              label: text("agents-unpair-delete-workspaces", {
                count: held.length,
              }),
              checked: true,
            }
          : null,
      });
      if (!ok || !lazy.SvalAgents.store) {
        return;
      }
      const deleteWorkspaces = !!held.length && checked;
      if (await lazy.SvalAgents.unpair(agent.agentId, { deleteWorkspaces })) {
        this._agentView.listMsg = text("agents-unpaired", {
          agent: agent.label,
        });
        this._agentView.recent.delete(agent.agentId);
      }
      this._describeAgents();
    },
  };

  window.SvalAgentsSettings = Object.assign(
    {},
    window.SvalSettingsUI,
    SvalAgentsSettings
  );
}
