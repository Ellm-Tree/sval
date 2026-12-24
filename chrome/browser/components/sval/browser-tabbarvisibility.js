/* This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/. */

// Whether the window collapses its tab toolbar (`#TabsToolbar`), a global of
// every browser window (`browser-main.js`).

var TabBarVisibility = {
  _initialUpdateDone: false,

  update(force = false) {
    let isPopup = !window.toolbar.visible;
    let isTaskbarTab = document.documentElement.hasAttribute("taskbartab");
    let isSingleTabWindow = isPopup || isTaskbarTab;

    let hasVerticalTabs =
      !isSingleTabWindow &&
      Services.prefs.getBoolPref("sidebar.verticalTabs", false);

    // When the tab model has not been initialized, we're opening a new window
    // and assume only a single tab is loading. Sval: only a single tab window
    // asks, and counting the visible tabs walks every tab on each close.
    let tabs = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs"
    ).SvalTabBrowser.of(window);
    let hasSingleTab =
      isSingleTabWindow && (!tabs || tabs.visibleTabs.length == 1);

    // To prevent tabs being lost, hiding the tabs toolbar should only work
    // when only a single tab is visible or tabs are displayed elsewhere.
    let hideTabsToolbar =
      (isSingleTabWindow && hasSingleTab) || hasVerticalTabs;

    // Sval: a popup draws its own titlebar in its Workspace's colour, as
    // every other Sval window does.

    // Update the browser chrome.

    let tabsToolbar = document.getElementById("TabsToolbar");
    let navbar = document.getElementById("nav-bar");

    // Sval: a window whose tabs Sval's panel shows keeps its strip collapsed
    // (SvalFirefox.hideTabStrip).
    let stripHidden =
      hideTabsToolbar ||
      document.documentElement.hasAttribute("svaltabstriphidden");

    gNavToolbox.toggleAttribute("tabs-hidden", stripHidden);
    // Should the nav-bar look and function like a titlebar?
    navbar.classList.toggle(
      "browser-titlebar",
      CustomTitlebar.enabled && stripHidden
    );

    if (
      stripHidden == tabsToolbar.collapsed &&
      !force &&
      this._initialUpdateDone
    ) {
      // No further updates needed, `TabsToolbar` already matches the expected
      // visibilty.
      return;
    }
    this._initialUpdateDone = true;

    tabsToolbar.collapsed = stripHidden;
  },
};
