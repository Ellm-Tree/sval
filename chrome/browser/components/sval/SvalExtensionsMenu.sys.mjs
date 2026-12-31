/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The toolbar's extensions menu (Firefox's unified extensions panel) as Sval
 * shows it. Firefox lists an extension with a toolbar button as the button
 * itself, in the menu while it is unpinned or overflowed and gone from it
 * while pinned (`gUnifiedExtensions.onPanelViewShowing`), so a pin moves its
 * row. Sval gives every extension a row of its own in the menu's one list,
 * by name, and the menu hides Firefox's buttons
 * (extensions-menu-lists-pinned.patch, `sval-header.css`).
 */

import { CustomizableUI } from "moz-src:///browser/components/customizableui/CustomizableUI.sys.mjs";

import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionParent: "resource://gre/modules/ExtensionParent.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  OriginControls: "resource://gre/modules/ExtensionPermissions.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
  SvalExtensionSites:
    "moz-src:///browser/components/sval/SvalExtensionSites.sys.mjs",
  SvalExtensionWorkspaces:
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  MENU_ID_ATTR: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
  SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
  tidySeparators: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
  scopeOf: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  ScopeDropdown: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
  keepsLine: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
  pinButton: "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs",
  scopeChoices: "moz-src:///browser/components/sval/SvalScopeMenu.sys.mjs",
});

/**
 * The menu's rows, in its one list (`listAll`). Firefox's own buttons in the
 * menu are hidden and get none of a row's controls.
 */
const ROWS = ".unified-extensions-list > .unified-extensions-item";

/** The boxes of a "Show in" submenu (`showInItems`). */
const SHOW_IN_BOXES = '[data-sval-menu-id^="showIn:"]';

/**
 * @param {Window} win
 * @returns {?{site: string, host: string, choice: boolean}} The scopes of
 *   the selected tab (`scopeOf`), or null where a switch has no place: a
 *   page with no site, or a private window, whose switches would keep a
 *   record of private browsing.
 */
function scopeOfSelectedTab(win) {
  if (lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
    return null;
  }
  return lazy.scopeOf(
    lazy.SvalTabBrowser.of(win).selectedBrowser.currentURI.spec
  );
}

/**
 * window -> extension id -> the site its row's checkbox was moved to, picked
 * in the row's scope dropdown. Each row opens at the host each time the
 * menu opens.
 */
const pickedSites = new WeakMap();

/**
 * Forgets the sites picked in `win`'s menu once the menu closes.
 *
 * @param {Window} win
 * @param {Element} view The menu's panelview.
 */
function resetPickedOnClose(win, view) {
  const panel = view.closest("panel");
  if (panel && !panel.svalScopeReset) {
    panel.svalScopeReset = true;
    panel.addEventListener("popuphidden", event => {
      if (event.target === panel) {
        pickedSites.delete(win);
      }
    });
  }
}

/**
 * Builds the line under an extension's row that says whether the
 * extension is enabled on the selected tab's page: a checkbox labelled
 * "Enabled on" and the scope it is saved at. On a host with a choice of
 * scope (host-scoped rules spec §4) the scope is a dropdown of the host and
 * its site, and at the site's scope a note says when the host keeps a
 * choice of its own for the extension, which the site's does not reach.
 *
 * @param {Window} win
 * @param {Element} view The menu's panelview.
 * @param {object} options
 * @param {string} options.id The extension's id.
 * @param {string} options.name The extension's name.
 * @param {{site: string, host: string, choice: boolean}} options.scope
 * @param {string} options.at The scope the checkbox is saved at.
 * @param {boolean} options.off Whether the extension is off there.
 * @param {(enabled: boolean) => void} options.onChange
 * @returns {Element} The line.
 */
function enabledLine(win, view, { id, name, scope, at, off, onChange }) {
  const doc = win.document;
  const html = "http://www.w3.org/1999/xhtml";
  const key = `sval-ext-${id.replace(/[^\w-]/g, "_")}`;
  const box = doc.createElementNS(html, "sval-checkbox");
  box.className = "sval-site-enabled";
  box.id = `${key}-enabled`;
  box.checked = !off;
  box.addEventListener("change", () => onChange(box.checked));
  const lead = doc.createElementNS(html, "label");
  lead.className = "sval-site-enabled-lead";
  lead.htmlFor = box.id;
  lead.id = `${key}-lead`;
  const line = doc.createElementNS(html, "div");
  line.className = "sval-site-line";
  const words = doc.createElementNS(html, "div");
  words.className = "sval-site-enabled-words";
  if (scope.choice) {
    lead.textContent = text("extensions-menu-enabled-on");
    const dropdown = new lazy.ScopeDropdown(doc, {
      id: `${key}-scope`,
      choices: lazy.scopeChoices(scope),
      current: at,
      look: "pill",
      labelledBy: [lead],
      onPick: picked => {
        const sites = pickedSites.get(win) ?? new Map();
        if (picked === scope.site) {
          sites.set(id, picked);
        } else {
          sites.delete(id);
        }
        pickedSites.set(win, sites);
        resetPickedOnClose(win, view);
        SvalExtensionsMenu.addSwitches(win, view);
        doc.getElementById(`${key}-scope-button`)?.focus();
      },
    }).listen();
    words.append(lead, dropdown.root);
    box.setAttribute("aria-labelledby", `${lead.id} ${key}-scope-value`);
  } else {
    lead.textContent = text("extensions-menu-enabled-on-site", { site: at });
    words.append(lead);
  }
  line.append(box, words);
  const kept =
    scope.choice &&
    at === scope.site &&
    lazy.SvalExtensionSites.ruleFor(id, scope.host) &&
    lazy.keepsLine(scope.host, [name]);
  if (kept) {
    const note = doc.createElementNS(html, "span");
    note.className = "sval-scope-keeps";
    note.textContent = kept;
    line.append(note);
  }
  return line;
}

/**
 * @param {Element} row A row of the menu.
 * @returns {?string} The id of its extension.
 */
function idOf(row) {
  return (
    row.getAttribute("extension-id") ??
    row.querySelector("[data-extensionid]")?.dataset.extensionid ??
    null
  );
}

/**
 * What an extension can do on a site, in the order a row's message names
 * them. Each has a phrase of its own, `extensions-menu-can-` and its key.
 */
const CAPABILITIES = ["pages", "requests", "block", "cookies", "navigation"];

/**
 * The sentence that lists as many phrases as its place here, and the
 * variable each phrase goes in as.
 */
const CAN_SENTENCES = [
  "extensions-menu-can-nothing",
  "extensions-menu-can-one",
  "extensions-menu-can-two",
  "extensions-menu-can-three",
  "extensions-menu-can-four",
];
const CAN_PLACES = ["first", "second", "third", "fourth"];

/**
 * What `policy`'s extension can do on the site of `uri`, from what it
 * declares. Its pages, requests and cookies need the site in its host
 * access (`canAccessURI`), or for its pages a content script matching the
 * site; its navigation events need none (`ext-webNavigation.js`).
 *
 * @param {WebExtensionPolicy} policy
 * @param {nsIURI} uri
 * @returns {string[]} Keys of `CAPABILITIES`.
 */
function capabilitiesOn(policy, uri) {
  const host = policy.canAccessURI(uri);
  const has = name => policy.permissions.includes(name);
  const can = new Set();
  if (host || policy.contentScripts.some(cs => cs.matchesURI(uri))) {
    can.add("pages");
  }
  if (host && has("webRequest")) {
    can.add(has("webRequestBlocking") ? "block" : "requests");
  }
  if (host && has("cookies")) {
    can.add("cookies");
  }
  if (has("webNavigation")) {
    can.add("navigation");
  }
  return CAPABILITIES.filter(key => can.has(key));
}

/**
 * @param {string[]} keys Keys of `CAPABILITIES`.
 * @param {string} site
 * @returns {string} The sentence a row's message shows for them.
 */
function sentenceOf(keys, site) {
  const phrases = keys.map((key, i) => [
    CAN_PLACES[i],
    text(`extensions-menu-can-${key}`, { site }),
  ]);
  return text(CAN_SENTENCES[keys.length], {
    site,
    ...Object.fromEntries(phrases),
  });
}

/**
 * Shows in `row` what its extension can do on the site, in a message of
 * Sval's own under the extension's name, in place of Firefox's, which
 * `sval-header.css` hides. Firefox rewrites its message whenever the
 * extension's button changes (`updateButton`, ext-browserAction.js), and
 * never touches this one. `data-sval-can` names the capabilities shown.
 *
 * @param {Element} row
 * @param {string[]} keys Keys of `CAPABILITIES`; none while it is off.
 * @param {string} site
 */
function showCapabilities(row, keys, site) {
  const contents = row.querySelector(".unified-extensions-item-contents");
  if (!contents) {
    return;
  }
  let message = contents.querySelector(":scope > .sval-site-message");
  if (!message) {
    message = row.ownerDocument.createXULElement("label");
    message.className = "unified-extensions-item-message sval-site-message";
    contents.append(message);
  }
  message.textContent = sentenceOf(keys, site);
  message.dataset.svalCan = keys.join(" ");
}

/**
 * Gives `row` a pin button (`pinButton`), before its menu button, for an
 * extension with a toolbar button: pressed while the button is on the
 * toolbar. A click pins or unpins it as the row's menu does
 * (`gUnifiedExtensions.onPinToToolbarChange`) and lists the menu again.
 *
 * @param {Window} win
 * @param {Element} list The menu's `.unified-extensions-list`.
 * @param {Element} row
 */
function addPin(win, list, row) {
  const widgetId = row.dataset.widgetId;
  const placement = widgetId && CustomizableUI.getPlacementOfWidget(widgetId);
  const menuButton = row.querySelector(".unified-extensions-item-menu-button");
  const id = idOf(row);
  const scopes = lazy.SvalExtensionWorkspaces;
  if (!placement || !menuButton || !id || scopes.leavesOutPins(win)) {
    return;
  }
  const ws = scopes.workspaceOfWindow(win);
  const onToolbar = placement.area !== CustomizableUI.AREA_ADDONS;
  // A button on the toolbar of other Workspaces alone reads as unpinned in
  // this window, and pinning it here adds this Workspace (spec §2.4).
  const pinned = onToolbar && scopes.pinShowsIn(id, ws);
  const pin = lazy.pinButton(win.document, {
    title: text(pinned ? "extensions-menu-unpin" : "extensions-menu-pin"),
    pinned,
    onClick: () => {
      const { gUnifiedExtensions } = win;
      if (onToolbar && !pinned) {
        scopes.setPinScope(id, [...(scopes.pinScope(id) ?? []), ws]);
      } else {
        if (!pinned) {
          gUnifiedExtensions._maybeMoveWidgetNodeBack(widgetId);
        }
        gUnifiedExtensions.pinToToolbar(widgetId, !pinned);
      }
      const view = list.closest("panelview") ?? list;
      SvalExtensionsMenu.listAll(win, list);
      SvalExtensionsMenu.addSwitches(win, view);
      SvalExtensionsMenu.addPageActions(win, view);
    },
  });
  menuButton.before(pin);
}

/**
 * @param {string} id An extension's id.
 * @returns {Array<{id: string}>} the Workspaces it is available in.
 */
function offeredFor(id) {
  const scopes = lazy.SvalExtensionWorkspaces;
  return scopes.offered().filter(each => scopes.isAvailableIn(id, each.id));
}

/**
 * Whether an extension's context menu offers its "Show in" submenu: while
 * its button is pinned, and it is available in more than one Workspace,
 * since one leaves nothing to choose (spec §2.2).
 *
 * @param {?string} id The extension's id.
 * @param {?string} widgetId Its toolbar button's widget id.
 * @returns {boolean}
 */
function offersShowIn(id, widgetId) {
  const area = widgetId && CustomizableUI.getPlacementOfWidget(widgetId)?.area;
  const pinned = !!area && area !== CustomizableUI.AREA_ADDONS;
  return !!id && pinned && offeredFor(id).length > 1;
}

/**
 * The items of a pinned extension's "Show in" submenu (spec §2.2): Select
 * all, Deselect all, and a checkbox per Workspace the extension is
 * available in, ticked where its button shows. The items leave the menu
 * open while the user ticks.
 *
 * Each box is `showIn:` and its Workspace's id, the id its data.
 *
 * @param {string} id The extension's id.
 * @returns {Array<object|string>}
 */
function showInItems(id) {
  const offered = offeredFor(id);
  const scope = lazy.SvalExtensionWorkspaces.pinScope(id);
  return [
    {
      id: "showInAll",
      label: text("extensions-menu-select-all"),
      closemenu: "none",
    },
    {
      id: "showInNone",
      label: text("extensions-menu-deselect-all"),
      closemenu: "none",
    },
    "separator",
    ...offered.map(({ id: ws, name, emoji }) => ({
      id: `showIn:${ws}`,
      label: emoji ? `${emoji} ${name}` : name,
      type: "checkbox",
      autocheck: false,
      closemenu: "none",
      checked: !scope || scope.includes(ws),
      data: ws,
    })),
  ];
}

/**
 * Takes a command in a "Show in" submenu: a box ticks or unticks, and
 * Select all and Deselect all tick every box or none. Each pick is written
 * as it is made: macOS draws the menu natively and may fire an item's
 * command after the menu has hidden.
 *
 * @param {Element} item The item chosen.
 * @param {string} id The extension's id.
 * @returns {boolean} Whether the item was the submenu's.
 */
function pickShowIn(item, id) {
  const popup = item.parentElement;
  const command = item.getAttribute(lazy.MENU_ID_ATTR) ?? "";
  if (command.startsWith("showIn:")) {
    if (item.getAttribute("checked") === "true") {
      item.removeAttribute("checked");
    } else {
      item.setAttribute("checked", "true");
    }
  } else if (command === "showInAll" || command === "showInNone") {
    for (const box of popup.querySelectorAll(SHOW_IN_BOXES)) {
      if (command === "showInAll") {
        box.setAttribute("checked", "true");
      } else {
        box.removeAttribute("checked");
      }
    }
  } else {
    return false;
  }
  applyShowIn(popup, id);
  return true;
}

/**
 * Writes what a "Show in" submenu holds: every Workspace ticked is every
 * Workspace, none ticked drops the change, as a pin's does
 * (`SvalPinsModel.scopeFor`).
 *
 * @param {Element} popup
 * @param {string} id
 */
function applyShowIn(popup, id) {
  const boxes = [...popup.querySelectorAll(SHOW_IN_BOXES)];
  const ticked = boxes
    .filter(box => box.getAttribute("checked") === "true")
    .map(box => lazy.SvalMenu.dataOf(box));
  if (!ticked.length) {
    return;
  }
  lazy.SvalExtensionWorkspaces.setPinScope(
    id,
    ticked.length === boxes.length ? null : ticked
  );
}

/**
 * The sidebar of an extension in `win`: the one ext-sidebarAction.js
 * registers (`SvalSidebar.registerExtension`) for each window the
 * extension can reach.
 *
 * @param {Window} win A browser window.
 * @param {?string} id The extension's id.
 * @returns {?string} The sidebar's command id, or null for an extension
 *   with no sidebar in `win`.
 */
function sidebarOf(win, id) {
  if (!id) {
    return null;
  }
  for (const [commandID, sidebar] of win.SvalSidebar.extensionSidebars) {
    if (sidebar.extensionId === id) {
      return commandID;
    }
  }
  return null;
}

/**
 * Draws `row` as the extension's toolbar button shows for the selected tab
 * (`updateButton` in ext-browserAction.js): the action's icon, title and
 * badge for the tab, and its button disabled while the action is off there
 * or the extension is (`SvalExtensionSites.offText`).
 *
 * @param {Window} win A browser window.
 * @param {Element} row A row of the menu's list (`listAll`).
 * @param {object} action The extension's browser action.
 */
function drawRow(win, row, action) {
  const { extension } = action;
  const tab = lazy.SvalTabBrowser.of(win).selectedTab;
  const data = action.action.getContextData(tab);
  const offText = lazy.SvalExtensionSites.offText(extension, tab);
  const button = row.querySelector(".unified-extensions-item-action-button");
  button.disabled = !data.enabled || !!offText;
  button.setAttribute("tooltiptext", offText ?? data.title ?? extension.name);
  const { icon } = lazy.ExtensionParent.IconDetails.getPreferredIcon(
    data.icon,
    extension,
    32 * win.devicePixelRatio
  );
  // A Peek has no panel and wears no Workspace's colour.
  const dark = win.SvalPanel
    ? win.SvalPanel.windowBlockSurface().surfaceDark
    : win.matchMedia("(prefers-color-scheme: dark)").matches;
  const src = typeof icon === "object" ? icon[dark ? "dark" : "light"] : icon;
  if (src) {
    row.querySelector(".unified-extensions-item-icon").setAttribute("src", src);
  }
  const doc = win.document;
  let badge = row.querySelector(".sval-extension-badge");
  if (!data.badgeText) {
    badge?.remove();
    return;
  }
  if (!badge) {
    badge = doc.createElementNS("http://www.w3.org/1999/xhtml", "span");
    badge.className = "sval-extension-badge";
    row.querySelector(".unified-extensions-item-icon").after(badge);
  }
  badge.textContent = data.badgeText;
  const color = ([r, g, b, a]) => `rgba(${r}, ${g}, ${b}, ${a / 255})`;
  badge.style.backgroundColor = color(data.badgeBackgroundColor);
  badge.style.color = color(action.action.getTextColor(data));
}

/**
 * Shows `row` off, or on again: an extension off for the selected tab's page
 * shows greyed, and its row's button does nothing. The row of an extension
 * with a toolbar button is Sval's own (`listAll`), so its button is
 * disabled here.
 *
 * @param {Element} row
 * @param {boolean} off
 */
function markOff(row, off) {
  row.toggleAttribute("data-sval-site-off", off);
  if (row.dataset.widgetId) {
    const action = row.querySelector(".unified-extensions-item-action-button");
    if (action) {
      action.disabled = off;
    }
  }
}

export const SvalExtensionsMenu = {
  /**
   * The "Show in" submenu's item for an extension button's menu
   * (`SvalExtensionButtonMenu`), shown where {@link offersShowIn} offers it.
   * Its commands go to {@link SvalExtensionsMenu.pickShowIn}.
   *
   * @param {string} id The extension's id.
   * @param {string} widgetId Its toolbar button's widget id.
   * @returns {object} the submenu's item, for `SvalMenu`.
   */
  showInItem(id, widgetId) {
    return {
      id: "showIn",
      label: text("extensions-menu-pin-in"),
      hidden: !offersShowIn(id, widgetId),
      fill: () => showInItems(id),
    };
  },

  pickShowIn,

  /**
   * The View in Sidebar item for an extension button's menu
   * (`SvalExtensionButtonMenu`), shown for an extension with a sidebar in
   * `win` and ticked while that sidebar is the one showing. Its command goes
   * to {@link SvalExtensionsMenu.toggleSidebar}.
   *
   * @param {Window} win A browser window.
   * @param {string} id The extension's id.
   * @returns {object} the item, for `SvalMenu`.
   */
  sidebarItem(win, id) {
    const sidebar = sidebarOf(win, id);
    return {
      id: "sidebar",
      label: text("extensions-menu-view-in-sidebar"),
      type: "checkbox",
      autocheck: false,
      hidden: !sidebar,
      checked: !!sidebar && win.SvalSidebar.currentID === sidebar,
    };
  },

  /**
   * Shows the sidebar of an extension in `win`, or closes it while it is
   * the one showing (`SvalSidebar.toggle`).
   *
   * @param {Window} win A browser window.
   * @param {string} id The extension's id.
   */
  toggleSidebar(win, id) {
    const sidebar = sidebarOf(win, id);
    if (sidebar) {
      win.SvalSidebar.toggle(sidebar);
    }
  },

  /**
   * Gives the context menu of an extension's row in the extensions menu a
   * View in Sidebar item before `before`, as {@link sidebarItem} draws it in
   * an extension button's menu.
   *
   * @param {Element} menu The context menu's `menupopup`.
   * @param {?string} id The extension's id, if the menu is an extension's.
   * @param {Element} before The item the View in Sidebar item goes before.
   */
  updateSidebarItem(menu, id, before) {
    const doc = menu.ownerDocument;
    const win = doc.defaultView;
    let item = menu.querySelector(":scope > .sval-extension-sidebar");
    if (!item) {
      item = doc.createXULElement("menuitem");
      item.className = "sval-extension-sidebar";
      item.setAttribute("label", text("extensions-menu-view-in-sidebar"));
      item.setAttribute("type", "checkbox");
      item.setAttribute("autocheck", "false");
      item.addEventListener("command", () =>
        this.toggleSidebar(win, item.dataset.extensionId)
      );
      before.before(item);
    }
    const { hidden, checked } = this.sidebarItem(win, id);
    item.hidden = hidden;
    item.toggleAttribute("checked", checked);
    if (id) {
      item.dataset.extensionId = id;
    }
  },

  /**
   * Asks in `win` whether to disable an extension, and disables it on a
   * yes. A disabled extension leaves the extensions menu and the toolbar,
   * and Settings' Extensions page turns it back on.
   *
   * @param {Window} win A browser window.
   * @param {string} id The extension's id.
   */
  async confirmDisable(win, id) {
    const addon = await lazy.AddonManager.getAddonByID(id);
    if (!addon) {
      return;
    }
    const { ok } = await lazy.openSvalDialog(win, {
      state: "disable-extension",
      title: text("extensions-menu-disable-title", { name: addon.name }),
      body: text("extensions-menu-disable-body", { name: addon.name }),
      primary: text("extensions-menu-disable-confirm"),
    });
    if (ok) {
      await addon.disable();
    }
  },

  /**
   * Whether the add-on lets the user disable it: one an enterprise policy
   * installed may not.
   *
   * @param {string} id The extension's id.
   * @returns {Promise<boolean>}
   */
  async canDisable(id) {
    const addon = await lazy.AddonManager.getAddonByID(id);
    return !!(addon?.permissions & lazy.AddonManager.PERM_CAN_DISABLE);
  },

  /**
   * Gives the context menu of an extension's row in the extensions menu a
   * Disable Extension… item before `before`, disabled for an add-on that
   * cannot be disabled.
   *
   * @param {Element} menu The context menu's `menupopup`.
   * @param {?string} id The extension's id, if the menu is an extension's.
   * @param {Element} before The item it goes before.
   */
  updateDisableItem(menu, id, before) {
    const doc = menu.ownerDocument;
    const win = doc.defaultView;
    let item = menu.querySelector(":scope > .sval-extension-disable");
    if (!item) {
      item = doc.createXULElement("menuitem");
      item.className = "sval-extension-disable";
      item.setAttribute("label", text("extensions-menu-disable"));
      item.addEventListener("command", () =>
        this.confirmDisable(win, item.dataset.extensionId)
      );
      before.before(item);
    }
    item.hidden = !id;
    if (id) {
      item.dataset.extensionId = id;
      item.disabled = false;
      this.canDisable(id).then(can => {
        item.disabled = !can;
      });
    }
  },

  /**
   * Gives the context menu of an extension's row in the extensions menu a
   * "Show in" submenu after `after` while the extension is pinned (spec
   * §2.2), and hides it otherwise.
   *
   * The menu's lines are tidied last, after the menu was tidied as it
   * opened.
   *
   * @param {Element} menu The context menu's `menupopup`.
   * @param {?string} id The extension's id, if the menu is an extension's.
   * @param {?string} widgetId Its toolbar button's widget id.
   * @param {?Element} after The menu's Pin to Toolbar item.
   */
  updateShowIn(menu, id, widgetId, after) {
    const doc = menu.ownerDocument;
    let showIn = menu.querySelector(":scope > .sval-extension-show-in");
    if (!showIn && after) {
      showIn = doc.createXULElement("menu");
      showIn.className = "sval-extension-show-in";
      showIn.setAttribute("label", text("extensions-menu-pin-in"));
      const popup = doc.createXULElement("menupopup");
      popup.addEventListener("popupshowing", event => {
        if (event.target === popup) {
          lazy.SvalMenu.fill(popup, showInItems(showIn.dataset.extensionId));
        }
      });
      popup.addEventListener("command", event => {
        // The extensions menu closes on any command in a row's menu
        // (`gUnifiedExtensions.onContextMenuCommand`), and these leave both
        // open while the user ticks.
        event.stopPropagation();
        pickShowIn(event.target, showIn.dataset.extensionId);
      });
      showIn.append(popup);
      after.after(showIn);
    }
    if (showIn) {
      showIn.hidden = !offersShowIn(id, widgetId);
      if (id) {
        showIn.dataset.extensionId = id;
      }
    }
    if (after && lazy.SvalExtensionWorkspaces.leavesOutPins(doc.defaultView)) {
      after.hidden = true;
      showIn.hidden = true;
    }
    lazy.tidySeparators(menu);
  },

  /**
   * Draws the open menu's row for extension `id` in `win` again, as its
   * toolbar button changes (`updateWindow` in ext-browserAction.js) or, for
   * an extension with none, its sites do (`SvalExtensionSites`).
   *
   * @param {Window} win A browser window.
   * @param {string} id The extension's id.
   */
  drawRow(win, id) {
    const panel = win.gUnifiedExtensions?._panel;
    const policy = WebExtensionPolicy.getByID(id);
    if (panel?.state !== "open" || !policy) {
      return;
    }
    const row = [...panel.querySelectorAll(ROWS)].find(
      each => each.getAttribute("extension-id") === id
    );
    if (!row) {
      return;
    }
    row.toggleAttribute(
      "attention",
      lazy.OriginControls.getAttentionState(policy, win).attention
    );
    if (row.dataset.widgetId) {
      drawRow(win, row, win.gUnifiedExtensions.browserActionFor(policy));
    }
  },

  /**
   * Lists the open menu's extensions again after a pin or an unpin moved a
   * button out of the menu's list or into it, as the row's own Pin to
   * Toolbar does (`gUnifiedExtensions.onPinToToolbarChange`).
   *
   * @param {Window} win A browser window.
   */
  redrawOpen(win) {
    const { gUnifiedExtensions } = win;
    const list = win.document.querySelector(
      "#unified-extensions-view .unified-extensions-list"
    );
    if (list && gUnifiedExtensions._panel?.state === "open") {
      this.listAll(win, list);
      this.addSwitches(win, gUnifiedExtensions._panel);
      this.addPageActions(win, gUnifiedExtensions._panel);
    }
  },

  /**
   * Gives `list` a row for each extension of `win` with a toolbar button,
   * among the rows Firefox drew for those without one, by name, so a pin
   * or an unpin moves no row. A row names its button in `data-widget-id`,
   * which the row's menu pins and unpins by. Rows from an earlier call go
   * first, so a call after a pin or an unpin leaves the list as a fresh one
   * would be. Clicking a row opens its extension as its button does. Every
   * row with a button gets a pin button (`addPin`).
   *
   * @param {Window} win A browser window.
   * @param {Element} list The menu's `.unified-extensions-list`.
   */
  listAll(win, list) {
    for (const row of list.querySelectorAll(":scope > [data-widget-id]")) {
      row.remove();
    }
    const { gUnifiedExtensions } = win;
    for (const pin of list.querySelectorAll(".sval-pin-button")) {
      pin.remove();
    }
    for (const policy of gUnifiedExtensions.getActivePolicies()) {
      const action = gUnifiedExtensions.browserActionFor(policy);
      const widgetId = action?.widget?.id;
      if (!widgetId || !CustomizableUI.getPlacementOfWidget(widgetId)) {
        continue;
      }
      const row = win.document.createElement("unified-extensions-item");
      row.setExtension(policy.extension);
      row.dataset.widgetId = widgetId;
      const before = [...list.children].find(
        other =>
          other.extension &&
          other.extension.name.localeCompare(policy.extension.name) > 0
      );
      list.insertBefore(row, before ?? null);
      // A row does what the extension's button does, through the browser
      // action's own `triggerAction`, once the menu has closed: the action
      // opens its popup on its button, the menu included for a button the
      // menu holds, and refuses while the menu is open.
      const button = row.querySelector(
        ".unified-extensions-item-action-button"
      );
      button.addEventListener("command", event => {
        event.stopPropagation();
        const panel = button.closest("panel");
        const trigger = () =>
          gUnifiedExtensions.browserActionFor(policy)?.triggerAction(win);
        if (panel?.state === "open") {
          panel.addEventListener("popuphidden", trigger, { once: true });
          win.PanelMultiView.hidePopup(panel);
        } else {
          trigger();
        }
      });
      // A middle click goes to the extension as one on its button does,
      // through the browser action's own handler.
      button.addEventListener("auxclick", event => {
        if (event.button === 1) {
          action.handleEvent(event);
        }
      });
      drawRow(win, row, action);
      addPin(win, list, row);
    }
  },

  /**
   * Gives each row of the menu in `view` an "Enabled on" checkbox for the
   * selected tab's host, or its site once picked in the row's dropdown, on
   * a line of its own under the extension's name and message, for an
   * extension that can reach the site (`OriginControls.getState`). Ticking
   * it hands the change to every process, then reloads the site's tabs,
   * whose pages hold what the extension put there. A row of an extension
   * that is off carries `data-sval-site-off`.
   *
   * @param {Window} win A browser window.
   * @param {Element} view The menu's panelview.
   */
  addSwitches(win, view) {
    const scope = scopeOfSelectedTab(win);
    const picked = pickedSites.get(win);
    const tab = lazy.SvalTabBrowser.of(win).selectedTab;
    for (const row of view.querySelectorAll(ROWS)) {
      row.querySelector(":scope > .sval-site-line")?.remove();
      row.querySelector(".sval-site-message")?.remove();
      row.removeAttribute("data-sval-site-off");
      const id = idOf(row);
      const policy = id && WebExtensionPolicy.getByID(id);
      if (
        !scope ||
        !policy ||
        lazy.OriginControls.getState(policy, tab).noAccess
      ) {
        continue;
      }
      const at = picked?.get(id) === scope.site ? scope.site : scope.host;
      const off = lazy.SvalExtensionSites.isOff(id, at);
      markOff(row, off);
      const can = capabilitiesOn(
        policy,
        lazy.SvalTabBrowser.of(win).selectedBrowser.currentURI
      );
      showCapabilities(row, off ? [] : can, at);
      const line = enabledLine(win, view, {
        id,
        name: policy.name,
        scope,
        at,
        off,
        onChange: enabled => {
          markOff(row, !enabled);
          showCapabilities(row, enabled ? can : [], at);
          lazy.SvalExtensionSites.setOff(id, at, !enabled)
            .then(() => lazy.SvalExtensionSites.reloadSite(at))
            .catch(err =>
              lazy.SvalLog.warn(
                `an extension's site checkbox did not apply: ${lazy.SvalLog.errorName(err)}`
              )
            );
        },
      });
      const wrapper = row.querySelector(
        ":scope > .unified-extensions-item-row-wrapper"
      );
      if (wrapper) {
        wrapper.after(line);
      } else {
        row.append(line);
      }
    }
  },

  /**
   * Gives each row of the menu in `view` its extension's page action for the
   * selected tab, while the action shows there (`sval-page-actions.js`): a
   * button with the action's icon and title before the row's pin. A click
   * closes the menu, then runs the action as Firefox's address field button
   * did, and an action with a popup opens it on the extensions button.
   * The row's icon carries the dot while the toolbar shows no button of the
   * extension's (`BrowserPageActions.offeredInMenu`).
   *
   * @param {Window} win A browser window.
   * @param {Element} view The menu's panelview.
   */
  addPageActions(win, view) {
    const doc = win.document;
    const shown = win.BrowserPageActions.shownExtensionActions();
    const inMenu = win.BrowserPageActions.offeredInMenu();
    for (const row of view.querySelectorAll(ROWS)) {
      row.querySelector(".sval-page-action")?.remove();
      const id = idOf(row);
      row.toggleAttribute("sval-page-action", inMenu.has(id));
      const action = id && shown.find(each => each.extensionID === id);
      const before =
        row.querySelector(".sval-pin-button") ??
        row.querySelector(".unified-extensions-item-menu-button");
      if (!action || !before) {
        continue;
      }
      const title = action.getTitle(win);
      const button = doc.createElementNS(
        "http://www.w3.org/1999/xhtml",
        "button"
      );
      button.type = "button";
      button.className = "sval-page-action";
      button.title = title;
      button.setAttribute("aria-label", title);
      const glyph = doc.createElementNS("http://www.w3.org/1999/xhtml", "span");
      glyph.className = "sval-page-action-glyph";
      for (const [prop, value] of Object.entries(
        action.getIconProperties(win)
      )) {
        glyph.style.setProperty(prop, value);
      }
      button.append(glyph);
      button.addEventListener("click", event => {
        const panel = button.closest("panel");
        const run = () =>
          win.BrowserPageActions.doCommandForAction(action, event, button);
        if (panel?.state === "open") {
          panel.addEventListener("popuphidden", run, { once: true });
          win.PanelMultiView.hidePopup(panel);
        } else {
          run();
        }
      });
      before.before(button);
    }
  },

  /**
   * Has the menus API add the extension's own items for one of its buttons
   * to its row's context menu, as Firefox has each button's menu do
   * (`updateContextMenu` in ext-browserAction.js, `handleEvent` in
   * ext-pageAction.js). A right-click on the row's page action
   * ({@link addPageActions}) is that action's menu. Anywhere else in the row
   * the menu is the browser action's, or the page action's while the row
   * shows one for an extension without a browser action. An extension with
   * both can give each button its own copy of an item, and one menu holding
   * both sets would list that item twice.
   *
   * @param {Window} win A browser window.
   * @param {Element} menu The row's context menu, showing.
   * @param {string} id The extension's id.
   */
  addActionItems(win, menu, id) {
    const policy = WebExtensionPolicy.getByID(id);
    const extension = policy?.extension;
    if (!extension) {
      return;
    }
    const onPageAction = !!menu.triggerNode?.closest?.(".sval-page-action");
    const browserAction =
      !onPageAction && win.gUnifiedExtensions.browserActionFor(policy);
    if (browserAction) {
      browserAction.updateContextMenu(menu);
      return;
    }
    if (
      (extension.hasPermission("menus") ||
        extension.hasPermission("contextMenus")) &&
      win.BrowserPageActions.shownExtensionActions().some(
        action => action.extensionID === id
      )
    ) {
      lazy.ExtensionParent.apiManager.global.actionContextMenu({
        extension,
        onPageAction: true,
        menu,
      });
    }
  },
};
