/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * An agent hands its workspace to the user with what it needs from them
 * (agent-control spec §6): the workspace is the user's as after Take
 * control, the bar above the page says what the agent asked, and the call
 * waits until the user gives the workspace back.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { stopWorkspace } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
);
const { MAX_HAND_MESSAGE_CHARS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentToolsWorkspace.sys.mjs"
);

const ASKED = "Reply to my Markup Notes, then give the Workspace back.";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

add_task(async function the_user_holds_the_workspace_until_they_give_it_back() {
  const { call, browser } = await layerSetup();
  const id = browser.browsingContext.browserId;
  const { overlay, bar } = partsOf(browser);
  let answered = false;
  const handing = call("hand_to_user", { message: ASKED }).then(result => {
    answered = true;
    return result;
  });
  await BrowserTestUtils.waitForCondition(
    () => isUserInControl(id) && !bar.hidden,
    "the workspace is the user's"
  );
  Assert.ok(overlay.hidden, "the overlay goes");
  Assert.ok(bar.hasAttribute("data-handed"), "the bar says the agent asked");
  Assert.ok(
    bar.querySelector(".sval-agent-text").textContent.includes(ASKED),
    "and what it asked"
  );
  Assert.ok(!answered, "the call waits for the user");

  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
  const result = await within(handing, 10_000, "the call's answer");
  Assert.deepEqual(result, { given_back: true });
  Assert.ok(!isUserInControl(id), "the workspace is the agent's again");

  // Taken again with Take control, the bar asks nothing.
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-take"),
    "Take control"
  );
  Assert.ok(!bar.hasAttribute("data-handed"), "a take asks nothing");
  Assert.ok(
    !bar.querySelector(".sval-agent-text").textContent.includes(ASKED),
    "nor says what the agent asked before"
  );
  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
});

add_task(async function a_stopped_agent_hands_nothing() {
  const { call, browser, ws } = await layerSetup();
  atTaskEnd(() => stopWorkspace(ws, false));
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-stop"),
    "Stop"
  );
  await Assert.rejects(
    call("hand_to_user", { message: ASKED }),
    e => e.code === "stopped_by_user"
  );
  Assert.ok(
    !isUserInControl(browser.browsingContext.browserId),
    "the workspace stays the agent's"
  );
});

/**
 * A message longer than the bar ends in an ellipsis, with the whole of it in
 * the bar's tooltip, and never widens the page past its panel.
 */
add_task(async function a_long_message_keeps_the_page_in_its_panel() {
  const { call, browser } = await layerSetup();
  const { bar } = partsOf(browser);
  const long =
    `${"Check each figure in the report against its source. ".repeat(3)}`
      .slice(0, MAX_HAND_MESSAGE_CHARS)
      .trim();
  const handing = call("hand_to_user", { message: long });
  await BrowserTestUtils.waitForCondition(
    () => bar.hasAttribute("data-handed"),
    "the bar says the agent asked"
  );
  const text = bar.querySelector(".sval-agent-text");
  const container = browser.closest(".browserContainer");
  const panel = container.parentElement;
  Assert.greater(text.scrollWidth, text.clientWidth, "the message is cut");
  Assert.ok(text.title.includes(long), "and whole in the tooltip");
  sameLength(
    container.getBoundingClientRect().right,
    panel.getBoundingClientRect().right,
    "the page's far edge stays the panel's"
  );
  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
  await within(handing, 10_000, "the call's answer");
});

/**
 * An agent's Workspace wears the agent's grey on every window, so Edit
 * shows its colour locked, with the reason as the section's tooltip.
 */
add_task(async function an_agent_workspace_keeps_its_color() {
  const { win, ws } = await layerSetup();
  const done = win.SvalPanel.run("edit", { id: ws });
  const section = () =>
    win.gDialogBox.dialog?._frame?.contentDocument?.querySelector(
      ".sval-nw-color[data-locked]"
    );
  await BrowserTestUtils.waitForCondition(
    () => section(),
    "Edit shows the colour locked"
  );
  const veil = section().querySelector(".sval-nw-color-veil");
  Assert.ok(veil.title, "with its reason as a tooltip");
  Assert.ok(
    [...section().children]
      .filter(child => child !== veil)
      .every(child => child.inert),
    "and its choices take no input"
  );
  await clickOn(
    win.gDialogBox.dialog._frame.contentDocument.querySelector(
      ".sval-nw-cancel"
    ),
    "Cancel"
  );
  await within(done, 10_000, "the edit finishing");
});

/** ⌘F (Ctrl+F) finds in the page of a Workspace the user controls. */
add_task(async function find_in_page_opens_in_a_workspace_the_user_controls() {
  const { win, browser, tabEl } = await layerSetup();
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-take"),
    "Take control"
  );
  // Find counts its first openings down in this pref (`startFind`).
  atTaskEnd(() =>
    Services.prefs.clearUserPref("accessibility.typeaheadfind.flashBar")
  );
  browser.focus();
  const findbar = await win.gBrowser.getFindBar(tabEl);
  const opened = BrowserTestUtils.waitForEvent(findbar, "findbaropen");
  await keyOn(browser, "f", "⌘F on the page", { accelKey: true });
  await within(opened, 10_000, "Find in page opening");
  findbar.close(true);
  await clickOn(
    partsOf(browser).bar.querySelector(".sval-agent-give"),
    "Give Workspace back"
  );
});
