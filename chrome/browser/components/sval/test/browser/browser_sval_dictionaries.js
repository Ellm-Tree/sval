/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A dictionary add-on, as Mozilla's catalog serves them, spell checks pages
 * once it is installed: a word its language misspells is underlined in a
 * text field, the field's menu offers the dictionary's words and lists its
 * language, Settings' Spell check section lists it with Remove and offers
 * more dictionaries, the add-ons page lists it under Dictionaries, and
 * removing it in Settings takes its language away.
 */

ChromeUtils.defineESModuleGetters(this, {
  AboutAddonsTestUtils:
    "resource://testing-common/AboutAddonsTestUtils.sys.mjs",
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
});

const ID = "nl-test@dictionaries.sval.test";
const LANG = "nl";

/** A Dutch field: two words the dictionary holds, and one it misspells. */
const DUTCH_FIELD = `data:text/html,<textarea id=field lang=${LANG}>fiets fietss huis</textarea>`;

const spellCheck = Cc["@mozilla.org/spellchecker/engine;1"].getService(
  Ci.mozISpellCheckingEngine
);

let dictionary = null;

add_setup(async function () {
  failOnConsoleErrors();
  Assert.ok(
    !spellCheck.getDictionaryList().includes(LANG),
    "Sval starts without the language"
  );
  // The add-on's layout is the one Mozilla's dictionaries ship
  // (`Dictionary.startup` in Extension.sys.mjs reads the `.aff` beside each
  // `.dic`).
  const xpi = ExtensionTestCommon.generateXPI({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      dictionaries: { [LANG]: `dictionaries/${LANG}.dic` },
    },
    files: {
      [`dictionaries/${LANG}.aff`]: "SET UTF-8\nTRY esianrtolcdugmphbyfvkwz\n",
      [`dictionaries/${LANG}.dic`]: "3\nfiets\nhuis\nboek\n",
    },
  });
  registerCleanupFunction(async () => {
    const left = await within(
      AddonManager.getAddonByID(ID),
      5_000,
      "the dictionary's lookup"
    );
    if (left) {
      await within(left.uninstall(), 10_000, "the dictionary's removal");
    }
  });
  const install = await within(
    AddonManager.getInstallForFile(xpi),
    10_000,
    "the install's start"
  );
  dictionary = await within(install.install(), 15_000, "the install");
  Assert.equal(dictionary.type, "dictionary", "it installs as a dictionary");
  Assert.ok(dictionary.isActive, "and is on");
});

/**
 * The words the field's spell checker underlines.
 *
 * @param {Element} browser
 * @returns {Promise<string[]>}
 */
function underlined(browser) {
  return within(
    SpecialPowers.spawn(browser, [], () => {
      const field = content.document.getElementById("field");
      const selection = field.editor.selectionController.getSelection(
        Ci.nsISelectionController.SELECTION_SPELLCHECK
      );
      return Array.from({ length: selection.rangeCount }, (_, i) =>
        selection.getRangeAt(i).toString()
      );
    }),
    5_000,
    "the underlined words"
  );
}

/**
 * Focuses the field and waits until its spell checker underlines `word`.
 *
 * @param {Element} browser
 * @param {string} word
 */
async function underlinedOnce(browser, word) {
  await within(
    SpecialPowers.spawn(browser, [word], async expected => {
      const field = content.document.getElementById("field");
      field.focus();
      await ContentTaskUtils.waitForCondition(() => {
        const selection = field.editor.selectionController.getSelection(
          Ci.nsISelectionController.SELECTION_SPELLCHECK
        );
        return Array.from({ length: selection.rangeCount }, (_, i) =>
          selection.getRangeAt(i).toString()
        ).includes(expected);
      }, `"${expected}" underlined`);
    }),
    15_000,
    `"${word}" underlined`
  );
}

/**
 * Opens the field's menu with a right-click on `word`, as a user corrects
 * it.
 *
 * @param {Element} browser
 * @param {string} word An underlined word in the field.
 * @returns {Promise<Element>} The open menu.
 */
async function menuOnWord(browser, word) {
  const at = await within(
    SpecialPowers.spawn(browser, [word], expected => {
      const field = content.document.getElementById("field");
      const selection = field.editor.selectionController.getSelection(
        Ci.nsISelectionController.SELECTION_SPELLCHECK
      );
      const range = Array.from({ length: selection.rangeCount }, (_, i) =>
        selection.getRangeAt(i)
      ).find(each => each.toString() === expected);
      const rect = range.getBoundingClientRect();
      const box = field.getBoundingClientRect();
      return {
        x: rect.left + rect.width / 2 - box.left,
        y: rect.top + rect.height / 2 - box.top,
      };
    }),
    5_000,
    `where "${word}" is`
  );
  const menu = document.getElementById("contentAreaContextMenu");
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouse(
    "#field",
    at.x,
    at.y,
    { type: "contextmenu", button: 2 },
    browser
  );
  await within(shown, 10_000, "the field's menu showing");
  return menu;
}

/**
 * Opens the menu's Languages list.
 *
 * @returns {Promise<Element>} The open list.
 */
async function languagesShown() {
  const languages = document.getElementById("spell-dictionaries");
  Assert.ok(languages.checkVisibility(), "the menu offers its languages");
  const list = document.getElementById("spell-dictionaries-menu");
  const shown = BrowserTestUtils.waitForPopupEvent(list, "shown");
  languages.openMenu(true);
  await within(shown, 10_000, "the Languages list showing");
  return list;
}

/** @param {Element} menu An open menu. */
async function menuClosed(menu) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the field's menu hiding");
}

add_task(async function the_dictionary_spell_checks_a_field() {
  await BrowserTestUtils.withNewTab(DUTCH_FIELD, async browser => {
    await underlinedOnce(browser, "fietss");
    Assert.deepEqual(
      await underlined(browser),
      ["fietss"],
      "the Dutch dictionary underlines the misspelled word alone"
    );

    const menu = await menuOnWord(browser, "fietss");
    const suggestions = [...menu.querySelectorAll(".spell-suggestion")].map(
      item => item.getAttribute("label")
    );
    Assert.ok(
      suggestions.includes("fiets"),
      `the menu offers the dictionary's word (${suggestions})`
    );
    Assert.ok(
      document.getElementById("spell-add-to-dictionary").checkVisibility(),
      "and to add the word to the user's dictionary"
    );

    const list = await languagesShown();
    const item = document.getElementById(`spell-check-dictionary-${LANG}`);
    Assert.ok(item?.checkVisibility(), "the Languages list has the language");
    Assert.ok(list.contains(item), "in the Languages list");
    Assert.ok(item.hasAttribute("checked"), "checked for this field");
    await menuClosed(menu);
  });
});

/**
 * The row Spell check lists the test's dictionary in.
 *
 * @param {object} view The settings page.
 * @returns {?Element}
 */
function dictionaryRow(view) {
  return view
    .rows("svalDictionaries")
    .find(row => row.id === `svalDictionary-${ID}`);
}

add_task(async function settings_lists_the_dictionary_and_offers_more() {
  const view = await SvalSettingsTestUtils.open();
  atTaskEnd(() => view.close());
  await view.show("general");
  await TestUtils.waitForCondition(
    () => view.section("svalSpellCheck")?.checkVisibility(),
    "General shows Spell check"
  );
  await view.settingDrawn("downloadDictionaries");
  Assert.deepEqual(
    view.settingIds("svalSpellCheck"),
    ["checkSpelling", "svalDictionaries", "downloadDictionaries"],
    "Spell check holds the switch, the dictionaries and a link to more"
  );
  await TestUtils.waitForCondition(
    () => dictionaryRow(view)?.checkVisibility(),
    "the installed dictionary has a row"
  );
  Assert.equal(dictionaryRow(view).label, dictionary.name, "by its name");
  Assert.ok(
    dictionaryRow(view).querySelector('[action="remove"]')?.checkVisibility(),
    "with Remove"
  );
  Assert.ok(
    (await view.settingDrawn("checkSpelling")).checked,
    "spell checking is on"
  );
  Assert.equal(
    view.link("downloadDictionaries").href,
    Services.urlFormatter.formatURLPref("browser.dictionaries.download.url"),
    "the link leads to Mozilla's dictionaries"
  );
});

add_task(async function the_add_ons_page_lists_the_dictionary() {
  await BrowserTestUtils.withNewTab("about:addons", async browser => {
    await TestUtils.waitForCondition(
      () => browser.contentWindow?.gViewController?.currentViewId,
      "the add-ons page shows a view"
    );
    const win = browser.contentWindow;
    await within(win.promiseInitialized, 10_000, "the add-ons page's start");
    await within(
      AboutAddonsTestUtils.waitForCategoriesUpdate(win),
      5_000,
      "the add-ons page's categories"
    );
    await TestUtils.waitForCondition(
      () => AboutAddonsTestUtils.isCategoryVisible(win, "dictionary"),
      "the add-ons page has Dictionaries"
    );
    AboutAddonsTestUtils.clickCategoryButton(win, "dictionary");
    await TestUtils.waitForCondition(
      () =>
        win.gViewController.currentViewId === "addons://list/dictionary" &&
        win.document.querySelector(
          `section.dictionary-enabled-section addon-card[addon-id="${ID}"]`
        ),
      "Dictionaries lists the dictionary among those on"
    );
    Assert.equal(
      browser.currentURI.spec,
      "about:addons",
      "on the add-ons page, where Sval keeps dictionaries"
    );
  });
});

add_task(async function removing_the_dictionary_takes_its_language_away() {
  const view = await SvalSettingsTestUtils.open();
  atTaskEnd(() => view.close());
  await view.show("general");
  await TestUtils.waitForCondition(
    () => dictionaryRow(view)?.checkVisibility(),
    "Spell check lists the dictionary"
  );
  const uninstalled = new Promise(resolve => {
    const listener = {
      onUninstalled(addon) {
        if (addon.id === ID) {
          AddonManager.removeAddonListener(listener);
          resolve();
        }
      },
    };
    AddonManager.addAddonListener(listener);
  });
  const remove = dictionaryRow(view).querySelector('[action="remove"]');
  remove.scrollIntoView({ block: "center" });
  remove.click();
  await within(uninstalled, 10_000, "Remove uninstalling the dictionary");
  await TestUtils.waitForCondition(
    () => !view.setting("svalDictionaries")?.checkVisibility(),
    "and Spell check lists no dictionary"
  );
  Assert.equal(
    await within(AddonManager.getAddonByID(ID), 5_000, "the lookup"),
    null,
    "the dictionary is gone"
  );
  Assert.ok(
    !spellCheck.getDictionaryList().includes(LANG),
    "and its language with it"
  );

  await BrowserTestUtils.withNewTab(DUTCH_FIELD, async browser => {
    // Without the language the field falls back to another dictionary,
    // which misspells every Dutch word.
    await underlinedOnce(browser, "huis");
    const menu = await menuOnWord(browser, "huis");
    await languagesShown();
    Assert.ok(
      !document.getElementById(`spell-check-dictionary-${LANG}`),
      "the Languages list leaves the language out"
    );
    await menuClosed(menu);
  });
});
