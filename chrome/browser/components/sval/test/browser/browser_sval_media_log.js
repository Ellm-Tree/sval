/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Each camera and microphone request is logged at Info with the devices it
 * listed by name, then with what answered it and the devices it allowed, so
 * a device a call did not offer can be traced in the log later. A private
 * window's request is not logged.
 */

const CALL_PAGE = ROOT + "sval_capture_page.html";
const CAMERA = "Default Video Device";
const MIC = "Default Audio Device";

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["media.navigator.streams.fake", true],
      ["browser.sval.loglevel", "Info"],
    ],
  });
});

/**
 * Sval's media lines logged while `run` runs.
 *
 * @param {Function} run
 * @returns {Promise<string[]>}
 */
async function mediaLines(run) {
  const lines = [];
  const storage = Cc["@mozilla.org/consoleAPI-storage;1"].getService(
    Ci.nsIConsoleAPIStorage
  );
  const listener = event => {
    const text = String(event.arguments?.[0] ?? "");
    if (event.prefix === "sval" && text.startsWith("media request")) {
      lines.push(text);
    }
  };
  storage.addLogEventListener(
    listener,
    Cc["@mozilla.org/systemprincipal;1"].createInstance(Ci.nsIPrincipal)
  );
  try {
    await run();
  } finally {
    storage.removeLogEventListener(listener);
  }
  return lines;
}

/**
 * Starts the page's call and waits for the camera prompt.
 *
 * @param {Element} browser
 * @param {Window} win The browser's window.
 * @returns {Promise<Element>} The prompt's popupnotification.
 */
async function askForCall(browser, win) {
  const shown = BrowserTestUtils.waitForEvent(
    win.PopupNotifications.panel,
    "popupshown"
  );
  await SpecialPowers.spawn(browser, [], () => {
    content.wrappedJSObject.start();
  });
  await within(shown, 10_000, "the camera prompt");
  return win.PopupNotifications.panel.firstElementChild;
}

/**
 * Answers the prompt with `button` and waits for the page's call to settle.
 *
 * @param {Element} browser
 * @param {Window} win
 * @param {Element} button
 * @returns {Promise<string>} What the page's call ended as.
 */
async function answer(browser, win, button) {
  const hidden = BrowserTestUtils.waitForEvent(
    win.PopupNotifications.panel,
    "popuphidden"
  );
  button.click();
  await within(hidden, 5_000, "the prompt closing");
  return SpecialPowers.spawn(browser, [], async () => {
    await ContentTaskUtils.waitForCondition(
      () => content.wrappedJSObject.state !== "idle",
      "the page has its answer"
    );
    return content.wrappedJSObject.state;
  });
}

function hangUp(browser) {
  return SpecialPowers.spawn(browser, [], () =>
    content.wrappedJSObject.hangUp()
  );
}

add_task(async function a_prompted_call_logs_its_devices() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const lines = await mediaLines(async () => {
      const prompt = await askForCall(browser, window);
      Assert.equal(
        await answer(browser, window, prompt.button),
        "started",
        "the page has both"
      );
    });
    await hangUp(browser);

    Assert.equal(lines.length, 2, `a request and its answer: ${lines}`);
    Assert.stringContains(lines[0], `cameras [${CAMERA}]`, "the cameras");
    Assert.stringContains(lines[0], `mics [${MIC}]`, "and the mics");
    Assert.stringContains(lines[1], "allowed by prompt", "the prompt allowed");
    Assert.stringContains(lines[1], `camera ${CAMERA}`, "this camera");
    Assert.stringContains(lines[1], `mic ${MIC}`, "and this mic");
    const id = lines[0].match(/^media request (\S+):/)?.[1];
    Assert.ok(
      id && lines[1].startsWith(`media request ${id} `),
      "under the request's id"
    );
  });
});

add_task(async function a_saved_permission_logs_its_devices() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const principal = browser.contentPrincipal;
    for (const kind of ["camera", "microphone"]) {
      SitePermissions.setForPrincipal(principal, kind, SitePermissions.ALLOW);
    }
    let lines;
    try {
      lines = await mediaLines(async () => {
        await SpecialPowers.spawn(browser, [], async () => {
          await content.wrappedJSObject.start();
          Assert.equal(content.wrappedJSObject.state, "started", "no prompt");
        });
      });
      await hangUp(browser);
    } finally {
      for (const kind of ["camera", "microphone"]) {
        SitePermissions.removeFromPrincipal(principal, kind);
      }
    }

    Assert.equal(lines.length, 2, `a request and its answer: ${lines}`);
    Assert.stringContains(
      lines[1],
      `allowed by saved permission: camera ${CAMERA}, mic ${MIC}`,
      "the saved permission allowed this camera and mic"
    );
  });
});

add_task(async function a_blocked_call_is_logged() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const lines = await mediaLines(async () => {
      const prompt = await askForCall(browser, window);
      Assert.equal(
        await answer(browser, window, prompt.secondaryButton),
        "NotAllowedError",
        "the page is refused"
      );
    });
    Assert.equal(lines.length, 2, `a request and its answer: ${lines}`);
    Assert.ok(lines[1].endsWith(" blocked"), `blocked: ${lines[1]}`);
  });
});

add_task(async function a_private_window_logs_nothing() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  try {
    const tab = await within(
      BrowserTestUtils.openNewForegroundTab(win.gBrowser, CALL_PAGE),
      10_000,
      "the call page"
    );
    const lines = await mediaLines(async () => {
      const prompt = await askForCall(tab.linkedBrowser, win);
      await answer(tab.linkedBrowser, win, prompt.button);
    });
    await hangUp(tab.linkedBrowser);
    Assert.deepEqual(lines, [], "nothing from a private window");
  } finally {
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the private window closing"
    );
  }
});
