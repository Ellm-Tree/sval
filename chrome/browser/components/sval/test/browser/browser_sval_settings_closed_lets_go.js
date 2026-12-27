/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Settings closed is gone from memory. A page something still holds after
 * its tab closes is a ghost window: about:memory counts it, and it keeps its
 * whole document alive until Sval quits.
 */

/**
 * Opens Settings, shows `panes` in turn, and closes it.
 *
 * @param {string[]} panes Names from `SvalSettingsTestUtils.PANES`.
 * @returns {Promise<nsIWeakReference>} The closed page's window, held weakly
 *   so the test itself keeps nothing alive.
 */
async function openAndClose(panes) {
  let view = await SvalSettingsTestUtils.open();
  for (const pane of panes) {
    await view.show(pane);
  }
  const ref = Cu.getWeakReference(view.window);
  const { tab } = view;
  view = null;
  BrowserTestUtils.removeTab(tab);
  return ref;
}

add_task(async function settings_closed_at_once_is_freed() {
  const ref = await openAndClose([]);
  ok(await pageFreed(ref), "Settings closed at once leaves no ghost window");
});

add_task(async function settings_closed_after_every_category_is_freed() {
  const ref = await openAndClose(Object.keys(SvalSettingsTestUtils.PANES));
  ok(
    await pageFreed(ref),
    "Settings closed after showing every category leaves no ghost window"
  );
});
