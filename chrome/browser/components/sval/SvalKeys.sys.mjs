/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The ids of Sval's `<key>` elements and the menu items that name them, and
 * how a key reads: in a menu or a tooltip, as keycaps, and to assistive
 * technology. `SvalShortcuts` puts the keys in a window and runs them.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { ShortcutUtils } from "resource://gre/modules/ShortcutUtils.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/common.ftl");
// The site menu's file holds the names of the commands it lists.
const siteText = textFrom("sval/site.ftl");

/** Firefox's sidebar toggle, which shows and hides Sval's panel. */
export const PANEL_TOGGLE_KEY = "toggleSidebarKb";

/** Firefox's key for Open Location, which opens the Launcher (`SvalLauncher`). */
export const LAUNCHER_KEY = "focusURLBar";

/**
 * Whether a sideways scroll over the panel moves the window to the next or
 * previous workspace (`SvalPanelSwitcher`). Settings' Keyboard
 * shortcuts pane holds its switch.
 */
export const SWIPE_WORKSPACES_PREF = "browser.sval.panel.swipeWorkspaces";

/** The Workspaces menu's item for the panel toggle (`SvalMenuBar`). */
export const PANEL_MENU_ITEM_ID = "sval-menu-workspaces-panel";

/**
 * New workspace's `<key>`, which has no key until the user gives it one, as
 * the element picker's modes' keys have none ({@link MODE_KEYS}).
 */
export const NEW_WORKSPACE_KEY = "sval-key-new-workspace";

/**
 * The keys of the next and the previous Workspace in the switcher's order.
 * macOS has Arc's keys for its Spaces, which `workspace-arrow-keys.patch`
 * takes from the tabs: Option+Command+Up and Down switch those. GNOME
 * switches its own workspaces on Control+Alt+Left and Right, so Linux has
 * Page Up and Page Down.
 */
export const STEP_WORKSPACE_KEYS = [
  {
    id: "sval-key-previous-workspace",
    step: -1,
    keycode: AppConstants.platform === "linux" ? "VK_PAGE_UP" : "VK_LEFT",
    modifiers: "accel,alt",
  },
  {
    id: "sval-key-next-workspace",
    step: 1,
    keycode: AppConstants.platform === "linux" ? "VK_PAGE_DOWN" : "VK_RIGHT",
    modifiers: "accel,alt",
  },
];

/** Copy Clean Address's `<key>`, Accel+Shift+C, the key Arc gives Copy URL. */
export const COPY_CLEAN_ADDRESS_KEY = "sval-key-copy-clean-address";

/** Firefox's key for undo close tab, and the command it runs. */
export const REOPEN_TAB_KEY = "key_restoreLastClosedTabOrWindowOrSession";
export const REOPEN_TAB_COMMAND =
  "History:RestoreLastClosedTabOrWindowOrSession";

/** The Tab menu's item for Copy Address (`SvalMenuBar`). */
export const COPY_ADDRESS_MENU_ITEM_ID = "sval-menu-copy-address";

/** The Tab menu's item for Copy Clean Address (`SvalMenuBar`). */
export const COPY_CLEAN_ADDRESS_MENU_ITEM_ID = "sval-menu-copy-clean-address";

/**
 * New Peek's `<key>`, Accel+Alt+N, the key Arc gives its Little Arc window.
 * On Windows, where a keyboard layout types a character with Ctrl+Alt+N,
 * Gecko reads the keys as AltGr (`NativeKey::InitWithKeyOrChar`), so the
 * character is typed and the command does not run.
 */
export const NEW_PEEK_KEY = "sval-key-new-peek";

/** The File menu's item for New Peek, after New Private Window. */
export const NEW_PEEK_MENU_ITEM_ID = "sval-menu-new-peek";

/**
 * Zero-G's `<key>`, Control+Shift+G on every platform: one key that enters
 * and leaves it. Control+Alt with a letter is AltGr on Windows, where some
 * keyboard layouts type a character with it.
 */
export const ZERO_G_KEY = "sval-key-zero-g";

/** The View menu's item for Zero-G, after full screen's. */
export const ZERO_G_MENU_ITEM_ID = "sval-menu-zero-g";

/**
 * Firefox's Open File `<key>`, which a Peek gives to its open button and a
 * Quick Peek to Open as tab.
 */
export const OPEN_FILE_KEY = "openFileKb";

/**
 * Whether a `command` event is Open File's, sent by its key. Gecko sends a
 * `<key>`'s command on to the `<command>` it names, as a new event whose
 * `sourceEvent` is the one sent to the key (`nsXULElement::
 * DispatchXULCommand`). A menu item's command has the item there instead.
 * Gecko runs the key once the page has had the keypress and left it alone
 * (`GlobalKeyListener::HandleEventOnCaptureInSystemEventGroup`).
 *
 * @param {Event} event A `command` event.
 * @returns {boolean}
 */
export function isOpenFileKeyCommand(event) {
  return (
    event.target?.id === "Browser:OpenFile" &&
    event.sourceEvent?.target?.id === OPEN_FILE_KEY
  );
}

/**
 * Names Open File's key on the button that takes it in a Peek or a Quick
 * Peek, as {@link describeKey} does, and in a key cap at the button's end.
 * A key the user cleared names nothing.
 *
 * @param {Element} button An HTML button.
 * @param {string} label What the button does.
 */
export function describeOpenKey(button, label) {
  describeKey(button, OPEN_FILE_KEY, label);
  const doc = button.ownerDocument;
  button.querySelector(":scope > .sval-open-key")?.remove();
  const key = doc.getElementById(OPEN_FILE_KEY);
  if (!(key?.getAttribute("key") || key?.getAttribute("keycode"))) {
    return;
  }
  const cap = keyCapElement(doc, ShortcutUtils.prettifyShortcut(key));
  cap.classList.add("sval-open-key");
  cap.setAttribute("aria-hidden", "true");
  button.append(cap);
}

/**
 * A key cap holding `combination`, which `sval-keycap.css` draws. Every cap in the
 * browser's windows is made here; Home, Settings and the first run make
 * theirs in their own pages with the same element and class.
 *
 * @param {Document} doc
 * @param {string} combination As {@link keycap} or
 *   `ShortcutUtils.prettifyShortcut` writes it.
 * @returns {HTMLElement} A `<kbd>`.
 */
export function keyCapElement(doc, combination) {
  const cap = doc.createElementNS("http://www.w3.org/1999/xhtml", "kbd");
  cap.className = "sval-keycap";
  cap.textContent = combination;
  return cap;
}

const XUL_NS = "http://www.mozilla.org/keymaster/gatekeeper/there.is.only.xul";

/**
 * The widget keys a menu item also runs, as `<key>` attributes. The ids are
 * what the menu items' `key` attributes name.
 */
export const MENU_KEYS = {
  rename: { id: "sval-key-rename", keycode: "VK_F2" },
  delete: { id: "sval-key-delete", keycode: "VK_DELETE" },
  moveUp: { id: "sval-key-move-up", keycode: "VK_UP", modifiers: "alt" },
  moveDown: { id: "sval-key-move-down", keycode: "VK_DOWN", modifiers: "alt" },
  moveLeft: {
    id: "sval-key-move-left",
    keycode: "VK_LEFT",
    modifiers: "control,shift",
  },
  moveRight: {
    id: "sval-key-move-right",
    keycode: "VK_RIGHT",
    modifiers: "control,shift",
  },
  movePaneLeft: {
    id: "sval-key-move-pane-left",
    keycode: "VK_LEFT",
    modifiers: "alt",
  },
  movePaneRight: {
    id: "sval-key-move-pane-right",
    keycode: "VK_RIGHT",
    modifiers: "alt",
  },
  // Removes the home page's selected search result (`SvalHomeSearchParent`),
  // as it removes the address bar's (`UrlbarController#dismissSelectedResult`).
  dismiss: { id: "sval-key-dismiss", keycode: "VK_DELETE", modifiers: "shift" },
};

/** The element picker's modes' `<key>` ids, by mode. */
export const MODE_KEYS = {
  remove: "sval-key-element-picker",
  snip: "sval-key-snip",
};

/**
 * The site style editor's `<key>` (`SvalSiteStylePanel`), which has no key
 * until the user gives it one, as the element picker's modes' keys have none.
 */
export const STYLE_KEY = "sval-key-site-style";

/**
 * Markup's `<key>` (`SvalMarkupUI`), which enters or leaves the mode on the
 * selected tab and has no key until the user gives it one (markup spec §2).
 */
export const MARKUP_KEY = "sval-key-markup";

/**
 * @returns {string} The site style editor's name, which the site menu, the
 *   shortcuts pane and the editor itself use.
 */
export function styleName() {
  return siteText("site-controls-colorshift-name");
}

/**
 * The element picker's modes' names, by mode, which their buttons, the site
 * menu and the shortcuts pane all use.
 */
export const MODE_NAMES = {
  get remove() {
    return siteText("site-controls-remove-name");
  },
  get snip() {
    return siteText("site-controls-snip-name");
  },
};

/**
 * The Tab menu's item for each of the element picker's modes: the mode's
 * name and "…", since the mode waits for a choice in the page.
 */
export const MODE_MENU_LABELS = {
  get remove() {
    return text("keys-mode-menu-remove");
  },
  get snip() {
    return text("keys-mode-menu-snip");
  },
};

/**
 * The messages that name the keys `ShortcutUtils` has no string for
 * (`keys.properties`).
 */
const KEY_NAMES = {
  VK_SPACE: "keys-name-space",
  VK_CONTEXT_MENU: "keys-name-menu",
};

/**
 * @param {string} keycode A `<key>`'s `keycode`.
 * @param {string} key A `<key>`'s `key`.
 * @returns {string} The key's name.
 */
function keyName(keycode, key) {
  return keycode in KEY_NAMES
    ? text(KEY_NAMES[keycode])
    : ShortcutUtils.getKeyString(keycode, key);
}

/** The DOM `key` value of each keycode Sval's keys use, for ARIA. */
const ARIA_KEYS = {
  VK_UP: "ArrowUp",
  VK_DOWN: "ArrowDown",
  VK_LEFT: "ArrowLeft",
  VK_RIGHT: "ArrowRight",
  VK_DELETE: "Delete",
  VK_BACK: "Backspace",
  VK_RETURN: "Enter",
  VK_ESCAPE: "Escape",
  VK_TAB: "Tab",
  VK_SPACE: "Space",
  VK_HOME: "Home",
  VK_END: "End",
  VK_CONTEXT_MENU: "ContextMenu",
};

/**
 * A key as `ShortcutUtils` draws it on this platform: "⌥Up Arrow" on macOS,
 * "Alt+Up Arrow" elsewhere.
 *
 * @param {object} key A `<key>`'s attributes.
 * @param {string} [key.modifiers]
 * @param {string} [key.keycode]
 * @param {string} [key.key]
 * @returns {string}
 */
export function shortcutText({ modifiers, keycode, key }) {
  return (
    ShortcutUtils.getModifierString(modifiers ?? "") + keyName(keycode, key)
  );
}

/**
 * A key as {@link shortcutText} spells it, one key cap per key pressed:
 * ["⌘", "L"] on macOS, ["Ctrl", "L"] elsewhere.
 *
 * @param {object} key A `<key>`'s attributes.
 * @param {string} [key.modifiers]
 * @param {string} [key.keycode]
 * @param {string} [key.key]
 * @returns {string[]}
 */
export function shortcutCaps({ modifiers, keycode, key }) {
  const held = ShortcutUtils.getModifierString(modifiers ?? "");
  // macOS spells each modifier as one glyph and joins none; the others
  // join their words with "+".
  const caps =
    AppConstants.platform === "macosx"
      ? [...held]
      : held.split("+").filter(Boolean);
  caps.push(keyName(keycode, key));
  return caps;
}

/**
 * A click with modifiers as this platform spells one: "⌥-click" on macOS,
 * "Alt+click" elsewhere, the modifiers in `ShortcutUtils`' order.
 *
 * @param {string} modifiers As a `<key>`'s `modifiers`.
 * @returns {string}
 */
export function clickText(modifiers) {
  return text("keys-click", {
    held: ShortcutUtils.getModifierString(modifiers),
  });
}

/**
 * What brackets a key's name in a line of Settings' words: an invisible
 * separator, which a row draws its key caps from and a screen reader does
 * not say.
 */
export const KEY_CAP_MARK = "\u2063";

/**
 * What stands between two key caps of one shortcut: nothing on macOS, whose
 * modifiers are glyphs, and the "+" the other platforms join their words
 * with.
 */
export const CAPS_JOINER = AppConstants.platform === "macosx" ? "" : "+";

/**
 * A shortcut `ShortcutUtils` spelled, one entry per key: each of macOS's
 * modifier glyphs then the key, or the words another platform joins with
 * "+".
 *
 * @param {string} shortcut As {@link shortcutText} answers.
 * @returns {string[]}
 */
export function capsOf(shortcut) {
  if (AppConstants.platform === "macosx") {
    const held = shortcut.match(/^[⌃⌥⇧⌘]*/u)[0];
    const rest = shortcut.slice(held.length);
    return [...held, ...(rest ? [rest] : [])];
  }
  return shortcut.split(/\+(?=.)/).filter(Boolean);
}

/**
 * Keys as words a Settings row draws as key caps, one cap per key.
 *
 * @param {string[]} caps As {@link shortcutCaps} or {@link capsOf} answers.
 * @returns {string}
 */
export function markedCaps(caps) {
  return caps
    .map(cap => `${KEY_CAP_MARK}${cap}${KEY_CAP_MARK}`)
    .join(CAPS_JOINER);
}

/**
 * {@link clickText} with its modifiers as key caps.
 *
 * @param {string} modifiers As a `<key>`'s `modifiers`.
 * @returns {string}
 */
export function clickCaps(modifiers) {
  const held = ShortcutUtils.getModifierString(modifiers);
  const caps =
    AppConstants.platform === "macosx"
      ? [...held]
      : held.split("+").filter(Boolean);
  // Off macOS the modifiers end in the "+" that joins them to the click.
  return text("keys-click", { held: markedCaps(caps) + CAPS_JOINER });
}

/** The key glyphs the design draws on macOS, which spells the rest. */
const MAC_KEYS = Object.freeze({
  VK_RETURN: "↵",
  VK_BACK: "⌫",
  VK_DELETE: "⌦",
});

/**
 * A key cap's text: macOS's glyphs ("⌘⇧↵"), or the words joined with "+"
 * ("Ctrl+Shift+Enter"), as `ShortcutUtils` spells a key.
 *
 * @param {string} keycode A `VK_` code.
 * @param {string} [modifiers] As a `<key>`'s `modifiers`.
 * @returns {string}
 */
export function keycap(keycode, modifiers = "") {
  const glyph = AppConstants.platform === "macosx" && MAC_KEYS[keycode];
  return (
    ShortcutUtils.getModifierString(modifiers) +
    (glyph || ShortcutUtils.getKeyString(keycode))
  );
}

/**
 * A key in `aria-keyshortcuts`' syntax: modifiers and the DOM key value,
 * joined by "+" ("Alt+ArrowUp", "Control+Z").
 *
 * @param {object} key A `<key>`'s attributes.
 * @param {string} [key.modifiers]
 * @param {string} [key.keycode]
 * @param {string} [key.key]
 * @returns {string}
 */
export function ariaShortcut({ modifiers, keycode, key }) {
  const accel = AppConstants.platform === "macosx" ? "Meta" : "Control";
  const names = {
    accel,
    control: "Control",
    ctrl: "Control",
    alt: "Alt",
    shift: "Shift",
    meta: "Meta",
  };
  const parts = (modifiers ?? "")
    .split(/[\s,]+/)
    .filter(Boolean)
    .map(m => names[m]);
  const order = ["Control", "Alt", "Shift", "Meta"];
  parts.sort((a, b) => order.indexOf(a) - order.indexOf(b));
  parts.push(
    key
      ? key.toUpperCase()
      : (ARIA_KEYS[keycode] ?? keycode.replace(/^VK_/, ""))
  );
  return parts.join("+");
}

/**
 * The attributes a `<key>` element carries now, which `CustomKeys` changes
 * when the user remaps it.
 *
 * @param {Element} el
 * @returns {object} `{ modifiers, keycode, key }`.
 */
export function keyOf(el) {
  return {
    modifiers: el.getAttribute("modifiers") ?? "",
    keycode: el.getAttribute("keycode") ?? "",
    key: el.getAttribute("key") ?? "",
  };
}

/**
 * Names the panel toggle's key on `button`, as it is now: the user may
 * have remapped it in settings since the window opened.
 *
 * @param {Element} button The header's panel toggle.
 */
export function describePanelToggle(button) {
  describeKey(button, PANEL_TOGGLE_KEY, text("keys-panel-toggle"));
}

/**
 * Names a `<key>` on the button that runs its command, by the key assigned
 * to it: after `label` in the tooltip, and in `aria-keyshortcuts`. A key with
 * nothing assigned leaves the label alone. A XUL button's tooltip is its
 * `tooltiptext`, an HTML one's its `title`.
 *
 * @param {Element} button
 * @param {string} keyId
 * @param {string} label
 * @param {Document} [keys] The document holding the `<key>`: a sidebar's
 *   button runs a key of its browser window's.
 */
export function describeKey(button, keyId, label, keys = button.ownerDocument) {
  const tooltip = button.namespaceURI === XUL_NS ? "tooltiptext" : "title";
  const key = keys.getElementById(keyId);
  const assigned =
    key && (key.hasAttribute("key") || key.hasAttribute("keycode"));
  if (!assigned) {
    button.setAttribute(tooltip, label);
    button.removeAttribute("aria-keyshortcuts");
    return;
  }
  button.setAttribute(
    tooltip,
    text("keys-tooltip-with-shortcut", {
      label,
      shortcut: ShortcutUtils.prettifyShortcut(key),
    })
  );
  button.setAttribute("aria-keyshortcuts", ariaShortcut(keyOf(key)));
}

/**
 * {@link describeKey}, and again each time the pointer or the
 * focus reaches the button: Settings › Keyboard can remap the key while
 * the window is open, and tells no one (`CustomKeys.changeKey`).
 *
 * @param {Element} button
 * @param {string} keyId
 * @param {string|(() => string)} label The label, or what reads it for a
 *   button that stays as Sval's language changes.
 * @param {Document} [keys] As {@link describeKey} takes it.
 */
export function keepKeyDescribed(
  button,
  keyId,
  label,
  keys = button.ownerDocument
) {
  const describe = () =>
    describeKey(
      button,
      keyId,
      typeof label === "function" ? label() : label,
      keys
    );
  describe();
  for (const type of ["mouseover", "focus"]) {
    button.addEventListener(type, describe);
  }
}
