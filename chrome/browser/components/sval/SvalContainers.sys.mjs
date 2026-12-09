/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Firefox's container extension API on Sval (isolated tabs spec §6): a
 * container is an isolated Workspace of the user's own, as an extension's
 * theme keys are Sval's look.
 *
 * `contextualIdentities` lists, makes, renames, recolours, orders and
 * deletes isolated Workspaces, and tells an extension when one is made,
 * changed or deleted, here or on another device. A container's
 * `cookieStoreId` names the Workspace's jar on this device
 * (`SvalWorkspaceJar`), so the `cookies` API reads and writes the
 * Workspace's sign-ins. A tab's `cookieStoreId` is its Workspace's, an
 * isolated tab's included, and `tabs.create` with one opens the tab in that
 * Workspace. An isolated tab is never a container.
 *
 * A Workspace has no container icon, so every container shows the circle.
 * Its colour is the container colour nearest its own, and a container
 * colour sets the Sval colour nearest it.
 *
 * `ext-contextualIdentities.js`, `ext-toolkit.js` and `ext-tabs.js` ask this
 * module (`containers-are-isolated-workspaces.patch`). Firefox's
 * `privacy.userContext.enabled` stays off, and no container UI of Firefox's
 * shows.
 */

import {
  latestNodes,
  onTree,
} from "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  ContextualIdentityService:
    "resource://gre/modules/ContextualIdentityService.sys.mjs",
  ExtensionUtils: "resource://gre/modules/ExtensionUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  PRESETS: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  isPreset: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  nearestPreset: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  SvalClock: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  SYNC_DOCUMENT: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  WORKSPACE: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  workspaceIds: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
});

/** A container's `cookieStoreId` is this and its jar's `userContextId`. */
const CONTAINER_STORE = "firefox-container-";

/** The icon every container shows. */
const ICON = "circle";

/** Each container colour Firefox knows, by its name, as a Sval preset. */
const SVAL_COLOR_OF = Object.freeze({
  blue: "blue",
  cyan: "cyan",
  gray: "gray",
  green: "green",
  orange: "orange",
  pink: "pink",
  purple: "purple",
  red: "red",
  violet: "purple",
  yellow: "yellow",
});

/** Each Sval preset as the container colour nearest it. */
const CONTAINER_COLOR_OF = Object.freeze({
  black: "gray",
  blue: "blue",
  cyan: "cyan",
  gray: "gray",
  green: "green",
  orange: "orange",
  pink: "pink",
  purple: "purple",
  red: "red",
  yellow: "yellow",
});

/** The observer topics an extension's `onCreated`, `onUpdated` and `onRemoved` follow. */
export const CREATED_TOPIC = "sval-container-created";
export const UPDATED_TOPIC = "sval-container-updated";
export const REMOVED_TOPIC = "sval-container-removed";

/**
 * @param {string} message
 * @returns {Error} an error an extension reads as `message`.
 */
function refusal(message) {
  return new lazy.ExtensionUtils.ExtensionError(message);
}

/**
 * Whether `id` is an isolated Workspace of the user's own: an agent's and a
 * device's Workspace are not the user's to hand to an extension.
 *
 * @param {object} nodes
 * @param {string} id
 * @returns {boolean}
 */
function isContainer(nodes, id) {
  const node = nodes[id];
  return (
    node?.kind === lazy.WORKSPACE &&
    !node.placement?.parent &&
    node.lifecycle?.isolated === true &&
    !node.agent &&
    !node.device_home
  );
}

/**
 * @param {object} nodes
 * @returns {string[]} the containers' Workspaces, in the order every
 *   device lists them.
 */
function containerIds(nodes) {
  return lazy.workspaceIds(nodes).filter(id => isContainer(nodes, id));
}

/**
 * @param {string|object|null} color A Workspace's stored colour.
 * @returns {string} the container colour nearest it, gray for none.
 */
function containerColor(color) {
  if (!color) {
    return "gray";
  }
  const preset = lazy.isPreset(color)
    ? color
    : lazy.nearestPreset(
        color,
        lazy.PRESETS.filter(name => name !== "black")
      );
  return CONTAINER_COLOR_OF[preset] ?? "gray";
}

/**
 * @param {string} color A container colour, or an alias Firefox resolves.
 * @returns {string} the Sval preset nearest it.
 * @throws an extension's error for a colour Firefox does not know.
 */
function svalColor(color) {
  const name = lazy.ContextualIdentityService.resolveContainerColor(color);
  const preset = SVAL_COLOR_OF[name];
  if (!preset) {
    throw refusal(`Invalid color name ${color} for container`);
  }
  return preset;
}

/**
 * What an observer of the container topics is told about Workspace `id`, as
 * `ContextualIdentityService` tells of an identity.
 *
 * @param {object} nodes
 * @param {string} id
 * @param {number} userContextId Its jar.
 * @returns {object}
 */
function observed(nodes, id, userContextId) {
  const identity = {
    name: nodes[id]?.content?.name ?? "",
    icon: ICON,
    color: containerColor(nodes[id]?.appearance?.color ?? null),
    userContextId,
  };
  identity.wrappedJSObject = identity;
  return identity;
}

/**
 * The container an extension reads for Workspace `id`.
 *
 * @param {object} nodes
 * @param {string} id
 * @returns {object}
 */
function containerOf(nodes, id) {
  const color = containerColor(nodes[id]?.appearance?.color ?? null);
  return {
    name: nodes[id]?.content?.name ?? "",
    icon: ICON,
    iconUrl: lazy.ContextualIdentityService.getContainerIconURL(ICON),
    color,
    colorCode: lazy.ContextualIdentityService.getContainerColorCode(color),
    cookieStoreId:
      CONTAINER_STORE + lazy.SvalWorkspaceJar.userContextIdFor(nodes, id),
  };
}

/** @returns {object} the profile's engine. */
function engineOf() {
  const engine = lazy.SvalEngine.sharedInstance;
  if (!engine) {
    throw refusal("Workspaces are not ready yet");
  }
  return engine;
}

/** @returns {Promise<object>} the document's nodes. */
async function nodesOf() {
  return (await engineOf().tree()).nodes ?? {};
}

/**
 * Writes `ops` as one batch, then publishes the change and redraws every
 * window, as a Workspace an agent's session makes is published.
 *
 * @param {Array<object>} ops
 * @returns {Promise<void>}
 */
async function write(ops) {
  const engine = engineOf();
  await engine.mutate({
    kind: "batch",
    ops,
    now: lazy.SvalClock.now(),
  });
  for (const win of Services.wm.getEnumerator("navigator:browser")) {
    if (!win.closed && win.SvalPanel?.initialized) {
      win.SvalPanel.refresh();
    }
  }
  Promise.resolve()
    .then(() =>
      engine.sync(lazy.SYNC_DOCUMENT, lazy.SvalClock.now(), {
        shared: "background",
      })
    )
    .catch(err =>
      lazy.SvalLog.warn(
        `sync after an extension changed a Workspace failed: ${lazy.SvalLog.errorName(err)}`
      )
    );
}

/** Each container last seen, by Workspace id, for the change topics. */
let seen = null;

/**
 * Tells the container topics' observers of every container made, changed or
 * deleted since the tree last read: on this device, by an extension or the
 * user, or by a pass that brought another device's change.
 *
 * @param {object} engine The engine whose tree was read.
 */
function noteTree(engine) {
  if (engine !== lazy.SvalEngine.sharedInstance) {
    return;
  }
  const nodes = latestNodes(engine);
  if (!nodes || !Object.keys(nodes).length) {
    return;
  }
  const now = new Map();
  for (const id of containerIds(nodes)) {
    now.set(id, {
      name: nodes[id].content?.name ?? "",
      color: containerColor(nodes[id].appearance?.color ?? null),
      userContextId: lazy.SvalWorkspaceJar.userContextIdFor(nodes, id),
    });
  }
  const before = seen;
  seen = now;
  // The first read is where every container already was.
  if (!before) {
    return;
  }
  for (const [id, was] of before) {
    if (!now.has(id)) {
      const removed = {
        name: was.name,
        icon: ICON,
        color: was.color,
        userContextId: was.userContextId,
      };
      removed.wrappedJSObject = removed;
      Services.obs.notifyObservers(removed, REMOVED_TOPIC);
    }
  }
  for (const [id, is] of now) {
    const was = before.get(id);
    if (!was) {
      Services.obs.notifyObservers(
        observed(nodes, id, is.userContextId),
        CREATED_TOPIC
      );
    } else if (was.name !== is.name || was.color !== is.color) {
      Services.obs.notifyObservers(
        observed(nodes, id, is.userContextId),
        UPDATED_TOPIC
      );
    }
  }
}

export const SvalContainers = {
  CREATED_TOPIC,
  UPDATED_TOPIC,
  REMOVED_TOPIC,

  /**
   * Whether the API answers: always, outside permanent private browsing,
   * where Sval keeps no Workspace's jar.
   *
   * @returns {boolean}
   */
  get enabled() {
    return !lazy.PrivateBrowsingUtils.permanentPrivateBrowsing;
  },

  /**
   * Follows the tree for the change topics, once for the process.
   */
  start() {
    if (this._started) {
      return;
    }
    this._started = true;
    onTree(noteTree);
  },

  /**
   * The Workspace a container's `cookieStoreId` names.
   *
   * @param {object} nodes
   * @param {string} cookieStoreId
   * @returns {string|null}
   */
  workspaceOf(nodes, cookieStoreId) {
    if (!cookieStoreId?.startsWith(CONTAINER_STORE)) {
      return null;
    }
    const userContextId = Number(cookieStoreId.slice(CONTAINER_STORE.length));
    const id =
      lazy.SvalWorkspaceJar.identityOf(userContextId)?.workspaceId ?? null;
    return id && isContainer(nodes, id) ? id : null;
  },

  /**
   * @param {number|string} userContextId
   * @returns {boolean} whether the jar is a container's: an isolated
   *   Workspace's of the user's own, as of the latest tree read.
   */
  isContainerJar(userContextId) {
    // The caller returns `parseInt(userContextId, 10)`, so only a canonical
    // decimal may pass: "0x5" or "5abc" would be checked as one jar and
    // opened in another.
    const number = Number(userContextId);
    if (
      !Number.isSafeInteger(number) ||
      String(number) !== `${userContextId}`
    ) {
      return false;
    }
    const id = lazy.SvalWorkspaceJar.identityOf(number)?.workspaceId;
    const engine = lazy.SvalEngine.sharedInstance;
    const nodes = (engine && latestNodes(engine)) ?? {};
    return !!id && isContainer(nodes, id);
  },

  /**
   * The `userContextId` an extension reads for `tab`: its Workspace's jar.
   * An isolated tab's or pin's own jar reads as the window's, since an
   * isolated tab is never a container.
   *
   * @param {object} tab A tabbrowser tab.
   * @returns {number}
   */
  userContextIdOfTab(tab) {
    const jar = tab.userContextId ?? 0;
    return lazy.SvalWorkspaceJar.isOwnJar(jar)
      ? (lazy.SvalTabs.defaultUserContextId(tab.documentGlobal) ?? 0)
      : jar;
  },

  /**
   * `contextualIdentities.query`: the containers, by name when one is given.
   *
   * @param {{name?: string|null}} details
   * @returns {Promise<object[]>}
   */
  async query(details) {
    const nodes = await nodesOf();
    return containerIds(nodes)
      .filter(id => !details?.name || nodes[id].content?.name === details.name)
      .map(id => containerOf(nodes, id));
  },

  /**
   * `contextualIdentities.get`.
   *
   * @param {string} cookieStoreId
   * @returns {Promise<object>}
   */
  async get(cookieStoreId) {
    const nodes = await nodesOf();
    const id = this.workspaceOf(nodes, cookieStoreId);
    if (!id) {
      throw refusal(`Invalid contextual identity: ${cookieStoreId}`);
    }
    return containerOf(nodes, id);
  },

  /**
   * `contextualIdentities.create`: a new isolated Workspace with the name and
   * the Sval colour nearest the container colour asked for.
   *
   * @param {{name: string, color: string, icon: string}} details
   * @returns {Promise<object>}
   */
  async create(details) {
    if (!lazy.ContextualIdentityService.getContainerIconURL(details.icon)) {
      throw refusal(`Invalid icon ${details.icon} for container`);
    }
    const color = svalColor(details.color);
    const id = crypto.randomUUID();
    await write([
      { kind: "addWorkspace", name: details.name, id, isolated: true },
      { kind: "setAppearance", id, color, emoji: null, transparency: null },
    ]);
    return containerOf(await nodesOf(), id);
  },

  /**
   * `contextualIdentities.update`: renames or recolours the Workspace. An
   * icon is checked and kept nowhere.
   *
   * @param {string} cookieStoreId
   * @param {{name: ?string, color: ?string, icon: ?string}} details
   * @returns {Promise<object>}
   */
  async update(cookieStoreId, details) {
    let nodes = await nodesOf();
    const id = this.workspaceOf(nodes, cookieStoreId);
    if (!id) {
      throw refusal(`Invalid contextual identity: ${cookieStoreId}`);
    }
    if (
      details.icon != null &&
      !lazy.ContextualIdentityService.getContainerIconURL(details.icon)
    ) {
      throw refusal(`Invalid icon ${details.icon} for container`);
    }
    const ops = [];
    if (details.name != null) {
      ops.push({ kind: "rename", id, name: details.name });
    }
    if (details.color != null) {
      const appearance = nodes[id].appearance ?? {};
      ops.push({
        kind: "setAppearance",
        id,
        color: svalColor(details.color),
        emoji: appearance.emoji ?? null,
        transparency: appearance.transparency ?? null,
      });
    }
    if (ops.length) {
      await write(ops);
      nodes = await nodesOf();
    }
    return containerOf(nodes, id);
  },

  /**
   * `contextualIdentities.move`: puts the containers named at `position`
   * among the containers, or last for -1, in the order given. The
   * Workspaces move among every Workspace, between the containers that end
   * up on either side of them.
   *
   * @param {string[]} cookieStoreIds
   * @param {number} position
   * @returns {Promise<void>}
   */
  async move(cookieStoreIds, position) {
    const nodes = await nodesOf();
    const all = containerIds(nodes);
    if (position < -1 || position > all.length - cookieStoreIds.length) {
      throw refusal(`Moving to invalid position ${position}`);
    }
    const moving = cookieStoreIds.map(storeId => {
      const id = this.workspaceOf(nodes, storeId);
      if (!id) {
        throw refusal(`Invalid contextual identity: ${storeId}`);
      }
      return id;
    });
    if (new Set(moving).size !== moving.length) {
      throw refusal(`Duplicate contextual identity: ${cookieStoreIds}`);
    }
    const order = all.filter(id => !moving.includes(id));
    order.splice(position === -1 ? order.length : position, 0, ...moving);
    const ops = moving.map(id => {
      const at = order.indexOf(id);
      return {
        kind: "moveWorkspace",
        id,
        before: order[at - 1] ?? null,
        after: order.slice(at + 1).find(next => !moving.includes(next)) ?? null,
      };
    });
    await write(ops);
  },

  /**
   * `contextualIdentities.remove`: deletes the Workspace through the
   * document's own delete, as a deletion from another device is, so each
   * window closes its tabs and the next pass removes its jar with its data.
   * The last Workspace stays, as the user's own delete keeps it.
   *
   * @param {string} cookieStoreId
   * @returns {Promise<object>} the container as it was.
   */
  async remove(cookieStoreId) {
    const nodes = await nodesOf();
    const id = this.workspaceOf(nodes, cookieStoreId);
    if (!id) {
      throw refusal(`Invalid contextual identity: ${cookieStoreId}`);
    }
    if (lazy.workspaceIds(nodes).length < 2) {
      throw refusal(`Contextual identity failed to remove: ${cookieStoreId}`);
    }
    const was = containerOf(nodes, id);
    await write([{ kind: "remove", id }]);
    return was;
  },

  /**
   * The window `tabs.create` opens a tab of container `cookieStoreId` in: the
   * one showing its Workspace, or the frontmost one switched to it
   * (`SvalPeek.showWorkspace`).
   *
   * @param {string} cookieStoreId
   * @returns {Promise<Window>}
   */
  async windowFor(cookieStoreId) {
    const nodes = await nodesOf();
    const id = this.workspaceOf(nodes, cookieStoreId);
    const win = id && (await lazy.SvalPeek.showWorkspace(id, nodes));
    if (!win) {
      throw refusal(`No cookie store exists with ID ${cookieStoreId}`);
    }
    return win;
  },
};
