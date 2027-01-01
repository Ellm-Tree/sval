/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { HTML_NS } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

/**
 * Loads a Settings page again in its tab, for a change of Sval's language,
 * with nothing to see but the words changing.
 *
 * Settings formats most of its words as its scripts load and build the
 * page, so the page shows another language by being built again. The
 * document it is built in is new, and what a new document can't know is
 * kept here across the load: what the page says of its own state, and a
 * picture of the page as it was. The picture covers the new document from
 * the moment it has a root, so no frame shows the page half built, and goes
 * once the page has put its state back.
 */

/**
 * Each page being loaded again, by its browsing context, which the old
 * document and the new one share.
 *
 * @type {WeakMap<BrowsingContext, {state: object, address: string, picture: ?HTMLCanvasElement, cover: ?HTMLCanvasElement}>}
 */
const loading = new WeakMap();

/** How many of them have yet to be covered by their picture. */
let waiting = 0;

/**
 * @param {Window} win The page's window.
 * @returns {HTMLCanvasElement} What the window shows, at the screen's
 *   scale. It belongs to the browser window's document, which outlives the
 *   page's.
 */
function pictureOf(win) {
  const scale = win.devicePixelRatio;
  const picture = win.browsingContext.topChromeWindow.document.createElementNS(
    HTML_NS,
    "canvas"
  );
  picture.width = Math.ceil(win.innerWidth * scale);
  picture.height = Math.ceil(win.innerHeight * scale);
  const context = picture.getContext("2d");
  context.scale(scale, scale);
  context.drawWindow(
    win,
    win.scrollX,
    win.scrollY,
    win.innerWidth,
    win.innerHeight,
    "rgba(0,0,0,0)"
  );
  return picture;
}

const observer = {
  /**
   * `document-element-inserted`: a document has its root and nothing else,
   * and has painted nothing.
   *
   * @param {Document} doc
   */
  observe(doc) {
    const context = doc.browsingContext;
    const page = context && loading.get(context);
    if (!page?.picture) {
      return;
    }
    const { picture } = page;
    page.picture = null;
    if (--waiting === 0) {
      Services.obs.removeObserver(observer, "document-element-inserted");
    }
    // Another page loading in the tab is no page to cover or to hand the
    // state to.
    if (doc.documentURIObject.specIgnoringRef !== page.address) {
      loading.delete(context);
      return;
    }
    const cover = doc.createElementNS(HTML_NS, "canvas");
    cover.width = picture.width;
    cover.height = picture.height;
    cover.getContext("2d").drawImage(picture, 0, 0);
    cover.setAttribute("aria-hidden", "true");
    cover.id = "sval-settings-cover";
    cover.style.cssText =
      "position: fixed; inset: 0; width: 100%; height: 100%; z-index: 2147483647;";
    doc.documentElement.append(cover);
    page.cover = cover;
  },
};

export const SvalSettingsReload = {
  /**
   * Loads the page in `win` again.
   *
   * @param {Window} win
   * @param {object} state What the page puts back once it is built again
   *   ({@link take}).
   */
  reload(win, state) {
    // A page whose tab has closed has nothing to load into.
    if (!win.browsingContext) {
      return;
    }
    let picture = null;
    // A page in a tab that isn't showing has no frame to show half built.
    if (win.document.visibilityState === "visible") {
      try {
        picture = pictureOf(win);
      } catch (error) {
        // Without a picture the page still loads again, and shows as it is
        // built.
        SvalLog.warn(
          `settings: no picture of the page (${SvalLog.errorName(error)})`
        );
      }
    }
    if (loading.get(win.browsingContext)?.picture) {
      waiting--;
    }
    loading.set(win.browsingContext, {
      state,
      address: win.document.documentURIObject.specIgnoringRef,
      picture,
      cover: null,
    });
    if (picture && waiting++ === 0) {
      Services.obs.addObserver(observer, "document-element-inserted");
    }
    win.location.reload();
  },

  /**
   * For a page that has been built: the state its last document left, if
   * {@link reload} loaded it.
   *
   * @param {Window} win
   * @returns {?{state: object, uncover: () => void}} `uncover` shows the
   *   page, once the state is back in it.
   */
  take(win) {
    const page = loading.get(win.browsingContext);
    if (!page) {
      return null;
    }
    loading.delete(win.browsingContext);
    if (page.picture && --waiting === 0) {
      Services.obs.removeObserver(observer, "document-element-inserted");
    }
    return { state: page.state, uncover: () => page.cover?.remove() };
  },
};
