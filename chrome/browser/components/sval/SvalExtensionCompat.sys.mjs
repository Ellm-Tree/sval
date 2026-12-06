/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Extensions that Sval's changes to Firefox break, decided from what each one
 * asks for and never from a list of extension ids
 * (extension-compatibility spec §2):
 *
 * - A theme is refused: Sval draws its own colours (`SvalThemes`). Its
 *   install is cancelled and a doorhanger on the extensions button says why.
 * - An extension asking for `tabHide` or `contextualIdentities` installs,
 *   then one notice warns of what does not work in Sval, until the user
 *   answers it. A `tabHide` extension sees only the workspace on screen.
 *   Sval has no containers, so `contextualIdentities` calls fail and the
 *   rest of such an extension works.
 * - Anything else installs silently.
 *
 * The notices are the extensions button's (`SvalExtensionNotices`), worded
 * as messages spec §6 gives them.
 *
 * An install is refused through the add-on manager's install listener rather
 * than an `ExtensionSettings` policy, whose blocklist would do the same but
 * makes every settings page say the browser is managed by an organisation.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { showNotice } from "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs";
import { SvalExtensionNotices } from "moz-src:///browser/components/sval/SvalExtensionNotices.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
  SvalTabs: "moz-src:///browser/components/sval/SvalTabs.sys.mjs",
});

/**
 * The id of the doorhanger that says an install was refused.
 * `gXPInstallObserver.NOTIFICATION_IDS` (`browser-addons.js`) names it, as
 * Firefox requires of a doorhanger on the extensions button
 * (`gUnifiedExtensions.getPopupAnchorID`); being there also removes the
 * refusal when a page enters full screen.
 */
export const REFUSED_NOTIFICATION = "sval-install-refused";

/** The permission behind `browser.contextualIdentities`, Firefox's containers. */
export const CONTAINERS_PERMISSION = "contextualIdentities";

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
const WARNED_PERMISSIONS = [
  [TAB_HIDE_PERMISSION, "tab-hide"],
  [CONTAINERS_PERMISSION, "containers"],
];

/**
 * A warning's words for an extension named `name`, by the kinds it warns of
 * joined with "+". An extension asking for both permissions gets one notice
 * with words of its own.
 */
const WARNING_TEXT = {
  "tab-hide": name =>
    `${name} may not work as expected in Sval. It only sees tabs in the ` +
    `current Workspace.`,
  containers: name =>
    `Sval has no containers, so parts of ${name} that use containers won't ` +
    `work.`,
  "tab-hide+containers": name =>
    `Sval has no containers, so parts of ${name} that use containers won't ` +
    `work, and ${name} sees only the tabs in the current Workspace.`,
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
    label: "Remove",
    run: () => {
      then?.();
      addon.uninstall().catch(err => {
        SvalLog.error(`extension uninstall: ${SvalLog.errorName(err)}`);
      });
    },
  };
}

/**
 * Says why an install was refused, in a doorhanger on the extensions button,
 * where Firefox shows its install prompt (messages spec §6). It replaces the
 * download's "addon-progress" doorhanger, which a download that is cancelled
 * leaves up.
 */
function noticeRefused() {
  const win = lazy.BrowserWindowTracker.getTopWindow();
  if (!win) {
    return;
  }
  const { PopupNotifications, gUnifiedExtensions } = win;
  const browser = lazy.SvalTabs.selectedBrowser(win);
  const progress = PopupNotifications.getNotification(
    "addon-progress",
    browser
  );
  if (progress) {
    PopupNotifications.remove(progress);
  }
  PopupNotifications.show(
    browser,
    REFUSED_NOTIFICATION,
    "Sval doesn't support themes.",
    gUnifiedExtensions.getPopupAnchorID(browser, win),
    { label: "OK", accessKey: "O", callback() {} },
    null,
    {
      popupIconURL: lazy.iconURL("refused"),
      removeOnDismissal: true,
      popupOptions: { position: "bottomright topright" },
    }
  );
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
    WARNING_TEXT[warning](addon.name),
    [
      remove(addon, () => markWarned(addon.id)),
      { label: "Keep", run: () => markWarned(addon.id) },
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
 * @returns {"refused"|"warned"|"works"} `refused` for one Sval refuses,
 *   `warned` for one Sval warns of at install.
 */
export function verdictOf(addon) {
  if (addon?.type === "theme") {
    return "refused";
  }
  return warningOf(addon) ? "warned" : "works";
}

/**
 * @param {AddonInstall} install
 * @returns {boolean}
 */
function refuses(install) {
  return install.type === "theme" || verdictOf(install.addon) === "refused";
}

/**
 * Refuses `install` with a doorhanger, unless it updates an extension the user
 * already has turned off: the add-on manager checks those for updates too,
 * and an answer nobody asked for says nothing new.
 *
 * @param {AddonInstall} install
 */
function refuse(install) {
  if (!install.existingAddon?.userDisabled) {
    noticeRefused();
  }
}

const installListener = {
  /**
   * A download holds its manifest from here, before Firefox's install prompt,
   * so a refused add-on is refused before the user is asked to add it.
   *
   * @param {AddonInstall} install
   * @returns {boolean}
   */
  onDownloadEnded(install) {
    if (!refuses(install)) {
      return true;
    }
    refuse(install);
    install.cancel();
    return false;
  },

  /**
   * An install from a file has no download, so this is where it is refused.
   * Returning false cancels the install (`AddonInstall.startInstall`).
   *
   * @param {AddonInstall} install
   * @returns {boolean}
   */
  onInstallStarted(install) {
    if (!refuses(install)) {
      return true;
    }
    refuse(install);
    return false;
  },

  onInstallEnded(install, addon) {
    if (addon?.type === "extension") {
      warn(addon, { open: true });
    }
  },
};

let started = false;

export const SvalExtensionCompat = {
  /** Starts deciding installs, and warns of what is unanswered. Idempotent. */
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
