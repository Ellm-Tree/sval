/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The agent workspaces the user has taken control of (agent-control spec §6).
 *
 * An agent's workspace is the agent's until the user presses Take control in
 * its window. That pauses the agent across the whole workspace, every tab in
 * it and every tab opened in it until the user gives it back, whoever opens
 * it: every tool that acts there fails with `user_in_control`, and each tab
 * behaves as one of the user's. Each gate answers "not the agent's" for its
 * tabs (`SvalAgentGate`): their loads are not checked against site policy,
 * what the user sends is not held, their dialogs are not answered, their file
 * pickers open and their downloads are the user's. Only the user's Give back
 * restores every rule; no tool reaches it. A tab the user drags out of the
 * agent's workspace is the user's once the tree files it under their own,
 * whatever state it was in (`SvalAgentTabRegistry`).
 *
 * The record is kept twice. By workspace node id, in the device's local
 * settings (`SvalLocalSettings`), so the take outlives every tab's content: a
 * discarded tab, a closed tab brought back, a crash and a restart find the
 * workspace still the user's, and the tools refuse it before any tab has a
 * browser (`isWorkspaceHeld`). And by `browserId`, for the content of each
 * tab in the workspace (`tabsIn`), in whichever window the tab is,
 * shown there or kept hidden: the `browserId` stays with the content as it
 * moves between `<browser>` elements and windows and is never reused, for
 * the gates' checks, which see only browsing contexts. The gates read the
 * first through the tree: a tab filed under a held workspace is in the
 * user's control because of where it is, every tab opened there included
 * (`isUserInControl`). A take and a Give back write both in one call
 * (`holdWorkspace`), and content that arrives later in a tab filed there
 * follows the workspace (`followWorkspace`). Both are shared by every gate
 * and every window, so they hold across agent access being switched off and
 * on.
 *
 * Taking control wins over a tool already running in the workspace. Its
 * pending page queries reject with `user_in_control` (`untilTaken`, which
 * `SvalAgentPageParent` races every query against), a load it started is
 * stopped (`SvalAgentTabs.navigate`), the page actor refuses any input still
 * to come (`SvalAgentPageChild`), and every input or load is checked again
 * just before it is dispatched (`refuseIfUserHolds`), however long the tool
 * waited before it.
 *
 * An agent pauses itself by handing its workspace to the user with what it
 * needs from them (`handToUser`). Its tools are refused as in a taken
 * workspace, and what it has under way ends the same way, but the workspace
 * stays the agent's: only the user's own press of Take control makes a tab
 * theirs for the gates (`isUserInControl`), so what a page the agent acted
 * on does after the hand-over is still held, checked and asked about. The
 * agent stays paused until the user has taken the workspace and given it
 * back (`isWorkspacePaused`), or until its call is cancelled or its
 * connection closes before the user takes it (`withdrawHandOver`).
 *
 * Stop is the user's other way to halt an agent (spec §6): it refuses every
 * call the agent makes with `stopped_by_user` until the user presses Resume,
 * and leaves the workspace the agent's. It is kept by workspace node id in
 * the same settings as a take, so it holds across a restart, and covers each
 * agent paired with the workspace. It ends what the agent has under way as a
 * take does, through the same waits (`untilTaken`) and checks
 * (`refuseIfUserHolds`, `refuseIfWorkspaceHeld`), with its own code, and the
 * agent's session answers a call still running with it at once
 * (`untilStopped`, which `SvalAgentSession` races every call against).
 *
 * Taking control changes who owns the input from then on, and nothing the
 * agent's input already set off. An action window the agent's input opened
 * before the take goes on judging the writes it would have held until it
 * closes, and writes already held wait for their alert (`SvalAgentGate`). The
 * gate's other checks answer for each tab as the user's, and a page load
 * held for a site alert when the user takes control goes on as theirs.
 */

import { ToolError } from "moz-src:///browser/components/sval/SvalAgentErrors.sys.mjs";
import { onTabGone } from "moz-src:///browser/components/sval/SvalAgentTabLife.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  descendantIds,
  TAB,
  WORKSPACE,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

/**
 * Notified with a tab content's `browserId` as data whenever it changes
 * hands, so every window redraws the tab's layer wherever the tab is, and
 * with "0" when a workspace does, for what has no content.
 */
export const CONTROL_TOPIC = "sval-agent-control-changed";

const text = textFrom("sval/agents.ftl");

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  agentHomeOfId:
    "moz-src:///browser/components/sval/SvalAgentTabRegistry.sys.mjs",
  takeHomeOf: "moz-src:///browser/components/sval/SvalAgentTabRegistry.sys.mjs",
  SvalSessionStore:
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  userNodes:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
});

/** The `browserId`s of the tab contents in the user's control. */
const taken = new Set();

/**
 * The device's local settings, where takes are kept by workspace node id.
 * Handed over as the profile's session starts (`SvalSession.start`), with no
 * window open in a Sval an agent started silently; every window shares the
 * one store (`SvalLocalSettings.open`).
 *
 * @type {object|null}
 */
let settings = null;

/**
 * For each tab the user holds, the history entries there were when they
 * took it, by `browserId`; and for each tab given back, the entries the user
 * made while holding it, which `navigate_tab` never goes back or forward to
 * (`isUserEntry`).
 *
 * @type {Map<number, Set<number>>}
 */
const entriesAtTake = new Map();
/** @type {Map<number, Set<number>>} */
const userEntries = new Map();
/**
 * The history entries the agent's own navigations made, by `browserId`:
 * what the agent may step into in a tab whose record of the user's entries
 * is gone (`isUserEntry`).
 *
 * @type {Map<number, Set<number>>}
 */
const agentEntries = new Map();

/**
 * The loads of the agent's under way (`navigate`), by `browserId`: how many
 * calls are waiting on one. Two calls can navigate one tab at once, as one
 * waits its turn or on the user while the other loads, and each ends only
 * its own mark.
 *
 * @type {Map<number, number>}
 */
const navigating = new Map();

let dispatchingAgentLoad = false;

/**
 * Keeps takes in `store` by workspace node id from now on.
 *
 * @param {object} store A `SvalLocalSettings` store.
 */
export function useSettings(store) {
  settings = store;
}

/**
 * Forgets the takes of workspaces that are gone, and the user-history marks
 * of tabs that cannot come back: not in the document, and not in any of
 * Firefox's lists of closed tabs and windows, from which a tab returns as the
 * same node. Takes are kept by workspace, so a take kept under any other
 * node is dropped: the user takes the workspace again if they want it.
 *
 * @param {object} nodes The document's nodes, by id.
 * @returns {boolean} Whether anything changed.
 */
export function forgetGoneTabs(nodes) {
  if (!settings) {
    return false;
  }
  let dropped = false;
  for (const id of settings.userHeldIds()) {
    if (nodes[id]?.kind !== WORKSPACE) {
      settings.setUserHeld(id, false);
      dropped = true;
    }
  }
  for (const id of settings.agentStoppedIds()) {
    if (nodes[id]?.kind !== WORKSPACE) {
      settings.setAgentStopped(id, false);
      dropped = true;
    }
  }
  const keep = new Set(Object.keys(nodes));
  for (const id of closedTabNodeIds()) {
    keep.add(id);
  }
  return settings.forgetAgentTabsOtherThan(keep) || dropped;
}

/**
 * @returns {string[]} The node ids of the tabs Firefox could reopen.
 */
function closedTabNodeIds() {
  const states = [
    ...lazy.SvalSessionStore.getAllClosedTabData().map(t => t.state),
    ...lazy.SvalSessionStore.getClosedWindowData().flatMap(w => w.tabs ?? []),
  ];
  return states
    .map(state => state?.extData?.[lazy.SvalTabs.NODE_ID_KEY])
    .filter(Boolean);
}

/**
 * @param {string} workspaceId An agent's workspace node id.
 * @returns {boolean} Whether the user has taken control of that workspace.
 *   Before the settings that keep takes are read every workspace counts as
 *   taken, so nothing is let through on a record not yet known. Every
 *   window's panel hands them over before it starts agent access or draws a
 *   layer (`SvalPanel.init`).
 */
export function isWorkspaceHeld(workspaceId) {
  if (!workspaceId) {
    return false;
  }
  return settings ? settings.isUserHeld(workspaceId) : true;
}

/**
 * Records, or drops, a take of a workspace, writes it down at once, since a
 * take must survive the browser quitting straight after, and tells every
 * window (`CONTROL_TOPIC`). The content of every tab in the workspace
 * changes hands with it, in whichever window the tab is and whether or not
 * it shows there (`tabsIn`): a take ends what the agent has under way in
 * each (`takeControl`), and a Give back hands each to the agent again
 * (`giveBack`). The content of a tab the tree files anywhere else is left as
 * it is.
 *
 * A Give back also marks as the user's the history of every tab that can
 * come back with pages the user loaded while no record of them is left
 * (`markUserHistory`): the record goes with a tab's content. That is each
 * tab the tree holds in the workspace whose content was not given back
 * here, unloaded in a window or open in none, and each closed tab Firefox
 * can reopen, whichever workspace it closed in: a closed tab has no node
 * to read its workspace from.
 *
 * @param {string} workspaceId
 * @param {boolean} held
 * @throws {Error} When there are no settings to keep the take in. A take
 *   that cannot be kept is not made.
 */
export function holdWorkspace(workspaceId, held) {
  if (!workspaceId) {
    return;
  }
  if (!settings) {
    throw new Error("the settings that keep takes are not read yet");
  }
  if (!held) {
    handedOver.delete(workspaceId);
  }
  if (settings.isUserHeld(workspaceId) === held) {
    return;
  }
  settings.setUserHeld(workspaceId, held);
  settings
    .flush()
    .catch(err =>
      SvalLog.warn(`a take was not written down: ${SvalLog.errorName(err)}`)
    );
  const tabs = tabsIn(workspaceId);
  if (held) {
    const count = tabs.filter(({ id }) => take(id)).length;
    SvalLog.info(
      `the user took control of an agent's workspace, tabs: ${count}`
    );
  } else {
    const unrecorded = new Set([
      ...tabs.map(({ nodeId }) => nodeId),
      ...tabNodeIdsIn(workspaceId),
      ...closedTabNodeIds(),
    ]);
    let count = 0;
    for (const { id, nodeId } of tabs) {
      if (id && giveBack(id, nodeId)) {
        unrecorded.delete(nodeId);
        count++;
      }
    }
    SvalLog.info(`the user gave an agent's workspace back, tabs: ${count}`);
    markUserHistory([...unrecorded]);
  }
  Services.obs.notifyObservers(null, CONTROL_TOPIC, "0");
}

/**
 * Keeps the content of one tab to the take of the workspace its tab is in.
 * Content that arrives in a tab of a workspace the user holds is theirs
 * before anything loads in it: a tab opened or filed there, and one whose
 * browser goes in again after a discard or a restart. Content already in
 * the user's control that lands in an agent's workspace they do not hold,
 * such as a copy of one of their tabs, takes the workspace for them. The
 * content of a tab in no agent's workspace is left as it is.
 *
 * @param {number} browserId
 * @param {?string} home The agent's workspace its tab is in
 *   (`SvalAgentTabRegistry.takeHomeOf`), or null.
 */
export function followWorkspace(browserId, home) {
  if (!browserId || !home) {
    return;
  }
  if (isWorkspaceHeld(home)) {
    takeControl(browserId);
  } else if (taken.has(browserId)) {
    try {
      holdWorkspace(home, true);
    } catch (err) {
      // Not kept, and the content stays the user's all the same (`taken`).
      SvalLog.warn(`a take could not be kept: ${SvalLog.errorName(err)}`);
    }
  }
}

/**
 * @param {number} browserId
 * @returns {Set<number>} The ids of the history entries the tab has now.
 */
function entryIds(browserId) {
  const ids = new Set();
  try {
    const history =
      BrowsingContext.getCurrentTopByBrowserId(browserId)?.sessionHistory;
    for (let i = 0; i < (history?.count ?? 0); i++) {
      ids.add(history.getEntryAtIndex(i).ID);
    }
  } catch (err) {
    SvalLog.warn(
      `a tab's history could not be read: ${SvalLog.errorName(err)}`
    );
  }
  return ids;
}

/**
 * Records the entry `browserId`'s tab shows now as one the agent's own
 * navigation made.
 *
 * @param {number} browserId
 */
export function recordAgentEntry(browserId) {
  try {
    const history =
      BrowsingContext.getCurrentTopByBrowserId(browserId)?.sessionHistory;
    if (!history || history.index < 0) {
      return;
    }
    let ids = agentEntries.get(browserId);
    if (!ids) {
      ids = new Set();
      agentEntries.set(browserId, ids);
    }
    ids.add(history.getEntryAtIndex(history.index).ID);
  } catch (err) {
    SvalLog.warn(
      `a tab's history could not be read: ${SvalLog.errorName(err)}`
    );
  }
}

/**
 * Whether the agent must not step into a history entry, as one the user may
 * have made while holding the tab. The entries the user made are known by
 * the tab's content; a tab whose content has gone since, by a discard or a
 * restart, and that held any (`SvalLocalSettings.hasUserHistory`), lets the
 * agent into only the entries its own navigations made since.
 *
 * @param {number} browserId
 * @param {number} entryId A session history entry's `ID`.
 * @param {string|null} nodeId The tab's node id.
 * @returns {boolean}
 */
export function isUserEntry(browserId, entryId, nodeId) {
  if (userEntries.get(browserId)?.has(entryId)) {
    return true;
  }
  if (!nodeId) {
    return false;
  }
  if (!settings) {
    return true;
  }
  if (!settings.hasUserHistory(nodeId) || userEntries.has(browserId)) {
    return false;
  }
  return !agentEntries.get(browserId)?.has(entryId);
}

/**
 * Marks a load of the agent's under way in the tab until the function it
 * returns is called. The gate attributes a load it holds for its site to
 * whoever started it (`SvalAgentGate`'s `hold`), and a take cancels the
 * agent's.
 *
 * @param {number} browserId
 * @returns {Function} `done`.
 */
export function beginAgentNavigation(browserId) {
  navigating.set(browserId, (navigating.get(browserId) ?? 0) + 1);
  let ended = false;
  return () => {
    if (ended) {
      return;
    }
    ended = true;
    const left = navigating.get(browserId) - 1;
    if (left > 0) {
      navigating.set(browserId, left);
    } else {
      navigating.delete(browserId);
    }
  };
}

/**
 * @param {number} browserId
 * @returns {boolean} Whether a load of the agent's is under way in the tab.
 */
export function isAgentNavigating(browserId) {
  return navigating.has(browserId);
}

/**
 * Runs `load`, a call that starts or stops a load of the agent's, with the
 * agent's tab letting it through: under the layer the tab refuses every
 * load, stop and history step the browser chrome asks of it
 * (`SvalAgentMarking`), and passes only those made inside this.
 *
 * @param {Function} load Called synchronously.
 * @returns {*} What `load` returned.
 */
export function asAgentLoad(load) {
  const before = dispatchingAgentLoad;
  dispatchingAgentLoad = true;
  let result;
  try {
    result = load();
  } finally {
    dispatchingAgentLoad = before;
  }
  // The flag is down again whatever `load` is, but a `load` that does its
  // loading later would do it unmarked: every caller's must be synchronous.
  if (typeof result?.then === "function") {
    throw new TypeError("asAgentLoad takes a load that runs synchronously");
  }
  return result;
}

/**
 * @returns {boolean} Whether the agent's own load is being dispatched now.
 */
export function isAgentLoadDispatch() {
  return dispatchingAgentLoad;
}

/**
 * Notified with a `<browser>` as subject as an agent's tool starts acting in
 * its tab, with data the line the window's overlay shows for it
 * (`activityText`).
 */
export const AGENT_ACTIVITY_TOPIC = "sval-agent-activity";

/**
 * Notified as `AGENT_ACTIVITY_TOPIC` is, as a tool's call ends in the tab,
 * with the line for what it did, or nothing.
 */
export const AGENT_ACTED_TOPIC = "sval-agent-acted";

/**
 * The overlay's line for a tool acting on a page: what it is doing, and the
 * site, so the user sees where as well as what.
 *
 * @param {string} doing What the tool is doing or did (its `activity` or
 *   `did`, `SvalAgentToolTable`), or nothing.
 * @param {string} [site] The page's host and port, if it has one.
 * @returns {string}
 */
export function activityText(doing, site) {
  return doing && site ? text("agents-doing-on-site", { doing, site }) : doing;
}

/**
 * Tells `browser`'s window what an agent's tool is doing in it.
 *
 * @param {Element} browser
 * @param {string} doing The tool's `activity` or `did`, or nothing.
 * @param {string} [site] The site it acts on, when that is not the page's
 *   own, as for a load.
 * @param {boolean} [acting] False for the line a call leaves as it ends.
 */
export function reportActivity(browser, doing, site, acting = true) {
  let host = site;
  if (host === undefined) {
    try {
      host = browser.currentURI?.hostPort || "";
    } catch {
      host = "";
    }
  }
  Services.obs.notifyObservers(
    browser,
    acting ? AGENT_ACTIVITY_TOPIC : AGENT_ACTED_TOPIC,
    activityText(doing, host)
  );
}

/**
 * What waits on each tab being taken or its agent stopped, by `browserId`:
 * for each wait, what it does at once, then the rejection of the promise
 * `untilTaken` handed out, with the error it is called with.
 *
 * @type {Map<number, Set<Function>>}
 */
const waiting = new Map();

/**
 * Ends every wait on the tab whose content is `browserId` with `err`.
 *
 * @param {number} browserId
 * @param {ToolError} err
 */
function endWaits(browserId, err) {
  for (const stop of waiting.get(browserId) ?? []) {
    stop(err);
  }
  waiting.delete(browserId);
}

/**
 * @param {number} browserId
 */
function changed(browserId) {
  if (taken.has(browserId)) {
    endWaits(browserId, userInControl());
  }
  Services.obs.notifyObservers(null, CONTROL_TOPIC, String(browserId));
}

/**
 * @param {Element} browser A `<browser>`.
 * @returns {number} Its content's `browserId`, or 0 for one with no content.
 */
function contentIdOf(browser) {
  try {
    return browser?.browsingContext?.browserId ?? 0;
  } catch {
    return 0;
  }
}

const STOP_ANSWERED = "stop_answered";

/**
 * Why the agent may not act in a workspace: the one answer every refusal
 * and every wait reads, from every record of a halt, in one order.
 *
 * @param {?string} workspaceId An agent's workspace node id.
 * @returns {?string} `"user_in_control"`, `"stopped_by_user"`, or null
 *   where the agent may act. `STOP_ANSWERED` is a workspace whose agent
 *   goes on while a call Stop answered is still running (`stoppedCalls`).
 */
function haltOf(workspaceId) {
  if (isWorkspacePaused(workspaceId)) {
    return "user_in_control";
  }
  if (isWorkspaceStopped(workspaceId)) {
    return "stopped_by_user";
  }
  return stoppedCalls.has(workspaceId) ? STOP_ANSWERED : null;
}

/**
 * @param {number} browserId
 * @returns {?string} `haltOf` for the tab whose content is `browserId`:
 *   content in the user's control (`taken`), then the workspace the tab is
 *   filed under.
 */
function haltIn(browserId) {
  if (!browserId) {
    return null;
  }
  return taken.has(browserId)
    ? "user_in_control"
    : haltOf(lazy.agentHomeOfId(browserId));
}

/**
 * @param {?string} halt What `haltOf` answered.
 * @returns {?ToolError} The refusal for it. A call Stop answered was told
 *   it stopped, so what it does next is refused as stopped.
 */
function refusalFor(halt) {
  if (!halt) {
    return null;
  }
  return halt === "user_in_control" ? userInControl() : stoppedByUser();
}

/**
 * @param {number} browserId
 * @returns {?ToolError} The refusal for an agent paused for the user or
 *   stopped in the tab whose content is `browserId`, which is what changes
 *   as the user presses a control. A workspace where only a call Stop
 *   answered still runs has none: no press ends that, so nothing that
 *   follows the presses (`untilTaken`, `isAgentHalted`) may wait on it.
 */
function pausedOrStopped(browserId) {
  const halt = haltIn(browserId);
  return halt === STOP_ANSWERED ? null : refusalFor(halt);
}

/**
 * @param {number} browserId
 * @returns {boolean} Whether the agent is paused for the user, or stopped,
 *   in the tab whose content is `browserId`: what its pages are told
 *   (`SvalAgentPageParent`), and when the loads it has under way are
 *   cancelled (`SvalAgentGate`).
 */
export function isAgentHalted(browserId) {
  return !!pausedOrStopped(browserId);
}

/**
 * Refuses a query to a page in the tab whose content is `browserId` while
 * the agent may not act there (`haltOf`).
 *
 * @param {number} browserId
 */
export function refuseIfHaltedIn(browserId) {
  const refusal = refusalFor(haltIn(browserId));
  if (refusal) {
    throw refusal;
  }
}

/**
 * Refuses an agent's input or load in `browser` while the agent may not act
 * there (`haltOf`). Called just before the input or load is dispatched: a
 * call can reach here long after its last check, past a wait that neither a
 * take nor Stop ends.
 *
 * @param {Element} browser A `<browser>`.
 */
export function refuseIfUserHolds(browser) {
  refuseIfHaltedIn(contentIdOf(browser));
}

/**
 * What each agent asked of the user as it handed its workspace to them
 * (`handToUser`), by workspace id, kept until the user gives the workspace
 * back or the hand-over is withdrawn (`withdrawHandOver`). An entry for a workspace the user does not hold is the one record
 * that its agent waits for them to take it. A restart keeps none: the call
 * that waited is gone with its session, and the workspace is the agent's,
 * behind every gate.
 *
 * @type {Map<string, string>}
 */
const handedOver = new Map();

/**
 * An agent hands its workspace to the user with what it needs from them. The
 * agent is paused from here on (`isWorkspacePaused`), what it has under way
 * in its tabs ends as at a take (`untilTaken`), and every window showing the
 * workspace says what the agent asked (`CONTROL_TOPIC`). The workspace is
 * the user's only once they press Take control (`holdWorkspace`).
 *
 * @param {string} workspaceId
 * @param {string} message
 */
export function handToUser(workspaceId, message) {
  handedOver.set(workspaceId, message);
  SvalLog.info("an agent handed its workspace to the user");
  const ids = contentIdsIn(workspaceId);
  for (const id of ids) {
    endWaits(id, userInControl());
  }
  announce(ids);
}

/**
 * Withdraws a hand-over whose call the agent cancelled or whose connection
 * closed: nothing waits for the user, so the agent is paused no longer. A
 * workspace the user has taken stays theirs, with what the agent asked,
 * until they give it back.
 *
 * @param {string} workspaceId
 */
export function withdrawHandOver(workspaceId) {
  if (isWorkspaceHeld(workspaceId) || !handedOver.delete(workspaceId)) {
    return;
  }
  SvalLog.info("an agent's hand-over to the user was withdrawn");
  announce(contentIdsIn(workspaceId));
}

/**
 * Tells every window that a workspace, and each tab content in it, may have
 * changed hands (`CONTROL_TOPIC`).
 *
 * @param {number[]} ids The `browserId`s of the workspace's tabs.
 */
function announce(ids) {
  for (const id of ids) {
    Services.obs.notifyObservers(null, CONTROL_TOPIC, String(id));
  }
  Services.obs.notifyObservers(null, CONTROL_TOPIC, "0");
}

/**
 * @param {string} workspaceId
 * @returns {?string} What the agent asked of the user as it handed them the
 *   workspace, until they give it back.
 */
export function handedOverMessage(workspaceId) {
  return handedOver.get(workspaceId) ?? null;
}

/**
 * @param {string} workspaceId An agent's workspace node id.
 * @returns {boolean} Whether the agent is paused there for the user, so
 *   every tool that acts there answers `user_in_control`: the user has taken
 *   the workspace, or the agent handed it to them and they have not given it
 *   back.
 */
export function isWorkspacePaused(workspaceId) {
  return isWorkspaceHeld(workspaceId) || handedOver.has(workspaceId);
}

/**
 * A promise that settles once the user gives back `workspaceId`, at once if
 * its agent is not paused for them. `done` stops the wait.
 *
 * @param {string} workspaceId
 * @returns {{promise: Promise<void>, done: Function}}
 */
export function untilGivenBack(workspaceId) {
  const { promise, resolve } = Promise.withResolvers();
  let listening = true;
  const done = () => {
    if (listening) {
      listening = false;
      Services.obs.removeObserver(check, CONTROL_TOPIC);
    }
  };
  const check = () => {
    if (!isWorkspacePaused(workspaceId)) {
      done();
      resolve();
    }
  };
  Services.obs.addObserver(check, CONTROL_TOPIC);
  check();
  return { promise, done };
}

/**
 * The user gives the agent's workspace back: the one way a take ends, and
 * the only time content in the user's control goes back to the agent.
 *
 * @param {string} workspaceId
 * @throws {Error} When there are no settings to keep the give-back in, which
 *   leaves the workspace the user's.
 */
export function giveBackWorkspace(workspaceId) {
  holdWorkspace(workspaceId, false);
}

/**
 * Refuses what an agent does in `workspaceId` while it may not act there
 * (`haltOf`).
 *
 * @param {string} workspaceId
 */
export function refuseIfWorkspaceHeld(workspaceId) {
  const refusal = refusalFor(haltOf(workspaceId));
  if (refusal) {
    throw refusal;
  }
}

/**
 * A promise that rejects with `user_in_control` once the user takes control
 * of the tab whose content is `browserId` or its agent hands its workspace
 * to them, or with `stopped_by_user` once they stop its agent, and never
 * settles otherwise. `done` stops the wait.
 *
 * @param {number} browserId
 * @param {Function} [onTaken] Called the moment the tab is taken or its
 *   agent stopped, before anything else hears of it: before the gates
 *   release what they hold for the tab (`CONTROL_TOPIC`), and before the
 *   promise's own handlers run.
 * @returns {{promise: Promise<never>, done: Function}}
 */
export function untilTaken(browserId, onTaken) {
  const { promise, reject: rejectWith } = Promise.withResolvers();
  promise.catch(() => {});
  const reject = err => {
    onTaken?.();
    rejectWith(err);
  };
  const refusal = pausedOrStopped(browserId);
  if (refusal) {
    reject(refusal);
    return { promise, done() {} };
  }
  let set = waiting.get(browserId);
  if (!set) {
    set = new Set();
    waiting.set(browserId, set);
  }
  set.add(reject);
  return {
    promise,
    done() {
      set.delete(reject);
      if (!set.size && waiting.get(browserId) === set) {
        waiting.delete(browserId);
      }
    },
  };
}

/**
 * @param {number} browserId
 * @returns {boolean} Whether the tab whose content is `browserId` is in the
 *   user's control: it is filed under an agent's workspace the user holds,
 *   as the tree says (`SvalAgentTabRegistry`), so every tab there is, the
 *   ones opened since included; or its content was taken with its
 *   workspace and has not been given back.
 */
export function isUserInControl(browserId) {
  return (
    !!browserId &&
    (taken.has(browserId) || isWorkspaceHeld(lazy.agentHomeOfId(browserId)))
  );
}

/**
 * Puts the tab whose content is `browserId` in the user's control: a tab in
 * a workspace the user holds (`holdWorkspace`, `followWorkspace`), or one a
 * page in such a tab opened (`SvalAgentGate`). The history entries it has
 * are noted as it is taken, so the ones the user makes can be told from
 * them at the Give back.
 *
 * @param {number} browserId
 * @returns {boolean} Whether this changed anything.
 */
export function takeControl(browserId) {
  if (!take(browserId)) {
    return false;
  }
  SvalLog.info(`tab content ${browserId} is in the user's control`);
  return true;
}

/**
 * `takeControl` without its log line, for `holdWorkspace`, which logs one
 * line for all of a workspace's tabs.
 *
 * @param {number} browserId
 * @returns {boolean} Whether this changed anything.
 */
function take(browserId) {
  if (!browserId || taken.has(browserId)) {
    return false;
  }
  taken.add(browserId);
  entriesAtTake.set(browserId, entryIds(browserId));
  changed(browserId);
  return true;
}

/**
 * Gives the tab whose content is `browserId` back to its agent, and notes
 * that its history holds entries the user made, if it does.
 *
 * @param {number} browserId
 * @param {string} [nodeId] The tab's node id.
 * @returns {boolean} Whether this changed anything.
 */
export function giveBack(browserId, nodeId) {
  if (!taken.delete(browserId)) {
    return false;
  }
  const before = entriesAtTake.get(browserId) ?? new Set();
  entriesAtTake.delete(browserId);
  const made = userEntries.get(browserId) ?? new Set();
  // A tab marked as holding the user's history (`markUserHistory`) keeps as
  // theirs every earlier entry the agent's own navigations did not make, as
  // `isUserEntry` reads the mark. With a record of its own, `isUserEntry`
  // reads an entry missing from it as the agent's.
  const marked = !!nodeId && !!settings?.hasUserHistory(nodeId);
  for (const id of entryIds(browserId)) {
    if (!before.has(id) || (marked && !agentEntries.get(browserId)?.has(id))) {
      made.add(id);
    }
  }
  userEntries.set(browserId, made);
  if (made.size && nodeId && settings && !settings.hasUserHistory(nodeId)) {
    settings.setUserHistory(nodeId, true);
    settings
      .flush()
      .catch(err =>
        SvalLog.warn(`a tab's history was not noted: ${SvalLog.errorName(err)}`)
      );
  }
  changed(browserId);
  return true;
}

/**
 * Carries the mark that a tab holds history entries the user made
 * (`isUserEntry`) onto a copy of it filed under node `toNodeId`. The copy's
 * history is its original's, and its content is new, so only the mark kept
 * by node can keep the agent out of those entries in it.
 *
 * @param {number} fromBrowserId The original's content, or 0 when it is gone.
 * @param {string} fromNodeId The original's node id.
 * @param {string} toNodeId The copy's node id.
 */
export function inheritUserHistory(fromBrowserId, fromNodeId, toNodeId) {
  if (!toNodeId || !settings || settings.hasUserHistory(toNodeId)) {
    return;
  }
  const made =
    !!userEntries.get(fromBrowserId)?.size ||
    (!!fromNodeId && settings.hasUserHistory(fromNodeId));
  if (made) {
    markUserHistory(toNodeId);
  }
}

/**
 * Notes that the tab filed under node `nodeId` holds history entries the
 * user made, so the agent steps only into entries its own navigations make
 * from here on (`isUserEntry`). A tab the user hands to an agent with its
 * history kept from it is marked so (agent-control spec §5.4).
 *
 * @param {string|string[]} nodeId A tab's node id, or several, written
 *   down together.
 */
export function markUserHistory(nodeId) {
  const unmarked = [nodeId]
    .flat()
    .filter(id => id && settings && !settings.hasUserHistory(id));
  if (!unmarked.length) {
    return;
  }
  for (const id of unmarked) {
    settings.setUserHistory(id, true);
  }
  settings
    .flush()
    .catch(err =>
      SvalLog.warn(`a tab's history was not noted: ${SvalLog.errorName(err)}`)
    );
}

/**
 * Drops the record for a tab that is gone, or that the user took out of the
 * agent's workspace for good, which no gate watches again.
 *
 * @param {number} browserId
 */
export function forgetControl(browserId) {
  entriesAtTake.delete(browserId);
  userEntries.delete(browserId);
  agentEntries.delete(browserId);
  if (taken.delete(browserId)) {
    changed(browserId);
  }
}
onTabGone(forgetControl);

/**
 * @returns {ToolError} The refusal every tool answers in a workspace whose
 *   agent is paused for the user.
 */
export function userInControl() {
  return new ToolError("user_in_control");
}

/**
 * @returns {ToolError} The refusal every call of an agent the user has
 *   stopped answers.
 */
export function stoppedByUser() {
  return new ToolError("stopped_by_user");
}

/**
 * @param {string} workspaceId An agent's workspace node id.
 * @returns {boolean} Whether the user has stopped the agent working there.
 *   Before the settings that keep Stops are read every workspace counts as
 *   stopped, as it counts as taken (`isWorkspaceHeld`).
 */
export function isWorkspaceStopped(workspaceId) {
  if (!workspaceId) {
    return false;
  }
  return settings ? settings.isAgentStopped(workspaceId) : true;
}

/**
 * The calls Stop answered whose tools are still running, by workspace node
 * id (`untilStopped`'s `keepStopped`). The agent has been told each one
 * stopped, so none may act from then on, a Resume meanwhile included: the
 * workspace is refused at every step (`refuseIfWorkspaceHeld`,
 * `refuseIfHaltedIn`) until they have all ended.
 *
 * @type {Map<string, Set<Promise>>}
 */
const stoppedCalls = new Map();

/**
 * What waits on a workspace's agent being stopped, by workspace node id
 * (`untilStopped`).
 *
 * @type {Map<string, Set<Function>>}
 */
const stopWaits = new Map();

/**
 * The tabs in a workspace, in every window
 * (`SvalAgentTabRegistry.takeHomeOf`): what a take, a Give back, a
 * hand-over and a Stop of the workspace reach. A window keeps a tab loaded
 * and hidden for a workspace it has stopped showing, so the windows showing
 * the workspace hold only some of them, and such a window's own hidden tabs
 * are another workspace's.
 *
 * @param {string} workspaceId
 * @returns {{id: number, nodeId: ?string}[]} Each one's `browserId`, 0 for
 *   a tab with no content, and its tab's node id.
 */
function tabsIn(workspaceId) {
  const found = [];
  for (const win of Services.wm.getEnumerator("navigator:browser")) {
    for (const tab of lazy.SvalTabBrowser.of(win)?.tabs ?? []) {
      if (lazy.takeHomeOf(tab.linkedBrowser) !== workspaceId) {
        continue;
      }
      // A lazy tab's browser is outside the document and has no content.
      const id = tab.linkedPanel ? contentIdOf(tab.linkedBrowser) : 0;
      found.push({ id, nodeId: lazy.SvalTabs.nodeIdOf(tab) ?? null });
    }
  }
  return found;
}

/**
 * @param {string} workspaceId
 * @returns {string[]} The node ids of the tabs the tree holds in the
 *   workspace, a window's or no window's. None before any tree is read.
 */
function tabNodeIdsIn(workspaceId) {
  const nodes = lazy.userNodes();
  return nodes
    ? descendantIds(nodes, workspaceId).filter(id => nodes[id].kind === TAB)
    : [];
}

/**
 * @param {string} workspaceId
 * @returns {number[]} The `browserId`s of {@link tabsIn}'s tabs that have
 *   content.
 */
function contentIdsIn(workspaceId) {
  return tabsIn(workspaceId)
    .map(({ id }) => id)
    .filter(Boolean);
}

/**
 * The user presses Stop, or Resume, for the agent working in a workspace.
 * Stop is written down at once, as a take is, and ends what the agent has
 * under way there before any window hears of it: every call its session
 * runs (`untilStopped`), and every page query and load in its tabs
 * (`untilTaken`). Each tab's pages and gates then hear of it
 * (`CONTROL_TOPIC`), and every window redraws its card.
 *
 * @param {string} workspaceId
 * @param {boolean} stopped
 * @throws {Error} When there are no settings to keep the Stop in. A Stop
 *   that cannot be kept is not made.
 */
export function stopWorkspace(workspaceId, stopped) {
  if (!workspaceId) {
    return;
  }
  if (!settings) {
    throw new Error("the settings that keep Stops are not read yet");
  }
  if (settings.isAgentStopped(workspaceId) === stopped) {
    return;
  }
  settings.setAgentStopped(workspaceId, stopped);
  settings
    .flush()
    .catch(err =>
      SvalLog.warn(`a Stop was not written down: ${SvalLog.errorName(err)}`)
    );
  SvalLog.info(
    stopped ? "the user stopped an agent" : "the user let a stopped agent go on"
  );
  const ids = contentIdsIn(workspaceId);
  if (stopped) {
    for (const stop of stopWaits.get(workspaceId) ?? []) {
      stop();
    }
    stopWaits.delete(workspaceId);
    for (const id of ids) {
      endWaits(id, stoppedByUser());
    }
  }
  announce(ids);
}

/**
 * A promise that rejects with `stopped_by_user` once the user stops the
 * agent working in `workspaceId`, at once if they have, and never settles
 * otherwise. `done` stops the wait.
 *
 * @param {string} workspaceId
 * @returns {{stopped: boolean, promise: Promise<never>, done: Function,
 *   drained: Promise|null, keepStopped: Function}} `stopped` says the agent
 *   is stopped already, so nothing should start. `drained` settles once
 *   every call Stop answered in the workspace has ended, and is null when
 *   none is running: a call starts only then, or its every step is refused.
 *   `keepStopped(running)` holds the workspace refused until `running`, the
 *   tool of a call Stop answered, has ended.
 */
export function untilStopped(workspaceId) {
  const { promise, reject } = Promise.withResolvers();
  promise.catch(() => {});
  const stop = () => reject(stoppedByUser());
  if (isWorkspaceStopped(workspaceId)) {
    stop();
    return { stopped: true, promise, done() {} };
  }
  if (!workspaceId) {
    return { stopped: false, promise, done() {} };
  }
  let set = stopWaits.get(workspaceId);
  if (!set) {
    set = new Set();
    stopWaits.set(workspaceId, set);
  }
  set.add(stop);
  const answered = stoppedCalls.get(workspaceId);
  return {
    stopped: false,
    promise,
    drained: answered ? Promise.allSettled(answered) : null,
    keepStopped(running) {
      let calls = stoppedCalls.get(workspaceId);
      if (!calls) {
        calls = new Set();
        stoppedCalls.set(workspaceId, calls);
      }
      calls.add(running);
      const ended = () => {
        calls.delete(running);
        if (!calls.size && stoppedCalls.get(workspaceId) === calls) {
          stoppedCalls.delete(workspaceId);
        }
      };
      running.then(ended, ended);
    },
    done() {
      set.delete(stop);
      if (!set.size && stopWaits.get(workspaceId) === set) {
        stopWaits.delete(workspaceId);
      }
    },
  };
}
