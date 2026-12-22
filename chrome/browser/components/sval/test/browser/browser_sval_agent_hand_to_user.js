/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * An agent hands its workspace to the user with what it needs from them
 * (agent-control spec §6): the agent is paused, the card on the overlay says
 * what the agent asked, and the workspace stays the agent's, under the
 * overlay, until the user presses Take control. The call waits until the
 * user gives the workspace back.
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

/**
 * @param {object} browser
 * @returns {Element} The line on the overlay's card that says who has the
 *   workspace.
 */
const cardText = browser =>
  partsOf(browser).card.querySelector(".sval-agent-text");

add_task(async function a_hand_over_waits_for_take_control() {
  const { call, browser, win, tab, tabs, agent, ws } = await layerSetup();
  const id = browser.browsingContext.browserId;
  const { overlay, card, bar } = partsOf(browser);
  let answered = false;
  const { handing } = await handOver(call, ws, ASKED);
  handing.then(() => (answered = true));
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent is waiting for the user"
  );
  Assert.ok(cardText(browser).textContent.includes(ASKED), "and what it asked");
  Assert.ok(!overlay.hidden, "the overlay stays up");
  Assert.ok(bar.hidden, "with no bar above the page");
  Assert.ok(!isUserInControl(id), "the workspace is not the user's");
  await inputBlocked(win, browser, "before the user takes control");
  Assert.deepEqual(
    (await tabs.listTabsFor(agent)).filter(t => t.tab === tab),
    [{ tab, title: null, url: null, user_in_control: true }],
    "list_tabs says the agent is paused for the user"
  );
  Assert.ok(!answered, "the call waits for the user");

  await clickOn(card.querySelector(".sval-agent-take"), "Take control");
  Assert.ok(isUserInControl(id), "Take control makes the workspace the user's");
  Assert.ok(overlay.hidden, "the overlay goes");
  Assert.ok(!bar.hidden, "the bar shows above the page");
  Assert.ok(bar.hasAttribute("data-handed"), "the bar says the agent asked");
  Assert.ok(
    bar.querySelector(".sval-agent-text").textContent.includes(ASKED),
    "and what it asked"
  );
  await inputReaches(win, browser, "once the user has taken control");
  Assert.ok(!answered, "the call still waits for the user");

  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
  const result = await within(handing, 10_000, "the call's answer");
  Assert.deepEqual(result, { given_back: true });
  Assert.ok(!isUserInControl(id), "the workspace is the agent's again");
  Assert.notEqual(
    cardText(browser).dataset.state,
    "handed",
    "the card no longer says the agent is waiting"
  );
  Assert.ok(
    !cardText(browser).textContent.includes(ASKED),
    "nor what it asked"
  );
  Assert.ok(
    (await call("get_snapshot", { tab })).snapshot,
    "and the agent works in its tab again"
  );

  // Taken again with Take control, the bar asks nothing.
  await clickOn(card.querySelector(".sval-agent-take"), "Take control");
  Assert.ok(!bar.hasAttribute("data-handed"), "a take asks nothing");
  Assert.ok(
    !bar.querySelector(".sval-agent-text").textContent.includes(ASKED),
    "nor says what the agent asked before"
  );
  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
});

/**
 * An agent whose call ends before the user takes control waits for nothing,
 * so the card stops asking and the agent can work in its tab again.
 */
add_task(async function cancelling_the_call_withdraws_the_hand_over() {
  const { call, callWithProgress, browser, tab } = await layerSetup();
  const handing = callWithProgress("hand_to_user", { message: ASKED });
  handing.result.catch(() => {});
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent is waiting for the user"
  );
  await handing.cancel();
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state !== "handed",
    "the card stops saying the agent is waiting"
  );
  Assert.ok(
    !cardText(browser).textContent.includes(ASKED),
    "nor what it asked"
  );
  Assert.ok(!partsOf(browser).overlay.hidden, "the overlay stays up");
  Assert.ok(
    (await call("get_snapshot", { tab })).snapshot,
    "and the agent works in its tab again"
  );
});

add_task(async function a_lost_connection_withdraws_the_hand_over() {
  const { call, client, browser, ws } = await layerSetup();
  await handOver(call, ws, ASKED);
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent is waiting for the user"
  );
  client.close();
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state !== "handed",
    "the card stops saying the agent is waiting"
  );
  Assert.ok(!partsOf(browser).overlay.hidden, "the overlay stays up");
});

/**
 * A user who has taken the workspace keeps it when the agent's call is
 * cancelled, with Give back above the page.
 */
add_task(async function cancelling_the_call_leaves_a_taken_workspace() {
  const { call, callWithProgress, browser, win, tab } = await layerSetup();
  const { card, bar } = partsOf(browser);
  const handing = callWithProgress("hand_to_user", { message: ASKED });
  handing.result.catch(() => {});
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent is waiting for the user"
  );
  await clickOn(card.querySelector(".sval-agent-take"), "Take control");
  await handing.cancel();
  Assert.ok(
    isUserInControl(browser.browsingContext.browserId),
    "the workspace is still the user's"
  );
  Assert.ok(!bar.hidden, "with the bar above the page");
  await inputReaches(win, browser, "after the call was cancelled");
  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
  Assert.ok(
    (await call("get_snapshot", { tab })).snapshot,
    "given back, the agent works in its tab again"
  );
});

/**
 * The agent that handed its workspace over is paused before the user takes
 * control: every tool that acts there fails as in a workspace the user has
 * taken, and the page is not acted on.
 */
add_task(async function every_tool_fails_after_a_hand_over() {
  const { call, tab, win, browser, tabEl, ws } = await layerSetup();
  const { tab: other } = await call("open_tab", { url: PAGE });
  await showTab(win, tabEl);
  const { handing } = await handOver(call, ws, ASKED);
  const calls = [
    ["navigate_tab", { tab, to: PAGE }],
    ["get_snapshot", { tab }],
    ["get_page_text", { tab }],
    ["click_element", { tab, ref: "e1" }],
    ["type_text", { tab, ref: "e1", text: "x" }],
    ["press_keys", { tab, keys: ["a"] }],
    ["scroll_page", { tab, direction: "down" }],
    ["wait_for_text", { tab, text: "x", timeout_ms: 10 }],
    ["close_tab", { tab }],
    ["get_snapshot", { tab: other }],
    ["open_tab", { url: PAGE2 }],
  ];
  for (const [name, args] of calls) {
    await Assert.rejects(
      call(name, args),
      e =>
        e.code === "user_in_control" && e.message === USER_IN_CONTROL_MESSAGE,
      `${name} fails with user_in_control`
    );
  }
  Assert.equal(browser.currentURI.spec, INPUT, "the tab did not move");
  Assert.equal(
    (await pageState(browser)).value,
    "",
    "and the page was not typed in"
  );
  Assert.ok(
    !isUserInControl(browser.browsingContext.browserId),
    "the workspace is still not the user's"
  );
  await endHandOver(win, tabEl, handing);
});

/**
 * Stop ends the call of an agent waiting for the user, and the workspace
 * stays the agent's.
 */
add_task(async function stop_ends_a_hand_over_not_yet_taken() {
  const { call, win, browser, tabEl, ws } = await layerSetup();
  atTaskEnd(() => stopWorkspace(ws, false));
  const { handing } = await handOver(call, ws, ASKED);
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-stop"),
    "Stop"
  );
  await Assert.rejects(
    handing,
    e => e.code === "stopped_by_user",
    "the call answers stopped_by_user"
  );
  Assert.ok(
    !isUserInControl(browser.browsingContext.browserId),
    "the workspace stays the agent's"
  );
  Assert.ok(!partsOf(browser).overlay.hidden, "under the overlay");
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-resume"),
    "Resume"
  );
  await showTab(win, tabEl);
  await clickOn(
    partsOf(browser).card.querySelector(".sval-agent-take"),
    "Take control"
  );
  await clickOn(
    partsOf(browser).bar.querySelector(".sval-agent-give"),
    "Give Workspace back"
  );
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
 * The card shows the message without characters that change how the text
 * around them reads, and a message of nothing else hands nothing.
 */
add_task(async function a_message_shows_only_what_a_person_can_read() {
  const { call, browser } = await layerSetup();
  const id = browser.browsingContext.browserId;
  const { card, bar } = partsOf(browser);
  const handing = call("hand_to_user", {
    message: `\u202e${ASKED}\u0007\u200b`,
  });
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent asked"
  );
  const shown = cardText(browser).textContent;
  Assert.ok(shown.includes(ASKED), "what the agent asked");
  for (const hidden of ["\u202e", "\u0007", "\u200b"]) {
    Assert.ok(
      !shown.includes(hidden),
      "without its control and format characters"
    );
  }
  await clickOn(card.querySelector(".sval-agent-take"), "Take control");
  await clickOn(bar.querySelector(".sval-agent-give"), "Give Workspace back");
  await within(handing, 10_000, "the call's answer");

  await Assert.rejects(
    within(
      call("hand_to_user", { message: " \u202e\u200b " }),
      10_000,
      "the refusal"
    ),
    e => e.code === "invalid_arguments",
    "a message with nothing to read is refused"
  );
  Assert.ok(!isUserInControl(id), "the workspace stays the agent's");
});

/**
 * A long message shows whole on the card, which stays inside the window.
 * Once the user takes control, the bar cuts the message with an ellipsis,
 * with the whole of it in the bar's tooltip, and never widens the page past
 * its panel.
 */
add_task(async function a_long_message_fits_the_card_and_the_bar() {
  const { call, browser, win, ws } = await layerSetup();
  const { card, bar } = partsOf(browser);
  const long =
    `${"Check each figure in the report against its source. ".repeat(3)}`
      .slice(0, MAX_HAND_MESSAGE_CHARS)
      .trim();
  const { handing } = await handOver(call, ws, long);
  await BrowserTestUtils.waitForCondition(
    () => cardText(browser).dataset.state === "handed",
    "the card says the agent is waiting for the user"
  );
  const said = cardText(browser);
  Assert.ok(said.textContent.includes(long), "the card holds the message");
  const [line, around, page] = [said, card, win.document.documentElement].map(
    el => el.getBoundingClientRect()
  );
  Assert.lessOrEqual(
    said.scrollWidth,
    said.clientWidth,
    "the message is not cut on the card"
  );
  Assert.ok(
    around.left >= page.left &&
      around.right <= page.right &&
      around.top >= page.top &&
      around.bottom <= page.bottom,
    "the card lies inside the window"
  );
  Assert.ok(
    line.left >= around.left && line.right <= around.right,
    "and the message inside the card"
  );

  await clickOn(card.querySelector(".sval-agent-take"), "Take control");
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
