/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The cookie jar each workspace's tabs use (isolated workspaces spec §2, §4),
 * and the jar of each isolated tab and pin (isolated tabs spec §2).
 *
 * A shared workspace uses the profile's default jar, `userContextId` 0. An
 * isolated one uses a jar of its own: a non-public contextual identity named
 * for the workspace, which this device makes the first time it needs it. An
 * isolated tab or pin has a jar of its own the same way, named for its node,
 * whichever workspace the tab is in. The synced document says only whether a
 * workspace, tab or pin is isolated; the identity is this profile's own, since
 * a `userContextId` means nothing on another device.
 *
 * Non-public identities are the kind Firefox keeps for its own internal jars,
 * so no container menu lists one, no tab is coloured for one and the address
 * bar names none (`workspace-identities.patch`).
 */

const lazy = {};
// "contextual", so the sync worker can load this module, by way of
// `SvalPanelModel`, for `isIsolated`. On the main thread it is the shared
// global, as without it.
ChromeUtils.defineESModuleGetters(
  lazy,
  {
    ContextualIdentityService:
      "resource://gre/modules/ContextualIdentityService.sys.mjs",
    SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  },
  { global: "contextual" }
);

/** A workspace's jar is named this plus its id. */
const PREFIX = "sval.workspace.";

/** An isolated tab's jar is named this plus its node's id. */
const TAB_PREFIX = "sval.tab.";

/**
 * An isolated pin's jar is named this plus its node's id in the favorites
 * document, which the workspace tree does not hold, so {@link prune} leaves
 * these to {@link prunePins}.
 */
const PIN_PREFIX = "sval.pin.";

/**
 * The `userContextId` of the identity `name`, making it when this profile has
 * none yet.
 *
 * @param {string} name
 * @returns {number}
 */
function identityNamed(name) {
  const found = lazy.ContextualIdentityService.getPrivateIdentity(name);
  if (found) {
    return found.userContextId;
  }
  return lazy.ContextualIdentityService.create(name, "", "", {
    isPublic: false,
  }).userContextId;
}

/**
 * How many tabs use `userContextId`, leaving out tabs on their way out:
 * removing a tab's node is what deletes its jar, and the pass that removes
 * the jar can run while the tab's close is still under way.
 *
 * @param {number} userContextId
 * @returns {number}
 */
function tabsUsing(userContextId) {
  return lazy.SvalTabs.countInJar(userContextId);
}

/**
 * Workspaces outside the synced document whose jars stay while they live: a
 * WebDriver window's, on a tree in memory (`SvalWebDriver`). Main thread only.
 *
 * @type {Set<string>}
 */
const held = new Set();

/**
 * Removes `userContextId`'s jar, with its cookies and site data
 * (`ContextualIdentityService.remove`), unless a tab still uses it: that
 * tab's page must not lose its data while it is on screen.
 *
 * @param {number} userContextId
 * @returns {boolean} whether it was removed.
 */
function removeUnused(userContextId) {
  return (
    tabsUsing(userContextId) === 0 &&
    lazy.ContextualIdentityService.remove(userContextId)
  );
}

/**
 * Renames the jar `userContextId` to `name`, keeping its `userContextId`
 * and data. A name is one jar's: another jar already named `name`, which
 * no tab uses, goes first with its data, and one a tab uses keeps the
 * name, and the rename is refused.
 *
 * @param {number} userContextId
 * @param {string} name
 * @returns {boolean} whether the jar is named `name`.
 */
function renameJar(userContextId, name) {
  const named = lazy.ContextualIdentityService.getPrivateIdentity(name);
  if (named?.userContextId === userContextId) {
    return true;
  }
  if (named && !removeUnused(named.userContextId)) {
    return false;
  }
  return lazy.ContextualIdentityService.update(userContextId, name, "", "");
}

/**
 * @param {object} nodes The document's nodes, by id.
 * @param {string} workspaceId
 * @returns {boolean} Whether the workspace is isolated. A node with no
 *   `isolated` reads as shared.
 */
export function isIsolated(nodes, workspaceId) {
  return nodes?.[workspaceId]?.lifecycle?.isolated === true;
}

export const SvalWorkspaceJar = {
  isIsolated,

  /**
   * The `userContextId` of the jar `workspaceId`'s tabs use, making the
   * workspace's identity when it is isolated and has none here yet.
   *
   * @param {object} nodes The document's nodes, by id.
   * @param {string|null} workspaceId
   * @returns {number}
   */
  userContextIdFor(nodes, workspaceId) {
    if (!workspaceId || !isIsolated(nodes, workspaceId)) {
      return 0;
    }
    return identityNamed(PREFIX + workspaceId);
  },

  /**
   * The `userContextId` of the jar tab `tabId` uses: its own when it is
   * isolated, its workspace's otherwise.
   *
   * @param {object} nodes The document's nodes, by id.
   * @param {string} tabId
   * @param {string|null} workspaceId The workspace the tab is in.
   * @returns {number}
   */
  userContextIdOfTab(nodes, tabId, workspaceId) {
    return isIsolated(nodes, tabId)
      ? this.tabJar(tabId)
      : this.userContextIdFor(nodes, workspaceId);
  },

  /**
   * The `userContextId` of isolated tab `tabId`'s own jar, made when this
   * device has none.
   *
   * @param {string} tabId
   * @returns {number}
   */
  tabJar(tabId) {
    return identityNamed(TAB_PREFIX + tabId);
  },

  /**
   * An empty jar for tab `tabId`, for a tab that comes back isolated and
   * signed out: a jar left by the tab's earlier life, which no pass has
   * removed yet, is removed first with its data.
   *
   * @param {string} tabId
   * @returns {number}
   */
  freshTabJar(tabId) {
    lazy.ContextualIdentityService.ensureDataReady();
    const left = lazy.ContextualIdentityService.getPrivateIdentity(
      TAB_PREFIX + tabId
    );
    if (left) {
      removeUnused(left.userContextId);
    }
    return this.tabJar(tabId);
  },

  /**
   * The `userContextId` of the jar pin `pinId`'s pages use: its own when it is
   * isolated, else `shared`, the jar of the workspace its page is open in.
   *
   * @param {{id: string, isolated?: boolean}} pin A pin from the favorites
   *   document.
   * @param {number} shared
   * @returns {number}
   */
  pinJar(pin, shared) {
    return pin.isolated ? identityNamed(PIN_PREFIX + pin.id) : shared;
  },

  /**
   * Hands isolated tab `tabId`'s own jar to pin `pinId`, cookies and site
   * data included, for a pin made from the tab (isolated tabs spec §4). The
   * pin is isolated in the favorites document and the tab's node is out of
   * the tree, or on its way out with its tab carrying no node id: a pass
   * between the two removes neither jar. The identity is renamed, so the
   * `userContextId` the page's tab is in stays the same.
   *
   * @param {string} tabId
   * @param {string} pinId
   * @returns {boolean} whether the pin has the tab's jar: false when the tab
   *   had none here, or a tab uses another jar already named for the pin.
   */
  giveTabJarToPin(tabId, pinId) {
    lazy.ContextualIdentityService.ensureDataReady();
    const found = lazy.ContextualIdentityService.getPrivateIdentity(
      TAB_PREFIX + tabId
    );
    return !!found && renameJar(found.userContextId, PIN_PREFIX + pinId);
  },

  /**
   * Hands an isolated pin's own jar, `userContextId`, to the tab its page
   * becomes, under a node id minted for the tab, which files the tab
   * isolated in that jar (`SvalTabs`). The page's tab is in the jar, so no
   * pass removes it before the tab is filed.
   *
   * @param {number} userContextId The jar the pin's page is in.
   * @returns {string|null} the tab's node id, or null when the page is in no
   *   pin's own jar.
   */
  givePinJarToTab(userContextId) {
    if (!this.identityOf(userContextId)?.pinId) {
      return null;
    }
    lazy.ContextualIdentityService.ensureDataReady();
    const tabId = crypto.randomUUID();
    return renameJar(userContextId, TAB_PREFIX + tabId) ? tabId : null;
  },

  /**
   * Hands the jar of a workspace the document no longer holds,
   * `userContextId`, to tab `tabId`, which stays open in it, cookies and site
   * data included. The identity is renamed, so the `userContextId` the tab is
   * in stays the same and its page is left as it is. The tab is filed isolated
   * in that jar (`SvalTabs`), as an isolated pin's page made a tab is
   * ({@link givePinJarToTab}).
   *
   * @param {object} nodes The document's nodes, by id.
   * @param {number} userContextId The jar the tab is in.
   * @param {string} tabId The tab's node id.
   * @returns {boolean} whether the tab has the jar: false when it is the jar
   *   of a workspace the document holds, or of no workspace, or another jar
   *   named for `tabId` is in use.
   */
  giveWorkspaceJarToTab(nodes, userContextId, tabId) {
    const owner = this.identityOf(userContextId)?.workspaceId;
    if (!owner || nodes?.[owner]) {
      return false;
    }
    lazy.ContextualIdentityService.ensureDataReady();
    return renameJar(userContextId, TAB_PREFIX + tabId);
  },

  /**
   * Whether `userContextId` is an isolated tab's or pin's own jar.
   *
   * @param {number} userContextId
   * @returns {boolean}
   */
  isOwnJar(userContextId) {
    const identity = this.identityOf(userContextId);
    return !!(identity?.tabId || identity?.pinId);
  },

  /**
   * Keeps the jar of `workspaceId`, a workspace the synced document does not
   * hold, from {@link prune} until {@link release}.
   *
   * @param {string} workspaceId
   */
  hold(workspaceId) {
    held.add(workspaceId);
  },

  /**
   * Ends a {@link hold}, and removes the workspace's jar unless a tab still
   * uses it, which a later {@link prune} removes once none does.
   *
   * @param {string} workspaceId
   */
  release(workspaceId) {
    held.delete(workspaceId);
    lazy.ContextualIdentityService.ensureDataReady();
    const found = lazy.ContextualIdentityService.getPrivateIdentity(
      PREFIX + workspaceId
    );
    if (found) {
      removeUnused(found.userContextId);
    }
  },

  /**
   * Removes the jar of every workspace that is no longer isolated here,
   * because it was deleted or stopped being isolated, on this device or
   * another. Removing a jar deletes its cookies and site data
   * (`ContextualIdentityService.remove`), so a jar a tab still uses is left
   * for a later pass: the tab is about to be reopened in its workspace's
   * current jar, and its page must not lose its data while it is on screen.
   * A workspace absent from a non-empty document was deleted, so its jar
   * goes, unless it is held ({@link hold}).
   *
   * @param {object} nodes The document's nodes, by id.
   * @returns {number} how many jars were removed.
   */
  prune(nodes) {
    // An empty document is one not read yet, or a re-key given no tree
    // (`SvalTabObserver.closeOrphanTabs`), never one with no workspace.
    if (!nodes || !Object.keys(nodes).length) {
      return 0;
    }
    // The identities load in an idle task after startup; reading them before
    // that finds none.
    lazy.ContextualIdentityService.ensureDataReady();
    let removed = 0;
    for (const id of lazy.ContextualIdentityService.getPrivateUserContextIds()) {
      const identity = this.identityOf(id);
      // A tab's jar goes once its node is gone or no longer isolated, which
      // is how closing or archiving the tab deletes its sign-ins.
      const owner = identity?.workspaceId ?? identity?.tabId;
      if (
        owner &&
        !isIsolated(nodes, owner) &&
        !held.has(owner) &&
        removeUnused(id)
      ) {
        removed++;
      }
    }
    return removed;
  },

  /**
   * Removes the jar of every pin that is no longer isolated, as {@link prune}
   * does for workspaces and tabs: unpinning or deleting an isolated pin
   * deletes its sign-ins and site data.
   *
   * @param {Array<{id: string, isolated?: boolean}>} pins Every pin of the
   *   favorites document.
   * @returns {number} how many jars were removed.
   */
  prunePins(pins) {
    lazy.ContextualIdentityService.ensureDataReady();
    const isolated = new Set(pins.filter(p => p.isolated).map(p => p.id));
    let removed = 0;
    for (const id of lazy.ContextualIdentityService.getPrivateUserContextIds()) {
      const pinId = this.identityOf(id)?.pinId;
      if (pinId && !isolated.has(pinId) && removeUnused(id)) {
        removed++;
      }
    }
    return removed;
  },

  /**
   * @param {number} userContextId
   * @returns {{workspaceId: string}|{tabId: string}|{pinId: string}|null}
   *   the workspace, tab or pin whose jar this is, or null for the default
   *   jar and every identity Sval did not make.
   */
  identityOf(userContextId) {
    if (!userContextId) {
      return null;
    }
    const name =
      lazy.ContextualIdentityService.getPrivateIdentityFromId(
        userContextId
      )?.name;
    if (name?.startsWith(PREFIX)) {
      return { workspaceId: name.slice(PREFIX.length) };
    }
    if (name?.startsWith(TAB_PREFIX)) {
      return { tabId: name.slice(TAB_PREFIX.length) };
    }
    if (name?.startsWith(PIN_PREFIX)) {
      return { pinId: name.slice(PIN_PREFIX.length) };
    }
    return null;
  },
};
