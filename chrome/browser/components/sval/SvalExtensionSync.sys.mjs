/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Which extensions and themes the user has, synced to their other devices
 * (extension sync spec §3). Each add-on that qualifies is one pref of
 * {@link INSTALLED_BRANCH}, which settings sync carries as a setting of its
 * own (settings-sync spec §4.4). A device lists the entries it has no
 * add-on for in Settings › Extensions, where the user adds each one, and
 * says so on the extensions button until the user turns that off.
 * Nothing installs itself: any device that holds the sync key can write an
 * entry, and an extension can read every site. Removing an extension asks
 * whether to remove it from this device alone, which keeps its entry, or
 * from every device, which clears the entry and so removes it everywhere.
 *
 * **Nothing here logs an extension's id or name.**
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/extensions.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  SvalAddons: "moz-src:///browser/components/sval/SvalAddons.sys.mjs",
  SvalLocalSettings:
    "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs",
  SvalDeviceNames: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  removeNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
  showNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
});

/** One pref per add-on: `{ id, type, name, enabled }` as JSON. */
export const INSTALLED_BRANCH = "browser.sval.extensions.installed.";

/**
 * Recorded in the profile's `SvalLocalSettings`, beside settings sync's own
 * seeds, once this device has written an entry for each extension it held
 * when extension sync first ran. Device-local, so a device whose
 * extension's entry another device removed never writes it back. Settings
 * sync records its seeding of the branch under the branch's own name.
 */
export const SEED_KEY = "sval.extensions.installed";

/**
 * Whether the user has turned off the extensions button's notice about
 * extensions on other devices. Device-local and never reset.
 */
export const NOTICE_OFF_PREF = "browser.sval.extensions.otherDevicesNotice.off";

/** The Settings › Extensions part that lists them: `#extensions-otherDevices`. */
export const OTHER_DEVICES_PART = "otherDevices";

/** The notice's key in `SvalAppNotices`. */
export const NOTICE_KEY = "extensions-on-other-devices";

/**
 * The add-on types that sync: Firefox Sync's `AddonsStore._syncableTypes`
 * (services/sync/modules/engines/addons.sys.mjs).
 */
export const SYNCED_TYPES = ["extension", "theme"];

/** Where an extension that syncs was installed from. */
const AMO_HOST = "addons.mozilla.org";

/** The dialog that asks where to remove an extension from, by `state`. */
export const REMOVE_WHERE_STATE = "remove-extension-where";

/**
 * The messages of what the dialog says, by add-on type. A theme keeps no
 * `storage.sync` data, so removing one everywhere deletes no settings.
 */
const REMOVE_WHERE = {
  extension: {
    body: "extensions-sync-remove-body-extension",
    warning: "extensions-sync-remove-warning-extension",
  },
  theme: {
    body: "extensions-sync-remove-body-theme",
  },
};

/**
 * The messages of the notice's words, by which types the other devices'
 * add-ons are.
 */
const NOTICE = {
  extension: {
    body: "extensions-sync-notice-extensions",
    show: "extensions-sync-notice-show-extensions",
  },
  theme: {
    body: "extensions-sync-notice-themes",
    show: "extensions-sync-notice-show-themes",
  },
  both: {
    body: "extensions-sync-notice-both",
    show: "extensions-sync-notice-show-extensions",
  },
};

/**
 * Whether an installed add-on syncs: Firefox Sync's `isAddonSyncable`
 * (services/sync/modules/engines/addons.sys.mjs) for an extension or theme, with its
 * AddonRepository check made on the add-on's own `sourceURI`, since Sval
 * turns the repository's cache off (`extensions.getAddons.cache.enabled`).
 * That check is `isSourceURITrusted` against Firefox's default trusted host.
 * An extension an enterprise policy installed is the policy's, on every
 * device it governs.
 *
 * @param {object} addon An `AddonWrapper`.
 * @returns {boolean}
 */
export function isSyncable(addon) {
  const source = addon?.sourceURI;
  return (
    !!addon &&
    SYNCED_TYPES.includes(addon.type) &&
    !!(addon.scope & lazy.AddonManager.SCOPE_PROFILE) &&
    !!addon.isSyncable &&
    !addon.foreignInstall &&
    addon.installTelemetryInfo?.source !== "enterprise-policy" &&
    source?.scheme === "https" &&
    source.host === AMO_HOST
  );
}

/**
 * The entry pref `pref` holds, or null when it holds none another device's
 * build could have written.
 *
 * @param {nsIPrefBranch} prefs
 * @param {string} pref
 * @returns {?{id: string, type: string, name: string, enabled: boolean}}
 */
export function entryOf(prefs, pref) {
  if (!pref.startsWith(INSTALLED_BRANCH)) {
    return null;
  }
  let value;
  try {
    value = JSON.parse(prefs.getStringPref(pref, ""));
  } catch {
    return null;
  }
  const id = pref.slice(INSTALLED_BRANCH.length);
  if (
    value?.id !== id ||
    !SYNCED_TYPES.includes(value.type) ||
    typeof value.name !== "string" ||
    typeof value.enabled !== "boolean"
  ) {
    return null;
  }
  return { id, type: value.type, name: value.name, enabled: value.enabled };
}

/**
 * @param {nsIPrefBranch} prefs
 * @returns {object[]} Every entry, as {@link entryOf} reads it.
 */
export function entries(prefs) {
  return prefs
    .getChildList(INSTALLED_BRANCH)
    .map(pref => entryOf(prefs, pref))
    .filter(Boolean);
}

/** The add-on manager, as the instance uses it. */
function addonManager() {
  return {
    byId: id => lazy.AddonManager.getAddonByID(id),
    addons: () => lazy.AddonManager.getAddonsByTypes(SYNCED_TYPES),
    listen(listener) {
      lazy.AddonManager.addAddonListener(listener);
      lazy.AddonManager.addInstallListener(listener);
      return () => {
        lazy.AddonManager.removeAddonListener(listener);
        lazy.AddonManager.removeInstallListener(listener);
      };
    },
  };
}

/**
 * Keeps the entries in step with this device's extensions, mirrors each
 * entry's on/off to this device's copy, and shows the notice.
 */
export class SvalExtensionSync {
  #prefs;
  #addons;
  #openSettings;
  #store;
  #stopListening = null;

  /** The ids the notice was last shown for. */
  #noticed = new Set();

  /** Bumped by each notice check, so an older one that ends later is dropped. */
  #checks = 0;

  /**
   * Extensions this device is removing from every device, whose entry it
   * clears itself: the cleared entry is not another device's word to act on.
   */
  #removing = new Set();

  /**
   * Whether this device is writing an entry, which is not another device's
   * word to act on. `AddonWrapper.reload` turns an extension off and on
   * again, so following the entry of the first would turn it off for good.
   */
  #writing = false;

  /**
   * @param {object} [options] Test seams.
   * @param {nsIPrefBranch} [options.prefs]
   * @param {object} [options.addons] `{ byId, addons, listen }`.
   * @param {Function} [options.openSettings] Opens Settings at the list.
   * @param {Function} [options.store] Resolves to the `SvalLocalSettings`
   *   store the seed is recorded in. Defaults to the profile's.
   */
  constructor({
    prefs = Services.prefs,
    addons = addonManager(),
    openSettings = () =>
      lazy.BrowserWindowTracker.getTopWindow()?.openPreferences(
        `extensions-${OTHER_DEVICES_PART}`
      ),
    store = () => lazy.SvalLocalSettings.openProfile(),
  } = {}) {
    this.#store = store;
    this.#prefs = prefs;
    this.#addons = addons;
    this.#openSettings = openSettings;
  }

  /** Starts following the extensions and the entries. Idempotent. */
  async start() {
    if (this.#stopListening) {
      return;
    }
    const stopAddons = this.#addons.listen({
      onInstallEnded: (install, addon) => this.#installed(install, addon),
      onUninstalled: () => this.#checkNotice(),
      onEnabled: addon => this.#switched(addon),
      onDisabled: addon => this.#switched(addon),
    });
    this.#prefs.addObserver(INSTALLED_BRANCH, this);
    this.#prefs.addObserver(NOTICE_OFF_PREF, this);
    this.#stopListening = () => {
      stopAddons();
      this.#prefs.removeObserver(INSTALLED_BRANCH, this);
      this.#prefs.removeObserver(NOTICE_OFF_PREF, this);
    };
    const store = await this.#store();
    if (!store.isSettingSeeded(SEED_KEY)) {
      for (const addon of await this.#addons.addons()) {
        if (isSyncable(addon) && !this.#entry(addon.id)) {
          this.#write(addon);
        }
      }
      store.markSettingsSeeded([SEED_KEY]);
      try {
        await store.flush();
      } catch (err) {
        // An unrecorded seed runs again next launch, and writes only an
        // entry this device's extension lacks.
        SvalLog.warn(
          `could not record the extensions' seed: ${SvalLog.errorName(err)}`
        );
      }
    }
    await this.#checkNotice();
  }

  stop() {
    this.#stopListening?.();
    this.#stopListening = null;
    lazy.removeNotice(NOTICE_KEY);
  }

  /**
   * The entries no extension on this device answers, by name.
   *
   * @returns {Promise<object[]>}
   */
  async otherDevices() {
    const missing = [];
    for (const entry of entries(this.#prefs)) {
      if (!(await this.#addons.byId(entry.id))) {
        missing.push(entry);
      }
    }
    return missing.sort((a, b) => a.name.localeCompare(b.name));
  }

  /**
   * A pref of the branch, or the notice's, changed.
   *
   * @param {nsISupports} _subject
   * @param {string} _topic
   * @param {string} pref The pref's name.
   */
  observe(_subject, _topic, pref) {
    if (pref === NOTICE_OFF_PREF) {
      this.#checkNotice();
      return;
    }
    const id = pref.slice(INSTALLED_BRANCH.length);
    const entry = this.#entry(id);
    if (entry && !this.#writing) {
      this.#follow(entry).catch(err =>
        SvalLog.warn(
          `an extension was not switched to match another device: ${SvalLog.errorName(err)}`
        )
      );
    } else if (
      !entry &&
      !this.#prefs.prefHasUserValue(pref) &&
      !this.#removing.has(id)
    ) {
      this.#removeHere(id).catch(err =>
        SvalLog.warn(
          `an extension removed on another device stayed: ${SvalLog.errorName(err)}`
        )
      );
    }
    this.#checkNotice();
  }

  /**
   * Another device removed the extension from every device: this device's
   * copy goes too, when it is the extension that syncs. A sideloaded or
   * policy-installed extension with the same id stays, since any device
   * holding the sync key can clear an entry.
   *
   * @param {string} id
   */
  async #removeHere(id) {
    const addon = await this.#addons.byId(id);
    if (
      isSyncable(addon) &&
      !(addon.pendingOperations & lazy.AddonManager.PENDING_UNINSTALL) &&
      addon.permissions & lazy.AddonManager.PERM_CAN_UNINSTALL
    ) {
      await addon.uninstall();
    }
  }

  /**
   * Removes `addon` from every device: its entry first, so the extension's
   * `storage.sync` data goes with it (`SvalExtensionStorageSync` keeps the
   * data of an extension whose entry stands), then this device's copy.
   *
   * @param {object} addon
   */
  async removeEverywhere(addon) {
    this.#removing.add(addon.id);
    try {
      this.#prefs.clearUserPref(INSTALLED_BRANCH + addon.id);
      await addon.uninstall();
    } finally {
      this.#removing.delete(addon.id);
    }
  }

  /**
   * Whether removing `addon` asks where to remove it from: an extension
   * that syncs, while another computer shares the sync folder. A phone or
   * tablet runs no desktop extension, so it leaves nothing to remove.
   *
   * @param {object} addon
   * @returns {boolean}
   */
  asksWhere(addon) {
    return isSyncable(addon) && !!lazy.SvalDeviceNames.otherComputers();
  }

  /**
   * @param {string} id
   * @returns {?object} The extension's entry, or null.
   */
  #entry(id) {
    return entryOf(this.#prefs, INSTALLED_BRANCH + id);
  }

  /** @param {object} addon */
  #write(addon) {
    this.#writing = true;
    try {
      this.#prefs.setStringPref(
        INSTALLED_BRANCH + addon.id,
        JSON.stringify({
          id: addon.id,
          type: addon.type,
          name: addon.name,
          enabled: !addon.userDisabled,
        })
      );
    } finally {
      this.#writing = false;
    }
  }

  /**
   * An install finished. A new extension that qualifies gets its entry; an
   * update writes one only where the entry still stands, since a removal on
   * another device took it away for every device.
   *
   * @param {object} install The `AddonInstall`.
   * @param {object} addon
   */
  #installed(install, addon) {
    if (
      isSyncable(addon) &&
      (!install.existingAddon || this.#entry(addon.id))
    ) {
      this.#write(addon);
    }
    this.#checkNotice();
  }

  /**
   * The user turned an extension on or off here.
   *
   * @param {object} addon
   */
  #switched(addon) {
    const entry = this.#entry(addon.id);
    if (entry && entry.enabled === !!addon.userDisabled) {
      this.#write(addon);
    }
  }

  /**
   * Turns this device's copy of the entry's extension on or off to match.
   *
   * @param {object} entry
   */
  async #follow(entry) {
    const addon = await this.#addons.byId(entry.id);
    // Any device holding the sync key writes entries, so only an extension
    // that syncs follows one: a sideloaded or policy-installed extension
    // with the same id is never switched from another device.
    if (!isSyncable(addon) || entry.enabled !== !!addon.userDisabled) {
      return;
    }
    const perm = entry.enabled
      ? lazy.AddonManager.PERM_CAN_ENABLE
      : lazy.AddonManager.PERM_CAN_DISABLE;
    if (!(addon.permissions & perm)) {
      return;
    }
    await (entry.enabled ? addon.enable() : addon.disable());
  }

  /**
   * Shows the notice while an extension on another device is missing here,
   * unless the user turned it off. Taken away by one of its buttons, it
   * comes back only for an extension it has not been shown for.
   */
  #checkNotice() {
    const check = ++this.#checks;
    return this.#updateNotice(check).catch(err =>
      SvalLog.warn(
        `the other devices' extensions were not checked: ${SvalLog.errorName(err)}`
      )
    );
  }

  async #updateNotice(check) {
    if (this.#prefs.getBoolPref(NOTICE_OFF_PREF, false)) {
      lazy.removeNotice(NOTICE_KEY);
      return;
    }
    const others = await this.otherDevices();
    if (check !== this.#checks || !this.#stopListening) {
      return;
    }
    const missing = others.map(entry => entry.id);
    if (!missing.length) {
      this.#noticed.clear();
      lazy.removeNotice(NOTICE_KEY);
      return;
    }
    if (missing.every(id => this.#noticed.has(id))) {
      return;
    }
    this.#noticed = new Set(missing);
    const types = new Set(others.map(entry => entry.type));
    const words = NOTICE[types.size > 1 ? "both" : [...types][0]];
    lazy.showNotice(NOTICE_KEY, () => text(words.body), [
      {
        key: "show",
        label: () => text(words.show),
        run: () => this.#openSettings(),
      },
      {
        key: "off",
        label: () => text("extensions-sync-notice-off"),
        run: () => this.#prefs.setBoolPref(NOTICE_OFF_PREF, true),
      },
    ]);
  }

  /** The process's instance. */
  static #shared = null;

  /**
   * Starts extension sync for the process. Every window calls it and gets
   * the same instance.
   *
   * @returns {Promise<SvalExtensionSync>}
   */
  static startShared() {
    if (!this.#shared) {
      const sync = new SvalExtensionSync();
      this.#shared = sync.start().then(() => sync);
      this.#shared.catch(() => (this.#shared = null));
    }
    return this.#shared;
  }

  /** Stops the process's instance, for tests. */
  static async stopShared() {
    const shared = this.#shared;
    this.#shared = null;
    (await shared?.catch(() => null))?.stop();
  }

  /**
   * Asks in `win` where to remove `addon` from, this device or every
   * device, and removes it there (extension sync spec §6). An extension
   * removed from this device alone keeps its entry, so the other devices
   * keep it and this device lists it among theirs.
   *
   * @param {Window} win A browser window, for the dialog.
   * @param {object} addon
   * @returns {Promise<?string>} `"here"`, `"everywhere"` or `"cancelled"`,
   *   or null when no question applies and the caller removes `addon` its
   *   own way.
   */
  static async removeAsking(win, addon) {
    const sync = await this.startShared();
    if (!sync.asksWhere(addon)) {
      return null;
    }
    const { body, warning } = REMOVE_WHERE[addon.type];
    const answer = await lazy.openSvalDialog(win, {
      icon: "trash",
      tone: "danger",
      state: REMOVE_WHERE_STATE,
      title: text("extensions-sync-remove-title", { name: addon.name }),
      body: text(body),
      warning: warning && text(warning),
      extra: text("extensions-sync-remove-here"),
      primary: text("extensions-sync-remove-everywhere"),
    });
    if (answer.ok) {
      await sync.removeEverywhere(addon);
      return "everywhere";
    }
    if (answer.extra) {
      await addon.uninstall();
      return "here";
    }
    return "cancelled";
  }

  /**
   * The entries this device lacks, as the process's instance answers.
   *
   * @returns {Promise<object[]>}
   */
  static async otherDevices() {
    return (await this.startShared()).otherDevices();
  }

  /**
   * Installs the entry's extension from addons.mozilla.org, through
   * Firefox's permission prompt. The entry's name was written by another
   * device and may not be the extension's, so the user consents in the
   * prompt, which names what downloaded. AMO's latest-release
   * address takes an add-on's id as well as its slug, and
   * `SvalAddons.installWithPrompt` refuses a file that is some other add-on.
   *
   * @param {string} id
   * @param {object} where `{ browser, uri }`, where the prompt anchors.
   * @returns {Promise<boolean>} Whether it installed: false when the user
   *   declined. Rejects when the install fails.
   */
  static add(id, where) {
    return lazy.SvalAddons.installWithPrompt(
      lazy.SvalAddons.amoUrl(encodeURIComponent(id)),
      id,
      where
    );
  }
}
