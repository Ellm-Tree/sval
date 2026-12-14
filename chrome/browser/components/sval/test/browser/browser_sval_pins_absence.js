/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_pins_helpers.js */

/**
 * Nothing is closed for being unrecognised (favorites-native spec §3.1,
 * §5.5): a pin's page whose Favorite the document does not hold survives a
 * redraw and a pass, and a page closes once another device's delete of its
 * Favorite arrives.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_pins_helpers.js",
  this
);

add_setup(pinsSetup);

add_task(async function a_page_is_closed_by_a_delete_and_never_by_absence() {
  const { store, here, there } = await pinsOnTwoDevices();
  const url = `${PAGE}?absence=1`;
  const entry = { url, title: "Known" };
  const [known] = await store.insertTree([], { pins: [entry] });
  atTaskEnd(async () => {
    closePinPages();
    if (store.get(known)) {
      await store.delete(known);
    }
  });
  await clickTile(known, url);

  // A page of a Favorite this device's document does not hold, as at launch
  // before the profile's copy is read.
  const unknown = "absent000001";
  const pages = SvalPinPages.of(window);
  pages.select({ guid: unknown, url: PAGE2, name: "Unknown" });
  await TestUtils.waitForCondition(
    () => pages.tabOf(unknown),
    "the unknown Favorite's page opens"
  );

  await SvalPanel.pins.refresh();
  Assert.equal(
    await within(here.syncWithFolder(), 20_000, "this profile's pass"),
    "reached",
    "this profile's pass reaches the folder"
  );
  await within(store.whenIdle(), 10_000, "store going idle");
  await SvalPanel.pins.refresh();
  Assert.ok(pages.tabOf(unknown), "a redraw and a pass leave it open");
  Assert.ok(pages.tabOf(known), "and the known Favorite's page too");

  // The other device has the Favorite, then deletes it.
  await there.sync(PINS_TREE);
  const id = await there.favoriteId(known);
  Assert.ok(
    (await there.favorites("favorites")).some(row => row.id === id),
    "the other device holds the Favorite"
  );
  await there.mutate({
    kind: "remove",
    document: "favorites",
    id,
    now: Date.now(),
  });
  await there.sync(PINS_TREE);
  await within(here.syncWithFolder(), 20_000, "this profile's pass");
  await within(store.whenIdle(), 10_000, "store going idle");
  await TestUtils.waitForCondition(
    () => !pages.tabOf(known),
    "the delete that arrived closes its page"
  );
  Assert.ok(!store.get(known), "and the Favorite is gone here");
  Assert.ok(pages.tabOf(unknown), "the unknown Favorite's page stays open");
  closePinPages();
});
