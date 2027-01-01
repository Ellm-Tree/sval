/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The sidebar: the area beside the page, on the Workspace panel's other
 * side, that shows one sidebar at a time: History, Markup Notes or an
 * extension's (`sidebar_action`). Each browser window has its own, as
 * `window.SvalSidebar`, which the extension API (`ext-sidebarAction.js`),
 * the session store and the rest of Firefox's code reach it by.
 *
 * - **The top row** shows while an extension has a sidebar in the window
 *   (extension-compatibility spec §6): a pill naming the sidebar showing,
 *   whose menu lists History and each extension's sidebar, and a button
 *   that closes it. Markup's page has a head of its own, which leaves the
 *   mode, so the row stays out of its way.
 * - **The edge** resizes it as the panel's resizes the panel (`SvalEdge`).
 *   The width is this device's, and every window takes it.
 * - **It slides** in and out as the panel does (`SvalSlide`). It is closed
 *   from the moment it starts to slide out, and its page unloads once the
 *   slide ends. A show asked for mid-slide takes the slide back, page and
 *   all.
 * - **After a restart** each window shows the sidebar it had
 *   (`sessionState`, `restore`). A new window opens with none, and a Peek
 *   or a popup never shows one.
 *
 * The page it shows hears `SvalSidebarFocused` when a person opens it, and
 * unloads once the sidebar has closed or another sidebar took its place. The
 * window hears {@link SIDEBAR_CHANGED} whenever which sidebar shows, or the
 * list, changes.
 */

import {
  slide,
  slideIn,
  settle,
} from "moz-src:///browser/components/sval/SvalSlide.sys.mjs";
import { buildEdge } from "moz-src:///browser/components/sval/SvalEdge.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  PANEL_URL: "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
});

/** History's sidebar. */
export const HISTORY_SIDEBAR = "viewHistorySidebar";

/** Markup Notes' sidebar, which is the Markup mode (markup spec §3.1). */
export const MARKUP_SIDEBAR = "viewMarkupSidebar";

/** Fired on the window when which sidebar shows, or the list, changes. */
export const SIDEBAR_CHANGED = "SvalSidebarChanged";

/** This device's width for the sidebar, in CSS pixels; 0 for the default. */
export const WIDTH_PREF = "browser.sval.sidebar.width";

const CSS_URL = "chrome://browser/content/sval/sval-sidebar.css";
const BOX_ID = "sval-sidebar";
const MENU_ID = "sval-sidebar-menu";
/** The panel's side, on its container (`SvalPanel._applyPlacement`). */
const PLACEMENT_ATTR = "sval-placement";
/** The sidebar showing, on the box, which the History button reads. */
const SHOWING_ATTR = "sval-showing";
const XHTML = "http://www.w3.org/1999/xhtml";

/**
 * The sidebars of the browser's own, by id, as each window lists them. Each
 * reads its title when asked, in Sval's language then.
 *
 * @returns {Map<string, object>}
 */
function builtIn() {
  return new Map([
    [
      HISTORY_SIDEBAR,
      {
        get title() {
          return text("sidebar-history");
        },
        url: lazy.PANEL_URL,
        iconUrl: lazy.iconURL("history"),
        keyId: "key_gotoHistory",
      },
    ],
    [
      MARKUP_SIDEBAR,
      {
        get title() {
          return text("sidebar-markup-notes");
        },
        url: "chrome://browser/content/sval/markup-sidebar.html",
        iconUrl: lazy.iconURL("markup"),
      },
    ],
  ]);
}

/** One window's sidebar. */
class WindowSidebar {
  #win;
  /** The box, or null in a window that never shows a sidebar. */
  #box = null;
  #browser = null;
  #header = null;
  #name = null;
  #sidebars = builtIn();
  /** The sidebar showing, or "" while none does. */
  #current = "";
  /** The sidebar sliding out, whose page unloads once it is out. */
  #leaving = null;
  /** Ends the hide in progress, as it ends or a show takes it back. */
  #hidden = null;
  /** Ends each show waiting for its page, should the page unload first. */
  #loadEnds = new Set();

  /**
   * The sidebar showing or last shown in this window. It survives a hide
   * that an extension's going makes, so that extension's sidebar comes back
   * as it starts again (`ext-sidebarAction.js`, `build`), and is cleared by
   * a person's hide.
   *
   * @type {?string}
   */
  lastOpenedId = null;

  /** @param {Window} win */
  constructor(win) {
    this.#win = win;
  }

  /** The `<browser>` that holds the sidebar's page. */
  get browser() {
    return this.#browser;
  }

  /** Whether a sidebar shows, one sliding in included. */
  get isOpen() {
    return !!this.#current;
  }

  /** The id of the sidebar showing, or "" while none does. */
  get currentID() {
    return this.#current;
  }

  /**
   * Every sidebar this window can show, by id: `title`, `url`, `iconUrl`,
   * and for an extension's, `extensionId` and `onload`.
   *
   * @returns {Map<string, object>}
   */
  get sidebars() {
    return this.#sidebars;
  }

  /**
   * The extensions' sidebars, in the order they were added.
   *
   * @returns {Array<[string, object]>}
   */
  get extensionSidebars() {
    return [...this.#sidebars].filter(([, s]) => s.extensionId);
  }

  /**
   * Builds the box, beside the page and before the window's first layout.
   */
  build() {
    const win = this.#win;
    const doc = win.document;
    win.windowUtils.loadSheetUsingURIString(
      CSS_URL,
      win.windowUtils.AUTHOR_SHEET
    );
    const box = doc.createXULElement("vbox");
    box.id = BOX_ID;
    box.hidden = true;

    const header = doc.createXULElement("hbox");
    header.id = "sval-sidebar-header";
    header.setAttribute("align", "center");
    header.hidden = true;
    const name = doc.createElementNS(XHTML, "sval-button");
    name.id = "sval-sidebar-name";
    name.setAttribute("type", "quiet");
    name.setAttribute("size", "small");
    name.setAttribute("aria-haspopup", "menu");
    name.setAttribute("aria-expanded", "false");
    name.addEventListener("click", () => this.#openMenu());
    const close = doc.createElementNS(XHTML, "sval-button");
    close.id = "sval-sidebar-close";
    close.setAttribute("type", "icon");
    close.setAttribute("size", "small");
    close.setAttribute("icon", lazy.iconURL("close"));
    close.addEventListener("click", () => this.hide());
    header.append(name, close);

    // Firefox's tab dialogs open over the stack a sidebar's page is in
    // (`TabDialogBox._containerFor`).
    const stack = doc.createXULElement("stack");
    stack.id = "sval-sidebar-stack";
    const browser = doc.createXULElement("browser");
    browser.id = "sval-sidebar-browser";
    for (const [attr, value] of [
      ["autoscroll", "false"],
      ["disablehistory", "true"],
      ["disablefullscreen", "true"],
      ["tooltip", "aHTMLTooltip"],
    ]) {
      browser.setAttribute(attr, value);
    }
    if (
      Services.prefs.getBoolPref(
        "browser.tabs.allow_transparent_browser",
        false
      )
    ) {
      browser.setAttribute("transparent", "true");
    }
    stack.append(browser);

    const edge = buildEdge(box, {
      className: "sval-sidebar-resizer",
      label: text("sidebar-resize"),
      keep: width => WindowSidebar.keepWidth(width),
    });
    box.append(header, stack, edge);
    doc.getElementById("browser").append(box);
    this.#box = box;
    this.#browser = browser;
    this.#header = header;
    this.#name = name;
    const label = () => {
      close.setAttribute("aria-label", text("sidebar-close"));
      close.setAttribute("title", text("sidebar-close"));
      edge.setAttribute("aria-label", text("sidebar-resize"));
      this.#drawHeader();
    };
    label();
    onLanguageChange(win, label);
    this.applyWidth();
    this.#followPanel();
  }

  /**
   * Shows sidebar `id`, or keeps it showing. Its page loads unless it is the
   * page shown already, as two extensions' sidebars share one page
   * (`webext-panels.xhtml`) and each loads its panel into it (`onload`).
   *
   * @param {string} id
   * @param {object} [options]
   * @param {boolean} [options.focus] Whether its page takes the keyboard,
   *   as when a person opens it, and not when a window restores it.
   * @param {boolean} [options.animate] Whether it slides in, as it does
   *   unless a window opens with it.
   * @returns {Promise<boolean>} whether it shows.
   */
  async show(id, { focus = true, animate = true } = {}) {
    const sidebar = this.#sidebars.get(id);
    if (!sidebar || !this.#allowed) {
      return false;
    }
    const box = this.#box;
    const takingBack = !!this.#leaving;
    if (takingBack) {
      this.#leaving = null;
      this.#hidden?.();
      this.#hidden = null;
    }
    this.#current = id;
    this.lastOpenedId = id;
    box.setAttribute(SHOWING_ATTR, id);
    this.#drawHeader();
    if (box.hidden) {
      box.hidden = false;
      if (animate && !box.hasAttribute("sval-overlay")) {
        slideIn(box);
      }
    } else if (takingBack || box.hasAttribute("sval-collapsed")) {
      // A slide out still waiting for the page's color has not moved the
      // box yet. Left waiting, it starts once the color comes and slides
      // out the sidebar this show keeps, and the next hide's slide reads as
      // a second press that cancels both (`slide`).
      slide(box, true);
    }
    this.#changed();

    const browser = this.#browser;
    // A sidebar left before its page arrived leaves the document before it in
    // place with that page still on its way, so `src` is asked too.
    if (
      browser.getAttribute("src") !== sidebar.url ||
      browser.contentDocument?.location.href !== sidebar.url
    ) {
      // Heard as the load reaches the browser, before the page's own
      // listeners have run, so the rest waits for them (`setTimeout`).
      const loaded = new Promise(resolve => {
        this.#loadEnds.add(resolve);
        browser.addEventListener(
          "load",
          () => this.#win.setTimeout(resolve, 0),
          { capture: true, once: true }
        );
      });
      browser.setAttribute("src", sidebar.url);
      await loaded;
      this.#loadEnds.clear();
    }
    if (this.#current !== id) {
      return false;
    }
    try {
      sidebar.onload?.();
    } catch (err) {
      SvalLog.error(`sidebar: a panel did not load: ${SvalLog.errorName(err)}`);
    }
    if (focus) {
      browser.contentWindow?.dispatchEvent(
        new browser.contentWindow.CustomEvent("SvalSidebarFocused")
      );
    }
    return true;
  }

  /**
   * Closes the sidebar: at once for every reader of its state, and on the
   * screen once it has slid out, when its page unloads. The page goes to
   * the selected tab's.
   *
   * @param {object} [options]
   * @param {boolean} [options.forget] Whether it stops being the one the
   *   window last had, as when a person closes it. An extension that
   *   stops keeps its sidebar remembered, so it comes back as it restarts.
   * @returns {Promise<void>} once it is out of the window.
   */
  hide({ forget = true } = {}) {
    if (forget) {
      this.lastOpenedId = null;
    }
    if (!this.#current) {
      return Promise.resolve();
    }
    const box = this.#box;
    const leaving = this.#current;
    this.#current = "";
    this.#leaving = leaving;
    box.removeAttribute(SHOWING_ATTR);
    this.#changed();
    lazy.SvalTabBrowser.of(this.#win).selectedBrowser?.focus();
    return new Promise(resolve => {
      this.#hidden = resolve;
      slide(box, false, () => {
        if (this.#leaving !== leaving) {
          return;
        }
        this.#leaving = null;
        this.#unload();
        box.hidden = true;
        settle(box);
        this.#hidden = null;
        resolve();
      });
    });
  }

  /**
   * Shows sidebar `id`, or closes it while it is the one showing.
   *
   * @param {string} id
   * @returns {Promise}
   */
  toggle(id) {
    return this.#current === id ? this.hide() : this.show(id);
  }

  // ---------------------------------------------------- extensions' sidebars

  /**
   * Adds an extension's sidebar to this window's list
   * (`ext-sidebarAction.js`, for each window the extension can reach).
   *
   * @param {string} id
   * @param {object} props
   * @param {string} props.title
   * @param {string} props.iconUrl
   * @param {string} props.extensionId
   * @param {Function} props.onload Loads its panel into the shown page.
   */
  registerExtension(id, { title, iconUrl, extensionId, onload }) {
    this.#sidebars.set(id, {
      title,
      iconUrl,
      extensionId,
      onload,
      url: "chrome://browser/content/webext-panels.xhtml",
    });
    this.#drawHeader();
    this.#changed();
  }

  /**
   * Updates an extension's sidebar's title and icon, and loads its panel
   * again while it shows and its address changed.
   *
   * @param {string} id
   * @param {{iconUrl: string, label: string}} attributes
   * @param {boolean} [needsRefresh]
   */
  setExtensionAttributes(id, { iconUrl, label }, needsRefresh = false) {
    const sidebar = this.#sidebars.get(id);
    if (!sidebar) {
      return;
    }
    sidebar.iconUrl = iconUrl;
    sidebar.title = label;
    this.#drawHeader();
    this.#changed();
    if (needsRefresh && this.#current === id) {
      this.show(id, { focus: false });
    }
  }

  /**
   * Takes an extension's sidebar off the list, as the extension stops. A
   * stop is also an update, so the sidebar stays the one last had, and
   * the extension shows it again as it starts (`ext-sidebarAction.js`).
   *
   * @param {string} id
   */
  removeExtension(id) {
    if (!this.#sidebars.has(id)) {
      return;
    }
    // The page goes at once: its extension has stopped, and a sidebar shown
    // before the slide ends loads its own page.
    if (this.#current === id) {
      this.hide({ forget: false });
      this.#unload();
    }
    this.#sidebars.delete(id);
    this.#drawHeader();
    this.#changed();
  }

  // ------------------------------------------------------------- the session

  /**
   * What the session store keeps for this window: the sidebar showing.
   *
   * @returns {?{command: string}} null for a window that shows none.
   */
  sessionState() {
    return this.#allowed && this.#current ? { command: this.#current } : null;
  }

  /**
   * Shows the sidebar a restored window had. An extension's may not be on
   * the list yet: its extension starts later and shows it then, as the
   * one the window last had (`ext-sidebarAction.js`, `build`).
   *
   * @param {?{command: string}} state
   */
  restore(state) {
    const id = state?.command;
    if (!id || !this.#allowed) {
      return;
    }
    if (this.#sidebars.has(id)) {
      this.show(id, { focus: false, animate: false }).catch(err =>
        SvalLog.error(`sidebar: not restored: ${SvalLog.errorName(err)}`)
      );
    } else {
      this.lastOpenedId = id;
    }
  }

  // ------------------------------------------------------------------- width

  /** Draws the sidebar at this device's width, or the stylesheet's. */
  applyWidth() {
    const width = Services.prefs.getIntPref(WIDTH_PREF, 0);
    if (width > 0) {
      this.#box.style.width = `${width}px`;
    } else {
      this.#box.style.removeProperty("width");
    }
  }

  /**
   * Records this device's width, or null for the default, which every
   * window takes as the pref changes (`SvalSidebar.mount`).
   *
   * @param {?number} width CSS pixels.
   */
  static keepWidth(width) {
    if (width) {
      Services.prefs.setIntPref(WIDTH_PREF, width);
    } else {
      Services.prefs.clearUserPref(WIDTH_PREF);
    }
  }

  // ------------------------------------------------------------------ inside

  /** Whether this window shows a sidebar at all: not a Peek or a popup. */
  get #allowed() {
    return !!this.#box && this.#win.toolbar.visible;
  }

  /** Unloads the page, to free what it holds. */
  #unload() {
    for (const end of this.#loadEnds) {
      end();
    }
    this.#loadEnds.clear();
    const browser = this.#browser;
    // Gecko keeps a hidden browser's old document until about:blank loads,
    // which a hidden browser never does, so the blank document is made at
    // once (`nsIDocShell.createAboutBlankDocumentViewer`).
    browser.setAttribute("src", "about:blank");
    browser.docShell?.createAboutBlankDocumentViewer(null, null);
  }

  /**
   * The top row: shown while an extension has a sidebar here, over every
   * sidebar but Markup's, naming the one showing.
   */
  #drawHeader() {
    const id = this.#current;
    if (!id) {
      return;
    }
    const sidebar = this.#sidebars.get(id);
    this.#header.hidden =
      id === MARKUP_SIDEBAR || !this.extensionSidebars.length;
    this.#name.setAttribute("label", sidebar.title ?? "");
    this.#name.setAttribute("icon", sidebar.iconUrl ?? "");
  }

  /** The pill's menu: History and each extension's sidebar. */
  #openMenu() {
    const doc = this.#win.document;
    const name = this.#name;
    const menu = lazy.SvalMenu.create(doc, {
      name: MENU_ID,
      transient: true,
      build: () =>
        [
          [HISTORY_SIDEBAR, this.#sidebars.get(HISTORY_SIDEBAR)],
          ...this.extensionSidebars,
        ].map(([id, sidebar]) => ({
          id,
          label: sidebar.title,
          icon: sidebar.iconUrl,
          type: "checkbox",
          autocheck: false,
          checked: id === this.#current,
        })),
      onCommand: id => {
        this.show(id).catch(err =>
          SvalLog.error(`sidebar: did not switch: ${SvalLog.errorName(err)}`)
        );
      },
      onShowing: () => name.setAttribute("aria-expanded", "true"),
      onHidden: () => name.setAttribute("aria-expanded", "false"),
    });
    menu.openFrom(name);
  }

  /**
   * Keeps the sidebar on the panel's other side. The panel's container
   * carries its side from the window's first paint (`SvalWindow`).
   */
  #followPanel() {
    const panel = this.#win.document.getElementById("sval-panel-container");
    const place = () =>
      this.#box.setAttribute(
        PLACEMENT_ATTR,
        panel?.getAttribute(PLACEMENT_ATTR) === "right" ? "left" : "right"
      );
    place();
    if (panel) {
      new this.#win.MutationObserver(place).observe(panel, {
        attributeFilter: [PLACEMENT_ATTR],
      });
    }
  }

  #changed() {
    this.#win.dispatchEvent(new this.#win.CustomEvent(SIDEBAR_CHANGED));
  }
}

const windows = new Set();
let watchingWidth = false;

export const SvalSidebar = {
  /**
   * Gives `win` its sidebar, before its first layout: the box beside the
   * page in a window that can show one, and the object everything else
   * reaches it by in every browser window.
   *
   * @param {Window} win A browser window.
   */
  mount(win) {
    const sidebar = new WindowSidebar(win);
    win.SvalSidebar = sidebar;
    if (lazy.SvalPeek.isOpening(win)) {
      return;
    }
    sidebar.build();
    windows.add(sidebar);
    win.addEventListener("unload", () => windows.delete(sidebar), {
      once: true,
    });
    if (!watchingWidth) {
      watchingWidth = true;
      Services.prefs.addObserver(WIDTH_PREF, () => {
        for (const each of windows) {
          each.applyWidth();
        }
      });
    }
  },
};
