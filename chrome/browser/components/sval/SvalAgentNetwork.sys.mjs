/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The requests each agent tab's page makes, kept in the parent for
 * `list_network_requests` and `get_network_request` (agent developer tools
 * spec §4).
 *
 * One DevTools `NetworkObserver` watches for every agent tab. It sees every
 * channel of the parent, so its `ignoreChannelFunction` keeps only those
 * whose browsing context, matched by `browserId` as DevTools'
 * `NetworkUtils.matchRequest` matches a tab, is in an agent's tab: no
 * request of the user's own tabs is read. The observer hands each kept
 * request an owner, a {@link Recorded}, and calls its `add*` methods as the
 * request goes; `devtools/server/actors/network-monitor/network-event-actor.js`
 * is the owner DevTools itself gives.
 *
 * A tab keeps the requests of its current top-level page. A top-level
 * navigation and its redirects wait aside until the document they load is
 * created (`pageCreated`), and open that page's list. Bodies are decoded by
 * the observer (`NetworkResponseListener`, `decodeResponseBody`) and cut by
 * it at `MAX_BODY_CHARS` characters.
 *
 * Header values that carry the user's sign-ins are blanked when the tab's
 * Workspace was shared as the request went out, as the tree said then
 * (`SvalWorkspaceJar.isIsolated`). Their values are never kept, so a
 * Workspace made isolated later shows none of them.
 *
 * Each request made in a frame keeps the site of that frame's document, and
 * each hop of a top-level navigation its own site, so the tools leave out
 * what a frame the agent may not read sent, as a screenshot leaves such a
 * frame blank, and a redirect through a site it may not read.
 *
 * The values of the page's secret fields, which a snapshot never shows
 * (`SvalAgentSnapshot.isSecret`), reach a form's post, a form's address or a
 * page's fetch as the page sends them. `SvalAgentSecretsChild`, in every
 * document of the tab, reports each one (`noteSecrets`), and the tools
 * blank it wherever it shows in what they
 * answer (`secretMasker`). They are kept in memory with the tab's requests,
 * and go with them.
 *
 * What is kept is the site's: it goes to the agent's tool result and never
 * to a log line. A log line here carries counts and error names alone.
 */

import { onTabGone } from "moz-src:///browser/components/sval/SvalAgentTabLife.sys.mjs";
import { MASK } from "moz-src:///browser/components/sval/SvalAgentSnapshot.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  hostOf,
  hostOfPrincipal,
} from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  NetworkHelper:
    "resource://devtools/shared/network-observer/NetworkHelper.sys.mjs",
  NetworkObserver:
    "resource://devtools/shared/network-observer/NetworkObserver.sys.mjs",
  NetworkUtils:
    "resource://devtools/shared/network-observer/NetworkUtils.sys.mjs",
  agentHomeOf:
    "moz-src:///browser/components/sval/SvalAgentTabRegistry.sys.mjs",
  isIsolated: "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  latestNodes: "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
});

/** The most requests a tab keeps; the oldest go first. */
export const MAX_REQUESTS = 1000;

/** The most characters of one body kept. A longer body is kept cut. */
export const MAX_BODY_CHARS = 1024 * 1024;

/** The most characters of bodies one tab keeps; the oldest bodies go first. */
const MAX_TAB_BODY_CHARS = 20 * 1024 * 1024;

/**
 * How many dropped requests a page remembers, to count those a cursor
 * missed. A cursor older than that many drops counts at most that many.
 */
const MAX_DROPPED_REMEMBERED = MAX_REQUESTS;

/** The headers whose values are blanked in a shared Workspace (spec §2). */
const SIGN_IN_HEADERS = new Set([
  "cookie",
  "set-cookie",
  "authorization",
  "proxy-authorization",
]);

/** Form types, which `NetworkHelper.isTextMimeType` leaves out. */
const FORM_TYPES = new Set([
  "application/x-www-form-urlencoded",
  "multipart/form-data",
]);

/**
 * @param {string|null} type A MIME type, with or without parameters.
 * @returns {string|null} Its essence, lowercased.
 */
export function essenceOf(type) {
  const essence = String(type ?? "")
    .split(";")[0]
    .trim()
    .toLowerCase();
  return essence || null;
}

/**
 * @param {string|null} type
 * @returns {boolean} Whether a body of `type` is kept as text (spec §4).
 */
export function isTextType(type) {
  const essence = essenceOf(type);
  return (
    !!essence &&
    (FORM_TYPES.has(essence) || lazy.NetworkHelper.isTextMimeType(essence))
  );
}

/**
 * @param {Array<{name: string, value: string}>} headers
 * @param {boolean} blank Whether the request carried the shared jar.
 * @returns {Array<{name: string, value: string}>} `headers`, the sign-in
 *   headers' values blanked when `blank`.
 */
export function blankSignIns(headers, blank) {
  return headers.map(({ name, value }) => ({
    name,
    value: blank && SIGN_IN_HEADERS.has(name.toLowerCase()) ? "" : value,
  }));
}

/**
 * @param {string} text
 * @param {number} max
 * @returns {string} `text` cut to at most `max` code units, never between
 *   the two halves of a surrogate pair.
 */
export function cutText(text, max) {
  if (text.length <= max) {
    return text;
  }
  const code = text.charCodeAt(max - 1);
  return text.slice(0, code >= 0xd800 && code <= 0xdbff ? max - 1 : max);
}

/**
 * @param {number|string|undefined} reason A blocked reason as
 *   `NetworkUtils.getBlockedReason` gives it: an `nsILoadInfo` blocking
 *   reason, or the name of the error that ended the request.
 * @returns {string|null}
 */
function errorOf(reason) {
  if (typeof reason === "string") {
    return reason || null;
  }
  if (!reason) {
    return null;
  }
  return (
    Object.keys(Ci.nsILoadInfo).find(
      key =>
        key.startsWith("BLOCKING_REASON_") && Ci.nsILoadInfo[key] === reason
    ) ?? "BLOCKING_REASON_OTHER"
  );
}

/**
 * The browsing context a request is for, as `NetworkUtils.matchRequest`
 * finds it.
 *
 * @param {nsIChannel} channel
 * @returns {BrowsingContext|null}
 */
function contextOf(channel) {
  const { loadInfo } = channel;
  return (
    loadInfo.browsingContext ??
    loadInfo.associatedBrowsingContext ??
    lazy.NetworkHelper.getTopFrameForRequest(channel)?.browsingContext ??
    null
  );
}

/**
 * @param {BrowsingContext} bc A context in an agent's tab.
 * @returns {boolean} Whether the tab's Workspace is shared, as the tree its
 *   window last read files the tab. A tab no tree files yet counts as
 *   shared.
 */
function inSharedWorkspace(bc) {
  const browser = bc.top.embedderElement;
  if (!browser) {
    return true;
  }
  const nodes = lazy.latestNodes(browser.documentGlobal?.SvalPanel?.engine);
  return !lazy.isIsolated(nodes, lazy.agentHomeOf(browser));
}

/**
 * The site a request is judged by apart from the top-level page, as the
 * agent's tools judge whether the agent may read it (`ToolCall.mayRead`): a
 * document's own load, a frame's or each hop of a top-level navigation, by
 * the address it loads, and anything a frame sends by the frame's
 * document's principal.
 *
 * @param {nsIChannel} channel
 * @param {BrowsingContext} bc
 * @returns {{site: string|null|undefined}|null} Null for a request of the
 *   top-level page's own, which the page's answer covers. An undefined site
 *   is one Sval could not work out, which no agent may read.
 */
function ownSiteOf(channel, bc) {
  const { loadInfo } = channel;
  const ownLoad =
    loadInfo.externalContentPolicyType ===
      Ci.nsIContentPolicy.TYPE_SUBDOCUMENT ||
    lazy.NetworkUtils.isNavigationRequest(channel);
  if (!ownLoad && !bc.parent) {
    return null;
  }
  try {
    return {
      site: ownLoad
        ? hostOf(channel.URI.spec)
        : hostOfPrincipal(
            loadInfo.loadingPrincipal ?? loadInfo.triggeringPrincipal
          ),
    };
  } catch {
    return { site: undefined };
  }
}

/**
 * One request, and the owner `NetworkObserver` reports it to.
 */
class Recorded {
  /** @type {object} The tab's store. */
  tab;
  /** @type {object|null} The page list it is in; null while it waits aside. */
  list = null;
  /** Its place in its list's order of changes (`touch`). */
  update = 0;
  status = null;
  mimeType = null;
  size = null;
  fromCache = false;
  error = null;
  ended = false;
  endedAt = null;
  total = null;
  timings = null;
  responseHeaders = [];
  /** @type {object|null} */
  requestBody = null;
  /** @type {object|null} */
  responseBody = null;
  /** Characters of body this request holds toward its tab's limit. */
  bodyChars = 0;
  /** Whether its tab has dropped it. */
  gone = false;

  /**
   * @param {object} tab
   * @param {object} event `NetworkObserver`'s network event.
   * @param {nsIHttpChannel} channel
   */
  constructor(tab, event, channel) {
    this.tab = tab;
    /** Its place among the tab's requests by when each started. */
    this.order = ++tab.lastId;
    this.id = String(this.order);
    this.channelId = channel.channelId;
    this.method = channel.requestMethod;
    this.url = channel.URI.spec;
    this.type = lazy.NetworkUtils.getCauseDetails(channel).type;
    // `timestamp` is the request header's, in microseconds, when the
    // observer saw one (`NetworkObserver.#onRequestHeader`).
    this.started = event.timestamp
      ? Math.round(event.timestamp / 1000)
      : Date.now();
    const bc = contextOf(channel);
    this.blank = inSharedWorkspace(bc);
    /** The site it is judged by, or null for the top-level page's own. */
    this.own = ownSiteOf(channel, bc);
    this.requestHeaders = this.#requestHeadersOf(channel);
  }

  #requestHeadersOf(channel) {
    return blankSignIns(
      lazy.NetworkUtils.fetchRequestHeadersAndCookies(channel).headers,
      this.blank
    );
  }

  /** Moves the request after every other change in its list. */
  touch() {
    if (this.list) {
      this.update = ++this.list.lastUpdate;
    }
  }

  /**
   * @param {number|string|undefined} blockedReason
   */
  end(blockedReason) {
    if (this.ended) {
      return;
    }
    this.ended = true;
    this.endedAt = Date.now();
    this.error = errorOf(blockedReason);
    this.touch();
  }

  /**
   * @param {string|null} type
   * @param {string|undefined} text The body as decoded, perhaps already cut.
   * @param {number} size The whole body's size, for a body kept as text the
   *   characters of the whole of it.
   * @returns {object} A body as the request keeps it.
   */
  #bodyOf(type, text, size) {
    if (typeof text !== "string" || !isTextType(type)) {
      return { mimeType: essenceOf(type), size };
    }
    const kept = cutText(text, MAX_BODY_CHARS);
    return { text: kept, truncated: kept.length < Math.max(size, text.length) };
  }

  addRawHeaders({ channel }) {
    try {
      this.requestHeaders = this.#requestHeadersOf(channel);
    } catch {}
  }

  addRequestPostData({ text, size }) {
    const type = this.requestHeaders.find(
      h => h.name.toLowerCase() === "content-type"
    )?.value;
    this.requestBody = this.#bodyOf(type, text, size ?? text?.length ?? 0);
    this.tab.holdBody(this);
  }

  addResponseStart({ channel, fromCache }) {
    try {
      this.status = channel.responseStatus;
      this.fromCache ||= !!fromCache;
      this.responseHeaders = blankSignIns(
        lazy.NetworkUtils.fetchResponseHeadersAndCookies(channel).headers,
        this.blank
      );
      this.mimeType = essenceOf(channel.contentType);
    } catch {}
  }

  addCacheDetails({ fromCache }) {
    this.fromCache ||= !!fromCache;
  }

  addEventTimings(total, timings) {
    this.total = total;
    this.timings = {
      blocked: timings.blocked,
      dns: timings.dns,
      connect: timings.connect,
      tls: timings.ssl,
      send: timings.send,
      wait: timings.wait,
      receive: timings.receive,
    };
  }

  addResponseContent(content) {
    this.mimeType = essenceOf(content.mimeType) ?? this.mimeType;
    this.size = content.size ?? null;
    if (lazy.NetworkUtils.isRedirect(this.status ?? 0)) {
      return;
    }
    // `size` counts the bytes received, and a text body cut by the observer
    // says so at `addResponseContentComplete`.
    const text = content.encoding === "base64" ? undefined : content.text;
    this.responseBody = this.#bodyOf(
      this.mimeType,
      text,
      typeof text === "string" ? text.length : (content.size ?? 0)
    );
    this.tab.holdBody(this);
  }

  addResponseContentComplete({ blockedReason, truncated }) {
    if (truncated && typeof this.responseBody?.text === "string") {
      this.responseBody.truncated = true;
    }
    this.end(blockedReason);
  }

  addSecurityInfo() {}

  addResponseCache() {}

  addServerTimings() {}

  addServiceWorkerTimings() {}
}

/**
 * The owner a request gets when it could not be recorded, so the observer's
 * later calls land somewhere.
 */
const IGNORED = new Proxy({}, { get: () => () => {} });

/**
 * @returns {object} A tab's store.
 */
function createTabStore() {
  const tab = {
    /** The current page's list, or null before the tab has one. */
    list: null,
    /** The top-level navigation under way, and its redirects. */
    pending: null,
    lastId: 0,
    bodyChars: 0,
    /** @type {Map<number, Recorded>} Its requests by channel id. */
    byChannel: new Map(),
    /** The secret values its pages held, the newest last (`noteSecrets`). */
    secrets: [],

    /**
     * Counts `record`'s bodies toward the tab's limit, dropping the oldest
     * other bodies past it.
     *
     * @param {Recorded} record
     */
    holdBody(record) {
      if (record.gone) {
        return;
      }
      const chars =
        (record.requestBody?.text?.length ?? 0) +
        (record.responseBody?.text?.length ?? 0);
      tab.bodyChars += chars - record.bodyChars;
      record.bodyChars = chars;
      if (tab.bodyChars <= MAX_TAB_BODY_CHARS) {
        return;
      }
      for (const older of tab.inOrder()) {
        if (tab.bodyChars <= MAX_TAB_BODY_CHARS) {
          break;
        }
        if (older !== record && older.bodyChars) {
          tab.dropBodies(older);
        }
      }
    },

    /**
     * @param {Recorded} record
     */
    dropBodies(record) {
      for (const key of ["requestBody", "responseBody"]) {
        const body = record[key];
        if (typeof body?.text === "string") {
          record[key] = {
            mimeType: essenceOf(
              key === "responseBody"
                ? record.mimeType
                : record.requestHeaders.find(
                    h => h.name.toLowerCase() === "content-type"
                  )?.value
            ),
            size: body.text.length,
            dropped: true,
          };
        }
      }
      tab.bodyChars -= record.bodyChars;
      record.bodyChars = 0;
    },

    /**
     * @returns {Recorded[]} The tab's requests, the oldest first.
     */
    inOrder() {
      return [...(tab.list?.records ?? []), ...(tab.pending?.records ?? [])];
    },

    /**
     * @param {Recorded} record
     */
    forget(record) {
      tab.byChannel.delete(record.channelId);
      tab.bodyChars -= record.bodyChars;
      record.bodyChars = 0;
      record.list = null;
      record.gone = true;
    },

    /**
     * Keeps the tab at `MAX_REQUESTS`, dropping its oldest.
     */
    trim() {
      while (
        (tab.list?.records.length ?? 0) + (tab.pending?.records.length ?? 0) >
        MAX_REQUESTS
      ) {
        tab.dropOldest();
      }
    },

    /** Drops every request the tab keeps, counted as a cursor's `dropped`. */
    dropAll() {
      while (tab.list?.records.length || tab.pending?.records.length) {
        tab.dropOldest();
      }
    },

    dropOldest() {
      const from = tab.list?.records.length ? tab.list : tab.pending;
      const oldest = from.records.shift();
      if (from === tab.list) {
        const { dropped } = tab.list;
        dropped.push(oldest.update);
        if (dropped.length > MAX_DROPPED_REMEMBERED) {
          dropped.sort((a, b) => a - b).shift();
        }
      }
      tab.forget(oldest);
    },
  };
  return tab;
}

/**
 * @param {number} id The page's inner window id.
 * @returns {object} A page's list.
 */
function createList(id) {
  return { id, records: [], lastUpdate: 0, dropped: [] };
}

/**
 * @param {Recorded} record
 * @param {(site: string|null|undefined) => boolean} mayRead
 * @returns {boolean} Whether the agent may read `record`: one of the
 *   top-level page's own, or one whose own site it may read.
 */
function shown(record, mayRead) {
  return !record.own || mayRead(record.own.site);
}

/** @type {Set<(browserId: number) => void>} Each live recorder's drop. */
const drops = new Set();

/**
 * @type {Set<(browserId: number, values: string[]) => void>} Each live
 *   recorder's note of secret values.
 */
const secretNotes = new Set();

/**
 * The fewest characters of a secret value that is blanked. A shorter one
 * would blank common text wherever it shows.
 */
const MIN_SECRET_CHARS = 4;

/**
 * The most secret values a tab keeps. Past it the oldest goes, and with it
 * every request the tab keeps, any of which could carry it: a request is
 * never answered with a secret Sval no longer blanks.
 */
const MAX_SECRETS = 32;

/**
 * Keeps the values of secret fields a page in `browserId`'s tab holds, so
 * the tools blank them in what that tab's requests carried.
 *
 * @param {number} browserId
 * @param {string[]} values
 */
export function noteSecrets(browserId, values) {
  for (const note of secretNotes) {
    note(browserId, values);
  }
}

/**
 * @param {string[]} secrets A tab's secret values.
 * @returns {(text: string) => string} Blanks each secret in a text, as
 *   typed, as `encodeURIComponent` and a form's encoding write it, and as a
 *   JSON string writes it, with the mask a snapshot shows a filled secret
 *   field as.
 */
export function secretMasker(secrets) {
  const forms = new Set();
  for (const secret of secrets) {
    forms.add(secret);
    forms.add(encodeURIComponent(secret));
    forms.add(new URLSearchParams({ s: secret }).toString().slice(2));
    forms.add(JSON.stringify(secret).slice(1, -1));
  }
  // The longest first, so a form that holds another is blanked whole.
  const order = [...forms].sort((a, b) => b.length - a.length);
  return text => {
    for (const form of order) {
      if (text.includes(form)) {
        text = text.split(form).join(MASK);
      }
    }
    return text;
  };
}

/**
 * Drops what every recorder holds for a tab the user took out of an
 * agent's Workspace: no agent reads that tab again.
 *
 * @param {number} browserId
 */
export function forgetRecorded(browserId) {
  for (const drop of drops) {
    drop(browserId);
  }
}

/**
 * Starts recording the requests of the agents' tabs.
 *
 * @param {object} options
 * @param {(bc: BrowsingContext) => boolean} options.records Whether a
 *   request of `bc`'s is recorded: whether `bc` is in an agent's tab the
 *   agent holds.
 * @returns {{pageCreated: Function, read: Function, find: Function,
 *   close: Function}}
 */
export function createNetworkRecorder({ records }) {
  /** @type {Map<number, object>} Each tab's store, by `browserId`. */
  const tabs = new Map();

  const storeOf = browserId => {
    let tab = tabs.get(browserId);
    if (!tab) {
      tab = createTabStore();
      tabs.set(browserId, tab);
    }
    return tab;
  };

  /**
   * @param {nsIChannel} channel
   * @returns {boolean}
   */
  function recorded(channel) {
    try {
      // File and data channels are read whole by the observer, which no
      // body limit bounds, and carry nothing a server sent.
      if (!(channel instanceof Ci.nsIHttpChannel)) {
        return false;
      }
      if (channel.loadInfo.loadErrorPage) {
        return false;
      }
      const bc = contextOf(channel);
      if (!bc?.browserId || !bc.isContent) {
        return false;
      }
      if (lazy.NetworkUtils.isChannelFromSystemPrincipal(channel)) {
        return false;
      }
      return records(bc);
    } catch {
      return false;
    }
  }

  /**
   * @param {object} event
   * @param {nsIChannel} channel
   * @returns {object} The request's owner.
   */
  function began(event, channel) {
    try {
      channel.QueryInterface(Ci.nsIHttpChannel);
      const browserId = contextOf(channel)?.browserId;
      if (!browserId) {
        return IGNORED;
      }
      const tab = storeOf(browserId);
      const known = tab.byChannel.get(channel.channelId);
      if (known) {
        if (event.blockedReason !== undefined) {
          known.end(event.blockedReason);
        }
        return known;
      }
      const record = new Recorded(tab, event, channel);
      tab.byChannel.set(record.channelId, record);
      if (lazy.NetworkUtils.isNavigationRequest(channel)) {
        // A redirect is a channel of its own, whose load carries the hops
        // before it.
        if (!tab.pending || !channel.loadInfo.redirectChain.length) {
          for (const old of tab.pending?.records ?? []) {
            tab.forget(old);
          }
          tab.pending = { records: [] };
        }
        tab.pending.records.push(record);
      } else {
        // A page the tab shows again from the back-forward cache, or one
        // the user loaded while they held the tab, was created with no
        // `pageCreated` here: its first request opens its list.
        const page =
          contextOf(channel).top.currentWindowGlobal?.innerWindowId ?? 0;
        if (!tab.list || (page && tab.list.id !== page)) {
          for (const old of tab.list?.records ?? []) {
            tab.forget(old);
          }
          tab.list = createList(page);
        }
        record.list = tab.list;
        tab.list.records.push(record);
        record.touch();
      }
      tab.trim();
      if (event.blockedReason !== undefined) {
        record.end(event.blockedReason);
      }
      return record;
    } catch (err) {
      SvalLog.warn(
        `a request in an agent's tab was not recorded: ${SvalLog.errorName(err)}`
      );
      return IGNORED;
    }
  }

  const observer = new lazy.NetworkObserver({
    decodeResponseBodies: true,
    responseBodyLimit: MAX_BODY_CHARS,
    ignoreChannelFunction: channel => !recorded(channel),
    onNetworkEvent: began,
  });
  const drop = browserId => tabs.delete(browserId);
  const stopTabGone = onTabGone(drop);
  drops.add(drop);
  const note = (browserId, values) => {
    const tab = storeOf(browserId);
    const { secrets } = tab;
    for (const value of values) {
      if (typeof value !== "string" || value.length < MIN_SECRET_CHARS) {
        continue;
      }
      const at = secrets.indexOf(value);
      if (at !== -1) {
        secrets.splice(at, 1);
      }
      secrets.push(value);
      if (secrets.length > MAX_SECRETS) {
        secrets.shift();
        tab.dropAll();
      }
    }
  };
  secretNotes.add(note);

  return {
    /**
     * Starts a new list for a top-level page created in an agent's tab,
     * holding the navigation that loaded it.
     *
     * @param {WindowGlobalParent} windowGlobal
     */
    pageCreated(windowGlobal) {
      if (windowGlobal.isInitialDocument) {
        return;
      }
      const tab = storeOf(windowGlobal.browsingContext.browserId);
      for (const old of tab.list?.records ?? []) {
        tab.forget(old);
      }
      tab.list = createList(windowGlobal.innerWindowId);
      for (const record of tab.pending?.records ?? []) {
        record.list = tab.list;
        tab.list.records.push(record);
        record.touch();
      }
      tab.pending = null;
    },

    /**
     * The requests of a page that changed after `after`, in the order they
     * changed: each is listed once it starts and again once it ends.
     *
     * @param {number} browserId
     * @param {number} page The page's inner window id.
     * @param {object} options
     * @param {number} options.after
     * @param {number} options.limit
     * @param {(site: string|null|undefined) => boolean} options.mayRead
     *   Whether the agent may read a site a request is judged by.
     * @returns {{requests: Recorded[], more: boolean, dropped: number,
     *   last: number}} `last` is where a cursor stands when none is new.
     */
    read(browserId, page, { after, limit, mayRead }) {
      const list = tabs.get(browserId)?.list;
      if (list?.id !== page) {
        return { requests: [], more: false, dropped: 0, last: after };
      }
      const newer = list.records
        .filter(r => r.update > after && shown(r, mayRead))
        .sort((a, b) => a.update - b.update);
      return {
        requests: newer.slice(0, limit),
        more: newer.length > limit,
        dropped: list.dropped.filter(u => u > after).length,
        last: Math.min(after, list.lastUpdate),
      };
    },

    /**
     * @param {number} browserId
     * @param {number} page
     * @param {string} id
     * @param {(site: string|null|undefined) => boolean} mayRead As `read`
     *   takes it.
     * @returns {Recorded|null} The page's request `id`, while the tab keeps
     *   it and the agent may read the site it is judged by.
     */
    find(browserId, page, id, mayRead) {
      const list = tabs.get(browserId)?.list;
      const record =
        list?.id === page ? list.records.find(r => r.id === id) : null;
      return record && shown(record, mayRead) ? record : null;
    },

    /**
     * @param {number} browserId
     * @returns {(text: string) => string} Blanks the tab's secret values
     *   (`secretMasker`).
     */
    maskerFor(browserId) {
      return secretMasker(tabs.get(browserId)?.secrets ?? []);
    },

    close() {
      stopTabGone();
      drops.delete(drop);
      secretNotes.delete(note);
      observer.destroy();
      tabs.clear();
    },
  };
}
