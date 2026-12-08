/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// Which extensions the user has syncs as one setting per extension (extension
// sync spec §3): what qualifies, what an entry holds, how this device's
// extensions write and follow their entries, and the entries reaching
// another device through settings sync.

const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { within, waitForCondition } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { AddonManager } = ChromeUtils.importESModule(
  "resource://gre/modules/AddonManager.sys.mjs"
);
const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { SvalSettingsSync } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSettingsSync.sys.mjs"
);
const { SvalSettingsRegistry } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSettingsRegistry.sys.mjs"
);
const {
  INSTALLED_BRANCH,
  SEED_KEY,
  NOTICE_OFF_PREF,
  SvalExtensionSync,
  entries,
  entryOf,
  isSyncable,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs"
);

const AMO_FILE = "https://addons.mozilla.org/firefox/downloads/file/1/x.xpi";

/**
 * An add-on as the add-on manager hands one out, installed from AMO into
 * the profile, which qualifies unless `props` says otherwise.
 *
 * @param {string} id
 * @param {object} [props]
 * @returns {object}
 */
function addon(id, props = {}) {
  return {
    id,
    name: `Name of ${id}`,
    type: "extension",
    scope: AddonManager.SCOPE_PROFILE,
    isSyncable: true,
    foreignInstall: false,
    installTelemetryInfo: { source: "amo" },
    sourceURI: Services.io.newURI(props.source ?? AMO_FILE),
    userDisabled: false,
    permissions:
      AddonManager.PERM_CAN_ENABLE |
      AddonManager.PERM_CAN_DISABLE |
      AddonManager.PERM_CAN_UNINSTALL,
    ...props,
  };
}

/** The add-on manager the instance is given: a set of add-ons and a listener. */
class FakeAddons {
  constructor(installed = []) {
    this.installed = new Map(installed.map(a => [a.id, a]));
    this.listener = null;
  }
  byId(id) {
    return Promise.resolve(this.installed.get(id) ?? null);
  }
  addons() {
    return Promise.resolve([...this.installed.values()]);
  }
  listen(listener) {
    this.listener = listener;
    return () => (this.listener = null);
  }
  install(added, existing = false) {
    this.installed.set(added.id, added);
    this.listener?.onInstallEnded(
      { existingAddon: existing ? added : null },
      added
    );
  }
  uninstall(id) {
    const gone = this.installed.get(id);
    this.installed.delete(id);
    this.listener?.onUninstalled(gone);
  }
  /**
   * Gives `added` the enable and disable a real add-on has.
   *
   * @param {object} added
   * @returns {object} `added`.
   */
  switchable(added) {
    added.enable = async () => {
      added.userDisabled = false;
      this.listener?.onEnabled(added);
    };
    added.disable = async () => {
      added.userDisabled = true;
      this.listener?.onDisabled(added);
    };
    added.uninstall = async () => this.uninstall(added.id);
    return added;
  }
}

/** The `SvalLocalSettings` store a profile records its seeds in. */
class FakeStore {
  seeded = new Set();
  isSettingSeeded(key) {
    return this.seeded.has(key);
  }
  markSettingsSeeded(keys) {
    keys.forEach(key => this.seeded.add(key));
  }
  async flush() {}
}

function clearBranch() {
  Services.prefs.deleteBranch(INSTALLED_BRANCH);
  Services.prefs.clearUserPref(NOTICE_OFF_PREF);
}

/**
 * An instance over `addons`, the profile's prefs and a fresh profile's
 * store, started, stopped when the task ends.
 *
 * @param {FakeAddons} addons
 * @param {FakeStore} [store]
 * @returns {Promise<SvalExtensionSync>}
 */
async function started(addons, store = new FakeStore()) {
  clearBranch();
  const sync = new SvalExtensionSync({
    addons,
    openSettings: () => {},
    store: async () => store,
  });
  registerCleanupFunction(() => {
    sync.stop();
    clearBranch();
  });
  await sync.start();
  return sync;
}

function entry(id) {
  return entryOf(Services.prefs, INSTALLED_BRANCH + id);
}

add_task(function the_branch_syncs_through_settings_sync() {
  Assert.ok(
    SvalSettingsRegistry.SYNCED_BRANCHES.includes(INSTALLED_BRANCH),
    "each extension is a setting of its own"
  );
});

add_task(function only_an_amo_extension_or_theme_in_the_profile_qualifies() {
  Assert.ok(isSyncable(addon("a@test")), "an AMO extension qualifies");
  Assert.ok(
    isSyncable(addon("t@test", { type: "theme" })),
    "an AMO theme qualifies"
  );
  const refused = {
    "a dictionary": { type: "dictionary" },
    "an add-on outside the profile": { scope: AddonManager.SCOPE_APPLICATION },
    "an add-on the add-on manager vetoes": { isSyncable: false },
    "a sideloaded add-on": { foreignInstall: true },
    "an add-on a policy installed": {
      installTelemetryInfo: { source: "enterprise-policy" },
    },
    "an add-on from another host": {
      source: "https://example.com/x.xpi",
    },
    "an add-on fetched without TLS": {
      source: "http://addons.mozilla.org/x.xpi",
    },
    "an add-on from a file": { source: "file:///tmp/x.xpi" },
  };
  for (const [what, props] of Object.entries(refused)) {
    Assert.ok(!isSyncable(addon("a@test", props)), `${what} doesn't sync`);
  }
});

add_task(function an_entry_holds_its_id_name_and_state() {
  clearBranch();
  registerCleanupFunction(clearBranch);
  const set = (id, value) =>
    Services.prefs.setStringPref(INSTALLED_BRANCH + id, value);
  set(
    "good@test",
    JSON.stringify({
      id: "good@test",
      type: "extension",
      name: "Good",
      enabled: false,
    })
  );
  set(
    "other@test",
    JSON.stringify({
      id: "good@test",
      type: "extension",
      name: "x",
      enabled: true,
    })
  );
  set("bad@test", "not json");
  set(
    "kind@test",
    JSON.stringify({
      id: "kind@test",
      type: "dictionary",
      name: "Kind",
      enabled: true,
    })
  );
  set(
    "typed@test",
    JSON.stringify({
      id: "typed@test",
      type: "extension",
      name: 3,
      enabled: true,
    })
  );
  Assert.deepEqual(
    entries(Services.prefs),
    [{ id: "good@test", type: "extension", name: "Good", enabled: false }],
    "only a well-formed entry naming its own extension is read"
  );
});

add_task(async function the_first_start_writes_each_qualifying_extension() {
  const addons = new FakeAddons([
    addon("amo@test"),
    addon("theme@test", { type: "theme", userDisabled: true }),
    addon("file@test", { source: "file:///tmp/x.xpi" }),
  ]);
  const store = new FakeStore();
  await started(addons, store);
  Assert.deepEqual(entry("amo@test"), {
    id: "amo@test",
    type: "extension",
    name: "Name of amo@test",
    enabled: true,
  });
  Assert.deepEqual(entry("theme@test"), {
    id: "theme@test",
    type: "theme",
    name: "Name of theme@test",
    enabled: false,
  });
  Assert.equal(entry("file@test"), null, "a file's extension has no entry");
  Assert.ok(store.isSettingSeeded(SEED_KEY), "the seed is recorded");
  Assert.ok(
    !Services.prefs.prefHasUserValue("browser.sval.extensions.installedSeeded"),
    "in the profile's store, not a pref"
  );
});

add_task(async function a_later_start_does_not_bring_back_a_removed_entry() {
  const addons = new FakeAddons([addon("kept@test")]);
  const sync = await started(addons);
  Services.prefs.clearUserPref(INSTALLED_BRANCH + "kept@test");
  sync.stop();
  await sync.start();
  Assert.equal(
    entry("kept@test"),
    null,
    "another device's removal stands on a device that still has the extension"
  );
});

add_task(async function installing_writes_the_entry_and_an_update_keeps_it() {
  const addons = new FakeAddons();
  await started(addons);
  addons.install(addon("new@test"));
  Assert.ok(entry("new@test"), "a new AMO extension gets its entry");

  Services.prefs.clearUserPref(INSTALLED_BRANCH + "new@test");
  addons.install(addon("new@test"), true);
  Assert.equal(
    entry("new@test"),
    null,
    "an update to an extension whose entry is gone writes none"
  );
});

add_task(async function removing_from_this_device_keeps_the_entry() {
  const addons = new FakeAddons();
  const sync = await started(addons);
  addons.install(addons.switchable(addon("here@test")));
  await addons.installed.get("here@test").uninstall();
  Assert.ok(entry("here@test"), "the other devices keep the extension");
  Assert.deepEqual(
    (await sync.otherDevices()).map(e => e.id),
    ["here@test"],
    "and this device lists it among theirs"
  );
});

add_task(async function removing_everywhere_clears_the_entry_and_uninstalls() {
  const addons = new FakeAddons();
  const sync = await started(addons);
  addons.install(addons.switchable(addon("all@test")));
  await sync.removeEverywhere(addons.installed.get("all@test"));
  Assert.equal(entry("all@test"), null, "the entry is gone");
  Assert.ok(!addons.installed.has("all@test"), "and the extension is removed");
});

add_task(async function a_cleared_entry_removes_only_an_extension_that_syncs() {
  const addons = new FakeAddons();
  const synced = addons.switchable(addon("gone@test"));
  const guard = addons.switchable(
    addon("guard2@test", { foreignInstall: true })
  );
  addons.installed.set(synced.id, synced);
  addons.installed.set(guard.id, guard);
  await started(addons);
  for (const id of ["guard2@test", "gone@test"]) {
    Services.prefs.setStringPref(
      INSTALLED_BRANCH + id,
      JSON.stringify({ id, type: "extension", name: id, enabled: true })
    );
  }
  // Another device removes both from every device. The clears are followed
  // in order, so once the second extension is gone the first was decided.
  Services.prefs.clearUserPref(INSTALLED_BRANCH + "guard2@test");
  Services.prefs.clearUserPref(INSTALLED_BRANCH + "gone@test");
  await within(
    waitForCondition(
      () => !addons.installed.has("gone@test"),
      "the synced extension goes"
    ),
    5000,
    "the synced extension following its cleared entry"
  );
  Assert.ok(addons.installed.has("guard2@test"), "a sideloaded one stays");
});

add_task(async function on_and_off_follow_the_entry_both_ways() {
  const local = new FakeAddons();
  const ext = local.switchable(addon("switch@test"));
  local.installed.set(ext.id, ext);
  await started(local);

  await ext.disable();
  Assert.equal(entry("switch@test").enabled, false, "turning it off is synced");

  // Another device turns it on: settings sync sets the entry's pref.
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + "switch@test",
    JSON.stringify({
      id: "switch@test",
      type: "extension",
      name: ext.name,
      enabled: true,
    })
  );
  await within(
    waitForCondition(() => !ext.userDisabled, "the extension turns on"),
    5000,
    "the extension following its entry"
  );
});

add_task(async function a_theme_turns_on_as_another_device_chose() {
  const local = new FakeAddons();
  const theme = local.switchable(
    addon("theme@test", { type: "theme", userDisabled: true })
  );
  local.installed.set(theme.id, theme);
  await started(local);
  Assert.equal(entry("theme@test").type, "theme", "the theme has its entry");

  // Another device turns the theme on: settings sync sets the entry's pref.
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + "theme@test",
    JSON.stringify({
      id: "theme@test",
      type: "theme",
      name: theme.name,
      enabled: true,
    })
  );
  await within(
    waitForCondition(() => !theme.userDisabled, "the theme turns on"),
    5000,
    "the theme following its entry"
  );
});

add_task(
  async function an_extension_that_does_not_sync_never_follows_an_entry() {
    const local = new FakeAddons();
    const guard = local.switchable(
      addon("guard@test", { foreignInstall: true })
    );
    const synced = local.switchable(addon("synced@test"));
    local.installed.set(guard.id, guard);
    local.installed.set(synced.id, synced);
    await started(local);
    // Another device's entries turn both off. The entries are followed in the
    // order they change, so once the second has, the first has been decided.
    for (const id of ["guard@test", "synced@test"]) {
      Services.prefs.setStringPref(
        INSTALLED_BRANCH + id,
        JSON.stringify({ id, type: "extension", name: id, enabled: false })
      );
    }
    await within(
      waitForCondition(
        () => synced.userDisabled,
        "the synced extension is off"
      ),
      5000,
      "the synced extension following its entry"
    );
    Assert.ok(!guard.userDisabled, "a sideloaded extension stays on");
  }
);

add_task(async function the_list_names_what_this_device_lacks() {
  const addons = new FakeAddons([addon("here@test")]);
  const sync = await started(addons);
  Services.prefs.setStringPref(
    INSTALLED_BRANCH + "there@test",
    JSON.stringify({
      id: "there@test",
      type: "extension",
      name: "There",
      enabled: true,
    })
  );
  Assert.deepEqual(
    (await sync.otherDevices()).map(e => e.id),
    ["there@test"],
    "only the extension missing here is listed"
  );
});

/** A device's prefs: a branch of the pref service under a root of its own. */
let devices = 0;
function devicePrefs() {
  const root = `sval.test.extdevice${++devices}.`;
  registerCleanupFunction(() => Services.prefs.deleteBranch(root));
  return Services.prefs.getBranch(root);
}

add_task(async function an_entry_and_its_removal_reach_the_other_device() {
  const root = await makeTempDir("sval-extension-sync");
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  let tick = 10_000;
  const now = () => (tick += 1000);
  const make = async () => {
    const engine = new SvalEngine({
      root,
      sharedRoot: root,
      keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    const prefs = devicePrefs();
    const seeded = new Set();
    const sync = new SvalSettingsSync({
      engine,
      prefs,
      search: { currentId: async () => "ddg", observe: () => () => {} },
      isSeeded: () => true,
      markSeeded: async names => names.forEach(n => seeded.add(n)),
      requestPass: () => {},
      keys: [],
      branches: [INSTALLED_BRANCH],
      now,
    });
    await sync.start();
    registerCleanupFunction(() => {
      sync.stop();
      engine.terminate();
    });
    return {
      prefs,
      async pass() {
        await within(sync.whenIdle(), 10_000, "settings sync going idle");
        await engine.sync("workspace-under-test", now());
        await within(sync.whenIdle(), 10_000, "settings sync going idle");
      },
    };
  };
  const a = await make();
  const b = await make();
  const pref = INSTALLED_BRANCH + "both@test";
  a.prefs.setStringPref(
    pref,
    JSON.stringify({
      id: "both@test",
      type: "extension",
      name: "Both",
      enabled: true,
    })
  );
  await a.pass();
  await b.pass();
  Assert.deepEqual(
    entryOf(b.prefs, pref),
    { id: "both@test", type: "extension", name: "Both", enabled: true },
    "the other device has the entry"
  );

  a.prefs.clearUserPref(pref);
  await a.pass();
  await b.pass();
  Assert.ok(
    !b.prefs.prefHasUserValue(pref),
    "the removal reaches the other device"
  );
});

add_task(async function removing_reaches_the_other_device_as_chosen() {
  const root = await makeTempDir("sval-extension-remove");
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  let tick = 10_000;
  const now = () => (tick += 1000);
  const make = async () => {
    const engine = new SvalEngine({
      root,
      sharedRoot: root,
      keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    const prefs = devicePrefs();
    const settings = new SvalSettingsSync({
      engine,
      prefs,
      search: { currentId: async () => "ddg", observe: () => () => {} },
      isSeeded: () => true,
      markSeeded: async () => {},
      requestPass: () => {},
      keys: [],
      branches: [INSTALLED_BRANCH],
      now,
    });
    await settings.start();
    const addons = new FakeAddons();
    const sync = new SvalExtensionSync({
      prefs,
      addons,
      openSettings: () => {},
      store: async () => new FakeStore(),
    });
    await sync.start();
    registerCleanupFunction(() => {
      sync.stop();
      settings.stop();
      engine.terminate();
    });
    return {
      prefs,
      addons,
      sync,
      async pass() {
        await within(settings.whenIdle(), 10_000, "settings sync going idle");
        await engine.sync("workspace-under-test", now());
        await within(settings.whenIdle(), 10_000, "settings sync going idle");
      },
    };
  };
  const a = await make();
  const b = await make();
  for (const device of [a, b]) {
    device.addons.install(device.addons.switchable(addon("both@test")));
  }
  await a.pass();
  await b.pass();

  await a.addons.installed.get("both@test").uninstall();
  await a.pass();
  await b.pass();
  Assert.ok(
    b.addons.installed.has("both@test"),
    "removing from one device leaves the other's copy"
  );
  Assert.ok(entryOf(b.prefs, INSTALLED_BRANCH + "both@test"), "and the entry");

  await b.sync.removeEverywhere(b.addons.installed.get("both@test"));
  await b.pass();
  await a.pass();
  Assert.equal(
    entryOf(a.prefs, INSTALLED_BRANCH + "both@test"),
    null,
    "removing everywhere clears the entry on the other device"
  );

  // On a device that still has the extension, the cleared entry removes it.
  a.addons.install(a.addons.switchable(addon("third@test")));
  b.addons.install(b.addons.switchable(addon("third@test")));
  await a.pass();
  await b.pass();
  await a.sync.removeEverywhere(a.addons.installed.get("third@test"));
  await a.pass();
  await b.pass();
  await within(
    waitForCondition(
      () => !b.addons.installed.has("third@test"),
      "the other device's copy goes"
    ),
    5000,
    "the other device removing the extension"
  );
});
