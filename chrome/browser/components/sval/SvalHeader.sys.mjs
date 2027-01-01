/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's header: the window's chrome above and beside the page, drawn by
 * `sval-header.css`. `SvalToolbar` builds the toolbar in it; this module
 * loads the header's sheets, grows the header's popovers from their
 * buttons (`SvalStem`), keeps the menu bar shown where the window draws
 * it, and starts the toolbar's controls.
 */

import { SvalAutoDownloads } from "moz-src:///browser/components/sval/SvalAutoDownloads.sys.mjs";
import { SvalDownloadsButton } from "moz-src:///browser/components/sval/SvalDownloadsButton.sys.mjs";
import { SvalFavorites } from "moz-src:///browser/components/sval/SvalFavorites.sys.mjs";
import { SvalLoadLine } from "moz-src:///browser/components/sval/SvalLoadLine.sys.mjs";
import { SvalPageBackground } from "moz-src:///browser/components/sval/SvalPageBackground.sys.mjs";
import { SvalSearchFlip } from "moz-src:///browser/components/sval/SvalSearchFlip.sys.mjs";
import { SvalScope } from "moz-src:///browser/components/sval/SvalScope.sys.mjs";
import { SvalStem } from "moz-src:///browser/components/sval/SvalStem.sys.mjs";
import { SvalMenu } from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { describePanelToggle } from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import { onLanguageChange } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  PANEL_ID as PROTECTION_PANEL_ID,
  SvalProtectionButton,
} from "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs";
import {
  SvalSiteControls,
  LIVE_ID,
  LOCATION_BUTTON_ID,
  MEDIA_BUTTON_ID,
  SITE_MENU_ID,
} from "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs";
import { SvalSiteStylePanel } from "moz-src:///browser/components/sval/SvalSiteStylePanel.sys.mjs";
import {
  SvalNoticesButton,
  NOTICES_PANEL_ID,
} from "moz-src:///browser/components/sval/SvalNoticesButton.sys.mjs";
import {
  SvalBatterySaver,
  PANEL_ID as BATTERY_SAVER_PANEL_ID,
} from "moz-src:///browser/components/sval/SvalBatterySaver.sys.mjs";
import { SvalExtensionCompat } from "moz-src:///browser/components/sval/SvalExtensionCompat.sys.mjs";
import { SvalExtensionNotices } from "moz-src:///browser/components/sval/SvalExtensionNotices.sys.mjs";
import { SvalExtensionGroupColors } from "moz-src:///browser/components/sval/SvalExtensionGroupColors.sys.mjs";
import { SvalTabVisits } from "moz-src:///browser/components/sval/SvalTabVisits.sys.mjs";
import { SvalMenuBarOverflow } from "moz-src:///browser/components/sval/SvalMenuBarOverflow.sys.mjs";
import { SvalMenuBarReveal } from "moz-src:///browser/components/sval/SvalMenuBarReveal.sys.mjs";
import { SvalReloadMenu } from "moz-src:///browser/components/sval/SvalReloadMenu.sys.mjs";
import { SvalUpdateDelay } from "moz-src:///browser/components/sval/SvalUpdateDelay.sys.mjs";
import { SvalExtensionSites } from "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs";
import { SvalExtensionWorkspaces } from "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs";
import { SvalAddressDisplay } from "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs";
import {
  EXTENSIONS_BUTTON_ID,
  PANEL_BUTTON_ID,
  SvalToolbar,
  ZERO_G_ATTR,
} from "moz-src:///browser/components/sval/SvalToolbar.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalPopover: "moz-src:///browser/components/sval/SvalPopover.sys.mjs",
  isPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
});

const HEADER_CSS = "chrome://browser/content/sval/sval-header.css";

/** Whether Alt opens the menu bar (`nsMenuBarListener`). */
const MENU_ACCESS_KEY_PREF = "ui.key.menuAccessKeyFocuses";

/**
 * The popovers that grow from the button that opened them (messages spec
 * §9.4, `SvalStem`): the header's », notices, extensions,
 * site-settings, translate and Privacy and Security panels, each reaching
 * 32px past its button.
 */
const STEM_HOSTS = new Set([
  "widget-overflow",
  "full-page-translations-panel",
  NOTICES_PANEL_ID,
  BATTERY_SAVER_PANEL_ID,
  PROTECTION_PANEL_ID,
  "unified-extensions-panel",
  SITE_MENU_ID,
]);

/**
 * Whether Firefox's doorhanger grows from `root`: the extensions button, the
 * passkey prompt's icon, and the site controls' media button, location
 * button and asking cell, which the media prompt and a site's permission
 * prompts open from.
 *
 * @param {Element} root
 * @returns {boolean}
 */
function doorhangerGrowsFrom(root) {
  return (
    [
      EXTENSIONS_BUTTON_ID,
      MEDIA_BUTTON_ID,
      LOCATION_BUTTON_ID,
      "webauthn-notification-icon",
    ].includes(root.id) || !!root.closest(`#${LIVE_ID}`)
  );
}

/**
 * `popupshowing`, captured so `SvalStem` sees the mark as the event
 * bubbles: marks the header's popovers as stem hosts, and Firefox's
 * doorhanger while it opens from a button it grows from. Firefox makes some
 * of these popups only as they first open, so each is marked as it opens,
 * and Firefox's are drawn as Sval's popovers (`SvalPopover.adopt`).
 *
 * @param {Event} event
 */
function markStemHost(event) {
  const popup = event.target;
  const doorhanger = popup.id === "notification-popup";
  if (!doorhanger && !STEM_HOSTS.has(popup.id)) {
    return;
  }
  lazy.SvalPopover.adopt(popup);
  popup.setAttribute("sval-stem-host", "");
  popup.setAttribute("sval-stem-hang", "");
  const anchor = popup.anchorNode;
  popup.toggleAttribute(
    "sval-stem-off",
    doorhanger &&
      !(
        anchor && doorhangerGrowsFrom(anchor.closest("toolbarbutton") ?? anchor)
      )
  );
}

export const SvalHeader = {
  _initialized: false,

  /**
   * Starts what the header's extensions need, once per session, before
   * the first window builds its toolbars.
   */
  init() {
    if (this._initialized) {
      return;
    }
    this._initialized = true;
    SvalExtensionCompat.start();
    SvalExtensionGroupColors.start();
    SvalUpdateDelay.start();
    SvalExtensionSites.start();
    SvalExtensionWorkspaces.start();
  },

  /**
   * `browser-window-before-initial-xul-layout`: the header's stylesheet, as
   * an additional author sheet for the reason `SvalWindow.mount` gives for
   * the panel's, the toolbar, and popovers grown from their buttons.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    win.windowUtils.loadSheetUsingURIString(
      HEADER_CSS,
      win.windowUtils.AUTHOR_SHEET
    );
    // After the header's sheet, whose palettes it reads and whose rules it
    // states again for menus.
    SvalMenu.loadSheet(win);
    this.init();
    SvalToolbar.mount(win);
    SvalMenuBarOverflow.mount(win);
    SvalMenuBarReveal.mount(win);
    SvalReloadMenu.mount(win);
    SvalStem.mount(win);
    win.addEventListener("popupshowing", markStemHost, true);
    this.showMenuBar(win.document);
  },

  /**
   * Shows the menu bar where it is drawn in the window, as a row above the
   * header, outside Zero-G: with no app menu button, it is where the
   * browser's commands are. macOS draws its menu bar natively, so there is nothing to
   * show.
   *
   * It is shown at every startup without persisting, over any `autohide` a
   * profile stored. A Peek keeps its one row: its menu bar hides, and Alt
   * shows it until it closes (`AutoHideMenubar`, which the
   * `toolbarvisibilitychange` event tells). Zero-G hides it the same way, and
   * the pointer at the window's top shows it there too (`SvalMenuBarReveal`):
   * `SvalToolbar.placeZeroG` calls this as Zero-G starts and ends.
   *
   * The menu bar's name goes, as the bookmarks toolbar's does (`SvalWindow`), so the toolbar context menu and View ›
   * Toolbars offer no toggle to hide it: they list only toolbars carrying
   * `toolbarname`, which Fluent would set from the `data-l10n-id`
   * `gBrowserInit` gives it.
   *
   * Firefox's `setToolbarVisibility` would also set
   * `ui.key.menuAccessKeyFocuses` on Linux, for every window, from this
   * window's menu bar, so the last window opened would decide whether Alt
   * shows a Peek's menu bar. Sval sets the attribute itself and keeps the
   * pref at Firefox's default, under which Alt opens the menu bar on Windows
   * and Linux; nothing in Sval offers to change it.
   *
   * @param {Document} doc A browser window's document.
   */
  showMenuBar(doc) {
    if (Services.appinfo.nativeMenubar) {
      return;
    }
    const menubar = doc.getElementById("toolbar-menubar");
    if (!menubar) {
      return;
    }
    for (const name of ["data-l10n-id", "data-l10n-attrs", "toolbarname"]) {
      menubar.removeAttribute(name);
    }
    Services.prefs.clearUserPref(MENU_ACCESS_KEY_PREF);
    const win = doc.defaultView;
    const visible =
      !lazy.isPeek(win) && !doc.documentElement.hasAttribute(ZERO_G_ATTR);
    menubar.toggleAttribute("autohide", !visible);
    menubar.dispatchEvent(
      new win.CustomEvent("toolbarvisibilitychange", {
        detail: { visible },
        bubbles: true,
      })
    );
  },

  /**
   * After the window's delayed startup: the toolbar's controls, the
   * favorite button's state, the address field's loading line and label,
   * and the panel toggle's name.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    // The loading line first, which the toolbar puts in its pill.
    SvalLoadLine.startWindow(win);
    SvalPageBackground.startWindow(win);
    SvalToolbar.startWindow(win);
    SvalFavorites.startWindow(win);
    SvalProtectionButton.startWindow(win);
    SvalSiteControls.startWindow(win);
    SvalSearchFlip.startWindow(win);
    SvalSiteStylePanel.startWindow(win);
    SvalNoticesButton.startWindow(win);
    SvalDownloadsButton.startWindow(win);
    SvalAutoDownloads.startWindow(win);
    SvalTabVisits.startWindow(win);
    SvalBatterySaver.startWindow(win);
    SvalExtensionNotices.startWindow(win);
    // These windows show no Workspace, whose showing sets the others'
    // buttons.
    if (SvalExtensionWorkspaces.leavesOutPins(win)) {
      SvalExtensionWorkspaces.applyToWindow(win);
    }
    SvalAddressDisplay.startWindow(win);
    const doc = win.document;
    // The toggle names its key as the user sees it, which settings can
    // change while the window is open.
    const panelButton = doc.getElementById(PANEL_BUTTON_ID);
    if (panelButton) {
      describePanelToggle(panelButton);
      onLanguageChange(win, () => describePanelToggle(panelButton));
      for (const type of ["mouseover", "focus"]) {
        panelButton.addEventListener(type, () =>
          describePanelToggle(panelButton)
        );
      }
    }
    // The cut a see-through window makes under the status panel's tab is
    // the label's width (`sval-header.css`, status panel). The panel moves
    // to each selected page, so the width goes on their common ancestor.
    const statusLabel = doc.getElementById("statuspanel-label");
    const observer = new win.ResizeObserver(([entry]) => {
      lazy.SvalTabBrowser.of(win).tabpanels.style.setProperty(
        "--sval-status-w",
        `${entry.borderBoxSize[0].inlineSize}px`
      );
    });
    observer.observe(statusLabel);
    // And under Screenshots' buttons, their box's size (`sval-header.css`,
    // status panel). Screenshots makes the box when it first opens and
    // moves it to each page it opens on (`ScreenshotsUtils.openPanel`).
    const panels = lazy.SvalTabBrowser.of(win).tabpanels;
    const shotObserver = new win.ResizeObserver(([entry]) => {
      const [size] = entry.borderBoxSize;
      panels.style.setProperty("--sval-shot-w", `${size.inlineSize}px`);
      panels.style.setProperty("--sval-shot-h", `${size.blockSize}px`);
    });
    const shotWatcher = new win.MutationObserver(records => {
      for (const { addedNodes } of records) {
        for (const node of addedNodes) {
          if (node.classList?.contains("screenshotsPagePanel")) {
            shotObserver.observe(node);
          }
        }
      }
    });
    shotWatcher.observe(panels, { childList: true, subtree: true });
    SvalScope.forWindow(win).add(() => {
      observer.disconnect();
      shotObserver.disconnect();
      shotWatcher.disconnect();
    });
  },
};
