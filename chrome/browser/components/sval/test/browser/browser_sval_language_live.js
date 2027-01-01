/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Changing Sval's language changes the text of an open window at once:
 * nothing the window shows or holds ready stays in the language it had.
 *
 * The language changed to is Fluent's accented one (`intl.l10n.pseudo`),
 * which rewrites every letter of every message, so text that reads the same
 * afterwards was not read again. A real pack would leave that unknown: a
 * message the pack lacks falls back to English.
 */

const { onLanguageChange } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);

const WORDED = ["label", "tooltiptext", "aria-label", "title", "placeholder"];

/**
 * Text that is the user's or the page's, or that no language changes: it is
 * the same in every language.
 *
 * @param {string} value
 * @returns {boolean}
 */
function sameInEveryLanguage(value) {
  return (
    !/\p{L}{2}/u.test(value) ||
    // A message made of nothing but values: a name, an address, a key.
    /^(about:|https?:|chrome:|data:)/.test(value) ||
    value === BRAND ||
    value === "JavaScript"
  );
}

const BRAND = Services.strings
  .createBundle("chrome://branding/locale/brand.properties")
  .GetStringFromName("brandShortName");

/**
 * @param {Document} doc
 * @returns {Map<Node, Map<string, string>>} Every worded attribute and text
 *   node of the document, shadow trees and anonymous content included.
 */
function wordsOf(doc) {
  const words = new Map();
  const visit = node => {
    if (node.nodeType === Node.TEXT_NODE) {
      const value = node.data.trim();
      if (value && !sameInEveryLanguage(value)) {
        words.set(node, new Map([["text", value]]));
      }
      return;
    }
    if (node.nodeType !== Node.ELEMENT_NODE) {
      return;
    }
    // A page in a tab has its own tests, and a script's or a style's text
    // is no wording.
    if (["browser", "script", "style"].includes(node.localName)) {
      return;
    }
    // Worded from a `.properties` file, which the accented language leaves
    // as it is.
    if (node.id === "paste-and-go") {
      return;
    }
    // The developer tools fill this menu once they have started, from
    // `.properties` files of their own.
    if (node.id === "menuWebDeveloperPopup") {
      return;
    }
    // A tooltip and the status line show a page's words, and a row on its
    // way out is no row to draw again.
    if (
      node.localName === "tooltip" ||
      node.id === "statuspanel" ||
      node.classList.contains("sval-row-leaving")
    ) {
      return;
    }
    // What is put away is drawn again as it is next shown, which each
    // surface's own test checks. A closed menu is read all the same: one
    // built once would open in the language it was built in.
    if (!node.closest("menupopup") && !node.checkVisibility()) {
      return;
    }
    const own = new Map();
    for (const name of WORDED) {
      const value = node.getAttribute(name);
      if (value && !sameInEveryLanguage(value)) {
        own.set(name, value);
      }
    }
    if (own.size) {
      words.set(node, own);
    }
    for (const child of InspectorUtils.getChildrenForNode(node, true, false)) {
      visit(child);
    }
  };
  visit(doc.documentElement);
  return words;
}

/**
 * @param {Node} node
 * @returns {string} Where the node is, for a failure's message.
 */
function placeOf(node) {
  const names = [];
  for (
    let at = node.nodeType === Node.TEXT_NODE ? node.parentNode : node;
    at && names.length < 4;
    at = at.parentNode ?? at.host
  ) {
    if (at.nodeType === Node.ELEMENT_NODE) {
      names.unshift(
        at.localName +
          (at.id ? `#${at.id}` : "") +
          (at.dataset?.l10nId ? `{${at.dataset.l10nId}}` : "") +
          (at.classList?.length ? `.${[...at.classList].join(".")}` : "")
      );
    }
  }
  return names.join(" > ");
}

add_task(async function a_window_follows_a_language_change() {
  // A window of the task's own: the harness's window holds the menus the
  // files before this one opened, which are filled again as they next open.
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  await within(win.SvalPanel.started, 10_000, "the window's panel");
  const { document } = win;
  await within(document.l10n.ready, 10_000, "the window's text");
  await within(document.l10n.translateRoots(), 10_000, "its first reading");
  const before = wordsOf(document);
  Assert.greater(before.size, 50, "the window has wording to follow");

  // Held here, since the redraws are held weakly by their owner.
  const owner = {};
  const redrawn = new Promise(resolve => onLanguageChange(owner, resolve));
  await SpecialPowers.pushPrefEnv({
    set: [["intl.l10n.pseudo", "accented"]],
  });
  await within(redrawn, 10_000, "the redraws");
  // Gecko translates its own markup again in a later turn.
  await within(document.l10n.translateRoots(), 10_000, "Gecko's own text");

  const stale = [];
  for (const [node, own] of before) {
    if (!node.isConnected) {
      continue;
    }
    for (const [name, value] of own) {
      const now = name === "text" ? node.data.trim() : node.getAttribute(name);
      if (now === value) {
        stale.push(`${placeOf(node)} [${name}] ${value}`);
      }
    }
  }
  Assert.deepEqual(stale, [], "no text of the window kept its language");
  Assert.ok(
    document.getElementById("sval-menu-favorite-page"),
    "and the Favorites menu keeps the item it always has"
  );
});
