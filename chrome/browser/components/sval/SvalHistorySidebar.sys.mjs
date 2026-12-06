/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's History panel in the browser window: the sidebar `SidebarController`
 * shows for `viewHistorySidebar`, whose page is Sval's own
 * (`history-panel.html`, `history-panel.mjs`). This module is the window's
 * side of it, and what the page does to the window:
 *
 * - The sidebar's header is hidden with its switcher button, whose menu moves
 *   the sidebar or picks another one (`sval-header.css`). The side is the
 *   panel's opposite (`SvalPanel`).
 * - While an enabled extension has a sidebar (`sidebar_action`), the header
 *   shows with its close button and the switcher, which names the sidebar
 *   showing by its icon and title, and whose menu lists History and the
 *   extensions' sidebars alone (extension-compatibility spec §6).
 * - The History menu's "Archive" opens the panel on Archived Tabs (idle-tab
 *   archive spec §7.3). A private window offers none of it: its tabs are
 *   never archived.
 * - It slides in and out as the panel does (`slide`).
 * - What a page's row and an archived tab's row do: open, restore, copy,
 *   delete and forget, each through the function Sval already has for it.
 *   "Open in This Workspace" hands either row's page to the Workspace the
 *   window shows as a Peek's "Open In…" does, and a click on an archived
 *   tab's row restores it into a Peek.
 */

import { EXTENSION_ITEM_CLASS } from "moz-src:///browser/components/sval/SvalHeader.sys.mjs";
import {
  settle,
  slide,
  slideIn,
  slides,
} from "moz-src:///browser/components/sval/SvalSlide.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SvalLauncherEnter:
    "moz-src:///browser/components/sval/SvalLauncherEnter.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalQuickPeek: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
  SvalWindowWorkspace:
    "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs",
  TAB: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  agentLabelOf: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  appearanceOf: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  cleanAddressOf: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  colorOf: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  copyAndConfirm: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  destinationChoices: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  handWorkspaceTo: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  openNormalWindow: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  switcherItemOf: "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs",
  workspaceIcon:
    "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
  workspaceName:
    "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs",
});

export const SIDEBAR_ID = "viewHistorySidebar";
export const PANEL_URL = "chrome://browser/content/sval/history-panel.html";
export const ARCHIVE_MENU_ID = "sval-history-archive";
const HISTORY_ITEM_ID = "sidebar-switcher-history";

/** A row's menu items, by id, in the menu's order (`history-panel.mjs`). */
export const MENU_IDS = Object.freeze({
  openHere: "sval-history-open-here",
  openThere: "sval-history-open-there",
  peek: "sval-history-open-peek",
  quickPeek: "sval-history-open-quick-peek",
  split: "sval-history-split",
  copy: "sval-history-copy",
  copyClean: "sval-history-copy-clean",
  delete: "sval-history-delete",
  forget: "sval-history-forget",
});

/** What a Workspace no longer in the tree is called (`SvalDownloadsPanel`). */
export const DELETED_WORKSPACE = "Deleted Workspace";

/** Windows that asked for the History panel on Archived Tabs. */
const wantsArchived = new WeakSet();

/**
 * Brings the restored tab to the screen: in the window that shows its
 * workspace, or in `win`, which goes to that workspace.
 *
 * @param {Window} win The window whose panel restored it.
 * @param {object} restored As the restore answers.
 * @param {string[]} restored.tabs The restored tabs, the first shown.
 * @param {string} restored.workspace The workspace they went to.
 */
export async function showRestored(win, { tabs, workspace }) {
  // A Peek shows no workspace, so the frontmost ordinary window goes
  // to it instead, or a new one when the Peek is the only window.
  let target = win.SvalPanel
    ? win
    : lazy.BrowserWindowTracker.getTopWindow({ private: false });
  for (const other of Services.wm.getEnumerator("navigator:browser")) {
    if (
      !other.closed &&
      !lazy.PrivateBrowsingUtils.isWindowPrivate(other) &&
      lazy.SvalWindowWorkspace.of(other).id === workspace
    ) {
      target = other;
      break;
    }
  }
  target ??= await lazy.openNormalWindow(w =>
    lazy.handWorkspaceTo(w, workspace)
  );
  const panel = target.SvalPanel;
  if (lazy.SvalWindowWorkspace.of(target).id === workspace) {
    await panel.refresh();
  } else {
    await lazy.SvalWindowWorkspace.of(target).switchTo(workspace);
  }
  await panel.activate({ kind: lazy.TAB, id: tabs[0] });
  target.focus();
}

/**
 * What a Workspace is called: its name as the switcher shows it, or
 * {@link DELETED_WORKSPACE} for one no longer in the tree.
 *
 * @param {Window} win The browser window.
 * @param {string} id
 * @returns {string}
 */
export function workspaceLabel(win, id) {
  const panel = win.SvalPanel;
  const item = lazy.switcherItemOf(
    panel?.nodes ?? {},
    id,
    lazy.SvalWindowWorkspace.of(win).id
  );
  return item ? lazy.workspaceName(item) : DELETED_WORKSPACE;
}

/**
 * A Workspace's chip, as the Launcher draws an open tab's
 * (`SvalLauncherRows.chipElement`): its name, its colour or its mark, and
 * its emoji. An agent's Workspace wears the agent's look and no colour of its
 * own, as the Launcher's does (`SvalLauncherTabs`).
 *
 * @param {Window} win The browser window.
 * @param {string} id
 * @returns {{name: string, color: ?string, mark: ?string, emoji: ?string,
 *   agent: boolean}}
 */
export function workspaceChip(win, id) {
  const nodes = win.SvalPanel?.nodes ?? {};
  const name = workspaceLabel(win, id);
  if (name === DELETED_WORKSPACE) {
    return { name, color: null, mark: null, emoji: null, agent: false };
  }
  const agent = lazy.agentLabelOf(nodes, id) !== null;
  return {
    name,
    agent,
    color: agent
      ? null
      : lazy.colorOf(lazy.appearanceOf(nodes, id).color, "workspace"),
    ...lazy.workspaceIcon(nodes, id),
  };
}

/**
 * Whether a page can open in Workspace `id` from `win`: one a link can open
 * in (`SvalPeek.destinationChoices`), other than the one `win` shows.
 *
 * @param {Window} win The browser window.
 * @param {?string} id
 * @returns {boolean}
 */
export function opensElsewhere(win, id) {
  if (
    !id ||
    lazy.PrivateBrowsingUtils.isWindowPrivate(win) ||
    id === lazy.SvalWindowWorkspace.of(win).id
  ) {
    return false;
  }
  const nodes = win.SvalPanel?.nodes ?? {};
  return lazy.destinationChoices(nodes).some(choice => choice.id === id);
}

/**
 * The load a Quick Peek opens a page of this device's history with, as a
 * link from the browser's own chrome: the system principal, which any
 * address may be loaded with. An archived tab's page loads through the
 * Archive instead ({@link SvalHistorySidebar.quickPeekArchived}).
 *
 * @param {string} url
 * @returns {object}
 */
function chromeLoad(url) {
  const principal = Services.scriptSecurityManager.getSystemPrincipal();
  return {
    href: url,
    triggeringPrincipal: principal,
    originPrincipal: principal,
    originStoragePrincipal: principal,
  };
}

export const SvalHistorySidebar = {
  /**
   * Hides the switcher while no extension has a sidebar, adds the History
   * menu's Archive, and slides the sidebar.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const doc = win.document;
    const switcher = doc.getElementById("sidebar-switcher-target");
    if (switcher) {
      switcher.hidden = true;
    }
    const menu = doc.getElementById("sidebarMenu-popup");
    if (switcher && menu) {
      this._switchToExtensions(win, switcher, menu);
    }
    // Its icon comes from `sval-header.css`, beside the extensions' own.
    doc.getElementById(HISTORY_ITEM_ID)?.classList.add("menuitem-iconic");
    const undoWindow = doc.getElementById("historyUndoWindowMenu");
    if (undoWindow) {
      const archive = doc.createXULElement("menuitem");
      archive.id = ARCHIVE_MENU_ID;
      archive.setAttribute("label", "Archive");
      archive.hidden = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
      // The menu's Places view handles only its own items' commands.
      archive.addEventListener("command", event => {
        event.stopPropagation();
        this.showArchived(win);
      });
      undoWindow.after(archive);
    }
    const box = doc.getElementById("sidebar-box");
    const slider = box && this._slider(win, box);
    win.addEventListener("SidebarShown", () => {
      try {
        slider?.(win.SidebarController.browser.contentWindow);
      } catch (err) {
        SvalLog.error(`history sidebar: ${SvalLog.errorName(err)}`);
      }
    });
  },

  /**
   * Opens the History panel on Archived Tabs. A private window has none.
   *
   * @param {Window} win A browser window.
   */
  showArchived(win) {
    if (lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
      return;
    }
    const { SidebarController } = win;
    const shown =
      SidebarController.isOpen && SidebarController.currentID === SIDEBAR_ID
        ? SidebarController.browser.contentDocument?.querySelector(
            "sval-history-panel"
          )
        : null;
    if (shown?.showList) {
      shown.showList("archived");
      return;
    }
    wantsArchived.add(win);
    SidebarController.show(SIDEBAR_ID);
  },

  /**
   * Whether `win` asked for Archived Tabs before its panel's page loaded,
   * which the page asks once, as it starts.
   *
   * @param {Window} win A browser window.
   * @returns {boolean}
   */
  takeArchivedWish(win) {
    return wantsArchived.delete(win);
  },

  /**
   * Lines the sidebar's header up with the page's own inset, the room the
   * page keeps at its edges. The page's `rem` is its own root's font, which
   * differs from the window's, so the header takes it as a length.
   *
   * @param {Window} win A browser window.
   * @param {string} inset A CSS length.
   */
  alignHeader(win, inset) {
    win.document
      .getElementById("sidebar-header")
      ?.style.setProperty("--sval-sidebar-inset", inset);
  },

  // ------------------------------------------------------------ a row's actions

  /**
   * Opens `url` as a new tab of the Workspace `win` shows, as a Peek's
   * "Open In…" hands its page to a Workspace ({@link openInWorkspace}).
   *
   * @param {Window} win A browser window.
   * @param {string} url
   * @returns {Promise<boolean>} whether it opened.
   */
  openHere(win, url) {
    return this.openInWorkspace(url, lazy.SvalWindowWorkspace.of(win).id);
  },

  /**
   * Opens `url` in Workspace `id`, as a link from another app routed there
   * opens (`SvalPeek.openInFirstWorkspace`): a new tab in the window that
   * shows it, or the frontmost one switched to it.
   *
   * @param {string} url
   * @param {string} id
   * @returns {Promise<boolean>} whether it opened.
   */
  openInWorkspace(url, id) {
    return lazy.SvalPeek.openInFirstWorkspace(Services.io.newURI(url), [id]);
  },

  /**
   * Opens `url` in a Peek of its own (`SvalPeek.open`).
   *
   * @param {string} url
   * @returns {Window}
   */
  openInPeek(url) {
    return lazy.SvalPeek.open(Services.io.newURI(url));
  },

  /**
   * Whether "Open in Quick Peek" would open one over the window's page:
   * what `SvalQuickPeek.open` answers, the Quick Peek setting included.
   *
   * @param {Window} win A browser window.
   * @returns {boolean}
   */
  canQuickPeek(win) {
    return lazy.SvalQuickPeek.canOpen(lazy.SvalTabs.selectedBrowser(win));
  },

  /**
   * Opens `url` in a Quick Peek over the window's page.
   *
   * @param {Window} win A browser window.
   * @param {string} url
   * @returns {boolean} whether one opened.
   */
  openInQuickPeek(win, url) {
    return lazy.SvalQuickPeek.open(
      lazy.SvalTabs.selectedBrowser(win),
      chromeLoad(url)
    );
  },

  /**
   * Opens `url` beside the tab the window shows in a split, where Alt+Enter
   * in the Launcher would (`SvalLauncherEnter`): in a new tab beside a tab
   * the tree cannot split, and in place of an empty tab.
   *
   * @param {Window} win A browser window.
   * @param {string} url
   * @param {object} [params] `openTrustedLinkIn`'s, its principal among
   *   them; the system principal's for a page of this device's history.
   */
  splitWithThisTab(win, url, params = {}) {
    const where = lazy.SvalLauncherEnter.whereFor({
      win,
      event: {
        altKey: true,
        shiftKey: false,
        ctrlKey: false,
        metaKey: false,
        getModifierState: () => false,
      },
    });
    lazy.SvalLauncherEnter.open(win, url, where, {
      triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
      ...params,
    });
  },

  /**
   * Opens an archived tab's page in a Quick Peek over the window's page, as
   * the Archive opens an entry's page (`SvalArchive.openWith`), and marks it
   * restored.
   *
   * @param {Window} win A browser window.
   * @param {object} entry As `SvalArchive.entries` lists it.
   */
  quickPeekArchived(win, entry) {
    const browser = lazy.SvalTabs.selectedBrowser(win);
    const owner = lazy.SvalTabs.tabForBrowser(win, browser);
    this._restoring(entry, archive =>
      archive.openWith(
        entry.id,
        owner?.userContextId ?? 0,
        (url, principal) => {
          if (
            !lazy.SvalQuickPeek.open(browser, {
              href: url,
              triggeringPrincipal: principal,
              originPrincipal: principal,
              originStoragePrincipal: principal,
            })
          ) {
            throw new Error("sval: no Quick Peek opened");
          }
        }
      )
    );
  },

  /**
   * Opens an archived tab's page beside the tab the window shows in a split
   * ({@link splitWithThisTab}), as the Archive opens an entry's page
   * (`SvalArchive.openWith`), and marks it restored.
   *
   * @param {Window} win A browser window.
   * @param {object} entry As `SvalArchive.entries` lists it.
   */
  splitArchived(win, entry) {
    const userContextId = lazy.SvalTabs.defaultUserContextId(win);
    this._restoring(entry, archive =>
      archive.openWith(entry.id, userContextId, (url, principal) =>
        this.splitWithThisTab(win, url, {
          triggeringPrincipal: principal,
          userContextId,
        })
      )
    );
  },

  /**
   * Copies `url` without its credentials, as Copy Address does, and with
   * `clean` without its tracking parameters as well (`cleanAddressOf`). The
   * hint that confirms it points at `anchor`.
   *
   * @param {Window} win A browser window.
   * @param {string} url
   * @param {object} options
   * @param {boolean} options.clean
   * @param {Element} [options.anchor]
   */
  copyAddress(win, url, { clean, anchor }) {
    const exposable = Services.io.createExposableURI(Services.io.newURI(url));
    const cleaned = clean ? lazy.cleanAddressOf(exposable) : null;
    lazy.copyAndConfirm(
      win,
      (cleaned ?? exposable).spec,
      cleaned
        ? "launcher-command-copy-clean-address-done"
        : "launcher-command-copy-address-done",
      anchor
    );
  },

  /**
   * Removes `url` from history, every visit, as Firefox's Delete Page does.
   *
   * @param {string} url
   * @returns {Promise<boolean>}
   */
  deletePage(url) {
    return lazy.PlacesUtils.history.remove(url);
  },

  /**
   * Restores an archived tab into a Peek of its own on its page, which
   * comes to the front (`SvalArchive.restoreToPeek`): what a click on its
   * row does.
   *
   * @param {object} entry As `SvalArchive.entries` lists it.
   */
  restoreToPeek(entry) {
    this._restoring(entry, archive => archive.restoreToPeek(entry.id));
  },

  /**
   * Restores an archived tab into the Workspace `win` shows, as "Open in
   * This Workspace" opens a page there (`SvalArchive.restoreInto`).
   *
   * @param {Window} win A browser window.
   * @param {object} entry As `SvalArchive.entries` lists it.
   */
  restoreHere(win, entry) {
    this._restoring(entry, archive =>
      archive.restoreInto(entry.id, lazy.SvalWindowWorkspace.of(win).id)
    );
  },

  /**
   * Restores an archived tab into the Workspace it came from, in its place
   * there, and shows it (idle-tab archive spec §7.3).
   *
   * @param {Window} win The window whose panel restored it.
   * @param {object} entry As `SvalArchive.entries` lists it.
   */
  restoreToItsWorkspace(win, entry) {
    this._restoring(entry, archive =>
      archive
        .restore(entry.id, lazy.SvalWindowWorkspace.of(win).id)
        .then(restored => restored.peek || showRestored(win, restored))
    );
  },

  /**
   * Runs a restore of `entry`, which another device's address refuses.
   *
   * @param {object} entry
   * @param {(archive: object) => Promise} run
   */
  _restoring(entry, run) {
    const archive = lazy.SvalArchive.instance;
    if (!entry || entry.refused || !archive?.ready) {
      return;
    }
    run(archive).catch(err =>
      SvalLog.error(`history: a restore failed: ${SvalLog.errorName(err)}`)
    );
  },

  /**
   * Removes an archived tab from the Archive, on every device.
   *
   * @param {object} entry As `SvalArchive.entries` lists it.
   * @returns {Promise<string[]>}
   */
  deleteArchived(entry) {
    const archive = lazy.SvalArchive.instance;
    if (!archive?.ready) {
      return Promise.resolve([]);
    }
    return archive.forget(each => each.id === entry.id);
  },

  // ------------------------------------------------------------ the sidebar

  /**
   * Shows the switcher while its menu holds an extension's sidebar, the only
   * way into one besides the extension's own button or shortcut. Firefox adds
   * an extension's item as the extension starts and removes it as it stops
   * (`SidebarController.registerExtension`, `removeExtension`), so the items
   * say which enabled extensions have one.
   *
   * The menu keeps History, to get back to Sval's, and the extensions'
   * sidebars. Its other items are hidden each time it opens, because
   * `SidebarController` makes some of them late.
   *
   * @param {Window} win
   * @param {Element} switcher `#sidebar-switcher-target`.
   * @param {Element} menu `#sidebarMenu-popup`.
   */
  _switchToExtensions(win, switcher, menu) {
    const update = () => {
      switcher.hidden =
        !menu.getElementsByClassName(EXTENSION_ITEM_CLASS).length;
    };
    new win.MutationObserver(update).observe(menu, { childList: true });
    update();
    menu.addEventListener("popupshowing", event => {
      if (event.target !== menu) {
        return;
      }
      for (const item of menu.children) {
        if (
          item.id !== HISTORY_ITEM_ID &&
          !item.classList.contains(EXTENSION_ITEM_CLASS)
        ) {
          item.hidden = true;
        }
      }
    });
  },

  /**
   * Slides the sidebar in each time it appears, and out before it hides.
   *
   * `SidebarController` shows the box by clearing its `hidden`, so the slide
   * in starts from that change, before the box is first drawn. It hides the
   * box in the same call that unloads the sidebar's page, so the slide out
   * happens first: the page's cancelable `SidebarWillHide` is held while the
   * box slides, and the hide runs again once it is out. A hide or a show
   * asked for mid-slide reverses it, as a second press does the panel's.
   *
   * @param {Window} win
   * @param {Element} box `#sidebar-box`.
   * @returns {(content: Window) => void} Listens to a sidebar page.
   */
  _slider(win, box) {
    let hiding = false;
    new win.MutationObserver(() => {
      if (box.hidden) {
        settle(box);
      } else if (!box.hasAttribute("sval-overlay")) {
        slideIn(box);
      }
    }).observe(box, { attributeFilter: ["hidden"] });
    const onWillHide = event => {
      if (hiding || !slides(box)) {
        return;
      }
      event.preventDefault();
      if (box.hasAttribute("sval-collapsed")) {
        slide(box, true);
        return;
      }
      slide(box, false, () => {
        hiding = true;
        try {
          win.SidebarController.hide();
        } finally {
          hiding = false;
        }
      });
    };
    const onWillShow = () => {
      if (box.hasAttribute("sval-collapsed")) {
        slide(box, true);
      }
    };
    return content => {
      content.addEventListener("SidebarWillHide", onWillHide);
      content.addEventListener("SidebarWillShow", onWillShow);
    };
  },
};
