/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */

/**
 * The Pair/Deny request an agent's pairing raises, a line in the notices
 * popover (`SvalAgentRequestLine`), and the workspace pairing creates.
 */

const { askToPair, pendingRequests } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
);

add_setup(async function the_window_is_ready() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * @returns {Promise<Element>} The pairing request's line in this window.
 */
function requestLine() {
  return agentPairingLine(window);
}

/**
 * @param {Promise<object>} answer What `askToPair` returned.
 * @returns {Promise<object>} its answer, once the user has answered.
 */
function answerOf(answer) {
  return within(answer, 10_000, "the pairing alert's answer");
}

/** The line names the agent, and Pair answers allow. */
add_task(async function allow_answers_allow() {
  const answer = askToPair("Test Agent");
  const doc = await requestLine();
  Assert.ok(
    doc
      .querySelector(".sval-request-question")
      .textContent.includes("Test Agent")
  );
  Assert.ok(!doc.querySelector(".sval-request-list"), "no facts, no list");
  Assert.ok(
    !doc.querySelector("[data-again]"),
    "a first pairing is not said to keep anything"
  );
  await pair(doc);
  Assert.deepEqual(await answerOf(answer), {
    action: "allow",
    isolated: false,
  });
});

/**
 * The line says which kind of workspace the agent asked for, and a box
 * overrides it. The "Isolated" pill shows whenever the answer isolates, and
 * the answer decides the kind.
 */
add_task(async function the_user_decides_whether_the_workspace_is_isolated() {
  let answer = askToPair("Test Agent", [], true);
  let doc = await requestLine();
  const pill = () => doc.querySelector(".sval-request-iso-pill");
  const override = () =>
    doc.querySelector(".sval-request-override sval-checkbox");
  Assert.equal(
    doc.querySelector(".sval-request-kind > [data-asked]").dataset.asked,
    "isolated",
    "the line says the agent asks for an isolated workspace"
  );
  Assert.ok(!override().checked, "the agent's request stands at first");
  Assert.ok(!pill().hidden, "the pill says the answer isolates");
  await pair(doc);
  Assert.deepEqual(await answerOf(answer), { action: "allow", isolated: true });

  answer = askToPair("Test Agent", [], true);
  doc = await requestLine();
  override().click();
  Assert.ok(pill().hidden, "letting it use sign-ins hides the pill");
  await pair(doc);
  Assert.deepEqual(await answerOf(answer), {
    action: "allow",
    isolated: false,
  });

  answer = askToPair("Test Agent", [], false);
  doc = await requestLine();
  Assert.equal(
    doc.querySelector(".sval-request-kind > [data-asked]").dataset.asked,
    "shared",
    "the line says the agent asks for a shared workspace"
  );
  Assert.ok(pill().hidden);
  override().click();
  Assert.ok(!pill().hidden, "isolating it shows the pill");
  await pair(doc);
  Assert.deepEqual(
    await answerOf(answer),
    { action: "allow", isolated: true },
    "the user's answer wins over the agent's request"
  );
});

/**
 * Beside the name the agent gave, the line lists what Sval knows of it, so
 * the user can tell which agent asks.
 */
add_task(async function the_line_lists_what_sval_knows_of_the_agent() {
  const facts = ["Client: claude-code", "Launched in: /work/sval"];
  const answer = askToPair("sval-0a", facts);
  const doc = await requestLine();
  Assert.ok(
    doc.querySelector(".sval-request-question").textContent.includes("sval-0a"),
    "the line names the agent"
  );
  const list = doc.querySelector(".sval-request-list");
  Assert.ok(BrowserTestUtils.isVisible(list));
  Assert.deepEqual(
    [...list.children].map(li => li.textContent),
    facts
  );
  await clickOn(doc.querySelector('[data-choice="deny"]'), "Deny");
  Assert.deepEqual(await answerOf(answer), { action: "deny" });
});

/** Pair is the primary button. Deny is the secondary one. */
add_task(async function pair_is_the_primary_button() {
  const answer = askToPair("Test Agent");
  const doc = await requestLine();
  const allow = doc.querySelector('[data-choice="allow"]');
  const deny = doc.querySelector('[data-choice="deny"]');
  Assert.equal(allow.type, "primary", "Pair is the primary button");
  Assert.equal(deny.type, "secondary", "Deny is not");
  await clickOn(deny, "Deny");
  Assert.deepEqual(await answerOf(answer), { action: "deny" });
});

/**
 * Pair is held through the prompt delay, so a click meant for the page as
 * the line opens never lands on it. A screen reader hears the line: what
 * pairing gives, who asks, and the workspace it asked for.
 */
add_task(async function a_click_during_the_delay_does_not_pair() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const answer = askToPair("Test Agent", ["Client: claude-code"]);
  const doc = await requestLine();
  const allow = doc.querySelector('[data-choice="allow"]');
  Assert.ok(allow.disabled, "Pair starts disabled");
  const acc = await accessibleOf(doc);
  Assert.equal(
    acc.name,
    doc.querySelector(".sval-request-question").textContent,
    "named by its question"
  );
  Assert.ok(acc.name.includes("Test Agent"), "which names the agent");
  const text = selector =>
    doc.querySelector(selector).textContent.replace(/\s+/g, " ").trim();
  for (const part of [
    text(".sval-request-detail"),
    "Client: claude-code",
    text(".sval-request-kind"),
  ]) {
    Assert.stringContains(acc.description, part, "the description says it");
  }
  allow.click();
  Assert.equal(
    pendingRequests().length,
    1,
    "a click during the delay does not pair"
  );
  await pair(doc);
  Assert.deepEqual(await answerOf(answer), {
    action: "allow",
    isolated: false,
  });
});

/**
 * A window in a modal state, such as one showing a tab-modal prompt, still
 * shows the request.
 */
add_task(
  async function the_request_shows_while_the_window_is_in_a_modal_state() {
    window.windowUtils.enterModalState();
    let answer;
    try {
      answer = askToPair("Test Agent");
    } finally {
      window.windowUtils.leaveModalState();
    }
    const doc = await requestLine();
    await clickOn(doc.querySelector('[data-choice="deny"]'), "Deny");
    Assert.deepEqual(await answerOf(answer), { action: "deny" });
  }
);

/**
 * The request opens in a window that may be behind another app, so it asks
 * for the user's attention as it opens.
 */
add_task(async function the_request_asks_for_the_users_attention() {
  const { BrowserWindowTracker } = ChromeUtils.importESModule(
    "resource:///modules/BrowserWindowTracker.sys.mjs"
  );
  const win = BrowserWindowTracker.getTopWindow();
  const { getAttention } = win;
  let asked = 0;
  win.getAttention = () => asked++;
  let answer;
  try {
    answer = askToPair("Test Agent");
    const doc = await requestLine();
    Assert.equal(asked, 1, "the user's attention was asked for");
    await clickOn(doc.querySelector('[data-choice="deny"]'), "Deny");
  } finally {
    win.getAttention = getAttention;
  }
  Assert.deepEqual(await answerOf(answer), { action: "deny" });
});

/** The engine op pairing uses adds a workspace that carries the agent mark. */
add_task(async function a_paired_agents_workspace_carries_the_mark() {
  const engine = SvalPanel.engine;
  const id = await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Test Agent",
    agentLabel: "Test Agent",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  const node = (await engine.tree()).nodes[id];
  Assert.equal(node.kind, "workspace");
  Assert.equal(node.agent.label, "Test Agent");
  Assert.ok(/^[0-9a-f]{32}$/.test(node.agent.device));
  await engine.mutate({ kind: "remove", id });
});

/** An app with a pairing on record is told to keep what that one had. */
add_task(async function pairing_again_says_what_is_kept() {
  const answer = askToPair("Test Agent", ["Task: A task"], false, true);
  const doc = await requestLine();
  const list = doc.querySelector(".sval-request-list");
  Assert.ok(BrowserTestUtils.isVisible(list), "the list shows");
  Assert.ok(
    list.firstElementChild.dataset.again,
    "and starts with what the app keeps"
  );
  Assert.equal(list.children.length, 2, "ahead of the other facts");
  await clickOn(doc.querySelector('[data-choice="deny"]'), "Deny");
  Assert.deepEqual(await answerOf(answer), { action: "deny" });
});
