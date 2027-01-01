/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's first run (first-run spec §3, revamped by the 2026-11-09 spec),
 * opened by `SvalFirstRun.sys.mjs`.
 *
 * One section per step, one shown at a time. `SvalFirstRunModel` decides which
 * step follows which; this page renders the step, collects the answer and
 * calls the opener's `actions` for every effect. Continue performs the step
 * through `actions.apply` before moving on (spec §3.3), and the end of the
 * flow is `actions.end`, which the welcome follows.
 *
 * It answers through `window.arguments[0].result`, which the opener reads once
 * the dialog has closed: `{ outcome, answers, completed }`, where `outcome` is
 * `done` or `later` and `completed` lists the steps continued through. A
 * dialog closed any other way leaves `result` null.
 *
 * A classic script in a chrome document, like `new-workspace.js`, so the
 * modules come through `ChromeUtils`.
 */

/* import-globals-from import-picker.js */
/* import-globals-from workspace-form.js */
/* import-globals-from first-run-intro.js */

"use strict";

const { SvalFirstRunModel } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFirstRunModel.sys.mjs"
);
const { SvalBlocking } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBlocking.sys.mjs"
);
const { SvalPasswordManager } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPasswordManager.sys.mjs"
);
const { SvalKagi } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKagi.sys.mjs"
);
const { SvalColor } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);
const { iconURL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
);
const { TOOLBAR_PLACES } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);
const { htmlElement, shadeScrollEdges } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDom.sys.mjs"
);
const { SvalLog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLog.sys.mjs"
);
const { SvalMenu } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMenu.sys.mjs"
);
const { raceTimeout } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTimeout.sys.mjs"
);
const {
  normalizeCode,
  groupCodeField,
  friendlyFolderName,
  cloudServiceOf,
  randomWorkspaceEmoji,
  showsWaitNotice,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const { LAUNCHER_KEY, keyOf, shortcutCaps, shortcutText } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
  );
const { SvalPairingLook } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPairing.sys.mjs"
);
const { EMOJI_GROUPS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEmojiData.sys.mjs"
);
const { drawableEmojiGroups, showInline } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEmojiPicker.sys.mjs"
);
const { readCard } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCard.sys.mjs"
);
const { renderCard } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCardArt.sys.mjs"
);
const { importFailureKind } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalImport.sys.mjs"
);
const { BOOKMARKS_TO } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalImportModel.sys.mjs"
);
const { harvestBrowser } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalImportSources.sys.mjs"
);
const {
  cloudMark,
  CLOUDS,
  cloudRoot,
  folderTrail,
  isRemoteRoot,
  parseCloudRoot,
  parseSmbRoot,
  remoteFolderPlace,
  remoteJoin,
  parseWebDavRoot,
  remoteServerName,
  serverAddress,
  smbRoot,
  webDavRoot,
  SvalRemoteFolder,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalRemoteFolder.sys.mjs"
);

const { STEPS } = SvalFirstRunModel;

/**
 * How long the waiting step looks before saying the files have not arrived.
 * Long enough that a quick provider never shows it, short enough that the user
 * is not left wondering (spec §3.2).
 */
const FIRST_RUN_NOTE_AFTER_MS = 30000;

/**
 * How long the dialog waits for its font and the engine list before it
 * shows anyway: a window-modal dialog that never shows would leave the
 * window unusable.
 */
const FIRST_RUN_READY_WAIT_MS = 2000;

/**
 * How long Skip setup waits for a step still being applied before it
 * goes on anyway. Leaving must not depend on the panel answering (spec §2).
 */
const FIRST_RUN_APPLY_WAIT_MS = 5000;

/** Sval's app icon and light-on-dark wordmark, from the branding masters. */
const FIRST_RUN_MARK_URL = "chrome://browser/content/sval/home/app-icon.svg";
const FIRST_RUN_WORDMARK_URL =
  "chrome://browser/content/sval/home/wordmark-light-on-dark.svg";

/**
 * Formats a message of `sval/first-run.ftl`. Named for this page because its
 * scripts share one scope.
 */
const firstRunText = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
).textFrom("sval/first-run.ftl");

/**
 * Stands for the Launcher's key caps in a heading's message, so that a
 * translation places the caps in its own sentence. A translation's text
 * cannot hold it by chance.
 */
const FIRST_RUN_KEYS_MARK = "\uFFFC";

/**
 * What each server's panel asks, in order: a field's name, and what sets it
 * apart. A Nextcloud's own page asks for the sign-in.
 */
const firstRunServerFields = () => ({
  smb: {
    host: { required: "required", placeholder: "nas.local" },
    share: {
      required: "required",
      placeholder: firstRunText("first-run-smb-share-placeholder"),
    },
    user: {},
    password: { type: "password" },
  },
  webdav: {
    host: { required: "required", placeholder: "nas.example.com/webdav" },
    user: {},
    password: { type: "password" },
  },
  nextcloud: {
    host: { required: "required", placeholder: "cloud.example.com" },
  },
});

/**
 * Every word the page shows, kept as one set. A sentence never names Sval's
 * own terms a new user has not met.
 */
const firstRunStrings = () => ({
  title: firstRunText("first-run-title"),
  back: firstRunText("first-run-back"),
  later: firstRunText("first-run-later"),
  // Every footer's first button. The dialog is modal, so the window's own
  // buttons and menus take no clicks until first run ends.
  quit: firstRunText("first-run-quit"),
  continue: firstRunText("first-run-continue"),
  startBrowsing: firstRunText("first-run-start-browsing"),
  tryAgain: firstRunText("first-run-try-again"),
  cancel: firstRunText("first-run-cancel"),
  // The progress bar's name, which a screen reader says with its value.
  progress: firstRunText("first-run-progress"),
  // The introduction's language button.
  language: {
    name: firstRunText("first-run-language"),
    progress: firstRunText("first-run-language-progress"),
    failed: language => firstRunText("first-run-language-failed", { language }),
  },
  chooseFolder: firstRunText("first-run-choose-folder"),
  connectSmb: firstRunText("first-run-connect-smb"),
  connectWebDav: firstRunText("first-run-connect-webdav"),
  connectCloud: name => firstRunText("first-run-connect-cloud", { name }),
  settingUp: where => firstRunText("first-run-setting-up", { where }),
  // As Settings' SMB and cloud dialogs say it (`settings-storage.js`).
  connecting: where => firstRunText("first-run-connecting", { where }),
  // The SMB server's and the cloud folder's panels, worded as Settings'
  // dialogs are (`settings-panes.html`).
  smb: {
    heading: firstRunText("first-run-smb-heading"),
    host: firstRunText("first-run-smb-host"),
    share: firstRunText("first-run-smb-share"),
    user: firstRunText("first-run-smb-user"),
    password: firstRunText("first-run-smb-password"),
    connect: firstRunText("first-run-smb-connect"),
    choose: host => firstRunText("first-run-smb-choose", { host }),
    notKept: firstRunText("first-run-smb-not-kept"),
  },
  webdav: {
    heading: firstRunText("first-run-webdav-heading"),
    host: firstRunText("first-run-smb-host"),
    user: firstRunText("first-run-smb-user"),
    password: firstRunText("first-run-smb-password"),
    connect: firstRunText("first-run-smb-connect"),
    choose: host => firstRunText("first-run-smb-choose", { host }),
  },
  nextcloud: {
    heading: firstRunText("first-run-nextcloud-heading"),
    host: firstRunText("first-run-smb-host"),
    connect: firstRunText("first-run-smb-connect"),
    choose: () =>
      firstRunText("first-run-cloud-heading", { name: "Nextcloud" }),
  },
  cloud: {
    heading: name => firstRunText("first-run-cloud-heading", { name }),
    up: firstRunText("first-run-cloud-up"),
    newFolder: firstRunText("first-run-cloud-new-folder"),
    folderName: firstRunText("first-run-cloud-folder-name"),
    newFolderValue: "Sval",
    create: firstRunText("first-run-cloud-create"),
    use: firstRunText("first-run-cloud-use"),
    loading: firstRunText("first-run-cloud-loading"),
    creating: name => firstRunText("first-run-cloud-creating", { name }),
    settingUp: name => firstRunText("first-run-cloud-setting-up", { name }),
    empty: firstRunText("first-run-cloud-empty"),
    emptyGoogleDrive: firstRunText("first-run-cloud-empty-googledrive"),
    signInFailed: name =>
      firstRunText("first-run-cloud-sign-in-failed", { name }),
    notKept: name => firstRunText("first-run-cloud-not-kept", { name }),
  },
  // The folder chosen, above its place, with the button that brings back
  // the ways to choose another.
  connectedTo: where => firstRunText("first-run-connected-to", { where }),
  folderChosen: firstRunText("first-run-folder-chosen"),
  changeFolder: firstRunText("first-run-change-folder"),
  chooseAnother: firstRunText("first-run-choose-another"),
  sendReport: firstRunText("first-run-send-report"),
  startNewInstead: firstRunText("first-run-start-new-instead"),
  startSyncingHere: firstRunText("first-run-start-syncing-here"),
  // A folder with no Workspaces in it. iCloud Drive on a device just set up
  // may still be bringing a folder's files.
  empty: firstRunText("first-run-folder-empty"),
  emptyICloud: firstRunText("first-run-folder-empty-icloud"),
  codeLabel: firstRunText("first-run-code-label"),
  codePlaceholder: "XXXX-XXXX-XXXX",
  codeWrong: firstRunText("first-run-code-wrong"),
  waitingFor: service =>
    service
      ? firstRunText("first-run-waiting-for-service", { service })
      : firstRunText("first-run-waiting"),
  waitingNote: (service, folder) =>
    service
      ? firstRunText("first-run-waiting-note-service", { folder })
      : firstRunText("first-run-waiting-note", { folder }),
  useBackup: firstRunText("first-run-use-backup"),
  backupLabel: firstRunText("first-run-backup-label"),
  adopting: firstRunText("first-run-adopting"),
  joined: firstRunText("first-run-joined"),
  // What the folder's problem (`SvalSharedFolder.folderProblem`) leaves the
  // user to do, and the buttons that do it.
  problems: {
    gone: {
      text: firstRunText("first-run-problem-gone"),
      actions: ["retry"],
    },
    denied: {
      text: firstRunText("first-run-problem-denied"),
      actions: ["chooseAnother"],
    },
    offline: {
      text: firstRunText("first-run-problem-offline"),
      actions: ["retry"],
    },
    "too-large": {
      text: firstRunText("first-run-problem-too-large"),
      actions: ["report"],
    },
    bug: {
      text: firstRunText("first-run-problem-bug"),
      actions: ["report", "startNew"],
    },
  },
  stepFailed: firstRunText("first-run-step-failed"),
  intro: {
    // Each frame's heading is a list of parts; `keys` stands for the
    // Launcher's key caps.
    // The first frame is Sval's own welcome; the others each have a scene
    // (`first-run-intro.js`), in order.
    frames: [
      {
        heading: [firstRunText("first-run-intro-welcome-heading")],
        body: firstRunText("first-run-intro-welcome-body"),
      },
      {
        heading: [firstRunText("first-run-intro-workspaces-heading")],
        body: firstRunText("first-run-intro-workspaces-body"),
      },
      {
        // One message, cut where its `$keys` stands. Fluent may wrap a
        // value in the marks that isolate its direction (U+2068, U+2069),
        // which go with the mark because the caps are an element.
        heading: firstRunText("first-run-intro-launcher-heading", {
          keys: FIRST_RUN_KEYS_MARK,
        })
          .split(new RegExp(`\u2068?${FIRST_RUN_KEYS_MARK}\u2069?`))
          .flatMap((part, at) => (at ? [{ keys: true }, part] : [part])),
        body: firstRunText("first-run-intro-launcher-body"),
      },
      {
        heading: [firstRunText("first-run-intro-data-heading")],
        body: firstRunText("first-run-intro-data-body"),
      },
    ],
    next: firstRunText("first-run-intro-next"),
    back: firstRunText("first-run-back"),
    getStarted: firstRunText("first-run-intro-get-started"),
    skip: firstRunText("first-run-intro-skip"),
    // The scenes' canned content (`first-run-intro.js`). `keyword` and
    // `siteEngine` name a real alias of Sval's and its engine.
    scenes: {
      newTab: firstRunText("first-run-scene-new-tab"),
      workspaces: [
        {
          name: firstRunText("first-run-scene-work-name"),
          emoji: "💼",
          color: "blue",
          tabs: [
            firstRunText("first-run-scene-work-tab-roadmap"),
            firstRunText("first-run-scene-work-tab-inbox"),
          ],
          split: [
            firstRunText("first-run-scene-work-split-review"),
            firstRunText("first-run-scene-work-split-spec"),
          ],
          group: {
            name: firstRunText("first-run-scene-work-group-name"),
            color: "cyan",
            tabs: [
              firstRunText("first-run-scene-work-group-tab-press"),
              firstRunText("first-run-scene-work-group-tab-status"),
            ],
          },
        },
        {
          name: firstRunText("first-run-scene-home-name"),
          emoji: "🏠",
          color: "green",
          tabs: [
            firstRunText("first-run-scene-home-tab-groceries"),
            firstRunText("first-run-scene-home-tab-bill"),
            firstRunText("first-run-scene-home-tab-recipes"),
          ],
          group: {
            name: firstRunText("first-run-scene-home-group-name"),
            color: "yellow",
            tabs: [
              firstRunText("first-run-scene-home-group-tab-seeds"),
              firstRunText("first-run-scene-home-group-tab-tomato"),
            ],
          },
        },
        {
          name: firstRunText("first-run-scene-trip-name"),
          emoji: "✈️",
          color: "orange",
          tabs: [
            firstRunText("first-run-scene-trip-tab-flights"),
            firstRunText("first-run-scene-trip-tab-apartment"),
            firstRunText("first-run-scene-trip-tab-tram"),
          ],
          group: {
            name: firstRunText("first-run-scene-trip-group-name"),
            color: "pink",
            tabs: [
              firstRunText("first-run-scene-trip-group-tab-pasteis"),
              firstRunText("first-run-scene-trip-group-tab-market"),
            ],
          },
        },
      ],
      launcher: {
        color: "green",
        query: firstRunText("first-run-scene-launcher-query"),
        stillQuery: firstRunText("first-run-scene-launcher-query-start"),
        engine: "DuckDuckGo",
        tab: {
          title: firstRunText("first-run-scene-launcher-tab-title"),
          url: "stays.example.com/lisbon/alfama",
          workspace: firstRunText("first-run-scene-trip-name"),
          emoji: "✈️",
          color: "orange",
        },
        history: [
          {
            title: firstRunText("first-run-scene-launcher-history-title"),
            url: "trams.example.com/lisbon/28",
          },
        ],
        suggestions: [
          firstRunText("first-run-scene-launcher-suggestion-weather"),
          firstRunText("first-run-scene-launcher-suggestion-train"),
        ],
        keyword: "@maps",
        siteEngine: "OpenStreetMap",
        siteQuery: firstRunText("first-run-scene-launcher-site-query"),
      },
      protection: {
        host: "news.example.com",
        trackers: 23,
        ads: 9,
        fingerprinters: 2,
      },
    },
  },
  steps: {
    question: {
      heading: firstRunText("first-run-question-heading"),
      options: {
        new: firstRunText("first-run-question-new"),
        join: firstRunText("first-run-question-join"),
      },
      details: {
        new: firstRunText("first-run-question-new-detail"),
        join: firstRunText("first-run-question-join-detail"),
      },
    },
    joinFolder: {
      heading: firstRunText("first-run-join-folder-heading"),
      body: firstRunText("first-run-join-folder-body"),
    },
    joinCode: {
      heading: firstRunText("first-run-join-code-heading"),
      body: firstRunText("first-run-join-code-body"),
    },
    joinBackup: {
      heading: firstRunText("first-run-join-backup-heading"),
      body: firstRunText("first-run-join-backup-body"),
    },
    import: {
      heading: firstRunText("first-run-import-heading"),
      body: firstRunText("first-run-import-body"),
      arcCard: firstRunText("first-run-import-arc-card"),
    },
    workspace: {
      heading: firstRunText("first-run-workspace-heading"),
      body: firstRunText("first-run-workspace-body"),
      name: SvalFirstRunModel.FIRST_WORKSPACE_NAME,
      emoji: firstRunText("first-run-workspace-emoji"),
    },
    search: {
      heading: firstRunText("first-run-search-heading"),
      joinBody: engine =>
        firstRunText("first-run-search-join-body", { engine }),
      details: {
        ddg: firstRunText("first-run-search-detail-ddg"),
        startpage: firstRunText("first-run-search-detail-startpage"),
        brave: firstRunText("first-run-search-detail-brave"),
        kagi: firstRunText("first-run-search-detail-kagi"),
        google: firstRunText("first-run-search-detail-google"),
        bing: firstRunText("first-run-search-detail-bing"),
        ecosia: firstRunText("first-run-search-detail-ecosia"),
        qwant: firstRunText("first-run-search-detail-qwant"),
        perplexity: firstRunText("first-run-search-detail-perplexity"),
        wikipedia: firstRunText("first-run-search-detail-wikipedia"),
      },
      kagi: firstRunText("first-run-search-kagi"),
      kagiSignIn: firstRunText("first-run-search-kagi-sign-in"),
      kagiOpen: firstRunText("first-run-search-kagi-open"),
      kagiOpenAgain: firstRunText("first-run-search-kagi-open-again"),
      kagiSignedIn: firstRunText("first-run-search-kagi-signed-in"),
    },
    privacy: {
      heading: firstRunText("first-run-privacy-heading"),
      options: {
        off: firstRunText("first-run-privacy-off"),
        balanced: firstRunText("first-run-privacy-balanced"),
        strict: firstRunText("first-run-privacy-strict"),
      },
      details: {
        off: firstRunText("first-run-privacy-off-detail"),
        balanced: firstRunText("first-run-privacy-balanced-detail"),
        strict: firstRunText("first-run-privacy-strict-detail"),
      },
      alwaysOn: firstRunText("first-run-privacy-always-on"),
    },
    passwordManager: {
      heading: firstRunText("first-run-password-manager-heading"),
      body: firstRunText("first-run-password-manager-body"),
      options: {
        ...Object.fromEntries(
          SvalPasswordManager.MANAGERS.map(manager => [
            manager.key,
            manager.name,
          ])
        ),
        none: firstRunText("first-run-password-manager-none"),
      },
      details: {
        none: firstRunText("first-run-password-manager-none-detail"),
      },
    },
    more: {
      heading: firstRunText("first-run-more-heading"),
      body: firstRunText("first-run-more-body"),
      panelSide: {
        title: firstRunText("first-run-more-panel-side-title"),
        text: firstRunText("first-run-more-panel-side-text"),
        options: {
          left: firstRunText("first-run-more-panel-side-left"),
          right: firstRunText("first-run-more-panel-side-right"),
        },
      },
      toolbar: {
        title: firstRunText("first-run-more-toolbar-title"),
        text: firstRunText("first-run-more-toolbar-text"),
        options: {
          above: firstRunText("first-run-more-toolbar-above"),
          panel: firstRunText("first-run-more-toolbar-panel"),
          "zero-g": firstRunText("first-run-more-toolbar-zero-g"),
        },
      },
      agents: {
        title: firstRunText("first-run-more-agents-title"),
        text: firstRunText("first-run-more-agents-text"),
        options: {
          off: firstRunText("first-run-more-off"),
          on: firstRunText("first-run-more-on"),
        },
      },
      defaultBrowser: {
        title: firstRunText("first-run-more-default-browser-title"),
        text: firstRunText("first-run-more-default-browser-text"),
        options: {
          true: firstRunText("first-run-more-default-browser-yes"),
          false: firstRunText("first-run-more-default-browser-no"),
        },
      },
      directSync: {
        title: firstRunText("first-run-more-direct-sync-title"),
        text: firstRunText("first-run-more-direct-sync-text"),
        options: {
          true: firstRunText("first-run-more-on"),
          false: firstRunText("first-run-more-off"),
        },
      },
      tools: firstRunText("first-run-more-tools"),
      toolsDetail: firstRunText("first-run-more-tools-detail"),
    },
    welcome: {
      // The card stores its title in capitals, as its art draws it; a
      // sentence names it in title case.
      heading: title =>
        firstRunText("first-run-welcome-heading", {
          title: title
            .toLowerCase()
            .replace(/(^|[\s-])\p{L}/gu, c => c.toUpperCase()),
        }),
      cards: {
        new: firstRunText("first-run-welcome-card"),
        arc: firstRunText("first-run-welcome-card-arc"),
        synced: firstRunText("first-run-welcome-card"),
      },
      sync: {
        new: firstRunText("first-run-welcome-sync-new"),
        join: firstRunText("first-run-welcome-sync-join"),
        here: firstRunText("first-run-welcome-sync-here"),
      },
      setUpSync: firstRunText("first-run-welcome-set-up-sync"),
      importing: browser =>
        firstRunText("first-run-welcome-importing", { browser }),
      imported: browsers =>
        firstRunText("first-run-welcome-imported", { browsers }),
    },
  },
  // The tour's one mention of the Launcher's key (launcher spec §8), in
  // `sval/launcher.ftl`.
  tip: "launcher-tour-tip",
});

/**
 * The page's words and the servers' fields in the language Sval is in.
 * `_redraw` makes both again when that language changes.
 */
let SERVER_FIELDS = Object.freeze(firstRunServerFields());
let STRINGS = Object.freeze(firstRunStrings());

/** Each choice's glyph, a name in `SvalIcons`. */
const GLYPHS = Object.freeze({
  [STEPS.question]: { new: "new-sync", join: "device" },
  [STEPS.privacy]: {
    off: "privacy-off",
    balanced: "privacy-balanced",
    strict: "privacy-strict",
  },
  [STEPS.passwordManager]: { [SvalPasswordManager.NONE]: "none" },
});

/** Each card's glyph on "A few more things"; the panel's follows its side. */
const MORE_GLYPHS = Object.freeze({
  panelSide: { left: "panel-on-left", right: "panel-on-right" },
  toolbar: "tabs",
  agents: "agents",
  defaultBrowser: "default-browser",
  directSync: "crosslink",
});

/**
 * Each password manager's own logo, so the user finds theirs by sight. "None"
 * has a glyph in `GLYPHS` instead.
 */
const LOGOS = Object.freeze({
  [STEPS.passwordManager]: Object.fromEntries(
    SvalPasswordManager.MANAGERS.map(manager => [
      manager.key,
      `chrome://browser/content/sval/password-managers/${manager.key}.png`,
    ])
  ),
});

/**
 * The choice steps drawn as dense rows, so a long list fits the sheet with
 * its notice (spec §3.1: all ten engines, and every password manager).
 */
const DENSE = Object.freeze([STEPS.search, STEPS.passwordManager]);

/**
 * The steps that are one choice, the answer each sets and its values. The
 * search step's values arrive from `actions.searchEngines()`.
 */
const CHOICES = Object.freeze({
  [STEPS.question]: { field: "path", values: ["new", "join"] },
  [STEPS.search]: { field: "search", values: [] },
  [STEPS.privacy]: { field: "adblock", values: SvalBlocking.CURATED_LEVELS },
  [STEPS.passwordManager]: {
    field: "passwordManager",
    values: SvalPasswordManager.choices(),
  },
});

/**
 * "A few more things": each card's answer and its values. On covers both
 * answers that turn agent access on; the checkbox under it says whether
 * sites may offer tools (`accepted` lists every answer an earlier run may
 * have left).
 */
const MORE = Object.freeze({
  panelSide: { field: "panelSide", values: ["left", "right"] },
  toolbar: { field: "toolbar", values: TOOLBAR_PLACES },
  agents: {
    field: "agents",
    values: ["off", "on"],
    accepted: SvalFirstRunModel.AGENT_CHOICES,
    read: answers => (answers.agents === "off" ? "off" : "on"),
    write: (answers, value) => {
      if (value === "off") {
        answers.agents = "off";
      } else if (answers.agents === "off") {
        answers.agents = "on";
      }
    },
  },
  defaultBrowser: { field: "defaultBrowser", values: [true, false] },
  directSync: { field: "directSync", values: [false, true] },
});

/**
 * The answers each step decides, so Skip setup keeps what was continued
 * through and takes its own answers for the rest.
 */
const STEP_FIELDS = Object.freeze({
  [STEPS.joinFolder]: ["folder"],
  [STEPS.search]: ["search"],
  [STEPS.privacy]: ["adblock"],
  [STEPS.import]: ["importPlan"],
  [STEPS.workspace]: ["workspace"],
  [STEPS.passwordManager]: ["passwordManager"],
  [STEPS.more]: SvalFirstRunModel.MORE_FIELDS,
});

/** The steps a join is shown on, which offer what a failed one can do. */
const JOINING = Object.freeze([
  STEPS.joinFolder,
  STEPS.joinCode,
  STEPS.joinBackup,
]);

/** The steps with a subtitle under their heading. */
const SUBTITLED = Object.freeze([
  STEPS.joinFolder,
  STEPS.joinCode,
  STEPS.joinBackup,
  STEPS.import,
  STEPS.workspace,
  STEPS.search,
  STEPS.passwordManager,
  STEPS.more,
]);

const DRAWN = Object.freeze(
  Object.values(STEPS).filter(step => step !== STEPS.done)
);

const SvalFirstRunPage = {
  /**
   * What the opener passed in: `{ actions, facts, roots, result }`.
   */
  _args: null,

  _answers: null,

  _facts: null,

  _step: null,

  /** Each continued step's answers as they were on its Continue. */
  _confirmed: null,

  /**
   * What an interrupted first run already applied, by field, which Skip
   * setup keeps whether or not its step is continued through again.
   */
  _earlier: null,

  /** Whether an action the page waits on is running. */
  _busy: false,

  /**
   * The folder the join step is setting up while its sign-in is saved and
   * Sval reaches it, or null.
   */
  _working: null,

  /**
   * What the folder panel browses while it is open: `service`, a key of
   * `CLOUDS`, `nextcloud`, or null for a server signed in to by hand; `form`,
   * the panel Back goes to from the top, when one named the server; `top`,
   * the root of the share, the server's folder or the user's files; `auth`, the sign-in for it; and `folder`, the one it
   * shows, `/`-separated below `top`.
   */
  _cloud: null,

  /** The normalized pairing code, once the code step has accepted one. */
  _code: null,

  /**
   * Where pairing is: `idle`, `looking`, `adopting`, `failed`, or `landed`.
   * Landed is final: the dialog never claims or adopts again.
   */
  _join: "idle",

  /**
   * What Try again repeats once joining has failed: `look` claims with the
   * same code again, `adopt` adopts the claimed key again, and `restore`
   * restores the typed backup again.
   */
  _retry: null,

  /** The waiting step's look for the code, a `SvalPairingLook`. */
  _claims: null,

  _noteTimer: null,

  /** Whether a normal window is signed in to Kagi, as last heard. */
  _kagiSignedIn: false,

  /** The `actions.apply` under way, or null. */
  _applying: null,

  /**
   * How the flow ended, `done` or `later`, once `actions.end` has been
   * asked; null before. The welcome follows it.
   */
  _ended: null,

  /** Set once the dialog is answering, so it answers once. */
  _finishing: false,

  /** The import step's `SvalImportPicker`, once it is drawn. */
  _importPicker: null,

  /** The Workspace step's `SvalWorkspaceForm`. */
  _workspaceForm: null,

  /** The introduction's scenes (`SvalFirstRunIntro.build`). */
  _intro: null,

  /** The introduction's heroes: the welcome's, then each scene's. */
  _heroes: null,

  /** Which of the introduction's frames shows. */
  _frame: 0,

  /** Each engine's name, by id, for the joining device's line. */
  _engineNames: null,

  /** The engines the search step draws, as the opener gave them. */
  _engines: null,

  /**
   * The languages Sval can be in, once the opener has listed more than one:
   * `{ current, languages, changing, share, failed }`. `current` is the code
   * of the one Sval is in, `changing` the code of one being changed to with
   * `share` of it downloaded, and `failed` the name of one that could not
   * be had. Null without a list, and the introduction then has no language
   * button.
   */
  _language: null,

  /** The name the Workspace step offers, in the language it was drawn in. */
  _offeredName: null,

  /** What the welcome shows, once it has: `{ card, syncing }`. */
  _welcome: null,

  /**
   * The welcome's import: `{ items, report, running }`, one item per plan
   * entry run, `{ entry, state, kind, error }`, as the import page keeps
   * them; null when nothing is imported.
   */
  _import: null,

  /**
   * A failed join's problem, a key of `STRINGS.problems`, or null; with the
   * join's own failure name, which a report carries.
   */
  _problem: null,

  _failure: null,

  /** Counts Kagi sign-ins asked for, so only the latest one's end is said. */
  _kagiAsks: 0,

  /** Set from a step being shown until the task that showed it ends. */
  _settling: false,

  /** How many choices are drawn, so each has ids of its own. */
  _options: 0,

  _gone: false,

  start() {
    this._args = window.arguments?.[0] ?? {};
    this._actions = this._args.actions;
    this._claims = new SvalPairingLook({ timers: window });
    this._answers = SvalFirstRunModel.defaults();
    this._facts = { ...this._args.facts };
    // Sval already the default leaves the card out (2026-11-09 spec §3.6),
    // so nothing asks the system again.
    if (this._facts.isDefaultBrowser) {
      this._answers.defaultBrowser = false;
    }
    this._confirmed = new Map();
    this._engineNames = {};
    this._engines = [];
    this._presetEarlier(this._facts.earlier ?? {});
    document.title = STRINGS.title;

    this._main = document.querySelector("sval-dialog");
    this._announcer = htmlElement(document, "p", {
      attrs: {
        class: "sval-visually-hidden",
        "aria-live": "polite",
      },
    });
    for (const step of DRAWN) {
      this._main.append(this._buildSection(step));
    }
    this._main.append(this._announcer);

    this._loadImport();
    this._loadLanguages();
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalText.sys.mjs"
    ).onLanguageChange(window, () => this._redraw());

    // The sheet's size is its stylesheet's, the same for every step, so it
    // waits only for Outfit and the engines, which it is drawn with when
    // they come in time.
    this._main.pending = Promise.all([
      this._bounded(this._loadEngines()),
      this._bounded(document.fonts.load('15px "Outfit"')),
    ]);
    this._main.defaultFocus = () => this._stepFocus();

    this._main.addEventListener("click", this);
    this._main.addEventListener("change", this);
    this._main.addEventListener("input", this);
    this._main.addEventListener("focusin", this);
    this._main.addEventListener("submit", this);
    window.addEventListener("keydown", this);
    window.addEventListener("unload", () => {
      this._gone = true;
      this._stopLooking();
      this._intro?.stop();
    });

    this._show(STEPS.intro);
    // No step came before the introduction, so no Continue can be aimed at
    // one. Its settling timer may also run late: the dialog box stays
    // hidden until it is sized, and a hidden document's timers may be
    // throttled.
    this._settling = false;
  },

  /**
   * Has the import step's picker read the other browsers. Reading them
   * takes a moment, so it starts as the picker is drawn and is done long
   * before the user reaches the step.
   */
  _loadImport() {
    this._importPicker?.load().catch(err => {
      SvalLog.warn(
        `first run: other browsers were not read (${SvalLog.errorName(err)})`
      );
    });
  },

  /**
   * Draws the dialog again in the language Sval has changed to: the words
   * are read again and every section built from them, since each section's
   * text is set as it is built. The answers, the step and frame shown, what
   * the fields hold, the lines said and the focus stay as they were.
   *
   * The import step's picker starts over, reading the other browsers again:
   * the names it offers are in the language it read them in. Its choices
   * are the plan's once the step has been continued through. An open emoji
   * picker closes, and a line whose words the opener gave keeps them.
   */
  _redraw() {
    if (this._gone || this._finishing) {
      return;
    }
    const step = this._step;
    const old = new Map(
      [...this._main.querySelectorAll(":scope > section")].map(section => [
        section.dataset.step,
        section,
      ])
    );
    const focus = this._focusPath();
    const scroll = old.get(step).querySelector(".sval-fr-content")?.scrollTop;
    const typed = new Map();
    const lines = new Map();
    for (const [name, section] of old) {
      // The Workspace step's form carries its own fields over, and the
      // import step's picker draws its own once it has read the browsers.
      if (name !== STEPS.workspace && name !== STEPS.import) {
        for (const field of section.querySelectorAll("sval-field")) {
          typed.set(this._fieldKey(name, field), field.value);
        }
      }
      const status = section.querySelector(".sval-fr-status");
      if (!status) {
        continue;
      }
      const text =
        status.textContent || section.querySelector(".sval-fr-code")?.error;
      const join = section.querySelector(".sval-fr-join");
      lines.set(name, {
        text,
        said: status.dataset.said ?? "",
        tone: status.dataset.tone,
        // Whether the page's own words are what the line says.
        own: !!text && this._wordsFor(status.dataset.said) === text,
        join: join?.textContent,
        joinSaid: join?.dataset.said ?? "",
        joinOwn:
          !!join?.textContent &&
          this._wordsFor(join.dataset.said) === join.textContent,
        note: !!section.querySelector(".sval-fr-note")?.textContent,
      });
    }
    const folderStep = old.get(STEPS.joinFolder);
    const connecting = folderStep.dataset.connecting;
    const keychain =
      connecting &&
      folderStep.querySelector(`.sval-fr-${connecting} .sval-fr-keychain`)
        ?.hidden === false;
    const card = old.get(STEPS.welcome).querySelector(".sval-fr-card-slot");

    SERVER_FIELDS = Object.freeze(firstRunServerFields());
    STRINGS = Object.freeze(firstRunStrings());
    document.title = STRINGS.title;
    this._intro.stop();
    for (const section of old.values()) {
      section.remove();
    }
    this._importPicker = null;
    this._announcer.before(...DRAWN.map(name => this._buildSection(name)));
    this._loadImport();
    for (const engine of this._engines) {
      this._drawEngine(engine);
    }
    this._kagiNote();
    if (this._welcome) {
      this._drawWelcome();
      this._in(".sval-fr-card-slot", STEPS.welcome).append(...card.childNodes);
    }

    for (const section of this._main.querySelectorAll(":scope > section")) {
      const name = section.dataset.step;
      section.hidden = name !== step;
      for (const field of section.querySelectorAll("sval-field")) {
        const value = typed.get(this._fieldKey(name, field));
        if (value !== undefined) {
          field.value = value;
        }
      }
    }
    if (connecting && (connecting !== "cloud" || this._cloud)) {
      const section = this._section(STEPS.joinFolder);
      const panel = section.querySelector(`.sval-fr-${connecting}`);
      section.dataset.connecting = connecting;
      this._holdLines(panel);
      panel.hidden = false;
      const bar = panel.querySelector(".sval-fr-keychain");
      if (bar) {
        bar.hidden = !keychain;
      }
      if (connecting === "cloud") {
        section.querySelector("#sval-fr-cloud-heading").textContent =
          this._cloud.heading();
        // Before the lines are put back, since a listing clears the step's.
        this._browseCloud(this._cloud.folder);
      }
    }
    for (const [name, line] of lines) {
      if (line.text) {
        this._status(
          line.own ? this._wordsFor(line.said) : line.text,
          name,
          line.tone ?? "warn",
          line.said
        );
      }
      const join = this._in(".sval-fr-join", name);
      if (join && line.join) {
        join.textContent = line.joinOwn
          ? this._wordsFor(line.joinSaid)
          : line.join;
        join.dataset.said = line.joinSaid;
      }
      if (line.note) {
        this._in(".sval-fr-note", name).textContent = STRINGS.waitingNote(
          this._folderService(),
          this._folderName(this._answers.folder ?? "")
        );
      }
    }

    if (step === STEPS.intro) {
      this._syncIntro();
    } else {
      this._sync();
    }
    if (step === STEPS.workspace) {
      this._previewWorkspace();
    }
    if (scroll) {
      this._in(".sval-fr-content").scrollTop = scroll;
    }
    this._loadLanguages();
    const target =
      focus && this._section(step).querySelectorAll(focus.selector)[focus.at];
    if (target) {
      // A Sval element takes focus once it has drawn its own control.
      Promise.resolve(target.updateComplete).then(() => {
        if (!this._gone && target.isConnected) {
          target.focus();
        }
      });
    } else if (focus) {
      this._focusStep();
    }
  },

  /**
   * @param {string} step A field's step.
   * @param {Element} field A `sval-field`.
   * @returns {string} What tells the field from the page's others.
   */
  _fieldKey(step, field) {
    return `${step} ${field.id || field.className}`;
  },

  /**
   * @returns {?{selector: string, at: number}} Where focus is in the shown
   *   step, as the same control is found once the step is drawn again; null
   *   when focus is nowhere in it.
   */
  _focusPath() {
    const section = this._section(this._step);
    const el = document.activeElement;
    if (!el || el === section || !section.contains(el)) {
      return null;
    }
    const selector = el.id
      ? `#${CSS.escape(el.id)}`
      : el.localName +
        [...el.classList].map(name => `.${CSS.escape(name)}`).join("");
    return {
      selector,
      at: [...section.querySelectorAll(selector)].indexOf(el),
    };
  },

  /**
   * @param {string} said A status or join line's `data-said`.
   * @returns {?string} The page's own words for it, or null for a line
   *   whose words the opener gave.
   */
  _wordsFor(said) {
    switch (said) {
      case "code-wrong":
        return STRINGS.codeWrong;
      case "step-failed":
        return STRINGS.stepFailed;
      case "adopting":
        return STRINGS.adopting;
      case "joined":
        return STRINGS.joined;
      case "waiting":
        return this._waitingText();
    }
    return STRINGS.problems[said]?.text ?? null;
  },

  /**
   * Presets what an interrupted first run already applied, and counts each
   * step whose answers it all holds as continued through, so Skip setup
   * keeps it: a re-run loses nothing already answered (spec §3.3). A value
   * the step does not offer is left at the step's default.
   *
   * @param {object} earlier The answers, by field.
   */
  _presetEarlier(earlier) {
    const offered = (field, value) => {
      const choice = [...Object.values(CHOICES), ...Object.values(MORE)].find(
        c => c.field === field
      );
      const values = choice?.accepted ?? choice?.values;
      return !values?.length || values.includes(value);
    };
    this._earlier = Object.fromEntries(
      Object.entries(earlier).filter(([field, value]) => offered(field, value))
    );
    Object.assign(this._answers, this._earlier);
    for (const [step, fields] of Object.entries(STEP_FIELDS)) {
      if (fields.every(field => field in this._earlier)) {
        this._confirmed.set(
          step,
          Object.fromEntries(fields.map(field => [field, this._earlier[field]]))
        );
      }
    }
  },

  /**
   * Resolves once `promise` settles, or after the ready wait; never
   * rejects. It runs on the window's own clock: the opener's clock may be a
   * test's, which moves only by hand.
   *
   * @param {Promise|undefined} promise
   * @returns {Promise<void>}
   */
  async _bounded(promise) {
    await raceTimeout(
      Promise.resolve(promise).catch(() => {}),
      FIRST_RUN_READY_WAIT_MS,
      window
    );
  },

  /**
   * One of the sheet's buttons, a `sval-button` named by its class.
   *
   * @param {string} kind The button's name, which follows `sval-fr-` in its
   *   class.
   * @param {?string} [text] Its label.
   * @param {object} [options]
   * @param {string} [options.type] `sval-button`'s `type`.
   * @param {boolean} [options.submit] Whether it submits its form.
   * @returns {Element}
   */
  _button(kind, text = null, { type = "secondary", submit = false } = {}) {
    return htmlElement(
      document,
      "sval-button",
      {
        attrs: {
          class: `sval-fr-${kind}`,
          type,
          ...(submit ? { submit: "" } : {}),
        },
      },
      text
    );
  },

  _section(step) {
    return this._main.querySelector(`section[data-step="${step}"]`);
  },

  _in(selector, step = this._step) {
    return this._section(step).querySelector(selector);
  },

  /**
   * One step's section. The introduction and the welcome have their own
   * layouts; every other step has a header with the progress bar, heading
   * and subtitle, what the step offers, and Skip setup, Back and Continue.
   *
   * @param {string} step A step of `SvalFirstRunModel.STEPS`.
   * @returns {Element} the section.
   */
  _buildSection(step) {
    const headingId = `sval-fr-${step}-heading`;
    const section = htmlElement(document, "section", {
      attrs: {
        "data-step": step,
        "aria-labelledby": headingId,
      },
    });
    section.hidden = true;
    if (step === STEPS.intro) {
      return this._buildIntro(section, headingId);
    }
    if (step === STEPS.welcome) {
      return this._buildWelcome(section, headingId);
    }
    const words = STRINGS.steps[step];
    const bodyId = `sval-fr-${step}-body`;
    const alwaysId = `sval-fr-${step}-always`;

    const head = htmlElement(document, "header", {
      attrs: {
        class: "sval-fr-head sval-edge-above",
      },
    });
    const bar = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-progress",
        role: "progressbar",
        "aria-label": STRINGS.progress,
        "aria-valuemin": "0",
        "aria-valuemax": "100",
      },
    });
    bar.append(
      htmlElement(document, "div", {
        attrs: { class: "sval-fr-progress-fill" },
      })
    );
    head.append(
      bar,
      htmlElement(
        document,
        "h1",
        { attrs: { id: headingId, tabindex: "-1" } },
        words.heading
      )
    );
    if (SUBTITLED.includes(step)) {
      head.append(
        htmlElement(
          document,
          "p",
          { attrs: { id: bodyId, class: "sval-fr-body" } },
          words.body ?? ""
        )
      );
    }

    // Gecko makes a scrolling box a Tab stop of its own
    // (`nsIFrame::IsFocusableDueToScrollFrame`) unless it has a tabindex.
    // Every step's content holds a control, and focus on one scrolls this
    // box from the keyboard (`PresShell::GetContentForScrolling`), so a
    // step that scrolls costs no extra Tab before its first control.
    const content = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-content",
        tabindex: "-1",
      },
    });
    const choice = CHOICES[step];
    if (choice) {
      // The group is named by the heading and described by the words the
      // choice depends on, which a screen reader says as focus enters it.
      const described = [];
      if (SUBTITLED.includes(step)) {
        described.push(bodyId);
      }
      if (words.alwaysOn) {
        described.push(alwaysId);
      }
      const group = htmlElement(document, "sval-choice", {
        attrs: {
          class: "sval-fr-options",
          name: `sval-fr-${step}`,
          look: "cards",
          "aria-labelledby": headingId,
        },
      });
      if (described.length) {
        group.setAttribute("aria-describedby", described.join(" "));
      }
      if (DENSE.includes(step)) {
        group.dataset.dense = "true";
      }
      // The search step's rows are its engines' (`_drawEngine`).
      for (const value of step === STEPS.search ? [] : choice.values) {
        group.append(
          this._option(step, value, words.options[String(value)], {
            detail: words.details?.[value],
            glyph: GLYPHS[step]?.[value],
            icon: LOGOS[step]?.[value],
          })
        );
      }
      if (step === STEPS.passwordManager) {
        // The list scrolls on its own while the logins hand-off shows below
        // it, so it carries its own ends for the edge shadows.
        const list = htmlElement(document, "div", {
          attrs: { class: "sval-fr-list" },
        });
        list.append(this._edgeMarker(), group, this._edgeMarker());
        content.append(list);
      } else {
        content.append(group);
      }
    }

    // Every step says what went wrong in one line (spec §8). It is always
    // present and filled in when due: a live region announces a change to its
    // text, and may say nothing when it is itself shown.
    let status = htmlElement(document, "p", {
      attrs: {
        class: "sval-fr-status sval-fr-notice",
        role: "status",
        "data-tone": "warn",
      },
    });

    switch (step) {
      case STEPS.joinFolder: {
        const zone = htmlElement(document, "div", {
          attrs: { class: "sval-fr-folder-zone" },
        });
        const ways = htmlElement(document, "div", {
          attrs: { class: "sval-fr-folder-ways" },
        });
        const way = (command, icon, label) => {
          const button = this._button(command);
          button.append(icon, label);
          return button;
        };
        const service = (id, name) =>
          way(
            `connect-${id}`,
            htmlElement(document, "img", {
              attrs: { class: "sval-fr-brand", src: cloudMark(id), alt: "" },
            }),
            STRINGS.connectCloud(name)
          );
        // In the order the iPhone's setup lists them.
        ways.append(
          way(
            "choose-folder",
            this._glyph("sync-to-folder"),
            STRINGS.chooseFolder
          ),
          ...Object.entries(CLOUDS).map(([id, name]) => service(id, name)),
          service("nextcloud", "Nextcloud"),
          way("connect-smb", this._glyph("sync-to-smb"), STRINGS.connectSmb),
          way(
            "connect-webdav",
            this._glyph("sync-to-webdav"),
            STRINGS.connectWebDav
          )
        );
        // The folder is said as it is shown: the native picker hands focus
        // back with nothing else announced.
        const chosen = htmlElement(document, "div", {
          attrs: { class: "sval-fr-folder-chosen" },
        });
        const said = htmlElement(document, "div", {
          attrs: { class: "sval-fr-folder-words", role: "status" },
        });
        said.append(
          htmlElement(document, "p", {
            attrs: { class: "sval-fr-folder-name" },
          }),
          htmlElement(document, "p", { attrs: { class: "sval-fr-folder" } })
        );
        chosen.append(
          htmlElement(document, "img", {
            attrs: { class: "sval-fr-folder-mark", alt: "" },
          }),
          said,
          this._button("change-folder", STRINGS.changeFolder)
        );
        // Saving a sign-in may wait on the Keychain, and reaching a remote
        // folder on the network: the step says it is working meanwhile.
        const working = htmlElement(document, "p", {
          attrs: {
            class: "sval-fr-working",
            role: "status",
          },
        });
        working.hidden = true;
        zone.append(chosen, ways, working);
        content.append(
          zone,
          ...Object.keys(SERVER_FIELDS).map(kind => this._buildServer(kind)),
          this._buildCloud(),
          status
        );
        break;
      }
      case STEPS.joinCode: {
        const field = htmlElement(document, "div", {
          attrs: { class: "sval-fr-field" },
        });
        const inputId = "sval-fr-code-input";
        const statusId = "sval-fr-code-status";
        status = htmlElement(document, "p", {
          attrs: {
            id: statusId,
            class: "sval-fr-status sval-fr-error",
            role: "alert",
          },
        });
        const input = htmlElement(document, "sval-field", {
          attrs: {
            id: inputId,
            class: "sval-fr-code",
            size: "code",
            autocomplete: "off",
            spellcheck: "false",
            placeholder: STRINGS.codePlaceholder,
            "aria-describedby": statusId,
          },
        });
        groupCodeField(input);
        field.append(
          htmlElement(
            document,
            "label",
            { attrs: { class: "sval-fr-label", for: inputId } },
            STRINGS.codeLabel
          ),
          input,
          status
        );
        const join = htmlElement(document, "p", {
          attrs: {
            class: "sval-fr-join",
            role: "status",
          },
        });
        join.hidden = true;
        content.append(
          field,
          this._button("use-backup", STRINGS.useBackup, { type: "quiet" }),
          join,
          htmlElement(document, "p", {
            attrs: {
              class: "sval-fr-note sval-fr-notice",
              role: "status",
              "data-tone": "neutral",
            },
          })
        );
        break;
      }
      case STEPS.joinBackup: {
        const field = htmlElement(document, "div", {
          attrs: { class: "sval-fr-field" },
        });
        const inputId = "sval-fr-backup-input";
        const statusId = "sval-fr-backup-status";
        status = htmlElement(document, "p", {
          attrs: {
            id: statusId,
            class: "sval-fr-status sval-fr-error",
            role: "alert",
          },
        });
        // A backup is thirteen groups of four, too long for one line of the
        // code field's type, so it wraps in a box of two.
        const input = htmlElement(document, "sval-field", {
          attrs: {
            id: inputId,
            class: "sval-fr-code sval-fr-backup-key",
            size: "code",
            multiline: "",
            rows: "2",
            autocomplete: "off",
            spellcheck: "false",
            "aria-describedby": statusId,
          },
        });
        field.append(
          htmlElement(
            document,
            "label",
            { attrs: { class: "sval-fr-label", for: inputId } },
            STRINGS.backupLabel
          ),
          input,
          status
        );
        const join = htmlElement(document, "p", {
          attrs: {
            class: "sval-fr-join",
            role: "status",
          },
        });
        join.hidden = true;
        content.append(field, join);
        break;
      }
      case STEPS.search: {
        const kagi = htmlElement(document, "div", {
          attrs: {
            class: "sval-fr-kagi sval-fr-notice",
            role: "note",
            "data-tone": "info",
          },
        });
        kagi.hidden = true;
        kagi.append(
          htmlElement(
            document,
            "p",
            { attrs: { class: "sval-fr-kagi-then", role: "status" } },
            words.kagi
          ),
          this._button("kagi-signin", words.kagiSignIn)
        );
        content.append(kagi);
        break;
      }
      case STEPS.privacy:
        content.append(
          htmlElement(
            document,
            "p",
            { attrs: { id: alwaysId, class: "sval-fr-always" } },
            words.alwaysOn
          )
        );
        break;
      case STEPS.import: {
        // The import page's own picker (import spec §5), with the logins
        // hand-off left to the password manager step, where the manager is
        // chosen.
        const host = htmlElement(document, "div", {
          attrs: { class: "sval-im-picker" },
        });
        const arc = htmlElement(
          document,
          "p",
          {
            attrs: {
              class: "sval-fr-arc-card sval-fr-notice",
              role: "note",
              "data-tone": "card",
            },
          },
          words.arcCard
        );
        arc.hidden = true;
        content.append(host, arc);
        if (this._facts.importAvailable) {
          this._importPicker = new SvalImportPicker(host, {
            roots: this._args.roots,
            logins: false,
            archive: true,
            onChange: () => {
              this._syncIfShown(STEPS.import);
              this._syncIfShown(STEPS.passwordManager);
            },
          });
        }
        break;
      }
      case STEPS.workspace:
        this._buildWorkspace(content);
        break;
      case STEPS.passwordManager: {
        const host = htmlElement(document, "div", {
          attrs: {
            class: "sval-fr-logins-host sval-edge-below",
          },
        });
        const logins = htmlElement(document, "div", {
          attrs: { class: "sval-fr-logins" },
        });
        logins.hidden = true;
        host.append(logins);
        content.append(host);
        break;
      }
      case STEPS.more:
        this._buildMore(content);
        break;
    }
    if (!status.parentNode) {
      content.append(status);
    }
    // What the user can do about a join that failed, under its line.
    if (JOINING.includes(step)) {
      const problem = htmlElement(document, "div", {
        attrs: { class: "sval-fr-problem" },
      });
      problem.hidden = true;
      if (step === STEPS.joinFolder) {
        content.append(
          htmlElement(document, "p", {
            attrs: {
              class: "sval-fr-empty sval-fr-notice",
              role: "status",
              "data-tone": "info",
            },
          })
        );
        problem.append(this._button("change-empty", STRINGS.chooseAnother));
      }
      problem.append(
        this._button("choose-another", STRINGS.chooseAnother),
        this._button("report", STRINGS.sendReport),
        this._button("start-new", STRINGS.startNewInstead)
      );
      if (step === STEPS.joinFolder) {
        problem.append(this._button("start-here", STRINGS.startSyncingHere));
      }
      content.append(problem);
    }

    const actions = htmlElement(document, "footer", {
      attrs: {
        class: "sval-fr-actions sval-edge-below",
      },
    });
    actions.append(
      this._button("quit", STRINGS.quit, { type: "quiet" }),
      this._button("later", STRINGS.later, { type: "quiet" }),
      htmlElement(document, "span", { attrs: { class: "sval-fr-spacer" } }),
      this._button("back", STRINGS.back)
    );
    if (JOINING.includes(step)) {
      const retry = this._button("retry", STRINGS.tryAgain, {
        type: "primary",
      });
      retry.hidden = true;
      actions.append(retry);
    }
    if (step === STEPS.joinCode) {
      // While the code step waits, Cancel stands where Continue stood.
      const cancel = this._button("cancel", STRINGS.cancel);
      cancel.hidden = true;
      actions.append(cancel);
    }
    actions.append(
      this._button("continue", STRINGS.continue, { type: "primary" })
    );
    const topMarker = this._edgeMarker();
    const bottomMarker = this._edgeMarker();
    content.prepend(topMarker);
    content.append(bottomMarker);
    section.append(head, content, actions);
    shadeScrollEdges(content, {
      topMarker,
      bottomMarker,
      top: head,
      bottom: actions,
    });
    const list = content.querySelector(".sval-fr-list");
    if (list) {
      shadeScrollEdges(list, {
        topMarker: list.firstElementChild,
        bottomMarker: list.lastElementChild,
        top: head,
        bottom: content.querySelector(".sval-fr-logins-host"),
      });
    }
    return section;
  },

  /**
   * @returns {Element} a mark at one end of a scroller's content, which
   *   `shadeScrollEdges` watches.
   */
  _edgeMarker() {
    return htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-edge",
        "aria-hidden": "true",
      },
    });
  },

  /**
   * The introduction (2026-11-09 spec §3.1): Sval's welcome, then three
   * frames, each a night-sky scene of the real components over its words,
   * moved through by Next and Back, the dots, the arrow keys and Enter. Skip
   * goes to the question.
   *
   * @param {Element} section The introduction's section.
   * @param {string} headingId The heading's id.
   * @returns {Element} the section.
   */
  _buildIntro(section, headingId) {
    const words = STRINGS.intro;
    section.classList.add("sval-fr-intro");
    const caps = this._launcherCaps();
    this._intro = SvalFirstRunIntro.build(document, { content: words.scenes });
    // The welcome's hero: Sval's mark and wordmark on the night sky.
    const welcome = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-intro-welcome",
        "aria-hidden": "true",
      },
    });
    const wordmark = htmlElement(document, "span", {
      attrs: { class: "sval-fr-wordmark" },
    });
    wordmark.append(
      htmlElement(document, "img", {
        attrs: { src: FIRST_RUN_WORDMARK_URL, alt: "" },
      })
    );
    welcome.append(
      htmlElement(document, "img", {
        attrs: {
          class: "sval-fr-mark",
          src: FIRST_RUN_MARK_URL,
          alt: "",
        },
      }),
      wordmark
    );
    this._heroes = [welcome, ...this._intro.heroes];
    const heroes = htmlElement(document, "div", {
      attrs: { class: "sval-fr-heroes" },
    });
    heroes.append(...this._heroes);
    // The heading says each frame as it changes: focus stays on the button
    // that moved it.
    const text = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-intro-text",
        "aria-live": "polite",
      },
    });
    text.append(
      htmlElement(document, "h1", { attrs: { id: headingId, tabindex: "-1" } }),
      htmlElement(document, "p", { attrs: { class: "sval-fr-body" } })
    );
    const dots = htmlElement(document, "div", {
      attrs: { class: "sval-fr-dots" },
    });
    words.frames.forEach((frame, i) => {
      const dot = htmlElement(document, "button", {
        attrs: {
          class: "sval-fr-dot",
          type: "button",
          "data-frame": String(i),
          "aria-label": this._headingText(frame.heading, caps),
        },
      });
      dot.append(
        htmlElement(document, "span", { attrs: { class: "sval-fr-dot-mark" } })
      );
      dots.append(dot);
    });
    const actions = htmlElement(document, "footer", {
      attrs: { class: "sval-fr-actions" },
    });
    actions.append(
      this._button("quit", STRINGS.quit, { type: "quiet" }),
      dots,
      htmlElement(document, "span", { attrs: { class: "sval-fr-spacer" } }),
      this._button("skip", words.skip, { type: "quiet" }),
      this._button("intro-back", words.back),
      this._button("next", words.next, { type: "primary" })
    );
    section.append(this._buildLanguage(), heroes, text, actions);
    return section;
  },

  /**
   * The introduction's language button, at the top of its welcome: a pill
   * naming the language Sval is in, which opens the list of languages, with
   * the bar that fills as a language downloads and the line that says one
   * could not be had. `_syncLanguage` fills and shows it.
   *
   * @returns {Element} the button's box, hidden.
   */
  _buildLanguage() {
    const words = STRINGS.language;
    const box = htmlElement(document, "div", {
      attrs: { class: "sval-fr-language" },
    });
    box.hidden = true;
    const button = this._button("language-button");
    button.setAttribute("size", "small");
    button.setAttribute("icon", iconURL("language"));
    button.setAttribute("aria-haspopup", "listbox");
    button.setAttribute("aria-expanded", "false");
    button.setAttribute("title", words.name);
    const bar = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-progress sval-fr-language-bar",
        role: "progressbar",
        "aria-label": words.progress,
        "aria-valuemin": "0",
        "aria-valuemax": "100",
      },
    });
    bar.hidden = true;
    bar.append(
      htmlElement(document, "div", {
        attrs: { class: "sval-fr-progress-fill" },
      })
    );
    box.append(
      button,
      bar,
      htmlElement(document, "p", {
        attrs: {
          class: "sval-fr-language-failed sval-fr-error",
          role: "alert",
        },
      })
    );
    return box;
  },

  /**
   * Learns the languages Sval can be in. With no list, as when the release's
   * can't be fetched, or with one language in it, the introduction has no
   * language button and Sval stays in the language it is in.
   */
  async _loadLanguages() {
    let answer = null;
    try {
      answer = await this._actions.languages?.();
    } catch (err) {
      SvalLog.info(
        `first run: no list of languages (${SvalLog.errorName(err)})`
      );
    }
    if (this._gone) {
      return;
    }
    const languages = answer?.languages ?? [];
    const offered =
      languages.length > 1 &&
      languages.some(language => language.code === answer.current);
    this._language = offered
      ? {
          changing: null,
          share: 0,
          failed: null,
          ...this._language,
          current: answer.current,
          languages,
        }
      : null;
    this._syncLanguage();
  },

  /** Draws the language button from `_language`, on the welcome alone. */
  _syncLanguage() {
    const box = this._in(".sval-fr-language", STEPS.intro);
    const state = this._language;
    box.hidden = !state || this._frame !== 0;
    if (!state) {
      return;
    }
    const button = box.querySelector(".sval-fr-language-button");
    const shown = state.languages.find(
      language => language.code === (state.changing ?? state.current)
    );
    if (button.textContent !== shown.name) {
      button.textContent = shown.name;
    }
    // Each language's name is drawn in its own glyphs.
    button.lang = shown.code;
    button.busy = !!state.changing;
    const bar = box.querySelector(".sval-fr-language-bar");
    bar.hidden = !state.changing;
    bar.setAttribute("aria-valuenow", String(Math.round(state.share * 100)));
    bar.style.setProperty("--sval-fr-share", String(state.share));
    // The line is live, and a rewrite would say it again.
    const failed = box.querySelector(".sval-fr-language-failed");
    const line = state.failed ? STRINGS.language.failed(state.failed) : "";
    if (failed.textContent !== line) {
      failed.textContent = line;
    }
  },

  /**
   * Opens the list of languages under the button, each by its own name with
   * Sval's marked, and changes Sval to the one chosen. Its pack downloads
   * with the button busy and the bar filling, and the dialog is then drawn
   * in the language (`_redraw`). A language that can't be had is said under
   * the button, and Sval stays as it was.
   */
  async _chooseLanguage() {
    if (!this._language || this._language.changing) {
      return;
    }
    const button = () => this._in(".sval-fr-language-button", STEPS.intro);
    this._language.failed = null;
    this._syncLanguage();
    button().setAttribute("aria-expanded", "true");
    const code = await SvalMenu.choose(
      button(),
      this._language.languages.map(language => ({
        value: language.code,
        label: language.name,
        attributes: { lang: language.code },
      })),
      this._language.current,
      { list: true }
    );
    if (this._gone) {
      return;
    }
    button().setAttribute("aria-expanded", "false");
    const state = this._language;
    if (code === null || !state || state.changing || code === state.current) {
      return;
    }
    state.changing = code;
    state.share = 0;
    this._syncIntro();
    let failed = null;
    try {
      await this._actions.setLanguage(code, (got, of) => {
        if (of > 0 && this._language && !this._gone) {
          this._language.share = got / of;
          this._syncLanguage();
        }
      });
    } catch (err) {
      SvalLog.warn(
        `first run: the language did not change (${SvalLog.errorName(err)})`
      );
      failed = state.languages.find(language => language.code === code).name;
    }
    if (this._gone) {
      return;
    }
    // The list may have been read again meanwhile, as the dialog was drawn
    // in the language.
    const now = this._language ?? state;
    now.changing = null;
    now.failed = failed;
    if (!failed) {
      now.current = code;
    }
    this._syncIntro();
    if (this._step === STEPS.intro && this._frame === 0) {
      const target = button();
      await target.updateComplete;
      if (!this._gone && target.isConnected) {
        target.focus();
      }
    }
  },

  /**
   * @returns {string[]} the Launcher's key as the browser window has it,
   *   one cap per key, which opens this dialog over itself (`SvalFirstRun`).
   */
  _launcherCaps() {
    const key =
      window.browsingContext.topChromeWindow.document.getElementById(
        LAUNCHER_KEY
      );
    return shortcutCaps(keyOf(key));
  },

  /**
   * @param {Array<string|object>} parts A frame's heading.
   * @param {string[]} caps The Launcher's key caps.
   * @returns {string} the heading as words, the caps spaced as drawn.
   */
  _headingText(parts, caps) {
    return parts
      .map(part => (typeof part === "string" ? part : caps.join(" ")))
      .join("");
  },

  /** Shows the introduction's frame `this._frame`. */
  _syncIntro() {
    const section = this._section(STEPS.intro);
    const frame = STRINGS.intro.frames[this._frame];
    const last = this._frame === STRINGS.intro.frames.length - 1;
    section.dataset.frame = String(this._frame);
    this._heroes.forEach((hero, i) => {
      hero.hidden = i !== this._frame;
    });
    const heading = section.querySelector("h1");
    heading.replaceChildren(
      ...frame.heading.map(part => {
        if (typeof part === "string") {
          return part;
        }
        const keys = htmlElement(document, "span", {
          attrs: { class: "sval-fr-keys" },
        });
        keys.append(
          ...this._launcherCaps().map(cap =>
            htmlElement(
              document,
              "kbd",
              { attrs: { class: "sval-fr-keycap" } },
              cap
            )
          )
        );
        return keys;
      })
    );
    section.querySelector(".sval-fr-body").textContent = frame.body;
    for (const dot of section.querySelectorAll(".sval-fr-dot")) {
      if (Number(dot.dataset.frame) === this._frame) {
        dot.setAttribute("aria-current", "step");
      } else {
        dot.removeAttribute("aria-current");
      }
    }
    section.querySelector(".sval-fr-intro-back").hidden = this._frame === 0;
    const next = section.querySelector(".sval-fr-next");
    next.textContent = last ? STRINGS.intro.getStarted : STRINGS.intro.next;
    next.toggleAttribute("data-last", last);
    // The language is chosen on the welcome, so the frames wait there while
    // one is on its way. Quit stays.
    for (const control of section.querySelectorAll(
      ".sval-fr-dot, .sval-fr-skip, .sval-fr-next"
    )) {
      control.disabled = !!this._language?.changing;
    }
    this._syncLanguage();
    // The welcome has no scene; each frame after it plays its own.
    if (this._frame) {
      this._intro.show(this._frame - 1);
    } else {
      this._intro.stop();
    }
  },

  /**
   * Moves the introduction to `frame`, or on past its last to the question.
   *
   * @param {number} frame
   */
  _toFrame(frame) {
    if (frame < 0 || this._language?.changing) {
      return;
    }
    if (frame >= STRINGS.intro.frames.length) {
      this._leaveIntro();
      return;
    }
    this._frame = frame;
    this._syncIntro();
  },

  _leaveIntro() {
    this._intro.stop();
    this._show(STEPS.question);
  },

  /**
   * The Workspace step's body (2026-11-09 spec §3.4): the Workspace's header
   * as the panel will draw it, above the New Workspace dialog's own fields
   * (`SvalWorkspaceForm`). Its emoji button opens Sval's emoji picker in the
   * step itself, since no dialog opens over this one.
   *
   * @param {Element} content The step's body.
   */
  _buildWorkspace(content) {
    const words = STRINGS.steps.workspace;
    // Drawn again, the step keeps what its fields held. A name left as the
    // one offered is offered again in the language of the rest.
    const held = this._workspaceForm ? this._workspaceFields() : null;
    const named = held && held.name !== this._offeredName;
    this._offeredName = words.name;
    const preview = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-ws-preview",
        "aria-hidden": "true",
      },
    });
    preview.append(
      htmlElement(document, "span", { attrs: { class: "sval-fr-ws-tile" } }),
      htmlElement(document, "span", { attrs: { class: "sval-fr-ws-name" } }),
      this._glyph("expand", "sval-fr-ws-glyph")
    );
    const form = htmlElement(document, "div", {
      attrs: { class: "sval-fr-ws-form" },
    });
    form.append(...SvalWorkspaceForm.fields(document));
    content.append(preview, form);
    this._workspaceForm = new SvalWorkspaceForm(form, {
      tintsWindow: true,
      appearance: this._appearance(),
      name: named ? held.name : words.name,
      color: held?.color ?? null,
      emoji: held
        ? held.emoji
        : (randomWorkspaceEmoji(drawableEmojiGroups(EMOJI_GROUPS, document)) ??
          ""),
      onChange: () => this._previewWorkspace(),
      onPickEmoji: () => this._openEmoji(),
    });
  },

  /**
   * @returns {Window} The window whose appearance a Workspace's colour is
   *   drawn for: the browser window the Workspace will tint, since the sheet
   *   itself is dark in every appearance.
   */
  _appearance() {
    return window.browsingContext.topChromeWindow;
  },

  /**
   * Draws what the Workspace step's fields hold on its header, and on the
   * panel behind the sheet, which follows as the user changes them.
   */
  _previewWorkspace() {
    const fields = this._workspaceFields();
    const preview = this._in(".sval-fr-ws-preview", STEPS.workspace);
    preview.querySelector(".sval-fr-ws-tile").textContent = fields.emoji;
    preview.querySelector(".sval-fr-ws-name").textContent =
      fields.name.trim() || STRINGS.steps.workspace.name;
    const look =
      fields.color &&
      SvalColor.windowLook(
        { color: fields.color },
        {
          scheme: this._appearance().matchMedia("(prefers-color-scheme: dark)")
            .matches
            ? "dark"
            : "light",
          more: matchMedia("(prefers-contrast: more)").matches,
        }
      );
    preview.toggleAttribute("data-color", !!look);
    const values = look && {
      tint: SvalColor.css(look.tint),
      body: SvalColor.css(look.strong),
      line: SvalColor.css(look.line),
    };
    for (const member of ["tint", "body", "line"]) {
      if (values) {
        preview.style.setProperty(`--sval-fr-ws-${member}`, values[member]);
      } else {
        preview.style.removeProperty(`--sval-fr-ws-${member}`);
      }
    }
    this._sayPreview(fields);
  },

  /**
   * Has the panel show `fields` on its switcher, or put its own back.
   *
   * @param {?object} fields
   */
  _sayPreview(fields) {
    this._actions
      .previewWorkspace?.(fields)
      .catch(err =>
        SvalLog.warn(
          `first run: the panel did not follow (${SvalLog.errorName(err)})`
        )
      );
  },

  /** @returns {{name: string, color: ?string, emoji: string}} */
  _workspaceFields() {
    const form = this._workspaceForm;
    return { name: form.name, color: form.color, emoji: form.emoji };
  },

  /**
   * Shows the emoji picker in the step, in place of the fields, and puts
   * them back with what was chosen. Escape in the picker is its Cancel
   * (`emoji-picker.js`).
   */
  _openEmoji() {
    const section = this._section(STEPS.workspace);
    const form = this._workspaceForm;
    // Made as it opens and removed as it closes, so no empty frame loads.
    const frame = htmlElement(document, "iframe", {
      attrs: {
        class: "sval-fr-emoji",
        title: STRINGS.steps.workspace.emoji,
      },
    });
    section.dataset.picking = "true";
    showInline(frame, form.emoji, ({ ok, value }) => {
      if (this._gone) {
        return;
      }
      delete section.dataset.picking;
      frame.remove();
      if (ok) {
        form.emoji = value;
      }
      form.els.emoji.focus();
    });
    this._in(".sval-fr-content", STEPS.workspace).append(frame);
  },

  /**
   * "A few more things" (2026-11-09 spec §3.6): a card for each choice, its
   * glyph, title and words beside a two-way switch drawn as two radios. AI
   * assistants on shows whether sites may offer them tools; Default browser
   * is left out where Sval already is, and Crosslink Sync shows on the join
   * path alone.
   *
   * @param {Element} content The step's body.
   */
  _buildMore(content) {
    const words = STRINGS.steps.more;
    const cards = htmlElement(document, "div", {
      attrs: { class: "sval-fr-cards" },
    });
    for (const [setting, choice] of Object.entries(MORE)) {
      if (setting === "defaultBrowser" && this._facts.isDefaultBrowser) {
        continue;
      }
      const card = words[setting];
      const titleId = `sval-fr-more-${setting}-title`;
      const textId = `sval-fr-more-${setting}-text`;
      const el = htmlElement(document, "div", {
        attrs: {
          class: "sval-fr-card",
          "data-setting": setting,
        },
      });
      const main = htmlElement(document, "div", {
        attrs: { class: "sval-fr-card-main" },
      });
      const tile = htmlElement(document, "span", {
        attrs: { class: "sval-fr-tile" },
      });
      const glyph = MORE_GLYPHS[setting];
      tile.append(this._glyph(typeof glyph === "string" ? glyph : glyph.left));
      const cardWords = htmlElement(document, "span", {
        attrs: {
          class: "sval-fr-option-words",
        },
      });
      cardWords.append(
        htmlElement(
          document,
          "span",
          { attrs: { id: titleId, class: "sval-fr-option-label" } },
          card.title
        ),
        htmlElement(
          document,
          "span",
          { attrs: { id: textId, class: "sval-fr-option-detail" } },
          card.text
        )
      );
      const group = htmlElement(document, "sval-choice", {
        attrs: {
          class: "sval-fr-segments",
          name: `sval-fr-more-${setting}`,
          look: "segments",
          "data-setting": setting,
          "aria-labelledby": titleId,
          "aria-describedby": textId,
        },
      });
      for (const value of choice.values) {
        group.append(
          htmlElement(
            document,
            "sval-choice-option",
            { attrs: { value: String(value) } },
            card.options[String(value)]
          )
        );
      }
      main.append(tile, cardWords, group);
      el.append(main);
      if (setting === "agents") {
        const check = htmlElement(document, "label", {
          attrs: { class: "sval-fr-check" },
        });
        const box = htmlElement(document, "sval-checkbox", {
          attrs: {
            class: "sval-fr-tools",
            "aria-describedby": "sval-fr-tools-detail",
          },
        });
        const checkWords = htmlElement(document, "span", {
          attrs: {
            class: "sval-fr-option-words",
          },
        });
        checkWords.append(
          htmlElement(
            document,
            "span",
            { attrs: { class: "sval-fr-check-label" } },
            words.tools
          ),
          htmlElement(
            document,
            "span",
            {
              attrs: {
                id: "sval-fr-tools-detail",
                class: "sval-fr-option-detail",
              },
            },
            words.toolsDetail
          )
        );
        check.append(box, checkWords);
        check.hidden = true;
        el.append(check);
      }
      cards.append(el);
    }
    content.append(cards);
  },

  /**
   * The welcome (2026-11-09 spec §3.7): the user's card with its reveal and
   * a greeting by its title; under it what is being imported, where the
   * user's tabs are kept, and the Launcher's key; then Start browsing.
   *
   * @param {Element} section The welcome's section.
   * @param {string} headingId The heading's id.
   * @returns {Element} the section.
   */
  _buildWelcome(section, headingId) {
    const words = STRINGS.steps.welcome;
    section.classList.add("sval-fr-welcome");
    // The greeting on the left of the night sky, and the card on its right.
    const hero = htmlElement(document, "div", {
      attrs: { class: "sval-fr-card-hero" },
    });
    const text = htmlElement(document, "div", {
      attrs: { class: "sval-fr-welcome-text" },
    });
    text.append(
      htmlElement(document, "h1", { attrs: { id: headingId, tabindex: "-1" } }),
      htmlElement(document, "p", { attrs: { class: "sval-fr-body" } })
    );
    hero.append(
      text,
      htmlElement(document, "div", { attrs: { class: "sval-fr-card-slot" } })
    );

    const rows = htmlElement(document, "div", {
      attrs: { class: "sval-fr-rows" },
    });
    const importRow = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-row sval-fr-import",
        role: "status",
      },
    });
    importRow.hidden = true;
    const importHead = htmlElement(document, "div", {
      attrs: { class: "sval-fr-import-head" },
    });
    importHead.append(
      htmlElement(document, "span", {
        attrs: { class: "sval-fr-import-logos" },
      }),
      htmlElement(document, "p", { attrs: { class: "sval-fr-import-text" } })
    );
    const importBar = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-import-bar",
        "aria-hidden": "true",
      },
    });
    importBar.append(
      htmlElement(document, "div", {
        attrs: { class: "sval-fr-progress-fill" },
      })
    );
    importRow.append(
      importHead,
      importBar,
      htmlElement(document, "div", {
        attrs: { class: "sval-fr-import-result" },
      })
    );

    const syncRow = htmlElement(document, "div", {
      attrs: { class: "sval-fr-row sval-fr-sync" },
    });
    syncRow.append(
      this._glyph("folder-sync", "sval-fr-row-glyph"),
      htmlElement(document, "p", { attrs: { class: "sval-fr-sync-text" } }),
      this._button("set-up-sync", words.setUpSync)
    );
    const tipRow = htmlElement(document, "div", {
      attrs: { class: "sval-fr-row" },
    });
    tipRow.append(this._launcherTip(STRINGS.tip));
    rows.append(importRow, syncRow, tipRow);

    const actions = htmlElement(document, "footer", {
      attrs: { class: "sval-fr-actions" },
    });
    actions.append(
      this._button("quit", STRINGS.quit, { type: "quiet" }),
      htmlElement(document, "span", { attrs: { class: "sval-fr-spacer" } }),
      this._button("start", STRINGS.startBrowsing, { type: "primary" })
    );
    section.append(hero, rows, actions);
    return section;
  },

  /**
   * A line naming the Launcher's key as the browser window has it. Its
   * message holds markup, so the page's own `document.l10n` fills the line,
   * and fills it again when the language changes, where the page's other
   * words are plain text (`STRINGS`).
   *
   * @param {string} id The line's message in `sval/launcher.ftl`.
   * @returns {Element} the line.
   */
  _launcherTip(id) {
    const key =
      window.browsingContext.topChromeWindow.document.getElementById(
        LAUNCHER_KEY
      );
    const tip = htmlElement(document, "p", { attrs: { class: "sval-fr-tip" } });
    document.l10n.setAttributes(tip, id, {
      key: shortcutText(keyOf(key)),
    });
    return tip;
  },

  /**
   * One of the page's Lucide glyphs, drawn in its element's `fill`.
   *
   * @param {string} name The glyph's name in `SvalIcons`.
   * @param {string} [className]
   * @returns {Element} the image.
   */
  _glyph(name, className = "sval-fr-glyph") {
    return htmlElement(document, "img", {
      attrs: {
        class: className,
        src: iconURL(name),
        alt: "",
      },
    });
  },

  /**
   * The bar that warns of the Keychain's question, which comes as Sval
   * saves the sign-in. `_openConnect` shows it on a Mac whose secrets the
   * system store keeps or will.
   *
   * @returns {Element} the bar, hidden.
   */
  _keychainBar() {
    const bar = htmlElement(
      document,
      "p",
      {
        attrs: {
          class: "sval-fr-keychain sval-fr-notice",
          "data-tone": "warn",
        },
      },
      SvalRemoteFolder.keychainNote()
    );
    bar.hidden = true;
    return bar;
  },

  /**
   * Cancel and the panel's own action, at the panel's foot.
   *
   * @param {string} kind The panel's name, which prefixes its buttons'.
   * @param {Element} go Its action.
   * @param {Element[]} [more] Buttons set apart at the row's start.
   * @returns {Element} the row.
   */
  _connectActions(kind, go, more = []) {
    const row = htmlElement(document, "div", {
      attrs: { class: "sval-fr-connect-actions" },
    });
    row.append(
      ...more,
      htmlElement(document, "span", { attrs: { class: "sval-fr-spacer" } }),
      this._button(`${kind}-cancel`, STRINGS.cancel),
      go
    );
    return row;
  },

  /**
   * A server's panel, which takes the folder zone's place while it is open:
   * where the server is and the sign-in for it, as Settings' dialogs ask
   * (`settings-panes.html`). Connect submits the form, so Enter in a field
   * connects, and opens the folder panel on the server.
   *
   * @param {string} kind A key of `SERVER_FIELDS`.
   * @returns {Element} the panel, hidden.
   */
  _buildServer(kind) {
    const words = STRINGS[kind];
    const panel = htmlElement(document, "form", {
      attrs: {
        class: `sval-fr-connect sval-fr-server sval-fr-${kind}`,
        "aria-labelledby": `sval-fr-${kind}-heading`,
      },
    });
    panel.dataset.server = kind;
    panel.hidden = true;
    const fields = htmlElement(document, "div", {
      attrs: { class: "sval-fr-server-fields" },
    });
    for (const [name, attrs] of Object.entries(SERVER_FIELDS[kind])) {
      const id = `sval-fr-${kind}-${name}`;
      fields.append(
        htmlElement(
          document,
          "label",
          { attrs: { class: "sval-fr-label", for: id } },
          words[name]
        ),
        htmlElement(document, "sval-field", {
          attrs: {
            id,
            class: "sval-fr-input",
            name,
            spellcheck: "false",
            autocomplete: "off",
            ...attrs,
          },
        })
      );
    }
    const connect = this._button(`${kind}-connect`, words.connect, {
      type: "primary",
      submit: true,
    });
    panel.append(
      htmlElement(
        document,
        "h2",
        {
          attrs: {
            id: `sval-fr-${kind}-heading`,
            class: "sval-fr-connect-heading",
          },
        },
        words.heading
      ),
      fields,
      this._connectActions(kind, connect)
    );
    return panel;
  },

  /**
   * The folder panel of an SMB share or a cloud provider, which takes the
   * folder zone's place while it is open: where it is, New folder, and the folders there,
   * each opened by a click, as Settings' dialog shows them
   * (`settings-panes.html`). Loading, an empty folder, a failure and the row
   * that names a new folder all show where the folders are listed.
   *
   * @returns {Element} the panel, hidden.
   */
  _buildCloud() {
    const words = STRINGS.cloud;
    const panel = htmlElement(document, "div", {
      attrs: {
        class: "sval-fr-connect sval-fr-cloud",
        role: "group",
        "aria-labelledby": "sval-fr-cloud-heading",
      },
    });
    panel.hidden = true;
    const naming = htmlElement(document, "form", {
      attrs: { class: "sval-fr-cloud-new-form" },
    });
    naming.hidden = true;
    naming.append(
      this._glyph("folder"),
      htmlElement(document, "sval-field", {
        attrs: {
          class: "sval-fr-input sval-fr-cloud-new-name",
          required: "required",
          spellcheck: "false",
          autocomplete: "off",
          "aria-label": words.folderName,
        },
      }),
      this._button("cloud-new-create", words.create, { submit: true }),
      htmlElement(document, "p", {
        attrs: { class: "sval-fr-cloud-new-problem", role: "alert" },
      })
    );
    const where = htmlElement(document, "div", {
      attrs: { class: "sval-fr-cloud-where" },
    });
    where.append(
      htmlElement(document, "span", {
        attrs: {
          id: "sval-fr-cloud-place",
          class: "sval-fr-cloud-place",
        },
      }),
      this._button("cloud-new", words.newFolder)
    );
    const message = htmlElement(document, "div", {
      attrs: { class: "sval-fr-cloud-message" },
    });
    message.append(
      htmlElement(document, "p", {
        attrs: { class: "sval-fr-cloud-status", role: "status" },
      }),
      this._button("cloud-retry", STRINGS.tryAgain)
    );
    const picker = htmlElement(document, "div", {
      attrs: { class: "sval-fr-cloud-picker" },
    });
    picker.append(
      naming,
      // Its folders are buttons, so the list takes no Tab stop of its own
      // when it scrolls, as the step's content takes none.
      htmlElement(document, "ul", {
        attrs: {
          class: "sval-fr-cloud-folders",
          "aria-labelledby": "sval-fr-cloud-place",
          tabindex: "-1",
        },
      }),
      message
    );
    panel.append(
      htmlElement(document, "h2", {
        attrs: {
          id: "sval-fr-cloud-heading",
          class: "sval-fr-connect-heading",
        },
      }),
      where,
      picker,
      this._keychainBar(),
      this._connectActions(
        "cloud",
        this._button("cloud-use", words.use, { type: "primary" }),
        [this._button("cloud-up", words.up)]
      )
    );
    return panel;
  },

  /**
   * One option of a step's `sval-choice`, named by its label and described
   * by its detail, so arrowing through the group says each choice's name
   * first (spec §7).
   *
   * @param {string} step The step it belongs to.
   * @param {string|boolean} value The answer it stands for.
   * @param {string} label Its name.
   * @param {object} [extra]
   * @param {string} [extra.detail] A few words more.
   * @param {string} [extra.icon] An image URL drawn before the name.
   * @param {string} [extra.glyph] A glyph drawn before the name instead.
   * @returns {Element} the option.
   */
  _option(step, value, label, { detail, icon, glyph } = {}) {
    const option = htmlElement(document, "sval-choice-option", {
      attrs: {
        class: "sval-fr-option",
        value: String(value),
      },
    });
    if (glyph) {
      const tile = htmlElement(document, "span", {
        attrs: {
          class: "sval-fr-tile",
          slot: "icon",
        },
      });
      tile.append(this._glyph(glyph));
      option.append(tile);
    } else if (icon !== undefined) {
      const img = htmlElement(document, "img", {
        attrs: {
          alt: "",
          class: "sval-fr-icon",
          slot: "icon",
        },
      });
      if (icon) {
        img.setAttribute("src", icon);
      }
      option.append(img);
    }
    option.append(label);
    if (detail) {
      option.append(
        htmlElement(
          document,
          "span",
          { attrs: { class: "sval-fr-option-detail", slot: "description" } },
          detail
        )
      );
    }
    return option;
  },

  /**
   * Kagi's option with its sign-in under its name, so the sign-in shows as
   * part of Kagi's card. The sign-in goes in the option's `extra` slot,
   * outside its label, because a button inside a label would be its
   * control.
   *
   * @param {Element} option Kagi's option.
   * @returns {Element}
   */
  _withKagiSignIn(option) {
    const signIn = this._in(".sval-fr-kagi", STEPS.search);
    signIn.slot = "extra";
    option.append(signIn);
    return option;
  },

  /**
   * Draws one engine's row at the end of the search step's choice.
   *
   * @param {{id: string, name: string, iconURL: ?string}} engine
   * @returns {boolean} whether it was drawn.
   */
  _drawEngine(engine) {
    const words = STRINGS.steps.search;
    try {
      const detail =
        words.details[engine.id] ?? words.details[engine.id.split("-")[0]];
      const option = this._option(STEPS.search, engine.id, engine.name, {
        detail,
        icon: engine.iconURL ?? "",
      });
      this._in("sval-choice", STEPS.search).append(
        engine.id === "kagi" ? this._withKagiSignIn(option) : option
      );
      return true;
    } catch (err) {
      SvalLog.warn(
        `first run: a search engine was not drawn (${SvalLog.errorName(err)})`
      );
      return false;
    }
  },

  /** Draws the search step's engines, in the order the opener gives. */
  async _loadEngines() {
    try {
      const engines = (await this._actions.searchEngines()) ?? [];
      if (this._gone) {
        return;
      }
      for (const engine of engines) {
        // With its row, so every row drawn is a value Continue can keep.
        if (this._drawEngine(engine)) {
          CHOICES[STEPS.search].values.push(engine.id);
          this._engineNames[engine.id] = engine.name;
          this._engines.push(engine);
        }
      }
      // `_presetEarlier` ran before the engines were known, so it kept any
      // earlier engine; one the step does not offer leaves the default.
      const { values } = CHOICES[STEPS.search];
      if (values.length && !values.includes(this._answers.search)) {
        this._answers.search = SvalFirstRunModel.defaults().search;
        this._confirmed.delete(STEPS.search);
        delete this._earlier.search;
      }
      // The user may be on the step already, so its choice is drawn and
      // focus stays where they put it.
      this._syncIfShown(STEPS.search);
    } catch (err) {
      SvalLog.warn(
        `first run: the search engines did not load (${SvalLog.errorName(err)})`
      );
    }
  },

  /**
   * Shows `step`, says its heading, and puts focus where spec §7 wants it.
   *
   * @param {string} step A drawn step.
   */
  _show(step) {
    this._step = step;
    this._changingFolder = false;
    // A Continue that arrives in the same task as the step change was aimed
    // at the last step: every step's Continue sits in the same place. The
    // window's own clock ends it, since the opener's may be a test's, which
    // moves only by hand.
    this._settling = true;
    window.setTimeout(() => {
      this._settling = false;
    }, 0);
    for (const section of this._main.querySelectorAll("section")) {
      section.hidden = section.dataset.step !== step;
    }
    // The launch splash stands behind the dialog until the step whose
    // choices change the window, so the window shows as each is picked.
    if (step === STEPS.more) {
      this._actions.revealWindow().catch(err => {
        SvalLog.warn(
          `first run: the window did not show (${SvalLog.errorName(err)})`
        );
      });
    }
    // `SubDialog` makes the body the dialog; the shown step's heading names
    // it.
    document.body.setAttribute("aria-labelledby", `sval-fr-${step}-heading`);
    if (step === STEPS.intro) {
      this._syncIntro();
    } else {
      this._sync();
    }
    // Focus goes to the step's choice, so the heading is said by itself.
    // The introduction's frames say theirs as they change.
    if (step !== STEPS.intro) {
      this._announcer.textContent = this._in("h1").textContent;
    }
    if (step === STEPS.workspace) {
      this._previewWorkspace();
    } else if (
      SvalFirstRunModel.progress(
        STEPS.workspace,
        this._answers,
        this._facts
      ) === null
    ) {
      // The path names no workspace any more, so the panel shows its own.
      this._sayPreview(null);
    }
    this._focusStep();
    if (step === STEPS.search && this._answers.search === "kagi") {
      this._checkKagi();
    }
  },

  /**
   * Focus on what the step asks (spec §7): the selected choice of a group,
   * or the first when none is, the first field, or the button that moves
   * on. The welcome waits on its heading while its import runs.
   */
  _focusStep() {
    this._main.focusDefault();
  },

  /** @returns {Element|null} What {@link _focusStep} focuses. */
  _stepFocus() {
    const section = this._section(this._step);
    let target;
    switch (this._step) {
      case STEPS.intro:
        target = section.querySelector(".sval-fr-next");
        break;
      case STEPS.workspace:
        target = this._workspaceForm.els.name;
        break;
      case STEPS.joinFolder:
        target = this._folderFocus(section);
        break;
      case STEPS.joinCode:
      case STEPS.joinBackup:
        target = section.querySelector(".sval-fr-code");
        if (target.disabled) {
          target = section.querySelector("h1");
        }
        break;
      case STEPS.import:
        target =
          section.querySelector(".sval-im-tick:not(:disabled)") ??
          section.querySelector(".sval-fr-continue");
        break;
      case STEPS.welcome: {
        const start = section.querySelector(".sval-fr-start");
        target = start.disabled ? section.querySelector("h1") : start;
        break;
      }
      default:
        target = section.querySelector("sval-choice");
    }
    return target ?? null;
  },

  /** Brings the shown step's controls into line with the answers. */
  _sync() {
    const step = this._step;
    const section = this._section(step);
    if (step === STEPS.welcome) {
      this._syncWelcome(section);
      return;
    }
    if (CHOICES[step]) {
      const current = this._valueOf(step);
      const group = section.querySelector("sval-choice");
      if (group) {
        group.value = current === undefined ? null : String(current);
      }
    }

    const back = section.querySelector(".sval-fr-back");
    const next = section.querySelector(".sval-fr-continue");
    let canContinue = true;
    switch (step) {
      case STEPS.joinFolder: {
        const folder = this._answers.folder;
        this._syncChosen(section, folder);
        canContinue = !!folder && !this._working;
        const working = section.querySelector(".sval-fr-working");
        working.hidden = !this._working;
        const doing = this._working ? this._workingLine(this._working) : "";
        if (working.textContent !== doing) {
          working.textContent = doing;
        }
        for (const way of section.querySelectorAll(
          ".sval-fr-change-folder, .sval-fr-folder-ways > sval-button, .sval-fr-server :is(sval-field, sval-button)"
        )) {
          way.disabled = !!this._working;
        }
        // The cloud panel's buttons follow the folder shown, so the panel
        // as a whole is held while its folder is set up.
        section.querySelector(".sval-fr-cloud").inert = !!this._working;
        // A key found in the folder opens the workspaces here, and the flow
        // goes on once they are open.
        if (this._facts.keyRecovered && this._join !== "landed") {
          canContinue = false;
        }
        this._syncProblem(section, next);
        if (this._syncEmpty(section)) {
          canContinue = false;
        }
        break;
      }
      case STEPS.joinCode: {
        const code = this._in(".sval-fr-code", step);
        const busy = ["looking", "adopting"].includes(this._join);
        code.disabled = busy || this._join === "landed";
        canContinue = !busy;
        back.disabled = ["landed", "adopting"].includes(this._join);
        section.dataset.join = this._join;
        this._in(".sval-fr-join", step).hidden = this._join === "idle";
        this._syncProblem(section, next);
        const looking = this._join === "looking";
        this._in(".sval-fr-cancel", step).hidden = !looking;
        if (looking) {
          next.hidden = true;
        }
        this._in(".sval-fr-use-backup", step).hidden = [
          "adopting",
          "landed",
        ].includes(this._join);
        break;
      }
      case STEPS.joinBackup: {
        const busy = this._join === "adopting";
        this._in(".sval-fr-code", step).disabled =
          busy || this._join === "landed";
        canContinue = !busy;
        back.disabled = ["landed", "adopting"].includes(this._join);
        section.dataset.join = this._join;
        this._in(".sval-fr-join", step).hidden = this._join === "idle";
        this._syncProblem(section, next);
        break;
      }
      case STEPS.import:
        // Continue waits only while the other browsers are being read.
        canContinue = this._importPicker?.loaded ?? true;
        this._in(".sval-fr-arc-card", step).hidden = !this._importPicker
          ?.plan()
          .some(entry => entry.harvest?.arcCard);
        break;
      case STEPS.passwordManager:
        this._syncLogins(section);
        break;
      case STEPS.more:
        this._syncMore(section);
        break;
      case STEPS.search: {
        const joining = this._answers.path === "join";
        const body = this._in(".sval-fr-body", step);
        const engine =
          this._engineNames[this._facts.syncedSearch] ??
          this._facts.syncedSearch;
        body.textContent =
          joining && engine ? STRINGS.steps.search.joinBody(engine) : "";
        body.hidden = !body.textContent;
        this._in(".sval-fr-kagi", step).hidden =
          this._answers.search !== "kagi";
        // Signed in, Kagi needs neither its sign-in nor its trial.
        for (const button of section.querySelectorAll(
          ".sval-fr-kagi sval-button"
        )) {
          button.hidden = this._kagiSignedIn;
        }
        break;
      }
    }
    next.disabled = !canContinue;
    this._syncProgress(section);
  },

  /**
   * Draws the folder chosen in place of the ways to choose one, or both
   * while the user is choosing another.
   *
   * @param {Element} section The folder step's section.
   * @param {?string} folder The folder chosen.
   */
  _syncChosen(section, folder) {
    const choosing = !folder || this._changingFolder;
    section.querySelector(".sval-fr-folder-ways").hidden = !choosing;
    section.querySelector(".sval-fr-change-folder").hidden = choosing;
    const service =
      parseCloudRoot(folder)?.service ??
      (parseWebDavRoot(folder)?.service === "nextcloud" ? "nextcloud" : null);
    const server = remoteServerName(folder);
    let name = "";
    if (server) {
      name = STRINGS.connectedTo(server);
    } else if (folder) {
      name = STRINGS.folderChosen;
    }
    section
      .querySelector(".sval-fr-folder-mark")
      .setAttribute("src", service ? cloudMark(service) : iconURL("folder"));
    // Written only when the folder changes: the lines are live, and a
    // rewrite would say the same folder again.
    for (const [selector, line] of [
      [".sval-fr-folder-name", name],
      [".sval-fr-folder", folder ? this._folderName(folder) : ""],
    ]) {
      const el = section.querySelector(selector);
      if (el.textContent !== line) {
        el.textContent = line;
      }
    }
  },

  /** Whether the folder chosen holds no Workspaces. */
  _emptyFolder: false,

  /**
   * Says that the folder chosen holds no Workspaces, and offers what the user
   * can do about it, unless the user is choosing another.
   *
   * @param {Element} section The folder step's section.
   * @returns {boolean} whether the folder chosen holds none.
   */
  _syncEmpty(section) {
    const { folder } = this._answers;
    const empty = !!folder && this._emptyFolder && !this._facts.keyRecovered;
    const says = empty && !this._changingFolder && !this._working;
    const inICloud = this._folderService() === "iCloud Drive";
    const words = inICloud ? STRINGS.emptyICloud : STRINGS.empty;
    const said = inICloud ? "icloud" : "empty";
    const line = section.querySelector(".sval-fr-empty");
    // The line is live, and a rewrite would say it again.
    if (line.textContent !== (says ? words : "")) {
      line.textContent = says ? words : "";
      line.dataset.said = says ? said : "";
    }
    for (const button of section.querySelectorAll(
      ".sval-fr-change-empty, .sval-fr-start-here"
    )) {
      button.hidden = !says;
    }
    if (says) {
      section.querySelector(".sval-fr-problem").hidden = false;
      // Choose another folder does what Change does.
      section.querySelector(".sval-fr-change-folder").hidden = true;
    }
    return empty;
  },

  /** Whether the ways to choose a folder show beside the one chosen. */
  _changingFolder: false,

  /** Brings back the ways to choose a folder, keeping the one chosen. */
  _changeFolder() {
    if (this._busy) {
      return;
    }
    this._changingFolder = true;
    this._sync();
    this._focusStep();
  },

  /**
   * @param {Element} section The folder step's section.
   * @returns {Element} What the step asks next: the first way to choose a
   *   folder, or with one chosen Continue, or Change where Continue waits.
   */
  _folderFocus(section) {
    if (!section.querySelector(".sval-fr-folder-ways").hidden) {
      return section.querySelector(".sval-fr-choose-folder");
    }
    const another = section.querySelector(".sval-fr-change-empty");
    if (!another.hidden) {
      return another;
    }
    const next = section.querySelector(".sval-fr-continue");
    return next.disabled || next.hidden
      ? section.querySelector(".sval-fr-change-folder")
      : next;
  },

  /**
   * Draws "A few more things" from the answers.
   *
   * @param {Element} section The step's section.
   */
  _syncMore(section) {
    for (const group of section.querySelectorAll("sval-choice")) {
      const { field, read } = MORE[group.dataset.setting];
      const current = read ? read(this._answers) : this._answers[field];
      group.value = String(current);
    }
    const side = MORE_GLYPHS.panelSide[this._answers.panelSide];
    section
      .querySelector('[data-setting="panelSide"] .sval-fr-glyph')
      .setAttribute("src", iconURL(side));
    section.querySelector(".sval-fr-check").hidden =
      this._answers.agents === "off";
    section.querySelector(".sval-fr-tools").checked =
      this._answers.agents === "tools";
    // Only a joining device has devices to sync with directly (direct sync
    // spec §9).
    section.querySelector('.sval-fr-card[data-setting="directSync"]').hidden =
      this._answers.path !== "join";
  },

  /**
   * @param {string} folder An absolute path, or an SMB or cloud root.
   * @returns {string} how the page names it: the service and folder for a
   *   cloud folder, the whole place for any other, since a share's or a
   *   drive's own name is not enough to tell it apart.
   */
  _folderName(folder) {
    if (isRemoteRoot(folder)) {
      return remoteFolderPlace(folder);
    }
    return cloudServiceOf(folder) ? friendlyFolderName(folder) : folder;
  },

  /**
   * Shows the buttons a failed join's problem offers (`STRINGS.problems`),
   * with Try again in Continue's place, so Enter and the eye find the one way
   * forward where Continue stood.
   *
   * @param {Element} section A join step's section.
   * @param {Element} next Its Continue.
   */
  _syncProblem(section, next) {
    const failed = this._join === "failed" && this._problem;
    const actions = failed ? STRINGS.problems[this._problem].actions : [];
    section.querySelector(".sval-fr-problem").hidden = !actions.some(
      action => action !== "retry"
    );
    for (const [action, selector] of [
      ["chooseAnother", ".sval-fr-problem .sval-fr-choose-another"],
      ["report", ".sval-fr-report"],
      ["startNew", ".sval-fr-start-new"],
      ["retry", ".sval-fr-retry"],
    ]) {
      section.querySelector(selector).hidden = !actions.includes(action);
    }
    next.hidden = actions.includes("retry");
  },

  /**
   * Shows, under the managers, how to move the passwords of each browser
   * being imported into the one chosen (import spec §5.1), always open: on
   * this step it is what the choice is for. Sval reads none of them.
   *
   * @param {Element} section The password manager step's section.
   */
  _syncLogins(section) {
    const box = section.querySelector(".sval-fr-logins");
    const imported = this._confirmed.has(STEPS.import);
    const sources = imported ? (this._importPicker?.loginSources() ?? []) : [];
    const without = imported
      ? (this._importPicker?.noLoginSources() ?? [])
      : [];
    box.hidden = !sources.length && !without.length;
    box.textContent = "";
    if (box.hidden) {
      return;
    }
    const manager = SvalPasswordManager.managerFor(
      this._answers.passwordManager
    );
    box.append(
      SvalImportPicker.handoff(document, sources, manager, { without })
    );
  },

  /**
   * Fills the progress bar to the step's place in the path as the answers
   * and facts stand, so it follows the path chosen (2026-11-09 spec §2.5).
   *
   * @param {Element} section The shown step's section.
   */
  _syncProgress(section) {
    const share =
      SvalFirstRunModel.progress(this._step, this._answers, this._facts) ?? 0;
    const bar = section.querySelector(".sval-fr-progress");
    bar.setAttribute("aria-valuenow", String(Math.round(share * 100)));
    bar.style.setProperty("--sval-fr-share", String(share));
  },

  /**
   * The shown answer of a choice step.
   *
   * @param {string} step A choice step.
   * @returns {string|boolean} the answer.
   */
  _valueOf(step) {
    return this._answers[CHOICES[step].field];
  },

  /**
   * Says one thing on a step's status line, or clears it.
   *
   * @param {string} text What to say, or "" for nothing.
   * @param {string} [step] The step whose line it is.
   * @param {string} [tone] A notice's tone: `warn`, or `info` for news that is
   *   not a fault. The code step's line is always its field's error, and the
   *   waiting step's always its join status.
   * @param {string} [said] What the line says, as its `data-said`: a key of
   *   `STRINGS.problems`, or the name of the news.
   */
  _status(text, step = this._step, tone = "warn", said = "") {
    const status = this._in(".sval-fr-status", step);
    status.dataset.said = text ? said : "";
    if (status.dataset.tone) {
      status.dataset.tone = tone;
    }
    // On a code's step, what is wrong with the code shows on its field.
    if (step === STEPS.joinCode || step === STEPS.joinBackup) {
      this._in(".sval-fr-code", step).error = text;
      status.textContent = "";
    } else {
      status.textContent = text;
    }
  },

  handleEvent(event) {
    switch (event.type) {
      case "click":
        this._onClick(event);
        break;
      case "change":
        this._onChange(event);
        break;
      case "input":
        if (event.target.classList.contains("sval-fr-code")) {
          this._status("");
          // A code changed after a join failed is a new code.
          if (this._join === "failed") {
            this._join = "idle";
            this._problem = null;
            this._joinLine("");
            this._sync();
          }
        }
        break;
      case "keydown":
        this._onKeyDown(event);
        break;
      case "submit":
        event.preventDefault();
        if (event.target.dataset.server === "smb") {
          this._connectSmb();
        } else if (event.target.dataset.server) {
          this._connectWebDav(event.target.dataset.server);
        } else if (event.target.classList.contains("sval-fr-cloud-new-form")) {
          this._makeCloudFolder();
        }
        break;
      case "focusin":
        // Gecko scrolls a focused element only when none of it shows
        // (`nsFocusManager::ScrollIntoView`), so a choice at the edge of a
        // scrolling list could stay half under the buttons. Its whole row
        // comes into view.
        if (event.target.localName === "sval-choice-option") {
          event.target.scrollIntoView({ block: "nearest" });
        }
        break;
    }
  },

  _onClick(event) {
    const button = event.target.closest?.("sval-button, button");
    // The second click of a double click is not a second press.
    if (!button || button.disabled || event.detail > 1) {
      return;
    }
    if (button.classList.contains("sval-fr-dot")) {
      this._toFrame(Number(button.dataset.frame));
      return;
    }
    const kind = [...button.classList].find(name =>
      name.startsWith("sval-fr-")
    );
    switch (kind) {
      case "sval-fr-next":
        this._toFrame(this._frame + 1);
        break;
      case "sval-fr-intro-back":
        this._toFrame(this._frame - 1);
        break;
      case "sval-fr-skip":
        this._leaveIntro();
        break;
      case "sval-fr-language-button":
        this._chooseLanguage();
        break;
      case "sval-fr-quit":
        this._actions.quit();
        break;
      case "sval-fr-continue":
        this._continue();
        break;
      case "sval-fr-back":
        this._back();
        break;
      case "sval-fr-retry":
        this._tryAgain();
        break;
      case "sval-fr-cancel":
        this._cancelLooking();
        break;
      case "sval-fr-later":
        this._skipSetup();
        break;
      case "sval-fr-choose-folder":
      case "sval-fr-choose-another":
        this._chooseAnother();
        break;
      case "sval-fr-change-folder":
      case "sval-fr-change-empty":
        this._changeFolder();
        break;
      case "sval-fr-connect-smb":
        this._openSmb();
        break;
      case "sval-fr-connect-dropbox":
        this._chooseCloud("dropbox");
        break;
      case "sval-fr-connect-onedrive":
        this._chooseCloud("onedrive");
        break;
      case "sval-fr-connect-googledrive":
        this._chooseCloud("googledrive");
        break;
      case "sval-fr-connect-webdav":
        this._openWebDav("webdav");
        break;
      case "sval-fr-connect-nextcloud":
        this._openWebDav("nextcloud");
        break;
      case "sval-fr-smb-cancel":
      case "sval-fr-webdav-cancel":
      case "sval-fr-nextcloud-cancel":
      case "sval-fr-cloud-cancel":
        this._closeConnect();
        break;
      case "sval-fr-cloud-up": {
        const folder = this._cloud?.folder ?? "";
        if (!folder) {
          this._backToServer();
          break;
        }
        this._browseCloud(folder.split("/").slice(0, -1).join("/"));
        break;
      }
      case "sval-fr-cloud-folder": {
        const folder = this._cloud?.folder ?? "";
        const name = button.dataset.name;
        this._browseCloud(folder ? `${folder}/${name}` : name);
        break;
      }
      case "sval-fr-cloud-retry":
        this._browseCloud(this._cloud?.folder ?? "");
        break;
      case "sval-fr-cloud-new":
        this._nameCloudFolder();
        break;
      case "sval-fr-cloud-use":
        this._useCloudFolder();
        break;
      case "sval-fr-report":
        this._skipSetup({
          report: `First run: joining failed (${this._failure ?? "unknown"}, ${this._problem ?? "no folder problem"}).`,
        });
        break;
      case "sval-fr-start-new":
        this._startNewInstead();
        break;
      case "sval-fr-start-here":
        this._startNewHere();
        break;
      case "sval-fr-use-backup":
        this._useBackup();
        break;
      case "sval-fr-kagi-signin":
        this._signInToKagi();
        break;
      case "sval-fr-start":
        this._close();
        break;
      case "sval-fr-set-up-sync":
        this._setUpSync();
        break;
    }
  },

  _onChange(event) {
    const input = event.target;
    const step = input.closest("section")?.dataset.step;
    if (step !== this._step) {
      return;
    }
    if (input.classList.contains("sval-fr-tools")) {
      this._answers.agents = input.checked ? "tools" : "on";
      return;
    }
    if (input.localName !== "sval-choice") {
      return;
    }
    if (step === STEPS.more) {
      const { field, values, write } = MORE[input.dataset.setting];
      const value = values.find(v => String(v) === input.value);
      if (write) {
        write(this._answers, value);
      } else {
        this._answers[field] = value;
      }
      this._sync();
      // The window behind the dialog shows the panel's side and the
      // toolbar's place as each is chosen (spec §3.6). These settings are
      // this device's alone, so applying them early writes nothing another
      // device reads.
      if (field === "panelSide") {
        this._actions.movePanel(value).catch(err => {
          SvalLog.warn(
            `first run: the panel side did not move (${SvalLog.errorName(err)})`
          );
        });
      } else if (field === "toolbar") {
        this._actions.placeToolbar(value);
      }
      return;
    }
    if (!CHOICES[step]) {
      return;
    }
    const { field, values } = CHOICES[step];
    const value = values.find(v => String(v) === input.value);
    if (step === STEPS.question) {
      this._choosePath(value);
    } else {
      this._answers[field] = value;
    }
    this._status("");
    this._sync();
    if (step === STEPS.search && this._answers.search === "kagi") {
      this._checkKagi();
    }
  },

  /**
   * Enter is Continue, or Try again where it stands in Continue's place. A
   * focused button keeps Enter for itself. The introduction's frames move by
   * the arrow keys and Enter, and on the welcome Enter starts browsing, once
   * nothing is running. Escape closes an open SMB or cloud panel and does
   * nothing else (spec §7): setup skipped by a stray press can't be got back.
   * It is kept from the dialog box, which would close the dialog unanswered.
   *
   * @param {KeyboardEvent} event The key pressed.
   */
  _onKeyDown(event) {
    // A key the emoji picker's frame has handled, as its Escape and Enter,
    // still reaches this window (chrome documents' events go on to the
    // frame's own).
    if (event.defaultPrevented) {
      return;
    }
    const enter = event.key === "Enter";
    const escape = event.key === "Escape";
    // A held key is one press.
    if (event.repeat && (escape || enter)) {
      event.preventDefault();
      return;
    }
    const onButton = ["sval-button", "button"].includes(event.target.localName);
    // An open server or cloud panel keeps Enter for its own fields and
    // buttons, and Escape is its Cancel.
    if (this._section(this._step)?.dataset.connecting) {
      if (escape) {
        event.preventDefault();
        // Escape gives up the name first, and the panel when none is asked.
        const naming = event.target.closest(".sval-fr-cloud-new-form");
        if (naming) {
          naming.hidden = true;
          this._in(".sval-fr-cloud-new", STEPS.joinFolder).focus();
        } else {
          this._closeConnect();
        }
      }
      return;
    }
    if (escape) {
      event.preventDefault();
      return;
    }
    switch (this._step) {
      case STEPS.intro:
        if (enter && !onButton) {
          event.preventDefault();
          this._toFrame(this._frame + 1);
        } else if (event.key === "ArrowRight") {
          event.preventDefault();
          this._toFrame(this._frame + 1);
        } else if (event.key === "ArrowLeft") {
          event.preventDefault();
          this._toFrame(this._frame - 1);
        }
        return;
      case STEPS.welcome:
        if (enter && !onButton) {
          event.preventDefault();
          if (!this._in(".sval-fr-start").disabled) {
            this._close();
          }
        }
        return;
    }
    if (enter && !onButton) {
      event.preventDefault();
      const retry = this._section(this._step).querySelector(".sval-fr-retry");
      if (retry && !retry.hidden) {
        this._tryAgain();
      } else if (!this._in(".sval-fr-continue").disabled) {
        this._continue();
      }
    }
  },

  _copy() {
    return structuredClone(this._answers);
  },

  /**
   * Takes the path the question's answer names. Turning to the other path
   * leaves nothing of the first behind that another device reads: the held
   * steps (`SvalFirstRunModel.HELD_STEPS`) wrote nothing, and they start
   * again from their defaults.
   *
   * @param {string} path `new` or `join`.
   */
  _choosePath(path) {
    if (this._answers.path === path) {
      return;
    }
    this._answers.path = path;
    this._answers.syncHere = false;
    this._emptyFolder = false;
    const defaults = SvalFirstRunModel.defaults();
    this._answers.joinWith = defaults.joinWith;
    // A folder is chosen for joining alone.
    this._answers.folder = null;
    this._confirmed.delete(STEPS.joinFolder);
    this._facts.keyRecovered = false;
    this._stopLooking();
    if (this._join !== "landed") {
      this._join = "idle";
      this._problem = null;
    }
    for (const step of SvalFirstRunModel.HELD_STEPS) {
      for (const field of STEP_FIELDS[step]) {
        this._answers[field] = defaults[field];
      }
      this._confirmed.delete(step);
    }
  },

  async _continue() {
    if (this._busy || this._settling || this._ended) {
      return;
    }
    const step = this._step;
    // The code step waits for the other device's files in place: Continue
    // looks with the code typed, and moves on once the join has landed.
    if (step === STEPS.joinCode && this._join !== "landed") {
      const code = normalizeCode(this._in(".sval-fr-code").value);
      if (!code) {
        this._status(STRINGS.codeWrong, this._step, "warn", "code-wrong");
        this._in(".sval-fr-code").focus();
        return;
      }
      this._code = code;
      this._startLooking();
      return;
    }
    if (step === STEPS.joinBackup && this._join !== "landed") {
      await this._restore();
      return;
    }

    if (step === STEPS.import) {
      this._answers.importPlan = this._importPicker?.plan() ?? [];
    }
    if (step === STEPS.workspace) {
      if (!this._workspaceForm.checkName()) {
        return;
      }
      this._answers.workspace = this._workspaceFields();
    }

    // Search is synced: a joining device that keeps the engine its workspaces
    // use writes nothing, so it cannot put back an engine that sync has not
    // brought yet over the one the other devices chose.
    const keepsSyncedSearch =
      step === STEPS.search &&
      this._answers.path === "join" &&
      this._answers.search === this._facts.syncedSearch;
    // The opener applies a held step at the new path's end.
    const held =
      this._answers.path === "new" &&
      SvalFirstRunModel.HELD_STEPS.includes(step);
    const answers = this._copy();
    if (step !== STEPS.question) {
      this._busy = true;
      try {
        this._applying =
          keepsSyncedSearch || held
            ? Promise.resolve()
            : this._actions.apply(step, answers);
        await this._applying;
      } catch (err) {
        SvalLog.warn(
          `first run: ${step} did not apply (${SvalLog.errorName(err)})`
        );
        this._status(STRINGS.stepFailed, this._step, "warn", "step-failed");
        return;
      } finally {
        this._busy = false;
        this._applying = null;
      }
    }
    const confirmed = {};
    for (const field of STEP_FIELDS[step] ?? []) {
      confirmed[field] = answers[field];
    }
    if (STEP_FIELDS[step]) {
      this._confirmed.set(step, confirmed);
    }
    if (this._ended || this._gone) {
      return;
    }

    const next = SvalFirstRunModel.next(step, this._answers, this._facts);
    if (next === STEPS.welcome) {
      await this._end("done");
      return;
    }
    this._show(next);
  },

  _back() {
    if (this._busy || this._ended) {
      return;
    }
    // Back from the backup is the code step, where it was offered.
    if (this._step === STEPS.joinBackup) {
      this._join = "idle";
      this._problem = null;
      this._joinLine("");
      this._status("");
      this._answers.joinWith = "code";
      this._show(STEPS.joinCode);
      return;
    }
    if (this._step === STEPS.joinCode) {
      this._stopLooking();
      if (this._join !== "landed") {
        this._join = "idle";
        this._problem = null;
        this._joinLine("");
        this._stopClaim();
      }
    }
    const back = SvalFirstRunModel.back(this._step, this._answers, this._facts);
    if (back === STEPS.intro) {
      this._frame = STRINGS.intro.frames.length - 1;
    }
    this._show(back);
  },

  /**
   * Skip setup (2026-11-09 spec §2.4). The welcome follows, with the answers
   * continued through kept and Skip setup's for the rest. A joining device
   * whose pairing has not landed has no welcome to show: the dialog closes,
   * and pairing keeps trying in the background (spec §3.2).
   *
   * @param {object} [options]
   * @param {string} [options.report] What Send report… tells the feedback
   *   form, which opens once the dialog has gone, since the dialog would
   *   hold the form out of reach.
   */
  async _skipSetup({ report = null } = {}) {
    if (this._ended || this._gone) {
      return;
    }
    this._stopLooking();
    const welcome = this._answers.path === "new" || this._join === "landed";
    await this._end("later", { welcome: welcome && !report });
    if (!welcome || report) {
      this._close({ report });
    }
  },

  /**
   * Cancel on the code step while it waits: looking stops, and the code is
   * the user's to change again or take Back from. The code given up is left
   * to no one, so Skip setup afterwards claims nothing (spec §3.2).
   */
  _cancelLooking() {
    if (this._join !== "looking") {
      return;
    }
    this._stopLooking();
    this._join = "idle";
    this._problem = null;
    this._joinLine("");
    this._stopClaim();
    this._sync();
    this._in(".sval-fr-code").focus();
  },

  /**
   * Tells the opener the code step's claim is given up, so nothing claims
   * it once the dialog closes.
   */
  _stopClaim() {
    this._actions
      .stopClaim()
      .catch(err =>
        SvalLog.warn(
          `first run: the claim did not stop (${SvalLog.errorName(err)})`
        )
      );
  },

  /**
   * Choose another folder, from wherever a folder's problem offered it: the
   * folder step's picker opens over the step it belongs to.
   */
  async _chooseAnother() {
    this._clearFailedJoin();
    if (this._step === STEPS.joinCode || this._step === STEPS.joinBackup) {
      this._stopLooking();
      this._show(STEPS.joinFolder);
    }
    await this._chooseFolder();
  },

  /** A join that failed is over once another folder is being chosen. */
  _clearFailedJoin() {
    if (this._join === "failed") {
      this._join = "idle";
      this._problem = null;
      this._joinLine("");
    }
  },

  /**
   * Asks for a folder on this computer and keeps it only once Sval can use
   * it.
   */
  async _chooseFolder() {
    await this._takeFolder(
      async () => (await this._actions.chooseFolder())?.path
    );
  },

  /**
   * Keeps the folder `choose` names only once Sval can use it. A `choose`
   * that names none leaves the step as it was; an unusable folder says why
   * in one line (spec §8).
   *
   * @param {Function} choose Resolves to the folder, or to nothing.
   * @param {?string} [root] The folder, when it is known before `choose`
   *   runs: the step shows it is being set up from the start.
   */
  async _takeFolder(choose, root = null) {
    if (this._busy) {
      return;
    }
    const step = this._step;
    // The button that started this, which holding the step's buttons blurs
    // on some platforms: focus goes back to it once they are free.
    const from = document.activeElement;
    this._busy = true;
    this._working = root;
    this._sync();
    try {
      const chosen = await choose();
      if (chosen) {
        this._working = chosen;
        this._sync();
        await this._useFolder(chosen);
      }
    } catch (err) {
      SvalLog.warn(
        `first run: choosing a folder failed (${SvalLog.errorName(err)})`
      );
      this._status(STRINGS.problems.bug.text, step, "warn", "bug");
    } finally {
      this._busy = false;
      this._working = null;
      if (!this._gone && this._step === step) {
        this._sync();
        const lost =
          !document.activeElement || document.activeElement === document.body;
        if (from?.closest(".sval-fr-folder-ways")?.hidden) {
          this._focusStep();
        } else if (lost && from?.isConnected && !from.disabled) {
          from.focus();
        }
      }
    }
  },

  /**
   * @param {string} root A folder being set up.
   * @returns {string} the working line: the server or provider being
   *   connected to, then sync being set up through it.
   */
  _workingLine(root) {
    const where = remoteServerName(root) ?? "this folder";
    return this._reaching === root
      ? STRINGS.connecting(where)
      : STRINGS.settingUp(where);
  },

  /** The remote folder `_reachThenKeep` is asking, while it is. */
  _reaching: null,

  /**
   * Shows the SMB or cloud panel in the folder zone's place, with the
   * Keychain's warning on a Mac whose secrets the system store keeps or
   * will, and focus on `focus`.
   *
   * @param {string} which A key of `SERVER_FIELDS`, or `cloud`.
   * @param {Element} [focus] What takes focus; the panel's first control
   *   otherwise.
   */
  async _openConnect(which, focus = null) {
    const section = this._section(STEPS.joinFolder);
    const panel = section.querySelector(`.sval-fr-${which}`);
    const open = section.dataset.connecting;
    if (open && open !== which) {
      section.querySelector(`.sval-fr-${open}`).hidden = true;
    }
    section.dataset.connecting = which;
    this._status("", STEPS.joinFolder);
    this._holdLines(panel);
    panel.hidden = false;
    this._sync();
    (
      focus ??
      [...panel.querySelectorAll("sval-button, button:not([slot])")].find(
        control => !control.disabled
      )
    ).focus();
    // The folder panel's Use this folder is what saves a sign-in.
    const bar = panel.querySelector(".sval-fr-keychain");
    if (bar) {
      bar.hidden = !(await this._actions.keychainAsks().catch(() => false));
    }
  },

  /**
   * Puts the step's working line and its one-line status inside `panel`,
   * where the folder it names is being set up: above its buttons, with a
   * cloud folder's working line in place of the folders. With no panel, they
   * go back under the folder zone.
   *
   * @param {?Element} panel The SMB or cloud panel open, or null.
   */
  _holdLines(panel) {
    const section = this._section(STEPS.joinFolder);
    const working = section.querySelector(".sval-fr-working");
    const status = section.querySelector(".sval-fr-status");
    if (panel) {
      const actions = panel.querySelector(".sval-fr-connect-actions");
      const picker = panel.querySelector(".sval-fr-cloud-picker");
      actions.before(status);
      if (picker) {
        picker.append(working);
      } else {
        status.before(working);
      }
    } else {
      section.querySelector(".sval-fr-folder-zone").append(working);
      section.querySelector(".sval-fr-cloud").after(status);
    }
  },

  /**
   * Scrolls the open panel's line into view: the step scrolls, and the
   * panel's foot is below the fold in a short window.
   *
   * @param {string} selector The line, `.sval-fr-working` or
   *   `.sval-fr-status`.
   */
  _showLine(selector) {
    this._in(selector, STEPS.joinFolder)?.scrollIntoView({ block: "nearest" });
  },

  /**
   * Puts the folder zone back in place of the panel open, with focus on the
   * button that opened it, or on what the step asks next once the panel's
   * folder is chosen.
   */
  _closeConnect() {
    const section = this._section(STEPS.joinFolder);
    const which = section.dataset.connecting;
    if (!which || this._busy) {
      return;
    }
    delete section.dataset.connecting;
    section.querySelector(`.sval-fr-${which}`).hidden = true;
    this._holdLines(null);
    const opener = this._cloud?.service ?? this._cloud?.form ?? which;
    this._cloud = null;
    for (const field of section.querySelectorAll(
      '.sval-fr-server sval-field[name="password"]'
    )) {
      field.value = "";
    }
    if (section.querySelector(".sval-fr-folder-ways").hidden) {
      this._focusStep();
    } else {
      section.querySelector(`.sval-fr-connect-${opener}`).focus();
    }
  },

  /**
   * Asks where a folder on an SMB server is, and the sign-in for it, filled
   * in with the folder chosen when it is one.
   */
  _openSmb() {
    if (this._busy) {
      return;
    }
    this._clearFailedJoin();
    const panel = this._in(".sval-fr-smb", STEPS.joinFolder);
    const field = name => panel.querySelector(`sval-field[name="${name}"]`);
    const current = parseSmbRoot(this._answers.folder);
    let server = current?.host ?? "";
    if (current && current.port !== 445) {
      server += `:${current.port}`;
    }
    field("host").value = server;
    field("share").value = current?.share ?? "";
    field("user").value = current?.username ?? "";
    field("password").value = "";
    this._openConnect("smb", current ? field("password") : field("host"));
  },

  /**
   * Opens the folder panel on the share the SMB panel names, once the server
   * answers with the password given. Until then the SMB panel stays open
   * with what was typed, so a mistyped address is fixed in place.
   */
  async _connectSmb() {
    if (this._busy) {
      return;
    }
    const section = this._section(STEPS.joinFolder);
    const panel = section.querySelector(".sval-fr-smb");
    const field = name => panel.querySelector(`sval-field[name="${name}"]`);
    const top = smbRoot({
      server: field("host").value,
      share: field("share").value,
      username: field("user").value,
    });
    if (!top) {
      field("host").focus();
      return;
    }
    const auth = { password: field("password").value };
    this._status("", STEPS.joinFolder);
    this._busy = true;
    this._working = this._reaching = top;
    this._sync();
    this._showLine(".sval-fr-working");
    let unreached = null;
    try {
      unreached = await this._actions.reachProblem(top, auth);
    } finally {
      this._busy = false;
      this._working = this._reaching = null;
      if (!this._gone) {
        this._sync();
      }
    }
    if (this._gone || this._step !== STEPS.joinFolder) {
      return;
    }
    if (unreached) {
      this._status(unreached.text, STEPS.joinFolder, "warn", unreached.problem);
      this._showLine(".sval-fr-status");
      panel.querySelector(".sval-fr-smb-connect").focus();
      return;
    }
    // The folder chosen, when it is in this share.
    const { host, port, share } = parseSmbRoot(top);
    const chosen = parseSmbRoot(this._answers.folder);
    const same =
      chosen?.host === host && chosen.port === port && chosen.share === share;
    await this._openPicker(
      {
        service: null,
        form: "smb",
        top,
        auth,
        folder: same ? chosen.folder : "",
      },
      () => STRINGS.smb.choose(host)
    );
  },

  /** From the top of a server's folders back to the panel that named it. */
  _backToServer() {
    const { form } = this._cloud;
    this._cloud = null;
    const panel = this._in(`.sval-fr-${form}`, STEPS.joinFolder);
    this._openConnect(form, panel.querySelector('sval-field[name="host"]'));
  },

  /**
   * Asks where a folder on a WebDAV server is and the sign-in for it, or
   * where a Nextcloud is, filled in with the folder chosen when it is one. A
   * Nextcloud already signed in to opens at the folder chosen.
   *
   * @param {string} service `webdav` or `nextcloud`.
   */
  async _openWebDav(service) {
    if (this._busy) {
      return;
    }
    this._clearFailedJoin();
    const chosen = this._answers.folder;
    const at = parseWebDavRoot(chosen);
    const current = at?.service === service ? at : null;
    const nextcloud = service === "nextcloud";
    const kept =
      current && nextcloud
        ? await this._actions.signInFor(chosen).catch(() => null)
        : null;
    if (kept) {
      await this._openPicker(
        {
          service,
          top: webDavRoot({ ...current, folder: "" }),
          auth: kept,
          folder: current.folder,
        },
        () => STRINGS.nextcloud.choose()
      );
      return;
    }
    const panel = this._in(`.sval-fr-${service}`, STEPS.joinFolder);
    const field = name => panel.querySelector(`sval-field[name="${name}"]`);
    field("host").value = current
      ? [current.host, !nextcloud && current.folder].filter(Boolean).join("/")
      : "";
    if (!nextcloud) {
      field("user").value = current?.username ?? "";
      field("password").value = "";
    }
    this._openConnect(
      service,
      field(current && !nextcloud ? "password" : "host")
    );
  },

  /**
   * Opens the folder panel on the server a WebDAV or Nextcloud panel names,
   * once the server takes the sign-in. Until then the panel stays open with
   * what was typed.
   *
   * @param {string} service `webdav` or `nextcloud`.
   */
  async _connectWebDav(service) {
    if (this._busy) {
      return;
    }
    const nextcloud = service === "nextcloud";
    const panel = this._in(`.sval-fr-${service}`, STEPS.joinFolder);
    const field = name => panel.querySelector(`sval-field[name="${name}"]`);
    const address = serverAddress(field("host").value);
    if (!address) {
      field("host").focus();
      return;
    }
    const { host, path } = address;
    this._status("", STEPS.joinFolder);
    this._busy = true;
    this._working = this._reaching = webDavRoot({ service: "webdav", host });
    this._sync();
    this._showLine(".sval-fr-working");
    let at = null;
    let problem = null;
    try {
      if (nextcloud) {
        at = await this._actions.signInToNextcloud(address);
      } else {
        const username = field("user").value.trim();
        at = {
          top: webDavRoot({ service, host, folder: path, username }),
          auth: { password: field("password").value },
        };
        problem = await this._actions.reachProblem(at.top, at.auth);
      }
    } catch (err) {
      const text = this._actions.nextcloudProblem(err, host);
      problem = text && { problem: "nextcloud", text };
    } finally {
      this._busy = false;
      this._working = this._reaching = null;
      if (!this._gone) {
        this._sync();
      }
    }
    if (this._gone || this._step !== STEPS.joinFolder) {
      return;
    }
    if (problem || !at) {
      if (problem) {
        this._status(problem.text, STEPS.joinFolder, "warn", problem.problem);
        this._showLine(".sval-fr-status");
      }
      panel.querySelector(`.sval-fr-${service}-connect`).focus();
      return;
    }
    await this._openPicker(
      { service: nextcloud ? service : null, form: service, ...at, folder: "" },
      () => STRINGS[service].choose(host)
    );
  },

  /**
   * Signs in again to the provider the folder panel shows, whose sign-in is
   * no longer accepted.
   *
   * @param {object} state The panel's, as `_cloud` holds it.
   * @returns {Promise<boolean>} whether it is signed in.
   */
  async _signInAgain(state) {
    if (state.service !== "nextcloud") {
      const refreshToken = await this._signInToCloud(state.service);
      if (refreshToken) {
        state.auth = { refreshToken };
      }
      return !!refreshToken;
    }
    const { host, base } = parseWebDavRoot(state.top);
    try {
      Object.assign(
        state,
        await this._actions.signInToNextcloud({ host, path: base })
      );
      return true;
    } catch (err) {
      const text = this._actions.nextcloudProblem(err, host);
      if (text) {
        this._status(text, STEPS.joinFolder, "warn", "cloud-sign-in");
      }
      return false;
    }
  },

  /**
   * Keeps a remote folder's sign-in once the folder answers with it. A
   * folder that does not answer is said in the step's line, which the open
   * panel holds, and is never chosen.
   *
   * @param {string} root The SMB or cloud folder.
   * @param {object} auth Its sign-in (`SvalRemoteFolder.keepSignIn`).
   * @returns {Promise<?string>} `root` once its sign-in is kept, or null.
   */
  async _reachThenKeep(root, auth) {
    this._reaching = root;
    this._sync();
    let unreached;
    try {
      unreached = await this._actions.reachProblem(root, auth);
    } finally {
      this._reaching = null;
    }
    if (unreached) {
      this._status(unreached.text, STEPS.joinFolder, "warn", unreached.problem);
      return null;
    }
    return this._keepSignIn(root, auth);
  },

  /**
   * Keeps a folder's sign-in, saying in the step's line when it cannot.
   *
   * @param {string} root The SMB or cloud folder.
   * @param {object} auth Its sign-in (`SvalRemoteFolder.keepSignIn`).
   * @returns {Promise<?string>} `root` once its sign-in is kept, or null.
   */
  async _keepSignIn(root, auth) {
    try {
      await this._actions.keepSignIn(root, auth);
      return root;
    } catch (err) {
      SvalLog.warn(
        `first run: keeping a sign-in failed (${SvalLog.errorName(err)})`
      );
      const byPage =
        parseCloudRoot(root) || parseWebDavRoot(root)?.service === "nextcloud";
      const notKept = byPage
        ? STRINGS.cloud.notKept(remoteServerName(root))
        : STRINGS.smb.notKept;
      this._status(notKept, STEPS.joinFolder, "warn", "sign-in-not-kept");
      return null;
    }
  },

  /**
   * Opens the cloud panel at the provider's folder chosen, signed in as it
   * is, or signs in first and opens it at the top of the user's files.
   *
   * @param {string} service A key of `CLOUDS`.
   */
  async _chooseCloud(service) {
    if (this._busy) {
      return;
    }
    this._clearFailedJoin();
    const chosen = this._answers.folder;
    const inUse = parseCloudRoot(chosen);
    const current = inUse?.service === service ? inUse : null;
    const kept = current
      ? await this._actions.signInFor(chosen).catch(() => null)
      : null;
    let token = kept?.refreshToken;
    if (!token) {
      token = await this._signInToCloud(service);
      if (!token || this._gone || this._step !== STEPS.joinFolder) {
        return;
      }
    }
    await this._openPicker(
      {
        service,
        top: cloudRoot(service, ""),
        auth: { refreshToken: token },
        folder: current?.folder ?? "",
      },
      () => STRINGS.cloud.heading(CLOUDS[service])
    );
  },

  /**
   * Opens the folder panel.
   *
   * @param {object} at What it browses, as `_cloud` holds it.
   * @param {() => string} heading Gives the panel's heading, which `at`
   *   keeps for the panel drawn again in another language.
   */
  async _openPicker(at, heading) {
    this._cloud = at;
    at.heading = heading;
    this._in("#sval-fr-cloud-heading", STEPS.joinFolder).textContent =
      heading();
    // Back may be disabled before its first wait, so focus goes to the first
    // control that can take it.
    const browsing = this._browseCloud(at.folder);
    this._openConnect("cloud");
    await browsing;
  },

  /**
   * What the folder list says while it holds none, for `_cloudSays`.
   *
   * @returns {string[]}
   */
  _cloudEmpty() {
    const { service, folder } = this._cloud;
    const atTop = service === "googledrive" && !folder;
    const { empty, emptyGoogleDrive } = STRINGS.cloud;
    return ["empty", atTop ? emptyGoogleDrive : empty];
  },

  /**
   * Signs in to a cloud provider in a page of its own (`SvalCloudSignIn`).
   * A sign-in the user gave up says nothing.
   *
   * @param {string} service A key of `CLOUDS`.
   * @returns {Promise<?string>} the refresh token, or null when the user
   *   gave up or the provider refused.
   */
  async _signInToCloud(service) {
    const button = this._in(`.sval-fr-connect-${service}`, STEPS.joinFolder);
    button.disabled = true;
    try {
      return await this._actions.signInToCloud(service);
    } catch (err) {
      if (err?.name !== "SignInCancelled") {
        SvalLog.warn(
          `first run: signing in to ${service} failed (${SvalLog.errorName(err)})`
        );
        this._status(
          STRINGS.cloud.signInFailed(CLOUDS[service]),
          STEPS.joinFolder,
          "warn",
          "cloud-sign-in"
        );
      }
      return null;
    } finally {
      button.disabled = false;
    }
  },

  /**
   * Shows the folders in `folder` of the user's files with the provider. A
   * token no longer accepted is replaced by signing in again.
   *
   * @param {string} folder `/`-separated, empty for the top of their files.
   */
  async _browseCloud(folder) {
    const state = this._cloud;
    if (!state) {
      return;
    }
    const words = STRINGS.cloud;
    const panel = this._in(".sval-fr-cloud", STEPS.joinFolder);
    const list = panel.querySelector(".sval-fr-cloud-folders");
    const use = panel.querySelector(".sval-fr-cloud-use");
    const create = panel.querySelector(".sval-fr-cloud-new");
    state.folder = folder;
    let root = remoteJoin(state.top, folder);
    const place = panel.querySelector(".sval-fr-cloud-place");
    place.textContent = folderTrail(root);
    place.dataset.folder = folder;
    panel.querySelector(".sval-fr-cloud-up").disabled = !folder && !state.form;
    use.disabled = true;
    create.disabled = true;
    panel.querySelector(".sval-fr-cloud-new-form").hidden = true;
    this._status("", STEPS.joinFolder);
    list.replaceChildren();
    this._cloudSays("loading", words.loading);
    const settingUp = () => {
      if (this._gone || this._cloud !== state || state.folder !== folder) {
        return false;
      }
      this._cloudSays("setting-up", words.settingUp(CLOUDS[state.service]));
      return true;
    };
    const ask = () => this._actions.listFolders(root, state.auth, settingUp);
    let answer = await ask();
    if (
      answer.error === "SignInError" &&
      state.service &&
      this._cloud === state
    ) {
      if (!(await this._signInAgain(state))) {
        if (this._cloud === state) {
          this._closeConnect();
        }
        return;
      }
      root = remoteJoin(state.top, folder);
      answer = await ask();
    }
    // A later click, or a closed panel, has moved on from this listing.
    if (this._gone || this._cloud !== state || state.folder !== folder) {
      return;
    }
    if (!answer.reachable) {
      const { problem, text } = SvalRemoteFolder.problemOf(root, answer);
      this._cloudSays(problem, text);
      return;
    }
    this._cloudSays(...(answer.folders.length ? [""] : this._cloudEmpty()));
    for (const name of answer.folders) {
      const open = htmlElement(document, "button", {
        attrs: {
          class: "sval-fr-cloud-folder",
          type: "button",
        },
      });
      open.dataset.name = name;
      const label = htmlElement(
        document,
        "span",
        { attrs: { class: "sval-fr-cloud-folder-name" } },
        name
      );
      open.append(this._glyph("folder"), label);
      const row = htmlElement(document, "li");
      row.append(open);
      list.append(row);
    }
    use.disabled = false;
    create.disabled = false;
  },

  /**
   * Shows a message in place of the cloud panel's folders, or the folders.
   *
   * @param {string} said What it says: empty for none, `loading`,
   *   `setting-up` or `creating` for work under way, `empty`, or the problem
   *   a listing failed with, which can be tried again.
   * @param {string} [text] The message.
   */
  _cloudSays(said, text = "") {
    const picker = this._in(".sval-fr-cloud-picker", STEPS.joinFolder);
    const status = picker.querySelector(".sval-fr-cloud-status");
    const working = ["loading", "setting-up", "creating"].includes(said);
    status.textContent = text;
    status.dataset.said = said;
    picker.querySelector(".sval-fr-cloud-message").hidden = !said;
    picker.querySelector(".sval-fr-cloud-message").dataset.working = working;
    picker.querySelector(".sval-fr-cloud-folders").hidden = !!said;
    picker.querySelector(".sval-fr-cloud-retry").hidden =
      !said || working || said === "empty";
  },

  /** Asks for the name of a folder to make in the one the panel shows. */
  _nameCloudFolder() {
    const form = this._in(".sval-fr-cloud-new-form", STEPS.joinFolder);
    const name = form.querySelector(".sval-fr-cloud-new-name");
    form.hidden = false;
    form.querySelector(".sval-fr-cloud-new-problem").textContent = "";
    name.value = STRINGS.cloud.newFolderValue;
    name.focus();
    form.scrollIntoView({ block: "nearest" });
  },

  /**
   * Makes the folder named in the one the panel shows, which stays open with
   * focus on the new folder in its list.
   */
  async _makeCloudFolder() {
    const state = this._cloud;
    const panel = this._in(".sval-fr-cloud", STEPS.joinFolder);
    const field = panel.querySelector(".sval-fr-cloud-new-name");
    const name = field.value.trim();
    if (!state || !name || panel.inert) {
      return;
    }
    const { folder } = state;
    const made = folder ? `${folder}/${name}` : name;
    this._status("", STEPS.joinFolder);
    panel.inert = true;
    const form = panel.querySelector(".sval-fr-cloud-new-form");
    form.hidden = true;
    this._cloudSays("creating", STRINGS.cloud.creating(name));
    const problem = await this._actions.makeFolder(state.top, made, state.auth);
    panel.inert = false;
    if (this._gone || this._cloud !== state || state.folder !== folder) {
      return;
    }
    if (problem) {
      const some = panel.querySelector(".sval-fr-cloud-folder");
      this._cloudSays(...(some ? [""] : this._cloudEmpty()));
      form.hidden = false;
      form.dataset.problem = problem.problem;
      form.querySelector(".sval-fr-cloud-new-problem").textContent =
        problem.text;
      field.focus();
      return;
    }
    await this._browseCloud(folder);
    if (this._cloud === state && state.folder === folder) {
      const row = [...panel.querySelectorAll(".sval-fr-cloud-folder")].find(
        open => open.dataset.name === name
      );
      (row ?? panel.querySelector(".sval-fr-cloud-new")).focus();
    }
  },

  /**
   * Keeps the provider's sign-in for the folder shown, and uses the folder. The
   * panel stays open at the folder until it is in use.
   */
  async _useCloudFolder() {
    const state = this._cloud;
    if (!state) {
      return;
    }
    const root = remoteJoin(state.top, state.folder);
    const taking = this._takeFolder(
      () => this._reachThenKeep(root, state.auth),
      root
    );
    this._showLine(".sval-fr-working");
    await taking;
    if (this._cloud !== state) {
      return;
    }
    if (this._answers.folder === root) {
      this._closeConnect();
    } else {
      this._showLine(".sval-fr-status");
    }
  },

  /** A join that cannot work here goes back to I'm new to Sval. */
  _startNewInstead() {
    this._join = "idle";
    this._choosePath("new");
    this._show(
      SvalFirstRunModel.next(STEPS.question, this._answers, this._facts)
    );
  },

  /**
   * Sets this device up as the first to sync through the folder chosen, which
   * holds no Workspaces: I'm new to Sval, with sync set up at its end.
   */
  _startNewHere() {
    if (this._busy) {
      return;
    }
    this._startNewInstead();
    this._answers.syncHere = true;
  },

  /**
   * The line for a folder or join that failed: the folder's problem when a
   * pass named one, and Sval's own fault otherwise.
   *
   * @param {?object} result `useFolder`'s or `adopt`'s answer.
   * @returns {string} a key of `STRINGS.problems`.
   */
  _problemOf(result) {
    if (result?.failure && result.failure !== "folder") {
      return "bug";
    }
    const problem = result?.problem;
    if (problem && problem in STRINGS.problems && problem !== "bug") {
      return problem;
    }
    return result?.failure === "folder" || result?.unreachable
      ? "offline"
      : "bug";
  },

  /**
   * Has the panel set up `path` as the folder the other device uses, and
   * keeps it only once Sval can use it, saying in one line why not
   * otherwise (spec §8).
   *
   * @param {string} path The folder.
   */
  async _useFolder(path) {
    const step = STEPS.joinFolder;
    const used = await this._actions.useFolder(path);
    if (!used?.reached) {
      const problem = this._problemOf(used);
      this._status(STRINGS.problems[problem].text, step, "warn", problem);
      return;
    }
    this._answers.folder = path;
    this._emptyFolder = !!used.empty;
    this._changingFolder = false;
    this._status("", step);
    await this._recover();
  },

  /**
   * Looks in the chosen folder for this user's own key, which a reinstall on
   * the same machine finds. A key found there is adopted as a
   * claimed code's would be, and the code step is skipped; otherwise the
   * flow asks for a code.
   */
  async _recover() {
    if (["adopting", "landed"].includes(this._join)) {
      return;
    }
    if ((await this._findKey()) && !this._gone) {
      // Not awaited: the folder step shows the adoption as it goes.
      this._adopt();
    }
  },

  /**
   * Asks the panel for this user's key in the folder, and records whether
   * there is one: a found key skips the code step (`SvalFirstRunModel`).
   *
   * @returns {Promise<boolean>} whether a key was found.
   */
  async _findKey() {
    let found = false;
    try {
      found = !!(await this._actions.recoverKey())?.found;
    } catch (err) {
      SvalLog.warn(
        `first run: looking for a key failed (${SvalLog.errorName(err)})`
      );
    }
    if (!this._gone) {
      this._facts.keyRecovered = found;
    }
    return found;
  },

  /** @returns {string} the step a join is shown on, as the key came. */
  _joinStep() {
    return this._facts.keyRecovered ? STEPS.joinFolder : this._keyStep();
  },

  /** @returns {string} the step that takes the key: a code or a backup. */
  _keyStep() {
    return this._answers.joinWith === "backup"
      ? STEPS.joinBackup
      : STEPS.joinCode;
  },

  /**
   * Writes the join line of the step that takes the key, which a status
   * region reads out.
   *
   * @param {string} text
   * @param {string} [said] What it says, as its `data-said`: a key of
   *   `STRINGS.problems`, or the join's state.
   */
  _joinLine(text, said = "") {
    const step = this._keyStep();
    const line = this._in(".sval-fr-join", step);
    line.textContent = text;
    line.dataset.said = text ? said : "";
    if (step === STEPS.joinCode) {
      this._in(".sval-fr-note", step).textContent = "";
    }
  },

  /**
   * Shows the problem a join stopped on, and remembers what Try again
   * repeats.
   *
   * @param {string} retry `look`, `adopt` or `restore`; see `_retry`.
   * @param {string} problem A key of `STRINGS.problems`.
   */
  _fail(retry, problem) {
    this._join = "failed";
    this._retry = retry;
    this._problem = problem;
    const step = this._joinStep();
    const text = STRINGS.problems[problem].text;
    if (step === STEPS.joinFolder) {
      this._status(text, step, "warn", problem);
    } else {
      this._joinLine(text, problem);
    }
    this._syncIfShown(step);
  },

  /**
   * Repeats the join that failed, in place, with the same folder and code:
   * the user may have fixed the cause meanwhile, for example by reconnecting
   * a drive.
   */
  async _tryAgain() {
    if (this._busy || this._join !== "failed" || this._ended) {
      return;
    }
    const retry = this._retry;
    // Try again goes as the join restarts, so focus waits on the heading.
    if (document.activeElement === this._in(".sval-fr-retry")) {
      this._in("h1").focus();
    }
    this._problem = null;
    switch (retry) {
      case "look":
        this._startLooking();
        break;
      case "adopt":
        await this._adopt();
        break;
      case "restore":
        await this._restore();
        break;
    }
  },

  /**
   * The code step's way to the backup, for a user with no other device to
   * show a code. A code being looked for is given up.
   */
  _useBackup() {
    if (this._busy || ["adopting", "landed"].includes(this._join)) {
      return;
    }
    this._stopLooking();
    this._join = "idle";
    this._problem = null;
    this._joinLine("");
    this._status("", STEPS.joinCode);
    this._stopClaim();
    this._answers.joinWith = "backup";
    this._show(STEPS.joinBackup);
  },

  /**
   * Takes the sync key back from the typed backup through the panel, which
   * restores it as Settings does. A key the folder's workspaces refuse is
   * said under the field, to be typed again; a join that failed shows its
   * problem as a claimed code's does.
   */
  async _restore() {
    const step = STEPS.joinBackup;
    const text = this._in(".sval-fr-code", step).value;
    this._join = "adopting";
    this._problem = null;
    this._status("", step);
    this._joinLine(STRINGS.adopting, "adopting");
    this._syncIfShown(step);
    let result;
    try {
      result = await this._actions.restore(text);
    } catch (err) {
      SvalLog.warn(`first run: restoring failed (${SvalLog.errorName(err)})`);
      result = null;
    }
    if (this._gone) {
      return;
    }
    if (result?.refused) {
      this._join = "idle";
      this._joinLine("");
      this._syncIfShown(step);
      this._status(result.message, step, "warn", result.refused);
      this._in(".sval-fr-code", step).focus();
      return;
    }
    if (!result?.restored) {
      this._failure = result?.failure ?? "throw";
      this._fail("restore", this._problemOf(result ?? { failure: "throw" }));
      return;
    }
    await this._presetSyncedSearch();
    if (this._gone) {
      return;
    }
    this._joinLine(STRINGS.joined, "joined");
    this._join = "landed";
    this._syncIfShown(step);
  },

  /**
   * Opens Kagi's sign-in, where an account can also be made, in a window of
   * its own over the dialog, and follows it: the notice says where to sign
   * in, with Open Again for a window closed by mistake, then that it is done.
   * A window closed unsigned leaves the sign-in for the end of the flow, in a
   * tab.
   */
  async _signInToKagi() {
    const words = STRINGS.steps.search;
    const asked = ++this._kagiAsks;
    this._kagiNote(words.kagiOpen, words.kagiOpenAgain);
    let signedIn = false;
    try {
      ({ signedIn } = await this._actions.signInToKagi(SvalKagi.SIGNIN_URL));
    } catch (err) {
      SvalLog.warn(
        `first run: Kagi's sign-in did not open (${SvalLog.errorName(err)})`
      );
    }
    // Open Again closes the window this call opened; the later call says
    // what follows.
    if (this._gone || asked !== this._kagiAsks) {
      return;
    }
    this._kagiSignedIn = !!signedIn;
    this._kagiNote();
    this._syncIfShown(STEPS.search);
  },

  /** Learns whether a normal window is already signed in to Kagi. */
  async _checkKagi() {
    try {
      this._kagiSignedIn = !!(await this._actions.kagiSignedIn?.());
    } catch (err) {
      SvalLog.warn(
        `first run: Kagi's sign-in was not read (${SvalLog.errorName(err)})`
      );
    }
    if (!this._gone) {
      this._kagiNote();
      this._syncIfShown(STEPS.search);
    }
  },

  /**
   * Writes the Kagi notice's line and its button, in place of their own,
   * since the sheet keeps one size.
   *
   * @param {string} [text] What to say; otherwise what the sign-in state says.
   * @param {string} [label] The button's words; otherwise Sign in.
   */
  _kagiNote(text, label) {
    const words = STRINGS.steps.search;
    const notice = this._in(".sval-fr-kagi", STEPS.search);
    notice.dataset.tone = this._kagiSignedIn ? "ok" : "info";
    let state = "needs-account";
    if (text) {
      state = "opened";
    } else if (this._kagiSignedIn) {
      state = "signed-in";
    }
    notice.dataset.state = state;
    notice.querySelector(".sval-fr-kagi-then").textContent =
      text ?? (this._kagiSignedIn ? words.kagiSignedIn : words.kagi);
    notice.querySelector(".sval-fr-kagi-signin").textContent =
      label ?? words.kagiSignIn;
  },

  /**
   * Looks for the other device's offer until it is claimed, the code is
   * refused, or looking stops.
   *
   * `waiting` is not a failure: nothing has arrived yet, and the code may be
   * good, so only `no-match` is reported as a wrong code (spec §3.2). The
   * line names the service that carries the folder, when Sval knows it.
   */
  _startLooking() {
    this._stopLooking();
    this._join = "looking";
    this._problem = null;
    this._status("", STEPS.joinCode);
    const folder = this._answers.folder ?? "";
    const service = this._folderService();
    this._joinLine(this._waitingText(), "waiting");
    this._sync();
    this._noteTimer = window.setTimeout(() => {
      this._noteTimer = null;
      if (this._claims.looking) {
        this._in(".sval-fr-note", STEPS.joinCode).textContent =
          STRINGS.waitingNote(service, this._folderName(folder));
      }
    }, FIRST_RUN_NOTE_AFTER_MS);
    this._claims.start(
      () => this._actions.claim(this._code),
      answer => this._answered(answer)
    );
  },

  /**
   * The service that carries the chosen folder, or null. Sval reads and
   * writes an SMB or cloud folder itself, so no service on this computer
   * has a copy to catch up.
   *
   * @returns {string|null}
   */
  _folderService() {
    const folder = this._answers.folder ?? "";
    return isRemoteRoot(folder) ? null : cloudServiceOf(folder);
  },

  /** @returns {string} The join line while the look waits for the offer. */
  _waitingText() {
    return STRINGS.waitingFor(this._folderService());
  },

  _stopLooking() {
    this._claims?.stop();
    if (this._noteTimer !== null) {
      window.clearTimeout(this._noteTimer);
      this._noteTimer = null;
    }
  },

  /** @param {object} answer A `SvalPairingLook` answer. */
  async _answered(answer) {
    if (this._gone) {
      return;
    }
    if (answer.status === "waiting") {
      // A folder that does not answer is said. The look goes on, and the
      // line goes back to waiting once the folder answers.
      const unreachable = showsWaitNotice({
        problem: answer.problem ?? null,
        failures: answer.failures ?? 0,
      });
      const problem = answer.problem === "gone" ? "gone" : "offline";
      this._joinLine(
        unreachable ? STRINGS.problems[problem].text : this._waitingText(),
        unreachable ? problem : "waiting"
      );
      return;
    }
    this._stopLooking();
    switch (answer.status) {
      case "claimed":
        await this._adopt();
        return;
      case "no-match":
        this._join = "idle";
        this._joinLine("");
        this._show(STEPS.joinCode);
        this._status(STRINGS.codeWrong, this._step, "warn", "code-wrong");
        this._in(".sval-fr-code").focus();
        return;
      case "failed":
        SvalLog.warn(
          `first run: claiming failed (${SvalLog.errorName(answer.error)})`
        );
        this._fail("look", "offline");
    }
  },

  /**
   * Hands the claimed or found key to the panel and shows how it went, in
   * the page's words, which name the folder's problem when the join says
   * one.
   */
  async _adopt() {
    // A key found in the folder opens the workspaces on the folder step; a
    // claimed code's key does it on the code step.
    const step = this._joinStep();
    this._join = "adopting";
    if (step === STEPS.joinCode) {
      this._joinLine(STRINGS.adopting, "adopting");
    } else {
      this._status(STRINGS.adopting, step, "info", "adopting");
    }
    this._syncIfShown(step);
    let adopted;
    try {
      adopted = await this._actions.adopt();
    } catch (err) {
      SvalLog.warn(`first run: adopting failed (${SvalLog.errorName(err)})`);
      adopted = null;
    }
    if (this._gone) {
      return;
    }
    if (!adopted || adopted.outcome === "unchanged") {
      // The failure is reported by what the panel names alone; the code
      // step cannot fix a key that is already right.
      this._failure = adopted?.failure ?? "throw";
      this._fail("adopt", this._problemOf(adopted ?? { failure: "throw" }));
      return;
    }
    await this._presetSyncedSearch();
    if (this._gone) {
      return;
    }
    if (step === STEPS.joinCode) {
      this._joinLine(STRINGS.joined, "joined");
    } else {
      this._status(STRINGS.joined, step, "ok", "joined");
    }
    this._join = "landed";
    this._syncIfShown(step);
  },

  /**
   * Presets the search step to the engine the workspaces use, which pairing
   * brought, for a joining device to review. An engine sync has not brought
   * yet leaves the preset as it was.
   */
  async _presetSyncedSearch() {
    let engine = null;
    try {
      engine = await this._actions.syncedSearch?.();
    } catch (err) {
      SvalLog.warn(
        `first run: the synced engine was not read (${SvalLog.errorName(err)})`
      );
    }
    if (engine && !this._gone) {
      this._facts.syncedSearch = engine;
      this._answers.search = engine;
    }
  },

  _syncIfShown(step) {
    if (this._step === step) {
      this._sync();
    }
  },

  /**
   * The answers the dialog reports. `done` reports them as they stand.
   * `later` reports Skip setup's, with what an interrupted run applied and
   * each step continued through keeping its answer from its Continue. On
   * the join path neither carries `search` or `adblock`: those arrive with
   * pairing, and first run never writes them there (spec §3.2).
   *
   * @param {string} outcome `done` or `later`.
   * @returns {{answers: object, completed: string[]}}
   */
  _report(outcome) {
    const completed = [...this._confirmed.keys()];
    let answers;
    if (outcome === "done") {
      answers = this._copy();
    } else {
      answers = {
        ...SvalFirstRunModel.setUpLaterAnswers(this._copy()),
        ...this._earlier,
      };
      // The question chose the path, which is no step's answer.
      answers.path = this._answers.path;
      for (const confirmed of this._confirmed.values()) {
        Object.assign(answers, confirmed);
      }
    }
    if (answers.path === "join") {
      delete answers.search;
      delete answers.adblock;
    }
    // Start syncing here is a button's answer, which no step's Continue
    // confirms.
    answers.syncHere = this._answers.syncHere;
    return { answers, completed };
  },

  /**
   * Ends the flow (2026-11-09 spec §4): the opener applies what is left and,
   * on the new path, makes the first workspace, and the welcome shows, with
   * the import running under the card. A step being applied as the user
   * leaves is waited for, for a bounded time, so the report says whether it
   * was.
   *
   * @param {string} outcome `done` or `later`.
   * @param {object} [options]
   * @param {boolean} [options.welcome] Whether the welcome follows.
   */
  async _end(outcome, { welcome = true } = {}) {
    if (this._ended) {
      return;
    }
    this._ended = outcome;
    if (this._applying) {
      await raceTimeout(
        this._applying.catch(() => {}),
        FIRST_RUN_APPLY_WAIT_MS,
        window
      );
    }
    let importing = false;
    let syncing = false;
    try {
      ({ importing, syncing } = await this._actions.end({
        outcome,
        ...this._report(outcome),
      }));
    } catch (err) {
      SvalLog.warn(`first run's end failed (${SvalLog.errorName(err)})`);
    }
    if (this._gone || !welcome) {
      return;
    }
    await this._showWelcome(importing, syncing);
  },

  /**
   * Shows the welcome: the card, as it stands once the import's Arc card has
   * been taken, and the import running under it.
   *
   * @param {boolean} importing Whether an import is to run.
   * @param {boolean} syncing Whether a new device syncs through a folder.
   */
  async _showWelcome(importing, syncing) {
    const card = readCard();
    this._welcome = { card, syncing };
    this._drawWelcome();
    if (importing) {
      this._import = {
        items: this._plan().map(entry => ({
          entry,
          state: "running",
          kind: null,
        })),
        report: { workspaces: [], tabs: 0, favorites: 0, history: 0 },
        // Start browsing waits from the welcome's first showing.
        running: true,
      };
    }
    this._show(STEPS.welcome);
    if (card) {
      try {
        const box = await renderCard(document, card, { reveal: true });
        if (!this._gone) {
          this._in(".sval-fr-card-slot", STEPS.welcome).append(box);
        }
      } catch (err) {
        SvalLog.warn(
          `first run: the card could not be drawn (${SvalLog.errorName(err)})`
        );
      }
    }
    if (importing) {
      await this._runImport(this._import.items);
    }
  },

  /** Writes the welcome's greeting and its line about sync (`_welcome`). */
  _drawWelcome() {
    const section = this._section(STEPS.welcome);
    const words = STRINGS.steps.welcome;
    const { card, syncing } = this._welcome;
    let variant = "new";
    if (this._answers.path === "join") {
      variant = "synced";
    } else if (card?.arc) {
      variant = "arc";
    }
    section.dataset.card = variant;
    section.dataset.path = this._answers.path;
    section.querySelector("h1").textContent = card
      ? words.heading(card.title)
      : STRINGS.title;
    section.querySelector(".sval-fr-body").textContent = words.cards[variant];
    section.querySelector(".sval-fr-sync-text").textContent =
      words.sync[syncing ? "here" : this._answers.path];
    section.querySelector(".sval-fr-set-up-sync").hidden =
      syncing || this._answers.path !== "new";
  },

  /** @returns {object[]} the import plan the import step's Continue kept. */
  _plan() {
    return (
      this._confirmed.get(STEPS.import)?.importPlan ??
      this._answers.importPlan ??
      []
    );
  },

  /**
   * Runs `items`' entries through the opener, stepping the row on as each
   * browser finishes (`runImport`'s per-source progress), then shows what
   * arrived, or the import page's own lines for what failed. Start browsing
   * waits for it (2026-11-09 spec §3.7).
   *
   * @param {object[]} items
   */
  async _runImport(items) {
    const imp = this._import;
    imp.running = true;
    for (const item of items) {
      item.state = "running";
    }
    this._syncIfShown(STEPS.welcome);
    let report = null;
    try {
      report = await this._actions.runImport(
        items.map(item => item.entry),
        progress => {
          const item = items[progress.done - 1];
          if (item) {
            item.kind = progress.kind;
            item.error = progress.error;
            item.state = progress.ok ? "done" : "failed";
          }
          if (!this._gone) {
            this._syncIfShown(STEPS.welcome);
          }
        }
      );
    } catch (err) {
      SvalLog.error(
        `first run: the import stopped (${SvalLog.errorName(err)})`
      );
      // The run stopped short: what it did not finish did not arrive.
      for (const item of items) {
        if (item.state === "running") {
          item.kind = importFailureKind(err);
          item.error = err?.name ?? "Error";
          item.state = "failed";
        }
      }
    }
    if (report) {
      imp.report.workspaces.push(...report.workspaces);
      imp.report.tabs += report.tabs;
      imp.report.favorites += report.favorites;
      imp.report.history += report.history;
    }
    imp.running = false;
    if (this._gone) {
      return;
    }
    this._syncIfShown(STEPS.welcome);
    if (this._step === STEPS.welcome) {
      this._focusStep();
    }
  },

  /**
   * Acts on a failed import line's button, as the import page does.
   *
   * @param {string} command
   * @param {Element} button
   * @param {object} item
   */
  async _importAct(command, button, item) {
    if (this._import.running) {
      return;
    }
    switch (command) {
      case "retrySource":
        await this._runImport([item]);
        return;
      case "importBookmarksFile":
        await this._importFile();
        return;
      case "sendReport":
        this._close({ report: SvalImportPicker.reportContext(item) });
    }
  },

  /**
   * Asks for a bookmarks file and imports it to Favorites, where a picker
   * row's bookmarks go unless the user chooses otherwise.
   */
  async _importFile() {
    const path = await SvalImportPicker.pickBookmarksFile(window);
    if (!path || this._gone) {
      return;
    }
    const { browser, bookmarksName } = SvalImportPicker.fileBrowser(path);
    const entry = {
      browser,
      harvest: null,
      windows: [],
      bookmarks: BOOKMARKS_TO.favorites,
      bookmarksName,
      history: false,
      autoArchive: null,
    };
    const item = { entry, state: "running", kind: null };
    this._import.items.push(item);
    try {
      entry.harvest = await harvestBrowser(browser);
    } catch (err) {
      SvalLog.warn(
        `first run: a bookmarks file failed (${SvalLog.errorName(err)})`
      );
      item.kind = importFailureKind(err);
      item.error = err?.name ?? "Error";
      item.state = "failed";
      this._syncIfShown(STEPS.welcome);
      return;
    }
    await this._runImport([item]);
  },

  /**
   * Draws the welcome's import row and Start browsing from the import as it
   * stands: the browsers' logos and the one being brought in; then what
   * arrived, or, when something failed, the import page's result lines.
   *
   * @param {Element} section The welcome's section.
   */
  _syncWelcome(section) {
    const row = section.querySelector(".sval-fr-import");
    const start = section.querySelector(".sval-fr-start");
    const imp = this._import;
    row.hidden = !imp;
    start.disabled = !!imp?.running;
    if (!imp) {
      return;
    }
    const words = STRINGS.steps.welcome;
    const { items } = imp;
    const names = items.map(item => SvalImportPicker.entryName(item.entry));
    const logos = row.querySelector(".sval-fr-import-logos");
    if (logos.childElementCount !== items.length) {
      logos.replaceChildren(
        ...items.map(item =>
          SvalImportPicker.logo(
            document,
            item.entry.browser.source,
            "sval-fr-import-logo"
          )
        )
      );
    }
    const finished = items.filter(item => item.state !== "running").length;
    const failed = items.some(item => item.state === "failed");
    let state = "running";
    if (!imp.running) {
      state = failed ? "failed" : "done";
    }
    row.dataset.state = state;
    row
      .querySelector(".sval-fr-import-bar")
      .style.setProperty(
        "--sval-fr-share",
        String(items.length ? finished / items.length : 1)
      );
    const text = row.querySelector(".sval-fr-import-text");
    const result = row.querySelector(".sval-fr-import-result");
    if (state === "running") {
      const current = items.findIndex(item => item.state === "running");
      text.textContent = words.importing(names[Math.max(current, 0)]);
      result.replaceChildren();
    } else if (state === "done") {
      text.textContent = words.imported(
        new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
          type: "conjunction",
        }).format(names)
      );
      result.replaceChildren();
    } else {
      text.textContent = "";
      result.replaceChildren(
        ...SvalImportPicker.resultLines(
          document,
          items,
          imp.report,
          (command, button, item) => this._importAct(command, button, item)
        )
      );
    }
  },

  /**
   * Set up sync: the dialog closes and the opener opens Settings › Sync and
   * devices, which chooses the folder (2026-11-09 spec §3.7).
   */
  async _setUpSync() {
    try {
      await this._actions.openSyncSettings();
    } catch (err) {
      SvalLog.warn(
        `first run: Sync settings were not asked for (${SvalLog.errorName(err)})`
      );
    }
    this._close();
  },

  /**
   * Answers and closes the dialog, once the flow has ended.
   *
   * @param {object} [options]
   * @param {string} [options.report] What Send report… tells the feedback
   *   form, which the opener opens once the dialog has gone.
   */
  _close({ report = null } = {}) {
    if (this._finishing) {
      return;
    }
    this._finishing = true;
    const outcome = this._ended ?? "later";
    const { answers, completed } = this._report(outcome);
    // With Kagi chosen, its sign-in opens as the flow ends unless the user is
    // signed in already (spec §5).
    const kagi =
      answers.search === "kagi" && completed.includes(STEPS.search)
        ? { page: outcome === "done" && !this._kagiSignedIn ? "signIn" : null }
        : null;
    this._args.result = { outcome, answers, completed, kagi, report };
    window.close();
  },
};

// The sheet is dark whatever the system's appearance, and a page's media
// queries answer the scheme of the frame it is shown in
// (`nsSubDocumentFrame::MaybeUpdateEmbedderColorScheme`), which
// `sval-panel.css` makes dark for a frame marked so. Marked before the body
// exists, so the card (`sval-dialog`) is given its palette in that scheme.
window.frameElement?.setAttribute("data-sval-scheme", "dark");

// Not `defer`: a chrome page served as XHTML runs its scripts as the parser
// reaches them, so this script runs before the body exists.
if (document.readyState === "loading") {
  window.addEventListener("DOMContentLoaded", () => SvalFirstRunPage.start(), {
    once: true,
  });
} else {
  SvalFirstRunPage.start();
}
