/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Markup in a browser window (markup spec §2 to §4): which tabs are in
 * the mode, entering and leaving it from every entry point, and the Markup
 * sidebar that shows while the selected tab is in it.
 *
 * The sidebar is the window's one sidebar (`SvalSidebar`), as History's is,
 * so it opens on the side opposite the Workspace panel and slides as
 * History does. Its page, `markup-sidebar.html`, lists the page's markup.
 * Closing the sidebar leaves the mode.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  MARKUP_SIDEBAR,
  SIDEBAR_CHANGED,
} from "moz-src:///browser/components/sval/SvalSidebar.sys.mjs";
import {
  ESCAPE_TOPIC,
  PAGE_MARKUP_TOPIC,
  SvalMarkupParent,
  expectSharedNotes,
  sharedNotesIn,
} from "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs";

const text = textFrom("sval/markup.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalHistorySidebar:
    "moz-src:///browser/components/sval/SvalHistorySidebar.sys.mjs",
  SvalElementPicker:
    "moz-src:///browser/components/sval/SvalElementPicker.sys.mjs",
  copyAndConfirm: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  MAX_FILE: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  MAX_NOTES: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  MAX_REPLIES: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  readFile: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  takesMarkup: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
});

export const ACTOR = "SvalMarkup";

/** The feature's name, as its button, menus and sidebar say it. */
export const MARKUP_NAME = "Markup";

/** The sidebar's id in `SvalSidebar.sidebars`. */
export const SIDEBAR_ID = MARKUP_SIDEBAR;

/** Notified with the browser as subject when its tab enters or leaves the mode. */
export const MODE_TOPIC = "sval-markup-mode";

/** Browsers to enter the mode on once their page has loaded. */
const entering = new WeakSet();
const TAB_ID = "sval-markup-tab";
/** Whether pages show their notes: the markup tab's eye and the sidebar's switch. */
export const SHOWN_PREF = "browser.sval.markup.shown";
/** Whether pages open every note's card: Open All, in the tab and the sidebar. */
export const OPEN_PREF = "browser.sval.markup.open";

/**
 * Windows whose Markup sidebar shows. The sidebar is the mode: while it
 * shows, the window's selected tab is in the mode, however the sidebar
 * came to show, a window restoring the one it last showed included
 * (`SIDEBAR_CHANGED`).
 */
const showing = new WeakSet();

/** window -> the tool its mode makes notes with: "text", "element" or "page". */
const tools = new WeakMap();

/** window -> the browser last told it is in the mode, to tell it when not. */
const told = new WeakMap();

const TOOLS = ["text", "element", "page"];

let registered = false;

export const SvalMarkupUI = {
  /**
   * Registers the actor every web page's top document carries, so a page
   * with markup shows them from its first paint. Called once, at
   * `browser-before-ui-startup`, before any page loads.
   */
  registerActor() {
    if (registered) {
      return;
    }
    registered = true;
    // A `.sval` file shows as text until its page opens in its place
    // (`openFile`), where it would otherwise be offered for download. The
    // type is the one the app bundle and the Linux packages declare, a
    // text type, which Gecko shows (`nsContentUtils::IsPlainTextType`).
    Services.catMan.addCategoryEntry(
      "ext-to-type-mapping",
      FILE_EXTENSION,
      "text/vnd.sval.markup+json",
      false,
      true
    );
    ChromeUtils.registerWindowActor(ACTOR, {
      parent: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs",
      },
      child: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalMarkupChild.sys.mjs",
        events: { DOMContentLoaded: {} },
      },
      allFrames: false,
      messageManagerGroups: ["browsers"],
      remoteTypes: ["web", "webIsolated", "webCOOP+COEP"],
    });
  },

  /**
   * Readies a window: the mode following the sidebar, and the sidebar
   * following the selected tab's mode.
   *
   * @param {Window} win
   */
  initWindow(win) {
    const doc = win.document;
    // The window may have restored the sidebar before this ran.
    const followSidebar = () => {
      const shows = win.SvalSidebar?.currentID === SIDEBAR_ID;
      if (shows && !showing.has(win)) {
        this.sidebarShown(win);
      } else if (!shows && showing.has(win)) {
        this.sidebarGone(win);
      }
    };
    win.addEventListener(SIDEBAR_CHANGED, followSidebar);
    followSidebar();
    const tab = buildTab(win);
    const draw = () => drawTab(win, tab);
    onLanguageChange(win, draw);
    const onSelect = () => {
      this.selected(win);
      lazy.SvalTabBrowser.of(win).selectedBrowser?.insertAdjacentElement(
        "afterend",
        tab
      );
      draw();
    };
    const onPage = browser => {
      if (browser === lazy.SvalTabBrowser.of(win).selectedBrowser) {
        draw();
      }
    };
    const onEscape = browser => this.exit(browser);
    Services.obs.addObserver(onEscape, ESCAPE_TOPIC);
    Services.obs.addObserver(onPage, PAGE_MARKUP_TOPIC);
    Services.obs.addObserver(onPage, MODE_TOPIC);
    Services.prefs.addObserver(SHOWN_PREF, draw);
    Services.prefs.addObserver(OPEN_PREF, draw);
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabSelect",
      onSelect
    );
    const files = {
      onLocationChange(browser, webProgress, request, location, flags) {
        if (!webProgress.isTopLevel) {
          return;
        }
        if (isMarkupFile(location.spec)) {
          openFile(browser, location.spec);
        } else if (
          flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT &&
          sharedNotesIn(location)
        ) {
          SvalMarkupParent.of(browser)?.linkChanged();
        }
      },
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener(files);
    // The link preview stands in the same corner while the pointer is over
    // it (`[mirror]`), and the tab drops out of sight while it does.
    const status = doc.getElementById("statuspanel");
    const watching = new win.MutationObserver(draw);
    if (status) {
      watching.observe(status, { attributeFilter: ["mirror", "inactive"] });
    }
    // The tab stands in the page's corner, which moves while the sidebar
    // slides (`SvalSlide`), so it drops out of sight until the slide ends.
    const sidebar = doc.getElementById("sval-sidebar");
    if (sidebar) {
      watching.observe(sidebar, { attributeFilter: ["sval-sliding"] });
    }
    // A see-through window cuts the tab's shape out of the page
    // (`sval-header.css`, status panel), as wide as the tab's label. The tab
    // moves to each selected page, so the width goes on their common
    // ancestor.
    const widths = new win.ResizeObserver(([entry]) => {
      lazy.SvalTabBrowser.of(win).tabpanels.style.setProperty(
        "--sval-markup-w",
        `${entry.borderBoxSize[0].inlineSize}px`
      );
    });
    widths.observe(tab.querySelector(`#${TAB_ID}-label`));
    // A page's cards wear the window's colours (`SvalMarkupParent.colors`),
    // which the window's root carries in its style and attributes and which
    // follow the system's appearance.
    const recolor = () => {
      for (const browser of lazy.SvalTabBrowser.of(win).browsers) {
        SvalMarkupParent.of(browser)?.windowLookChanged();
      }
    };
    const look = new win.MutationObserver(recolor);
    look.observe(doc.documentElement, { attributes: true });
    const scheme = win.matchMedia("(prefers-color-scheme: dark)");
    scheme.addEventListener("change", recolor);
    win.addEventListener(
      "unload",
      () => {
        Services.obs.removeObserver(onEscape, ESCAPE_TOPIC);
        Services.obs.removeObserver(onPage, PAGE_MARKUP_TOPIC);
        Services.obs.removeObserver(onPage, MODE_TOPIC);
        Services.prefs.removeObserver(SHOWN_PREF, draw);
        Services.prefs.removeObserver(OPEN_PREF, draw);
        lazy.SvalTabBrowser.of(win).removeTabsProgressListener(files);
        watching.disconnect();
        widths.disconnect();
        look.disconnect();
        scheme.removeEventListener("change", recolor);
      },
      { once: true }
    );
    onSelect();
  },

  /**
   * Opens `url` in a new tab in `win`'s Workspace, as History's Open in This
   * Workspace does, and enters the mode on it once its page has loaded.
   *
   * @param {Window} win
   * @param {string} url
   * @returns {Promise<void>}
   */
  async openAndEnter(win, url) {
    const opened = await lazy.SvalHistorySidebar.openHere(win, url);
    const browser = lazy.SvalTabBrowser.of(win).selectedBrowser;
    if (opened && browser) {
      entering.add(browser);
    }
  },

  /**
   * Whether `browser`'s page takes markup: a web page outside a private
   * window, whose address may leave the device.
   *
   * @param {Element} browser
   * @returns {boolean}
   */
  offered(browser) {
    if (!browser || browser.browsingContext?.usePrivateBrowsing) {
      return false;
    }
    return lazy.takesMarkup(browser.currentURI?.spec ?? "");
  },

  /**
   * @param {Element} browser
   * @returns {boolean} whether `browser`'s tab is in the mode: it is the
   *   selected tab of a window whose Markup sidebar shows, and its page
   *   takes notes.
   */
  isOn(browser) {
    const win = browser?.documentGlobal;
    return (
      !!win &&
      showing.has(win) &&
      lazy.SvalTabBrowser.of(win).selectedBrowser === browser &&
      this.offered(browser)
    );
  },

  /**
   * @param {Element} browser
   * @returns {?string} the tool `browser`'s tab has in the mode.
   */
  toolOf(browser) {
    return this.isOn(browser)
      ? (tools.get(browser.documentGlobal) ?? "text")
      : null;
  },

  /**
   * Picks the tool the mode makes notes with in `browser`'s window.
   *
   * @param {Element} browser
   * @param {string} tool
   */
  setTool(browser, tool) {
    const win = browser?.documentGlobal;
    if (!win || !TOOLS.includes(tool)) {
      return;
    }
    tools.set(win, tool);
    if (this.isOn(browser)) {
      tellPage(browser);
      Services.obs.notifyObservers(browser, MODE_TOPIC);
    }
  },

  /**
   * Enters the mode on `browser`'s tab: selects it, and shows the Markup
   * sidebar, which is the mode.
   *
   * @param {Element} browser
   */
  enter(browser) {
    const win = browser?.documentGlobal;
    if (!win || !this.offered(browser) || this.isOn(browser)) {
      return;
    }
    const tab = lazy.SvalTabBrowser.of(win).getTabForBrowser(browser);
    if (tab && lazy.SvalTabBrowser.of(win).selectedTab !== tab) {
      lazy.SvalTabBrowser.of(win).selectedTab = tab;
    }
    lazy.SvalElementPicker.stop(browser);
    tools.set(win, "text");
    win.SvalSidebar?.show(SIDEBAR_ID).catch(err =>
      SvalLog.warn(
        `markup: the sidebar did not show: ${SvalLog.errorName(err)}`
      )
    );
  },

  /**
   * Leaves the mode on `browser`'s tab: hides the Markup sidebar.
   *
   * @param {Element} browser
   */
  exit(browser) {
    if (!this.isOn(browser)) {
      return;
    }
    browser.documentGlobal.SvalSidebar?.hide();
  },

  /**
   * Enters the mode on the selected tab, or leaves it.
   *
   * @param {Window} win
   */
  toggle(win) {
    const browser = lazy.SvalTabBrowser.of(win).selectedBrowser;
    if (this.isOn(browser)) {
      this.exit(browser);
    } else {
      this.enter(browser);
    }
  },

  /**
   * The Markup sidebar shows, so the selected tab is in the mode.
   *
   * @param {Window} win
   */
  sidebarShown(win) {
    showing.add(win);
    this.selected(win);
  },

  /**
   * The Markup sidebar is going: the person closed it, or another sidebar
   * took its place.
   *
   * @param {Window} win
   */
  sidebarGone(win) {
    showing.delete(win);
    // The next time the sidebar shows, the mode starts with Text.
    tools.delete(win);
    this.selected(win);
  },

  /**
   * Tells the window's pages which one is in the mode now: the selected
   * tab while the sidebar shows, and none otherwise. A selected page that
   * takes no notes has no mode, so the sidebar goes.
   *
   * @param {Window} win
   */
  selected(win) {
    const browser = lazy.SvalTabBrowser.of(win).selectedBrowser;
    if (showing.has(win) && browser && !this.offered(browser)) {
      win.SvalSidebar?.hide();
      return;
    }
    const now = this.isOn(browser) ? browser : null;
    const before = told.get(win) ?? null;
    told.set(win, now);
    for (const b of new Set([before, now])) {
      if (b) {
        tellPage(b);
        Services.obs.notifyObservers(b, MODE_TOPIC);
      }
    }
  },

  /**
   * Shares the page's notes (markup spec §7.1): copies a link with them in
   * it and confirms the copy at `anchor`, or, for notes too many for a
   * link, saves them in a `.sval` file where the user chooses. For notes
   * too many for either, it says so at `anchor` and writes nothing.
   *
   * @param {Element} browser
   * @param {Element} [anchor] The Share button.
   * @returns {Promise<void>}
   */
  async share(browser, anchor) {
    const win = browser?.documentGlobal;
    const shared = await SvalMarkupParent.of(browser)?.share();
    if (!win || !shared) {
      return;
    }
    if (shared.tooMany) {
      sayTooMany(win, anchor);
      return;
    }
    if (shared.url) {
      lazy.copyAndConfirm(win, shared.url, "markup-share-link-done", anchor);
      return;
    }
    await saveAs(browser, shared.file);
  },

  /**
   * Saves the page's notes in a `.sval` file where the user chooses (markup
   * spec §7.1), however few they are. For notes too many for a file, it
   * says so at `anchor` and writes nothing.
   *
   * @param {Element} browser
   * @param {Element} [anchor] The Save button.
   * @returns {Promise<void>}
   */
  async saveFile(browser, anchor) {
    const win = browser?.documentGlobal;
    const saved = await SvalMarkupParent.of(browser)?.file();
    if (!win || !saved) {
      return;
    }
    if (saved.tooMany) {
      sayTooMany(win, anchor);
      return;
    }
    await saveAs(browser, saved.file);
  },

  /**
   * Tells a page that has just loaded whether its tab is in the mode, and
   * closes the sidebar where the new page takes no notes.
   *
   * @param {Element} browser
   * @param {boolean} [shared] Whether the page's link carries notes.
   */
  pageLoaded(browser, shared = false) {
    const win = browser?.documentGlobal;
    const selected =
      !!win && lazy.SvalTabBrowser.of(win).selectedBrowser === browser;
    // A page opened from a link with notes in it shows them in the mode
    // (markup spec §7.2), once its tab is the one in front: entering never
    // selects a tab the user opened behind.
    if (entering.has(browser) || (shared && selected)) {
      entering.delete(browser);
      this.enter(browser);
      return;
    }
    if (selected) {
      this.selected(win);
    }
  },
};

/**
 * The markup tab (markup spec §4): how many markup the page has, a
 * pill that enters the mode, and an eye that shows or hides notes on
 * every page.
 *
 * @param {Window} win
 */
function buildTab(win) {
  const doc = win.document;
  const count = htmlElement(doc, "button", {
    attrs: { class: "count", type: "button" },
  });
  const open = htmlElement(doc, "button", {
    attrs: { class: "open-all", type: "button" },
  });
  const shown = htmlElement(doc, "button", {
    attrs: { class: "shown", type: "button" },
  });
  const share = htmlElement(doc, "button", {
    attrs: { class: "share", type: "button" },
  });
  share.addEventListener("click", () =>
    SvalMarkupUI.share(lazy.SvalTabBrowser.of(win).selectedBrowser, share)
  );
  open.addEventListener("click", () =>
    Services.prefs.setBoolPref(
      OPEN_PREF,
      !Services.prefs.getBoolPref(OPEN_PREF, false)
    )
  );
  count.addEventListener("click", () => SvalMarkupUI.toggle(win));
  shown.addEventListener("click", () =>
    Services.prefs.setBoolPref(
      SHOWN_PREF,
      !Services.prefs.getBoolPref(SHOWN_PREF, true)
    )
  );
  return htmlElement(
    doc,
    "div",
    { attrs: { id: TAB_ID, mirror: "", inactive: "", hidden: "" } },
    htmlElement(
      doc,
      "div",
      { attrs: { id: `${TAB_ID}-label` } },
      count,
      open,
      shown,
      share
    )
  );
}

function drawTab(win, tab) {
  const browser = lazy.SvalTabBrowser.of(win).selectedBrowser;
  const n = SvalMarkupParent.of(browser)?.markup.length ?? 0;
  tab.hidden = n === 0;
  const count = tab.querySelector(".count");
  count.textContent = text("markup-tab-count", { count: n });
  count.dataset.count = String(n);
  count.setAttribute("aria-pressed", String(SvalMarkupUI.isOn(browser)));
  const shown = Services.prefs.getBoolPref(SHOWN_PREF, true);
  const opened = Services.prefs.getBoolPref(OPEN_PREF, false);
  const open = tab.querySelector(".open-all");
  const openLabel = text(
    opened ? "markup-tab-close-all" : "markup-tab-open-all"
  );
  open.setAttribute("aria-pressed", String(opened));
  open.setAttribute("aria-label", openLabel);
  open.setAttribute("title", openLabel);
  // Open notes show only while notes show.
  open.disabled = !shown;
  // Share sends the page's own notes, which a private window has none of.
  const share = tab.querySelector(".share");
  share.disabled = !SvalMarkupParent.of(browser)?.markup.some(
    note => !note.fromLink
  );
  share.setAttribute("aria-label", text("markup-tab-share"));
  share.setAttribute("title", text("markup-tab-share"));
  const eye = tab.querySelector(".shown");
  const label = text(shown ? "markup-tab-hide" : "markup-tab-show");
  eye.setAttribute("aria-pressed", String(shown));
  eye.setAttribute("aria-label", label);
  eye.setAttribute("title", label);
  const status = win.document.getElementById("statuspanel");
  const covered =
    status?.hasAttribute("mirror") && !status.hasAttribute("inactive");
  const sliding = win.document
    .getElementById("sval-sidebar")
    ?.hasAttribute("sval-sliding");
  tab.toggleAttribute("inactive", n === 0 || !!covered || !!sliding);
}

/** The extension of a file of Markup Notes (markup spec §7.1). */
const FILE_EXTENSION = "sval";

/**
 * @param {string} url
 * @returns {boolean} Whether `url` is a `.sval` file on this computer.
 */
function isMarkupFile(url) {
  const parsed = URL.parse(url);
  return (
    parsed?.protocol === "file:" &&
    parsed.pathname.toLowerCase().endsWith(`.${FILE_EXTENSION}`)
  );
}

/**
 * Opens a `.sval` file as a link with its notes opens (markup spec §7.1):
 * its page, in the file's place, with the file's notes shown in the mode
 * until the user keeps them. A file that fails a check opens nothing.
 *
 * @param {Element} browser The tab showing the file.
 * @param {string} url The file's address.
 */
async function openFile(browser, url) {
  let read;
  try {
    const path = Services.io.newURI(url).QueryInterface(Ci.nsIFileURL)
      .file.path;
    if ((await IOUtils.stat(path)).size > lazy.MAX_FILE) {
      return;
    }
    read = lazy.readFile(await IOUtils.readUTF8(path));
  } catch (err) {
    SvalLog.warn(`markup: a Markup file refused: ${SvalLog.errorName(err)}`);
    return;
  }
  if (!lazy.takesMarkup(read.page)) {
    return;
  }
  expectSharedNotes(browser, read.page, read.packed);
  browser.fixupAndLoadURIString(read.page, {
    triggeringPrincipal: Services.scriptSecurityManager.getSystemPrincipal(),
  });
}

/**
 * Says that the page has too many notes to share, in the hint that
 * confirms Share's copy (`copyAndConfirm`), with the most Sval shares.
 *
 * @param {Window} win A browser window.
 * @param {Element} [anchor] The button pressed.
 */
function sayTooMany(win, anchor) {
  win.MozXULElement.insertFTLIfNeeded("sval/launcher.ftl");
  win.ConfirmationHint.show(
    anchor?.checkVisibility() ? anchor : null,
    "markup-share-too-many",
    {
      descriptionId: "markup-share-too-many-limits",
      showDescription: true,
      l10nArgs: { notes: lazy.MAX_NOTES, replies: lazy.MAX_REPLIES },
    }
  );
}

/**
 * Asks where to save a `.sval` file, named for the page, and writes it.
 *
 * @param {Element} browser The tab whose notes the file holds.
 * @param {string} file The file's contents.
 * @returns {Promise<void>}
 */
async function saveAs(browser, file) {
  const picker = Cc["@mozilla.org/filepicker;1"].createInstance(
    Ci.nsIFilePicker
  );
  picker.init(
    browser.documentGlobal.browsingContext,
    text("markup-save-file-title"),
    Ci.nsIFilePicker.modeSave
  );
  picker.appendFilter(text("markup-save-file-kind"), `*.${FILE_EXTENSION}`);
  picker.defaultString = `${fileNameOf(browser.contentTitle)}.${FILE_EXTENSION}`;
  const result = await new Promise(resolve => picker.open(resolve));
  if (
    result === Ci.nsIFilePicker.returnOK ||
    result === Ci.nsIFilePicker.returnReplace
  ) {
    await IOUtils.writeUTF8(picker.file.path, file);
  }
}

/**
 * @param {string} title A page's title.
 * @returns {string} The name of a file of the page's notes: the title, at
 *   most 100 characters of it and without the characters a file system
 *   refuses, in `markup-file-name`; `markup-file-name-untitled` for no
 *   title.
 */
function fileNameOf(title) {
  const name = String(title ?? "")
    // eslint-disable-next-line no-control-regex
    .replace(/[\\/:*?"<>|\u0000-\u001f]+/g, " ")
    .trim()
    .slice(0, 100);
  return name
    ? text("markup-file-name", { title: name })
    : text("markup-file-name-untitled");
}

function tellPage(browser) {
  SvalMarkupParent.of(browser)?.sendAsyncMessage("Markup:Mode", {
    on: SvalMarkupUI.isOn(browser),
    tool: SvalMarkupUI.toolOf(browser),
  });
}
