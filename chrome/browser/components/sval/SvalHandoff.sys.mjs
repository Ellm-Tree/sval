/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Goes to the tab Sval on an iPhone or iPad hands this Mac through Apple's
 * Handoff.
 *
 * The iPhone app offers the tab in front as an `app.sval.tab` activity
 * holding a `sval://tab` link (`TabHandoff.swift`), which names the tab's
 * node, its place in the tree and the page it shows.
 * `MacApplicationDelegate` passes the link on as a command line, as it does a
 * link from another app, and `SvalExternalLinks` brings it here.
 *
 * A node has the same id on every device, so the tab handed over is the tab
 * the tree holds. One the tree lacks, opened on the iPhone since the last
 * sync, is added under the iPhone's id at the iPhone's place, and the two
 * merge into one tab when they sync. The place matters because the newer
 * write to a tab's placement wins a merge, and this one is the newer. The
 * link carries the workspace and groups the tab is in as well, since a sync
 * folder can take half an hour to bring one made on the iPhone, and the ones
 * the tree lacks are added the same way.
 *
 * The link also says where on the page the iPhone was: the text at the top of
 * its screen, as a Markup Note records text (`SvalMarkupAnchors`), and the
 * share of the page above it. `SvalHandoffChild` scrolls there.
 */

import {
  GROUP,
  TAB,
  WORKSPACE,
  workspaceOfNode,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

import { clearTimeout, setTimeout } from "resource://gre/modules/Timer.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  SvalClock: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalRestore: "moz-src:///browser/components/sval/SvalRestore.sys.mjs",
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalTabRestore: "moz-src:///browser/components/sval/SvalTabRestore.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  agentLabelOf: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
});

const LINK = "sval://tab?";
/** How long a handed-over page may take to come and still be scrolled. */
const ARRIVAL_MS = 30_000;
/** How long a page may take to say whether it asks to stay. */
const UNLOAD_ANSWER_MS = 1_000;
const ID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/;

let registered = false;

/**
 * Registers the page's side, once, for web pages alone. It also says where
 * each page is read, which `SvalDirectPlaces` takes while it runs.
 */
export function registerActor() {
  if (registered) {
    return;
  }
  registered = true;
  ChromeUtils.registerWindowActor("SvalHandoff", {
    parent: {
      esModuleURI:
        "moz-src:///browser/components/sval/SvalHandoffParent.sys.mjs",
    },
    child: {
      esModuleURI:
        "moz-src:///browser/components/sval/SvalHandoffChild.sys.mjs",
      // A page's scrolls reach no actor's own listener, so each page's
      // side listens on its window once it shows, as `PrintingChild` does.
      events: { pageshow: { mozSystemGroup: true } },
    },
    messageManagerGroups: ["browsers"],
    remoteTypes: ["web", "webIsolated", "webCOOP+COEP"],
  });
}

/**
 * The workspace and groups a handed-over tab is in, outermost first, each
 * read field by field: a link from a command line may only add them.
 *
 * @param {?string} json
 * @returns {object[]} `{ id, kind, parent, name, emoji, color, transparency,
 *   isolated, before, after }` each.
 */
function containersOf(json) {
  let list;
  try {
    list = JSON.parse(json ?? "[]");
  } catch {
    return [];
  }
  if (!Array.isArray(list)) {
    return [];
  }
  const text = value => (typeof value === "string" ? value : null);
  const node = value => (ID.test(text(value) ?? "") ? value : null);
  return list
    .filter(item => item && node(item.id))
    .map(item => ({
      id: item.id,
      kind: item.kind === WORKSPACE ? WORKSPACE : GROUP,
      parent: node(item.parent),
      name: text(item.name) ?? "",
      emoji: text(item.emoji),
      color: colorOf(text(item.color)),
      transparency:
        typeof item.transparency === "number" ? item.transparency : null,
      isolated: item.isolated === true,
      before: node(item.before),
      after: node(item.after),
    }));
}

/**
 * @param {?string} color A preset's token, or a custom color's JSON.
 * @returns {string|object|null} As `setAppearance` takes it.
 */
function colorOf(color) {
  if (!color?.startsWith("{")) {
    return color;
  }
  try {
    return JSON.parse(color);
  } catch {
    return null;
  }
}

/**
 * The operations that add one container the tree lacks, under its own id,
 * with its look and its place among its siblings.
 *
 * @param {object} container From {@link containersOf}.
 * @returns {object[]}
 */
function addContainer(container) {
  const { id, kind, parent, name, isolated, before, after } = container;
  const { emoji, color, transparency } = container;
  const ops = [
    kind === WORKSPACE
      ? { kind: "addWorkspace", name, id, isolated }
      : { kind: "addGroup", parent, name, id },
  ];
  if (emoji || color || transparency !== null) {
    ops.push({ kind: "setAppearance", id, emoji, color, transparency });
  }
  if (before || after) {
    ops.push(
      kind === WORKSPACE
        ? { kind: "moveWorkspace", id, before, after }
        : { kind: "moveNode", id, newParent: parent, before, after }
    );
  }
  return ops;
}

/**
 * @param {string} spec An address from a command line.
 * @returns {{uri: nsIURI, title: string, id: ?string, parent: ?string,
 *   before: ?string, after: ?string, isolated: boolean, apart: boolean,
 *   containers: object[],
 *   place: ?{at: number, selectors: ?object[]}}|null} what a
 *   handed-over tab's link names, or null for any other address, and for a
 *   link whose page is no web page. `apart` is whether the page has sign-ins
 *   of its own on the iPhone, from an isolated tab or workspace.
 *   `containers` is the workspace and groups it is in ({@link containersOf}).
 *   `id` is null
 *   for a page that is no tab of the tree, such as a pin's.
 */
export function parseHandoff(spec) {
  if (!spec.startsWith(LINK)) {
    return null;
  }
  const params = new URLSearchParams(spec.slice(LINK.length));
  const page = URL.parse(params.get("url") ?? "");
  if (!["https:", "http:"].includes(page?.protocol)) {
    return null;
  }
  const node = name => {
    const value = params.get(name) ?? "";
    return ID.test(value) ? value : null;
  };
  const at = parseFloat(params.get("at"));
  const exact = params.get("quote");
  const place = Number.isFinite(at)
    ? {
        at: Math.min(1, Math.max(0, at)),
        selectors: exact && [
          {
            type: "TextQuoteSelector",
            exact,
            prefix: params.get("prefix") ?? "",
            suffix: params.get("suffix") ?? "",
          },
        ],
      }
    : null;
  return {
    uri: Services.io.newURI(page.href),
    title: params.get("title") ?? "",
    id: node("id"),
    parent: node("parent"),
    before: node("before"),
    after: node("after"),
    isolated: params.get("isolated") === "1",
    apart: params.get("apart") === "1",
    containers: containersOf(params.get("in")),
    place,
  };
}

/**
 * @param {object} engine
 * @returns {Promise<object>} the tree's nodes, by id.
 */
async function nodesOf(engine) {
  return (await engine.tree()).nodes ?? {};
}

/**
 * The write that leaves the tree holding the handed-over tab at its page, in
 * one batch with the workspace and groups it needs.
 *
 * @param {object} nodes
 * @param {object} handoff From {@link parseHandoff}.
 * @returns {object[]|null} the operations, none when the tree holds the tab at
 *   that page already, and null when the tab can't be filed: its place is
 *   neither in the tree nor in the link, as a new Split is not, or is one the
 *   user's own tabs never go in, a Satellite Feed or an agent's workspace.
 */
function writeFor(nodes, handoff) {
  const { uri, title, id, parent, before, after, isolated, containers } =
    handoff;
  const content = nodes[id]?.content;
  if (nodes[id]) {
    return content?.url === uri.spec
      ? []
      : [
          {
            kind: "setContent",
            id,
            name: title || uri.spec,
            url: uri.spec,
            icon: null,
          },
        ];
  }
  const missing = containers.filter(item => !nodes[item.id]);
  const added = new Set();
  let takesTabs = takesUsersTabs(nodes, parent);
  for (const { id: made, kind, parent: above } of missing) {
    if (
      kind !== WORKSPACE &&
      !added.has(above) &&
      !takesUsersTabs(nodes, above)
    ) {
      return null;
    }
    added.add(made);
    takesTabs ||= made === parent;
  }
  if (!takesTabs) {
    return null;
  }
  return [
    ...missing.flatMap(addContainer),
    {
      kind: "addTab",
      parent,
      name: title || uri.spec,
      url: uri.spec,
      id,
      before,
      after,
      isolated,
    },
  ];
}

/**
 * @param {object} nodes
 * @param {?string} id
 * @returns {boolean} whether the tree holds `id` as a place for the user's own
 *   tabs.
 */
function takesUsersTabs(nodes, id) {
  const workspace =
    nodes[id]?.kind === WORKSPACE ? id : workspaceOfNode(nodes, id);
  return (
    !!workspace &&
    nodes[id].kind !== TAB &&
    !nodes[id].source &&
    lazy.agentLabelOf(nodes, workspace) === null
  );
}

/**
 * Goes to a handed-over tab, at the page the iPhone shows.
 *
 * @param {object} handoff From {@link parseHandoff}.
 * @returns {Promise<boolean>} whether a window went to it, false for a page
 *   that opens as any link from another app instead.
 */
export async function goToHandoff(handoff) {
  const { id } = handoff;
  if (!id) {
    return false;
  }
  const win = await lazy.SvalPeek.ordinaryWindow();
  const panel = win.SvalPanel;
  await panel.started;
  const { engine } = panel;
  lazy.SvalLog.info(
    `a tab handed over: place ${!!handoff.place}, ` +
      `text ${!!handoff.place?.selectors}`
  );
  if (!engine) {
    return false;
  }
  let nodes = await nodesOf(engine);
  let ops = writeFor(nodes, handoff);
  if (!ops) {
    // Its place may have reached the folder since this Mac last synced.
    await panel.syncWithFolder();
    nodes = await nodesOf(engine);
    ops = writeFor(nodes, handoff);
  }
  if (!ops || (nodes[id] && nodes[id].kind !== TAB)) {
    return false;
  }
  if (ops.length) {
    try {
      await engine.mutate({ kind: "batch", ops, now: lazy.SvalClock.now() });
    } catch (err) {
      lazy.SvalLog.warn(
        `a handed-over tab was not filed: ${lazy.SvalLog.errorName(err)}`
      );
      return false;
    }
    // The window that shows the tab's workspace opens the tab from the tree
    // its panel last drew.
    const windows = lazy.BrowserWindowTracker.getOrderedWindows({
      private: false,
    });
    await Promise.all(windows.map(other => other.SvalPanel?.refresh()));
  }
  if (!(await panel.goToTab(id))) {
    return false;
  }
  await showPage(handoff, engine);
  return true;
}

/**
 * Asks the page `browser` shows to scroll to `place`.
 *
 * @param {object} browser
 * @param {object} place
 * @param {string} [name] The message: a scroll to `place`, or back.
 */
function sendPlace(browser, place, name = "SvalHandoff:Scroll") {
  registerActor();
  try {
    browser.browsingContext.currentWindowGlobal
      .getActor("SvalHandoff")
      .sendAsyncMessage(name, place);
  } catch (err) {
    // A page the actor has no side in, such as an error page.
    lazy.SvalLog.info(
      `a handed-over page took no scroll: ${lazy.SvalLog.errorName(err)}`
    );
  }
}

/**
 * Scrolls `tab` to `place` once the page it is opening has come. A tab that
 * closes first, or opens nothing for {@link ARRIVAL_MS}, is let go.
 *
 * @param {Window} win The tab's window.
 * @param {object} tab
 * @param {object} place
 */
function scrollOnArrival(win, tab, place) {
  const browser = tab.linkedBrowser;
  const { LOCATION_CHANGE_SAME_DOCUMENT } = Ci.nsIWebProgressListener;
  const listener = {
    onLocationChange(from, progress, request, location, flags) {
      if (
        from === browser &&
        progress.isTopLevel &&
        !(flags & LOCATION_CHANGE_SAME_DOCUMENT) &&
        location.spec !== "about:blank"
      ) {
        stop();
        sendPlace(browser, place);
      }
    },
  };
  const timer = setTimeout(() => stop(), ARRIVAL_MS);
  const stop = () => {
    clearTimeout(timer);
    if (!win.closed) {
      lazy.SvalTabBrowser.of(win).removeTabsProgressListener(listener);
    }
  };
  lazy.SvalTabBrowser.of(win).addTabsProgressListener(listener);
}

/**
 * Shows the handed-over page in its tab, at the place the iPhone had it. A
 * tab on that page already only scrolls. A tab whose page has not loaded
 * takes the tree's address, so the page this Mac last had there never loads
 * first.
 *
 * @param {object} handoff From {@link parseHandoff}.
 * @param {object} engine
 */
async function showPage(handoff, engine) {
  const { id, uri, place } = handoff;
  const node = (await nodesOf(engine))[id];
  const win = lazy.BrowserWindowTracker.getOrderedWindows({
    private: false,
  }).find(other => other.SvalPanel?.observer?.tabFor(id));
  const tab = win?.SvalPanel.observer.tabFor(id);
  if (!node || !tab) {
    return;
  }
  const { currentWindowGlobal } = tab.linkedBrowser.browsingContext ?? {};
  if (currentWindowGlobal?.documentURI?.spec === uri.spec) {
    if (place) {
      sendPlace(tab.linkedBrowser, place);
    }
    return;
  }
  if (place) {
    scrollOnArrival(win, tab, place);
  }
  if (lazy.SvalTabs.openingUrl(tab) === uri.spec) {
    return;
  }
  const { userContextId } = tab;
  if (lazy.SvalRestore.matchNode(win, tab, node, id, userContextId)) {
    return;
  }
  tab.linkedBrowser.loadURI(uri, {
    triggeringPrincipal: lazy.SvalRestore.principalOf(
      { url: uri.spec },
      userContextId
    ),
  });
}

/**
 * Scrolls `tab` to `place`: at once when it shows `url`, or once its page
 * has come. A tab being restored takes its own scroll back after its page
 * has loaded, so it goes to `place` after that, unless the user has used the
 * page since it came.
 *
 * @param {Window} win The tab's window.
 * @param {object} tab
 * @param {string} url
 * @param {object} place `{ at, selectors }`.
 */
export function scrollTab(win, tab, url, place) {
  if (lazy.SvalTabRestore.isTabRestoring(tab)) {
    scrollOnArrival(win, tab, { ...place, later: true });
    tab.addEventListener(
      "SSTabRestored",
      () => sendPlace(tab.linkedBrowser, place),
      { once: true }
    );
    return;
  }
  const { currentWindowGlobal } = tab.linkedBrowser.browsingContext ?? {};
  if (currentWindowGlobal?.documentURI?.spec === url) {
    sendPlace(tab.linkedBrowser, place);
  } else {
    scrollOnArrival(win, tab, place);
  }
}

/**
 * Opens `url`, which another device read, in `tab`, which is in front, and
 * scrolls to `place` there. A tab that would lose something by leaving its
 * page stays on it: what the user typed, sound, a call, or a page that asks
 * to stay.
 *
 * @param {Window} win The tab's window.
 * @param {object} tab
 * @param {string} url
 * @param {object} place `{ at, selectors }`.
 * @returns {Promise<boolean>} Whether the tab goes there.
 */
export async function turnTab(win, tab, url, place) {
  const { userContextId } = tab;
  const triggeringPrincipal = lazy.SvalRestore.principalOf(
    { url },
    userContextId
  );
  if (!triggeringPrincipal) {
    return false;
  }
  if (lazy.SvalTabRestore.isTabRestoring(tab)) {
    const id = lazy.SvalTabs.nodeIdOf(tab);
    const node = win.SvalPanel.nodes?.[id];
    if (
      node?.content?.url === url &&
      lazy.SvalRestore.matchNode(win, tab, node, id, userContextId)
    ) {
      scrollTab(win, tab, url, place);
      return true;
    }
    await new Promise(resolve =>
      tab.addEventListener("SSTabRestored", resolve, { once: true })
    );
  }
  const stays =
    !(await lazy.SvalFirefox.flushState(win, tab)) ||
    lazy.SvalFirefox.mustStayLoaded(tab) ||
    tab.soundPlaying ||
    !(await lazy.SvalFirefox.pageAllowsUnload(tab, UNLOAD_ANSWER_MS));
  if (stays || tab.closing || !tab.selected) {
    return false;
  }
  scrollOnArrival(win, tab, place);
  tab.linkedBrowser.loadURI(Services.io.newURI(url), { triggeringPrincipal });
  return true;
}

/**
 * Takes the page in `tab` back to where it was before {@link scrollTab}
 * moved it.
 *
 * @param {object} tab
 */
export function scrollBack(tab) {
  sendPlace(tab.linkedBrowser, null, "SvalHandoff:Back");
}

/**
 * Opens a page that has sign-ins of its own on the iPhone, and no place in
 * the tree here, in a new isolated tab, so it never loads with the sign-ins
 * the user's other tabs share.
 *
 * @param {nsIURI} uri
 * @returns {Promise<Window>} the window it opened in, in front.
 */
async function openIsolated(uri) {
  const win = await lazy.SvalPeek.ordinaryWindow();
  const tab = lazy.SvalTabBrowser.of(win).addTrustedTab(uri.spec, {
    // The jar is named for the id the tab's node takes, which files the tab
    // isolated (`SvalTabs`).
    userContextId: lazy.SvalWorkspaceJar.tabJar(crypto.randomUUID()),
  });
  lazy.SvalTabBrowser.of(win).selectedTab = tab;
  return win;
}

/**
 * Scrolls the tab a handed-over page has just opened in, in front in `win`,
 * once the page comes: a page that is no tab of the tree here.
 *
 * @param {Window} win
 * @param {object} handoff From {@link parseHandoff}.
 */
function scrollNewTab(win, handoff) {
  if (handoff.place) {
    scrollOnArrival(
      win,
      lazy.SvalTabBrowser.of(win).selectedTab,
      handoff.place
    );
  }
}

export const SvalHandoff = {
  parse: parseHandoff,
  goTo: goToHandoff,
  openIsolated,
  scrollNewTab,
};
