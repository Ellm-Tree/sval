/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_tab_model_helpers.js */

/**
 * What a Workspace switch leaves in the window's tab model (`gBrowser`), as
 * an extension sees it through ext-browser.js (extension compatibility
 * spec, "Sval owns the tabs"). The tabs of the Workspace left stay in the
 * window, hidden and loaded, as the same tabs, so `tabs.query` lists them
 * with `hidden: true` and their `index` counts in the window's. Once the
 * idle unload lets one go it closes, and the Workspace shown again opens a
 * new tab for its page.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_tab_model_helpers.js",
  this
);

tabModelTask(async function a_switch_hides_the_loaded_tabs_it_leaves({
  win,
  gBrowser,
}) {
  const { ids, observer } = await withSwitcherTabs({ win });
  const [first, second] = ids.workspaces;
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  Assert.ok(tab.linkedPanel, "the first Workspace's tab is loaded");
  const events = recordTabEvents(win, [
    "TabOpen",
    "TabClose",
    "TabHide",
    "TabShow",
  ]);
  const seen = () => events.filter(e => e.target == tab).map(e => e.type);

  Assert.ok(
    await within(
      SvalWindowWorkspace.of(win).switchTo(second),
      10_000,
      "the switch away"
    ),
    "the window switched away"
  );
  Assert.ok(gBrowser.tabs.includes(tab), "the tab is still the window's");
  Assert.ok(tab.hidden, "hidden");
  Assert.ok(tab.linkedPanel, "and loaded");
  Assert.equal(
    SvalSessionStore.getCustomTabValue(tab, "hiddenBy"),
    "sval-workspace",
    "hidden by the Workspace switch"
  );
  Assert.equal(
    tab._tPos,
    gBrowser.tabs.indexOf(tab),
    "its index counts in the window's"
  );
  Assert.deepEqual(seen(), ["TabHide"], "the tab was hidden, never closed");

  Assert.ok(
    await within(
      SvalWindowWorkspace.of(win).switchTo(first),
      10_000,
      "the switch back"
    ),
    "the window switched back"
  );
  Assert.equal(gBrowser.selectedTab, tab, "the same tab is selected again");
  Assert.ok(!tab.hidden, "shown");
  Assert.deepEqual(seen(), ["TabHide", "TabShow"], "and TabShow said so");
  await observerSettled(win);
});

tabModelTask(async function an_unloaded_tab_comes_back_as_a_new_tab({
  win,
  gBrowser,
}) {
  const { ids, observer } = await withSwitcherTabs({ win });
  const [first, second] = ids.workspaces;
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  const events = recordTabEvents(win, ["TabOpen", "TabClose"]);

  await within(
    SvalWindowWorkspace.of(win).switchTo(second),
    10_000,
    "the switch away"
  );
  await within(releaseHiddenNow(observer), 10_000, "the idle unload");
  Assert.ok(!gBrowser.tabs.includes(tab), "the tab left the window");
  Assert.deepEqual(
    events.filter(e => e.target == tab).map(e => e.type),
    ["TabClose"],
    "with a TabClose"
  );

  await within(
    SvalWindowWorkspace.of(win).switchTo(first),
    10_000,
    "the switch back"
  );
  const again = observer.tabFor(ids.tabs[0]);
  Assert.ok(again && again != tab, "the page is back in a new tab");
  Assert.ok(
    events.some(e => e.type == "TabOpen" && e.target == again),
    "which fired TabOpen"
  );
  await observerSettled(win);
});
