/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What an agent needs the user's leave for, and the one way Sval asks for
 * it (agent-control spec §5.2, site-tools spec §4).
 *
 * A permission is one object: what the agent's policy already says of it,
 * which askers share one alert, what the alert says, and what the answer
 * records. `createAsker` asks about any of them the same way: one alert per
 * question in flight, the "Remember for" menu, an alert with no window, an
 * answer that comes after agent access went off, and the policy read again
 * before an Allow counts, because the user can block the site while the
 * alert is open.
 *
 * `SvalAgentGate` decides when to ask and what a refusal does to a load or
 * a call. The writes an input sets off are asked about by `SvalAgentWrites`,
 * whose alert answers for several sites at once.
 *
 * @typedef {object} Permission
 * @property {string} name What tells its alerts in flight from another
 *   permission's.
 * @property {(policy: object|null, subject: object) =>
 *   "allow"|"deny"|"ask"} decide What the agent's policy says now. A null
 *   policy is an agent Sval does not know.
 * @property {(policy: object|null, subject: object) =>
 *   "allow"|"deny"|"ask"} [settles] What the policy answers an open alert
 *   about `subject` with, where a `decide` of `allow` does not cover every
 *   subject on the site.
 * @property {(subject: object) => unknown[]} [shares] What, with the agent,
 *   names the question: askers of the same one wait on one alert. A
 *   permission with none asks each time.
 * @property {(agent: object, subject: object, scope: object|undefined) =>
 *   object} alert The alert's `kind`, `question`, `choices` and whatever
 *   else `ask` takes. `scope` is the "Remember for" menu, absent for a host
 *   that offers no choice.
 * @property {ReadonlySet<string>} [allows] The choices that allow: `allow`
 *   and `allow_always` unless this says otherwise.
 * @property {boolean} [decidesItself] The permission's `record` reads the
 *   policy again itself, so the asker does not.
 * @property {(answer: object) => Promise<string|void>} record Saves what
 *   the user chose, given `store`, `agent`, `subject`, `choice`, the `name`
 *   to save it under, whether it `allowing`, and the alert's `option`. It
 *   may answer in place of `allow` or `deny`.
 * @property {(subject: object) => ToolError} [refused] What a call the
 *   user did not allow fails with.
 * @property {(subject: object) => string} [awaiting] What a call says
 *   while the user has not answered.
 */

import {
  refusedByHostRules,
  ToolError,
} from "moz-src:///browser/components/sval/SvalAgentErrors.sys.mjs";
import {
  alertOnce,
  allowOrDeny,
  answerOf,
  awaitAnswer,
  scopeMenuOf,
} from "moz-src:///browser/components/sval/SvalAgentAsk.sys.mjs";
import {
  appPermissionFor,
  decideChanges,
  decideLoad,
  filePermissionFor,
  grantMatches,
  notePermissionOf,
  openRuleFor,
  pageToolSiteOf,
  pageToolsSettingOf,
  uploadFoldersFor,
} from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";
import { decideCall } from "moz-src:///browser/components/sval/SvalAgentPageTools.sys.mjs";
import { inUploadFolders } from "moz-src:///browser/components/sval/SvalAgentUploads.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/agents.ftl");

/**
 * @returns {object} The upload alert's choice of what "Always allow" covers,
 *   "This folder only" first and by default.
 */
const uploadScopes = () => ({
  label: text("agents-ask-uploads-covers"),
  value: "folder",
  choices: [
    { id: "folder", label: text("agents-ask-uploads-folder-only") },
    { id: "subfolders", label: text("agents-ask-uploads-subfolders") },
  ],
});

/** @returns {object[]} Allow, Allow all sites and Deny. */
const siteChoices = () => {
  const [allow, deny] = allowOrDeny();
  return [
    allow,
    { id: "allow_all", label: text("agents-ask-allow-all-sites") },
    deny,
  ];
};

/**
 * The question of the alert about a local site, by where the site is
 * (`localPlaceOf`). It offers no "Allow all sites": a local site with no
 * rule asks whatever the default (spec §5.2), so only a rule for the site
 * answers it.
 */
const PLACE_QUESTIONS = Object.freeze({
  computer: "agents-ask-site-computer",
  network: "agents-ask-site-network",
});

/** The most tool names a site alert names (site-tools spec §4.2). */
const MAX_TOOLS_SHOWN = 10;

const ALLOWS = new Set(["allow", "allow_always"]);

/**
 * @param {string} allow
 * @param {string} deny
 * @returns {object[]} Allow, Deny and the two choices that are remembered.
 */
const withAlways = (allow, deny) => [
  ...allowOrDeny(),
  { id: "allow_always", label: allow },
  { id: "deny_always", label: deny },
];

/**
 * Opening a site (spec §5.2). The subject is `{site, place}`: the site as
 * `hostOf` names it, and where a local one is (`localPlaceOf`), which the
 * alert names.
 *
 * Each answer records Open pages alone, and never Make changes, which the
 * alert did not ask about (spec §5.2). Allow keeps an answer the user gave
 * the site while the alert was open. Otherwise it records the site's Open
 * pages as Allow. Allow all sites records Every site's as Allow, so no
 * site on the internet asks again, and this one, with no answer of its own,
 * follows it with the rest. Deny, or any answer the alert did not offer,
 * records the site's as Deny. The answer is recorded whether or
 * not the load or call that asked still waits for it, since a page can
 * supersede its own load and the agent's next navigation stops it: the
 * answer is the user's decision about the site the alert named, and serves
 * its next load.
 *
 * @type {Permission}
 */
export const SITE = {
  name: "site",
  decide: (policy, { site }) => decideLoad(policy, site),
  shares: ({ site }) => [site],
  alert: (agent, { site, place }) => ({
    kind: place ? `site-${place}` : "site",
    question: text(place ? PLACE_QUESTIONS[place] : "agents-ask-site", {
      agent: agent.label,
      site,
    }),
    choices: place ? allowOrDeny() : siteChoices(),
  }),
  allows: new Set(["allow", "allow_all"]),
  decidesItself: true,
  async record({ store, agent, subject: { site }, choice, name, allowing }) {
    const { agentId } = agent;
    if (!allowing) {
      await store.setSiteOpen(agentId, name, "deny");
      SvalLog.info(`agent ${agentId}: a new site was blocked`);
      return "deny";
    }
    // Read again: the policy can have changed while the alert was open, and
    // the agent can have been unpaired.
    let current = store.policyOf(agentId);
    if (!current) {
      return "deny";
    }
    if (choice === "allow_all") {
      await store.setDefault(agentId, "allow");
      SvalLog.info(`agent ${agentId}: every site was allowed`);
      current = store.policyOf(agentId);
      if (!current) {
        return "deny";
      }
    }
    // An answer the user gave the site while the alert was open is their
    // later decision, and stands.
    const meanwhile = openRuleFor(current, site);
    if (meanwhile) {
      return meanwhile;
    }
    // Allowing every site makes the site one of them: it follows Every
    // site, wherever the user sets it later.
    if (choice === "allow_all") {
      return "allow";
    }
    await store.setSiteOpen(agentId, name, "allow");
    SvalLog.info(`agent ${agentId}: a new site was allowed`);
    return "allow";
  },
  awaiting: ({ site }) =>
    `Sval is asking the user whether this agent may open ${site}. Ask them to answer in Sval, then call again.`,
};

/**
 * What the policy says of files on a site, downloaded from it or uploaded
 * to it, or of its developer tools (spec §5.2). A site the agent can't open
 * does none of them, whatever its entry, and an entry Sval cannot read asks
 * again.
 *
 * @param {"downloads"|"uploads"|"devtools"|"markup"} kind
 * @returns {(policy: object|null, subject: {site: string}) =>
 *   "allow"|"deny"|"ask"}
 */
const onSite =
  kind =>
  (policy, { site }) => {
    if (!policy || decideLoad(policy, site) === "deny") {
      return "deny";
    }
    return filePermissionFor(policy, kind, site) ?? "ask";
  };

/**
 * Downloading files from a site. The subject is `{site, action, unsure}`:
 * askers about the same `action` share one alert, and a one-time answer
 * covers that download alone. `unsure` is a download whose starting page
 * Sval cannot tell, which asks even on a site whose downloads are allowed.
 * Allow and Deny answer for what is asked about now; "Always allow" and
 * "Always deny" are recorded for the site.
 *
 * @type {Permission}
 */
export const DOWNLOADS = {
  name: "downloads",
  decide: onSite("downloads"),
  settles(policy, { site, unsure }) {
    const said = this.decide(policy, { site });
    return said === "allow" && unsure ? "ask" : said;
  },
  shares: ({ site, action }) => [site, action],
  alert: (agent, { site }, scope) => ({
    kind: "downloads",
    question: text("agents-ask-downloads", { agent: agent.label, site }),
    choices: scope
      ? withAlways(
          text("agents-ask-downloads-always-allow"),
          text("agents-ask-downloads-always-deny")
        )
      : withAlways(
          text("agents-ask-downloads-always-allow-site", { site }),
          text("agents-ask-downloads-always-deny-site", { site })
        ),
  }),
  async record({ store, agent, choice, name, allowing }) {
    if (choice === "allow_always" || choice === "deny_always") {
      const value = allowing ? "allow" : "deny";
      await store.setFilePermission(agent.agentId, "downloads", name, value);
      SvalLog.info(
        `agent ${agent.agentId}: downloads on a site set to ${value}`
      );
    }
  },
};

/**
 * Uploading files to a site. The subject is `{site, filePaths, folders}`:
 * a retry of the same files waits on their alert, and `folders` are what
 * "Always allow" lets the agent send files from without asking. The alert
 * asks whether the folders inside them are allowed too.
 *
 * @type {Permission}
 */
export const UPLOADS = {
  name: "uploads",
  decide: onSite("uploads"),
  // The site's Allow is for the folders it names, so it settles only a
  // request whose every file is in one.
  settles(policy, { site, filePaths }) {
    const said = this.decide(policy, { site });
    return said === "allow" &&
      !inUploadFolders(filePaths, uploadFoldersFor(policy, site))
      ? "ask"
      : said;
  },
  shares: ({ site, filePaths }) => [site, filePaths],
  alert: (agent, { site, filePaths, folders }, scope) => ({
    kind: "uploads",
    question: text("agents-ask-uploads", { agent: agent.label, site }),
    detail: text("agents-ask-uploads-detail", {
      agent: agent.label,
      site,
      folders: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
        type: "unit",
        style: "short",
      }).format(folders),
    }),
    items: filePaths,
    choices: scope
      ? withAlways(
          text("agents-ask-uploads-always-allow"),
          text("agents-ask-uploads-always-deny")
        )
      : withAlways(
          text("agents-ask-uploads-always-allow-site", { site }),
          text("agents-ask-uploads-always-deny-site", { site })
        ),
    options: uploadScopes(),
  }),
  async record({ store, agent, subject, choice, name, option }) {
    const { agentId } = agent;
    if (choice === "allow_always") {
      await store.allowUploadFolders(
        agentId,
        name,
        subject.folders,
        option === "subfolders"
      );
      SvalLog.info(
        `agent ${agentId}: uploads on a site allowed from ${subject.folders.length} folders`
      );
    } else if (choice === "deny_always") {
      await store.setFilePermission(agentId, "uploads", name, "deny");
      SvalLog.info(`agent ${agentId}: uploads on a site set to deny`);
    }
  },
  refused: ({ site }) =>
    new ToolError(
      "policy_denied",
      `The user has not allowed this agent to upload files to ${site}.`
    ),
  awaiting: ({ site }) =>
    `Sval is asking the user whether this agent may upload files to ${site}. Ask them to answer in Sval, then call again.`,
};

/**
 * Using developer tools on a site's pages: reading their console and
 * network, and running scripts in them (agent developer tools spec §9).
 * The subject is `{site}`. Either answer is recorded for the site, as a
 * site alert's is: an alert closed any other way is Deny (`ask`).
 *
 * @type {Permission}
 */
export const DEVTOOLS = {
  name: "devtools",
  decide: onSite("devtools"),
  shares: ({ site }) => [site],
  alert: (agent, { site }, scope) => ({
    kind: "devtools",
    question: text("agents-ask-devtools", { agent: agent.label, site }),
    detail: text(
      scope ? "agents-ask-devtools-detail" : "agents-ask-devtools-detail-site",
      { agent: agent.label, site }
    ),
    choices: allowOrDeny(),
  }),
  allows: new Set(["allow"]),
  async record({ store, agent, name, allowing }) {
    const value = allowing ? "allow" : "deny";
    await store.setFilePermission(agent.agentId, "devtools", name, value);
    SvalLog.info(
      `agent ${agent.agentId}: developer tools on a site set to ${value}`
    );
  },
  refused: ({ site }) =>
    new ToolError(
      "devtools_denied",
      `The user has not allowed this agent to use developer tools on ${site}.`
    ),
  awaiting: ({ site }) =>
    `Sval is asking the user whether this agent may use developer tools on ${site}. Ask them to answer in Sval, then call again.`,
};

/**
 * Reading and adding the Markup Notes on a site's pages, replies and the
 * agent's own removals included (markup spec §6.1). The subject is
 * `{site}`. Either answer is recorded for the site, as developer tools' is.
 *
 * @type {Permission}
 */
export const MARKUP = {
  name: "markup",
  decide: onSite("markup"),
  shares: ({ site }) => [site],
  alert: (agent, { site }, scope) => ({
    kind: "markup",
    question: text("agents-ask-markup", { agent: agent.label, site }),
    detail: scope
      ? text("agents-ask-remembered")
      : text("agents-ask-remembered-site", { site }),
    choices: allowOrDeny(),
  }),
  allows: new Set(["allow"]),
  async record({ store, agent, name, allowing }) {
    const value = allowing ? "allow" : "deny";
    await store.setFilePermission(agent.agentId, "markup", name, value);
    SvalLog.info(`agent ${agent.agentId}: markup on a site set to ${value}`);
  },
  refused: ({ site }) =>
    new ToolError(
      "markup_denied",
      `The user has not allowed this agent to read or add Markup Notes on ${site}.`
    ),
  awaiting: ({ site }) =>
    `Sval is asking the user whether this agent may read and add Markup Notes on ${site}. Ask them to answer in Sval, then call again.`,
};

/**
 * Removing Markup Notes the agent did not add: the user's, another
 * person's, or another agent's (markup spec §6.2). Asked once and
 * remembered for the agent. The subject is `{}`: every caller shares the
 * agent's one alert.
 *
 * @type {Permission}
 */
export const REMOVE_NOTES = {
  name: "removeNotes",
  decide: policy => (policy ? notePermissionOf(policy, "removeNotes") : "deny"),
  shares: () => [],
  alert: agent => ({
    kind: "notes",
    question: text("agents-ask-remove-notes", { agent: agent.label }),
    detail: text("agents-ask-remembered"),
    choices: allowOrDeny(),
  }),
  allows: new Set(["allow"]),
  async record({ store, agent, allowing }) {
    const value = allowing ? "allow" : "deny";
    await store.setNotePermission(agent.agentId, "removeNotes", value);
    SvalLog.info(`agent ${agent.agentId}: removeNotes set to ${value}`);
  },
  refused: () =>
    new ToolError(
      "notes_denied",
      "The user has not allowed this agent to remove notes it didn't add."
    ),
  awaiting: () =>
    "Sval is asking the user whether this agent may remove notes it didn't add. Ask them to answer in Sval, then call again.",
};

/**
 * Opening an address in another application (spec §5.2). The subject is
 * `{site, topSite, scheme, uri, appName}`: the site of the document that
 * asked, the top-level page's (null for a blank page with none), and the
 * address. The launching site's answer decides, unless the agent can't open
 * that site or the top-level page's, which opens nothing. Make changes plays
 * no part: opening an app is a question of its own (spec §5.2). Allow
 * opens this link only; the Always choices are recorded for the scheme on
 * the site.
 *
 * @type {Permission}
 */
export const APP = {
  name: "app",
  decide(policy, { site, topSite, scheme }) {
    if (!policy) {
      return "deny";
    }
    for (const each of topSite === null ? [site] : [site, topSite]) {
      if (decideLoad(policy, each) === "deny") {
        return "deny";
      }
    }
    return appPermissionFor(policy, site, scheme) ?? "ask";
  },
  alert(agent, { site, scheme, uri, appName }, scope) {
    return {
      kind: "app",
      question: text("agents-ask-app", { agent: agent.label, site }),
      detail: appName
        ? text("agents-ask-app-detail-named", { site, scheme, app: appName })
        : text("agents-ask-app-detail", { site, scheme }),
      items: [uri.spec],
      choices: scope
        ? withAlways(
            text("agents-ask-app-always-allow", { scheme }),
            text("agents-ask-app-always-deny", { scheme })
          )
        : withAlways(
            text("agents-ask-app-always-allow-site", { scheme, site }),
            text("agents-ask-app-always-deny-site", { scheme, site })
          ),
    };
  },
  async record({ store, agent, subject, choice, name, allowing }) {
    if (choice === "allow_always" || choice === "deny_always") {
      const value = allowing ? "allow" : "deny";
      await store.setAppPermission(agent.agentId, name, subject.scheme, value);
      SvalLog.info(`agent ${agent.agentId}: an app on a site set to ${value}`);
    }
  },
};

/**
 * A site offering its tools to the agent: layer B, then layer C (site-tools
 * spec §4.1). The subject is `{site, names}`, the tools the page offers. A
 * Blocked site never may. Allow and Deny are recorded for the site.
 *
 * @type {Permission}
 */
export const SITE_TOOLS = {
  name: "site tools",
  decide(policy, { site }) {
    if (
      !policy ||
      decideLoad(policy, site) === "deny" ||
      pageToolsSettingOf(policy) === "off"
    ) {
      return "deny";
    }
    return pageToolSiteOf(policy, site) ?? "ask";
  },
  shares: ({ site }) => [site],
  alert(agent, { site, names }) {
    const said = {
      site,
      agent: agent.label,
      count: names.length,
      tools: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
        type: "unit",
        style: "short",
      }).format(names.slice(0, MAX_TOOLS_SHOWN)),
    };
    return {
      kind: "page-tools",
      question:
        names.length > MAX_TOOLS_SHOWN
          ? text("agents-ask-tools-more", {
              ...said,
              more: names.length - MAX_TOOLS_SHOWN,
            })
          : text("agents-ask-tools", said),
      detail: text("agents-ask-tools-detail", { site }),
      choices: allowOrDeny(),
    };
  },
  allows: new Set(["allow"]),
  async record({ store, agent, name, allowing }) {
    const value = allowing ? "allow" : "deny";
    await store.setPageToolSite(agent.agentId, name, value);
    SvalLog.info(
      `agent ${agent.agentId}: site tools on a site set to ${value}`
    );
  },
  refused: ({ site }) =>
    new ToolError(
      "policy_denied",
      `The user has not allowed this agent to use ${site}'s tools.`
    ),
  awaiting: ({ site }) =>
    `Sval is asking the user whether this agent may use ${site}'s tools. Ask them to answer in Sval, then call again.`,
};

/**
 * What a call of one of a site's tools does (site-tools spec §4.3), from
 * the agent's setting, the site's Make changes and the grants.
 *
 * @param {object|null} policy
 * @param {{site: string, tool: {name: string, read_only: boolean},
 *   hash: string}} subject `hash` is the tool's definition hash.
 * @returns {{action: string, always?: boolean}} As `decideCall`.
 */
export const decideSiteToolCall = (policy, { site, tool, hash }) =>
  decideCall({
    setting: pageToolsSettingOf(policy),
    changes: decideChanges(policy, site),
    hinted: tool.read_only === true,
    granted: grantMatches(policy, site, tool.name, hash),
  });

/**
 * One call of a site's tool (site-tools spec §4.3): the tool, what it says
 * it does, and the arguments it would send. The subject is
 * `{site, tool, hash, sent, always}`: `sent` is the arguments as the alert
 * shows them. Allow and Deny answer for this call. "Always allow" records a
 * grant for this definition of the tool, offered only when `always` is
 * true, so a tool the site registers or changes later asks again; "Always
 * deny" blocks the site's tools (layer C). Its answer is the choice itself.
 *
 * @type {Permission}
 */
export const SITE_TOOL_CALL = {
  name: "site tool call",
  // The user can have blocked the site, turned its tools off, or denied its
  // changes while the alert was open.
  decide: (policy, subject) =>
    SITE_TOOLS.decide(policy, subject) !== "allow" ||
    decideSiteToolCall(policy, subject).action === "refused"
      ? "deny"
      : "ask",
  alert(agent, { site, tool, sent, always }, scope) {
    const choices = allowOrDeny();
    if (always) {
      choices.push({
        id: "allow_always",
        label: scope
          ? text("agents-ask-tool-always-allow", { tool: tool.name })
          : text("agents-ask-tool-always-allow-site", {
              tool: tool.name,
              site,
            }),
      });
    }
    choices.push({
      id: "deny_always",
      label: scope
        ? text("agents-ask-tools-always-deny")
        : text("agents-ask-tools-always-deny-site", { site }),
    });
    return {
      kind: "page-tool-call",
      question: text("agents-ask-tool-call", {
        agent: agent.label,
        site,
        tool: tool.name,
      }),
      detail: tool.description
        ? text("agents-ask-tool-call-detail", {
            site,
            description: tool.description,
          })
        : text("agents-ask-tool-call-detail-undescribed", { site }),
      items: [text("agents-ask-tool-call-sends", { sent })],
      choices,
    };
  },
  async record({ store, agent, subject, choice, name }) {
    const { agentId } = agent;
    if (choice === "allow_always" && subject.always) {
      await store.grantPageTool(agentId, name, subject.tool.name, subject.hash);
      SvalLog.info(`agent ${agentId}: a site tool always allowed`);
    } else if (choice === "deny_always") {
      await store.setPageToolSite(agentId, name, "deny");
      SvalLog.info(`agent ${agentId}: site tools on a site set to deny`);
    }
    return choice;
  },
};

/**
 * @param {object} parts
 * @param {object} parts.store The agents' store, which holds each policy.
 * @param {Function} parts.ask Shows an alert (`SvalAgentAlerts`).
 * @param {(agent: object) => Promise<Window|null>} parts.whereToAsk The
 *   agent's own full window.
 * @param {() => boolean} parts.isClosed Whether agent access went off.
 * @param {object} parts.closing Ends with agent access (`Ending`).
 * @returns {{decision: Function, alert: Function, permit: Function}}
 */
export function createAsker({ store, ask, whereToAsk, isClosed, closing }) {
  /**
   * The alerts in flight, by permission, agent and what the permission
   * shares. A call that gave up waiting, a retry, and a page asking the
   * same question all wait on one alert.
   *
   * @type {Map<string, {answer: Promise<string>}>}
   */
  const inFlight = new Map();

  /**
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @returns {"allow"|"deny"|"ask"} What the agent's policy says now.
   */
  const policySays = (permission, agent, subject) =>
    permission.decide(store.policyOf(agent.agentId), subject);

  /**
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @returns {{decision: "allow"|"deny"|"ask", byHostRules: boolean}} What
   *   the agent's policy says now, and whether it is a refusal of a
   *   question the policy leaves open for an unattended agent, which
   *   nobody is at the host to answer (tailnet-agents spec §5).
   */
  const ruling = (permission, agent, subject) => {
    const said = policySays(permission, agent, subject);
    const byHostRules = said === "ask" && store.isUnattended(agent.agentId);
    return { decision: byHostRules ? "deny" : said, byHostRules };
  };

  /**
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @returns {"allow"|"deny"|"ask"} As `ruling`.
   */
  const decision = (permission, agent, subject) =>
    ruling(permission, agent, subject).decision;

  /**
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @returns {boolean} As `ruling`.
   */
  const byHostRules = (permission, agent, subject) =>
    ruling(permission, agent, subject).byHostRules;

  /**
   * Asks, and records the answer. A window that closed under the alert
   * records nothing.
   *
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @param {Promise<Window|null>} win Where to ask.
   * @returns {Promise<string>} `allow`, `deny`, `no_window`, or what the
   *   permission's `record` answers.
   */
  async function asked(permission, agent, subject, win) {
    const { site } = subject;
    let settled = null;
    const decided = () => {
      const policy = store.policyOf(agent.agentId);
      const now = permission.settles
        ? permission.settles(policy, subject)
        : permission.decide(policy, subject);
      settled = now === "ask" ? null : now;
      return settled;
    };
    // Formatted each time the alert is drawn, in the language Sval is in
    // then.
    const answered = await ask(await win, () => {
      // A permission for the agent as a whole names no site, and its alert
      // has no "Remember for" menu.
      const scope = site === undefined ? undefined : scopeMenuOf(site);
      return {
        ...permission.alert(agent, subject, scope),
        defaultChoice: "deny",
        scope,
        decided,
      };
    });
    // The policy holds this answer already, for the site or a wider one.
    if (settled) {
      return isClosed() ? "deny" : settled;
    }
    const { choice, name } = answerOf(answered, site);
    if (choice === "no_window") {
      return "no_window";
    }
    if (isClosed()) {
      return "deny";
    }
    const allowing = (permission.allows ?? ALLOWS).has(choice);
    // Read again: the user can have blocked the site while the alert was
    // open, and an Allow given then must not open it.
    if (
      allowing &&
      !permission.decidesItself &&
      decision(permission, agent, subject) === "deny"
    ) {
      SvalLog.info(
        `agent ${agent.agentId}: an Allow came for a site now blocked`
      );
      return "deny";
    }
    const said = await permission.record({
      store,
      agent,
      subject,
      choice,
      name,
      allowing,
      option: answered?.option,
    });
    return said ?? (allowing ? "allow" : "deny");
  }

  /**
   * The alert about `subject`, opening one if none that the permission
   * shares is open.
   *
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @param {Promise<Window|null>} [win] Where to ask: the agent's own full
   *   window unless given.
   * @returns {{answer: Promise<string>}}
   */
  function alert(permission, agent, subject, win = whereToAsk(agent)) {
    if (!permission.shares) {
      return { answer: asked(permission, agent, subject, win) };
    }
    return alertOnce(
      inFlight,
      JSON.stringify([
        permission.name,
        agent.agentId,
        ...permission.shares(subject),
      ]),
      () => asked(permission, agent, subject, win)
    );
  }

  /**
   * Resolves once the agent may, asking the user about what they have not
   * decided. A call that stops waiting (`ApprovalWait`) answers
   * `awaiting_approval` and leaves the alert up; the answer is recorded, so
   * the agent's retry reads it.
   *
   * @param {Permission} permission
   * @param {object} agent
   * @param {object} subject
   * @param {object} wait The call's `ApprovalWait`.
   * @returns {Promise<void>} Every refusal throws the permission's
   *   `refused`, carrying the host's rules for an unattended agent's
   *   question.
   */
  async function permit(permission, agent, subject, wait) {
    const { decision: now, byHostRules: refused } = ruling(
      permission,
      agent,
      subject
    );
    if (now === "allow") {
      return;
    }
    if (refused) {
      throw refusedByHostRules(permission.refused(subject).code);
    }
    if (
      now === "deny" ||
      (await awaitAnswer({
        wait,
        answer: () => alert(permission, agent, subject).answer,
        awaiting: permission.awaiting(subject),
        closing,
      })) !== "allow"
    ) {
      throw permission.refused(subject);
    }
  }

  return { ruling, decision, byHostRules, alert, permit };
}
