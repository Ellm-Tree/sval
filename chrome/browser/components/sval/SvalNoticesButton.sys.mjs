/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The header's notices button and its popover (messages spec §5): Sval's
 * update notices, which Firefox shows on the app menu button Sval's header
 * does not draw, and Sval's own notices about itself. The button shows, badged, only while a notice exists, and
 * the popover lists each notice with its buttons. A dismissed notice is one
 * row that runs its main action, as Firefox's app menu keeps it as a banner.
 *
 * The lines are `SvalAppNotices.toolbarLines`', drawn as the popover shows and
 * again whenever `watchNotices` reports a change.
 *
 * The popover opens itself once for each notice not yet dismissed, in the
 * active window, as Firefox opens its doorhanger
 * (`PanelUI.updateNotifications`). Opened so, it stays until the button is
 * clicked or a notice's button is, as the doorhanger is `noautohide`: a
 * click elsewhere, or a window resized as it opens, would close it unseen.
 */

import {
  toolbarLines,
  watchNotices,
} from "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs";
import {
  pendingRequests,
  watchRequests,
} from "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs";
import { drawRequest } from "moz-src:///browser/components/sval/SvalAgentRequestLine.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

export const NOTICES_BUTTON_ID = "sval-notices-button";
export const NOTICES_PANEL_ID = "sval-notices-panel";

/** Per window, its popover once built. */
const panels = new WeakMap();

/**
 * The notices, each a line's `source`, and agents' requests the popover has
 * opened itself for.
 */
const opened = new WeakSet();

/**
 * Per open popover, the line of each request it shows: `{line, start, stop}`,
 * `start` until the line's hold has begun and `stop` from then on.
 */
const requestLines = new WeakMap();

/**
 * @param {Window} win
 * @returns {object[]} The agents' requests `win` shows: none in a private
 *   window, where an agent has no business.
 */
function requestsFor(win) {
  return lazy.PrivateBrowsingUtils.isWindowPrivate(win)
    ? []
    : pendingRequests();
}

/**
 * Stops the holds of the request lines `panel` shows, and has the next
 * {@link fill} draw them all.
 *
 * @param {Element} panel
 */
function forgetLines(panel) {
  for (const { stop } of requestLines.get(panel)?.values() ?? []) {
    stop?.();
  }
  requestLines.delete(panel);
}

/**
 * Starts the hold of each request line not yet held, once `panel` shows: a
 * hold that ran while the popover was opening would end before the user has
 * seen the line for that long.
 *
 * @param {Element} panel
 */
function startHolds(panel) {
  for (const entry of requestLines.get(panel)?.values() ?? []) {
    entry.stop ??= entry.start();
  }
}

/**
 * A button that closes the popover, then runs `action`. It closes first
 * because an action can raise or remove a notice, and so redraw or hide the
 * popover it was clicked in.
 *
 * @param {Element} panel
 * @param {object} action `{ label, run }`.
 * @param {string} className
 * @returns {Element}
 */
function actionButton(panel, action, className) {
  const button = htmlElement(
    panel.ownerDocument,
    "button",
    { className },
    action.label
  );
  button.type = "button";
  button.addEventListener("click", () => {
    panel.hidePopup();
    action.run();
  });
  return button;
}

/**
 * One line: a notice's tile, sentence and buttons, secondary then primary,
 * or a banner's one row.
 *
 * @param {Element} panel
 * @param {object} line From `toolbarLines`.
 * @returns {Element}
 */
function drawLine(panel, line) {
  const doc = panel.ownerDocument;
  const tile = htmlElement(doc, "span", { className: "sval-notice-tile" });
  tile.setAttribute("aria-hidden", "true");
  if (line.icon) {
    tile.dataset.icon = line.icon;
  }
  if (line.banner) {
    const row = actionButton(
      panel,
      { label: "", run: line.run },
      "sval-notice sval-notice-row"
    );
    row.append(
      tile,
      htmlElement(doc, "span", { className: "sval-notice-text" }, line.banner)
    );
    return row;
  }
  const [main, secondary, ...links] = line.actions;
  const words = htmlElement(
    doc,
    "p",
    { className: "sval-notice-text" },
    ...(line.title ? [htmlElement(doc, "strong", {}, line.title)] : []),
    line.text
  );
  for (const link of links) {
    words.append(" ", actionButton(panel, link, "sval-notice-link text-link"));
  }
  const buttons = htmlElement(
    doc,
    "div",
    { className: "sval-notice-buttons" },
    actionButton(panel, secondary, "footer-button small-button"),
    actionButton(panel, main, "footer-button small-button primary")
  );
  return htmlElement(
    doc,
    "div",
    { className: "sval-notice" },
    tile,
    htmlElement(doc, "div", { className: "sval-notice-body" }, words, buttons)
  );
}

/**
 * Draws the popover's lines: agents' requests first, oldest first, then the
 * notices. A request's line is drawn once while the popover is open, and
 * stays in place as others come and go: one drawn or inserted again would
 * be held again, and its sweep would start over.
 *
 * @param {Element} panel
 * @param {object[]} lines From `toolbarLines`.
 * @param {object[]} requests From `requestsFor`.
 */
function fill(panel, lines, requests) {
  let shown = requestLines.get(panel);
  if (!shown) {
    shown = new Map();
    requestLines.set(panel, shown);
    panel.replaceChildren(htmlElement(panel.ownerDocument, "div"));
  }
  const list = panel.firstElementChild;
  const scrolled = list.scrollTop;
  for (const [request, { line, stop }] of shown) {
    if (!requests.includes(request)) {
      stop?.();
      line.remove();
      shown.delete(request);
    }
  }
  for (const line of [...list.children]) {
    if (!line.classList.contains("sval-request")) {
      line.remove();
    }
  }
  for (const request of requests) {
    if (!shown.has(request)) {
      const entry = drawRequest(panel.documentGlobal, request);
      shown.set(request, { ...entry, stop: null });
      list.append(entry.line);
    }
  }
  list.append(...lines.map(line => drawLine(panel, line)));
  list.scrollTop = scrolled;
  if (panel.state === "open") {
    startHolds(panel);
  }
}

/**
 * The window's popover, built on first use.
 *
 * @param {Window} win
 * @returns {object} the popover, as `SvalPopover.create` gave it.
 */
function panelFor(win) {
  let handle = panels.get(win);
  if (handle) {
    return handle;
  }
  handle = SvalPopover.create(win.document, {
    name: NOTICES_PANEL_ID,
    label: text("notices-panel-label"),
    // An arrow panel's default flip shrinks a popover that reaches past the
    // screen (`nsMenuPopupFrame::FlipOrResize`), cutting off its content; a
    // slide moves it whole (`nsMenuPopupFrame::SlideOrResize`).
    attributes: { flip: "slide", orient: "vertical" },
    // Grows from its button, reaching past it as the header's popovers do.
    stem: { hang: true },
    onShowing: () => {
      forgetLines(handle.popup);
      fill(handle.popup, toolbarLines(win), requestsFor(win));
    },
    onShown: () => startHolds(handle.popup),
    onHidden: () => {
      forgetLines(handle.popup);
      handle.popup.removeAttribute("noautohide");
      handle.popup.removeAttribute("noautofocus");
    },
  });
  onLanguageChange(win, () =>
    handle.popup.setAttribute("aria-label", text("notices-panel-label"))
  );
  panels.set(win, handle);
  return handle;
}

export const SvalNoticesButton = {
  /**
   * After the window's delayed startup, once the header holds the button:
   * shows it for the notices already raised, and follows them from then on.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    const update = () => this.update(win);
    const forget = watchNotices(update);
    const forgetRequests = watchRequests(update);
    // A notice raised while no window was active opens on the next one.
    win.addEventListener("activate", update);
    win.addEventListener(
      "unload",
      () => {
        forget();
        forgetRequests();
      },
      { once: true }
    );
    this.update(win);
    // An open popover's lines are read again from what raised them.
    onLanguageChange(win, update);
  },

  /**
   * Shows the button, badged, while the window has a notice, and redraws an
   * open popover, closing it once nothing is left. Opens the popover for an
   * undismissed notice it has not opened for, while the window is active.
   *
   * @param {Window} win
   */
  update(win) {
    const lines = toolbarLines(win);
    const requests = requestsFor(win);
    const any = !!(lines.length || requests.length);
    const button = win.document.getElementById(NOTICES_BUTTON_ID);
    if (button) {
      button.hidden = !any;
      button.toggleAttribute("badged", any);
    }
    const panel = panels.get(win)?.popup;
    if (!panel || panel.state === "closed" || panel.state === "hiding") {
      const fresh = [
        ...requests.filter(request => !opened.has(request)),
        ...lines
          .filter(line => !line.banner && !opened.has(line.source))
          .map(line => line.source),
      ];
      if (
        fresh.length &&
        Services.focus.activeWindow === win &&
        button?.checkVisibility()
      ) {
        fresh.forEach(notice => opened.add(notice));
        const { popup } = panelFor(win);
        popup.setAttribute("noautohide", "true");
        // A panel opened without it clears the window's focus
        // (`nsXULPopupManager::ShowPopupCallback`), and the user's typing in
        // the page would stop reaching it.
        popup.setAttribute("noautofocus", "true");
        this.open(win);
      }
      return;
    }
    if (any) {
      fill(panel, lines, requests);
    } else {
      panel.hidePopup();
    }
  },

  /**
   * Opens the popover under the button, or closes it if it is open.
   *
   * @param {Window} win
   * @param {object} [options]
   * @param {boolean} [options.focus] Whether the popover takes the focus, as
   *   it does when opened from the keyboard.
   */
  open(win, { focus = false } = {}) {
    const button = win.document.getElementById(NOTICES_BUTTON_ID);
    if (!button || button.hidden) {
      return;
    }
    const handle = panelFor(win);
    if (handle.isOpen()) {
      handle.close();
      return;
    }
    handle.openFrom(button, "bottomright topright", { focus });
  },

  /**
   * @param {Window} win A browser window.
   * @returns {object} its popover, as `SvalPopover.create` gave it.
   */
  popoverOf(win) {
    return panelFor(win);
  },
};
