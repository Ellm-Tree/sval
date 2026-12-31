/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Whether a window can show what is behind it, and what stops it: Settings'
 * switch on this device, the system's own setting, or a system with no
 * material to show through. A Workspace's transparency is synced and each
 * device draws it as it can, so nothing here is written into the Workspace.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { seeThroughMaterial } from "moz-src:///browser/components/sval/SvalColor.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/settings.ftl");

/** Whether this device draws each Workspace's transparency. */
export const TRANSPARENCY_PREF = "browser.sval.appearance.transparency";

/**
 * The system setting that turns transparency off, as each system names it:
 * a message in `settings.ftl`.
 */
const SYSTEM_REASONS = {
  macosx: "settings-transparency-system-macos",
  win: "settings-transparency-system-windows",
  linux: "settings-transparency-system-linux",
};

/**
 * Why a system has no material for a window to show through: a message in
 * `settings.ftl`.
 */
const UNSUPPORTED_REASONS = {
  win: "settings-transparency-unsupported-windows",
  linux: "settings-transparency-unsupported-linux",
};

/**
 * @param {Window} win
 * @returns {"hud"|"acrylic"|"blur"|null} The material `win` shows what is
 *   behind it through (`SvalColor.seeThroughMaterial`), or null for a window
 *   that draws its colour solid.
 */
export function windowMaterial(win) {
  if (!Services.prefs.getBoolPref(TRANSPARENCY_PREF, true)) {
    return null;
  }
  return seeThroughMaterial(
    AppConstants.platform,
    query => win.matchMedia(query).matches
  );
}

/**
 * What keeps `win` solid, for the person to read. The system comes before
 * Settings' switch, which changes nothing while the system says no.
 *
 * @param {Window} win
 * @returns {{text: string, inSettings: boolean}|null} The sentence, and
 *   whether Sval's Settings holds the switch to change; null for a window
 *   that can be see-through.
 */
export function whySolid(win) {
  const { platform } = AppConstants;
  const matches = query => win.matchMedia(query).matches;
  if (matches("(prefers-reduced-transparency: reduce)")) {
    return { text: text(SYSTEM_REASONS[platform]), inSettings: false };
  }
  if (!seeThroughMaterial(platform, matches)) {
    return { text: text(UNSUPPORTED_REASONS[platform]), inSettings: false };
  }
  if (!Services.prefs.getBoolPref(TRANSPARENCY_PREF, true)) {
    return {
      text: text("settings-transparency-off"),
      inSettings: true,
    };
  }
  return null;
}
