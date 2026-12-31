/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * Where and how an agent's requests are shown (agent-control spec §5.6): as
 * lines in the notices popover of every window that is not private, opening
 * itself in the window the user is using, and never answered by a window
 * going away.
 */

const { ask, pendingRequests } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs"
);
const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { SvalNoticesButton, NOTICES_BUTTON_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalNoticesButton.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

const PICK = {
  question: "Pick one.",
  choices: [
    { id: "allow", label: "Allow" },
    { id: "deny", label: "Deny" },
  ],
  defaultChoice: "deny",
};

/**
 * @param {Window} win
 * @returns {Element[]} The request lines `win`'s notices popover shows.
 */
function linesIn(win) {
  const { popup } = SvalNoticesButton.popoverOf(win);
  return [...popup.querySelectorAll(".sval-request")];
}

/**
 * A request opens the notices popover by itself in the active window, with
 * the notices button badged, and leaves the focus where it was, so the user's
 * typing goes on reaching the page.
 */
add_task(async function a_request_opens_the_popover_in_the_active_window() {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const focused = Services.focus.focusedElement;
  const { popup } = SvalNoticesButton.popoverOf(window);
  const shown = BrowserTestUtils.waitForPopupEvent(popup, "shown");
  const answer = ask(window, PICK);
  await within(shown, 10_000, "the popover opening by itself");
  const button = document.getElementById(NOTICES_BUTTON_ID);
  Assert.ok(button.hasAttribute("badged"), "the notices button is badged");
  Assert.equal(linesIn(window).length, 1, "the popover shows the request");
  Assert.equal(
    Services.focus.focusedElement,
    focused,
    "the focus stays where it was"
  );
  await choose(linesIn(window)[0], "deny");
  Assert.equal(await answer, "deny");
  await TestUtils.waitForCondition(
    () => popup.state === "closed",
    "the popover closes once nothing is left"
  );
  Assert.ok(button.hidden, "and the notices button goes");
});

/**
 * Every window that is not private shows the request, and an answer in one
 * takes it out of all of them. A private window shows none.
 */
add_task(async function every_window_shows_the_request_until_answered() {
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a second window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "the window closing")
  );
  const priv = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(priv), 10_000, "the private closing")
  );
  const answer = ask(window, PICK);
  await alertIn(window);
  const there = await alertIn(other);
  Assert.ok(
    priv.document.getElementById(NOTICES_BUTTON_ID).hidden,
    "the private window shows no request"
  );
  await choose(there, "allow");
  Assert.equal(await answer, "allow", "answered in the other window");
  const { popup } = SvalNoticesButton.popoverOf(window);
  await TestUtils.waitForCondition(
    () => popup.state === "closed",
    "this window's popover closes, with nothing left in it"
  );
  Assert.ok(
    document.getElementById(NOTICES_BUTTON_ID).hidden,
    "and its notices button goes"
  );
  Assert.equal(pendingRequests().length, 0, "nothing is left to answer");
});

/**
 * Requests tied to a window that closes settle as `no_window`, each of them.
 * Nobody answered, so nothing is recorded, and asking again raises a fresh
 * request.
 */
add_task(async function alerts_in_a_window_that_closes_record_nothing() {
  const { agent, store, call, win } = await agentSetup({});
  const own = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window opening"
  );
  atTaskEnd(async () => {
    if (!own.closed) {
      await within(
        BrowserTestUtils.closeWindow(own),
        10_000,
        "the agent's own window closing"
      );
    }
  });
  const first = ask(own, PICK);
  const second = ask(own, PICK);
  await alertIn(window);
  Assert.equal(linesIn(window).length, 2, "both show, one under the other");
  await within(BrowserTestUtils.closeWindow(own), 10_000, "the window closing");
  Assert.equal(await first, "no_window", "the first");
  Assert.equal(await second, "no_window", "the second");

  const org = call("open_tab", { url: ORG_PAGE });
  await alertIn(window);
  const net = call("open_tab", { url: NET_PAGE });
  await TestUtils.waitForCondition(
    () => pendingRequests().length === 2,
    "the second site's request is raised"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing");
  for (const [site, opening] of [
    ["example.org", org],
    ["example.net", net],
  ]) {
    await Assert.rejects(
      opening,
      e => e.code === "no_window",
      `the open of ${site} says there was no window`
    );
    Assert.ok(
      !Object.hasOwn(store.policyOf(agent.agentId).sites, site),
      `nothing is recorded for ${site}`
    );
  }

  const retry = call("open_tab", { url: NET_PAGE });
  await choose(await alertIn(window), "allow");
  Assert.equal((await retry).url, NET_PAGE);
});

/**
 * A request about a page load in a popup the page opened is tied to the
 * agent's own window: the page can close its popup, and the request stays.
 */
add_task(async function a_popups_alert_asks_in_the_agents_window() {
  const { tabs, agent, gate, call } = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  const { tab } = await call("open_tab", { url: LINKS });
  const { browser } = await tabs.tabIn(agent, tab);
  const popupWin = await newWindowAfter(() =>
    BrowserTestUtils.synthesizeMouseAtCenter("#allowed-popup", {}, browser)
  );
  const popup = popupWin.gBrowser.selectedBrowser;
  await committed(popup, PAGE2);
  Assert.equal(
    SvalWindowWorkspace.of(popupWin).id,
    agent.workspaceId,
    "the popup shows the agent's workspace"
  );
  Assert.equal(gate.agentOf(popup)?.agentId, agent.agentId);
  await SpecialPowers.spawn(popup, [NET_PAGE], url => {
    content.location = url;
  });
  const doc = await alertIn(window);
  await choose(doc, "deny");
});

/**
 * A screen reader hears what the request asks the user to decide: the
 * line's description carries its detail and every item, what would be sent
 * and where.
 */
add_task(async function a_screen_reader_hears_what_the_alert_asks() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const answer = ask(window, {
    question: "Agent is about to send:",
    detail: "These go to example.com.",
    items: ["Form on example.com: name=Ada", "Upload: notes.txt"],
    choices: [
      { id: "allow", label: "Allow" },
      { id: "deny", label: "Deny" },
    ],
    defaultChoice: "deny",
  });
  const doc = await alertIn(window);
  const acc = await accessibleOf(doc);
  Assert.equal(acc.name, "Agent is about to send:", "named by its question");
  for (const part of [
    "These go to example.com.",
    "Form on example.com: name=Ada",
    "Upload: notes.txt",
  ]) {
    Assert.stringContains(acc.description, part, "the description says it");
  }
  await choose(doc, "deny");
  Assert.equal(await answer, "deny");
});

/**
 * Allow waits once, from when its line shows, whichever window is in front:
 * it enables and answers in a window behind another.
 */
add_task(async function allow_works_in_a_window_behind_another() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const first = ask(window, PICK);
  await alertIn(window);
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening in front"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "the window closing")
  );
  await within(SimpleTest.promiseFocus(other), 10_000, "the other's focus");
  // Asked with the first still open, so its line is drawn behind.
  const second = ask(other, PICK);
  await TestUtils.waitForCondition(
    () => linesIn(window).length === 2,
    "the second request joins the open popover"
  );
  const allows = linesIn(window).map(line =>
    line.querySelector('[data-choice="allow"]')
  );
  Assert.ok(
    allows[1].disabled && allows[1].held,
    "its Allow is held as its line shows"
  );
  await TestUtils.waitForCondition(
    () => allows.every(b => !b.disabled && !b.held),
    "and enables"
  );
  Assert.equal(Services.focus.activeWindow, other, "with the window behind");
  await choose(linesIn(window)[0], "allow");
  Assert.equal(await within(first, 10_000, "the answer"), "allow");
  await choose(linesIn(window)[0], "deny");
  Assert.equal(await within(second, 10_000, "the answer"), "deny");
});

/** Coming to the front leaves an enabled Allow as it is. */
add_task(async function switching_windows_does_not_hold_allow_again() {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const answer = ask(window, PICK);
  const line = await alertIn(window);
  const allow = line.querySelector('[data-choice="allow"]');
  await TestUtils.waitForCondition(() => !allow.disabled, "Allow enables");
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a window opening in front"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "the window closing")
  );
  await within(SimpleTest.promiseFocus(other), 10_000, "the other's focus");
  Assert.ok(!allow.disabled, "Allow stays enabled behind");
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  Assert.equal(linesIn(window)[0], line, "the line is not drawn again");
  Assert.ok(!allow.disabled && !allow.held, "and Allow is not held again");
  await choose(line, "allow");
  Assert.equal(await within(answer, 10_000, "the answer"), "allow");
});

/**
 * A request that arrives or is answered leaves the others as they are: each
 * Allow waits once.
 */
add_task(async function other_requests_do_not_hold_allow_again() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const allowIn = line => line.querySelector('[data-choice="allow"]');
  const first = ask(window, PICK);
  const second = ask(window, PICK);
  await alertIn(window);
  const lines = linesIn(window);
  Assert.equal(lines.length, 2, "both requests show");
  await TestUtils.waitForCondition(
    () => lines.every(line => !allowIn(line).disabled),
    "each Allow enables"
  );

  const third = ask(window, PICK);
  await TestUtils.waitForCondition(
    () => linesIn(window).length === 3,
    "a third request joins them"
  );
  Assert.ok(allowIn(linesIn(window)[2]).held, "its own Allow is held");
  Assert.ok(
    lines.every(line => !allowIn(line).disabled && !allowIn(line).held),
    "the others' are not held again"
  );

  await choose(lines[0], "allow");
  Assert.equal(await within(first, 10_000, "the answer"), "allow");
  await TestUtils.waitForCondition(
    () => linesIn(window).length === 2,
    "the answered request goes"
  );
  Assert.equal(linesIn(window)[0], lines[1], "the next line stays as it was");
  Assert.ok(
    !allowIn(lines[1]).disabled && !allowIn(lines[1]).held,
    "with its Allow enabled"
  );
  await choose(lines[1], "allow");
  Assert.equal(await within(second, 10_000, "the answer"), "allow");
  await choose(linesIn(window)[0], "deny");
  Assert.equal(await within(third, 10_000, "the answer"), "deny");
});

/** What the user picked in a line is still picked once the popover reopens. */
add_task(async function a_pick_stays_as_the_popover_closes_and_opens() {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const answer = ask(window, {
    ...PICK,
    scope: {
      value: "www.example.com",
      choices: [
        { id: "www.example.com", label: "www.example.com", sub: "Address" },
        { id: "example.com", label: "example.com", sub: "Site" },
      ],
    },
  });
  const line = await alertIn(window);
  const scope = line.querySelector(".sval-request-scope sval-choice");
  await choiceDrawn(scope);
  await clickOn(
    scope.options.find(o => o.value === "example.com"),
    "the whole site"
  );
  const { popup } = SvalNoticesButton.popoverOf(window);
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.hidePopup();
  await within(hidden, 10_000, "the popover closing");
  const reopened = await alertIn(window);
  const again = reopened.querySelector(".sval-request-scope sval-choice");
  await choiceDrawn(again);
  Assert.equal(again.value, "example.com", "the whole site is still picked");
  await choose(reopened, "allow");
  Assert.deepEqual(await within(answer, 10_000, "the answer"), {
    choice: "allow",
    option: null,
    scope: "example.com",
  });
});

/** Allow covers what its own window shows, whatever another window picked. */
add_task(async function an_answer_covers_what_its_window_shows() {
  await within(SimpleTest.promiseFocus(window), 10_000, "the window's focus");
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "another window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(other), 10_000, "the window closing")
  );
  const answer = ask(window, {
    ...PICK,
    scope: {
      value: "www.example.com",
      choices: [
        { id: "www.example.com", label: "www.example.com", sub: "Address" },
        { id: "example.com", label: "example.com", sub: "Site" },
      ],
    },
  });
  const there = await alertIn(other);
  const here = await alertIn(window);
  const scopeIn = line => line.querySelector(".sval-request-scope sval-choice");
  await choiceDrawn(scopeIn(here));
  await choiceDrawn(scopeIn(there));
  await clickOn(
    scopeIn(here).options.find(o => o.value === "example.com"),
    "the whole site"
  );
  Assert.equal(scopeIn(here).value, "example.com", "one window's pick");
  Assert.equal(scopeIn(there).value, "www.example.com", "is its own");
  await choose(there, "allow");
  Assert.deepEqual(await within(answer, 10_000, "the answer"), {
    choice: "allow",
    option: null,
    scope: "www.example.com",
  });
});

/** An alert whose only choice is its default has nothing to hold. */
add_task(async function an_alert_with_nothing_to_grant_holds_nothing() {
  await SpecialPowers.pushPrefEnv({
    set: [["security.notification_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const answer = ask(window, {
    question: "Pick one.",
    choices: [{ id: "ok", label: "OK" }],
    defaultChoice: "ok",
  });
  const doc = await alertIn(window);
  const ok = doc.querySelector('[data-choice="ok"]');
  Assert.ok(!ok.disabled && !ok.held, "OK is not held");
  await choose(doc, "ok");
  Assert.equal(await answer, "ok");
});

/**
 * A tool's own request is tied to the agent's full window too, even for a
 * tab in a popup the page opened.
 */
add_task(async function a_tools_alert_for_a_popup_asks_in_the_agents_window() {
  const { tabs, agent, call } = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  const { tab } = await call("open_tab", { url: LINKS });
  const { browser } = await tabs.tabIn(agent, tab);
  const popupWin = await newWindowAfter(() =>
    BrowserTestUtils.synthesizeMouseAtCenter("#allowed-popup", {}, browser)
  );
  const popupTab = popupWin.gBrowser.selectedTab;
  await committed(popupTab.linkedBrowser, PAGE2);
  let popupNode;
  await TestUtils.waitForCondition(async () => {
    await within(
      popupWin.SvalPanel.observer?.settled(),
      10_000,
      "popupWin.SvalPanel.observer settling"
    );
    popupNode = popupWin.SvalPanel.observer?.nodeIdFor(popupTab);
    return popupNode;
  }, "the popup's tab is filed");
  const navigating = call("navigate_tab", { tab: popupNode, to: NET_PAGE });
  const doc = await alertIn(window);
  await choose(doc, "deny");
  Assert.equal((await navigating).status, 403, "Deny shows the blocked page");
});
