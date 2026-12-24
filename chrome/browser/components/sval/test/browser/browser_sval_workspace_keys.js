/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * The next and previous Workspace keys move the window along the switcher's
 * order and wrap at its ends, and each of several quick presses counts. The
 * menu bar's Workspaces menu and the Launcher have both commands. On
 * macOS they leave the tab alone, and Option+Command+Up and Down switch
 * tabs.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

const { COMMANDS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLauncherCommands.sys.mjs"
);
const { STEP_WORKSPACE_KEYS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);

const LINUX = AppConstants.platform === "linux";
const NEXT = LINUX ? "KEY_PageDown" : "KEY_ArrowRight";
const PREVIOUS = LINUX ? "KEY_PageUp" : "KEY_ArrowLeft";

const shown = () => SvalWindowWorkspace.of(window).id;

async function press(key, times = 1) {
  for (let i = 0; i < times; i++) {
    await keyOn(window, key, "the window", { accelKey: true, altKey: true });
  }
}

async function shows(id, what) {
  await TestUtils.waitForCondition(() => shown() === id, what);
  await switchDone();
  Assert.equal(shown(), id, what);
}

add_task(async function the_keys_move_along_the_list_and_wrap() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [first, second, third] = ids.workspaces;
  const all = SvalTree.workspaceIds(SvalPanel.nodes);
  Assert.equal(shown(), first, "the window starts on the first");

  await press(NEXT);
  await shows(second, "the next key goes to the next");
  await press(PREVIOUS);
  await shows(first, "the previous key goes back");

  await press(NEXT, 2);
  await shows(third, "two quick presses go two places");
  Assert.equal(all.at(-1), third, "which is the list's last");
  await press(NEXT);
  await shows(all[0], "the next key wraps to the list's first");
  await press(PREVIOUS);
  await shows(third, "and the previous key wraps to its last");
});

add_task(async function the_menu_bar_and_the_launcher_have_both() {
  const { ids } = await withSwitcherPanel({ workspaces: 3 });
  const [first, second] = ids.workspaces;
  const popup = document.getElementById("sval-workspaces-menu-popup");
  const item = id => {
    popup.dispatchEvent(new Event("popupshowing"));
    return menuItem({ popup }, id);
  };
  const [previousKey, nextKey] = STEP_WORKSPACE_KEYS;
  Assert.equal(item("nextWorkspace").getAttribute("key"), nextKey.id);
  Assert.equal(item("previousWorkspace").getAttribute("key"), previousKey.id);
  Assert.ok(!item("nextWorkspace").disabled, "with others to go to");
  item("nextWorkspace").doCommand();
  await shows(second, "Next Workspace in the menu bar goes to the next");

  const command = id => COMMANDS.find(each => each.id === id);
  Assert.equal(command("next-workspace").keyId, nextKey.id);
  Assert.equal(command("previous-workspace").keyId, previousKey.id);
  Assert.ok(command("previous-workspace").available(window));
  command("previous-workspace").run(window);
  await shows(first, "Previous Workspace in the Launcher goes back");
});

add_task(
  { skip_if: () => AppConstants.platform !== "macosx" },
  async function up_and_down_still_switch_tabs_on_macos() {
    const [first] = gBrowser.visibleTabs;
    const second = await within(
      BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
      10_000,
      "a tab opening"
    );
    atTaskEnd(() => BrowserTestUtils.removeTab(second));
    const workspace = shown();
    await press("KEY_ArrowUp");
    await TestUtils.waitForCondition(
      () => gBrowser.selectedTab === first,
      "Option+Command+Up goes to the previous tab"
    );
    await switchDone();
    await press("KEY_ArrowDown");
    await TestUtils.waitForCondition(
      () => gBrowser.selectedTab === second,
      "Option+Command+Down goes to the next tab"
    );
    await switchDone();
    Assert.equal(shown(), workspace, "and the Workspace stays");
  }
);
