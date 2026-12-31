/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Each of Sval's own pages says it is in the app's language and takes the
 * app's direction, so a screen reader pronounces a translated page as its
 * language and a right-to-left language mirrors it.
 */

const { openSvalDialog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDialog.sys.mjs"
);

/**
 * Sval's pages that load as documents, by the address each is packaged at.
 * about:agentblocked is left out: an AI app's model reads it, so its text is
 * English in every language and it says so.
 */
const PAGES = [
  "chrome://browser/content/preferences/preferences.xhtml",
  "chrome://browser/content/sval/backup-key.xhtml",
  "chrome://browser/content/sval/card/card-dialog.xhtml",
  "chrome://browser/content/sval/clear-history.xhtml",
  "chrome://browser/content/sval/emoji-picker.xhtml",
  "chrome://browser/content/sval/export.xhtml",
  "chrome://browser/content/sval/favorites-editor.xhtml",
  "chrome://browser/content/sval/first-run-intro.xhtml",
  "chrome://browser/content/sval/first-run.xhtml",
  "chrome://browser/content/sval/forget-site.xhtml",
  "chrome://browser/content/sval/history-panel.html",
  "chrome://browser/content/sval/home/home.html",
  "chrome://browser/content/sval/home/private.html",
  "chrome://browser/content/sval/import.xhtml",
  "chrome://browser/content/sval/kagi-tokens.html",
  "chrome://browser/content/sval/list-picker.xhtml",
  "chrome://browser/content/sval/markup-sidebar.html",
  "chrome://browser/content/sval/new-workspace.xhtml",
  "chrome://browser/content/sval/prompt-dialog.xhtml",
  "chrome://browser/content/sval/sval-dialog.xhtml",
];

/**
 * @param {Element} browser A tab's browser.
 * @param {string} url The page it shows.
 */
async function assertTabInAppLanguage(browser, url) {
  const locale = Services.locale.appLocaleAsBCP47;
  const seen = await within(
    SpecialPowers.spawn(browser, [locale], async appLocale => {
      await content.document.l10n.ready;
      const root = content.document.documentElement;
      return {
        lang: root.getAttribute("lang"),
        matches: root.matches(`:lang(${appLocale})`),
        dir: root.getAttribute("dir"),
      };
    }),
    10_000,
    `${url}'s translation`
  );
  Assert.equal(seen.lang, locale, `${url} names the app's language`);
  Assert.ok(seen.matches, `${url} has no other language over it`);
  Assert.equal(
    seen.dir,
    Services.locale.isAppLocaleRTL ? "rtl" : "ltr",
    `${url} takes the app's direction`
  );
}

/**
 * Gecko writes the app's language and direction on the root of a document
 * that links a Fluent file (`DocumentL10n::InitialTranslationCompleted`), and
 * an `xml:lang` there would be read ahead of it (`nsIContent::GetLang`). Each
 * page is read as text here, since a dialog's script expects what its opener
 * passes it and some change settings as they start. The tasks below, and
 * every dialog `openedSvalDialog` waits for, check what Gecko then writes.
 */
add_task(async function each_page_leaves_its_language_to_gecko() {
  for (const url of PAGES) {
    const response = await within(fetch(url), 10_000, `${url} to be read`);
    const doc = new DOMParser().parseFromString(
      await within(response.text(), 10_000, `${url}'s text`),
      url.endsWith(".xhtml") ? "application/xhtml+xml" : "text/html"
    );
    const root = doc.documentElement;
    Assert.equal(root.localName, "html", `${url} parses`);
    Assert.ok(
      doc.querySelector("link[rel='localization']"),
      `${url} links Fluent`
    );
    for (const name of ["lang", "xml:lang", "dir"]) {
      Assert.ok(!root.hasAttribute(name), `${url} sets no ${name} of its own`);
    }
  }
});

add_task(async function a_dialog_is_in_the_apps_language() {
  const answer = openSvalDialog(window, {
    title: "Rename this Workspace?",
    primary: "Rename",
  });
  const { doc } = await openedSvalDialog();
  const root = doc.documentElement;
  Assert.equal(root.getAttribute("lang"), Services.locale.appLocaleAsBCP47);
  Assert.ok(root.matches(`:lang(${Services.locale.appLocaleAsBCP47})`));
  Assert.equal(
    root.getAttribute("dir"),
    Services.locale.isAppLocaleRTL ? "rtl" : "ltr"
  );
  await pressDialogButton(doc, "ok");
  await within(answer, 10_000, "the dialog's answer");
});

add_task(async function home_and_settings_are_in_the_apps_language() {
  for (const url of ["about:home", "about:preferences"]) {
    const tab = await openPage(url);
    await assertTabInAppLanguage(tab.linkedBrowser, url);
  }
});

add_task(async function a_private_windows_page_is_too() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    10_000,
    "a private window"
  );
  const url = "about:privatebrowsing";
  await pageReady(win.gBrowser.selectedBrowser, url);
  await assertTabInAppLanguage(win.gBrowser.selectedBrowser, url);
});
