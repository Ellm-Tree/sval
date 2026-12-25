/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// browser.js defines both as lazy getters on the window.
/* globals PageActions, PanelMultiView */
// browser.js imports CustomizableUI, and browser-addons.js defines
// gUnifiedExtensions.
/* globals CustomizableUI, gUnifiedExtensions */

/**
 * A window's page actions (`PageActions.sys.mjs`), in place of Firefox's
 * `browser-pageActions.js`, which Sval's `jar.mn` overrides with this file.
 * Firefox draws a page action as a button in the address field and lists it
 * in its own panel. Sval draws an extension's page action on the extension's
 * row of the extensions menu (`SvalExtensionsMenu.addPageActions`) and marks
 * the extension with `sval-page-action` while its action shows for the
 * selected tab: its button where the toolbar shows it, else the extensions
 * button and its row of the menu (header signals spec, the dot).
 *
 * `PageActions` calls the methods below by name in every window, and
 * `ext-pageAction.js` opens an extension's popup through
 * `togglePanelForAction`. An action shows for the selected tab while it is
 * not disabled there: `ext-pageAction.js` disables an extension's action on
 * each tab its `show_matches` and `pageAction.show` leave it off.
 */
var BrowserPageActions = {
  /**
   * Marks the extensions once the window has loaded, and again as a button
   * comes to the toolbar or leaves it, which moves its mark.
   */
  init() {
    this.placeAllActionsInUrlbar();
    const mark = () => this.markButton();
    const listener = {
      onWidgetAfterCreation: mark,
      onWidgetAdded: mark,
      onWidgetRemoved: mark,
      onWidgetOverflow: mark,
      onWidgetUnderflow: mark,
    };
    CustomizableUI.addListener(listener);
    window.addEventListener(
      "unload",
      () => CustomizableUI.removeListener(listener),
      { once: true }
    );
  },

  placeAllActionsInUrlbar() {
    this.markButton();
  },

  placeAction() {
    this.markButton();
  },

  placeActionInUrlbar() {
    this.markButton();
  },

  /** @param {object} action A `PageActions.Action`. */
  removeAction(action) {
    action.onRemovedFromWindow(window);
    this.markButton();
  },

  /**
   * @param {object} action A `PageActions.Action`.
   * @param {?string} propertyName The property that changed, or null for all.
   */
  updateAction(action, propertyName = null) {
    if (!propertyName || propertyName == "disabled") {
      this.markButton();
    }
  },

  onLocationChange() {
    for (const action of PageActions.actions) {
      action.onLocationChange(window);
    }
  },

  /**
   * @param {object} action A `PageActions.Action`.
   * @param {Event} event The click on its control, which an extension's
   *   action reads its window and modifiers from (`ext-pageAction.js`).
   * @param {Element} buttonNode The control.
   */
  doCommandForAction(action, event, buttonNode) {
    action.onCommand(event, buttonNode);
  },

  /**
   * Opens `panelNode`, an extension's popup, on the action's anchor, or closes
   * it while it is open.
   *
   * @param {object} action A `PageActions.Action`.
   * @param {Element} panelNode
   * @param {?Event} event
   */
  togglePanelForAction(action, panelNode, event = null) {
    if (panelNode.state != "closed") {
      PanelMultiView.hidePopup(panelNode);
      return;
    }
    PanelMultiView.openPopup(panelNode, this.panelAnchorNodeForAction(action), {
      position: "bottomright topright",
      triggerEvent: event,
    }).catch(console.error);
  },

  /**
   * An extension's action anchors on the extensions button, which lists it.
   * The bookmark action, which Firefox's bookmark editor anchors on
   * (`BookmarkingUI.anchor`), anchors on the favorite button.
   *
   * @param {?object} action A `PageActions.Action`.
   * @returns {Element}
   */
  panelAnchorNodeForAction(action) {
    return document.getElementById(
      action?.extensionID ? "unified-extensions-button" : "sval-favorite-button"
    );
  },

  /** The extension actions that show for the selected tab. */
  shownExtensionActions() {
    return PageActions.actions.filter(
      action =>
        action.extensionID &&
        !action.getDisabled(window) &&
        WebExtensionPolicy.getByID(action.extensionID)?.canAccessWindow(window)
    );
  },

  /**
   * @returns {Set<string>} The extensions whose action shows for the
   *   selected tab while the toolbar shows no button of theirs: unpinned,
   *   sent to the menu for room, hidden in this Workspace or with none.
   */
  offeredInMenu() {
    const offered = new Set();
    for (const action of this.shownExtensionActions()) {
      const policy = WebExtensionPolicy.getByID(action.extensionID);
      const node =
        policy &&
        gUnifiedExtensions.browserActionFor(policy)?.widget?.forWindow(window)
          ?.node;
      if (!node || !this.onToolbar(node)) {
        offered.add(action.extensionID);
      }
    }
    return offered;
  },

  /**
   * @param {Element} node An extension's toolbar button.
   * @returns {boolean} Whether the toolbar shows it.
   */
  onToolbar(node) {
    return (
      node.parentNode?.id === "nav-bar-customization-target" &&
      !node.hasAttribute("sval-workspace-hidden")
    );
  },

  markButton() {
    const shown = new Set(
      this.shownExtensionActions().map(action => action.extensionID)
    );
    for (const policy of WebExtensionPolicy.getActiveExtensions()) {
      const node = gUnifiedExtensions
        .browserActionFor(policy)
        ?.widget?.forWindow(window)?.node;
      node?.toggleAttribute(
        "sval-page-action",
        shown.has(policy.id) && this.onToolbar(node)
      );
    }
    const inMenu = this.offeredInMenu();
    document
      .getElementById("unified-extensions-button")
      ?.toggleAttribute("sval-page-action", !!inMenu.size);
    for (const row of document.querySelectorAll(
      "#unified-extensions-view .unified-extensions-list > .unified-extensions-item"
    )) {
      row.toggleAttribute(
        "sval-page-action",
        inMenu.has(row.getAttribute("extension-id"))
      );
    }
  },
};
