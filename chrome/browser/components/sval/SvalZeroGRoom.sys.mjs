/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The room above a page in Zero-G. A page rests under Zero-G's pill
 * (`SvalToolbar`); scrolled up past its top, it slides down into room
 * as tall as the pill with its gap above and a gap below it, so the site's
 * own top stands clear of the pill, and it stays there until a scroll down takes the room back
 * (`SvalZeroGRoomChild`). The band above it wears the colour the page
 * shows along its top edge ({@link topColour}).
 *
 * The room is the page's box made that much shorter at its top
 * (`sval-toolbar.css`, Zero-G), so the whole page shows below the
 * pill, its foot included, as it does under a find bar. Gecko's dynamic
 * toolbar (`nsPresContext::SetDynamicToolbarMaxHeight`) sizes a page for a
 * toolbar the platform's own compositor moves over it, which only Android
 * has, so it plays no part here.
 *
 * Each page's room is an attribute on its `.browserContainer`, which each
 * tab and each pane of a Split has of its own, so a tab shows its own room
 * as it is selected. A new page in the tab rests under the pill again, and
 * leaving Zero-G takes every room back.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  zeroG: "moz-src:///browser/components/sval/SvalToolbar.sys.mjs",
});

const ACTOR = "SvalZeroGRoom";

/** On a page's `.browserContainer` while it has the room. */
export const ROOM_ATTR = "sval-zero-g-room";

/** On it while the page slides into the room or out of it. */
const SLIDING_ATTR = "sval-zero-g-sliding";

const HTML_NS = "http://www.w3.org/1999/xhtml";

/** Pages asking for the room while their colour is read. */
const opening = new WeakSet();

/**
 * The colour a page shows along its top edge: the one most of its top row
 * of pixels shows, as Gecko draws the page. The canvas's colour, which the
 * page sends, is the root element's background, which a page whose body or
 * header paints another colour over it never shows at its top.
 *
 * @param {Element} browser
 * @param {string} canvas The page's canvas colour, as CSS, for a page
 *   that can't be drawn.
 * @returns {Promise<string>}
 */
async function topColour(browser, canvas) {
  try {
    const width = Math.max(
      1,
      Math.floor(browser.getBoundingClientRect().width)
    );
    const bitmap =
      await browser.browsingContext.currentWindowGlobal.drawSnapshot(
        new DOMRect(0, 0, width, 1),
        1,
        canvas || "white"
      );
    const el = browser.ownerDocument.createElementNS(HTML_NS, "canvas");
    el.width = bitmap.width;
    el.height = 1;
    const context = el.getContext("2d");
    context.drawImage(bitmap, 0, 0);
    bitmap.close();
    const { data } = context.getImageData(0, 0, el.width, 1);
    const counts = new Map();
    let best = null;
    for (let i = 0; i < data.length; i += 4) {
      const rgb = `rgb(${data[i]}, ${data[i + 1]}, ${data[i + 2]})`;
      const count = (counts.get(rgb) ?? 0) + 1;
      counts.set(rgb, count);
      if (!best || count > counts.get(best)) {
        best = rgb;
      }
    }
    return best ?? canvas;
  } catch {
    // A page that has gone, or one Gecko can't draw.
    return canvas;
  }
}

let registered = false;

/**
 * @param {Element} browser
 * @returns {?Element} Its `.browserContainer`.
 */
function containerOf(browser) {
  return browser?.closest?.(".browserContainer") ?? null;
}

/**
 * Tells the page whether it has the room, so it gives the room back on the
 * first scroll down.
 *
 * @param {Element} browser
 * @param {boolean} roomy
 */
function tell(browser, roomy) {
  try {
    browser.browsingContext?.currentWindowGlobal
      ?.getActor(ACTOR)
      .sendAsyncMessage("SvalZeroGRoom:Roomy", roomy);
  } catch {
    // A page with no actor, such as one of the browser's own, never asks
    // for the room.
  }
}

/**
 * Marks the page as sliding until its slide ends (`sval-toolbar.css`),
 * so a tab selected with its room drawn shows it at once.
 *
 * @param {Element} container
 * @param {string} way "in" or "out".
 */
function slide(container, way) {
  container.setAttribute(SLIDING_ATTR, way);
  const browser = container.querySelector(".browserStack > browser");
  const done = () => container.removeAttribute(SLIDING_ATTR);
  if (!browser?.getAnimations().length) {
    done();
    return;
  }
  browser.addEventListener("animationend", done, { once: true });
  browser.addEventListener("animationcancel", done, { once: true });
}

export const SvalZeroGRoom = {
  /**
   * Registers the actor each web page's top frame carries. Called once, at
   * `browser-before-ui-startup`, before any page loads.
   */
  registerActor() {
    if (registered) {
      return;
    }
    registered = true;
    ChromeUtils.registerWindowActor(ACTOR, {
      parent: {
        esModuleURI: "moz-src:///browser/components/sval/SvalZeroGRoom.sys.mjs",
      },
      child: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalZeroGRoomChild.sys.mjs",
        events: {
          wheel: { mozSystemGroup: true, passive: true },
          keydown: { mozSystemGroup: true },
        },
      },
      messageManagerGroups: ["browsers"],
      remoteTypes: ["web", "webIsolated", "webCOOP+COEP"],
    });
  },

  /**
   * Takes a tab's room back as a new page loads in it.
   *
   * @param {Window} win A browser window with the Workspace panel.
   */
  startWindow(win) {
    lazy.SvalTabBrowser.of(win).addTabsProgressListener({
      onLocationChange(browser, webProgress, request, location, flags) {
        if (
          webProgress.isTopLevel &&
          !(flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT)
        ) {
          containerOf(browser)?.removeAttribute(ROOM_ATTR);
        }
      },
    });
  },

  /**
   * Gives the page the room, in Zero-G.
   *
   * @param {Element} browser
   * @param {string} canvas The page's canvas colour, as CSS.
   */
  async open(browser, canvas) {
    const container = containerOf(browser);
    if (
      !lazy.zeroG() ||
      !container ||
      container.hasAttribute(ROOM_ATTR) ||
      opening.has(browser)
    ) {
      return;
    }
    opening.add(browser);
    const colour = await topColour(browser, canvas);
    opening.delete(browser);
    if (!lazy.zeroG() || !browser.isConnected) {
      return;
    }
    container.style.setProperty("--sval-zero-g-page-bg", colour);
    container.setAttribute(ROOM_ATTR, "");
    slide(container, "in");
    tell(browser, true);
  },

  /**
   * Takes the room back.
   *
   * @param {Element} browser
   */
  close(browser) {
    const container = containerOf(browser);
    if (container?.hasAttribute(ROOM_ATTR)) {
      container.removeAttribute(ROOM_ATTR);
      slide(container, "out");
    }
    tell(browser, false);
  },

  /**
   * Takes every room in `win` back, as Zero-G ends.
   *
   * @param {Window} win
   */
  closeAll(win) {
    for (const container of win.document.querySelectorAll(
      `.browserContainer[${ROOM_ATTR}]`
    )) {
      container.removeAttribute(ROOM_ATTR);
      const browser = container.querySelector(".browserStack > browser");
      if (browser) {
        tell(browser, false);
      }
    }
  },
};

/** A page's top frame, as its room sees it. */
export class SvalZeroGRoomParent extends JSWindowActorParent {
  receiveMessage({ name, data }) {
    const browser = this.browsingContext.top.embedderElement;
    if (!browser) {
      return;
    }
    if (name === "SvalZeroGRoom:Ask") {
      SvalZeroGRoom.open(browser, String(data?.background ?? ""));
    } else if (name === "SvalZeroGRoom:GiveBack") {
      SvalZeroGRoom.close(browser);
    }
  }
}
