/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * A History row dragged: it carries its link for another app, opens as a
 * tab where it is dropped on the Workspace panel's tree, and makes a Split
 * where it is dropped on the page, as a tab's row dropped there does
 * (`SvalTabDragOut`). The drags are dispatched `DragEvent`s sharing one
 * `DataTransfer`, as a real session hands the same one to each event.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const VISITED = "https://example.com/drag-page";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await PlacesUtils.history.clear();
  registerCleanupFunction(async () => {
    await hideHistory();
    await PlacesUtils.history.clear();
    // Firefox notes the first Split.
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed");
  });
});

/**
 * Sends a drag event at `element`, `fraction` across it and `down` of the
 * way down.
 *
 * @param {string} type
 * @param {Element} element
 * @param {DataTransfer} dataTransfer
 * @param {number} [fraction]
 * @param {number} [down]
 * @returns {DragEvent}
 */
function send(type, element, dataTransfer, fraction = 0.5, down = 0.5) {
  const win = element.documentGlobal;
  const top = win.browsingContext.topChromeWindow;
  const rect = element.getBoundingClientRect();
  const clientX = rect.left + rect.width * fraction;
  const clientY = rect.top + rect.height * down;
  const event = new win.DragEvent(type, {
    bubbles: true,
    cancelable: true,
    clientX,
    clientY,
    screenX: win.mozInnerScreenX + clientX,
    screenY: win.mozInnerScreenY + clientY,
    dataTransfer,
  });
  element.dispatchEvent(event);
  Assert.ok(top, "the drag is in a browser window");
  return event;
}

/**
 * A tab on a page, filed in the Workspace, to drop beside.
 *
 * @param {string} url
 * @returns {Promise<{tab: object, id: string}>}
 */
async function filedTab(url) {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, url),
    10_000,
    "a tab opening"
  );
  await within(SvalPanel.observer.settled(), 10_000, "the tab filed");
  return { tab, id: SvalPanel.observer.nodeIdFor(tab) };
}

add_task(async function a_rows_drag_is_a_tabs_drag() {
  await visit([{ uri: VISITED, title: "Drag page" }]);
  await filedTab("https://example.org/viewed");
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  Assert.equal(row.getAttribute("draggable"), "true", "a row can be dragged");
  const dataTransfer = new DataTransfer();
  send("dragstart", row, dataTransfer);
  Assert.deepEqual(
    [...dataTransfer.types].filter(type => /url|uri|plain/.test(type)),
    [],
    "it gives another app no address, as a tab's drag gives none"
  );
  const card = document.querySelector(
    'panel.sval-drag-popup[type="drag"] > .sval-drag-card'
  );
  Assert.ok(card, "it carries the Workspace panel's card");
  Assert.ok(
    card.textContent.includes("Drag page"),
    "titled with the page's title"
  );
  send("dragend", row, dataTransfer);
  Assert.ok(
    !document.querySelector(".sval-page-drop"),
    "the page is clear once it ends"
  );
});

add_task(async function a_row_let_go_outside_every_window_opens_a_peek() {
  const { SvalPeek, isPeek } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
  );
  await visit([{ uri: VISITED, title: "Drag page" }]);
  await filedTab("https://example.org/viewed");
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  const dataTransfer = new DataTransfer();
  send("dragstart", row, dataTransfer);
  // The pointer leaves the window, which every platform reports as a
  // `dragleave` to nowhere.
  document.documentElement.dispatchEvent(
    new DragEvent("dragleave", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
      clientX: -10,
      clientY: 40,
      screenX: window.mozInnerScreenX - 10,
      screenY: window.mozInnerScreenY + 40,
    })
  );
  const wins = [...Services.wm.getEnumerator("navigator:browser")];
  const x = Math.max(...wins.map(win => win.screenX + win.outerWidth)) + 60;
  const opened = BrowserTestUtils.waitForNewWindow({ url: VISITED });
  row.dispatchEvent(
    new panel.documentGlobal.DragEvent("dragend", {
      bubbles: true,
      cancelable: true,
      dataTransfer,
      screenX: x,
      screenY: window.screenY + 60,
    })
  );
  const peek = await within(opened, 20_000, "a Peek on the page");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(peek), 10_000, "the Peek closing")
  );
  Assert.ok(isPeek(peek), "it opens in a Peek");
  Assert.deepEqual(SvalPeek.windows(), [peek], "one");
});

add_task(async function a_link_drag_from_a_page_is_no_history_row() {
  const { id: first } = await filedTab("https://example.org/first");
  // What a web page could put in a drag: History's old drag type and a
  // link, with no drag of History's under way.
  const dataTransfer = new DataTransfer();
  dataTransfer.setData("application/x-sval-page", VISITED);
  dataTransfer.setData("text/x-moz-url", `${VISITED}\nForged`);
  const target = SvalPanel._rowElementFor(first);
  const tabs = gBrowser.tabs.length;
  Assert.ok(
    !send("dragover", target, dataTransfer, 0.5, 0.1).defaultPrevented,
    "the tab list refuses it"
  );
  send("drop", target, dataTransfer, 0.5, 0.1);
  Assert.equal(gBrowser.tabs.length, tabs, "and opens no tab");
});

add_task(async function a_row_dropped_on_the_tab_list_opens_there() {
  const { id: first } = await filedTab("https://example.org/first");
  await visit([{ uri: VISITED, title: "Drag page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  const dataTransfer = new DataTransfer();
  send("dragstart", row, dataTransfer);
  const target = SvalPanel._rowElementFor(first);
  const over = send("dragover", target, dataTransfer, 0.5, 0.1);
  Assert.ok(over.defaultPrevented, "the tab list takes the page");
  Assert.ok(!SvalPanel._els.dropLine.hidden, "a line marks where it goes");
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, VISITED);
  send("drop", target, dataTransfer, 0.5, 0.1);
  send("dragend", row, dataTransfer);
  const tab = await within(opened, 10_000, "a tab on the page");
  expectOpened(tab);
  await within(SvalPanel.observer.settled(), 10_000, "the tab filed");
  const id = SvalPanel.observer.nodeIdFor(tab);
  await TestUtils.waitForCondition(() => {
    const ours = SvalPanel._rowElementFor(id);
    const theirs = SvalPanel._rowElementFor(first);
    return (
      ours &&
      theirs &&
      ours.compareDocumentPosition(theirs) & Node.DOCUMENT_POSITION_FOLLOWING
    );
  }, "it lands before the row it was dropped on the top of");
});

add_task(async function a_row_dropped_on_the_page_makes_a_split() {
  const { tab: viewed, id: viewedId } = await filedTab(
    "https://example.org/viewed"
  );
  await visit([{ uri: VISITED, title: "Drag page" }]);
  const panel = await showHistory();
  atTaskEnd(() => hideHistory());
  const row = await rowElement(panel, `p:${VISITED}`);
  const dataTransfer = new DataTransfer();
  send("dragstart", row, dataTransfer);
  const layer = document.querySelector(".sval-page-drop");
  Assert.ok(layer, "a layer covers the page while a row is dragged");
  Assert.ok(
    send("dragover", layer, dataTransfer, 0.75).defaultPrevented,
    "the page takes the row"
  );
  Assert.equal(
    layer.querySelector(".sval-page-drop-target").dataset.side,
    "right",
    "an empty pane marks the right half"
  );
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, VISITED);
  send("drop", layer, dataTransfer, 0.75);
  send("dragend", row, dataTransfer);
  const tab = await within(opened, 10_000, "a tab on the page");
  expectOpened(tab);
  await TestUtils.waitForCondition(
    () => tab.splitview && tab.splitview === viewed.splitview,
    "the page splits with the tab on screen"
  );
  const panes = [...viewed.splitview.tabs];
  Assert.deepEqual(
    panes.map(each => SvalPanel.observer.nodeIdFor(each)),
    [viewedId, SvalPanel.observer.nodeIdFor(tab)],
    "on the right, where it was dropped"
  );
  await TestUtils.waitForCondition(
    () => !document.querySelector(".sval-page-drop"),
    "the layer goes once the split shows"
  );
});
