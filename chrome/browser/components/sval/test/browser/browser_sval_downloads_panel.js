/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * The Downloads panel's rows (`SvalDownloadsPanel`, `SvalDownloadRow`): a
 * download under way shows its progress and can be paused, resumed,
 * cancelled and tried again; a finished one opens its menu, drags out as a
 * file and leaves the list; the keyboard moves through the rows; and the
 * panel draws with Sval's sheet alone.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * @param {string} name
 * @returns {?string} The state the row listing `name` shows.
 */
const stateOfRow = name => rowOf(name)?.dataset.state ?? null;

const mainOf = name => rowOf(name).querySelector(".sval-download-main");
const actionOf = name => rowOf(name).querySelector(".sval-download-action");

/** @returns {{popup: Element}} The rows' menu. */
const rowMenu = () => ({
  popup: document.getElementById("sval-downloads-menu"),
});

/**
 * Opens the menu of the row listing `name`.
 *
 * @param {string} name
 * @returns {Promise<{popup: Element}>}
 */
async function openRowMenu(name) {
  const menu = new Promise(resolve =>
    document.addEventListener("popupshown", function onShown(event) {
      if (event.target.id === "sval-downloads-menu") {
        document.removeEventListener("popupshown", onShown);
        resolve();
      }
    })
  );
  EventUtils.synthesizeMouseAtCenter(
    mainOf(name),
    { type: "contextmenu", button: 2 },
    window
  );
  await within(menu, 10_000, "the row's menu showing");
  return rowMenu();
}

/**
 * @param {{popup: Element}} menu
 * @returns {string[]} The ids of the items the menu shows.
 */
const offered = menu =>
  [...menu.popup.querySelectorAll("menuitem")]
    .filter(item => !item.hidden)
    .map(item => item.getAttribute("data-sval-menu-id"));

add_task(async function a_download_under_way_shows_its_progress() {
  await downloadsGoToATempFolder();
  const { download, release } = await heldDownload("held.bin");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => stateOfRow("held.bin") === "downloading",
    "the row shows the download under way"
  );
  const progress = rowOf("held.bin").querySelector(".sval-download-progress");
  Assert.ok(BrowserTestUtils.isVisible(progress), "with its progress");
  Assert.equal(
    (await accessibleOf(progress)).role,
    Ci.nsIAccessibleRole.ROLE_PROGRESSBAR,
    "which a reader hears as a progress bar"
  );
  Assert.equal(
    Number(progress.getAttribute("aria-valuenow")),
    Math.round(download.progress),
    "at the download's progress"
  );
  Assert.equal(actionOf("held.bin").dataset.command, "cancel");
  Assert.ok(
    BrowserTestUtils.isHidden(
      rowOf("held.bin").querySelector(".sval-downloads-remove")
    ),
    "a download under way can't be removed, only cancelled"
  );

  let menu = await openRowMenu("held.bin");
  Assert.ok(offered(menu).includes("pause"), "its menu offers Pause");
  await chooseMenuItem(menuItem(menu, "pause"), menu.popup, "Pause");
  await TestUtils.waitForCondition(
    () => stateOfRow("held.bin") === "paused",
    "the row shows the download paused"
  );
  Assert.ok(download.hasPartialData, "keeping what it fetched");

  menu = await openRowMenu("held.bin");
  await chooseMenuItem(menuItem(menu, "resume"), menu.popup, "Resume");
  await TestUtils.waitForCondition(
    () => stateOfRow("held.bin") === "done",
    "resumed, the download finishes"
  );
  Assert.ok(download.succeeded);
  Assert.equal(actionOf("held.bin").dataset.command, "show");
  await release();
});

add_task(async function a_cancelled_download_can_be_tried_again() {
  await downloadsGoToATempFolder();
  const { download, release } = await heldDownload("again.bin");
  await openDownloads();
  await TestUtils.waitForCondition(
    () => stateOfRow("again.bin") === "downloading",
    "the row shows the download under way"
  );
  await clickOn(actionOf("again.bin"), "Cancel");
  await TestUtils.waitForCondition(
    () => stateOfRow("again.bin") === "canceled",
    "the row shows it cancelled"
  );
  Assert.equal(actionOf("again.bin").dataset.command, "retry");
  Assert.ok(
    BrowserTestUtils.isVisible(
      rowOf("again.bin").querySelector(".sval-downloads-remove")
    ),
    "and it can leave the list"
  );
  await clickOn(mainOf("again.bin"), "the cancelled row");
  await TestUtils.waitForCondition(
    () => stateOfRow("again.bin") === "downloading",
    "a press on the row tries it again"
  );
  // Released once the server holds the new request, which the release
  // finishes.
  await TestUtils.waitForCondition(
    () => download.currentBytes > 0,
    "the download under way again"
  );
  await release();
  await TestUtils.waitForCondition(
    () => stateOfRow("again.bin") === "done",
    "and it finishes"
  );
  Assert.ok(download.succeeded);
});

add_task(async function a_finished_rows_menu_offers_what_it_can_do() {
  await downloadsGoToATempFolder();
  const download = await pageDownloads(window, "menu.txt");
  await openDownloads();
  await TestUtils.waitForCondition(() => rowOf("menu.txt"), "it is listed");
  const menu = await openRowMenu("menu.txt");
  Assert.deepEqual(
    offered(menu),
    ["open", "show", "page", "copy", "delete", "remove"],
    "Open, Show in Folder, Go to Download Page, Copy Download Link, Delete and Remove from List"
  );
  SpecialPowers.clipboardCopyString("");
  await chooseMenuItem(
    menuItem(menu, "copy"),
    menu.popup,
    "Copy Download Link"
  );
  await TestUtils.waitForCondition(
    () => SpecialPowers.getClipboardData("text/plain") === download.source.url,
    "the download's address is copied"
  );

  const again = await openRowMenu("menu.txt");
  await chooseMenuItem(menuItem(again, "delete"), again.popup, "Delete");
  await TestUtils.waitForCondition(
    () => stateOfRow("menu.txt") === "deleted",
    "the row says the file is deleted"
  );
  Assert.ok(
    !(await IOUtils.exists(download.target.path)),
    "and the file is gone"
  );

  const last = await openRowMenu("menu.txt");
  Assert.ok(!offered(last).includes("delete"), "with nothing left to delete");
  await chooseMenuItem(
    menuItem(last, "remove"),
    last.popup,
    "Remove from List"
  );
  await TestUtils.waitForCondition(
    () => !rowOf("menu.txt"),
    "the row leaves the list"
  );
});

add_task(async function a_finished_download_drags_out_as_its_file() {
  await downloadsGoToATempFolder();
  const download = await pageDownloads(window, "drag.txt");
  await openDownloads();
  await TestUtils.waitForCondition(() => rowOf("drag.txt"), "it is listed");
  const main = mainOf("drag.txt");
  Assert.ok(main.draggable, "the row can be dragged");
  const dataTransfer = new DataTransfer();
  main.dispatchEvent(
    new DragEvent("dragstart", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
    })
  );
  const file = dataTransfer.mozGetDataAt("application/x-moz-file", 0);
  Assert.ok(file instanceof Ci.nsIFile, "the drag carries the file");
  Assert.equal(file.path, download.target.path, "the downloaded one");
});

add_task(async function the_keyboard_moves_through_the_rows() {
  await downloadsGoToATempFolder();
  await pageDownloads(window, "older.txt");
  await pageDownloads(window, "newer.txt");
  // Each download opened the panel on its own.
  await closeDownloadsPanel();
  const shown = downloadsPanelEvent();
  SvalDownloadsPanel.open(window, { manual: true, key: true });
  await within(shown, 10_000, "the Downloads panel opening from the keyboard");
  atTaskEnd(() => closeDownloadsPanel());
  await TestUtils.waitForCondition(
    () => listedNames().length === 2,
    "both are listed"
  );
  Assert.equal(
    (await accessibleOf(document.getElementById("sval-downloads-list"))).role,
    Ci.nsIAccessibleRole.ROLE_LIST,
    "a reader hears the rows as a list"
  );
  Assert.equal(
    document.activeElement,
    mainOf("newer.txt"),
    "the keyboard lands on the newest row"
  );
  await keyOn(mainOf("newer.txt"), "KEY_ArrowDown", "the newest row");
  Assert.equal(document.activeElement, mainOf("older.txt"), "Down moves on");
  await keyOn(mainOf("older.txt"), "KEY_Home", "the older row");
  Assert.equal(document.activeElement, mainOf("newer.txt"), "Home goes back");
  Assert.equal(mainOf("newer.txt").tabIndex, 0, "the row Tab stops on");
  Assert.equal(mainOf("older.txt").tabIndex, -1, "and no other");
  await keyOn(mainOf("newer.txt"), "KEY_Tab", "the newest row");
  Assert.equal(
    document.activeElement,
    actionOf("newer.txt"),
    "Tab reaches the row's own button"
  );
  mainOf("newer.txt").focus();
  await keyOn(mainOf("newer.txt"), "KEY_Delete", "the newest row");
  await TestUtils.waitForCondition(
    () => !rowOf("newer.txt"),
    "Delete takes the row off the list"
  );
  Assert.equal(
    document.activeElement,
    mainOf("older.txt"),
    "and the keyboard stays in the list"
  );
});

/**
 * A panel that opens on its own as a download starts holds its rows for
 * `security.dialog_enable_delay`, so a page can't make the user's next
 * click or key open a file it just sent: a press in that time does
 * nothing, and no key reaches the panel.
 */
add_task(async function a_panel_that_opens_itself_holds_its_rows() {
  // The harness turns the delay off; Sval ships Gecko's.
  await SpecialPowers.pushPrefEnv({
    set: [["security.dialog_enable_delay", 1000]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await downloadsGoToATempFolder();
  const { download, release } = await heldDownload("hold.bin");
  // The download opened the panel on its own, and its hold may be over by
  // now; it opens on its own again, as the next download would open it.
  await closeDownloadsPanel();
  await openDownloads(window, {});
  const list = document.getElementById("sval-downloads-list");
  Assert.ok(list.hasAttribute("data-held"), "the rows are held");
  Assert.equal(
    document.activeElement,
    list,
    "the keyboard waits on the list, on no row"
  );
  // A key a page timed for the panel's opening lands while it is held.
  await keyOn(list, "KEY_Enter", "the held list");
  Assert.ok(!download.launchWhenSucceeded, "Enter does nothing while held");
  await keyOn(list, "KEY_Escape", "the held list");
  Assert.equal(
    downloadsPanelState(),
    "open",
    "and no key reaches the panel, Escape included"
  );
  await clickOn(mainOf("hold.bin"), "the held row");
  Assert.ok(!download.launchWhenSucceeded, "a press while held does nothing");
  await TestUtils.waitForCondition(
    () => !list.hasAttribute("data-held"),
    "the hold ends"
  );
  Assert.equal(
    document.activeElement,
    mainOf("hold.bin"),
    "and the keyboard moves on to the newest row"
  );
  await clickOn(mainOf("hold.bin"), "the row");
  Assert.ok(download.launchWhenSucceeded, "and a press works");
  Assert.ok(
    rowOf("hold.bin").hasAttribute("data-opens-when-done"),
    "the row says the file opens when done"
  );
  await clickOn(mainOf("hold.bin"), "the row");
  Assert.ok(!download.launchWhenSucceeded, "a second press takes it back");
  await release();
});

/**
 * Every rule that draws the panel's rows, its switch and its footer comes
 * from Sval's own sheets: nothing of Firefox's downloads or panel sheets
 * reaches them. Its buttons are circles and pills.
 */
add_task(async function the_panel_draws_with_svals_sheet_alone() {
  await downloadsGoToATempFolder();
  await pageDownloads(window, "look.txt");
  await closeDownloadsPanel();
  await openDownloads();
  await TestUtils.waitForCondition(() => rowOf("look.txt"), "it is listed");
  const panel = document.getElementById(DOWNLOADS_PANEL_ID);
  await TestUtils.waitForCondition(
    () =>
      panel.getAttribute("sval-stem") === "placed" &&
      !panel.hasAttribute("animating") &&
      getComputedStyle(panel).opacity === "1",
    "the panel at rest"
  );
  Assert.ok(
    ![...document.styleSheets].some(sheet =>
      /\/downloads\/(downloads|downloads\.inc|progressmeter|download-blockedStates)\.css$/.test(
        sheet.href ?? ""
      )
    ),
    "the window loads none of Firefox's downloads sheets"
  );
  const row = rowOf("look.txt");
  const parts = [
    row,
    ...row.querySelectorAll("*"),
    document.getElementById("sval-downloads-list"),
    document.getElementById("sval-downloads-footer"),
  ];
  for (const el of parts) {
    for (const rule of InspectorUtils.getMatchingCSSRules(el)) {
      const href = rule.parentStyleSheet?.href ?? "";
      Assert.ok(
        !href ||
          href.startsWith("chrome://browser/content/sval/") ||
          href.startsWith("resource://gre-resources/") ||
          href.startsWith("resource://content-accessible/") ||
          href.startsWith("chrome://global/skin/") ||
          href.startsWith("chrome://global/content/"),
        `${el.className || el.id} takes no rule from ${href}`
      );
      Assert.ok(
        !/downloads\/|panelUI|customizableui/.test(href),
        `${el.className || el.id} takes no rule from Firefox's downloads or panel sheets`
      );
    }
  }
  const style = getComputedStyle(panel);
  sameLength(
    parseFloat(getComputedStyle(row).minHeight),
    parseFloat(style.getPropertyValue("--sval-dl-row-height")),
    "a row is the height Sval's sheet gives it"
  );
  checkButtonShapes(panel, "the Downloads panel");
});
