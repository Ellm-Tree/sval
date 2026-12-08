/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The colours an extension's theme gives a window: a theme add-on's, or
 * those an extension sets through `theme.update`.
 *
 * Sval draws its window itself, so a theme reaches it as colours for Sval's
 * own roles (`SvalColor.extensionLook`, `SvalPanel.windowLookOf`), laid over
 * the Workspace's look for as long as the theme is on. The theme is never
 * written into a Workspace: once it goes, as when its extension is removed,
 * the Workspace's own colours show again. It is this device's alone.
 * Firefox's `LightweightThemeConsumer` hands each window's theme here
 * ({@link SvalExtensionTheme.take}) and styles the window as for no theme.
 *
 * Only colours are taken. A theme's pictures, its `color_scheme` and
 * `content_color_scheme`, and the keys for surfaces Sval does not draw
 * (sidebars, separators, the new tab page, the inactive frame) are left
 * out: Settings' Theme alone picks light or dark, for Sval and for
 * websites.
 */

/** The default theme's id (`LightweightThemeConsumer`'s `DEFAULT_THEME_ID`). */
export const DEFAULT_THEME_ID = "default-theme@mozilla.org";

/**
 * Each manifest key Sval draws, by the name `LightweightThemeManager`
 * stores its colour under (`loadColors`).
 */
const KEYS = Object.freeze({
  frame: "accentcolor",
  tab_background_text: "textcolor",
  toolbar: "toolbarColor",
  toolbar_text: "toolbar_text",
  icons: "icon_color",
  icons_attention: "icon_attention_color",
  toolbar_field: "toolbar_field",
  toolbar_field_text: "toolbar_field_text",
  toolbar_field_border: "toolbar_field_border",
  toolbar_field_text_focus: "toolbar_field_text_focus",
  toolbar_field_border_focus: "toolbar_field_border_focus",
  toolbar_field_highlight: "toolbar_field_highlight",
  toolbar_field_highlight_text: "toolbar_field_highlight_text",
  tab_selected: "tab_selected",
  tab_text: "tab_text",
  tab_line: "tab_line",
  button_background_hover: "button_background_hover",
  button_background_active: "button_background_active",
  popup: "popup",
  popup_text: "popup_text",
  popup_border: "popup_border",
  popup_highlight: "popup_highlight",
  popup_highlight_text: "popup_highlight_text",
});

/**
 * The keys whose colour keeps its alpha: washes and an edge, drawn over
 * what is under them. Every other colour is drawn whole, as Firefox draws a
 * frame, so the text on a surface, and the surface under a text, can be
 * measured.
 */
const TRANSLUCENT = new Set([
  "button_background_hover",
  "button_background_active",
  "popup_border",
]);

/** Each window's theme as `LightweightThemeConsumer` last handed it over. */
const themes = new WeakMap();

/**
 * Each theme's colours in each appearance, by its data, so a window drawn
 * again gets the same answer for the same theme.
 */
const read = new WeakMap();

/**
 * `css` as gamma sRGB and its alpha, or null for a colour CSS cannot read.
 *
 * @param {Window} win
 * @param {string} css
 * @returns {{rgb: number[], alpha: number}|null}
 */
function parse(win, css) {
  const rgba = win.InspectorUtils.colorToRGBA(css);
  if (!rgba) {
    return null;
  }
  return { rgb: [rgba.r / 255, rgba.g / 255, rgba.b / 255], alpha: rgba.a };
}

export const SvalExtensionTheme = {
  /**
   * Keeps `themeData` as `win`'s theme, and answers what
   * `LightweightThemeConsumer` styles the window with: the default theme's
   * data as it came, and for any other theme no theme at all, so Firefox
   * writes none of its colours, pictures or light-or-dark choice into the
   * window.
   *
   * @param {Window} win A browser window.
   * @param {object} themeData `LightweightThemeManager`'s theme data.
   * @returns {object} The theme data to style `win` with.
   */
  take(win, themeData) {
    const id = themeData?.theme?.id;
    if (!id || id === DEFAULT_THEME_ID) {
      themes.delete(win);
      return themeData;
    }
    themes.set(win, themeData);
    return { theme: null };
  },

  /**
   * The colours `win`'s theme gives it in the appearance `scheme`: a theme
   * add-on's `dark_theme` in dark, where it has one.
   *
   * @param {Window} win
   * @param {"dark"|"light"} scheme
   * @returns {{id: string, name: string, key: string,
   *   colors: {[key: string]: {rgb: number[], alpha: number}}}|null} By
   *   manifest key, with the extension's id and name and a string that
   *   tells one set of colours from another; null for a window with no
   *   theme, or with one that sets none of the colours Sval draws.
   */
  colorsOf(win, scheme) {
    const data = themes.get(win);
    const theme = (scheme === "dark" && data?.darkTheme) || data?.theme;
    if (!theme) {
      return null;
    }
    if (!read.has(theme)) {
      read.set(theme, this._read(win, theme));
    }
    return read.get(theme);
  },

  /**
   * @param {Window} win
   * @param {object} theme One of a theme's variants.
   * @returns {object|null} {@link colorsOf}'s answer for it.
   */
  _read(win, theme) {
    const colors = {};
    for (const [key, name] of Object.entries(KEYS)) {
      const color = typeof theme[name] === "string" && parse(win, theme[name]);
      if (color) {
        colors[key] = TRANSLUCENT.has(key) ? color : { ...color, alpha: 1 };
      }
    }
    if (!Object.keys(colors).length) {
      return null;
    }
    return {
      id: theme.id,
      name: WebExtensionPolicy.getByID(theme.id)?.name ?? theme.id,
      colors,
      key: JSON.stringify(colors),
    };
  },
};
