/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  askToPair: "moz-src:///browser/components/sval/SvalAgentAlerts.sys.mjs",
  ensureCard: "moz-src:///browser/components/sval/SvalCard.sys.mjs",
  SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
  SvalClock: "moz-src:///browser/components/sval/SvalClock.sys.mjs",
  SvalContainers: "moz-src:///browser/components/sval/SvalContainers.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SvalFeeds: "moz-src:///browser/components/sval/SvalFeeds.sys.mjs",
  SvalDeviceNames: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  SvalDirect: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
  SvalEngine: "moz-src:///browser/components/sval/SvalEngine.sys.mjs",
  SvalFolderUpkeep:
    "moz-src:///browser/components/sval/SvalFolderUpkeep.sys.mjs",
  SvalMarkupStore: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalExtensionStorageSync:
    "moz-src:///browser/components/sval/SvalExtensionStorageSync.sys.mjs",
  SvalExtensionSync:
    "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
  SvalHistorySync: "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs",
  SvalICloudKeychain:
    "moz-src:///browser/components/sval/SvalICloudKeychain.sys.mjs",
  SvalIdentity: "moz-src:///browser/components/sval/SvalIdentity.sys.mjs",
  SvalKagi: "moz-src:///browser/components/sval/SvalKagi.sys.mjs",
  SvalLocalSettings:
    "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalSettingsSync:
    "moz-src:///browser/components/sval/SvalSettingsSync.sys.mjs",
  SvalSyncState: "moz-src:///browser/components/sval/SvalSyncState.sys.mjs",
  SvalTailnet: "moz-src:///browser/components/sval/SvalTailnet.sys.mjs",
  SYNC_DOCUMENT: "moz-src:///browser/components/sval/SvalTree.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});
// The module exports its functions alone, so it is taken whole.
ChromeUtils.defineLazyGetter(lazy, "SvalAgentControl", () =>
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  )
);

/** {@link SvalSession.launch}'s run, once for the process. */
let launched = null;

/**
 * The pass {@link SvalSession.launch} ran, until a window takes it, with the
 * engine it ran on.
 */
let launchPass = null;

/**
 * The profile's session: its engine, and what runs over that engine for
 * every window.
 *
 * One profile is one device and one device is one document
 * (`SvalEngine.forProfile`), so none of this is a window's. It begins as
 * Sval launches, before any window opens ({@link SvalSession.launch}). Each
 * window asks for it again as it starts, and each part starts once for the
 * process however many windows ask.
 */
export const SvalSession = {
  /**
   * Starts the profile's engine as Sval launches, and reads this device's
   * copy of the document into it, so a window finds its workspaces already
   * read and draws them as it opens (`_drawFromEngine`). The read writes
   * the profile only and leaves the shared folder to the window's own pass,
   * as a window's first pass does with a folder chosen. A window still asks
   * {@link SvalSession.start} for the engine, and waits for this first.
   *
   * A profile in permanent private browsing starts no engine: its windows
   * never use one.
   *
   * @returns {Promise<void>} resolves once the read has run or failed. A
   *   failure is logged, and the first window's own start meets it again and
   *   reports it.
   */
  launch() {
    if (lazy.PrivateBrowsingUtils.permanentPrivateBrowsing) {
      return Promise.resolve();
    }
    launched ??= (async () => {
      lazy.SvalEngine.prestart();
      const settings = await lazy.SvalLocalSettings.openProfile();
      const engine = await this.start({
        root: lazy.SvalLocalSettings.localRoot(),
        sharedRoot: settings.sharedRoot,
        settings,
      });
      const report = await engine.sync(
        lazy.SYNC_DOCUMENT,
        lazy.SvalClock.now(),
        { shared: "skip" }
      );
      launchPass = { engine, report };
      // A profile past first run begins what waits on it, which a window's
      // start would otherwise begin, so a launch that opened Peeks alone
      // archives them as any other start does.
      if (settings.firstRunDone) {
        lazy.SvalEngine.pastFirstRun = true;
      }
    })().catch(err =>
      lazy.SvalLog.warn(
        `the engine did not start at launch: ${lazy.SvalLog.errorName(err)}`
      )
    );
    return launched;
  },

  /**
   * @returns {Promise<void>|null} `launch`'s promise, or null in a process
   *   that launched no session, for what must wait for settings sync
   *   without starting an engine.
   */
  get launched() {
    return launched;
  },

  /**
   * The report of the pass {@link SvalSession.launch} ran, for the one
   * window that counts it as its own startup pass. First run decides on that
   * window's pass alone, and a later pass finds the file this one wrote.
   *
   * @param {object} engine The engine the window starts on.
   * @returns {object|null} the report, or null once taken, when the pass ran
   *   on another engine, or when none ran.
   */
  takeLaunchPass(engine) {
    if (launchPass?.engine !== engine) {
      return null;
    }
    const { report } = launchPass;
    launchPass = null;
    return report;
  },

  /**
   * Starts the profile's engine and the modules that run over it, or
   * answers with the engine already running.
   *
   * Settings sync has started when this resolves: a seed that lands after
   * this device's first publication is read by its peers as a deletion
   * (settings-sync spec §2), so a caller's first pass comes after. The
   * documents are independent (spec §6), so settings sync that cannot start
   * costs the settings and never the tabs. Nothing else is waited for.
   *
   * @param {object} options
   * @param {string} options.root This device's own location.
   * @param {string|null} options.sharedRoot The shared folder, or null.
   * @param {object} options.settings The profile's `SvalLocalSettings`
   *   store, which also says whether first run is under way.
   * @returns {Promise<SvalEngine>} the profile's engine.
   */
  async start({ root, sharedRoot, settings }) {
    // The sync key is read before the first pass: a device with a shared
    // folder waits for that folder before it makes a first workspace, and it
    // can only wait for a folder it holds the key to. A key that cannot be
    // read starts the engine without sharing, and its state says why.
    const [deviceId, localKey, sync] = await Promise.all([
      lazy.SvalIdentity.deviceId(),
      lazy.SvalIdentity.localKey(),
      lazy.SvalIdentity.syncKey(),
    ]);
    if (sync.reason) {
      lazy.SvalLog.warn(`not syncing: ${sync.reason}`);
    }
    // A later window's read is not the engine's news: the engine keeps the
    // keys its first window gave it.
    const first = !lazy.SvalEngine.sharedInstance;
    const engine = lazy.SvalEngine.forProfile({
      root,
      sharedRoot,
      localKey,
      syncKey: sync.bytes,
      deviceId,
    });
    const state = lazy.SvalSyncState.of(engine);
    state.keepIn(settings);
    if (first) {
      state.setKeyState(sync.state);
      if (sync.bytes) {
        // A key stored by a build that could not reach iCloud Keychain is
        // shared from here. One already there may be newer than this
        // device's, so it stays.
        ChromeUtils.idleDispatch(() =>
          lazy.SvalICloudKeychain.store(sync.bytes, { replace: false })
        );
      }
    }

    lazy.SvalFolderUpkeep.startFor(engine, settings);
    // Extensions hear of containers made, changed and deleted from the tree.
    lazy.SvalContainers.start();

    // Agent access (agent-control spec §3.2). One listener per process. The
    // user's takes are kept in the profile's settings, which agent control
    // reads before any Workspace is an agent's: a Sval an agent started
    // silently has no window whose panel would hand them over.
    lazy.SvalAgentControl.useSettings(settings);
    lazy.SvalAgents.start({
      profileDir: PathUtils.profileDir,
      engine,
      askToPair: lazy.askToPair,
    });
    // Tailscale access runs only while agent access is on (tailnet agents
    // spec §6).
    lazy.SvalTailnet.start();

    try {
      await this.startSettingsSync(engine, settings);
    } catch (err) {
      lazy.SvalLog.warn(
        `settings sync did not start, and tab sync goes on: ${lazy.SvalLog.errorName(err)}`
      );
    }
    // Favorites are the profile's from its engine's start, first run
    // included, so an import there lands in them (favorites-native spec
    // §5.1). Whatever writes them waits until they are read.
    lazy.SvalFavoritesStore.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `favorites did not start, and tab sync goes on: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // Markup are the profile's from its engine's start, so a page opened
    // at once shows its own (markup spec §1).
    lazy.SvalMarkupStore.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `markup did not start, and tab sync goes on: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // History begins past first run. Device names go through the settings
    // document, so they start once settings sync has.
    lazy.SvalHistorySync.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `history sync did not start, and tab sync goes on: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // Which extensions the user has rides settings sync's branch, so it
    // starts once settings sync has (extension sync spec §3).
    lazy.SvalExtensionSync.startShared().catch(err =>
      lazy.SvalLog.warn(
        `extension sync did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );
    lazy.SvalExtensionStorageSync.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `extension storage sync did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // The archive begins past first run, and its sweep waits for a pass
    // (idle-tab archive spec §7.1).
    lazy.SvalArchive.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `the archive did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // Each device fetches the Satellite Feeds it holds while Sval runs
    // (feeds spec §3).
    lazy.SvalFeeds.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `Satellite Feeds did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );
    lazy.SvalDeviceNames.startFor(engine).catch(err =>
      lazy.SvalLog.warn(
        `device names did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );
    // Off until the user turns it on (direct sync spec §9).
    lazy.SvalDirect.startFor(engine, { settings }).catch(err =>
      lazy.SvalLog.warn(
        `direct sync did not start: ${lazy.SvalLog.errorName(err)}`
      )
    );

    // Private windows sign in to Kagi whenever it is the engine, on every
    // launch (first-run spec §5). Once per process.
    lazy.SvalKagi.watchSearch(lazy.SvalSettingsSync.searchService());
    return engine;
  },

  /**
   * Starts settings sync for `engine`. There is one instance for the
   * process (settings-sync spec §4.2), and the module answers with the one
   * that is running.
   *
   * @param {SvalEngine} engine The profile's engine.
   * @param {object} settings The profile's `SvalLocalSettings` store.
   */
  async startSettingsSync(engine, settings) {
    // The user's card is made before settings sync starts, so sync takes it
    // as a value this device already held: written to the document only
    // where no other device's card is there, which is applied in its place
    // (settings-sync spec §4.2).
    try {
      await lazy.ensureCard();
    } catch (err) {
      lazy.SvalLog.warn(
        `the card could not be made: ${lazy.SvalLog.errorName(err)}`
      );
    }
    await lazy.SvalSettingsSync.startFor(engine, { settings });
  },
};
