/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * First run's language button (translation spec §7): on the introduction's
 * welcome alone, a button named for the language Sval is in opens the list
 * of languages. Choosing one downloads it with the button busy and the
 * frames held, and the dialog is then drawn in it where it stands. With no
 * list, or one language in it, there is no button, and a language that
 * can't be had says so and leaves Sval as it was. The list stays inside a
 * small window.
 *
 * First run is opened with the panel's own actions, so the search step
 * lists the profile's engines, with the languages and the steps' effects
 * replaced by the file's own.
 */

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_first_run_helpers.js */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_first_run_helpers.js",
  this
);

const PSEUDO_PREF = "intl.l10n.pseudo";

/** The languages the opener lists, each by its own name. */
const LANGUAGES = [
  { code: "en-US", name: "English (US)" },
  { code: "de", name: "Deutsch" },
];

/**
 * Opens first run in `win` on its introduction, closed when the task ends.
 *
 * @param {object} actions The language actions, `languages` and
 *   `setLanguage`, either of which may be left out.
 * @param {Window} [win]
 * @returns {Promise<Document>} the dialog's document.
 */
async function openFirstRun(actions, win = window) {
  let doc = null;
  const ended = SvalFirstRun.open(win, {
    actions: {
      ...win.SvalPanel._firstRunActions(),
      // No step writes to the profile.
      apply: async () => {},
      previewWorkspace: async () => {},
      languages: actions.languages,
      setLanguage: actions.setLanguage,
    },
    facts: { importAvailable: false, isDefaultBrowser: true, earlier: {} },
  });
  atTaskEnd(async () => {
    const dialog = win.gDialogBox.dialog;
    if (doc && dialog?._frame?.contentDocument === doc) {
      dialog._frame.contentWindow.close();
    }
    await within(ended, 10_000, "first run closing");
  });
  doc = await firstRunShown(win);
  return doc;
}

/**
 * @param {Document} doc The dialog's document.
 * @returns {Element} the language button's box, with its bar and its line.
 */
const languageBox = doc => doc.querySelector(".sval-fr-language");

/**
 * @param {Document} doc The dialog's document.
 * @returns {Element} the language button.
 */
const languageButton = doc => doc.querySelector(".sval-fr-language-button");

/**
 * @param {Document} doc The dialog's document.
 * @returns {Element} the introduction's Next.
 */
const nextButton = doc => doc.querySelector(".sval-fr-next");

/**
 * @param {Document} doc The dialog's document.
 * @returns {string} the shown step's heading.
 */
const headingOf = doc => shownSection(doc).querySelector("h1").textContent;

/**
 * Waits for the language button to show.
 *
 * @param {Document} doc The dialog's document.
 * @returns {Promise<Element>} the button.
 */
async function languageOffered(doc) {
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(languageBox(doc)),
    "the language button shows"
  );
  return languageButton(doc);
}

/**
 * Presses the language button and waits for its list.
 *
 * @param {Document} doc The dialog's document.
 * @returns {Promise<Element>} the open list.
 */
async function openList(doc) {
  const shown = BrowserTestUtils.waitForEvent(doc, "popupshown");
  await clickOn(languageButton(doc), "the language button");
  return (await within(shown, 10_000, "the list of languages showing")).target;
}

/**
 * Closes the open list with nothing chosen.
 *
 * @param {Element} popup
 */
async function closeList(popup) {
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  popup.hidePopup();
  await within(hidden, 10_000, "the list of languages hiding");
}

/**
 * Chooses the language at `index` of the list, as a press on its row does.
 *
 * @param {Document} doc The dialog's document.
 * @param {number} index
 */
async function chooseLanguage(doc, index) {
  const popup = await openList(doc);
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  await clickOn(
    popup.querySelectorAll(":scope > menuitem")[index],
    "a language in the list"
  );
  await within(hidden, 10_000, "the list of languages hiding");
}

add_task(async function the_welcome_names_the_language_and_lists_the_rest() {
  const doc = await openFirstRun({
    languages: async () => ({ current: "en-US", languages: LANGUAGES }),
  });
  const pill = await languageOffered(doc);
  Assert.equal(
    pill.textContent,
    LANGUAGES[0].name,
    "the button shows the language Sval is in"
  );
  Assert.equal(
    (await accessibleOf(pill.shadowRoot.querySelector("button"))).name,
    LANGUAGES[0].name,
    "and is named by it"
  );
  Assert.ok(pill.title, "with what it is as its tooltip");
  Assert.equal(doc.activeElement, nextButton(doc), "Next keeps the focus");

  const popup = await openList(doc);
  Assert.equal(pill.getAttribute("aria-expanded"), "true", "it says so");
  const items = [...popup.querySelectorAll(":scope > menuitem")];
  Assert.deepEqual(
    items.map(item => item.getAttribute("label")),
    LANGUAGES.map(language => language.name),
    "the list names each language as the opener does"
  );
  Assert.deepEqual(
    items.map(item => item.getAttribute("selected") === "true"),
    [true, false],
    "with Sval's marked"
  );
  await closeList(popup);
  await TestUtils.waitForCondition(
    () => pill.getAttribute("aria-expanded") === "false",
    "the button says its list has closed"
  );

  await clickOn(nextButton(doc), "Next");
  Assert.equal(shownSection(doc).dataset.frame, "1", "the next frame shows");
  Assert.ok(
    BrowserTestUtils.isHidden(languageBox(doc)),
    "which has no language button"
  );
  await press(doc, "skip", STEPS.question);
  Assert.ok(
    BrowserTestUtils.isHidden(languageBox(doc)),
    "and the question has none"
  );
});

add_task(async function choosing_a_language_draws_first_run_in_it_in_place() {
  let current = "en-US";
  const asked = [];
  let report = null;
  const started = Promise.withResolvers();
  const release = Promise.withResolvers();
  // Sval has no second language without a pack, so the letters of every
  // message change instead, and the notice a real change sends is sent.
  atTaskEnd(() => {
    Services.prefs.clearUserPref(PSEUDO_PREF);
    Services.obs.notifyObservers(null, "intl:app-locales-changed");
  });
  const doc = await openFirstRun({
    languages: async () => ({ current, languages: LANGUAGES }),
    setLanguage: async (code, onProgress) => {
      asked.push(code);
      report = onProgress;
      started.resolve();
      await release.promise;
      Services.prefs.setStringPref(PSEUDO_PREF, "accented");
      current = code;
      Services.obs.notifyObservers(null, "intl:app-locales-changed");
    },
  });
  await languageOffered(doc);
  const before = { heading: headingOf(doc), title: doc.title };
  Assert.ok(before.heading && before.title, "the welcome has its words");

  await chooseLanguage(doc, 1);
  await within(started.promise, 10_000, "the language being asked for");
  Assert.deepEqual(asked, ["de"], "the opener is asked for the one chosen");
  Assert.equal(typeof report, "function", "and given a way to say how far");
  const pill = languageButton(doc);
  const bar = languageBox(doc).querySelector('[role="progressbar"]');
  Assert.ok(pill.busy, "the button is busy meanwhile");
  Assert.equal(pill.textContent, LANGUAGES[1].name, "naming the one chosen");
  Assert.ok(nextButton(doc).disabled, "and Next waits");
  Assert.ok(BrowserTestUtils.isVisible(bar), "a bar shows under the button");
  Assert.ok(bar.getAttribute("aria-label"), "which is named");
  report(50, 100);
  Assert.equal(bar.getAttribute("aria-valuenow"), "50", "and fills as told");
  Assert.equal(headingOf(doc), before.heading, "nothing is drawn again yet");

  release.resolve();
  await TestUtils.waitForCondition(
    () =>
      headingOf(doc) !== before.heading &&
      !languageButton(doc).busy &&
      doc.activeElement === languageButton(doc),
    "the welcome is drawn in the language, with focus on the button"
  );
  Assert.notEqual(doc.title, before.title, "the dialog's title changed too");
  Assert.equal(shownStep(doc), STEPS.intro, "the introduction still shows");
  Assert.equal(shownSection(doc).dataset.frame, "0", "on its welcome");
  Assert.equal(
    doc.querySelectorAll(".sval-fr > section").length,
    doc.querySelectorAll(".sval-fr > section[hidden]").length + 1,
    "and one step alone"
  );
  Assert.equal(
    languageButton(doc).textContent,
    LANGUAGES[1].name,
    "the button names the language Sval is in"
  );
  Assert.ok(
    BrowserTestUtils.isHidden(
      languageBox(doc).querySelector('[role="progressbar"]')
    ),
    "the bar is gone"
  );
  Assert.ok(!nextButton(doc).disabled, "and Next can be pressed again");

  await press(doc, "skip", STEPS.question);
  while (shownStep(doc) !== STEPS.search) {
    const from = shownStep(doc);
    await settled(doc);
    await clickOn(button(doc, "continue"), `Continue on ${from}`);
    await TestUtils.waitForCondition(
      () => shownStep(doc) !== from,
      `Continue from ${from}`
    );
  }
  const engines = await SvalPanel._firstRunEngines();
  await TestUtils.waitForCondition(
    () => shownSection(doc).querySelectorAll(".sval-fr-option").length,
    "the search step lists its engines"
  );
  Assert.deepEqual(
    [...shownSection(doc).querySelectorAll(".sval-fr-option")].map(
      row => row.value
    ),
    engines.map(engine => engine.id),
    "each engine is listed once, in the panel's order"
  );
});

/**
 * Checks that first run has no language button and moves through its
 * introduction as it does without one.
 *
 * @param {?Function} languages The opener's `languages`, or null for an
 *   opener that has none.
 */
async function checkNoButton(languages) {
  const answered = Promise.withResolvers();
  const doc = await openFirstRun({
    languages:
      languages &&
      (async () => {
        try {
          return await languages();
        } finally {
          answered.resolve();
        }
      }),
  });
  if (languages) {
    await within(answered.promise, 10_000, "the opener answering");
  }
  // The page draws the button, or leaves it out, in the task of the
  // answer.
  await settled(doc);
  Assert.ok(
    BrowserTestUtils.isHidden(languageBox(doc)),
    "there is no language button"
  );
  Assert.equal(doc.activeElement, nextButton(doc), "Next has the focus");
  Assert.ok(!nextButton(doc).disabled, "and can be pressed");
  await clickOn(nextButton(doc), "Next");
  Assert.equal(shownSection(doc).dataset.frame, "1", "the next frame shows");
  await press(doc, "skip", STEPS.question);
  await closeFirstRun(doc);
}

/**
 * Closes first run before the task ends, so the task can open it again.
 *
 * @param {Document} doc The dialog's document.
 */
async function closeFirstRun(doc) {
  const dialog = gDialogBox.dialog;
  doc.defaultView.close();
  await TestUtils.waitForCondition(
    () => gDialogBox.dialog !== dialog,
    "first run closes"
  );
}

add_task(async function without_languages_to_choose_there_is_no_button() {
  info("An opener that lists no languages");
  await checkNoButton(null);

  info("A list that can't be had");
  await checkNoButton(async () => {
    throw new Error("offline");
  });

  info("A list of one language");
  await checkNoButton(async () => ({
    current: "en-US",
    languages: LANGUAGES.slice(0, 1),
  }));
});

add_task(
  async function a_language_that_cant_be_had_leaves_first_run_as_it_was() {
    const doc = await openFirstRun({
      languages: async () => ({ current: "en-US", languages: LANGUAGES }),
      setLanguage: async () => {
        throw new Error("offline");
      },
    });
    const pill = await languageOffered(doc);
    const line = languageBox(doc).querySelector(".sval-fr-language-failed");
    const before = { heading: headingOf(doc), title: doc.title };
    Assert.equal(line.textContent, "", "nothing has gone wrong yet");

    await chooseLanguage(doc, 1);
    await TestUtils.waitForCondition(
      () => line.textContent,
      "the line under the button says the language could not be had"
    );
    Assert.ok(line.textContent.includes(LANGUAGES[1].name), "naming it");
    Assert.equal(line.getAttribute("role"), "alert", "and is read out");
    Assert.ok(BrowserTestUtils.isVisible(line), "where the user sees it");
    Assert.ok(!pill.busy, "the button is no longer busy");
    Assert.equal(pill.textContent, LANGUAGES[0].name, "and names Sval's own");
    Assert.equal(headingOf(doc), before.heading, "the welcome reads as it did");
    Assert.equal(doc.title, before.title, "and so does the title");
    Assert.ok(!nextButton(doc).disabled, "Next can be pressed again");
    Assert.equal(shownSection(doc).dataset.frame, "0", "from the welcome");

    const popup = await openList(doc);
    Assert.equal(
      line.textContent,
      "",
      "opening the list again clears the line"
    );
    Assert.equal(
      popup
        .querySelector(':scope > menuitem[selected="true"]')
        .getAttribute("label"),
      LANGUAGES[0].name,
      "and Sval's own language is still the one marked"
    );
    await closeList(popup);
  }
);

add_task(async function the_list_stays_inside_a_small_window() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  // The panel starts after the window opens (`SvalWindow.delayedStartup`),
  // and its start restores the window's workspace and lands on a tab of it.
  await within(win.SvalPanel.started, 40_000, "its panel's startup");
  await resizeWindow(win, 700, 720);
  // More languages than the window has room for.
  const many = Array.from({ length: 40 }, (_, i) => ({
    code: i ? `x-${i}` : "en-US",
    name: `Language ${i}`,
  }));
  const doc = await openFirstRun(
    { languages: async () => ({ current: "en-US", languages: many }) },
    win
  );
  await languageOffered(doc);
  const popup = await openList(doc);
  // The popup's window keeps room for the drawn shadow past the list's
  // edge, as its negative margin.
  const rect = popup.getOuterScreenRect();
  const room =
    -parseFloat(doc.defaultView.getComputedStyle(popup).marginLeft) || 0;
  const list = {
    left: rect.left + room,
    top: rect.top + room,
    right: rect.right - room,
    bottom: rect.bottom - room,
  };
  const frame = {
    left: win.mozInnerScreenX,
    top: win.mozInnerScreenY,
    right: win.mozInnerScreenX + win.innerWidth,
    bottom: win.mozInnerScreenY + win.innerHeight,
  };
  const inside = (inner, outer) => inner >= outer || lengthsMatch(inner, outer);
  Assert.ok(
    inside(list.left, frame.left) &&
      inside(list.top, frame.top) &&
      inside(frame.right, list.right) &&
      inside(frame.bottom, list.bottom),
    `the list ${JSON.stringify(list)} is inside its window ${JSON.stringify(frame)}`
  );
  const last = popup.querySelector(":scope > menuitem:last-of-type");
  Assert.greater(
    last.getBoundingClientRect().bottom,
    popup.getBoundingClientRect().bottom,
    "what does not fit is scrolled to"
  );
  await closeList(popup);
});
