/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Start menu's private browsing shortcut on Windows, which
 * `StartupOSIntegration.ensurePrivateBrowsingShortcutExists` makes once per
 * profile and names from `private-browsing-shortcut-text-2`.
 *
 * Sval 0.1.0-rc.14 and earlier lacked the brand term that name uses, so the
 * shortcuts those versions made show the term itself.
 */

const CREATED_PREF = "browser.privacySegmentation.createdShortcut";

/** The file name an undefined `-brand-shortcut-name` left. */
export const MISNAMED = "{-brand-shortcut-name} Private Browsing.lnk";

export const SvalPrivateShortcut = {
  /**
   * Deletes the misnamed shortcut and has the profile make it again, which
   * records the new file in the log the uninstaller reads, as a rename would
   * not.
   *
   * @param {string} [programs] The Start menu's folder for this user.
   */
  async removeMisnamed(
    programs = Services.dirsvc.get("Progs", Ci.nsIFile).path
  ) {
    const path = PathUtils.join(programs, MISNAMED);
    if (await IOUtils.exists(path)) {
      await IOUtils.remove(path);
      Services.prefs.clearUserPref(CREATED_PREF);
    }
  },
};
