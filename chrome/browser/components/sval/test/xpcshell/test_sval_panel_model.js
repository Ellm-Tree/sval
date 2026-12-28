/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from panel_model_head.js */

add_task(function local_cause_names_each_failure() {
  const { localCause, LOCAL_CAUSE_TEXT } = SvalPanelModel;
  const plenty = 10 * 1048576;

  Assert.equal(localCause("NotAllowedError", plenty), "denied");
  Assert.equal(localCause("NotAllowedError", 0), "denied", "space is moot");
  Assert.equal(localCause("NotReadableError", 0), "disk-full");
  Assert.equal(localCause("NotReadableError", 1048575), "disk-full");
  Assert.equal(localCause("NotReadableError", 1048576), "disk");
  Assert.equal(localCause("NotReadableError", plenty), "disk");
  Assert.equal(localCause("no_such_node", plenty), null);
  Assert.equal(localCause(null, 0), null);

  Assert.deepEqual(
    Object.keys(LOCAL_CAUSE_TEXT).sort(),
    ["denied", "disk", "disk-full"],
    "each cause localCause names has a sentence"
  );
  const sentences = Object.values(LOCAL_CAUSE_TEXT);
  Assert.ok(
    sentences.every(text => typeof text === "string" && text),
    "and none is empty"
  );
  Assert.equal(new Set(sentences).size, sentences.length, "or shared");
});

/**
 * Messages spec §4: one failed save says nothing, and a second in a row is
 * a fault.
 */
add_task(function a_save_failure_is_said_when_it_repeats() {
  const { SAVE_FAILURES_SHOWN, saveFailureDue } = SvalPanelModel;
  Assert.equal(SAVE_FAILURES_SHOWN, 2, "a repeat is a fault");
  Assert.ok(!saveFailureDue(0), "a save that succeeded leaves nothing");
  Assert.ok(!saveFailureDue(1), "not at the first failure");
  Assert.ok(saveFailureDue(2), "at the second in a row");
  Assert.ok(saveFailureDue(5), "and past it");
});

const NOW = 1_700_000_000_000;

/** When an outage the footer says began: long enough ago to show. */
const AWAY = NOW - SvalPanelModel.FOLDER_NOTICE_AFTER_MS;

// A healthy, shared, normal window. A task overrides what it is about.
function indicatorFor(overrides = {}) {
  return SvalPanelModel.syncIndicator({
    window: "normal",
    sharing: true,
    firstPassDone: true,
    folder: { problem: null, since: null },
    lastSynced: NOW - 5000,
    keyState: "present",
    platform: "macosx",
    unpairedDevice: false,
    folderName: FOLDER_NAME,
    critical: null,
    now: NOW,
    ...overrides,
  });
}

/** The sync folder's name, which a folder's states say. */
const FOLDER_NAME = "Folder Test";

/**
 * What an indicator is in: the rule that held, how it is drawn, and the
 * commands its buttons run. Which sentence it says is not part of it; where
 * one is drawn, `said` records that there is one.
 *
 * @param {object} got An indicator from syncIndicator.
 * @returns {object}
 */
function shape(got) {
  const { state, severity, icon, label, tooltip, actions } = got;
  return {
    state,
    severity,
    icon,
    said: { label: !!label, tooltip: !!tooltip },
    commands: actions.map(action => action.command),
  };
}

const LONG_AGO = NOW - 10 * 60 * 1000;

/**
 * A state that needs the user shows one of three labels and no button of its
 * own: the indicator's click opens Settings › Sync, where the state is said
 * in full.
 *
 * @param {object} got An indicator from syncIndicator.
 * @param {string} state
 * @param {string} severity
 * @param {object} [options]
 * @param {boolean} [options.dismissible]
 */
function assertFooterProblem(
  got,
  state,
  severity,
  { dismissible = false } = {}
) {
  Assert.deepEqual(
    shape(got),
    {
      state,
      severity,
      icon: `moon-${severity}`,
      said: { label: true, tooltip: true },
      commands: dismissible ? ["dismissOtherWorkspaces"] : [],
    },
    state
  );
  Assert.equal(got.tooltip, got.label, `${state}: the tooltip is the label`);
  Assert.equal(got.dismissible, dismissible, `${state}: dismissible`);
}

add_task(function no_folder_draws_nothing() {
  Assert.equal(indicatorFor({ sharing: false }), null);
});

add_task(function synced() {
  const got = indicatorFor();
  Assert.deepEqual(shape(got), {
    state: "synced",
    severity: "synced",
    icon: "moon",
    said: { label: false, tooltip: true },
    commands: [],
  });
  Assert.equal(
    got.tooltip,
    SvalPanelModel.lastSyncedText(NOW - 5000, NOW),
    "the tooltip is how long ago the last sync was"
  );
});

add_task(function first_pass_syncs() {
  Assert.deepEqual(shape(indicatorFor({ firstPassDone: false })), {
    state: "syncing",
    severity: "syncing",
    icon: "moon-syncing",
    said: { label: false, tooltip: true },
    commands: [],
  });
});

/**
 * Every problem the footer shows is one of three kinds: the label names the
 * kind, and three labels cover every state.
 */
add_task(function problems_fall_in_three_kinds() {
  const kinds = {
    "Sync stopped": [
      { keyState: "missing", keySealed: true },
      { keyState: "missing" },
      { keyState: "none" },
      { keyState: "unreadable" },
      { newerSchema: ["iPhone"] },
      { newerSchemaOwn: true },
      { folder: { problem: "too-large", since: NOW } },
    ],
    "Can't reach sync folder": [
      { folder: { problem: "gone", cause: "missing", since: NOW } },
      { folder: { problem: "gone", cause: "no-sval-dir", since: NOW } },
      { folder: { problem: "denied", since: NOW } },
      { folder: { problem: "sign-in", since: NOW } },
      { folder: { problem: "offline", since: AWAY } },
      { folder: { problem: "offline", since: AWAY }, lastSynced: null },
      {
        folder: { problem: "offline", cause: "helper-failed", since: AWAY },
      },
    ],
    "Check your devices": [
      { unpairedDevice: true },
      { harmedByClock: ["iPhone"] },
    ],
  };
  const labels = new Set();
  for (const [kind, states] of Object.entries(kinds)) {
    const shown = new Set();
    for (const overrides of states) {
      const got = indicatorFor(overrides);
      shown.add(got.label);
      labels.add(got.label);
      Assert.ok(got.title, `${got.state}: Settings has a title for it`);
    }
    Assert.equal(shown.size, 1, `${kind}: one label`);
  }
  Assert.equal(labels.size, 3, "three labels in all");
});

add_task(function folder_offline() {
  const got = indicatorFor({
    folder: { problem: "offline", since: AWAY },
    lastSynced: LONG_AGO,
  });
  assertFooterProblem(got, "offline", "offline");
  Assert.equal(
    indicatorFor({
      folder: { problem: "offline", since: AWAY },
      lastSynced: null,
    }).state,
    "offline-never-synced"
  );
});

/** A first sync that only runs out of time is still under way. */
add_task(function a_slow_first_sync_is_syncing() {
  const shown = (folder, lastSynced = null) =>
    indicatorFor({
      folder: { problem: "offline", asked: true, since: NOW - 1000, ...folder },
      lastSynced,
    }).state;
  Assert.equal(shown({ cause: "timeout" }), "syncing");
  Assert.equal(shown({ cause: "busy" }), "syncing");
  Assert.equal(
    shown({ cause: "io-error" }),
    "offline-never-synced",
    "a folder that failed says so"
  );
  Assert.equal(
    shown({ cause: "timeout", since: NOW - 5 * 60 * 1000 }),
    "offline-never-synced",
    "and so does one still not done after five minutes"
  );
  Assert.equal(
    shown({ cause: "timeout" }, LONG_AGO),
    "offline",
    "and one that synced before"
  );
});

/**
 * A folder that is there and doesn't answer shows once it has gone unreached
 * for thirty minutes.
 */
add_task(function offline_shows_after_thirty_minutes() {
  const { FOLDER_NOTICE_AFTER_MS } = SvalPanelModel;
  Assert.equal(FOLDER_NOTICE_AFTER_MS, 30 * 60 * 1000);
  const soon = { problem: "offline", since: NOW - FOLDER_NOTICE_AFTER_MS + 1 };
  Assert.equal(
    indicatorFor({ folder: soon }).severity,
    "synced",
    "a shorter outage is not shown"
  );
  Assert.equal(
    indicatorFor({ folder: soon, firstPassDone: false }).severity,
    "syncing",
    "nor on the first pass"
  );
  Assert.equal(
    indicatorFor({ folder: { problem: "offline", since: AWAY } }).state,
    "offline",
    "thirty minutes is"
  );
});

add_task(function a_pass_someone_waited_on_shows_at_once() {
  const got = indicatorFor({
    folder: { problem: "offline", since: NOW, asked: true },
  });
  Assert.equal(
    got.state,
    "offline",
    "the failure is the answer they asked for"
  );
});

/** A missing folder is no blip: a retry finds the same. */
add_task(function a_missing_folder_shows_on_the_first_step() {
  const got = indicatorFor({
    folder: { problem: "gone", cause: "missing", since: NOW },
    firstPassDone: false,
  });
  assertFooterProblem(got, "folder-missing", "warning");
  Assert.equal(
    indicatorFor({
      folder: { problem: "gone", cause: "not-a-directory", since: NOW },
    }).state,
    "folder-missing",
    "as is a path that is no folder"
  );
  Assert.equal(
    indicatorFor({ folder: { problem: "gone", cause: null, since: null } })
      .state,
    "synced",
    "and a folder that answers shows nothing"
  );
  assertFooterProblem(
    indicatorFor({
      folder: { problem: "gone", cause: "no-sval-dir", since: NOW },
    }),
    "folder-gone",
    "warning"
  );
});

/**
 * A helper that failed, or whose turn never came, asked the folder nothing,
 * so Settings says so in place of the folder being unreachable.
 */
add_task(function a_helper_failure_is_its_own_state() {
  for (const cause of ["helper-failed", "busy"]) {
    const got = indicatorFor({
      folder: { problem: "offline", cause, since: AWAY },
    });
    assertFooterProblem(got, "helper-failed", "offline");
    Assert.notEqual(
      got.title,
      indicatorFor({ folder: { problem: "offline", since: AWAY } }).title,
      `${cause}: Settings says something else`
    );
  }
});

/**
 * One state, one wording: the Sync card's title for a folder's state is the
 * indicator's title.
 */
add_task(function the_footer_and_the_page_say_one_thing() {
  for (const folder of [
    { problem: "gone", cause: "missing", since: NOW },
    { problem: "gone", cause: "no-sval-dir", since: NOW },
    { problem: "offline", since: AWAY },
  ]) {
    const footer = indicatorFor({
      folder,
      folderName: SvalPanelModel.friendlyFolderName(LOCAL_ROOT),
    });
    const page = pageFor({ folder });
    Assert.equal(page.state, footer.state, footer.state);
    Assert.equal(page.title, footer.title, `${footer.state}: one wording`);
  }
});

add_task(function folder_denied_shows_at_once() {
  assertFooterProblem(
    indicatorFor({ folder: { problem: "denied", since: NOW } }),
    "folder-denied",
    "warning"
  );
});

add_task(function unpaired_device() {
  assertFooterProblem(
    indicatorFor({ unpairedDevice: true }),
    "unpaired-device",
    "warning",
    { dismissible: true }
  );
  Assert.ok(!indicatorFor().dismissible, "only the unpaired state dismisses");
});

add_task(function newer_schema() {
  const got = indicatorFor({ newerSchema: ["iPhone"] });
  assertFooterProblem(got, "newer-schema", "warning");
  Assert.ok(got.detail.includes("iPhone"), "Settings names the device");
  Assert.ok(
    !indicatorFor({ newerSchema: [null] }).detail.includes("null"),
    "a device with no name yet is described"
  );
  const several = indicatorFor({ newerSchema: ["iPhone", "Work Laptop"] });
  Assert.ok(
    several.detail.includes("iPhone") && several.detail.includes("Work Laptop"),
    "and several devices are each named"
  );
  Assert.equal(
    got.detail,
    "iPhone is running a newer version of Sval, so this Mac can't sync with iPhone. Update Sval on this Mac.",
    "Settings says which device and what to do"
  );
  Assert.equal(
    indicatorFor({ newerSchema: [null] }).detail,
    "Another device is running a newer version of Sval, so this Mac can't sync with the newer version. Update Sval on this Mac.",
    "a device with no name yet is called another device"
  );
  Assert.equal(
    several.detail,
    "iPhone and Work Laptop are running a newer version of Sval, so this Mac can't sync with the newer version. Update Sval on this Mac.",
    "and several devices read as a list"
  );
  Assert.equal(
    indicatorFor({ newerSchemaOwn: true }).state,
    "newer-schema",
    "this device's own file from a newer build warns too"
  );
});

/**
 * A device whose clock set ahead cost this one something is
 * a warning naming it, never shown on a device with no time reading, whose
 * own clock may be the wrong one.
 */
add_task(function a_clock_that_cost_something_warns_with_a_reading() {
  const got = indicatorFor({
    harmedByClock: ["Work Laptop"],
    hasReading: true,
  });
  assertFooterProblem(got, "clock-harm", "warning");
  Assert.ok(got.detail.includes("Work Laptop"), "Settings names the device");
  for (const names of [[null], ["A", "B"], ["A", null]]) {
    const each = indicatorFor({ harmedByClock: names });
    Assert.equal(each.state, "clock-harm", `${names.length} devices`);
    Assert.ok(!each.detail.includes("null"), "an unnamed device is described");
  }
  Assert.equal(
    indicatorFor({ harmedByClock: ["Work Laptop"], hasReading: false }).state,
    "synced",
    "no warning without a reading"
  );
});

/**
 * Clocks set ahead show once they have cost this device changes for thirty
 * minutes, and a run of costs ends after thirty minutes without one.
 */
add_task(function a_clock_cost_shows_once_it_lasts() {
  const { showsClockHarm, CLOCK_HARM_NOTICE_AFTER_MS: LIMIT } = SvalPanelModel;
  Assert.equal(LIMIT, 30 * 60 * 1000);
  Assert.ok(!showsClockHarm(null, NOW), "no run");
  Assert.ok(
    !showsClockHarm({ first: NOW - LIMIT + 1, last: NOW }, NOW),
    "a shorter run"
  );
  Assert.ok(showsClockHarm({ first: NOW - LIMIT, last: NOW }, NOW), "a run");
  Assert.ok(
    !showsClockHarm({ first: NOW - 2 * LIMIT, last: NOW - LIMIT }, NOW),
    "a run that ended"
  );
});

add_task(function key_states_show_sync_stopped() {
  for (const platform of ["macosx", "linux", "win", "freebsd"]) {
    assertFooterProblem(
      indicatorFor({ keyState: "unreadable", platform }),
      "key-unreadable",
      "warning"
    );
  }
  for (const keyState of ["missing", "different"]) {
    assertFooterProblem(indicatorFor({ keyState }), "key-gone", "error");
  }
  assertFooterProblem(
    indicatorFor({ keyState: "missing", keySealed: true }),
    "key-sealed",
    "error"
  );
  assertFooterProblem(
    indicatorFor({ folder: { problem: "too-large", since: NOW } }),
    "too-large",
    "error"
  );
});

add_task(function windows_that_do_not_sync() {
  const tooltips = new Set();
  for (const window of ["private", "automated"]) {
    for (const sharing of [true, false]) {
      const got = indicatorFor({ window, sharing });
      Assert.deepEqual(
        shape(got),
        {
          state: `${window}-window`,
          severity: "off",
          icon: "moon-off",
          said: { label: false, tooltip: true },
          commands: [],
        },
        `${window}, sharing ${sharing}`
      );
      tooltips.add(got.tooltip);
    }
  }
  Assert.equal(tooltips.size, 2, "each kind of window has its own tooltip");
});

/**
 * A folder chosen with no sync key yet waits for one: no pass can say
 * anything about the folder, so the indicator says what will.
 */
add_task(function a_folder_with_no_key_waits_for_one() {
  assertFooterProblem(indicatorFor({ keyState: "none" }), "joining", "warning");
  Assert.equal(
    indicatorFor({ keyState: "missing" }).state,
    "key-gone",
    "a key that went is not one never had"
  );
  Assert.equal(
    indicatorFor({ keyState: "none", sharing: false }),
    null,
    "and with no folder there is nothing to wait for"
  );
});

add_task(function critical_dialog_dismissed() {
  const title = "critical dialog title";
  const got = indicatorFor({ critical: { title } });
  Assert.deepEqual(shape(got), {
    state: "critical",
    severity: "critical",
    icon: "moon-error",
    said: { label: true, tooltip: true },
    commands: [],
  });
  Assert.equal(got.label, title, "the label is the dialog's title");
  Assert.equal(got.tooltip, title, "and so is the tooltip");
});

add_task(function the_most_severe_wins() {
  const offline = { problem: "offline", since: AWAY };
  const got = indicatorFor({ keyState: "missing", folder: offline });
  Assert.equal(got.severity, "error");
  Assert.equal(got.state, "key-gone");

  Assert.equal(
    indicatorFor({
      keyState: "unreadable",
      folder: offline,
      firstPassDone: false,
    }).severity,
    "warning",
    "a warning outranks offline and syncing"
  );
  Assert.equal(
    indicatorFor({ folder: offline, firstPassDone: false }).severity,
    "offline",
    "offline outranks syncing"
  );
  Assert.equal(
    indicatorFor({ keyState: "missing", unpairedDevice: true }).severity,
    "error",
    "an error outranks a warning"
  );

  const critical = { title: "critical dialog title" };
  for (const more of [
    { keyState: "missing" },
    { folder: { problem: "too-large", since: NOW } },
    { window: "private" },
    { sharing: false },
  ]) {
    Assert.equal(
      indicatorFor({ critical, ...more }).severity,
      "critical",
      JSON.stringify(more)
    );
  }
});

/**
 * What a pairing line is in: which line it is, and the command its button
 * runs.
 *
 * @param {object} line A line from pairingLine.
 * @returns {object}
 */
function lineShape(line) {
  return {
    status: line.status,
    reason: line.reason,
    said: !!line.text,
    command: line.action?.command ?? null,
  };
}

add_task(function pairing_line_for_each_failure() {
  const { pairingLine } = SvalPanelModel;
  Assert.deepEqual(
    lineShape(pairingLine({ adopted: true }, "macosx")),
    { status: "success", reason: "joined", said: true, command: null },
    "a pairing that worked"
  );
  const failed = failure => pairingLine({ adopted: false, failure }, "linux");
  Assert.deepEqual(lineShape(failed("folder")), {
    status: "error",
    reason: "folder",
    said: true,
    command: "tryAgain",
  });
  Assert.deepEqual(lineShape(failed("no-folder")), {
    status: "error",
    reason: "no-folder",
    said: true,
    command: "chooseSharedFolder",
  });
  Assert.deepEqual(lineShape(failed("own-unreadable")), {
    status: "error",
    reason: "own-unreadable",
    said: true,
    command: "sendReport",
  });
  Assert.deepEqual(
    failed(undefined),
    failed("own-unreadable"),
    "a failure nothing named sends the report"
  );
  const texts = ["folder", "no-folder", "own-unreadable", "key-store"].map(
    failure => failed(failure).text
  );
  Assert.equal(new Set(texts).size, texts.length, "each failure has its line");

  const keyStore = {};
  for (const platform of ["macosx", "win", "linux"]) {
    keyStore[platform] = pairingLine(
      { adopted: false, failure: "key-store" },
      platform
    );
    Assert.deepEqual(
      lineShape(keyStore[platform]),
      { status: "error", reason: "key-store", said: true, command: "tryAgain" },
      platform
    );
  }
  Assert.equal(
    new Set(Object.values(keyStore).map(line => line.text)).size,
    3,
    "each platform names its own key store"
  );

  Assert.deepEqual(
    lineShape(pairingLine({ adopted: false, failure: "key-sealed" }, "macosx")),
    { status: "error", reason: "key-sealed", said: true, command: null },
    "a key the key store refused"
  );

  for (const verb of ["Setup", "Restore"]) {
    for (const failure of ["folder", "key-store"]) {
      const line = pairingLine({ adopted: false, failure }, "macosx", verb);
      Assert.equal(line.reason, failure, `${verb}, ${failure}`);
      Assert.ok(
        line.text.startsWith(verb),
        `${verb}, ${failure}: the line names what failed`
      );
    }
  }
});

add_task(function row_index_finds_a_row_or_the_split_holding_a_pane() {
  const { rowIndexIn } = SvalPanelModel;
  const drawn = [
    { id: "g" },
    { id: "s", panes: [{ id: "a" }, { id: "b" }] },
    { id: "t" },
  ];
  Assert.equal(rowIndexIn(drawn, "g"), 0);
  Assert.equal(rowIndexIn(drawn, "s"), 1, "the split's own row");
  Assert.equal(rowIndexIn(drawn, "b"), 1, "a pane is found in its split's row");
  Assert.equal(rowIndexIn(drawn, "t"), 2);
  Assert.equal(rowIndexIn(drawn, "gone"), -1);
  Assert.equal(rowIndexIn(drawn, null), -1);
});

/** A folder on this computer, an SMB folder and a Dropbox folder. */
const LOCAL_ROOT =
  "/Users/someone/Library/Mobile Documents/com~apple~CloudDocs/Sval";
const SMB_ROOT = "smb://someone@nas.local/Shared/Server";
const DROPBOX_ROOT = "dropbox:/Sval";
const ONEDRIVE_ROOT = "onedrive:/Sval";

/**
 * The Sync page for a healthy device syncing through a folder on this
 * computer, with what a task is about overridden.
 *
 * @param {object} [indicator] Overrides of `indicatorState()`'s answer.
 * @param {object} [page] Overrides of the page's own inputs.
 * @returns {object} `syncPage`'s answer.
 */
function pageFor(indicator = {}, page = {}) {
  return SvalPanelModel.syncPage({
    indicator: {
      window: "normal",
      sharing: true,
      firstPassDone: true,
      folder: { problem: null, since: null },
      lastSynced: NOW - 5000,
      keyState: "present",
      platform: "macosx",
      unpairedDevice: false,
      critical: null,
      now: NOW,
      ...indicator,
    },
    privateOnly: false,
    sharedRoot: LOCAL_ROOT,
    backupSaved: true,
    keyInProfile: false,
    working: null,
    pairing: false,
    outcome: null,
    ...page,
  });
}

/**
 * What a page shows: its state and icon, whether it says a title and a
 * detail, which controls show, and the commands its buttons run. Its words
 * are not part of it.
 *
 * @param {object} got A page from syncPage.
 * @returns {object}
 */
function pageShape(got) {
  return {
    state: got.state,
    tone: got.tone,
    said: { title: !!got.title, detail: !!got.detail },
    via: got.location?.via ?? null,
    shows: [
      "choices",
      "reveal",
      "change",
      "stop",
      "backupNote",
      "addDevice",
      "advanced",
      "keyringNote",
    ].filter(name => got[name]),
    primary: got.primary?.command ?? null,
    secondary: got.secondary.map(action => action.command),
  };
}

const ADVANCED = ["addDevice", "advanced"];
const LONG_OFFLINE = { problem: "offline", since: AWAY };

add_task(function sync_page_with_no_folder_offers_the_ways_to_sync() {
  for (const got of [
    pageFor({ sharing: false }, { sharedRoot: null }),
    pageFor({}, { sharedRoot: null }),
  ]) {
    Assert.deepEqual(pageShape(got), {
      state: "no-folder",
      tone: "local",
      said: { title: true, detail: true },
      via: null,
      shows: ["choices"],
      primary: null,
      secondary: [],
    });
  }
});

add_task(function sync_page_before_sval_runs_and_while_private() {
  Assert.deepEqual(pageShape(SvalPanelModel.syncPage({ indicator: null })), {
    state: "not-ready",
    tone: "local",
    said: { title: true, detail: false },
    via: null,
    shows: [],
    primary: null,
    secondary: [],
  });
  Assert.deepEqual(pageShape(pageFor({}, { privateOnly: true })), {
    state: "private-only",
    tone: "local",
    said: { title: true, detail: false },
    via: null,
    shows: [],
    primary: null,
    secondary: [],
  });
});

add_task(function sync_page_synced() {
  const got = pageFor();
  Assert.deepEqual(pageShape(got), {
    state: "synced",
    tone: "synced",
    said: { title: true, detail: false },
    via: "folder",
    shows: ["reveal", "change", "stop", ...ADVANCED],
    primary: "syncNow",
    secondary: [],
  });
  Assert.equal(
    got.title,
    indicatorFor().tooltip,
    "the title is the footer's last-synced time"
  );
  Assert.equal(
    pageFor({ lastSynced: null }).tone,
    "waiting",
    "a folder never synced waits"
  );
  Assert.deepEqual(
    pageShape(pageFor({}, { backupSaved: false })).shows,
    ["reveal", "change", "stop", "backupNote", ...ADVANCED],
    "a key with no backup says so"
  );
  Assert.ok(
    pageFor({}, { keyInProfile: true }).keyringNote,
    "a key kept in the profile says so"
  );
});

add_task(function sync_page_first_pass_and_sync_now() {
  Assert.deepEqual(pageShape(pageFor({ firstPassDone: false })), {
    state: "syncing",
    tone: "syncing",
    said: { title: true, detail: false },
    via: "folder",
    shows: ["reveal", "change", "stop", ...ADVANCED],
    primary: null,
    secondary: [],
  });
  const running = pageFor({}, { outcome: "syncing" });
  Assert.equal(running.tone, "syncing", "a pass asked for shows as running");
  Assert.ok(running.primary.disabled, "and its button waits for it");
  Assert.ok(running.primary.busy, "and shows it is busy");
});

/**
 * Sync now answers with what its pass found: synced, missing or
 * unreachable, each straight away.
 */
add_task(function sync_now_answers_in_every_state() {
  Assert.equal(pageFor({ lastSynced: NOW }).state, "synced", "synced");
  Assert.equal(
    pageFor({
      folder: { problem: "gone", cause: "missing", since: NOW, asked: true },
    }).state,
    "folder-missing",
    "missing"
  );
  Assert.equal(
    pageFor({ folder: { problem: "offline", since: NOW, asked: true } }).state,
    "offline",
    "unreachable"
  );
});

add_task(function sync_page_offline_waits_as_the_footer_does() {
  Assert.equal(
    pageFor({ folder: { problem: "offline", since: NOW } }).state,
    "synced",
    "a blip says nothing, as the footer says nothing"
  );
  for (const [sharedRoot, via] of [
    [LOCAL_ROOT, "folder"],
    [SMB_ROOT, "smb"],
    [DROPBOX_ROOT, "dropbox"],
  ]) {
    Assert.deepEqual(
      pageShape(pageFor({ folder: LONG_OFFLINE }, { sharedRoot })),
      {
        state: "offline",
        tone: "waiting",
        said: { title: true, detail: true },
        via,
        shows: ["change", "stop", ...ADVANCED],
        primary: "syncNow",
        secondary: [],
      },
      via
    );
  }
  Assert.equal(
    pageFor({ folder: LONG_OFFLINE, lastSynced: null }).state,
    "offline-never-synced"
  );
  const titles = new Set(
    [LOCAL_ROOT, SMB_ROOT, DROPBOX_ROOT].map(
      sharedRoot => pageFor({ folder: LONG_OFFLINE }, { sharedRoot }).title
    )
  );
  Assert.equal(titles.size, 3, "each way says what it can't reach");
});

add_task(function sync_page_helper_failure() {
  Assert.deepEqual(
    pageShape(
      pageFor({
        folder: { problem: "offline", cause: "helper-failed", since: AWAY },
      })
    ),
    {
      state: "helper-failed",
      tone: "waiting",
      said: { title: true, detail: true },
      via: "folder",
      shows: ["change", "stop", ...ADVANCED],
      primary: "syncNow",
      secondary: [],
    }
  );
});

add_task(function sync_page_folder_problems() {
  Assert.deepEqual(
    pageShape(
      pageFor({
        folder: { problem: "gone", cause: "no-sval-dir", since: NOW },
      })
    ),
    {
      state: "folder-gone",
      tone: "problem",
      said: { title: true, detail: true },
      via: "folder",
      shows: ["stop", ...ADVANCED],
      primary: "chooseInUse",
      secondary: ["useFolderAgain", "syncNow"],
    }
  );
  const missing = {
    folder: { problem: "gone", cause: "missing", since: NOW },
    lastSynced: NOW - 2 * 60 * 60 * 1000,
  };
  Assert.deepEqual(
    pageShape(pageFor(missing)),
    {
      state: "folder-missing",
      tone: "problem",
      said: { title: true, detail: true },
      via: "folder",
      shows: ["change", "stop", ...ADVANCED],
      primary: "syncNow",
      secondary: [],
    },
    "a missing folder is found again with Change…, or retried with Sync now"
  );
  Assert.stringContains(
    pageFor(missing).detail,
    SvalPanelModel.lastSyncedLabel(missing.lastSynced, NOW),
    "and says when the folder last synced"
  );
  Assert.ok(
    !pageFor({ ...missing, lastSynced: null }).detail.includes(
      SvalPanelModel.lastSyncedText(null, NOW)
    ),
    "a folder never synced says no time"
  );
  Assert.deepEqual(
    pageShape(pageFor({ folder: { problem: "denied", since: NOW } })),
    {
      state: "folder-denied",
      tone: "problem",
      said: { title: true, detail: true },
      via: "folder",
      shows: ["reveal", "stop", ...ADVANCED],
      primary: "changeLocation",
      secondary: [],
    }
  );
  Assert.deepEqual(
    pageShape(pageFor({ folder: { problem: "too-large", since: NOW } })),
    {
      state: "too-large",
      tone: "problem",
      said: { title: true, detail: true },
      via: "folder",
      shows: ["reveal", "stop", ...ADVANCED],
      primary: "changeLocation",
      secondary: [],
    }
  );
});

add_task(function sync_page_sign_in_is_fixed_where_it_is_kept() {
  const signIn = { folder: { problem: "sign-in", since: NOW } };
  Assert.deepEqual(pageShape(pageFor(signIn, { sharedRoot: SMB_ROOT })), {
    state: "folder-sign-in",
    tone: "problem",
    said: { title: true, detail: true },
    via: "smb",
    shows: ["stop", ...ADVANCED],
    primary: "chooseSmb",
    secondary: [],
  });
  Assert.deepEqual(pageShape(pageFor(signIn, { sharedRoot: DROPBOX_ROOT })), {
    state: "folder-sign-in",
    tone: "problem",
    said: { title: true, detail: true },
    via: "dropbox",
    shows: ["stop", ...ADVANCED],
    primary: "choose:dropbox",
    secondary: [],
  });
  const onedrive = pageFor(signIn, { sharedRoot: ONEDRIVE_ROOT });
  Assert.equal(onedrive.location.via, "onedrive");
  Assert.equal(onedrive.primary.command, "choose:onedrive");
  Assert.ok(onedrive.title.includes("OneDrive"), "naming the provider");
});

add_task(function sync_page_remote_folders_have_no_finder() {
  for (const [sharedRoot, via] of [
    [SMB_ROOT, "smb"],
    [DROPBOX_ROOT, "dropbox"],
  ]) {
    const got = pageFor({}, { sharedRoot });
    Assert.deepEqual(
      pageShape(got).shows,
      ["change", "stop", ...ADVANCED],
      via
    );
    Assert.equal(got.location.via, via);
    Assert.ok(!got.location.place.includes("someone@"), "with no username");
  }
});

add_task(function sync_page_with_the_key_gone() {
  for (const keyState of ["missing", "different"]) {
    Assert.deepEqual(
      pageShape(pageFor({ keyState }, { backupSaved: false })),
      {
        state: "key-gone",
        tone: "problem",
        said: { title: true, detail: true },
        via: "folder",
        shows: ["reveal", "stop"],
        primary: "enterCode",
        secondary: ["restore", "startOver"],
      },
      keyState
    );
  }
  const gone = pageFor({ keyState: "missing" });
  Assert.ok(
    gone.title.includes(SvalPanelModel.computerNoun("macosx")) &&
      gone.detail.includes(gone.location.name),
    "naming the Mac and the folder"
  );
});

/**
 * A key the store refused because the profile's other secrets are sealed
 * under a system secret this build cannot open is the page's one state: no
 * code, backup or new key can be saved, so none is offered.
 */
add_task(function sync_page_with_the_key_store_refusing_keys() {
  for (const keyState of ["missing", "different"]) {
    Assert.deepEqual(
      pageShape(pageFor({ keyState, keySealed: true })),
      {
        state: "key-sealed",
        tone: "problem",
        said: { title: true, detail: true },
        via: "folder",
        shows: ["reveal", "stop"],
        primary: null,
        secondary: [],
      },
      keyState
    );
  }
  for (const platform of ["macosx", "win", "linux"]) {
    const got = pageFor({ keyState: "missing", keySealed: true, platform });
    Assert.ok(
      got.title.includes(SvalPanelModel.computerNoun(platform)),
      `${platform}: the title names the computer`
    );
  }
  Assert.equal(
    pageFor({ keyState: "present", keySealed: true }).state,
    "synced",
    "a key present is no refusal"
  );
});

add_task(function sync_page_names_the_folder_and_the_computer() {
  const synced = pageFor();
  Assert.ok(
    synced.stop.title.includes(synced.location.name),
    "stopping names the folder it stops syncing with"
  );
  for (const [platform, noun] of [
    ["macosx", "Mac"],
    ["win", "PC"],
    ["linux", "computer"],
  ]) {
    Assert.equal(SvalPanelModel.computerNoun(platform), noun, platform);
    Assert.ok(
      pageFor({ platform }).stop.body.includes(`this ${noun}`),
      `the stop dialog names this ${noun}`
    );
  }
  Assert.ok(
    pageFor({}, { sharedRoot: SMB_ROOT }).stop.body.includes("SMB"),
    "and the sign-in Sval forgets"
  );
});

add_task(function sync_page_with_the_key_store_refusing() {
  const titles = new Set();
  for (const platform of ["macosx", "win", "linux"]) {
    const got = pageFor({ keyState: "unreadable", platform });
    Assert.deepEqual(
      pageShape(got),
      {
        state: "key-unreadable",
        tone: "problem",
        said: { title: true, detail: true },
        via: "folder",
        shows: ["reveal", "stop"],
        primary: "retryKey",
        secondary: [],
      },
      platform
    );
    titles.add(got.title);
  }
  Assert.equal(titles.size, 3, "each platform names its own store");
});

add_task(function sync_page_joining() {
  Assert.deepEqual(pageShape(pageFor({ keyState: "none" })), {
    state: "joining",
    tone: "waiting",
    said: { title: true, detail: true },
    via: "folder",
    shows: ["reveal", "change", "stop"],
    primary: "enterCode",
    secondary: ["restore"],
  });
});

add_task(function sync_page_footer_warnings() {
  Assert.deepEqual(pageShape(pageFor({ unpairedDevice: true })), {
    state: "unpaired-device",
    tone: "problem",
    said: { title: true, detail: true },
    via: "folder",
    shows: ["reveal", "change", "stop", ...ADVANCED],
    primary: "enterCode",
    secondary: ["dismissOthers"],
  });
  Assert.deepEqual(pageShape(pageFor({ newerSchema: ["Laptop"] })), {
    state: "newer-schema",
    tone: "problem",
    said: { title: true, detail: true },
    via: "folder",
    shows: ["reveal", "change", "stop", ...ADVANCED],
    primary: "checkForUpdate",
    secondary: ["syncNow"],
  });
  Assert.deepEqual(pageShape(pageFor({ harmedByClock: ["Laptop"] })), {
    state: "clock-harm",
    tone: "problem",
    said: { title: true, detail: true },
    via: "folder",
    shows: ["reveal", "change", "stop", ...ADVANCED],
    primary: "syncNow",
    secondary: [],
  });
});

add_task(function sync_page_critical() {
  for (const sharedRoot of [LOCAL_ROOT, null]) {
    Assert.deepEqual(
      pageShape(pageFor({ critical: { title: "t" } }, { sharedRoot })),
      {
        state: "critical",
        tone: "problem",
        said: { title: true, detail: false },
        via: null,
        shows: [],
        primary: "showCritical",
        secondary: [],
      },
      String(sharedRoot)
    );
  }
});

add_task(function sync_page_while_a_folder_or_a_code_is_in_hand() {
  const working = pageFor({}, { working: DROPBOX_ROOT });
  Assert.ok(working.working, "choosing a folder says so");
  Assert.ok(working.locked, "and holds the folder's controls");
  Assert.ok(pageFor({}, { pairing: true }).locked, "as a live code does");
  Assert.ok(!pageFor().locked, "and nothing else does");
});

add_task(function sync_page_describes_the_profile_from_any_window() {
  Assert.equal(
    pageFor({ window: "automated" }).state,
    "synced",
    "an automated window's panel answers for the profile"
  );
});

/**
 * The move confirm names the Isolated Workspace a move goes into, or the one
 * it leaves, and the one it goes into when both are isolated.
 */
add_task(function a_move_across_jars_names_the_isolated_workspace() {
  const { moveAcrossJarsText } = SvalPanelModel;
  const into =
    "“Work” is an Isolated Workspace, where sites can’t see sign-ins from your other Workspaces.";
  Assert.deepEqual(
    moveAcrossJarsText("Work", 1, { into: true }),
    {
      title: "Move this tab to “Work”?",
      body: `${into} The tab reloads in “Work”, and you may need to sign in again.`,
      primary: "Move",
    },
    "one tab into an Isolated Workspace"
  );
  Assert.deepEqual(
    moveAcrossJarsText("Work", 3, { into: true, from: true }),
    {
      title: "Move 3 tabs to “Work”?",
      body: `${into} The tabs reload in “Work”, and you may need to sign in again.`,
      primary: "Move tabs",
    },
    "tabs between two, named by where they go"
  );
  Assert.equal(
    moveAcrossJarsText("Home", 1, { from: true }).body,
    "This tab is leaving an Isolated Workspace and reloads in “Home” with your sign-ins, and you may need to sign in again.",
    "one tab out of an Isolated Workspace"
  );
  Assert.equal(
    moveAcrossJarsText("Home", 2, { from: true }).body,
    "The 2 tabs are leaving an Isolated Workspace and reload in “Home” with your sign-ins, and you may need to sign in again.",
    "tabs out of one"
  );
  Assert.equal(
    moveAcrossJarsText("Agent", 1).body,
    "It reloads in “Agent”, which has separate sign-ins. You may need to sign in again.",
    "another jar that is no Isolated Workspace"
  );
});
