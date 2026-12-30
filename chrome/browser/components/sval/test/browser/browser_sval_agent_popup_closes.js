/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * A popup an agent's page opens, such as a sign-in, files its tab in the
 * agent's Workspace, and the two go together: the tab when the popup closes,
 * whoever closes it, and the popup when the tab is closed.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);

const POPUP = ROOT + "sval_agent_popup.html";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/** @returns {Promise<object>} the document's nodes. */
async function treeNodes() {
  return (await SvalPanel.engine.tree()).nodes ?? {};
}

/**
 * An agent's page with a popup open on POPUP, its tab filed.
 *
 * @param {object} [options]
 * @param {boolean} [options.take] Whether the user holds the Workspace.
 * @returns {Promise<object>} `layerSetup`'s answer, with the popup's window
 *   and its tab's node id.
 */
async function popupSetup({ take = true } = {}) {
  const setup = await layerSetup();
  if (take) {
    await takeControlOf(setup.win, setup.browser);
  }
  const popup = await newWindowAfter(() =>
    SpecialPowers.spawn(setup.browser, [POPUP], url => {
      content.document.notifyUserGestureActivation();
      const page = content.wrappedJSObject;
      page.opened = page.open(url, "_blank", "popup,width=500,height=600");
    })
  );
  atTaskEnd(async () => {
    if (!popup.closed) {
      await within(
        BrowserTestUtils.closeWindow(popup),
        10_000,
        "the popup closing"
      );
    }
  });
  await within(popup.SvalPanel.started, 10_000, "the popup's panel");
  await committed(popup.gBrowser.selectedBrowser, POPUP);
  let id;
  await TestUtils.waitForCondition(
    () =>
      (id = popup.SvalPanel.observer?.nodeIdFor(popup.gBrowser.selectedTab)),
    "the popup's tab is filed"
  );
  Assert.ok((await treeNodes())[id], "the tree holds the popup's tab");
  return { ...setup, popup, id };
}

/**
 * Runs `close`, and checks the popup and its tab both go.
 *
 * @param {object} setup From {@link popupSetup}.
 * @param {Function} close
 */
async function bothGo(setup, close) {
  const { popup, id } = setup;
  const closed = BrowserTestUtils.domWindowClosed(popup);
  await close();
  await within(closed, 10_000, "the popup closing");
  await TestUtils.waitForCondition(
    async () => !(await treeNodes())[id],
    "the popup's tab leaves the Workspace"
  );
}

add_task(async function a_popup_that_closes_itself_leaves_no_tab() {
  for (const take of [true, false]) {
    const setup = await popupSetup({ take });
    await bothGo(setup, () =>
      SpecialPowers.spawn(setup.popup.gBrowser.selectedBrowser, [], () => {
        content.setTimeout(() => content.close(), 0);
      })
    );
  }
});

add_task(async function a_popup_its_opener_closes_leaves_no_tab() {
  const setup = await popupSetup();
  await bothGo(setup, () =>
    SpecialPowers.spawn(setup.browser, [], () => {
      content.wrappedJSObject.opened.close();
    })
  );
});

add_task(async function a_popup_the_user_closes_leaves_no_tab() {
  const setup = await popupSetup();
  await bothGo(setup, () =>
    within(
      BrowserTestUtils.closeWindow(setup.popup),
      10_000,
      "the user's close"
    )
  );
});

add_task(async function deleting_the_popups_row_closes_the_popup() {
  const setup = await popupSetup();
  await bothGo(setup, () =>
    SvalPanel.engine
      .mutate({
        kind: "remove",
        id: setup.id,
        now: Date.now(),
      })
      .then(() => setup.popup.SvalPanel.refresh())
  );
});

add_task(async function the_agent_closing_the_popups_tab_closes_the_popup() {
  const setup = await popupSetup({ take: false });
  await bothGo(setup, () => setup.call("close_tab", { tab: setup.id }));
});

add_task(async function the_popups_row_goes_to_the_popup() {
  const { win, popup, id } = await popupSetup();
  const count = win.gBrowser.tabs.length;
  await win.SvalPanel.refresh();
  // The popup is in front as it opens, so the click has something to change
  // only once the agent's window is.
  await within(SimpleTest.promiseFocus(win), 10_000, "the agent's window");
  Assert.equal(Services.focus.activeWindow, win, "the popup is behind");
  await win.SvalPanel.activate({ id, kind: "tab" });
  await TestUtils.waitForCondition(
    () => Services.focus.activeWindow === popup,
    "the popup comes to the front"
  );
  Assert.equal(
    win.gBrowser.tabs.length,
    count,
    "the agent's window opens no copy of the popup's page"
  );
});
