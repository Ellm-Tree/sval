/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Extensions that Sval's changes to Firefox break, decided from what each one
 * asks for and never from a list of extension ids
 * (extension-compatibility spec §2):
 *
 * - An extension asking for `tabHide` installs, then a notice warns that it
 *   sees only the workspace on screen, until the user answers it.
 * - Anything else installs silently. One asking for `contextualIdentities`
 *   works: its containers are isolated Workspaces (`SvalContainers`).
 *
 * The notices are the extensions button's (`SvalExtensionNotices`), worded
 * as messages spec §6 gives them.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { showNotice } from "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs";
import { SvalExtensionNotices } from "moz-src:///browser/components/sval/SvalExtensionNotices.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/extensions.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  SvalExtensionSync:
    "moz-src:///browser/components/sval/SvalExtensionSync.sys.mjs",
});

/** The permission behind `tabs.hide` and `tabs.show`. */
export const TAB_HIDE_PERMISSION = "tabHide";

/**
 * The ids of the extensions whose warning the user has answered, a JSON
 * array. Local, as the extensions installed are.
 */
export const WARNED_PREF = "browser.sval.extensions.warned";

/**
 * The permissions Sval warns of, each with the kind of warning that names it
 * in a notice's key, in the order a key lists them.
 */
const WARNED_PERMISSIONS = [[TAB_HIDE_PERMISSION, "tab-hide"]];

/**
 * The message of a warning's words, by the kinds it warns of joined with
 * "+". Each takes the extension's name as `$name`.
 */
const WARNING_TEXT = {
  "tab-hide": "extensions-compat-tab-hide",
};

/**
 * Whether `addon`'s manifest asks for `permission`, as a required or an
 * optional permission.
 *
 * @param {object|null} addon An `AddonWrapper`.
 * @param {string} permission
 * @returns {boolean}
 */
export function asksFor(addon, permission) {
  return [addon?.userPermissions, addon?.optionalPermissions].some(set =>
    set?.permissions?.includes(permission)
  );
}

function warnedIds() {
  try {
    const ids = JSON.parse(Services.prefs.getStringPref(WARNED_PREF, "[]"));
    return Array.isArray(ids) ? ids : [];
  } catch {
    return [];
  }
}

/**
 * A notice's Remove: uninstalls `addon`, then runs `then`.
 *
 * @param {object} addon An `AddonWrapper`.
 * @param {() => void} [then]
 * @returns {object}
 */
function remove(addon, then) {
  return {
    label: () => text("extensions-compat-remove"),
    run: () => {
      then?.();
      // A synced extension, while another device syncs, asks where to go
      // from (extension sync spec §6).
      lazy.SvalExtensionSync.removeAsking(
        lazy.BrowserWindowTracker.getTopWindow(),
        addon
      )
        .then(where => (where === null ? addon.uninstall() : null))
        .catch(err => {
          SvalLog.error(`extension uninstall: ${SvalLog.errorName(err)}`);
        });
    },
  };
}

function markWarned(id) {
  const warned = warnedIds();
  if (!warned.includes(id)) {
    Services.prefs.setStringPref(WARNED_PREF, JSON.stringify([...warned, id]));
  }
}

/**
 * The kinds of warning that apply to `addon`, joined with "+" as
 * {@link WARNING_TEXT} keys them, or "" for none.
 *
 * @param {object|null} addon An `AddonWrapper`.
 * @returns {string}
 */
function warningOf(addon) {
  return WARNED_PERMISSIONS.filter(([permission]) => asksFor(addon, permission))
    .map(([, kind]) => kind)
    .join("+");
}

/**
 * Warns, in one notice, of every {@link WARNED_PERMISSIONS} entry an
 * installed extension asks for, until the user answers. The answer is what is
 * recorded, because a notice lasts only as long as the session: one Sval
 * quit on is shown again at the next start ({@link warnUnanswered}).
 *
 * @param {object} addon An `AddonWrapper`.
 * @param {object} [options]
 * @param {boolean} [options.open] Opens the extensions panel on the warning,
 *   as it does at install (messages spec §6).
 */
function warn(addon, { open = false } = {}) {
  const warning = warningOf(addon);
  if (!warning || warnedIds().includes(addon.id)) {
    return;
  }
  showNotice(
    `${warning}:${addon.id}`,
    () => text(WARNING_TEXT[warning], { name: addon.name }),
    [
      remove(addon, () => markWarned(addon.id)),
      {
        label: () => text("extensions-compat-keep"),
        run: () => markWarned(addon.id),
      },
    ],
    { addonId: addon.id, tone: "warning" }
  );
  const win = open && lazy.BrowserWindowTracker.getTopWindow();
  if (win) {
    SvalExtensionNotices.open(win);
  }
}

/**
 * Shows the warning for every enabled extension whose warning the user has
 * not answered.
 */
export async function warnUnanswered() {
  const addons = await lazy.AddonManager.getAddonsByTypes(["extension"]);
  for (const addon of addons) {
    if (!addon.userDisabled) {
      warn(addon);
    }
  }
}

/**
 * Sval's answer for an add-on, by the rules above.
 *
 * @param {object|null} addon An `AddonWrapper`.
 * @returns {"warned"|"works"} `warned` for one Sval warns of at install.
 */
export function verdictOf(addon) {
  return warningOf(addon) ? "warned" : "works";
}

const installListener = {
  onInstallEnded(install, addon) {
    if (addon?.type === "extension") {
      warn(addon, { open: true });
    }
  },
};

let started = false;

export const SvalExtensionCompat = {
  /** Starts warning at installs, and of what is unanswered. Idempotent. */
  start() {
    if (started) {
      return;
    }
    started = true;
    lazy.AddonManager.addInstallListener(installListener);
    warnUnanswered().catch(err => {
      SvalLog.error(`extension check: ${SvalLog.errorName(err)}`);
    });
  },
};
