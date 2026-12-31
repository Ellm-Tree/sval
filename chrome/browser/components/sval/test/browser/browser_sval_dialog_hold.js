/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A grant held through the prompt delay (`SvalAgentRequestLine.holdGrants`)
 * is a held `sval-button`: while its fill sweeps across it, and while it is
 * disabled, no press of any kind answers the request, and the accessibility
 * API reports it unavailable. Once the hold ends, one press grants once.
 */

const { ask, askToPair, pendingRequests } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
);

add_setup(async function the_window_is_ready() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Whether `promise` has settled, without waiting for it.
 *
 * @param {Promise} promise
 * @returns {Promise<boolean>}
 */
async function settledYet(promise) {
  const pending = Symbol("pending");
  return (await Promise.race([promise.then(() => true), pending])) !== pending;
}

/**
 * Presses `el`, a grant in a request's line, every way a click can reach
 * it: at its centre and on its edge, `click()`, and a click dispatched at
 * it.
 *
 * @param {Element} el
 */
function pressEveryWay(el) {
  const view = el.documentGlobal;
  // The presses land on a control the accessibility API reports as
  // disabled, and on the element's edge, which has no accessible of its own:
  // both are the states under test.
  AccessibilityUtils.setEnv({
    mustBeEnabled: false,
    mustHaveAccessibleRule: false,
  });
  const rect = el.getBoundingClientRect();
  EventUtils.synthesizeMouseAtCenter(el, {}, view);
  EventUtils.synthesizeMouse(el, 1, rect.height / 2, {}, view);
  el.click();
  el.dispatchEvent(new view.MouseEvent("click", { bubbles: true }));
  AccessibilityUtils.resetEnv();
}

add_task(async function a_held_grant_answers_nothing_until_the_hold_ends() {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["security.notification_enable_delay", 1500],
      ["ui.prefersReducedMotion", 0],
    ],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const answer = ask(window, {
    question: "Allow the agent to fill in this form?",
    choices: [
      { id: "deny", label: "Deny" },
      { id: "allow", label: "Allow" },
    ],
    defaultChoice: "deny",
  });
  const line = await alertIn(window);
  const allow = line.querySelector('[data-choice="allow"]');
  const deny = line.querySelector('[data-choice="deny"]');
  Assert.ok(allow.disabled, "Allow starts disabled");
  await TestUtils.waitForCondition(() => allow.held, "Allow is held");
  Assert.ok(!deny.disabled && !deny.held, "Deny can be chosen at once");
  const inner = allow.shadowRoot.querySelector("button");
  const state = {};
  (await accessibleOf(inner)).getState(state, {});
  Assert.ok(
    state.value & Ci.nsIAccessibleStates.STATE_UNAVAILABLE,
    "the accessibility API reports the held grant unavailable"
  );
  Assert.ok(inner.getAnimations().length, "its fill sweeps across it");
  const { backgroundColor, backgroundImage } = window.getComputedStyle(inner);
  Assert.ok(
    backgroundImage.startsWith("linear-gradient(") &&
      !backgroundImage.includes(backgroundColor),
    `the sweep is another colour than what it crosses: ${backgroundImage} over ${backgroundColor}`
  );

  pressEveryWay(allow);
  Assert.ok(allow.held, "the presses all landed during the hold");
  Assert.ok(!(await settledYet(answer)), "none answers the request");
  Assert.equal(pendingRequests().length, 1, "and the request stays");

  await TestUtils.waitForCondition(() => !allow.disabled, "Allow enables");
  Assert.ok(!allow.held, "and is no longer held");
  allow.disabled = true;
  await allow.updateComplete;
  pressEveryWay(allow);
  Assert.ok(
    !(await settledYet(answer)),
    "nothing answers it while it is disabled either"
  );
  allow.disabled = false;
  await allow.updateComplete;

  let clicks = 0;
  allow.addEventListener("click", () => clicks++);
  await clickOn(allow, "the allow");
  Assert.equal(await within(answer, 10_000, "the answer"), "allow");
  Assert.equal(clicks, 1, "one press grants once");
});

/** No press pairs an agent while Pair is held, and Deny is never held. */
add_task(async function nothing_pairs_while_pair_is_held() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1500]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const answer = askToPair("Test Agent");
  const line = await agentPairingLine(window);
  const allow = line.querySelector('[data-choice="allow"]');
  Assert.ok(allow.disabled, "Pair starts disabled");
  Assert.ok(
    !line.querySelector('[data-choice="deny"]').disabled,
    "Deny does not"
  );
  await TestUtils.waitForCondition(() => allow.held, "Pair is held");
  pressEveryWay(allow);
  Assert.ok(!(await settledYet(answer)), "nothing pairs while it is held");
  await TestUtils.waitForCondition(() => !allow.disabled, "Pair enables");
  await clickOn(allow, "Pair");
  Assert.deepEqual(
    await within(answer, 10_000, "the pairing request's answer"),
    { action: "allow", isolated: false },
    "then a press pairs"
  );
});
