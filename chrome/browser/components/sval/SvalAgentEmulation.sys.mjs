/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What an agent changed about how one of its tabs loads and draws: the
 * cache switched off, the viewport, the color scheme and the network
 * (developer tools spec §7, §8). Each is kept by the tab's `browserId`, with
 * what the tab had before, and every change ends, the tab given back as it
 * was, when the user takes control, the tab leaves the agent's Workspace or
 * the tab is gone (spec §2).
 *
 * The fields are those of the tab's top browsing context, as DevTools and
 * WebDriver BiDi set them. A navigation to another process gives the tab a
 * new top context, and a page coming back from the back-forward cache
 * brings its old one back (`CanonicalBrowsingContext::ReplacedBy`). The
 * incoming context takes the outgoing one's `defaultLoadFlags` and
 * `forceOffline` there, so those follow the tab's current context alone.
 * `prefersColorSchemeOverride` and `overrideDPPX` stay on each context, so
 * they are put on every top context the tab shows while the agent's change
 * lasts, and taken off every one of them when it ends.
 */

import {
  CONTROL_TOPIC,
  isUserInControl,
} from "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs";
import { onTabGone } from "moz-src:///browser/components/sval/SvalAgentTabLife.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { requestScheme } from "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  NetworkObserver:
    "resource://devtools/shared/network-observer/NetworkObserver.sys.mjs",
  NetworkUtils:
    "resource://devtools/shared/network-observer/NetworkUtils.sys.mjs",
});

const K = 1024;
const M = 1024 * 1024;

/**
 * The network speeds an agent can pick, as DevTools' throttling profiles
 * (`devtools/client/shared/components/throttling/profiles.js`) define
 * them, in bytes a second and milliseconds, in the shape
 * `NetworkThrottleManager` takes, as DevTools' `setNetworkThrottling`
 * builds it (`network-parent.js`).
 */
const SPEEDS = Object.freeze({
  // Good 2G
  "2g": { download: (450 * K) / 8, upload: (150 * K) / 8, latency: 150 },
  // Good 3G
  "3g": { download: (1.5 * M) / 8, upload: (750 * K) / 8, latency: 40 },
  // Regular 4G / LTE
  "4g": { download: (4 * M) / 8, upload: (3 * M) / 8, latency: 20 },
});

/** The network values `emulate` takes. */
export const NETWORKS = Object.freeze(["offline", ...Object.keys(SPEEDS)]);

/**
 * @typedef {object} Emulation
 * @property {boolean} cacheOff Whether the agent switched the cache off.
 * @property {boolean} bypassBefore Whether the tab bypassed the cache
 *   before the agent switched it off.
 * @property {?{width: number, height: number, device_scale_factor?: number}} viewport
 *   The size and scale the agent set.
 * @property {?Element} sized The `<browser>` the viewport was set on.
 * @property {?object} styleBefore Its own `width` and `height` before.
 * @property {Map<number, number>} contexts The top contexts the tab has
 *   shown while emulating, by id, each with its own scale override.
 * @property {?string} colorScheme "light" or "dark".
 * @property {?string} network One of `NETWORKS`.
 * @property {boolean} offlineBefore Whether the tab was offline before.
 * @property {?object} throttle The tab's own `NetworkObserver`.
 * @property {?Element} watched The `<browser>` whose page changes are
 *   watched.
 * @property {?Function} onPageChange Its listener.
 */

/** @type {Map<number, Emulation>} By `browserId`. */
const emulations = new Map();

/**
 * Puts the agent's changes on each top context the tab's `<browser>` takes.
 * A page coming back from the back-forward cache brings a context the tab
 * may have shown before the change began, and Gecko tells only the
 * `<browser>` (`nsFrameLoaderOwner::RestoreFrameLoaderFromBFCache`
 * dispatches `XULFrameLoaderCreated`).
 *
 * @param {number} browserId
 * @param {Emulation} entry
 */
function watch(browserId, entry) {
  const browser = topOf(browserId)?.embedderElement;
  if (!browser) {
    return;
  }
  entry.watched = browser;
  // The `<browser>` holds the incoming context as the event goes out, which
  // the tab's `browserId` does not name yet.
  entry.onPageChange = () => {
    const context = browser.browsingContext;
    if (context && emulations.get(browserId) === entry) {
      paint(context, entry);
      apply(browserId, entry);
    }
  };
  browser.addEventListener("XULFrameLoaderCreated", entry.onPageChange);
}

/**
 * @param {Emulation} entry
 */
function unwatch(entry) {
  entry.watched?.removeEventListener(
    "XULFrameLoaderCreated",
    entry.onPageChange
  );
  entry.watched = null;
  entry.onPageChange = null;
}

/**
 * @param {number} browserId
 * @returns {Emulation}
 */
function entryFor(browserId) {
  let entry = emulations.get(browserId);
  if (!entry) {
    entry = {
      cacheOff: false,
      bypassBefore: false,
      viewport: null,
      sized: null,
      styleBefore: null,
      contexts: new Map(),
      colorScheme: null,
      network: null,
      offlineBefore: false,
      throttle: null,
      watched: null,
      onPageChange: null,
    };
    watch(browserId, entry);
    emulations.set(browserId, entry);
  }
  return entry;
}

/**
 * Drops the tab's record once nothing in it is changed.
 *
 * @param {number} browserId
 */
function dropIfUnchanged(browserId) {
  const entry = emulations.get(browserId);
  if (
    entry &&
    !entry.cacheOff &&
    !entry.viewport &&
    !entry.colorScheme &&
    !entry.network
  ) {
    emulations.delete(browserId);
    unwatch(entry);
  }
}

/**
 * @param {number} browserId
 * @returns {?BrowsingContext} The tab's top browsing context now.
 */
function topOf(browserId) {
  return BrowsingContext.getCurrentTopByBrowserId(browserId) ?? null;
}

/**
 * Each set is a transaction sent to every process of the tab's group, so a
 * field is set only where it differs.
 *
 * @param {BrowsingContext} context
 * @param {string} field
 * @param {*} value
 */
function put(context, field, value) {
  if (context[field] !== value) {
    context[field] = value;
  }
}

/**
 * The load flags with the cache bypassed or not. Only the bypass bit is
 * changed: the same field carries the tab's DNS-over-HTTPS mode
 * (`BrowsingContext::LoadURI`).
 *
 * @param {number} flags
 * @param {boolean} bypass
 * @returns {number}
 */
function withBypass(flags, bypass) {
  const bit = Ci.nsIRequest.LOAD_BYPASS_CACHE;
  return bypass ? flags | bit : flags & ~bit;
}

/**
 * Puts the agent's scheme and scale on one top context of the tab, or the
 * context's own where the agent has none.
 *
 * @param {BrowsingContext} context
 * @param {Emulation} entry
 */
function paint(context, entry) {
  if (!entry.contexts.has(context.id)) {
    entry.contexts.set(context.id, context.overrideDPPX);
  }
  put(
    context,
    "overrideDPPX",
    entry.viewport?.device_scale_factor ?? entry.contexts.get(context.id)
  );
  requestScheme(context, "agent", entry.colorScheme);
}

/**
 * @param {Emulation} entry
 * @returns {BrowsingContext[]} The top contexts the tab has shown while
 *   emulating that are not gone.
 */
function contextsOf(entry) {
  return [...entry.contexts.keys()]
    .map(id => BrowsingContext.get(id))
    .filter(context => context && !context.isDiscarded);
}

/**
 * Puts the agent's scheme and scale on every top context the tab has shown
 * while emulating and on the one it shows now, and the cache and network on
 * the one it shows now.
 *
 * @param {number} browserId
 * @param {Emulation} entry
 */
function apply(browserId, entry) {
  const current = topOf(browserId);
  for (const context of new Set([...contextsOf(entry), current])) {
    if (context) {
      paint(context, entry);
    }
  }
  if (current) {
    if (entry.cacheOff) {
      put(
        current,
        "defaultLoadFlags",
        withBypass(current.defaultLoadFlags, true)
      );
    }
    if (entry.network === "offline") {
      put(current, "forceOffline", true);
    }
  }
}

/**
 * Switches the tab's HTTP cache off or back on: every load in the tab,
 * frames included, goes to the network while it is off.
 *
 * @param {number} browserId
 * @param {boolean} off
 */
export function setCacheOff(browserId, off) {
  const context = topOf(browserId);
  if (!context) {
    return;
  }
  const entry = entryFor(browserId);
  if (off && !entry.cacheOff) {
    entry.bypassBefore = !!(
      context.defaultLoadFlags & Ci.nsIRequest.LOAD_BYPASS_CACHE
    );
    entry.cacheOff = true;
  } else if (!off && entry.cacheOff) {
    entry.cacheOff = false;
    put(
      context,
      "defaultLoadFlags",
      withBypass(context.defaultLoadFlags, entry.bypassBefore)
    );
  }
  apply(browserId, entry);
  dropIfUnchanged(browserId);
}

/**
 * Resizes the remote page to its `<browser>`'s new size at once, a
 * background tab's included, as BiDi's `_updateNavigableViewport` does.
 *
 * @param {Element} browser
 */
function resized(browser) {
  browser.ownerDocument.synchronouslyUpdateRemoteBrowserDimensions(
    /* aIncludeInactive = */ true
  );
}

/**
 * Puts the `<browser>`'s own size back. The scale goes back with the next
 * `apply`.
 *
 * @param {Emulation} entry
 */
function unsize(entry) {
  const browser = entry.sized;
  if (browser?.isConnected) {
    for (const [name, [value, priority]] of Object.entries(entry.styleBefore)) {
      if (value) {
        browser.style.setProperty(name, value, priority);
      } else {
        browser.style.removeProperty(name);
      }
    }
    resized(browser);
  }
  entry.viewport = null;
  entry.sized = null;
  entry.styleBefore = null;
}

/**
 * Sets the size the tab's page is laid out at, and its device scale, or
 * with null puts back the tab's own.
 *
 * @param {Element} browser The tab's `<browser>`.
 * @param {?{width: number, height: number, device_scale_factor?: number}} viewport
 */
export function setViewport(browser, viewport) {
  const browserId = browser.browsingContext?.browserId;
  if (!browserId || !topOf(browserId)) {
    return;
  }
  const entry = entryFor(browserId);
  if (entry.viewport) {
    unsize(entry);
  }
  if (viewport) {
    entry.styleBefore = Object.fromEntries(
      ["width", "height"].map(name => [
        name,
        [
          browser.style.getPropertyValue(name),
          browser.style.getPropertyPriority(name),
        ],
      ])
    );
    entry.viewport = { ...viewport };
    entry.sized = browser;
    browser.style.setProperty("width", `${viewport.width}px`);
    browser.style.setProperty("height", `${viewport.height}px`);
    resized(browser);
  }
  apply(browserId, entry);
  dropIfUnchanged(browserId);
}

/**
 * Sets the color scheme the tab's pages are told the user prefers, or with
 * null puts back the tab's own.
 *
 * @param {number} browserId
 * @param {?string} scheme "light" or "dark".
 */
export function setColorScheme(browserId, scheme) {
  if (!topOf(browserId)) {
    return;
  }
  const entry = entryFor(browserId);
  entry.colorScheme = scheme;
  apply(browserId, entry);
  dropIfUnchanged(browserId);
}

/**
 * Cancels a request from a tab set offline that Gecko still sends, as a
 * keep-alive `fetch` or a beacon, as BiDi's network module does
 * (`#onBeforeRequestSent`).
 */
const offlineGuard = {
  observe(subject) {
    try {
      const channel = subject.QueryInterface(Ci.nsIHttpChannel);
      for (const [browserId, entry] of emulations) {
        if (entry.network === "offline" && matches(channel, browserId)) {
          channel.cancel(Cr.NS_ERROR_OFFLINE);
          return;
        }
      }
    } catch (err) {
      SvalLog.warn(
        `an offline tab's request was not checked: ${SvalLog.errorName(err)}`
      );
    }
  },
};
let guarding = false;

/** Watches requests while a tab is offline, and only then. */
function updateOfflineGuard() {
  const any = [...emulations.values()].some(e => e.network === "offline");
  if (any && !guarding) {
    Services.obs.addObserver(offlineGuard, "http-on-modify-request");
  } else if (!any && guarding) {
    Services.obs.removeObserver(offlineGuard, "http-on-modify-request");
  }
  guarding = any;
}

/**
 * @param {nsIChannel} channel
 * @param {number} browserId
 * @returns {boolean} Whether the channel is the tab's, its frames' and
 *   workers' included, as DevTools matches a tab's requests.
 */
function matches(channel, browserId) {
  return lazy.NetworkUtils.matchRequest(channel, {
    sessionContext: { type: "browser-element", browserId },
  });
}

/**
 * A network event's owner that keeps nothing: the observer of a throttled
 * tab only slows its channels, and the agent's network tools read the
 * tab's requests from their own observer.
 */
const NOTHING_KEPT = new Proxy({}, { get: () => () => {} });

/**
 * @param {number} browserId
 * @param {object} speed One of `SPEEDS`.
 * @returns {object} A `NetworkObserver` that throttles the tab's channels
 *   to `speed`, and no others, since `setThrottleData` throttles every
 *   channel an observer keeps.
 */
function throttleFor(browserId, speed) {
  const observer = new lazy.NetworkObserver({
    ignoreChannelFunction: channel => !matches(channel, browserId),
    onNetworkEvent: () => NOTHING_KEPT,
  });
  observer.setSaveRequestAndResponseBodies(false);
  observer.setThrottleData({
    latencyMean: speed.latency,
    latencyMax: speed.latency,
    downloadBPSMean: speed.download,
    downloadBPSMax: speed.download,
    uploadBPSMean: speed.upload,
    uploadBPSMax: speed.upload,
  });
  return observer;
}

/**
 * Ends the tab's network setting.
 *
 * @param {Emulation} entry
 * @param {?BrowsingContext} context The tab's top context now.
 */
function restoreNetwork(entry, context) {
  if (entry.network === "offline" && context) {
    put(context, "forceOffline", entry.offlineBefore);
  }
  entry.throttle?.destroy();
  entry.throttle = null;
  entry.network = null;
}

/**
 * Takes the tab offline or slows it to one of DevTools' speeds, or with
 * null puts back the tab's own network.
 *
 * @param {number} browserId
 * @param {?string} network One of `NETWORKS`.
 */
export function setNetwork(browserId, network) {
  const context = topOf(browserId);
  if (!context) {
    return;
  }
  const entry = entryFor(browserId);
  if (entry.network !== network) {
    if (entry.network) {
      restoreNetwork(entry, context);
    }
    if (network === "offline") {
      entry.offlineBefore = context.forceOffline;
    } else if (network) {
      entry.throttle = throttleFor(browserId, SPEEDS[network]);
    }
    entry.network = network;
    apply(browserId, entry);
  }
  updateOfflineGuard();
  dropIfUnchanged(browserId);
}

/**
 * @param {number} browserId
 * @returns {{cache: string, viewport: ?object, color_scheme: ?string, network: ?string}}
 *   What the tab emulates now, as the agent's tools answer it.
 */
export function emulationOf(browserId) {
  const entry = emulations.get(browserId);
  return {
    cache: entry?.cacheOff ? "off" : "on",
    viewport: entry?.viewport ? { ...entry.viewport } : null,
    color_scheme: entry?.colorScheme ?? null,
    network: entry?.network ?? null,
  };
}

/**
 * Ends every change the agent made to the tab and gives the tab back as it
 * was. A tab that is gone has no context or `<browser>` left to restore,
 * and only its record and throttle go.
 *
 * @param {number} browserId
 */
export function endEmulation(browserId) {
  const entry = emulations.get(browserId);
  if (!entry) {
    return;
  }
  emulations.delete(browserId);
  unwatch(entry);
  const context = topOf(browserId);
  try {
    if (context && entry.cacheOff) {
      put(
        context,
        "defaultLoadFlags",
        withBypass(context.defaultLoadFlags, entry.bypassBefore)
      );
    }
    if (entry.viewport) {
      unsize(entry);
    }
    entry.colorScheme = null;
    for (const shown of contextsOf(entry)) {
      paint(shown, entry);
    }
  } catch (err) {
    SvalLog.warn(`a tab's emulation was not undone: ${SvalLog.errorName(err)}`);
  } finally {
    restoreNetwork(entry, context);
    updateOfflineGuard();
  }
  SvalLog.info(`tab content ${browserId} emulates nothing`);
}

Services.obs.addObserver(
  {
    observe(_subject, _topic, data) {
      const ids = data === "0" ? [...emulations.keys()] : [Number(data)];
      for (const id of ids) {
        if (emulations.has(id) && isUserInControl(id)) {
          endEmulation(id);
        }
      }
    },
  },
  CONTROL_TOPIC
);

// A navigation to another process makes the tab a new top context, which
// takes the changes here as it gets its `<browser>`, before its first
// document loads (`BrowsingContext::SetEmbedderElement`).
Services.obs.addObserver(
  {
    observe(context) {
      try {
        if (context.parent || !context.isContent) {
          return;
        }
        const entry = emulations.get(context.browserId);
        if (entry) {
          paint(context, entry);
          apply(context.browserId, entry);
        }
      } catch (err) {
        SvalLog.warn(
          `a tab's emulation missed its new page: ${SvalLog.errorName(err)}`
        );
      }
    },
  },
  "browsing-context-did-set-embedder"
);

onTabGone(endEmulation);
