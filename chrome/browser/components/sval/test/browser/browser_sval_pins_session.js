/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * A pin's page is in no session Sval keeps (pins spec §5: after a restart
 * each pin starts at its saved address), and no recently closed tab.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

add_setup(pinsSetup);

const { SvalSessionFile } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSessionFile.sys.mjs"
);

add_task(async function a_pins_page_is_in_no_saved_session() {
  const url = `${PAGE}?session=state`;
  const guid = await pinFavorite(url, "Saved");
  await clickTile(guid, url);
  await TabStateFlusher.flushWindow(window);
  await SvalSessionStore.saveForTests();
  const { state } = await SvalSessionFile.read();
  Assert.ok(
    !JSON.stringify(state.pages).includes(url),
    "the pin's page is in no saved page state"
  );
});

add_task(async function a_closed_pins_page_is_no_recently_closed_tab() {
  const url = `${PAGE}?session=closed`;
  const guid = await pinFavorite(url, "Closed");
  const page = await clickTile(guid, url);
  await TabStateFlusher.flush(page.linkedBrowser);
  const before = SvalSessionStore.getClosedTabCountForWindow(window);
  // Closed as Firefox closes a tab, which records it.
  gBrowser.removeTab(page, { animate: false });
  Assert.equal(
    SvalSessionStore.getClosedTabCountForWindow(window),
    before,
    "Undo Close Tab cannot bring it back"
  );
});
