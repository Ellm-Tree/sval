/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's groups as the extensions API's tab groups see them: `tabGroups`,
 * `tabs.group`, `tabs.ungroup` and a tab's `groupId` (extension
 * compatibility spec §9). A window's groups are every group in the
 * Workspace it shows, nested ones included, and a tab's group is the
 * innermost group that holds it. An extension's change to a group is an
 * edit of the Workspace tree, the same batch the panel writes for it
 * (`SvalPanelModel`), so it syncs like the user's own.
 *
 * An extension's colour for a group is the exception: it is drawn over
 * the group's own on this device and never written into the tree
 * (`SvalExtensionGroupColors`).
 *
 * The API's events report what changed between the window's view as last
 * reported and its view now, for a change from any source: the tree read
 * anew (`SvalTreeSnapshot.onTree`), the window showing another Workspace,
 * a fold (`COLLAPSE_TOPIC`) or an extension's colour
 * (`GROUP_COLORS_TOPIC`).
 */

import { ExtensionUtils } from "resource://gre/modules/ExtensionUtils.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import {
  colorOf,
  nearestPreset,
} from "moz-src:///browser/components/sval/SvalColor.sys.mjs";
import {
  GROUP_COLORS_TOPIC,
  SvalExtensionGroupColors,
} from "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs";
import { COLLAPSE_TOPIC } from "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  groupSelectionTarget,
  moveIntoTargets,
  moveOps,
  newGroupOps,
  outermostIds,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  GROUP,
  SPLIT,
  TAB,
  WORKSPACE,
  appearanceOf,
  childrenByParent,
  descendantIds,
  isWithin,
  workspaceOfNode,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import {
  latestNodes,
  onTree,
} from "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalExtensionWorkspaces:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  WORKSPACE_SHOWN_TOPIC:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
});

const { ExtensionError } = ExtensionUtils;

/** The colours the API names, Firefox's tab group colours. */
export const COLORS = Object.freeze([
  "blue",
  "cyan",
  "grey",
  "green",
  "orange",
  "pink",
  "purple",
  "red",
  "yellow",
]);

/** The presets that are the API's colours, as Sval spells them. */
const API_PRESETS = COLORS.map(color => svalColorOf(color));

/**
 * Dispatched on a tab, bubbling, as its group changes, for `tabs.onUpdated`'s
 * `groupId`.
 */
export const TAB_GROUP_CHANGED = "SvalTabGroupChanged";

// ------------------------------------------------------------ pure reads

/**
 * @param {string} color One of {@link COLORS}.
 * @returns {string} The Sval preset it is: Firefox spells gray "grey".
 */
export function svalColorOf(color) {
  return color === "grey" ? "gray" : color;
}

/**
 * The API colour a group's stored colour reports: a preset of Firefox's
 * is itself, and black, a custom colour or none is the nearest of them
 * (`SvalColor.nearestPreset`). No colour is Sval's untinted group, which
 * gray stands nearest.
 *
 * @param {*} stored The group's `appearance.color` as the document holds it.
 * @returns {string} One of {@link COLORS}.
 */
export function extensionColorOf(stored) {
  const color = colorOf(stored, "group");
  const preset = color ? nearestPreset(color, API_PRESETS) : "gray";
  return preset === "gray" ? "grey" : preset;
}

/**
 * @param {object} nodes The document's `nodes` map.
 * @param {string|null} id A node id.
 * @returns {string|null} The innermost group holding `id`: a split's tab's
 *   is its split's group.
 */
export function groupOf(nodes, id) {
  for (
    let walk = id ? (nodes[id]?.placement?.parent ?? null) : null;
    walk;
    walk = nodes[walk]?.placement?.parent ?? null
  ) {
    const kind = nodes[walk]?.kind;
    if (kind === GROUP) {
      return walk;
    }
    if (kind === WORKSPACE) {
      return null;
    }
  }
  return null;
}

/**
 * @param {object} nodes The document's `nodes` map.
 * @param {string} workspace A Workspace id.
 * @param {Map<string|null, string[]>} [byParent] `childrenByParent(nodes)`.
 * @returns {string[]} Its groups at every depth, in the order the panel
 *   draws them.
 */
export function groupsIn(nodes, workspace, byParent = childrenByParent(nodes)) {
  return descendantIds(nodes, workspace, byParent).filter(
    id => nodes[id].kind === GROUP
  );
}

/**
 * A group as the API reports it, less its window.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string} id A group id.
 * @param {boolean} collapsed Whether this device's panel folds it.
 * @param {Map<string, {color: string}>} [colors] The colours extensions
 *   draw over groups (`SvalExtensionGroupColors.drawn`), which the group
 *   reports in place of its own.
 * @returns {{id: number, title: string, color: string, collapsed: boolean}}
 */
export function groupInfo(nodes, id, collapsed, colors = new Map()) {
  return {
    id: idOfGroup(id),
    title: nodes[id].content?.name ?? "",
    color: extensionColorOf(
      colors.get(id)?.color ?? appearanceOf(nodes, id).color
    ),
    collapsed,
  };
}

/**
 * Where an extension's new group goes, holding `members` in their order.
 * Firefox's groups never nest, and grouping a tab takes it out of its old
 * group, so a group made from a tab that is in a group goes right after
 * that group, beside it. A group made from a tab in no group takes the
 * tab's place (`SvalPanelModel.groupSelectionTarget`).
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {string[]} members The nodes the group takes, the first first.
 * @returns {object|null} `{ parent, before, after, members }`, as
 *   `SvalPanelModel.newGroupOps` takes it.
 */
export function newGroupPlace(nodes, members) {
  const holder = groupOf(nodes, members[0]);
  if (!holder) {
    return groupSelectionTarget(nodes, members);
  }
  const parent = nodes[holder].placement.parent;
  const moving = new Set(members);
  const siblings = (childrenByParent(nodes).get(parent) ?? []).filter(
    id => !moving.has(id)
  );
  return {
    parent,
    before: holder,
    after: siblings[siblings.indexOf(holder) + 1] ?? null,
    members,
  };
}

/**
 * The operations that delete each group an extension's moves leave with no
 * children at all, as Firefox removes a tab group the moment it holds no
 * tab (`MozTabbrowserTabGroup`'s tab observer). A group that loses its
 * last child to such a delete goes too. A group a move puts a node in, or
 * one that still holds a group, stays.
 *
 * @param {object} nodes The document's `nodes` map.
 * @param {object[]} targets The moves, `{ id, newParent }` each.
 * @returns {object[]} `remove` operations, to follow the moves.
 */
export function emptiedGroupOps(nodes, targets) {
  const byParent = childrenByParent(nodes);
  const gone = new Set(targets.map(each => each.id));
  const receiving = new Set(targets.map(each => each.newParent));
  const removed = [];
  let parents = new Set(
    targets.map(each => nodes[each.id]?.placement?.parent ?? null)
  );
  while (parents.size) {
    const next = new Set();
    for (const id of parents) {
      if (
        nodes[id]?.kind === GROUP &&
        !gone.has(id) &&
        !receiving.has(id) &&
        (byParent.get(id) ?? []).every(child => gone.has(child))
      ) {
        gone.add(id);
        removed.push(id);
        next.add(nodes[id].placement?.parent ?? null);
      }
    }
    parents = next;
  }
  return removed.map(id => ({ kind: "remove", id }));
}

/**
 * What changed between two views of one window, each `{ ws, nodes, folded,
 * colors }` or null for a window that showed nothing: the groups that appeared, the
 * groups that went, those whose details changed and those moved in the tree.
 *
 * @param {object|null} before
 * @param {object|null} now
 * @returns {{created: string[], removed: string[], updated: string[],
 *   moved: string[]}} group ids.
 */
export function changesBetween(before, now) {
  const was = before ? groupsIn(before.nodes, before.ws) : [];
  const is = now ? groupsIn(now.nodes, now.ws) : [];
  const wasSet = new Set(was);
  const isSet = new Set(is);
  const updated = [];
  const moved = [];
  for (const id of is) {
    if (!wasSet.has(id)) {
      continue;
    }
    const a = groupInfo(before.nodes, id, before.folded.has(id), before.colors);
    const b = groupInfo(now.nodes, id, now.folded.has(id), now.colors);
    if (
      a.title !== b.title ||
      a.color !== b.color ||
      a.collapsed !== b.collapsed
    ) {
      updated.push(id);
    }
    const p = before.nodes[id].placement ?? {};
    const q = now.nodes[id].placement ?? {};
    if (p.parent !== q.parent || p.order !== q.order) {
      moved.push(id);
    }
  }
  return {
    created: is.filter(id => !wasSet.has(id)),
    removed: was.filter(id => !isSet.has(id)),
    updated,
    moved,
  };
}

// ------------------------------------------------------------ ids

/** Each group's id for the API, handed out as the API first meets it. */
const apiIds = new Map();
const nodeIds = new Map();
let nextId = 1;

/**
 * @param {string} nodeId A group's node id.
 * @returns {number} Its id for the API, the same while Sval runs.
 */
export function idOfGroup(nodeId) {
  let id = apiIds.get(nodeId);
  if (id === undefined) {
    id = nextId++;
    apiIds.set(nodeId, id);
    nodeIds.set(id, nodeId);
  }
  return id;
}

/**
 * @param {number} id A group's id for the API.
 * @returns {string|null} Its node id.
 */
function nodeOfGroupId(id) {
  return nodeIds.get(id) ?? null;
}

// ------------------------------------------------------------ windows

/**
 * @returns {Window[]} Every open browser window with a panel.
 */
function browserWindows() {
  return [...Services.wm.getEnumerator("navigator:browser")].filter(
    win => !win.closed && !gone.has(win) && win.SvalPanel?.engine
  );
}

/**
 * @param {Window} win
 * @param {object} tab One of its tabs.
 * @returns {string|null} The node the tab stands for.
 */
function nodeIdOf(win, tab) {
  return win.SvalPanel?.observer?.nodeIdFor(tab) ?? null;
}

/**
 * @param {Window} win
 * @returns {{ws: string, nodes: object, folded: Set<string>,
 *   colors: Map}|null} The window's groups as they stand: the Workspace it
 *   shows, the tree as last read, the groups its panel folds and the
 *   colours extensions draw over groups. Null while it shows none.
 */
function viewOf(win) {
  const panel = win.SvalPanel;
  const nodes = panel?.engine ? latestNodes(panel.engine) : null;
  const ws = lazy.SvalExtensionWorkspaces.workspaceOfWindow(win);
  if (!nodes || !ws || nodes[ws]?.kind !== WORKSPACE || !panel.settings) {
    return null;
  }
  return {
    ws,
    nodes,
    folded: new Set(
      groupsIn(nodes, ws).filter(id => panel.settings.isCollapsed(id))
    ),
    colors: SvalExtensionGroupColors.drawn(),
  };
}

/**
 * @param {Window} win
 * @param {object|null} view `viewOf(win)`.
 * @param {string} id A group in it.
 * @returns {object} The group as the API reports it, with its window.
 */
function infoIn(win, view, id) {
  return {
    ...groupInfo(view.nodes, id, view.folded.has(id), view.colors),
    window: win,
  };
}

/**
 * @param {number} groupId A group's id for the API.
 * @returns {{win: Window, nodes: object, id: string}} The window showing
 *   the group, its tree and the group's node.
 */
function locate(groupId) {
  const id = nodeOfGroupId(groupId);
  if (id) {
    for (const win of browserWindows()) {
      const view = viewOf(win);
      if (
        view?.nodes[id]?.kind === GROUP &&
        workspaceOfNode(view.nodes, id) === view.ws
      ) {
        return { win, nodes: view.nodes, id };
      }
    }
  }
  throw new ExtensionError(`No group with id: ${groupId}`);
}

/**
 * Waits until every tab of `win` is filed, then reads the tree.
 *
 * @param {Window} win
 * @returns {Promise<{nodes: object, ws: string}>}
 */
async function treeOf(win) {
  const panel = win.SvalPanel;
  const ws = lazy.SvalExtensionWorkspaces.workspaceOfWindow(win);
  if (!panel?.engine || !ws) {
    throw new ExtensionError("The window shows no Workspace");
  }
  await panel.observer?.settled();
  return { nodes: (await panel.engine.tree()).nodes ?? {}, ws };
}

/**
 * Writes `ops` to `win`'s tree as one batch, then redraws its panel, which
 * reads the tree back, and publishes the change.
 *
 * @param {Window} win
 * @param {object[]} ops
 * @param {(settings: object) => void} [landed] What to record on this
 *   device once the write has landed, before the redraw.
 */
async function write(win, ops, landed = () => {}) {
  const panel = win.SvalPanel;
  if (ops.length) {
    const now = SvalClock.now();
    await panel.engine.mutate(
      ops.length > 1 ? { kind: "batch", ops, now } : { ...ops[0], now }
    );
  }
  landed(panel.settings);
  panel.settings.saveSoon();
  await panel.refresh();
  if (ops.length && !panel.inMemory) {
    panel.engine.requestPass();
  }
}

/**
 * @param {object} nodes
 * @param {string} id A tab's node.
 * @returns {string} What moves for it: its split, when it is a pane, since
 *   a split is grouped whole.
 */
function unitOf(nodes, id) {
  const parent = nodes[id].placement?.parent;
  return nodes[parent]?.kind === SPLIT ? parent : id;
}

/**
 * @param {Window} win
 * @param {object[]} tabs Tabs of `win`.
 * @param {object} nodes
 * @param {string} ws The Workspace `win` shows.
 * @returns {string[]} The node each tab moves as, in the tabs' order.
 */
function unitsOf(win, tabs, nodes, ws) {
  return tabs.map(tab => {
    const id = nodeIdOf(win, tab);
    if (nodes[id]?.kind !== TAB || !isWithin(nodes, id, ws)) {
      throw new ExtensionError("Only a tab of a Workspace can be grouped");
    }
    return unitOf(nodes, id);
  });
}

// ------------------------------------------------------------ events

/** The view each window was last reported at. */
const reported = new WeakMap();

/** Windows closed, whose groups went with them. */
const gone = new WeakSet();

const listeners = new Set();

let started = false;

/**
 * @param {string} type created, updated, moved or removed.
 * @param {object} info The group as the API reports it, with its window.
 * @param {boolean} [isWindowClosing]
 */
function emit(type, info, isWindowClosing = false) {
  for (const listener of listeners) {
    try {
      listener(type, info, isWindowClosing);
    } catch (err) {
      SvalLog.warn(`a tab group listener failed: ${SvalLog.errorName(err)}`);
    }
  }
}

/**
 * Reports what changed in `win` since it was last reported.
 *
 * @param {Window} win
 */
function report(win) {
  if (win.closed || gone.has(win)) {
    return;
  }
  const before = reported.get(win) ?? null;
  const now = viewOf(win);
  reported.set(win, now);
  // A group deleted from the tree takes the colour an extension gave it.
  if (now && !win.SvalPanel.inMemory) {
    SvalExtensionGroupColors.forgetGone(id => now.nodes[id]?.kind === GROUP);
  }
  const { created, removed, updated, moved } = changesBetween(before, now);
  for (const id of created) {
    emit("created", infoIn(win, now, id));
  }
  for (const id of updated) {
    emit("updated", infoIn(win, now, id));
  }
  for (const id of moved) {
    emit("moved", infoIn(win, now, id));
  }
  if (before && now && before.ws === now.ws) {
    for (const tab of lazy.SvalTabs.allTabs(win)) {
      const id = nodeIdOf(win, tab);
      if (id && groupOf(before.nodes, id) !== groupOf(now.nodes, id)) {
        tab.dispatchEvent(
          new win.CustomEvent(TAB_GROUP_CHANGED, { bubbles: true })
        );
      }
    }
  }
  for (const id of removed) {
    emit("removed", infoIn(win, before, id));
  }
}

/** Reports every window. */
function reportAll() {
  for (const win of browserWindows()) {
    report(win);
  }
}

/**
 * A closing window's groups go with it.
 *
 * @param {Window} win
 */
function closed(win) {
  const before = reported.get(win);
  gone.add(win);
  reported.delete(win);
  for (const id of before ? groupsIn(before.nodes, before.ws) : []) {
    emit("removed", infoIn(win, before, id), true);
  }
}

// ------------------------------------------------------------ the API

export const SvalExtensionGroups = {
  TAB_GROUP_CHANGED,

  /**
   * Starts reporting changes, from each window's view as it stands.
   * Idempotent.
   */
  start() {
    if (started) {
      return;
    }
    started = true;
    for (const win of browserWindows()) {
      reported.set(win, viewOf(win));
    }
    onTree(engine => {
      for (const win of browserWindows()) {
        if (win.SvalPanel.engine === engine) {
          report(win);
        }
      }
    });
    Services.obs.addObserver(win => report(win), lazy.WORKSPACE_SHOWN_TOPIC);
    Services.obs.addObserver(reportAll, COLLAPSE_TOPIC);
    Services.obs.addObserver(reportAll, GROUP_COLORS_TOPIC);
    Services.obs.addObserver(win => {
      if (reported.has(win)) {
        closed(win);
      }
    }, "domwindowclosed");
  },

  /**
   * @param {(type: string, info: object, isWindowClosing: boolean) => void} listener
   *   Told of each group created, updated, moved or removed.
   */
  addListener(listener) {
    this.start();
    listeners.add(listener);
  },

  /** @param {Function} listener */
  removeListener(listener) {
    listeners.delete(listener);
  },

  /**
   * @param {object} tab A tab of a browser window.
   * @returns {number} Its group's id for the API, or -1 for none.
   */
  groupIdOfTab(tab) {
    const win = tab.documentGlobal;
    const engine = win.SvalPanel?.engine;
    const nodes = engine ? latestNodes(engine) : null;
    const group = nodes ? groupOf(nodes, nodeIdOf(win, tab)) : null;
    return group ? idOfGroup(group) : -1;
  },

  /**
   * @param {Window} win
   * @returns {object[]} The groups of the Workspace `win` shows, each with
   *   its window, in the order the panel draws them.
   */
  groupsOfWindow(win) {
    const view = browserWindows().includes(win) ? viewOf(win) : null;
    return view
      ? groupsIn(view.nodes, view.ws).map(id => infoIn(win, view, id))
      : [];
  },

  /**
   * @param {number} groupId
   * @returns {object} The group, with its window.
   */
  get(groupId) {
    const { win } = locate(groupId);
    return infoIn(win, viewOf(win), nodeOfGroupId(groupId));
  },

  /**
   * `tabs.group`: makes a group of `tabs` with no name where
   * {@link newGroupPlace} puts it, or files them into group `groupId`, at
   * its end.
   * A pane brings its whole split, and a group the tabs leave empty is
   * deleted ({@link emptiedGroupOps}). The tabs stay in their window, which
   * `window`, when named, must be.
   *
   * @param {object} options
   * @param {object[]} options.tabs
   * @param {?Window} [options.window]
   * @param {?number} [options.groupId]
   * @returns {Promise<number>} The group's id.
   */
  async group({ tabs, window = null, groupId = null }) {
    const wins = new Set(tabs.map(tab => tab.documentGlobal));
    if (wins.size !== 1 || (window && !wins.has(window))) {
      throw new ExtensionError("Tabs can only be grouped in their own window");
    }
    const [win] = wins;
    const { nodes, ws } = await treeOf(win);
    const units = outermostIds(nodes, unitsOf(win, tabs, nodes, ws));
    if (groupId === null || groupId === undefined) {
      const id = win.crypto.randomUUID();
      const plan = newGroupPlace(nodes, units);
      // A group made here starts open, as one the panel makes does.
      const emptied = emptiedGroupOps(nodes, [
        { id, newParent: plan.parent },
        ...units.map(unit => ({ id: unit, newParent: id })),
      ]);
      await write(
        win,
        [...newGroupOps(nodes, plan, { id, name: "" }), ...emptied],
        settings => settings.setCollapsed(id, false)
      );
      return idOfGroup(id);
    }
    const located = locate(groupId);
    if (located.win !== win) {
      throw new ExtensionError("Tabs can only be grouped in their own window");
    }
    const targets = moveIntoTargets(nodes, units, located.id);
    await write(win, [
      ...moveOps(nodes, targets),
      ...emptiedGroupOps(nodes, targets),
    ]);
    return groupId;
  },

  /**
   * `tabs.ungroup`: moves each tab, or the split it is a pane of, out of
   * its group to just after the group, in the order they are drawn, and
   * deletes a group left empty ({@link emptiedGroupOps}).
   *
   * @param {object[]} tabs
   */
  async ungroup(tabs) {
    for (const win of new Set(tabs.map(tab => tab.documentGlobal))) {
      const { nodes, ws } = await treeOf(win);
      const drawn = descendantIds(nodes, ws);
      const units = [
        ...new Set(
          tabs
            .filter(tab => tab.documentGlobal === win)
            .map(tab => nodeIdOf(win, tab))
            .filter(id => nodes[id]?.kind === TAB && groupOf(nodes, id))
            .map(id => unitOf(nodes, id))
        ),
      ].sort((a, b) => drawn.indexOf(a) - drawn.indexOf(b));
      const byParent = childrenByParent(nodes);
      const last = new Map();
      const targets = units.map(unit => {
        const group = groupOf(nodes, unit);
        const parent = nodes[group].placement.parent;
        const siblings = byParent.get(parent);
        const after = siblings[siblings.indexOf(group) + 1] ?? null;
        const before = last.get(group) ?? group;
        last.set(group, unit);
        return { id: unit, newParent: parent, before, after };
      });
      await write(win, [
        ...moveOps(nodes, targets),
        ...emptiedGroupOps(nodes, targets),
      ]);
    }
  },

  /**
   * `tabGroups.update`: renames, recolours or folds a group. A colour is
   * drawn over the group's own on this device (`SvalExtensionGroupColors`),
   * and only when it is not the one the group reports already, so a custom
   * colour the user chose shows through an update that names it back.
   *
   * @param {number} groupId
   * @param {{collapsed?: boolean, color?: string, title?: string}} changes
   * @param {string} extension The id of the extension that asks.
   * @returns {Promise<object>} The group as it then stands.
   */
  async update(groupId, { collapsed, color, title }, extension) {
    const { win, nodes, id } = locate(groupId);
    const held = groupInfo(nodes, id, false, SvalExtensionGroupColors.drawn());
    const ops = [];
    if (title !== null && title !== undefined && title !== held.title) {
      ops.push({ kind: "rename", id, name: title });
    }
    await write(win, ops, settings => {
      if (typeof collapsed === "boolean") {
        settings.setCollapsed(id, collapsed);
      }
    });
    if (color !== null && color !== undefined && color !== held.color) {
      SvalExtensionGroupColors.set(id, svalColorOf(color), extension);
    }
    return this.get(groupId);
  },

  /**
   * `tabGroups.move`: moves a group among the nodes of its parent, so it
   * comes before the tab drawn at `index` among the Workspace's other tabs,
   * or last for -1 or an index past them. A tab outside the parent puts it
   * first or last in the parent, whichever side the tab is on.
   *
   * @param {number} groupId
   * @param {{index: number, window?: ?Window}} where
   * @returns {Promise<object>} The group as it then stands.
   */
  async move(groupId, { index, window = null }) {
    const { win, id } = locate(groupId);
    if (window && window !== win) {
      throw new ExtensionError("A group can only move within its own window");
    }
    const { nodes, ws } = await treeOf(win);
    if (nodes[id]?.kind !== GROUP) {
      throw new ExtensionError(`No group with id: ${groupId}`);
    }
    const drawn = descendantIds(nodes, ws);
    const parent = nodes[id].placement.parent;
    const siblings = (childrenByParent(nodes).get(parent) ?? []).filter(
      each => each !== id
    );
    const tabs = drawn.filter(
      each => nodes[each].kind === TAB && !isWithin(nodes, each, id)
    );
    let at = siblings.length;
    if (index >= 0 && index < tabs.length) {
      let holder = tabs[index];
      while (holder && nodes[holder].placement?.parent !== parent) {
        holder = nodes[holder].placement?.parent ?? null;
      }
      if (holder) {
        at = siblings.indexOf(holder);
      } else if (drawn.indexOf(tabs[index]) < drawn.indexOf(parent)) {
        at = 0;
      }
    }
    const before = siblings[at - 1] ?? null;
    const after = siblings[at] ?? null;
    const now = childrenByParent(nodes).get(parent);
    const stays =
      (now[now.indexOf(id) - 1] ?? null) === before &&
      (now[now.indexOf(id) + 1] ?? null) === after;
    await write(
      win,
      stays ? [] : moveOps(nodes, [{ id, newParent: parent, before, after }])
    );
    return this.get(groupId);
  },
};
