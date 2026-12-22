/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * `evaluate_script` and `get_css_styles` (agent developer tools spec §5,
 * §6): a script runs in the page's own global once the user allows
 * developer tools on the site, its writes meet the write gate, and an
 * element's styles are read with no question asked.
 */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);

const SCRIPT_PAGE = ROOT + "sval_agent_script.html";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/**
 * An agent's tab on the script page, with `changes` as example.com's Make
 * changes.
 *
 * @param {object} [options]
 * @param {"ask"|"allow"|"deny"} [options.changes] The site's Make changes.
 * @param {boolean} [options.devtools] Whether the user has already allowed
 *   developer tools on example.com.
 * @returns {Promise<object>}
 */
async function scriptSetup({ changes = "allow", devtools = true } = {}) {
  const setup = await agentSetup({
    sites: { "example.com": "allow" },
    changes: changes === "ask" ? {} : { "example.com": changes },
  });
  if (devtools) {
    await setup.store.setFilePermission(
      setup.agent.agentId,
      "devtools",
      "example.com",
      "allow"
    );
  }
  const { tab } = await setup.call("open_tab", { url: SCRIPT_PAGE });
  const { browser } = await setup.tabs.tabIn(setup.agent, tab);
  const run = expression => setup.call("evaluate_script", { tab, expression });
  return { ...setup, tab, browser, run };
}

add_task(async function a_denied_site_runs_no_script() {
  const { call, alerts, tab, browser, store, agent } = await scriptSetup({
    devtools: false,
  });
  const asking = call("evaluate_script", {
    tab,
    expression: "window.ran = true",
  });
  const doc = await alertIn();
  Assert.equal(doc.dataset.kind, "devtools", "it asks about developer tools");
  await choose(doc, "deny");
  await Assert.rejects(
    asking,
    e => e.code === "devtools_denied",
    "a denied site answers devtools_denied"
  );
  Assert.equal(store.policyOf(agent.agentId).devtools["example.com"], "deny");
  Assert.ok(
    !(await SpecialPowers.spawn(
      browser,
      [],
      () => "ran" in content.wrappedJSObject
    )),
    "and the script never ran"
  );
  Assert.equal(alerts.opened, 1);
});

/**
 * The script runs in the page the user was asked about, or not at all: a
 * tab that moved to another page while the user decided runs nothing.
 */
add_task(async function a_tab_that_moved_on_meanwhile_runs_no_script() {
  const { call, tab, browser, store, agent } = await scriptSetup({
    devtools: false,
  });
  await store.setSiteOpen(agent.agentId, "example.org", "allow");
  const asking = call("evaluate_script", {
    tab,
    expression: "window.ran = true",
  });
  const doc = await alertIn();
  const elsewhere = SCRIPT_PAGE.replace("://example.com/", "://example.org/");
  const loaded = BrowserTestUtils.browserLoaded(browser, false, elsewhere);
  loadPastLayer(browser, elsewhere);
  await within(loaded, 10_000, "the tab's load");
  await choose(doc, "allow");
  await Assert.rejects(
    asking,
    e => e.code === "page_changed" && e.message.includes("evaluate_script"),
    "the call stops with page_changed, naming its tool"
  );
  Assert.ok(
    !(await SpecialPowers.spawn(
      browser,
      [],
      () => "ran" in content.wrappedJSObject
    )),
    "and the script never ran"
  );
});

add_task(async function a_script_answers_its_value() {
  const { run } = await scriptSetup();
  const number = await run("1 + 2");
  Assert.equal(number.type, "number");
  Assert.equal(number.value, 3);
  Assert.equal(number.writes, "none", "a script that sends nothing");

  Assert.deepEqual(
    (await run('({a: 1, b: [1, "x"], c: null})')).value,
    { a: 1, b: [1, "x"], c: null },
    "an object keeps its shape"
  );
  Assert.equal((await run('"a" + "b"')).value, "ab", "a string");
  Assert.equal((await run("undefined")).type, "undefined");

  Assert.equal(
    (await run("pageGreeting")).value,
    "hello from the page",
    "the page's own globals are there"
  );
  Assert.deepEqual((await run("pageData")).value, {
    items: [1, 2, 3],
    nested: { flag: true },
  });
  Assert.deepEqual(
    (await run("const o = {}; o.self = o; o")).value,
    { self: "[cycle]" },
    "an object inside itself is described"
  );
  Assert.equal(
    (await run("(function named() {})")).value,
    "function named",
    "a function is described"
  );
});

add_task(async function a_promise_is_awaited() {
  const { run } = await scriptSetup();
  const later = await run(
    'new Promise(resolve => setTimeout(() => resolve("later"), 50))'
  );
  Assert.equal(later.type, "string");
  Assert.equal(later.value, "later", "the promise's value");
});

add_task(async function a_node_is_described_with_its_ref() {
  const { call, tab, run } = await scriptSetup();
  const { snapshot } = await call("get_snapshot", { tab });
  const ref = snapshot.match(/button "Go" \[(e\d+)\]/)[1];
  const node = await run('document.getElementById("go")');
  Assert.equal(node.value, `<button id="go"> [${ref}]`);
});

add_task(async function an_exception_comes_back() {
  const { run } = await scriptSetup();
  const thrown = await run('throw new TypeError("boom")');
  Assert.equal(thrown.exception.message, "TypeError: boom");
  Assert.ok(
    thrown.exception.stack.includes("debugger eval code"),
    "its stack names the script"
  );
  Assert.ok(
    !/chrome:|resource:|moz-src:/.test(thrown.exception.stack),
    "and none of Sval's own frames"
  );
  Assert.ok(!("value" in thrown));

  const rejected = await run('Promise.reject(new Error("no"))');
  Assert.equal(rejected.exception.message, "Error: no", "a rejection");

  const syntax = await run(")(");
  Assert.ok(
    syntax.exception.message.startsWith("SyntaxError"),
    "a syntax error"
  );
});

const POST = 'fetch("/sval-fetch", {method: "POST", body: "x"})';

add_task(async function denied_changes_refuse_a_scripts_write() {
  const { run, alerts } = await scriptSetup({ changes: "deny" });
  const seen = requestsTo("/sval-fetch");
  const result = await run(`${POST}.then(() => "sent", e => e.name)`);
  Assert.equal(result.writes, "changes_denied");
  Assert.equal(result.value, "TypeError", "the script sees its fetch fail");
  await stopped(seen);
  Assert.deepEqual(seen.stopped, [Cr.NS_ERROR_ABORT]);
  Assert.equal(alerts.opened, 0, "no alert");
});

add_task(async function asking_about_changes_holds_a_scripts_write() {
  const { run } = await scriptSetup({ changes: "ask" });
  const seen = requestsTo("/sval-fetch");
  const running = run(`${POST}.then(r => r.status)`);
  const doc = await alertIn();
  Assert.equal(doc.dataset.kind, "writes", "the write alert is raised");
  Assert.deepEqual(seen.stopped, [], "the write waits for the user");
  await choose(doc, "deny");
  const result = await running;
  Assert.equal(result.writes, "denied");
  Assert.ok(result.unfinished, "the script waited on its held write");
  await stopped(seen);
  Assert.deepEqual(seen.stopped, [Cr.NS_ERROR_ABORT]);
});

add_task(async function styles_name_each_rule_and_the_computed_value() {
  const { call, tab, alerts } = await scriptSetup({ devtools: false });
  const { snapshot } = await call("get_snapshot", { tab });
  const ref = snapshot.match(/heading "Styled text" \[(e\d+)\]/)[1];
  const styles = await call("get_css_styles", { tab, ref });
  const sheet = ROOT + "sval_agent_script.css";
  Assert.deepEqual(
    styles.rules.map(r => [r.source, r.selector ?? null]),
    [
      [sheet, "h2"],
      [sheet, ".box, #target"],
      ["inline", "#target"],
      ["style attribute", null],
    ],
    "the page's rules, most specific last, the style attribute after them"
  );
  const color = styles.rules[1];
  Assert.equal(color.matched_selector, "#target", "the selector that matched");
  Assert.equal(color.line, 8, "the rule's line in its stylesheet");
  Assert.greater(color.column, 0, "and its column");
  Assert.deepEqual(color.declarations, [
    { property: "color", value: "rgb(0, 128, 0)" },
  ]);
  Assert.deepEqual(styles.rules[3].declarations, [
    { property: "color", value: "rgb(255, 0, 0)" },
  ]);
  Assert.equal(styles.computed.color, "rgb(255, 0, 0)", "the computed value");
  Assert.equal(styles.computed["margin-top"], "3px");

  const named = await call("get_css_styles", {
    tab,
    ref,
    properties: ["display"],
  });
  Assert.deepEqual(named.computed, { display: "block" }, "named properties");
  Assert.equal(alerts.opened, 0, "reading styles asks nothing");
});
