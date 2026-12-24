/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Text typed into a rich text editor, an element the page makes editable,
 * comes back when its closed tab is reopened, as a text area's does
 * (`SessionStoreUtils::CollectFormData`, `SetElementAsString`).
 */

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const TYPED_PAGE = ROOT + "sval_typed_text.html";

/**
 * Types `keys` into the element `id` of `tab`'s page with the keyboard, at
 * the end of its text. Each item is a string to type or a `KEY_` name.
 *
 * @param {object} tab
 * @param {string} id
 * @param {string[]} keys
 */
async function typeIntoPage(tab, id, keys) {
  await SpecialPowers.spawn(tab.linkedBrowser, [id], which => {
    const editor = content.document.getElementById(which);
    editor.focus();
    content.getSelection().selectAllChildren(editor);
    content.getSelection().collapseToEnd();
  });
  for (const key of keys) {
    if (key.startsWith("KEY_")) {
      await keyOn(tab.linkedBrowser, key, "the page's editor");
    } else {
      EventUtils.sendString(key);
    }
  }
}

/**
 * Waits until the element `id` of `tab`'s page shows `text`: key presses
 * reach the page apart from the session store's flush, so a flush sent at
 * once can find the typing half done.
 *
 * @param {object} tab
 * @param {string} id
 * @param {string} text
 */
async function pageShows(tab, id, text) {
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        tab.linkedBrowser,
        [id, text],
        (which, want) =>
          content.document.getElementById(which).innerText.trim() === want
      ),
    `the page shows what was typed into ${id}`
  );
}

/**
 * The saved form data of `tab`'s page, keyed by element id, once the
 * session store has collected the page.
 *
 * @param {object} tab
 * @returns {Promise<object>}
 */
async function savedFields(tab) {
  await within(
    TabStateFlusher.flush(tab.linkedBrowser),
    10_000,
    "the session store collecting the page"
  );
  return JSON.parse(SvalSessionStore.getTabState(tab)).formdata?.id ?? {};
}

/**
 * @returns {Promise<object>} a new tab showing the typed-text page.
 */
function openTypedPage() {
  return within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, TYPED_PAGE),
    10_000,
    "the page opening"
  );
}

add_task(async function a_rich_editors_text_comes_back_on_reopen() {
  const tab = await openTypedPage();
  // Each editor's typing lands before the focus moves to the next.
  await typeIntoPage(tab, "editor", ["Line one", "KEY_Enter", "Line two"]);
  await pageShows(tab, "editor", "Line one\nLine two");
  await typeIntoPage(tab, "written", [" Typed after it."]);
  await pageShows(tab, "written", "The page wrote this. Typed after it.");
  const saved = await savedFields(tab);
  Assert.equal(
    saved.editor,
    "Line one\nLine two",
    "the editor's text is saved with its line breaks"
  );
  Assert.equal(
    saved.written,
    "The page wrote this. Typed after it.",
    "an editor the page filled is saved once typed into"
  );

  BrowserTestUtils.removeTab(tab);
  const reopened = SvalSessionStore.undoCloseTab(window, 0);
  await within(
    BrowserTestUtils.browserLoaded(reopened.linkedBrowser),
    10_000,
    "the reopened page loading"
  );
  const read = () =>
    SpecialPowers.spawn(reopened.linkedBrowser, [], () => ({
      editor: content.document.getElementById("editor").innerText,
      written: content.document.getElementById("written").textContent,
    }));
  await TestUtils.waitForCondition(
    async () => (await read()).editor.includes("Line two"),
    "the editor's text comes back"
  );
  const back = await read();
  Assert.equal(back.editor, "Line one\nLine two", "with its line breaks");
  Assert.equal(
    back.written,
    "The page wrote this.",
    "an editor the page filled keeps the page's text"
  );
  BrowserTestUtils.removeTab(reopened);
});

add_task(async function an_editor_nobody_typed_in_saves_nothing() {
  const tab = await openTypedPage();
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.document.getElementById("editor").textContent = "Set by the page.";
    const note = content.document.getElementById("note");
    note.value = "x";
    note.dispatchEvent(new content.InputEvent("input", { bubbles: true }));
  });
  const saved = await savedFields(tab);
  Assert.equal(saved.note, "x", "the text area's text is saved");
  Assert.ok(
    !("editor" in saved) && !("written" in saved),
    "editors only the page filled are left out"
  );
  BrowserTestUtils.removeTab(tab);
});

add_task(async function an_emptied_editor_saves_nothing() {
  const tab = await openTypedPage();
  await typeIntoPage(tab, "editor", ["ab"]);
  // The editor starts empty, so its text shows before it is emptied.
  await pageShows(tab, "editor", "ab");
  await typeIntoPage(tab, "editor", ["KEY_Backspace", "KEY_Backspace"]);
  await pageShows(tab, "editor", "");
  const saved = await savedFields(tab);
  Assert.ok(!("editor" in saved), "the emptied editor is left out");
  BrowserTestUtils.removeTab(tab);
});
