/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_site_page_helpers.js */

/**
 * A site's page in Settings lists the site's pages with Markup Notes, each
 * with how many it has, and follows the notes as they come and go (markup
 * spec §4.1).
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_site_page_helpers.js",
  this
);

const { SvalMarkupStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkup.sys.mjs"
);

const SITE = "example.com";
const NOTED = "https://example.com/a-page";
const ALSO = "https://www.example.com/another";

async function removeAll() {
  const store = SvalMarkupStore.instance;
  await store.removeOn(SITE);
}

add_setup(async () => {
  await SvalMarkupStore.instance.whenReady();
  await removeAll();
  registerCleanupFunction(async () => {
    await removeAll();
    Services.prefs.clearUserPref("browser.sval.markup.author");
  });
});

add_task(async function a_site_s_page_lists_its_pages_with_notes() {
  const store = SvalMarkupStore.instance;
  await store.add(NOTED, { text: "one" });
  await store.add(NOTED, { text: "two" });
  const { page } = await openAt(PAGE_URL(SITE));
  const ui = await untilSitePage(page, SITE);
  const rows = () => [
    ...ui.doc.querySelectorAll(
      '[data-site-card="markup"] .sval-site-markup-row'
    ),
  ];
  await until(() => rows().length === 1, "the card lists the noted page");
  ok(rows()[0].querySelector(`[title="${NOTED}"]`), "the row names the page");
  ok(ui.byKey("markup-clear"), "the card offers Clear Markup Notes");

  await store.add(ALSO, { text: "three" });
  await until(() => rows().length === 2, "a page noted later joins the list");

  await removeAll();
  await until(
    () => !rows().length && !!ui.doc.querySelector('[data-site-card="markup"]'),
    "the card says the site has none once they are deleted"
  );
});
