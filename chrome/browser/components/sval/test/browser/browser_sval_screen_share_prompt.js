/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The screen sharing prompt asks one question and answers it with Don't
 * allow or Allow, with no checkbox and no menu of other answers. Don't allow
 * saves nothing, so the site's next request asks again.
 */

const CALL_PAGE = ROOT + "sval_capture_page.html";
const L10N = new Localization(["browser/webrtcIndicator.ftl"], true);

function labelOf(id) {
  const [msg] = L10N.formatMessagesSync([{ id }]);
  return msg.attributes.find(attr => attr.name == "label").value;
}

/**
 * Asks to share the screen, from a click as a site would, and waits for the
 * prompt.
 *
 * @param {Element} browser
 * @returns {Promise<Element>} The prompt's popupnotification.
 */
async function askToShareScreen(browser) {
  const shown = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popupshown"
  );
  await SpecialPowers.spawn(browser, [], () => {
    content.wrappedJSObject.state = "idle";
    content.document.notifyUserGestureActivation();
    content.wrappedJSObject.shareScreen();
  });
  await within(shown, 10_000, "the screen sharing prompt");
  return PopupNotifications.panel.firstElementChild;
}

function shareState(browser) {
  return SpecialPowers.spawn(browser, [], async () => {
    await ContentTaskUtils.waitForCondition(
      () => content.wrappedJSObject.state !== "idle",
      "the page has its answer"
    );
    return content.wrappedJSObject.state;
  });
}

async function dontAllow(prompt) {
  const hidden = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popuphidden"
  );
  prompt.secondaryButton.click();
  await within(hidden, 5_000, "the prompt closing");
}

add_task(async function prompt_asks_one_question() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const prompt = await askToShareScreen(browser);
    Assert.equal(
      prompt.notification.id,
      "webRTC-shareDevices",
      "the prompt asks for the screen"
    );
    Assert.equal(
      prompt.notification.message,
      L10N.formatValueSync("webrtc-allow-share-screen", { origin: "<>" }),
      "the prompt asks whether to share"
    );
    Assert.equal(
      prompt.secondaryButton.label,
      labelOf("webrtc-action-dont-allow"),
      "it answers Don't allow"
    );
    Assert.ok(
      prompt.hasAttribute("dropmarkerhidden"),
      "with no menu of other answers"
    );
    Assert.ok(!BrowserTestUtils.isVisible(prompt.checkbox), "and no checkbox");

    Assert.equal(
      prompt.button.label,
      labelOf("webrtc-action-allow"),
      "or Allow"
    );
    Assert.equal(
      await SpecialPowers.spawn(
        browser,
        [],
        () => content.wrappedJSObject.state
      ),
      "idle",
      "the page waits for the answer"
    );

    await dontAllow(prompt);
    Assert.equal(
      await shareState(browser),
      "NotAllowedError",
      "the page is refused"
    );
  });
});

add_task(async function dont_allow_saves_nothing() {
  await BrowserTestUtils.withNewTab(CALL_PAGE, async browser => {
    const principal = browser.contentPrincipal;
    await dontAllow(await askToShareScreen(browser));
    Assert.equal(await shareState(browser), "NotAllowedError", "refused");
    Assert.equal(
      SitePermissions.getForPrincipal(principal, "screen", browser).state,
      SitePermissions.UNKNOWN,
      "nothing saved for the site"
    );

    await dontAllow(await askToShareScreen(browser));
    Assert.equal(
      await shareState(browser),
      "NotAllowedError",
      "the next request asks again"
    );
  });
});
