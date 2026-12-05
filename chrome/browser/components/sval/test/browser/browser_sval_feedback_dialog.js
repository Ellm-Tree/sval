/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_feedback_helpers.js */

/**
 * The Send Feedback form's card is Sval's dialog card (`sval-dialog`), its
 * answers and its rows' View `sval-button`s, in one of Sval's popovers
 * (`SvalPopover`), which grows from the footer's button with the popovers'
 * stem and, over a window that shows what is behind it, wears their look
 * (`checkSeeThroughLook`).
 *
 * The window shows what is behind it as it does on macOS, whatever the
 * platform the test runs on.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_feedback_helpers.js",
  this
);

const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);

const COLOR = "blue";
const TRANSPARENCY = 0.5;

add_setup(async function a_window_that_can_see_through() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  const own = Object.getOwnPropertyDescriptor(SvalPanel, "seeThrough");
  SvalPanel.seeThrough = () =>
    SvalColor.seeThroughMaterial("macosx", query => matchMedia(query).matches);
  registerCleanupFunction(() => {
    if (own) {
      Object.defineProperty(SvalPanel, "seeThrough", own);
    } else {
      delete SvalPanel.seeThrough;
    }
    return within(SvalPanel.refresh(), 10_000, "the panel redrawing");
  });
});

/**
 * Gives the Workspace this window shows {@link COLOR} at `transparency`, as
 * its Edit dialog does. The file's end puts the document back.
 *
 * @param {number} transparency
 */
async function tintWindow(transparency) {
  await SvalPanel.engine.mutate({
    kind: "setAppearance",
    id: SvalWindowWorkspace.of(window).id,
    color: COLOR,
    emoji: null,
    transparency,
    now: Date.now(),
  });
  await within(SvalPanel.refresh(), 10_000, "the panel redrawing");
  await TestUtils.waitForCondition(
    () =>
      SvalPanel._tintArgs?.[0] === COLOR &&
      SvalPanel._tintArgs[1] === transparency,
    "the window wears the look"
  );
}

/**
 * Opens the form from the footer's button and waits for its report.
 *
 * @returns {Promise<{form: Element, card: Element, panel: Element}>}
 */
async function openForm() {
  await appDataInTemp();
  atTaskEnd(() => discardFeedbackDraft());
  feedbackButton().click();
  const form = await feedbackShown();
  return {
    form,
    card: form.querySelector(".sval-feedback-box"),
    panel: document.getElementById("sval-feedback-panel"),
  };
}

/**
 * @param {string} css
 * @returns {object} `InspectorUtils.colorToRGBA`'s reading.
 */
function rgba(css) {
  return InspectorUtils.colorToRGBA(css);
}

add_task(async function the_form_is_a_dialog_card_with_sval_buttons() {
  await tintWindow(0);
  const { form, card } = await openForm();
  Assert.equal(card.localName, "sval-dialog", "the card is an sval-dialog");
  Assert.equal(
    form.querySelector(".sval-feedback-title").slot,
    "title",
    "with its title in the card's title"
  );
  Assert.equal(
    form.querySelector(".sval-feedback-context").slot,
    "body",
    "and the context line in its body"
  );
  const { cancel, send } = formParts(form);
  for (const [answer, name, type] of [
    [cancel, "Cancel", "secondary"],
    [send, "Send", "primary"],
  ]) {
    Assert.equal(answer.localName, "sval-button", `${name} is an sval-button`);
    Assert.equal(answer.slot, "actions", `${name} is one of the answers`);
    Assert.equal(answer.type, type, `${name} is ${type}`);
  }
  Assert.ok(
    [...form.querySelectorAll(".sval-feedback-view")].every(
      view => view.localName === "sval-button"
    ),
    "every row's View is an sval-button"
  );
  for (const field of [".sval-feedback-message", ".sval-feedback-email"]) {
    Assert.equal(
      getComputedStyle(form.querySelector(field)).appearance,
      "none",
      `${field} draws no native field`
    );
  }
  const tick = form.querySelector(".sval-feedback-tick");
  Assert.equal(
    getComputedStyle(tick).appearance,
    "none",
    "a row's tick draws no native checkbox"
  );

  cancel.click();
  Assert.ok(await feedbackClosed(), "Cancel closes the form");
});

add_task(async function send_is_busy_while_the_report_goes() {
  await tintWindow(0);
  const { SvalFeedback } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeedback.sys.mjs"
  );
  const { promise: answered, resolve: answer } = Promise.withResolvers();
  const asked = Promise.withResolvers();
  const send = SvalFeedback.send;
  SvalFeedback.send = () => {
    asked.resolve();
    return answered;
  };
  atTaskEnd(() => {
    SvalFeedback.send = send;
  });
  const { form } = await openForm();
  const parts = formParts(form);
  parts.message.focus();
  EventUtils.sendString("Tabs vanish when I switch workspaces.", window);
  await TestUtils.waitForCondition(() => !parts.send.disabled, "Send can go");
  parts.send.click();
  await within(asked.promise, 5_000, "the send starting");
  Assert.ok(parts.send.busy, "Send is busy while the report goes");
  Assert.equal(
    parts.send.shadowRoot.querySelector("button").getAttribute("aria-busy"),
    "true",
    "and says so"
  );
  answer({ ok: true, reference: "F-0042" });
  await TestUtils.waitForCondition(
    () => form.dataset.state === "sent",
    "the report is sent"
  );
  Assert.ok(!parts.send.busy, "Send is no longer busy");
  parts.close.click();
});

add_task(async function the_form_is_one_of_svals_popovers() {
  await tintWindow(TRANSPARENCY);
  watchWindowShapes(window);
  const { panel } = await openForm();
  Assert.ok(panel.hasAttribute("sval-popover"), "the form is a popover");
  Assert.equal(
    panel.getAttribute("sval-stem-side"),
    "right",
    "growing from the right of the button in a panel at the window's left"
  );
  await checkSeeThroughLook(
    panel,
    getComputedStyle(document.documentElement)
      .getPropertyValue("--sval-tint-accent")
      .trim(),
    "the feedback form"
  );
  EventUtils.synthesizeKey("KEY_Escape", {}, window);
  Assert.ok(await feedbackClosed(), "Esc closes it");
});

/**
 * The colour `value` resolves to at `el`.
 *
 * @param {Element} el
 * @param {string} value A colour or `var(--…)`.
 * @returns {object}
 */
function colourAt(el, value) {
  const probe = el.ownerDocument.createElementNS(
    "http://www.w3.org/1999/xhtml",
    "span"
  );
  probe.style.color = value;
  el.append(probe);
  const seen = rgba(getComputedStyle(probe).color);
  probe.remove();
  return seen;
}

/**
 * Checks the message, the email and a tick draw in the form's own colours,
 * and that no rule of Firefox's sheets in the window reaches them.
 *
 * @param {Element} form
 * @param {string} what
 */
async function checkFields(form, what) {
  const { message, email } = formParts(form);
  const tick = form.querySelector(".sval-feedback-tick");
  for (const el of [message, email, tick]) {
    await fieldDrawn(el);
  }
  // A ticked box fills with the action colour; its edge shows unticked.
  tick.checked = false;
  await fieldDrawn(tick);
  // A field under the pointer draws its hover edge, and the pointer rests
  // wherever an earlier file left it, which can be over the form.
  EventUtils.synthesizeMouseAtCenter(gBrowser.selectedBrowser, {
    type: "mousemove",
  });
  Assert.ok(
    [message, email, tick].every(el => !fieldInner(el).matches(":hover")),
    `${what}: the pointer is off the fields`
  );
  const at = (el, prop, locks = []) => {
    // A multiline field's edge is drawn by the box around its textarea,
    // which clips the textarea to the round corners.
    const edgeOnBox = el.hasAttribute("multiline") && prop.startsWith("border");
    const target = edgeOnBox
      ? el.shadowRoot.querySelector(".box")
      : fieldInner(el);
    locks.forEach(l => InspectorUtils.addPseudoClassLock(target, l));
    const seen = rgba(
      getComputedStyle(target, edgeOnBox ? "::after" : null)[prop]
    );
    locks.forEach(l => InspectorUtils.removePseudoClassLock(target, l));
    return seen;
  };
  for (const [el, name] of [
    [message, "the message"],
    [email, "the email"],
  ]) {
    Assert.equal(
      el.localName,
      "sval-field",
      `${what}: ${name} is a sval-field`
    );
    Assert.deepEqual(
      at(el, "backgroundColor"),
      colourAt(form, "var(--sval-pill-bg)"),
      `${what}: ${name} fills with the form's field colour`
    );
    Assert.deepEqual(
      at(el, "borderTopColor"),
      colourAt(form, "var(--sval-pill-border)"),
      `${what}: ${name}'s edge is the form's`
    );
    Assert.deepEqual(
      at(el, "borderTopColor", [":hover"]),
      colourAt(form, "var(--sval-focus)"),
      `${what}: and lights in the form's focus colour under the pointer`
    );
  }
  Assert.equal(
    tick.localName,
    "sval-checkbox",
    `${what}: a tick is a sval-checkbox`
  );
  Assert.deepEqual(
    at(tick, "borderTopColor", [":hover"]),
    colourAt(form, "var(--sval-focus)"),
    `${what}: whose edge lights alike`
  );

  const sheets = InspectorUtils.getAllStyleSheets(document, true).filter(s =>
    /\/(in-content\/common|global)(-shared)?\.css$/.test(s.href ?? "")
  );
  Assert.ok(sheets.length, "the window has Firefox's sheets");
  const looks = () =>
    [message, email, tick].map(el => {
      const cs = getComputedStyle(fieldInner(el));
      return [
        "color",
        "background-color",
        "border-top-color",
        "border-top-width",
        "font-size",
        "font-family",
        "appearance",
        "outline-style",
      ].map(p => cs.getPropertyValue(p));
    });
  const withSheets = looks();
  sheets.forEach(s => (s.disabled = true));
  const without = looks();
  sheets.forEach(s => (s.disabled = false));
  Assert.deepEqual(
    without,
    withSheets,
    `${what}: no rule of Firefox's sheets reaches the fields`
  );
}

add_task(async function the_fields_draw_in_the_forms_colours() {
  for (const [transparency, what] of [
    [0, "solid"],
    [TRANSPARENCY, "see-through"],
  ]) {
    await tintWindow(transparency);
    const { form } = await openForm();
    await checkFields(form, what);
    formParts(form).cancel.click();
    await feedbackClosed();
  }
});
