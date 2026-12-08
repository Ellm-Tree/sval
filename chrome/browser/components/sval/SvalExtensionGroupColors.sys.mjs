/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The colours extensions give groups through `tabGroups.update`
 * (`SvalExtensionGroups`). Such a colour is drawn over the group's own, as
 * an extension's theme is drawn over a Workspace's (`SvalExtensionTheme`),
 * and is never written into the group: it is this device's alone, and is
 * removed with the extension that set it, so the group's own colour shows
 * again. While its extension is turned off it is kept and not drawn.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { colorOf } from "moz-src:///browser/components/sval/SvalColor.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
});

/**
 * Each group's colour from an extension, a JSON object from the group's
 * node id to `{color, extension}`: a preset's name and the extension's id.
 * Local, as the extensions installed are.
 */
export const GROUP_COLORS_PREF = "browser.sval.extensions.groupColors";

/** Notified as an extension's group colour is set or removed. */
export const GROUP_COLORS_TOPIC = "sval-extension-group-colors";

/** @returns {object} The pref's record, by group. */
function stored() {
  try {
    const held = JSON.parse(
      Services.prefs.getStringPref(GROUP_COLORS_PREF, "{}")
    );
    return held && typeof held === "object" && !Array.isArray(held) ? held : {};
  } catch {
    return {};
  }
}

/** @param {object} record */
function store(record) {
  if (Object.keys(record).length) {
    Services.prefs.setStringPref(GROUP_COLORS_PREF, JSON.stringify(record));
  } else {
    Services.prefs.clearUserPref(GROUP_COLORS_PREF);
  }
  Services.obs.notifyObservers(null, GROUP_COLORS_TOPIC);
}

/**
 * @param {string} id An extension's id.
 * @returns {boolean} Whether the extension is on.
 */
function running(id) {
  return !!WebExtensionPolicy.getByID(id)?.active;
}

const addonListener = {
  onUninstalled(addon) {
    SvalExtensionGroupColors.removeAllOf(addon.id);
  },
  // Its colours stop or start being drawn.
  onEnabled() {
    Services.obs.notifyObservers(null, GROUP_COLORS_TOPIC);
  },
  onDisabled() {
    Services.obs.notifyObservers(null, GROUP_COLORS_TOPIC);
  },
};

let started = false;

export const SvalExtensionGroupColors = {
  /** Starts removing an extension's colours with it. Idempotent. */
  start() {
    if (started) {
      return;
    }
    started = true;
    lazy.AddonManager.addAddonListener(addonListener);
  },

  /**
   * The colours drawn over groups: each group's from an extension that is
   * on, filtered as a group's colour is (`SvalColor.colorOf`).
   *
   * @returns {Map<string, {color: string, extension: string}>} By group.
   */
  drawn() {
    const out = new Map();
    for (const [id, entry] of Object.entries(stored())) {
      const color = colorOf(entry?.color, "group");
      if (color && typeof entry.extension === "string") {
        if (running(entry.extension)) {
          out.set(id, { color, extension: entry.extension });
        }
      }
    }
    return out;
  },

  /**
   * Draws `color` over group `id` for extension `extension`, in place of
   * any extension's before it.
   *
   * @param {string} id A group's node id.
   * @param {string} color A preset's name.
   * @param {string} extension The extension's id.
   */
  set(id, color, extension) {
    store({ ...stored(), [id]: { color, extension } });
  },

  /**
   * Forgets the colours of groups that are gone from the tree.
   *
   * @param {(id: string) => boolean} exists
   */
  forgetGone(exists) {
    const record = stored();
    const kept = Object.fromEntries(
      Object.entries(record).filter(([id]) => exists(id))
    );
    if (Object.keys(kept).length !== Object.keys(record).length) {
      store(kept);
    }
  },

  /**
   * Removes every colour extension `extension` set.
   *
   * @param {string} extension
   */
  removeAllOf(extension) {
    const record = stored();
    const kept = Object.fromEntries(
      Object.entries(record).filter(
        ([, entry]) => entry?.extension !== extension
      )
    );
    if (Object.keys(kept).length !== Object.keys(record).length) {
      store(kept);
      SvalLog.info("removed the group colours of an extension removed");
    }
  },
};
