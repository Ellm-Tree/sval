/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Clear Recent History is Sval's own dialog (`clear-history.xhtml`), drawn
 * with Sval's form elements on its dialog card, with one title. Firefox's
 * Clear Recent History command opens it, and so does Settings' Clear Data.
 * It asks whose history to clear, this device's every time, and clears
 * what is checked over the time range chosen.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const { PlacesTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PlacesTestUtils.sys.mjs"
);
const { SvalHistorySync } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs"
);

const CLEAR_URL = "chrome://browser/content/sval/clear-history.xhtml";
const ITEMS = [
  "browsingHistoryAndDownloads",
  "cookiesAndStorage",
  "cache",
  "formdata",
  "siteSettings",
];
const HOUR_MS = 60 * 60 * 1000;

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  // Opening the dialog brings Firefox's clearing prefs forward to its
  // current set (`Sanitizer.maybeMigratePrefs`), and an answer keeps them.
  keepPrefs(
    "privacy.clearHistory.",
    "privacy.clearSiteData.",
    "privacy.sanitize.",
    "privacy.cpd."
  );
  SvalHistorySync.watchClears();
});

/**
 * Runs Clear Recent History in this window, as its menu item and key do,
 * and waits for its items.
 *
 * @returns {Promise<Document>} the dialog's page.
 */
async function openClearHistory() {
  const opened = BrowserTestUtils.promiseAlertDialogOpen(null, CLEAR_URL, {
    isSubDialog: true,
  });
  document.getElementById("Tools:Sanitize").doCommand();
  const dialog = await within(opened, 10_000, "Clear Recent History opens");
  const doc = dialog.document;
  atTaskEnd(async () => {
    if (gDialogBox.isOpen) {
      const closed = TestUtils.waitForCondition(
        () => !gDialogBox.isOpen,
        "the dialog closing"
      );
      doc.getElementById("sval-ch-cancel").click();
      await within(closed, 10_000, "the dialog closing");
    }
  });
  await TestUtils.waitForCondition(
    () => doc.querySelectorAll("sval-checkbox").length === ITEMS.length,
    "its items are drawn"
  );
  return doc;
}

/**
 * @param {Document} doc
 * @param {string} item
 * @returns {Element} the item's checkbox.
 */
const boxOf = (doc, item) => doc.getElementById(`sval-ch-${item}`);

add_task(async function clear_recent_history_is_drawn_with_svals_elements() {
  const doc = await openClearHistory();
  Assert.equal(doc.documentURI, CLEAR_URL, "Sval's own page opens");
  Assert.equal(
    [...doc.querySelectorAll("h1, h2, h3")].filter(el => el.checkVisibility())
      .length,
    1,
    "with one title"
  );
  Assert.deepEqual(
    [...doc.querySelectorAll("sval-checkbox")].map(box =>
      box.id.replace("sval-ch-", "")
    ),
    ITEMS,
    "a Sval checkbox for each kind of data"
  );
  Assert.ok(
    doc.querySelector("sval-select#sval-ch-span").checkVisibility(),
    "a Sval select for the time range"
  );
  Assert.equal(
    doc.querySelector("sval-choice#sval-ch-scope").localName,
    "sval-choice",
    "and Sval's radios for whose history"
  );
  Assert.ok(
    !doc.querySelector("checkbox, radio, radiogroup, menulist"),
    "and none of Firefox's controls"
  );
  Assert.equal(
    doc.documentElement.dataset.mode,
    "browser",
    "in a browser window it clears recent history"
  );
});

add_task(async function the_answer_needs_something_to_clear() {
  const doc = await openClearHistory();
  const ok = doc.getElementById("sval-ch-ok");
  const scope = doc.getElementById("sval-ch-scope");
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (!box.checked) {
      await clickOn(box, item);
    }
  }
  Assert.ok(!ok.disabled, "Clear can run with every kind checked");
  Assert.ok(!scope.disabled, "and whose history is open with history");
  await clickOn(boxOf(doc, ITEMS[0]), "the history's checkbox");
  Assert.ok(scope.disabled, "whose history closes without history");
  for (const item of ITEMS.slice(1)) {
    await clickOn(boxOf(doc, item), item);
  }
  Assert.ok(ok.disabled, "and Clear waits for something to clear");
});

add_task(async function whose_history_is_this_devices_every_time() {
  let doc = await openClearHistory();
  const scope = doc.getElementById("sval-ch-scope");
  Assert.equal(scope.value, "device", "this device's is the default");
  Assert.equal(
    scope.nextElementSibling?.id,
    "sval-ch-scope-note",
    "a note under the choice says what a clear leaves on other devices"
  );
  scope.value = "all";
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "Cancel closing the dialog"
  );
  await clickOn(doc.getElementById("sval-ch-cancel"), "Cancel");
  await within(closed, 10_000, "Cancel closing the dialog");
  Assert.equal(
    SvalHistorySync.nextClearScope,
    "device",
    "a cancelled dialog leaves the next clear to this device"
  );
  doc = await openClearHistory();
  Assert.equal(
    doc.getElementById("sval-ch-scope").value,
    "device",
    "and the next one asks again from this device's"
  );
});

add_task(async function clear_clears_the_time_range_chosen() {
  const recent = "https://example.com/clear-recent";
  const older = "https://example.com/clear-older";
  await PlacesTestUtils.addVisits([
    { uri: recent, visitDate: Date.now() * 1000 },
    { uri: older, visitDate: (Date.now() - 3 * HOUR_MS) * 1000 },
  ]);
  atTaskEnd(() => PlacesUtils.history.clear());
  const doc = await openClearHistory();
  const span = doc.getElementById("sval-ch-span");
  span.value = "1";
  span.dispatchEvent(new doc.defaultView.Event("change"));
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (box.checked !== (item === ITEMS[0])) {
      await clickOn(box, item);
    }
  }
  const cleared = TestUtils.topicObserved("sanitizer-sanitization-complete");
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the dialog closing once it has cleared"
  );
  await clickOn(doc.getElementById("sval-ch-ok"), "Clear");
  await within(cleared, 20_000, "the clear");
  await within(closed, 10_000, "the dialog closing");
  Assert.ok(
    !(await PlacesUtils.history.hasVisits(recent)),
    "the last hour's page is cleared"
  );
  Assert.ok(
    await PlacesUtils.history.hasVisits(older),
    "and an older one stays"
  );
});

add_task(async function settings_clear_data_opens_it() {
  const ui = await openSettings();
  atTaskEnd(() => BrowserTestUtils.removeTab(ui.tab));
  await ui.view.show("browsingData");
  const button = await TestUtils.waitForCondition(
    () => ui.view.section("svalCookies")?.querySelector("#clearSiteDataButton"),
    "Settings' Clear Data"
  );
  button.scrollIntoView({ block: "center" });
  await clickOn(
    button.querySelector(":scope > .sval-setting-box-end"),
    "Clear Data"
  );
  const dialog = await TestUtils.waitForCondition(
    () =>
      ui.page.gSubDialog._topDialog?._frame.contentDocument?.documentURI ===
        CLEAR_URL && ui.page.gSubDialog._topDialog,
    "Clear Data opens Sval's dialog"
  );
  await dialogShown(dialog, "Clear Data's dialog loading");
  const doc = dialog._frame.contentDocument;
  await TestUtils.waitForCondition(
    () => doc.documentElement.dataset.mode,
    "the dialog draws its mode"
  );
  Assert.equal(
    doc.documentElement.dataset.mode,
    "clearSiteData",
    "for Settings' own choices"
  );
  dialog.close();
});

/**
 * Leaves the profile with one backup of the Workspaces: a save takes one of
 * the file it replaces when the profile has none.
 *
 * @returns {Promise<Function>} answers how many backups Sval offers.
 */
async function aBackupOfTheWorkspaces() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  const { engine } = SvalPanel;
  const name = SvalPanel._modules.SvalTree.SYNC_DOCUMENT;
  const change = () =>
    engine.mutate({
      kind: "addWorkspace",
      name: "Backed up",
      id: crypto.randomUUID(),
      now: Date.now(),
    });
  // Deleting the backups saves the Workspaces, and the next save backs up
  // that file.
  await engine.removeBackups(name);
  atTaskEnd(() => engine.removeBackups(name));
  await change();
  Assert.ok((await SvalPanel.syncNow())?.wrote, "a pass saves the Workspaces");
  const offered = async () => (await engine.backups(name)).length;
  Assert.equal(await offered(), 1, "one backup to begin with");
  return offered;
}

add_task(async function clearing_browsing_history_deletes_the_backups() {
  const offered = await aBackupOfTheWorkspaces();
  const doc = await openClearHistory();
  for (const item of ITEMS) {
    const box = boxOf(doc, item);
    if (box.checked !== (item === ITEMS[0])) {
      await clickOn(box, item);
    }
  }
  const closed = TestUtils.waitForCondition(
    () => !gDialogBox.isOpen,
    "the dialog closing once it has cleared"
  );
  await clickOn(doc.getElementById("sval-ch-ok"), "Clear");
  await within(closed, 20_000, "the dialog closing");
  Assert.equal(
    await offered(),
    0,
    "a backup holds the tabs of its day, so none is left"
  );
});
