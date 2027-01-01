/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The page menu: the menu a right-click in a page opens, built from item
 * data with `SvalMenu` into the `#contentAreaContextMenu` popup a browser
 * window and an extension's sidebar hold.
 *
 * The ContextMenu actors stay underneath. `ContextMenuParent` opens the
 * popup by its id and leaves what the page said about the click on
 * `nsContextMenu.contentData`; an `nsContextMenu` made as the menu opens
 * reads it, and its methods are the items' actions.
 *
 * Firefox's modules reach into the menu by element id, so every item keeps
 * Firefox's id: the menus API puts extensions' items after
 * `#context-sep-navigation` for a menu an extension asked for
 * (`ext-menus.js`), `InlineSpellCheckerUI` puts its suggestions before
 * `#spell-add-to-dictionary` and the dictionaries before
 * `#spell-language-separator`, and the address bar's reload and stop
 * tooltips are keyed by id (`DynamicShortcutTooltip`).
 *
 * Every item is drawn once as the window parses, so its element is there
 * before the menu first opens, and drawn again in place each time it opens.
 * The order is: draw the items, add what other modules add (spelling,
 * extensions), then the separators are tidied, since the menus API tidies
 * them again through `showHideSeparators` once it adds its own.
 */

import { AppConstants } from "resource://gre/modules/AppConstants.sys.mjs";
import {
  SvalMenu,
  MENU_ID_ATTR,
  tidySeparators,
} from "moz-src:///browser/components/sval/SvalMenu.sys.mjs";
import { iconURL } from "moz-src:///browser/components/sval/SvalIcons.sys.mjs";
import {
  MARKUP_KEY,
  STYLE_KEY,
} from "moz-src:///browser/components/sval/SvalKeys.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  BrowserUtils: "resource://gre/modules/BrowserUtils.sys.mjs",
  DevToolsShim: "chrome://devtools-startup/content/DevToolsShim.sys.mjs",
  IMAGE_ONLY_PROTOCOLS: "chrome://browser/content/nsContextMenu.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  ScreenshotsUtils:
    "moz-src:///browser/components/screenshots/ScreenshotsUtils.sys.mjs",
  ShortcutUtils: "resource://gre/modules/ShortcutUtils.sys.mjs",
  SearchService: "moz-src:///toolkit/components/search/SearchService.sys.mjs",
  SearchUIUtils: "moz-src:///browser/components/search/SearchUIUtils.sys.mjs",
  SearchUtils: "moz-src:///toolkit/components/search/SearchUtils.sys.mjs",
  SvalAgentRouting:
    "moz-src:///browser/components/sval/SvalAgentRouting.sys.mjs",
  SvalEmailMenu: "moz-src:///browser/components/sval/SvalEmailMenu.sys.mjs",
  SvalFavorites: "moz-src:///browser/components/sval/SvalFavorites.sys.mjs",
  SvalFirefox: "moz-src:///browser/components/sval/SvalFirefox.sys.mjs",
  SvalIsolatedTabs:
    "moz-src:///browser/components/sval/SvalIsolatedTabs.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalMarkupUI: "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs",
  SvalQuickPeek: "moz-src:///browser/components/sval/SvalQuickPeek.sys.mjs",
  SvalSiteStylePanel:
    "moz-src:///browser/components/sval/SvalSiteStylePanel.sys.mjs",
  TranslationsParent: "resource://gre/actors/TranslationsParent.sys.mjs",
  TranslationsUtils:
    "chrome://global/content/translations/TranslationsUtils.mjs",
  WebsiteFilter: "resource:///modules/policies/WebsiteFilter.sys.mjs",
});

/**
 * Asked for at each use: the service drops its bundles when Sval's language
 * changes (`nsStringBundleService::Observe`), and one held from before
 * keeps the language it was read in.
 *
 * @returns {nsIStringBundle}
 */
const browserBundle = () =>
  Services.strings.createBundle("chrome://browser/locale/browser.properties");

export const PAGE_MENU_ID = "contentAreaContextMenu";

const ROLES_CSS = "chrome://browser/content/sval/sval-roles.css";

/** Sval's items, by id. */
export const QUICK_PEEK_LINK_ITEM_ID = "sval-context-quick-peek-link";
export const PEEK_LINK_ITEM_ID = "sval-context-peek-link";
export const LINK_WORKSPACE_MENU_ID = "sval-context-open-link-workspace";
export const LINK_ISOLATED_ITEM_ID = "sval-context-open-link-isolated";
export const FAVORITE_LINK_ITEM_ID = "sval-context-favorite-link";
export const EMAIL_ITEM_ID = "sval-context-email";
export const STYLE_CONTEXT_ITEM_ID = "sval-context-site-style";
export const MARKUP_CONTEXT_ITEM_ID = "sval-context-markup";

/** How many characters of the selection Search names in its label. */
const SEARCH_LABEL_CHARS = 15;

/** The speeds Speed offers, by item id. */
const SPEEDS = [
  ["context-media-playbackrate-050x", 0.5, "slow"],
  ["context-media-playbackrate-100x", 1.0, "normal"],
  ["context-media-playbackrate-125x", 1.25, "fast"],
  ["context-media-playbackrate-150x", 1.5, "faster"],
  ["context-media-playbackrate-200x", 2.0, "fastest"],
];

const IS_MAC = AppConstants.platform == "macosx";

/**
 * @param {string} id The element's id, and the item's.
 * @param {object} [item]
 * @returns {object} an item whose element carries `id`.
 */
function entry(id, item = {}) {
  return { ...item, id, attributes: { ...item.attributes, id } };
}

/**
 * @param {string} id
 * @returns {object} a separator, shown between two items that show.
 */
function line(id) {
  return { ...entry(id), type: "separator" };
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win` is a browser window, which has Sval's own
 *   items and keys; an extension's sidebar has neither.
 */
function isBrowserWindow(win) {
  return (
    win.document.documentElement.getAttribute("windowtype") ==
    "navigator:browser"
  );
}

/**
 * @param {Document} doc
 * @param {string} id A `<key>`'s id.
 * @returns {{id: string}|undefined} the key an item names, where `doc` has it:
 *   `MozMenuItem` logs an error for a key it cannot find.
 */
function keyIn(doc, id) {
  return doc.getElementById(id) ? { id } : undefined;
}

/**
 * What the menu shows for the click `menu` describes: the facts the items'
 * rules share. Null draws every item hidden.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`.
 * @returns {?object}
 */
function contextOf(win, menu) {
  if (!menu) {
    return null;
  }
  const onMedia = !!(menu.onVideo || menu.onAudio);
  const onPage = !(
    menu.isContentSelected ||
    menu.onLink ||
    menu.onImage ||
    menu.onCanvas ||
    menu.onVideo ||
    menu.onAudio ||
    menu.onTextInput ||
    win.browsingContext.isDocumentPiP
  );
  const target = menu.target ?? {};
  const fullscreen = !!target.ownerDocument?.fullscreen;
  const mediaError =
    onMedia &&
    (target.error != null || target.networkState == target.NETWORK_NO_SOURCE);
  const pdf = menu.pdfStates ?? null;
  const filePickers =
    Services.policies.status !== Services.policies.ACTIVE ||
    Services.policies.isAllowed("filepickers");
  const contentType = menu.browser.documentContentType;
  const isText =
    !!contentType && lazy.BrowserUtils.mimeTypeIsTextBased(contentType);
  const onViewSource =
    !!menu.browser.browsingContext.currentWindowGlobal?.documentURI?.schemeIs(
      "view-source"
    );
  return {
    onMedia,
    onPage,
    target,
    fullscreen,
    mediaError,
    pdf,
    inPdfEditor: !!pdf?.isEditing,
    inPagesEditor: !!pdf?.hasSelectedPages,
    filePickers,
    isText,
    onViewSource,
    browserWindow: isBrowserWindow(win),
  };
}

/**
 * Whether a `mailto:` link opens in a web mail site the person chose, which
 * Firefox offers to open like any link.
 *
 * @returns {boolean}
 */
function mailtoOpensInBrowser() {
  const handler = Cc["@mozilla.org/uriloader/external-protocol-service;1"]
    .getService(Ci.nsIExternalProtocolService)
    .getProtocolHandlerInfo("mailto");
  return (
    !handler.alwaysAskBeforeHandling &&
    handler.preferredAction == Ci.nsIHandlerInfo.useHelperApp &&
    handler.preferredApplicationHandler instanceof Ci.nsIWebHandlerApp
  );
}

/**
 * Back, Forward, Reload and Stop.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function navigationItems(win, menu, ctx) {
  const doc = win.document;
  const shown = !!ctx && ctx.onPage && menu.inTabBrowser;
  const stopped =
    shown &&
    win.XULBrowserWindow.stopCommand.getAttribute("disabled") == "true";
  const back = {
    hidden: !shown,
    attributes: { command: "Browser:BackOrBackDuplicate" },
  };
  const forward = {
    hidden: !shown,
    attributes: { command: "Browser:ForwardOrForwardDuplicate" },
  };
  const reload = {
    hidden: !shown || !stopped,
    attributes: { command: "Browser:ReloadOrDuplicate" },
  };
  const stop = {
    hidden: !shown || stopped,
    attributes: { command: "Browser:Stop" },
  };
  // macOS shows them as text items, with their keys. Elsewhere they are a
  // row of icons, and each names its key in its tooltip.
  if (IS_MAC) {
    return [
      entry("context-back", {
        ...back,
        l10n: { id: "main-context-menu-back-mac" },
        key: keyIn(doc, "goBackKb"),
      }),
      entry("context-forward", {
        ...forward,
        l10n: { id: "main-context-menu-forward-mac" },
        key: keyIn(doc, "goForwardKb"),
      }),
      entry("context-reload", {
        ...reload,
        l10n: { id: "main-context-menu-reload-mac" },
        key: keyIn(doc, "key_reload"),
        attributes: {
          ...reload.attributes,
          tooltip: "dynamic-shortcut-tooltip",
        },
      }),
      entry("context-stop", {
        ...stop,
        l10n: { id: "main-context-menu-stop-mac" },
        key: keyIn(doc, "key_stop"),
        attributes: { ...stop.attributes, tooltip: "dynamic-shortcut-tooltip" },
      }),
    ];
  }
  const shortcut = id => {
    const key = doc.getElementById(id);
    return key ? lazy.ShortcutUtils.prettifyShortcut(key) : "";
  };
  return [
    entry("context-navigation", {
      type: "group",
      hidden: !shown,
      items: [
        entry("context-back", {
          ...back,
          icon: iconURL("back"),
          attributes: { ...back.attributes, mirror: "" },
          l10n: {
            id: "main-context-menu-back-2",
            args: { shortcut: shown ? shortcut("goBackKb") : "" },
          },
        }),
        entry("context-forward", {
          ...forward,
          icon: iconURL("forward"),
          attributes: { ...forward.attributes, mirror: "" },
          l10n: {
            id: "main-context-menu-forward-2",
            args: { shortcut: shown ? shortcut("goForwardKb") : "" },
          },
        }),
        entry("context-reload", {
          ...reload,
          icon: iconURL("reload"),
          l10n: { id: "main-context-menu-reload" },
          attributes: {
            ...reload.attributes,
            mirror: "",
            tooltip: "dynamic-shortcut-tooltip",
          },
        }),
        entry("context-stop", {
          ...stop,
          icon: iconURL("stop"),
          l10n: { id: "main-context-menu-stop" },
          attributes: {
            ...stop.attributes,
            tooltip: "dynamic-shortcut-tooltip",
          },
        }),
      ],
    }),
  ];
}

/**
 * View-source's own items.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function viewSourceItems(win, menu, ctx) {
  const shown = !!ctx?.onViewSource;
  const bundle = shown
    ? win.gViewSourceUtils.getPageActor(menu.browser).bundle
    : null;
  const label = name => bundle?.GetStringFromName(`context_${name}_label`);
  return [
    entry("context-viewsource-goToLine", {
      hidden: !shown,
      label: label("goToLine"),
      attributes: {
        accesskey: bundle?.GetStringFromName("context_goToLine_accesskey"),
      },
      run: m =>
        win.gViewSourceUtils.getPageActor(m.browser).promptAndGoToLine(),
    }),
    entry("context-viewsource-wrapLongLines", {
      hidden: !shown,
      type: "checkbox",
      label: label("wrapLongLines"),
      checked:
        shown &&
        Services.prefs.getBoolPref("view_source.wrap_long_lines", false),
      run: () => togglePref("view_source.wrap_long_lines"),
    }),
    entry("context-viewsource-highlightSyntax", {
      hidden: !shown,
      type: "checkbox",
      label: label("highlightSyntax"),
      checked:
        shown &&
        Services.prefs.getBoolPref("view_source.syntax_highlight", false),
      run: () => togglePref("view_source.syntax_highlight"),
    }),
  ];
}

/** @param {string} pref A boolean pref, flipped. */
function togglePref(pref) {
  Services.prefs.setBoolPref(pref, !Services.prefs.getBoolPref(pref, false));
}

/**
 * The spelling facts for a click in a field: `InlineSpellCheckerUI` was set
 * up for it as `nsContextMenu` read the context.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 */
function spellingOf(win, menu) {
  const ui = win.InlineSpellCheckerUI;
  const canSpell =
    !!menu &&
    ui.canSpellCheck &&
    !ui.initialSpellCheckPending &&
    menu.canSpellCheck;
  return {
    canSpell,
    onMisspelling: canSpell && ui.overMisspelling,
    canUndo: canSpell && ui.canUndo(),
    enabled: canSpell && ui.enabled,
  };
}

/**
 * A misspelling's items, above the suggestions `afterDraw` adds.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 */
function misspellingItems(win, menu) {
  const spell = spellingOf(win, menu);
  return [
    entry("spell-no-suggestions", {
      hidden: !spell.onMisspelling || !!menu.spellSuggestions?.length,
      disabled: true,
      l10n: { id: "text-action-spell-no-suggestions" },
    }),
    entry("spell-add-to-dictionary", {
      hidden: !spell.onMisspelling,
      l10n: { id: "text-action-spell-add-to-dictionary" },
      run: () => win.InlineSpellCheckerUI.addToDictionary(),
    }),
    entry("spell-undo-add-to-dictionary", {
      hidden: !spell.canUndo,
      l10n: { id: "text-action-spell-undo-add-to-dictionary" },
      run: () => win.InlineSpellCheckerUI.undoAddToDictionary(),
    }),
  ];
}

/**
 * Check Spelling and Languages.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 */
function spellingSettingItems(win, menu) {
  const spell = spellingOf(win, menu);
  return [
    entry("spell-check-enabled", {
      hidden: !spell.canSpell,
      type: "checkbox",
      checked: spell.enabled,
      l10n: { id: "text-action-spell-check-toggle" },
      run: () => win.InlineSpellCheckerUI.toggleEnabled(win),
    }),
    entry("spell-dictionaries", {
      hidden: !spell.enabled,
      l10n: { id: "text-action-spell-dictionaries" },
      popupAttributes: { id: "spell-dictionaries-menu" },
      items: [
        line("spell-language-separator"),
        entry("spell-add-dictionaries", {
          l10n: { id: "text-action-spell-add-dictionaries" },
          run: m => m.addDictionaries(),
        }),
      ],
    }),
  ];
}

/**
 * The items for a link, and for selected text that is an address.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function linkItems(win, menu, ctx) {
  const opens =
    !!ctx &&
    (menu.onSaveableLink ||
      menu.onPlainTextLink ||
      (menu.onMailtoLink && mailtoOpensInBrowser()));
  const tabs = opens && !!lazy.SvalTabBrowser.of(win);
  const tab = tabs
    ? lazy.SvalTabBrowser.of(win).getTabForBrowser(menu.browser)
    : null;
  const splits =
    tabs &&
    Services.prefs.getBoolPref("browser.tabs.splitView.enabled") &&
    lazy.SvalFirefox.linkPaneFits(tab) &&
    !tab?.hidden &&
    !tab?.pinned;
  const quickPeek =
    !!ctx?.browserWindow && lazy.SvalQuickPeek.linkFromMenu(menu);
  const elsewhere =
    !!ctx?.browserWindow && lazy.SvalIsolatedTabs.offersLinkItems(win, menu);
  const plainLink =
    !!ctx &&
    ((menu.onLink &&
      !menu.onMailtoLink &&
      !menu.onTelLink &&
      !menu.onMozExtLink) ||
      menu.onPlainTextLink);
  const saves = !!ctx && (menu.onSaveableLink || menu.onPlainTextLink);
  const strips =
    !!ctx &&
    Services.prefs.getBoolPref(
      "privacy.query_stripping.strip_on_share.enabled",
      false
    ) &&
    (menu.onLink || menu.onPlainTextLink) &&
    !menu.onMailtoLink &&
    !menu.onTelLink &&
    !menu.onMozExtLink &&
    !menu.isSecureAboutPage();
  return [
    entry("context-openlinkincurrent", {
      hidden: !menu?.onPlainTextLink,
      l10n: { id: "main-context-menu-open-link" },
      run: m => m.openLinkInCurrent(),
    }),
    entry("context-openlinkintab", {
      hidden: !opens,
      l10n: { id: "main-context-menu-open-link-new-tab" },
      run: m => m.openLinkInTab(),
    }),
    entry("context-openlinkinsplitview", {
      hidden: !splits,
      l10n: { id: "main-context-menu-open-link-split-view" },
      run: m => m.openLinkInSplitView(),
    }),
    entry(QUICK_PEEK_LINK_ITEM_ID, {
      hidden: !quickPeek,
      label: text("page-menu-open-link-quick-peek"),
      run: m => {
        const link = lazy.SvalQuickPeek.linkFromMenu(m);
        if (link) {
          lazy.SvalQuickPeek.open(link.browser, link.load);
        }
      },
    }),
    // A Peek is in no Workspace, so a link in an agent's tab, which stays
    // in the agent's Workspace, has none (`SvalAgentRouting`).
    entry(PEEK_LINK_ITEM_ID, {
      hidden: !opens || lazy.SvalAgentRouting.routesLinks(menu.browser),
      label: text("page-menu-open-link-peek"),
      run: m =>
        win.openLinkIn(
          m.linkURL,
          "peek",
          m._openLinkInParameters({
            userContextId: m.contentData.userContextId,
            openerBrowser: m.browser,
            ...m._getGlobalHistoryOptions(),
          })
        ),
    }),
    // The user's own Workspaces, each with its isolated mark
    // (`SvalPanelSwitcher.openLinkItems`), and the link as a new tab with
    // a jar of its own (isolated tabs spec §5).
    entry(LINK_WORKSPACE_MENU_ID, {
      hidden: !elsewhere,
      label: text("page-menu-open-link-workspace"),
      items: elsewhere
        ? win.SvalPanel.switcher.openLinkItems().map(item => ({
            ...item,
            run: m => lazy.SvalIsolatedTabs.openLinkInWorkspace(m, item.data),
          }))
        : [],
    }),
    entry(LINK_ISOLATED_ITEM_ID, {
      hidden: !elsewhere,
      label: text("page-menu-open-link-isolated"),
      run: m => lazy.SvalIsolatedTabs.openLinkIsolated(win, m),
    }),
    entry("context-openlinkprivate", {
      hidden: !opens || !lazy.PrivateBrowsingUtils.enabled,
      l10n: { id: "main-context-menu-open-link-new-private-window" },
      run: m => m.openLinkInPrivateWindow(),
    }),
    line("context-sep-open"),
    entry(FAVORITE_LINK_ITEM_ID, {
      hidden: !plainLink || !ctx.browserWindow,
      label: text("page-menu-add-link-favorite"),
      run: m => lazy.SvalFavorites.addLinkFromMenu(win, m),
    }),
    entry("context-savelink", {
      hidden: !saves,
      disabled:
        saves &&
        (!ctx.filePickers ||
          (Services.policies.status === Services.policies.ACTIVE &&
            !lazy.WebsiteFilter.isAllowed(menu.linkURL))),
      l10n: { id: "main-context-menu-save-link" },
      run: m => m.saveLink(),
    }),
    entry("context-copyemail", {
      hidden: !menu?.onMailtoLink,
      l10n: { id: "main-context-menu-copy-email" },
      run: m => m.copyEmail(),
    }),
    entry("context-copyphone", {
      hidden: !menu?.onTelLink,
      l10n: { id: "main-context-menu-copy-phone" },
      run: m => m.copyPhone(),
    }),
    entry("context-copylink", {
      hidden: !menu?.onLink || menu.onMailtoLink || menu.onTelLink,
      l10n: { id: "main-context-menu-copy-link-simple" },
      run: m => m.copyLink(),
    }),
    entry("context-stripOnShareLink", {
      hidden: !strips,
      disabled: !!ctx && !menu.canStripParams(),
      l10n: { id: "main-context-menu-copy-clean-link" },
      run: m => m.copyStrippedLink(),
    }),
  ];
}

/**
 * Play, Mute, Speed, Loop, Full Screen and the rest, for video and audio.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function mediaItems(win, menu, ctx) {
  const onMedia = !!ctx?.onMedia;
  const target = ctx?.target ?? {};
  const error = !!ctx?.mediaError;
  const playing = onMedia && !target.paused && !target.ended;
  const media = (command, data) => m => m.mediaCommand(command, data);
  return [
    entry("context-media-play", {
      hidden: !onMedia || playing,
      disabled: error,
      l10n: { id: "main-context-menu-media-play" },
      run: media("play"),
    }),
    entry("context-media-pause", {
      hidden: !playing,
      disabled: error,
      l10n: { id: "main-context-menu-media-pause" },
      run: media("pause"),
    }),
    entry("context-media-mute", {
      hidden: !onMedia || target.muted,
      disabled: error,
      l10n: { id: "main-context-menu-media-mute" },
      run: media("mute"),
    }),
    entry("context-media-unmute", {
      hidden: !onMedia || !target.muted,
      disabled: error,
      l10n: { id: "main-context-menu-media-unmute" },
      run: media("unmute"),
    }),
    entry("context-media-playbackrate", {
      hidden: !onMedia || target.duration == Number.POSITIVE_INFINITY,
      disabled: error,
      l10n: { id: "main-context-menu-media-play-speed-2" },
      items: SPEEDS.map(([id, rate, name]) =>
        entry(id, {
          type: "radio",
          checked: onMedia && target.playbackRate == rate,
          disabled: error,
          l10n: { id: `main-context-menu-media-play-speed-${name}-2` },
          attributes: { name: "playbackrate" },
          run: media("playbackRate", rate),
        })
      ),
    }),
    entry("context-media-loop", {
      hidden: !onMedia,
      type: "checkbox",
      checked: onMedia && !!target.loop,
      l10n: { id: "main-context-menu-media-loop" },
      run: media("loop"),
    }),
    entry("context-leave-dom-fullscreen", {
      hidden: !ctx?.fullscreen,
      l10n: { id: "main-context-menu-media-video-leave-fullscreen" },
      run: m => m.leaveDOMFullScreen(),
    }),
    entry("context-video-fullscreen", {
      hidden: !menu?.onVideo || ctx.fullscreen,
      disabled: error,
      l10n: { id: "main-context-menu-media-video-fullscreen" },
      run: media("fullscreen"),
    }),
    entry("context-media-hidecontrols", {
      hidden: !(
        onMedia &&
        target.controls &&
        (menu.onVideo || !menu.inSyntheticDoc)
      ),
      disabled: error,
      l10n: { id: "main-context-menu-media-hide-controls" },
      run: media("hidecontrols"),
    }),
    entry("context-media-showcontrols", {
      hidden: !onMedia || target.controls,
      disabled: error,
      l10n: { id: "main-context-menu-media-show-controls" },
      run: media("showcontrols"),
    }),
    line("context-media-sep-video-commands"),
    entry("context-viewvideo", {
      hidden: !menu?.onVideo || (menu.inSyntheticDoc && !menu.inFrame),
      disabled: !menu?.mediaURL,
      l10n: { id: "main-context-menu-video-view-new-tab" },
      run: (m, event) => m.viewMedia(event),
    }),
    entry("context-video-pictureinpicture", {
      hidden: !(
        menu?.onVideo &&
        Services.prefs.getBoolPref(
          "media.videocontrols.picture-in-picture.enabled"
        ) &&
        !ctx.fullscreen &&
        target.readyState > 0
      ),
      type: "checkbox",
      checked: !!menu?.onPiPVideo,
      disabled: !menu?.onPiPVideo && error,
      key: keyIn(win.document, "key_togglePictureInPicture"),
      l10n: { id: "main-context-menu-media-watch-pip" },
      run: media("pictureinpicture"),
    }),
  ];
}

/**
 * Whether the click was on a page's one background image and on nothing
 * else, which View Image and Copy Image Link offer.
 *
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 * @returns {boolean}
 */
function onBackgroundImage(menu, ctx) {
  return (
    !!ctx &&
    menu.hasBGImage &&
    !menu.hasMultipleBGImages &&
    !menu.inSyntheticDoc &&
    !menu.inPDFViewer &&
    !menu.isContentSelected &&
    !menu.onImage &&
    !menu.onCanvas &&
    !menu.onVideo &&
    !menu.onAudio &&
    !menu.onLink &&
    !menu.onTextInput
  );
}

/**
 * The items for an image, a canvas, a video's or audio's file.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function imageItems(win, menu, ctx) {
  const mediaURL = menu ? URL.parse(menu.mediaURL) : null;
  const imageOnly =
    !!mediaURL && lazy.IMAGE_ONLY_PROTOCOLS.includes(mediaURL.protocol);
  const inPdf = !!menu?.inPDFViewer;
  const viewsImage =
    !!ctx &&
    ((menu.onImage && (!menu.inSyntheticDoc || menu.inFrame)) ||
      menu.onCanvas) &&
    !inPdf;
  const onBackground = onBackgroundImage(menu, ctx);
  const savesImage =
    !!ctx &&
    ((menu.onLoadedImage && !imageOnly) || menu.onCanvas) &&
    !(inPdf && ctx.inPdfEditor);
  const canSetBackground =
    !!ctx &&
    (menu.onLoadedImage || menu.onCanvas) &&
    AppConstants.HAVE_SHELL_SERVICE &&
    Services.policies.isAllowed("setDesktopBackground") &&
    !!win.getShellService?.()?.canSetDesktopBackground;
  return [
    entry("context-reloadimage", {
      hidden: !menu?.onImage || menu.onCompletedImage,
      l10n: { id: "main-context-menu-image-reload" },
      run: m => m.reloadImage(),
    }),
    entry("context-viewimage", {
      hidden: !(viewsImage || onBackground) || imageOnly,
      l10n: { id: "main-context-menu-image-view-new-tab" },
      run: (m, event) => m.viewMedia(event),
    }),
    entry("context-saveimage", {
      hidden: !savesImage,
      disabled: savesImage && !ctx.filePickers,
      l10n: { id: "main-context-menu-image-save-as" },
      run: m => m.saveMedia(),
    }),
    entry("context-savevideo", {
      hidden: !menu?.onVideo,
      disabled: !menu?.mediaURL || !ctx?.filePickers,
      l10n: { id: "main-context-menu-video-save-as" },
      run: m => m.saveMedia(),
    }),
    entry("context-saveaudio", {
      hidden: !menu?.onAudio,
      disabled: !menu?.mediaURL || !ctx?.filePickers,
      l10n: { id: "main-context-menu-audio-save-as" },
      run: m => m.saveMedia(),
    }),
    entry("context-copyimage-contents", {
      hidden: !menu?.onImage && !menu?.onCanvas,
      l10n: { id: "main-context-menu-image-copy" },
      run: m => {
        if (m.onCanvas) {
          m.copyCanvasImage();
        } else {
          win.goDoCommand("cmd_copyImage");
        }
      },
    }),
    entry("context-copyimage", {
      hidden: !menu?.onImage && !onBackground,
      l10n: { id: "main-context-menu-image-copy-link" },
      run: m => m.copyMediaLocation(),
    }),
    entry("context-copyvideourl", {
      hidden: !menu?.onVideo,
      disabled: !menu?.mediaURL,
      l10n: { id: "main-context-menu-video-copy-link" },
      run: m => m.copyMediaLocation(),
    }),
    entry("context-copyaudiourl", {
      hidden: !menu?.onAudio,
      disabled: !menu?.mediaURL,
      l10n: { id: "main-context-menu-audio-copy-link" },
      run: m => m.copyMediaLocation(),
    }),
    line("context-sep-setbackground"),
    entry("context-setDesktopBackground", {
      hidden: !canSetBackground,
      disabled:
        canSetBackground && menu.contentData.disableSetDesktopBackground,
      l10n: { id: "main-context-menu-image-set-image-as-background" },
      run: m => m.setDesktopBackground(),
    }),
  ];
}

/**
 * Undo, Copy, Paste and the rest of a field's or a selection's items.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function editItems(win, menu, ctx) {
  const doc = win.document;
  const inField = !!menu?.onTextInput;
  const edit = (id, command, keyId, l10n, hidden) =>
    entry(id, {
      hidden,
      key: keyId && keyIn(doc, keyId),
      l10n: { id: l10n },
      attributes: { command },
    });
  const selectsAll =
    !!ctx &&
    (!(
      menu.onLink ||
      menu.onImage ||
      menu.onVideo ||
      menu.onAudio ||
      menu.inSyntheticDoc
    ) ||
      menu.isDesignMode) &&
    !(menu.inPDFViewer && ctx.inPdfEditor);
  const pdfText = !!ctx?.pdf?.hasSelectedText && !ctx.inPagesEditor;
  const printsSelection =
    !!ctx &&
    !menu.inAboutDevtoolsToolbox &&
    menu.isContentSelected &&
    menu.selectionInfo.isDocumentLevelSelection &&
    Services.prefs.getBoolPref("print.enabled", false);
  return [
    edit("context-undo", "cmd_undo", "key_undo", "text-action-undo", !inField),
    edit("context-redo", "cmd_redo", "key_redo", "text-action-redo", !inField),
    line("context-sep-redo"),
    edit("context-cut", "cmd_cut", "key_cut", "text-action-cut", !inField),
    edit(
      "context-copy",
      "cmd_copy",
      "key_copy",
      "text-action-copy",
      !inField && !menu?.isContentSelected
    ),
    edit(
      "context-paste",
      "cmd_paste",
      "key_paste",
      "text-action-paste",
      !inField
    ),
    edit(
      "context-paste-no-formatting",
      "cmd_pasteNoFormatting",
      null,
      "text-action-paste-no-formatting",
      !menu?.isDesignMode
    ),
    edit(
      "context-delete",
      "cmd_delete",
      "key_delete",
      "text-action-delete",
      !inField
    ),
    edit(
      "context-selectall",
      "cmd_selectAll",
      "key_selectAll",
      "text-action-select-all",
      !selectsAll
    ),
    entry("context-pdfjs-comment-selection", {
      hidden:
        !pdfText || !Services.prefs.getBoolPref("pdfjs.enableComment", false),
      l10n: { id: "text-action-comment-selection-1" },
      run: m => m.pdfjsContextMenu.cmd("context-pdfjs-comment-selection"),
    }),
    entry("context-pdfjs-highlight-selection", {
      hidden: !pdfText,
      l10n: { id: "text-action-highlight-selection" },
      run: m => m.pdfjsContextMenu.cmd("context-pdfjs-highlight-selection"),
    }),
    entry("context-reveal-password", {
      hidden:
        !menu?.onPassword || !Services.policies.isAllowed("passwordReveal"),
      type: "checkbox",
      checked: !!menu?.passwordRevealed,
      l10n: { id: "main-context-menu-reveal-password" },
      run: m => m.toggleRevealPassword(),
    }),
    entry("context-print-selection", {
      hidden: !printsSelection,
      disabled: printsSelection && !ctx.isText,
      l10n: { id: "main-context-menu-print-selection-2" },
      run: m => m.printSelection(),
    }),
  ];
}

/**
 * Whether the Copy Link to Highlight items show: on selected text or a page
 * with highlights, outside a frame, a field, a PDF and view-source, where a
 * link to the text works.
 *
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function offersHighlightLink(menu, ctx) {
  return (
    !!ctx &&
    Services.prefs.getBoolPref("dom.text_fragments.enabled", false) &&
    !(
      menu.inPDFViewer ||
      menu.inFrame ||
      menu.onEditable ||
      ctx.onViewSource
    ) &&
    (menu.hasTextFragments || menu.isContentSelected)
  );
}

/**
 * Copy Link to Highlight, and Remove Highlight.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function highlightItems(win, menu, ctx) {
  const shown = offersHighlightLink(menu, ctx);
  return [
    entry("context-copy-link-to-highlight", {
      hidden: !shown,
      // Enabled once the link is built (`afterDraw`).
      disabled: true,
      l10n: { id: "text-action-copy-link-to-highlight" },
      run: m => m.copyLinkToHighlight(),
    }),
    entry("context-copy-clean-link-to-highlight", {
      hidden:
        !shown ||
        !Services.prefs.getBoolPref(
          "privacy.query_stripping.strip_on_share.enabled",
          false
        ),
      disabled: true,
      l10n: { id: "text-action-copy-clean-link-to-highlight" },
      run: m => m.copyLinkToHighlight(true),
    }),
    entry("context-remove-highlight", {
      hidden: !menu?.hasTextFragments,
      l10n: { id: "text-action-remove-highlight" },
      run: m => m.removeAllTextFragments(),
    }),
  ];
}

/**
 * pdf.js's items while its editor or its page editor is on.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function pdfEditorItems(win, menu, ctx) {
  const editing = !!ctx?.inPdfEditor;
  const pages = !!ctx?.inPagesEditor;
  const pdf = ctx?.pdf ?? {};
  const empty = !!pdf.isEmpty;
  const noEditor = empty || !pdf.hasSelectedEditor;
  const pasteEmpty =
    editing &&
    !Services.clipboard.hasDataMatchingFlavors(
      ["application/pdfjs"],
      Ci.nsIClipboard.kGlobalClipboard
    );
  const item = (id, l10n, hidden, disabled) =>
    entry(id, {
      hidden,
      disabled,
      l10n: { id: l10n },
      run: m => m.pdfjsContextMenu.cmd(id),
    });
  return [
    item(
      "context-pdfjs-undo",
      "text-action-undo",
      !editing,
      !pdf.hasSomethingToUndo
    ),
    item(
      "context-pdfjs-redo",
      "text-action-redo",
      !editing,
      !pdf.hasSomethingToRedo
    ),
    line("context-sep-pdfjs-redo"),
    item("context-pdfjs-cut", "text-action-cut", !editing, noEditor),
    item("context-pdfjs-copy", "text-action-copy", !editing, noEditor),
    item("context-pdfjs-paste", "text-action-paste", !editing, pasteEmpty),
    item("context-pdfjs-delete", "text-action-delete", !editing, noEditor),
    item("context-pdfjs-select-all", "text-action-select-all", !editing, empty),
    line("context-sep-pdfjs-select-all"),
    item(
      "context-pdfjs-copy-page",
      "main-context-menu-pdfjs-copy-page",
      !pages
    ),
    item("context-pdfjs-cut-page", "main-context-menu-pdfjs-cut-page", !pages),
    item(
      "context-pdfjs-delete-page",
      "main-context-menu-pdfjs-delete-page",
      !pages
    ),
    item(
      "context-pdfjs-save-page",
      "main-context-menu-pdfjs-save-page",
      !pages
    ),
  ];
}

/**
 * The search engine Search uses for `menu`'s page and what it searches for,
 * or null where the item does not show.
 *
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function searchOf(menu, ctx) {
  if (
    !ctx ||
    !(menu.isTextSelected || menu.onLink) ||
    menu.onImage ||
    menu.inAboutDevtoolsToolbox ||
    !lazy.SearchService.hasSuccessfullyInitialized
  ) {
    return null;
  }
  const usePrivate = lazy.PrivateBrowsingUtils.isBrowserPrivate(menu.browser);
  const engine = usePrivate
    ? lazy.SearchService.defaultPrivateEngine
    : lazy.SearchService.defaultEngine;
  const type = lazy.SearchUtils.URL_TYPE.SEARCH;
  if (!engine?.supportsResponseType(type)) {
    return null;
  }
  const accepted = engine.getURLOfType(type)?.acceptedContentTypes;
  if (accepted && !accepted.includes(menu.contentData?.contentType ?? "")) {
    return null;
  }
  return {
    engine,
    usePrivate,
    text: menu.isTextSelected ? menu.selectedText : menu.linkTextStr,
  };
}

/**
 * @param {string} string
 * @returns {string} `text` cut to the label's length, never between the two
 *   halves of a surrogate pair.
 */
function shortened(string) {
  if (string.length <= SEARCH_LABEL_CHARS) {
    return string;
  }
  let end = SEARCH_LABEL_CHARS;
  const next = string.charCodeAt(end);
  if (next >= 0xdc00 && next <= 0xdfff) {
    end++;
  }
  return string.slice(0, end) + Services.locale.ellipsis;
}

/**
 * Whether Translate Selection shows: Translations is on and supported, and
 * there is text to translate.
 *
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function offersTranslation(menu, ctx) {
  return (
    !!ctx &&
    lazy.TranslationsParent.AIFeature.isEnabled &&
    Services.prefs.getBoolPref("browser.translations.select.enable") &&
    lazy.TranslationsParent.getIsTranslationsEngineSupported() &&
    !!menu.textToTranslate().length
  );
}

/**
 * Take Screenshot, Markup, Colorshift, the search and translation items.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function pageToolItems(win, menu, ctx) {
  const doc = win.document;
  const screenshot =
    !!ctx &&
    lazy.ScreenshotsUtils.screenshotsEnabled &&
    menu.inTabBrowser &&
    !menu.onTextInput &&
    !menu.onLink &&
    !menu.onPlainTextLink &&
    !menu.onAudio &&
    !menu.onEditable &&
    !menu.onPassword;
  const colorshift =
    !!ctx?.browserWindow &&
    menu.inTabBrowser &&
    !menu.onTextInput &&
    !menu.onLink &&
    !menu.onEditable &&
    !menu.onPassword &&
    lazy.SvalSiteStylePanel.offeredIn(menu.browser);
  // Markup takes notes on the page itself, so a field's menu leaves it out.
  const markup =
    !!ctx?.browserWindow &&
    menu.inTabBrowser &&
    !menu.onTextInput &&
    !menu.onEditable &&
    !menu.onPassword &&
    lazy.SvalMarkupUI.offered(menu.browser);
  const uri = menu?.browser.currentURI;
  const addsEngine =
    !!ctx &&
    menu.onTextInput &&
    menu.onSearchField &&
    (uri.schemeIs("http") || uri.schemeIs("https")) &&
    Services.policies.isAllowed("installSearchEngine");
  const address = ctx?.browserWindow
    ? lazy.SvalEmailMenu.addressFromMenu(menu)
    : null;
  const search = searchOf(menu, ctx);
  return [
    entry("context-take-screenshot", {
      hidden: !screenshot,
      key: keyIn(doc, "key_screenshot"),
      l10n: { id: "main-context-menu-take-screenshot" },
      run: m => m.takeScreenshot(),
    }),
    entry(MARKUP_CONTEXT_ITEM_ID, {
      hidden: !markup,
      label: text(
        markup && lazy.SvalMarkupUI.isOn(menu.browser)
          ? "page-menu-exit-markup"
          : "page-menu-create-markup"
      ),
      key: keyIn(doc, MARKUP_KEY),
      run: m =>
        lazy.SvalMarkupUI.isOn(m.browser)
          ? lazy.SvalMarkupUI.exit(m.browser)
          : lazy.SvalMarkupUI.enter(m.browser),
    }),
    entry(STYLE_CONTEXT_ITEM_ID, {
      hidden: !colorshift,
      label: lazy.SvalSiteStylePanel.STYLE_MENU_LABEL,
      key: keyIn(doc, STYLE_KEY),
      run: () => lazy.SvalSiteStylePanel.open(win, { focus: true }),
    }),
    line("context-sep-screenshots"),
    entry("context-add-engine", {
      hidden: !addsEngine,
      l10n: { id: "main-context-menu-add-engine" },
      run: m => m.addSearchFieldAsEngine().catch(console.error),
    }),
    entry(EMAIL_ITEM_ID, {
      hidden: !address,
      label: address ? `Email ${address}` : "",
      attributes: { "data-address": address },
      run: m => {
        const to = lazy.SvalEmailMenu.addressFromMenu(m);
        if (to) {
          lazy.SvalEmailMenu.compose(to, m.browser.browsingContext);
        }
      },
    }),
    entry("context-searchselect", {
      hidden: !search,
      label: search
        ? browserBundle().formatStringFromName("contextMenuSearch", [
            search.engine.name,
            shortened(search.text),
          ])
        : "",
      attributes: {
        accesskey: search
          ? browserBundle().GetStringFromName("contextMenuSearch.accesskey")
          : null,
      },
      run: (m, event) => {
        const found = searchOf(m, contextOf(win, m));
        if (!found) {
          return;
        }
        lazy.SearchUIUtils.loadSearchFromContext({
          window: win,
          event,
          engine: found.engine,
          searchText: found.text,
          usePrivateWindow: found.usePrivate,
          triggeringPrincipal: m.principal,
          policyContainer: m.policyContainer,
        });
      },
    }),
    entry("context-translate-selection", {
      hidden: !offersTranslation(menu, ctx),
      // Named for the language once it is known (`afterDraw`).
      l10n: {
        id: menu?.isTextSelected
          ? "main-context-menu-translate-selection"
          : "main-context-menu-translate-link-text",
      },
      run: (m, event) =>
        m.openSelectTranslationsPanel(event, translations.get(m)),
    }),
  ];
}

/**
 * The direction items, for a right-to-left setup.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 */
function directionItems(win, menu) {
  const bidi = !!menu && !!win.top.gBidiUI;
  return [
    entry("context-bidi-text-direction-toggle", {
      hidden: !bidi || !menu.onTextInput || menu.onNumeric,
      key: keyIn(win.document, "key_switchTextDirection"),
      l10n: { id: "main-context-menu-bidi-switch-text" },
      attributes: { command: "cmd_switchTextDirection" },
    }),
    entry("context-bidi-page-direction-toggle", {
      hidden: !bidi || menu.onTextInput,
      l10n: { id: "main-context-menu-bidi-switch-page" },
      run: m => m.switchPageDirection(),
    }),
  ];
}

/**
 * View Page Source and the Inspect items.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`, null for none.
 * @param {?object} ctx What `contextOf` gave for `menu`.
 */
function developerItems(win, menu, ctx) {
  const doc = win.document;
  const inspects =
    !!ctx &&
    menu.inTabBrowser &&
    !menu.inAboutDevtoolsToolbox &&
    Services.prefs.getBoolPref("devtools.inspector.enabled", true) &&
    !Services.prefs.getBoolPref("devtools.policy.disabled", false) &&
    !(
      menu.browser.contentPrincipal?.isSystemPrincipal &&
      Services.prefs.prefIsLocked("devtools.chrome.enabled") &&
      !Services.prefs.getBoolPref("devtools.chrome.enabled", false)
    );
  // Shown to a person who has opened the developer tools before.
  const inspectsA11y =
    inspects &&
    Services.prefs.getBoolPref("devtools.accessibility.enabled", false) &&
    Services.prefs.getBoolPref("devtools.enabled", true) &&
    (Services.prefs.getBoolPref("devtools.everOpened", false) ||
      lazy.DevToolsShim.isDevToolsUser());
  return [
    entry("context-viewsource", {
      hidden: !ctx?.onPage,
      disabled:
        !!ctx &&
        (!ctx.isText || menu.browser.currentURI.schemeIs("view-source")),
      key: keyIn(doc, "key_viewSource"),
      l10n: { id: "main-context-menu-view-page-source" },
      run: m => win.BrowserCommands.viewSource(m.browser),
    }),
    entry("context-inspect-a11y", {
      hidden: !inspectsA11y,
      l10n: { id: "main-context-menu-inspect-a11y-properties" },
      run: m => m.inspectA11Y(),
    }),
    entry("context-inspect", {
      hidden: !inspects,
      // The Inspector has a key of its own only on macOS.
      key: IS_MAC ? keyIn(doc, "key_inspector") : undefined,
      l10n: { id: "main-context-menu-inspect" },
      run: m => m.inspectNode(),
    }),
  ];
}

/**
 * Every item of the page menu, in order, for the click `menu` describes, or
 * all hidden for no click.
 *
 * @param {Window} win
 * @param {?object} menu The window's `nsContextMenu`.
 * @returns {Array<object>}
 */
function itemsFor(win, menu) {
  const ctx = contextOf(win, menu);
  const doc = win.document;
  const pageSaves =
    !!ctx && ctx.onPage && !(menu.inPDFViewer && ctx.inPagesEditor);
  return [
    ...navigationItems(win, menu, ctx),
    line("context-sep-navigation"),
    ...viewSourceItems(win, menu, ctx),
    line("context-sep-viewsource-commands"),
    ...misspellingItems(win, menu),
    line("spell-suggestions-separator"),
    ...linkItems(win, menu, ctx),
    line("context-sep-copylink"),
    ...mediaItems(win, menu, ctx),
    line("context-media-sep-commands"),
    ...imageItems(win, menu, ctx),
    line("context-sep-sharing"),
    entry("context-savepage", {
      hidden: !pageSaves,
      disabled: pageSaves && !ctx.filePickers,
      key: keyIn(doc, "key_savePage"),
      l10n: { id: "main-context-menu-page-save" },
      run: m => m.savePageAs(),
    }),
    ...editItems(win, menu, ctx),
    line("context-sep-selectall"),
    ...highlightItems(win, menu, ctx),
    line("context-sep-highlights"),
    ...pdfEditorItems(win, menu, ctx),
    line("context-sep-pdfjs-save-page"),
    ...pageToolItems(win, menu, ctx),
    line("spell-separator"),
    ...spellingSettingItems(win, menu),
    line("context-sep-bidi"),
    ...directionItems(win, menu),
    line("inspect-separator"),
    ...developerItems(win, menu, ctx),
    line("context-media-eme-separator"),
    entry("context-media-eme-learnmore", {
      hidden: !menu?.onDRMMedia,
      l10n: { id: "main-context-menu-eme-learn-more" },
      run: (m, event) => m.drmLearnMore(event),
    }),
  ];
}

/**
 * Takes each item's action out of its data, its submenus' included, into
 * `runs`, and gives back what `SvalMenu` draws.
 *
 * @param {Array<object>} items
 * @param {Map<string, Function>} runs
 * @returns {Array<object>}
 */
function drawable(items, runs) {
  return items.map(item => {
    const { run, ...rest } = item;
    if (run) {
      runs.set(item.id, run);
    }
    if (rest.items) {
      rest.items = drawable(rest.items, runs);
    }
    return rest;
  });
}

/** @type {WeakMap<object, Promise>} Each menu's language pair. */
const translations = new WeakMap();

/**
 * What the items need once they are drawn: the spelling suggestions and
 * dictionaries, the link to the selected text, and the target language.
 *
 * @param {Window} win
 * @param {object} menu
 * @param {Element} popup
 */
function afterDraw(win, menu, popup) {
  const doc = win.document;
  const ui = win.InlineSpellCheckerUI;
  const spell = spellingOf(win, menu);
  if (spell.onMisspelling) {
    const before = doc.getElementById("spell-add-to-dictionary");
    ui.addSuggestionsToMenu(popup, before, menu.spellSuggestions);
  }
  if (spell.canSpell) {
    const languages = doc.getElementById("spell-dictionaries-menu");
    ui.addDictionaryListToMenu(
      languages,
      doc.getElementById("spell-language-separator")
    );
    tidySeparators(languages);
  }
  win.goUpdateGlobalEditMenuItems();

  if (menu.isContentSelected || menu.hasTextFragments) {
    menu.getTextDirective().then(url => {
      if (!url || win.gContextMenu !== menu) {
        return;
      }
      doc
        .getElementById("context-copy-link-to-highlight")
        ?.removeAttribute("disabled");
      doc
        .getElementById("context-copy-clean-link-to-highlight")
        ?.toggleAttribute(
          "disabled",
          !menu.canStripParams(menu.getLinkURI(url))
        );
    }, console.error);
  }

  const translate = doc.getElementById("context-translate-selection");
  if (translate && !translate.hidden) {
    const pair = win.SelectTranslationsPanel.getLangPairPromise(
      menu.textToTranslate()
    );
    translations.set(menu, pair);
    nameTargetLanguage(doc, translate, menu, pair);
  }
}

/**
 * Names the language Translate Selection translates to, once the language
 * pair is known, where it differs from the text's own.
 *
 * @param {Document} doc
 * @param {Element} item
 * @param {object} menu
 * @param {Promise} pair
 */
async function nameTargetLanguage(doc, item, menu, pair) {
  const { sourceLanguage, targetLanguage } = await pair;
  if (
    !targetLanguage ||
    lazy.TranslationsUtils.langTagsMatch(sourceLanguage, targetLanguage)
  ) {
    return;
  }
  let language;
  try {
    language =
      lazy.TranslationsParent.createLanguageDisplayNames().of(targetLanguage);
  } catch {
    return;
  }
  if (!language) {
    return;
  }
  item.setAttribute("target-language", targetLanguage);
  doc.l10n.setAttributes(
    item,
    menu.isTextSelected
      ? "main-context-menu-translate-selection-to-language"
      : "main-context-menu-translate-link-text-to-language",
    { language }
  );
}

export const SvalPageMenu = {
  /**
   * Draws the page menu in `win`'s `#contentAreaContextMenu`, as the
   * document parses, and answers it each time it opens and closes.
   *
   * @param {Window} win A browser window, or an extension sidebar's window.
   */
  mount(win) {
    const doc = win.document;
    const popup = doc.getElementById(PAGE_MENU_ID);
    const runs = new Map();
    const browserWindow = isBrowserWindow(win);
    // A browser window has its colour roles; an extension's sidebar takes
    // Sval's card roles for the menu's colours (`sval-menu.css`).
    if (!browserWindow) {
      win.windowUtils.loadSheetUsingURIString(
        ROLES_CSS,
        win.windowUtils.AUTHOR_SHEET
      );
    }
    const draw = menu => {
      runs.clear();
      SvalMenu.fill(popup, drawable(itemsFor(win, menu), runs));
    };
    draw(null);
    // The items wait in the closed popup, where a screen reader's and a
    // test's reading find them before the menu has ever opened.
    onLanguageChange(win, () => {
      if (popup.state === "closed") {
        draw(null);
      }
    });

    popup.addEventListener("popupshowing", event => {
      if (event.target !== popup) {
        return;
      }
      const menu = new win.nsContextMenu(popup);
      win.gContextMenu = menu;
      if (!menu.shouldDisplay) {
        event.preventDefault();
        return;
      }
      draw(menu);
      afterDraw(win, menu, popup);
      popup.showHideSeparators = () => tidySeparators(popup);
      menu.notifyBuild(popup);
      tidySeparators(popup);
      if (browserWindow) {
        win.updateEditUIVisibility();
      }
    });

    popup.addEventListener("popuphiding", event => {
      if (event.target !== popup) {
        return;
      }
      win.gContextMenu?.hiding();
      win.gContextMenu = null;
      popup.showHideSeparators = null;
      if (browserWindow) {
        win.updateEditUIVisibility();
      }
    });

    popup.addEventListener("command", event => {
      const id = event.target.getAttribute?.(MENU_ID_ATTR);
      const run = id && runs.get(id);
      const menu = win.gContextMenu;
      if (!run || !menu) {
        return;
      }
      try {
        const result = run(menu, event);
        result?.catch?.(err =>
          lazy.SvalLog.error(
            `page menu: ${id} failed: ${lazy.SvalLog.errorName(err)}`
          )
        );
      } catch (err) {
        lazy.SvalLog.error(
          `page menu: ${id} failed: ${lazy.SvalLog.errorName(err)}`
        );
      }
    });
  },
};
