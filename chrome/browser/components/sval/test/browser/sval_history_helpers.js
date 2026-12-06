/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * What the History panel's browser tests share: showing and hiding the
 * panel, its rows, and a popup's place in its window.
 */

ChromeUtils.defineESModuleGetters(this, {
  PlacesTestUtils: "resource://testing-common/PlacesTestUtils.sys.mjs",
});

const { SIDEBAR_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs"
);

/**
 * The History panel's element in `win`'s sidebar, once its page has drawn.
 *
 * @param {Window} [win]
 * @returns {?Element}
 */
function historyPanel(win = window) {
  const panel =
    win.SidebarController.browser.contentDocument?.querySelector(
      "sval-history-panel"
    );
  return panel?.hasUpdated ? panel : null;
}

/**
 * Shows the History panel in `win` and waits for it to have slid in and
 * read its list.
 *
 * @param {Window} [win]
 * @returns {Promise<Element>} the panel's element.
 */
async function showHistory(win = window) {
  await within(
    win.SidebarController.show(SIDEBAR_ID),
    10_000,
    "the History panel showing"
  );
  await TestUtils.waitForCondition(
    () =>
      historyPanel(win) &&
      !win.document.getElementById("sidebar-box").hasAttribute("sval-overlay"),
    "the History panel sliding in"
  );
  return historyPanel(win);
}

/**
 * Hides the History panel, which closes once it has slid out.
 *
 * @param {Window} [win]
 */
async function hideHistory(win = window) {
  if (!win.SidebarController.isOpen) {
    return;
  }
  win.SidebarController.hide();
  await TestUtils.waitForCondition(
    () => !win.SidebarController.isOpen,
    "the History panel closing"
  );
}

/**
 * The row of `panel` whose key ends in `suffix`, once it is drawn.
 *
 * @param {Element} panel
 * @param {string} suffix As a row's key ends, such as `p:<url>`.
 * @param {string} [what]
 * @returns {Promise<Element>}
 */
async function rowElement(panel, suffix, what = suffix) {
  return TestUtils.waitForCondition(
    () =>
      [...panel.querySelectorAll(".sval-history-row")].find(el =>
        el.dataset.key.endsWith(suffix)
      ),
    `${what} drawn`
  );
}

/**
 * The keys of the rows `panel` draws, top to bottom.
 *
 * @param {Element} panel
 * @returns {string[]}
 */
function drawnKeys(panel) {
  return [...panel.querySelectorAll(".sval-history-row")].map(
    el => el.dataset.key
  );
}

/**
 * Waits for `panel` to have drawn what it has read.
 *
 * @param {Element} panel
 */
async function drawn(panel) {
  await within(panel.updateComplete, 10_000, "the panel drawing");
}

/**
 * Clicks a row, a header or a control in the panel's page, once a person
 * could (`clickOn`).
 *
 * @param {Element} el
 * @param {object} [options] EventUtils' mouse options.
 * @returns {Promise<void>}
 */
function clickIn(el, options = {}) {
  return clickOn(el, el.id || el.dataset?.key || el.localName, options);
}

/**
 * The popup the panel's page opens next with id `id`, once it shows.
 *
 * @param {Element} panel
 * @param {string} id
 * @param {() => void} open Opens it.
 * @returns {Promise<Element>}
 */
async function popupOpened(panel, id, open) {
  const doc = panel.ownerDocument;
  const shown = new Promise(resolve => {
    const onShown = event => {
      if (event.target.id === id) {
        doc.removeEventListener("popupshown", onShown);
        resolve(event.target);
      }
    };
    doc.addEventListener("popupshown", onShown);
  });
  open();
  return within(shown, 10_000, `${id} showing`);
}

/**
 * Closes a popup the panel's page opened.
 *
 * @param {Element} popup
 */
async function closePopup(popup) {
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.hidePopup();
  await within(hidden, 10_000, `${popup.id} hiding`);
}

/**
 * Asserts `popup`, a popup of the panel's page, lies inside its browser
 * window, as every popup does.
 *
 * @param {Element} popup
 * @param {Window} win The browser window.
 * @param {string} what
 */
async function checkInsideWindow(popup, win, what) {
  const slack = 1;
  // A menu's window takes its place and size just after it shows.
  await TestUtils.waitForCondition(() => {
    const outer = popup.getOuterScreenRect();
    const box = popup.getBoundingClientRect();
    return (
      lengthsMatch(outer.width, box.width) &&
      lengthsMatch(outer.height, box.height)
    );
  }, `${what}'s window takes its size`);
  const outer = popup.getOuterScreenRect();
  const style = popup.documentGlobal.getComputedStyle(popup);
  const room = side => -parseFloat(style[`margin${side}`]) || 0;
  const rect = {
    left: outer.x + room("Left"),
    top: outer.y + room("Top"),
    right: outer.x + outer.width - room("Right"),
    bottom: outer.y + outer.height - room("Bottom"),
  };
  const box = {
    left: win.mozInnerScreenX,
    top: win.mozInnerScreenY,
    right: win.mozInnerScreenX + win.innerWidth,
    bottom: win.mozInnerScreenY + win.innerHeight,
  };
  const stood = JSON.stringify({ rect, box });
  Assert.greater(rect.right - rect.left, 0, `${what} shows`);
  Assert.greaterOrEqual(rect.left, box.left - slack, `${what} left: ${stood}`);
  Assert.greaterOrEqual(rect.top, box.top - slack, `${what} top: ${stood}`);
  Assert.lessOrEqual(rect.right, box.right + slack, `${what} right: ${stood}`);
  Assert.lessOrEqual(
    rect.bottom,
    box.bottom + slack,
    `${what} bottom: ${stood}`
  );
}

/**
 * A small browser window, closed when the task ends.
 *
 * @param {number} width
 * @param {number} height
 * @returns {Promise<Window>}
 */
async function smallHistoryWindow(width = 700, height = 400) {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await within(win.SvalPanel.started, 40_000, "its panel's startup");
  win.resizeTo(width, height);
  await TestUtils.waitForCondition(
    () =>
      lengthsMatch(win.outerWidth, width) &&
      lengthsMatch(win.outerHeight, height),
    "the window shrinking"
  );
  await windowStill(win);
  return win;
}

/**
 * Adds visits to history, each `{ uri, title, visitDate }` with
 * `visitDate` in milliseconds, and clears history when the task ends.
 *
 * @param {object[]} visits
 */
async function visit(visits) {
  await PlacesTestUtils.addVisits(
    visits.map(v => ({
      uri: v.uri,
      title: v.title,
      visitDate: (v.visitDate ?? Date.now()) * 1000,
    }))
  );
  atTaskEnd(() => PlacesUtils.history.clear());
}
