/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The camera and microphone prompt answers with Block, Always allow or
 * Allow, each a button of its own, and Always allow saves the grant for the
 * site. Once answered, its buttons take no access key.
 */

const CALL_PAGE = ROOT + "sval_capture_page.html";

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [["media.navigator.streams.fake", true]],
  });
});

/**
 * Starts the page's call and waits for the camera prompt.
 *
 * @param {Element} browser
 * @returns {Promise<Element>} The prompt's popupnotification.
 */
async function askForCall(browser) {
  const shown = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popupshown"
  );
  await SpecialPowers.spawn(browser, [], () => {
    content.wrappedJSObject.start();
  });
  await within(shown, 10_000, "the camera prompt");
  const prompt = PopupNotifications.panel.firstElementChild;
  Assert.equal(
    prompt.notification.id,
    "webRTC-shareDevices",
    "the prompt asks for the devices"
  );
  return prompt;
}

function callState(browser) {
  return SpecialPowers.spawn(browser, [], async () => {
    await ContentTaskUtils.waitForCondition(
      () => content.wrappedJSObject.state !== "idle",
      "the page has its answer"
    );
    return content.wrappedJSObject.state;
  });
}

add_task(async function always_allow_is_its_own_button() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const principal = browser.contentPrincipal;
    registerCleanupFunction(() => {
      for (const kind of ["camera", "microphone"]) {
        SitePermissions.removeFromPrincipal(principal, kind);
      }
    });
    const prompt = await askForCall(browser);
    const always = prompt.querySelector(".sval-prompt-action-button");
    Assert.ok(always, "an Always allow button");
    Assert.ok(
      BrowserTestUtils.isVisible(prompt.secondaryButton),
      "beside Block"
    );
    Assert.ok(BrowserTestUtils.isVisible(prompt.button), "and Allow");
    Assert.ok(
      !BrowserTestUtils.isVisible(prompt.checkbox),
      "with no remember checkbox"
    );

    const hidden = BrowserTestUtils.waitForEvent(
      PopupNotifications.panel,
      "popuphidden"
    );
    always.click();
    await within(hidden, 5_000, "the prompt closing");
    Assert.equal(await callState(browser), "started", "the page has both");
    for (const kind of ["camera", "microphone"]) {
      const { state, scope } = SitePermissions.getForPrincipal(principal, kind);
      Assert.equal(state, SitePermissions.ALLOW, `${kind} allowed`);
      Assert.equal(scope, SitePermissions.SCOPE_PERSISTENT, "for good");
    }
    await SpecialPowers.spawn(browser, [], () =>
      content.wrappedJSObject.hangUp()
    );
  });
});

add_task(async function allow_grants_this_time_only() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const principal = browser.contentPrincipal;
    // The earlier task saved an Allow, which would answer with no prompt.
    for (const kind of ["camera", "microphone"]) {
      SitePermissions.removeFromPrincipal(principal, kind);
    }
    registerCleanupFunction(() => {
      for (const kind of ["camera", "microphone"]) {
        SitePermissions.removeFromPrincipal(principal, kind);
      }
    });
    const prompt = await askForCall(browser);
    const hidden = BrowserTestUtils.waitForEvent(
      PopupNotifications.panel,
      "popuphidden"
    );
    prompt.button.click();
    await within(hidden, 5_000, "the prompt closing");
    Assert.equal(await callState(browser), "started", "the page has both");
    Assert.notEqual(
      SitePermissions.getForPrincipal(principal, "camera").state,
      SitePermissions.ALLOW,
      "nothing saved as always allowed"
    );
    await SpecialPowers.spawn(browser, [], () =>
      content.wrappedJSObject.hangUp()
    );
  });
});

add_task(async function closing_the_camera_list_keeps_the_prompt_open() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const prompt = await askForCall(browser);
    const anchor = PopupNotifications.panel.anchorNode;
    Assert.ok(anchor?.isConnected, "the prompt hangs from its header cell");

    // The fake devices give one camera, which the prompt names in a label,
    // so its camera list fires what a list closing on a choice fires.
    const list = document.getElementById("webRTC-selectCamera-menupopup");
    list.dispatchEvent(new Event("popupshowing", { bubbles: true }));
    list.dispatchEvent(new Event("popuphidden", { bubbles: true }));
    // The site controls redraw on the next turn of the main thread.
    await new Promise(resolve => Services.tm.dispatchToMainThread(resolve));

    Assert.ok(anchor.isConnected, "the prompt's header cell stays");
    Assert.ok(BrowserTestUtils.isVisible(prompt), "and the prompt stays open");

    const hidden = BrowserTestUtils.waitForEvent(
      PopupNotifications.panel,
      "popuphidden"
    );
    prompt.secondaryButton.click();
    await within(hidden, 5_000, "the prompt closing");
  });
});

add_task(async function an_answered_prompt_leaves_its_access_keys() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const principal = browser.contentPrincipal;
    for (const kind of ["camera", "microphone"]) {
      SitePermissions.removeFromPrincipal(principal, kind);
    }
    const prompt = await askForCall(browser);
    // Always allow's key, which no menu of the menu bar takes. Off macOS,
    // Alt and a menu's key open that menu, and an open menu bar keeps the
    // keys of whatever runs next.
    const always = prompt.querySelector(".sval-prompt-action-button");
    const key = always.accessKey;
    Assert.ok(key, "Always allow has an access key");
    const hidden = BrowserTestUtils.waitForEvent(
      PopupNotifications.panel,
      "popuphidden"
    );
    prompt.button.click();
    await within(hidden, 5_000, "the prompt closing");
    Assert.equal(await callState(browser), "started", "the page has both");
    Assert.ok(BrowserTestUtils.isHidden(prompt), "the prompt is hidden");

    // The modifiers Gecko reads for a chrome access key: Ctrl on macOS,
    // Alt elsewhere.
    const access = Services.prefs.getIntPref("ui.key.chromeAccess");
    let pressed = false;
    const press = () => (pressed = true);
    always.addEventListener("click", press, { capture: true });
    try {
      Services.focus.clearFocus(window);
      await keyOn(window, key.toLowerCase(), "the window", {
        shiftKey: !!(access & 1),
        ctrlKey: !!(access & 2),
        altKey: !!(access & 4),
        metaKey: !!(access & 8),
      });
      Assert.ok(
        !pressed,
        "its access key leaves the hidden Always allow unpressed"
      );
    } finally {
      always.removeEventListener("click", press, { capture: true });
      await SpecialPowers.spawn(browser, [], () =>
        content.wrappedJSObject.hangUp()
      );
    }
  });
});
