/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The notices Firefox raises on its app menu, as lines Sval draws itself.
 * Sval's header has no app menu button, so Firefox's doorhangers, badge and
 * banners have nothing to anchor to; `PanelUI.updateNotifications` stands
 * down while that button is not drawn
 * (`app-menu-notices-need-the-button.patch`).
 *
 * {@link toolbarLines} are what the header's notices button lists
 * (`SvalNoticesButton`): the update notices, then Sval's own notices about
 * Sval itself. {@link noticeLines} are the lines about
 * extensions, which the extensions panel shows (`SvalExtensionNotices`).
 *
 * The notices are `AppMenuNotifications`' own, and each action is the
 * notification's own action, called the way Firefox's doorhanger calls it.
 * A doorhanger's "Learn more" link is on the line too, and the installed
 * extension's line offers to pin it (messages spec §6).
 * The extension alerts behind the `addon-alert` badge are `ExtensionsUI`'s
 * sideloads and permission updates, with the commands
 * `gExtensionsNotifications.updateAlerts` gives their app menu entries.
 *
 * Sval's own notices ({@link showNotice}), such as an extension it turned
 * off, are lines too, in the place each names. They are kept
 * apart from `AppMenuNotifications`, which dismisses every other notice when
 * one is shown and would fold an update notice into its banner.
 */

import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  AppMenuNotifications: "resource://gre/modules/AppMenuNotifications.sys.mjs",
  CustomizableUI:
    "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs",
  ExtensionsUI: "resource:///modules/ExtensionsUI.sys.mjs",
  SvalExtensionsMenu:
    "moz-src:///browser/components/sval/SvalExtensionsMenu.sys.mjs",
});
ChromeUtils.defineLazyGetter(
  lazy,
  "l10n",
  () =>
    new Localization(
      [
        "branding/brand.ftl",
        "browser/appmenu.ftl",
        "browser/appMenuNotifications.ftl",
        "browser/addonNotifications.ftl",
        "toolkit/global/popupnotification.ftl",
      ],
      true
    )
);

/** The topic `AppMenuNotifications` notifies on every change. */
const NOTICES_TOPIC = "appMenu-notifications";

/**
 * The update notices, by notification id: the Fluent message whose
 * attributes label the buttons, and the sentence the line says.
 */
const UPDATE_STRINGS = {
  "update-available": [
    "appmenu-update-available2",
    "appmenu-update-available-message2",
  ],
  "update-manual": ["appmenu-update-manual2", "appmenu-update-manual-message2"],
  "update-unsupported": [
    "appmenu-update-unsupported2",
    "appmenu-update-unsupported-message2",
  ],
  "update-restart": [
    "appmenu-update-restart2",
    "appmenu-update-restart-message2",
  ],
};

/**
 * The update notices Sval words itself, by notification id, each part a
 * message id. Firefox's "another copy running" notice runs to three
 * sentences (messages spec §5).
 */
const SVAL_UPDATE_WORDS = {
  "update-other-instance": {
    text: "notices-update-other-copy",
    main: "notices-update-other-copy-restart",
    secondary: "notices-update-other-copy-dismiss",
  },
};

/**
 * Firefox keeps a dismissed update notice in its app menu as a banner that
 * runs the main action, and so does the notices button.
 */
const UPDATE_BANNERS = {
  "update-downloading": "appmenuitem-banner-update-downloading",
  "update-available": "appmenuitem-banner-update-available",
  "update-manual": "appmenuitem-banner-update-manual",
  "update-unsupported": "appmenuitem-banner-update-unsupported",
  "update-restart": "appmenuitem-banner-update-restart",
};

/** The topic {@link showNotice} and {@link removeNotice} notify on. */
const SVAL_NOTICES_TOPIC = "sval-app-notices";

/**
 * Sval's own notices, newest first, each
 * `{ key, title, text, actions, addonId, tone, icon, place }`.
 */
const svalNotices = [];

// Every line is formatted as it is listed, so the lists are drawn again.
onLanguageChange(svalNotices, () =>
  Services.obs.notifyObservers(null, SVAL_NOTICES_TOPIC)
);

/** How many extension alerts the app menu lists at most. */
const MAX_EXTENSION_ALERTS = 4;

function attribute(message, name) {
  return message?.attributes?.find(a => a.name === name)?.value ?? "";
}

/**
 * One update notice's line: `{ key, text, actions }`, the main action first,
 * then the secondary, then the release notes as a `link` where the notice
 * has them. A dismissed notice, and one Firefox shows only as a banner, is
 * `{ key, banner, run }` instead: the banner's words and its main action.
 *
 * @param {Window} win
 * @param {object} notification An `AppMenuNotification`.
 * @returns {object|null}
 */
function updateLine(win, notification) {
  const { AppMenuNotifications } = lazy;
  const strings = UPDATE_STRINGS[notification.id];
  const own = SVAL_UPDATE_WORDS[notification.id];
  if ((own || strings) && !notification.dismissed) {
    const [labels, sentence] = own ? [] : lazy.l10n.formatMessagesSync(strings);
    const actions = [
      {
        label: own ? text(own.main) : attribute(labels, "buttonlabel"),
        run: () => AppMenuNotifications.callMainAction(win, notification, true),
      },
      {
        label: own
          ? text(own.secondary)
          : attribute(labels, "secondarybuttonlabel"),
        run: () => AppMenuNotifications.callSecondaryAction(win, notification),
      },
    ];
    // The release notes, opened as the doorhanger's link opens them
    // (`BrowserGlue`'s `handle-xul-text-link`).
    const { learnMoreURL } = notification.options;
    if (learnMoreURL) {
      const [label] = lazy.l10n.formatValuesSync([
        "popup-notification-learn-more",
      ]);
      actions.push({
        label,
        link: true,
        run: () => win.openTrustedLinkIn(learnMoreURL, "tab"),
      });
    }
    return {
      key: notification.id,
      text: own ? text(own.text) : sentence.value,
      actions,
    };
  }
  const banner = UPDATE_BANNERS[notification.id];
  if (!banner) {
    return null;
  }
  const [message] = lazy.l10n.formatMessagesSync([banner]);
  return {
    key: notification.id,
    banner: attribute(message, "label"),
    run: () => AppMenuNotifications.callMainAction(win, notification, false),
  };
}

/**
 * The installed extension's "Pin to toolbar", offered on the terms Firefox's
 * doorhanger offers its pin checkbox (`MozAddonInstalledNotification`): the
 * extension has a toolbar button in this window, and that button is in the
 * extensions panel. Pinning answers the notice, as its OK does.
 *
 * @param {Window} win
 * @param {string} addonId
 * @param {() => void} answer Takes the notice away.
 * @returns {object|null}
 */
function pinAction(win, addonId, answer) {
  const { CustomizableUI } = lazy;
  const { gUnifiedExtensions } = win;
  const policy = WebExtensionPolicy.getByID(addonId);
  const widgetId =
    policy?.canAccessWindow(win) &&
    gUnifiedExtensions.browserActionFor(policy)?.id;
  const area = widgetId && CustomizableUI.getPlacementOfWidget(widgetId)?.area;
  if (area !== CustomizableUI.AREA_ADDONS) {
    return null;
  }
  return {
    label: text("notices-extension-pin"),
    run: () => {
      gUnifiedExtensions._maybeMoveWidgetNodeBack(widgetId);
      gUnifiedExtensions.pinToToolbar(widgetId, true);
      lazy.SvalExtensionsMenu.redrawOpen(win);
      answer();
    },
  };
}

/**
 * An installed extension's line: Firefox's "<name> was added." with its OK,
 * and "Pin to toolbar" when the doorhanger would offer its pin checkbox.
 *
 * @param {Window} win
 * @param {object} notification
 * @returns {object|null}
 */
function installedLine(win, notification) {
  if (notification.dismissed) {
    return null;
  }
  const {
    message = "",
    name = "",
    customElementOptions,
  } = notification.options;
  const answer = () =>
    lazy.AppMenuNotifications.callMainAction(win, notification, true);
  const addonId = customElementOptions?.addonId ?? null;
  const actions = [{ label: text("notices-extension-confirm"), run: answer }];
  const pin = addonId && pinAction(win, addonId, answer);
  if (pin) {
    actions.push(pin);
  }
  return {
    key: notification.id,
    text: message.replace("<>", name),
    actions,
    addonId,
    tone: "info",
  };
}

/**
 * The extension alerts the `addon-alert` badge stands for, in
 * `gExtensionsNotifications.updateAlerts`' order and number. Each is one
 * button and no text, as its app menu entry is, and `prompts`: its action
 * opens Firefox's permission prompt on the extensions button.
 *
 * @param {Window} win
 * @returns {object[]}
 */
function extensionLines(win) {
  const { ExtensionsUI } = lazy;
  const lines = [];
  const line = (key, id, addon, run) => {
    const [label] = lazy.l10n.formatValuesSync([
      { id, args: { addonName: addon.name } },
    ]);
    lines.push({
      key,
      text: "",
      actions: [{ label, run }],
      addonId: addon.id,
      tone: "info",
      prompts: true,
    });
  };
  for (const update of ExtensionsUI.updates) {
    if (lines.length >= MAX_EXTENSION_ALERTS) {
      return lines;
    }
    line(
      `addon-update:${update.addon.id}`,
      "webext-perms-update-menu-item",
      update.addon,
      () => ExtensionsUI.showUpdate(lazy.SvalTabBrowser.of(win), update)
    );
  }
  for (const addon of ExtensionsUI.sideloaded) {
    if (lines.length >= MAX_EXTENSION_ALERTS) {
      return lines;
    }
    line(
      `addon-sideload:${addon.id}`,
      "webext-perms-sideload-menu-item",
      addon,
      () => ExtensionsUI.showSideloaded(lazy.SvalTabBrowser.of(win), addon)
    );
  }
  return lines;
}

/**
 * @param {string|(() => string)} words A notice's words as
 *   {@link showNotice} was given them.
 * @returns {string} The words, in the language Sval is in.
 */
const said = words => (typeof words === "function" ? words() : words);

/**
 * Sval's own notices for one place, newest first. A line's actions take its
 * notice away before they run.
 *
 * @param {"extensions"|"toolbar"} place
 * @returns {object[]} Each notice as {@link showNotice} was given it, with
 *   `source`, which stays the same object while the notice stands.
 */
function svalLines(place) {
  return svalNotices
    .filter(notice => notice.place === place)
    .map(notice => ({
      ...notice,
      title: said(notice.title),
      text: said(notice.text),
      source: notice,
      actions: notice.actions.map(({ key, label, run }) => ({
        key,
        label: said(label),
        run: () => {
          removeNotice(notice.key);
          run?.();
        },
      })),
    }));
}

/**
 * The lines about extensions for a window: Sval's own notices, newest first,
 * then Firefox's installed extension, then its extension alerts.
 *
 * Each line is `{ key, text, actions, addonId, tone }`: `actions` follow the
 * text, each `{ label, run }`; `addonId` is the extension the line is about,
 * or null; `tone` is `"info"` or `"warning"`. A line Firefox draws as an app
 * menu entry is one button and no text.
 *
 * @param {Window} win A browser window.
 * @returns {object[]}
 */
export function noticeLines(win) {
  const lines = svalLines("extensions");
  const { notifications } = lazy.AppMenuNotifications;
  const installed = notifications.find(n => n.id === "addon-installed");
  const line = installed && installedLine(win, installed);
  if (line) {
    lines.push(line);
  }
  if (notifications.some(n => n.id === "addon-alert")) {
    lines.push(...extensionLines(win));
  }
  return lines;
}

/**
 * The lines the notices button lists for a window: the update notices, newest
 * first, as `AppMenuNotifications` keeps them, each as {@link updateLine}
 * gives it, then Sval's own. Each has the notice it stands for as `source`.
 *
 * @param {Window} win A browser window.
 * @returns {object[]}
 */
export function toolbarLines(win) {
  const lines = [];
  for (const notification of lazy.AppMenuNotifications.notifications) {
    if (notification.id.startsWith("update-")) {
      const line = updateLine(win, notification);
      if (line) {
        lines.push({ ...line, source: notification });
      }
    }
  }
  return [...lines, ...svalLines("toolbar")];
}

/**
 * Calls `onChange` whenever a window's lines may differ: a notice raised or
 * dealt with, an extension alert added or answered, which `ExtensionsUI`
 * reports without the `addon-alert` notice changing, and a toolbar button
 * made or moved, which decides the pin button, as the doorhanger's
 * `BrowserActionWidgetObserver` watches for.
 *
 * @param {() => void} onChange
 * @returns {() => void} Stops watching.
 */
export function watchNotices(onChange) {
  const observer = () => onChange();
  const widgets = {
    onWidgetCreated: observer,
    onWidgetAdded: observer,
    onWidgetMoved: observer,
  };
  Services.obs.addObserver(observer, NOTICES_TOPIC);
  Services.obs.addObserver(observer, SVAL_NOTICES_TOPIC);
  lazy.ExtensionsUI.on("change", observer);
  lazy.CustomizableUI.addListener(widgets);
  return () => {
    Services.obs.removeObserver(observer, NOTICES_TOPIC);
    Services.obs.removeObserver(observer, SVAL_NOTICES_TOPIC);
    lazy.ExtensionsUI.off("change", observer);
    lazy.CustomizableUI.removeListener(widgets);
  };
}

/**
 * Adds a notice of Sval's own to every window's {@link noticeLines}, or to
 * its {@link toolbarLines} with `place` "toolbar", until one of its actions is taken. Each action takes the notice away, then runs.
 * A notice shown again under the same key replaces the one before.
 *
 * A notice stands until it is answered, which a change of Sval's language
 * may come before. So its words, its title and its actions' labels are each
 * given as a function that formats them, which runs each time the notice is
 * drawn. A plain string serves for words that are in no language.
 *
 * @param {string} key Names the notice.
 * @param {string|(() => string)} words
 * @param {object[]} actions `{ label, run, key }` each, `run` optional;
 *   `key` names the action on its button, as `data-action`.
 * @param {object} [options]
 * @param {?string} [options.addonId] The extension the notice is about.
 * @param {"info"|"warning"} [options.tone]
 * @param {"extensions"|"toolbar"} [options.place] A notice in the toolbar
 *   has two actions, the main one first.
 * @param {string|(() => string)} [options.title] A toolbar notice's
 *   heading, on a line of its own.
 * @param {string} [options.icon] A toolbar notice's icon, a name
 *   `sval-header.css` draws on its tile.
 */
export function showNotice(
  key,
  words,
  actions,
  {
    addonId = null,
    tone = "info",
    place = "extensions",
    title = "",
    icon = "",
  } = {}
) {
  const at = svalNotices.findIndex(notice => notice.key === key);
  if (at !== -1) {
    svalNotices.splice(at, 1);
  }
  svalNotices.unshift({
    key,
    title,
    text: words,
    actions,
    addonId,
    tone,
    icon,
    place,
  });
  Services.obs.notifyObservers(null, SVAL_NOTICES_TOPIC);
}

/**
 * Takes away the notice {@link showNotice} showed under `key`, if any.
 *
 * @param {string} key
 */
export function removeNotice(key) {
  const at = svalNotices.findIndex(notice => notice.key === key);
  if (at !== -1) {
    svalNotices.splice(at, 1);
    Services.obs.notifyObservers(null, SVAL_NOTICES_TOPIC);
  }
}
