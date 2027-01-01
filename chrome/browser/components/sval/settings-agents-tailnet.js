/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Agents category's Agent access through Tailscale card (tailnet agents
 * spec §4 to §6): the switch, which turns access on with the defaults; the
 * sign-in, in a page's popup window; once the node is signed in, its address
 * and each app's setup instructions for it, who may connect, picked from the
 * people, tags and devices on the tailnet, what agents can do, one entry per
 * app and device that has connected, and Advanced's site lists. Every
 * setting is edited in the card, and each change is saved at once in one
 * write (`SvalTailnet.setSettings`).
 *
 * The helper reports through `SvalTailnet.status()`, a file it rewrites, so
 * the card reads it again while Tailscale access is on.
 *
 * Nothing here logs a login, a device, a tag, a site, an address or the
 * sign-in link (CONTRIBUTING.md rule 10).
 *
 * `settings-page.mjs` loads this as a classic script after
 * `settings-agents.js`; it adds its methods to `SvalAgentsSettings`.
 */

"use strict";

{
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/agents.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    brandURL: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
    ConfigNotWrittenError:
      "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    CONTROL_TOPIC:
      "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs",
    DEFAULT_ALLOWED: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    DEFAULT_RULES: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    openSignInWindow: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    isWorkspaceStopped:
      "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs",
    siteOfTyped: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    stopWorkspace:
      "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs",
    SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
    SvalSerialQueue:
      "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs",
    SvalTailnet: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
    SvalMacWindowOrder:
      "moz-src:///browser/components/sval/SvalMacWindowOrder.sys.mjs",
  });

  /**
   * How often the card reads the helper's report while access is on, and
   * while the node is signing in or connecting, when the owner waits on it.
   */
  const STATUS_POLL_MS = 2000;
  const CONNECTING_POLL_MS = 500;

  /**
   * While Sign In to Tailscale waits for the helper's sign-in link: how
   * often it reads the helper's report, and how long it waits in all.
   */
  const SIGN_IN_POLL_MS = 250;
  const SIGN_IN_WAIT_MS = 30_000;

  /** The apps the setup instructions cover, by their `agent-brands/` mark. */
  const APP_MARKS = ["claudecode", "cursor", "codex"];

  /** The warnings spec §4 puts beside the entries that widen access. */
  const tagWarning = () => text("agents-tailnet-tag-warning");
  const userWarning = () => text("agents-tailnet-user-warning");

  /** What agents can do on every site (spec §5), as the card offers it. */
  const accessLevels = () => [
    [
      "full",
      text("agents-tailnet-access-full"),
      text("agents-tailnet-access-full-description"),
    ],
    [
      "read-only",
      text("agents-tailnet-access-read-only"),
      text("agents-tailnet-access-read-only-description"),
    ],
  ];

  /** The levels a site of its own can hold, as the card names them. */
  const siteAccessLevels = () =>
    accessLevels().map(([level, label]) => [level, label]);

  /** What a site of its own answers beside its level, each Allow or Deny. */
  const siteAnswers = () => [
    ["downloads", text("agents-tailnet-dialog-downloads")],
    ["uploads", text("agents-tailnet-dialog-uploads")],
    ["devtools", text("agents-tailnet-dialog-devtools")],
  ];

  /**
   * @param {string} level What the card calls the site's access.
   * @param {{downloads: boolean, devtools: boolean,
   *   uploadsFolder: string|null}} entry A site of its own.
   * @returns {string} The site's settings in one sentence, naming only
   *   what agents may do beside the level.
   */
  function siteSummary(level, entry) {
    const allowed = [
      entry.downloads && text("agents-tailnet-site-can-download"),
      entry.uploadsFolder &&
        text("agents-tailnet-site-can-upload", { folder: entry.uploadsFolder }),
      entry.devtools && text("agents-tailnet-site-can-devtools"),
    ].filter(Boolean);
    return allowed.length
      ? text("agents-tailnet-site-summary", {
          level,
          allowed: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
            type: "conjunction",
          }).format(allowed),
        })
      : text("agents-tailnet-site-summary-none", { level });
  }

  /**
   * @param {string} dnsName The node's name on the tailnet.
   * @returns {string} The address an app reaches Sval's MCP server at.
   */
  const addressOf = dnsName => `https://${dnsName}/mcp`;

  /**
   * @param {string} [dnsName] The node's name on the tailnet.
   * @returns {string} The tailnet's name: what follows the node's own label,
   *   such as `example.ts.net`, or "" before the node has a name.
   */
  const tailnetOf = dnsName => dnsName?.split(".").slice(1).join(".") ?? "";

  /**
   * What each app needs to reach `url`: Claude Code's command
   * (https://code.claude.com/docs/en/mcp), Cursor's `mcp.json` entry, a
   * server under `mcpServers` named by its `url`, Codex's `config.toml`
   * table (https://learn.chatgpt.com/docs/extend/mcp), and for an app that
   * runs only local servers, `mcp-remote`, which bridges one to a remote
   * server.
   *
   * @param {string} url
   * @returns {{id: string, label: string, note: string, text: string}[]}
   */
  function appConfigs(url) {
    return [
      {
        id: "claude-code",
        label: "Claude Code",
        note: text("agents-tailnet-app-claude-code-note"),
        text: `claude mcp add --transport http sval ${url}`,
      },
      {
        id: "cursor",
        label: "Cursor",
        note: text("agents-tailnet-app-cursor-note"),
        text: JSON.stringify({ mcpServers: { sval: { url } } }, null, 2),
      },
      {
        id: "codex",
        label: "Codex",
        note: text("agents-tailnet-app-codex-note"),
        text: `[mcp_servers.sval]\nurl = "${url}"`,
      },
      {
        id: "other",
        label: text("agents-tailnet-app-other"),
        note: text("agents-tailnet-app-other-note"),
        text: `npx mcp-remote ${url}`,
      },
    ];
  }

  /**
   * @param {object} entry An allowed-list entry (spec §4).
   * @returns {string} The key that tells entries apart.
   */
  const entryKey = entry =>
    `${entry.kind}:${entry.id ?? entry.tag ?? entry.login ?? ""}`.replace(
      /:$/,
      ""
    );

  /**
   * One entry a dropdown of who can connect offers.
   *
   * @typedef {object} WhoLine
   * @property {object} entry As the allowed list holds it.
   * @property {string} label What its item in the menu and, picked alone,
   *   the dropdown's button say.
   */

  /**
   * Who can connect, from the devices the helper sees (`status.json`'s
   * peers) and the entries the allowed list holds, so an entry for a tag,
   * person or device the tailnet no longer has still shows.
   *
   * @param {object[]} peers
   * @param {object[]} allowed
   * @param {string} [login] The login the node signed in as.
   * @returns {{people: WhoLine[], devices: WhoLine[]}} The owner, each
   *   other person and each tag, which stands for its devices since a tagged
   *   device has no person; and each device apart.
   */
  function whoLines(peers, allowed, login) {
    const tags = new Map();
    const users = new Map();
    const devices = new Map();
    for (const peer of peers) {
      for (const tag of peer.tags ?? []) {
        tags.set(tag, (tags.get(tag) ?? 0) + 1);
      }
      // A device shared in from another tailnet can be the owner's own,
      // under the owner's login, which "You" already stands for.
      if (
        peer.user &&
        !peer.owner &&
        peer.user !== login &&
        !users.has(peer.user)
      ) {
        users.set(peer.user, peer.userName || "");
      }
      if (peer.id) {
        devices.set(peer.id, peer.name || peer.id);
      }
    }
    for (const entry of allowed) {
      if (entry.kind === "tag" && !tags.has(entry.tag)) {
        tags.set(entry.tag, 0);
      } else if (entry.kind === "user" && !users.has(entry.login)) {
        users.set(entry.login, "");
      } else if (entry.kind === "device" && !devices.has(entry.id)) {
        devices.set(entry.id, entry.name || entry.id);
      }
    }
    return {
      people: [
        {
          entry: { kind: "owner" },
          label: login
            ? text("agents-tailnet-who-you-login", { login })
            : text("agents-tailnet-who-you"),
        },
        ...[...users].map(([user, name]) => ({
          entry: { kind: "user", login: user },
          label: name ? `${name} (${user})` : user,
        })),
        ...[...tags].map(([tag, count]) => {
          const named = { tag: tag.replace(/^tag:/, ""), count };
          // A tag the tailnet no longer has counts nothing worth showing.
          return {
            entry: { kind: "tag", tag },
            label: count
              ? text("agents-tailnet-who-tag-count", named)
              : text("agents-tailnet-who-tag", named),
          };
        }),
      ],
      devices: [...devices].map(([id, name]) => ({
        entry: { kind: "device", name, id },
        label: name,
      })),
    };
  }

  /**
   * What a dropdown of who can connect shows on its button: the one entry
   * picked, or how many people, tags and devices are.
   *
   * @param {WhoLine[]} picked Its entries the allowed list holds.
   * @param {string} empty What it says with none picked.
   * @returns {string}
   */
  function pickedSummary(picked, empty) {
    if (!picked.length) {
      return empty;
    }
    if (picked.length === 1) {
      return picked[0].label;
    }
    const of = (...kinds) =>
      picked.filter(line => kinds.includes(line.entry.kind)).length;
    const people = of("owner", "user");
    const tags = of("tag");
    const devices = of("device");
    const [first, second, third] = [
      people && text("agents-tailnet-picked-people", { count: people }),
      tags && text("agents-tailnet-picked-tags", { count: tags }),
      devices && text("agents-tailnet-picked-devices", { count: devices }),
    ].filter(Boolean);
    if (third) {
      return text("agents-tailnet-picked-three", { first, second, third });
    }
    return second
      ? text("agents-tailnet-picked-two", { first, second })
      : first;
  }

  const SvalAgentsTailnet = {
    /** What the card was last drawn from, so a draw that changes nothing is skipped. */
    _tailnetDrawn: null,

    /** The draw in progress, so draws never overlap. */
    _tailnetDrawing: null,

    /** Whether a draw was asked for while one was running. */
    _tailnetAgain: false,

    /** Whether the switch is turning access on or off. */
    _tailnetBusy: false,

    /** The timer that reads the helper's report again, while access is on. */
    _tailnetPoll: null,

    /** How often `_tailnetPoll` reads the report. */
    _tailnetPollEvery: 0,

    /** Whether the node has been seen signed in (`_tailnetHasSignedIn`). */
    _tailnetSignedIn: false,

    /** Whether Sign In to Tailscale is waiting for the sign-in link. */
    _tailnetSigningIn: false,

    /** The sign-in window the card opened, until it closes. */
    _tailnetSignInWindow: null,

    /**
     * Whether a dropdown of who can connect is open. The card is drawn
     * again once it closes, so its button stays where the menu hangs from.
     */
    _tailnetMenuOpen: false,

    /** Whether the page has gone, which ends a wait for the sign-in link. */
    _tailnetGone: false,

    /**
     * Saves changes one after another, each on the settings the one before
     * it saved. Made on first use, as the module loads lazily.
     */
    _tailnetSaving: null,

    /**
     * Reads the helper's report every `every` ms while `on`, and stops
     * reading it otherwise.
     *
     * @param {boolean} on
     * @param {number} [every]
     */
    _pollTailnet(on, every = STATUS_POLL_MS) {
      if (this._tailnetPoll && (!on || this._tailnetPollEvery !== every)) {
        clearInterval(this._tailnetPoll);
        this._tailnetPoll = null;
      }
      if (on && !this._tailnetPoll) {
        this._tailnetPollEvery = every;
        this._tailnetPoll = setInterval(() => this._drawTailnet(), every);
      }
    },

    /** Whether the switch shows Tailscale access on. */
    _tailnetShown: false,

    /**
     * Declares the switch, which shows whether Tailscale access is on. A
     * flip asks Tailscale access to change (`_flipTailnet`), and the switch
     * moves once the change lands. Nested under agent access, it can be
     * changed only while access is on.
     */
    _addTailnetSetting() {
      const { Preferences } = window;
      if (Preferences.getSetting("svalTailnet")) {
        return;
      }
      Preferences.addSetting({
        id: "svalTailnet",
        deps: ["svalAgentsEnabled"],
        get: () => this._tailnetShown,
        set: on => {
          this._flipTailnet(on);
          return this._tailnetShown;
        },
        disabled: () => this._tailnetBusy,
        getControlConfig: (config, { svalAgentsEnabled }) =>
          svalAgentsEnabled.value
            ? config
            : {
                ...config,
                controlAttrs: {
                  ...config.controlAttrs,
                  description: text(
                    this._tailnetShown
                      ? "agents-tailnet-switch-off-kept"
                      : "agents-tailnet-switch-off"
                  ),
                },
              },
      });
    },

    /** Has the switch read Tailscale access again. */
    _showTailnetSwitch() {
      window.Preferences.getSetting("svalTailnet")?.onChange();
    },

    /**
     * Wires the card once the page has drawn.
     *
     * @param {SvalScope} lifetime
     */
    _initTailnet(lifetime) {
      const byId = id => document.getElementById(id);
      Object.assign(this._els, {
        tailnetTop: byId("sval-tailnet-top"),
        tailnetDetails: byId("sval-tailnet-details"),
        tailnetBody: byId("sval-tailnet-body"),
        tailnetMessage: this._statusLine({ id: "sval-tailnet-message" }),
        tailnetConnected: this._agentsStatusLine("sval-tailnet-connected"),
      });
      this._els.tailnetConnected.hidden = true;
      this._els.tailnetDetails.hidden = true;
      this._els.tailnetTop.before(
        this._els.tailnetConnected,
        this._els.tailnetMessage
      );
      const redraw = () => this._drawTailnet();
      lifetime.add(lazy.SvalAgents.addChangeListener(redraw));
      lifetime.topic(lazy.CONTROL_TOPIC, redraw);
      lifetime.add(() => this._pollTailnet(false));
      lifetime.add(() => {
        this._tailnetGone = true;
        // Only this page closes the sign-in window once the node signs in,
        // so the window goes with the page.
        if (this._tailnetSignInWindow && !this._tailnetSignInWindow.closed) {
          this._tailnetSignInWindow.close();
        }
        this._tailnetSignInWindow = null;
      });
      redraw();
    },

    /**
     * Says what a change did, or why it failed, under the switch.
     *
     * @param {string} which What went wrong, as the line's `data-error`, or
     *   "" when nothing did.
     * @param {string} words
     */
    _sayTailnet(which, words) {
      const line = this._els.tailnetMessage;
      line.dataset.error = which;
      this._say(line, words);
    },

    /**
     * Redraws the card from Tailscale access, the helper's report and the
     * agents' store. A redraw asked for while one runs runs after it.
     *
     * @returns {Promise<void>}
     */
    _drawTailnet() {
      if (this._tailnetDrawing) {
        this._tailnetAgain = true;
        return this._tailnetDrawing;
      }
      this._tailnetDrawing = (async () => {
        do {
          this._tailnetAgain = false;
          try {
            await this._drawTailnetOnce();
          } catch (err) {
            lazy.SvalLog.warn(
              `drawing Tailscale access failed: ${lazy.SvalLog.errorName(err)}`
            );
          }
        } while (this._tailnetAgain);
        this._tailnetDrawing = null;
      })();
      return this._tailnetDrawing;
    },

    /**
     * @returns {Promise<object>} What the card draws: whether agent access
     *   has a store open, whether Tailscale access is on, the helper's
     *   report, whether the node has signed in before, the rules and allowed
     *   list, and the entries.
     */
    async _readTailnet() {
      const store = lazy.SvalAgents.store;
      const tailnet = lazy.SvalTailnet;
      if (!store) {
        // While agent access is off Tailscale access is paused with its
        // settings kept, so the switch still turns it off and erases them.
        // Before agent access has started there is no store to ask.
        return { store: false, on: await tailnet.isOn().catch(() => false) };
      }
      const on = await tailnet.isOn();
      if (!on) {
        return { store: true, on };
      }
      const [status, settings] = await Promise.all([
        tailnet.status(),
        tailnet.settings(),
      ]);
      const signedIn = await this._tailnetHasSignedIn(status);
      return {
        store: true,
        on,
        status,
        settings,
        signedIn,
        entries: this._tailnetEntries(store),
      };
    },

    /**
     * Whether the node has signed in since access was last turned on. The
     * node's state is read only while the helper reports neither a sign-in
     * nor a running node, the one state whose card it decides, and not
     * again until the switch is flipped, since every turn-on and turn-off
     * deletes the sign-in.
     *
     * @param {object} status As `SvalTailnet.status()` gives it.
     * @returns {Promise<boolean>}
     */
    async _tailnetHasSignedIn(status) {
      if (this._tailnetSignedIn || status.state === "running") {
        this._tailnetSignedIn = true;
        return true;
      }
      if (status.state === "needs_login" || status.state === "failed") {
        return false;
      }
      try {
        this._tailnetSignedIn = await lazy.SvalTailnet.hasSignedIn();
      } catch (err) {
        // A state that can't be read is the helper's to report, so the card
        // waits for the helper as it would for a node that signed in.
        lazy.SvalLog.warn(
          `reading the Tailscale node's state failed: ${lazy.SvalLog.errorName(err)}`
        );
        return true;
      }
      return this._tailnetSignedIn;
    },

    /**
     * One entry per app and device that has connected (spec §6), from the
     * `caller` each of the pairing's workspaces keeps, each with the
     * workspaces the profile still has.
     *
     * @param {SvalAgentStore} store
     * @returns {{name: string, workspaceIds: string[], stopped: boolean}[]}
     */
    _tailnetEntries(store) {
      const pairing = store.unattendedAgent();
      const agent = pairing
        ? store.agents().find(a => a.agentId === pairing.agentId)
        : null;
      const shown = this._agentWorkspaces();
      const entries = new Map();
      for (const workspace of agent?.workspaces ?? []) {
        const caller = workspace.caller;
        if (!caller) {
          continue;
        }
        const name = text("agents-tailnet-entry-name", {
          client: caller.client,
          device: caller.device,
        });
        if (!entries.has(name)) {
          entries.set(name, { name, workspaceIds: [] });
        }
        if (shown[workspace.workspaceId]) {
          entries.get(name).workspaceIds.push(workspace.workspaceId);
        }
      }
      return [...entries.values()].map(entry => ({
        ...entry,
        stopped:
          !!entry.workspaceIds.length &&
          entry.workspaceIds.every(id => lazy.isWorkspaceStopped(id)),
      }));
    },

    async _drawTailnetOnce() {
      const seen = await this._readTailnet();
      // While the owner waits for the node, the card reads it often.
      const waiting =
        !!seen.on &&
        (seen.status?.state !== "running" || !seen.status?.dnsName);
      this._pollTailnet(
        !!seen.on,
        waiting ? CONNECTING_POLL_MS : STATUS_POLL_MS
      );
      if (seen.status?.state === "running") {
        this._closeSignInWindow();
      }
      if (this._tailnetMenuOpen) {
        return;
      }
      const drawn = JSON.stringify([
        seen,
        this._tailnetBusy,
        this._tailnetSigningIn,
      ]);
      if (drawn === this._tailnetDrawn) {
        return;
      }
      this._tailnetDrawn = drawn;
      const els = this._els;
      this._tailnetShown = !!seen.on;
      this._showTailnetSwitch();
      const body = els.tailnetBody;
      let state = seen.on ? "paused" : "no-store";
      if (seen.store) {
        state = seen.on ? (seen.status?.state ?? "off") : "off";
      }
      body.dataset.state = state;
      this._drawTailnetConnected(seen);
      // Under the switch: the status and, until the node signs in, the
      // sign-in. In Tailscale details: the rest.
      let top = [];
      let details = [];
      if (seen.store && seen.on) {
        ({ top, details } = this._tailnetStatus(seen.status, seen.signedIn));
      }
      if (
        seen.store &&
        seen.on &&
        seen.status.state === "running" &&
        seen.settings
      ) {
        details = [
          ...details,
          ...this._tailnetWho(seen.status, seen.settings.allowed),
          ...this._tailnetRules(seen.settings.rules),
          ...this._tailnetEntriesList(seen.entries),
          htmlElement(
            document,
            "p",
            { className: "sval-note", id: "sval-tailnet-helper" },
            text("agents-tailnet-helper-note")
          ),
          this._advanced(
            { id: "sval-tailnet-advanced" },
            ...this._tailnetSites(seen.settings.rules)
          ),
        ];
      }
      els.tailnetDetails.hidden = !details.length;
      // Each disclosure stays as the owner left it across a redraw.
      const disclosures = ["sval-tailnet-advanced", "sval-tailnet-apps"];
      const open = new Set(
        disclosures.filter(id => body.querySelector(`#${id}`)?.open)
      );
      this._keepFocus(els.tailnetTop, () =>
        els.tailnetTop.replaceChildren(...top)
      );
      this._keepFocus(body, () => {
        body.replaceChildren(...details);
        for (const id of disclosures) {
          const disclosure = body.querySelector(`#${id}`);
          if (disclosure) {
            disclosure.open = open.has(id);
          }
        }
      });
    },

    /**
     * The line under the heading while the node is signed in: which tailnet
     * it is on, and as whom, in Agent access's look.
     *
     * @param {object} seen From `_readTailnet`.
     */
    _drawTailnetConnected(seen) {
      const line = this._els.tailnetConnected;
      const status = seen.store && seen.on ? seen.status : null;
      const tailnet = status?.state === "running" && tailnetOf(status.dnsName);
      line.hidden = !tailnet;
      if (!tailnet) {
        this._say(line, "");
        return;
      }
      this._sayAgentsStatus(
        line,
        "on",
        status.login
          ? text("agents-tailnet-connected-as", {
              tailnet,
              login: status.login,
            })
          : text("agents-tailnet-connected", { tailnet })
      );
    },

    /**
     * The helper's state: the sign-in while it waits for one, or before
     * the node has ever signed in, with the auth key in Advanced; and once
     * the node has a name, its address and each app's setup instructions.
     *
     * @param {object} status As `SvalTailnet.status()` gives it.
     * @param {boolean} signedIn Whether the node has signed in before, so
     *   the helper will connect without a sign-in.
     * @returns {{top: Element[], details: Element[]}} What goes under the
     *   switch: the state and the sign-in; and what goes in Tailscale
     *   details.
     */
    _tailnetStatus(status, signedIn) {
      const say = words =>
        htmlElement(
          document,
          "p",
          { id: "sval-tailnet-state", dataset: { state: status.state } },
          words
        );
      // Connecting shows the spinner Agent access's loading line has.
      const connecting = () => {
        const line = say(text("agents-tailnet-connecting"));
        line.classList.add("sval-agents-loading");
        return line;
      };
      // The sign-in, and the auth key, which also gets a node out of a
      // failed sign-in, such as one on a bad key.
      const signIn = () => {
        const button = htmlElement(
          document,
          "sval-button",
          {
            id: "sval-tailnet-sign-in",
            type: "primary",
            busy: this._tailnetSigningIn,
          },
          text("agents-tailnet-sign-in")
        );
        button.addEventListener("click", () => this._signInToTailscale());
        return button;
      };
      const keyInAdvanced = () => {
        const key = htmlElement(
          document,
          "sval-button",
          { id: "sval-tailnet-key", dataset: { svalKey: "tailnet-key" } },
          text("agents-tailnet-sign-in-key")
        );
        key.addEventListener("click", () => this._signInWithKey());
        return this._advanced({ id: "sval-tailnet-advanced" }, key);
      };
      switch (status.state) {
        case "needs_login":
          return { top: [signIn()], details: [keyInAdvanced()] };
        case "running":
          break;
        case "failed":
          return {
            top: [
              say(text("agents-tailnet-failed")),
              status.authURL ? signIn() : null,
            ].filter(Boolean),
            details: [keyInAdvanced()],
          };
        default:
          // A node that has never signed in needs a sign-in, whatever the
          // helper says while it starts.
          return signedIn
            ? { top: [connecting()], details: [] }
            : { top: [signIn()], details: [keyInAdvanced()] };
      }
      if (!status.dnsName) {
        return { top: [connecting()], details: [] };
      }
      const url = addressOf(status.dnsName);
      const details = [
        say(text("agents-tailnet-address-intro")),
        this._copyRow(
          "sval-tailnet-address",
          url,
          text("agents-tailnet-address-label"),
          text("agents-tailnet-address-copy-label")
        ),
        this._advanced(
          {
            id: "sval-tailnet-apps",
            label: text("agents-tailnet-apps-setup"),
            marks: APP_MARKS.map(lazy.brandURL),
          },
          ...appConfigs(url).flatMap(app => [
            htmlElement(
              document,
              "p",
              { className: "sval-note sval-app-line" },
              this._appMark(app.label),
              htmlElement(
                document,
                "span",
                {},
                htmlElement(document, "strong", {}, app.label),
                ` ${app.note}`
              )
            ),
            this._copyRow(
              `sval-tailnet-config-${app.id}`,
              app.text,
              text("agents-tailnet-config-label", { app: app.label }),
              text("agents-tailnet-config-copy-label", { app: app.label })
            ),
          ])
        ),
      ];
      return { top: [], details };
    },

    /**
     * Opens the sign-in link in a page's popup window, once the helper has
     * one, with the button busy while it waits.
     */
    async _signInToTailscale() {
      if (this._tailnetSigningIn) {
        return;
      }
      this._tailnetSigningIn = true;
      this._drawTailnet();
      let url = null;
      try {
        url = await this._tailnetSignInURL();
      } catch (err) {
        lazy.SvalLog.warn(
          `waiting for the Tailscale sign-in failed: ${lazy.SvalLog.errorName(err)}`
        );
      }
      this._tailnetSigningIn = false;
      if (this._tailnetGone) {
        return;
      }
      if (url) {
        this._sayTailnet("", "");
        this._openSignInWindow(url);
      } else if (url === null) {
        this._sayTailnet("sign-in", text("agents-tailnet-sign-in-failed"));
      }
      this._drawTailnet();
    },

    /**
     * Reads the helper's report until it holds a sign-in link.
     *
     * @returns {Promise<?string|false>} The link; false once the node needs
     *   none, because it signed in or the helper failed, or the page or
     *   access has gone; null when none came in `SIGN_IN_WAIT_MS`.
     */
    async _tailnetSignInURL() {
      const until = Date.now() + SIGN_IN_WAIT_MS;
      for (;;) {
        if (this._tailnetGone || !(await lazy.SvalTailnet.isOn())) {
          return false;
        }
        const status = await lazy.SvalTailnet.status();
        if (status.authURL?.startsWith("https://")) {
          return status.authURL;
        }
        if (status.state === "running" || status.state === "failed") {
          return false;
        }
        if (Date.now() >= until) {
          return null;
        }
        await new Promise(resolve => setTimeout(resolve, SIGN_IN_POLL_MS));
      }
    },

    /**
     * Opens `url` in the sign-in window over the Settings window
     * (`openSignInWindow`), closing one already open.
     *
     * @param {string} url
     */
    _openSignInWindow(url) {
      if (this._tailnetSignInWindow && !this._tailnetSignInWindow.closed) {
        this._tailnetSignInWindow.close();
      }
      this._tailnetSignInWindow = lazy.openSignInWindow(
        url,
        window.browsingContext.topChromeWindow
      );
    },

    /**
     * Closes the sign-in window the card opened, if it is still open, and
     * brings the Settings window forward.
     */
    _closeSignInWindow() {
      const popup = this._tailnetSignInWindow;
      this._tailnetSignInWindow = null;
      if (!popup || popup.closed) {
        return;
      }
      popup.close();
      const settings = window.browsingContext.topChromeWindow;
      settings.focus();
      lazy.SvalMacWindowOrder.bringForward(settings);
    },

    /**
     * A read-only field holding `value`, with a Copy button beside it.
     *
     * @param {string} id The field's id.
     * @param {string} value
     * @param {string} label The field's accessible name.
     * @param {string} copyLabel The Copy button's accessible name.
     * @returns {Element}
     */
    _copyRow(id, value, label, copyLabel) {
      const lines = value.split("\n").length;
      const field = htmlElement(document, "sval-field", {
        id,
        className: "sval-add-input",
        size: "compact",
        mono: true,
        readOnly: true,
        spellcheck: false,
        multiline: lines > 1,
        attrs: { "aria-label": label },
        value,
        ...(lines > 1 ? { rows: lines } : {}),
      });
      const copy = htmlElement(
        document,
        "sval-button",
        {
          className: "sval-agent-small",
          id: `${id}-copy`,
          attrs: { "aria-label": copyLabel },
        },
        text("agents-tailnet-copy")
      );
      copy.addEventListener("click", () => {
        try {
          Cc["@mozilla.org/widget/clipboardhelper;1"]
            .getService(Ci.nsIClipboardHelper)
            .copyString(field.value);
          copy.showDone(text("agents-copied"));
        } catch (err) {
          lazy.SvalLog.warn(
            `copying Tailscale access text failed: ${lazy.SvalLog.errorName(err)}`
          );
          this._sayTailnet("copy", text("agents-copy-failed"));
          field.focus();
          field.select();
        }
      });
      return htmlElement(
        document,
        "div",
        { className: "sval-code-row" },
        field,
        copy
      );
    },

    /**
     * Saves one change to the rules or the allowed list, on the settings
     * Tailscale access holds once every change before it is saved, in one
     * write, and says why when it can't be.
     *
     * @param {(settings: {rules: object, allowed: object[]}) =>
     *   {rules: object, allowed: object[]}} edit Gives the settings with the
     *   change made.
     * @returns {Promise<void>}
     */
    _changeTailnet(edit) {
      this._tailnetSaving ??= new lazy.SvalSerialQueue("tailnet-settings");
      return this._tailnetSaving.run(async () => {
        try {
          const held = await lazy.SvalTailnet.settings();
          if (!held) {
            return;
          }
          await lazy.SvalTailnet.setSettings(edit(held));
          this._sayTailnet("", "");
        } catch (err) {
          lazy.SvalLog.warn(
            `saving Tailscale access failed: ${lazy.SvalLog.errorName(err)}`
          );
          if (err instanceof lazy.ConfigNotWrittenError) {
            this._sayTailnet("list", text("agents-tailnet-list-not-sent"));
          } else {
            this._sayTailnet("save", text("agents-tailnet-save-failed"));
          }
        }
        this._tailnetDrawn = null;
        await this._drawTailnet();
      });
    },

    /**
     * Saves a change to the rules alone.
     *
     * @param {(rules: object) => object} edit
     * @returns {Promise<void>}
     */
    _changeTailnetRules(edit) {
      return this._changeTailnet(held => ({
        ...held,
        rules: edit(held.rules),
      }));
    },

    /**
     * Who can connect (spec §4): two dropdowns side by side, people and tags
     * on the left and devices on the right, each a menu of checkboxes. A
     * caller either one picks can connect. The warnings for a tag or a
     * person show under them while one is picked.
     *
     * @param {object} status As `SvalTailnet.status()` gives it.
     * @param {object[]} allowed
     * @returns {Element[]}
     */
    _tailnetWho(status, allowed) {
      const held = new Set(allowed.map(entryKey));
      const { people, devices } = whoLines(
        status.peers ?? [],
        allowed,
        status.login
      );
      const picked = (lines, keys) =>
        lines.filter(line => keys.has(entryKey(line.entry)));
      const kinds = new Set(picked(people, held).map(line => line.entry.kind));
      return [
        htmlElement(
          document,
          "h3",
          { id: "sval-tailnet-who-heading" },
          text("agents-tailnet-who-heading")
        ),
        htmlElement(
          document,
          "div",
          { id: "sval-tailnet-who", className: "sval-tailnet-who" },
          this._tailnetPicker(
            "people",
            text("agents-tailnet-who-people"),
            people,
            held,
            keys =>
              pickedSummary(
                picked(people, keys),
                text("agents-tailnet-picked-none")
              )
          ),
          this._tailnetPicker(
            "devices",
            text("agents-tailnet-who-devices"),
            devices,
            held,
            keys =>
              pickedSummary(
                picked(devices, keys),
                text("agents-tailnet-picked-none-added")
              )
          )
        ),
        kinds.has("tag") ? this._warning("tag", tagWarning()) : null,
        kinds.has("user") ? this._warning("user", userWarning()) : null,
      ].filter(Boolean);
    },

    /**
     * One dropdown of who can connect: its name, and a button that shows
     * what is picked and opens a menu of Select All, None and a checkbox per
     * entry. Each pick is saved at once, and the menu stays open for the
     * next.
     *
     * @param {string} id `people` or `devices`.
     * @param {string} name
     * @param {WhoLine[]} lines
     * @param {Set<string>} held The keys of the entries the list holds.
     * @param {(keys: Set<string>) => string} summarize What the button
     *   says for the entries picked.
     * @returns {Element}
     */
    _tailnetPicker(id, name, lines, held, summarize) {
      const label = htmlElement(
        document,
        "span",
        { className: "sval-agent-label", id: `sval-tailnet-${id}-label` },
        name
      );
      const button = htmlElement(
        document,
        "button",
        {
          type: "button",
          id: `sval-tailnet-${id}`,
          className: "sval-tailnet-pick",
          dataset: { svalKey: `tailnet-${id}` },
          attrs: {
            "aria-haspopup": "menu",
            "aria-expanded": "false",
            "aria-labelledby": `sval-tailnet-${id}-label sval-tailnet-${id}`,
          },
        },
        summarize(held)
      );
      const keys = lines.map(line => entryKey(line.entry));
      // What the button shows follows each press at once. The card is
      // drawn again from what was saved once the menu closes.
      const shown = new Set(held);
      const show = () => {
        button.textContent = summarize(shown);
      };
      button.addEventListener("click", () => {
        if (this._tailnetMenuOpen) {
          return;
        }
        const menu = lazy.SvalMenu.create(document, {
          name: `sval-tailnet-${id}-menu`,
          transient: true,
          items: [
            { id: "all", label: text("agents-tailnet-who-select-all") },
            { id: "none", label: text("agents-tailnet-who-select-none") },
            "separator",
            ...lines.map(line => ({
              id: entryKey(line.entry),
              label: line.label,
              type: "checkbox",
              checked: held.has(entryKey(line.entry)),
              closemenu: "none",
              data: line.entry,
            })),
          ],
          onCommand: (key, entry, event) => {
            if (key === "all") {
              keys.forEach(each => shown.add(each));
              show();
              this._changeTailnet(settings => {
                const have = new Set(settings.allowed.map(entryKey));
                return {
                  ...settings,
                  allowed: [
                    ...settings.allowed,
                    ...lines
                      .map(line => line.entry)
                      .filter(each => !have.has(entryKey(each))),
                  ],
                };
              });
            } else if (key === "none") {
              keys.forEach(each => shown.delete(each));
              show();
              this._changeTailnet(settings => ({
                ...settings,
                allowed: settings.allowed.filter(
                  each => !keys.includes(entryKey(each))
                ),
              }));
            } else {
              // What the press asked for, which a later press may change
              // before this one is saved.
              const want = event.target
                .closest("menuitem")
                .hasAttribute("checked");
              if (want) {
                shown.add(key);
              } else {
                shown.delete(key);
              }
              show();
              this._changeTailnet(settings => {
                const others = settings.allowed.filter(
                  each => entryKey(each) !== key
                );
                if (!want) {
                  return { ...settings, allowed: others };
                }
                return others.length < settings.allowed.length
                  ? settings
                  : { ...settings, allowed: [...settings.allowed, entry] };
              });
            }
          },
          onHidden: () => {
            this._tailnetMenuOpen = false;
            button.setAttribute("aria-expanded", "false");
            this._tailnetDrawn = null;
            this._drawTailnet();
          },
        });
        this._tailnetMenuOpen = true;
        button.setAttribute("aria-expanded", "true");
        menu.popup.style.minWidth = `${button.getBoundingClientRect().width}px`;
        menu.openFrom(button);
      });
      return htmlElement(
        document,
        "div",
        { className: "sval-tailnet-picker", dataset: { picker: id } },
        label,
        button
      );
    },

    /**
     * A switch with its label, and a note under it when it has one.
     *
     * @param {string} id
     * @param {string} label
     * @param {boolean} checked
     * @param {(on: boolean, toggle: Element) => void} onChange
     * @param {?string} [note]
     * @param {string} [noteId]
     * @returns {Element}
     */
    _tailnetSwitch(
      id,
      label,
      checked,
      onChange,
      note = null,
      noteId = `${id}-note`
    ) {
      const toggle = htmlElement(document, "sval-switch", {
        id,
        label,
        checked,
        dataset: { svalKey: id },
      });
      toggle.addEventListener("change", () => onChange(toggle.checked, toggle));
      const words = note
        ? htmlElement(
            document,
            "p",
            { className: "sval-note", id: noteId },
            note
          )
        : null;
      if (words) {
        toggle.setAttribute("aria-describedby", words.id);
      }
      return htmlElement(
        document,
        "div",
        { className: "sval-tailnet-switch-row" },
        toggle,
        words
      );
    },

    /**
     * A switch for downloads or developer tools on every site.
     *
     * @param {"downloads"|"devtools"} rule
     * @param {string} label
     * @param {object} rules
     * @returns {Element}
     */
    _ruleSwitch(rule, label, rules) {
      return this._tailnetSwitch(
        `sval-tailnet-${rule}`,
        label,
        rules[rule],
        on => this._changeTailnetRules(held => ({ ...held, [rule]: on }))
      );
    },

    /**
     * What agents can do on every site (spec §5): Read and act or Only read,
     * downloads, uploads from one folder and developer tools, and whether
     * they work in an Isolated Workspace, with the warning for acting with
     * the owner's sign-ins.
     *
     * @param {object} rules
     * @returns {Element[]}
     */
    _tailnetRules(rules) {
      const access = this._choice(
        {
          id: "sval-tailnet-access",
          name: "sval-tailnet-access",
          look: "list",
          attrs: { "aria-label": text("agents-tailnet-rules-heading") },
        },
        accessLevels().map(([value, label, description]) =>
          htmlElement(document, "sval-choice-option", {
            value,
            label,
            description,
            dataset: { svalKey: `tailnet-access:${value}` },
          })
        ),
        rules.access
      );
      access.addEventListener("change", () => {
        const value = access.value;
        this._changeTailnetRules(held => ({ ...held, access: value }));
      });
      const uploads = this._tailnetSwitch(
        "sval-tailnet-uploads",
        text("agents-tailnet-uploads-switch"),
        !!rules.uploadsFolder,
        async (on, toggle) => {
          if (!on) {
            this._changeTailnetRules(held => ({
              ...held,
              uploadsFolder: null,
            }));
            return;
          }
          const path = await this._pickTailnetPath(
            text("agents-tailnet-uploads-pick"),
            Ci.nsIFilePicker.modeGetFolder
          );
          if (!path) {
            toggle.checked = false;
            return;
          }
          this._changeTailnetRules(held => ({ ...held, uploadsFolder: path }));
        },
        rules.uploadsFolder
          ? text("agents-tailnet-uploads-folder", {
              folder: rules.uploadsFolder,
            })
          : null,
        "sval-tailnet-folder"
      );
      const warning = this._notice(
        "warn",
        {},
        text("agents-tailnet-combination-warning")
      );
      warning.id = "sval-tailnet-combination";
      warning.hidden = rules.isolated || rules.access !== "full";
      return [
        htmlElement(document, "h3", {}, text("agents-tailnet-rules-heading")),
        access,
        this._ruleSwitch(
          "downloads",
          text("agents-tailnet-downloads-switch"),
          rules
        ),
        uploads,
        this._ruleSwitch(
          "devtools",
          text("agents-tailnet-devtools-switch"),
          rules
        ),
        this._tailnetSwitch(
          "sval-tailnet-isolated",
          text("agents-tailnet-isolated-switch"),
          rules.isolated,
          on => this._changeTailnetRules(held => ({ ...held, isolated: on })),
          text("agents-tailnet-isolated-note")
        ),
        warning,
      ];
    },

    /**
     * Advanced's two site lists (spec §5): sites with rules of their own,
     * each with Edit and Remove, and sites agents can't open, each with
     * Remove, and each list's Add Site.
     *
     * @param {object} rules
     * @returns {Element[]}
     */
    _tailnetSites(rules) {
      const button = (label, props, run) => {
        const made = htmlElement(
          document,
          "sval-button",
          { size: "small", ...props },
          label
        );
        made.addEventListener("click", run);
        return made;
      };
      const removeSite = site =>
        this._changeTailnetRules(held => {
          const sites = { ...held.sites };
          delete sites[site];
          return {
            ...held,
            sites,
            blocked: held.blocked.filter(name => name !== site),
          };
        });
      const row = (site, words, ...buttons) =>
        htmlElement(
          document,
          "sval-row",
          { className: "sval-tailnet-site", dataset: { site } },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-words" },
            htmlElement(
              document,
              "span",
              { className: "sval-agent-label" },
              site
            ),
            words
              ? htmlElement(document, "span", { className: "sval-note" }, words)
              : null
          ),
          ...buttons
        );
      const list = (id, label, rows, empty) => {
        if (!rows.length) {
          return htmlElement(
            document,
            "p",
            { className: "sval-note", id: `${id}-empty` },
            empty
          );
        }
        const made = htmlElement(document, "sval-list", {
          id,
          attrs: { "aria-label": label },
        });
        made.append(...rows);
        return made;
      };
      const levelOf = value =>
        siteAccessLevels().find(([level]) => level === value)?.[1] ?? value;
      const own = Object.entries(rules.sites).map(([site, entry]) =>
        row(
          site,
          siteSummary(levelOf(entry.access), entry),
          button(
            text("agents-tailnet-sites-edit"),
            {
              slot: "end",
              attrs: {
                "aria-label": text("agents-tailnet-sites-edit-label", { site }),
              },
              dataset: { action: "edit", svalKey: `tailnet-edit:${site}` },
            },
            () => this._tailnetSiteDialog("use", rules, site)
          ),
          button(
            text("agents-tailnet-sites-remove"),
            {
              slot: "end",
              attrs: {
                "aria-label": text("agents-tailnet-sites-remove-label", {
                  site,
                }),
              },
              dataset: { action: "remove", svalKey: `tailnet-remove:${site}` },
            },
            () => removeSite(site)
          )
        )
      );
      const blocked = rules.blocked.map(site =>
        row(
          site,
          null,
          button(
            text("agents-tailnet-sites-remove"),
            {
              slot: "end",
              attrs: {
                "aria-label": text("agents-tailnet-sites-remove-label", {
                  site,
                }),
              },
              dataset: {
                action: "remove",
                svalKey: `tailnet-unblock:${site}`,
              },
            },
            () => removeSite(site)
          )
        )
      );
      return [
        htmlElement(
          document,
          "h3",
          {},
          text("agents-tailnet-sites-use-heading")
        ),
        list(
          "sval-tailnet-sites",
          text("agents-tailnet-sites-use-heading"),
          own,
          text("agents-tailnet-sites-use-empty")
        ),
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          text("agents-tailnet-sites-local-note")
        ),
        button(
          text("agents-tailnet-sites-add"),
          { id: "sval-tailnet-add-site", dataset: { svalKey: "tailnet-add" } },
          () => this._tailnetSiteDialog("use", rules, null)
        ),
        htmlElement(
          document,
          "h3",
          {},
          text("agents-tailnet-sites-blocked-heading")
        ),
        list(
          "sval-tailnet-blocked",
          text("agents-tailnet-sites-blocked-heading"),
          blocked,
          text("agents-tailnet-sites-blocked-empty")
        ),
        button(
          text("agents-tailnet-sites-add"),
          {
            id: "sval-tailnet-add-blocked",
            dataset: { svalKey: "tailnet-add-blocked" },
          },
          () => this._tailnetSiteDialog("blocked", rules, null)
        ),
      ];
    },

    /**
     * The dialog that adds a site to one of Advanced's lists, or edits a
     * site of its own: the site, and for a site of its own its access and
     * its Allow or Deny for downloads, uploads and developer tools. Uploads
     * allowed ask for the folder they come from.
     *
     * @param {"use"|"blocked"} which The list.
     * @param {object} rules The rules the card was drawn from, which a new
     *   site's choices start from.
     * @param {?string} editing The site of its own being edited, or null.
     * @returns {Promise<void>}
     */
    _tailnetSiteDialog(which, rules, editing) {
      const start = editing
        ? rules.sites[editing]
        : {
            access: rules.access,
            downloads: rules.downloads,
            devtools: rules.devtools,
            uploadsFolder: rules.uploadsFolder,
          };
      let folder = start.uploadsFolder;
      const field = htmlElement(document, "sval-field", {
        id: "sval-tailnet-site-name",
        label: text("agents-tailnet-dialog-site"),
        spellcheck: false,
        autocomplete: "off",
        placeholder: "example.com",
        value: editing ?? "",
      });
      const segments = (id, label, options, value) =>
        this._choice(
          { id, name: id, attrs: { "aria-label": label } },
          options.map(([key, words]) =>
            htmlElement(document, "sval-choice-option", { value: key }, words)
          ),
          value
        );
      const allowDeny = [
        ["allow", text("agents-tailnet-dialog-allow")],
        ["deny", text("agents-tailnet-dialog-deny")],
      ];
      const choices =
        which === "use"
          ? [
              [
                "access",
                text("agents-tailnet-dialog-access"),
                siteAccessLevels(),
                start.access,
              ],
              ...siteAnswers().map(([kind, label]) => [
                kind,
                label,
                allowDeny,
                (kind === "uploads" ? !!folder : start[kind])
                  ? "allow"
                  : "deny",
              ]),
            ].map(([kind, label, options, value]) => {
              const choice = segments(
                `sval-tailnet-site-${kind}`,
                label,
                options,
                value
              );
              return [
                kind,
                choice,
                htmlElement(
                  document,
                  "div",
                  { className: "sval-tailnet-site-choice" },
                  htmlElement(
                    document,
                    "span",
                    { className: "sval-agent-label" },
                    label
                  ),
                  choice
                ),
              ];
            })
          : [];
      const chosen = new Map(choices.map(([kind, choice]) => [kind, choice]));
      const uploads = chosen.get("uploads");
      const ok = htmlElement(
        document,
        "sval-button",
        { slot: "actions", id: "sval-tailnet-site-ok", type: "primary" },
        text(
          editing ? "agents-tailnet-dialog-save" : "agents-tailnet-dialog-add"
        )
      );
      const folderNote = htmlElement(document, "p", {
        className: "sval-note",
        id: "sval-tailnet-site-folder",
      });
      const showFolder = () => {
        folderNote.textContent = folder
          ? text("agents-tailnet-uploads-folder", { folder })
          : "";
        folderNote.hidden = !folder;
      };
      showFolder();
      uploads?.addEventListener("change", async () => {
        if (uploads.value !== "allow") {
          folder = null;
          showFolder();
          return;
        }
        // The site's entry needs the folder, so the dialog waits for it.
        ok.disabled = true;
        folder = await this._pickTailnetPath(
          text("agents-tailnet-uploads-pick"),
          Ci.nsIFilePicker.modeGetFolder
        );
        ok.disabled = false;
        if (!folder) {
          uploads.value = "deny";
        }
        showFolder();
      });

      const cancel = htmlElement(
        document,
        "sval-button",
        { slot: "actions", dataset: { button: "cancel" } },
        text("agents-tailnet-dialog-cancel")
      );
      const card = htmlElement(
        document,
        "sval-dialog",
        { icon: "agent" },
        htmlElement(
          document,
          "h2",
          { slot: "title", id: "sval-tailnet-site-dialog-title" },
          text(
            which === "use"
              ? "agents-tailnet-dialog-use-title"
              : "agents-tailnet-dialog-blocked-title"
          )
        ),
        field,
        ...choices.flatMap(([kind, , row]) =>
          kind === "uploads" ? [row, folderNote] : [row]
        ),
        cancel,
        ok
      );
      card.defaultFocus = field;
      const dialog = htmlElement(
        document,
        "dialog",
        {
          id: "sval-tailnet-site-dialog",
          className: "sval-tailnet-dialog",
          dataset: { list: which },
          attrs: { "aria-labelledby": "sval-tailnet-site-dialog-title" },
        },
        card
      );

      const save = () => {
        if (ok.disabled) {
          return;
        }
        const site = lazy.siteOfTyped(field.value);
        if (!site) {
          field.error = text("agents-tailnet-dialog-site-error");
          field.focus();
          return;
        }
        field.error = "";
        const entry = which === "use" && {
          access: chosen.get("access").value,
          downloads: chosen.get("downloads").value === "allow",
          devtools: chosen.get("devtools").value === "allow",
          uploadsFolder: uploads.value === "allow" ? folder : null,
        };
        // A site is in one list at a time, so adding it to one takes it out
        // of the other, and an edit that renames it drops the old name.
        this._changeTailnetRules(held => {
          const sites = { ...held.sites };
          if (editing) {
            delete sites[editing];
          }
          delete sites[site];
          const blocked = held.blocked.filter(name => name !== site);
          return entry
            ? { ...held, sites: { ...sites, [site]: entry }, blocked }
            : { ...held, sites, blocked: [...blocked, site] };
        });
        dialog.close("ok");
      };
      ok.addEventListener("click", save);
      field.addEventListener("keydown", event => {
        if (event.key === "Enter") {
          event.preventDefault();
          save();
        }
      });

      const shown = this._openModal(dialog).then(() => dialog.remove());
      card.updateComplete.then(() => field.focus());
      return shown;
    },

    /**
     * @param {object[]} entries From `_tailnetEntries`.
     * @returns {Element[]}
     */
    _tailnetEntriesList(entries) {
      const list = htmlElement(document, "sval-list", {
        id: "sval-tailnet-entries",
        attrs: { "aria-label": text("agents-tailnet-entries-heading") },
      });
      list.append(...entries.map(entry => this._tailnetEntryRow(entry)));
      return [
        htmlElement(document, "h3", {}, text("agents-tailnet-entries-heading")),
        entries.length
          ? list
          : htmlElement(
              document,
              "p",
              { className: "sval-note", id: "sval-tailnet-no-entries" },
              text("agents-tailnet-entries-empty")
            ),
      ];
    },

    /**
     * An app on a device, with Stop, or Resume once every Workspace of the
     * entry is stopped, and Delete Workspaces.
     *
     * @param {{name: string, workspaceIds: string[], stopped: boolean}} entry
     * @returns {Element}
     */
    _tailnetEntryRow(entry) {
      const count = entry.workspaceIds.length;
      const stop = htmlElement(
        document,
        "sval-button",
        {
          slot: "end",
          size: "small",
          disabled: !count,
          dataset: { svalKey: `tailnet-stop:${entry.name}`, action: "stop" },
          attrs: {
            "aria-label": text(
              entry.stopped
                ? "agents-tailnet-entry-resume-label"
                : "agents-tailnet-entry-stop-label",
              { name: entry.name }
            ),
          },
        },
        text(
          entry.stopped
            ? "agents-tailnet-entry-resume"
            : "agents-tailnet-entry-stop"
        )
      );
      stop.addEventListener("click", () => {
        for (const id of entry.workspaceIds) {
          lazy.stopWorkspace(id, !entry.stopped);
        }
      });
      const remove = htmlElement(
        document,
        "sval-button",
        {
          slot: "end",
          size: "small",
          type: "danger",
          disabled: !count,
          dataset: {
            svalKey: `tailnet-delete:${entry.name}`,
            action: "delete",
          },
          attrs: {
            "aria-label": text("agents-tailnet-entry-delete-label", {
              name: entry.name,
            }),
          },
        },
        text("agents-tailnet-entry-delete")
      );
      remove.addEventListener("click", () =>
        this._deleteTailnetWorkspaces(entry)
      );
      return htmlElement(
        document,
        "sval-row",
        {
          className: "sval-tailnet-entry",
          dataset: {
            entry: entry.name,
            count,
            stopped: entry.stopped,
          },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-label" },
            entry.name
          ),
          htmlElement(
            document,
            "span",
            { className: "sval-note" },
            text("agents-tailnet-entry-workspaces", { count })
          )
        ),
        stop,
        remove
      );
    },

    /**
     * Asks whether to delete an entry's Workspaces, and deletes them.
     *
     * @param {{name: string, workspaceIds: string[]}} entry
     */
    async _deleteTailnetWorkspaces(entry) {
      const count = entry.workspaceIds.length;
      const { ok } = await this._confirm({
        title: text("agents-tailnet-delete-title", {
          count,
          name: entry.name,
        }),
        body: text("agents-tailnet-delete-body", { count }),
        ok: text("agents-tailnet-delete-ok"),
        tone: "danger",
        state: "tailnet-delete",
      });
      if (ok) {
        await lazy.SvalAgents.deleteWorkspaces(entry.workspaceIds);
        this._drawTailnet();
      }
    },

    /**
     * The switch: on turns access on at once with the default rules and
     * list, and off turns access off.
     *
     * @param {boolean} turningOn
     */
    async _flipTailnet(turningOn) {
      // The switch shows whether access is on until the change lands.
      this._showTailnetSwitch();
      if (this._tailnetBusy) {
        return;
      }
      if (!turningOn && !(await this._confirmTailnetOff())) {
        return;
      }
      this._tailnetBusy = true;
      // Turning on or off, done or not, deletes or may delete the sign-in,
      // so the node's state is read again.
      this._tailnetSignedIn = false;
      this._drawTailnet();
      try {
        if (turningOn) {
          await lazy.SvalTailnet.turnOn({
            rules: lazy.DEFAULT_RULES,
            allowed: lazy.DEFAULT_ALLOWED,
          });
        } else {
          await lazy.SvalTailnet.turnOff();
        }
        this._sayTailnet("", "");
      } catch (err) {
        lazy.SvalLog.warn(
          `turning Tailscale access ${turningOn ? "on" : "off"} failed: ${lazy.SvalLog.errorName(err)}`
        );
        if (turningOn) {
          this._sayTailnet("turn-on", text("agents-tailnet-turn-on-failed"));
        } else {
          this._sayTailnet("turn-off", text("agents-tailnet-turn-off-failed"));
        }
      }
      this._tailnetBusy = false;
      this._tailnetSignedIn = false;
      this._drawTailnet();
    },

    /**
     * Asks whether to turn access off, which erases every Tailscale setting.
     *
     * @returns {Promise<boolean>}
     */
    async _confirmTailnetOff() {
      const { ok } = await this._confirm({
        title: text("agents-tailnet-off-title"),
        body: text("agents-tailnet-off-body"),
        ok: text("agents-tailnet-off-ok"),
        tone: "danger",
        state: "tailnet-off",
      });
      return ok;
    },

    /** Asks for an auth key file, and signs the node in with it. */
    async _signInWithKey() {
      const path = await this._pickTailnetPath(
        text("agents-tailnet-key-pick"),
        Ci.nsIFilePicker.modeOpen
      );
      if (!path) {
        return;
      }
      try {
        await lazy.SvalTailnet.signInWithKey(path);
        this._sayTailnet("", "");
      } catch (err) {
        lazy.SvalLog.warn(
          `signing in to Tailscale with an auth key failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._sayTailnet("auth-key", text("agents-tailnet-key-failed"));
      }
      this._drawTailnet();
    },

    /**
     * @param {string} kind The entry kind the warning is about.
     * @param {string} words
     * @returns {Element} A warning notice marked with `kind`.
     */
    _warning(kind, words) {
      const notice = this._notice("warn", {}, words);
      notice.dataset.warning = kind;
      return notice;
    },

    /**
     * Asks for a file or folder with the native picker.
     *
     * @param {string} title
     * @param {number} mode An `nsIFilePicker` mode.
     * @returns {Promise<string|null>} Its path, or null when none was
     *   chosen.
     */
    async _pickTailnetPath(title, mode) {
      const picker = Cc["@mozilla.org/filepicker;1"].createInstance(
        Ci.nsIFilePicker
      );
      picker.init(window.browsingContext, title, mode);
      const result = await new Promise(resolve => picker.open(resolve));
      return result === Ci.nsIFilePicker.returnOK ? picker.file.path : null;
    },
  };

  Object.assign(window.SvalAgentsSettings, SvalAgentsTailnet);
}
