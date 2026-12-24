/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Tab hover previews in the Workspace panel: Firefox's tab preview panel
 * (`#tab-preview-panel` and its sheet, `tab-hover-preview.css`), shown
 * beside a tab's row when the pointer rests on it or keyboard focus moves to
 * it. Firefox's pref turns it on and off (`browser.tabs.hoverPreview.enabled`),
 * and its delay is the tooltip's (`ui.tooltip.delay_ms`).
 *
 * - **It opens beside the panel.** The preview anchors to the row and sits
 *   past the panel's outer edge, on whichever side the panel is, so it never
 *   covers the panel.
 * - **The picture is the Ctrl+Tab switcher's** (`SvalTabSwitcher`), kept in
 *   memory and drawn at the switcher's own moments, and the tab on screen is
 *   drawn afresh as its preview opens. A tab with no picture yet shows the
 *   panel's title and address alone.
 * - **A row with no tab behind it previews too.** A window makes a tab for
 *   each of its Workspace's rows when it shows the Workspace, and for a row
 *   added later, such as a Satellite Feed's new item, only when the user
 *   opens it. Such a row's preview shows its name and address.
 * - **It waits as a tooltip does.** The first preview waits out the delay,
 *   and pointing at another row meanwhile keeps the wait already begun. For
 *   a moment after one hides, the next opens at once, so moving along the
 *   rows does not wait at each.
 * - **It shows only in the active window, and while no other panel or menu
 *   is open.** A popup counts while it is open or opening, read as the
 *   preview is asked for, so one that went without a `popuphiding` never
 *   holds previews off.
 * - **It goes:** at the next frame once the pointer or focus leaves the row,
 *   unless it came back, and at once on a click, as the panel scrolls, on a
 *   tab switch and on Escape. While it shows, Escape hides it and does
 *   nothing else.
 * - **The row's own tooltip shows only while previews are off**, since the
 *   preview shows the same title and address.
 *
 * Only tab rows have a preview: groups, Splits, pins and Favorites do not.
 */

import {
  draw,
  keptPreview,
} from "moz-src:///browser/components/sval/SvalTabSwitcher.sys.mjs";

/** How long after a preview hides the next one opens with no delay, in ms. */
const NO_DELAY_AFTER_HIDE = 300;

/** The preview panel in a browser window's popup set. */
const PANEL_ID = "tab-preview-panel";

/**
 * A tab's address as the preview shows it: the host without `www.`, or an
 * `about:` page whole, and for Reader View the page it shows.
 *
 * @param {string} spec
 * @returns {string}
 */
function shortAddress(spec) {
  let url = URL.parse(spec);
  if (url?.protocol == "about:" && url.pathname == "reader") {
    url = URL.parse(url.searchParams.get("url") ?? "");
  }
  if (!url) {
    return spec;
  }
  return url.protocol == "about:"
    ? url.href
    : url.hostname.replace(/^w{3}\./, "");
}

/**
 * One window's preview: the tab it is for, where it anchors, and the wait
 * before it opens.
 */
class HoverPreview {
  #win;
  #panel;
  /** @type {Element|null} */
  #tab = null;
  /** `{ anchor, position, x, y, thumbnail }`, the picture an element or null. */
  #source = null;
  #openTimer = null;
  #noDelayTimer = null;
  /** The frame a hide for a left row waits for, which a show cancels. */
  #hideFrame = null;

  constructor(win) {
    this.#win = win;
    this.#panel = win.document.getElementById(PANEL_ID);
    win.addEventListener("TabSelect", () => {
      if (this.#tab) {
        this.hide();
      }
    });
  }

  get panel() {
    return this.#panel;
  }

  get isOpen() {
    return ["open", "showing"].includes(this.#panel.state);
  }

  /**
   * Shows `tab`'s preview from `source`, after the delay unless one is
   * showing or just hid.
   *
   * @param {Element} tab The tab, or for a row with no tab yet the row.
   * @param {object} source `{ anchor, position, x, y, thumbnail }`, and for
   *   a row with no tab `title` and `uri`.
   */
  show(tab, source) {
    // The pointer came back before the hide for the row it left.
    this.#win.cancelAnimationFrame(this.#hideFrame);
    this.#hideFrame = null;
    if (!this.#canShow()) {
      return;
    }
    if (this.#tab === tab && this.#panel.state == "open") {
      return;
    }
    this.#tab?.removeEventListener("TabAttrModified", this);
    this.#tab = tab;
    this.#source = source;
    tab.addEventListener("TabAttrModified", this);
    if (this.isOpen) {
      this.#fill();
      return;
    }
    if (this.#openTimer) {
      return;
    }
    const delay = this.#noDelayTimer
      ? 0
      : Services.prefs.getIntPref("ui.tooltip.delay_ms", 500);
    this.#openTimer = this.#win.setTimeout(() => {
      this.#openTimer = null;
      if (!this.#tab || !this.#canShow()) {
        return;
      }
      this.#fill();
      const { anchor, position, x, y } = this.#source;
      this.#panel.openPopup(anchor, { position, x, y });
    }, delay);
  }

  /**
   * Hides the preview: at once, or for `tab` at the next frame, if it is
   * still `tab`'s then. Firefox's switch for keeping popups open while
   * debugging keeps it too (`ui.popup.disable_autohide`).
   *
   * @param {Element|null} [tab]
   */
  hide(tab = null) {
    if (Services.prefs.getBoolPref("ui.popup.disable_autohide", false)) {
      return;
    }
    if (tab) {
      if (this.#tab === tab && !this.#hideFrame) {
        this.#hideFrame = this.#win.requestAnimationFrame(() => {
          this.#hideFrame = null;
          if (this.#tab === tab) {
            this.hide();
          }
        });
      }
      return;
    }
    this.#win.cancelAnimationFrame(this.#hideFrame);
    this.#hideFrame = null;
    this.#win.clearTimeout(this.#openTimer);
    this.#openTimer = null;
    this.#tab?.removeEventListener("TabAttrModified", this);
    this.#tab = null;
    this.#source = null;
    this.#panel.hidePopup();
    this.#win.clearTimeout(this.#noDelayTimer);
    this.#noDelayTimer = this.#win.setTimeout(() => {
      this.#noDelayTimer = null;
    }, NO_DELAY_AFTER_HIDE);
  }

  handleEvent(event) {
    if (event.type == "TabAttrModified" && event.target === this.#tab) {
      this.#fill();
    }
  }

  #canShow() {
    const otherOpen = [
      ...this.#win.document.querySelectorAll("panel, menupopup"),
    ].some(
      popup =>
        popup !== this.#panel && ["open", "showing"].includes(popup.state)
    );
    return !otherOpen && this.#win == Services.focus.activeWindow;
  }

  #fill() {
    const tab = this.#tab;
    const panel = this.#panel;
    const { title, uri } = this.#source;
    const address = uri ?? tab.linkedBrowser?.currentURI.spec;
    panel.querySelector(".tab-preview-title").textContent = title ?? tab.label;
    panel.querySelector(".tab-preview-uri").textContent = address
      ? shortAddress(address)
      : "";
    const picture = this.#source.thumbnail;
    const frame = panel.querySelector(".tab-preview-thumbnail-container");
    frame.classList.toggle("hide-thumbnail", !picture);
    if (frame.firstChild !== picture) {
      frame.replaceChildren(...(picture ? [picture] : []));
    }
    const { anchor, position, x, y } = this.#source;
    panel.moveToAnchor(anchor, position, x, y);
  }
}

/** Each window's preview, made on first use. */
const previews = new WeakMap();

/**
 * @param {Window} win A browser window.
 * @returns {HoverPreview}
 */
function previewOf(win) {
  if (!previews.has(win)) {
    previews.set(win, new HoverPreview(win));
  }
  return previews.get(win);
}

/**
 * Hides `win`'s tab preview at once, if one shows or waits to.
 *
 * @param {Window} win A browser window.
 */
export function hideHoverPreview(win) {
  previews.get(win)?.hide();
}

/** Firefox's switch for its tab hover preview, which Sval's Settings show. */
export const HOVER_PREVIEW_PREF = "browser.tabs.hoverPreview.enabled";

const HTML_NS = "http://www.w3.org/1999/xhtml";

/** A tab's row in the Workspace panel's tree. */
const TAB_ROW = '.sval-row[data-kind="tab"]';

/** Between the panel's edge and the preview, and down from the row's top. */
const GAP_X = 6;
const GAP_Y = 3;

/**
 * @returns {boolean} whether previews are on.
 */
function enabled() {
  return Services.prefs.getBoolPref(HOVER_PREVIEW_PREF, false);
}

export const SvalTabHoverPreview = {
  /**
   * Listens on a window's Workspace panel for what shows and hides a tab's
   * preview, once the panel's container exists.
   *
   * @param {Window} win A browser window with a Workspace panel.
   */
  mount(win) {
    const doc = win.document;
    const container = doc.getElementById("sval-panel-container");
    if (!container) {
      return;
    }
    const preview = previewOf(win);
    /** The row a preview is for, shown or waiting for the delay. */
    let current = null;

    const tabOf = row => win.SvalPanel?.observer?.tabFor(row.dataset.nodeId);

    // The tab on screen is drawn as its preview opens, since its page is in
    // front of the user; every other tab shows the picture kept for it.
    const show = async row => {
      if (!enabled() || moving()) {
        return;
      }
      const tab = tabOf(row);
      const url = tab ? null : win.SvalPanel?._rowFor(row.dataset.nodeId)?.url;
      if (!tab && !url) {
        return;
      }
      current = row;
      const thumbnail = tab?.selected
        ? await draw(tab)
        : tab && keptPicture(tab);
      if (current !== row || !enabled()) {
        return;
      }
      const source = sourceFor(row, thumbnail);
      if (!tab) {
        source.title = row.querySelector(".sval-row-name").textContent;
        source.uri = url;
      }
      preview.show(tab ?? row, source);
    };

    const keptPicture = tab => {
      const url = keptPreview(tab);
      if (!url) {
        return null;
      }
      const img = doc.createElementNS(HTML_NS, "img");
      img.className = "sval-hover-picture";
      img.setAttribute("alt", "");
      img.src = url;
      return img;
    };

    const sourceFor = (row, thumbnail) => {
      const rowRect = row.getBoundingClientRect();
      const panelRect = container.getBoundingClientRect();
      const panelAtStart =
        panelRect.left + panelRect.width / 2 < win.innerWidth / 2;
      return {
        anchor: row,
        position: panelAtStart ? "topright topleft" : "topleft topright",
        x: panelAtStart
          ? panelRect.right - rowRect.right + GAP_X
          : panelRect.left - rowRect.left - GAP_X,
        y: GAP_Y,
        thumbnail,
      };
    };

    // Leaving a row lets the preview stay a frame for the pointer to come
    // back, and a forced hide is at once. Either ends a wait for the delay.
    const hide = ({ force = false } = {}) => {
      const row = current;
      current = null;
      if (!row) {
        return;
      }
      preview.hide(force ? null : (tabOf(row) ?? row));
    };

    // A swipe that drags the tab list, or a switch that slides it, puts
    // any preview away at once and opens none (`sval-panel.css`).
    const moving = () =>
      doc.documentElement.matches(
        ":is([data-sval-switching], [data-sval-swiping])"
      );
    new win.MutationObserver(() => {
      if (moving()) {
        hide({ force: true });
      }
    }).observe(doc.documentElement, {
      attributeFilter: ["data-sval-switching", "data-sval-swiping"],
    });

    const isOpen = () => preview.isOpen;

    // A tab switch hides the preview while the row stays `current` under
    // the pointer. The pointer crossing into another part of the row shows
    // it again; a repeat during the delay keeps the delay
    // (`HoverPreview.show`).
    container.addEventListener("mouseover", event => {
      const row = event.target.closest?.(TAB_ROW);
      if (row && (row !== current || !isOpen())) {
        show(row);
      }
    });
    container.addEventListener("mouseout", event => {
      if (current && !current.contains(event.relatedTarget)) {
        hide();
      }
    });
    container.addEventListener("mouseleave", () => hide());
    container.addEventListener("focusin", event => {
      const row = event.target;
      if (row.matches?.(TAB_ROW) && row.matches(":focus-visible")) {
        show(row);
      }
    });
    container.addEventListener("focusout", event => {
      if (current && event.target === current) {
        hide();
      }
    });
    // A row the panel draws anew is a new element, and the old one leaves the
    // document. A preview anchored to the old one is placed with no anchor,
    // away from the row and over whatever is there, so it goes at once.
    new win.MutationObserver(() => {
      const { panel } = preview;
      const stranded = panel.state === "open" && !panel.anchorNode?.isConnected;
      if (stranded || (current && !current.isConnected)) {
        current = null;
        preview.hide();
      }
    }).observe(container, { childList: true, subtree: true });
    container.addEventListener("mousedown", () => hide({ force: true }), true);
    container.addEventListener("scroll", () => hide({ force: true }), true);
    // Ahead of the tree's own keys, where Escape clears the selection.
    container.addEventListener(
      "keydown",
      event => {
        if (event.key !== "Escape" || !current) {
          return;
        }
        const open = isOpen();
        hide({ force: true });
        if (open) {
          event.preventDefault();
          event.stopPropagation();
        }
      },
      true
    );

    // A tab row's name carries its title and address as a tooltip, which the
    // preview shows itself. The name is HTML, so Gecko shows that tooltip in
    // the document's default tooltip (`nsXULTooltipListener::FindTooltip`),
    // native anonymous content whose events reach the window retargeted to
    // the root element: only `originalTarget` is the tooltip. The `title`
    // stays on the name either way, so assistive technology reads the same
    // row whichever is shown. A button's tooltip says what the button does,
    // which the preview doesn't, so it still shows.
    win.addEventListener(
      "popupshowing",
      event => {
        const tooltip = event.originalTarget;
        if (
          tooltip.localName === "tooltip" &&
          enabled() &&
          tooltip.triggerNode?.closest?.(TAB_ROW) &&
          !tooltip.triggerNode.closest("button") &&
          container.contains(tooltip.triggerNode)
        ) {
          event.preventDefault();
        }
      },
      true
    );
  },
};
