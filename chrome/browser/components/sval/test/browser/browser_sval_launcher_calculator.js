/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_launcher_home_helpers.js */

/**
 * The answer card (`SvalCalculatorProvider`): a sum, a conversion or a date
 * sum is answered in the list's first row, above the search for what was
 * typed. Enter copies the answer and closes the list with a confirmation,
 * Tab reaches the answer's other forms, which Enter copies instead, text
 * that only ends mid-sum keeps the last answer dimmed, "=" lists the
 * calculations copied, and Home's field draws the same card.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_launcher_home_helpers.js",
  this
);

const { SvalLauncherTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SvalLauncherTestUtils.sys.mjs"
);
SvalLauncherTestUtils.init(this);
const { FormHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/FormHistory.sys.mjs"
);
const { CALCULATOR_FIELD } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCalculatorProvider.sys.mjs"
);

add_setup(failOnConsoleErrors);

add_setup(async function () {
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
  registerCleanupFunction(async () => {
    await SvalLauncherTestUtils.close(window);
    gURLBar.handleRevert();
    await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
  });
});

/**
 * Types `text` into the address bar and answers the rows it shows once
 * their words are in.
 *
 * @param {string} text
 * @returns {Promise<object[]>}
 */
async function rowsFor(text) {
  await within(
    SvalLauncherTestUtils.search(window, text),
    10_000,
    "the address bar's results"
  );
  await TestUtils.waitForCondition(
    () => SvalLauncherTestUtils.shownRows(window).every(row => row.hasItsWords),
    "the rows have their words"
  );
  return SvalLauncherTestUtils.shownRows(window);
}

/**
 * @returns {Promise<string[]>} the calculations kept, newest first.
 */
async function keptCalculations() {
  const entries = await FormHistory.search(["value", "lastUsed"], {
    fieldname: CALCULATOR_FIELD,
  });
  return entries
    .sort((a, b) => b.lastUsed - a.lastUsed)
    .map(entry => entry.value);
}

/**
 * Runs `copy`, and waits for the clipboard to hold `expected` and for the
 * confirmation, which it closes.
 *
 * @param {Function} copy
 * @param {string} expected
 * @returns {Promise<string>} the confirmation's message id.
 */
async function copied(copy, expected) {
  const shown = BrowserTestUtils.waitForEvent(
    window,
    "popupshown",
    false,
    event => event.target.id === "confirmation-hint"
  );
  await within(
    SimpleTest.promiseClipboardChange(expected, copy),
    10_000,
    "the answer on the clipboard"
  );
  const panel = (await within(shown, 10_000, "the confirmation")).target;
  const message = panel.getAttribute("data-message-id");
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the confirmation closing");
  return message;
}

/**
 * A sum's card is the first row and the one Enter takes, under its heading,
 * with the sum echoed, its answer and a whole number's other forms; the
 * search for what was typed follows under a heading of its own.
 */
add_task(async function a_sum_is_answered_in_the_first_row() {
  const [card, search] = await rowsFor("12 * (3 + 4)^2");
  Assert.equal(card.provider, "SvalCalculator", "the card is the first row");
  Assert.ok(card.selected, "and the row Enter takes");
  Assert.equal(card.headingId, "launcher-section-calculator");
  const { answer } = card;
  Assert.equal(answer.expr, "12 × (3 + 4)²", "the sum echoed");
  Assert.equal(answer.value, "588", "its answer");
  Assert.ok(!answer.unfinished, "drawn whole");
  Assert.deepEqual(
    answer.forms.map(f => f.value),
    ["0x24C", "10 0100 1100"],
    "its Hex and Binary forms"
  );
  Assert.ok(search.takesEnter, "the search for what was typed follows");
  Assert.equal(search.headingId, "launcher-section-search");
});

/** A conversion and a date sum have cards of their own kinds. */
add_task(async function conversions_and_dates_have_cards() {
  const [data] = await rowsFor("1.5 gb in mb");
  Assert.equal(data.headingId, "launcher-section-convert");
  Assert.equal(data.answer.value, "1,500");
  Assert.equal(data.answer.unit, "MB");
  const [date] = await rowsFor("today + 7 days");
  Assert.equal(date.headingId, "launcher-section-date");
  Assert.ok(date.answer.value, "the date");
  Assert.equal(date.answer.forms.length, 2, "its ISO and Weeks forms");
});

/** A number on its own, and words, have no card. */
add_task(async function a_number_alone_has_no_card() {
  for (const text of ["255", "moths of the world"]) {
    const rows = await rowsFor(text);
    Assert.ok(
      rows.every(row => row.provider != "SvalCalculator"),
      `"${text}" has no card`
    );
  }
});

/**
 * Enter copies the answer, closes the list with a confirmation, and keeps
 * the sum among the recent calculations.
 */
add_task(async function enter_copies_the_answer() {
  await rowsFor("6 * 7");
  const message = await copied(
    () => keyOn(gURLBar.inputField, "KEY_Enter", "the address bar"),
    "42"
  );
  Assert.equal(message, "launcher-answer-copied", "a confirmation shows");
  Assert.ok(!SvalLauncherTestUtils.isOpen(window), "the list closes");
  await TestUtils.waitForCondition(
    async () => (await keptCalculations())[0] == "6 * 7",
    "the sum is kept"
  );
  gURLBar.handleRevert();
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
});

/**
 * Tab and Shift+Tab move through the card's forms, and Enter copies the
 * form selected. The card's Copy button is the mouse's.
 */
add_task(async function tab_reaches_the_forms() {
  await rowsFor("6 * 7");
  const card = () => SvalLauncherTestUtils.shownRows(window)[0];
  const selectedForms = () =>
    card()
      .answer.forms.filter(f => f.selected)
      .map(f => f.name);

  await keyOn(gURLBar.inputField, "KEY_Tab", "the address bar");
  Assert.deepEqual(selectedForms(), ["form-0"], "Tab reaches Hex");
  await keyOn(gURLBar.inputField, "KEY_Tab", "the address bar");
  Assert.deepEqual(selectedForms(), ["form-1"], "then Binary");
  await keyOn(gURLBar.inputField, "KEY_Tab", "the address bar", {
    shiftKey: true,
  });
  Assert.deepEqual(selectedForms(), ["form-0"], "Shift+Tab goes back");
  await keyOn(gURLBar.inputField, "KEY_Tab", "the address bar");
  Assert.equal(gURLBar.value, "6 * 7", "the field keeps the sum");
  await copied(
    () => keyOn(gURLBar.inputField, "KEY_Enter", "the address bar"),
    "101010"
  );

  // A click copies and leaves the list open, for another form. The card's
  // buttons leave the focus in the field, which Tab reaches them from, so
  // they take none themselves.
  await rowsFor("6 * 7");
  AccessibilityUtils.setEnv({ focusableRule: false });
  await copied(
    () => clickOn(card().button("copy"), "the card's Copy button"),
    "42"
  );
  Assert.ok(SvalLauncherTestUtils.isOpen(window), "the list stays open");
  await copied(
    () => clickOn(card().button("form-1"), "the card's Binary pill"),
    "101010"
  );
  AccessibilityUtils.resetEnv();
  Assert.ok(SvalLauncherTestUtils.isOpen(window), "the list stays open");
  Assert.equal(gURLBar.value, "6 * 7", "the field keeps the sum");
  gURLBar.handleRevert();
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
});

/**
 * Text that ends mid-sum keeps the last answer, dimmed, and text that is no
 * sum shows no card.
 */
add_task(async function an_unfinished_sum_keeps_the_last_answer() {
  let [card] = await rowsFor("12 * 3");
  Assert.equal(card.answer.value, "36");
  [card] = await rowsFor("12 * (3 +");
  Assert.equal(card.provider, "SvalCalculator", "the card stays");
  Assert.ok(card.answer.unfinished, "dimmed");
  Assert.equal(card.answer.value, "36", "with the last answer");
  Assert.equal(card.answer.expr, "12 × (3 +", "under what is typed");
  [card] = await rowsFor("12 * (3 + 1)");
  Assert.ok(!card.answer.unfinished, "a finished sum is drawn whole");
  Assert.equal(card.answer.value, "48");
  const rows = await rowsFor("12 * (hello");
  Assert.ok(
    rows.every(row => row.provider != "SvalCalculator"),
    "no card for what is no sum"
  );
});

/**
 * "=" lists the calculations copied, newest first, and Enter puts one back
 * in the field, which answers it.
 */
add_task(async function equals_lists_recent_calculations() {
  await FormHistory.update({
    op: "add",
    fieldname: CALCULATOR_FIELD,
    value: "2 + 2",
    lastUsed: (Date.now() - 60_000) * 1000,
  });
  await FormHistory.update({
    op: "add",
    fieldname: CALCULATOR_FIELD,
    value: "3 * 3",
    lastUsed: Date.now() * 1000,
  });
  const rows = await rowsFor("=");
  const recent = rows.filter(row => row.provider == "SvalCalculator");
  Assert.deepEqual(
    recent.map(row => row.shownTitle),
    ["3 × 3", "2 + 2"],
    "newest first"
  );
  Assert.equal(recent[0].headingId, "launcher-section-recent-calculations");
  Assert.ok(recent[0].selected, "the newest is the row Enter takes");
  Assert.equal(recent[0].partTexts.action, "= 9", "with its answer");

  await keyOn(gURLBar.inputField, "KEY_Enter", "the address bar");
  await TestUtils.waitForCondition(
    () => gURLBar.value == "3 * 3",
    "the field takes the calculation back"
  );
  await within(
    SvalLauncherTestUtils.answered(window),
    10_000,
    "the list answering it"
  );
  await TestUtils.waitForCondition(
    () => SvalLauncherTestUtils.shownRows(window)[0]?.answer?.value == "9",
    "the card answers it"
  );
  gURLBar.handleRevert();
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
});

/**
 * A mixed number's fraction is drawn as a fraction, its numerator above its
 * denominator, in the echo and in the Fraction pill, in the address bar and
 * in Home's field. A division keeps its ÷, and the fraction keeps its text.
 */
add_task(async function written_fractions_are_drawn() {
  const sum = "9 3/16 + 1/8";
  const shown = {
    expr: "9 3/16 + 1 ÷ 8",
    exprFractions: [{ text: "3/16", raised: true }],
    fraction: "9 5/16",
    fractions: [{ text: "5/16", raised: true }],
  };
  const [card] = await rowsFor(sum);
  const { answer } = card;
  // A decimal's first form is its Fraction (`SvalCalculator`).
  Assert.deepEqual(
    {
      expr: answer.expr,
      exprFractions: answer.exprFractions,
      fraction: answer.forms[0].value,
      fractions: answer.forms[0].fractions,
    },
    shown,
    "the address bar draws the fractions"
  );

  const urlbar = await closeUrlbarWithItems();
  const { tab } = await homeTab();
  const browser = tab.linkedBrowser;
  await typeInHomeField(browser, sum);
  await untilHomeLists(browser, urlbar);
  const home = await SpecialPowers.spawn(browser, [], () => {
    const fractionsIn = el =>
      [...el.querySelectorAll(".sval-fraction")].map(fraction => {
        const [top, , bottom] = fraction.children;
        return {
          text: fraction.textContent,
          raised:
            top.getBoundingClientRect().bottom <
            bottom.getBoundingClientRect().bottom,
        };
      });
    const drawn = content.document.querySelector(".suggestions .sval-answer");
    const expr = drawn.querySelector(".sval-answer-expr");
    const form = drawn.querySelector(".sval-answer-form-value");
    return {
      expr: expr.textContent,
      exprFractions: fractionsIn(expr),
      fraction: form.textContent,
      fractions: fractionsIn(form),
    };
  });
  Assert.deepEqual(home, shown, "Home's field draws them the same");
});

/**
 * Home's field draws the same card as the address bar, Tab reaches its
 * forms, and Enter copies the form selected.
 */
add_task(async function home_shows_the_same_card() {
  await rowsFor("6 * 7");
  const urlbar = await closeUrlbarWithItems();
  const { tab } = await homeTab();
  const browser = tab.linkedBrowser;
  await typeInHomeField(browser, "6 * 7");
  await untilHomeLists(browser, urlbar);

  const drawn = () =>
    SpecialPowers.spawn(browser, [], () => {
      const card = content.document.querySelector(".suggestions .sval-answer");
      return {
        selected: card.getAttribute("aria-selected") == "true",
        expr: card.querySelector(".sval-answer-expr").textContent,
        forms: [...card.querySelectorAll(".sval-answer-form")].map(el => ({
          name: el.dataset.name,
          selected: el.hasAttribute("selected"),
        })),
      };
    });
  const card = await drawn();
  Assert.ok(card.selected, "the card is the row Enter takes");
  Assert.equal(card.expr, "6 × 7", "the sum echoed");
  Assert.deepEqual(
    card.forms.map(f => f.name),
    ["form-0", "form-1"],
    "its forms"
  );

  const selectedForm = async () =>
    (await drawn()).forms.find(f => f.selected)?.name ?? null;
  await keyOn(browser, "KEY_Tab", "the home field");
  await TestUtils.waitForCondition(
    async () => (await selectedForm()) == "form-0",
    "Tab reaches Hex"
  );
  await keyOn(browser, "KEY_Tab", "the home field");
  await TestUtils.waitForCondition(
    async () => (await selectedForm()) == "form-1",
    "Tab reaches Binary"
  );
  // A click copies and leaves the list open, for another form.
  await copied(
    () =>
      SpecialPowers.spawn(browser, [], () =>
        content.document
          .querySelector(".suggestions .sval-answer .sval-answer-form")
          .click()
      ),
    "0x2A"
  );
  Assert.ok(!(await homeList(browser)).hidden, "the field's list stays open");

  await copied(() => keyOn(browser, "KEY_Enter", "the home field"), "101010");
  await TestUtils.waitForCondition(
    async () => (await homeList(browser)).hidden,
    "the field's list closes"
  );
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
});
