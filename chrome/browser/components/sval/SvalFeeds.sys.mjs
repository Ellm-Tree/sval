/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Satellite Feeds on this device: the groups that fill themselves with a tab
 * for each item a service lists (feeds spec). A feed's definition, its
 * `source` group, syncs with the group. This module fetches each feed this
 * device holds and files its items as `local` tabs under the group, so no
 * fetch writes to the shared folder and no two devices fight over an item.
 *
 * What a feed needs on this device alone lives in the profile's
 * `sval-feeds.json`, keyed by feed id: which item each tab is, the items the
 * user closed, the items opened here, the feed's status, its website's icon
 * and the validators of its last response. A token or password lives in the system store, one
 * entry per feed, and never syncs.
 *
 * A failed fetch changes nothing in the tree (feeds spec, "Rules"). Only a
 * fetch that succeeds adds, removes or reorders items, in one batch.
 */

import { SvalProcessInstance } from "moz-src:///browser/components/sval/SvalEngine.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import { writeJSONAtomic } from "moz-src:///browser/components/sval/SvalJSONFile.sys.mjs";
import {
  childrenByParent,
  workspaceOfNode,
} from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import {
  ITEM_LIMIT,
  Outcome,
  itemsFrom,
  pauseFrom,
  requestFor,
  rssSite,
  signedOutAnswer,
  siteFor,
} from "moz-src:///browser/components/sval/SvalFeedServices.sys.mjs";

/** Where Necko shows the parent each HTTP response, a page's among them. */
const RESPONSE_TOPIC = "http-on-examine-response";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  NetUtil: "resource://gre/modules/NetUtil.sys.mjs",
  NETWORK_UP: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  SvalClock: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  WAKE_TOPIC: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  blobAsDataURL: "moz-src:///toolkit/modules/FaviconUtils.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  getMozRemoteImageURL: "moz-src:///toolkit/modules/FaviconUtils.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalSecretStore: "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs",
  SvalWorkspaceJar:
    "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs",
  latestNodes: "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
  onTree: "moz-src:///browser/components/sval/SvalTreeSnapshot.sys.mjs",
});

/** A feed's status, as its row shows it (feeds spec §1.3, §4). */
export const FeedStatus = Object.freeze({
  OK: "ok",
  SIGNED_OUT: "signed-out",
  OFFLINE: "offline",
  SERVICE_ERROR: "service-error",
});

/** Told, with a feed's id as its data, when what its rows show changes. */
export const FEEDS_CHANGED_TOPIC = "sval-feeds-changed";

/**
 * Whether a new RSS feed hides each post once it is read: the default the
 * dialog's toggle starts at. Each feed keeps its own choice in its source.
 */
export const HIDE_READ_PREF = "browser.sval.feeds.hideRead";

/** The largest response a feed reads (feeds spec §3). */
export const MAX_RESPONSE_BYTES = 5 * 1024 * 1024;

/**
 * How long a request may take. Necko times out only a response it waits for
 * over TCP (`network.http.response.timeout`), so an HTTP/3 request can stay
 * open for as long as its connection does.
 */
const REQUEST_TIMEOUT_MS = 30 * 1000;

const STATE_FILE = "sval-feeds.json";
const SECRET_PREFIX = "feed-token:";
const MINUTE_MS = 60 * 1000;
/** The longest a feed waits for its next fetch. */
const LONGEST_WAIT_MS = 24 * 60 * MINUTE_MS;

/** How long a feed's website's icon is kept before it is fetched again. */
const ICON_AGE_MS = 7 * 24 * 60 * MINUTE_MS;
/** The side a website's icon is kept at, in pixels. */
const ICON_SIZE = 64;
/** The largest icon read. */
const MAX_ICON_BYTES = 1024 * 1024;
/** The most icons a page names that are tried before `/favicon.ico`. */
const MAX_NAMED_ICONS = 2;

/**
 * A response's text, in the encoding the response names: the charset of
 * its Content-Type, which RFC 7303 makes outrank an XML document's own, or
 * else the encoding its XML declaration names, or else UTF-8.
 *
 * @param {Uint8Array} bytes
 * @param {string} charset The Content-Type's charset, or "".
 * @returns {string}
 */
function textOf(bytes, charset) {
  // Read as ASCII, as every ASCII-compatible encoding writes it.
  const head = String.fromCharCode(...bytes.subarray(0, 256));
  const declared =
    /^\s*<\?xml[^>]*\bencoding\s*=\s*["']([A-Za-z0-9._-]+)["']/.exec(head)?.[1];
  try {
    return new TextDecoder(charset || declared || "utf-8").decode(bytes);
  } catch {
    // A label TextDecoder does not know.
    return new TextDecoder().decode(bytes);
  }
}

/**
 * Reads `url` with the cookies of the jar `userContextId` names.
 *
 * Resolves with the response's status, headers and text whatever the
 * status, and rejects only when there is no response to read: no
 * connection, one past `MAX_RESPONSE_BYTES`, one that took longer than
 * `timeoutMs`, or a request `signal` cancelled.
 *
 * @param {string} url
 * @param {object} options
 * @param {object} options.headers Request headers.
 * @param {number} options.userContextId The jar whose cookies go with it.
 * @param {AbortSignal} [options.signal] Cancels the request.
 * @param {number} [options.timeoutMs]
 * @param {boolean} [options.anonymous] Sends and keeps no cookies.
 * @param {?string} [options.iconOf] The page `url` is the icon of, for a
 *   request made as that page's own.
 * @returns {Promise<{status: number, headers: Headers, text: string,
 *   bytes: Uint8Array, url: string}>} `url` is where redirects led.
 */
export function fetchSource(
  url,
  {
    headers,
    userContextId,
    signal = null,
    timeoutMs = REQUEST_TIMEOUT_MS,
    anonymous = false,
    iconOf = null,
  }
) {
  return new Promise((resolve, reject) => {
    if (!/^https?:/i.test(url)) {
      reject(new Error("bad address"));
      return;
    }
    let channel;
    try {
      // The feed reads as a tab of its Workspace would, so a feed behind a
      // sign-in the user made in that Workspace answers: the request is
      // the feed's own origin's, in the Workspace's jar, and the cookie
      // service sends that jar's cookies for it.
      const uri = Services.io.newURI(url);
      const principal = Services.scriptSecurityManager.createContentPrincipal(
        iconOf ? Services.io.newURI(iconOf) : uri,
        { userContextId }
      );
      channel = lazy.NetUtil.newChannel({
        uri,
        loadingPrincipal: principal,
        securityFlags:
          Ci.nsILoadInfo.SEC_ALLOW_CROSS_ORIGIN_SEC_CONTEXT_IS_NULL,
        contentPolicyType: iconOf
          ? Ci.nsIContentPolicy.TYPE_INTERNAL_IMAGE_FAVICON
          : Ci.nsIContentPolicy.TYPE_OTHER,
      }).QueryInterface(Ci.nsIHttpChannel);
    } catch {
      reject(new Error("bad address"));
      return;
    }
    // A load from no document gets cookie settings that refuse every
    // cookie (`nsICookieJarSettings.cookieBehavior`). Settings for the
    // feed's own address make it the first party, as a tab at that address
    // is, which is how `ext-downloads` reads with a site's cookies.
    const cookieJarSettings = Cc[
      "@mozilla.org/cookieJarSettings;1"
    ].createInstance(Ci.nsICookieJarSettings);
    cookieJarSettings.initWithURI(channel.loadInfo.loadingPrincipal.URI, false);
    channel.loadInfo.cookieJarSettings = cookieJarSettings;
    // The feed's own validators make the request conditional, so the HTTP
    // cache is kept out of it: an answer from the cache would hide a 304.
    channel.loadFlags |=
      Ci.nsIRequest.LOAD_BYPASS_CACHE | Ci.nsIRequest.INHIBIT_CACHING;
    if (anonymous) {
      channel.loadFlags |= Ci.nsIRequest.LOAD_ANONYMOUS;
    }
    for (const [name, value] of Object.entries(headers)) {
      channel.setRequestHeader(name, value, false);
    }
    // A token is for the server it was entered for, and a redirect would
    // carry it on to another.
    if ("Authorization" in headers) {
      channel.redirectionLimit = 0;
    }
    const chunks = [];
    let size = 0;
    let tooLarge = false;
    let timer = null;
    // Rejects here because a channel suspended inside Necko holds back its
    // `onStopRequest` after a cancel.
    const giveUp = reason => {
      reject(new Error(reason));
      channel.cancel(Cr.NS_BINDING_ABORTED);
    };
    const onAbort = () => giveUp("cancelled");
    const finished = () => {
      lazy.clearTimeout(timer);
      signal?.removeEventListener("abort", onAbort);
    };
    channel.asyncOpen({
      onStartRequest(request) {
        // After a redirect the answer is on a channel of its own.
        channel = request.QueryInterface(Ci.nsIHttpChannel);
        // A channel that failed before any response has no response head,
        // and `contentLength` throws; onStopRequest reports the failure.
        if (
          Components.isSuccessCode(request.status) &&
          channel.contentLength > MAX_RESPONSE_BYTES
        ) {
          tooLarge = true;
          request.cancel(Cr.NS_BINDING_ABORTED);
        }
      },
      onDataAvailable(request, stream, offset, count) {
        const data = lazy.NetUtil.readInputStream(stream, count);
        if (tooLarge) {
          return;
        }
        size += count;
        if (size > MAX_RESPONSE_BYTES) {
          tooLarge = true;
          request.cancel(Cr.NS_BINDING_ABORTED);
          return;
        }
        chunks.push(new Uint8Array(data));
      },
      onStopRequest(request, status) {
        finished();
        if (tooLarge) {
          reject(new Error("response too large"));
          return;
        }
        if (!Components.isSuccessCode(status)) {
          reject(new Error("network error"));
          return;
        }
        const responseHeaders = new Headers();
        let responseStatus;
        try {
          responseStatus = channel.responseStatus;
          channel.visitResponseHeaders({
            visitHeader(name, value) {
              responseHeaders.append(name, value);
            },
          });
        } catch {
          reject(new Error("no response"));
          return;
        }
        const body = new Uint8Array(size);
        let at = 0;
        for (const chunk of chunks) {
          body.set(chunk, at);
          at += chunk.byteLength;
        }
        resolve({
          status: responseStatus,
          headers: responseHeaders,
          text: textOf(body, channel.contentCharset),
          bytes: body,
          url: channel.URI.spec,
        });
      },
    });
    timer = lazy.setTimeout(() => giveUp("timed out"), timeoutMs);
    signal?.addEventListener("abort", onAbort, { once: true });
  });
}

/**
 * The icons `page`'s HTML names, the best for a tab's row first: one that
 * scales, then the smallest at least as large as the row draws on a dense
 * screen, then the rest.
 *
 * @param {string} html
 * @param {string} page The page's address, which a relative one is read
 *   against.
 * @returns {string[]}
 */
export function iconsNamed(html, page) {
  const rank = link => {
    if (
      link.type === "image/svg+xml" ||
      /\.svg($|\?)/i.test(link.getAttribute("href"))
    ) {
      return 0;
    }
    const size = parseInt(link.getAttribute("sizes"), 10) || 0;
    return size >= 32 ? size : 10_000 - size;
  };
  const doc = new DOMParser().parseFromString(html, "text/html");
  return [...doc.querySelectorAll('link[rel~="icon" i][href]')]
    .filter(link => !/dark/i.test(link.getAttribute("media") ?? ""))
    .sort((a, b) => rank(a) - rank(b))
    .map(link => URL.parse(link.getAttribute("href"), page)?.href)
    .filter(url => /^(https?|data):/i.test(url ?? ""));
}

/**
 * The image in `url` as a PNG `ICON_SIZE` pixels a side. A site's image is
 * never decoded in this process: `moz-remote-image:` decodes it in a content
 * process and answers with one Gecko encoded.
 *
 * @param {string} url A `data:` address.
 * @returns {Promise<string>} A `data:` address. Rejects when `url` holds no
 *   image.
 */
function drawnIcon(url) {
  return new Promise((resolve, reject) => {
    lazy.NetUtil.asyncFetch(
      {
        uri: lazy.getMozRemoteImageURL(url, { size: ICON_SIZE }),
        loadUsingSystemPrincipal: true,
        contentPolicyType: Ci.nsIContentPolicy.TYPE_INTERNAL_IMAGE,
      },
      (stream, status) => {
        if (!Components.isSuccessCode(status)) {
          reject(new Error("not an image"));
          return;
        }
        try {
          const png = lazy.NetUtil.readInputStream(stream, stream.available());
          resolve(lazy.blobAsDataURL(new Blob([png], { type: "image/png" })));
        } catch (err) {
          reject(err);
        }
      }
    );
  });
}

/**
 * The icon of the website at `page`: one the page names, else its
 * `/favicon.ico`. The requests carry no cookies, and the feed's token or
 * password never goes with them.
 *
 * @param {string} page
 * @param {object} options
 * @param {number} options.userContextId The jar of the feed's Workspace.
 * @param {Function} [options.draw] `drawnIcon`, or a test's stand-in.
 * @returns {Promise<?string>} A `data:` address, or null when the website
 *   has none. Rejects when the website can't be reached.
 */
export async function fetchSiteIcon(page, { userContextId, draw = drawnIcon }) {
  const options = { headers: {}, userContextId, anonymous: true };
  const { text, url: landed } = await fetchSource(page, options);
  const candidates = [
    ...iconsNamed(text, landed).slice(0, MAX_NAMED_ICONS),
    new URL("/favicon.ico", landed).href,
  ];
  for (const candidate of candidates) {
    try {
      if (candidate.startsWith("data:")) {
        return await draw(candidate);
      }
      const { status, headers, bytes } = await fetchSource(candidate, {
        ...options,
        iconOf: landed,
      });
      if (status !== 200 || !bytes.length || bytes.length > MAX_ICON_BYTES) {
        continue;
      }
      const type = headers.get("content-type") ?? "";
      return await draw(await lazy.blobAsDataURL(new Blob([bytes], { type })));
    } catch {
      // Refused, blocked or no image: the next one may do.
    }
  }
  return null;
}

/**
 * The batch that makes feed `feedId`'s tabs show `items`, and the feed's
 * record of which tab is which item once it lands.
 *
 * A tab the record names that the tree no longer holds was closed by the
 * user, which dismisses its item while the service still lists it. A
 * dismissed item leaves the list once the service stops listing it, so the
 * list never outgrows the feed. An empty list prunes nothing, since an
 * expired sign-in can look like one. While the feed shows what it hides,
 * a dismissed item gets its tab back and stays on the list.
 *
 * When the tabs already stand in the order asked, only what changed is
 * written. Otherwise every item is placed after the one before it, in the
 * service's order.
 *
 * Every item is a `local` tab, so anything else in the feed came from a
 * build that shows a feed as an ordinary group. It moves out to just after
 * the feed, in its order, and is never removed (feeds spec §1.3).
 *
 * @param {object} nodes The tree's nodes, by id.
 * @param {string} feedId
 * @param {Array<object>} items From `itemsFrom`, newest first.
 * @param {object} record The feed's record: `{ items, dismissed,
 *   showHidden }`.
 * @param {() => string} newId Mints a node id.
 * @returns {{ops: Array<object>, items: object, dismissed: string[]}}
 */
export function reconcile(nodes, feedId, items, record, newId) {
  const listed = new Set(items.map(item => item.key));
  const dismissed = new Set(
    items.length
      ? (record.dismissed ?? []).filter(key => listed.has(key))
      : (record.dismissed ?? [])
  );
  const byParent = childrenByParent(nodes);
  const inFeed = byParent.get(feedId) ?? [];
  const isItem = id =>
    nodes[id].kind === "tab" && nodes[id].content?.local === true;
  const tabs = new Set(inFeed.filter(isItem));
  const strays = inFeed.filter(id => !isItem(id));
  for (const [key, { node }] of Object.entries(record.items ?? {})) {
    if (!tabs.has(node) && listed.has(key)) {
      dismissed.add(key);
    }
  }

  const kept = {};
  const order = [];
  for (const item of items) {
    if (dismissed.has(item.key) && !record.showHidden) {
      continue;
    }
    const known = record.items?.[item.key]?.node;
    const id = tabs.has(known) ? known : newId();
    kept[item.key] = {
      node: id,
      detail: item.detail,
      title: item.title,
      url: item.url,
    };
    order.push({ id, item, added: id !== known });
  }

  const ops = [];
  const outside = nodes[feedId].placement?.parent;
  const siblings = byParent.get(outside) ?? [];
  const after = siblings[siblings.indexOf(feedId) + 1] ?? null;
  let placed = feedId;
  for (const id of strays) {
    ops.push({
      kind: "moveNode",
      id,
      newParent: outside,
      before: placed,
      after,
    });
    placed = id;
  }
  const keptIds = new Set(order.map(({ id }) => id));
  for (const id of tabs) {
    if (!keptIds.has(id)) {
      ops.push({ kind: "remove", id });
    }
  }

  // The tabs already stand in order when those staying keep their order and
  // every new one comes after them: then each new tab is added after the
  // one before it. Any other change places every item after the one before
  // it, the first with no neighbour, which every other item then follows.
  const standing = (childrenByParent(nodes).get(feedId) ?? []).filter(id =>
    keptIds.has(id)
  );
  const firstAdded = order.findIndex(entry => entry.added);
  const appendOnly =
    standing.join() ===
      order
        .filter(entry => !entry.added)
        .map(({ id }) => id)
        .join() &&
    (firstAdded === -1 || order.slice(firstAdded).every(entry => entry.added));

  let previous = null;
  for (const { id, item, added } of order) {
    const before = previous;
    previous = id;
    if (added) {
      ops.push({
        kind: "addTab",
        parent: feedId,
        name: item.title,
        url: item.url,
        id,
        before,
        local: true,
      });
      continue;
    }
    // Only a change in what the service lists rewrites the tab: the page's
    // own title, or where the user went in it, stays.
    const content = nodes[id].content ?? {};
    const filed = record.items?.[item.key];
    if (filed?.title !== item.title || filed?.url !== item.url) {
      ops.push({
        kind: "setContent",
        id,
        name: item.title,
        url: item.url,
        icon: content.url === item.url ? (content.icon ?? null) : null,
        local: true,
      });
    }
    if (!appendOnly) {
      ops.push({ kind: "moveNode", id, newParent: feedId, before });
    }
  }
  return { ops, items: kept, dismissed: [...dismissed] };
}

/**
 * The feeds the tree holds: each group with a source, by id.
 *
 * @param {object} nodes
 * @returns {Map<string, object>} feed id to its source.
 */
export function feedsOf(nodes) {
  const feeds = new Map();
  for (const [id, node] of Object.entries(nodes ?? {})) {
    if (node.kind === "group" && node.source) {
      feeds.set(id, node.source);
    }
  }
  return feeds;
}

/** This device's feeds over the profile's engine. */
export class Feeds {
  #engine;
  #fetch;
  #fetchIcon;
  #statePath;
  /** feed id to its record: see `reconcile` and the module comment. */
  #state = {};
  #timers = new Map();
  #sources = new Map();
  /** feed id to the fetch running for it. */
  #busy = new Map();
  /** feed id to what cancels the request running for it. */
  #cancels = new Map();
  /**
   * feed id to the item whose page its service turned away for want of a
   * browser sign-in, held until one of its items opens (feeds spec §4).
   */
  #signInItem = new Map();
  /** feed id to the fetch asked for while one ran, which runs after it. */
  #again = new Map();
  /** The feeds whose fetch to come the user asked for (`refresh`). */
  #askedAgain = new Set();
  /** Writes this device's records, one after another. */
  #writes = new SvalSerialQueue("writing feed records");
  /**
   * Files items, one feed's list at a time: two filings that read the tree
   * before either wrote would each add the same item.
   */
  #filings = new SvalSerialQueue("filing feed items");
  /** feed id to the fetch of its website's icon running for it. */
  #iconFetches = new Map();
  /** Takes a removed feed's items out of the tree. */
  #removals = new SvalSerialQueue("removing feed items");
  #stopped = false;
  #listener = engine => {
    if (engine === this.#engine) {
      this.#noteTree();
    }
  };

  /**
   * @param {object} engine The profile's engine.
   * @param {object} [options]
   * @param {Function} [options.fetch] `fetchSource`, or a test's stand-in.
   * @param {Function} [options.fetchIcon] `fetchSiteIcon`, or a test's
   *   stand-in.
   * @param {string} [options.statePath] Where this device's records live.
   */
  constructor(engine, options = {}) {
    this.#engine = engine;
    this.#fetch = options.fetch ?? fetchSource;
    this.#fetchIcon = options.fetchIcon ?? fetchSiteIcon;
    this.#statePath =
      options.statePath ?? PathUtils.join(PathUtils.profileDir, STATE_FILE);
  }

  async start() {
    try {
      this.#state = (await IOUtils.readJSON(this.#statePath))?.feeds ?? {};
    } catch (err) {
      if (err.name !== "NotFoundError") {
        lazy.SvalLog.warn(
          `feed records unreadable, starting empty: ${lazy.SvalLog.errorName(err)}`
        );
      }
      this.#state = {};
    }
    lazy.onTree(this.#listener);
    Services.obs.addObserver(this, lazy.WAKE_TOPIC);
    for (const topic of lazy.NETWORK_UP.keys()) {
      Services.obs.addObserver(this, topic);
    }
    Services.obs.addObserver(this, RESPONSE_TOPIC);
    await this.#engine.tree();
    this.#noteTree();
  }

  stop() {
    this.#stopped = true;
    for (const timer of this.#timers.values()) {
      lazy.clearTimeout(timer);
    }
    this.#timers.clear();
    Services.obs.removeObserver(this, lazy.WAKE_TOPIC);
    for (const topic of lazy.NETWORK_UP.keys()) {
      Services.obs.removeObserver(this, topic);
    }
    Services.obs.removeObserver(this, RESPONSE_TOPIC);
  }

  observe(subject, topic, data) {
    if (topic === RESPONSE_TOPIC) {
      this.#noteItemPage(subject);
      return;
    }
    const up = lazy.NETWORK_UP.get(topic);
    if (topic === lazy.WAKE_TOPIC || (up && data === up)) {
      this.refreshAll();
    }
  }

  /**
   * Follows the answer to a page load of a token feed's item: the service
   * turning the browser away marks the feed until one of its items opens.
   * The page's own response is read, so no request is made.
   *
   * @param {nsISupports} subject The response's channel.
   */
  #noteItemPage(subject) {
    let channel;
    try {
      channel = subject.QueryInterface(Ci.nsIHttpChannel);
    } catch {
      return;
    }
    if (
      channel.loadInfo?.externalContentPolicyType !==
      Ci.nsIContentPolicy.TYPE_DOCUMENT
    ) {
      return;
    }
    const url = channel.URI.spec;
    for (const [feedId, record] of Object.entries(this.#state)) {
      const source = this.#sources.get(feedId);
      if (!source || source.service === "rss") {
        continue;
      }
      const item = Object.values(record.items ?? {}).find(
        each => each.url === url
      );
      if (!item) {
        continue;
      }
      let status;
      let location = null;
      try {
        status = channel.responseStatus;
        location = channel.getResponseHeader("Location");
      } catch {
        // No `Location`: the answer is the page itself.
      }
      if (status === undefined) {
        return;
      }
      if (signedOutAnswer(source, status, location)) {
        this.#signInItem.set(feedId, item.node);
        this.#changed(feedId);
      } else if (
        status >= 200 &&
        status < 300 &&
        this.#signInItem.delete(feedId)
      ) {
        this.#changed(feedId);
      }
      return;
    }
  }

  /** Fetches every feed now: on waking and when the network returns. */
  refreshAll() {
    for (const id of this.#sources.keys()) {
      this.refresh(id);
    }
  }

  /**
   * Fetches feed `feedId` now, as Refresh does. Asked while a fetch runs,
   * it fetches again once that one ends, since the source or the sign-in
   * may have changed since that one began. One the user asks for cancels
   * the running request first, so a request that hangs never holds up
   * Refresh or Try Again.
   *
   * A pause a service asked for holds every fetch but one the user asks
   * for, with Refresh or Try Again.
   *
   * @param {string} feedId
   * @param {object} [options]
   * @param {boolean} [options.asked] Whether the user asked for it.
   * @returns {Promise<void>}
   */
  refresh(feedId, { asked = false } = {}) {
    const running = this.#busy.get(feedId);
    if (running) {
      if (asked) {
        this.#askedAgain.add(feedId);
        this.#cancels.get(feedId)?.abort();
      }
      let again = this.#again.get(feedId);
      if (!again) {
        again = running.then(() => {
          this.#again.delete(feedId);
          return this.refresh(feedId, {
            asked: this.#askedAgain.delete(feedId),
          });
        });
        this.#again.set(feedId, again);
      }
      return again;
    }
    const source = this.#sources.get(feedId);
    if (this.#stopped || !source) {
      return Promise.resolve();
    }
    const done = (async () => {
      try {
        await this.#fetchFeed(feedId, source, asked);
      } catch (err) {
        lazy.SvalLog.warn(
          `feed ${feedId} not refreshed: ${lazy.SvalLog.errorName(err)}`
        );
      } finally {
        this.#busy.delete(feedId);
        this.#schedule(feedId);
        this.#changed(feedId);
      }
    })();
    this.#busy.set(feedId, done);
    this.#changed(feedId);
    return done;
  }

  /**
   * What feed `feedId`'s row shows of it.
   *
   * @param {string} feedId
   * @returns {{status: ?string, updatedAt: ?number, busy: boolean,
   *   signInItem: ?string}} `signInItem` is the item whose page its service
   *   turned away for want of a browser sign-in.
   */
  statusOf(feedId) {
    const record = this.#state[feedId];
    return {
      status: record?.status ?? null,
      updatedAt: record?.updatedAt ?? null,
      busy: this.#busy.has(feedId),
      signInItem: this.#signInItem.get(feedId) ?? null,
    };
  }

  /**
   * What item tab `tabId` in feed `feedId` shows of its item: its second
   * line, and whether it has been opened on this device.
   *
   * @param {string} feedId
   * @param {string} tabId
   * @returns {?{detail: string, unread: boolean}}
   */
  itemOf(feedId, tabId) {
    const record = this.#state[feedId];
    for (const [key, item] of Object.entries(record?.items ?? {})) {
      if (item.node === tabId) {
        return {
          detail: item.detail ?? "",
          title: item.title ?? "",
          url: item.url,
          unread: !(record.opened ?? []).includes(key),
        };
      }
    }
    return null;
  }

  /**
   * Notes that item tab `tabId` was opened here, which clears its unread
   * dot.
   *
   * @param {string} feedId
   * @param {string} tabId
   */
  markOpened(feedId, tabId) {
    const record = this.#state[feedId];
    const key = Object.entries(record?.items ?? {}).find(
      ([, item]) => item.node === tabId
    )?.[0];
    if (!key || (record.opened ?? []).includes(key)) {
      return;
    }
    record.opened = [...(record.opened ?? []), key];
    this.#save();
    this.#changed(feedId);
  }

  /**
   * Notes that the user left item tab `tabId` after opening it, which is
   * reading it. On an RSS feed that hides what is read, the item leaves the
   * feed as a closed one does (feeds spec §1.3).
   *
   * @param {string} feedId
   * @param {string} tabId
   * @returns {boolean} Whether the caller closes the item's tab.
   */
  markRead(feedId, tabId) {
    const source = this.#sources.get(feedId);
    const record = this.#state[feedId];
    const key = this.#keyOf(record, tabId);
    if (!key || source?.service !== "rss" || !source.hide_read) {
      return false;
    }
    if (!(record.dismissed ?? []).includes(key)) {
      record.dismissed = [...(record.dismissed ?? []), key];
      this.#save();
      this.#changed(feedId);
    }
    return !record.showHidden;
  }

  /**
   * @param {string} feedId
   * @returns {boolean} Whether the feed's read posts leave it: an RSS feed
   *   that hides them, while it isn't showing what it hides.
   */
  hidesRead(feedId) {
    const source = this.#sources.get(feedId);
    return (
      source?.service === "rss" &&
      !!source.hide_read &&
      !this.#state[feedId]?.showHidden
    );
  }

  /**
   * Mark as Unread on an item: its dot comes back, and an item the feed
   * hid comes back into it.
   *
   * @param {string} feedId
   * @param {string} tabId
   */
  markUnread(feedId, tabId) {
    const record = this.#state[feedId];
    const key = this.#keyOf(record, tabId);
    if (!key) {
      return;
    }
    record.opened = (record.opened ?? []).filter(k => k !== key);
    record.dismissed = (record.dismissed ?? []).filter(k => k !== key);
    this.#save();
    this.#changed(feedId);
  }

  /**
   * @param {string} feedId
   * @returns {boolean} Whether the feed shows the items it hides.
   */
  showsHidden(feedId) {
    return !!this.#state[feedId]?.showHidden;
  }

  /**
   * Show Hidden Items: the feed shows, or hides again, the items the user
   * read or closed while the service still lists them. This device's
   * choice alone.
   *
   * @param {string} feedId
   * @param {boolean} show
   */
  setShowHidden(feedId, show) {
    const record = (this.#state[feedId] ??= {});
    record.showHidden = show;
    this.#save();
    this.#refile(feedId);
    this.#changed(feedId);
  }

  /**
   * @param {string} feedId
   * @returns {?string} The page the feed comes from, for finding an item
   *   the feed no longer shows: an RSS feed's site, or the service's own
   *   search for what the feed shows.
   */
  siteOf(feedId) {
    const source = this.#sources.get(feedId);
    if (!source) {
      return null;
    }
    return siteFor(source, this.#state[feedId]?.site ?? null);
  }

  /**
   * @param {string} feedId
   * @returns {?string} The feed's website's icon as a `data:` address, which
   *   an item with no icon of its own shows.
   */
  iconOf(feedId) {
    return this.#state[feedId]?.icon?.image ?? null;
  }

  /**
   * Fetches the icon of feed `feedId`'s website when this device has none
   * for it or has had one for `ICON_AGE_MS`. A website that has no icon is
   * asked again as late. One that can't be reached is asked again at the
   * feed's next fetch.
   *
   * @param {string} feedId
   */
  #learnIcon(feedId) {
    const site = this.siteOf(feedId);
    const kept = this.#state[feedId]?.icon;
    if (
      this.#stopped ||
      !site ||
      this.#iconFetches.has(feedId) ||
      (kept?.site === site && Date.now() - kept.at < ICON_AGE_MS)
    ) {
      return;
    }
    const done = (async () => {
      try {
        const nodes =
          lazy.latestNodes(this.#engine) ?? (await this.#engine.tree()).nodes;
        const image = await this.#fetchIcon(site, {
          userContextId: lazy.SvalWorkspaceJar.userContextIdFor(
            nodes,
            workspaceOfNode(nodes, feedId)
          ),
        });
        // The feed can go, or name another website, while its icon loads.
        const record = this.#state[feedId];
        if (!this.#stopped && record && this.siteOf(feedId) === site) {
          record.icon = { site, image, at: Date.now() };
          this.#save();
          this.#changed(feedId);
        }
      } catch (err) {
        lazy.SvalLog.info(
          `feed ${feedId} icon not fetched: ${lazy.SvalLog.errorName(err)}`
        );
      } finally {
        this.#iconFetches.delete(feedId);
      }
    })();
    this.#iconFetches.set(feedId, done);
  }

  #keyOf(record, tabId) {
    return (
      Object.entries(record?.items ?? {}).find(
        ([, item]) => item.node === tabId
      )?.[0] ?? null
    );
  }

  /**
   * Rebuilds the feed's tabs from the items it last downloaded. With no
   * saved items, downloads the feed again.
   *
   * @param {string} feedId
   */
  #refile(feedId) {
    const record = this.#state[feedId];
    const items = record?.listed;
    if (!items) {
      if (record) {
        delete record.etag;
        delete record.lastModified;
      }
      this.refresh(feedId);
      return;
    }
    this.#filings.post(() => this.#file(feedId, items));
  }

  /**
   * Keeps the token or password this device signs in to feed `feedId`
   * with, or forgets it with null, then fetches the feed.
   *
   * The secret is kept with the server it is for. A source edited on
   * another device to name another server reaches this one through sync,
   * and the secret is never sent there: the feed reads as signed out until
   * the user signs in again.
   *
   * @param {string} feedId
   * @param {?string} secret
   * @param {object} [source] The feed's source, for a feed the tree has not
   *   been read with yet.
   */
  async setSecret(feedId, secret, source = this.#sources.get(feedId)) {
    await this.keepSecret(feedId, secret, source);
    await this.refresh(feedId);
  }

  /**
   * {@link setSecret} without the fetch: for a feed whose source is about to
   * be written, which the tree's next read fetches. Kept first, so that
   * fetch signs in.
   *
   * @param {string} feedId
   * @param {?string} secret
   * @param {object} source The source the secret is for.
   */
  async keepSecret(feedId, secret, source) {
    const name = SECRET_PREFIX + feedId;
    if (secret && source) {
      const origin = new URL(requestFor(source, null).url).origin;
      await lazy.SvalSecretStore.write(
        name,
        new TextEncoder().encode(JSON.stringify({ origin, secret }))
      );
    } else {
      await lazy.SvalSecretStore.remove(name);
    }
  }

  /**
   * @param {string} feedId
   * @returns {Promise<boolean>} Whether this device holds a token or
   *   password for the feed's server.
   */
  async hasSecret(feedId) {
    const source = this.#sources.get(feedId);
    if (!source) {
      return false;
    }
    const origin = new URL(requestFor(source, null).url).origin;
    return !!(await this.#secretOf(feedId, origin));
  }

  /**
   * @param {string} feedId
   * @param {string} origin The origin the request goes to.
   * @returns {Promise<?string>} The secret kept for the feed at `origin`.
   */
  async #secretOf(feedId, origin) {
    try {
      const bytes = await lazy.SvalSecretStore.read(SECRET_PREFIX + feedId);
      if (!bytes) {
        return null;
      }
      const kept = JSON.parse(new TextDecoder().decode(bytes));
      return kept.origin === origin ? kept.secret : null;
    } catch (err) {
      lazy.SvalLog.warn(
        `feed ${feedId} token unreadable: ${lazy.SvalLog.errorName(err)}`
      );
      return null;
    }
  }

  #noteTree() {
    if (this.#stopped) {
      return;
    }
    const nodes = lazy.latestNodes(this.#engine);
    if (!nodes) {
      return;
    }
    const feeds = feedsOf(nodes);
    for (const id of [...this.#sources.keys()]) {
      if (!feeds.has(id)) {
        this.#forget(id, nodes);
      }
    }
    for (const [id, source] of feeds) {
      const before = this.#sources.get(id);
      this.#sources.set(id, source);
      const record = this.#state[id];
      if (
        before &&
        record &&
        (before.host !== source.host || before.query !== source.query)
      ) {
        // What the old address or search answered says nothing of the new
        // one's.
        delete record.etag;
        delete record.lastModified;
        delete record.listed;
        delete record.site;
        delete record.icon;
        this.#save();
      }
      if (!before || JSON.stringify(before) !== JSON.stringify(source)) {
        this.refresh(id);
      }
    }
  }

  /**
   * Drops everything this device holds for a feed that is gone: what the
   * user deletes is gone from every copy Sval holds, its sign-in included.
   *
   * Its item tabs go too. Another device's delete reaches no `local` node
   * here, so the items outlive their group, filed where it stood, and the
   * next start would publish them as tabs of the user's own.
   *
   * @param {string} feedId
   * @param {object} nodes The tree's nodes, by id.
   */
  #forget(feedId, nodes) {
    lazy.clearTimeout(this.#timers.get(feedId));
    this.#timers.delete(feedId);
    this.#sources.delete(feedId);
    const items = Object.values(this.#state[feedId]?.items ?? {})
      .map(item => item.node)
      .filter(id => nodes[id]);
    if (items.length) {
      this.#removals.post(async () => {
        await this.#engine.mutate({
          kind: "batch",
          ops: items.map(id => ({ kind: "remove", id })),
          now: lazy.SvalClock.now(),
        });
        this.#redraw();
      });
    }
    if (feedId in this.#state) {
      delete this.#state[feedId];
      this.#save();
    }
    lazy.SvalSecretStore.remove(SECRET_PREFIX + feedId).catch(err =>
      lazy.SvalLog.warn(
        `feed ${feedId} token not removed: ${lazy.SvalLog.errorName(err)}`
      )
    );
  }

  #schedule(feedId) {
    lazy.clearTimeout(this.#timers.get(feedId));
    const source = this.#sources.get(feedId);
    if (this.#stopped || !source) {
      return;
    }
    const record = this.#state[feedId];
    // A timer longer than a signed 32-bit count of milliseconds fires at
    // once (`setTimeout`), which an interval or a pause from a synced source
    // or a service's header could ask for.
    const wait = Math.min(
      LONGEST_WAIT_MS,
      Math.max(
        source.every_minutes * MINUTE_MS,
        (record?.pausedUntil ?? 0) - Date.now()
      )
    );
    this.#timers.set(
      feedId,
      lazy.setTimeout(() => this.refresh(feedId), wait)
    );
  }

  async #fetchFeed(feedId, source, asked) {
    const record = (this.#state[feedId] ??= {});
    if (!asked && (record.pausedUntil ?? 0) > Date.now()) {
      return;
    }
    const nodes =
      lazy.latestNodes(this.#engine) ?? (await this.#engine.tree()).nodes;
    const workspace = workspaceOfNode(nodes, feedId);
    let request = requestFor(source, null);
    const secret = await this.#secretOf(feedId, new URL(request.url).origin);
    if (secret) {
      request = requestFor(source, secret);
    }
    if (record.etag) {
      request.headers["If-None-Match"] = record.etag;
    }
    if (record.lastModified) {
      request.headers["If-Modified-Since"] = record.lastModified;
    }
    let response;
    const cancel = new AbortController();
    this.#cancels.set(feedId, cancel);
    try {
      response = await this.#fetch(request.url, {
        headers: request.headers,
        userContextId: lazy.SvalWorkspaceJar.userContextIdFor(nodes, workspace),
        signal: cancel.signal,
      });
    } catch {
      // A request the user's own replaced says nothing of the service.
      if (!cancel.signal.aborted) {
        this.#settle(feedId, { status: FeedStatus.OFFLINE });
      }
      return;
    } finally {
      this.#cancels.delete(feedId);
    }
    const pause = pauseFrom(response.status, response.headers, Date.now());
    if (pause) {
      this.#settle(feedId, {
        status: FeedStatus.OFFLINE,
        pausedUntil: Date.now() + Math.min(pause, LONGEST_WAIT_MS),
      });
      return;
    }
    if (response.status === 304) {
      // Filed again from what the feed last listed, so what a build without
      // feeds put in it moves out (`reconcile`) whatever the service answers.
      if (record.listed) {
        await this.#filings.run(() => this.#file(feedId, record.listed));
      }
      this.#settle(feedId, { status: FeedStatus.OK, updatedAt: Date.now() });
      return;
    }
    // A source changed while this fetch ran answers for nothing the feed
    // now reads: the fetch asked for with the change files it instead.
    if (JSON.stringify(this.#sources.get(feedId)) !== JSON.stringify(source)) {
      return;
    }
    const items = itemsFrom(
      source.service,
      response.status,
      response.text,
      source.query
    );
    if (items === Outcome.SIGNED_OUT || items === Outcome.SERVICE_ERROR) {
      this.#settle(feedId, {
        status:
          items === Outcome.SIGNED_OUT
            ? FeedStatus.SIGNED_OUT
            : FeedStatus.SERVICE_ERROR,
      });
      return;
    }
    await this.#filings.run(() =>
      this.#file(feedId, items.slice(0, ITEM_LIMIT))
    );
    this.#settle(feedId, {
      listed: items.slice(0, ITEM_LIMIT),
      ...(source.service === "rss" && {
        site: rssSite(response.text, source.query),
      }),
      status: FeedStatus.OK,
      updatedAt: Date.now(),
      etag: response.headers.get("etag"),
      lastModified: response.headers.get("last-modified"),
    });
  }

  /**
   * Writes `items` into feed `feedId` as one batch, then its record.
   *
   * @param {string} feedId
   * @param {Array<object>} items
   */
  async #file(feedId, items) {
    const { nodes } = await this.#engine.tree();
    if (!nodes[feedId]?.source) {
      return;
    }
    const record = this.#state[feedId];
    const next = reconcile(nodes, feedId, items, record, () =>
      crypto.randomUUID()
    );
    if (next.ops.length) {
      await this.#engine.mutate({
        kind: "batch",
        ops: next.ops,
        now: lazy.SvalClock.now(),
      });
      this.#redraw();
    }
    this.#changed(feedId);
    record.items = next.items;
    record.dismissed = next.dismissed;
    const keys = new Set(Object.keys(next.items));
    record.opened = (record.opened ?? []).filter(key => keys.has(key));
  }

  #settle(feedId, fields) {
    const record = (this.#state[feedId] ??= {});
    Object.assign(record, { pausedUntil: null }, fields);
    this.#save();
    if (fields.status === FeedStatus.OK) {
      this.#learnIcon(feedId);
    }
  }

  #save() {
    const state = { feeds: this.#state };
    this.#writes.post(() => writeJSONAtomic(this.#statePath, state));
  }

  #redraw() {
    for (const win of Services.wm.getEnumerator("navigator:browser")) {
      if (!win.closed && win.SvalPanel?.initialized) {
        win.SvalPanel.refresh();
      }
    }
  }

  #changed(feedId) {
    Services.obs.notifyObservers(null, FEEDS_CHANGED_TOPIC, feedId);
  }

  /**
   * Waits for every fetch, removal and record write begun so far, so a test
   * ends with nothing of a feed's still running.
   */
  async settled() {
    await Promise.all(this.#busy.values());
    await Promise.all(this.#again.values());
    await Promise.all(this.#iconFetches.values());
    await this.#filings.idle();
    await this.#removals.idle();
    await this.#writes.idle();
  }
}

const shared = new SvalProcessInstance(
  (engine, options) => new Feeds(engine, options)
);

export const SvalFeeds = Object.freeze({
  /**
   * This device's feeds over `engine`, started.
   *
   * @param {object} engine The profile's engine.
   * @param {object} [options] See `Feeds`.
   * @returns {Promise<Feeds>}
   */
  startFor(engine, options) {
    return shared.startFor(engine, options);
  },

  /** @returns {?Feeds} The running instance, or null before it starts. */
  get current() {
    return shared.instance;
  },
});
