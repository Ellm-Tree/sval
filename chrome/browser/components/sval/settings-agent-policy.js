/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A paired agent's row in the Agents category, which leads to its page, and
 * the permissions editor that page holds (agent-control spec §5.2): the
 * default level, the site rules with their file, app and upload settings,
 * site tools (site-tools spec §4.1) and remembered tools, and the add row.
 * Every change is a call to the agent store through `_changePolicy`, with an
 * Undo where one is offered.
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
    SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
    agentBrandOf: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
    agentMarkURL:
      "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
    SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
    appsOf: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    defaultOf: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    filePermissionOf:
      "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
    decideLoad: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    fileDefaultOf: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",

    notePermissionOf:
      "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    OPEN_ANSWERS: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
    PAGE_TOOL_SITE_ANSWERS:
      "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    pageToolsSettingOf:
      "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    ruledNames: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    ruleOf: "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
    scopeOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    siteOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
    uploadFoldersOf:
      "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs",
  });

  /*
   * A rule's row shows and sets the rule saved under its own name, a site or
   * a host under its site. The policy's lookups walk from a
   * host to its site (`mostSpecificRule`), so the row reads its own entries
   * directly: what a host follows from its site is shown on the site's row.
   */

  /**
   * @param {object|null} policy
   * @param {"downloads"|"uploads"|"devtools"|"markup"} kind
   * @param {string} name
   * @returns {"allow"|"deny"|null} The rule's own answer for `kind`.
   */
  const ownFilePermission = (policy, kind, name) =>
    lazy.filePermissionOf(kind, policy?.[kind]?.[name]);

  /**
   * @param {object|null} policy
   * @param {string} name
   * @returns {Array<{path: string, subfolders: boolean}>} The rule's own
   *   upload folders.
   */
  const ownUploadFolders = (policy, name) =>
    lazy.uploadFoldersOf(policy?.uploads?.[name]) ?? [];

  /**
   * @param {object|null} policy
   * @param {string} name
   * @returns {"allow"|"deny"|null} The rule's own answer about site tools.
   */
  const ownToolSite = (policy, name) => {
    const answer = policy?.pageToolSites?.[name];
    return lazy.PAGE_TOOL_SITE_ANSWERS.includes(answer) ? answer : null;
  };

  /**
   * @param {string} name A rule's name.
   * @returns {string} The site it is under: itself for a site.
   */
  const siteOfRule = name => lazy.scopeOfName(name)?.site ?? name;

  /** What each Ask, Allow or Deny answer reads as. */
  const answerLabels = () => ({
    ask: text("agents-setting-ask"),
    allow: text("agents-setting-allow"),
    deny: text("agents-setting-deny"),
  });

  /**
   * The two settings of what an agent may do to a site, Open pages and
   * Make changes (agent-control spec §5.2): each one's name, what it
   * decides in a site's rule, the name of its Every site control, and what
   * each Every site answer does.
   */
  const siteSettings = () => ({
    open: {
      name: text("agents-open-name"),
      site: text("agents-rule-open-what"),
      everyLabel: text("agents-open-every-label"),
      every: {
        ask: text("agents-open-every-ask"),
        allow: text("agents-open-every-allow"),
        deny: text("agents-open-every-deny"),
      },
    },
    changes: {
      name: text("agents-changes-name"),
      site: text("agents-rule-changes-what"),
      everyLabel: text("agents-changes-every-label"),
      every: {
        ask: text("agents-changes-every-ask"),
        allow: text("agents-changes-every-allow"),
        deny: text("agents-changes-every-deny"),
      },
    },
  });

  /**
   * @param {object} policy
   * @returns {"ask"|"allow"|"deny"} Every site's Make changes.
   */
  const everyChanges = policy =>
    lazy.filePermissionOf("changes", lazy.fileDefaultOf(policy, "changes")) ??
    "ask";

  /**
   * @param {object} policy
   * @param {"open"|"changes"} setting
   * @returns {string} Every site's answer to `setting`, as a site with no
   *   answer of its own shows it.
   */
  const sameAsEvery = (policy, setting) =>
    text("agents-rule-same-as-every", {
      answer:
        setting === "open" ? lazy.defaultOf(policy) : everyChanges(policy),
    });

  /**
   * What each setting for an agent's site tools is called, and the note
   * under the setting that says what it does (site-tools spec §4.1, layer
   * B).
   */
  const agentPageTools = () => ({
    off: {
      label: text("agents-tools-off"),
      note: text("agents-tools-off-note"),
    },
    ask: {
      label: text("agents-tools-ask"),
      note: text("agents-tools-ask-note"),
    },
    on: {
      label: text("agents-tools-on"),
      note: text("agents-tools-on-note"),
    },
  });

  /** The name of each of a rule's file settings' controls, with its site. */
  const FILE_LABELS = {
    changes: "agents-rule-changes-label",
    downloads: "agents-rule-downloads-label",
    uploads: "agents-rule-uploads-label",
    devtools: "agents-rule-devtools-label",
    markup: "agents-rule-markup-label",
  };

  /**
   * @param {object} map One of `POLICY_MAPS`.
   * @returns {boolean} Whether the map is one a site rule's settings set,
   *   besides Open pages and site tools.
   */
  const fileOrAppMap = map => !map.tools && map.name !== "sites";

  /**
   * @param {object|null} policy
   * @param {string} name
   * @param {(map: object) => boolean} wanted The maps to read.
   * @returns {boolean} Whether the rule saved under `name` holds an entry
   *   in any of those maps.
   */
  const holdsAny = (policy, name, wanted) =>
    !!Object.keys(lazy.ruleOf(policy, name, wanted)).length;

  /**
   * The agent's own answers about Markup Notes on every page (markup spec
   * §6.2), each with its label and what it decides.
   */
  const agentNotePermissions = () => [
    [
      "removeNotes",
      text("agents-notes-remove-label"),
      text("agents-notes-remove-what"),
    ],
  ];

  /** What each answer about notes reads as. */
  const noteAnswerLabels = () => [
    ["ask", text("agents-setting-ask")],
    ["allow", text("agents-setting-allow")],
    ["deny", text("agents-setting-deny")],
  ];

  /** What an app scheme's answer reads as in Settings. */
  const appAnswers = () => [
    ["allow", text("agents-setting-allow")],
    ["", text("agents-setting-ask")],
    ["deny", text("agents-setting-deny")],
  ];

  /** How many site rules show before "Show N more", with no search. */
  const AGENT_RULES_SHOWN = 8;

  const SvalAgentPolicySettings = {
    /**
     * @param {string} agentId
     * @returns {string} The id of the agent's permissions editor.
     */
    _editorId(agentId) {
      return `sval-agent-editor-${agentId}`;
    },

    /**
     * A small button that removes one item from a list, named for it.
     *
     * @param {string} name Its accessible name.
     * @param {string} key Its `data-sval-key`.
     * @param {string} className
     * @returns {Element}
     */
    _removeButton(name, key, className) {
      return this._iconButton("close", name, {
        className,
        dataset: { svalKey: key },
      });
    },

    /**
     * @param {object} agent `store.agents()`'s entry.
     * @param {object|null} policy
     * @param {object} workspaces From `_agentWorkspaces`.
     * @returns {Element}
     */
    _agentRow(agent, policy, workspaces) {
      const rules = this._ruleSites(policy);
      const tools = this._pageToolsOn() ? lazy.pageToolsSettingOf(policy) : "";

      const meta = htmlElement(document, "span", {
        className: "sval-agent-meta",
        dataset: {
          open: lazy.defaultOf(policy),
          changes: everyChanges(policy),
          rules: rules.length,
          pageTools: tools,
        },
      });
      const held = agent.workspaces.filter(w => workspaces[w.workspaceId]);
      if (held.length) {
        meta.append(
          htmlElement(
            document,
            "span",
            { className: "sval-agent-ws" },
            text("agents-row-workspaces", { count: held.length })
          )
        );
      }
      meta.append(
        htmlElement(
          document,
          "span",
          {},
          text("agents-two-sentences", {
            first: text("agents-row-rules", { count: rules.length }),
            second: text(
              tools ? "agents-row-defaults-tools" : "agents-row-defaults",
              {
                open: lazy.defaultOf(policy),
                changes: everyChanges(policy),
                tools,
              }
            ),
          })
        )
      );

      const open = htmlElement(
        document,
        "sval-link",
        {
          className: "sval-agent-open",
          look: "plain",
          href: `#agents-${this._agentSubcategory(agent.agentId)}`,
          dataset: { svalKey: `open:${agent.agentId}`, agentId: agent.agentId },
          attrs: {
            "aria-label": text("agents-row-permissions-label", {
              agent: agent.label,
            }),
          },
        },
        text("agents-row-permissions"),
        this._glyph("sc-next")
      );
      open.addEventListener("click", event => {
        event.preventDefault();
        this.showAgent(agent.agentId);
      });

      const unpair = htmlElement(
        document,
        "sval-button",
        {
          size: "small",
          className: "sval-agent-unpair",
          dataset: { svalKey: `unpair:${agent.agentId}` },
          attrs: {
            "aria-label": text("agents-row-unpair-label", {
              agent: agent.label,
            }),
          },
        },
        text("agents-row-unpair")
      );
      unpair.addEventListener("click", () => this.askToUnpair(agent));

      return htmlElement(
        document,
        "sval-row",
        { className: "sval-agent" },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-tile" },
          htmlElement(document, "img", {
            src: lazy.agentMarkURL(lazy.agentBrandOf(agent.label)),
            alt: "",
          })
        ),
        htmlElement(
          document,
          "span",
          { className: "sval-agent-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-label" },
            agent.label
          ),
          meta
        ),
        htmlElement(
          document,
          "span",
          { slot: "end", className: "sval-agent-row-end" },
          open,
          unpair
        )
      );
    },

    /**
     * Whether sites may offer tools to agents (site-tools spec §4.1, layer
     * A). While they may not, the editor shows no tools controls.
     *
     * @returns {boolean}
     */
    _pageToolsOn() {
      return Services.prefs.getBoolPref(lazy.SvalAgents.PAGE_TOOLS_PREF, false);
    },

    /**
     * Whether the editor shows `policy`'s per-site tools: only where a tool
     * could reach the agent, so not while layer A or the agent's own setting
     * is off. What it hides is kept.
     *
     * @param {object|null} policy
     * @returns {boolean}
     */
    _showsSiteTools(policy) {
      return this._pageToolsOn() && lazy.pageToolsSettingOf(policy) !== "off";
    },

    /**
     * @param {object|null} policy
     * @returns {string[]} Every site the policy has a rule for that the
     *   editor shows: a level, a file or an app permission, or a setting for
     *   its tools or a remembered tool while those show.
     */
    _ruleSites(policy) {
      const tools = this._showsSiteTools(policy);
      return lazy.ruledNames(policy, map => tools || !map.tools);
    },

    /**
     * The open agent's permissions: its default, then its site rules.
     *
     * @param {object} agent
     * @param {object} policy
     * @returns {Element}
     */
    _agentEditor(agent, policy) {
      const view = this._agentView;
      const id = agent.agentId;
      const current = lazy.defaultOf(policy);

      const defaults = htmlElement(
        document,
        "fieldset",
        { className: "sval-agent-fieldset sval-agent-defaults" },
        htmlElement(document, "legend", {}, text("agents-every-site")),
        this._everySiteSetting(id, "open", current, value =>
          this._changePolicy(store => store.setDefault(id, value))
        ),
        this._everySiteSetting(id, "changes", everyChanges(policy), value =>
          this._changePolicy(store =>
            store.setFileDefault(id, "changes", value === "ask" ? null : value)
          )
        ),
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          text("agents-every-site-note")
        )
      );

      // A filter on allowed tools means nothing while the tools are hidden.
      if (view.filt === "tools" && !this._showsSiteTools(policy)) {
        view.filt = "all";
      }
      const sites = this._ruleSites(policy);
      const add = htmlElement(
        document,
        "sval-button",
        {
          className: "sval-agent-add",
          size: "small",
          icon: lazy.iconURL("add"),
          disabled: !!view.adding,
          dataset: { svalKey: `add:${id}` },
        },
        text("agents-rules-add")
      );
      add.addEventListener("click", () => {
        this._agentView = {
          ...this._agentView,
          adding: { text: "", open: "allow" },
          msg: "",
          undo: null,
        };
        this._redrawAgents();
        this._els.agentCards.querySelector(".sval-add-row sval-field")?.focus();
      });

      const rules = htmlElement(
        document,
        "div",
        { className: "sval-agent-rules" },
        htmlElement(
          document,
          "div",
          { className: "sval-agent-rules-head" },
          htmlElement(document, "h3", {}, text("agents-rules-heading")),
          add
        )
      );
      if (view.adding) {
        rules.append(...this._ruleAddRow(id, policy, sites));
      }
      if (sites.length) {
        // A short list is read whole, so it needs no search, and a search
        // left from a longer list would hide rules with no way to clear it.
        if (sites.length > AGENT_RULES_SHOWN) {
          rules.append(this._ruleTools(id, policy), this._els.agentFound);
        } else {
          view.q = "";
          view.filt = "all";
        }
        const wrap = htmlElement(document, "div", {
          className: "sval-agent-table-wrap",
        });
        this._fillRules(wrap, id, policy);
        rules.append(wrap);
      } else if (!view.adding) {
        rules.append(
          this._emptyState(
            text("agents-rules-empty-title"),
            text("agents-rules-empty-body")
          )
        );
      }
      const said = this._els.agentSaid;
      said.dataset.state = view.msg ? view.said : "";
      this._say(
        said,
        view.msg,
        view.msg && view.undo ? () => this._undoRemove(id) : null,
        `undo:${id}`
      );
      rules.append(said);

      return htmlElement(
        document,
        "div",
        { className: "sval-agent-editor", id: this._editorId(id) },
        defaults,
        this._pageToolsOn()
          ? this._agentPageTools(id, policy)
          : this._pageToolsHint(id),
        this._agentNotes(id, policy),
        rules
      );
    },

    /**
     * One of Every site's settings of what the agent may do to a site:
     * Ask, Allow or Deny, and what the answer it holds does.
     *
     * @param {string} id The agent's id.
     * @param {"open"|"changes"} setting
     * @param {"ask"|"allow"|"deny"} current
     * @param {(value: string) => void} onChange
     * @returns {Element}
     */
    _everySiteSetting(id, setting, current, onChange) {
      const { name, every, everyLabel } = siteSettings()[setting];
      const choices = this._choice(
        {
          className: `sval-agent-every-${setting}`,
          name: `sval-agent-every-${setting}-${id}`,
          attrs: { "aria-label": everyLabel },
        },
        Object.entries(answerLabels()).map(([value, label]) =>
          htmlElement(
            document,
            "sval-choice-option",
            { value, dataset: { svalKey: `every-${setting}:${id}:${value}` } },
            label
          )
        ),
        current
      );
      choices.addEventListener("change", () => onChange(choices.value));
      return this._ruleSetting(name, every[current], choices);
    },

    /**
     * The agent's own setting for sites' tools: Off, Ask or On.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @returns {Element}
     */
    _agentPageTools(id, policy) {
      const current = lazy.pageToolsSettingOf(policy);
      const choices = this._choice(
        {
          className: "sval-agent-page-tools",
          name: `sval-agent-page-tools-${id}`,
          attrs: { "aria-label": text("agents-tools-label") },
        },
        Object.entries(agentPageTools()).map(([value, { label }]) =>
          htmlElement(
            document,
            "sval-choice-option",
            { value, dataset: { svalKey: `page-tools:${id}:${value}` } },
            label
          )
        ),
        current
      );
      choices.addEventListener("change", () =>
        this._changePolicy(store => store.setPageTools(id, choices.value))
      );
      return htmlElement(
        document,
        "fieldset",
        { className: "sval-agent-fieldset" },
        htmlElement(document, "legend", {}, text("agents-tools-heading")),
        choices,
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          agentPageTools()[current].note
        )
      );
    },

    /**
     * The agent's own answers about Markup Notes: removing notes it didn't
     * add. Each is Ask, Allow or Deny.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @returns {Element}
     */
    _agentNotes(id, policy) {
      const rows = agentNotePermissions().map(([name, label, what]) => {
        const choices = this._choice(
          {
            className: "sval-agent-notes",
            name: `sval-agent-${name}-${id}`,
            attrs: { "aria-label": label },
          },
          noteAnswerLabels().map(([value, answer]) =>
            htmlElement(
              document,
              "sval-choice-option",
              { value, dataset: { svalKey: `${name}:${id}:${value}` } },
              answer
            )
          ),
          lazy.notePermissionOf(policy, name)
        );
        choices.addEventListener("change", () =>
          this._changePolicy(store =>
            store.setNotePermission(id, name, choices.value)
          )
        );
        return this._ruleSetting(label, what, choices);
      });
      return htmlElement(
        document,
        "fieldset",
        { className: "sval-agent-fieldset" },
        htmlElement(
          document,
          "legend",
          { className: "sval-site-named" },
          this._glyph("markup", "sval-site-perm-icon"),
          htmlElement(document, "span", {}, text("agents-notes-heading"))
        ),
        ...rows
      );
    },

    /**
     * The line that stands for the agent's tools setting while sites can't
     * offer tools, with a way to the switch that lets them.
     *
     * @param {string} id The agent's id.
     * @returns {Element}
     */
    _pageToolsHint(id) {
      const go = htmlElement(
        document,
        "sval-link",
        { href: "#agents", dataset: { svalKey: `go-tools:${id}` } },
        text("agents-tools-hint-go")
      );
      // The switch is in the category's own sections, which the agent's page
      // hides. Leaving the page is Back, so the page's entry leaves the
      // history with it.
      go.addEventListener("click", event => {
        event.preventDefault();
        this._afterLeave = () =>
          document.getElementById("sval-page-tools-enabled")?.focus();
        this._backToAgents();
      });
      return htmlElement(
        document,
        "fieldset",
        { className: "sval-agent-fieldset sval-page-tools-hint" },
        htmlElement(document, "legend", {}, text("agents-tools-heading")),
        htmlElement(
          document,
          "p",
          { className: "sval-note" },
          text("agents-tools-hint")
        ),
        go
      );
    },

    /**
     * The search field and the filter over an agent's rules. Typing redraws
     * only the rules, so the field keeps its caret.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @returns {Element}
     */
    _ruleTools(id, policy) {
      const view = this._agentView;
      return this._listTools({
        search: {
          id: "sval-agent-rules-search",
          label: text("agents-rules-search"),
          value: view.q,
          onInput: typed => {
            this._agentView.q = typed;
            this._fillRules(
              this._els.agentCards.querySelector(".sval-agent-table-wrap"),
              id,
              policy
            );
          },
        },
        filter: {
          id: "sval-agent-rules-filter",
          label: text("agents-rules-filter"),
          options: [
            ["all", text("agents-rules-filter-all")],
            ["sites:allow", text("agents-rules-filter-open-allowed")],
            ["sites:deny", text("agents-rules-filter-open-denied")],
            ["changes:allow", text("agents-rules-filter-changes-allowed")],
            ["changes:deny", text("agents-rules-filter-changes-denied")],
            ["files", text("agents-rules-filter-files")],
            ...(this._showsSiteTools(policy)
              ? [["tools", text("agents-rules-filter-tools")]]
              : []),
          ],
          value: view.filt,
          onChange: value => {
            this._agentView.filt = value;
            this._redrawAgents();
          },
        },
      });
    },

    /**
     * Fills `wrap` with the rules that match the search and filter: the
     * sites added since the page opened first, then the rest in order, and
     * only the first few with neither a search nor a filter.
     *
     * @param {Element} wrap
     * @param {string} id The agent's id.
     * @param {object} policy
     */
    _fillRules(wrap, id, policy) {
      const view = this._agentView;
      const sites = this._ruleSites(policy);
      const recent = (view.recent.get(id) ?? []).filter(s => sites.includes(s));
      // A host's rule is listed under its site's, when the site has one.
      const under = name => {
        const site = siteOfRule(name);
        return site !== name && sites.includes(site) ? site : null;
      };
      const ordered = [
        ...recent.filter(s => !under(s)),
        ...sites.filter(s => !recent.includes(s) && !under(s)).sort(),
      ].flatMap(site => [site, ...sites.filter(s => under(s) === site).sort()]);
      const q = view.q.trim().toLowerCase();
      const kept = site => {
        switch (view.filt) {
          case "all":
            return true;
          case "files":
            return holdsAny(
              policy,
              site,
              map => fileOrAppMap(map) && map.name !== "changes"
            );
          case "tools":
            return (
              ownToolSite(policy, site) === "allow" ||
              !!this._grantsOn(policy, site).length
            );
          default: {
            const [map, answer] = view.filt.split(":");
            return policy[map]?.[site] === answer;
          }
        }
      };
      const matches = ordered.filter(
        site => (!q || site.includes(q)) && kept(site)
      );
      const filtering = !!q || view.filt !== "all";
      this._found(
        this._els.agentFound,
        matches.length,
        ordered.length,
        filtering
      );
      const shown =
        filtering || view.showAll
          ? matches
          : matches.slice(0, AGENT_RULES_SHOWN);

      const list = htmlElement(document, "sval-list", {
        className: "sval-rule-list",
        attrs: { "aria-label": text("agents-rules-heading") },
      });
      for (const [index, site] of shown.entries()) {
        const parent = under(site);
        list.append(
          this._ruleRow(
            id,
            policy,
            site,
            recent.includes(site),
            !!parent && shown.slice(0, index).includes(parent)
          )
        );
      }
      wrap.replaceChildren(list);

      if (!matches.length) {
        const clear = htmlElement(
          document,
          "sval-button",
          {
            type: "quiet",
            size: "small",
            dataset: { svalKey: `clear:${id}` },
          },
          text("agents-rules-clear")
        );
        clear.addEventListener("click", () => {
          this._agentView = { ...this._agentView, q: "", filt: "all" };
          this._redrawAgents();
        });
        wrap.append(
          htmlElement(
            document,
            "div",
            { className: "sval-agent-nomatch" },
            htmlElement(
              document,
              "span",
              {},
              q
                ? text("agents-rules-no-match", { query: view.q.trim() })
                : text("agents-rules-none-of-kind")
            ),
            clear
          )
        );
      }
      if (matches.length > shown.length) {
        const more = htmlElement(
          document,
          "sval-button",
          {
            className: "sval-agent-more",
            type: "quiet",
            size: "small",
            dataset: { svalKey: `more:${id}` },
          },
          text("agents-rules-show-more", {
            count: matches.length - shown.length,
          })
        );
        more.addEventListener("click", () => {
          this._agentView.showAll = true;
          this._redrawAgents();
        });
        wrap.append(more);
      }
    },

    /**
     * What a site's rule changes from Every site, in sentences, for its
     * row.
     *
     * @param {object} policy
     * @param {string} site
     * @returns {string}
     */
    _ruleSummary(policy, site) {
      const can = [];
      const cannot = [];
      // Each thing a rule answers has a message for the list of what the
      // agent can do and one for the list of what it can't.
      const put = (answer, allowed, denied, args) => {
        if (answer === "allow") {
          can.push(text(allowed, args));
        } else if (answer === "deny") {
          cannot.push(text(denied, args));
        }
      };
      const open = policy.sites?.[site];
      put(
        lazy.OPEN_ANSWERS.includes(open) ? open : null,
        "agents-rule-can-open",
        "agents-rule-cannot-open"
      );
      put(
        ownFilePermission(policy, "changes", site),
        "agents-rule-can-changes",
        "agents-rule-cannot-changes"
      );
      put(
        ownFilePermission(policy, "downloads", site),
        "agents-rule-can-download",
        "agents-rule-cannot-download"
      );
      put(
        ownFilePermission(policy, "uploads", site),
        "agents-rule-can-upload",
        "agents-rule-cannot-upload",
        { count: ownUploadFolders(policy, site).length }
      );
      put(
        ownFilePermission(policy, "devtools", site),
        "agents-rule-can-devtools",
        "agents-rule-cannot-devtools"
      );
      put(
        ownFilePermission(policy, "markup", site),
        "agents-rule-can-markup",
        "agents-rule-cannot-markup"
      );
      const apps = lazy.appsOf(policy.apps?.[site]);
      if (apps === "deny") {
        cannot.push(text("agents-rule-cannot-any-app"));
      } else if (apps) {
        const answers = Object.values(apps);
        const allowed = answers.filter(a => a === "allow").length;
        const denied = answers.filter(a => a === "deny").length;
        if (allowed) {
          can.push(text("agents-rule-can-apps", { count: allowed }));
        }
        if (denied) {
          cannot.push(text("agents-rule-cannot-apps", { count: denied }));
        }
      }
      let remembered = 0;
      if (this._showsSiteTools(policy)) {
        put(
          ownToolSite(policy, site),
          "agents-rule-can-tools",
          "agents-rule-cannot-tools"
        );
        remembered = this._grantsOn(policy, site).length;
      }
      const listed = (items, type) =>
        new Intl.ListFormat(Services.locale.appLocaleAsBCP47, { type }).format(
          items
        );
      const lists = {
        can: listed(can, "conjunction"),
        cannot: listed(cannot, "disjunction"),
      };
      const said = [];
      if (can.length && cannot.length) {
        said.push(text("agents-rule-summary-both", lists));
      } else if (can.length) {
        said.push(text("agents-rule-summary-can", lists));
      } else if (cannot.length) {
        said.push(text("agents-rule-summary-cannot", lists));
      }
      if (remembered) {
        said.push(
          text("agents-rule-summary-remembered", { count: remembered })
        );
      }
      const [first = "", second] = said;
      return second ? text("agents-two-sentences", { first, second }) : first;
    },

    /**
     * A labelled setting in a rule: its name and what it decides, beside
     * its control.
     *
     * @param {string} name
     * @param {string} what
     * @param {Element} control
     * @returns {Element}
     */
    _ruleSetting(name, what, control) {
      return htmlElement(
        document,
        "div",
        { className: "sval-agent-setting" },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-setting-words" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-setting-name" },
            name
          ),
          htmlElement(document, "span", { className: "sval-note" }, what)
        ),
        control
      );
    },

    /**
     * Asks Places for a rule's site icon, which falls back to the root
     * domain's icon (`nsIFaviconService.getFaviconForPage`), and draws it
     * over the globe once it loads.
     *
     * @param {string} site
     * @param {Element} tile
     */
    async _findRuleIcon(site, tile) {
      let favicon = null;
      try {
        favicon = await lazy.PlacesUtils.favicons.getFaviconForPage(
          Services.io.newURI(`https://${site}/`)
        );
      } catch (err) {
        lazy.SvalLog.warn(
          `a rule's site icon did not load: ${lazy.SvalLog.errorName(err)}`
        );
      }
      if (favicon && tile.isConnected) {
        tile.replaceChildren(
          htmlElement(document, "img", { src: favicon.dataURI.spec, alt: "" })
        );
      }
    },

    /**
     * One site's rule: a row naming the site and what its rule changes, and
     * under it every setting the rule holds, in a disclosure. A row's
     * settings are drawn whether its disclosure is open or not, so each
     * control keeps one place in the page.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @param {boolean} isNew Whether the site was added since the page opened.
     * @param {boolean} [nested] Whether the row is a host's, listed under
     *   its site's.
     * @returns {Element}
     */
    _ruleRow(id, policy, site, isNew, nested = false) {
      const view = this._agentView;
      const own = policy.sites?.[site];
      const files = holdsAny(policy, site, fileOrAppMap);
      const tools = this._showsSiteTools(policy);

      const open = htmlElement(document, "sval-select", {
        className: "sval-agent-select sval-agent-open-pages",
        options: [
          ["", sameAsEvery(policy, "open")],
          ["allow", answerLabels().allow],
          ["deny", answerLabels().deny],
        ],
        value: lazy.OPEN_ANSWERS.includes(own) ? own : "",
        dataset: { svalKey: `open:${id}:${site}` },
        attrs: { "aria-label": text("agents-rule-open-label", { site }) },
      });
      // A site-tools setting keeps the site's rule while it shows, so Same
      // as every site never takes it with Open pages.
      const toolsSetting = tools && ownToolSite(policy, site);
      open.addEventListener("change", () => {
        const value = open.value;
        if (!value && !files && !toolsSetting) {
          this.removeRule(id, policy, site);
          return;
        }
        this._changePolicy(store =>
          value
            ? store.setSiteOpen(id, site, value)
            : store.removeSiteOpen(id, site)
        );
      });

      // A host under its site's row is named by its own labels, then its
      // site's, muted.
      const parentSite = siteOfRule(site);
      const name = nested
        ? htmlElement(
            document,
            "span",
            { className: "sval-agent-site", title: site },
            site.slice(0, -parentSite.length - 1),
            htmlElement(
              document,
              "span",
              { className: "sval-agent-site-parent" },
              `.${parentSite}`
            )
          )
        : htmlElement(
            document,
            "span",
            { className: "sval-agent-site", title: site },
            site
          );
      const tile = htmlElement(
        document,
        "span",
        { className: "sval-agent-site-icon" },
        this._glyph("globe")
      );
      this._findRuleIcon(site, tile);
      const head = htmlElement(
        document,
        "div",
        { className: "sval-agent-rule-line" },
        tile,
        htmlElement(
          document,
          "span",
          { className: "sval-agent-site-cell" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-site-line" },
            name,
            isNew
              ? htmlElement(
                  document,
                  "span",
                  { className: "sval-agent-new" },
                  text("agents-rule-just-added")
                )
              : null
          ),
          htmlElement(
            document,
            "span",
            { className: "sval-note sval-agent-summary" },
            this._ruleSummary(policy, site)
          )
        )
      );

      const remove = htmlElement(
        document,
        "sval-button",
        {
          className: "sval-rule-remove",
          size: "small",
          dataset: { svalKey: `remove:${id}:${site}` },
          attrs: { "aria-label": text("agents-rule-remove-label", { site }) },
        },
        text("agents-rule-remove")
      );
      remove.addEventListener("click", () => this.removeRule(id, policy, site));

      const body = htmlElement(
        document,
        "div",
        {
          className: "sval-agent-rule-body",
          attrs: {
            role: "group",
            "aria-label": text("agents-rule-label", { site }),
          },
        },
        this._ruleSetting(
          siteSettings().open.name,
          siteSettings().open.site,
          open
        ),
        this._ruleSetting(
          siteSettings().changes.name,
          siteSettings().changes.site,
          this._fileSelect(id, policy, site, "changes")
        ),
        this._ruleSetting(
          text("agents-rule-downloads-name"),
          text("agents-rule-downloads-what"),
          this._fileSelect(id, policy, site, "downloads")
        ),
        this._ruleSetting(
          text("agents-rule-uploads-name"),
          text("agents-rule-uploads-what"),
          this._fileSelect(id, policy, site, "uploads")
        )
      );
      if (ownUploadFolders(policy, site).length) {
        body.append(this._uploadFolders(id, policy, site));
      }
      body.append(
        this._ruleSetting(
          text("agents-rule-devtools-name"),
          text("agents-rule-devtools-what"),
          this._fileSelect(id, policy, site, "devtools")
        ),
        this._ruleSetting(
          text("agents-rule-markup-name"),
          text("agents-rule-markup-what"),
          this._fileSelect(id, policy, site, "markup")
        ),
        this._ruleSetting(
          text("agents-rule-apps-name"),
          text("agents-rule-apps-what"),
          this._appsSelect(id, policy, site)
        )
      );
      const apps = lazy.appsOf(policy.apps?.[site]);
      if (apps && apps !== "deny") {
        body.append(this._siteApps(id, site, apps));
      }
      if (tools) {
        body.append(
          this._ruleSetting(
            text("agents-rule-tools-name"),
            text("agents-rule-tools-what"),
            this._toolSiteSelect(id, policy, site)
          )
        );
        // A tool is remembered under the name its alert was answered for,
        // which can be a host whose site holds the Allowed.
        if (
          ownToolSite(policy, site) === "allow" ||
          this._grantsOn(policy, site).length
        ) {
          body.append(this._rememberedTools(id, policy, site));
        }
      }
      body.append(
        htmlElement(
          document,
          "div",
          { className: "sval-agent-rule-actions" },
          remove
        )
      );

      // Each change draws the editor afresh, so the rules a user opened are
      // kept, to be drawn open again.
      const settings = this._advanced(
        { label: text("agents-rule-change"), open: view.expanded.has(site) },
        body
      );
      settings.addEventListener("toggle", () => {
        if (settings.open) {
          view.expanded.add(site);
        } else {
          view.expanded.delete(site);
        }
      });

      return htmlElement(
        document,
        "sval-row",
        {
          className: `sval-agent-rule${isNew ? " sval-agent-rule-new" : ""}`,
          level: nested ? 2 : 1,
          dataset: nested ? { host: site } : {},
        },
        head,
        settings
      );
    },

    /**
     * Whether a site may offer its tools to the agent: Ask, Allowed or
     * Blocked (site-tools spec §4.1, layer C). A site the agent can't open,
     * by its rule or Every site's, never loads, so its tools setting has
     * nothing to act on and can't be changed.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @returns {Element}
     */
    _toolSiteSelect(id, policy, site) {
      const value = ownToolSite(policy, site) ?? "";
      const blocked = lazy.decideLoad(policy, site) === "deny";
      const select = htmlElement(document, "sval-select", {
        className: "sval-agent-select sval-agent-tool-site",
        disabled: blocked,
        title: blocked ? text("agents-rule-tools-cannot-open", { site }) : "",
        options: [
          ["", answerLabels().ask],
          ["allow", text("agents-rule-tools-allowed")],
          ["deny", text("agents-rule-tools-blocked")],
        ],
        value,
        dataset: { svalKey: `page-tool-site:${id}:${site}` },
        attrs: { "aria-label": text("agents-rule-tools-label", { site }) },
      });
      select.addEventListener("change", () => {
        const next = select.value;
        const others = holdsAny(policy, site, map => !map.tools);
        // Blocked and Ask both forget the site's remembered tools.
        const forgot =
          next === "allow" ? 0 : this._grantsOn(policy, site).length;
        if (!next && !others && !forgot) {
          this.removeRule(id, policy, site);
          return;
        }
        let msg = "";
        let said = "";
        if (forgot && next === "deny") {
          msg = text("agents-rule-tools-blocked-forgot", {
            site,
            count: forgot,
          });
          said = "blocked-tools";
        } else if (forgot) {
          msg = text("agents-rule-tools-forgot", { site, count: forgot });
          said = "forgot-tools";
        }
        this._agentView = {
          ...this._agentView,
          msg,
          said,
          undo: null,
        };
        this._changePolicy(
          store =>
            next
              ? store.setPageToolSite(id, site, next)
              : store.removePageToolSite(id, site),
          { keepMessage: true }
        );
      });
      return select;
    },

    /**
     * @param {object} policy
     * @param {string} site
     * @returns {string[]} The names of the tools remembered on `site`. A name
     *   is the page's own text.
     */
    _grantsOn(policy, site) {
      const grants = policy.pageToolGrants?.[site];
      return grants && typeof grants === "object" ? Object.keys(grants) : [];
    },

    /**
     * A sunken box in a rule: its title, any lines under it, and a list.
     *
     * @param {string} title
     * @param {string} name The box's accessible name.
     * @param {...?Element} children
     * @returns {Element}
     */
    _ruleBox(title, name, ...children) {
      return htmlElement(
        document,
        "div",
        {
          className: "sval-agent-remembered",
          attrs: { role: "group", "aria-label": name },
        },
        htmlElement(
          document,
          "span",
          { className: "sval-agent-remembered-title" },
          title
        ),
        ...children
      );
    },

    /**
     * A list of a rule's items, each a row whose `name` is the site's own
     * text, so it is only ever text.
     *
     * @param {string} name The list's accessible name.
     * @param {Element[]} rows
     * @returns {Element}
     */
    _chipList(name, rows) {
      return htmlElement(
        document,
        "sval-list",
        { className: "sval-agent-chips", attrs: { "aria-label": name } },
        ...rows
      );
    },

    /**
     * The tools remembered on an allowed site, each with Remove. A name comes
     * from the page, so it is only ever text, and `dir="auto"` lets a
     * right-to-left name read in its own direction.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @returns {Element}
     */
    _rememberedTools(id, policy, site) {
      const names = this._grantsOn(policy, site);
      const name = text("agents-remembered-label", { site });
      if (!names.length) {
        return this._ruleBox(
          text("agents-remembered-title"),
          name,
          htmlElement(
            document,
            "span",
            { className: "sval-note" },
            text("agents-remembered-none")
          )
        );
      }
      const rows = names.map(tool => {
        const remove = this._removeButton(
          text("agents-remembered-remove-label", { tool, site }),
          `revoke:${id}:${site}:${tool}`,
          "sval-agent-chip-remove"
        );
        remove.addEventListener("click", () => {
          this._agentView = {
            ...this._agentView,
            msg: text("agents-remembered-forgot", { tool, site }),
            said: "forgot-tool",
            undo: null,
          };
          this._changePolicy(store => store.revokePageTool(id, site, tool), {
            keepMessage: true,
          });
        });
        return htmlElement(
          document,
          "sval-row",
          { className: "sval-agent-chip" },
          htmlElement(
            document,
            "span",
            { className: "sval-agent-chip-name", dir: "auto", title: tool },
            tool
          ),
          remove
        );
      });
      return this._ruleBox(
        text("agents-remembered-title"),
        name,
        // Under Ask every call asks (site-tools spec §4.3).
        lazy.pageToolsSettingOf(policy) === "ask"
          ? htmlElement(
              document,
              "span",
              { className: "sval-note" },
              text("agents-remembered-only-on")
            )
          : null,
        this._chipList(name, rows)
      );
    },

    /**
     * A site's download, upload or developer tools permission: Ask, Allow or Deny.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @param {"changes"|"downloads"|"uploads"|"devtools"|"markup"} kind
     * @returns {Element}
     */
    _fileSelect(id, policy, site, kind) {
      const value = ownFilePermission(policy, kind, site) ?? "";
      const folders = kind === "uploads" ? ownUploadFolders(policy, site) : [];
      // Uploads are allowed only from the folders of files the user saw in
      // an upload alert (agent-control spec §5.2), so Allow is offered here
      // only to show such a grant.
      // Make changes has an answer for every site, which a site with none
      // of its own follows. The rest ask where a site has none.
      const options =
        kind !== "uploads"
          ? [
              [
                "",
                kind === "changes"
                  ? sameAsEvery(policy, "changes")
                  : answerLabels().ask,
              ],
              ["allow", answerLabels().allow],
              ["deny", answerLabels().deny],
            ]
          : [
              ["", answerLabels().ask],
              ...(folders.length
                ? [
                    [
                      "allow",
                      text("agents-rule-uploads-allow-from", {
                        count: folders.length,
                      }),
                    ],
                  ]
                : []),
              ["deny", answerLabels().deny],
            ];
      const select = htmlElement(document, "sval-select", {
        className: "sval-agent-select sval-agent-file",
        title: folders.map(f => f.path).join("\n"),
        options,
        value,
        dataset: { svalKey: `${kind}:${id}:${site}` },
        attrs: { "aria-label": text(FILE_LABELS[kind], { site }) },
      });
      select.addEventListener("change", () => {
        const next = select.value;
        this._changePolicy(store =>
          next
            ? store.setFilePermission(id, kind, site, next)
            : store.removeFilePermission(id, kind, site)
        );
      });
      return select;
    },

    /**
     * A site's apps: Ask about each scheme, Deny every app, or the schemes
     * the site has asked to open, each with its own answer, listed under the
     * row (`_siteApps`). A scheme is listed only once the site asked for it
     * (agent-control spec §5.2).
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @returns {Element}
     */
    _appsSelect(id, policy, site) {
      const apps = lazy.appsOf(policy.apps?.[site]);
      const schemes = apps && apps !== "deny" ? Object.keys(apps) : [];
      let value = schemes.length ? "schemes" : "";
      if (apps === "deny") {
        value = "deny";
      }
      const select = htmlElement(document, "sval-select", {
        className: "sval-agent-select sval-agent-file",
        title: schemes.join("\n"),
        options: [
          ["", answerLabels().ask],
          ...(schemes.length
            ? [
                [
                  "schemes",
                  text("agents-rule-apps-count", { count: schemes.length }),
                ],
              ]
            : []),
          ["deny", answerLabels().deny],
        ],
        value,
        dataset: { svalKey: `apps:${id}:${site}` },
        attrs: { "aria-label": text("agents-rule-apps-label", { site }) },
      });
      select.addEventListener("change", () => {
        const next = select.value;
        this._changePolicy(store => store.setApps(id, site, next || null));
      });
      return select;
    },

    /**
     * The schemes a site has asked to open in other applications, each with
     * Allow, Ask, which forgets it so Sval asks again, or Deny. A scheme is
     * the site's own text, so it is only ever text.
     *
     * @param {string} id The agent's id.
     * @param {string} site
     * @param {{[scheme: string]: string}} apps
     * @returns {Element}
     */
    _siteApps(id, site, apps) {
      const rows = Object.keys(apps)
        .sort()
        .map(scheme => {
          const select = htmlElement(document, "sval-select", {
            className:
              "sval-agent-select sval-agent-file sval-agent-chip-select",
            options: appAnswers(),
            value: apps[scheme],
            dataset: { svalKey: `app:${id}:${site}:${scheme}` },
            attrs: {
              "aria-label": text("agents-rule-app-links-label", {
                scheme,
                site,
              }),
            },
          });
          select.addEventListener("change", () => {
            const next = select.value;
            this._changePolicy(store =>
              next
                ? store.setAppPermission(id, site, scheme, next)
                : store.removeAppPermission(id, site, scheme)
            );
          });
          return htmlElement(
            document,
            "sval-row",
            { className: "sval-agent-chip" },
            htmlElement(
              document,
              "span",
              { className: "sval-agent-chip-name", title: scheme },
              scheme
            ),
            select
          );
        });
      const name = text("agents-rule-apps-label", { site });
      return this._ruleBox(
        text("agents-rule-apps-name"),
        name,
        this._chipList(name, rows)
      );
    },

    /**
     * The folders a site's uploads are allowed from, each with its scope.
     * Settings narrows a folder or removes it, and never widens one: only an
     * upload alert, which showed the files, does that.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string} site
     * @returns {Element}
     */
    _uploadFolders(id, policy, site) {
      const rows = ownUploadFolders(policy, site).map(
        ({ path, subfolders }) => {
          const remove = this._removeButton(
            text("agents-upload-folder-remove-label", { path, site }),
            `folder-remove:${id}:${site}:${path}`,
            "sval-agent-chip-remove"
          );
          remove.addEventListener("click", () =>
            this._changePolicy(store =>
              store.changeUploadFolder(id, site, path, "remove")
            )
          );
          let narrow = null;
          if (subfolders) {
            narrow = htmlElement(
              document,
              "sval-button",
              {
                className: "sval-agent-chip-action",
                type: "quiet",
                size: "small",
                dataset: { svalKey: `folder-narrow:${id}:${site}:${path}` },
                attrs: {
                  "aria-label": text("agents-upload-folder-narrow-label", {
                    path,
                  }),
                },
              },
              text("agents-upload-folder-narrow")
            );
            narrow.addEventListener("click", () =>
              this._changePolicy(store =>
                store.changeUploadFolder(id, site, path, "narrow")
              )
            );
          }
          return htmlElement(
            document,
            "sval-row",
            { className: "sval-agent-chip", dataset: { subfolders } },
            htmlElement(
              document,
              "span",
              { className: "sval-agent-chip-name", dir: "auto", title: path },
              path
            ),
            htmlElement(
              document,
              "span",
              { className: "sval-note sval-agent-chip-note" },
              text(
                subfolders
                  ? "agents-upload-folder-with-subfolders"
                  : "agents-upload-folder-only"
              )
            ),
            narrow,
            remove
          );
        }
      );
      const name = text("agents-upload-folders-label", { site });
      return this._ruleBox(
        text("agents-upload-folders-title"),
        name,
        this._chipList(name, rows)
      );
    },

    /**
     * The row that adds a site rule (`_addRow`): what the user types is read
     * as a site (`siteOfEntry`), and the line under it says what the rule
     * will cover. A host that offers a choice of scope (`scopeOfName`) shows
     * a select of the host and its whole site, starting at the host
     * (host-scoped rules spec §3). A site that has a rule already offers a
     * way to show it. The row's `data-reading` and `data-site` say what it
     * read.
     *
     * @param {string} id The agent's id.
     * @param {object} policy
     * @param {string[]} sites The sites the policy has a rule for.
     * @returns {Element[]} The row, and the way to a rule it names.
     */
    _ruleAddRow(id, policy, sites) {
      const adding = this._agentView.adding;
      const open = htmlElement(document, "sval-select", {
        className: "sval-agent-select",
        options: [
          ["allow", text("agents-add-open-allow")],
          ["deny", text("agents-add-open-deny")],
        ],
        value: adding.open,
        dataset: { svalKey: `adding-open:${id}` },
        attrs: { "aria-label": text("agents-add-open-label") },
      });
      open.addEventListener("change", () => {
        this._agentView.adding = {
          ...this._agentView.adding,
          open: open.value,
        };
      });
      const scopeSelect = htmlElement(document, "sval-select", {
        className: "sval-agent-select sval-agent-add-scope",
        dataset: { svalKey: `adding-scope:${id}` },
        attrs: { "aria-label": text("agents-add-scope-label") },
      });
      // The rule the typed site already has, shown under the row.
      let named = null;
      const show = htmlElement(
        document,
        "sval-button",
        {
          type: "quiet",
          size: "small",
          hidden: true,
          dataset: { svalKey: `show:${id}` },
        },
        text("agents-add-show-rule")
      );
      show.addEventListener("click", () => {
        this._agentView = {
          ...this._agentView,
          adding: null,
          q: named ?? "",
          filt: "all",
        };
        this._redrawAgents();
      });

      // The name the rule is saved under: the host, or its site where the
      // host offers no choice or the select picks the site.
      const reading = typed => {
        const read = lazy.siteOfEntry(typed);
        const scope = read.host ? lazy.scopeOfName(read.host) : null;
        const choice = !!scope?.choice;
        const name =
          choice && this._agentView.adding?.scope !== "site"
            ? scope.host
            : (read.site ?? null);
        const exists = !!name && sites.includes(name);
        return { read, scope, choice, name, exists };
      };
      let row = null;
      const describe = typed => {
        const { read, scope, choice, name, exists } = reading(typed);
        scopeSelect.hidden = !choice;
        if (choice) {
          scopeSelect.options = [
            ["host", scope.host],
            ["site", text("agents-add-scope-site")],
          ];
          scopeSelect.value =
            this._agentView.adding?.scope === "site" ? "site" : "host";
        }
        named = exists ? name : null;
        show.hidden = !exists;
        let state;
        let words = "";
        if (read.error === "empty") {
          state = "empty";
          words = text("agents-add-empty");
        } else if (read.error) {
          // The field shows what is wrong.
          state = "invalid";
        } else if (exists) {
          state = "exists";
          words = text("agents-add-exists", { name });
        } else if (name !== read.site) {
          state = "host";
          words = text("agents-add-covers-host", { name });
        } else if (read.suffix) {
          state = "suffix";
          words = text("agents-add-covers-suffix", { site: read.site });
        } else {
          state = "site";
          // A name with subdomains has a `www.` example; an address or a
          // single label has none.
          const example =
            read.site.includes(".") && !/^[\d.]+$/.test(read.site);
          const covers = text(
            [
              "agents-add-covers-site",
              "agents-add-covers-site-example",
              "agents-add-covers-site-unless",
              "agents-add-covers-site-example-unless",
            ][(example ? 1 : 0) + (choice ? 2 : 0)],
            { site: read.site }
          );
          words =
            read.host !== read.site
              ? text("agents-two-sentences", {
                  first: text("agents-add-part-of", {
                    host: read.host,
                    site: read.site,
                  }),
                  second: covers,
                })
              : covers;
        }
        if (row) {
          row.dataset.reading = state;
          row.dataset.site = name ?? "";
        }
        return {
          can: !!name && !exists,
          error:
            read.error && read.error !== "empty"
              ? text("agents-add-error")
              : "",
          words,
        };
      };
      scopeSelect.addEventListener("change", () => {
        this._agentView.adding = {
          ...this._agentView.adding,
          scope: scopeSelect.value,
        };
        row.describe();
      });

      row = this._addRow({
        id: `sval-agent-add-input-${id}`,
        key: `adding:${id}`,
        label: text("agents-add-label"),
        name: text("agents-add-name"),
        placeholder: "ebay.co.uk",
        text: adding.text,
        inputs: [scopeSelect, open],
        read: describe,
        onInput: typed => {
          this._agentView.adding = { ...this._agentView.adding, text: typed };
        },
        onAdd: typed => {
          const { name } = reading(typed);
          const recent = this._agentView.recent;
          recent.set(id, [
            name,
            ...(recent.get(id) ?? []).filter(s => s !== name),
          ]);
          this._agentView = {
            ...this._agentView,
            adding: null,
            q: "",
            filt: "all",
            msg: text("agents-added", { name }),
            said: "added",
            undo: null,
          };
          this._changePolicy(store => store.setSiteOpen(id, name, open.value), {
            keepMessage: true,
          });
        },
        onCancel: () => {
          this._agentView = { ...this._agentView, adding: null };
          this._redrawAgents();
        },
      });
      row.describe();
      return [row, show];
    },

    /**
     * Makes one change through the open store. The store tells `STATE_TOPIC`
     * once the change is written, and that redraws the list. With no store,
     * access has been turned off since the list was drawn, and nothing is
     * changed.
     *
     * @param {(store: SvalAgentStore) => Promise} change
     * @param {object} [options]
     * @param {boolean} [options.keepMessage] Keep the message the caller set.
     */
    async _changePolicy(change, { keepMessage = false } = {}) {
      const store = lazy.SvalAgents.store;
      if (!store) {
        return;
      }
      if (!keepMessage) {
        this._agentView = { ...this._agentView, msg: "", undo: null };
      }
      try {
        await change(store);
      } catch (err) {
        lazy.SvalLog.warn(
          `changing an agent's policy failed: ${lazy.SvalLog.errorName(err)}`
        );
        this._agentView = {
          ...this._agentView,
          msg: text("agents-not-saved"),
          said: "not-saved",
          undo: null,
        };
      }
      this._redrawAgents();
    },

    /**
     * Removes everything the editor shows for `site`, so it follows the
     * default, and offers Undo. While its tools are hidden, its tools setting
     * and remembered tools are kept, as everything hidden is.
     *
     * @param {string} id
     * @param {object} policy The policy as drawn.
     * @param {string} site
     */
    removeRule(id, policy, site) {
      const tools = this._showsSiteTools(policy);
      const undo = {
        site,
        rule: lazy.ruleOf(policy, site, map => tools || !map.tools),
      };
      const recent = this._agentView.recent;
      recent.set(
        id,
        (recent.get(id) ?? []).filter(s => s !== site)
      );
      const parent = siteOfRule(site);
      this._agentView = {
        ...this._agentView,
        msg:
          parent !== site && this._ruleSites(policy).includes(parent)
            ? text("agents-rule-removed-parent", { site, parent })
            : text("agents-rule-removed", { site }),
        said: "removed",
        undo,
      };
      this._changePolicy(
        store => store.removeSite(id, site, { keepTools: !tools }),
        { keepMessage: true }
      );
    },

    /**
     * Puts back the rule the last removal took, all of it or none of it
     * (`SvalAgentStore.restoreSite`).
     *
     * @param {string} id The agent's id.
     */
    _undoRemove(id) {
      const { undo } = this._agentView;
      if (!undo) {
        return;
      }
      this._changePolicy(store => store.restoreSite(id, undo.site, undo.rule));
    },
  };

  Object.assign(window.SvalAgentsSettings, SvalAgentPolicySettings);
}
