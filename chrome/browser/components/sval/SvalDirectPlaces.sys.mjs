/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Picking up where the user was reading (direct sync spec §6): where each tab
 * is read here goes to the user's other devices over direct sync, and a tab
 * the user comes to scrolls to where another device read it since.
 *
 * A place holds the page's address and text, so it is held in memory alone,
 * for the 50 tabs most recently heard about, and never logged.
 */

import { workspaceOfNode } from "moz-src:///browser/components/sval/SvalTree.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalDeviceNames: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  UndoCountdown: "moz-src:///browser/components/sval/SvalUndoMessage.sys.mjs",
  agentLabelOf: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  buildUndoMessage:
    "moz-src:///browser/components/sval/SvalUndoMessage.sys.mjs",
  htmlElement: "moz-src:///browser/components/sval/SvalDom.sys.mjs",
  registerActor: "moz-src:///browser/components/sval/SvalHandoff.sys.mjs",
  scrollBack: "moz-src:///browser/components/sval/SvalHandoff.sys.mjs",
  scrollTab: "moz-src:///browser/components/sval/SvalHandoff.sys.mjs",
});

/**
 * Whether this device sends and takes places, while it syncs directly. This
 * device's own, and never synced.
 */
export const PLACES_PREF = "browser.sval.direct.places";

/** How many tabs places are held for (spec §6.2). */
const MOST = 50;

/** How many tabs this device's own last use is remembered for. */
const MOST_USED = 500;

/** Where each tab was last read: `{ place, at }` by tab id, oldest first. */
const held = new Map();

/** When this device last had each tab in front, by tab id, oldest first. */
const used = new Map();

/**
 * Direct sync's run while it has connections to send through: `{ own,
 * send(places) }`, `own` this device's hex id.
 */
let link = null;

/** @returns {number} Milliseconds that only go forward. */
function now() {
  return ChromeUtils.now();
}

/**
 * @param {string} url
 * @returns {string} `url` without its fragment, which names a place on the
 *   same page.
 */
function page(url) {
  return String(url ?? "").split("#")[0];
}

/**
 * Puts `value` last in `map`, as the newest, and drops the oldest past
 * `most`.
 *
 * @param {Map} map
 * @param {string} key
 * @param {*} value
 * @param {number} most
 */
function keep(map, key, value, most) {
  map.delete(key);
  map.set(key, value);
  for (const old of map.keys()) {
    if (map.size <= most) {
      break;
    }
    map.delete(old);
  }
}

/**
 * @param {object} a
 * @param {object} b
 * @returns {boolean} Whether two places are one reading.
 */
function same(a, b) {
  return JSON.stringify(a) === JSON.stringify(b);
}

/** @returns {boolean} Whether places are on for this device. */
function isOn() {
  return !!link && Services.prefs.getBoolPref(PLACES_PREF, true);
}

/**
 * The tab `browser` shows in front of its window, with the tree's node, when
 * a place read in it may leave this device: never from a private tab, a
 * local node, or an agent's Workspace.
 *
 * @param {Element} browser
 * @returns {?{win: Window, tab: object, id: string}}
 */
function sendable(browser) {
  const win = browser.documentGlobal;
  if (
    !win?.SvalPanel ||
    lazy.PrivateBrowsingUtils.isBrowserPrivate(browser) ||
    lazy.SvalTabBrowser.of(win).selectedBrowser !== browser
  ) {
    return null;
  }
  const tab = lazy.SvalTabBrowser.of(win).getTabForBrowser(browser);
  const id = tab && lazy.SvalTabs.nodeIdOf(tab);
  const nodes = win.SvalPanel.nodes ?? {};
  const node = id && nodes[id];
  if (!node || node.kind !== "tab" || node.content?.local === true) {
    return null;
  }
  if (lazy.agentLabelOf(nodes, workspaceOfNode(nodes, id)) !== null) {
    return null;
  }
  return { win, tab, id };
}

export const SvalDirectPlaces = {
  /**
   * Starts sending and taking places through direct sync's run, or stops
   * with null, which drops every place held.
   *
   * @param {?object} run `{ own, send(places) }`.
   */
  attach(run) {
    link = run;
    if (run) {
      lazy.registerActor();
    } else {
      held.clear();
    }
  },

  /** Drops every place held: the user turned places off. */
  forget() {
    held.clear();
  },

  /**
   * Takes where the page in `browser` is read here, and sends it.
   *
   * @param {Element} browser
   * @param {object} reading From `SvalHandoffChild`.
   * @param {string} reading.url The page's address.
   * @param {number} reading.at The share of the page above the screen.
   * @param {?object} reading.quote The text at the top of the screen.
   */
  read(browser, { url, at, quote }) {
    if (!isOn() || !/^https?:/.test(url ?? "")) {
      return;
    }
    const shown = sendable(browser);
    if (!shown) {
      return;
    }
    const place = { tab: shown.id, url, at, device: link.own };
    if (quote?.exact) {
      place.quote = quote;
    }
    keep(held, shown.id, { place, at: now() }, MOST);
    keep(used, shown.id, now(), MOST_USED);
    link.send([{ ...place, age: 0 }]);
  },

  /**
   * Takes places another device sent, and answers those to pass on: each
   * that is newer than the place this device holds for its tab.
   *
   * @param {object[]} places As the engine gives them.
   * @returns {object[]}
   */
  take(places) {
    if (!isOn()) {
      return [];
    }
    const taken = [];
    for (const { age = 0, ...place } of places) {
      // Its own place, come back by another device.
      if (!place.device || place.device === link.own) {
        continue;
      }
      const at = now() - age;
      const had = held.get(place.tab);
      // A copy of the place held comes back a little younger than it left,
      // since time on the wire counts in no age. Taking it as newer would
      // pass it round the devices forever.
      if (had && (had.at >= at || same(had.place, place))) {
        continue;
      }
      keep(held, place.tab, { place, at }, MOST);
      taken.push({ ...place, age });
    }
    return taken;
  },

  /**
   * Every place held, each with its age, for a device that has just
   * connected.
   *
   * @returns {object[]}
   */
  all() {
    if (!isOn()) {
      return [];
    }
    return [...held.values()].map(({ place, at }) => ({
      ...place,
      age: Math.round(now() - at),
    }));
  },

  /**
   * Watches `win` for the tabs the user comes to.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    let front = lazy.SvalTabBrowser.of(win).selectedTab;
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabSelect",
      () => {
        const tab = lazy.SvalTabBrowser.of(win).selectedTab;
        const left = front && lazy.SvalTabs.nodeIdOf(front);
        if (left) {
          keep(used, left, now(), MOST_USED);
        }
        front = tab;
        this.cameTo(win, tab);
      }
    );
  },

  /**
   * Scrolls `tab`, which the user has just come to, to where another device
   * read it since this one last had it in front, once.
   *
   * @param {Window} win
   * @param {object} tab
   */
  cameTo(win, tab) {
    const id = tab && lazy.SvalTabs.nodeIdOf(tab);
    if (!id) {
      return;
    }
    const had = held.get(id);
    const last = used.get(id) ?? -Infinity;
    keep(used, id, now(), MOST_USED);
    if (!isOn() || !had || had.place.device === link.own || had.at <= last) {
      return;
    }
    const { currentWindowGlobal } = tab.linkedBrowser.browsingContext ?? {};
    const url =
      currentWindowGlobal?.documentURI?.spec ?? lazy.SvalTabs.openingUrl(tab);
    held.delete(id);
    if (
      page(had.place.url) !== page(url) ||
      lazy.PrivateBrowsingUtils.isBrowserPrivate(tab.linkedBrowser)
    ) {
      return;
    }
    const { at, quote } = had.place;
    const selectors = quote && [{ type: "TextQuoteSelector", ...quote }];
    lazy.scrollTab(win, tab, url, { at, selectors });
    this.showPickedUp(win, tab, had.place.device);
  },

  /**
   * Says over `tab`'s page that it moved to where `device` read it, with Go
   * Back (spec §6.3).
   *
   * @param {Window} win
   * @param {object} tab
   * @param {string} device The hex id of the device that read it.
   */
  showPickedUp(win, tab, device) {
    const stack = tab.linkedBrowser.parentNode;
    stack.querySelector(".sval-picked-up")?.remove();
    const name = lazy.SvalDeviceNames.nameOf(device);
    const make = (tag, attrs = {}) =>
      lazy.htmlElement(win.document, tag, { attrs });
    const { el, undoButton, dismissButton, ring } = lazy.buildUndoMessage(
      make,
      {
        text: name
          ? `Scrolled to where you left off on ${name}`
          : "Scrolled to where you left off on your other device",
        action: "Go Back",
      }
    );
    const box = make("div", { class: "sval-picked-up", "data-device": device });
    box.setAttribute("role", "status");
    box.append(el);
    let countdown = null;
    const close = () => {
      countdown?.stop();
      box.remove();
    };
    undoButton.addEventListener("click", () => {
      lazy.scrollBack(tab);
      close();
    });
    dismissButton.addEventListener("click", close);
    el.addEventListener("mouseover", () => countdown?.hold("hover", true));
    el.addEventListener("mouseout", event => {
      if (!el.contains(event.relatedTarget)) {
        countdown?.hold("hover", false);
      }
    });
    el.addEventListener("focusin", () => countdown?.hold("focus", true));
    el.addEventListener("focusout", event =>
      countdown?.hold("focus", el.contains(event.relatedTarget))
    );
    stack.append(box);
    countdown = new lazy.UndoCountdown({
      ring,
      reducedMotion: win.matchMedia("(prefers-reduced-motion: reduce)").matches,
      onEnd: close,
    });
  },

  /** The places held, for tests. */
  get heldCount() {
    return held.size;
  },
};
