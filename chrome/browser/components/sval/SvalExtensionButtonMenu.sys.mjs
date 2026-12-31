/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The context menu of an extension's button in the toolbar: the extension's
 * own items for its button, then Manage Extension, Disable Extension…,
 * Remove Extension, Pin to
 * Toolbar, the Workspaces the pinned button shows in and View in Sidebar.
 *
 * The buttons are `CustomizableUI`'s, in `#nav-bar` (`SvalToolbar`). A
 * button the toolbar has no room for moves to the extensions menu, whose
 * rows have a menu of their own (`gUnifiedExtensions.updateContextMenu`), so
 * this menu opens on a pinned button alone.
 */

import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  SvalExtensionsMenu:
    "moz-src:///browser/components/sval/SvalExtensionsMenu.sys.mjs",
  SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
});

/** The menu's id in the window's popupset. */
export const EXTENSION_BUTTON_MENU_ID = "sval-extension-button-menu";

/**
 * The extension button `node` is part of.
 *
 * @param {Node} node
 * @returns {?{id: string, widgetId: string, button: Element}} the
 *   extension's id, its button's widget id and the button that runs its
 *   action, or null for anything else in `#nav-bar`.
 */
function buttonOf(node) {
  const item = node?.closest?.(".unified-extensions-item");
  const button = item?.querySelector("toolbarbutton[data-extensionid]");
  return button
    ? { id: button.dataset.extensionid, widgetId: item.id, button }
    : null;
}

/**
 * @param {KeyboardEvent} event
 * @returns {boolean} Whether `event` asks for a context menu.
 */
function asksForMenu(event) {
  if (event.altKey || event.ctrlKey || event.metaKey) {
    return false;
  }
  return event.key === "ContextMenu" || (event.key === "F10" && event.shiftKey);
}

export const SvalExtensionButtonMenu = {
  /**
   * Builds the menu in `win` and opens it on an extension's button: at the
   * pointer for a right-click, and under the button for the context-menu
   * key or Shift+F10 while it has the focus.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const doc = win.document;
    const navBar = doc.getElementById("nav-bar");
    if (!navBar) {
      return;
    }
    /** The button the menu was last opened on. */
    let target = null;
    const handle = lazy.SvalMenu.create(doc, {
      name: EXTENSION_BUTTON_MENU_ID,
      build: () => this.items(win, target),
      onShowing: (event, { popup }) => this.onShowing(win, popup, target),
      onCommand: (id, data, event) => this.onCommand(win, target, id, event),
    });
    const open = (event, found) => {
      target = found;
      handle.openAt(event, found.button);
    };
    navBar.addEventListener("contextmenu", event => {
      const found = buttonOf(event.target);
      if (found) {
        event.preventDefault();
        open(event, found);
      }
    });
    // Only the Windows and GTK widgets turn the context-menu key and
    // Shift+F10 into a `contextmenu` event; the Cocoa widget makes one only
    // for an assistive technology's `showContextMenuForSelection:`.
    navBar.addEventListener("keydown", event => {
      const found = asksForMenu(event) && buttonOf(event.target);
      if (found) {
        event.preventDefault();
        open(null, found);
      }
    });
  },

  /**
   * @param {Window} win
   * @param {?{id: string, widgetId: string}} target
   * @returns {Array<object|string>} the menu's items for `target`'s button.
   */
  items(win, target) {
    if (!target) {
      return [];
    }
    return [
      { id: "manage", label: text("extensions-menu-manage") },
      { id: "disable", label: text("extensions-menu-disable") },
      { id: "remove", label: text("extensions-menu-remove") },
      "separator",
      // A button in the toolbar is pinned, so the item is ticked and
      // unpins it.
      {
        id: "pin",
        label: text("extensions-menu-pin-to-toolbar"),
        type: "checkbox",
        autocheck: false,
        checked: true,
      },
      lazy.SvalExtensionsMenu.showInItem(target.id, target.widgetId),
      lazy.SvalExtensionsMenu.sidebarItem(win, target.id),
    ];
  },

  /**
   * Has the extension's browser action add its own items for its button,
   * at the menu's top, as it does in its row's menu in the extensions menu
   * (`gUnifiedExtensions.updateContextMenu`). The menus API fires
   * `menus.onShown`, hands `menus.onClicked` the selected tab, and takes the
   * items out as the menu hides (`gMenuBuilder` in ext-menus.js). Remove
   * Extension and Disable Extension… are disabled once the add-on says it
   * cannot be removed or disabled.
   *
   * @param {Window} win
   * @param {Element} popup
   * @param {?{id: string}} target
   */
  onShowing(win, popup, target) {
    if (!target) {
      return;
    }
    const remove = popup.querySelector('[data-sval-menu-id="remove"]');
    lazy.AddonManager.getAddonByID(target.id).then(addon => {
      remove.disabled = !(
        addon?.permissions & lazy.AddonManager.PERM_CAN_UNINSTALL
      );
    });
    const disable = popup.querySelector('[data-sval-menu-id="disable"]');
    lazy.SvalExtensionsMenu.canDisable(target.id).then(can => {
      disable.disabled = !can;
    });
    const policy = WebExtensionPolicy.getByID(target.id);
    win.gUnifiedExtensions.browserActionFor(policy)?.updateContextMenu(popup);
  },

  /**
   * @param {Window} win
   * @param {?{id: string, widgetId: string}} target
   * @param {string} id The item chosen.
   * @param {Event} event Its `command`.
   */
  onCommand(win, target, id, event) {
    if (!target) {
      return;
    }
    switch (id) {
      case "manage":
        win.BrowserAddonUI.manageAddon(target.id, "browserAction");
        break;
      case "disable":
        lazy.SvalExtensionsMenu.confirmDisable(win, target.id);
        break;
      case "remove":
        win.BrowserAddonUI.removeAddon(target.id, "browserAction");
        break;
      case "pin":
        win.gUnifiedExtensions.pinToToolbar(target.widgetId, false);
        break;
      case "sidebar":
        lazy.SvalExtensionsMenu.toggleSidebar(win, target.id);
        break;
      default:
        lazy.SvalExtensionsMenu.pickShowIn(event.target, target.id);
    }
  },
};
