/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The colours the desktop's theme gives Sval's windows: Omarchy's, read
 * from the palette every Omarchy theme switch writes, `colors.toml` in
 * `~/.local/state/omarchy/current/theme`. Omarchy's own commands
 * (`omarchy-theme-color`) read that file at that path under `$HOME`, and
 * do not look at `$XDG_STATE_HOME`, so neither does Sval.
 *
 * A Workspace's window starts from the theme's background and runs to the
 * Workspace's own colour (`SvalColor.windowTints`), so the window sits in
 * the desktop's colours and still says which Workspace it shows. A window
 * with no colour of its own is the theme's background alone. A Workspace
 * whose colour runs to a second one of its own keeps its gradient, and one
 * the user set apart from the theme on this device keeps its own colour, or
 * Sval's own window with none (`SvalLocalSettings.desktopStart`). Nothing of the theme is written into
 * a Workspace's synced colour: the theme is this device's alone.
 *
 * Sval only reads the file. On Linux, Gecko watches Omarchy's
 * `current/theme.name`, which every switch writes once the new palette is
 * in place, and notifies `sval-desktop-colors-changed` (`nsLookAndFeel`);
 * the file is read again then.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

/** Whether Sval's windows take the desktop theme's colours. */
export const DESKTOP_THEME_PREF = "browser.sval.appearance.desktopTheme";

/** Notified when the desktop theme's colours, as Sval uses them, change. */
export const DESKTOP_THEME_TOPIC = "sval-desktop-theme-changed";

/** What Gecko notifies when Omarchy has switched its theme. */
const CHANGED_TOPIC = "sval-desktop-colors-changed";

/**
 * The palette's colours Sval draws with: `background` for the window, the
 * rest for where the window has no colour of its own.
 */
const KEYS = ["background", "foreground", "accent"];

/**
 * A `colors.toml` as the colours Sval draws with, or null when it has no
 * background. Each line Omarchy writes is `key = "value"`; a value that is
 * not a six-digit hex colour is left out.
 *
 * @param {string} text
 * @returns {{mode: "dark"|"light"|null, background: number[],
 *   foreground: number[]|null, accent: number[]|null}|null}
 */
export function parseColors(text) {
  const values = new Map();
  for (const line of text.split("\n")) {
    const match = /^\s*([a-z_]+)\s*=\s*"([^"]*)"\s*(#.*)?$/.exec(line);
    if (match) {
      values.set(match[1], match[2]);
    }
  }
  const rgbOf = key => {
    const hex = /^#([0-9a-fA-F]{6})$/.exec(values.get(key) ?? "")?.[1];
    return hex
      ? [0, 2, 4].map(i => parseInt(hex.slice(i, i + 2), 16) / 255)
      : null;
  };
  const colors = Object.fromEntries(KEYS.map(key => [key, rgbOf(key)]));
  if (!colors.background) {
    return null;
  }
  const mode = values.get("mode");
  return {
    mode: mode === "dark" || mode === "light" ? mode : null,
    ...colors,
  };
}

/**
 * The colour a Workspace's window is drawn in on this device: its own
 * colour, or with the desktop's theme on, `{rgb, to}` from the theme's
 * background to its own colour (`SvalColor.windowTints`), at the angle
 * `start` keeps, or `{rgb}` for a Workspace with no colour.
 *
 * @param {string|object|null} color The Workspace's colour, filtered
 *   (`SvalColor.colorOf`).
 * @param {{own: true}|{a: number}|null} start The Workspace's desktop
 *   start on this device (`SvalLocalSettings.desktopStart`).
 * @param {?{background: number[]}} theme {@link SvalDesktopTheme.colors}.
 * @returns {string|object|null}
 */
export function windowColor(color, start, theme) {
  if (!theme || color?.to || start?.own) {
    return color;
  }
  if (!color) {
    return { rgb: theme.background };
  }
  return start?.a === undefined
    ? { rgb: theme.background, to: color }
    : { rgb: theme.background, to: color, a: start.a };
}

let current = null;
let laid = null;
let available = false;
let read = null;
let started = false;
let filePath = null;

/**
 * @returns {string} Where Omarchy writes the current theme's palette.
 */
function pathOfColors() {
  return (
    filePath ??
    PathUtils.join(
      Services.dirsvc.get("Home", Ci.nsIFile).path,
      ".local",
      "state",
      "omarchy",
      "current",
      "theme",
      "colors.toml"
    )
  );
}

/**
 * Reads the palette again, and tells every window when what Sval draws
 * from it has changed.
 *
 * @returns {Promise<void>}
 */
function reread() {
  const reading = (async () => {
    let palette = null;
    try {
      palette = parseColors(await IOUtils.readUTF8(pathOfColors()));
    } catch (e) {
      if (e.name !== "NotFoundError") {
        SvalLog.warn(
          `the desktop theme's colours could not be read: ${SvalLog.errorName(e)}`
        );
      }
    }
    if (read !== reading) {
      return;
    }
    available = !!palette;
    const colors = Services.prefs.getBoolPref(DESKTOP_THEME_PREF, true)
      ? palette
      : null;
    if (JSON.stringify(colors) !== JSON.stringify(current)) {
      current = colors;
      laid = null;
      Services.obs.notifyObservers(null, DESKTOP_THEME_TOPIC);
    }
  })();
  read = reading;
  return reading;
}

export const SvalDesktopTheme = {
  /**
   * The desktop theme's colours, or null with none, or with Settings'
   * switch off.
   *
   * @type {?{mode: "dark"|"light"|null, background: number[],
   *   foreground: number[]|null, accent: number[]|null}}
   */
  get colors() {
    return current;
  },

  /**
   * Whether the desktop has a theme Sval can take its colours from, with
   * Settings' switch on or off: what Settings shows the switch for.
   *
   * @type {boolean}
   */
  get available() {
    return available;
  },

  /**
   * The theme's text and accent for a window drawn in its background alone,
   * keyed as an extension's theme names its colours
   * (`SvalColor.extensionLook`), which uses each only where it reads; null
   * for any other window's colour. The same object while the theme stands,
   * so a window's looks laid with it are kept.
   *
   * @param {string|object|null} color The colour a window is drawn in.
   * @returns {?object}
   */
  lookColors(color) {
    const css = rgb => rgb?.map(v => Math.round(v * 255)).join(",");
    if (
      !current ||
      !color?.rgb ||
      color.to ||
      css(color.rgb) !== css(current.background)
    ) {
      return null;
    }
    if (!laid) {
      const entry = rgb => rgb && { rgb, alpha: 1 };
      laid = Object.fromEntries(
        Object.entries({
          tab_background_text: entry(current.foreground),
          toolbar_field_border_focus: entry(current.accent),
          tab_line: entry(current.accent),
        }).filter(([, value]) => value)
      );
    }
    return laid;
  },

  /**
   * {@link windowColor} with the desktop theme's colours as they stand.
   *
   * @param {string|object|null} color
   * @param {{own: true}|{a: number}|null} start
   * @returns {string|object|null}
   */
  windowColor(color, start) {
    return windowColor(color, start, current);
  },

  /**
   * Reads the palette, and again on each theme switch and each change of
   * Settings' switch. Called once, before the first window opens
   * (`SvalStartup`).
   */
  start() {
    if (started) {
      return;
    }
    started = true;
    Services.obs.addObserver(() => reread(), CHANGED_TOPIC);
    Services.prefs.addObserver(DESKTOP_THEME_PREF, () => reread());
    reread();
  },

  /** The read in flight, or the last one, for a test to wait on. */
  get readForTests() {
    return read;
  },

  /**
   * Reads the palette from `path`, or from Omarchy's own with null, for a
   * test.
   *
   * @param {?string} path
   * @returns {Promise<void>}
   */
  setFileForTests(path) {
    filePath = path;
    return reread();
  },
};
