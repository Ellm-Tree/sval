/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The workspace panel's side of the window and its width, which are this
 * device's (spec §5.6) and shared by every window on its settings.
 *
 * `SvalWindow` loads this as a classic script after `sval-panel.js`; it adds
 * its methods to `SvalPanel`, whose state and helpers it shares.
 */

/* import-globals-from sval-panel.js */

{
  const { SvalToolbar, toolbarInPanel } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
  );
  const { buildEdge } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalEdge.sys.mjs"
  );
  const { PANEL_WIDTH_KEY } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalWindow.sys.mjs"
  );

  Object.assign(SvalPanel, {
    /**
     * Puts the panel on the side spec §5.6 records for this device:
     * `sval-panel.css` places the box by `sval-placement`, and the sidebar
     * takes the other side (`SvalSidebar`).
     */
    _applyPlacement() {
      const container = this._els.container;
      const placement = this._settings.placement;
      if (container.getAttribute("sval-placement") !== placement) {
        // A panel changes sides at once: its slide is for hiding and
        // showing, and a hidden panel would cross the window unseen while
        // its corner waits for it to rest.
        container.style.transition = "none";
        container.setAttribute("sval-placement", placement);
        container.getBoundingClientRect();
        container.style.removeProperty("transition");
      }
      // Kept for the next window's first paint (`SvalWindow`), before this
      // device's settings have loaded.
      if (!this._inMemory) {
        Services.xulStore.setValue(
          document.documentURI,
          container.id,
          "sval-placement",
          placement
        );
      }
    },

    /**
     * The panel's edge (`SvalEdge`). The width is this device's (spec §5.6),
     * so every window on these settings takes it.
     *
     * @param {Element} container `#sval-panel-container`.
     * @returns {Element} the edge.
     */
    _buildResizer(container) {
      return buildEdge(container, {
        className: "sval-panel-resizer",
        label: this._text("panel-resize-label"),
        keep: width => this._setPanelWidth(width),
        snap: (width, growing) => this._snapWidth(width, growing),
      });
    },

    /**
     * The width the panel takes for `width`. With the toolbar in the panel,
     * no width stands between the panel's narrowest, where it is one column,
     * and the narrowest its toolbar's rows hold, as the toolbar measured it:
     * the whole panel turns to the column at once. A width between snaps to the
     * column as the panel narrows and to the rows as it widens, or, with no
     * way given, to the nearer of the two.
     *
     * @param {number} width CSS pixels.
     * @param {boolean|null} growing
     * @returns {number}
     */
    _snapWidth(width, growing) {
      const column = parseFloat(
        window.getComputedStyle(this._els.container).minWidth
      );
      const rows = SvalToolbar.rowsMinWidth(window);
      if (width <= column || width >= rows || !toolbarInPanel()) {
        return width;
      }
      const wider = growing ?? width - column > rows - width;
      return wider ? rows : column;
    },

    /**
     * Records the panel's width, or null for the default, and draws it in
     * every window on these settings.
     *
     * @param {number|null} width CSS pixels.
     */
    _setPanelWidth(width) {
      this._settings.panelWidth = width;
      for (const win of this._modules.BrowserWindowTracker.orderedWindows) {
        const panel = win.SvalPanel;
        if (panel?._els && panel._settings === this._settings) {
          panel._applyPanelWidth();
        }
      }
      this._applyPanelWidth();
      this._settings.saveSoon();
    },

    /** Draws the panel at this device's width, or the stylesheet's default. */
    _applyPanelWidth() {
      const container = this._els?.container;
      if (!container) {
        return;
      }
      const width = this._settings.panelWidth;
      if (width) {
        container.style.width = `${this._snapWidth(width, null)}px`;
      } else {
        container.style.removeProperty("width");
      }
      // Kept for the next window's first paint (`SvalWindow`), as the side
      // is.
      if (!this._inMemory) {
        Services.xulStore.setValue(
          document.documentURI,
          container.id,
          PANEL_WIDTH_KEY,
          container.style.width
        );
      }
    },

    /**
     * Puts the panel on `side` in every normal window, which share this
     * profile's settings, and records it. A private window keeps the side it
     * opened with.
     *
     * @param {string} side `left` or `right`.
     */
    async placePanel(side) {
      this._settings.placement = side;
      for (const win of this._modules.BrowserWindowTracker.orderedWindows) {
        const panel = win.SvalPanel;
        if (panel?._els && panel._settings === this._settings) {
          panel._applyPlacement();
        }
      }
      this._applyPlacement();
      this._settings.saveSoon();
    },
  });
}
