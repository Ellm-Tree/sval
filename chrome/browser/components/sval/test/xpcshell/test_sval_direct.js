/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * Direct sync from engine to engine, through the real helper `sval-direct` on
 * this machine's loopback address alone (direct sync spec). The protocol is
 * tested in `engine/`, and the helper's limits in `tools/sval-direct`.
 */

const {
  SvalDirectSync,
  ASKED_PREF,
  DIRECT_PREF,
  ADDRESSES_PREFIX,
  joinPlaces,
  placesOf,
  surplus,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDirect.sys.mjs"
);
const { toolbarLines } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs"
);
const { SYNC_DOCUMENT } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTree.sys.mjs"
);
const { SvalSettingsRegistry } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSettingsRegistry.sys.mjs"
);
const { SETTINGS_DOCUMENT } = SvalSettingsRegistry;

Services.prefs.setBoolPref(DIRECT_PREF, true);
registerCleanupFunction(() => Services.prefs.clearUserPref(DIRECT_PREF));

const bytes = length => crypto.getRandomValues(new Uint8Array(length));

/**
 * A device whose shared folder is its own, so nothing reaches another through
 * a folder.
 *
 * @param {string} name
 * @param {Uint8Array} syncKey
 * @returns {Promise<object>} `{ engine, direct }`
 */
async function directDevice(name, syncKey) {
  const engine = new SvalEngine({
    root: await makeTempDir(`sval-direct-${name}`),
    sharedRoot: await chosenFolder(`sval-direct-${name}-folder`),
    localKey: bytes(32),
    syncKey,
    deviceId: bytes(16),
  });
  await engine.addDocument(SETTINGS_DOCUMENT);
  await engine.sync(SYNC_DOCUMENT);
  // Only the profile's engine has a clock, and two profiles share this
  // process: each device runs the pass its clock would for what arrives.
  engine.requestArrivalPass = () => {
    engine
      .sync(SYNC_DOCUMENT, Date.now(), { shared: "skip" })
      .catch(err => info(`an arrival's pass failed: ${err}`));
  };
  return { engine, direct: new SvalDirectSync(engine, { loopback: true }) };
}

async function stopDevices(...devices) {
  for (const { engine, direct } of devices) {
    direct.stop();
    engine.terminate();
  }
}

/**
 * Tells `device` of `other`, at `port` on this machine.
 *
 * @param {object} device
 * @param {object} other
 * @param {number} port
 */
async function tellOf(device, other, port) {
  await device.engine.mutate({
    kind: "setSetting",
    document: SETTINGS_DOCUMENT,
    key: ADDRESSES_PREFIX + other.engine.deviceIdHex,
    valueJson: JSON.stringify({ port, addresses: ["127.0.0.1"] }),
  });
}

/**
 * `there` listening, and `here` knowing where.
 *
 * @param {object} here
 * @param {object} there
 */
async function listening(here, there) {
  // A device listens once it knows of another.
  await tellOf(there, here, 1);
  await there.direct.start();
  await waitForCondition(() => there.direct.port, "it listens");
  await tellOf(here, there, there.direct.port);
}

const hasNode = async (device, id) => id in (await device.engine.tree()).nodes;

add_task(async function tabs_cross_between_two_devices_without_the_folder() {
  const key = bytes(32);
  const here = await directDevice("here", key);
  const there = await directDevice("there", key);
  try {
    const before = await here.engine.mutate({
      kind: "addWorkspace",
      name: "Before",
    });
    await here.engine.sync(SYNC_DOCUMENT, Date.now(), { shared: "skip" });
    await listening(here, there);
    await here.direct.start();
    await waitForCondition(
      () => here.direct.devices.has(there.engine.deviceIdHex),
      "the two connect"
    );
    await waitForCondition(
      () => hasNode(there, before),
      "what was there before the connection crosses"
    );

    const after = await there.engine.mutate({
      kind: "addWorkspace",
      name: "After",
    });
    await there.engine.publishPending();
    await waitForCondition(() => hasNode(here, after), "a change crosses back");

    await here.engine.mutate({ kind: "remove", id: before });
    await here.engine.publishPending();
    await waitForCondition(
      async () => !(await hasNode(there, before)),
      "and so does a close"
    );

    there.direct.stop();
    await waitForCondition(
      () => !here.direct.devices.size,
      "one that stops is no longer connected"
    );
  } finally {
    await stopDevices(here, there);
  }
});

add_task(async function two_devices_that_connect_to_each_other_stay_joined() {
  const key = bytes(32);
  const here = await directDevice("here", key);
  const there = await directDevice("there", key);
  try {
    await listening(here, there);
    await here.direct.start();
    await waitForCondition(() => here.direct.port, "both listen");
    await tellOf(there, here, here.direct.port);
    await there.engine.sync(SYNC_DOCUMENT, Date.now(), { shared: "skip" });
    await waitForCondition(
      () => here.direct.devices.size && there.direct.devices.size,
      "the two connect"
    );
    const id = await here.engine.mutate({ kind: "addWorkspace", name: "Home" });
    await here.engine.publishPending();
    await waitForCondition(() => hasNode(there, id), "and a change crosses");
    Assert.ok(
      here.direct.devices.size && there.direct.devices.size,
      "neither closed the one the other kept"
    );
  } finally {
    await stopDevices(here, there);
  }
});

add_task(async function a_device_with_another_key_never_connects() {
  const here = await directDevice("here", bytes(32));
  const there = await directDevice("there", bytes(32));
  try {
    await listening(here, there);
    const joined = [];
    const note = () => joined.push(here.direct.devices.size);
    Services.obs.addObserver(note, "sval-direct-changed");
    const closed = Promise.withResolvers();
    const { closeDirect } = here.engine;
    here.engine.closeDirect = ids => {
      closed.resolve();
      return closeDirect.call(here.engine, ids);
    };
    await here.direct.start();
    await within(closed.promise, 10000, "the connection ends");
    Services.obs.removeObserver(note, "sval-direct-changed");
    Assert.deepEqual(joined, [], "no device was ever connected");
  } finally {
    await stopDevices(here, there);
  }
});

add_task(async function it_runs_only_while_it_is_on() {
  const key = bytes(32);
  const here = await directDevice("here", key);
  const there = await directDevice("there", key);
  try {
    await listening(here, there);
    await here.direct.start();
    await waitForCondition(() => here.direct.devices.size, "the two connect");

    Services.prefs.setBoolPref(DIRECT_PREF, false);
    await waitForCondition(
      () => here.direct.port === null && !here.direct.devices.size,
      "turning it off closes every connection"
    );
    Services.prefs.setBoolPref(DIRECT_PREF, true);
    await waitForCondition(() => here.direct.port, "and on starts it again");
    here.engine.setSharedRoot(null);
    Assert.equal(here.direct.port, null, "it needs a sync folder");
  } finally {
    Services.prefs.setBoolPref(DIRECT_PREF, true);
    await stopDevices(here, there);
  }
});

add_task(async function a_device_that_already_syncs_is_offered_it_once() {
  const toolbarOffer = () =>
    toolbarLines(null).find(line => line.key === "crosslink-offer");
  const answer = label =>
    toolbarOffer()
      .actions.find(action => action.label === label)
      .run();
  Services.prefs.setBoolPref(DIRECT_PREF, false);
  const { engine } = await directDevice("here", bytes(32));
  const other = { engine: { deviceIdHex: "ab".repeat(16) } };
  // A profile that never had a first run.
  const settings = { firstRunStarted: false, firstRunDone: false };
  const start = async () => {
    const direct = new SvalDirectSync(engine, { loopback: true, settings });
    await direct.start();
    return direct;
  };
  let direct = await start();
  try {
    Assert.ok(
      !toolbarOffer(),
      "a device alone in the folder is offered nothing"
    );
    direct.stop();
    await tellOf({ engine }, other, 1);
    direct = await start();
    Assert.ok(toolbarOffer(), "with another device it is offered");
    direct.stop();
    Assert.ok(!toolbarOffer(), "the offer goes as direct sync stops");

    settings.firstRunStarted = true;
    direct = await start();
    Assert.ok(!toolbarOffer(), "a first run under way asks about it itself");
    direct.stop();
    settings.firstRunDone = true;

    direct = await start();
    Assert.ok(toolbarOffer(), "unanswered, it is back at the next start");
    answer("Not now");
    Assert.ok(!toolbarOffer(), "an answer takes it away");
    Assert.ok(
      !Services.prefs.getBoolPref(DIRECT_PREF),
      "Not now leaves it off"
    );
    direct.stop();
    direct = await start();
    Assert.ok(!toolbarOffer(), "and it never asks again");

    direct.stop();
    Services.prefs.clearUserPref(ASKED_PREF);
    direct = await start();
    answer("Turn on");
    Assert.ok(Services.prefs.getBoolPref(DIRECT_PREF), "Turn on turns it on");
  } finally {
    direct.stop();
    engine.terminate();
    Services.prefs.clearUserPref(ASKED_PREF);
    Services.prefs.setBoolPref(DIRECT_PREF, true);
  }
});

add_task(async function a_device_alone_in_the_folder_starts_nothing() {
  const here = await directDevice("here", bytes(32));
  try {
    await here.direct.start();
    Assert.equal(here.direct.port, null, "nothing listens");
  } finally {
    await stopDevices(here);
  }
});

add_task(
  function a_copied_announcement_never_pushes_out_an_address_that_works() {
    const real = "10.0.0.9:5";
    const copied = Array.from({ length: 20 }, (_, n) => `10.0.0.${n + 10}:5`);
    let places = joinPlaces([real], copied, new Set(), new Set());
    Assert.equal(places.length, 8, "it holds no more than the limit");
    Assert.equal(places[0], real, "the address heard first stays");
    Assert.deepEqual(
      joinPlaces(places, ["10.0.1.1:5"], new Set(), new Set()),
      places,
      "with none failed, a new address waits"
    );
    Assert.deepEqual(
      joinPlaces(places, ["10.0.1.1:5"], new Set([real]), new Set([real])),
      places,
      "one that ever proved itself is never pushed out"
    );

    places = joinPlaces(
      places,
      ["10.0.1.1:5"],
      new Set([copied[0]]),
      new Set()
    );
    Assert.ok(!places.includes(copied[0]), "one that failed makes room");
    Assert.ok(places.includes("10.0.1.1:5"), "for the new address");
    Assert.equal(places[0], real);
    Assert.deepEqual(
      joinPlaces([real], [real, "10.0.0.2:5"], new Set(), new Set()),
      [real, "10.0.0.2:5"],
      "a sighting adds to those held and repeats none"
    );
  }
);

add_task(function addresses_from_another_device_are_read_in_one_form() {
  Assert.deepEqual(placesOf({ port: 5, addresses: ["10.0.0.2", "fd00::1"] }), [
    "10.0.0.2:5",
    "[fd00::1]:5",
  ]);
  for (const bad of [
    null,
    "x",
    {},
    { port: 0, addresses: ["10.0.0.2"] },
    { port: 70000, addresses: ["10.0.0.2"] },
    { port: "5", addresses: ["10.0.0.2"] },
    { port: 5, addresses: "10.0.0.2" },
    { port: 5, addresses: [5, null] },
  ]) {
    Assert.deepEqual(placesOf(bad), [], JSON.stringify(bad));
  }
});

add_task(function two_devices_keep_the_same_one_of_several_connections() {
  const one = (opened, isKept) => ({ opened, isKept });
  const mine = one(true, true);
  const second = one(true, true);
  const theirs = one(false, false);
  Assert.deepEqual(surplus([mine]), []);
  Assert.deepEqual(surplus([theirs]), [], "the only one is kept");
  Assert.deepEqual(surplus([theirs, mine, second]), [theirs, second]);

  // The same three at the other end, which opened the one not kept.
  const opened = one(true, false);
  const first = one(false, true);
  const other = one(false, true);
  Assert.deepEqual(
    surplus([opened, first, other]),
    [opened],
    "the end that opened two chooses between them"
  );
});
