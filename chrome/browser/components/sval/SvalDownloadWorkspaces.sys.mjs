/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Downloads belong to the workspace whose tab started them. The Downloads
 * panel of a window lists its own workspace's by default, or every
 * workspace's with each row labelled, and the toolbar button's progress and
 * attention follow only the workspace the window shows. An agent's download
 * never opens the panel, or draws attention, in a user's window.
 *
 * The workspace id is kept on the download itself, in the properties the
 * Downloads API carries through a restart for it (`_unknownProperties`,
 * serialized by `serializeUnknownProperties` in DownloadCore.sys.mjs), so a
 * paused download comes back to its workspace. History keeps the same
 * properties with a finished download (`DownloadHistory.updateMetaData`),
 * and its record there (`HistoryDownload`) carries them. A download whose
 * workspace was deleted keeps the id, and reads as from a deleted workspace.
 */

import {
  agentLabelOf,
  switcherItemOf,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/downloads.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  workspaceChip:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  isPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalDownloadsPanel:
    "moz-src:///browser/components/sval/SvalDownloadsPanel.sys.mjs",
  SvalPrivateJars: "moz-src:///browser/components/sval/SvalPrivateJars.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  Downloads: "resource://gre/modules/Downloads.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

/** The download property the workspace id is kept in. */
export const WORKSPACE_PROPERTY = "svalWorkspace";

/**
 * The download property the origins of the sites a download came from are
 * kept in ({@link originsOf}). A download whose address names no site, such
 * as a blob: or data: one, is kept in history under its file's address
 * (`DownloadHistory.historyUrlOf`), which names no site either, so Forget
 * About This Site finds the download by these.
 */
export const FROM_PROPERTY = "svalFrom";

/**
 * What a download a tab started is recorded as when that tab cannot be
 * found: it is of no workspace, so it is listed only under All
 * workspaces, and never announced. It is never taken for the focused
 * window's, which could put an agent's download in a user's window.
 */
export const UNKNOWN_WORKSPACE = "unknown";

/** The windows whose panel lists every workspace's downloads. */
const listingAll = new WeakSet();

/** Each window's toolbar indicator data, from `indicatorDataFor`. */
const indicatorData = new WeakMap();

/**
 * The Peek each download of this session was started in, held weakly so a
 * download kept on the list keeps no closed Peek alive.
 *
 * @type {WeakMap<object, WeakRef<Window>>}
 */
const startedInPeek = new WeakMap();

/**
 * @param {object} download
 * @returns {Window|null} The Peek `download` was started in, while it stays
 *   open. A Peek handed over to a window as it closes is gone already.
 */
function peekOf(download) {
  const win = startedInPeek.get(download)?.deref();
  return win && !win.closed && !lazy.SvalPeek.isHandedOff(win) ? win : null;
}

/**
 * @param {object} download
 * @returns {string|null} The workspace that started `download`, or null for
 *   one from before Sval kept it.
 */
export function workspaceOfDownload(download) {
  const id = download?._unknownProperties?.[WORKSPACE_PROPERTY];
  return typeof id === "string" ? id : null;
}

/**
 * The browsing context whose page started a download, its top context, the
 * top's browser and its window, each null when no live context has the
 * download's id.
 *
 * @param {object} download
 * @returns {{frame: BrowsingContext|null, top: BrowsingContext|null, browser: Element|null, win: Window|null}}
 */
function startingPlace(download) {
  const contextId = download.source?.browsingContextId;
  // DownloadHistory, a toolkit module, reaches this for a download from a
  // blob: or data: address, and toolkit's own test runs have no
  // BrowserWindowTracker to load.
  if (!contextId) {
    return { frame: null, top: null, browser: null, win: null };
  }
  // A module has no `BrowsingContext` global; a window has, as
  // `DownloadUIHelper` reaches it.
  const any = lazy.BrowserWindowTracker.getTopWindow({
    allowPopups: true,
    allowFromInactiveWorkspace: true,
  });
  try {
    const frame = any?.BrowsingContext.get(contextId);
    const top = frame?.top ?? null;
    return {
      frame: frame ?? null,
      top,
      browser: top?.embedderElement ?? null,
      win: top?.topChromeWindow ?? null,
    };
  } catch {
    return { frame: null, top: null, browser: null, win: null };
  }
}

/**
 * The workspace a download starts in: the one holding the tab that started
 * it, `UNKNOWN_WORKSPACE` for a tab that cannot be found, or, for a
 * download no tab started, the one the focused window shows. A private
 * download always gets a private window's workspace.
 *
 * @param {object} download
 * @param {{top: BrowsingContext|null, browser: Element|null, win: Window|null}} place
 *   Where it started, from {@link startingPlace}.
 * @returns {string|null}
 */
function startingWorkspace(download, { top, browser, win }) {
  const contextId = download.source?.browsingContextId;
  // A private popup has no toolbar to list a download in, and a private Peek
  // no panel, so its download is the window's whose session it shares
  // (`SvalPrivateJars.windowOf`).
  if (
    download.source?.isPrivate &&
    win &&
    (!win.toolbar.visible || lazy.isPeek(win))
  ) {
    const owner = lazy.SvalPrivateJars.windowOf(
      top?.originAttributes?.userContextId
    );
    if (owner) {
      return lazy.SvalWindowWorkspace.of(owner).id;
    }
  }
  const panel = win?.SvalPanel;
  // A private download is always some private window's, or no window could
  // list it: one whose tab is gone, or that no tab started, is the focused
  // private window's.
  if (download.source?.isPrivate && !panel) {
    const front = lazy.BrowserWindowTracker.getTopWindow({
      private: true,
      allowPopups: true,
    });
    return front ? lazy.SvalWindowWorkspace.of(front).id : null;
  }
  // A Peek's page is in no workspace, so its download is no
  // workspace's either, and goes to the most recent window, as Firefox's
  // does (`windowToTell`).
  if (lazy.isPeek(win)) {
    return null;
  }
  if (contextId && !panel) {
    return UNKNOWN_WORKSPACE;
  }
  if (panel) {
    return lazy.SvalTabs.workspaceOfTab(
      win,
      lazy.SvalTabBrowser.of(win)
        ? lazy.SvalTabBrowser.of(win).getTabForBrowser(browser)
        : undefined
    );
  }
  // A private window's workspace is its session's own, which no download
  // outside it is filed under.
  const front = lazy.BrowserWindowTracker.getTopWindow({ private: false });
  return front ? lazy.SvalWindowWorkspace.of(front).id : null;
}

/**
 * The private session each private download was started in, as its jar
 * (`SvalPrivateJars`). Kept in memory alone, as the private list is.
 *
 * @type {WeakMap<object, number>}
 */
const sessions = new WeakMap();

/** Whether the ends of private sessions are followed. */
let followingSessions = false;

/**
 * The private session a private download belongs to: the one of the page
 * that started it, or, for one no live page started, the one of the private
 * window in front, which is the window that lists it.
 *
 * @param {object} download
 * @param {{top: BrowsingContext|null}} place From {@link startingPlace}.
 * @returns {number|null}
 */
function startingSession(download, { top }) {
  const jar =
    lazy.SvalPrivateJars.sessionOf(top?.originAttributes) ||
    download.source.userContextId;
  if (jar) {
    return jar;
  }
  const front = lazy.BrowserWindowTracker.getTopWindow({
    private: true,
    allowPopups: true,
  });
  return (
    (lazy.SvalTabBrowser.of(front)
      ? lazy.SvalTabBrowser.of(front).defaultUserContextId
      : undefined) ?? null
  );
}

/**
 * Ends the downloads of the private session `jar` as Gecko ends every
 * private download once the last private window has closed
 * (`DownloadObserver`'s `last-pb-context-exited`): each leaves the private
 * list and is cancelled, with what it had written so far. With "Delete
 * files downloaded in private windows" on, the files it finished go too
 * (`nsExternalHelperAppService::ExpungePrivateFiles`, which finds them gone
 * when its turn comes).
 *
 * @param {number} jar
 * @returns {Promise<void>}
 */
export async function endSession(jar) {
  const list = await lazy.Downloads.getList(lazy.Downloads.PRIVATE);
  const ended = (await list.getAll()).filter(
    download => sessions.get(download) === jar
  );
  const deleting =
    Services.prefs.getBoolPref("browser.download.enableDeletePrivate", false) &&
    Services.prefs.getBoolPref("browser.download.deletePrivate", false);
  await Promise.all(
    ended.map(async download => {
      await list.remove(download);
      await download.finalize(true).catch(() => {});
      if (deleting && download.succeeded) {
        const { path } = download.target;
        // A file opened from the download may be read-only, as Gecko makes it.
        await IOUtils.setPermissions(path, 0o600).catch(() => {});
        await IOUtils.remove(path, { ignoreAbsent: true }).catch(() => {});
      }
    })
  );
}

/**
 * Follows each private session's end, which `SvalPrivateJars` tells by
 * clearing the session's jar.
 */
function followSessions() {
  if (followingSessions) {
    return;
  }
  followingSessions = true;
  Services.obs.addObserver((subject, topic, data) => {
    let pattern = {};
    try {
      pattern = JSON.parse(data);
    } catch {}
    if (pattern.privateBrowsingId && pattern.userContextId) {
      endSession(pattern.userContextId);
    }
  }, "clear-origin-attributes-data");
}

/**
 * @param {string|null|undefined} url
 * @returns {string|null} The origin of `url`, when it is a web address.
 */
function webOrigin(url) {
  const parsed = URL.parse(url ?? "");
  return parsed && /^https?:$/.test(parsed.protocol) ? parsed.origin : null;
}

/**
 * @param {BrowsingContext|null} context
 * @returns {string|null} The web origin of the page `context` shows.
 */
function pageOrigin(context) {
  const principal = context?.currentWindowGlobal?.documentPrincipal;
  return principal?.isContentPrincipal
    ? webOrigin(principal.originNoSuffix)
    : null;
}

/**
 * The origins of every site a download came from, kept with the download
 * in {@link FROM_PROPERTY} once known, so Forget About This Site finds it
 * by any of them: its own web address and the one it was saved from
 * (`originalUrl`, as PDF.js's Save sets), the origin a blob: address
 * carries, the page of the frame that started it, the page of that frame's
 * tab, and the page its referrer names. A frame of opaque origin names no
 * site, and its tab's page does. A download no page started, such as an
 * extension's, is from no site.
 *
 * @param {object} download
 * @returns {string[]|undefined} The origins, none for no site, or undefined
 *   when a page started the download and no site of it can be found.
 */
export function originsOf(download) {
  const kept = download._unknownProperties?.[FROM_PROPERTY];
  if (Array.isArray(kept)) {
    return kept;
  }
  const source = download.source ?? {};
  const { frame, top } = startingPlace(download);
  const origins = [
    webOrigin(source.url),
    webOrigin(source.originalUrl),
    source.url?.startsWith("blob:")
      ? webOrigin(URL.parse(source.url)?.origin)
      : null,
    pageOrigin(frame),
    pageOrigin(top),
    webOrigin(source.referrerInfo?.originalReferrer?.spec),
  ].filter(Boolean);
  if (!origins.length && (source.browsingContextId || source.referrerInfo)) {
    return undefined;
  }
  download._unknownProperties ??= {};
  download._unknownProperties[FROM_PROPERTY] = [...new Set(origins)];
  return download._unknownProperties[FROM_PROPERTY];
}

/**
 * Records the workspace a download was started in, once, as it joins the
 * list, the sites it came from ({@link originsOf}), and the
 * Peek it was started in, if any. A download restored from a
 * past session keeps the workspace it has. A private download's session is
 * recorded with it.
 *
 * @param {object} download
 */
export function record(download) {
  originsOf(download);
  if (workspaceOfDownload(download) !== null) {
    return;
  }
  const place = startingPlace(download);
  if (download.source?.isPrivate) {
    const session = startingSession(download, place);
    if (session) {
      sessions.set(download, session);
      followSessions();
    }
  }
  if (lazy.isPeek(place.win)) {
    startedInPeek.set(download, new WeakRef(place.win));
  }
  const id = startingWorkspace(download, place);
  if (id !== null) {
    download._unknownProperties ??= {};
    download._unknownProperties[WORKSPACE_PROPERTY] = id;
  }
}

/**
 * @param {Window} win A browser window.
 * @param {object} download
 * @returns {boolean} Whether `download` is of the workspace `win` shows. One
 *   of this session's that started in no workspace is every workspace's. A
 *   record from history (`HistoryDownload`, which has a `placesNode`) that
 *   carries no workspace is listed under All Workspaces alone, since its
 *   download may come from an isolated workspace. A private window's
 *   workspace is its own session's (`SvalPrivateJars`), so it has only the
 *   downloads started in it, and a Peek, in no workspace, has only its own.
 */
export function inShownWorkspace(win, download) {
  if (lazy.isPeek(win)) {
    return peekOf(download) === win;
  }
  const id = workspaceOfDownload(download);
  if (id === null) {
    return (
      !lazy.PrivateBrowsingUtils.isWindowPrivate(win) && !download.placesNode
    );
  }
  return id === lazy.SvalWindowWorkspace.of(win).id;
}

/**
 * @param {Window} win
 * @param {object} download
 * @returns {boolean} Whether `win`'s panel lists `download`. A private
 *   window lists its own alone.
 */
export function listed(win, download) {
  return (
    (listingAll.has(win) && !lazy.PrivateBrowsingUtils.isWindowPrivate(win)) ||
    inShownWorkspace(win, download)
  );
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win`'s panel lists every workspace's downloads.
 */
export function listsAll(win) {
  return listingAll.has(win);
}

/**
 * Lists every workspace's downloads in `win`'s panel, or the shown
 * workspace's alone.
 *
 * @param {Window} win
 * @param {boolean} all
 */
export function listAll(win, all) {
  if (all) {
    listingAll.add(win);
  } else {
    listingAll.delete(win);
  }
  lazy.SvalDownloadsPanel.relist(win);
}

/**
 * The window `win` came to show another workspace: its panel goes back to
 * that workspace's downloads, and its toolbar button follows them.
 *
 * @param {Window} win
 */
export function workspaceShown(win) {
  listingAll.delete(win);
  lazy.SvalDownloadsPanel.relist(win);
  indicatorData.get(win)?.svalRefilter();
}

/**
 * `win`'s toolbar indicator data: one per window, made by `make` with the
 * window's filter, so its progress and attention are its workspace's.
 *
 * @param {Window} win
 * @param {(filter: Function) => object} make
 * @returns {object}
 */
export function indicatorDataFor(win, make) {
  let data = indicatorData.get(win);
  if (!data) {
    data = make(download => inShownWorkspace(win, download));
    indicatorData.set(win, data);
  }
  return data;
}

/**
 * @param {Window} win
 * @param {string|null} id
 * @returns {boolean} Whether `id` is an agent's workspace.
 */
function isAgentWorkspace(win, id) {
  return agentLabelOf(win.SvalPanel?.nodes ?? {}, id) !== null;
}

/**
 * The window to tell about `download` starting, finishing or failing: the
 * Peek it was started in while that stays open, the most recent window
 * showing its workspace, or none for an agent's download or
 * one whose workspace no window shows. A download Sval has no workspace for
 * goes to the most recent window, as Firefox's does.
 *
 * @param {object} download
 * @param {boolean} isPrivate
 * @returns {Window|null}
 */
export function windowToTell(download, isPrivate) {
  const peek = peekOf(download);
  if (peek) {
    return peek;
  }
  const id = workspaceOfDownload(download);
  const top = lazy.BrowserWindowTracker.getTopWindow({
    private: isPrivate,
    allowFromInactiveWorkspace: true,
  });
  if (id === null || !top) {
    return top;
  }
  if (id === UNKNOWN_WORKSPACE || isAgentWorkspace(top, id)) {
    return null;
  }
  return (
    lazy.BrowserWindowTracker.orderedWindows.find(
      win =>
        !win.closed &&
        lazy.PrivateBrowsingUtils.isWindowPrivate(win) === isPrivate &&
        lazy.SvalWindowWorkspace.of(win).id === id
    ) ?? null
  );
}

/**
 * What a row in `win`'s panel says it is from, under "All Workspaces".
 *
 * @param {Window} win
 * @param {object} download
 * @returns {{chip: object, kind: string, description: string}|null} null
 *   for a download Sval has no workspace for. `chip` is the Workspace's, as
 *   History's rows wear it (`SvalHistorySidebar.workspaceChip`), `kind` is
 *   "workspace", "agent", "deleted" or "unknown", and `description` says
 *   where the download is from.
 */
export function labelOf(win, download) {
  const id = workspaceOfDownload(download);
  if (id === null) {
    return null;
  }
  if (id === UNKNOWN_WORKSPACE) {
    return {
      chip: {
        name: text("downloads-unknown-workspace"),
        color: null,
        emoji: null,
        agent: false,
      },
      kind: "unknown",
      description: text("downloads-from-unknown-tab"),
    };
  }
  const chip = lazy.workspaceChip(win, id);
  let kind = "workspace";
  let description = text("downloads-from-workspace", { name: chip.name });
  if (chip.agent) {
    kind = "agent";
    description = text("downloads-from-agent-workspace", { name: chip.name });
  } else if (!switcherItemOf(win.SvalPanel?.nodes ?? {}, id, null)) {
    kind = "deleted";
    description = text("downloads-from-deleted-workspace");
  }
  return { chip, kind, description };
}

export const SvalDownloadWorkspaces = {
  WORKSPACE_PROPERTY,
  FROM_PROPERTY,
  UNKNOWN_WORKSPACE,
  originsOf,
  workspaceOfDownload,
  record,
  inShownWorkspace,
  listed,
  listsAll,
  listAll,
  workspaceShown,
  indicatorDataFor,
  windowToTell,
  labelOf,
};
