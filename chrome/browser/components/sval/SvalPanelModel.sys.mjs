/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Everything the panel decides that does not need a DOM: which rows the tree
 * produces, what each row's ARIA numbers are, what a keystroke means, and how
 * a sync report should be worded.
 *
 * It is a separate module from the panel's scripts (`sval-panel*.js`) so this
 * half is testable under xpcshell, where there is no chrome window. Those
 * scripts are only the part that needs a document: elements, attributes and
 * focus.
 *
 * Nothing here reads a clock, mints an id, or touches storage. The view does
 * that, because the engine mints neither (host contract §3), and passes the
 * values in.
 */

import { agentBrandOf } from "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs";
import {
  colorOf,
  DEFAULT_TRANSPARENCY,
} from "moz-src:///browser/components/sval/SvalColor.sys.mjs";
import { refusedAddress } from "moz-src:///browser/components/sval/SvalSyncableAddress.sys.mjs";
import {
  isRemoteRoot,
  parseCloudRoot,
  remoteFolderName,
  remoteFolderPlace,
} from "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs";
import {
  GROUP,
  SPLIT,
  TAB,
  WORKSPACE,
  ancestorIds,
  childrenByParent,
  descendantIds,
  displayName,
  isWithin,
  unreserved,
  workspaceIds,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

/**
 * The session-store key under which a window remembers the workspace it is
 * showing.
 *
 * Which workspace a window shows is **device-local and per window** (spec
 * §5.6, §10.7): it is a fact about a window on a machine, and putting it in
 * the synced document would drag one device's attention onto another's. Two
 * devices sitting in different workspaces at once is most of the point.
 *
 * `SvalSessionStore.setCustomWindowValue` is the store because it is per window
 * and survives a restart, which is what §10.7 asks of a torn-off window;
 * `SvalLocalSettings` is per profile and cannot tell two windows apart. It
 * holds strings only, so a workspace id goes in as-is and an absent value
 * reads back as the empty string.
 */
export const CURRENT_WORKSPACE_KEY = "sval-current-workspace";

/**
 * The workspace a window created for itself, kept beside
 * {@link CURRENT_WORKSPACE_KEY} in the same store. Closing that window may
 * delete it if nobody touched it, and a window the session
 * brings back after Sval stopped without closing it has to know the same.
 */
export const MADE_WORKSPACE_KEY = "sval-made-workspace";

/**
 * Set in the same store while an agent controls the workspace the window
 * shows (`SvalAgentMarking`), and absent once the user takes it. The session
 * read at launch leaves such a window out (`SvalSessionStore`): the agent
 * that held it has no session after a restart, and its next call opens the
 * window again. The tree can't answer which workspaces are an agent's that
 * early, so the window carries the answer it showed.
 */
export const AGENT_WINDOW_KEY = "sval-agent-window";

/**
 * The notification a browser window raises, with itself as the subject,
 * whenever the workspace it shows or that workspace's colour changes. The
 * home page redraws on it (pins spec §9).
 */
export const WINDOW_WORKSPACE_TOPIC = "sval-window-workspace";

/**
 * The notification a browser window's panel raises, with the window as the
 * subject, after every sync pass has been recorded. It is profile-wide, so a
 * page that follows it hears every window's passes: those of a panel that
 * starts after the page does, and those that go on after any one window
 * closes. The settings page redraws its sync readout on it (spec §10.8).
 */
export const SYNC_STATE_TOPIC = "sval-sync-state";

/**
 * The `sharedData` key under which a browser window's workspace look is
 * published for the home page, by the window's outer id, as Firefox
 * publishes a window's theme to its pages (`LightweightThemeConsumer`,
 * `LightweightThemeChild`).
 *
 * @param {number} outerWindowID The browser window's.
 * @returns {string}
 */
export function workspaceKey(outerWindowID) {
  return `sval-home-workspace/${outerWindowID}`;
}

/**
 * Workspaces handed to windows whose panel has not started yet, keyed by the
 * window itself and consumed by that panel.
 *
 * A module is one instance per process, which is what lets a tear-off (spec
 * §10.7) say something to a window that does not yet exist as far as its own
 * code is concerned.
 *
 * **This is a hand-off.** The record of what a window shows is
 * `CURRENT_WORKSPACE_KEY`, and the new window's own startup writes it. The
 * opener cannot: `setCustomWindowValue` throws "Window is not tracked" until
 * SvalSessionStore has registered the window, which it does from
 * `browser-window-before-show`, and the observer order on a topic is not
 * defined.
 *
 * A `Map`, because {@link pendingHandOffs} lists it: a workspace handed to a
 * window that has not started is already that window's, and another window
 * must not take it meanwhile (spec §10.7). An entry goes when its window
 * starts, and an entry for a window that closed first goes the next time the
 * map is listed.
 */
const handedWorkspaces = new Map();

/** The agent's workspace each window was opened for, by window. */
const agentWindows = new WeakMap();

/**
 * Tells a window Sval has just opened which workspace it was opened for.
 *
 * @param {object} win The new chrome window.
 * @param {string} id A workspace id.
 * @param {object} [options]
 * @param {boolean} [options.agent] Whether the workspace is an agent's, so
 *   the window can wear the agent's marking before it has read the tree.
 */
export function handWorkspaceTo(win, id, { agent = false } = {}) {
  handedWorkspaces.set(win, { id, agent });
  if (agent) {
    agentWindows.set(win, id);
  }
}

/**
 * @param {object} win A chrome window.
 * @returns {string|null} The agent's workspace Sval opened `win` for, or null
 *   for every other window, one the user switched to an agent's workspace
 *   included.
 */
export function agentWorkspaceOpenedFor(win) {
  return agentWindows.get(win) ?? null;
}

/**
 * @param {object} win A chrome window.
 * @returns {boolean} Whether the workspace {@link handWorkspaceTo} left for
 *   this window, not yet consumed, is an agent's.
 */
export function isHandedToAgent(win) {
  return handedWorkspaces.get(win)?.agent ?? false;
}

/**
 * What {@link handWorkspaceTo} left for this window, consumed.
 *
 * Consumed: after startup the per-window session-store value is the only
 * record of what a window shows, and a hand-off that survived would override
 * the user's own switching on the next read.
 *
 * @param {object} win A chrome window.
 * @returns {string|null} a workspace id, or null for a window nobody handed one
 *   to: an ordinary new window, and every window at launch.
 */
export function takeHandedWorkspace(win) {
  const id = handedWorkspaces.get(win)?.id ?? null;
  handedWorkspaces.delete(win);
  return id;
}

/**
 * The hand-offs no window has taken yet, as `[window, workspace id]` pairs.
 *
 * @returns {Array<[object, string]>}
 */
export function pendingHandOffs() {
  for (const win of handedWorkspaces.keys()) {
    if (win.closed) {
      handedWorkspaces.delete(win);
    }
  }
  return [...handedWorkspaces].map(([win, { id }]) => [win, id]);
}

/**
 * The windows an extension opened with `windows.create`, marked before each
 * window's own script has run (`extension-window-own-workspace.patch`).
 */
const extensionWindows = new WeakSet();

/**
 * Marks `win` as a window an extension has just opened.
 *
 * @param {object} win The new chrome window.
 */
export function markExtensionWindow(win) {
  extensionWindows.add(win);
}

/**
 * @param {object} win A chrome window.
 * @returns {boolean} Whether an extension opened `win`. A window the session
 *   brings back reads false: it remembers the workspace it showed.
 */
export function isExtensionWindow(win) {
  return extensionWindows.has(win);
}

/**
 * The workspaces closed windows may still delete, until each window's last
 * flush has decided (`SvalTabObserver.detach` with `dropUntouched`). The
 * window is gone from the window list by then, and a window that took the
 * workspace meanwhile would be left showing a deleted one (spec §10.7).
 */
const closingWorkspaces = new Map();

/**
 * Keeps `id` from every window until `flushed` settles.
 *
 * @param {string} id The workspace a closing window may delete.
 * @param {Promise} flushed That window's last flush.
 */
export function holdWhileClosing(id, flushed) {
  const settled = flushed.then(
    () => {},
    () => {}
  );
  closingWorkspaces.set(id, settled);
  settled.then(() => {
    if (closingWorkspaces.get(id) === settled) {
      closingWorkspaces.delete(id);
    }
  });
}

/**
 * @returns {Set<string>} the workspaces {@link holdWhileClosing} holds.
 */
export function heldWhileClosing() {
  return new Set(closingWorkspaces.keys());
}

/**
 * @param {string} id A workspace id.
 * @returns {Promise<void>} settles once no closed window may still delete
 *   `id` ({@link holdWhileClosing}).
 */
export async function closedWindowsDecided(id) {
  while (closingWorkspaces.has(id)) {
    await closingWorkspaces.get(id);
  }
}

/**
 * The type a dragged tree row carries in its `DataTransfer`, and the only one.
 *
 * A row is not a link: putting its URL on the drag as well would let a tab
 * row be dropped into a page or another application, which is a feature of
 * its own with its own questions. A type nothing else knows means only the
 * panel, and the pins row beside it, accept the drop.
 */
export const NODE_DRAG_TYPE = "application/x-sval-node";

const KNOWN_KINDS = new Set([WORKSPACE, GROUP, TAB, SPLIT]);

function isKnownKind(kind) {
  return KNOWN_KINDS.has(kind);
}

/**
 * Which kinds can hold children, and so can be expanded or collapsed. A split
 * holds its panes, but it is never collapsed, and a tab joins it only as its
 * rightmost pane (`joinSplitOps`, split-view spec §5.3).
 */
const CONTAINER_KINDS = new Set([WORKSPACE, GROUP]);

/** The most tabs one split shows side by side (split-view spec §5.1). */
export const SPLIT_MAX_PANES = 4;

/**
 * Which panes split `id` shows: its tabs in pane order, left to right, in
 * runs of up to {@link SPLIT_MAX_PANES}. A run of two or more is one split on
 * screen, and a run of one is an ordinary tab. A merge can leave a split
 * holding one tab, or more than four, and both are drawn and restored this
 * way (split-view spec §5.1): five tabs are a split of four and a tab, and a
 * split holding no tab shows nothing. The panel and the window's splits both
 * read this, so what the panel draws and what the window shows are one
 * answer.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A split's id.
 * @param {Map<string|null, string[]>} [byParent] {@link childrenByParent}'s
 *   answer, when the caller has it.
 * @returns {string[][]} the runs, in order.
 */
export function splitPanes(nodes, id, byParent = childrenByParent(nodes)) {
  const tabs = splitTabs(nodes, id, byParent);
  const runs = [];
  for (let at = 0; at < tabs.length; at += SPLIT_MAX_PANES) {
    runs.push(tabs.slice(at, at + SPLIT_MAX_PANES));
  }
  return runs;
}

/**
 * Whether `id` is a tab in a split.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} id A node id.
 * @returns {boolean}
 */
export function isPane(nodes, id) {
  return nodes[nodes[id]?.placement?.parent]?.kind === SPLIT;
}

/**
 * What a change that takes `leaving` out of their places also writes, in the
 * same batch, for each split it takes a pane from (split-view spec §5.2). A
 * split left with one tab or none is removed, keeping what is in it, so its
 * tab is an ordinary tab where the split was. A split left with more keeps
 * them, and its widths go back to equal: a list of widths whose length is not
 * the number of panes is one the engine refuses.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {Iterable<string>} leaving Nodes the change moves or deletes, each
 *   with everything inside it.
 * @returns {object[]} operations, to follow the change's own.
 */
export function splitShapeOps(nodes, leaving) {
  const gone = new Set(leaving);
  const byParent = childrenByParent(nodes);
  const touched = new Set();
  for (const id of gone) {
    const parent = nodes[id]?.placement?.parent;
    if (nodes[parent]?.kind === SPLIT && !gone.has(parent)) {
      touched.add(parent);
    }
  }
  const ops = [];
  for (const split of touched) {
    if (ancestorIds(nodes, split).some(id => gone.has(id))) {
      continue;
    }
    const staying = (byParent.get(split) ?? []).filter(
      child => nodes[child]?.kind === TAB && !gone.has(child)
    );
    if (staying.length <= 1) {
      ops.push({ kind: "removeKeepingChildren", id: split });
    } else {
      ops.push(...resetWidthsOps(nodes, split));
    }
  }
  return ops;
}

/**
 * The op that drops a split's widths, so its panes share it equally, or none
 * when it holds none: `setContent` writes every content field, so the others
 * are passed back as they are.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} split A split's id.
 * @returns {object[]}
 */
function resetWidthsOps(nodes, split) {
  const content = nodes[split]?.content;
  return content?.shares
    ? [
        {
          kind: "setContent",
          id: split,
          name: content.name ?? "",
          url: content.url ?? null,
          icon: content.icon ?? null,
        },
      ]
    : [];
}

/**
 * @param {object} nodes The document's `nodes` map.
 * @param {string} split A split's id.
 * @param {Map<string|null, string[]>} [byParent] {@link childrenByParent}'s
 *   answer, when the caller has it.
 * @returns {string[]}
 */
export function splitTabs(nodes, split, byParent = childrenByParent(nodes)) {
  return (byParent.get(split) ?? []).filter(id => nodes[id]?.kind === TAB);
}

/**
 * Whether split `split` can take another pane: it holds fewer than
 * {@link SPLIT_MAX_PANES} tabs.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} split A node id.
 * @returns {boolean}
 */
export function splitHasRoom(nodes, split) {
  return (
    nodes[split]?.kind === SPLIT &&
    splitTabs(nodes, split).length < SPLIT_MAX_PANES
  );
}

/**
 * The one batch that adds tab `tab` to split `split` as its rightmost pane
 * (split-view spec §6.3): an Alt-click on it while a pane of `split` is
 * viewed, a drop on the split's row, or "Add to Split". The widths go back to
 * equal, because a list of widths whose length is not the number of panes is
 * one the engine refuses, and a split `tab` leaves stays in shape
 * (`splitShapeOps`).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} split The split it joins.
 * @param {string} tab The tab that joins it.
 * @param {object} [options]
 * @param {number} [options.at] The place it joins at, counting panes from
 *   the left: 0 for the leftmost, as a drop on the page chooses. Last by
 *   default.
 * @returns {object[]|null} the batch's operations, or null when `tab` is no
 *   tab, is in `split` already, or `split` has no room.
 */
export function joinSplitOps(nodes, split, tab, { at = Infinity } = {}) {
  if (
    nodes[tab]?.kind !== TAB ||
    nodes[tab].placement?.parent === split ||
    !splitHasRoom(nodes, split)
  ) {
    return null;
  }
  const panes = splitTabs(nodes, split);
  const index = Math.max(0, Math.min(at, panes.length));
  return [
    {
      kind: "moveNode",
      id: tab,
      newParent: split,
      before: panes[index - 1] ?? null,
      after: panes[index] ?? null,
    },
    ...resetWidthsOps(nodes, split),
    ...splitShapeOps(nodes, [tab]),
  ];
}

/**
 * The splits "Add to Split" offers tab `tab`: every split in workspace `root`
 * with room for it, in tree order, leaving out the one it is in. A split
 * holding one tab or none is drawn as no split (`splitPanes`), so it is not
 * offered either.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} tab The tab the menu is for.
 * @param {string|null} root The workspace the window shows.
 * @returns {string[]} split ids.
 */
export function addToSplitChoices(nodes, tab, root) {
  if (!root || !(root in nodes) || nodes[tab]?.kind !== TAB) {
    return [];
  }
  const byParent = childrenByParent(nodes);
  const out = [];
  const walk = parent => {
    for (const child of byParent.get(parent) ?? []) {
      const kind = nodes[child]?.kind;
      if (kind === SPLIT) {
        if (
          splitTabs(nodes, child, byParent).length > 1 &&
          joinSplitOps(nodes, child, tab)
        ) {
          out.push(child);
        }
      } else if (kind === GROUP) {
        walk(child);
      }
    }
  };
  walk(root);
  return out;
}

/**
 * The one batch an Alt-click on tab `clicked` writes while the user views tab
 * `selected` (split-view spec §5.2, §6.3). When
 * `selected` is in a split with room, `clicked` joins it as its rightmost
 * pane, and the widths go back to equal. Otherwise the two become a new split
 * at `selected`'s place, `selected` on the left; a `selected` in a full split
 * leaves it, and its split stays in shape (`splitShapeOps`).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} selected The tab the user is viewing.
 * @param {string} clicked The tab Alt-clicked.
 * @param {Function} newId Mints the id of a split the click makes.
 * @param {object} [options]
 * @param {number} [options.at] Where `clicked` goes, counting panes from the
 *   left, as a drop on the page chooses: that place in `selected`'s split,
 *   or in a new split 0 for left of `selected`. Last by default.
 * @returns {object[]|null} the batch's operations, or null when the two are
 *   not two tabs that can be split: the same tab, not tabs, or `clicked`
 *   already a pane.
 */
export function altClickSplitOps(
  nodes,
  selected,
  clicked,
  newId,
  { at = Infinity } = {}
) {
  if (
    !selected ||
    selected === clicked ||
    nodes[selected]?.kind !== TAB ||
    nodes[clicked]?.kind !== TAB ||
    isPane(nodes, clicked)
  ) {
    return null;
  }
  const byParent = childrenByParent(nodes);
  let place;
  if (isPane(nodes, selected)) {
    const split = nodes[selected].placement.parent;
    const join = joinSplitOps(nodes, split, clicked, { at });
    if (join) {
      return join;
    }
    const parent = nodes[split].placement?.parent ?? null;
    const siblings = byParent.get(parent) ?? [];
    place = {
      parent,
      before: split,
      after: siblings[siblings.indexOf(split) + 1] ?? null,
    };
  } else {
    const parent = nodes[selected].placement?.parent ?? null;
    const siblings = byParent.get(parent) ?? [];
    place = {
      parent,
      before: siblings[siblings.indexOf(selected) - 1] ?? null,
      after: selected,
    };
  }
  const id = newId();
  const [left, right] = at <= 0 ? [clicked, selected] : [selected, clicked];
  return [
    { kind: "addSplit", id, ...place },
    {
      kind: "moveNode",
      id: left,
      newParent: id,
      before: null,
      after: null,
    },
    {
      kind: "moveNode",
      id: right,
      newParent: id,
      before: left,
      after: null,
    },
    ...splitShapeOps(nodes, [selected, clicked]),
  ];
}

/**
 * Which workspace a window shows, given what that window remembers.
 *
 * The remembered id wins whenever it is still a workspace in the document.
 * That is what keeps a workspace arriving from a peer from yanking the user
 * out of the one they are working in: a new root changes the list but not the
 * answer.
 *
 * When the workspace was deleted on another device, or this window has never
 * shown one, the first of the user's own workspaces in sibling order is
 * taken. An agent's workspace is taken only when the document holds no
 * workspace of the user's at all: a window the user opened is the user's, and
 * handing it an agent's workspace would put the user to work inside the
 * agent's window (agent-control spec §6). A window opened for an agent
 * (`SvalAgentTabs`) reaches its workspace as the remembered id. A phone's or
 * tablet's own workspace ({@link isDeviceWorkspace}) is passed over on the
 * same terms: its tabs are the ones opened on that device.
 *
 * A workspace has one window (spec §10.7), so a workspace another window
 * already shows is never the answer, remembered or not. `null` is the answer
 * only when no workspace is left for this window: the document holds none,
 * every one it holds has a window of its own, or every one left is an
 * agent's or a device's while the user has workspaces of their own.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} remembered What the window last showed, or null.
 * @param {{has: (id: string) => boolean}} [elsewhere] The workspaces other
 *   windows show.
 * @param {string|null} [after] A workspace the new window is opened from. The
 *   answer is then the first of the user's own workspaces below it in sibling
 *   order, wrapping at the bottom, that `elsewhere` does not hold, and `after`
 *   itself is never the answer; `remembered` does not apply. When `after` is
 *   not a workspace in the document, this is as if it were not given.
 * @returns {string|null} a workspace id present in the document and shown by
 *   no other window, or null when there is none.
 */
export function currentWorkspace(
  nodes,
  remembered,
  elsewhere = new Set(),
  after = null
) {
  const all = workspaceIds(nodes);
  const usersOwn = id =>
    agentLabelOf(nodes, id) === null && !isDeviceWorkspace(nodes, id);
  const from = after === null ? -1 : all.indexOf(after);
  if (from !== -1) {
    for (let step = 1; step < all.length; step++) {
      const id = all[(from + step) % all.length];
      if (usersOwn(id) && !elsewhere.has(id)) {
        return id;
      }
    }
    return null;
  }
  const ids = all.filter(id => !elsewhere.has(id));
  if (remembered && ids.includes(remembered)) {
    return remembered;
  }
  if (all.some(usersOwn)) {
    return ids.find(usersOwn) ?? null;
  }
  return ids[0] ?? null;
}

/**
 * The switcher's list: every workspace, in sibling order, saying which one
 * this window is showing.
 *
 * The list is never empty when a workspace exists, and a document holding
 * exactly one workspace still produces one entry, so the switcher names where
 * the user is and stays operable.
 *
 * Names are returned as the document holds them, empty string included. The
 * placeholder a nameless workspace reads as is a label the view draws
 * (`SvalPanel._untitled`), never a value, so it is not minted here.
 *
 * Colour and emoji come back beside the name because spec §10.7 shows them
 * wherever a workspace is named, and the switcher is where a workspace *is*
 * named: the workspace itself is not a row. The colour is filtered through
 * `SvalColor.colorOf`, so a colour this build cannot draw reads as no
 * colour. `agent` is the agent's label for an agent's workspace
 * ({@link agentLabelOf}), which the switcher marks with its app's mark,
 * `brand` ({@link agentBrandOf}), or with the robot face when the app is
 * none Sval knows. `device` is whether it is a phone's or tablet's own
 * ({@link isDeviceWorkspace}), which the switcher lists under Devices.
 * `elsewhere` is whether another window shows it, which is what keeps it out
 * of the switcher's "Open in New Window" list.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} current The workspace this window shows.
 * @param {{has: (id: string) => boolean}} [elsewhere] The workspaces other
 *   windows show.
 * @param {object} [devices] As {@link agentLabelOf} takes it.
 * @returns {object[]} `{ id, name, color, emoji, agent, brand, device,
 *   current, elsewhere }`,
 *   in sibling order.
 */
export function switcherItems(
  nodes,
  current,
  elsewhere = new Set(),
  devices = null
) {
  return workspaceIds(nodes).map(id =>
    itemOf(nodes, id, current, elsewhere, devices)
  );
}

/**
 * The change that moves workspace `id` to `side` (`"before"` or `"after"`)
 * of workspace `target` in `order`, the user's workspaces as the switcher
 * lists them. The engine's `moveWorkspace` keys it between the neighbours
 * it lands beside, so the order is the document's sibling order, synced as
 * any move is.
 *
 * @param {string[]} order
 * @param {string} id
 * @param {string} target
 * @param {string} side
 * @returns {?object} The `moveWorkspace` operation, or null when the move
 *   changes nothing or names a workspace not in `order`.
 */
export function moveWorkspaceOp(order, id, target, side) {
  const rest = order.filter(each => each !== id);
  const at = rest.indexOf(target);
  if (!order.includes(id) || at === -1) {
    return null;
  }
  const slot = side === "before" ? at : at + 1;
  if (order.indexOf(id) === slot) {
    return null;
  }
  return {
    kind: "moveWorkspace",
    id,
    before: rest[slot - 1] ?? null,
    after: rest[slot] ?? null,
  };
}

/**
 * Which Workspace switcher the panel shows (`app-sval-prefs.js`): one of
 * {@link SWITCHER_KINDS}. The strip's options are read only while it
 * shows.
 */
export const SWITCHER_PREF = "browser.sval.panel.switcher";
export const SWITCHER_KINDS = Object.freeze(["menu", "strip"]);
export const STRIP_NAMES_PREF = "browser.sval.panel.stripNames";
export const STRIP_NAMES = Object.freeze(["all", "current", "none"]);
export const STRIP_NAMES_AT_PREF = "browser.sval.panel.stripNamesAt";
export const STRIP_NAMES_AT = Object.freeze(["below", "beside"]);
export const STRIP_WHEEL_PREF = "browser.sval.panel.stripWheel";
export const STRIP_WHEELS = Object.freeze(["slide", "switch"]);
/** Whether the strip is folded away under its label row. */
export const STRIP_FOLDED_PREF = "browser.sval.panel.stripFolded";

/**
 * Reads one `wheel` event of a trackpad swipe, or of a smooth-scrolling
 * mouse's turn, into the gesture it belongs to, and says whether the
 * gesture moves now. Each gesture moves once, when the fingers' travel in
 * it reaches `stepPx`, and its momentum never moves.
 *
 * Gecko marks the event that starts a trackpad gesture and each event of
 * the momentum after the fingers lift (`WheelEvent.isGestureStart` and
 * `isMomentum`, `wheel-event-gesture-flags.patch`). Gecko sends no `wheel`
 * event without travel, so a gesture whose first event has none starts on
 * its next one unmarked. That event is still the fingers' own after
 * momentum, so the end of momentum starts a gesture too. A device that
 * marks neither starts one after a rest of `restMs`.
 *
 * @param {?object} gesture The gesture in progress, or null before one:
 *   `{ at, travel, dir, coasting }`, the `timeStamp` of its last event, the
 *   fingers' travel, the sign it moved by once it has, and whether its last
 *   event was momentum.
 * @param {object} event
 * @param {number} event.at The event's `timeStamp`.
 * @param {number} event.delta Its travel, in CSS pixels, signed.
 * @param {boolean} [event.momentum] Whether it is momentum.
 * @param {boolean} [event.start] Whether it starts a gesture.
 * @param {object} options
 * @param {number} options.restMs
 * @param {number} options.stepPx
 * @returns {{gesture: object, step: number}} The gesture to keep, and 1 or
 *   -1 when it moves now, 0 otherwise.
 */
export function wheelTurn(
  gesture,
  { at, delta, momentum = false, start = false },
  { restMs, stepPx }
) {
  let next = gesture;
  if (!next || start || (next.coasting && !momentum) || at - next.at > restMs) {
    next = { at, travel: 0, dir: 0, coasting: false };
  }
  next.at = at;
  next.coasting = momentum;
  if (momentum || next.dir || !delta) {
    return { gesture: next, step: 0 };
  }
  next.travel += delta;
  if (Math.abs(next.travel) < stepPx) {
    return { gesture: next, step: 0 };
  }
  next.dir = Math.sign(next.travel);
  return { gesture: next, step: next.dir };
}

/**
 * The share of the panel's width a swipe's fingers drag the tab list
 * before letting go switches workspace ({@link swipeSwitch}).
 */
const SWIPE_SWITCH_SHARE = 1 / 3;

/**
 * The least travel, in CSS pixels, of fingers that flick the list on
 * lifting ({@link swipeSwitch}): enough that a twitch as the fingers land is
 * not one.
 */
const SWIPE_FLICK_PX = 24;

/**
 * Whether a trackpad swipe over the panel switches workspace as its fingers
 * let go, and which way: when they dragged the tab list a third of the
 * panel's width, or flicked it the way they dragged it.
 *
 * @param {number} travel The fingers' travel, signed as `deltaX`, in CSS
 *   pixels.
 * @param {number} width The panel's width, in CSS pixels.
 * @param {number} flick The sign of the fingers' travel as they lifted
 *   into momentum, or 0 for fingers that lifted at rest.
 * @returns {number} 1 for the next workspace, -1 for the previous, 0 for
 *   none.
 */
export function swipeSwitch(travel, width, flick) {
  const dir = Math.sign(travel);
  if (Math.abs(travel) >= width * SWIPE_SWITCH_SHARE) {
    return dir;
  }
  if (flick && flick === dir && Math.abs(travel) >= SWIPE_FLICK_PX) {
    return dir;
  }
  return 0;
}

/**
 * The least and greatest `translateX` of the strip of Workspaces: those that
 * put its last or its first tile's centre at the track's centre. A tile at
 * either end goes no further than where it rests when it is the current one.
 *
 * @param {object} geometry
 * @param {number} geometry.width The track's inner width.
 * @param {number} geometry.first The first tile's centre, along the strip.
 * @param {number} geometry.last The last tile's centre, along the strip.
 * @returns {{min: number, max: number}}
 */
function stripEnds({ width, first, last }) {
  return { min: width / 2 - last, max: width / 2 - first };
}

/**
 * Where the strip of Workspaces rests along its track: the `translateX` that
 * puts the current item's centre at the track's centre, within
 * {@link stripEnds}. A strip that fits centres its Workspaces in the track,
 * as far as its last tile stays inside it.
 *
 * @param {object} geometry As {@link stripEnds} takes it.
 * @param {number} geometry.total The strip's whole width.
 * @param {number} geometry.x The current item's start, along the strip.
 * @param {number} geometry.w The current item's width.
 * @param {{start: number, end: number}} geometry.items Where the Workspaces
 *   start and end, along the strip.
 * @returns {number}
 */
function stripRest(geometry) {
  const { width, total, x, w, items } = geometry;
  if (total <= width) {
    const centred = width / 2 - (items.start + items.end) / 2;
    return Math.max(0, Math.min(width - total, centred));
  }
  const { min, max } = stripEnds(geometry);
  return Math.max(min, Math.min(max, width / 2 - (x + w / 2)));
}

/**
 * How far the wheel can slide the strip from where it rests
 * ({@link stripRest}): until the first or the last tile's centre reaches
 * the track's centre ({@link stripEnds}), so the wheel can bring any item
 * to the centre, clear of the edges' fade.
 *
 * @param {object} geometry As {@link stripRest} takes it.
 * @returns {{min: number, max: number}} The slide's least and greatest
 *   offset.
 */
export function stripSlideReach(geometry) {
  if (geometry.total <= geometry.width) {
    return { min: 0, max: 0 };
  }
  const rest = stripRest(geometry);
  const { min, max } = stripEnds(geometry);
  return { min: min - rest, max: max - rest };
}

/**
 * Where the strip sits along its track: where it rests, moved by `offset`,
 * the wheel's slide, within {@link stripSlideReach}.
 *
 * @param {object} geometry As {@link stripRest} takes it.
 * @param {number} [geometry.offset]
 * @returns {number}
 */
export function stripTranslate({ offset = 0, ...geometry }) {
  const { min, max } = stripSlideReach(geometry);
  return stripRest(geometry) + Math.max(min, Math.min(max, offset));
}

/**
 * One workspace's {@link switcherItems} entry, read without listing the
 * rest, for a caller that names one workspace many times over.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id
 * @param {string|null} current As {@link switcherItems} takes it.
 * @returns {?object} Its entry, or null when `switcherItems` lists no such
 *   workspace: one that is not a root of `nodes`, which `workspaceIds` lists
 *   alone.
 */
export function switcherItemOf(nodes, id, current) {
  const node = Object.hasOwn(nodes, id) ? nodes[id] : null;
  if (node?.kind !== WORKSPACE || (node.placement?.parent ?? null) !== null) {
    return null;
  }
  return itemOf(nodes, id, current, new Set(), null);
}

/**
 * @param {object} nodes
 * @param {string} id A root workspace of `nodes`.
 * @param {string|null} current
 * @param {{has: (id: string) => boolean}} elsewhere
 * @param {?object} devices
 * @returns {object} Its {@link switcherItems} entry.
 */
function itemOf(nodes, id, current, elsewhere, devices) {
  return {
    id,
    name: nodes[id]?.content?.name ?? "",
    color: colorOf(nodes[id]?.appearance?.color, "workspace"),
    emoji: unreserved(nodes[id]?.appearance?.emoji),
    agent: agentLabelOf(nodes, id, devices),
    brand: agentBrandOf(nodes[id]?.agent?.label),
    device: isDeviceWorkspace(nodes, id),
    current: id === current,
    elsewhere: elsewhere.has(id),
  };
}

/**
 * What an agent's window is titled with, before the agent's label
 * (agent-control spec §6). It is the robot face in the one place Sval cannot
 * draw its own icon, and for that reason the picker never offers it
 * (`scripts/generate-emoji-data.py`), so no workspace of the user's wears it.
 */
export const AGENT_EMOJI = "🤖";

/** A name's leading robot and the space after it. */
const LEADING_ROBOT = /^\u{1F916}\u{FE0F}?\s*/u;

/**
 * The label of the agent whose workspace `id` is, or null when it is no
 * agent's (agent-control spec §3.5).
 *
 * A mark whose label is missing or empty still says the workspace is an
 * agent's, so the window is marked all the same, under a generic name. An
 * agent's window drawn as the user's own would be the one mistake the marking
 * exists to prevent.
 *
 * An agent paired with another device reads "label · device name" when
 * `devices` is given and that device's name has arrived (history-sync spec
 * §4.3).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} id A node id.
 * @param {object} [devices] `{ self, nameOf }`: this device's hex id, and
 *   a device's name by its hex id, or null.
 * @returns {string|null}
 */
export function agentLabelOf(nodes, id, devices = null) {
  const node = id === null || id === undefined ? null : nodes[id];
  if (node?.kind !== WORKSPACE) {
    return null;
  }
  const mark = node.agent;
  if (!mark || typeof mark !== "object") {
    return null;
  }
  const label =
    typeof mark.label === "string" && mark.label.trim()
      ? mark.label
      : "An agent";
  const device =
    devices && mark.device && mark.device !== devices.self
      ? devices.nameOf(mark.device)
      : null;
  return device ? `${label} · ${device}` : label;
}

/**
 * Whether `id` is a phone's or tablet's own workspace: one whose node
 * carries the `device_home` mark.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} id A node id.
 * @returns {boolean}
 */
export function isDeviceWorkspace(nodes, id) {
  const node = id === null || id === undefined ? null : nodes[id];
  return node?.kind === WORKSPACE && !!node.device_home;
}

/**
 * Flattens one workspace into the rows the panel draws.
 *
 * **A window shows one workspace** (spec §10.7), so the top level of the tree
 * is that workspace's children rather than the document's roots, and the
 * workspace itself is not a row: the switcher above the tree is what names it.
 * Everything filed under the other workspaces is data this window does not
 * draw.
 *
 * The rows come in drawing order, each with its depth, so the panel nests
 * each group's rows in the group's own element by walking them once
 * (spec §10.4).
 *
 * `setsize` and `posinset` count **every** sibling in the document, drawn or
 * not. Spec §10.4 requires that to stay true once rows virtualise, so they
 * are computed from the document instead of the row array.
 *
 * Every node is in some workspace's tree: the engine's sync pass repairs any
 * shape that would leave one out (spec §5.2, §10.7).
 *
 * **A collapsed container still draws the path to the selection**, as a
 * collapsed Firefox tab group still shows its active tab
 * (`MozTabbrowserTabGroup.hasActiveTab`): the tab the user is viewing always
 * has a row. Under the outermost collapsed container above the selection,
 * only the containers between it and the selection are drawn, each at its own
 * depth, and then the selection; every sibling off that path stays hidden.
 * Each container on the path keeps its own `expanded`, which is what
 * toggling it changes, and is marked `showsSelection`, because what is drawn
 * under it is that one path and not its contents.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {object} options
 * @param {Function} options.isCollapsed Given a node id, whether it renders
 *   collapsed. `SvalLocalSettings.isCollapsed` in production; spec §5.6 makes
 *   an id it has never seen collapsed, so a large tree arrives legible.
 * @param {string|null} options.root The workspace this window shows
 *   ({@link currentWorkspace}). A nullish root draws no workspace's children,
 *   which is the honest picture of a document holding no workspace.
 * @param {string|null} [options.selected] The selection
 *   (`SvalLocalSettings.selection`), drawn whatever is collapsed above it.
 * @param {Set<string>} [options.hidden] Tabs an extension hid
 *   (`tabs.hide`), which get no row and no place in `setsize`, as Firefox's
 *   tab strip draws none. Their nodes stay, and still count in `count`.
 * @param {Set<string>} [options.transparent] Containers drawn as their
 *   contents alone, each child in the container's place among its siblings:
 *   a group whose deletion moves its contents out, while the delete waits
 *   on the panel's Undo message.
 * @param {Function} [options.pendingName] Given a node id, the title its
 *   tab's page has set that the document does not hold yet, or undefined.
 *   A row shows it over the node's name (`SvalTabObserver.pendingName`).
 * @param {?{id: string, color: string|object|null}} [options.preview] A
 *   colour the Edit dialog is trying on group `id`, already filtered, drawn
 *   in place of the group's own.
 * @param {Map<string, string|object>} [options.drawnOver] The colours
 *   extensions draw over groups, by group, already filtered, each drawn in
 *   place of the group's own and of a colour the Edit dialog tries
 *   (`SvalExtensionGroupColors`).
 * @returns {object[]} `{ id, kind, name, url, color, tint, emoji, depth, setsize,
 *   posinset, hasChildren, expanded, showsSelection, count, chain }`,
 *   in the order they are drawn. `chain` lists the coloured
 *   groups the row sits in, outermost first and including the row itself when
 *   it is one, as `{ id, color, depth }`. `count` is the number of tabs a
 *   container holds at any depth, which is what a collapsed group shows
 *   beside its name. `color` is filtered through `SvalColor.colorOf`; `tint`
 *   is the row's own `color` or, failing that, the nearest ancestor's, which
 *   is what a tab inside a coloured group is filled with; `emoji` is whatever
 *   the document holds, byte for byte.
 *
 *   **A split is one row** (split-view spec §6.3), of kind `split`, at the
 *   split node's place, for each run of two or more panes {@link splitPanes}
 *   gives; a run of one is that tab's ordinary row. Its `split` is the split
 *   node's id, which is also its `id` for the first run, and `name` is the
 *   split's. Its `panes` are the panes' rows in pane order, each a tab row
 *   one level in, with `split` and its split row's id as `splitRow`, counted
 *   among its split's panes alone (`setsize`, `posinset`). A run of one
 *   drawn as its tab's row names its split as `inSplit`.
 */
export function rows(
  nodes,
  {
    isCollapsed,
    root,
    selected = null,
    hidden = new Set(),
    transparent = new Set(),
    pendingName = () => undefined,
    preview = null,
    drawnOver = new Map(),
  }
) {
  const byParent = childrenByParent(nodes);
  const out = [];
  // A title held back from the document stands in for the page's title, so
  // a label still wins over it.
  const nameOf = id =>
    nodes[id].appearance?.label ?? pendingName(id) ?? displayName(nodes[id]);
  const above = new Set(selected ? ancestorIds(nodes, selected) : []);
  const onPath = id => id === selected || above.has(id);

  const countTabs = id => {
    let total = 0;
    for (const child of byParent.get(id) ?? []) {
      total += nodes[child].kind === TAB ? 1 : 0;
      total += countTabs(child);
    }
    return total;
  };

  // A split's row: the split's name, and each pane as a tab row of its own
  // one level in, which is what the panel focuses, selects and acts on.
  const splitRow = ({ id, split, panes }, place) => ({
    id,
    kind: SPLIT,
    split,
    name: nodes[split].content?.name ?? "",
    url: null,
    color: null,
    tint: place.tint,
    emoji: null,
    depth: place.depth,
    setsize: place.setsize,
    posinset: place.posinset,
    hasChildren: false,
    expanded: false,
    showsSelection: false,
    count: panes.length,
    chain: place.chain,
    panes: panes.map((pane, index) => ({
      id: pane,
      kind: TAB,
      split,
      splitRow: id,
      name: nameOf(pane),
      url: nodes[pane].content?.url ?? null,
      color: null,
      tint: place.tint,
      emoji: unreserved(nodes[pane].appearance?.emoji),
      depth: place.depth + 1,
      setsize: panes.length,
      posinset: index + 1,
      hasChildren: false,
      expanded: false,
      showsSelection: false,
      count: 0,
      chain: place.chain,
      ...(nodes[pane].lifecycle?.isolated ? { isolated: true } : {}),
    })),
  });

  // Each sibling as it is drawn: a node, or one split's run of panes
  // (`splitPanes`), which is one row holding them. A run left with one pane
  // is that tab's ordinary row.
  const drawnSiblings = all => {
    const drawn = [];
    for (const id of all) {
      const node = nodes[id];
      if (transparent.has(id)) {
        drawn.push(...drawnSiblings(byParent.get(id) ?? []));
        continue;
      }
      if (node?.kind !== SPLIT) {
        if (isKnownKind(node?.kind) && !hidden.has(id)) {
          drawn.push({ id });
        }
        continue;
      }
      splitPanes(nodes, id, byParent).forEach((run, index) => {
        const panes = run.filter(pane => !hidden.has(pane));
        if (panes.length > 1) {
          drawn.push({ id: index ? `${id}:${index}` : id, split: id, panes });
        } else if (panes.length) {
          drawn.push({ id: panes[0], inSplit: id });
        }
      });
    }
    return drawn;
  };

  // `pathOnly` is true under a collapsed container, where only the path to
  // the selection is drawn.
  const walk = (all, depth, inherited, outer, pathOnly = false) => {
    const siblings = drawnSiblings(all);
    const setsize = siblings.length;
    siblings.forEach((sibling, index) => {
      const { id } = sibling;
      if (pathOnly && !onPath(sibling.split ?? id)) {
        return;
      }
      if (sibling.split) {
        out.push(
          splitRow(sibling, {
            depth,
            setsize,
            posinset: index + 1,
            tint: inherited,
            chain: outer,
          })
        );
        return;
      }
      const node = nodes[id];
      const kind = node.kind;
      const children = byParent.get(id) ?? [];
      const hasChildren = CONTAINER_KINDS.has(kind) && !!children.length;
      const expanded = hasChildren && !isCollapsed(id);
      const color =
        drawnOver.get(id) ??
        (preview?.id === id
          ? preview.color
          : colorOf(node.appearance?.color, "group"));
      const tint = color ?? inherited;
      // Every coloured group from the outermost down to this row, so the panel
      // can draw a group inside a group as a surface inside a surface.
      const chain = color ? [...outer, { id, color, depth }] : outer;
      const showsSelection =
        hasChildren && above.has(id) && (pathOnly || !expanded);
      out.push({
        id,
        kind,
        name: nameOf(id),
        url: node.content?.url ?? null,
        color,
        tint,
        emoji: unreserved(node.appearance?.emoji),
        depth,
        setsize,
        posinset: index + 1,
        hasChildren,
        expanded,
        showsSelection,
        count: hasChildren ? countTabs(id) : 0,
        chain,
        ...(sibling.inSplit ? { inSplit: sibling.inSplit } : {}),
        // A tab with a cookie jar of its own (isolated tabs spec §5).
        ...(kind === TAB && node.lifecycle?.isolated ? { isolated: true } : {}),
        // A Satellite Feed's row names its service, and each of its tabs
        // names the feed, whose state on this device it shows (feeds spec
        // §4).
        ...(kind === GROUP && node.source ? { feed: node.source.service } : {}),
        ...(kind === TAB && nodes[node.placement?.parent]?.source
          ? { feedItem: node.placement.parent }
          : {}),
      });
      if (showsSelection) {
        walk(children, depth + 1, tint, chain, true);
      } else if (expanded) {
        walk(children, depth + 1, tint, chain);
      }
    });
  };

  walk(root && root in nodes ? (byParent.get(root) ?? []) : [], 0, null, []);
  return out;
}

/**
 * The index of the row in `drawn` that is `id` or holds it as a pane.
 *
 * @param {object[]} drawn Rows from {@link rows}.
 * @param {string|null} id A row or node id.
 * @returns {number} -1 when none does.
 */
export function rowIndexIn(drawn, id) {
  return drawn.findIndex(
    row => row.id === id || !!row.panes?.some(pane => pane.id === id)
  );
}

/**
 * What a name prompt's answer means.
 *
 * Returns only what the user typed, trimmed, or null. **An empty answer is a
 * refusal.** A prefilled or defaulted field that somebody confirms without
 * reading writes Sval's words into their data, on every device they own,
 * permanently. The caller then creates nothing and says so. Whitespace alone
 * counts as empty.
 *
 * @param {boolean} ok Whether the dialog was accepted.
 * @param {string} value What the field held.
 * @returns {string|null} the name, or null when there is none.
 */
export function chosenName(ok, value) {
  if (!ok) {
    return null;
  }
  const trimmed = typeof value === "string" ? value.trim() : "";
  return trimmed || null;
}

/**
 * What a Rename Split or Rename Tab prompt's answer means. A split's name and
 * a tab's label are shown in place of page titles, so an empty answer takes
 * the name away and the row shows the titles again (split-view spec §6.3);
 * only a cancel writes nothing.
 *
 * @param {boolean} ok Whether the dialog was accepted.
 * @param {string} value What the field held.
 * @returns {string|null} the name, "" for none, or null when cancelled.
 */
export function chosenOverName(ok, value) {
  if (!ok) {
    return null;
  }
  return typeof value === "string" ? value.trim() : "";
}

// ------------------------------------------------------------------ appearance

/**
 * Splits text into grapheme clusters, which is what "one emoji" means.
 *
 * A flag is two regional-indicator code points and a skin-toned figure is
 * several joined by zero-width joiners, so neither `value[0]` nor
 * `[...value][0]` is an emoji. The first slices a surrogate pair in half and
 * the second takes one code point out of a sequence. `Intl.Segmenter`'s
 * extended grapheme cluster rules keep both whole.
 */
const GRAPHEMES = new Intl.Segmenter(undefined, { granularity: "grapheme" });

/**
 * What an emoji prompt's answer means.
 *
 * Cancelling changes nothing, an empty field **clears** the emoji, and
 * anything else sets the first grapheme cluster of what was typed. A person
 * who sets an emoji must be able to unset it, which an empty name cannot
 * mean ({@link chosenName}).
 *
 * The picker's own buttons answer with exactly one emoji and its search field
 * never reaches here, but a value is still cut to its first cluster: this is
 * the single place that decides what may be stored as an emoji.
 *
 * @param {boolean} ok Whether the picker was accepted.
 * @param {string} value What was chosen, or "" for none.
 * @returns {string|null|undefined} the emoji, null to clear it, or undefined
 *   when the user cancelled and nothing should be written.
 */
export function chosenEmoji(ok, value) {
  if (!ok) {
    return undefined;
  }
  const trimmed = typeof value === "string" ? value.trim() : "";
  if (!trimmed) {
    return null;
  }
  return GRAPHEMES.segment(trimmed)[Symbol.iterator]().next().value.segment;
}

/**
 * The picker groups a new workspace's starting emoji is drawn from: things and
 * places, which read as a label for a body of work. Faces, people, symbols and
 * flags are left out because they read as a mood, a person or a statement.
 */
const WORKSPACE_EMOJI_GROUPS = Object.freeze([
  "Animals & Nature",
  "Food & Drink",
  "Travel & Places",
  "Activities",
  "Objects",
]);

/**
 * An emoji to offer as a new workspace's starting point.
 *
 * It is only ever a suggestion in a field the user can change or clear: the
 * dialog shows it and nothing is written until they confirm. It is always the
 * plain character, so it carries no skin tone.
 *
 * @param {Array<{name: string, emoji: Array}>} groups `EMOJI_GROUPS`.
 * @param {() => number} [random] A `Math.random`-shaped source.
 * @returns {string|null} the emoji, or null if the data has none to offer.
 */
export function randomWorkspaceEmoji(groups, random = Math.random) {
  const pool = groups
    .filter(group => WORKSPACE_EMOJI_GROUPS.includes(group.name))
    .flatMap(group => group.emoji);
  if (!pool.length) {
    return null;
  }
  return pool[Math.min(Math.floor(random() * pool.length), pool.length - 1)][0];
}

/**
 * What the dialog that makes a workspace or a group answers (`SvalNewWorkspace`).
 *
 * The name is the only required part: without one nothing is created, for the
 * reason {@link chosenName} gives. The colour and emoji are each filtered by
 * the same rules as every other write of them, so the document never holds a
 * colour this build cannot draw or more than one emoji. Only a Workspace
 * keeps a transparency, with no colour too: no colour is Sval's own, which
 * can be see-through like any other (`SvalColor.windowLook`). A chosen 0 is
 * kept, since a Workspace that holds none is Sval's default
 * (`SvalColor.transparencyOf`). No colour at that default holds none, so
 * it stays Sval's own window.
 *
 * @param {boolean} ok Whether the dialog was accepted.
 * @param {{name: string, color: string|object|null, emoji: string,
 *   transparency: number}} answer What the dialog held.
 * @param {"workspace"|"group"} [kind] What the dialog made or edited.
 * @returns {{name: string, color: string|object|null, emoji: string|null,
 *   transparency: number|null}|null} what to create, or null when nothing
 *   should be.
 */
export function chosenContainer(ok, answer, kind = "workspace") {
  const name = chosenName(ok, answer?.name);
  if (name === null) {
    return null;
  }
  const color = colorOf(answer.color, kind);
  let transparency =
    kind === "workspace" && Number.isFinite(answer.transparency)
      ? Math.min(1, Math.max(0, answer.transparency))
      : null;
  // No colour at Sval's default is Sval's own window, which holds nothing.
  if (!color && transparency === DEFAULT_TRANSPARENCY) {
    transparency = null;
  }
  return {
    name,
    color,
    emoji: chosenEmoji(true, answer.emoji) ?? null,
    transparency,
  };
}

/**
 * The five skin tones an emoji's `tones` list is ordered by, light to dark.
 * Named, because the picker's tone control is nothing but swatches and spec
 * §10.5 forbids an action that only sight can reach.
 */
export const SKIN_TONE_LABELS = Object.freeze([
  "Light",
  "Medium-light",
  "Medium",
  "Medium-dark",
  "Dark",
]);

/**
 * The emoji in a picker group that match a search.
 *
 * Every whitespace-separated word of the query has to appear somewhere in the
 * emoji's name, so "face smiling" finds "grinning face with smiling eyes" and
 * word order does not matter. An empty query matches everything, which is what
 * lets the picker show a whole group by default.
 *
 * @param {Array<{name: string, emoji: Array}>} groups `EMOJI_GROUPS`.
 * @param {string} query What was typed.
 * @returns {Array} the matching `[character, name, tones?]` entries, in the
 *   order the groups list them.
 */
export function searchEmoji(groups, query) {
  const words = String(query).toLowerCase().split(/\s+/).filter(Boolean);
  const matches = [];
  for (const group of groups) {
    for (const entry of group.emoji) {
      const name = entry[1].toLowerCase();
      if (words.every(word => name.includes(word))) {
        matches.push(entry);
      }
    }
  }
  return matches;
}

/**
 * The character a picker entry shows and answers with at a skin tone.
 *
 * An entry with no `tones` has none to give, so every tone index reads as the
 * plain character. That includes an out-of-range index: the answer is written
 * to the document, and a document must never be handed a non-string.
 *
 * @param {Array} entry A `[character, name, tones?]` entry.
 * @param {number|null} tone 0 (light) to 4 (dark), or null for the default.
 * @returns {string} the character.
 */
export function emojiAtTone(entry, tone) {
  const variants = entry[2];
  if (!variants || tone === null || tone === undefined) {
    return entry[0];
  }
  return variants[tone] ?? entry[0];
}

/**
 * What a window's title is prefaced with: the workspace it shows.
 *
 * A window shows one workspace (spec §10.7), and nothing else in the chrome
 * says which, so the title is where it goes. That is what makes a torn-off
 * window identifiable from the Dock and from ⌘` alone.
 *
 * `titlepreface` on the document element is Firefox's own hook for this
 * (`SvalTabBrowser.getWindowTitleForBrowser`). The preface is concatenated
 * straight onto the page's title, so the trailing separator is ours.
 *
 * A leading robot is taken off the name, so no workspace of the user's
 * titles its window the way an agent's does ({@link AGENT_EMOJI}).
 *
 * @param {string|null} emoji The workspace's emoji, or null.
 * @param {string} name What the workspace is called. The label the view draws,
 *   placeholder included: inventing the placeholder here would be minting a
 *   name (see {@link switcherItems}).
 * @param {string} [placeholder] What the view calls a nameless workspace,
 *   for a name that was nothing but the robot.
 * @returns {string} the preface, or "" when there is no workspace to name.
 */
export function windowTitlePreface(emoji, name, placeholder = "") {
  const shown = (name ?? "").replace(LEADING_ROBOT, "") || placeholder;
  if (!shown) {
    return "";
  }
  return `${emoji ? `${emoji} ` : ""}${shown} — `;
}

/**
 * What a keystroke on a focused row means.
 *
 * Kept as a pure function of the key and the row's state so the whole
 * keyboard map is asserted in xpcshell, where a real key event cannot be
 * dispatched. `sval-panel-input.js` does nothing with a key but ask this and
 * act.
 *
 * The arrow behaviour is the ARIA tree pattern: Right on a collapsed parent
 * expands it, on an expanded parent moves to its first child (the next row),
 * and does nothing on a leaf. Left collapses an expanded parent and otherwise
 * moves to the parent row.
 *
 * Alt with an arrow moves the node instead of the focus, because no action
 * may be mouse-only (spec §10.5): every direction a drag can express has a
 * key.
 *
 * A pane of a split row (split-view spec §6.3) is drawn side by side with its
 * split's other panes, so Left and Right move between them, and with Alt move
 * the pane itself; Up and Down still go from row to row, and with Alt move
 * the split.
 *
 * Shift with Up or Down extends the selection, Ctrl+Space adds the focused
 * row to it or takes it out, and Escape clears it: the ARIA tree pattern's
 * keys for a multi-select tree (spec §10.5). Escape is the panel's only
 * while there is a selection to clear.
 *
 * @param {object} event `{ key, altKey, ctrlKey, metaKey, shiftKey }`: a
 *   `KeyboardEvent` or a plain object.
 * @param {object} row A row from {@link rows}, or null when nothing is focused.
 * @param {object} [options]
 * @param {boolean} [options.selecting] Whether rows are selected beyond the
 *   tab on screen.
 * @param {boolean} [options.several] Whether `row` is one of several
 *   selected. Alt with an arrow then moves the selection, so on a pane Left
 *   and Right take it out of or into a group.
 * @returns {string|null} A command name, or null when the key is not ours and
 *   must be left to the browser.
 */
export function keyCommand(
  event,
  row,
  { selecting = false, several = false } = {}
) {
  const { key, altKey, ctrlKey, metaKey, shiftKey } = event;

  // The context-menu key and Shift+F10 open the row's menu. Only the Windows
  // and GTK widgets turn them into a `contextmenu` event; the Cocoa widget
  // makes one only for an assistive technology's
  // `showContextMenuForSelection:`, so on macOS the key is the keyboard's one
  // way to the menu's commands.
  if (
    !altKey &&
    !ctrlKey &&
    !metaKey &&
    (key === "ContextMenu" || (key === "F10" && shiftKey))
  ) {
    return row ? "contextMenu" : null;
  }

  const selectionCommand = selectionKey(event, row);
  if (selectionCommand) {
    return selectionCommand;
  }

  if (ctrlKey || metaKey || shiftKey) {
    return null;
  }

  if (altKey) {
    if (!row) {
      return null;
    }
    switch (key) {
      case "ArrowUp":
        return "moveBefore";
      case "ArrowDown":
        return "moveAfter";
      // A pane moves within its run, as its menu offers (`splitPanes`).
      case "ArrowLeft":
        if (row.split && !several) {
          return row.posinset > 1 ? "movePaneLeft" : null;
        }
        return "moveOut";
      case "ArrowRight":
        if (row.split && !several) {
          return row.posinset < row.setsize ? "movePaneRight" : null;
        }
        return "moveIn";
      default:
        return null;
    }
  }

  switch (key) {
    case "ArrowDown":
      return "focusNext";
    case "ArrowUp":
      return "focusPrevious";
    case "Home":
      return "focusFirst";
    case "End":
      return "focusLast";
    case "Escape":
      return selecting ? "clearSelection" : null;
    default:
      break;
  }

  if (!row) {
    return null;
  }

  if (row.split && (key === "ArrowRight" || key === "ArrowLeft")) {
    return key === "ArrowRight" ? "focusNextPane" : "focusPreviousPane";
  }

  switch (key) {
    case "ArrowRight":
      if (!row.hasChildren) {
        return null;
      }
      return row.expanded ? "focusNext" : "expand";
    case "ArrowLeft":
      if (row.hasChildren && row.expanded) {
        return "collapse";
      }
      return row.depth > 0 ? "focusParent" : null;
    case "Enter":
      return "activate";
    // Space does what Enter does: the selection is the tab being viewed, so
    // a key that moved it without showing the page would report one tab as
    // selected while another is on screen.
    case " ":
      return "activate";
    case "F2":
      return "rename";
    case "Delete":
    case "Backspace":
      // A tab closes. A group is deleted, which asks what becomes of its
      // contents first (spec §5.4).
      return row.kind === GROUP ? "deleteGroup" : "close";
    default:
      return null;
  }
}

/**
 * The selection's modified keys, for {@link keyCommand}: Shift with Up or
 * Down, and Ctrl+Space.
 *
 * @param {object} event As {@link keyCommand} takes it.
 * @param {object|null} row The focused row.
 * @returns {string|null}
 */
function selectionKey(event, row) {
  const { key, altKey, ctrlKey, metaKey, shiftKey } = event;
  if (altKey || metaKey || ctrlKey === shiftKey) {
    return null;
  }
  if (shiftKey) {
    return { ArrowDown: "extendNext", ArrowUp: "extendPrevious" }[key] ?? null;
  }
  return key === " " && row ? "toggleSelected" : null;
}

/**
 * The rows a Shift-click or Shift with an arrow selects: every row from
 * `from` to `to`, inclusive, in the order they are drawn, whichever comes
 * first.
 *
 * @param {string[]} ids Each drawn row's id, a split's panes one by one.
 * @param {string|null} from Where the range starts.
 * @param {string} to The row clicked or moved to.
 * @returns {string[]} the range, or `to` alone when `from` is not drawn.
 */
export function rangeIds(ids, from, to) {
  const start = ids.indexOf(from);
  const end = ids.indexOf(to);
  if (end < 0) {
    return [];
  }
  if (start < 0) {
    return [to];
  }
  return ids.slice(Math.min(start, end), Math.max(start, end) + 1);
}

/**
 * The nodes of a selection that move: each one, once, less any inside
 * another of them, which goes with the one it is in.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids Node ids, in the order they are drawn.
 * @returns {string[]} in the same order.
 */
export function outermostIds(nodes, ids) {
  const unique = [...new Set(ids)];
  return unique.filter(
    id => !unique.some(other => other !== id && isWithin(nodes, id, other))
  );
}

/**
 * The commands a row's menu runs on every selected row when it is open on a
 * selection (spec §10.5). Its other entries act on one row.
 */
export const SELECTION_COMMANDS = Object.freeze(
  new Set([
    "close",
    "moveToGroup",
    "groupSelection",
    "moveToWorkspace",
    "archive",
    "neverArchive",
  ])
);

/**
 * The tabs a tab's menu's Archive and Never Archive act on (archive
 * controls spec §6): the row's tab, or every row of the selection it is one
 * of, at any depth.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The row the menu is for.
 * @param {string[]|null} several The selection it is one of, if any.
 * @returns {string[]|null} the tabs, or null when a row of them is no tab,
 *   which neither entry is offered for.
 */
export function archiveTabs(nodes, id, several) {
  const ids = several ?? [id];
  return ids.every(each => nodes[each]?.kind === TAB) ? ids : null;
}

/**
 * What Archive takes, which names its entry (archive controls spec §6):
 * `split` for the panes of one split, as a pane takes its whole split,
 * `tabs` for more than one tab or split, and `tab` for one tab.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids As {@link archiveTabs} gives them.
 * @returns {"tab"|"split"|"tabs"}
 */
export function archiveTakes(nodes, ids) {
  const units = new Set(
    ids.map(id => (isPane(nodes, id) ? nodes[id].placement.parent : id))
  );
  if (units.size > 1) {
    return "tabs";
  }
  return isPane(nodes, ids[0]) ? "split" : "tab";
}

/**
 * Whether Never Archive is checked for `ids`: every one carries the mark
 * (archive controls spec §5), so choosing it clears the mark on all of
 * them, and otherwise sets it on all.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids As {@link archiveTabs} gives them.
 * @returns {boolean}
 */
export function neverArchived(nodes, ids) {
  return ids.every(id => nodes[id]?.lifecycle?.never_archive === true);
}

/**
 * The row type-ahead lands on, by the ARIA tree pattern: the next row after
 * `from`, wrapping, whose label starts with what was typed, without regard to
 * case. Typing one character again and again steps through the rows that
 * start with it, and a longer prefix may stay on the row already focused.
 *
 * @param {string[]} labels Each drawn row's label, in order.
 * @param {number} from The focused row's index, or -1 when none is.
 * @param {string} typed What was typed since the last pause.
 * @returns {number} the index to focus, or -1 when no label matches.
 */
export function typeAheadIndex(labels, from, typed) {
  const chars = [...typed.toLocaleLowerCase()];
  if (!chars.length || !labels.length) {
    return -1;
  }
  const repeated = chars.every(char => char === chars[0]);
  const prefix = repeated ? chars[0] : chars.join("");
  const start = Math.max(repeated ? from + 1 : from, 0);
  for (let i = 0; i < labels.length; i++) {
    const index = (start + i) % labels.length;
    if (labels[index].toLocaleLowerCase().startsWith(prefix)) {
      return index;
    }
  }
  return -1;
}

/**
 * Where `unit` lands among its siblings when a window puts it at a place in
 * its order of tabs, as a window's tab model asks to move a tab: between
 * the nearest siblings under its own parent on either side of that place,
 * a pane standing for its split. The unit keeps its parent unless one is
 * named, so a tab moved past the end of its group stays the group's last.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {Array<string|null>} order The node id of each of the window's
 *   tabs, in the window's order, null for a tab with none.
 * @param {string} unit The tab or split moving.
 * @param {number} index How many of the window's other tabs come before
 *   it once moved.
 * @param {string|null} [newParent] The parent it goes under, such as the
 *   Workspace a tab from another window arrives in.
 * @returns {{newParent: string|null, before: string|null, after: string|null}}
 *   `before` is the sibling it follows, `after` the one it precedes.
 */
export function placeAt(
  nodes,
  order,
  unit,
  index,
  newParent = nodes[unit]?.placement?.parent ?? null
) {
  const standsFor = id => {
    const parent = nodes[id]?.placement?.parent;
    return nodes[parent]?.kind === SPLIT ? parent : id;
  };
  const sibling = id =>
    id && id !== unit && nodes[id] && nodes[id].placement?.parent === newParent;
  const others = order.map(standsFor).filter(id => !unit || id !== unit);
  const before = others.slice(0, index).findLast(sibling) ?? null;
  // A place among a split's panes is beside the split.
  const after =
    others.slice(index).find(id => sibling(id) && id !== before) ?? null;
  return { newParent, before, after };
}

/**
 * Where a "move" command lands `row`, expressed in the arguments
 * `SvalEngine.mutate`'s `moveNode` takes.
 *
 * Only siblings under one parent can bound a fractional index, so a reorder
 * is expressed as the pair of ids the node lands between: `before` is the
 * sibling it follows, `after` the one it precedes, as `SvalTabs` does for a
 * dragged tab.
 *
 * `moveIn` indents under the previous sibling, and only when that sibling can
 * hold children. It lands in that sibling's {@link defaultSlot}, because the
 * user named a parent and no position in it. `moveOut` outdents to the
 * grandparent, just after the parent it left, and is refused for a workspace,
 * which has no parent to leave.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The node being moved.
 * @param {string} command One of moveBefore, moveAfter, moveIn, moveOut.
 * @returns {object|null} `{ id, newParent, before, after }`, or null when the
 *   move is not possible, and the panel then does nothing.
 */
export function moveTarget(nodes, id, command) {
  const node = nodes[id];
  if (!node) {
    return null;
  }
  const byParent = childrenByParent(nodes);

  const parent = node.placement?.parent ?? null;
  const siblings = byParent.get(parent) ?? [];
  const index = siblings.indexOf(id);

  switch (command) {
    case "moveBefore": {
      if (index <= 0) {
        return null;
      }
      return {
        id,
        newParent: parent,
        before: siblings[index - 2] ?? null,
        after: siblings[index - 1],
      };
    }
    case "moveAfter": {
      if (index < 0 || index >= siblings.length - 1) {
        return null;
      }
      return {
        id,
        newParent: parent,
        before: siblings[index + 1],
        after: siblings[index + 2] ?? null,
      };
    }
    case "moveIn": {
      if (index <= 0) {
        return null;
      }
      const target = siblings[index - 1];
      if (!CONTAINER_KINDS.has(nodes[target].kind)) {
        return null;
      }
      return {
        id,
        newParent: target,
        ...defaultSlot(nodes, target, id),
      };
    }
    case "moveOut": {
      if (parent === null) {
        return null;
      }
      const grandparent = nodes[parent]?.placement?.parent ?? null;
      if (grandparent === null) {
        // Only a workspace is a root, and `moveNode` requires a parent id, so
        // a node directly under a workspace stays there.
        return null;
      }
      const uncles = byParent.get(grandparent) ?? [];
      return {
        id,
        newParent: grandparent,
        before: parent,
        after: uncles[uncles.indexOf(parent) + 1] ?? null,
      };
    }
    default:
      return null;
  }
}

/**
 * The moves that take every node of a selection one step in a direction, as
 * {@link moveTarget} takes one. Each goes within its own parent. Neighbours
 * go together: up, down or into the group above the first of them. One with
 * nowhere to go stays, and those after it close up to it.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids The nodes moving, in the order they are drawn, none
 *   inside another ({@link outermostIds}).
 * @param {string} command One of moveBefore, moveAfter, moveIn, moveOut.
 * @returns {object[]} `{ id, newParent, before, after }` each, to be applied
 *   in order as one batch.
 */
export function moveTargets(nodes, ids, command) {
  const byParent = childrenByParent(nodes);
  const moving = new Set(ids);
  const parentOf = id => nodes[id]?.placement?.parent ?? null;
  const parents = [...new Set(ids.map(parentOf))].filter(
    parent => parent !== null
  );
  const siblingsIn = parent => byParent.get(parent) ?? [];

  switch (command) {
    case "moveBefore":
    case "moveAfter":
      return parents.flatMap(parent => {
        const up = command === "moveBefore";
        const order = [...siblingsIn(parent)];
        if (!up) {
          order.reverse();
        }
        const moved = new Set();
        for (let i = 1; i < order.length; i++) {
          if (moving.has(order[i]) && !moving.has(order[i - 1])) {
            moved.add(order[i]);
            [order[i - 1], order[i]] = [order[i], order[i - 1]];
          }
        }
        return orderedMoves(parent, up ? order : order.reverse(), moved);
      });
    case "moveIn":
      return parents.flatMap(parent => {
        const runs = [];
        let above = null;
        for (const id of siblingsIn(parent)) {
          if (!moving.has(id)) {
            above = id;
          } else if (above !== null) {
            if (runs.at(-1)?.above !== above) {
              runs.push({ above, run: [] });
            }
            runs.at(-1).run.push(id);
          }
        }
        return runs.flatMap(({ above: target, run }) =>
          moveIntoTargets(nodes, run, target)
        );
      });
    case "moveOut": {
      // The children each parent ends up with, worked out before any move is
      // written, as a parent can both take nodes in and let nodes out.
      const final = new Map();
      const finalIn = parent => {
        if (!final.has(parent)) {
          final.set(parent, [...siblingsIn(parent)]);
        }
        return final.get(parent);
      };
      const arriving = new Map();
      for (const parent of parents) {
        const grandparent = parentOf(parent);
        // A workspace is a root, so what is directly in one stays there.
        if (grandparent === null) {
          continue;
        }
        const leaving = siblingsIn(parent).filter(id => moving.has(id));
        final.set(
          parent,
          finalIn(parent).filter(id => !leaving.includes(id))
        );
        const into = finalIn(grandparent);
        into.splice(into.indexOf(parent) + 1, 0, ...leaving);
        arriving.set(grandparent, [
          ...(arriving.get(grandparent) ?? []),
          ...leaving,
        ]);
      }
      return [...arriving].flatMap(([parent, arrived]) =>
        orderedMoves(parent, final.get(parent), new Set(arrived))
      );
    }
    default:
      return [];
  }
}

/**
 * Where `id` lands in `parent` when the user named the parent and not a
 * position inside it: "Move to Group", a drop on a group's middle, Alt+Right,
 * "New group".
 *
 * **Groups first, by default only.** A group lands just after the last group
 * already there, and a tab at the end, so a container left to itself reads as
 * its groups and then its tabs. Nothing enforces it: a drop between two rows
 * goes exactly where it was aimed, and nothing already in the document is
 * re-sorted, because an order the user chose is theirs to keep.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} parent The container the node is going into.
 * @param {string} id The node being placed. Left out of the sibling list, so a
 *   node already in `parent` is placed among the others.
 * @returns {object} `{ before, after }`, as `moveNode` takes them.
 */
export function defaultSlot(nodes, parent, id) {
  const siblings = (childrenByParent(nodes).get(parent) ?? []).filter(
    sibling => sibling !== id
  );
  if (nodes[id]?.kind !== GROUP) {
    return { before: siblings[siblings.length - 1] ?? null, after: null };
  }
  let lastGroup = -1;
  siblings.forEach((sibling, index) => {
    if (nodes[sibling]?.kind === GROUP) {
      lastGroup = index;
    }
  });
  return {
    before: siblings[lastGroup] ?? null,
    after: siblings[lastGroup + 1] ?? null,
  };
}

/**
 * The move that files `id` inside `parent`, at its {@link defaultSlot}.
 *
 * Null for a parent that cannot hold it: one that is absent, a tab, the node
 * itself or anything inside it, and the parent it is already in, where "move
 * into" would mean nothing. The engine refuses all but the current parent as
 * well; asking here lets the menu leave them out and a drag show no drop
 * target.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The node being moved.
 * @param {string} parent The container it is going into.
 * @returns {object|null} `{ id, newParent, before, after }`, or null.
 */
export function moveIntoTarget(nodes, id, parent) {
  if (!canMoveInto(nodes, id, parent)) {
    return null;
  }
  return { id, newParent: parent, ...defaultSlot(nodes, parent, id) };
}

/**
 * Whether {@link moveIntoTarget} has a move for `id` into `parent`, without
 * finding its slot, which sorts `parent`'s children.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The node being moved.
 * @param {string} parent The container it would go into.
 * @returns {boolean}
 */
function canMoveInto(nodes, id, parent) {
  return (
    !!nodes[id] &&
    CONTAINER_KINDS.has(nodes[parent]?.kind) &&
    // A Satellite Feed holds the items its service lists alone (feeds spec
    // §1.3).
    !nodes[parent].source &&
    (nodes[id].placement?.parent ?? null) !== parent &&
    !isWithin(nodes, parent, id)
  );
}

/**
 * The moves that put `moving` into `parent` in the order of `final`, its
 * children as they are to end up. Each lands after the one before it in
 * `final`, which an earlier move has already placed, and before the next node
 * that stays, so one batch applied in order leaves them in that order.
 *
 * @param {string} parent The container they go into.
 * @param {string[]} final Its children afterwards, in order.
 * @param {Set<string>} moving The nodes that move.
 * @returns {object[]} `{ id, newParent, before, after }` each.
 */
function orderedMoves(parent, final, moving) {
  const out = [];
  final.forEach((id, index) => {
    if (!moving.has(id)) {
      return;
    }
    const next = final.slice(index + 1).find(each => !moving.has(each));
    out.push({
      id,
      newParent: parent,
      before: final[index - 1] ?? null,
      after: next ?? null,
    });
  });
  return out;
}

/**
 * The moves that file every node of a selection inside `parent`, each at its
 * {@link defaultSlot}: groups after the groups that stay, tabs at the end, in
 * the order they are drawn. A node already in `parent` stays where it is,
 * as {@link moveIntoTarget} leaves it, and one inside another of `ids` goes
 * with that one.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids The nodes being moved, in the order they are drawn.
 * @param {string} parent The container they are going into.
 * @returns {object[]} `{ id, newParent, before, after }` each, or none when
 *   `parent` cannot hold them: it is not a container, or it is one of them
 *   or inside one.
 */
export function moveIntoTargets(nodes, ids, parent) {
  if (
    !CONTAINER_KINDS.has(nodes[parent]?.kind) ||
    ids.some(id => isWithin(nodes, parent, id))
  ) {
    return [];
  }
  const moving = outermostIds(nodes, ids).filter(id =>
    canMoveInto(nodes, id, parent)
  );
  const set = new Set(moving);
  const staying = (childrenByParent(nodes).get(parent) ?? []).filter(
    id => !set.has(id)
  );
  const lastGroup = staying.findLastIndex(id => nodes[id]?.kind === GROUP);
  const final = [
    ...staying.slice(0, lastGroup + 1),
    ...moving.filter(id => nodes[id].kind === GROUP),
    ...staying.slice(lastGroup + 1),
    ...moving.filter(id => nodes[id].kind !== GROUP),
  ];
  return orderedMoves(parent, final, set);
}

/**
 * The destinations "Move to Group" lists for `id`: the workspace the window
 * shows, then every group in it, in tree order and with its depth so the menu
 * can indent it.
 *
 * Collapsed groups are listed too. The menu is how a keyboard user reaches a
 * group without opening every group above it, and a destination hidden by a
 * collapse the user made for tidiness would be a reason to need the mouse.
 * Each entry is one {@link moveIntoTargets} allows, so the node itself, its
 * descendants and its current parent never appear; a group's subtree is still
 * walked past its parent being left out, because a group inside the current
 * parent is a destination. For a selection, an entry is where some of it can
 * go and none of it is.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string|string[]} id The node being moved, or a selection's.
 * @param {string|null} root The workspace the window shows.
 * @param {object} [options]
 * @param {Set<string>} [options.transparent] Groups drawn as their contents
 *   (`rows`), which are no destination; the groups inside each are listed
 *   at its depth.
 * @returns {object[]} `{ id, kind, depth }`, the workspace first at depth 0
 *   and its groups from depth 0 down.
 */
export function moveToGroupChoices(
  nodes,
  id,
  root,
  { transparent = new Set() } = {}
) {
  const ids = [id].flat();
  if (!root || !(root in nodes) || !ids.every(each => nodes[each])) {
    return [];
  }
  const byParent = childrenByParent(nodes);
  const out = [];
  // What `moveIntoTargets` would allow, asked once per destination of a
  // menu that can list hundreds, without building the moves.
  const outermost = outermostIds(nodes, ids);
  const allows = parent =>
    CONTAINER_KINDS.has(nodes[parent]?.kind) &&
    !ids.some(each => isWithin(nodes, parent, each)) &&
    outermost.some(each => canMoveInto(nodes, each, parent));
  if (allows(root)) {
    out.push({ id: root, kind: WORKSPACE, depth: 0 });
  }
  const walk = (parent, depth) => {
    for (const child of byParent.get(parent) ?? []) {
      if (ids.includes(child) || nodes[child].kind !== GROUP) {
        continue;
      }
      if (transparent.has(child)) {
        walk(child, depth);
        continue;
      }
      if (allows(child)) {
        out.push({ id: child, kind: GROUP, depth });
      }
      walk(child, depth + 1);
    }
  };
  walk(root, 0);
  return out;
}

/**
 * How tall, in px, the bands at a row's top and bottom are that mean "drop
 * beside this row". Fixed, so a named split row or a stacked one at the
 * panel's narrowest feels like a tab row.
 */
export const DROP_EDGE_PX = 8;

/**
 * What a dragged thing is, for {@link dropIntent}: a tab, one page Alt-dragged
 * out of its split, a whole split, or a group.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dragged node.
 * @returns {string|null} "tab", "page", "split" or "group".
 */
export function dragKind(nodes, id) {
  switch (nodes[id]?.kind) {
    case TAB:
      return isPane(nodes, id) ? "page" : "tab";
    case SPLIT:
      return "split";
    case GROUP:
      return "group";
    default:
      return null;
  }
}

/**
 * How many pages `id` brings to a split: a split's tabs, or one.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A tab or a split.
 * @returns {number}
 */
function pageCount(nodes, id) {
  return nodes[id]?.kind === SPLIT ? splitTabs(nodes, id).length : 1;
}

/**
 * What a drop of `id` at the pointer would do (panel-drag handoff, "Drop
 * zones"). A row has at most four zones, each with one meaning, and holding
 * still never changes which applies:
 *
 * - The top and bottom {@link DROP_EDGE_PX}: before and after it.
 * - A tab or split row's middle: its inline-start half makes a new group of
 *   the two, and its inline-end half, the split zone, combines them into a
 *   split ("split" onto a tab, "join" or "merge" onto a split), refused past
 *   {@link SPLIT_MAX_PANES} pages. The panel draws the two halves as the two
 *   drops, so a zone is where its mark is. A narrow panel has no split zone.
 * - A page over its own split's middle: a reorder to the gap at `slot`.
 * - An open group's header: before it, or its first child, by halves. A
 *   collapsed one's middle: into it, last.
 * - A group dragged onto a tab or split: before or after, by halves.
 *
 * A group over its own rows is refused, and a drop on the dragged row itself
 * is a no-op.
 *
 * A dragged selection (spec §10.5) is dropped as a group is, beside a tab or
 * a split by halves, so it never makes a group or a Split; over one of its
 * own rows it is a no-op, and over a row inside one, refused.
 *
 * Kept a pure function of the pointer's place on the row, so the whole map is
 * asserted in xpcshell; `SvalPanelDrag` measures and asks.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dragged node.
 * @param {object} over The row under the pointer, from {@link rows}.
 * @param {object} at Where on it.
 * @param {number} at.x px from the row's inline start.
 * @param {number} at.y px from the row's top.
 * @param {number} at.w The row's width.
 * @param {number} at.h The row's height.
 * @param {number} [at.slot] For a split row: the gap the pointer is nearest,
 *   0 to the number of tiles, the first tile whose centre is past it.
 * @param {boolean} [at.narrow] Whether the panel is too narrow for a split
 *   zone.
 * @param {string[]|null} [carried] A dragged selection's nodes, from
 *   {@link outermostIds}, `id` among them.
 * @returns {object} `{ kind }`, kind one of before, after, firstChild, into,
 *   newGroup, split, join, merge, reorder (with `slot`), refused (with `full`
 *   when a split zone would pass {@link SPLIT_MAX_PANES} pages) or noop.
 */
export function dropIntent(nodes, id, over, at, carried = null) {
  const { x, y, w, h, slot = null, narrow = false } = at;
  const kind = carried ? "group" : dragKind(nodes, id);
  const overId = over.split ?? over.id;
  const top = y < h / 2;
  if (kind === "group") {
    const holder = (carried ?? [id]).find(each =>
      isWithin(nodes, overId, each)
    );
    if (holder) {
      return { kind: overId === holder ? "noop" : "refused" };
    }
  }
  if (overId === id) {
    return { kind: "noop" };
  }
  if (over.kind === GROUP) {
    if (over.expanded || over.showsSelection) {
      return { kind: top ? "before" : "firstChild" };
    }
    if (y < DROP_EDGE_PX) {
      return { kind: "before" };
    }
    return { kind: y > h - DROP_EDGE_PX ? "after" : "into" };
  }
  if (kind === "group" || (over.kind !== TAB && over.kind !== SPLIT)) {
    return { kind: top ? "before" : "after" };
  }
  if (y < DROP_EDGE_PX) {
    return { kind: "before" };
  }
  if (y > h - DROP_EDGE_PX) {
    return { kind: "after" };
  }
  const tabs = over.kind === SPLIT ? splitTabs(nodes, overId) : [];
  if (kind === "page" && nodes[id].placement.parent === overId) {
    const own = tabs.indexOf(id);
    return slot === own || slot === own + 1 || slot === null
      ? { kind: "noop" }
      : { kind: "reorder", slot };
  }
  if (narrow || x < w / 2) {
    return { kind: "newGroup" };
  }
  const pages = (over.kind === SPLIT ? tabs.length : 1) + pageCount(nodes, id);
  if (pages > SPLIT_MAX_PANES) {
    return { kind: "refused", full: true };
  }
  if (over.kind === TAB) {
    return { kind: "split" };
  }
  return { kind: kind === "split" ? "merge" : "join" };
}

/**
 * The one batch a drop in a tab row's split zone writes: a new split in the
 * row's place holding the row's tab on the left and the dropped pages after
 * it, in their order. A dropped split goes whole, and a dropped page leaves
 * its split in shape (`splitShapeOps`).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} target The tab dropped on.
 * @param {string} id The dropped tab, page or split.
 * @param {Function} newId Mints the new split's id.
 * @returns {object[]|null} the operations, or null when the two cannot make
 *   a split of at most {@link SPLIT_MAX_PANES}.
 */
export function splitTogetherOps(nodes, target, id, newId) {
  if (
    nodes[target]?.kind !== TAB ||
    isPane(nodes, target) ||
    target === id ||
    (nodes[id]?.kind !== TAB && nodes[id]?.kind !== SPLIT) ||
    1 + pageCount(nodes, id) > SPLIT_MAX_PANES
  ) {
    return null;
  }
  const parent = nodes[target].placement?.parent ?? null;
  const siblings = (childrenByParent(nodes).get(parent) ?? []).filter(
    sibling => sibling !== id
  );
  const split = newId();
  const incoming = nodes[id].kind === SPLIT ? splitTabs(nodes, id) : [id];
  const ops = [
    {
      kind: "addSplit",
      id: split,
      parent,
      before: siblings[siblings.indexOf(target) - 1] ?? null,
      after: target,
    },
    {
      kind: "moveNode",
      id: target,
      newParent: split,
      before: null,
      after: null,
    },
  ];
  let last = target;
  for (const tab of incoming) {
    ops.push({
      kind: "moveNode",
      id: tab,
      newParent: split,
      before: last,
      after: null,
    });
    last = tab;
  }
  return nodes[id].kind === SPLIT
    ? [...ops, { kind: "remove", id }]
    : [...ops, ...splitShapeOps(nodes, [id])];
}

/**
 * The one batch a split dropped in another split's split zone writes: its
 * pages join `target` after its own, in their order, the dropped split goes,
 * and the widths go back to equal.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} target The split dropped on.
 * @param {string} id The dropped split.
 * @returns {object[]|null} the operations, or null when the two are not two
 *   splits that fit in one.
 */
export function mergeSplitsOps(nodes, target, id) {
  if (
    nodes[target]?.kind !== SPLIT ||
    nodes[id]?.kind !== SPLIT ||
    target === id
  ) {
    return null;
  }
  const own = splitTabs(nodes, target);
  const incoming = splitTabs(nodes, id);
  if (own.length + incoming.length > SPLIT_MAX_PANES) {
    return null;
  }
  const ops = [];
  let last = own.at(-1) ?? null;
  for (const tab of incoming) {
    ops.push({
      kind: "moveNode",
      id: tab,
      newParent: target,
      before: last,
      after: null,
    });
    last = tab;
  }
  ops.push({ kind: "remove", id });
  ops.push(...resetWidthsOps(nodes, target));
  return ops;
}

/**
 * The move an Alt-dragged page makes to the gap `slot` of its own split, the
 * same move as Move Pane Left and Right.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A page.
 * @param {number} slot 0 to the number of the split's tabs.
 * @returns {object|null} `{ id, newParent, before, after }`, or null when it
 *   would not move.
 */
export function reorderPaneTarget(nodes, id, slot) {
  const split = nodes[id]?.placement?.parent;
  if (nodes[split]?.kind !== SPLIT) {
    return null;
  }
  const tabs = splitTabs(nodes, split);
  const own = tabs.indexOf(id);
  if (own < 0 || slot === own || slot === own + 1) {
    return null;
  }
  const rest = tabs.filter(tab => tab !== id);
  const at = slot > own ? slot - 1 : slot;
  return {
    id,
    newParent: split,
    before: rest[at - 1] ?? null,
    after: rest[at] ?? null,
  };
}

/**
 * The move a drop into a collapsed group makes: in as its last child.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dropped node.
 * @param {string} group The group dropped on.
 * @returns {object|null} `{ id, newParent, before, after }`, or null for a
 *   group it cannot go into.
 */
export function intoLastTarget(nodes, id, group) {
  if (!moveIntoTarget(nodes, id, group)) {
    return null;
  }
  const children = (childrenByParent(nodes).get(group) ?? []).filter(
    child => child !== id
  );
  return { id, newParent: group, before: children.at(-1) ?? null, after: null };
}

/**
 * Whether `id` is drawn exactly where a move would put it. Such a move
 * changes only the node's order key, and another device's concurrent move of
 * the same node would lose to a drag that went nowhere.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {object} move `{ id, newParent, before, after }`.
 * @returns {boolean}
 */
function isInPlace(nodes, move) {
  const { id, newParent, before, after } = move;
  if ((nodes[id]?.placement?.parent ?? null) !== newParent) {
    return false;
  }
  const siblings = childrenByParent(nodes).get(newParent) ?? [];
  const index = siblings.indexOf(id);
  return (
    (siblings[index - 1] ?? null) === before &&
    (siblings[index + 1] ?? null) === after
  );
}

/**
 * The move a drop makes, in the same shape {@link moveTarget} returns, so a
 * drag and a keystroke reach the engine through one path.
 *
 * `intent` is {@link dropIntent}'s answer, or "end" for the empty space below
 * the last row, which is the end of the workspace the window shows. A merge
 * is not a move and is {@link mergeTarget}'s.
 *
 * Null for a row the node cannot go beside or into: the node itself or
 * anything inside it, which would be a cycle; a row in a broken chain, whose
 * parent is nowhere a drop could mean; and a drop that would leave the node
 * exactly where it is. A drop beside a pane of a split the
 * node is not in goes beside the split.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dragged node.
 * @param {string|null} overId The row it was dropped on; ignored for "end".
 * @param {string} intent before, after, firstChild, into or end.
 * @param {string|null} [root] The workspace the window shows.
 * @returns {object|null} `{ id, newParent, before, after }`, or null.
 */
export function dropTarget(nodes, id, overId, intent, root = null) {
  const move = placeTarget(nodes, id, overId, intent, root);
  return move && !nodes[move.newParent]?.source ? move : null;
}

/**
 * The tab a Satellite Feed's item dragged out of its feed opens where it
 * is dropped: an ordinary tab at the item's address, the item left in its
 * feed (feeds spec §1.3). Null for a node that is not an item, and for a
 * drop into a feed or one that would leave it where it is.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dragged item.
 * @param {string|null} overId The row it was dropped on.
 * @param {string} intent before, after, firstChild, into or end.
 * @param {string|null} root The workspace the window shows.
 * @param {string} newId The new tab's id.
 * @returns {object|null} An `addTab` operation.
 */
export function feedItemCopy(nodes, id, overId, intent, root, newId) {
  const node = nodes[id];
  if (!nodes[node?.placement?.parent]?.source || !node.content?.url) {
    return null;
  }
  const move = placeTarget(nodes, id, overId, intent, root);
  if (!move || nodes[move.newParent]?.source) {
    return null;
  }
  return {
    kind: "addTab",
    parent: move.newParent,
    name: node.content.name,
    url: node.content.url,
    id: newId,
    before: move.before,
    after: move.after,
  };
}

/**
 * Where a drop puts `id`, before the rule that nothing goes into a
 * Satellite Feed: {@link dropTarget}'s answer, with that rule left out.
 *
 * @param {object} nodes
 * @param {string} id
 * @param {string|null} overId
 * @param {string} intent
 * @param {string|null} root
 * @returns {object|null}
 */
function placeTarget(nodes, id, overId, intent, root) {
  if (!nodes[id]) {
    return null;
  }
  const byParent = childrenByParent(nodes);
  const without = parent =>
    (byParent.get(parent) ?? []).filter(sibling => sibling !== id);
  const unlessInPlace = move => (isInPlace(nodes, move) ? null : move);

  if (intent === "end") {
    if (!root || !(root in nodes)) {
      return null;
    }
    const siblings = without(root);
    return unlessInPlace({
      id,
      newParent: root,
      before: siblings[siblings.length - 1] ?? null,
      after: null,
    });
  }

  if (
    (intent === "before" || intent === "after") &&
    isPane(nodes, overId) &&
    nodes[overId].placement.parent !== nodes[id].placement?.parent
  ) {
    // Nothing is dropped into a split (split-view spec §6.3). Its panes are
    // drawn as rows of their own, and beside one of them is beside the split.
    overId = nodes[overId].placement.parent;
  }
  const over = nodes[overId];
  if (!over || isWithin(nodes, overId, id)) {
    return null;
  }

  switch (intent) {
    case "before":
    case "after": {
      const parent = over.placement?.parent ?? null;
      if (parent === null) {
        return null;
      }
      const siblings = without(parent);
      const index = siblings.indexOf(overId);
      return unlessInPlace(
        intent === "before"
          ? {
              id,
              newParent: parent,
              before: siblings[index - 1] ?? null,
              after: overId,
            }
          : {
              id,
              newParent: parent,
              before: overId,
              after: siblings[index + 1] ?? null,
            }
      );
    }
    case "firstChild": {
      if (!CONTAINER_KINDS.has(over.kind)) {
        return null;
      }
      return unlessInPlace({
        id,
        newParent: overId,
        before: null,
        after: without(overId)[0] ?? null,
      });
    }
    case "into":
      return intoLastTarget(nodes, id, overId);
    default:
      return null;
  }
}

/**
 * The moves a dropped selection makes (spec §10.5): every node of it, in the
 * order they are drawn, at the place {@link dropTarget} would put one node,
 * the nodes beside that place that are themselves selected left out of the
 * count.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids The selection's nodes, from {@link outermostIds}.
 * @param {string|null} overId The row it was dropped on; ignored for "end".
 * @param {string} intent before, after, firstChild, into or end.
 * @param {string|null} [root] The workspace the window shows.
 * @returns {object[]|null} `{ id, newParent, before, after }` each, or null
 *   for a drop {@link dropTarget} would refuse, and for one that leaves every
 *   node where it is.
 */
export function dropTargets(nodes, ids, overId, intent, root = null) {
  const moving = ids.filter(id => nodes[id]);
  if (
    !moving.length ||
    // A feed's item leaves it only as a copy (`feedItemCopy`).
    moving.some(
      id => nodes[id].kind === TAB && nodes[nodes[id].placement?.parent]?.source
    )
  ) {
    return null;
  }
  let parent;
  let index;
  if (intent === "end") {
    if (!root || !(root in nodes)) {
      return null;
    }
    parent = root;
    index = Infinity;
  } else {
    // Beside a pane is beside its split, as for one node.
    if ((intent === "before" || intent === "after") && isPane(nodes, overId)) {
      overId = nodes[overId].placement.parent;
    }
    const over = nodes[overId];
    if (
      !over ||
      moving.some(id => isWithin(nodes, overId, id) && id !== overId)
    ) {
      return null;
    }
    switch (intent) {
      case "before":
      case "after":
        parent = over.placement?.parent ?? null;
        if (parent === null) {
          return null;
        }
        index =
          (childrenByParent(nodes).get(parent) ?? []).indexOf(overId) +
          (intent === "after" ? 1 : 0);
        break;
      case "firstChild":
      case "into":
        if (!CONTAINER_KINDS.has(over.kind) || moving.includes(overId)) {
          return null;
        }
        parent = overId;
        index = intent === "into" ? Infinity : 0;
        break;
      default:
        return null;
    }
  }
  if (nodes[parent]?.source) {
    return null;
  }
  const siblings = childrenByParent(nodes).get(parent) ?? [];
  const set = new Set(moving);
  const final = [
    ...siblings.slice(0, index).filter(id => !set.has(id)),
    ...moving,
    ...siblings.slice(index).filter(id => !set.has(id)),
  ];
  const unchanged =
    final.length === siblings.length &&
    final.every((id, at) => id === siblings[at]);
  return unchanged ? null : orderedMoves(parent, final, set);
}

/**
 * The new group "New Group with Selection" (spec §10.5) and "Move to
 * Group"'s "New Group…" make, in {@link mergeTarget}'s shape: in the first
 * node's parent, at its place, holding every node in the order they are
 * drawn.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} ids The nodes, from {@link outermostIds}.
 * @returns {object|null} `{ parent, before, after, members }`, or null when
 *   none of `ids` is in the document or the first has no parent.
 */
export function groupSelectionTarget(nodes, ids) {
  const members = ids.filter(id => nodes[id]);
  const parent = nodes[members[0]]?.placement?.parent ?? null;
  if (parent === null) {
    return null;
  }
  const set = new Set(members);
  const siblings = childrenByParent(nodes).get(parent) ?? [];
  const staying = siblings.filter(id => !set.has(id));
  const at = siblings
    .slice(0, siblings.indexOf(members[0]))
    .filter(id => !set.has(id)).length;
  return {
    parent,
    before: staying[at - 1] ?? null,
    after: staying[at] ?? null,
    members,
  };
}

/**
 * The batch that makes group `id` where `plan` puts it, holding its members
 * in their order: create it, give it its look, put it in its place, move
 * each member in after the one before, and leave each split a member left
 * in shape. One batch, so no device is sent a half-built group and a
 * refusal leaves the tree as it was.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {object} plan {@link mergeTarget}'s answer, or
 *   {@link groupSelectionTarget}'s with its `members`.
 * @param {object} group
 * @param {string} group.id The new group's id.
 * @param {string} group.name Its name.
 * @param {object[]} [group.lookOps] The operations that give it its look.
 * @returns {object[]}
 */
export function newGroupOps(nodes, plan, { id, name, lookOps = [] }) {
  const members = plan.members ?? [plan.target, plan.id];
  return [
    { kind: "addGroup", parent: plan.parent, name, id },
    ...lookOps,
    {
      kind: "moveNode",
      id,
      newParent: plan.parent,
      before: plan.before,
      after: plan.after,
    },
    ...members.map((member, index) => ({
      kind: "moveNode",
      id: member,
      newParent: id,
      before: members[index - 1] ?? null,
      after: null,
    })),
    ...splitShapeOps(nodes, members),
  ];
}

/**
 * The batch that makes moves, applied in order, and leaves each split a
 * pane moves out of in shape (split-view spec §5.2).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {object[]} targets `{ id, newParent, before, after }` each.
 * @returns {object[]}
 */
export function moveOps(nodes, targets) {
  const reparented = targets.filter(
    each => each.newParent !== (nodes[each.id]?.placement?.parent ?? null)
  );
  return [
    ...targets.map(({ id, newParent, before, after }) => ({
      kind: "moveNode",
      id,
      newParent,
      before,
      after,
    })),
    ...(reparented.length
      ? splitShapeOps(
          nodes,
          reparented.map(each => each.id)
        )
      : []),
  ];
}

/**
 * What a kind counts as when two rows make a group: a split as a tab.
 *
 * @param {string|undefined} kind A `NodeKind`.
 * @returns {string|null} TAB or GROUP, or null for a kind no group is made
 *   from.
 */
function mergeKind(kind) {
  if (kind === TAB || kind === SPLIT) {
    return TAB;
  }
  return kind === GROUP ? GROUP : null;
}

/**
 * The new group a drop of `id` onto `overId` would make, holding the two of
 * them: a tab onto a tab, or a group onto a group.
 *
 * The group takes the target's place among its siblings, and the target goes
 * in first with the dragged node after it: the target is the one the user
 * aimed at, so it is the one that stays where they were looking.
 *
 * A split is a tab here: a tab or a split onto a tab or a split makes a group
 * of the two, as two tabs do.
 *
 * Null for two kinds that differ (a tab onto a group joins it instead, and a
 * group onto a tab has nothing to mean), for a pane of a split, which holds
 * tabs only, and for the node itself or anything inside it.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id The dragged node.
 * @param {string} overId The row it was dropped on.
 * @returns {object|null} `{ id, target, parent, before, after }`: the group is
 *   made in `parent` between `before` and `after`, and then `target` and `id`
 *   are moved into it in that order. Null when there is no such group.
 */
export function mergeTarget(nodes, id, overId) {
  const kind = mergeKind(nodes[id]?.kind);
  if (
    !kind ||
    mergeKind(nodes[overId]?.kind) !== kind ||
    isPane(nodes, overId) ||
    isWithin(nodes, overId, id)
  ) {
    return null;
  }
  const parent = nodes[overId].placement?.parent ?? null;
  if (parent === null) {
    return null;
  }
  const siblings = (childrenByParent(nodes).get(parent) ?? []).filter(
    sibling => sibling !== id
  );
  const index = siblings.indexOf(overId);
  return {
    id,
    target: overId,
    parent,
    before: siblings[index - 1] ?? null,
    after: overId,
  };
}

/**
 * Which commands the context menu offers for a row, in the order they are
 * drawn.
 *
 * A group and a workspace get "New Tab", filed inside the row the menu was
 * opened on. The header's button runs the same command with no row, and its
 * tab opens at the end of the workspace, so a tab's menu leaves it to the
 * header.
 *
 * Beyond that a tab is a leaf, so it gets only Rename and Close, and Remove
 * Name on a tab with a label. A group can
 * hold children, so it also gets "New Group". "New workspace" is in none of
 * these: a workspace is made where workspaces are chosen, the switcher.
 *
 * **Only a tab closes.** A group and a workspace are deleted, by an entry that
 * says so, because closing either must never cost the user anything: a group
 * toggles, and a workspace is closed by closing its window, which keeps it
 * (spec §5.4).
 *
 * A tab and a group can both be moved into another group, and
 * the menu is where a person who does not drag finds that (spec §10.5). A
 * group's menu moves it up and down too. A tab's leaves that to Alt with an
 * arrow and to the menu bar's Tab menu. A
 * workspace is not a row, so it has no siblings here to move among. The panel
 * disables a move with nowhere to go, so the menu keeps one shape per kind and
 * a screen reader announces the move as unavailable.
 *
 * A workspace and a group are the kinds that are places, and each is edited
 * with one "Edit…" entry that opens the dialog it was created in: name, colour
 * and emoji together. A tab has only a name, so it keeps Rename.
 *
 * A workspace is reached through the switcher's right-click menu, because it
 * is not a row (spec §10.7). Its entries are listed here because they are the
 * same `run` commands, so one list says what each kind offers.
 *
 * What acts on a tab's page, Colorshift and Markup, is left to the page's own
 * menu and the menu bar's Tab menu.
 *
 * A tab can be copied as a Markdown link, and a tab or a group unloaded:
 * a group's Unload unloads every tab inside it that this window holds. A tab
 * can be kept loaded, a check item that shows whether it is.
 *
 * A tab can be archived at once, and set to Never Archive, a check item
 * (archive controls spec §6). Neither is offered where nothing is archived:
 * an agent's workspace and a window with one temporary workspace.
 *
 * A tab offers "Create Split…", which opens Firefox's picker beside it. A
 * pane of a split (split-view spec §6.3) offers its tab's entries, whose
 * moves move the whole split, with the split's own where a tab has Create
 * Split…, and Close All after Close.
 *
 * A tab's menu ends with Reopen Last Closed Tab, where a person who has just
 * closed the wrong tab looks for a way back.
 *
 * Like commands are drawn together, each block after a separator
 * ({@link CONTEXT_MENU_BLOCKS}), and a block the row offers nothing from is
 * left out with its separator.
 *
 * A menu opened on a selection (spec §10.5) adds "New Group with Selection"
 * after "Move to Group", and the panel disables what is not one of
 * {@link SELECTION_COMMANDS}.
 *
 * @param {string} kind A `NodeKind`.
 * @param {object} [options]
 * @param {boolean} [options.temporary] Whether the row is in a window with
 *   one temporary workspace, a private window's or WebDriver's.
 * @param {boolean} [options.showsFavorites] Whether the row's window has
 *   Favorites: every window but WebDriver's.
 * @param {boolean} [options.pane] Whether the row is a pane of a split row.
 * @param {boolean} [options.several] Whether the menu is for a selection.
 * @param {boolean} [options.bar] Whether the menu is the menu bar's Tab menu,
 *   which has a tab's Move Up and Move Down.
 * @param {boolean} [options.agent] Whether the row is in an agent's
 *   workspace.
 * @param {boolean} [options.feed] Whether the row is a Satellite Feed.
 * @param {boolean} [options.feedItem] Whether the row is a Satellite Feed's
 *   item.
 * @returns {string[]} command names, each already handled by
 *   `SvalPanel.run`; the separators are named too, so the panel shows them
 *   by the same list.
 */
export function contextMenuItems(
  kind,
  {
    temporary = false,
    showsFavorites = !temporary,
    pane = false,
    several = false,
    bar = false,
    agent = false,
    feed = false,
    feedItem = false,
  } = {}
) {
  const offered = new Set(baseContextMenuItems(kind));
  if (bar && kind === TAB) {
    offered.add("moveBefore");
    offered.add("moveAfter");
  }
  // The service decides what is in a Satellite Feed, so nothing is added to
  // one, and its items are never moved, renamed, pinned or split: Open in
  // New Tab opens an ordinary tab at an item's address (feeds spec §1.3).
  if (feed) {
    offered.delete("addTab");
    offered.delete("addGroup");
    offered.delete("pin");
    offered.delete("pinHere");
    offered.delete("moveGroupToFavorites");
    offered.add("refresh");
    offered.add("showHidden");
    offered.add("openFeedSite");
  }
  if (feedItem) {
    for (const command of FEED_ITEM_FIXED) {
      offered.delete(command);
    }
    offered.add("backToItem");
    offered.add("openInNewTab");
    offered.add("markUnread");
  }
  if (several && offered.has("moveToGroup")) {
    offered.add("groupSelection");
  }
  if (kind === TAB) {
    if (pane) {
      // A pane's page belongs to its split, and a pin is a page of its own
      // (pins spec §8.1), so a pane is not pinned; split it off first.
      offered.delete("pin");
      offered.delete("pinHere");
      for (const command of [
        "addTabToSplit",
        "separate",
        "movePaneLeft",
        "movePaneRight",
        "renameSplit",
        "closeSplit",
      ]) {
        offered.add(command);
      }
    } else {
      offered.add("createSplit");
      offered.add("addToSplit");
    }
  }
  // A window with one temporary workspace (private-windows spec) cannot
  // delete the one, has no other to move a row to, shows no pins (pins spec
  // §7), names no tab and keeps no tab's jar of its own
  // (`SvalWorkspaceJar`). An agent's tab keeps its Workspace's jar (isolated
  // tabs spec §2).
  if (temporary || agent) {
    for (const command of [
      "archive",
      "neverArchive",
      "isolateTab",
      "shareTab",
    ]) {
      offered.delete(command);
    }
  }
  if (temporary) {
    for (const command of [
      "rename",
      "clearLabel",
      "deleteWorkspace",
      "moveToWorkspace",
      "pin",
      "pinHere",
    ]) {
      offered.delete(command);
    }
  }
  if (!showsFavorites) {
    offered.delete("favorite");
    offered.delete("moveGroupToFavorites");
  }
  const items = [];
  for (const [separator, commands] of CONTEXT_MENU_BLOCKS) {
    const shown = commands.filter(command => offered.has(command));
    if (shown.length) {
      if (items.length) {
        items.push(separator);
      }
      items.push(...shown);
    }
  }
  return items;
}

/**
 * The row menu's blocks of like commands, in the order they are drawn, each
 * with the separator drawn before it. The first block is never preceded by
 * one.
 */
const CONTEXT_MENU_BLOCKS = [
  [
    null,
    [
      "refresh",
      "showHidden",
      "openFeedSite",
      "backToItem",
      "openInNewTab",
      "markUnread",
      "addTab",
      "addGroup",
    ],
  ],
  [
    "nameSeparator",
    [
      "rename",
      "clearLabel",
      "edit",
      "duplicate",
      "copyMarkdownLink",
      "copyCleanAddress",
    ],
  ],
  ["keepSeparator", ["pin", "pinHere", "favorite", "moveGroupToFavorites"]],
  [
    "moveSeparator",
    [
      "moveBefore",
      "moveAfter",
      "moveToGroup",
      "groupSelection",
      "moveToWorkspace",
      "moveToPeek",
      "createSplit",
      "addToSplit",
      "addTabToSplit",
      "separate",
      "movePaneLeft",
      "movePaneRight",
      "renameSplit",
    ],
  ],
  [
    "loadSeparator",
    ["media", "unload", "keepLoaded", "neverArchive", "isolateTab", "shareTab"],
  ],
  [
    "closeSeparator",
    [
      "archive",
      "close",
      "closeSplit",
      "reopenTab",
      "deleteGroup",
      "deleteWorkspace",
    ],
  ],
];

/** What a Satellite Feed's item does not offer, since the service places it. */
const FEED_ITEM_FIXED = [
  "duplicate",
  "rename",
  "clearLabel",
  "moveBefore",
  "moveAfter",
  "moveToGroup",
  "groupSelection",
  "moveToWorkspace",
  "moveToPeek",
  "pin",
  "pinHere",
  "createSplit",
  "addToSplit",
  "isolateTab",
  "shareTab",
  "archive",
  "neverArchive",
];

function baseContextMenuItems(kind) {
  switch (kind) {
    case TAB:
      return [
        "duplicate",
        "rename",
        "clearLabel",
        "moveToGroup",
        "moveToWorkspace",
        "moveToPeek",
        "pin",
        "pinHere",
        "favorite",
        "copyMarkdownLink",
        "copyCleanAddress",
        "isolateTab",
        "shareTab",
        "unload",
        "keepLoaded",
        "media",
        "close",
        "reopenTab",
        "archive",
        "neverArchive",
      ];
    case GROUP:
      return [
        "addTab",
        "edit",
        "addGroup",
        "pin",
        "pinHere",
        "moveGroupToFavorites",
        "moveBefore",
        "moveAfter",
        "moveToGroup",
        "moveToWorkspace",
        "unload",
        "media",
        "deleteGroup",
      ];
    case WORKSPACE:
      return ["addTab", "edit", "addGroup", "deleteWorkspace"];
    default:
      return [];
  }
}

/**
 * How many nodes deleting `id` with its contents would take with it.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A node id.
 * @returns {number} the count of descendants, 0 for a leaf.
 */
export function descendantCount(nodes, id) {
  return descendantIds(nodes, id).length;
}

/**
 * How many *tabs* deleting `id` with its contents would take with it.
 *
 * This is the number {@link deleteWorkspaceText} and {@link deleteGroupText}
 * name. A workspace holding three groups of two tabs has nine descendants
 * ({@link descendantCount}) and six tabs, and "the 9 tabs inside it" is
 * false. The tabs are the pages the user would lose.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A node id.
 * @returns {number} the count of descendant tabs, 0 for a leaf.
 */
export function descendantTabCount(nodes, id) {
  return descendantIds(nodes, id).filter(child => nodes[child]?.kind === TAB)
    .length;
}

/**
 * Whether a tab's page can be kept as a pin or a favorite: a web page or a
 * file, at an address this device may open (`refusedAddress`).
 *
 * @param {object|undefined} node A tab's node.
 * @returns {boolean}
 */
export function keepableTab(node) {
  return (
    node?.kind === TAB &&
    /^(https?|file):/i.test(node.content?.url ?? "") &&
    !refusedAddress(node.content)
  );
}

/**
 * A group as the Favorites store's `insertTree` takes it: a folder named for
 * the group, holding a folder for each group inside it and a favorite for
 * each tab, in the order the panel draws them. A split's tabs stand in the
 * split's place, since a folder of favorites has no split. A tab
 * {@link keepableTab} refuses is left out.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A group id.
 * @param {string} untitled What a group with no name is called.
 * @returns {{title: string, children: object[]}}
 */
export function favoritesTreeOf(nodes, id, untitled) {
  const byParent = childrenByParent(nodes);
  const entriesIn = parent =>
    (byParent.get(parent) ?? []).flatMap(child => {
      const node = nodes[child];
      switch (node?.kind) {
        case GROUP:
          return [folderOf(child)];
        case SPLIT:
          return entriesIn(child);
        case TAB:
          return keepableTab(node)
            ? [
                {
                  title: displayName(node) || node.content.url,
                  url: node.content.url,
                  ...(typeof node.content.local === "boolean"
                    ? { local: node.content.local }
                    : {}),
                },
              ]
            : [];
        default:
          return [];
      }
    });
  const folderOf = group => ({
    title: displayName(nodes[group]) || untitled,
    children: entriesIn(group),
  });
  return folderOf(id);
}

/**
 * How many *groups* deleting `id` with its contents would take with it.
 *
 * The other half of {@link descendantTabCount}, for the container that holds
 * no tabs at all: it still has something in it, deleting it still deletes
 * outright (spec §5.4), and the groups are what the question can truthfully
 * name.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A node id.
 * @returns {number} the count of descendant groups, 0 for a leaf.
 */
export function descendantGroupCount(nodes, id) {
  return descendantIds(nodes, id).filter(child => nodes[child]?.kind === GROUP)
    .length;
}

/**
 * "3 tabs", "1 group": what a container holds, as a question can name it.
 *
 * **Tabs when there are any, groups when there are not.** The tabs are the
 * pages the user would lose. A container holding only containers still holds
 * something its owner made and named, and the only true phrase about it names
 * groups. Counting the groups in beside the tabs would inflate the number the
 * user reads as pages.
 *
 * @param {number} tabs {@link descendantTabCount}'s result.
 * @param {number} groups {@link descendantGroupCount}'s result.
 * @returns {string} empty when both are zero.
 */
function contentsPhrase(tabs, groups) {
  const [count, noun] = tabs ? [tabs, "tab"] : [groups, "group"];
  if (!count) {
    return "";
  }
  return count === 1 ? `1 ${noun}` : `${count} ${noun}s`;
}

/**
 * The confirmation for "Delete workspace".
 *
 * It says plainly that the tabs go too. Deleting a workspace offers no way to
 * keep them, because there is nowhere one level up for them to go: a
 * workspace is a root (spec §5.2, §5.4).
 *
 * @param {string} name The workspace's name, already resolved to its
 *   placeholder if it has none (`SvalPanel._untitled`).
 * @param {number} tabs {@link descendantTabCount}'s result for it.
 * @param {number} groups {@link descendantGroupCount}'s result for it.
 * @returns {{title: string, body: string}}
 */
export function deleteWorkspaceText(name, tabs, groups) {
  const what = contentsPhrase(tabs, groups);
  return {
    title: `Delete the “${name}” Workspace?`,
    body: what ? `The ${what} inside it will close too.` : "",
  };
}

/**
 * What the confirm says before a workspace is isolated or stops being
 * isolated (isolated workspaces spec §5). Either way every tab reloads in
 * another cookie jar, which is the cost the user is agreeing to.
 *
 * @param {string} name The workspace's name, already resolved to its
 *   placeholder if it has none.
 * @param {boolean} isolated What the workspace is about to become.
 * @returns {{title: string, body: string, primary: string, tone: string}}
 *   Stopping is a danger dialog: it deletes the sign-ins and site data kept
 *   only in the workspace's jar (`ContextualIdentityService.remove`).
 */
export function isolationText(name, isolated) {
  return isolated
    ? {
        title: `Isolate the “${name}” Workspace?`,
        body: "Sites in it won’t see your sign-ins from other Workspaces. Every tab in it reloads, and you’ll need to sign in again on sites you use here.",
        primary: "Isolate Workspace",
        tone: "default",
      }
    : {
        title: `Stop isolating the “${name}” Workspace?`,
        body: "Its tabs will share sign-ins with your other Workspaces. Every tab in it reloads, and sign-ins and site data kept only here are deleted.",
        primary: "Stop isolating",
        tone: "danger",
      };
}

/** What Isolate Tab can do with the sign-ins on the tab's site. */
export const ISOLATE_SIGN_INS = Object.freeze({
  move: "move",
  copy: "copy",
  signedOut: "signedOut",
});

/**
 * What the dialog says before a tab is isolated (isolated tabs spec §4),
 * with its choice of what becomes of the sign-ins on the tab's site: moved
 * into the tab's new jar, copied there, or left behind. A page with no site
 * has no sign-ins to choose for.
 *
 * @param {string|null} site The tab's site, as `siteOf` names it.
 * @returns {{title: string, body: string, primary: string, choices?:
 *   object}}
 */
export function isolateTabText(site) {
  const text = {
    title: "Isolate this tab?",
    body: "An isolated tab keeps sign-ins apart from the Workspace.",
    primary: "Isolate",
  };
  if (!site) {
    return text;
  }
  return {
    ...text,
    choices: {
      label: `Sign-ins on ${site}`,
      options: [
        {
          id: ISOLATE_SIGN_INS.move,
          label: `Move ${site} sign-ins to the tab`,
        },
        {
          id: ISOLATE_SIGN_INS.copy,
          label: `Copy ${site} sign-ins to the tab`,
        },
        {
          id: ISOLATE_SIGN_INS.signedOut,
          label: `Start signed out of ${site}`,
        },
      ],
      value: ISOLATE_SIGN_INS.move,
    },
  };
}

/**
 * What the confirm says before an isolated tab stops being isolated
 * (isolated tabs spec §5). A danger dialog: the tab's own jar goes, with
 * its sign-ins and site data (`SvalWorkspaceJar.prune`).
 *
 * @returns {{title: string, body: string, primary: string, tone: string}}
 */
export function shareTabText() {
  return {
    title: "Stop isolating this tab?",
    body: "The tab reloads with your Workspace’s sign-ins, and Sval deletes the tab’s own sign-ins and site data.",
    primary: "Stop isolating",
    tone: "danger",
  };
}

/**
 * What the confirm says before a move takes tabs into a workspace with
 * another cookie jar (isolated workspaces spec §6). It names the Isolated
 * Workspace the move goes into, or the one it leaves when only that one is
 * isolated.
 *
 * @param {string} name The destination workspace's name.
 * @param {number} tabs How many tabs move.
 * @param {object} [isolated] Which side of the move is an Isolated
 *   Workspace, as the tree marks it.
 * @param {boolean} [isolated.into] The destination.
 * @param {boolean} [isolated.from] The workspace the tabs leave.
 * @returns {{title: string, body: string, primary: string}}
 */
export function moveAcrossJarsText(
  name,
  tabs,
  { into = false, from = false } = {}
) {
  const one = tabs === 1;
  let body;
  if (into) {
    body = `“${name}” is an Isolated Workspace, where sites can’t see sign-ins from your other Workspaces. ${one ? "The tab reloads" : "The tabs reload"} in “${name}”, and you may need to sign in again.`;
  } else if (from) {
    body = `${one ? "This tab is" : `The ${tabs} tabs are`} leaving an Isolated Workspace and ${one ? "reloads" : "reload"} in “${name}” with your sign-ins, and you may need to sign in again.`;
  } else {
    body = `${one ? "It reloads" : "They reload"} in “${name}”, which has separate sign-ins. You may need to sign in again.`;
  }
  return {
    title: one
      ? `Move this tab to “${name}”?`
      : `Move ${tabs} tabs to “${name}”?`,
    body,
    primary: one ? "Move" : "Move tabs",
  };
}

/**
 * What the confirm says before a move hands tabs to an agent, by moving them
 * into its workspace (agent-control spec §5.4). The warning says which
 * sign-ins the agent gets with them: a move within one jar keeps the tabs'
 * cookies, and a move across jars reloads each tab at its address in the
 * agent's jar (isolated workspaces spec §6).
 *
 * @param {string} agent The agent's label.
 * @param {number} tabs How many tabs move.
 * @param {"kept"|"separate"|"shared"} signIns `kept` for a move within one
 *   jar, `separate` into an isolated agent workspace, `shared` into a shared
 *   one from an isolated workspace of the user's.
 * @param {boolean} [history] Whether a tab moves with back and forward
 *   history the user made, which the dialog then offers to include.
 * @param {number} [notes] How many Markup Notes the tabs' pages hold, which
 *   the dialog then offers to let the agent read and add to, ticked (markup
 *   spec §6.3).
 * @returns {{icon: string, state: string, title: string, body: string,
 *   warning: string, primary: string,
 *   checkboxes: Array<{id: string, label: string, checked: boolean}>}}
 *   `state` is `signIns`.
 */
export function handToAgentText(
  agent,
  tabs,
  signIns,
  history = false,
  notes = 0
) {
  const one = tabs === 1;
  const warnings = {
    kept: `${one ? "The tab keeps" : "The tabs keep"} your sign-ins, so ${agent} can use them.`,
    separate: `${one ? "The tab reloads" : "The tabs reload"} in a Workspace with separate sign-ins, so ${agent} can’t use yours.`,
    shared: `${one ? "The tab reloads" : "The tabs reload"} with your sign-ins, so ${agent} can use them.`,
  };
  return {
    icon: "agent",
    state: signIns,
    title: one
      ? `Hand this tab to ${agent}?`
      : `Hand ${tabs} tabs to ${agent}?`,
    body: one
      ? `${agent} can read the tab and act in it.`
      : `${agent} can read the tabs and act in them.`,
    warning: warnings[signIns],
    primary: "Hand Over",
    checkboxes: [
      ...(history
        ? [
            {
              id: "history",
              label: one
                ? "Include the pages you visited earlier in this tab"
                : "Include the pages you visited earlier in these tabs",
              checked: false,
            },
          ]
        : []),
      ...(notes
        ? [{ id: "notes", label: notesLabel(agent, one), checked: true }]
        : []),
    ],
  };
}

/**
 * @param {string} agent
 * @param {boolean} one Whether one tab moves.
 * @returns {string} The hand-over's checkbox that lets the agent read and
 *   add the Markup Notes on the pages' sites.
 */
function notesLabel(agent, one) {
  return one
    ? `Let ${agent} read and add Markup Notes on this page’s site`
    : `Let ${agent} read and add Markup Notes on these pages’ sites`;
}

/**
 * The question "Delete group" asks of a group with something in it: whether
 * its contents stay, moving out of the group, or go with it (spec §5.4).
 * The body and both answers name what the group holds: its tabs, its
 * groups, or both. The iPhone app asks the same, in title case.
 *
 * @param {string} name The group's name, already resolved to its placeholder.
 * @param {number} tabs {@link descendantTabCount}'s result for it.
 * @param {number} groups {@link descendantGroupCount}'s result for it.
 * @returns {{title: string, body: string, keep: string, remove: string}}
 */
export function deleteGroupText(name, tabs, groups) {
  const title = `Delete “${name}”?`;
  const the = (count, noun) =>
    count === 1 ? `the ${noun}` : `the ${count} ${noun}s`;
  if (!groups) {
    const noun = tabs === 1 ? "tab" : "tabs";
    return {
      title,
      body: `Keep or close ${the(tabs, "tab")} inside.`,
      keep: `Keep ${noun}`,
      remove: `Close ${noun}`,
    };
  }
  if (!tabs) {
    const noun = groups === 1 ? "group" : "groups";
    return {
      title,
      body: `Keep or delete ${the(groups, "group")} inside.`,
      keep: `Keep ${noun}`,
      remove: `Delete ${noun}`,
    };
  }
  const count = (n, noun) => (n === 1 ? `1 ${noun}` : `${n} ${noun}s`);
  return {
    title,
    body: `Keep or delete the ${count(tabs, "tab")} and ${count(groups, "group")} inside.`,
    keep: "Keep all",
    remove: "Delete all",
  };
}

/** What the key store is called in a pairing line, on each platform. */
const KEY_STORE_NEED = {
  macosx: "Sval needs Keychain access.",
  win: "Sval needs Windows Credential Manager access.",
  linux: "Sval needs your keyring.",
};

/**
 * What says the key store refused a sync key because the system secret
 * that opens the profile's other secrets is gone or is another build's
 * (`SvalSecretStore.LostError`). The store gave access, so nothing here asks
 * for it.
 *
 * @param {string} platform `AppConstants.platform`.
 * @returns {string}
 */
function keySealedSentence(platform) {
  return `Sval can't unlock the saved sync key on this ${computerNoun(platform)}.`;
}

/** The name of the store each platform keeps the system secret in. */
const KEY_STORE_ITEM = {
  macosx: "Keychain",
  win: "Windows Credential Manager",
  linux: "keyring",
};

/**
 * The line Settings shows after joining another device, Set Up Sync Again or
 * a restore from a backup, and the one button that acts on it (messages spec §7).
 *
 * Here because the settings page and the panel both say it, and a page script
 * cannot import from a chrome window's script.
 *
 * @param {object} result What `SvalPanel.adoptKey` answers: `adopted`, and
 *   when it is false, `failure` as `SvalKeyJoin.join` names it. A failure it
 *   does not name is told as this device's workspaces being unreadable,
 *   because what stopped the join is then known only to the log.
 * @param {string} platform `AppConstants.platform`.
 * @param {string} [verb] `"Join"`, `"Setup"` for Set Up Sync Again, or
 *   `"Restore"` for a restore from a backup.
 * @returns {{ status: string, reason: string, text: string,
 *   action: object|null }} `status` is `"success"` or `"error"`; `reason`
 *   names which line it is, `"joined"` or the failure the text tells;
 *   `action` is `{ label, command }` or null.
 */
export function pairingLine(result, platform, verb = "Join") {
  if (result?.adopted) {
    return {
      status: "success",
      reason: "joined",
      text: "This device is syncing with your other devices.",
      action: null,
    };
  }
  const failed = (reason, sentence) => ({
    status: "error",
    reason,
    text: `${verb} failed: ${sentence}`,
  });
  switch (result?.failure) {
    case "folder":
      return {
        ...failed("folder", "Sval can't reach your sync folder."),
        action: { label: "Try Again", command: "tryAgain" },
      };
    case "key-store":
      return {
        ...failed(
          "key-store",
          KEY_STORE_NEED[platform] ?? KEY_STORE_NEED.linux
        ),
        action: {
          label: keyStoreRetryLabel(platform),
          command: "tryAgain",
        },
      };
    case "key-sealed":
      return {
        ...failed("key-sealed", keySealedSentence(platform)),
        action: null,
      };
    case "no-folder":
      return {
        ...failed("no-folder", "choose a sync folder first."),
        action: { label: "Choose folder…", command: "chooseSharedFolder" },
      };
    default:
      return {
        ...failed(
          "own-unreadable",
          `Sval can't read the Workspaces on this ${computerNoun(platform)}.`
        ),
        action: { label: "Send Report…", command: "sendReport" },
      };
  }
}

/**
 * Spec §6.7's alphabet: 32 characters with I, L, O and U left out, so nothing
 * in a code can be mistaken for anything else in it. The engine's
 * `pairing::CODE_ALPHABET` holds the same characters in another order. A
 * pairing code checks membership alone, but a sync key's backup is the index
 * of each character in this order (`backupCode`), so reordering it changes
 * what every written backup decodes to.
 */
export const BACKUP_ALPHABET = "ABCDEFGHJKMNPQRSTVWXYZ0123456789";

/** Twelve characters, shown as three groups of four. */
export const CODE_LENGTH = 12;

/**
 * A typed pairing code as `SvalPairing` wants it, or null if it cannot be one.
 *
 * **This is the whole of the check that happens before any work.** Sealing is
 * Argon2id (spec §6.7), so putting a code to an offer costs tens of
 * milliseconds and a disk read, and a mistyped length is caught before that
 * wait.
 *
 * Entry is case-insensitive and forgiving of the dashes and spaces someone
 * copies along with the code, because the grouping exists to be read aloud
 * and re-typed. The letters the alphabet leaves out for looking like digits
 * are read as those digits, I and L as 1 and O as 0, so a code copied by eye
 * still works.
 *
 * Here because both Sval's settings page and first run take a code, and a
 * page script cannot import from another page's script.
 *
 * @param {string} text Whatever is in the field.
 * @returns {string|null} the grouped canonical form, or null.
 */
export function normalizeCode(text) {
  const bare = String(text ?? "")
    .replace(/[\s-]+/g, "")
    .toUpperCase()
    .replace(/[IL]/g, "1")
    .replace(/O/g, "0");
  if (bare.length !== CODE_LENGTH) {
    return null;
  }
  for (const character of bare) {
    if (!BACKUP_ALPHABET.includes(character)) {
      return null;
    }
  }
  return `${bare.slice(0, 4)}-${bare.slice(4, 8)}-${bare.slice(8, 12)}`;
}

/**
 * A code field's text as the user types it, grouped in fours as codes are
 * shown, with `caret` kept after the same character it followed. Whatever
 * dashes and spaces were typed or pasted are dropped and put back between
 * the groups, so a dash never doubles. A dash goes in once the next group
 * starts, so Backspace after a group's last character deletes that
 * character. The characters themselves are left for `normalizeCode` to
 * judge.
 *
 * @param {string} text The field's value.
 * @param {number} caret Where the caret is in `text`.
 * @returns {{text: string, caret: number}}
 */
export function groupCodeEntry(text, caret) {
  const isGap = character => /[\s-]/.test(character);
  const kept = [...text].filter(character => !isGap(character));
  const before = [...text.slice(0, caret)].filter(
    character => !isGap(character)
  ).length;
  const grouped = kept
    .join("")
    .toUpperCase()
    .match(/.{1,4}/g)
    ?.join("-");
  // Each full group before the caret adds its dash, except a group the caret
  // ends, whose dash is still to come.
  const dashes = Math.max(0, Math.ceil(before / 4) - 1);
  return { text: grouped ?? "", caret: before + dashes };
}

/**
 * Groups `input`'s code as the user types or pastes it ({@link
 * groupCodeEntry}). Backspace or Delete against a dash removes the character
 * beyond it, since the dash would only come back.
 *
 * @param {HTMLInputElement} input
 */
export function groupCodeField(input) {
  input.addEventListener("beforeinput", event => {
    const { selectionStart: at, selectionEnd: end, value } = input;
    if (at !== end) {
      return;
    }
    let gap = -1;
    if (event.inputType === "deleteContentBackward" && value[at - 1] === "-") {
      gap = at - 2;
    } else if (
      event.inputType === "deleteContentForward" &&
      value[at] === "-"
    ) {
      gap = at + 1;
    }
    if (gap < 0 || gap >= value.length) {
      return;
    }
    event.preventDefault();
    const next = groupCodeEntry(
      value.slice(0, gap) + value.slice(gap + 1),
      Math.min(at, gap)
    );
    input.value = next.text;
    input.setSelectionRange(next.caret, next.caret);
    input.dispatchEvent(
      new input.documentGlobal.Event("input", { bubbles: true })
    );
  });
  input.addEventListener("input", () => {
    const next = groupCodeEntry(input.value, input.selectionStart ?? 0);
    if (next.text !== input.value) {
      input.value = next.text;
      input.setSelectionRange(next.caret, next.caret);
    }
  });
}

/** A 32-byte sync key in the backup's 5-bit characters, rounded up. */
export const BACKUP_LENGTH = 52;

/**
 * A sync key as its backup shows it: the pairing alphabet, so nothing in it
 * can be mistaken for anything else, in groups of four (key-storage spec,
 * "Backup and recovery").
 *
 * @param {Uint8Array} bytes 32 bytes.
 * @returns {string} 52 characters in 13 groups.
 */
export function backupCode(bytes) {
  let bits = 0;
  let value = 0;
  let out = "";
  for (const byte of bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out += BACKUP_ALPHABET[(value >> (bits - 5)) & 31];
      bits -= 5;
    }
    value &= (1 << bits) - 1;
  }
  if (bits) {
    out += BACKUP_ALPHABET[(value << (5 - bits)) & 31];
  }
  return out.match(/.{1,4}/g).join("-");
}

/**
 * The sync key a typed backup holds, or null if it cannot be one. Forgiving
 * of case, spaces and dashes, as `normalizeCode` is.
 *
 * @param {string} text
 * @returns {Uint8Array|null} 32 bytes.
 */
export function fromBackupCode(text) {
  const bare = String(text ?? "")
    .replace(/[\s-]+/g, "")
    .toUpperCase();
  if (bare.length !== BACKUP_LENGTH) {
    return null;
  }
  const bytes = [];
  let bits = 0;
  let value = 0;
  for (const character of bare) {
    const digit = BACKUP_ALPHABET.indexOf(character);
    if (digit < 0) {
      return null;
    }
    value = (value << 5) | digit;
    bits += 5;
    if (bits >= 8) {
      bytes.push((value >> (bits - 8)) & 255);
      bits -= 8;
      value &= (1 << bits) - 1;
    }
  }
  // The last character carries four bits past the key, which are zero in a
  // code `backupCode` wrote.
  if (bytes.length !== 32 || value !== 0) {
    return null;
  }
  return Uint8Array.from(bytes);
}

/**
 * What Sval says when the sync folder holds more than one step reads. The
 * settings page and the folder picker say it in the same words.
 */
export const SYNC_FILES_TOO_LARGE =
  "The files in your sync folder are too large to sync.";

/**
 * What Sval says about syncing with no shared folder chosen: it keeps the
 * user's workspaces in the profile and writes them nowhere else. The settings
 * page says it.
 */
export const ON_THIS_DEVICE_ONLY = "On this device only";

/**
 * How a last-synced time reads, or how its absence does.
 *
 * Spec §6.4 and §12 require this indicator in v1 regardless of provider
 * latency, so "never" is a state it has to be able to say.
 *
 * @param {number|null} lastSynced Milliseconds since the epoch, or null.
 * @param {number} now Milliseconds since the epoch. Passed in because nothing
 *   in this module reads a clock.
 * @returns {string}
 */
export function lastSyncedText(lastSynced, now) {
  if (lastSynced === null) {
    return "Not synced yet";
  }
  return `Synced ${syncedAgo(lastSynced, now)}`;
}

/**
 * How long ago a sync was, as a phrase that follows "Synced" or "Last
 * synced". Relative, because the time is kept across a restart, and a time of
 * day from another day reads as today's.
 *
 * @param {number} lastSynced Milliseconds since the epoch.
 * @param {number} now Milliseconds since the epoch.
 * @returns {string} `"just now"`, `"5 minutes ago"` and so on.
 */
function syncedAgo(lastSynced, now) {
  const seconds = Math.max(0, Math.round((now - lastSynced) / 1000));
  if (seconds < 60) {
    return "just now";
  }
  const minutes = Math.round(seconds / 60);
  if (minutes < 60) {
    return `${minutes} minute${minutes === 1 ? "" : "s"} ago`;
  }
  const hours = Math.round(minutes / 60);
  if (hours < 24) {
    return `${hours} hour${hours === 1 ? "" : "s"} ago`;
  }
  const days = Math.round(hours / 24);
  return `${days} day${days === 1 ? "" : "s"} ago`;
}

/**
 * The last sync time as a label, or null when this device has never synced
 * with the folder.
 *
 * @param {number|null} lastSynced Milliseconds since the epoch, or null.
 * @param {number} now Milliseconds since the epoch.
 * @returns {string|null}
 */
export function lastSyncedLabel(lastSynced, now) {
  return lastSynced === null
    ? null
    : `Last synced ${syncedAgo(lastSynced, now)}`;
}

/**
 * Cloud folders macOS's File Provider mounts under `~/Library/CloudStorage`,
 * by the prefix of the mount's name, and the name each service goes by.
 */
const CLOUD_STORAGE_NAMES = [
  ["Dropbox", "Dropbox"],
  ["OneDrive", "OneDrive"],
  ["GoogleDrive", "Google Drive"],
  ["Box", "Box"],
];

/**
 * A short name for the sync folder that a person recognises: the service and
 * the folder's own name for the cloud folders people sync through ("iCloud
 * Drive › Sval"), the folder's own name otherwise. The full path is shown
 * beside it, so this only has to be recognisable.
 *
 * @param {string} path An absolute path, with either separator.
 * @returns {string}
 */
export function friendlyFolderName(path) {
  if (isRemoteRoot(path)) {
    return remoteFolderName(path);
  }
  const parts = String(path)
    .split(/[\\/]+/)
    .filter(Boolean);
  if (!parts.length) {
    return String(path);
  }
  const cloud = cloudFolder(parts);
  if (cloud) {
    return cloud.rest.length
      ? `${cloud.service} › ${cloud.rest.at(-1)}`
      : cloud.service;
  }
  return parts.at(-1);
}

/**
 * The cloud service that syncs `path`, by the name it goes by, or null for a
 * folder no service Sval recognises keeps, such as a network share or a
 * drive.
 *
 * @param {string} path An absolute path, with either separator.
 * @returns {string|null}
 */
export function cloudServiceOf(path) {
  const parts = String(path)
    .split(/[\\/]+/)
    .filter(Boolean);
  return cloudFolder(parts)?.service ?? null;
}

/**
 * @param {string[]} parts A path's components.
 * @returns {?{service: string, rest: string[]}} the service and the
 *   components below its root.
 */
function cloudFolder(parts) {
  const icloud = parts.indexOf("com~apple~CloudDocs");
  if (icloud > 0 && parts[icloud - 1] === "Mobile Documents") {
    return { service: "iCloud Drive", rest: parts.slice(icloud + 1) };
  }
  const storage = parts.indexOf("CloudStorage");
  if (storage > 0 && parts[storage - 1] === "Library" && parts[storage + 1]) {
    const mount = parts[storage + 1];
    const known = CLOUD_STORAGE_NAMES.find(([prefix]) =>
      mount.startsWith(prefix)
    );
    if (known) {
      return { service: known[1], rest: parts.slice(storage + 2) };
    }
  }
  const home = parts.findIndex(
    part => part === "Dropbox" || /^OneDrive( - .+)?$/.test(part)
  );
  if (home >= 0 && home < parts.length - 1) {
    const service = parts[home] === "Dropbox" ? "Dropbox" : "OneDrive";
    return { service, rest: parts.slice(home + 1) };
  }
  return null;
}

/**
 * How long a folder that is there must go unreached before the footer's
 * indicator says so (spec §3): thirty minutes. A cloud folder's client
 * refuses or stalls a read for minutes at a time in ordinary use, and every
 * change waits safely on this device meanwhile, so a shorter outage is
 * nothing the user needs to act on.
 */
export const FOLDER_NOTICE_AFTER_MS = 30 * 60 * 1000;

/**
 * How long devices' clocks set ahead must keep costing this device changes
 * before the indicator says so: thirty minutes, as for an unreached folder.
 * A clock that is corrected stops the cost within minutes.
 */
export const CLOCK_HARM_NOTICE_AFTER_MS = 30 * 60 * 1000;

/**
 * The helper's reasons for a chosen path that is not a folder at all
 * (`SvalSharedFolder`'s reasons), apart from a folder without Sval's files.
 */
const FOLDER_MISSING_CAUSES = new Set(["missing", "not-a-directory"]);

/**
 * Whether the indicator shows what the folder last answered. A folder that
 * is not there shows at once: a retry finds the same until someone connects
 * the drive or chooses the folder again. A pass someone waited on shows its
 * answer at once too, because they asked. Any other answer shows once the
 * folder has gone unreached for {@link FOLDER_NOTICE_AFTER_MS}.
 *
 * @param {object} folder As `syncIndicator`'s `folder`.
 * @param {string|null} folder.problem
 * @param {number|null} [folder.since] When the first step in a row that did
 *   not reach it ran, in milliseconds since the epoch.
 * @param {boolean} [folder.asked] A pass someone waited on did not reach it.
 * @param {number} now Milliseconds since the epoch.
 * @returns {boolean}
 */
export function showsFolderNotice(
  { problem, since = null, asked = false },
  now
) {
  if (problem === null || since === null) {
    return false;
  }
  return asked || problem === "gone" || now - since >= FOLDER_NOTICE_AFTER_MS;
}

/**
 * How long a folder that has never synced may run past the time a step has
 * before that counts as not reaching it. A first sync writes every file
 * there is, and each step goes on from what the last one wrote.
 */
const FIRST_SYNC_PATIENCE_MS = 5 * 60 * 1000;

/** The causes of a step that ran out of time (`SvalSharedFolder`). */
const OUT_OF_TIME = new Set(["timeout", "busy"]);

/**
 * Whether the folder's first sync is still under way: nothing has synced
 * yet, and its steps have run out of time without the folder failing.
 *
 * @param {object} state As `syncIndicator`'s.
 * @param {object} state.folder
 * @param {number|null} state.lastSynced
 * @param {number} state.now Milliseconds since the epoch.
 * @returns {boolean}
 */
export function isFirstSyncGoing({ folder, lastSynced, now }) {
  return (
    lastSynced === null &&
    folder?.problem === "offline" &&
    OUT_OF_TIME.has(folder.cause) &&
    (folder.since ?? null) !== null &&
    now - folder.since < FIRST_SYNC_PATIENCE_MS
  );
}

/**
 * Whether a step someone is watching wait on the folder, as Add a device's
 * look for a code, says the folder is away. A folder that is not there shows
 * at once; any other answer shows at the second look in a row, since one
 * failed look is a blip the next look a few seconds on clears.
 *
 * @param {object} wait
 * @param {string|null} wait.problem As `folderProblem` names it.
 * @param {number} [wait.failures] Looks in a row that did not reach it.
 * @returns {boolean}
 */
export function showsWaitNotice({ problem, failures = 0 }) {
  if (problem === null || failures < 1) {
    return false;
  }
  return problem === "gone" || failures >= 2;
}

/**
 * Whether the indicator says devices' clocks set ahead are costing this
 * device changes: they have done so for {@link CLOCK_HARM_NOTICE_AFTER_MS}
 * without a gap that long between two costs.
 *
 * @param {{ first: number, last: number }|null} harm When the cost was
 *   first and last seen, as `SvalSyncState.clockHarm` holds it.
 * @param {number} now Milliseconds since the epoch.
 * @returns {boolean}
 */
export function showsClockHarm(harm, now) {
  return (
    !!harm &&
    now - harm.last < CLOCK_HARM_NOTICE_AFTER_MS &&
    harm.last - harm.first >= CLOCK_HARM_NOTICE_AFTER_MS
  );
}

/**
 * How many passes in a row must fail to save this device's own copy before
 * the critical dialog says so (messages spec §4). One failure is a blip that
 * the next pass may clear, and a second is a fault.
 */
export const SAVE_FAILURES_SHOWN = 2;

/**
 * Whether saves have failed often enough for the critical dialog to say so.
 *
 * @param {number} failures Passes in a row that failed to save.
 * @returns {boolean}
 */
export function saveFailureDue(failures) {
  return failures >= SAVE_FAILURES_SHOWN;
}

/** Below this many free bytes, an unreadable profile file means a full disk. */
const DISK_FULL_BELOW_BYTES = 1048576;

/**
 * Why this device's own copy could not be saved, from the name of the error
 * the failed pass carried (`SvalError.code`, a `DOMException` name).
 *
 * @param {string|null} code The failed pass's error code.
 * @param {number} freeBytes Free space on the profile's volume.
 * @returns {"disk-full"|"denied"|"disk"|null} Null when the name says nothing
 *   about the local disk.
 */
export function localCause(code, freeBytes) {
  if (code === "NotAllowedError") {
    return "denied";
  }
  if (code === "NotReadableError") {
    return freeBytes < DISK_FULL_BELOW_BYTES ? "disk-full" : "disk";
  }
  return null;
}

/** The panel's sentence for each {@link localCause}. */
export const LOCAL_CAUSE_TEXT = {
  "disk-full": "Your disk is full.",
  denied: "Sval doesn't have permission to save to its profile.",
  disk: "There's a problem with your disk.",
};

/**
 * What the words call this computer on each platform, so a sentence names
 * the computer the user holds.
 *
 * @param {string} platform `AppConstants.platform`.
 * @returns {string} `"Mac"`, `"PC"` or `"computer"`.
 */
export function computerNoun(platform) {
  return { macosx: "Mac", win: "PC" }[platform] ?? "computer";
}

/**
 * @param {string} text
 * @returns {string} `text` with its first letter upper case, for a phrase
 *   that starts a sentence.
 */
function capitalized(text) {
  return text[0].toUpperCase() + text.slice(1);
}

/**
 * The label of the button that reads the sync key from the key store again,
 * on a result line. Windows offers no access to allow, so there it tries
 * again.
 *
 * @param {string} platform `AppConstants.platform`.
 * @returns {string}
 */
function keyStoreRetryLabel(platform) {
  return platform === "win" ? "Try Again" : "Allow Access";
}

/** Spec §3: the window kinds whose tabs are never saved or synced. */
const UNSAVED_WINDOW_DETAIL = {
  private: "Tabs in private windows aren't saved or synced.",
  automated: "Tabs in automated windows aren't saved or synced.",
};

/**
 * Settings' title and step for devices whose clocks set ahead cost this
 * device changes.
 *
 * @param {Array<string|null>} names As `syncIndicator`'s `harmedByClock`.
 * @returns {{ title: string, detail: string }}
 */
function clockHarmText(names) {
  if (names.length === 1 && names[0]) {
    return {
      title: `${names[0]}'s clock is ahead`,
      detail: `On ${names[0]}, set the correct time.`,
    };
  }
  return {
    title: "Check your devices' clocks",
    detail:
      "On each of your devices, check that the clock shows the correct time.",
  };
}

/**
 * Which devices this one can't sync with because they write a schema newer
 * than this build reads (spec §5.5), and what fixes it.
 *
 * @param {Array<string|null>} names As `syncIndicator`'s `newerSchema`.
 * @param {string} platform `AppConstants.platform`.
 * @returns {string}
 */
function newerSchemaDetail(names, platform) {
  const mine = `this ${computerNoun(platform)}`;
  const fix = `Update Sval on ${mine}.`;
  if (names.length === 1 && names[0]) {
    return `${names[0]} is running a newer version of Sval, so ${mine} can't sync with ${names[0]}. ${fix}`;
  }
  const many = names.length > 1 && names.every(Boolean);
  const who = many
    ? new Intl.ListFormat("en-US", { type: "conjunction" }).format(names)
    : "Another device";
  return `${who} ${many ? "are" : "is"} running a newer version of Sval, so ${mine} can't sync with the newer version. ${fix}`;
}

/**
 * @param {string} state
 * @param {string} severity
 * @param {string} icon
 * @param {string} title What Settings › Sync heads the state with.
 * @param {string} tooltip
 * @param {string} [detail] Settings' sentence under the title, where the
 *   page takes it from here.
 * @returns {object}
 */
function indicator(state, severity, icon, title, tooltip, detail = "") {
  return { state, severity, icon, title, tooltip, detail };
}

/**
 * The one name of the act that takes a sync key from another device's code,
 * on the footer and in Settings alike.
 */
const ENTER_CODE = "Enter code…";

/** A device with a sync folder and no sync key yet. */
const JOINING_TITLE = "Waiting for the sync key";

/**
 * What a device whose title is "Another device is using" the folder does
 * about it.
 *
 * @param {string} computer `this Mac`, as {@link computerNoun} names it.
 * @returns {string}
 */
function unpairedDetail(computer) {
  return (
    "The other device has a different sync key. On the other device, go " +
    "to Settings › Sync and devices › Add a device. Then enter the code on " +
    `${computer}.`
  );
}

/**
 * The footer's label for each state that needs the user, by the state's
 * name. The footer has room for a few words: the label names the kind of
 * problem, and Settings › Sync, which the indicator's click opens, says the
 * rest and holds the fix.
 */
const FOOTER_LABELS = {
  "key-sealed": "Sync stopped",
  "key-gone": "Sync stopped",
  joining: "Sync stopped",
  "key-unreadable": "Sync stopped",
  "newer-schema": "Sync stopped",
  "too-large": "Sync stopped",
  "folder-missing": "Can't reach sync folder",
  "folder-gone": "Can't reach sync folder",
  "folder-denied": "Can't reach sync folder",
  "folder-sign-in": "Can't reach sync folder",
  offline: "Can't reach sync folder",
  "offline-never-synced": "Can't reach sync folder",
  "helper-failed": "Can't reach sync folder",
  "unpaired-device": "Check your devices",
  "clock-harm": "Check your devices",
};

/** The footer's button that puts away another key's Workspaces. */
const DISMISS_OTHERS = Object.freeze({
  label: "✕",
  command: "dismissOtherWorkspaces",
});

/**
 * The helper's reasons for a step that never asked the folder anything:
 * the helper failed, or its turn never came.
 */
const HELPER_CAUSES = new Set(["helper-failed", "busy"]);

/**
 * The footer's one sync indicator (spec §3), or null when the footer row is
 * absent. The rules run in order and the first that holds wins, which is spec
 * §3's severity order: critical, error, warning, offline, syncing, synced.
 * A private or automated window ranks just under critical, because nothing in
 * it syncs.
 *
 * A state the user acts on shows a short `label` naming its kind, and the
 * indicator itself is its way to the fix: its click opens Settings › Sync,
 * whose words for the state are `title` and `detail`, or reopens the dialog
 * when `severity` is `"critical"`. `dismissible` marks the last action as
 * the one that dismisses the state.
 *
 * @param {object} state
 * @param {"normal"|"private"|"automated"} state.window
 * @param {boolean} state.sharing A sync folder is chosen.
 * @param {boolean} state.firstPassDone
 * @param {{ problem: string|null, cause?: string|null, since?: number|null,
 *   asked?: boolean }} state.folder What the folder last answered, as
 *   `SvalSyncState` holds it: the reason from `folderProblem`, the helper's
 *   own reason, when the steps that did not reach the folder began, and
 *   whether a pass someone waited on did not reach it.
 * @param {number|null} state.lastSynced
 * @param {string|null} state.keyState One of `SvalIdentity.SYNC_KEY_STATES`,
 *   compared by value: the sync worker loads this module, and
 *   `SvalIdentity`'s lazy getters cannot load there.
 * @param {boolean} [state.keySealed] The key store refused the last sync
 *   key saved, as `SvalSyncState.keySealed`.
 * @param {string} state.platform `AppConstants.platform`.
 * @param {boolean} state.unpairedDevice And not dismissed.
 * @param {string|null} [state.folderName] The sync folder's name, as
 *   {@link friendlyFolderName} gives it.
 * @param {Array<string|null>} [state.newerSchema] The names of the other
 *   devices whose files this build skipped as too new, one entry each, null
 *   for one whose name has not arrived.
 * @param {boolean} [state.newerSchemaOwn] This device's own stored file is
 *   too new for this build.
 * @param {Array<string|null>} [state.harmedByClock] The names of the
 *   devices whose clocks set ahead have cost this device changes for long
 *   enough to say so ({@link showsClockHarm}), one entry each, null for one
 *   whose name has not arrived.
 * @param {boolean} [state.hasReading] Whether this device has a time
 *   reading. Without one, its own clock may be the wrong one, so no device
 *   is blamed.
 * @param {{ title: string }|null} state.critical
 * @param {number} state.now Milliseconds since the epoch.
 * @returns {object|null} `{ state, severity, icon, label, title, tooltip,
 *   detail, actions, dismissible }`, where `state` names the rule that held.
 */
export function syncIndicator(state) {
  const shown = decideIndicator(state);
  if (!shown) {
    return null;
  }
  const label = FOOTER_LABELS[shown.state];
  if (!label) {
    return {
      ...shown,
      label: shown.state === "critical" ? shown.title : "",
      actions: [],
      dismissible: false,
    };
  }
  const dismissible = shown.state === "unpaired-device";
  return {
    ...shown,
    label,
    tooltip: label,
    actions: dismissible ? [DISMISS_OTHERS] : [],
    dismissible,
  };
}

/**
 * {@link syncIndicator}'s state, with Settings' words for it.
 *
 * @param {object} input As {@link syncIndicator} takes.
 * @returns {object|null}
 */
function decideIndicator(input) {
  const {
    window: windowKind,
    sharing,
    firstPassDone,
    folder,
    lastSynced,
    keyState,
    keySealed = false,
    platform,
    unpairedDevice,
    folderName = null,
    newerSchema = [],
    newerSchemaOwn = false,
    harmedByClock = [],
    hasReading = true,
    critical,
    now,
  } = input;
  if (critical) {
    return indicator(
      "critical",
      "critical",
      "moon-error",
      critical.title,
      critical.title
    );
  }
  if (windowKind !== "normal") {
    return indicator(
      `${windowKind}-window`,
      "off",
      "moon-off",
      "",
      UNSAVED_WINDOW_DETAIL[windowKind]
    );
  }
  if (!sharing) {
    return null;
  }

  const problem = folder?.problem ?? null;
  const waited = showsFolderNotice({ ...folder, problem }, now);
  // The folder's own name, as Settings › Sync names it.
  const named = folderName ?? "the sync folder";
  const computer = `this ${computerNoun(platform)}`;
  const shown = (state, severity, title, detail) =>
    indicator(state, severity, `moon-${severity}`, title, title, detail);

  if ((keyState === "missing" || keyState === "different") && keySealed) {
    return shown("key-sealed", "error", "Sync is off");
  }
  if (keyState === "missing" || keyState === "different") {
    return shown("key-gone", "error", "Sync is off");
  }
  // A folder chosen to join other devices with, by first run's join step or
  // as an occupied folder in Settings, and no key yet. No shared step runs,
  // so no pass can say anything about the folder.
  if (keyState === "none") {
    return shown("joining", "warning", JOINING_TITLE);
  }
  if (problem === "too-large") {
    return shown("too-large", "error", "Sync stopped");
  }
  if (problem === "gone" && waited) {
    // A path that is not there, as a drive unplugged or a folder moved
    // leaves, apart from a folder that is there without Sval's files: only
    // the second can be set up again.
    const missing = FOLDER_MISSING_CAUSES.has(folder?.cause);
    return shown(
      missing ? "folder-missing" : "folder-gone",
      "warning",
      missing ? `Can't find ${named}` : `Sval's files are missing from ${named}`
    );
  }
  if (problem === "denied") {
    return shown("folder-denied", "warning", "Can't access sync folder");
  }
  if (problem === "sign-in") {
    return shown("folder-sign-in", "warning", "Can't sign in to sync folder");
  }
  if (unpairedDevice) {
    return shown(
      "unpaired-device",
      "warning",
      "Another device is using the sync folder",
      unpairedDetail(computer)
    );
  }
  if (newerSchema.length || newerSchemaOwn) {
    return shown(
      "newer-schema",
      "warning",
      newerSchema.length
        ? "Can't sync with another device"
        : `Can't sync ${computer}`,
      newerSchema.length
        ? newerSchemaDetail(newerSchema, platform)
        : `A newer Sval saved the Workspaces on ${computer}. Update Sval on ` +
            `${computer} to keep syncing.`
    );
  }
  if (hasReading && harmedByClock.length) {
    const { title, detail } = clockHarmText(harmedByClock);
    return shown("clock-harm", "warning", title, detail);
  }
  if (keyState === "unreadable") {
    return shown("key-unreadable", "warning", "Sync needs access");
  }
  if (isFirstSyncGoing(input)) {
    return indicator("syncing", "syncing", "moon-syncing", "", "Syncing…");
  }
  if (problem === "offline" && waited) {
    let state = lastSynced === null ? "offline-never-synced" : "offline";
    let title = `Can't reach ${named}`;
    if (HELPER_CAUSES.has(folder?.cause)) {
      state = "helper-failed";
      title = "Sval's sync helper isn't responding";
    }
    return indicator(state, "offline", "moon-offline", title, title);
  }
  if (!firstPassDone) {
    return indicator("syncing", "syncing", "moon-syncing", "", "Syncing…");
  }
  const text = lastSyncedText(lastSynced, now);
  return indicator("synced", "synced", "moon", "", text);
}

/** Settings' title for the key store's state, on each platform. */
const KEY_ACCESS_TITLE = {
  macosx: "Sync needs Keychain access",
  win: "Sync needs Credential Manager access",
  linux: "Sync needs the keyring",
};

/** Settings' detail under {@link KEY_ACCESS_TITLE}, which says the rest. */
const KEY_ACCESS_STEP = {
  macosx: "Choose Always Allow when macOS asks.",
  win: "Try again, or restart this PC.",
  linux: "Unlock the keyring when asked.",
};

/**
 * Settings › Sync and devices as one state: what its Sync card says, which
 * of its controls show, and what each does (messages spec §3). Everything the
 * page draws about sync comes from here, so no two parts of it can disagree.
 *
 * **The footer's answer is the page's.** `syncIndicator` decides which state
 * holds, with its order and its waits, and this names the page's words and
 * controls for it. The window kind is the profile's normal one: the page
 * describes the profile's sync, whichever window's panel it reads.
 *
 * @param {object} input
 * @param {object|null} input.indicator `SvalPanel.indicatorState()`, or null
 *   when no window of the profile runs Sval.
 * @param {boolean} input.privateOnly Every window is private.
 * @param {string|null} input.sharedRoot `SvalPanel.sharedRootSetting()`.
 * @param {boolean} input.backupSaved The sync key's backup has been saved.
 * @param {boolean} input.keyInProfile The key store is the profile's file.
 * @param {string|null} input.working The folder being chosen, while it is.
 * @param {boolean} input.pairing A code is shown, or one is being looked for.
 * @param {string|null} input.outcome How a Sync now pressed on the page is
 *   going: `"syncing"` while it runs, else null.
 * @returns {object} `{ state, tone, icon, title, detail, location, choices,
 *   reveal, change, stop, locked, primary, secondary, backupNote,
 *   addDevice, advanced, keyringNote, working, scope }`, where `scope` names
 *   the states a result line stays beside. `icon` is the footer's
 *   indicator icon for the state, `moon-off` where the footer shows none.
 *   `location` is `{ via, name,
 *   place }` or null; `stop` is `{ label, title, body }` for the button and
 *   dialog that stop syncing, or null; `primary` is `{ label, command }` or
 *   null, and `secondary` a list of them; `working` is the line said while a
 *   folder is chosen, or null; `locked` holds every control that changes the
 *   folder.
 */
export function syncPage(input) {
  const page = pageFor(input);
  // A line under the card answers an act in the state it found. A first pass
  // that ends moves a healthy folder from syncing to synced, which says
  // nothing new about that act, so the two share a scope.
  page.scope =
    page.state === "syncing" || page.state === "synced"
      ? "healthy"
      : page.state;
  return page;
}

/**
 * {@link syncPage}'s answer, but its `scope`.
 *
 * @param {object} input As {@link syncPage} takes.
 * @returns {object}
 */
function pageFor(input) {
  const {
    indicator: state,
    privateOnly,
    sharedRoot,
    backupSaved,
    keyInProfile,
    working = null,
    pairing = false,
    outcome = null,
  } = input;
  const page = {
    state: "",
    tone: "local",
    icon: "moon-off",
    title: "",
    detail: "",
    location: null,
    choices: false,
    reveal: false,
    change: false,
    stop: null,
    locked: working !== null || pairing,
    primary: null,
    secondary: [],
    backupNote: false,
    addDevice: false,
    advanced: false,
    keyringNote: false,
    working: null,
  };
  if (privateOnly) {
    return {
      ...page,
      state: "private-only",
      title:
        "You can't change sync settings while every open window is private",
      locked: true,
    };
  }
  if (!state) {
    return {
      ...page,
      state: "not-ready",
      title: "Sync settings appear once Sval has opened a window",
    };
  }
  if (working !== null) {
    page.working = `Setting up sync with ${friendlyFolderName(working)}…`;
  }
  const computer = `this ${computerNoun(state.platform)}`;
  const shown = syncIndicator({
    ...state,
    window: "normal",
    folderName: sharedRoot ? friendlyFolderName(sharedRoot) : null,
  });
  if (shown?.state === "critical") {
    return {
      ...page,
      state: "critical",
      tone: "problem",
      icon: shown.icon,
      title: shown.title,
      primary: { label: "Show details", command: "showCritical" },
    };
  }
  if (!sharedRoot || !shown) {
    return {
      ...page,
      state: "no-folder",
      title: "Sync is off",
      detail:
        `Your Workspaces are on ${computer} only. To sync, choose a folder ` +
        "every device can reach.",
      choices: true,
    };
  }

  let via = "folder";
  const cloud = parseCloudRoot(sharedRoot);
  if (cloud) {
    via = cloud.service;
  } else if (isRemoteRoot(sharedRoot)) {
    via = "smb";
  }
  const name = friendlyFolderName(sharedRoot);
  const keyPresent = state.keyState === "present";
  Object.assign(page, {
    state: shown.state,
    icon: shown.icon,
    location: {
      via,
      name,
      place: via === "folder" ? sharedRoot : remoteFolderPlace(sharedRoot),
    },
    reveal: via === "folder",
    change: true,
    stop: {
      label: "Stop syncing",
      title: `Stop syncing with ${name}?`,
      body:
        `Your Workspaces stay on ${computer}. ${capitalized(computer)} ` +
        "stops syncing until you choose a sync folder again." +
        (via === "smb"
          ? " Sval also forgets the sign-in for the SMB server."
          : "") +
        (cloud ? ` Sval also forgets the ${cloud.name} sign-in.` : ""),
    },
    backupNote: keyPresent && !backupSaved,
    addDevice: keyPresent,
    advanced: keyPresent,
    keyringNote: keyPresent && keyInProfile,
  });
  const act = (label, command) => ({ label, command });
  const syncNow = act("Sync now", "syncNow");
  const enterCode = act(ENTER_CODE, "enterCode");
  const restore = act("Restore from a backup…", "restore");
  const chooseAnother = act("Choose another folder…", "changeLocation");
  const Computer = capitalized(computer);
  // The sentence that opens a problem's detail, or "" before a first sync.
  const synced = lastSyncedLabel(state.lastSynced, state.now);
  const lastSyncedSentence = synced ? `${synced}. ` : "";

  switch (shown.state) {
    case "syncing":
      Object.assign(page, { tone: "syncing", title: "Syncing…" });
      break;
    case "synced":
      Object.assign(page, {
        tone: state.lastSynced === null ? "waiting" : "synced",
        title: shown.tooltip,
        primary: syncNow,
      });
      break;
    case "offline":
    case "offline-never-synced": {
      const stay = `Your Workspaces stay on ${computer}.`;
      Object.assign(page, {
        tone: "waiting",
        title: shown.title,
        detail:
          shown.state === "offline"
            ? `${lastSyncedSentence}${stay} ` +
              `Sval syncs again once ${name} is reachable.`
            : `${stay} Sval syncs once ${name} is reachable.`,
        reveal: false,
        primary: act("Try again", "syncNow"),
      });
      break;
    }
    case "helper-failed":
      Object.assign(page, {
        tone: "waiting",
        title: shown.title,
        detail:
          `${lastSyncedSentence}Your Workspaces stay on ${computer} while ` +
          "Sval keeps trying.",
        reveal: false,
        primary: act("Try again", "syncNow"),
      });
      break;
    case "folder-missing":
      Object.assign(page, {
        tone: "problem",
        title: shown.title,
        detail:
          lastSyncedSentence +
          `Connect the drive that holds ${name}, or select Change… to ` +
          `choose ${name} in the new place.`,
        reveal: false,
        primary: syncNow,
      });
      break;
    case "folder-gone":
      Object.assign(page, {
        tone: "problem",
        title: shown.title,
        detail:
          `${lastSyncedSentence}If you moved ${name}, choose the folder in ` +
          `the new place. Otherwise, set up ${name} again.`,
        reveal: false,
        change: false,
        primary: act("Choose folder…", "chooseInUse"),
        secondary: [act("Set up folder again", "useFolderAgain"), syncNow],
      });
      break;
    case "folder-denied":
      Object.assign(page, {
        tone: "problem",
        title: `Sval can't open ${name}`,
        detail: `Sval needs permission to read and write ${name}.`,
        change: false,
        primary: chooseAnother,
      });
      break;
    case "folder-sign-in":
      Object.assign(
        page,
        { tone: "problem", change: false },
        cloud
          ? {
              title: `Sign in to ${cloud.name} again`,
              detail:
                `${cloud.name} stopped accepting Sval's sign-in. ` +
                `${Computer} can't sync until you sign in to ${cloud.name} ` +
                "again.",
              primary: act(`Sign in to ${cloud.name}…`, `choose:${via}`),
            }
          : {
              title: "The SMB server didn't accept the sign-in",
              detail: "Check the username and password for the SMB server.",
              primary: act("Edit connection…", "chooseSmb"),
            }
      );
      break;
    case "too-large":
      Object.assign(page, {
        tone: "problem",
        title: "Sync stopped",
        detail:
          `The files in ${name} are too large to sync. Choose a different ` +
          "folder.",
        change: false,
        primary: chooseAnother,
      });
      break;
    case "key-gone":
      Object.assign(page, {
        tone: "problem",
        title: `Sync is off on ${computer}`,
        detail:
          `${Computer} has no sync key for the Workspaces in ${name}. ` +
          `Your Workspaces are safe on ${computer}.`,
        change: false,
        primary: enterCode,
        secondary: [
          restore,
          act("Start over with a new sync key…", "startOver"),
        ],
      });
      break;
    case "key-sealed":
      Object.assign(page, {
        tone: "problem",
        title: `Sval can't unlock the saved sync key on ${computer}`,
        detail:
          `The ${KEY_STORE_ITEM[state.platform] ?? KEY_STORE_ITEM.linux} ` +
          `item that opens what Sval saved on ${computer} is missing or ` +
          `belongs to another copy of Sval, so sync is off on ${computer}.`,
        change: false,
      });
      break;
    case "key-unreadable": {
      const platform =
        state.platform in KEY_ACCESS_TITLE ? state.platform : "linux";
      Object.assign(page, {
        tone: "problem",
        title: KEY_ACCESS_TITLE[platform],
        detail: KEY_ACCESS_STEP[platform],
        change: false,
        primary: act("Try again", "retryKey"),
      });
      break;
    }
    case "joining":
      Object.assign(page, {
        tone: "waiting",
        title: JOINING_TITLE,
        detail: `${Computer} needs the sync key for ${name}.`,
        primary: enterCode,
        secondary: [restore],
      });
      break;
    case "unpaired-device":
      Object.assign(page, {
        tone: "problem",
        title: `Another device is using ${name}`,
        detail: unpairedDetail(computer),
        primary: enterCode,
        secondary: [act("Dismiss", "dismissOthers")],
      });
      break;
    case "newer-schema":
      Object.assign(page, {
        tone: "problem",
        title: shown.title,
        detail: shown.detail,
        primary: act("Check for updates…", "checkForUpdate"),
        secondary: [syncNow],
      });
      break;
    case "clock-harm":
      Object.assign(page, {
        tone: "problem",
        title: shown.title,
        detail: shown.detail,
        primary: syncNow,
      });
      break;
  }
  // A pass asked for here runs: the state it will answer is not known yet.
  if (outcome === "syncing") {
    if (page.primary?.command === "syncNow") {
      Object.assign(page, {
        tone: "syncing",
        icon: "moon-syncing",
        title: "Syncing…",
        detail: "",
      });
    }
    const running = action =>
      action.command === "syncNow"
        ? { ...action, disabled: true, busy: true }
        : action;
    page.primary = page.primary && running(page.primary);
    page.secondary = page.secondary.map(running);
  }
  return page;
}
