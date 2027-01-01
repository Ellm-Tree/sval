/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Quick Peek (link routing spec §5): the click the user chose for it, Alt-click
 * (Option-click on macOS) unless they chose another in Settings › Keyboard
 * shortcuts, opens a link in a page in a live overlay over the tab, which the
 * user closes, or keeps as a tab or a split.
 *
 * The click reaches the parent as every click on a link with a modifier does,
 * through Firefox's `ClickHandlerParent`, which `quick-peek-click.patch` has
 * ask {@link SvalQuickPeek.openClick} first. The choices other than Alt-click are
 * clicks Firefox opens a tab or a window for (`BrowserUtils.whereToOpenLink`),
 * so the Quick Peek takes the click in Firefox's place, and Firefox opens the link
 * where it would whenever no Quick Peek can open.
 *
 * The page is a real tab of the window, opened in the background in the jar
 * of the tab it came from and hidden from everything that walks the window's
 * tabs (`gBrowser.hideTab`). Its own panel, which already holds its
 * `<browser>`, is drawn over the content area (`sval-quick-peek.css`) and made
 * active, as Firefox keeps a split's panels active together
 * (`showSplitViewPanels`). So keeping it moves no browser and swaps no
 * docshell: the same tab is shown and filed through the path every new tab
 * takes (`SvalTabs` `fileTab`), and split through the panel's own write
 * (`splitBeside`). Until then it is marked (`SvalQuickPeekTab`) and no node
 * describes it, since an open Quick Peek belongs to no workspace.
 *
 * A Quick Peek closes on Escape, Close Tab (`cmd_close`), a click outside it, or its
 * close button, and when the window shows another tab or the tab under it closes or goes to another
 * page. Its page goes to History as any visited page does, and to no
 * recently-closed list, because the user dismissed it. A Quick Peek stays open while
 * another window is in front: it belongs to its window, as a split does.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  SPLIT_MAX_PANES,
  isPane,
  splitHasRoom,
} from "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs";
import {
  isQuickPeek,
  markQuickPeek,
  unmarkQuickPeek,
} from "moz-src:///browser/components/sval/SvalQuickPeekTab.sys.mjs";
import { isPin } from "moz-src:///browser/components/sval/SvalPinTab.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { PageAddress } from "moz-src:///browser/components/sval/SvalPageAddress.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  COPY_CLEAN_ADDRESS_KEY,
  ariaShortcut,
  describeKey,
  describeOpenKey,
  isOpenFileKeyCommand,
  keycap,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";

const text = textFrom("sval/window.ftl");

/** Stands where `quick-peek-from`'s `$name` goes while the chip is built. */
const FROM_NAME_MARK = "\uFFFC";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  cleanAddressName:
    "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs",
  cleanAddressOf: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  BrowserUtils: "resource://gre/modules/BrowserUtils.sys.mjs",
  copyAndConfirm: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  E10SUtils: "resource://gre/modules/E10SUtils.sys.mjs",
  linkLoad: "moz-src:///browser/components/sval/SvalLinkClick.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  loadOf: "moz-src:///browser/components/sval/SvalLinkClick.sys.mjs",
  SvalLoadLine: "moz-src:///browser/components/sval/SvalLoadLine.sys.mjs",
});
ChromeUtils.defineLazyGetter(
  lazy,
  "SvalProtectionButton",
  () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
    ).SvalProtectionButton
);

/**
 * Whether a click opens a Quick Peek (link routing spec §7). Synced. Settings ›
 * Links' switch and the Keyboard shortcuts pane's Off both write it.
 */
export const QUICK_PEEK_PREF = "browser.sval.quickPeek.enabled";

/**
 * The modifiers of the click that opens a Quick Peek, one of {@link QUICK_PEEK_CLICKS}.
 * It stays on the device, as `CustomKeys` keeps the user's keys.
 */
export const QUICK_PEEK_CLICK_PREF = "browser.sval.quickPeek.click";

/**
 * The clicks a Quick Peek may take, as a `<key>`'s `modifiers`, the default first.
 * Each holds Alt: a click without it is one a page or Firefox already
 * answers. Accel and Shift alone, and together, stay Firefox's
 * (`BrowserUtils.whereToOpenLink`), and a click with Control is a right
 * click on macOS (`dom.event.treat_ctrl_click_as_right_click.disabled`).
 */
export const QUICK_PEEK_CLICKS = Object.freeze([
  "alt",
  "accel,alt",
  "alt,shift",
]);

const QUICK_PEEK_CSS = "chrome://browser/content/sval/sval-quick-peek.css";

/** The Split button's tooltips, by message id. */
const SPLIT_FULL_TIP = "quick-peek-split-full";
const SPLIT_JOIN_TIP = "quick-peek-split-join";
const SPLIT_NEW_TIP = "quick-peek-split-new";
const SPLIT_PIN_TIP = "quick-peek-split-pin";

/** window -> the Quick Peek open in it. */
const quickPeeks = new WeakMap();

/** The windows `sval-quick-peek.css` is loaded in, which a window takes once. */
const styled = new WeakSet();

/**
 * Whether `win` is a window a Quick Peek opens in: a normal browser window, whose
 * panel files its tabs. A popup (`toolbar.visible` false, as
 * `BrowserDOMWindow` tells them apart) shows the one page that opened it.
 *
 * @param {Window} win
 * @returns {boolean}
 */
function canQuickPeekIn(win) {
  return !win.closed && win.toolbar.visible && !!win.SvalPanel?.observer;
}

/**
 * The modifiers of the click that opens a Quick Peek: the user's choice when it is
 * one of {@link QUICK_PEEK_CLICKS}, else the default.
 *
 * @returns {string} as a `<key>`'s `modifiers`.
 */
export function quickPeekClick() {
  const chosen = Services.prefs.getStringPref(QUICK_PEEK_CLICK_PREF, "");
  return QUICK_PEEK_CLICKS.includes(chosen) ? chosen : QUICK_PEEK_CLICKS[0];
}

/**
 * The modifiers a click was made with, as a `<key>`'s `modifiers` in the
 * order {@link QUICK_PEEK_CLICKS} spells them, with the platform's accel key as
 * "accel".
 *
 * @param {{altKey: boolean, ctrlKey: boolean, metaKey: boolean, shiftKey: boolean}} click
 * @returns {string}
 */
export function clickModifiers({ altKey, ctrlKey, metaKey, shiftKey }) {
  const mac = AppConstants.platform === "macosx";
  const accel = mac ? metaKey : ctrlKey;
  const other = mac ? ctrlKey : metaKey;
  return [
    accel && "accel",
    altKey && "alt",
    other && (mac ? "control" : "meta"),
    shiftKey && "shift",
  ]
    .filter(Boolean)
    .join(",");
}

/**
 * @param {object} click A click's modifiers, as {@link clickModifiers} takes them.
 * @returns {boolean} whether they are the Quick Peek's click.
 */
function isQuickPeekClick(click) {
  return clickModifiers(click) === quickPeekClick();
}

/**
 * The tab browser a document is in, when the document is a web page: a
 * privileged page of the browser's own opens no Quick Peek.
 *
 * @param {WindowGlobalParent} wgp
 * @returns {Element|null}
 */
function webBrowserOf(wgp) {
  const type = wgp.domProcess?.remoteType;
  return type && lazy.E10SUtils.isWebRemoteType(type)
    ? wgp.browsingContext.top.embedderElement
    : null;
}

/**
 * Tells extensions that `tab` became its window's active tab, as a tab
 * switch's `TabSelect` does. A Quick Peek's page is the page on screen, so
 * the tabs API reports it as the active tab while it shows
 * (`ext-sval.js`).
 *
 * @param {object} tab
 * @param {object} previousTab
 */
function announceActive(tab, previousTab) {
  tab.dispatchEvent(
    new tab.documentGlobal.CustomEvent("SvalActiveTabChange", {
      bubbles: true,
      detail: { previousTab },
    })
  );
}

/**
 * One window's open Quick Peek.
 */
class QuickPeek {
  /**
   * @param {Window} win
   * @param {object} owner The tab the Quick Peek opens over.
   * @param {object|null} [from] The pin it opens from, `{ name, icon }`,
   *   which its bar names (pins spec §12.6).
   */
  constructor(win, owner, from = null) {
    this.win = win;
    this.owner = owner;
    this.from = from;
    this.tab = null;
    this.panel = null;
    this.bar = null;
    /** The bar's address and shield. */
    this.address = null;
    /** Whether keeping it has begun, after which nothing closes it. */
    this.kept = false;
    /** The address asked for, shown until the page has one. */
    this.href = "";
    /** Stops the bar's loading line following the page. */
    this.stopLine = null;
    this.progress = {
      onLocationChange: (browser, webProgress, request, location, flags) =>
        this.onLocationChange(browser, webProgress, flags),
      onSecurityChange: browser => this.onPageState(browser),
      onContentBlockingEvent: browser => this.onPageState(browser),
    };
  }

  /**
   * Opens `load.href` in a new background tab in the owner's jar, with what
   * Firefox's own link click passes a new tab (`ClickHandlerParent`
   * `contentAreaClick`), and shows its panel over the content area. A tab a
   * page asks for itself carries the page's `openWindowInfo`, and the page
   * loads the address into the tab Gecko made for it.
   *
   * @param {object} load
   */
  open(load) {
    const { win, owner } = this;
    const { document: doc } = win;
    this.href = load.href;
    const mark = event => markQuickPeek(event.target);
    win.addEventListener("TabOpen", mark, { capture: true });
    try {
      this.tab = lazy.SvalTabBrowser.of(win).addTab(load.href, {
        inBackground: true,
        skipAnimation: true,
        userContextId: owner.userContextId,
        // An isolated tab's Quick Peek stays in its jar, as a page the tab
        // shows (`SvalIsolatedTabs`).
        svalKeepJar: true,
        charset: owner.linkedBrowser.characterSet,
        referrerInfo: load.referrerInfo,
        triggeringPrincipal: load.triggeringPrincipal,
        originPrincipal: load.originPrincipal,
        originStoragePrincipal: load.originStoragePrincipal,
        triggeringRemoteType: load.triggeringRemoteType,
        policyContainer: load.policyContainer,
        // The owner as the page's opener lets Gecko close the tab when its
        // load turns out to be a download (`MaybeCloseWindowHelper`), as it
        // closes the tab a link click opens.
        openerBrowser: owner.linkedBrowser,
        allowInheritPrincipal: true,
        hasValidUserGestureActivation: true,
        textDirectiveUserActivation: true,
        openWindowInfo: load.openWindowInfo ?? null,
        skipLoad: !!load.openWindowInfo,
      });
    } finally {
      win.removeEventListener("TabOpen", mark, { capture: true });
    }
    if (!this.tab || !isQuickPeek(this.tab)) {
      return false;
    }
    lazy.SvalTabBrowser.of(win).hideTab(this.tab);

    if (!styled.has(win)) {
      styled.add(win);
      win.windowUtils.loadSheetUsingURIString(
        QUICK_PEEK_CSS,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    this.panel = doc.getElementById(this.tab.linkedPanel);
    this.bar = this.makeBar();
    this.panel.prepend(this.bar);
    this.panel.classList.add("sval-quick-peek-panel");
    lazy.SvalTabBrowser.of(win).tabpanels.setAttribute(
      "sval-quick-peek",
      "true"
    );
    this.activate();
    this.update();
    this.stopLine = lazy.SvalLoadLine.follow(
      win,
      this.bar.querySelector(".sval-load-line"),
      () => this.tab
    );
    // The page's prompts show while it is open (`PopupNotifications`
    // `_activeBrowser`), in place of the tab's under it.
    win.PopupNotifications.anchorVisibilityChange();

    win.addEventListener("keydown", this, { mozSystemGroup: true });
    win.addEventListener("mousedown", this, true);
    win.addEventListener("command", this, true);
    win.addEventListener("DOMWindowClose", this);
    doc.addEventListener("visibilitychange", this);
    for (const type of [
      "TabSelect",
      "TabClose",
      "TabRemotenessChange",
      "TabAttrModified",
    ]) {
      lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(type, this);
    }
    lazy.SvalTabBrowser.of(win).addTabsProgressListener(this.progress);
    this.updateBackForward();
    this.tab.linkedBrowser.focus();
    announceActive(this.tab, owner);
    return true;
  }

  /** @returns {Element} the bar over the page (link routing design, F1). */
  makeBar() {
    const doc = this.win.document;
    const bar = htmlElement(doc, "div", { className: "sval-quick-peek-bar" });
    bar.setAttribute("role", "toolbar");

    this.address = new PageAddress(this.win, () => this.tab.linkedBrowser);

    const copy = htmlElement(doc, "button", {
      className: "sval-quick-peek-copy",
    });
    copy.append(
      htmlElement(doc, "span", { className: "sval-quick-peek-copy-icon" })
    );
    copy.addEventListener("click", () => this.copyAddress(copy));

    const clean = htmlElement(doc, "button", {
      className: "sval-quick-peek-clean",
    });
    clean.append(
      htmlElement(doc, "span", { className: "sval-quick-peek-clean-icon" })
    );
    clean.addEventListener("click", () =>
      this.copyAddress(clean, { clean: true })
    );

    const split = htmlElement(doc, "button", {
      className: "sval-quick-peek-split",
    });
    const splitWords = doc.createTextNode("");
    split.append(
      htmlElement(doc, "span", { className: "sval-quick-peek-split-icon" }),
      splitWords
    );
    split.addEventListener("click", () => this.keep({ split: true }));

    const asTab = htmlElement(doc, "button", {
      className: "sval-quick-peek-tab",
    });
    asTab.addEventListener("click", () => this.keep({ split: false }));

    const close = htmlElement(doc, "button", {
      className: "sval-quick-peek-close",
    });
    close.setAttribute(
      "aria-keyshortcuts",
      ariaShortcut({ keycode: "VK_ESCAPE" })
    );
    close.append(
      htmlElement(doc, "span", { className: "sval-quick-peek-close-icon" })
    );
    close.addEventListener("click", () => this.close());

    const loading = lazy.SvalLoadLine.create(doc);
    loading.classList.add("sval-quick-peek-loading");

    bar.append(this.address.element, copy, clean, split, asTab, close, loading);
    // A label, not a button: the pin stays selected under the dim.
    const chip = this.from
      ? htmlElement(doc, "span", { className: "sval-quick-peek-from" })
      : null;
    const icon = htmlElement(doc, "img", {
      className: "sval-quick-peek-from-icon",
    });
    icon.setAttribute("alt", "");
    if (this.from?.icon) {
      icon.setAttribute("src", this.from.icon);
    }
    const name = htmlElement(
      doc,
      "span",
      { className: "sval-quick-peek-from-name" },
      this.from?.name ?? ""
    );
    if (chip) {
      bar.prepend(chip);
    }
    // The bar's words, which it shows for as long as the Quick Peek is open.
    const label = () => {
      bar.setAttribute("aria-label", text("quick-peek-bar"));
      copy.setAttribute("aria-label", text("quick-peek-copy-address"));
      copy.title = text("quick-peek-copy-address");
      clean.setAttribute("aria-label", lazy.cleanAddressName());
      describeKey(clean, COPY_CLEAN_ADDRESS_KEY, lazy.cleanAddressName());
      splitWords.data = text("quick-peek-open-in-split");
      asTab.textContent = text("quick-peek-open-as-tab");
      describeOpenKey(asTab, text("quick-peek-open-as-tab"));
      close.setAttribute("aria-label", text("quick-peek-close"));
      close.title = text("quick-peek-close-tooltip", {
        key: keycap("VK_ESCAPE"),
      });
      if (!chip) {
        return;
      }
      // One message, cut where its `$name` stands. Fluent may wrap a value
      // in the marks that isolate its direction (U+2068, U+2069), which go
      // with the mark because the name is an element.
      const [before, after] = text("quick-peek-from", {
        name: FROM_NAME_MARK,
      }).split(new RegExp(`\u2068?${FROM_NAME_MARK}\u2069?`));
      const word = words =>
        words
          ? htmlElement(
              doc,
              "span",
              { className: "sval-quick-peek-from-word" },
              words
            )
          : null;
      chip.replaceChildren(
        ...[icon, word(before), name, word(after)].filter(Boolean)
      );
    };
    label();
    onLanguageChange(this, () => {
      label();
      if (this.bar === bar) {
        this.updateSplit(split);
      }
    });
    return bar;
  }

  /**
   * Whether "Open in Split" can add the page: it joins the owner's split,
   * or makes one with it, under the split view's limit of pages
   * (`SvalPanelModel.splitHasRoom`), as the panel's own Alt-click does.
   *
   * @param {Element} button
   */
  updateSplit(button) {
    const panel = this.win.SvalPanel;
    const nodes = panel?.nodes ?? {};
    const id = panel?.observer?.nodeIdFor(this.owner);
    const inSplit = isPane(nodes, id);
    const full = inSplit && !splitHasRoom(nodes, nodes[id].placement.parent);
    // Disabled for assistive technology and still hovered, so the tooltip
    // says why. A tab with no node yet has no place in the tree to split at.
    if (full || !id) {
      button.setAttribute("aria-disabled", "true");
    } else {
      button.removeAttribute("aria-disabled");
    }
    let tip = inSplit ? SPLIT_JOIN_TIP : SPLIT_NEW_TIP;
    button.dataset.split = inSplit ? "join" : "new";
    if (full) {
      tip = SPLIT_FULL_TIP;
      button.dataset.split = "full";
    } else if (isPin(this.owner)) {
      tip = SPLIT_PIN_TIP;
      button.dataset.split = "pin";
    }
    button.title = text(tip, { count: SPLIT_MAX_PANES });
  }

  /**
   * Copies the page's address without the credentials in it, as Copy
   * address copies a tab's (`SvalTabActions` `copyAddress`), and confirms
   * it in a hint on `button`. With `clean`, the tracking parameters come off
   * too, and the hint says whether there were any (`copyCleanAddress`).
   *
   * @param {Element} button The bar's button for the copy.
   * @param {object} [options]
   * @param {boolean} [options.clean]
   */
  copyAddress(button, { clean = false } = {}) {
    const uri = Services.io.createExposableURI(this.uri());
    const cleaned = clean ? lazy.cleanAddressOf(uri) : null;
    lazy.copyAndConfirm(
      this.win,
      (cleaned ?? uri).spec,
      cleaned
        ? "launcher-command-copy-clean-address-done"
        : "launcher-command-copy-address-done",
      button
    );
  }

  /** @returns {nsIURI} the page's address, or the link's until it commits. */
  uri() {
    const browser = this.tab.linkedBrowser;
    return browser.currentURI?.spec === "about:blank" && this.href
      ? Services.io.newURI(this.href)
      : browser.currentURI;
  }

  /**
   * Keeps the page's browser rendering while it shows, as
   * `showSplitViewPanels` does for a split's panes. A process switch gives
   * the browser a new remote tab, which is made active again. A hidden
   * window's pages stop rendering (`on_visibilitychange` in tabbrowser), and
   * so does the Quick Peek's.
   */
  activate() {
    this.tab.linkedBrowser.docShellIsActive = !this.win.document.hidden;
  }

  /** Enables Back and Forward for the page on screen. */
  updateBackForward() {
    this.win.UpdateBackForwardCommands(
      lazy.SvalTabBrowser.of(this.win).webNavigation
    );
  }

  /** Draws the address and the shield. */
  update() {
    const { bar } = this;
    if (!bar) {
      return;
    }
    this.address.update(this.uri());
    this.updateSplit(bar.querySelector(".sval-quick-peek-split"));
  }

  /** @param {Event} event */
  handleEvent(event) {
    switch (event.type) {
      case "keydown":
        this.onKeyDown(event);
        break;
      case "mousedown":
        this.onMouseDown(event);
        break;
      case "command":
        this.onCommand(event);
        break;
      // The page is not asked whether it may go when what it sat over is
      // gone: a page let stay would be left over another tab.
      case "TabSelect":
        this.close({ skipPermitUnload: true });
        break;
      case "visibilitychange":
        this.activate();
        break;
      // As the window starts to close (`nsGlobalWindowOuter::CloseOuter`),
      // while it is open still: a tab removed from a closed window has no
      // window for the tabs API to name (ext-browser.js `setId`). That is
      // before the session store records the window's tabs, so a reopened
      // window brings back no hidden tab nobody kept. The window's own close
      // has asked its pages whether they may go. A page's `window.close()`
      // reaches here too, from its `<browser>`.
      case "DOMWindowClose":
        if (event.target === this.win) {
          this.close({ skipPermitUnload: true });
        }
        break;
      case "TabClose":
        if (event.target === this.tab) {
          this.teardown();
        } else if (event.target === this.owner) {
          this.close({ skipPermitUnload: true });
        }
        break;
      case "TabRemotenessChange":
        if (event.target === this.tab) {
          this.activate();
        }
        break;
      case "TabAttrModified":
        if (event.target === this.tab) {
          this.update();
        }
        break;
    }
  }

  /**
   * Escape closes the Quick Peek, once the page has had it and left it alone
   * (`_maybeRequestReplyFromRemoteContent`, as the tab strip's keys wait).
   * An open popup has it first, and so does the find bar, which closes on it.
   *
   * @param {KeyboardEvent} event
   */
  onKeyDown(event) {
    if (
      event.key !== "Escape" ||
      !event.isTrusted ||
      event.defaultPrevented ||
      event.target?.closest?.("menupopup, panel, findbar")
    ) {
      return;
    }
    if (lazy.SvalFirefox.awaitsPageReply(this.win, event)) {
      return;
    }
    event.preventDefault();
    this.close();
  }

  /**
   * Close Tab closes the Quick Peek in place of the tab under it, which the user
   * sees as the page in front. The command reaches `mainCommandSet`'s
   * listener in browser-sets.js from its key and its menu item alike.
   * Open File's key keeps the page as a tab, as Open as tab does, and Open
   * File from the File menu still opens a file. Copy Clean Address's key
   * copies the address of the page in front.
   *
   * @param {Event} event A `command` event.
   */
  onCommand(event) {
    const openKey = isOpenFileKeyCommand(event);
    const cleanKey = event.target?.id === COPY_CLEAN_ADDRESS_KEY;
    if (event.target?.id !== "cmd_close" && !openKey && !cleanKey) {
      return;
    }
    event.preventDefault();
    event.stopImmediatePropagation();
    if (openKey) {
      this.keep({ split: false });
    } else if (cleanKey) {
      this.copyAddress(this.bar.querySelector(".sval-quick-peek-clean"), {
        clean: true,
      });
    } else {
      this.close();
    }
  }

  /**
   * A click anywhere outside the Quick Peek closes it: on the dim, the toolbar or
   * the panel. What the click was on still gets it. A popup, such as a
   * page's select menu or a prompt the Quick Peek's page raised, is no outside.
   * Neither is an extension's button or the Extensions button: an
   * extension's popup acts on the page on screen, which is the Quick Peek's
   * while it shows. The same goes for the Back, Forward and Reload buttons,
   * unless the press opens a copy of the tab.
   * The target is the window's own element, retargeted out of any shadow
   * root: `closest` stops at a shadow root, and a prompt's buttons are
   * `moz-button`s that draw their inner button in one. A dialog the page
   * raised, such as an alert or the ask to open a link in another app, draws
   * in a frame of its own (`SubDialog`), whose press reaches this window
   * with its target in the frame's document. The frame stands in for it.
   *
   * @param {MouseEvent} event
   */
  onMouseDown(event) {
    let { target } = event;
    while (target && target.ownerDocument !== this.win.document) {
      target = target.documentGlobal?.browsingContext?.embedderElement;
    }
    if (
      this.panel?.contains(target) ||
      target?.closest?.(
        "menupopup, panel, tooltip, .unified-extensions-item, #unified-extensions-button"
      ) ||
      (target?.closest?.("#back-button, #forward-button") &&
        event.button === 0 &&
        lazy.BrowserUtils.whereToOpenLink(event, false, true) === "current") ||
      (target?.closest?.("#reload-button") &&
        event.button !== 1 &&
        !(AppConstants.platform === "macosx" ? event.metaKey : event.ctrlKey))
    ) {
      return;
    }
    this.close();
  }

  /**
   * The tab under the Quick Peek going to another page ends the Quick Peek, which was
   * about that page. A page that changes its address in place has not gone.
   *
   * @param {Element} browser
   * @param {nsIWebProgress} webProgress
   * @param {number} flags
   */
  onLocationChange(browser, webProgress, flags) {
    if (!webProgress?.isTopLevel) {
      return;
    }
    if (browser === this.tab?.linkedBrowser) {
      if (browser.currentURI?.spec !== "about:blank") {
        this.href = "";
      }
      this.update();
      this.updateBackForward();
    } else if (
      browser === this.owner.linkedBrowser &&
      !(flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT)
    ) {
      this.close();
    }
  }

  /** @param {Element} browser A page whose security or blocking changed. */
  onPageState(browser) {
    if (browser === this.tab?.linkedBrowser) {
      this.update();
    }
  }

  /**
   * Closes the page. A page that asks to stay (`beforeunload`) and is let
   * stay keeps the Quick Peek open; its `TabClose` is what ends the Quick Peek.
   *
   * @param {object} [options]
   * @param {boolean} [options.skipPermitUnload] Whether the page was asked
   *   already.
   */
  close({ skipPermitUnload = false } = {}) {
    if (this.kept || !this.tab || this.tab.closing) {
      return;
    }
    const { win } = this;
    const focused = this.panel?.contains(win.document.activeElement);
    lazy.SvalTabBrowser.of(win).removeTab(this.tab, {
      animate: false,
      skipSessionStore: true,
      skipPermitUnload,
      closeWindowWithLastTab: false,
    });
    if (focused && this.tab.closing) {
      lazy.SvalTabBrowser.of(win).selectedBrowser.focus();
      // A dialog the owner's page opened under the Quick Peek was kept from
      // taking the keyboard (quick-peek-dialog-waits-for-focus.patch).
      lazy.SvalTabBrowser.of(win)
        .getTabDialogBox(lazy.SvalTabBrowser.of(win).selectedBrowser)
        .focus();
    }
  }

  /**
   * Keeps the page: as a tab right after the owner, or in a split with it,
   * in the workspace the window shows. A tab kept from an isolated tab's
   * Quick Peek leaves that tab's jar for the Workspace's (`SvalTabs`
   * `#keepInJar`), as every tab opened from an isolated tab does
   * (`SvalIsolatedTabs`).
   *
   * @param {object} options
   * @param {boolean} options.split Whether to split it with the owner.
   */
  async keep({ split }) {
    if (this.kept || this.tab.closing) {
      return;
    }
    if (
      split &&
      this.bar
        .querySelector(".sval-quick-peek-split")
        .hasAttribute("aria-disabled")
    ) {
      return;
    }
    const { win, owner, tab } = this;
    const panel = win.SvalPanel;
    const observer = panel?.observer;
    if (!observer) {
      return;
    }
    this.kept = true;
    this.teardown();
    lazy.SvalTabBrowser.of(win).showTab(tab);
    // A pin's page has no place in the strip to follow (pins spec §5), and
    // the observer files a page kept from it at the end of the workspace.
    if (!isPin(owner)) {
      lazy.SvalTabBrowser.of(win).moveTabAfter(tab, owner);
    }
    unmarkQuickPeek(tab);
    if (!split) {
      lazy.SvalTabBrowser.of(win).selectedTab = tab;
    }
    const id = await observer.fileTab(tab);
    // The tab it came from may have closed, or gone to another window, in
    // the meantime; the page is then kept as a tab.
    const ownerId =
      !owner.closing && owner.documentGlobal === win
        ? observer.nodeIdFor(owner)
        : null;
    if (!split || !id || !ownerId) {
      return;
    }
    if (!(await panel.splitBeside(ownerId, id))) {
      SvalLog.warn("a kept Quick Peek stayed a tab: its split was not written");
    }
    // Into its split, unless the user has gone to another tab since.
    if (!tab.closing && lazy.SvalTabBrowser.of(win).selectedTab === owner) {
      lazy.SvalTabBrowser.of(win).selectedTab = tab;
    }
  }

  /** Takes the overlay away and stops listening, leaving the tab. */
  teardown() {
    const { win } = this;
    if (quickPeeks.get(win) !== this) {
      return;
    }
    quickPeeks.delete(win);
    // A page the user keeps is selected as it is kept, and that selection
    // tells extensions. A page that goes leaves the tab under it on screen.
    const { owner } = this;
    if (
      !this.kept &&
      !owner.closing &&
      lazy.SvalTabBrowser.of(win).selectedTab === owner
    ) {
      announceActive(owner, this.tab);
    }
    win.removeEventListener("keydown", this, { mozSystemGroup: true });
    win.removeEventListener("mousedown", this, true);
    win.removeEventListener("command", this, true);
    win.removeEventListener("DOMWindowClose", this);
    win.document.removeEventListener("visibilitychange", this);
    for (const type of [
      "TabSelect",
      "TabClose",
      "TabRemotenessChange",
      "TabAttrModified",
    ]) {
      lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(type, this);
    }
    lazy.SvalTabBrowser.of(win).removeTabsProgressListener(this.progress);
    lazy.SvalTabBrowser.of(win).tabpanels.removeAttribute("sval-quick-peek");
    this.stopLine?.();
    this.stopLine = null;
    // The protection panel open for the page goes with the bar it grew from.
    if (this.tab) {
      lazy.SvalProtectionButton.forWindow(win)?.closeFor(
        this.tab.linkedBrowser
      );
    }
    this.address = null;
    this.bar?.remove();
    this.bar = null;
    this.panel?.classList.remove("sval-quick-peek-panel");
    this.updateBackForward();
    win.PopupNotifications.anchorVisibilityChange();
  }
}

export const SvalQuickPeek = {
  /**
   * Whether {@link open} would open a Quick Peek over `browser`'s page.
   *
   * @param {Element} browser The page's top-level browser.
   * @param {object} [options]
   * @param {object|null} [options.from] As {@link open} takes it.
   * @returns {boolean}
   */
  canOpen(browser, { from = null } = {}) {
    const win = browser?.documentGlobal;
    const owner = lazy.SvalTabBrowser.of(win)
      ? lazy.SvalTabBrowser.of(win).getTabForBrowser(browser)
      : undefined;
    return !(
      (!from && !Services.prefs.getBoolPref(QUICK_PEEK_PREF, true)) ||
      !owner ||
      isQuickPeek(owner) ||
      quickPeeks.has(win) ||
      !canQuickPeekIn(win) ||
      (owner !== lazy.SvalTabBrowser.of(win).selectedTab &&
        !lazy.SvalTabBrowser.of(win).splitViewBrowsers.includes(browser))
    );
  },

  /**
   * What the page menu's "Open Link in Quick Peek" opens: the link `menu`
   * opened on, when the Quick Peek's click would Quick Peek at it. That is a
   * link Firefox can open (`nsContextMenu`'s `onSaveableLink`, which leaves
   * out `mailto:`, `tel:` and `javascript:`), in a web page, that the
   * document may load, where {@link canOpen} agrees.
   *
   * @param {object} menu A window's `nsContextMenu`.
   * @returns {{browser: Element, load: object}|null} what to pass {@link open},
   *   or null where the item does not show.
   */
  linkFromMenu(menu) {
    if (!menu?.onSaveableLink) {
      return null;
    }
    const wgp = menu.actor.manager;
    const browser = webBrowserOf(wgp);
    const load =
      browser &&
      lazy.loadOf(wgp, {
        href: menu.linkURL,
        referrerInfo: menu.contentData.linkReferrerInfo,
        policyContainer: menu.policyContainer,
      });
    return load && this.canOpen(browser) ? { browser, load } : null;
  },

  /**
   * Opens a Quick Peek for a link clicked in a page with the Quick Peek's click, in
   * Firefox's place: `ClickHandlerParent.contentAreaClick` asks this first,
   * for every click on a link that reaches it (`quick-peek-click.patch`), and
   * opens the link itself when this answers false.
   *
   * @param {WindowGlobalParent} wgp The global of the document clicked in.
   * @param {object} data `ClickHandlerChild`'s `Content:Click`: the button,
   *   the modifiers, whether the click is the user's, and what `linkMessage`
   *   sends. A page's own scripted click opens no Quick Peek, though Firefox
   *   follows one made while the page has the user's activation.
   * @returns {boolean} whether a Quick Peek opened.
   */
  openClick(wgp, data) {
    if (
      !data?.href ||
      !data.isTrusted ||
      data.button !== 0 ||
      !isQuickPeekClick(data)
    ) {
      return false;
    }
    const browser = webBrowserOf(wgp);
    if (!browser || !this.canOpen(browser)) {
      return false;
    }
    const load = lazy.linkLoad(wgp, data);
    return !!load && this.open(browser, load);
  },

  /**
   * Opens a Quick Peek for a link clicked in `browser`'s page, when Quick Peek is on
   * and the page is a tab the window shows, or for a link to another site
   * clicked in a pin's page (`SvalPinParent`), whose own setting decided.
   *
   * @param {Element} browser The page's top-level browser.
   * @param {object} load What `SvalLinkClick` read of the click, or the tab
   *   a pin's page asked for (`SvalPins` `quickPeekNewTab`).
   * @param {object} [options]
   * @param {object|null} [options.from] The pin the link was clicked in,
   *   `{ name, icon }`.
   * @returns {boolean} whether a Quick Peek opened.
   */
  open(browser, load, { from = null } = {}) {
    if (!this.canOpen(browser, { from })) {
      return false;
    }
    const win = browser.documentGlobal;
    const owner = lazy.SvalTabBrowser.of(win).getTabForBrowser(browser);
    // A click in a pane makes it the one the toolbar drives
    // (`MozTabpanels`), so the Quick Peek is over it.
    if (owner !== lazy.SvalTabBrowser.of(win).selectedTab) {
      lazy.SvalTabBrowser.of(win).selectedTab = owner;
    }
    const quickPeek = new QuickPeek(win, owner, from);
    quickPeeks.set(win, quickPeek);
    try {
      if (quickPeek.open(load)) {
        return true;
      }
    } catch (err) {
      SvalLog.warn(`a Quick Peek did not open: ${SvalLog.errorName(err)}`);
    }
    quickPeek.teardown();
    if (quickPeek.tab && !quickPeek.tab.closing) {
      lazy.SvalTabBrowser.of(win).removeTab(quickPeek.tab, {
        animate: false,
        skipSessionStore: true,
      });
    }
    return false;
  },

  /**
   * The tab of the Quick Peek open in `win`, or null.
   *
   * @param {Window} win
   * @returns {object|null}
   */
  tabOf(win) {
    return quickPeeks.get(win)?.tab ?? null;
  },

  /**
   * The tab the tabs API reports as `win`'s active one: the page on
   * screen, which is the Quick Peek's while it shows. A password manager
   * fills, and checks it is filling, the active tab.
   *
   * @param {Window} win
   * @returns {object}
   */
  activeTab(win) {
    return this.tabOf(win) ?? lazy.SvalTabBrowser.of(win).selectedTab;
  },

  /**
   * Makes `tab` its window's active tab for an extension's `tabs.update`.
   * The Quick Peek's own page is active already, and selecting its hidden
   * tab would end the Quick Peek. The tab under it becomes active once the
   * Quick Peek closes.
   *
   * @param {object} tab
   */
  activateTab(tab) {
    const win = tab.documentGlobal;
    if (tab === this.tabOf(win)) {
      return;
    }
    if (tab === lazy.SvalTabBrowser.of(win).selectedTab) {
      this.close(win);
      return;
    }
    lazy.SvalTabBrowser.of(win).selectedTab = tab;
  },

  /**
   * Closes the Quick Peek open in `win`, as its close button does.
   *
   * @param {Window} win
   */
  close(win) {
    quickPeeks.get(win)?.close();
  },
};
