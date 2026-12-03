/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */
/* import-globals-from sval_archive_helpers.js */

/**
 * The sweep over a window's live tree with Also archive tabs in groups and
 * splits off and on (archive controls spec §3): off, only a Workspace's
 * loose tabs go, and every tab in a group and every split stays; on, tabs at
 * any depth go, a split whole, while the tab on screen and a tab set to
 * Never archive stay, and a group whose tabs all went stays, empty.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_archive_helpers.js",
  this
);

const { AUTO_ARCHIVE_PREF, GROUPS_AND_SPLITS_PREF } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalArchive.sys.mjs"
  );

add_setup(forgetsItsEntries);

/**
 * `withFreshPanel`'s Workspace, with more beside its own tabs: a second
 * loose tab, a group nested in the first group with a tab of its own, a
 * split at the top level and a split in the second group. The window shows
 * the first group's first tab.
 *
 * @returns {Promise<object>} `withFreshPanel`'s result, `ids` naming the
 *   added nodes too: `spare`, `nested`, `nestedTab`, `split`, `panes`,
 *   `groupSplit` and `groupPanes`.
 */
async function sweepFixture() {
  // Firefox records the first split it shows, as its own tests clear.
  atTaskEnd(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  const extra = {
    spare: crypto.randomUUID(),
    nested: crypto.randomUUID(),
    nestedTab: crypto.randomUUID(),
    split: crypto.randomUUID(),
    panes: [crypto.randomUUID(), crypto.randomUUID()],
    groupSplit: crypto.randomUUID(),
    groupPanes: [crypto.randomUUID(), crypto.randomUUID()],
  };
  const fixture = await withFreshPanel({
    before: async ({ engine, settings, ids }) => {
      const now = Date.now();
      const tab = (parent, id, name) => ({
        kind: "addTab",
        parent,
        id,
        name,
        url: `https://example.com/${name}`,
      });
      await engine.mutate({
        kind: "batch",
        now,
        ops: [
          tab(ids.workspace, extra.spare, "Spare"),
          {
            kind: "addGroup",
            parent: ids.groupA,
            id: extra.nested,
            name: "Inner",
          },
          tab(extra.nested, extra.nestedTab, "Nested"),
          { kind: "addSplit", parent: ids.workspace, id: extra.split },
          tab(extra.split, extra.panes[0], "Left"),
          tab(extra.split, extra.panes[1], "Right"),
          { kind: "addSplit", parent: ids.groupB, id: extra.groupSplit },
          tab(extra.groupSplit, extra.groupPanes[0], "GroupLeft"),
          tab(extra.groupSplit, extra.groupPanes[1], "GroupRight"),
        ],
      });
      settings.setCollapsed(extra.nested, false);
    },
  });
  Object.assign(fixture.ids, extra);
  await viewTab(fixture.ids.tab1);
  return fixture;
}

/**
 * Sweeps a week ahead, then runs the pass that writes the tree's removals,
 * after which the window takes out the archived tabs' rows.
 *
 * @param {object} fixture As {@link sweepFixture} gives it.
 * @param {SvalEngine} fixture.engine
 * @returns {Promise<object>} the tree's nodes once the sweep has run.
 */
async function sweepAWeekAhead({ engine }) {
  const archive = await archiveFor(
    { engine, settings: SvalPanel.settings },
    { now: () => Date.now() + WEEK_AHEAD_MS }
  );
  await passAndSweep(engine, archive);
  await engine.sync(TREE_DOCUMENT, Date.now());
  await SvalPanel.refresh();
  return (await engine.tree()).nodes;
}

/**
 * @param {string[]} ids
 * @param {object} nodes
 * @returns {string[]} those of `ids` the tree still holds.
 */
function kept(ids, nodes) {
  return ids.filter(id => id in nodes);
}

add_task(async function with_the_setting_off_only_loose_tabs_go() {
  await SpecialPowers.pushPrefEnv({ set: [[AUTO_ARCHIVE_PREF, "7d"]] });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  Assert.ok(
    !Services.prefs.getBoolPref(GROUPS_AND_SPLITS_PREF),
    "groups and splits start off"
  );
  const fixture = await sweepFixture();
  const { ids } = fixture;
  const nodes = await sweepAWeekAhead(fixture);

  Assert.deepEqual(
    kept([ids.loose, ids.spare], nodes),
    [],
    "both idle loose tabs went"
  );
  const staying = [
    ids.tab1,
    ids.tab2,
    ids.tab3,
    ids.tab4,
    ids.nestedTab,
    ids.split,
    ...ids.panes,
    ids.groupSplit,
    ...ids.groupPanes,
  ];
  Assert.deepEqual(
    kept(staying, nodes),
    staying,
    "every tab in a group, nested or not, and both splits stayed"
  );
  await TestUtils.waitForCondition(
    () => !SvalPanel._rowElementFor(ids.loose),
    "the loose tab's row is gone"
  );
  for (const id of [ids.tab2, ids.nestedTab, ids.panes[0], ids.tab4]) {
    Assert.ok(SvalPanel._rowElementFor(id), "a kept tab's row is drawn");
  }
});

add_task(async function with_the_setting_on_tabs_at_any_depth_go() {
  await SpecialPowers.pushPrefEnv({
    set: [
      [AUTO_ARCHIVE_PREF, "7d"],
      [GROUPS_AND_SPLITS_PREF, true],
    ],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  const fixture = await sweepFixture();
  const { ids } = fixture;
  await SvalArchive.instance.setNeverArchive([ids.tab3], true);
  const nodes = await sweepAWeekAhead(fixture);

  const gone = [
    ids.loose,
    ids.spare,
    ids.tab2,
    ids.nestedTab,
    ids.tab4,
    ids.split,
    ...ids.panes,
    ids.groupSplit,
    ...ids.groupPanes,
  ];
  Assert.deepEqual(
    kept(gone, nodes),
    [],
    "idle tabs at every depth went, each split whole"
  );
  Assert.ok(ids.tab1 in nodes, "the tab on screen stayed");
  Assert.ok(ids.tab3 in nodes, "and the tab set to Never archive");
  Assert.deepEqual(
    await childrenOf(fixture.engine, ids.groupB),
    [],
    "the second group lost all its tabs"
  );
  for (const group of [ids.groupB, ids.nested]) {
    Assert.ok(group in nodes, "and stays, empty, as does the nested one");
  }
  await TestUtils.waitForCondition(
    () =>
      !SvalPanel._rowElementFor(ids.tab4) &&
      !SvalPanel._rowElementFor(ids.panes[0]),
    "the archived tabs' rows are gone"
  );
  Assert.ok(SvalPanel._rowElementFor(ids.groupB), "the empty group's is not");

  const entries = (await SvalArchive.instance.entries()).filter(
    entry => entry.workspace === ids.workspace
  );
  Assert.deepEqual(
    Object.fromEntries(
      entries
        .filter(entry => ["Two", "Four", "Nested"].includes(entry.title))
        .map(entry => [entry.title, entry.group])
    ),
    { Two: ids.groupA, Four: ids.groupB, Nested: ids.nested },
    "each entry names the group its tab was in"
  );
});
