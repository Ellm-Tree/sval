/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */
/* import-globals-from sval_agent_session_helpers.js */

/**
 * Stop on the overlay's card (agent-control spec §6): it refuses every call
 * of the agent's with `stopped_by_user` until the user presses Resume in its
 * place, ends a call already running, and leaves the workspace the agent's.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_session_helpers.js",
  this
);
const { AGENT_ACTIVITY_TOPIC, isWorkspaceStopped, stopWorkspace } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  );
const { answerDialog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentToolsInput.sys.mjs"
);
const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const agentsText = textFrom("sval/agents.ftl");

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/**
 * An agent's tab under the overlay, with its Stop put back when the task
 * ends, since Stops are kept in the profile's settings.
 *
 * @returns {Promise<object>} What `layerSetup` gives, with the card's Stop
 *   and Resume.
 */
async function stopSetup() {
  const setup = await layerSetup();
  atTaskEnd(() => stopWorkspace(setup.ws, false));
  const { card } = partsOf(setup.browser);
  return {
    ...setup,
    card,
    stop: card.querySelector(".sval-agent-stop"),
    resume: card.querySelector(".sval-agent-resume"),
  };
}

const isStopped = e => e.code === "stopped_by_user";

const STOP_ICON = "chrome://browser/content/sval/agent-stop.svg";

/**
 * The user, who pressed a control in the agent's window, answers there: the
 * line of the agent's question in that window, once it is in front.
 *
 * @param {Element} browser The agent's tab's browser.
 * @returns {Promise<Element>}
 */
async function answeringIn(browser) {
  const win = browser.ownerGlobal;
  await within(SimpleTest.promiseFocus(win), 10_000, "the agent's window");
  return alertIn(win);
}

/**
 * Stop refuses the agent's calls, on every tab of its workspace, and Resume
 * takes its place on the card until pressed. The overlay stays up, and the
 * workspace stays the agent's.
 */
add_task(async function stop_refuses_the_agent_until_resume() {
  const { call, tab, win, ws, browser, card, stop, resume } = await stopSetup();
  const { overlay } = partsOf(browser);
  Assert.equal(card.dataset.stopped, "false");
  Assert.ok(!stop.hidden && resume.hidden, "Stop shows, Resume does not");
  const icon = win.getComputedStyle(stop, "::before").backgroundImage;
  Assert.ok(icon.includes(STOP_ICON), "Stop wears the stop square");
  const loaded = await fetch(STOP_ICON);
  Assert.ok(loaded.ok, "which the build carries");

  await EventUtils.synthesizeMouseAtCenter(stop, {}, win);
  Assert.ok(isWorkspaceStopped(ws), "the agent is stopped");
  Assert.equal(card.dataset.stopped, "true");
  Assert.ok(stop.hidden && !resume.hidden, "Resume takes Stop's place");
  Assert.ok(!overlay.hidden, "the overlay stays up");
  Assert.ok(
    !isUserInControl(browser.browsingContext.browserId),
    "and the workspace stays the agent's"
  );
  for (const [name, args] of [
    ["get_snapshot", { tab }],
    ["click_element", { tab, ref: "e1" }],
    ["navigate_tab", { tab, to: PAGE }],
    ["open_tab", { url: PAGE }],
    ["close_tab", { tab }],
  ]) {
    await Assert.rejects(
      call(name, args),
      isStopped,
      `${name} fails with stopped_by_user`
    );
  }

  await EventUtils.synthesizeMouseAtCenter(resume, {}, win);
  Assert.ok(!isWorkspaceStopped(ws), "Resume lets the agent go on");
  Assert.equal(card.dataset.stopped, "false");
  Assert.ok(!stop.hidden && resume.hidden, "and Stop is back");
  Assert.ok(
    (await call("get_snapshot", { tab })).snapshot,
    "the agent's calls work again"
  );
});

/**
 * Tab reaches Stop from the card, after Take control, and Enter or Space on
 * it presses it. The keyboard follows the press to Resume, and back.
 */
add_task(async function stop_is_reached_and_pressed_from_the_keyboard() {
  const { win, ws, card, stop, resume } = await stopSetup();
  card.focus();
  EventUtils.synthesizeKey("KEY_Tab", {}, win);
  Assert.equal(
    win.document.activeElement,
    card.querySelector(".sval-agent-take"),
    "Tab reaches Take control"
  );
  EventUtils.synthesizeKey("KEY_Tab", {}, win);
  Assert.equal(win.document.activeElement, stop, "then Stop");
  Assert.ok(stop.getAttribute("aria-label"), "Stop has a name of its own");

  EventUtils.synthesizeKey("KEY_Enter", {}, win);
  Assert.ok(isWorkspaceStopped(ws), "Enter presses Stop");
  Assert.equal(win.document.activeElement, resume, "the keyboard is on Resume");

  EventUtils.synthesizeKey(" ", {}, win);
  Assert.ok(!isWorkspaceStopped(ws), "Space presses Resume");
  Assert.equal(win.document.activeElement, stop, "and back on Stop");
});

/**
 * A load of the agent's that waits on a site alert when the user presses
 * Stop is cancelled: allowing the site afterwards does not move the tab.
 */
add_task(async function stop_cancels_a_load_waiting_on_the_user() {
  const { call, tab, browser, stop } = await stopSetup();
  const pending = call("navigate_tab", { tab, to: ORG_PAGE });
  pending.catch(() => {});
  await alertIn();
  stop.click();
  await choose(await answeringIn(browser), "allow");
  await Assert.rejects(
    pending,
    isStopped,
    "the navigation answers stopped_by_user"
  );
  await settle(browser);
  Assert.equal(browser.currentURI.spec, INPUT, "and the tab did not move");
});

/**
 * Through the agent's session, Stop answers the call it is running, and
 * every call after it, list_tabs included, until Resume.
 */
add_task(async function the_session_refuses_every_call_until_resume() {
  const { call, tab, browser, stop, resume } = await stopSetup();
  const running = call("wait_for_text", {
    tab,
    text: "Never on this page",
    timeout_ms: 30_000,
  });
  running.catch(() => {});
  await settle(browser);
  stop.click();
  await Assert.rejects(running, isStopped, "the running call is stopped");
  await Assert.rejects(
    call("list_tabs", {}),
    isStopped,
    "list_tabs is refused"
  );
  resume.click();
  Assert.ok(
    (await call("list_tabs", {})).tabs.some(t => t.tab === tab),
    "resumed, list_tabs lists the agent's tab"
  );
});

/**
 * Stop is the user's on a workspace whoever reaches it: a session that
 * connects again naming the stopped workspace is refused whatever it calls
 * first, before any call takes the workspace back or leaves it for another.
 */
add_task(async function stop_holds_a_session_that_connects_again() {
  const { client, ws, stop } = await stopSetup();
  await clickOn(stop, "Stop");
  Assert.ok(isWorkspaceStopped(ws), "the agent is stopped");
  client.close();
  const back = await reconnectAgent(credentialsOf(client), { workspace: ws });
  Assert.deepEqual(back.answer, { ctl: { ready: "paired" } });
  for (const [name, args] of [
    ["set_task", { task: "Elsewhere" }],
    ["use_workspace", { workspace: SvalWindowWorkspace.of(window).id }],
    ["list_tabs", {}],
  ]) {
    const result = await back.call(name, args);
    Assert.equal(
      result.isError && JSON.parse(result.content[0].text).error,
      "stopped_by_user",
      `${name} is stopped`
    );
  }
});

/**
 * A call Stop answered answers no dialog once the user has pressed Resume.
 * The call waits out a site tool that has answered while its page still
 * reads (`SvalAgentWrites`' `settledGuard`), which Stop does not end, so it
 * goes on after the Resume. The dialog stays up for the agent's next call.
 */
add_task(async function a_stopped_call_answers_no_dialog_after_resume() {
  await SpecialPowers.pushPrefEnv({
    set: [[SvalAgents.PAGE_TOOLS_PREF, true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const { call, store, agent, tab, browser, stop, resume } = await stopSetup();
  await store.setPageTools(agent.agentId, "on");
  await store.setPageToolSite(agent.agentId, "example.com", "allow");
  await call("navigate_tab", { tab, to: ROOT + "sval_agent_tools.html" });
  const slow = ROOT + "sval_agent_slow.sjs";
  const key = crypto.randomUUID();
  atTaskEnd(() => fetch(`${slow}?release=${key}`));
  // The tool asks, and once told to go on it starts a read the test holds,
  // answers, and asks again.
  await SpecialPowers.spawn(browser, [`${slow}?hold=${key}`], read => {
    const script = content.document.createElement("script");
    script.textContent = `navigator.modelContext.registerTool({
      name: "asks_twice",
      description: "Asks, and asks again once it has answered.",
      annotations: { readOnlyHint: true },
      execute: async () => {
        const told = new Promise(resolve =>
          addEventListener("message", e => e.data === "again" && resolve())
        );
        confirm("First?");
        await told;
        fetch(${JSON.stringify(read)}).catch(() => {});
        setTimeout(() => {
          document.body.dataset.answer = String(confirm("Second?"));
        });
        return {};
      },
    });`;
    content.document.body.append(script);
  });
  const called = await call("call_page_tool", {
    tab,
    name: "asks_twice",
    input: {},
  });
  Assert.ok(called.dialog_open, "the tool waits on its first dialog");
  await call("answer_dialog", { tab, accept: true });
  await SpecialPowers.spawn(browser, [], () =>
    content.postMessage("again", "*")
  );
  await TestUtils.waitForCondition(
    () => SvalAgents.dialogs.openDialog(browser)?.message === "Second?",
    "the page asks again once its tool has answered"
  );

  // The call has found its tab once the window is told what it does there,
  // and from there it meets the tool's guard before anything else.
  const found = TestUtils.topicObserved(
    AGENT_ACTIVITY_TOPIC,
    (subject, data) =>
      subject === browser && data.startsWith(agentsText(answerDialog.activity))
  );
  const answering = call("answer_dialog", { tab, accept: false });
  answering.catch(() => {});
  await within(found, 10_000, "the call finding its tab");
  stop.click();
  await Assert.rejects(answering, isStopped, "Stop answers the waiting call");
  resume.click();
  await fetch(`${slow}?release=${key}`);

  await call("answer_dialog", { tab, accept: true });
  let answer;
  await TestUtils.waitForCondition(async () => {
    answer = await SpecialPowers.spawn(
      browser,
      [],
      () => content.document.body.dataset.answer
    );
    return answer !== undefined;
  }, "the page has its answer");
  Assert.equal(answer, "true", "the agent's next call answered the dialog");
});
