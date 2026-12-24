/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */

/**
 * What the address bar's rows teach and how a screen reader hears them
 * (launcher spec §7, §8): an open tab of another workspace shows that
 * workspace as a chip and is named with it, an agent's tab with the agent's
 * workspace, the selected row says what Enter does, the line under the list
 * says what its modifiers do, and each section is a group named by its
 * heading.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);

add_setup(failOnConsoleErrors);

add_setup(async function () {
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await PlacesUtils.history.clear();
  });
});

/**
 * A served page titled `title`.
 *
 * @param {string} title
 * @returns {string}
 */
function titled(title) {
  return `${ROOT}sval_switcher_page.sjs?%3Ctitle%3E${percentEncoded(title)}%3C/title%3E`;
}

/**
 * Work and Home, this window on Work, Home green with 🏠, and a tab
 * "Calendar" in Home and "Cartography" in Work.
 *
 * @returns {Promise<object>}
 */
async function workAndHome() {
  const fixture = await withSwitcherTabs({ names: ["Work", "Home"] });
  const [work, home] = fixture.ids.workspaces;
  const now = Date.now();
  await fixture.engine.mutate({
    kind: "setAppearance",
    id: home,
    color: "green",
    emoji: "🏠",
  });
  const calendar = await fixture.engine.mutate({
    kind: "addTab",
    parent: home,
    name: "Calendar",
    url: titled("Calendar"),
    id: crypto.randomUUID(),
    now,
  });
  const cartography = await fixture.engine.mutate({
    kind: "addTab",
    parent: work,
    name: "Cartography",
    url: titled("Cartography"),
    id: crypto.randomUUID(),
    now,
  });
  await SvalPanel.refresh();
  return { ...fixture, work, home, calendar, cartography };
}

/**
 * Types `value` and answers the view's rows once the parts they show, and
 * the words of their names and headings, are in.
 *
 * @param {string} value
 * @param {Window} [win]
 * @returns {Promise<object[]>} the rows shown.
 */
async function shownRows(value, win = window) {
  await within(
    SvalLauncherTestUtils.search(win, value),
    10_000,
    "the address bar's results"
  );
  await TestUtils.waitForCondition(
    () => SvalLauncherTestUtils.shownRows(win).every(row => row.hasItsWords),
    "the rows have their words"
  );
  return SvalLauncherTestUtils.shownRows(win);
}

/**
 * The line under the list, as `keys l10n-id` items, or a note's l10n id,
 * once its words are in.
 *
 * @param {Window} [win]
 * @returns {Promise<string[]>}
 */
async function footItems(win = window) {
  await TestUtils.waitForCondition(() => {
    const foot = SvalLauncherTestUtils.foot(win);
    return foot.count && foot.hasWords;
  }, "the line's words");
  const foot = SvalLauncherTestUtils.foot(win);
  Assert.ok(foot.hiddenFromScreenReaders, "rows say it");
  return foot.items;
}

/**
 * What `sval/launcher.ftl` says for `id`.
 *
 * @param {string} id
 * @param {object} [options] `fluentText`'s.
 * @returns {string}
 */
function launcherText(id, options) {
  return fluentText("sval/launcher.ftl", id, options);
}

/**
 * A row's description of its keys: the words of each, listed as
 * `SvalLauncherRows.accessOf` lists them.
 *
 * @param {...string} ids The words' l10n ids.
 * @returns {string}
 */
function meaningsOf(...ids) {
  return new Intl.ListFormat(Services.locale.appLocalesAsBCP47, {
    type: "unit",
  }).format(ids.map(id => launcherText(id)));
}

/**
 * An open tab's row's name, as the l10n id and the title and Workspace it
 * is given.
 *
 * @param {object} row
 * @returns {{id: string, title: string, workspace: string}}
 */
function tabName(row) {
  const { id, args } = row.accessibleNameL10n;
  return { id, title: args?.title, workspace: args?.workspace };
}

/**
 * The keys a modifier of Enter shows, as the line spells them.
 *
 * @param {string} modifiers
 * @returns {string}
 */
function enterWith(modifiers) {
  const { ShortcutUtils } = ChromeUtils.importESModule(
    "resource://gre/modules/ShortcutUtils.sys.mjs"
  );
  return (
    ShortcutUtils.getModifierString(modifiers) +
    (AppConstants.platform === "macosx"
      ? "↵"
      : ShortcutUtils.getKeyString("VK_RETURN"))
  );
}

/**
 * An open tab of another workspace shows that workspace as a chip in its
 * colour with its emoji, says it in its name and keeps its address as its
 * description; the selected row says what Enter does, and the line under
 * the list follows the selection.
 */
add_task(async function an_open_tab_names_its_workspace() {
  const { calendar } = await workAndHome();
  const rows = await shownRows("cal");
  const tab = rows.find(r => r.nodeId === calendar);
  Assert.ok(tab, "Calendar is listed");
  const { chip } = tab;
  Assert.equal(chip?.name, "Home", "a chip names its workspace");
  Assert.equal(chip.emoji, "🏠", "with its emoji");
  Assert.equal(chip.color, "green", "in the workspace's colour");
  Assert.deepEqual(
    tabName(tab),
    {
      id: "launcher-result-tab-name",
      title: "Calendar",
      workspace: "Home",
    },
    "its name says its workspace"
  );
  const { address } = tab;
  Assert.equal(
    tab.description,
    new Intl.ListFormat(Services.locale.appLocalesAsBCP47, {
      type: "unit",
    }).format([
      address,
      launcherText("launcher-foot-workspace-window"),
      launcherText("launcher-foot-split-with-tab"),
    ]),
    "its address and its key's meaning are its description"
  );
  Assert.equal(
    tab.keyShortcuts,
    "Shift+Enter Alt+Enter",
    "its keys a screen reader hears"
  );

  // The row Enter takes is the search for what was typed, selected.
  const close = "Esc launcher-foot-close";
  const search = rows.find(r => r.selected);
  Assert.equal(search, rows[0], "the first row is selected");
  Assert.equal(search.kind, "search");
  await TestUtils.waitForCondition(
    () => search.hint.text.length > 1,
    "the search's hint"
  );
  Assert.equal(search.hintVerb.id, "launcher-hint-search", "Enter searches");
  Assert.deepEqual(
    await footItems(),
    [
      `${enterWith("shift")} launcher-foot-new-tab`,
      `${enterWith("accel,shift")} launcher-foot-new-peek`,
      `${enterWith("alt")} launcher-foot-split`,
      close,
    ],
    "the line offers the search's places"
  );

  // The tab follows it, and once selected says what Enter does there.
  Assert.equal(rows[1], tab, "Calendar is the next row");
  EventUtils.synthesizeKey("KEY_ArrowDown");
  Assert.ok(tab.selected, "Calendar is selected");
  const { hint } = tab;
  Assert.ok(hint.shown, "the selected row shows its hint");
  Assert.deepEqual(
    hint.verb,
    { id: "launcher-hint-switch-to", args: { workspace: "Home" } },
    "Enter switches to Home"
  );
  Assert.equal(hint.keycap, enterWith(""), "on Enter");
  for (const other of rows.filter(r => r !== tab)) {
    Assert.ok(!other.hint?.shown, "no other row shows one");
  }
  Assert.deepEqual(
    await footItems(),
    [
      `${enterWith("shift")} launcher-foot-workspace-window`,
      `${enterWith("alt")} launcher-foot-split-with-tab`,
      close,
    ],
    "the line follows the selected row: Home's window and a split with the tab"
  );
});

/** A tab of the window's own workspace shows no chip and switches to it. */
/**
 * A tab of a workspace with a custom colour is listed too, its chip in that
 * colour: the colour is an object, where a preset's is its name.
 */
add_task(async function a_tab_of_a_custom_coloured_workspace_is_listed() {
  const { engine, home, calendar } = await workAndHome();
  await engine.mutate({
    kind: "setAppearance",
    id: home,
    color: { h: 259.6, c: 0.101, l: 0.505, mode: "dark" },
    emoji: "🏠",
  });
  await SvalPanel.refresh();
  const rows = await shownRows("cal");
  const tab = rows.find(r => r.nodeId === calendar);
  Assert.ok(tab, "Calendar is listed");
  Assert.equal(
    tab.chip?.color,
    "custom",
    "its chip takes the workspace's own colour"
  );
});

add_task(async function a_tab_here_has_no_chip() {
  const { cartography } = await workAndHome();
  const rows = await shownRows("cart");
  const tab = rows.find(r => r.nodeId === cartography);
  Assert.ok(tab, "Cartography is listed");
  Assert.ok(!tab.chip, "no chip");
  Assert.deepEqual(
    tabName(tab),
    {
      id: "launcher-result-tab-name",
      title: "Cartography",
      workspace: "Work",
    },
    "its name still says its workspace"
  );
  SvalLauncherTestUtils.select(window, rows.indexOf(tab));
  await TestUtils.waitForCondition(
    () => tab.hintVerb.id === "launcher-hint-switch-tab",
    "Enter switches to the tab"
  );
});

/** An agent's tab is named with the agent's workspace, its chip the agent's. */
add_task(async function an_agents_tab_names_the_agent() {
  const { engine } = await workAndHome();
  const now = Date.now();
  const agentWs = await engine.mutate({
    kind: "addAgentWorkspace",
    name: "Test Agent",
    agentLabel: "Test Agent",
    id: crypto.randomUUID(),
    now,
  });
  leftWhenTheTaskEnds([agentWs]);
  const atlas = await engine.mutate({
    kind: "addTab",
    parent: agentWs,
    name: "Atlas",
    url: titled("Atlas"),
    id: crypto.randomUUID(),
    now,
  });
  await SvalPanel.refresh();
  try {
    const rows = await shownRows("atl");
    const tab = rows.find(r => r.nodeId === atlas);
    const name = tab.accessibleName;
    Assert.ok(
      name.includes("Atlas") && name.includes("Test Agent"),
      "its name says the agent's workspace"
    );
    const { chip } = tab;
    Assert.ok(chip.agent, "the agent's chip");
    Assert.equal(chip.text, "Test Agent");
  } finally {
    await engine.mutate({ kind: "remove", id: agentWs, now: Date.now() });
    await SvalPanel.refresh();
  }
});

/**
 * Each section is a group a screen reader enters by its heading: the first
 * row of a section is the group, named by the heading, and owns the other
 * rows of the section. Rows above the first heading are in no group.
 */
add_task(async function sections_are_groups_named_by_their_headings() {
  await workAndHome();
  const rows = await shownRows("ca");
  const headed = rows.filter(r => r.heading !== null);
  Assert.ok(headed.length, "a section shows");
  for (const row of headed) {
    Assert.equal(row.role, "group", "a group");
    Assert.equal(row.groupName, row.heading, "named by its heading");
    Assert.ok(row.headingSaidOnce, "said once");
    const at = rows.indexOf(row);
    const next = rows.findIndex((r, i) => i > at && r.heading !== null);
    const inSection = rows.slice(at + 1, next < 0 ? undefined : next);
    Assert.deepEqual(
      row.groupOwns,
      inSection.map(r => r.optionId),
      "it holds the section's other rows"
    );
  }
  // As the accessibility tree has it.
  const group = await accessibleOf(headed[0].accessibleNode);
  await TestUtils.waitForCondition(
    () => group.name === headed[0].heading,
    "the section's group, named"
  );
  Assert.equal(group.role, Ci.nsIAccessibleRole.ROLE_GROUPING, "a grouping");
  const first = rows.indexOf(headed[0]);
  for (const row of rows.slice(0, first)) {
    Assert.notEqual(row.role, "group", "the top area");
  }
});

/**
 * A command's row: the line under the list says its key runs it from
 * anywhere, or that it has none; a command that picks says it opens a list.
 */
add_task(async function a_commands_line_teaches_its_key() {
  const { keyOf, shortcutText } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
  );
  await workAndHome();
  const close = "Esc launcher-foot-close";
  const select = async (value, commandId) => {
    const rows = await shownRows(value);
    const at = rows.findIndex(r => r.commandId === commandId);
    Assert.greaterOrEqual(at, 0, `${commandId} is listed`);
    SvalLauncherTestUtils.select(window, at);
    return rows[at];
  };

  const history = await select("history", "history");
  const key = shortcutText(keyOf(document.getElementById("key_gotoHistory")));
  Assert.equal(history.commandKey.text, key, "the row shows its key");
  Assert.deepEqual(await footItems(), [
    `${key} launcher-foot-runs-anywhere`,
    close,
  ]);

  await select("copy markdown", "copy-markdown-link");
  Assert.deepEqual(await footItems(), ["launcher-foot-no-shortcut", close]);

  await select("move this tab", "move-tab");
  Assert.deepEqual(await footItems(), ["launcher-foot-opens-list", close]);
});

/**
 * The line under the list is hidden from a screen reader, so each row names
 * the keys it shows there: a page's, a history page's and a search's
 * modifiers in `aria-keyshortcuts`, and what each does in its description,
 * in the same order.
 */
add_task(async function each_row_names_its_keys() {
  const { ariaShortcut } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
  );
  await workAndHome();
  // A page in this tab, so Alt+Enter splits beside it.
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, titled("Here")),
    10_000,
    "a page's tab"
  );
  await PlacesTestUtils.addVisits([
    { uri: "https://example.net/sval-mosaic", title: "Mosaic page" },
  ]);
  const enter = modifiers => ariaShortcut({ keycode: "VK_RETURN", modifiers });
  const opens = [enter("shift"), enter("accel,shift"), enter("alt")];
  const remove = ariaShortcut({
    keycode: AppConstants.platform === "macosx" ? "VK_BACK" : "VK_DELETE",
    modifiers: "shift",
  });
  try {
    const rows = await shownRows("mosaic");
    const search = rows.find(r => r.kind === "search");
    Assert.equal(search.keyShortcuts, opens.join(" "));
    const opening = [
      "launcher-foot-new-tab",
      "launcher-foot-new-peek",
      "launcher-foot-split",
    ];
    Assert.equal(search.description, meaningsOf(...opening), "a search's keys");
    const history = rows.find(r => r.url === "https://example.net/sval-mosaic");
    Assert.equal(history.keyShortcuts, [...opens, remove].join(" "));
    Assert.equal(
      history.description,
      meaningsOf(...opening, "launcher-foot-remove"),
      "a history page's keys"
    );

    const page = (await shownRows("example.org/sval-typed"))[0];
    Assert.equal(page.kind, "url", "a page");
    Assert.equal(page.keyShortcuts, opens.join(" "));
    Assert.equal(page.description, meaningsOf(...opening), "a page's keys");
  } finally {
    BrowserTestUtils.removeTab(tab);
    await PlacesUtils.history.clear();
  }
});

/**
 * Among a command's choices Backspace and Escape both step back, so the line
 * says so, and Escape's Close shows only at the first list.
 */
add_task(async function a_choice_list_says_escape_steps_back() {
  await workAndHome();
  const rows = await shownRows("move this tab");
  const at = rows.findIndex(r => r.commandId === "move-tab");
  SvalLauncherTestUtils.select(window, at);
  EventUtils.synthesizeKey("KEY_Enter");
  await TestUtils.waitForCondition(
    () => document.getElementById("sval-launcher-chip"),
    "the choices show"
  );
  await SvalLauncherTestUtils.answered(window);
  const back = AppConstants.platform === "macosx" ? "⌫" : "Backspace";
  Assert.deepEqual(
    await footItems(),
    [`${back} Esc launcher-foot-back`],
    "Back, no Close"
  );
  EventUtils.synthesizeKey("KEY_Escape");
  await TestUtils.waitForCondition(
    () => !document.getElementById("sval-launcher-chip"),
    "Escape steps back"
  );
  await SvalLauncherTestUtils.answered(window);
  Assert.equal(
    (await footItems()).at(-1),
    "Esc launcher-foot-close",
    "Close again"
  );
});

/**
 * A tab among Split with…'s choices shows its favicon, found as the panel
 * finds its row's: here the one Firefox has cached for its address, since the
 * tab was never loaded.
 */
add_task(async function a_split_choice_shows_the_tabs_favicon() {
  const { engine, work } = await workAndHome();
  const url = "https://example.com/Atlas";
  const pageURI = Services.io.newURI(url);
  await PlacesTestUtils.addVisits(pageURI);
  await PlacesUtils.favicons.setFaviconForPage(
    pageURI,
    Services.io.newURI("https://example.com/favicon.svg"),
    Services.io.newURI(
      "data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16'/>"
    )
  );
  const atlas = await engine.mutate({
    kind: "addTab",
    parent: work,
    name: "Atlas",
    url,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  await SvalPanel.refresh();

  const rows = await shownRows("split with");
  const at = rows.findIndex(r => r.commandId === "split-with");
  SvalLauncherTestUtils.select(window, at);
  EventUtils.synthesizeKey("KEY_Enter");
  await TestUtils.waitForCondition(
    () => document.getElementById("sval-launcher-chip"),
    "the choices show"
  );
  await SvalLauncherTestUtils.answered(window);
  await TestUtils.waitForCondition(
    () =>
      SvalLauncherTestUtils.shownRows(window).find(
        row => row.choiceId === atlas
      )?.iconHasImage,
    "Atlas's row takes its cached favicon"
  );
  EventUtils.synthesizeKey("KEY_Escape");
  await TestUtils.waitForCondition(
    () => !document.getElementById("sval-launcher-chip"),
    "Escape steps back"
  );
});

add_task(async function a_command_shows_its_own_icon() {
  const { iconURL } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
  );
  await workAndHome();
  const drawn = (rows, id) => rows.find(r => r.commandId === id).iconDrawn;

  Assert.equal(
    drawn(await shownRows("split with"), "split-with"),
    `url("${iconURL("split")}")`,
    "Split With shows the split icon the header's button shows"
  );
  Assert.equal(
    drawn(await shownRows("go to workspace"), "go-to-workspace"),
    `url("${iconURL("command")}")`,
    "a command with no icon of its own shows the command icon"
  );
  await SvalLauncherTestUtils.close(window);
});
