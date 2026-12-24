/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_feedback_helpers.js */

/**
 * The Send Feedback form (feedback spec §2, §4, §5): the footer's button
 * opens it, a short message cannot be sent, a send shows its reference, a
 * failed send keeps everything and sends again, Esc keeps the draft and
 * Cancel drops it, and Help › Send Feedback… and the About dialog's link
 * open it too. Sends go to a collector on localhost.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_feedback_helpers.js",
  this
);

/**
 * Types `text` into the form's message, as a person does.
 *
 * @param {Element} form
 * @param {string} text
 */
function typeMessage(form, text) {
  const { message } = formParts(form);
  message.focus();
  // focus() selects what the message holds, and a person
  // typing on adds to it.
  message.setSelectionRange(message.value.length, message.value.length);
  EventUtils.sendString(text, window);
}

add_task(async function the_button_opens_the_form() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  const button = feedbackButton();
  Assert.ok(button.title, "the button says what it does");
  button.click();
  const form = await feedbackShown();
  Assert.ok(
    BrowserTestUtils.isVisible(form.querySelector(".sval-feedback-title")),
    "the form opens"
  );
  const { message, context, cancel, send } = formParts(form);
  Assert.equal(document.activeElement, message, "with the message focused");
  Assert.equal(
    cancel.getBoundingClientRect().top,
    send.getBoundingClientRect().top,
    "Cancel and Send are side by side"
  );
  Assert.ok(context.hidden, "and no context line");
  const about = form.querySelector('[data-part="about"]');
  Assert.ok(
    about.querySelector(".sval-feedback-tag:not(.sval-feedback-tag-sent)") &&
      !about.querySelector(".sval-feedback-tick"),
    "the build and system row is always sent"
  );
  checkGrowsFromButton("left");

  // The report arrives after the form opens, and the form would change size
  // under it.
  const meta = form.querySelector(".sval-feedback-list-meta");
  const tall = () => form.getBoundingClientRect().height;
  const filled = meta.textContent;
  const withReport = tall();
  Assert.ok(filled, "the list says how much will be sent");
  meta.textContent = "";
  Assert.equal(tall(), withReport, "the form is as tall before it knows");
  meta.textContent = filled;

  const { email } = formParts(form);
  for (const [field, multiline] of [
    [message, true],
    [email, false],
  ]) {
    await fieldDrawn(field);
    const acc = await accessibleOf(fieldInner(field));
    Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_ENTRY, "a text field");
    Assert.ok(acc.name, "with a name");
    const state = {};
    const extra = {};
    acc.getState(state, extra);
    Assert.equal(
      !!(extra.value & Ci.nsIAccessibleStates.EXT_STATE_MULTI_LINE),
      multiline,
      `${multiline ? "taking" : "not taking"} more than one line`
    );
  }
  Assert.equal(fieldInner(email).type, "email", "the email is an email field");

  Assert.ok(send.disabled, "an empty message can't be sent");
  typeMessage(form, "123456789");
  Assert.ok(send.disabled, "nor one under 10 characters");
  typeMessage(form, "0");
  Assert.ok(!send.disabled, "10 characters can");

  button.click();
  Assert.ok(await feedbackClosed(), "the button again closes it");
});

add_task(async function esc_keeps_the_draft_and_cancel_drops_it() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  feedbackButton().click();
  let form = await feedbackShown();
  typeMessage(form, "Sync stopped after I moved the folder.");
  const tick = form.querySelector(".sval-feedback-tick:not(:disabled)");
  const tickedAtFirst = tick.checked;
  tick.click();
  const part = tick.closest(".sval-feedback-row").dataset.part;

  EventUtils.synthesizeKey("KEY_Escape", {}, window);
  Assert.ok(await feedbackClosed(), "Esc closes the form");
  Assert.equal(
    document.activeElement,
    feedbackButton(),
    "and the focus goes back to the button"
  );

  feedbackButton().click();
  form = await feedbackShown();
  Assert.equal(
    formParts(form).message.value,
    "Sync stopped after I moved the folder.",
    "the message is kept"
  );
  Assert.equal(
    form.querySelector(`[data-part="${part}"] .sval-feedback-tick`).checked,
    !tickedAtFirst,
    "and so is the tick"
  );

  formParts(form).cancel.click();
  Assert.ok(await feedbackClosed(), "Cancel closes it");
  feedbackButton().click();
  form = await feedbackShown();
  Assert.equal(formParts(form).message.value, "", "and drops the draft");
});

add_task(async function a_send_shows_its_reference() {
  await appDataInTemp();
  const server = await feedbackServer();
  atTaskEnd(() => discardFeedbackDraft());
  feedbackButton().click();
  const form = await feedbackShown();
  typeMessage(form, "The panel is lovely, thanks.");
  const parts = formParts(form);
  parts.send.click();
  await TestUtils.waitForCondition(
    () => form.dataset.state === "sent",
    "the report is sent"
  );
  Assert.equal(server.received, 1, "in one request");
  Assert.stringContains(
    parts.reference.textContent,
    "F-0042",
    "the form shows the reference"
  );
  Assert.equal(document.activeElement, parts.close, "Close is focused");
  parts.close.click();
  Assert.ok(await feedbackClosed(), "Close closes it");

  feedbackButton().click();
  await feedbackShown();
  Assert.equal(parts.message.value, "", "a sent message is not kept");
});

add_task(async function a_failed_send_keeps_the_form_and_sends_again() {
  await appDataInTemp();
  const server = await feedbackServer();
  server.status = 500;
  atTaskEnd(() => discardFeedbackDraft());
  feedbackButton().click();
  const form = await feedbackShown();
  typeMessage(form, "Tabs vanish when I switch workspaces.");
  const tick = form.querySelector(".sval-feedback-tick:not(:disabled)");
  const part = tick.closest(".sval-feedback-row").dataset.part;
  tick.click();
  const ticked = tick.checked;
  const parts = formParts(form);
  parts.send.click();
  await TestUtils.waitForCondition(
    () => form.dataset.state === "failed",
    "the send fails"
  );
  Assert.equal(
    parts.failure.dataset.cause,
    "server",
    "the form says the server failed"
  );
  Assert.ok(
    parts.failure
      .querySelector(".sval-feedback-failure-body")
      .textContent.includes("500"),
    "with its answer"
  );
  Assert.equal(
    parts.message.value,
    "Tabs vanish when I switch workspaces.",
    "the message is kept"
  );
  Assert.equal(
    form.querySelector(`[data-part="${part}"] .sval-feedback-tick`).checked,
    ticked,
    "and the ticks"
  );
  Assert.ok(
    BrowserTestUtils.isVisible(parts.send) && !parts.send.disabled,
    "Send Again is offered"
  );

  server.status = 200;
  parts.send.click();
  await TestUtils.waitForCondition(
    () => form.dataset.state === "sent",
    "Send Again sends"
  );
  Assert.stringContains(parts.reference.textContent, "F-0042");
  parts.close.click();
});

add_task(async function a_report_that_cannot_be_built_says_so_and_retries() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  const { SvalFeedback } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeedback.sys.mjs"
  );
  const collect = SvalFeedback.collect;
  SvalFeedback.collect = async () => {
    throw new Error("the report cannot be built");
  };
  atTaskEnd(() => {
    SvalFeedback.collect = collect;
  });
  feedbackButton().click();
  await TestUtils.waitForCondition(
    () =>
      feedbackOpen() &&
      feedbackForm().querySelector(".sval-feedback-failure:not([hidden])"),
    "the form shows the failure"
  );
  const form = feedbackForm();
  const parts = formParts(form);
  Assert.equal(
    parts.failure.dataset.cause,
    "collect",
    "the form says the report could not be gathered"
  );
  typeMessage(form, "Tabs vanish when I switch workspaces.");
  Assert.ok(parts.send.disabled, "Send waits for a report");

  SvalFeedback.collect = collect;
  parts.failure.querySelector(".sval-feedback-retry").click();
  await feedbackShown();
  Assert.ok(parts.failure.hidden, "Try Again builds the report");
  Assert.ok(!parts.send.disabled, "and Send can go");
});

add_task(async function view_shows_a_crash_files_annotations() {
  const { pending } = await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  const id = "0b1c2d3e-4f50-4617-8899-aabbccddeeff";
  await IOUtils.write(
    PathUtils.join(pending, `${id}.dmp`),
    new Uint8Array([0x4d, 0x44, 0x4d, 0x50, ...new Array(60).fill(0)])
  );
  await IOUtils.writeJSON(PathUtils.join(pending, `${id}.extra`), {
    ProductName: "Sval",
    Version: "0.2.0",
    BuildID: "20261022000000",
    ProcessType: "content",
    CrashTime: String(Math.floor(Date.now() / 1000)),
    URL: "https://url-marker.example/",
  });

  feedbackButton().click();
  const form = await feedbackShown();
  const row = form.querySelector(`.sval-feedback-row[data-part="crash:${id}"]`);
  Assert.ok(row, "the crash file has its row");
  row.querySelector(".sval-feedback-view").click();
  const shown = await TestUtils.waitForCondition(
    () => form.querySelector(".sval-feedback-crash .sval-feedback-text"),
    "the crash file's view shows its annotations"
  );
  Assert.ok(
    shown.textContent.includes('"ProcessType": "content"'),
    "View shows the annotations sent with the snapshot"
  );
  Assert.ok(
    !shown.textContent.includes("url-marker"),
    "and they hold no page address, as sent"
  );
});

add_task(async function help_menu_opens_the_form() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  const item = document.getElementById("sval-help-send-feedback");
  Assert.ok(item.getAttribute("label"), "Help offers it");
  Assert.equal(item.parentNode.id, "menu_HelpPopup", "in the Help menu");
  item.doCommand();
  const form = await feedbackShown();
  Assert.ok(formParts(form).context.hidden, "with no context");
});

add_task(async function about_dialogs_link_opens_the_form() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  const opened = BrowserTestUtils.domWindowOpenedAndLoaded(
    null,
    win => win.document.documentElement.id == "aboutDialog"
  );
  openAboutDialog();
  const about = await within(opened, 10_000, "the About dialog opening");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(about), 10_000, "the dialog closing")
  );
  const link = about.document.getElementById("submit-feedback");
  await TestUtils.waitForCondition(
    () => link.textContent,
    "the link has its label"
  );
  link.click();
  const form = await feedbackShown();
  Assert.ok(formParts(form).context.hidden, "with no context");
});

/**
 * Checks the open form's popover grows from the footer's button with its
 * stem, on the side away from the window's edge the panel stands at
 * (`side`), its body past the button.
 *
 * @param {string} side The panel's side, `left` or `right`.
 */
function checkGrowsFromButton(side) {
  const popup = document.getElementById("sval-feedback-panel");
  const away = side == "left" ? "right" : "left";
  Assert.equal(
    popup.getAttribute("sval-stem-side"),
    away,
    `the popover grows from the button's ${away} side`
  );
  const button = feedbackButton().getBoundingClientRect();
  const left = window.mozInnerScreenX + button.left;
  const right = window.mozInnerScreenX + button.right;
  const body = popup.getOuterScreenRect();
  Assert.ok(
    side == "left" ? body.right > right : body.left < left,
    `and its body stands past the button on the ${away}`
  );
}

/**
 * Opens the form from the column's button with the toolbar in the panel and
 * the panel on `side`, and checks it grows from the button on the other side.
 *
 * @param {string} side
 */
async function checkGrowsFromColumnButton(side) {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.toolbar.inPanel", true]],
  });
  atTaskEnd(() => SpecialPowers.popPrefEnv());
  await SvalPanel.placePanel(side);
  atTaskEnd(() => SvalPanel.placePanel("left"));
  SvalPanel._setPanelWidth(48);
  atTaskEnd(() => SvalPanel._setPanelWidth(null));
  const button = feedbackButton();
  // The column's padding comes with its attribute, after the panel's width,
  // and the panel slides to its side.
  const panel = document.getElementById("sval-panel-container");
  await TestUtils.waitForCondition(
    () =>
      panel.hasAttribute("sval-column") &&
      !panel.getAnimations({ subtree: true }).length &&
      BrowserTestUtils.isVisible(button) &&
      button.getBoundingClientRect().width == 36,
    "the button in the column"
  );
  button.click();
  await feedbackShown();
  checkGrowsFromButton(side);
}

add_task(async function it_grows_from_the_columns_button_on_the_left() {
  await checkGrowsFromColumnButton("left");
});

add_task(async function it_grows_from_the_columns_button_on_the_right() {
  await checkGrowsFromColumnButton("right");
});
