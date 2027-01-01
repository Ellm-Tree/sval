/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's toolbar: the window's controls in pills, one pill per set, drawn
 * by `sval-toolbar.css`. The toolbar stands in one of two places, as
 * Settings › Appearance › Workspace panel › Address bar placement
 * chooses: a row above the page, or the Workspace panel's top with the
 * records in its footer
 * (`docs/superpowers/specs/2026-11-22-panel-toolbar-widths-design.md`). A
 * Peek and a page's popup have no panel and always draw the row.
 *
 * Every control is a node of Sval's own toolbar. The ones Firefox's code
 * drives keep Firefox's ids, so that code finds and updates them: Back,
 * Forward, Reload, Home, the address field, Downloads, Reader View, Split,
 * Translate, the extensions button and the prompts' anchor box. Firefox's
 * markup holds the first six and the anchor box in `#sval-toolbar-parts`
 * (`sval-toolbar-markup.patch`, `remove-firefox-site-panels.patch`), and
 * the toolbar takes them from there as it is built.
 *
 * Extension buttons are `CustomizableUI`'s, which builds them in `#nav-bar`
 * with the extensions button. `#nav-bar` holds nothing else and stands in
 * the Tools set, so an extension's pinned button shows beside the
 * extensions button wherever the toolbar is, and `#nav-bar`'s own
 * `OverflowableToolbar` sends pinned buttons to the extensions panel when
 * the set is too narrow for them.
 *
 * The toolbar fits its width itself. In the row, the address shrinks to
 * its narrowest first, then pinned extension buttons leave, then the
 * controls in {@link ROW_LEAVE}'s order. In the panel, `SvalToolbarLayout`
 * gives each set a width and each set gives up controls in its own order
 * ({@link SET_LEAVE}). A control that leaves moves into the » panel, where
 * it keeps its node, commands and popups; the site controls are reached
 * from the site menu instead, and hide.
 *
 * A click on the address in the panel floats the Launcher over the page
 * (`SvalLauncher`), because the address bar's own results can't open
 * usefully out of a panel this narrow. While the panel is hidden, three
 * things reach the page: a chip in its top corner while a camera,
 * microphone or screen is in use, a loading line along its top edge, and a
 * site's prompt, which slides the panel in and holds it there until it is
 * answered (`SvalPanelReveal.show`).
 *
 * Zero-G ({@link ZERO_G_PREF}) stands the toolbar in the panel, with the
 * Address set and Site controls out of it, in a glass pill floating over
 * the page's top (`sval-toolbar.css`, Zero-G). Zero-G hides the panel as it
 * starts and puts it back as it was as it ends.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import { CustomizableUI } from "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs";
import { BUTTON_ID as PROTECTION_BUTTON_ID } from "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs";
import {
  COLUMN_MAX_W,
  ROWS_MIN_W,
  SETS,
  fold,
  layout,
  rowsMinWidth,
} from "moz-src:///browser/components/sval/SvalToolbarLayout.sys.mjs";
import { SvalScope } from "moz-src:///browser/components/sval/SvalScope.sys.mjs";
import { FLIP_ID } from "moz-src:///browser/components/sval/SvalSearchFlip.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { HISTORY_SIDEBAR } from "moz-src:///browser/components/sval/SvalSidebar.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  MODE_NAMES,
  describeKey,
  keepKeyDescribed,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import {
  CLEAN_ADDRESS_BUTTON_ID,
  MARKUP_BUTTON_ID,
  cleanAddressName,
  JAVASCRIPT_BUTTON_ID,
  LIVE_ID,
  LOCATION_BUTTON_ID,
  MEDIA_BUTTON_ID,
  REMOVE_BUTTON_ID,
  SITE_MENU_BUTTON_ID,
  SNIP_BUTTON_ID,
  SvalSiteControls,
} from "moz-src:///browser/components/sval/SvalSiteControls.sys.mjs";
import { COLORSHIFT_BUTTON_ID } from "moz-src:///browser/components/sval/SvalSiteStylePanel.sys.mjs";
import {
  NOTICES_BUTTON_ID,
  SvalNoticesButton,
} from "moz-src:///browser/components/sval/SvalNoticesButton.sys.mjs";
import { DOWNLOADS_BUTTON_ID } from "moz-src:///browser/components/sval/SvalDownloadsButton.sys.mjs";
import {
  BUTTON_ID as BATTERY_SAVER_BUTTON_ID,
  SvalBatterySaver,
} from "moz-src:///browser/components/sval/SvalBatterySaver.sys.mjs";
import {
  FAVORITE_BUTTON_ID,
  SvalFavorites,
} from "moz-src:///browser/components/sval/SvalFavorites.sys.mjs";
import {
  APPLIED_TOPIC,
  ENABLED_PREF,
  SvalJavascript,
} from "moz-src:///browser/components/sval/SvalJavascript.sys.mjs";
import {
  mostSpecificRule,
  scopeForURI,
} from "moz-src:///browser/components/sval/SvalSite.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  FLOATING: "moz-src:///browser/components/sval/SvalLauncher.sys.mjs",
  HomePage: "resource:///modules/HomePage.sys.mjs",
  SvalDownloadsPanel:
    "moz-src:///browser/components/sval/SvalDownloadsPanel.sys.mjs",
  SvalHomePage: "moz-src:///browser/components/sval/SvalHomePage.sys.mjs",
  SvalMarkupUI: "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs",
  PanelMultiView:
    "moz-src:///browser/components/customizableui/PanelMultiView.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalHeader: "moz-src:///browser/components/sval/SvalHeader.sys.mjs",
  SvalLauncher: "moz-src:///browser/components/sval/SvalLauncher.sys.mjs",
  SvalLoadLine: "moz-src:///browser/components/sval/SvalLoadLine.sys.mjs",
  SvalPanelReveal: "moz-src:///browser/components/sval/SvalPanelReveal.sys.mjs",
  SvalZeroGRoom: "moz-src:///browser/components/sval/SvalZeroGRoom.sys.mjs",
  copyCleanAddress: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
});

const HTML_NS = "http://www.w3.org/1999/xhtml";

/** The address Home opens, which `HomePage.get` answers from. */
const HOMEPAGE_PREF = "browser.startup.homepage";

/** Whether this device draws the toolbar in the Workspace panel. */
export const IN_PANEL_PREF = "browser.sval.toolbar.inPanel";
/**
 * Zero-G: the toolbar in the Workspace panel but for the Address set and
 * Site controls, which float over the page. It stands over
 * {@link IN_PANEL_PREF} without changing it, so leaving Zero-G gives back
 * the place the toolbar had.
 */
export const ZERO_G_PREF = "browser.sval.toolbar.zeroG";

/** @returns {boolean} Whether Zero-G is on. */
export function zeroG() {
  return Services.prefs.getBoolPref(ZERO_G_PREF, false);
}

/**
 * Turns Zero-G on or off in every window.
 *
 * @param {boolean} on
 */
export function setZeroG(on) {
  Services.prefs.setBoolPref(ZERO_G_PREF, on);
}

/**
 * Where the address bar and toolbar sit, as Settings and first run offer
 * it: across the top of the window, in the Workspace panel, or Zero-G.
 */
export const TOOLBAR_PLACES = Object.freeze(["above", "panel", "zero-g"]);

/** @returns {string} One of {@link TOOLBAR_PLACES}. */
export function toolbarPlace() {
  if (zeroG()) {
    return "zero-g";
  }
  return Services.prefs.getBoolPref(IN_PANEL_PREF, false) ? "panel" : "above";
}

/**
 * Puts the toolbar in a place of {@link TOOLBAR_PLACES} in every window.
 * Zero-G stands over the toolbar's place: picking it leaves that place as it
 * is, and picking a place ends Zero-G.
 *
 * @param {string} where
 */
export function setToolbarPlace(where) {
  if (where !== "zero-g") {
    Services.prefs.setBoolPref(IN_PANEL_PREF, where === "panel");
  }
  setZeroG(where === "zero-g");
}

/**
 * @returns {boolean} Whether the toolbar stands in the Workspace panel, as
 *   it does in Zero-G too.
 */
export function toolbarInPanel() {
  return Services.prefs.getBoolPref(IN_PANEL_PREF, false) || zeroG();
}
/** On the root while the toolbar is in the panel. */
export const IN_PANEL_ATTR = "sval-toolbar-in-panel";

const TOOLBAR_CSS = "chrome://browser/content/sval/sval-toolbar.css";

/** The box of the toolbar's sets, wherever it stands. */
export const TOOLBAR_ID = "sval-toolbar";
/** The row above the page that holds the toolbar there. */
export const HOST_ID = "sval-toolbar-host";
/** Where Firefox's markup leaves the controls its code drives. */
const PARTS_ID = "sval-toolbar-parts";
/** The records' set: in the row, or in the panel's footer. */
export const RECORDS_ID = "sval-toolbar-records";
/** In the row, the one pill from Navigation to the page's buttons. */
const PILL_ID = "sval-header-pill";

// The panel toggle. Firefox's confirmation hints and full-page translations
// panel open on it in place of the app menu button, which Sval does not
// draw; their patches name it by this id.
export const PANEL_BUTTON_ID = "sval-panel-button";
export const PRIVATE_BADGE_ID = "sval-private-badge";
export const HISTORY_BUTTON_ID = "sval-history-button";
// Firefox's own ids, so its split view, Reader View and full-page
// translations drive these.
export const SPLIT_BUTTON_ID = "split-view-button";
export const READER_BUTTON_ID = "reader-mode-button";
export const TRANSLATE_BUTTON_ID = "translations-button";
export const EXTENSIONS_BUTTON_ID = "unified-extensions-button";
export { JAVASCRIPT_BUTTON_ID };

/**
 * `PopupNotifications`' anchor box, which Firefox's markup leaves in the
 * parts: a prompt's anchor shows in it while the tab holds the prompt, so a
 * prompt the site controls do not host has an anchor in the Site set.
 */
export const PROMPT_ANCHORS_ID = "notification-popup-box";

/** The toolbar's », and the list in its panel the sets fold controls into. */
export const OVERFLOW_BUTTON_ID = "sval-overflow-button";
export const OVERFLOW_LIST_ID = "sval-overflow-list";
/** The panel » opens: Firefox's own overflow panel, whose handlers it has. */
const OVERFLOW_PANEL_ID = "widget-overflow";

const CHIP_ID = "sval-live-chip";
const CORNER_ID = "sval-panel-corner";
const CORNER_BUTTON_ID = "sval-panel-corner-button";
/** The window's buttons in Zero-G, where they stand apart from the corner. */
const WINDOW_CORNER_ID = "sval-window-corner";
const PAGE_LINE_ID = "sval-page-load-line";
/** On the root while Zero-G floats the address over the page. */
export const ZERO_G_ATTR = "sval-zero-g";
/** The pill over the page's top that holds Zero-G's sets. */
export const ZERO_G_PILL_ID = "sval-zero-g-pill";
/** The sets Zero-G's pill holds, in its order. */
const ZERO_G_SETS = [SETS.ADDRESS, SETS.SITE];

/**
 * Each set's controls, in order. The Tools set ends with `#nav-bar`, which
 * holds the pinned extension buttons and the extensions button.
 */
export const SET_CONTROLS = Object.freeze({
  [SETS.WINDOW]: [PANEL_BUTTON_ID],
  [SETS.NAV]: [
    "back-button",
    "forward-button",
    "stop-reload-button",
    "home-button",
  ],
  [SETS.BADGE]: [PRIVATE_BADGE_ID],
  [SETS.ADDRESS]: ["urlbar-container"],
  [SETS.SITE]: [
    PROMPT_ANCHORS_ID,
    LIVE_ID,
    LOCATION_BUTTON_ID,
    MEDIA_BUTTON_ID,
    JAVASCRIPT_BUTTON_ID,
    REMOVE_BUTTON_ID,
    SNIP_BUTTON_ID,
    MARKUP_BUTTON_ID,
    COLORSHIFT_BUTTON_ID,
    CLEAN_ADDRESS_BUTTON_ID,
    SITE_MENU_BUTTON_ID,
  ],
  [SETS.PAGE]: [TRANSLATE_BUTTON_ID, READER_BUTTON_ID, FAVORITE_BUTTON_ID],
  [SETS.BATTERY]: [BATTERY_SAVER_BUTTON_ID],
  [SETS.TOOLS]: [SPLIT_BUTTON_ID],
  records: [NOTICES_BUTTON_ID, DOWNLOADS_BUTTON_ID, HISTORY_BUTTON_ID],
});

/**
 * The row's controls that leave it as the window narrows, first to leave
 * first, after the pinned extension buttons. The panel toggle, Back, the
 * address, the live devices, the location button, the private badge and
 * the notices button never leave: they say what the window and its page
 * are in, or are the way back to everything else. The window's minimum
 * width holds them (`sval-toolbar.css`).
 */
export const ROW_LEAVE = Object.freeze([
  BATTERY_SAVER_BUTTON_ID,
  SPLIT_BUTTON_ID,
  HISTORY_BUTTON_ID,
  DOWNLOADS_BUTTON_ID,
  READER_BUTTON_ID,
  FAVORITE_BUTTON_ID,
  CLEAN_ADDRESS_BUTTON_ID,
  COLORSHIFT_BUTTON_ID,
  MARKUP_BUTTON_ID,
  SNIP_BUTTON_ID,
  REMOVE_BUTTON_ID,
  JAVASCRIPT_BUTTON_ID,
  TRANSLATE_BUTTON_ID,
  MEDIA_BUTTON_ID,
  SITE_MENU_BUTTON_ID,
  "home-button",
  "stop-reload-button",
  "forward-button",
]);

/**
 * What each set gives up in the panel as it runs out of room (panel
 * toolbar widths spec, §2): `leave` names the controls that may leave in
 * rows, first to leave first, and `column` those that may leave in the
 * column, where it differs; no other control leaves. Pinned extension
 * buttons leave before them, to the extensions panel. They go to », or
 * with `hides` out of sight, where the site menu, which offers each of
 * them, reaches them.
 */
export const SET_LEAVE = Object.freeze({
  [SETS.NAV]: {
    leave: ["home-button", "forward-button", "stop-reload-button"],
    column: ["home-button"],
  },
  [SETS.SITE]: {
    hides: true,
    leave: [
      CLEAN_ADDRESS_BUTTON_ID,
      COLORSHIFT_BUTTON_ID,
      MARKUP_BUTTON_ID,
      SNIP_BUTTON_ID,
      REMOVE_BUTTON_ID,
      JAVASCRIPT_BUTTON_ID,
      MEDIA_BUTTON_ID,
    ],
  },
  [SETS.PAGE]: {
    leave: [READER_BUTTON_ID, FAVORITE_BUTTON_ID, TRANSLATE_BUTTON_ID],
  },
  [SETS.BATTERY]: { leave: [BATTERY_SAVER_BUTTON_ID] },
  [SETS.TOOLS]: { leave: [SPLIT_BUTTON_ID] },
  records: { leave: [HISTORY_BUTTON_ID, DOWNLOADS_BUTTON_ID] },
});

/**
 * Every control in the row's order, which » lists the controls it holds
 * in.
 */
const PANEL_ORDER = [
  ...SET_CONTROLS[SETS.WINDOW],
  ...SET_CONTROLS[SETS.NAV],
  ...SET_CONTROLS[SETS.ADDRESS],
  ...SET_CONTROLS[SETS.SITE],
  ...SET_CONTROLS[SETS.PAGE],
  ...SET_CONTROLS[SETS.BATTERY],
  ...SET_CONTROLS[SETS.TOOLS],
  ...SET_CONTROLS.records,
];

/**
 * The row's own set for the split button, which stands there in a pill of
 * its own before Battery Saver's; in the panel it shares the Tools pill.
 */
const ROW_SPLIT_SET = "split";

/** The row's order: the split button before Battery Saver. */
const ROW_ORDER = [
  ...SET_CONTROLS[SETS.WINDOW],
  ...SET_CONTROLS[SETS.NAV],
  ...SET_CONTROLS[SETS.ADDRESS],
  ...SET_CONTROLS[SETS.SITE],
  ...SET_CONTROLS[SETS.PAGE],
  SPLIT_BUTTON_ID,
  ...SET_CONTROLS[SETS.BATTERY],
  ...SET_CONTROLS.records,
];

/**
 * What a set takes in the row beyond its controls while it shows any: a
 * pill's frame, or, inside the one pill, a cluster's borders, padding and
 * the room before it (`sval-toolbar.css`).
 */
const ROW_SET_ROOM = {
  [SETS.SITE]: 12,
  [SETS.PAGE]: 13,
  [SETS.BATTERY]: 8,
  [ROW_SPLIT_SET]: 8,
  records: 8,
};

/** The sets that stand in the row as pills of their own, past its gap. */
const ROW_OWN_PILLS = new Set([SETS.BATTERY, ROW_SPLIT_SET, "records"]);

/** The sets in the panel's top, in the order they stand. */
const TOP_SETS = [
  SETS.WINDOW,
  SETS.NAV,
  SETS.BADGE,
  SETS.SHIELD,
  SETS.ADDRESS,
  SETS.SITE,
  SETS.PAGE,
  SETS.OVERFLOW,
  SETS.BATTERY,
  SETS.TOOLS,
];

/** In the row, the sets the one pill holds. */
const PILL_SETS = [SETS.NAV, SETS.SHIELD, SETS.ADDRESS, SETS.SITE, SETS.PAGE];

/** Each set's name for assistive technology, by message id. */
const SET_LABELS = {
  [SETS.WINDOW]: "toolbar-set-window",
  [SETS.NAV]: "toolbar-set-navigation",
  [SETS.BADGE]: "toolbar-set-private-window",
  [SETS.SHIELD]: "toolbar-set-privacy",
  [SETS.ADDRESS]: "toolbar-set-address",
  [SETS.SITE]: "toolbar-set-site-controls",
  [SETS.PAGE]: "toolbar-set-page",
  [SETS.OVERFLOW]: "toolbar-set-more-tools",
  [SETS.BATTERY]: "toolbar-set-battery-saver",
  [SETS.TOOLS]: "toolbar-set-extensions",
  [ROW_SPLIT_SET]: "toolbar-set-split-view",
  records: "toolbar-set-records",
};

/**
 * A set's pill in the panel's rows: a 1px border and 3px padding at each
 * end around its 28px circles (`sval-toolbar.css`).
 */
const PILL_FRAME = 8;
const CIRCLE = 28;
/**
 * The window's set in a row: 8px before its buttons and 12px after them,
 * then the toggle's pill; wrapped, the toggle stands under the buttons,
 * both 8px in (`sval-toolbar.css`).
 */
const WINDOW_START = 8;
const BUTTONS_GAP = 12;

/**
 * The longest the Launcher waits for the field to break out of its row: a
 * breakout takes a frame after layout (`UrlbarInput`).
 */
const BREAKOUT_WAIT_MS = 250;

/** A Peek's own parts of its row, beside the address's pill (`SvalPeek`). */
const PEEK_PARTS = { before: "sval-peek-tag", after: "sval-peek-open" };

/** @type {WeakMap<Window, Toolbar>} */
const toolbars = new WeakMap();

/**
 * Whether `event` came from the keyboard, which a control's popover takes
 * as the cue to put the focus in it.
 *
 * @param {Event} event
 * @returns {boolean}
 */
function fromKeyboard(event) {
  const win = event.target.documentGlobal;
  return event.inputSource === win.MouseEvent.MOZ_SOURCE_KEYBOARD;
}

/**
 * The words of each of Sval's controls, by id, each read when it is drawn
 * so that it is in Sval's language then: `label` a button's name, `tooltip`
 * its tooltip where that is not the name, `key` the `<key>` the tooltip
 * names, `group` a group's name, `overflow` the control's words in » where
 * Fluent names the control, and `badge` the private badge's words.
 *
 * @type {{[id: string]: {[part: string]: (() => string)|string}}}
 */
const WORDS = {
  [PANEL_BUTTON_ID]: {
    label: () => text("toolbar-workspaces"),
    tooltip: () => text("toolbar-workspaces-tooltip"),
  },
  [PRIVATE_BADGE_ID]: { badge: () => text("toolbar-private-badge") },
  [LIVE_ID]: { group: () => text("toolbar-devices") },
  [MEDIA_BUTTON_ID]: { label: () => text("toolbar-media") },
  [JAVASCRIPT_BUTTON_ID]: { label: () => "JavaScript" },
  [REMOVE_BUTTON_ID]: { label: () => MODE_NAMES.remove },
  [SNIP_BUTTON_ID]: { label: () => MODE_NAMES.snip },
  [MARKUP_BUTTON_ID]: { label: () => text("toolbar-markup") },
  [COLORSHIFT_BUTTON_ID]: { label: () => text("toolbar-colorshift") },
  [CLEAN_ADDRESS_BUTTON_ID]: { label: () => cleanAddressName() },
  [SITE_MENU_BUTTON_ID]: { label: () => text("toolbar-site-settings") },
  [TRANSLATE_BUTTON_ID]: { overflow: () => text("toolbar-translate") },
  [READER_BUTTON_ID]: {
    label: () => text("toolbar-reader-view"),
    overflow: () => text("toolbar-reader-view"),
  },
  [FAVORITE_BUTTON_ID]: {
    label: () => text("toolbar-favorite"),
    tooltip: () => text("toolbar-favorite-add"),
  },
  [SPLIT_BUTTON_ID]: { label: () => text("toolbar-split-view") },
  [BATTERY_SAVER_BUTTON_ID]: { label: () => text("toolbar-battery-saver") },
  [HISTORY_BUTTON_ID]: {
    label: () => text("toolbar-history"),
    key: "key_gotoHistory",
  },
  [DOWNLOADS_BUTTON_ID]: {
    label: () => text("toolbar-downloads"),
    key: "key_openDownloads",
  },
  [NOTICES_BUTTON_ID]: { label: () => text("toolbar-notices") },
  [OVERFLOW_BUTTON_ID]: { label: () => text("toolbar-more-tools") },
};

/**
 * Puts a control's {@link WORDS} on it. A tooltip that says more than this,
 * such as the control's state, is its owner's to draw after.
 *
 * @param {Element} node One of Sval's controls.
 */
function nameControl(node) {
  const words = WORDS[node.id];
  if (!words) {
    return;
  }
  if (words.group) {
    node.setAttribute("aria-label", words.group());
  }
  if (words.overflow) {
    node.setAttribute("sval-name", words.overflow());
  }
  if (words.badge) {
    node.querySelector("label").setAttribute("value", words.badge());
  }
  if (!words.label) {
    return;
  }
  const label = words.label();
  // Fluent takes the label from a control it names (`buildReader`).
  if (!node.hasAttribute("data-l10n-id")) {
    node.setAttribute("label", label);
  }
  if (words.key) {
    describeKey(node, words.key, label);
  } else {
    node.setAttribute("tooltiptext", words.tooltip?.() ?? label);
  }
}

/**
 * One of Sval's toolbar buttons: an icon with its name as its label and
 * tooltip ({@link WORDS}), which `sval-toolbar.css` draws in a 28px circle.
 *
 * @param {Document} doc
 * @param {object} options
 * @param {string} options.id
 * @param {(event: Event) => void} [options.command]
 * @param {boolean} [options.hidden]
 * @returns {Element} the `toolbarbutton`.
 */
function button(doc, { id, command, hidden = false }) {
  const node = doc.createXULElement("toolbarbutton");
  node.id = id;
  node.className = "sval-control";
  nameControl(node);
  node.hidden = hidden;
  if (command) {
    node.addEventListener("command", command);
  }
  return node;
}

/**
 * A control that is a box of its own, focusable with the arrow keys and
 * pressed with Enter or Space as a button is.
 *
 * @param {Document} doc
 * @param {string} id
 * @param {(event: Event) => void} [activate]
 * @returns {Element} the `hbox`.
 */
function box(doc, id, activate) {
  const node = doc.createXULElement("hbox");
  node.id = id;
  node.className = "sval-control";
  node.setAttribute("role", "button");
  node.setAttribute("tabindex", "-1");
  node.setAttribute("align", "center");
  node.setAttribute("pack", "center");
  if (activate) {
    node.addEventListener("click", activate);
    node.addEventListener("keydown", event => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        activate(event);
      }
    });
  }
  return node;
}

/**
 * The live devices: a cell for each camera, microphone or screen the site
 * uses, and one for what it asks for, which `SvalSiteControls.drawLive`
 * draws.
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildLive(doc) {
  const item = doc.createXULElement("hbox");
  item.id = LIVE_ID;
  item.className = "sval-control";
  item.setAttribute("role", "group");
  nameControl(item);
  item.setAttribute("align", "center");
  item.hidden = true;
  const cells = doc.createXULElement("hbox");
  cells.className = "sval-live-cells";
  // The cells each are a button (`drawLive`); the asks are one.
  const asks = doc.createXULElement("hbox");
  asks.className = "sval-live-asks";
  asks.setAttribute("role", "button");
  asks.setAttribute("tabindex", "-1");
  item.append(cells, asks);
  const activate = event => {
    const keyboard = event.type === "keydown";
    const cell = event.target.closest?.(".sval-live-cell");
    if (cell) {
      SvalSiteControls.activateCell(
        doc.defaultView,
        cell.dataset.kind,
        keyboard
      );
    } else if (event.target.closest?.(".sval-live-asks")) {
      SvalSiteControls.activateLive(doc.defaultView, keyboard);
    }
  };
  item.addEventListener("click", activate);
  item.addEventListener("keydown", event => {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      activate(event);
    }
  });
  return item;
}

/**
 * The translate cell, under the ids of Firefox's own button and its parts,
 * whose address bar copy Sval does not draw. `FullPageTranslationsPanel`
 * shows it while the page's language can be translated to the person's or
 * the page is translated, marks it `translationsactive` while translated,
 * shows the target language's code or the loading arrows in it, and opens
 * its panel on it; the toolbox's click and keypress handlers open that
 * panel from it (`navigator-toolbox.js`).
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildTranslate(doc) {
  const node = box(doc, TRANSLATE_BUTTON_ID);
  doc.l10n.setAttributes(node, "urlbar-translations-button2");
  // Its words in », where Fluent's message gives it none (`sval-toolbar.css`).
  nameControl(node);
  node.hidden = true;
  const icon = doc.createXULElement("image");
  icon.id = "translations-button-icon";
  const arrows = doc.createXULElement("image");
  arrows.id = "translations-button-circle-arrows";
  arrows.hidden = true;
  const locale = doc.createElementNS(HTML_NS, "span");
  locale.id = "translations-button-locale";
  locale.setAttribute("aria-hidden", "true");
  locale.hidden = true;
  // The chip takes the hover and pressed looks, as a button's icon does,
  // and is the face its panel's stem grows from.
  const chip = doc.createXULElement("hbox");
  chip.className = "sval-translate-chip";
  chip.setAttribute("sval-stem-face", "");
  chip.setAttribute("align", "center");
  chip.setAttribute("pack", "center");
  chip.append(icon, arrows, locale);
  node.append(chip);
  return node;
}

/**
 * The reader button, under the id of Firefox's own, whose address bar copy
 * Sval does not draw. `AboutReaderParent.updateReaderButton` shows it for
 * an article or a page in Reader View and marks it `readeractive` there,
 * and the toolbox's click and keypress handlers toggle Reader View from it
 * (`navigator-toolbox.js`).
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildReader(doc) {
  // `AboutReaderParent.updateReaderButton` names it by Fluent, which takes
  // its label away, so » shows its `sval-name` (`sval-toolbar.css`).
  const node = button(doc, { id: READER_BUTTON_ID, hidden: true });
  // The user may remap the key in settings while the window is open.
  for (const type of ["mouseover", "focus"]) {
    node.addEventListener(type, () =>
      describeKey(
        node,
        "key_toggleReaderMode",
        text(
          node.hasAttribute("readeractive")
            ? "toolbar-reader-view-close"
            : "toolbar-reader-view-enter"
        )
      )
    );
  }
  return node;
}

/**
 * The history button: shows and hides the History sidebar, which holds the
 * search, the full history and the way to clear it. It is the sidebar's own
 * toggle (`SvalSidebar.toggle`), the one its shortcut runs.
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildHistory(doc) {
  const node = button(doc, {
    id: HISTORY_BUTTON_ID,
    command: () =>
      doc.defaultView.SvalSidebar.toggle(HISTORY_SIDEBAR).catch(err =>
        SvalLog.error(`could not show history: ${SvalLog.errorName(err)}`)
      ),
  });
  const { key, label } = WORDS[HISTORY_BUTTON_ID];
  keepKeyDescribed(node, key, label);
  return node;
}

/**
 * The Downloads button (`SvalDownloadsButton` draws what it shows), which
 * opens the Downloads panel.
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildDownloads(doc) {
  const node = button(doc, {
    id: DOWNLOADS_BUTTON_ID,
    command: event =>
      lazy.SvalDownloadsPanel.open(doc.defaultView, {
        manual: true,
        key: fromKeyboard(event),
      }),
  });
  const { key, label } = WORDS[DOWNLOADS_BUTTON_ID];
  keepKeyDescribed(node, key, label);
  return node;
}

/**
 * The private badge, drawn only in a private window. Firefox's own
 * indicator sits outside the toolbar, where it cannot take this place.
 *
 * @param {Document} doc
 * @returns {Element}
 */
function buildPrivateBadge(doc) {
  const item = doc.createXULElement("hbox");
  item.id = PRIVATE_BADGE_ID;
  item.setAttribute("align", "center");
  const icon = doc.createXULElement("image");
  icon.className = "sval-private-badge-icon";
  item.append(icon, doc.createXULElement("label"));
  nameControl(item);
  return item;
}

/**
 * Builds each of Sval's own controls, by id. The rest of the toolbar's
 * controls are Firefox's markup ({@link PARTS_ID}).
 *
 * @type {{[id: string]: (doc: Document) => Element}}
 */
const BUILDERS = {
  [PANEL_BUTTON_ID]: doc =>
    button(doc, {
      id: PANEL_BUTTON_ID,
      command: () => doc.defaultView.SvalPanel?.toggleVisible(),
    }),
  [PRIVATE_BADGE_ID]: buildPrivateBadge,
  [LIVE_ID]: buildLive,
  [LOCATION_BUTTON_ID]: doc => {
    const node = box(doc, LOCATION_BUTTON_ID, () =>
      SvalSiteControls.activateLocation(doc.defaultView)
    );
    node.hidden = true;
    return node;
  },
  [MEDIA_BUTTON_ID]: doc =>
    button(doc, {
      id: MEDIA_BUTTON_ID,
      command: () => SvalSiteControls.toggleMedia(doc.defaultView),
    }),
  [JAVASCRIPT_BUTTON_ID]: doc =>
    button(doc, {
      id: JAVASCRIPT_BUTTON_ID,
      command: () => toggleJavascript(doc.defaultView),
    }),
  [REMOVE_BUTTON_ID]: doc =>
    button(doc, {
      id: REMOVE_BUTTON_ID,
      command: event =>
        SvalSiteControls.toggleMode(
          doc.defaultView,
          "remove",
          fromKeyboard(event)
        ),
    }),
  [SNIP_BUTTON_ID]: doc =>
    button(doc, {
      id: SNIP_BUTTON_ID,
      command: event =>
        SvalSiteControls.toggleMode(
          doc.defaultView,
          "snip",
          fromKeyboard(event)
        ),
    }),
  [MARKUP_BUTTON_ID]: doc =>
    button(doc, {
      id: MARKUP_BUTTON_ID,
      command: () => lazy.SvalMarkupUI.toggle(doc.defaultView),
    }),
  [COLORSHIFT_BUTTON_ID]: doc =>
    button(doc, {
      id: COLORSHIFT_BUTTON_ID,
      command: event =>
        SvalSiteControls.openColorshift(doc.defaultView, fromKeyboard(event)),
    }),
  [CLEAN_ADDRESS_BUTTON_ID]: doc =>
    button(doc, {
      id: CLEAN_ADDRESS_BUTTON_ID,
      command: () => lazy.copyCleanAddress(doc.defaultView),
    }),
  [SITE_MENU_BUTTON_ID]: doc =>
    button(doc, {
      id: SITE_MENU_BUTTON_ID,
      command: event =>
        SvalSiteControls.openMenu(doc.defaultView, {
          focus: fromKeyboard(event),
        }),
    }),
  [TRANSLATE_BUTTON_ID]: buildTranslate,
  [READER_BUTTON_ID]: buildReader,
  [FAVORITE_BUTTON_ID]: doc =>
    button(doc, {
      id: FAVORITE_BUTTON_ID,
      command: () =>
        SvalFavorites.toggle(doc.defaultView).catch(err =>
          SvalLog.error(
            `could not change a favorite: ${SvalLog.errorName(err)}`
          )
        ),
    }),
  // Shown while the selected tab is in a split (`SvalTabBrowser`'s
  // `#showSplits`); the toolbox's handlers open the split-view menu from it
  // (`navigator-toolbox.js`).
  [SPLIT_BUTTON_ID]: doc =>
    button(doc, {
      id: SPLIT_BUTTON_ID,
      hidden: true,
    }),
  // Shown while `SvalBatterySaver` finds Battery Saver on.
  [BATTERY_SAVER_BUTTON_ID]: doc =>
    button(doc, {
      id: BATTERY_SAVER_BUTTON_ID,
      hidden: !SvalBatterySaver.active,
      command: event =>
        SvalBatterySaver.open(doc.defaultView, {
          focus: fromKeyboard(event),
        }),
    }),
  [HISTORY_BUTTON_ID]: buildHistory,
  [DOWNLOADS_BUTTON_ID]: buildDownloads,
  // Shown while `SvalNoticesButton.update` finds a notice for its window.
  [NOTICES_BUTTON_ID]: doc =>
    button(doc, {
      id: NOTICES_BUTTON_ID,
      hidden: true,
      command: event =>
        SvalNoticesButton.open(doc.defaultView, {
          focus: fromKeyboard(event),
        }),
    }),
};

/**
 * Disables Home, its button and its key, while the selected tab shows the
 * page Home opens.
 *
 * @param {Window} win A browser window.
 */
function describeHome(win) {
  const page = lazy.HomePage.get(win);
  const url = lazy.SvalTabBrowser.of(win).currentURI.spec;
  const shown = lazy.SvalHomePage.isHomePage(page)
    ? lazy.SvalHomePage.isHomePage(url)
    : URL.parse(page)?.href === url;
  for (const id of ["home-button", "goHome"]) {
    const node = win.document.getElementById(id);
    if (shown) {
      node?.setAttribute("disabled", "true");
    } else {
      node?.removeAttribute("disabled");
    }
  }
}

/**
 * Draws the JavaScript button for the selected tab's host: `sval-js` is `on`
 * or `off`, mirrored in `aria-pressed`, and `sval-js-rule` marks a page a
 * rule decides, the host's own or one of a name above it. The look shows on or off alone; the tooltip,
 * and so the button's description, says whether a rule set it (header
 * signals spec §2). A page no rule can cover leaves the button disabled.
 * A private window can't change a rule either: a rule is saved and synced,
 * which would keep a record of the private visit. There the button is
 * `aria-disabled`, so it keeps its focus stop and the reason is heard, not
 * only shown on hover.
 *
 * @param {Window} win A browser window.
 */
function describeJavascript(win) {
  const node = win.document.getElementById(JAVASCRIPT_BUTTON_ID);
  if (!node) {
    return;
  }
  const scope = scopeForURI(lazy.SvalTabBrowser.of(win).currentURI);
  if (!scope) {
    node.setAttribute("disabled", "true");
    node.removeAttribute("aria-disabled");
    node.removeAttribute("aria-pressed");
    node.removeAttribute("sval-js");
    node.removeAttribute("sval-js-rule");
    node.setAttribute("tooltiptext", text("toolbar-javascript-unavailable"));
    return;
  }
  const enabled = SvalJavascript.enabledFor(scope.host);
  const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
  const exception = !!mostSpecificRule(scope.host, name =>
    SvalJavascript.ruleFor(name)
  );
  node.removeAttribute("disabled");
  if (isPrivate) {
    node.setAttribute("aria-disabled", "true");
  } else {
    node.removeAttribute("aria-disabled");
  }
  node.setAttribute("aria-pressed", String(enabled));
  node.setAttribute("sval-js", enabled ? "on" : "off");
  node.toggleAttribute("sval-js-rule", exception);
  // A message for each tooltip: the rule's place is a host or "this site",
  // and a private window cannot change the rule.
  const place = scope.choice ? "host" : "site";
  let tip;
  if (isPrivate) {
    tip = exception
      ? `toolbar-javascript-private-rule-${place}`
      : "toolbar-javascript-private";
  } else {
    tip = exception
      ? `toolbar-javascript-rule-${place}`
      : `toolbar-javascript-${place}`;
  }
  node.setAttribute(
    "tooltiptext",
    text(tip, { state: enabled ? "on" : "off", host: scope.host })
  );
}

/**
 * The JavaScript button's command: turns script the other way for the
 * selected tab's host, as the site menu opens at it (host-scoped rules spec
 * §4), and reloads the tab, since a page reads the rule only as it loads.
 *
 * @param {Window} win
 */
function toggleJavascript(win) {
  const host = scopeForURI(lazy.SvalTabBrowser.of(win).currentURI)?.host;
  if (!host || lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
    return;
  }
  SvalJavascript.setEnabled(host, !SvalJavascript.enabledFor(host));
  lazy.SvalTabBrowser.of(win).selectedBrowser.reload();
}

/**
 * Keeps a toggle's `aria-pressed` on the state it shows: the panel
 * toggle's on while the panel shows, the history button's while the
 * History sidebar does. Each reads the attributes the panel's slide and
 * `SvalSidebar` keep, so it follows every way the panel or the sidebar
 * opens and closes.
 *
 * @param {SvalScope} lifetime The window's.
 * @param {Element|null} toggle
 * @param {Element|null} source The element whose attributes carry the state.
 * @param {string[]} attributes Those attributes.
 * @param {(source: Element) => boolean} pressed The state they make.
 */
function mirrorPressed(lifetime, toggle, source, attributes, pressed) {
  if (!toggle || !source) {
    return;
  }
  const update = () =>
    toggle.setAttribute("aria-pressed", String(pressed(source)));
  const observer = new source.documentGlobal.MutationObserver(update);
  observer.observe(source, { attributeFilter: attributes });
  lifetime.add(() => observer.disconnect());
  update();
}

export const SvalToolbar = {
  /**
   * `browser-window-before-initial-xul-layout`: the toolbar's stylesheet
   * and its controls, in place before `CustomizableUI` builds `#nav-bar`,
   * which then stands in the Tools set.
   *
   * @param {Window} win A browser window, a Peek or a popup included.
   */
  mount(win) {
    const parts = win.document.getElementById(PARTS_ID);
    if (toolbars.has(win) || !parts) {
      return;
    }
    // A popup's one row is its window's buttons and its page's address or
    // title in `#nav-bar` (`SvalPagePopup`, `SvalWindow`), so it builds no
    // toolbar. The controls Sval builds wait in the hidden parts all the
    // same, for Firefox's code that updates them, such as the reader
    // button's (`AboutReaderParent.updateReaderButton`). Its flags hold
    // before `chromehidden` is written from them
    // (`AppWindow::ApplyChromeFlags`).
    if (!win.toolbar.visible) {
      for (const [id, build] of Object.entries(BUILDERS)) {
        if (!parts.querySelector(`#${id}`)) {
          const node = build(win.document);
          if (node) {
            parts.append(node);
          }
        }
      }
      return;
    }
    win.windowUtils.loadSheetUsingURIString(
      TOOLBAR_CSS,
      win.windowUtils.AUTHOR_SHEET
    );
    const toolbar = new Toolbar(win);
    toolbars.set(win, toolbar);
    toolbar.follow();
  },

  /**
   * After the window's delayed startup: the controls' states, and the
   * toggles' pressed states.
   *
   * @param {Window} win
   */
  startWindow(win) {
    toolbars.get(win)?.startControls();
  },

  /**
   * Once the panel is drawn, before first run's dialog opens over it: the
   * parts that reach the page while the panel is hidden start, so Zero-G
   * and a hidden panel look the same in first run as after it.
   *
   * @param {Window} win
   */
  startPanel(win) {
    toolbars.get(win)?.startPanel();
  },

  /**
   * The node a popup for control `id` opens from in `win`: the control, »
   * while the control has left for its panel, or the site menu's button
   * while a site control is reached from the site menu.
   *
   * @param {Window} win
   * @param {string} id
   * @returns {Element|null}
   */
  anchorFor(win, id) {
    return toolbars.get(win)?.anchorFor(id) ?? null;
  },

  /**
   * Whether control `id` has left `win`'s toolbar for », or for the site
   * menu.
   *
   * @param {Window} win
   * @param {string} id
   * @returns {boolean}
   */
  hasLeft(win, id) {
    return !!toolbars.get(win)?.left.has(id);
  },

  /**
   * Opens » in `win`, for a test or a key.
   *
   * @param {Window} win
   * @param {Event} [event]
   * @returns {Promise<void>} Settles once » is open.
   */
  openOverflow(win, event) {
    return toolbars.get(win)?.openOverflow(event) ?? Promise.resolve();
  },

  /**
   * Settles once `win`'s toolbar has fitted its width.
   *
   * @param {Window} win
   * @returns {Promise<void>}
   */
  fitted(win) {
    return toolbars.get(win)?.fitted() ?? Promise.resolve();
  },

  /**
   * The layout `win`'s toolbar last drew in the panel, or null while it
   * draws none.
   *
   * @param {Window} win
   * @returns {object|null} `SvalToolbarLayout.layout`'s result.
   */
  drawnLayout(win) {
    return toolbars.get(win)?.drawn ?? null;
  },

  /**
   * `SvalPanel._snapWidth`: the narrowest panel `win`'s toolbar rows hold,
   * as last measured.
   *
   * @param {Window} win
   * @returns {number}
   */
  rowsMinWidth(win) {
    return toolbars.get(win)?.rowsMin ?? ROWS_MIN_W;
  },

  /**
   * `SvalPanel._renderSwitcher`: the window's Workspace, which the hidden
   * panel's toggle wears.
   *
   * @param {Window} win
   * @param {Element} tile The switcher's tile.
   * @param {string} label The Workspace's name.
   */
  nameCorner(win, tile, label) {
    toolbars.get(win)?.nameCorner(tile, label);
  },

  /**
   * `SvalPanel._build`: the panel's footer, which holds the records while
   * the toolbar is in the panel.
   *
   * @param {Window} win
   * @param {Element} bar The footer's Favorites row.
   */
  footerBuilt(win, bar) {
    toolbars.get(win)?.footerBuilt(bar);
  },

  /**
   * `SvalSiteControls.promptAnchor`: a site's prompt is about to open from
   * a site control. With the toolbar in a hidden panel, the panel slides in
   * at once, so the prompt has its button to drop from, and stays until the
   * prompt closes.
   *
   * @param {Window} win
   */
  beforePrompt(win) {
    const toolbar = toolbars.get(win);
    // Zero-G's pill holds the site controls over the page.
    if (toolbar?.inPanel && toolbar.container && !toolbar.zeroG) {
      lazy.SvalPanelReveal.show(win, { instant: true });
    }
  },

  /**
   * `SvalLauncher`: the address field is about to float. The field floats
   * only once it has broken out of its row, which it does not while the
   * panel holding it moves or is hidden ({@link Toolbar#holdField}).
   *
   * @param {Window} win
   * @returns {Promise<void>|null} Settles once the field can float, or
   *   null when it already can.
   */
  whenFloatable(win) {
    return toolbars.get(win)?.whenFloatable() ?? null;
  },
};

/** One window's toolbar. */
class Toolbar {
  /** @param {Window} win */
  constructor(win) {
    this.win = win;
    this.doc = win.document;
    // A Peek has no panel to hold the toolbar.
    this.container = this.doc.getElementById("sval-panel-container");
    // At the panel's narrowest, where its buttons stand in a column
    // wherever the toolbar is (`sval-panel.css`'s 48px layout), a popover
    // from them opens beside them, toward the page (`SvalStem`): below one
    // it would cover the next.
    this.container?.setAttribute("sval-stem-beside", COLUMN_MAX_W);
    this.navBar = this.doc.getElementById("nav-bar");
    this.inPanel = null;
    /** Whether Zero-G's sets stand in its pill. */
    this.zeroG = false;
    /**
     * Whether the panel showed as Zero-G began, which it shows or hides
     * again as Zero-G ends; null outside Zero-G.
     *
     * @type {?boolean}
     */
    this.shownBeforeZeroG = null;
    this.started = false;
    this.lifetime = SvalScope.forWindow(win);
    /**
     * The controls that have left for » or the site menu, by id, each with
     * the width it last had in its set, which stands for it while it is
     * away.
     *
     * @type {Map<string, number>}
     */
    this.left = new Map();
    /**
     * Each control's width as last drawn in its set.
     *
     * @type {Map<string, number>}
     */
    this.widths = new Map();
    /**
     * Each of the panel's labelled buttons' widths with its label whole,
     * by its class, which outlives the button as the panel draws anew
     * (`labelledRowsWidth`).
     *
     * @type {Map<string, number>}
     */
    this.labelWidths = new Map();
    /** The last layout drawn in the panel, for tests to compare. */
    this.drawn = null;
    /** Whether a fit is due in a task of its own. */
    this.fitting = false;
    /** @type {Function[]} Who waits for the next fit. */
    this.waiting = [];
    /** Whether the address field is held in its row. */
    this.fieldHeld = false;
    /** Whether the Launcher is floating the field, or about to. */
    this.floating = false;
    this.build();
    this.resized = new win.ResizeObserver(() => this.fit());
    this.resized.observe(this.toolbar);
    this.resized.observe(this.records);
    this.lifetime.add(() => this.resized.disconnect());
    // Where the field stands in the row's pill moves with the pill's width
    // and with the clusters beside the field.
    this.docked = new win.ResizeObserver(() => this.drawDock());
    this.docked.observe(this.pill);
    this.docked.observe(this.field());
    this.lifetime.add(() => this.docked.disconnect());
    // A control that shows or hides changes what fits, as does a pinned
    // extension's button coming or going. What the fit moves itself is no
    // change (`fit`).
    this.changed = new win.MutationObserver(records => {
      if (records.some(record => this.isControlChange(record))) {
        this.fit();
      }
    });
    this.changed.observe(this.toolbar, {
      subtree: true,
      childList: true,
      attributeFilter: ["hidden", "collapsed"],
      attributeOldValue: true,
    });
    this.changed.observe(this.records, {
      subtree: true,
      attributeFilter: ["hidden", "collapsed"],
      attributeOldValue: true,
    });
    this.lifetime.add(() => this.changed.disconnect());
    this.listenToKeys();
  }

  /**
   * Makes the sets and fills them: Sval's controls built, Firefox's taken
   * from where its markup leaves them, and `#nav-bar` at the Tools set's
   * end.
   */
  build() {
    const doc = this.doc;
    const parts = doc.getElementById(PARTS_ID);
    const toolbar = doc.createXULElement("vbox");
    toolbar.id = TOOLBAR_ID;
    toolbar.setAttribute("role", "group");
    /** @type {{[set: string]: Element}} */
    this.sets = {};
    /** @type {Element[]} Sval's own controls, wherever the fit puts them. */
    this.own = [];
    /** @type {{[set: string]: Element}} The break after each top set. */
    this.breaks = {};
    for (const set of TOP_SETS) {
      toolbar.append(this.makeSet(set));
      if (set !== TOP_SETS.at(-1)) {
        const el = doc.createElementNS(HTML_NS, "div");
        el.className = "sval-set-break";
        el.setAttribute("aria-hidden", "true");
        toolbar.append(el);
        this.breaks[set] = el;
      }
    }
    this.toolbar = toolbar;
    this.makeSet(ROW_SPLIT_SET);
    this.records = this.makeSet("records");
    this.records.id = RECORDS_ID;

    for (const [set, ids] of Object.entries(SET_CONTROLS)) {
      const target = this.targetOf(set);
      for (const id of ids) {
        let node = parts.querySelector(`#${id}`);
        if (!node && BUILDERS[id]) {
          node = BUILDERS[id](doc);
          this.own.push(node);
        }
        if (node) {
          target.append(node);
        }
      }
    }
    // As Firefox gives each of its titlebars a copy
    // (`titlebar-items.inc.xhtml`); `#nav-bar`'s own is not drawn.
    const buttons = this.navBar.querySelector(
      ":scope > .titlebar-buttonbox-container"
    );
    if (buttons) {
      this.sets[SETS.WINDOW].prepend(buttons.cloneNode(true));
    }
    this.makeOverflow();

    const host = doc.createXULElement("hbox");
    host.id = HOST_ID;
    host.setAttribute("align", "center");
    this.navBar.before(host);
    this.host = host;
    this.targetOf(SETS.TOOLS).append(this.navBar);
    // Firefox's handlers for the controls it drives listen on the toolbox,
    // which the toolbar stands outside in the panel
    // (`panel-toolbar-events.patch`).
    toolbar.setAttribute("sval-toolbox-events", "");
    this.records.setAttribute("sval-toolbox-events", "");
    this.pill = doc.createXULElement("hbox");
    this.pill.id = PILL_ID;
    this.pill.setAttribute("align", "center");
    this.name();
    // The window's first redraw, so that each control's owner, which starts
    // after the toolbar is built, draws its control's state over the words
    // this puts back.
    onLanguageChange(this.win, () => {
      this.name();
      if (this.started) {
        describeJavascript(this.win);
      }
      // The panel's labelled buttons are as wide as their words.
      this.labelWidths.clear();
      this.labelledWidth = undefined;
      this.fit();
    });
  }

  /**
   * Names the toolbar, its sets, its own controls and the hidden panel's
   * corner in Sval's language, which can change while the window is open.
   */
  name() {
    this.toolbar.setAttribute("aria-label", text("toolbar-label"));
    this.navBar?.setAttribute("aria-label", text("toolbar-pinned-extensions"));
    for (const [set, el] of Object.entries(this.sets)) {
      el.setAttribute("aria-label", text(SET_LABELS[set]));
    }
    for (const node of this.own) {
      nameControl(node);
    }
    this.nameCorners();
    if (this.cornerToggle) {
      this.nameCorner(
        null,
        this.cornerToggle.querySelector(".sval-corner-name").textContent
      );
      this.drawHidden();
    }
  }

  /** Names the groups that hold the window's buttons by the hidden panel. */
  nameCorners() {
    for (const corner of this.corners ?? []) {
      corner.setAttribute("aria-label", text("toolbar-set-window"));
    }
  }

  /**
   * One set: a box drawn as one pill, holding its controls in its target.
   *
   * @param {string} set A name from {@link SETS}, or "records".
   * @returns {Element}
   */
  makeSet(set) {
    const el = this.doc.createXULElement("hbox");
    el.className = "sval-set";
    el.dataset.set = set;
    // A set is one stop in the Tab order, its controls reached with the
    // arrow keys: the ARIA toolbar pattern (`drawTabStops`). The address
    // set holds the field, which keeps its own keys.
    el.setAttribute("role", set === SETS.ADDRESS ? "group" : "toolbar");
    el.setAttribute("align", "center");
    const target = this.doc.createXULElement("hbox");
    target.className = "sval-set-target";
    target.setAttribute("align", "center");
    el.append(target);
    this.sets[set] = el;
    return el;
  }

  /**
   * @param {string} set
   * @returns {Element} The box `set`'s controls stand in.
   */
  targetOf(set) {
    return this.sets[set].querySelector(":scope > .sval-set-target");
  }

  /**
   * The toolbar's », in a pill of its own that shows while a set has sent
   * anything to its panel, and the list in that panel the controls go to.
   */
  makeOverflow() {
    const doc = this.doc;
    const overflow = button(doc, {
      id: OVERFLOW_BUTTON_ID,
      command: event => this.openOverflow(event),
    });
    this.targetOf(SETS.OVERFLOW).append(overflow);
    this.own.push(overflow);
    this.overflowButton = overflow;
    // Firefox's list belongs to `#nav-bar` (`overflowfortoolbar`), so the
    // toolbar's controls go to one of their own in the same panel.
    const list = doc.createXULElement("vbox");
    list.id = OVERFLOW_LIST_ID;
    list.className = "widget-overflow-list";
    doc.getElementById("widget-overflow-list")?.after(list);
    this.overflowList = list;
  }

  /** Follows the setting, and the window's private state. */
  follow() {
    const apply = () => {
      this.place(toolbarInPanel());
      this.placeZeroG(zeroG());
    };
    this.lifetime.pref(IN_PANEL_PREF, apply);
    this.lifetime.pref(ZERO_G_PREF, apply);
    apply();
  }

  /**
   * Stands the toolbar where the setting says: the panel's top, with the
   * records in its footer, or the row above the page.
   *
   * @param {boolean} inPanel
   */
  place(inPanel) {
    inPanel = inPanel && !!this.container;
    if (inPanel === this.inPanel) {
      return;
    }
    this.inPanel = inPanel;
    this.doc.documentElement.toggleAttribute(IN_PANEL_ATTR, inPanel);
    // Every control comes back to its set before the sets move, and the
    // new place fits them again.
    for (const id of [...this.left.keys()]) {
      this.restore(id);
    }
    if (inPanel) {
      this.standInPanel();
    } else {
      this.standInRow();
    }
    this.placeLoadLine();
    this.placePeekParts();
    if (!this.container) {
      this.fit();
      return;
    }
    // The panel's width snaps clear of the widths between its column and
    // its rows while the toolbar is in it (`SvalPanel._snapWidth`).
    if (this.win.SvalPanel?._els) {
      this.win.SvalPanel._applyPanelWidth();
    }
    if (inPanel) {
      // The layout is for the panel's border box (`measureLayout`), which a
      // lifted panel draws its gutter in (`SvalSlide`'s `lift`).
      this.resized.observe(this.container, { box: "border-box" });
      this.listenToAddress();
      this.followPanel();
    } else {
      this.resized.unobserve(this.container);
      this.addressListener?.abort();
      this.addressListener = null;
      this.panelListener?.abort();
      this.panelListener = null;
      this.holdField(false);
      this.draw(null);
    }
    if (this.started) {
      this.showRecordsRow();
      this.drawHidden();
    }
    this.fit();
  }

  /**
   * The sets in the toolbar's own order with a break after each, the
   * toolbar at the panel's top and the records in its footer.
   */
  standInPanel() {
    // The panel's layout gives the Tools set its width.
    this.navBar.style.removeProperty("max-width");
    // The toolbar may not be in the document yet.
    const split = this.targetOf(ROW_SPLIT_SET).querySelector(
      `:scope > #${SPLIT_BUTTON_ID}`
    );
    if (split) {
      this.targetOf(SETS.TOOLS).insertBefore(split, this.navBar);
    }
    this.sets[ROW_SPLIT_SET].remove();
    for (const set of TOP_SETS) {
      // Zero-G's pill keeps its sets.
      if (!(this.zeroG && ZERO_G_SETS.includes(set))) {
        this.toolbar.append(this.sets[set]);
      }
      if (this.breaks[set]) {
        this.toolbar.append(this.breaks[set]);
      }
    }
    this.pill.remove();
    this.container.prepend(this.toolbar);
    const bar = this.footerBar();
    if (bar) {
      bar.append(this.records);
    } else {
      this.records.remove();
    }
    this.host.hidden = true;
  }

  /**
   * Moves Zero-G's sets into its pill over the page's top, or back to their
   * places among the sets. Each set keeps its node and its controls'
   * listeners as it moves. A Peek and a page's popup have no page beside a
   * panel to float them over, so their toolbar stands as the panel's
   * setting puts it.
   *
   * @param {boolean} on
   */
  placeZeroG(on) {
    on &&= !!this.container;
    if (on === this.zeroG) {
      return;
    }
    this.zeroG = on;
    this.doc.documentElement.toggleAttribute(ZERO_G_ATTR, on);
    lazy.SvalHeader.showMenuBar(this.doc);
    if (on) {
      this.zeroGPill ??= this.makeZeroGPill();
      this.zeroGPill.append(...ZERO_G_SETS.map(set => this.sets[set]));
    } else {
      for (const set of ZERO_G_SETS) {
        this.breaks[set].before(this.sets[set]);
      }
      lazy.SvalZeroGRoom.closeAll(this.win);
    }
    if (this.inPanel) {
      this.settleField();
      this.remeasureField();
    }
    this.placeLoadLine();
    this.drawHidden();
    this.fit();
    if (this.started) {
      this.holdPanelForZeroG(on);
    }
  }

  /**
   * Zero-G's pill, in the page's box, which the panel's slide pushes
   * whole, so the pill keeps its place on the page as the panel moves.
   * `sval-toolbar.css` places it from the page's top.
   *
   * @returns {Element}
   */
  makeZeroGPill() {
    const pill = this.doc.createXULElement("hbox");
    pill.id = ZERO_G_PILL_ID;
    pill.setAttribute("align", "center");
    this.doc.getElementById("tabbrowser-tabbox").append(pill);
    return pill;
  }

  /**
   * Hides the panel as Zero-G starts, with its own toggle, and shows or
   * hides it again as Zero-G ends, as it was when Zero-G started. A window
   * that opens in Zero-G hides its panel as it starts, and shows it as
   * Zero-G ends, as a window opens.
   *
   * @param {boolean} on
   */
  holdPanelForZeroG(on) {
    const panel = this.win.SvalPanel;
    if (!panel) {
      return;
    }
    if (on) {
      this.shownBeforeZeroG = !this.container.hasAttribute("sval-collapsed");
      panel.setVisible(false);
    } else if (this.shownBeforeZeroG !== null) {
      panel.setVisible(this.shownBeforeZeroG);
      this.shownBeforeZeroG = null;
    }
  }

  /**
   * The row: the window's set, then one pill from Navigation to the page's
   * buttons, then Split, Battery Saver, Tools, the records, », and the
   * private badge.
   */
  standInRow() {
    for (const el of Object.values(this.breaks)) {
      el.remove();
    }
    for (const set of PILL_SETS) {
      this.pill.append(this.sets[set]);
    }
    // The toolbar is not in the document yet as the window mounts it.
    const split = this.targetOf(SETS.TOOLS).querySelector(
      `:scope > #${SPLIT_BUTTON_ID}`
    );
    if (split) {
      this.targetOf(ROW_SPLIT_SET).append(split);
    }
    this.toolbar.append(
      this.sets[SETS.WINDOW],
      this.pill,
      this.sets[ROW_SPLIT_SET],
      this.sets[SETS.BATTERY],
      this.sets[SETS.TOOLS],
      this.records,
      this.sets[SETS.OVERFLOW],
      this.sets[SETS.BADGE]
    );
    this.host.append(this.toolbar);
    this.host.hidden = false;
  }

  /** @returns {Element|null} The panel's footer row, once it is built. */
  footerBar() {
    return (
      this.container?.querySelector(".sval-favorites-bar") ??
      this.footer ??
      null
    );
  }

  /**
   * The panel's footer is built: the records stand in it while the toolbar
   * is in the panel.
   *
   * @param {Element} bar
   */
  footerBuilt(bar) {
    this.footer = bar;
    if (this.inPanel) {
      bar.append(this.records);
    }
  }

  /**
   * A Peek's tag stands before the address's pill, and its open button
   * ends the row (`SvalPeek`).
   */
  placePeekParts() {
    const before = this.doc.getElementById(PEEK_PARTS.before);
    const after = this.doc.getElementById(PEEK_PARTS.after);
    if (!before || !after || this.container) {
      return;
    }
    this.pill.before(before);
    this.toolbar.append(after);
  }

  /**
   * After the window's delayed startup: each control's state, and the
   * toggles' pressed states.
   */
  startControls() {
    this.placeLoadLine();
    const doc = this.doc;
    mirrorPressed(
      this.lifetime,
      doc.getElementById(PANEL_BUTTON_ID),
      this.container,
      ["hidden", "sval-collapsed"],
      panel => !panel.hidden && !panel.hasAttribute("sval-collapsed")
    );
    // The sidebar's box, which names the sidebar showing.
    mirrorPressed(
      this.lifetime,
      doc.getElementById(HISTORY_BUTTON_ID),
      doc.getElementById("sval-sidebar"),
      ["sval-showing"],
      sidebar => sidebar.getAttribute("sval-showing") === HISTORY_SIDEBAR
    );
    const update = () => {
      describeJavascript(this.win);
      describeHome(this.win);
    };
    const listener = {
      onLocationChange: update,
      QueryInterface: ChromeUtils.generateQI([
        "nsIWebProgressListener",
        "nsISupportsWeakReference",
      ]),
    };
    lazy.SvalTabBrowser.of(this.win).addProgressListener(listener);
    this.lifetime.add(() =>
      lazy.SvalTabBrowser.of(this.win).removeProgressListener(listener)
    );
    // The rules as the policy holds them, which it does only once
    // `SvalJavascript` has applied the branch.
    this.lifetime.topic(APPLIED_TOPIC, update);
    this.lifetime.pref(ENABLED_PREF, update);
    this.lifetime.pref(HOMEPAGE_PREF, update);
    update();
    this.fit();
  }

  /** Once the panel is drawn, before first run's dialog opens over it. */
  startPanel() {
    this.started = true;
    if (this.container) {
      this.startHidden();
      lazy.SvalZeroGRoom.startWindow(this.win);
    }
    this.showRecordsRow();
    if (this.zeroG) {
      this.holdPanelForZeroG(true);
    }
  }

  /**
   * @param {string} id
   * @returns {Element|null}
   */
  anchorFor(id) {
    const node = this.doc.getElementById(id);
    if (!node) {
      return null;
    }
    switch (node.getAttribute("sval-left")) {
      case "overflow":
        return this.overflowButton;
      case "hidden":
        return this.anchorFor(SITE_MENU_BUTTON_ID);
    }
    return node;
  }

  // ---------------------------------------------------------------- fit

  /**
   * Fits the toolbar to its width. Moving a control changes the sets'
   * sizes, which the resize observer is delivering, so the fit waits for a
   * task of its own.
   */
  fit() {
    if (this.fitting) {
      return;
    }
    this.fitting = true;
    Services.tm.dispatchToMainThread(() => {
      this.fitting = false;
      if (this.win.closed) {
        return;
      }
      if (this.inPanel) {
        this.fitPanel();
      } else {
        this.fitRow();
      }
      this.drawOverflow();
      this.drawTabStops();
      // The fit's own moves are what it decided, and start no other.
      this.changed.takeRecords();
      for (const resolve of this.waiting.splice(0)) {
        resolve();
      }
    });
  }

  /** @returns {Element} The address field's container, in the address set. */
  field() {
    return this.sets[SETS.ADDRESS].querySelector("#urlbar-container");
  }

  /**
   * Gives the address set how far the row's pill reaches past the field
   * at its start and its end, as `--sval-dock-w` and `--sval-dock-end-w`,
   * which the Launcher's list spans in place (`sval-launcher.css`). The
   * panel's and Zero-G's address sets state theirs in `sval-toolbar.css`.
   */
  drawDock() {
    const set = this.sets[SETS.ADDRESS];
    if (!this.pill.contains(set)) {
      set.style.removeProperty("--sval-dock-w");
      set.style.removeProperty("--sval-dock-end-w");
      return;
    }
    const pill = this.pill.getBoundingClientRect();
    const field = this.field().getBoundingClientRect();
    const rtl = this.win.getComputedStyle(this.pill).direction === "rtl";
    const before = field.left - pill.left;
    const after = pill.right - field.right;
    set.style.setProperty("--sval-dock-w", `${rtl ? after : before}px`);
    set.style.setProperty("--sval-dock-end-w", `${rtl ? before : after}px`);
  }

  /**
   * @param {MutationRecord} record
   * @returns {boolean} Whether `record` is a control showing, hiding,
   *   coming or going.
   */
  isControlChange(record) {
    const holders = ".sval-set-target, #nav-bar-customization-target";
    if (record.type === "childList") {
      return !!record.target.matches?.(holders);
    }
    // An attribute written with the value it had changes nothing, as
    // `PopupNotifications` writes its anchor box's `hidden` on each update.
    if (record.target.getAttribute(record.attributeName) === record.oldValue) {
      return false;
    }
    return !!record.target.parentNode?.matches?.(holders);
  }

  /** @returns {Promise<void>} Settles once the next fit is done. */
  fitted() {
    return new Promise(resolve => {
      this.waiting.push(resolve);
      this.fit();
    });
  }

  /**
   * The row: the address shrinks to its narrowest first, then the pinned
   * extension buttons leave (`sval-toolbar.css` gives `#nav-bar` the
   * smaller share to shrink by), then the controls in {@link ROW_LEAVE}'s
   * order. A control comes back, the last in that order first, once the
   * room the address and the extension buttons could give up holds it. A
   * fit that finds the row as it should be moves nothing. A Peek has no »
   * (`sval-peek.css`), so a control that leaves its row goes out of sight,
   * where the site menu reaches it.
   */
  fitRow() {
    const order = ROW_LEAVE;
    const hides = this.doc.documentElement.hasAttribute("svalpeek");
    this.measureShown();
    // What has left is the start of the order. A control that shows after
    // controls behind it left, as a Peek's Downloads button does once it
    // has a download, joins them.
    const last = Math.max(
      0,
      ...[...this.left.keys()].map(id => order.indexOf(id))
    );
    for (const id of order.slice(0, last)) {
      const node = this.doc.getElementById(id);
      if (node && !this.left.has(id) && this.isShown(node)) {
        this.leave(id, hides);
      }
    }
    if (!this.rowOverflows()) {
      // Back, the last in the order first, what the address's room holds:
      // the controls, then the pinned extension buttons.
      const gone = new Set(this.left.keys());
      let slack = Math.max(0, this.addressRoom()) + this.wordsRoom();
      const back = [...this.left.keys()].sort(
        (a, b) => order.indexOf(b) - order.indexOf(a)
      );
      for (const id of back) {
        gone.delete(id);
        let cost = this.left.get(id) + this.emptiedRoom(id, gone);
        if (!gone.size) {
          // The last to come back takes » away with it.
          cost -= this.overflowRoom();
        }
        if (cost > slack) {
          slack = 0;
          break;
        }
        slack -= cost;
        this.restore(id);
      }
      this.giveExtensions(slack);
      this.drawOverflow();
      if (!this.rowOverflows()) {
        return;
      }
    }
    // Away, until the row fits as drawn: the pinned extension buttons to
    // the extensions panel, then the controls in order. A row a return
    // above overfilled ends the same fit here, so no fit leaves the row
    // past its end.
    this.giveExtensions(-this.rowDeficit());
    for (const id of order) {
      if (!this.rowOverflows()) {
        break;
      }
      const node = this.doc.getElementById(id);
      if (node && !this.left.has(id) && this.isShown(node)) {
        this.leave(id, hides);
        this.drawOverflow();
      }
    }
  }

  /**
   * @returns {number} The room a Peek's open button can give up, its words
   *   ellipsising down to its tile, which it gives before a control leaves
   *   (`sval-peek.css`).
   */
  wordsRoom() {
    const open = this.doc.getElementById(PEEK_PARTS.after);
    if (!open?.checkVisibility()) {
      return 0;
    }
    const least = parseFloat(this.win.getComputedStyle(open).minWidth) || 0;
    return Math.max(0, open.getBoundingClientRect().width - least);
  }

  /**
   * @returns {number} The room » takes in the row as drawn: its pill and
   *   the gap before it, less what joining the pill before it takes back.
   */
  overflowRoom() {
    const set = this.sets[SETS.OVERFLOW];
    const { width } = set.getBoundingClientRect();
    if (!width) {
      return 0;
    }
    const { marginInlineStart } = this.win.getComputedStyle(set);
    return width + parseFloat(marginInlineStart) + this.rowGap();
  }

  /**
   * @returns {number} How much the row needs to give up to fit.
   */
  rowDeficit() {
    return Math.max(
      -this.addressRoom(),
      this.toolbar.scrollWidth - this.toolbar.clientWidth
    );
  }

  /**
   * Widens or narrows the room `#nav-bar` has by `change`, as far as its
   * pinned buttons reach and down to the extensions button alone, and has
   * its `OverflowableToolbar` send the pinned buttons that no longer fit to
   * the extensions panel and bring back those that fit again. That toolbar
   * checks by itself only when the window resizes, before this fit has
   * given the room.
   *
   * @param {number} change
   */
  giveExtensions(change) {
    const nav = this.navBar;
    const capped = nav.style.maxWidth !== "";
    if (change >= 0 && !capped) {
      return;
    }
    // The room held open for buttons on their way back is the fit's to give
    // again, and the bar's own width is what it holds.
    nav.style.removeProperty("width");
    const width = nav.getBoundingClientRect().width;
    const target = this.doc.getElementById("nav-bar-customization-target");
    const pinned = [...(target?.children ?? [])].filter(
      node => node.id !== EXTENSIONS_BUTTON_ID && this.isShown(node)
    );
    const overflowed = !!this.doc.getElementById("overflowed-extensions-list")
      ?.children.length;
    if (change < 0 && !pinned.length) {
      return;
    }
    const least = parseFloat(this.win.getComputedStyle(nav).minWidth) || 0;
    const next = Math.max(least, width + change);
    if (change >= 0 && !overflowed && next >= nav.scrollWidth) {
      nav.style.removeProperty("max-width");
      return;
    }
    nav.style.maxWidth = `${next}px`;
    if (overflowed && change > 0) {
      // A bar is as wide as what it holds, and the toolbar measures the room
      // for a button's return in the bar's width.
      nav.style.width = `${next}px`;
    }
    nav.overflowable?.checkOverflow();
  }

  /**
   * The room control `id`'s set takes in the row beyond its controls, which
   * comes and goes with the set's last control: a pill's frame and the gap
   * before it, or a cluster's inside the one pill.
   *
   * @param {string} id
   * @param {Set<string>} gone The controls away from the row.
   * @returns {number}
   */
  emptiedRoom(id, gone) {
    const set = this.homeOf(id);
    const others = this.membersOf(set).filter(other => {
      const node = this.doc.getElementById(other);
      return other !== id && node && this.isShown(node) && !gone.has(other);
    });
    if (others.length || set === SETS.TOOLS) {
      return 0;
    }
    return (
      (ROW_SET_ROOM[set] ?? 0) + (ROW_OWN_PILLS.has(set) ? this.rowGap() : 0)
    );
  }

  /** @returns {number} The row's gap between its items. */
  rowGap() {
    return parseFloat(this.win.getComputedStyle(this.toolbar).columnGap) || 0;
  }

  /**
   * @returns {boolean} Whether the row is wider than its room: the address
   *   below its narrowest, which it gives way to before anything leaves,
   *   or the row's controls past its end.
   */
  rowOverflows() {
    return (
      this.addressRoom() < -1 ||
      this.toolbar.scrollWidth > this.toolbar.clientWidth + 1
    );
  }

  /**
   * @returns {number} How much wider than its narrowest the address stands
   *   in the row, below 0 while it is narrower.
   */
  addressRoom() {
    const address = this.doc.getElementById("urlbar-container");
    if (!address) {
      return 0;
    }
    const least = parseFloat(this.win.getComputedStyle(address).minWidth) || 0;
    return this.sets[SETS.ADDRESS].getBoundingClientRect().width - least;
  }

  /**
   * The panel: `SvalToolbarLayout` gives each set a width, and each set
   * sends away what does not fit it.
   */
  fitPanel() {
    this.measureShown();
    const drawn = this.measureLayout();
    this.draw(drawn);
    for (const [set, rule] of Object.entries(SET_LEAVE)) {
      const order = (drawn.column && rule.column) || rule.leave;
      let width;
      if (this.zeroG && ZERO_G_SETS.includes(set)) {
        width = this.zeroGRoom();
      } else if (drawn.column || drawn.widths[set] === 0) {
        width = 0;
      } else if (set === "records") {
        width = Infinity;
      } else {
        width = (drawn.widths[set] ?? Infinity) - PILL_FRAME;
      }
      const items = SET_CONTROLS[set]
        .map(id => this.doc.getElementById(id))
        .filter(node => node && this.isShown(node) && !node.hidden)
        .map(node => ({ id: node.id, width: this.widthOf(node.id) }));
      const gone = fold({ items, leave: order, width });
      for (const id of SET_CONTROLS[set]) {
        if (gone.has(id)) {
          this.leave(id, !!rule.hides);
        } else if (this.left.has(id)) {
          this.restore(id);
        }
      }
    }
    // A panel the rows no longer fit, past the column's width, snaps to
    // the column or to the rows' new narrowest.
    if (drawn.width > COLUMN_MAX_W && drawn.width < this.rowsMin) {
      this.win.SvalPanel?._applyPanelWidth();
    }
  }

  /**
   * @returns {number} The room Zero-G's pill has for the site controls
   *   beside the address at its narrowest (`sval-toolbar.css`, Zero-G).
   */
  zeroGRoom() {
    const pill = this.zeroGPill;
    const address = this.sets[SETS.ADDRESS];
    const least =
      parseFloat(
        this.win
          .getComputedStyle(address)
          .getPropertyValue("--sval-address-min-w")
      ) || 0;
    return pill.clientWidth - least - PILL_FRAME;
  }

  /**
   * Sends control `id` away: into »'s list, or out of sight where the site
   * menu reaches it.
   *
   * @param {string} id
   * @param {boolean} hides
   */
  leave(id, hides) {
    const node = this.doc.getElementById(id);
    if (!node || this.left.has(id)) {
      return;
    }
    this.left.set(id, this.widthOf(id));
    node.setAttribute("sval-left", hides ? "hidden" : "overflow");
    if (!hides) {
      const order = this.inPanel ? PANEL_ORDER : ROW_ORDER;
      const at = order.indexOf(id);
      const next = [...this.overflowList.children].find(
        other => order.indexOf(other.id) > at
      );
      this.overflowList.insertBefore(node, next ?? null);
    }
  }

  /**
   * Brings control `id` back to its place in its set.
   *
   * @param {string} id
   */
  restore(id) {
    const node = this.doc.getElementById(id);
    this.left.delete(id);
    if (!node) {
      return;
    }
    node.removeAttribute("sval-left");
    const set = this.homeOf(id);
    const order = this.membersOf(set);
    const target = this.targetOf(set);
    const next = order
      .slice(order.indexOf(id) + 1)
      .map(other => this.doc.getElementById(other))
      .find(other => other?.parentNode === target);
    if (set === SETS.TOOLS && !next) {
      target.insertBefore(node, this.navBar);
    } else {
      target.insertBefore(node, next ?? null);
    }
  }

  /**
   * Puts the address's loading line along the foot of the pill it stands
   * in: the row's one pill, or in the panel the field's own
   * (`sval-header.css`).
   */
  placeLoadLine() {
    const line = this.doc.getElementById("sval-load-line");
    if (!line) {
      return;
    }
    const home = this.inPanel
      ? this.doc.getElementById("urlbar-container")
      : this.pill;
    if (home && line.parentNode !== home) {
      home.append(line);
    }
  }

  /**
   * @param {string} id
   * @returns {string} The set control `id` stands in where the toolbar is.
   */
  homeOf(id) {
    if (id === SPLIT_BUTTON_ID && !this.inPanel) {
      return ROW_SPLIT_SET;
    }
    return Object.keys(SET_CONTROLS).find(name =>
      SET_CONTROLS[name].includes(id)
    );
  }

  /**
   * @param {string} set
   * @returns {string[]} The controls set `set` holds where the toolbar is,
   *   in order.
   */
  membersOf(set) {
    if (set === ROW_SPLIT_SET) {
      return [SPLIT_BUTTON_ID];
    }
    if (set === SETS.TOOLS && !this.inPanel) {
      return [];
    }
    return SET_CONTROLS[set];
  }

  /**
   * @param {Element} node
   * @returns {boolean} Whether `node` would show where it stands.
   */
  isShown(node) {
    return !node.hidden && node.getAttribute("collapsed") !== "true";
  }

  /** Notes the width of each control as it is drawn in its set. */
  measureShown() {
    for (const ids of Object.values(SET_CONTROLS)) {
      for (const id of ids) {
        const node = this.doc.getElementById(id);
        if (node && !this.left.has(id) && this.isShown(node)) {
          const width = this.outerWidth(node);
          if (width) {
            this.widths.set(id, width);
          }
        }
      }
    }
  }

  /**
   * @param {string} id
   * @returns {number} Control `id`'s width as last drawn in its set, or
   *   one circle for one not drawn there yet.
   */
  widthOf(id) {
    return this.widths.get(id) ?? CIRCLE;
  }

  /**
   * @param {Element} el
   * @returns {number} Its width with its inline margins.
   */
  outerWidth(el) {
    const { marginInlineStart, marginInlineEnd } =
      this.win.getComputedStyle(el);
    return (
      el.getBoundingClientRect().width +
      parseFloat(marginInlineStart) +
      parseFloat(marginInlineEnd)
    );
  }

  // ---------------------------------------------------------------- keys

  /**
   * The toolbar's keyboard order: each set is one stop in the Tab order,
   * and the arrow keys move between its controls, Home and End to its
   * first and last, as in Firefox's toolbars (`ToolbarKeyboardNavigator`).
   * The address is its field's own, and `#nav-bar` keeps Firefox's
   * navigation of its own buttons.
   */
  listenToKeys() {
    for (const root of [this.toolbar, this.records]) {
      root.addEventListener("keydown", event => this.onKeyDown(event));
      root.addEventListener("focusin", event => {
        const set = this.setOf(event.target);
        if (set && this.stopsOf(set).includes(event.target)) {
          this.current.set(set, event.target);
          this.drawTabStops();
        }
      });
    }
    /** @type {WeakMap<Element, Element>} Each set's control the Tab key lands on. */
    this.current = new WeakMap();
  }

  /**
   * @param {Element} node
   * @returns {Element|null} The set `node` stands in, where Sval's keys
   *   move the focus.
   */
  setOf(node) {
    if (node.closest?.("#nav-bar")) {
      return null;
    }
    const set = node.closest?.(".sval-set");
    return set?.dataset.set === SETS.ADDRESS ? null : (set ?? null);
  }

  /**
   * @param {Element} set
   * @returns {Element[]} The controls in `set` the keyboard reaches, in
   *   order: shown and enabled.
   */
  stopsOf(set) {
    return [
      ...set.querySelectorAll(
        ":is(toolbarbutton.sval-control, .sval-control[role='button'], .sval-live-cell, .sval-live-asks):not(#nav-bar *)"
      ),
    ].filter(
      node =>
        !node.disabled &&
        node.checkVisibility({ checkVisibilityCSS: true, flush: false })
    );
  }

  /** Gives each set one control in the Tab order. */
  drawTabStops() {
    for (const set of [...Object.values(this.sets), this.records]) {
      if (set.dataset.set === SETS.ADDRESS) {
        continue;
      }
      const stops = this.stopsOf(set);
      let current = this.current.get(set);
      if (!stops.includes(current)) {
        current = stops[0];
      }
      for (const node of set.querySelectorAll(
        ":is(.sval-control, .sval-live-cell, .sval-live-asks):not(#nav-bar *)"
      )) {
        if (node.getAttribute("role") === "group") {
          continue;
        }
        node.setAttribute("tabindex", node === current ? "0" : "-1");
      }
    }
  }

  /** @param {KeyboardEvent} event */
  onKeyDown(event) {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) {
      return;
    }
    const set = this.setOf(event.target);
    if (!set) {
      return;
    }
    const stops = this.stopsOf(set);
    const at = stops.indexOf(event.target);
    if (at < 0) {
      return;
    }
    const rtl = this.win.getComputedStyle(set).direction === "rtl";
    const column = this.toolbar.hasAttribute("sval-column");
    let next = rtl ? "ArrowLeft" : "ArrowRight";
    let previous = rtl ? "ArrowRight" : "ArrowLeft";
    if (column) {
      [next, previous] = ["ArrowDown", "ArrowUp"];
    }
    let to;
    switch (event.key) {
      case next:
        to = stops[at + 1];
        break;
      case previous:
        to = stops[at - 1];
        break;
      case "Home":
        to = stops[0];
        break;
      case "End":
        to = stops.at(-1);
        break;
      default:
        return;
    }
    event.preventDefault();
    if (to) {
      to.focus({ focusVisible: true });
    }
  }

  // ---------------------------------------------------------------- »

  /** Shows » while it holds a control that shows. */
  drawOverflow() {
    const holds = [...this.overflowList.children].some(node =>
      this.isShown(node)
    );
    this.sets[SETS.OVERFLOW].toggleAttribute("sval-empty", !holds);
    this.overflowButton.hidden = !holds;
  }

  /**
   * Opens » from its button.
   *
   * @param {Event} [event]
   * @returns {Promise<void>} Settles once » is open and its view shown.
   */
  openOverflow(event) {
    const panel = this.doc.getElementById(OVERFLOW_PANEL_ID);
    if (panel.state === "open") {
      return Promise.resolve();
    }
    panel.hidden = false;
    // `PanelMultiView` shows its view from its own `popupshown` listener,
    // which runs after one added here, and a caller's next step runs
    // between the two: one that closes » leaves `PanelMultiView` showing a
    // view it has already closed. Its `ViewShown` comes once the view is.
    const shown = new Promise(resolve =>
      panel.addEventListener("ViewShown", () => resolve(), { once: true })
    );
    lazy.PanelMultiView.openPopup(panel, this.overflowButton, {
      triggerEvent: event,
    });
    this.overflowButton.open = true;
    panel.addEventListener(
      "popuphidden",
      () => {
        this.overflowButton.open = false;
      },
      { once: true }
    );
    return shown;
  }

  // ---------------------------------------------------------------- panel

  /**
   * The footer's Favorites row holds the records while the toolbar is in
   * the panel, so it shows in a WebDriver client's window too, which has no
   * Favorites.
   */
  showRecordsRow() {
    const panel = this.win.SvalPanel;
    const bar = this.footerBar();
    const favorites = bar?.querySelector(":scope > .sval-favorites");
    if (!panel || !favorites) {
      return;
    }
    const none = panel.inMemory && !panel.isPrivate;
    bar.hidden = none && !this.inPanel;
    favorites.hidden = none;
  }

  /**
   * Follows the panel as it slides, hides and comes back, and the Launcher
   * as it floats the field and lets it go.
   */
  followPanel() {
    this.panelListener = new this.win.AbortController();
    const { signal } = this.panelListener;
    const settle = () => {
      // The hidden panel's corner and the window's buttons show only with
      // the panel at rest (`sval-toolbar.css`, hidden panel).
      this.container.toggleAttribute("sval-moving", this.panelMoving());
      this.settleField();
      this.placeCorner();
    };
    const observer = new this.win.MutationObserver(settle);
    observer.observe(this.container, {
      attributeFilter: ["sval-collapsed", "sval-reveal", "sval-overlay"],
    });
    observer.observe(this.win.gURLBar, { attributeFilter: [lazy.FLOATING] });
    signal.addEventListener("abort", () => {
      observer.disconnect();
      this.container.removeAttribute("sval-moving");
    });
    // A panel on the window's right moves with its edge.
    this.win.addEventListener("resize", () => this.placeCorner(), { signal });
    for (const type of ["transitionrun", "transitionend", "transitioncancel"]) {
      this.container.addEventListener(
        type,
        event => {
          if (event.target === this.container) {
            settle();
          }
        },
        { signal }
      );
    }
    settle();
  }

  /**
   * Holds the field in its row or lets it break out, for where the panel
   * is. A field that has broken out of its row is drawn in the top layer
   * (`UrlbarInput.#updateLayoutBreakoutDimensions`), where the panel's
   * slide does not move it, so it is held while the panel moves or is
   * hidden, unless the Launcher floats it over the page.
   */
  settleField() {
    const urlbar = this.win.gURLBar;
    if (urlbar.hasAttribute(lazy.FLOATING)) {
      this.floating = false;
    }
    // Zero-G's field stands on the page, which stays as the panel hides.
    const hidden =
      !this.zeroG &&
      this.container.hasAttribute("sval-collapsed") &&
      this.container.getAttribute("sval-reveal") !== "shown";
    const floats = this.floating || urlbar.hasAttribute(lazy.FLOATING);
    this.holdField(!floats && (hidden || this.panelMoving()));
  }

  /** @returns {boolean} Whether the panel is sliding in or out. */
  panelMoving() {
    return this.container
      .getAnimations()
      .some(animation => animation.transitionProperty === "transform");
  }

  /**
   * Has the field measure its box again for its breakout. Firefox measures
   * it as the field connects and as the window resizes
   * (`UrlbarInput.#updateLayoutBreakoutDimensions`), and the column draws
   * it in a box of another size with no resize. A held field measures as
   * it is let go.
   */
  remeasureField() {
    if (this.fieldHeld) {
      return;
    }
    this.win.gURLBar.incrementBreakoutBlockerCount();
    this.win.gURLBar.decrementBreakoutBlockerCount();
  }

  /** @param {boolean} held */
  holdField(held) {
    if (held === this.fieldHeld) {
      return;
    }
    this.fieldHeld = held;
    if (held) {
      this.win.gURLBar.incrementBreakoutBlockerCount();
    } else {
      this.win.gURLBar.decrementBreakoutBlockerCount();
    }
  }

  /**
   * Lets the field break out of its row for the Launcher, and settles once
   * it has. Firefox also takes the breakout down for a moment as the
   * window resizes (`UrlbarInput.#updateLayoutBreakoutDimensions`), and
   * holds it down while a modal dialog shows, so the wait is bounded: past
   * it, the Launcher opens as it does wherever the field can't float.
   *
   * @returns {Promise<void>|null}
   */
  whenFloatable() {
    const urlbar = this.win.gURLBar;
    if (!this.inPanel || urlbar.hasAttribute("breakout")) {
      return null;
    }
    this.floating = true;
    this.holdField(false);
    return new Promise(resolve => {
      // The Launcher floats the field, or opens it in place, as soon as
      // this settles, so the field is the panel's to hold again.
      const done = () => {
        observer.disconnect();
        this.win.clearTimeout(timer);
        this.floating = false;
        if (this.container) {
          this.settleField();
        }
        resolve();
      };
      const observer = new this.win.MutationObserver(() => {
        if (urlbar.hasAttribute("breakout")) {
          done();
        }
      });
      observer.observe(urlbar, { attributeFilter: ["breakout"] });
      const timer = this.win.setTimeout(done, BREAKOUT_WAIT_MS);
    });
  }

  /**
   * @returns {object} The layout for the panel's width, and that width.
   */
  measureLayout() {
    const natural = {};
    const min = {};
    for (const set of TOP_SETS) {
      const widths = this.measure(set);
      if (widths) {
        natural[set] = widths.natural;
        min[set] = widths.min;
      }
    }
    const width = this.container.getBoundingClientRect().width;
    const records = this.measure("records");
    if (records) {
      natural.records = records.natural;
    }
    this.rowsMin = rowsMinWidth(natural, min, this.zeroG);
    // The panel's own labelled rows show their icons alone while the panel
    // is too narrow for their labels (`sval-toolbar.css`).
    this.container.toggleAttribute(
      "sval-short-labels",
      width < this.labelledRowsWidth(width, records?.min ?? 0)
    );
    return {
      ...layout({
        width,
        macos: AppConstants.platform === "macosx",
        natural,
        min,
        zeroG: this.zeroG,
      }),
      width,
      natural,
    };
  }

  /**
   * The narrowest panel whose own labelled rows show their labels whole:
   * New tab and New group, which share their row equally, and Favorites
   * beside the records at their narrowest. Measured as rows lay them out,
   * which the column does not, and kept for the column.
   *
   * @param {number} width The panel's width.
   * @param {number} recordsMin The records' set at its narrowest.
   * @returns {number}
   */
  labelledRowsWidth(width, recordsMin) {
    // The panel's own 48px layout (`sval-panel.css`) follows its width
    // before the toolbar draws its column.
    if (width <= COLUMN_MAX_W) {
      return this.labelledWidth ?? 0;
    }
    // A button's width with its label's text whole, read while the text
    // fits: a button whose label is cut short can be squeezed past its
    // own padding and icon too.
    const range = this.doc.createRange();
    const whole = el => {
      const label = el.querySelector(":scope > .sval-label");
      range.selectNodeContents(label);
      const words = range.getBoundingClientRect().width;
      if (words <= label.clientWidth + 1) {
        this.labelWidths.set(
          el.className,
          el.getBoundingClientRect().width - label.clientWidth + words
        );
      }
      return this.labelWidths.get(el.className) ?? 0;
    };
    const inner = el => {
      const style = this.win.getComputedStyle(el);
      return (
        el.clientWidth -
        parseFloat(style.paddingInlineStart) -
        parseFloat(style.paddingInlineEnd)
      );
    };
    let need = 0;
    const header = this.container.querySelector(".sval-panel-header");
    const buttons = header?.querySelectorAll(":scope > .sval-newtab") ?? [];
    if (buttons.length) {
      const gap = parseFloat(this.win.getComputedStyle(header).columnGap);
      need =
        width -
        inner(header) +
        buttons.length * Math.max(...Array.from(buttons, whole)) +
        (buttons.length - 1) * gap;
    }
    const bar = this.records.parentElement;
    const favorites = bar?.querySelector(":scope > .sval-favorites");
    if (favorites && !favorites.hidden) {
      need = Math.max(need, width - inner(bar) + whole(favorites) + recordsMin);
    }
    this.labelledWidth = Math.ceil(need);
    return this.labelledWidth;
  }

  /**
   * A set's width with every control it holds, and with only the controls
   * that never leave it; null for a set with nothing to show, as the
   * private badge outside a private window.
   *
   * @param {string} set
   * @returns {{natural: number, min: number}|null}
   */
  measure(set) {
    const area = this.sets[set];
    if (set === SETS.SHIELD) {
      // Apart from the address in the column alone, which has no rows.
      return null;
    }
    if (set === SETS.OVERFLOW) {
      return this.left.size
        ? { natural: PILL_FRAME + CIRCLE, min: PILL_FRAME + CIRCLE }
        : null;
    }
    if (set === SETS.ADDRESS) {
      // The address takes its row's whole width and gives up nothing; it
      // needs its own narrowest width (`sval-toolbar.css`).
      const least =
        parseFloat(
          this.win
            .getComputedStyle(area)
            .getPropertyValue("--sval-address-min-w")
        ) || 0;
      return { natural: least, min: least };
    }
    const leave = SET_LEAVE[set]?.leave ?? [];
    let items = 0;
    let kept = 0;
    let shown = 0;
    const ids = [...SET_CONTROLS[set]];
    if (set === SETS.TOOLS) {
      for (const node of this.navBar.querySelector(
        "#nav-bar-customization-target"
      )?.children ?? []) {
        ids.push(node.id);
      }
    }
    for (const id of ids) {
      const node = this.doc.getElementById(id);
      if (!node || !this.isShown(node)) {
        continue;
      }
      const w = this.left.has(id) ? this.left.get(id) : this.outerWidth(node);
      items += w;
      shown++;
      if (!leave.includes(id) && !CustomizableUI.isWebExtensionWidget(id)) {
        kept += w;
      }
    }
    // The frames are the stylesheet's for a set in a row, whatever the
    // layout draws now: what the layout reads must not hang on what it
    // drew, or a width at a boundary would flip between two layouts.
    const frame = set === SETS.BADGE ? 0 : PILL_FRAME;
    if (set === SETS.WINDOW) {
      const buttons = area.querySelector(
        ":scope > .titlebar-buttonbox-container"
      );
      // The box with its margins, as a row lays it out, which the column
      // does not. The container is no measure: a wrapped window row
      // stretches it across the row.
      const titlebar = buttons?.querySelector(":scope > .titlebar-buttonbox");
      if (titlebar && !this.toolbar.hasAttribute("sval-column")) {
        this.buttonsWidth = this.outerWidth(titlebar);
      }
      const buttonsWidth = this.buttonsWidth ?? 0;
      const toggle = PILL_FRAME + items;
      return {
        natural: WINDOW_START + buttonsWidth + BUTTONS_GAP + toggle,
        min: WINDOW_START + Math.max(buttonsWidth, toggle),
      };
    } else if (!shown) {
      return null;
    }
    // A set none of whose controls stay can give up all of them, and its
    // pill.
    return { natural: items + frame, min: kept ? kept + frame : 0 };
  }

  /**
   * Stands Privacy and Security in a circle of its own above the address
   * while the panel is the column, and back at the address's start in
   * rows. Its button keeps its listeners and its prompts' anchor as it
   * moves.
   *
   * @param {boolean} apart
   */
  placeShield(apart) {
    const slot = this.sets[SETS.SHIELD];
    const shield = this.doc.getElementById(PROTECTION_BUTTON_ID);
    if (!shield || (shield.parentNode === slot) === apart) {
      return;
    }
    if (apart) {
      this.shieldHome = { parent: shield.parentNode, next: shield.nextSibling };
      slot.append(shield);
    } else if (this.shieldHome) {
      this.shieldHome.parent.insertBefore(shield, this.shieldHome.next);
    }
  }

  /**
   * Draws a layout as attributes `sval-toolbar.css` lays out by, or takes
   * them away for null: the column, the joined pill, the Launcher key, and
   * the breaks that end a row.
   *
   * @param {import("SvalToolbarLayout.sys.mjs").Layout|null} drawn
   */
  draw(drawn) {
    const wasColumn = !!this.drawn?.column;
    this.drawn = drawn;
    const toolbar = this.toolbar;
    toolbar.toggleAttribute("sval-column", !!drawn?.column);
    if (wasColumn !== !!drawn?.column) {
      this.remeasureField();
    }
    // On the panel too, for the footer's records, which stand outside the
    // toolbar's box.
    this.container?.toggleAttribute("sval-column", !!drawn?.column);
    // In Zero-G the shield stays in the pill with the address.
    this.placeShield(!!drawn?.column && !this.zeroG);
    toolbar.toggleAttribute("sval-joined", !!drawn?.joined);
    toolbar.toggleAttribute("sval-window-wrapped", !!drawn?.windowWrapped);
    toolbar.toggleAttribute("sval-no-key", !!drawn && !drawn.key);
    const ends = new Set((drawn?.rows ?? []).map(row => row.at(-1)));
    for (const [set, el] of Object.entries(this.breaks)) {
      el.toggleAttribute("sval-row-end", ends.has(set));
    }
    // A row's sets stand in its order, each followed by its break, wherever
    // they stand in the toolbar's own: Page joins Navigation's row.
    const placed = (drawn?.rows ?? []).flat();
    for (const set of TOP_SETS) {
      const at = placed.indexOf(set);
      for (const el of [this.sets[set], this.breaks[set]]) {
        if (!el) {
          continue;
        }
        if (!drawn || drawn.column) {
          el.style.removeProperty("order");
        } else if (at < 0) {
          // Not in a row: after them all, where it takes no room.
          el.style.order = 2 * TOP_SETS.length;
        } else {
          el.style.order = 2 * at + (el === this.sets[set] ? 0 : 1);
        }
      }
    }
    // A set with nothing to show takes no room: in rows, one not in this
    // window, as the private badge outside a private window, or one the
    // layout gives no width; in the column, one showing nothing, since
    // nothing comes back there.
    for (const set of [...TOP_SETS, "records"]) {
      const area = this.sets[set];
      if (this.zeroG && ZERO_G_SETS.includes(set)) {
        // Zero-G's pill, outside the rows, draws what each shows.
        area.removeAttribute("sval-empty");
        area.style.removeProperty("order");
        area.style.removeProperty("flex-basis");
        area.removeAttribute("sval-sized");
        continue;
      }
      const target = area.querySelector(":scope > .sval-set-target");
      const showing =
        set === SETS.SHIELD
          ? !!area.querySelector(`#${PROTECTION_BUTTON_ID}`)
          : !target ||
            [...target.children].some(
              node => this.isShown(node) && !node.hasAttribute("sval-left")
            );
      area.toggleAttribute(
        "sval-empty",
        !!drawn &&
          (drawn.column
            ? !showing
            : !(set in drawn.natural) || drawn.widths[set] === 0)
      );
      let w = 0;
      if (drawn && !drawn.column && set in SET_LEAVE) {
        w = set === "records" ? drawn.natural.records : drawn.widths[set];
      }
      if (w) {
        area.style.flexBasis = `${w}px`;
      } else {
        area.style.removeProperty("flex-basis");
      }
      area.toggleAttribute("sval-sized", !!w);
    }
    this.placeCorner();
  }

  /** A click on the address floats the Launcher over the page. */
  listenToAddress() {
    const urlbar = this.win.gURLBar;
    if (!urlbar) {
      return;
    }
    this.addressListener = new this.win.AbortController();
    urlbar.addEventListener(
      "mousedown",
      event => {
        // The shield, the engine's button and the search's switch do their
        // own thing. Anywhere else the field floats, focused or not: its
        // own view never opens in place here.
        if (
          event.button !== 0 ||
          urlbar.hasAttribute(lazy.FLOATING) ||
          event.target.closest?.(
            `#${PROTECTION_BUTTON_ID}, #${FLIP_ID}, .searchmode-switcher`
          )
        ) {
          return;
        }
        event.preventDefault();
        event.stopPropagation();
        const open = () =>
          lazy.SvalLauncher.open(this.win, { floating: true, event });
        const wait = this.whenFloatable();
        if (wait) {
          wait.then(open);
        } else {
          open();
        }
      },
      { capture: true, signal: this.addressListener.signal }
    );
  }

  /**
   * What stands in for the hidden panel: in the page's corner on its side,
   * the window's buttons and the panel's toggle, with the chip after them
   * while a device is in use; and the page's loading line.
   */
  startHidden() {
    const doc = this.doc;
    const browser = doc.getElementById("browser");
    const corner = doc.createXULElement("hbox");
    corner.id = CORNER_ID;
    corner.setAttribute("role", "group");
    corner.setAttribute("align", "center");
    /** @type {Element[]} The groups that hold the window's buttons. */
    this.corners = [corner];
    const pill = doc.createXULElement("hbox");
    pill.className = "sval-corner-pill";
    pill.setAttribute("align", "center");
    // The window's buttons stand where their box is shown, as in each of
    // Firefox's titlebars (`titlebar-items.inc.xhtml`).
    const buttons = this.navBar.querySelector(
      ":scope > .titlebar-buttonbox-container"
    );
    if (buttons) {
      pill.append(buttons.cloneNode(true));
      // Windows and most GTK layouts keep them at the window's other side,
      // where a pill of their own holds them in Zero-G (`sval-toolbar.css`,
      // the window's buttons in Zero-G).
      if (AppConstants.platform !== "macosx") {
        const own = doc.createXULElement("hbox");
        own.id = WINDOW_CORNER_ID;
        own.className = "sval-corner-pill";
        own.setAttribute("role", "group");
        this.corners.push(own);
        own.append(buttons.cloneNode(true));
        browser.append(own);
      }
    }
    this.nameCorners();
    // The panel's toggle while the panel is hidden, pressed as that toggle
    // is, wearing the window's Workspace as the panel's switcher does
    // (`nameCorner`).
    const toggle = doc.createElementNS(HTML_NS, "button");
    toggle.id = CORNER_BUTTON_ID;
    toggle.className = "sval-control";
    toggle.setAttribute("aria-pressed", "false");
    const tile = doc.createElementNS(HTML_NS, "span");
    tile.className = "sval-switcher-emoji sval-corner-tile";
    const name = doc.createElementNS(HTML_NS, "span");
    name.className = "sval-corner-name";
    // Zero-G's toggle wears the panel's own toggle's icon in their place.
    const icon = doc.createElementNS(HTML_NS, "span");
    icon.className = "sval-corner-icon";
    toggle.append(tile, name, icon);
    toggle.addEventListener("click", () => this.win.SvalPanel?.toggleVisible());
    this.cornerToggle = toggle;
    // The switcher may have drawn the Workspace before the corner was built,
    // as a window that opens on a tree already loaded draws it, and names
    // the corner from then on (`SvalPanel._renderSwitcher`).
    const switcher = this.container?.querySelector(".sval-switcher");
    this.nameCorner(
      switcher?.querySelector(":scope > .sval-switcher-emoji") ?? null,
      switcher?.querySelector(":scope > .sval-switcher-name")?.textContent ?? ""
    );
    pill.append(toggle);
    const chip = doc.createElementNS(HTML_NS, "button");
    chip.id = CHIP_ID;
    chip.hidden = true;
    chip.addEventListener("click", () => {
      lazy.SvalPanelReveal.show(this.win, { instant: false });
      this.doc
        .querySelector(`#${LIVE_ID} .sval-live-cell`)
        ?.focus({ focusVisible: true });
    });
    this.chip = chip;
    corner.append(pill, chip);
    const line = lazy.SvalLoadLine.create(doc);
    line.id = PAGE_LINE_ID;
    browser.append(corner, line);
    this.followToggleFocus(toggle);
    this.lifetime.add(
      lazy.SvalLoadLine.follow(
        this.win,
        line,
        () => lazy.SvalTabBrowser.of(this.win).selectedTab
      )
    );
    const cells = this.doc.querySelector(`#${LIVE_ID} .sval-live-cells`);
    if (cells) {
      const observer = new this.win.MutationObserver(() => this.drawHidden());
      observer.observe(cells, {
        attributes: true,
        attributeFilter: ["sval-live"],
        childList: true,
      });
      this.lifetime.add(() => observer.disconnect());
    }
    this.drawHidden();
  }

  /**
   * Keeps the keyboard on the panel's toggle as the panel hides and shows:
   * the toggle that goes away hands focus to the one that takes its place,
   * which stands where it stood.
   *
   * @param {Element} cornerToggle
   */
  followToggleFocus(cornerToggle) {
    const container = this.container;
    // Slid in over the page, the hidden panel takes the corner's place.
    const isHidden = () =>
      container.hasAttribute("sval-collapsed") &&
      container.getAttribute("sval-reveal") !== "shown";
    let hidden = isHidden();
    const observer = new this.win.MutationObserver(() => {
      const now = isHidden();
      // The corner shows once the panel has slid out (`sval-toolbar.css`,
      // hidden panel), and its toggle takes the keyboard then.
      if (now === hidden || (now && this.panelMoving())) {
        return;
      }
      hidden = now;
      const panelToggle = this.doc.getElementById(PANEL_BUTTON_ID);
      const [from, to] = now
        ? [panelToggle, cornerToggle]
        : [cornerToggle, panelToggle];
      if (from && to && this.doc.activeElement === from && this.inPanel) {
        to.focus({ focusVisible: true });
      }
    });
    observer.observe(container, {
      attributeFilter: ["sval-collapsed", "sval-moving", "sval-reveal"],
    });
    this.lifetime.add(() => observer.disconnect());
  }

  /**
   * Names the hidden panel's toggle for the window's Workspace: its tile,
   * as the panel's switcher draws it, and its name.
   *
   * @param {?Element} tile The switcher's tile, or null for none yet.
   * @param {string} label The Workspace's name.
   */
  nameCorner(tile, label) {
    const toggle = this.cornerToggle;
    if (!toggle) {
      return;
    }
    const shown = toggle.querySelector(".sval-corner-tile");
    if (tile) {
      const copy = tile.cloneNode(true);
      copy.classList.add("sval-corner-tile");
      copy.removeAttribute("id");
      shown.replaceWith(copy);
    }
    toggle.querySelector(".sval-corner-name").textContent = label;
    const named = label
      ? text("toolbar-show-panel-named", { name: label })
      : text("toolbar-show-panel");
    toggle.setAttribute("aria-label", named);
    toggle.setAttribute("title", named);
  }

  /**
   * Puts the hidden panel's corner at the height of the panel's own window
   * row, so the toggle keeps its line as the panel hides and shows, and
   * the window's buttons keep their gap before it. Across, the corner
   * stands at the window's edge on the panel's side (`sval-toolbar.css`).
   */
  placeCorner() {
    const corner = this.doc.getElementById(CORNER_ID);
    const shownToggle = this.doc.getElementById(PANEL_BUTTON_ID);
    if (!this.container || !shownToggle || !corner?.checkVisibility()) {
      this.clearCorner();
      return;
    }
    const cornerIcon = this.zeroG ? ".sval-corner-icon" : ".sval-corner-tile";
    const iconOf = el =>
      el
        .querySelector(`:scope > :is(.toolbarbutton-icon, ${cornerIcon})`)
        .getBoundingClientRect();
    const buttonsIn = el =>
      el?.querySelector(":scope > .titlebar-buttonbox-container");
    const style = this.win.getComputedStyle(corner);
    const middle = rect => rect.top + rect.height / 2;
    const rtl = this.win.getComputedStyle(this.container).direction === "rtl";
    // How far the window's buttons stand before the toggle on its line, or
    // null where they stand elsewhere or show nothing.
    const lead = (buttons, icon) => {
      const rect = buttons?.getBoundingClientRect();
      if (
        !rect?.width ||
        Math.abs(rect.bottom + rect.top - icon.bottom - icon.top) > 1
      ) {
        return null;
      }
      const space = rtl ? rect.left - icon.right : icon.left - rect.right;
      return space >= 0 ? space : null;
    };
    const shownIcon = iconOf(shownToggle);
    const shownLead = lead(buttonsIn(this.sets[SETS.WINDOW]), shownIcon);
    const cornerToggle = this.doc.getElementById(CORNER_BUTTON_ID);
    const cornerButtons = buttonsIn(corner.querySelector(".sval-corner-pill"));
    const cornerLead = lead(cornerButtons, iconOf(cornerToggle));
    if (shownLead !== null && cornerLead !== null) {
      const gap = parseFloat(
        this.win.getComputedStyle(cornerButtons).marginInlineEnd
      );
      cornerButtons.style.marginInlineEnd = `${gap + shownLead - cornerLead}px`;
    }
    // The corner stands at the window's edge on the panel's side
    // (`sval-toolbar.css`), at the height the toggle stood.
    const icon = iconOf(cornerToggle);
    corner.style.top = `${parseFloat(style.top) + middle(shownIcon) - middle(icon)}px`;
    this.clearCorner();
  }

  /**
   * Keeps Zero-G's pill clear of the hidden panel's corner, which stands
   * over the page's top on the panel's side, and of the window's buttons in
   * a pill of their own at the other: the pill's start on each side stays
   * past the end of what stands there (`sval-toolbar.css`, Zero-G).
   */
  clearCorner() {
    const pill = this.zeroGPill;
    if (!pill) {
      return;
    }
    let left = 0;
    let right = 0;
    for (const id of [CORNER_ID, WINDOW_CORNER_ID]) {
      const corner = this.doc.getElementById(id);
      if (!this.zeroG || !corner?.checkVisibility()) {
        continue;
      }
      const rect = corner.getBoundingClientRect();
      const page = pill.parentNode.getBoundingClientRect();
      if (rect.left + rect.right < page.left + page.right) {
        left = Math.max(0, rect.right - page.left);
      } else {
        right = Math.max(0, page.right - rect.left);
      }
    }
    pill.style.setProperty("--sval-zero-g-clear-left", `${left}px`);
    pill.style.setProperty("--sval-zero-g-clear-right", `${right}px`);
  }

  /**
   * Draws the chip for the devices in use, one glyph each, with the same
   * name the cells carry.
   */
  drawHidden() {
    const chip = this.chip;
    if (!chip) {
      return;
    }
    const cells = this.doc.querySelector(`#${LIVE_ID} .sval-live-cells`);
    // Zero-G's pill shows the devices in use itself.
    const live =
      this.inPanel && !this.zeroG && !!cells?.hasAttribute("sval-live");
    chip.hidden = !live;
    if (!live) {
      chip.replaceChildren();
      this.placeCorner();
      return;
    }
    const kinds = [];
    const glyphs = [];
    for (const cell of cells.querySelectorAll(".sval-live-cell")) {
      kinds.push(cell.dataset.kind);
      for (const glyph of cell.children) {
        glyphs.push(glyph.cloneNode(true));
      }
    }
    chip.replaceChildren(...glyphs);
    const names = kinds.map((kind, i) =>
      text(i ? "toolbar-device-later" : "toolbar-device-first", { kind })
    );
    const list = new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
      type: "conjunction",
    });
    const label = text("toolbar-devices-in-use", {
      devices: list.format(names),
    });
    chip.setAttribute("aria-label", label);
    chip.title = label;
    // A chip before the toggle, as in a right-to-left window, moves it.
    this.placeCorner();
  }
}
