/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/* exported openLoaded, recordTabEvents, observerSettled, loadIn, pagePrompt,
            answerPrompt, tabModelTask */

const { PromptTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/PromptTestUtils.sys.mjs"
);

/*
 * Shared by the `browser_sval_tab_model_*.js` files. Those files pin down
 * what a window's tab model (`window.gBrowser`) does for the code that
 * calls it: Firefox's extensions, actors and services, and Sval's own
 * modules. Each assertion reads a member or an event that one of those
 * callers reads, so the model keeps every caller working while it keeps
 * every assertion true.
 */

/**
 * Opens another browser window, and resolves once its panel has started.
 * The window closes when the running task ends.
 *
 * @returns {Promise<Window>}
 */
async function openAnotherWindow() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    15_000,
    "a new window opening"
  );
  expectWorkspaceTabs(win);
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  await within(win.SvalPanel.started, 20_000, "the window's startup");
  await observerSettled(win);
  return win;
}

/**
 * Adds `task`, called with the harness's window, that window's `gBrowser`,
 * and `openWindow`, which opens another window.
 *
 * @param {Function} task `({ win, gBrowser, openWindow }) => Promise`.
 */
function tabModelTask(task) {
  const run = () =>
    task({
      win: window,
      gBrowser: window.gBrowser,
      openWindow: openAnotherWindow,
    });
  Object.defineProperty(run, "name", { value: task.name });
  add_task(run);
}

/**
 * Opens `url` in a background tab of `win` and resolves with the tab once
 * the page has loaded.
 *
 * @param {string} [url]
 * @param {Window} [win]
 * @returns {Promise<Element>} the tab.
 */
async function openLoaded(url = PAGE, win = window) {
  const tab = BrowserTestUtils.addTab(win.gBrowser, url);
  await pageReady(tab.linkedBrowser, url);
  await observerSettled(win);
  return tab;
}

/**
 * Loads `url` in `browser` and resolves once the page has loaded.
 *
 * @param {Element} browser
 * @param {string} url
 */
async function loadIn(browser, url) {
  BrowserTestUtils.startLoadingURIString(browser, url);
  await pageReady(browser, url);
}

/**
 * Resolves once `win`'s tab observer has filed what the tabs did, so a
 * task's end finds the tree caught up with the window.
 *
 * @param {Window} [win]
 */
async function observerSettled(win = window) {
  const observer = win.SvalPanel?.observer;
  if (observer && !observer.detached) {
    await within(observer.settled(), 10_000, "the tab observer settling");
  }
}

/**
 * Has the page in `browser` call `alert()`, and resolves with the prompt's
 * window once its common dialog has loaded, wherever PromptParent put it:
 * in the tab's dialog box, or in a window of its own when it found no box.
 *
 * @param {Element} browser
 * @returns {Promise<Window>} the prompt's window, whose `Dialog` drives it.
 */
async function pagePrompt(browser) {
  const loaded = TestUtils.topicObserved("common-dialog-loaded");
  await SpecialPowers.spawn(browser, [], () => {
    content.setTimeout(() => content.alert("tab model"), 0);
  });
  const [prompt] = await within(loaded, 10_000, "the page's prompt opening");
  return prompt;
}

/**
 * Presses a prompt's first button and resolves once it has closed.
 *
 * @param {Window} prompt As {@link pagePrompt} answers it.
 */
async function answerPrompt(prompt) {
  await within(
    PromptTestUtils.handlePrompt(prompt.Dialog),
    10_000,
    "the prompt closing"
  );
}

/**
 * Records every event of `types` that reaches `target` until the running
 * task ends, as Firefox's extensions and services hear them: in the
 * capturing phase on the tab container (`PopupNotifications`,
 * `SessionStore`) or bubbling to the window (`windowTracker` in
 * ext-tabs-base.js).
 *
 * @param {EventTarget} target
 * @param {string[]} types
 * @param {object} [options]
 * @param {boolean} [options.capture]
 * @returns {Event[]} the events, in the order they came.
 */
function recordTabEvents(target, types, { capture = false } = {}) {
  const seen = [];
  const listener = event => seen.push(event);
  for (const type of types) {
    target.addEventListener(type, listener, capture);
  }
  atTaskEnd(() => {
    for (const type of types) {
      target.removeEventListener(type, listener, capture);
    }
  });
  return seen;
}
