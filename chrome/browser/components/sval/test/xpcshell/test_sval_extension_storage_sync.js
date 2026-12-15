/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// Extensions' storage.sync data reaches the user's other devices through the
// extension-storage document (extension sync spec §5). Two devices share one
// folder, each with its own Rust store, and the store's bridged engine does
// the merging.

const { makeTempDir, tempPath } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SvalExtensionStorageSync, EXTENSION_STORAGE_DOCUMENT } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalExtensionStorageSync.sys.mjs"
  );
const { WebExtStorageStore } = ChromeUtils.importESModule(
  "moz-src:///toolkit/components/uniffi-bindgen-gecko-js/components/generated/RustWebextstorage.sys.mjs"
);
const { extensionStorageSync } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionStorageSync.sys.mjs"
);
const { storageSyncService } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionStorageComponents.sys.mjs"
);

const TREE = "workspace-under-test";
const EXT = "notes@sval.test";

do_get_profile();

/**
 * Two devices on one folder, each with its own storage.sync store.
 *
 * @param {object} [options]
 * @param {number} [options.from] Where the devices' clock starts. A device
 *   that starts again opens its documents at the real time
 *   (`SvalEngine.openDocument`), so a task that restarts one starts the
 *   clock there, and what the device writes afterwards is later than what
 *   it has seen.
 * @param {object} [options.storeOfA] The first device's store, for one the
 *   test does not own, such as the profile's own.
 */
async function twoDevices({ from = 10_000, storeOfA = null } = {}) {
  const root = await makeTempDir("sval-extension-storage");
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  let tick = from;
  const now = () => (tick += 1000);
  const made = [];
  registerCleanupFunction(async () => {
    for (const device of made) {
      device.sync.stop();
      device.engine.terminate();
      if (device.store !== storeOfA) {
        await device.store.close();
      }
    }
  });
  const make = async ({
    deviceId = crypto.getRandomValues(new Uint8Array(16)),
    store = null,
  } = {}) => {
    const engine = new SvalEngine({
      root,
      sharedRoot: root,
      keyBytes,
      deviceId,
    });
    store ??= await WebExtStorageStore.init(
      tempPath("sval-storage-sync", ".sqlite")
    );
    // The extensions the user keeps on other devices and removed here.
    const kept = new Set();
    // The extensions installed here that don't sync, such as a sideloaded
    // one.
    const refused = new Set();
    const sync = new SvalExtensionStorageSync({
      engine,
      store: async () => store,
      keptElsewhere: async extIds =>
        new Set(extIds.filter(extId => kept.has(extId))),
      notSyncing: async extIds =>
        new Set(extIds.filter(extId => refused.has(extId))),
      requestPass: () => {},
      now,
    });
    await sync.start();
    const device = {
      engine,
      store,
      sync,
      kept,
      refused,
      settle: () => within(sync.whenIdle(), 10_000, "the exchange ending"),
      now,
      async pass() {
        await device.settle();
        await engine.sync(TREE, now());
        await device.settle();
      },
      /**
       * An extension's storage.sync.set on this device.
       *
       * @param {object} items
       */
      async set(items) {
        await store.set(EXT, JSON.stringify(items));
        Services.obs.notifyObservers(null, "ext.storage.sync-changed");
        await device.settle();
      },
      async data() {
        return JSON.parse(await store.get(EXT, "null"));
      },
      /**
       * This device quit and started again, over its own files.
       *
       * @param {object} [options]
       * @param {boolean} [options.newStore] With a store made again, as
       *   Gecko makes one whose file it finds damaged.
       * @returns {Promise<object>} the device as started.
       */
      async restarted({ newStore = false } = {}) {
        sync.stop();
        await engine.terminate();
        made.splice(made.indexOf(device), 1);
        if (newStore) {
          await store.close();
        }
        return make({ deviceId, store: newStore ? null : store });
      },
    };
    made.push(device);
    return device;
  };
  return { a: await make({ store: storeOfA }), b: await make() };
}

/** Every `storage.onChanged` the extension hears until the task ends. */
function hearChanges() {
  const heard = [];
  const extension = { id: EXT };
  const listener = changes => heard.push(changes);
  extensionStorageSync.addOnChangedListener(extension, listener);
  registerCleanupFunction(() =>
    extensionStorageSync.removeOnChangedListener(extension, listener)
  );
  return heard;
}

add_task(
  async function a_change_reaches_the_other_device_and_fires_onChanged() {
    const { a, b } = await twoDevices();
    await a.set({ theme: "dark" });
    await a.pass();
    const heard = hearChanges();
    await b.pass();

    Assert.deepEqual(
      await b.data(),
      { theme: "dark" },
      "the other device's extension reads the value"
    );
    Assert.deepEqual(
      heard,
      [{ theme: { newValue: "dark" } }],
      "storage.onChanged fired there with the change"
    );
    const nodes = await a.engine.settings(EXTENSION_STORAGE_DOCUMENT);
    Assert.deepEqual(
      Object.keys(nodes).sort(),
      [JSON.stringify([EXT]), JSON.stringify([EXT, "theme"])].sort(),
      "the document holds the extension's record id and one node for its key"
    );
  }
);

/**
 * An extension's own `storage.sync` calls go through `ExtensionStorageSync`
 * on the profile's store, which tells Sval's sync of each change, so each
 * reaches the other device with no other nudge.
 */
add_task(async function an_extensions_own_calls_reach_the_other_device() {
  const { a, b } = await twoDevices({
    storeOfA: await storageSyncService.getStorageAreaInstance(),
  });
  const extension = { id: EXT };
  const carried = async () => {
    await a.settle();
    await a.pass();
    await b.pass();
    return b.data();
  };

  await extensionStorageSync.set(extension, { theme: "dark", font: "large" });
  Assert.deepEqual(
    await carried(),
    { theme: "dark", font: "large" },
    "a set reaches the other device"
  );
  await extensionStorageSync.remove(extension, "font");
  Assert.deepEqual(await carried(), { theme: "dark" }, "a remove reaches it");
  await extensionStorageSync.clear(extension);
  Assert.deepEqual(await carried(), {}, "and a clear");
});

add_task(async function changes_to_different_keys_on_two_devices_merge() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  await a.set({ font: "large" });
  await b.set({ lang: "fr" });
  await a.pass();
  await b.pass();
  await a.pass();
  await b.pass();

  const both = { theme: "dark", font: "large", lang: "fr" };
  Assert.deepEqual(await a.data(), both, "the first device has every key");
  Assert.deepEqual(await b.data(), both, "the second device has every key");
});

add_task(async function a_removed_key_is_removed_on_the_other_device() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark", font: "large" });
  await a.pass();
  await b.pass();
  await a.store.remove(EXT, JSON.stringify("font"));
  Services.obs.notifyObservers(null, "ext.storage.sync-changed");
  await a.settle();
  await a.pass();
  const heard = hearChanges();
  await b.pass();

  Assert.deepEqual(
    await b.data(),
    { theme: "dark" },
    "the key is gone on the other device"
  );
  Assert.deepEqual(
    heard,
    [{ font: { oldValue: "large" } }],
    "storage.onChanged told the extension there"
  );
});

add_task(async function a_cleared_extension_is_cleared_on_the_other_device() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  await a.store.clear(EXT);
  Services.obs.notifyObservers(null, "ext.storage.sync-changed");
  await a.settle();
  await a.pass();
  await b.pass();

  Assert.deepEqual(await b.data(), {}, "nothing is left on the other device");
});

add_task(async function a_store_made_again_keeps_what_the_others_hold() {
  let { a, b } = await twoDevices({ from: Date.now() });
  await a.set({ theme: "dark", font: "large" });
  await a.pass();
  await b.pass();

  b = await b.restarted({ newStore: true });
  await b.set({ lang: "fr" });
  await b.pass();
  await a.pass();

  const all = { theme: "dark", font: "large", lang: "fr" };
  Assert.deepEqual(
    await a.data(),
    all,
    "the other device keeps its keys and gains the new one"
  );
  Assert.deepEqual(await b.data(), all, "and the new store has them all");
});

add_task(async function a_pass_never_exchanged_is_not_undone_after_a_restart() {
  let { a, b } = await twoDevices({ from: Date.now() });
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  await a.set({ theme: "light", font: "large" });
  await a.pass();
  // The pass lands in this device's document, and it quits before the
  // exchange hands the store what the pass brought.
  b.sync.stop();
  await b.engine.sync(TREE, b.now());

  b = await b.restarted();
  await b.set({ lang: "fr" });
  await b.pass();
  await a.pass();

  const all = { theme: "light", font: "large", lang: "fr" };
  Assert.deepEqual(
    await a.data(),
    all,
    "the other device's change stands, with the key it added"
  );
  Assert.deepEqual(await b.data(), all, "and this device has caught up");
});

add_task(async function a_clear_made_before_a_restart_still_clears() {
  let { a, b } = await twoDevices({ from: Date.now() });
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  // Cleared with no exchange after it, as a clear made as Sval quits.
  b.sync.stop();
  await b.store.clear(EXT);

  b = await b.restarted();
  await b.pass();
  await a.pass();

  Assert.deepEqual(await b.data(), {}, "the extension stays cleared here");
  Assert.deepEqual(await a.data(), {}, "and is cleared on the other device");
});

add_task(async function a_pass_with_nothing_new_changes_nothing_here() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  await b.store.clear(EXT);
  // A pass that brings in nothing from another device leaves this device's
  // clear standing, to be sent with its next exchange.
  await b.pass();
  Assert.deepEqual(await b.data(), {}, "the clear stands");
});

add_task(async function removing_from_this_device_alone_keeps_the_data() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  // Removed from A alone: the entry stands, and Firefox clears the
  // extension's storage.sync as it uninstalls (`clearOnUninstall`).
  a.kept.add(EXT);
  await a.store.clear(EXT);
  Services.obs.notifyObservers(null, "ext.storage.sync-changed");
  await a.settle();
  await a.pass();
  await b.pass();

  Assert.deepEqual(
    await b.data(),
    { theme: "dark" },
    "the other device keeps the extension's data"
  );
  Assert.deepEqual(
    await a.data(),
    { theme: "dark" },
    "and this device holds the data again, for when the extension comes back"
  );
});

add_task(async function removing_from_every_device_deletes_the_data() {
  const { a, b } = await twoDevices();
  await a.set({ theme: "dark" });
  await a.pass();
  await b.pass();
  // Removed from every device: the entry is cleared first, so nothing keeps
  // the data, and the uninstall's clear goes out.
  await a.store.clear(EXT);
  Services.obs.notifyObservers(null, "ext.storage.sync-changed");
  await a.settle();
  await a.pass();
  await b.pass();

  Assert.deepEqual(await b.data(), {}, "the data is gone on the other device");
});

add_task(
  async function an_extension_here_that_does_not_sync_takes_nothing_in() {
    const { a, b } = await twoDevices();
    // B's copy of the extension is sideloaded, under the same id.
    b.refused.add(EXT);
    await b.set({ policy: "strict" });
    await a.set({ policy: "off" });
    await a.pass();
    await b.pass();
    Assert.deepEqual(
      await b.data(),
      { policy: "strict" },
      "another device's record leaves its data alone"
    );
  }
);

add_task(async function an_extension_here_that_does_not_sync_sends_nothing() {
  const { a, b } = await twoDevices();
  a.refused.add(EXT);
  await a.set({ token: "secret" });
  await a.pass();
  await b.pass();
  const nodes = await a.engine.settings(EXTENSION_STORAGE_DOCUMENT);
  Assert.deepEqual(Object.keys(nodes), [], "nothing of it is in the document");
  Assert.deepEqual(await b.data(), {}, "and the other device has none of it");
});
