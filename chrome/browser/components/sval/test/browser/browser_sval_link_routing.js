/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Link Docking (link routing spec §6, §7): rules made in Settings › Links
 * dock a link from another app in a workspace, the first match winning. The
 * link opens in a Peek signed in as that workspace, whose open button offers
 * it first, or, with the Peek off or a rule that skips it, as a tab in
 * it. A link no rule docks
 * opens in an ordinary Peek. Every link arrives as a command line holding
 * `-url`, which these tests run through the registered command-line
 * handlers in their category's order, as `nsCommandLine::Run` does.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);
const {
  RULES_PREF,
  SYNC_RULES,
  rules: savedRules,
  setRules,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLinkRules.sys.mjs"
);
const { SvalWorkspaceJar } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceJar.sys.mjs"
);

const ROUTED = "https://example.com/browser/?routed";

/**
 * A second workspace, shown in no window, gone when the task ends with the
 * window back on the workspace it showed.
 *
 * @param {string} name
 * @param {object} [options]
 * @param {boolean} [options.isolated]
 * @returns {Promise<string>} its id.
 */
async function workspace(name, { isolated = false } = {}) {
  const home = SvalWindowWorkspace.of(window).id;
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name,
    isolated,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    if (SvalWindowWorkspace.of(window).id !== home) {
      await SvalWindowWorkspace.of(window).switchTo(home);
      await within(
        SvalPanel.observer.settled(),
        10_000,
        "SvalPanel.observer settling"
      );
      // A workspace with no tab of its own opens a blank one when the window
      // switches back to it.
      expectOpened(...gBrowser.tabs);
    }
    await removeWorkspace(id);
    await SvalPanel.refresh();
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * @returns {Promise<string>} the id of a workspace the user made and then
 *   deleted.
 */
async function deletedWorkspace() {
  const id = await SvalPanel.engine.mutate({
    kind: "addWorkspace",
    name: "Gone",
    isolated: false,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await removeWorkspace(id);
  await SvalPanel.refresh();
  return id;
}

/**
 * The user's rules, as Settings › Links saves them, cleared when the task
 * ends.
 *
 * @param {object[]} rules
 */
function rulesAre(rules) {
  setRules(rules);
  atTaskEnd(() => Services.prefs.clearUserPref(RULES_PREF));
}

/**
 * A link from another app, and the Peek it opened, its open button drawn.
 *
 * @returns {Promise<Window>}
 */
async function peekOpened() {
  const opened = BrowserTestUtils.waitForNewWindow({ url: ROUTED });
  runCommandLine(["-url", ROUTED]);
  const win = await within(opened, 20_000, "the Peek");
  Assert.ok(SvalPeek.isPeek(win), "it opened a Peek");
  await TestUtils.waitForCondition(
    () => !win.document.getElementById("sval-peek-open").hidden,
    "its open button names a workspace"
  );
  return win;
}

/**
 * @param {Window} win A Peek.
 * @returns {string} the workspace its open button opens the page in.
 */
function offered(win) {
  return win.document.getElementById("sval-peek-open-main").dataset.workspace;
}

/**
 * A link from another app, and the Peek a rule docked it in.
 *
 * @param {string} workspaceId The rule's workspace.
 * @returns {Promise<Window>}
 */
async function dockedPeek(workspaceId) {
  const home = SvalWindowWorkspace.of(window).id;
  const tabs = gBrowser.tabs.length;
  const win = await peekOpened();
  Assert.equal(offered(win), workspaceId, "it offers the rule's workspace");
  Assert.equal(SvalWindowWorkspace.of(window).id, home, "nothing switched");
  Assert.equal(gBrowser.tabs.length, tabs, "the window gains no tab");
  return win;
}

/**
 * A link from another app, docked in a Peek, and the tab its open button
 * opened in the rule's workspace, loaded.
 *
 * @param {string} workspaceId The rule's workspace.
 * @returns {Promise<Element>} the tab.
 */
async function routedTo(workspaceId) {
  const win = await dockedPeek(workspaceId);
  const closed = BrowserTestUtils.domWindowClosed(win);
  win.document.getElementById("sval-peek-open-main").click();
  await within(closed, 10_000, "the Peek closing");
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(window).id === workspaceId &&
      gBrowser.selectedTab.linkedBrowser.currentURI.spec === ROUTED,
    "the page opens as a tab in the rule's workspace"
  );
  return expectOpened(gBrowser.selectedTab);
}

/**
 * A link from another app, opened as a tab in a rule's workspace with no
 * Peek.
 *
 * @param {string} workspaceId The rule's workspace.
 * @returns {Promise<Element>} the tab.
 */
async function openedAsTab(workspaceId) {
  runCommandLine(["-url", ROUTED]);
  await TestUtils.waitForCondition(
    () =>
      SvalWindowWorkspace.of(window).id === workspaceId &&
      gBrowser.selectedTab.linkedBrowser.currentURI.spec === ROUTED,
    "the link opens as a tab in the rule's workspace"
  );
  const tab = expectOpened(gBrowser.selectedTab);
  Assert.equal(SvalPeek.windows().length, 0, "no Peek opened");
  return tab;
}

/**
 * A link from another app, and the ordinary Peek it opened, which offers
 * the window's workspace.
 *
 * @returns {Promise<void>}
 */
async function peekFor() {
  const win = await peekOpened();
  Assert.equal(
    offered(win),
    SvalWindowWorkspace.of(window).id,
    "it offers the window's workspace"
  );
  Assert.equal(
    win.gBrowser.selectedTab.userContextId,
    0,
    "its page is in the shared jar"
  );
  await within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing");
}

/**
 * Settings › Links, with its rules drawn.
 *
 * @returns {Promise<object>} as `openSettings` gives it.
 */
function openLinks() {
  return openPane(
    "links",
    ({ byId }) => byId("sval-link-rules-body")?.isConnected,
    "the Links pane"
  );
}

/**
 * @param {object} ui
 * @returns {Element[]} the rules' rows, in order.
 */
function ruleRows(ui) {
  return [
    ...ui.byId("sval-link-rules-body").querySelectorAll(".sval-links-rule"),
  ];
}

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

add_task(
  async function a_rule_made_in_settings_sends_a_link_to_its_workspace() {
    const work = await workspace("Work");
    atTaskEnd(() => Services.prefs.clearUserPref(RULES_PREF));
    const ui = await openLinks();
    const { page, byId } = ui;
    Assert.ok(
      byId("sval-link-rules-body").querySelector(".sval-empty"),
      "there are no rules at first"
    );

    byId("sval-link-rules-add").click();
    const form = byId("sval-link-rules-body").querySelector(
      '[data-form="adding"]'
    );
    const input = form.querySelector(".sval-add-input");
    input.focus();
    EventUtils.sendString("https://www.example.com/some/page", page);
    const select = form.querySelector(
      '[data-sval-key="adding-rule-workspace"]'
    );
    select.value = work;
    select.dispatchEvent(new page.Event("change"));
    const preview = form.querySelector("#sval-adding-rule-preview");
    Assert.ok(
      !form.querySelector('[data-sval-key="adding-rule-add"]').disabled,
      "the rule can be saved"
    );
    Assert.ok(
      preview.textContent.includes("example.com") &&
        preview.textContent.includes("Work"),
      "the preview says what the rule will do"
    );
    input.focus();
    EventUtils.synthesizeKey("KEY_Enter", {}, page);

    const [row] = ruleRows(ui);
    Assert.ok(row, "the rule is listed");
    Assert.equal(
      row.querySelector(".sval-agent-site").textContent,
      "example.com"
    );
    Assert.equal(
      row.querySelector(".sval-links-workspace").dataset.workspace,
      work,
      "in its workspace"
    );
    const status = byId("sval-link-rules-status");
    Assert.deepEqual(
      [status.textContent.match(/\d+/g), !!status.querySelector("sval-button")],
      [["1"], false],
      "the status line says rule 1 was added"
    );

    const tab = await routedTo(work);
    Assert.equal(tab.documentGlobal, window, "in the frontmost window");
  }
);

add_task(async function a_routed_link_joins_no_group() {
  const { workspace: home } = await viewingAGroupedTab();
  rulesAre([{ kind: "site", value: "example.com", workspace: home }]);
  const tab = await routedTo(home);
  atTaskEnd(async () => {
    BrowserTestUtils.removeTab(tab);
    await within(
      SvalPanel.observer.settled(),
      10_000,
      "SvalPanel.observer settling"
    );
  });
  Assert.deepEqual(
    await filedAt(tab),
    { parent: home, last: true },
    "it ends the workspace's own list, in no group"
  );
});

add_task(async function a_docked_link_moves_into_its_workspace_as_it_is() {
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
  const win = await dockedPeek(work);
  Assert.equal(
    win.gBrowser.selectedTab.userContextId,
    0,
    "an ordinary workspace's page is in the shared jar"
  );
  await SpecialPowers.spawn(win.gBrowser.selectedBrowser, [], () => {
    content.wrappedJSObject.svalMark = "kept";
  });
  const closed = BrowserTestUtils.domWindowClosed(win);
  win.document.getElementById("sval-peek-open-main").click();
  await within(closed, 10_000, "the Peek closing");
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(window).id === work,
    "the window switches to the rule's workspace"
  );
  const tab = expectOpened(gBrowser.selectedTab);
  Assert.equal(
    await SpecialPowers.spawn(
      tab.linkedBrowser,
      [],
      () => content.wrappedJSObject.svalMark
    ),
    "kept",
    "the page moved in with no reload"
  );
});

add_task(
  async function a_link_docked_in_an_isolated_workspace_signs_in_as_it() {
    const work = await workspace("Work", { isolated: true });
    rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
    const win = await dockedPeek(work);
    const jar = SvalWorkspaceJar.userContextIdFor(SvalPanel.nodes, work);
    Assert.greater(jar, 0, "the workspace has a jar of its own");
    Assert.equal(
      win.gBrowser.selectedTab.userContextId,
      jar,
      "the Peek's page is in it"
    );
    await SpecialPowers.spawn(win.gBrowser.selectedBrowser, [], () => {
      content.wrappedJSObject.svalMark = "kept";
    });
    const closed = BrowserTestUtils.domWindowClosed(win);
    win.document.getElementById("sval-peek-open-main").click();
    // A Peek that asks before a reload stays open until it is answered.
    await within(closed, 10_000, "the Peek closing, with no question first");
    await TestUtils.waitForCondition(
      () => SvalWindowWorkspace.of(window).id === work,
      "the window switches to the rule's workspace"
    );
    const tab = expectOpened(gBrowser.selectedTab);
    Assert.equal(tab.userContextId, jar, "the tab is in the workspace's jar");
    Assert.equal(
      await SpecialPowers.spawn(
        tab.linkedBrowser,
        [],
        () => content.wrappedJSObject.svalMark
      ),
      "kept",
      "the page moved in with no reload"
    );
  }
);

add_task(async function a_new_peek_from_a_docked_peek_stays_docked() {
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
  const win = await dockedPeek(work);
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the Peek closing")
  );
  const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
  // What a `target=_blank` link and a Ctrl/Cmd-click both do.
  win.openTrustedLinkIn("https://example.org/browser/?other", "tab");
  const other = await within(opened, 20_000, "another Peek");
  atTaskEnd(() =>
    within(
      BrowserTestUtils.closeWindow(other),
      10_000,
      "the other Peek closing"
    )
  );
  Assert.ok(SvalPeek.isPeek(other), "a Peek");
  await TestUtils.waitForCondition(
    () => offered(other) === work,
    "it offers the same workspace"
  );
});

add_task(async function with_the_peek_off_a_docked_link_opens_as_a_tab() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.peek.enabled", false]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
  await openedAsTab(work);
});

add_task(async function with_no_rule_matching_a_link_opens_a_peek() {
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.org", workspace: work }]);
  await peekFor();
  Assert.notEqual(SvalWindowWorkspace.of(window).id, work, "nothing switched");
});

add_task(async function a_rule_whose_workspace_was_deleted_falls_through() {
  const work = await workspace("Work");
  const gone = await deletedWorkspace();
  rulesAre([
    { kind: "site", value: "example.com", workspace: gone },
    { kind: "contains", value: "?routed", workspace: work },
  ]);

  const ui = await openLinks();
  const [first] = ruleRows(ui);
  Assert.ok(
    first.querySelector(".sval-links-workspace.sval-links-none"),
    "the rule shows that its workspace is gone"
  );

  await routedTo(work);
});

add_task(async function with_every_rule_on_a_deleted_workspace_a_peek() {
  const gone = await deletedWorkspace();
  rulesAre([{ kind: "site", value: "example.com", workspace: gone }]);
  await peekFor();
});

add_task(async function reordering_changes_which_rule_wins() {
  const home = SvalWindowWorkspace.of(window).id;
  const work = await workspace("Work");
  rulesAre([
    { kind: "contains", value: "example", workspace: home },
    { kind: "site", value: "example.com", workspace: work },
  ]);

  const ui = await openLinks();
  const [, second] = ruleRows(ui);
  const mark = second.querySelector(".sval-links-mark")?.textContent;
  Assert.ok(
    mark?.match(/\d+/g)?.join() === "1" && mark.includes('"example"'),
    "the rule the first always beats is marked, naming rule 1"
  );

  second.querySelector(".sval-links-grip").focus();
  EventUtils.synthesizeKey("KEY_ArrowUp", {}, ui.page);
  const [first, next] = ruleRows(ui);
  Assert.equal(
    first.querySelector(".sval-agent-site").textContent,
    "example.com",
    "the site rule moved up"
  );
  Assert.ok(
    !ui.page.document.querySelector(".sval-links-mark"),
    "and neither rule is marked"
  );
  Assert.ok(next, "both rules are kept");
  Assert.equal(
    ui.page.document.activeElement,
    first.querySelector(".sval-links-grip"),
    "the moved rule's grip keeps the focus"
  );

  await routedTo(work);
});

add_task(async function deleting_a_rule_can_be_undone() {
  const work = await workspace("Work");
  rulesAre([
    { kind: "site", value: "example.com", workspace: work },
    { kind: "site", value: "example.org", workspace: work },
  ]);

  const ui = await openLinks();
  ruleRows(ui)[0]
    .querySelector('[data-sval-key="remove:site:example.com"]')
    .click();
  Assert.deepEqual(
    ruleRows(ui).map(row => row.querySelector(".sval-agent-site").textContent),
    ["example.org"],
    "the rule is gone at once"
  );
  const status = ui.byId("sval-link-rules-status");
  Assert.stringContains(
    status.querySelector("span").textContent,
    "example.com",
    "the status line names the deleted rule"
  );
  Assert.ok(status.querySelector("sval-button"), "and offers Undo");
  await peekFor();

  status.querySelector("sval-button").click();
  Assert.deepEqual(
    ruleRows(ui).map(row => row.querySelector(".sval-agent-site").textContent),
    ["example.com", "example.org"],
    "Undo puts it back in its place"
  );
  await routedTo(work);
});

add_task(async function editing_a_rule_changes_where_its_links_open() {
  const home = SvalWindowWorkspace.of(window).id;
  const work = await workspace("Work");
  rulesAre([
    { kind: "site", value: "example.org", workspace: home },
    { kind: "site", value: "example.com", workspace: home },
  ]);

  const ui = await openLinks();
  ruleRows(ui)[1]
    .querySelector('[data-sval-key="edit:site:example.com"]')
    .click();
  // A sync moves the rule being edited while its form is open.
  setRules([
    { kind: "site", value: "example.com", workspace: home },
    { kind: "site", value: "example.org", workspace: home },
  ]);
  const form = ui
    .byId("sval-link-rules-body")
    .querySelector('[data-form="editing"]');
  Assert.equal(
    form.querySelector(".sval-add-input").value,
    "example.com",
    "the form follows its rule"
  );
  const select = form.querySelector('[data-sval-key="editing-rule-workspace"]');
  select.value = work;
  select.dispatchEvent(new ui.page.Event("change"));
  form.querySelector('[data-sval-key="editing-rule-add"]').click();
  const rows = ruleRows(ui);
  Assert.deepEqual(
    rows.map(row => row.querySelector(".sval-agent-site").textContent),
    ["example.com", "example.org"],
    "the other rule is kept"
  );
  Assert.equal(
    rows[0].querySelector(".sval-links-workspace").dataset.workspace,
    work,
    "the edited rule opens in its new workspace"
  );
  await routedTo(work);
});

add_task(async function a_rule_that_skips_the_peek_opens_a_tab() {
  const work = await workspace("Work");
  rulesAre([
    { kind: "site", value: "example.com", workspace: work, tab: true },
  ]);
  Assert.ok(
    SYNC_RULES[RULES_PREF].accepts(Services.prefs.getStringPref(RULES_PREF)),
    "a synced rule that skips the Peek is accepted"
  );
  await openedAsTab(work);
});

/**
 * @param {Element} tab
 * @returns {?Element} the message over the tab's page.
 */
function messageOver(tab) {
  return tab.linkedBrowser.parentNode.querySelector(".sval-page-message");
}

add_task(async function a_docked_tab_says_which_workspace_a_rule_chose() {
  const work = await workspace("Work");
  rulesAre([
    { kind: "site", value: "example.com", workspace: work, tab: true },
  ]);
  const tab = await openedAsTab(work);
  await TestUtils.waitForCondition(
    () => messageOver(tab),
    "the page says Link Docking opened it"
  );
  Assert.equal(
    messageOver(tab).dataset.workspace,
    work,
    "the message is about the rule's workspace"
  );
  const settings = BrowserTestUtils.waitForNewTab(
    gBrowser,
    url => SvalSettingsTestUtils.isSettingsURL(url),
    true
  );
  messageOver(tab).querySelector(".sval-undo-button").click();
  const page = expectOpened(await within(settings, 15_000, "Settings opening"));
  const doc = page.linkedBrowser.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.getElementById("sval-link-rules-add")?.checkVisibility(),
    "Settings shows the Link Docking rules"
  );
  Assert.ok(!messageOver(tab), "the message goes once Settings opens");
});

add_task(async function a_link_no_rule_chose_opens_with_no_message() {
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.peek.enabled", false]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, ROUTED, true);
  runCommandLine(["-url", ROUTED]);
  const tab = expectOpened(await within(opened, 20_000, "the link's tab"));
  Assert.ok(!messageOver(tab), "nothing says a rule chose the workspace");
});

add_task(async function the_rule_that_applies_decides_on_the_peek() {
  const work = await workspace("Work");
  const gone = await deletedWorkspace();
  rulesAre([
    { kind: "site", value: "example.com", workspace: gone, tab: true },
    { kind: "contains", value: "?routed", workspace: work },
  ]);
  await routedTo(work);
});

add_task(async function skip_the_peek_is_set_in_a_rules_form() {
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
  const ui = await openLinks();
  ruleRows(ui)[0]
    .querySelector('[data-sval-key="edit:site:example.com"]')
    .click();
  const form = ui
    .byId("sval-link-rules-body")
    .querySelector('[data-form="editing"]');
  form.querySelector('[data-sval-key="editing-rule-tab"]').click();
  form.querySelector('[data-sval-key="editing-rule-add"]').click();
  Assert.deepEqual(
    savedRules(),
    [{ kind: "site", value: "example.com", workspace: work, tab: true }],
    "the rule skips the Peek"
  );
  Assert.ok(
    ruleRows(ui)[0].querySelector(".sval-links-tab"),
    "its row says it opens as a tab"
  );
  await openedAsTab(work);
});

add_task(async function with_the_peek_off_skip_the_peek_is_off_limits() {
  const work = await workspace("Work");
  rulesAre([{ kind: "site", value: "example.com", workspace: work }]);
  const ui = await openLinks();
  ui.byId("sval-link-rules-add").click();
  const toggle = () =>
    ui
      .byId("sval-link-rules-body")
      .querySelector('[data-sval-key="adding-rule-tab"]');
  Assert.ok(!toggle().disabled, "it can be turned on with Peeks on");
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.peek.enabled", false]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await TestUtils.waitForCondition(
    () => toggle()?.disabled,
    "it is disabled once Peeks are off"
  );
});
