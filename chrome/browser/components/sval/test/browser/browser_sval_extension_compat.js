/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Extensions that Sval's changes break (`SvalExtensionCompat`, extension-
 * compatibility spec): the warning for an extension that hides tabs, none
 * for one that asks for containers, hidden tabs in the panel, highlighted
 * tabs as the panel's selected rows, pinned tabs as pins, and the sidebar's
 * top row for extension sidebars. The notices are read from the
 * extensions panel, where the user sees them.
 */

/* import-globals-from head.js */
/* import-globals-from sval_extension_notices_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_extension_notices_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionParent: "resource://gre/modules/ExtensionParent.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  pinGuidOf: "moz-src:///browser/components/sval/SvalPinTab.sys.mjs",
  ExtensionControlledPopup:
    "resource:///modules/ExtensionControlledPopup.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
  removeNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
  WARNED_PREF: "moz-src:///browser/components/sval/SvalExtensionCompat.sys.mjs",
  warnUnanswered:
    "moz-src:///browser/components/sval/SvalExtensionCompat.sys.mjs",
});

// Firefox keeps an internal address for each extension it has loaded
// (`UUIDMap` in Extension.sys.mjs), and the entry of one these tasks update
// and then remove is still there when the file ends.
keepPrefs(WARNED_PREF, "extensions.webextensions.uuids");

const lines = noticeBars;
const buttons = barButtons;
const waitForLines = waitForBars;
const text = bar => noticeText(bar);

/** The notices the panel shows, opened to read them. */
async function linesNow() {
  await openExtensionsPanel();
  return lines();
}

/**
 * Installs `manifest` as an XPI through the add-on manager, as a user's
 * install from a file or a site goes.
 *
 * @param {object} manifest
 * @returns {Promise<{install: object, ended: Promise, cancelled: Promise}>}
 */
async function installXPI(manifest) {
  const xpi = ExtensionTestCommon.generateXPI({ manifest });
  registerCleanupFunction(() => xpi.remove(false));
  const install = await AddonManager.getInstallForFile(xpi);
  const ended = Promise.withResolvers();
  const cancelled = Promise.withResolvers();
  install.addListener({
    onInstallEnded: (_install, addon) => ended.resolve(addon),
    onInstallCancelled: () => cancelled.resolve(),
  });
  install.install().catch(() => {});
  return { install, ended: ended.promise, cancelled: cancelled.promise };
}

function gecko(id) {
  return { browser_specific_settings: { gecko: { id } } };
}

/**
 * Resolves once the add-on `id` is uninstalled.
 *
 * @param {string} id
 */
function whenUninstalled(id) {
  return new Promise(resolve => {
    const listener = {
      onUninstalled(addon) {
        if (addon.id === id) {
          AddonManager.removeAddonListener(listener);
          resolve();
        }
      },
    };
    AddonManager.addAddonListener(listener);
  });
}

add_task(async function a_containers_extension_installs_silently() {
  const id = "containers@sval.invalid";
  const { ended } = await installXPI({
    ...gecko(id),
    name: "Boxes",
    permissions: ["contextualIdentities", "cookies"],
  });
  const addon = await within(ended, 10_000, "the install completing");
  Assert.ok(addon.isActive, "the extension is installed and running");
  Assert.equal((await linesNow()).length, 0, "with no notice");
  Assert.ok(
    !Services.prefs.getBoolPref("privacy.userContext.enabled"),
    "Firefox's containers stay off while it runs"
  );
  const uninstalled = whenUninstalled(id);
  await addon.uninstall();
  await within(uninstalled, 10_000, "the extension uninstalling");
});

add_task(async function an_extension_asking_for_both_is_warned_of_tab_hide() {
  const id = "both@sval.invalid";
  const shown = extensionsPanelShown();
  const { ended } = await installXPI({
    ...gecko(id),
    name: "Box Sets",
    permissions: ["tabHide", "contextualIdentities"],
  });
  await within(ended, 10_000, "the install completing");
  await shown;
  const [line] = await waitForLines(1, "one warning is shown");
  Assert.equal(
    line.dataset.key,
    `tab-hide:${id}`,
    "the notice warns of tabHide alone"
  );
  const uninstalled = whenUninstalled(id);
  await clickOn(buttons(line)[0], "Remove");
  await within(uninstalled, 10_000, "Remove uninstalling the extension");
  await waitForLines(0, "and the warning goes");
  Assert.equal(await AddonManager.getAddonByID(id), null, "it is gone");
  Services.prefs.clearUserPref(WARNED_PREF);
});

add_task(async function an_installed_containers_extension_is_not_warned_of() {
  // A temporary install does not pass the install listener, so it stands in
  // for an extension a profile brought with it.
  const id = "imported-containers@sval.invalid";
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      ...gecko(id),
      name: "Imported Boxes",
      permissions: ["contextualIdentities"],
    },
  });
  await extension.startup();
  await warnUnanswered();
  Assert.equal((await linesNow()).length, 0, "the next start warns of nothing");
  Assert.ok(
    (await AddonManager.getAddonByID(id)).isActive,
    "and the extension stays on"
  );
  await extension.unload();
});

add_task(async function a_tab_hide_extension_installs_with_a_warning_once() {
  const id = "tabs@sval.invalid";
  const manifest = {
    ...gecko(id),
    name: "Tab Sets",
    version: "1.0",
    permissions: ["tabHide"],
  };
  const shown = extensionsPanelShown();
  let { ended } = await installXPI(manifest);
  let addon = await within(ended, 10_000, "the install completing");
  Assert.ok(addon.isActive, "the extension is installed and running");
  await shown;
  const [line] = await waitForLines(1, "a warning is shown");
  Assert.equal(
    line.dataset.key,
    `tab-hide:${id}`,
    "the notice is the tab-hiding warning"
  );
  Assert.ok(text(line).includes("Tab Sets"), "it names the extension");
  Assert.equal(buttons(line).length, 2, "Remove and Keep");
  buttons(line)[1].click();
  await waitForLines(0, "Keep takes it away");
  Assert.ok(
    (await AddonManager.getAddonByID(id)).isActive,
    "and keeps the extension"
  );

  ({ ended } = await installXPI({ ...manifest, version: "2.0" }));
  addon = await within(ended, 10_000, "the update completing");
  Assert.equal(addon.version, "2.0", "an update installs");
  Assert.equal((await linesNow()).length, 0, "with no second warning");

  // The warning's Remove, reached once more by forgetting it was shown.
  Services.prefs.clearUserPref(WARNED_PREF);
  ({ ended } = await installXPI({ ...manifest, version: "3.0" }));
  await within(ended, 10_000, "the reinstall completing");
  const [again] = await waitForLines(1, "the warning is shown");
  const uninstalled = whenUninstalled(id);
  buttons(again)[0].click();
  await within(uninstalled, 10_000, "Remove uninstalling the extension");
  Assert.equal(await AddonManager.getAddonByID(id), null, "it is gone");
  await waitForLines(0, "and so is the warning");
});

add_task(async function an_unanswered_tab_hide_warning_comes_back() {
  const id = "tabsets@sval.invalid";
  const shown = extensionsPanelShown();
  const { ended } = await installXPI({
    ...gecko(id),
    name: "Tab Sets",
    version: "1.0",
    permissions: ["tabHide"],
  });
  const addon = await within(ended, 10_000, "the install completing");
  await shown;
  await waitForLines(1, "a warning is shown");

  // A notice lasts only as long as the session; this is Sval quitting on it.
  removeNotice(`tab-hide:${id}`);
  await waitForLines(0, "the session's notice is gone");
  await warnUnanswered();
  const [line] = await waitForLines(1, "the next start warns again");
  buttons(line)[1].click();
  await waitForLines(0, "Keep answers it");

  await warnUnanswered();
  Assert.equal(
    (await linesNow()).length,
    0,
    "an answered warning stays answered"
  );

  const uninstalled = whenUninstalled(id);
  await addon.uninstall();
  await within(uninstalled, 10_000, "the extension uninstalling");
  Services.prefs.clearUserPref(WARNED_PREF);
});

add_task(async function an_ordinary_extension_installs_silently() {
  const id = "ordinary@sval.invalid";
  const { ended } = await installXPI({
    ...gecko(id),
    name: "Ordinary",
    permissions: ["tabs", "storage"],
  });
  const addon = await within(ended, 10_000, "the install completing");
  Assert.ok(addon.isActive, "it is installed");
  Assert.equal((await linesNow()).length, 0, "with no notice");
  await addon.uninstall();
});

/**
 * An extension that hides and shows the tab it is told to.
 */
async function tabHider() {
  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      ...gecko("hider@sval.invalid"),
      permissions: ["tabs", "tabHide"],
    },
    background() {
      const { browser } = this;
      browser.test.onMessage.addListener(async (what, url) => {
        const [tab] = await browser.tabs.query({ url });
        await browser.tabs[what](tab.id);
        browser.test.sendMessage("done");
      });
    },
  });
  await extension.startup();
  return {
    extension,
    async run(what, url) {
      extension.sendMessage(what, url);
      await within(extension.awaitMessage("done"), 10_000, `tabs.${what}`);
    },
  };
}

add_task(async function a_hidden_tab_has_no_row() {
  const url = "https://example.com/browser/";
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "the tab's load"
  );
  let id = null;
  await TestUtils.waitForCondition(() => {
    id = SvalPanel.observer.nodeIdFor(tab);
    return id && SvalPanel._rowElementFor(id);
  }, "the tab has a row");
  const other = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    10_000,
    "a second tab"
  );
  registerCleanupFunction(() => {
    BrowserTestUtils.removeTab(tab);
    BrowserTestUtils.removeTab(other);
  });

  const hider = await tabHider();
  const rowShown = () => !!SvalPanel._rowElementFor(id);
  const navigable = () => SvalPanel._rows.some(row => row.id === id);

  // Firefox asks whether to keep an extension's tabs hidden on each hide
  // until the user answers (`tabHidePopup` in ext-tabs.js). Its Disable
  // Extension button's access key is D, so off macOS a panel the task leaves
  // behind takes a later file's Alt+D from the address bar.
  const doorhanger = ExtensionControlledPopup._getAndMaybeCreatePanel(document);
  const asked = BrowserTestUtils.waitForPopupEvent(doorhanger, "shown");
  await hider.run("hide", url);
  await within(asked, 10_000, "Firefox asking about the hidden tab");
  const answered = BrowserTestUtils.waitForPopupEvent(doorhanger, "hidden");
  document.getElementById("extension-tab-hide-notification").button.click();
  await within(answered, 10_000, "Keep Tabs Hidden answering it");
  Assert.ok(tab.hidden, "the extension hid the tab");
  await TestUtils.waitForCondition(() => !rowShown(), "its row goes");
  Assert.ok(!navigable(), "and keyboard navigation skips it");
  Assert.ok(SvalPanel.nodes[id], "its node stays");

  await hider.run("show", url);
  await TestUtils.waitForCondition(rowShown, "showing it brings its row back");

  await hider.run("hide", url);
  await TestUtils.waitForCondition(() => !rowShown(), "hidden again");
  await selectTab(tab);
  Assert.ok(!tab.hidden, "selecting the tab shows it");
  await TestUtils.waitForCondition(rowShown, "with its row");

  await selectTab(other);
  await hider.run("hide", url);
  await TestUtils.waitForCondition(() => !rowShown(), "hidden once more");
  await hider.extension.unload();
  await TestUtils.waitForCondition(
    rowShown,
    "the extension going shows its tabs, and the row comes back"
  );
});

add_task(async function highlighted_tabs_are_the_panels_selected_rows() {
  const tabs = [];
  for (const name of ["a", "b"]) {
    tabs.push(
      await within(
        BrowserTestUtils.openNewForegroundTab(
          gBrowser,
          `https://example.com/browser/?${name}`
        ),
        10_000,
        `tab ${name} loading`
      )
    );
  }
  registerCleanupFunction(() => tabs.forEach(BrowserTestUtils.removeTab));
  const [a, b] = tabs;
  const rowOf = tab =>
    SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(tab));
  await TestUtils.waitForCondition(
    () => tabs.every(rowOf),
    "each tab has a row"
  );
  /** @returns {Element[]} the two tabs whose rows say they are selected. */
  const selectedRows = () =>
    tabs.filter(tab => rowOf(tab).getAttribute("aria-selected") === "true");

  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: { ...gecko("highlighter@sval.invalid"), permissions: ["tabs"] },
    background() {
      const { browser } = this;
      browser.tabs.onHighlighted.addListener(({ tabIds }) =>
        browser.test.sendMessage("highlighted", tabIds)
      );
      browser.test.onMessage.addListener(async (what, indexes) => {
        if (what === "highlight") {
          await browser.tabs.highlight({ tabs: indexes, populate: false });
        }
        const highlighted = await browser.tabs.query({
          currentWindow: true,
          highlighted: true,
        });
        browser.test.sendMessage(
          "done",
          highlighted.map(tab => tab.id)
        );
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  const idsOf = (...each) =>
    each.map(tab => ExtensionParent.apiManager.global.tabTracker.getId(tab));
  const run = async (what, indexes) => {
    extension.sendMessage(what, indexes);
    return within(extension.awaitMessage("done"), 10_000, `tabs.${what}`);
  };
  const heard = () =>
    within(extension.awaitMessage("highlighted"), 10_000, "onHighlighted");

  // Accel-click adds a's row to the tab on screen's, as a user selects.
  AccessibilityUtils.setEnv({ nonNegativeTabIndexRule: false });
  await clickOn(rowOf(a), "a's row", { accelKey: true });
  AccessibilityUtils.resetEnv();
  Assert.deepEqual(await heard(), idsOf(a, b), "onHighlighted names both");
  Assert.deepEqual(await run("query"), idsOf(a, b), "both are highlighted");

  Assert.deepEqual(
    await run("highlight", [a._tPos]),
    idsOf(a),
    "highlighting one tab leaves it alone highlighted"
  );
  Assert.deepEqual(await heard(), idsOf(a), "and says so once");
  Assert.equal(gBrowser.selectedTab, a, "it is the tab on screen");
  Assert.deepEqual(selectedRows(), [a], "its row alone is selected");

  Assert.deepEqual(
    await run("highlight", [b._tPos, a._tPos]),
    idsOf(a, b),
    "highlighting two tabs"
  );
  Assert.deepEqual(await heard(), idsOf(a, b), "is heard");
  Assert.equal(gBrowser.selectedTab, b, "shows the first named");
  Assert.deepEqual(selectedRows(), [a, b], "and selects both rows");
  await within(extension.unload(), 10_000, "the extension's unload");
});

add_task(async function an_extensions_pinned_tab_is_a_pin() {
  const store = SvalFavoritesStore.readyInstance;
  // A pin outlives its page, so one a failed step leaves is taken out.
  const opened = [];
  atTaskEnd(async () => {
    for (const each of opened) {
      const guid = pinGuidOf(each);
      if (guid && store.isPinned(guid)) {
        await within(store.unpin(guid), 10_000, "a pin left behind");
      }
    }
  });
  const url = "https://example.com/browser/?pin";
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "the tab's load"
  );
  opened.push(tab);
  const rowOf = each =>
    SvalPanel._rowElementFor(SvalPanel.observer.nodeIdFor(each));
  await TestUtils.waitForCondition(() => rowOf(tab), "the tab has a row");

  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: { ...gecko("pinner@sval.invalid"), permissions: ["tabs"] },
    background() {
      const { browser } = this;
      browser.tabs.onUpdated.addListener(
        (tabId, { pinned }) => browser.test.sendMessage("pinned", pinned),
        { properties: ["pinned"] }
      );
      browser.test.onMessage.addListener(async (what, args) => {
        const answer = await browser.tabs[what](...args);
        browser.test.sendMessage("done", {
          id: answer.id,
          pinned: answer.pinned,
          index: answer.index,
        });
      });
    },
  });
  await within(extension.startup(), 10_000, "the extension starting");
  const run = async (what, ...args) => {
    extension.sendMessage(what, args);
    return within(extension.awaitMessage("done"), 10_000, `tabs.${what}`);
  };
  const heard = () =>
    within(extension.awaitMessage("pinned"), 10_000, "onUpdated's pinned");
  const id = ExtensionParent.apiManager.global.tabTracker.getId(tab);

  const pinned = await run("update", id, { pinned: true });
  Assert.deepEqual(
    pinned,
    { id, pinned: true, index: 0 },
    "the tab is pinned, first of the window's tabs"
  );
  Assert.ok(await heard(), "onUpdated reports it pinned");
  const guid = pinGuidOf(tab);
  Assert.ok(guid && store.isPinned(guid), "it is the page of a pin");
  Assert.ok(!rowOf(tab), "and left the tab list");

  const unpinned = await run("update", id, { pinned: false });
  Assert.equal(unpinned.pinned, false, "unpinning answers it unpinned");
  Assert.equal(await heard(), false, "onUpdated reports it unpinned");
  Assert.ok(!store.isPinned(guid), "the pin is gone");
  await TestUtils.waitForCondition(() => rowOf(tab), "the tab is a row again");

  const made = await run("create", { url, pinned: true, active: false });
  const madeTab = expectOpened(
    ExtensionParent.apiManager.global.tabTracker.getTab(made.id)
  );
  opened.push(madeTab);
  Assert.ok(made.pinned, "a tab created pinned is a pin's page");
  Assert.ok(await heard(), "onUpdated reports it pinned");
  Assert.ok(store.isPinned(pinGuidOf(madeTab)), "of a pin of its page");
  await run("update", made.id, { pinned: false });
  Assert.equal(await heard(), false, "and unpinned");
  BrowserTestUtils.removeTab(madeTab);
  await within(extension.unload(), 10_000, "the extension's unload");
});

add_task(async function an_extension_sidebar_shows_the_sidebars_top_row() {
  const header = document.getElementById("sval-sidebar-header");
  const name = document.getElementById("sval-sidebar-name");
  const close = document.getElementById("sval-sidebar-close");
  await within(
    window.SvalSidebar.show("viewHistorySidebar"),
    10_000,
    "History showing"
  );
  Assert.ok(!header.checkVisibility(), "with no extension sidebar, no top row");

  const extension = ExtensionTestUtils.loadExtension({
    useAddonManager: "temporary",
    manifest: {
      ...gecko("sidebar@sval.invalid"),
      name: "Notes",
      sidebar_action: {
        default_panel: "panel.html",
        default_icon: "notes.svg",
        open_at_install: false,
      },
    },
    files: {
      "panel.html": "<!doctype html><title>Notes</title>",
      "notes.svg":
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><rect width="16" height="16"/></svg>',
    },
  });
  await extension.startup();
  await TestUtils.waitForCondition(
    () => header.checkVisibility(),
    "an extension's sidebar shows the top row"
  );
  Assert.equal(name.getAttribute("label"), "History", "naming History");
  Assert.ok(close.checkVisibility(), "with the close button");
  const field = await TestUtils.waitForCondition(
    () =>
      window.SvalSidebar.browser.contentDocument?.querySelector(
        "sval-history-panel"
      )?.hasUpdated &&
      window.SvalSidebar.browser.contentDocument.getElementById(
        "sval-history-search"
      ),
    "the History panel drawn"
  );
  const pageLeft = window.SvalSidebar.browser.getBoundingClientRect().left;
  // The search field's row: the field, then Group By's circle at its end.
  const search = field.parentElement.getBoundingClientRect();
  sameLength(
    name.getBoundingClientRect().left,
    pageLeft + search.left,
    "the name lines up with the search field"
  );
  sameLength(
    close.getBoundingClientRect().right,
    pageLeft + search.right,
    "and the close button with the end of the search field's row"
  );

  const { makeWidgetId } = ChromeUtils.importESModule(
    "resource://gre/modules/ExtensionCommon.sys.mjs"
  ).ExtensionCommon;
  const notes = `${makeWidgetId(extension.id)}-sidebar-action`;
  const opened = BrowserTestUtils.waitForEvent(
    document,
    "popupshown",
    false,
    event => event.target.id === "sval-sidebar-menu"
  );
  await clickOn(name, "the sidebar's name");
  const { target: menu } = await within(opened, 10_000, "its menu opening");
  Assert.equal(name.getAttribute("aria-expanded"), "true", "it says so");
  const items = [...menu.children].filter(item => !item.hidden);
  Assert.deepEqual(
    items.map(item => item.getAttribute("label")),
    ["History", "Notes"],
    "it lists History and the extension's sidebar alone"
  );
  Assert.equal(
    items[0].getAttribute("checked"),
    "true",
    "History's item is ticked"
  );
  const switched = TestUtils.waitForCondition(
    () => window.SvalSidebar.currentID === notes,
    "the extension's sidebar showing"
  );
  menu.activateItem(items[1]);
  await switched;
  await TestUtils.waitForCondition(
    () => name.getAttribute("label") === "Notes",
    "the name names it"
  );
  Assert.stringContains(
    name.getAttribute("icon"),
    "notes.svg",
    "with its own icon"
  );

  // Markup's page has a head of its own, which leaves the mode.
  const markup = window.SvalSidebar.show("viewMarkupSidebar");
  Assert.ok(!header.checkVisibility(), "Markup shows no top row");
  await within(markup, 10_000, "Markup showing");

  await within(window.SvalSidebar.show(notes), 10_000, "Notes showing again");
  await clickOn(close, "the close button");
  Assert.ok(!window.SvalSidebar.isOpen, "the close button closes the sidebar");

  await within(
    window.SvalSidebar.show("viewHistorySidebar"),
    10_000,
    "History showing again"
  );
  await extension.unload();
  await TestUtils.waitForCondition(
    () => !header.checkVisibility(),
    "the last extension sidebar going hides the top row again"
  );
  await within(window.SvalSidebar.hide(), 10_000, "the sidebar closing");
});
