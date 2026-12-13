/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_history_helpers.js */

/**
 * The page menu offers the items for what a right-click lands on: a page,
 * a link, an image, a video, selected text, a text field, a password field,
 * a frame, a PDF and a page's source. Each item it offers runs its action,
 * the items Sval leaves out are in no menu, each item names its key, and the
 * menu stays inside a small window.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_history_helpers.js",
  this
);

const { PAGE_MENU_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPageMenu.sys.mjs"
);

const MENU_PAGE = ROOT + "sval_page_menu.html";
const LINK_TARGET = "https://example.org/page-menu-target";
const PDF =
  "https://example.com/browser/toolkit/components/pdfjs/test/file_pdfjs_test.pdf";

/** The items Sval leaves out of the page menu, by Firefox's ids. */
const LEFT_OUT = [
  "context-bookmarkpage",
  "context-bookmarklink",
  "context-sendlinktodevice",
  "context-sendpagetodevice",
  "context-visual-search",
  "context-openlinkincontainertab",
  "context-openlinkinusercontext-menu",
  "context-searchselect-private",
  "context-viewimageinfo",
  "context-bookmarkframe",
  "context-sendimage",
  "context-sendvideo",
  "context-sendaudio",
  "frame",
  "context-showonlythisframe",
  "context-openframeintab",
  "context-openframe",
  "context-reloadframe",
  "context-saveframe",
  "context-printframe",
  "context-viewframesource",
  "context-viewframeinfo",
  "context-viewpartialsource-selection",
  "context-viewimagedesc",
  "context-video-saveimage",
  "spell-add-dictionaries-main",
];

add_setup(function () {
  failOnConsoleErrors();
});

/**
 * @param {Window} [win]
 * @returns {Element} the window's page menu.
 */
function pageMenu(win = window) {
  return win.document.getElementById(PAGE_MENU_ID);
}

/**
 * Opens the page menu with a right-click on `selector` in `target`.
 *
 * @param {Element|BrowsingContext} target A browser, or a frame's context.
 * @param {string} selector
 * @param {Window} [win]
 * @returns {Promise<Element>} the open menu.
 */
async function menuOn(target, selector, win = window) {
  const menu = pageMenu(win);
  const shown = BrowserTestUtils.waitForPopupEvent(menu, "shown");
  await BrowserTestUtils.synthesizeMouseAtCenter(
    selector,
    { type: "contextmenu", button: 2 },
    target
  );
  await within(shown, 10_000, `the page menu on ${selector} showing`);
  // A task that fails with the menu open leaves the next one a closed menu.
  atTaskEnd(() => {
    if (menu.state != "closed") {
      menu.hidePopup();
    }
  });
  return menu;
}

/** @param {Element} menu The open page menu. */
async function menuClosed(menu) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 10_000, "the page menu hiding");
}

/**
 * @param {Element} menu
 * @param {string} id
 * @returns {boolean} whether the item `id` shows in `menu`.
 */
function shows(menu, id) {
  const item = menu.ownerDocument.getElementById(id);
  return !!item && menu.contains(item) && item.checkVisibility();
}

/**
 * Checks which items show.
 *
 * @param {Element} menu The open page menu.
 * @param {string[]} shown Items that show.
 * @param {string[]} hidden Items that do not.
 * @param {string} where Where the menu opened, for the messages.
 */
function checkItems(menu, shown, hidden, where) {
  Assert.deepEqual(
    shown.filter(id => !shows(menu, id)),
    [],
    `on ${where}, every item that should show does`
  );
  Assert.deepEqual(
    hidden.filter(id => shows(menu, id)),
    [],
    `on ${where}, no item shows that should not`
  );
}

/**
 * Chooses `id` in the open page menu.
 *
 * @param {Element} menu
 * @param {string} id
 */
async function choose(menu, id) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.activateItem(menu.ownerDocument.getElementById(id));
  await within(hidden, 10_000, `the page menu closing after ${id}`);
}

/**
 * Selects the text of `selector` in the page in `browser`.
 *
 * @param {Element} browser
 * @param {string} selector
 */
function selectText(browser, selector) {
  return SpecialPowers.spawn(browser, [selector], sel => {
    const element = content.document.querySelector(sel);
    content.getSelection().selectAllChildren(element);
  });
}

add_task(async function the_items_sval_leaves_out_are_in_no_menu() {
  const tab = await openPage(MENU_PAGE);
  const menu = await menuOn(tab.linkedBrowser, "#text");
  Assert.deepEqual(
    LEFT_OUT.filter(id => document.getElementById(id)),
    [],
    "the window holds none of the items Sval leaves out"
  );
  await menuClosed(menu);
});

add_task(async function a_page_offers_its_own_items() {
  const tab = await openPage(MENU_PAGE);
  const menu = await menuOn(tab.linkedBrowser, "#text");
  checkItems(
    menu,
    [
      AppConstants.platform == "macosx" ? "context-back" : "context-navigation",
      "context-savepage",
      "context-selectall",
      "context-take-screenshot",
      "context-viewsource",
      "context-inspect",
    ],
    [
      "context-openlinkintab",
      "context-copy",
      "context-undo",
      "context-viewimage",
      "context-media-play",
      "context-copy-link-to-highlight",
    ],
    "a page"
  );
  await menuClosed(menu);
});

add_task(async function each_item_names_its_key() {
  const tab = await openPage(MENU_PAGE);
  let menu = await menuOn(tab.linkedBrowser, "#text");
  for (const [id, key] of [
    ["context-savepage", "key_savePage"],
    ["context-viewsource", "key_viewSource"],
    ["context-selectall", "key_selectAll"],
    ["context-take-screenshot", "key_screenshot"],
  ]) {
    Assert.equal(
      document.getElementById(id).getAttribute("key"),
      key,
      `${id} names ${key}`
    );
  }
  Assert.deepEqual(
    [...menu.querySelectorAll("[key]")]
      .filter(item => !document.getElementById(item.getAttribute("key")))
      .map(item => item.id),
    [],
    "every key an item names is in the window"
  );
  await menuClosed(menu);

  menu = await menuOn(tab.linkedBrowser, "#field");
  for (const [id, key] of [
    ["context-undo", "key_undo"],
    ["context-cut", "key_cut"],
    ["context-copy", "key_copy"],
    ["context-paste", "key_paste"],
    ["context-delete", "key_delete"],
  ]) {
    Assert.equal(
      document.getElementById(id).getAttribute("key"),
      key,
      `${id} names ${key}`
    );
  }
  await menuClosed(menu);
});

add_task(async function items_keep_their_access_keys_each_time() {
  const tab = await openPage(MENU_PAGE);
  for (const time of ["first", "second"]) {
    const menu = await menuOn(tab.linkedBrowser, "#text");
    for (const id of ["context-savepage", "context-selectall"]) {
      const item = document.getElementById(id);
      await translated(item);
      Assert.ok(
        item.getAttribute("accesskey"),
        `${id} has its access key the ${time} time`
      );
    }
    await menuClosed(menu);
  }
});

add_task(async function a_link_offers_the_ways_to_open_it() {
  const tab = await openPage(MENU_PAGE);
  let menu = await menuOn(tab.linkedBrowser, "#link");
  checkItems(
    menu,
    [
      "context-openlinkintab",
      "context-openlinkinsplitview",
      "sval-context-quick-peek-link",
      "sval-context-peek-link",
      "sval-context-open-link-workspace",
      "sval-context-open-link-isolated",
      "context-openlinkprivate",
      "sval-context-favorite-link",
      "context-savelink",
      "context-copylink",
      "context-stripOnShareLink",
    ],
    [
      "context-openlinkincurrent",
      "context-copyemail",
      "context-copyphone",
      "context-savepage",
      "context-viewsource",
    ],
    "a link"
  );
  const opened = BrowserTestUtils.waitForNewTab(gBrowser, LINK_TARGET);
  await choose(menu, "context-openlinkintab");
  const linkTab = await within(opened, 10_000, "the link opening in a tab");
  Assert.equal(
    linkTab.linkedBrowser.currentURI.spec,
    LINK_TARGET,
    "Open Link in New Tab opens the link"
  );

  menu = await menuOn(tab.linkedBrowser, "#mail");
  checkItems(
    menu,
    ["context-copyemail"],
    ["context-copylink", "context-copyphone"],
    "an email link"
  );
  await menuClosed(menu);

  menu = await menuOn(tab.linkedBrowser, "#phone");
  checkItems(
    menu,
    ["context-copyphone"],
    ["context-copylink", "context-copyemail"],
    "a phone link"
  );
  await menuClosed(menu);
});

add_task(async function selected_text_offers_copy_and_search() {
  const tab = await openPage(MENU_PAGE);
  await selectText(tab.linkedBrowser, "#text");
  const menu = await menuOn(tab.linkedBrowser, "#text");
  checkItems(
    menu,
    [
      "context-copy",
      "context-searchselect",
      "context-print-selection",
      "context-copy-link-to-highlight",
    ],
    [
      "context-savepage",
      "context-viewsource",
      AppConstants.platform == "macosx" ? "context-back" : "context-navigation",
    ],
    "selected text"
  );
  const highlight = document.getElementById("context-copy-link-to-highlight");
  await TestUtils.waitForCondition(
    () => !highlight.hasAttribute("disabled"),
    "Copy Link to Highlight enabled once its link is built"
  );
  await menuClosed(menu);
});

add_task(async function an_image_offers_its_own_items() {
  const tab = await openPage(MENU_PAGE);
  let menu = await menuOn(tab.linkedBrowser, "#image");
  checkItems(
    menu,
    [
      "context-viewimage",
      "context-saveimage",
      "context-copyimage-contents",
      "context-copyimage",
    ],
    ["context-reloadimage", "context-savepage", "context-openlinkintab"],
    "an image"
  );
  const shell = window.getShellService?.();
  Assert.equal(
    shows(menu, "context-setDesktopBackground"),
    !!shell?.canSetDesktopBackground,
    "Set Image as Desktop Background shows where the system offers it"
  );
  await menuClosed(menu);

  menu = await menuOn(tab.linkedBrowser, "#broken");
  Assert.ok(
    shows(menu, "context-reloadimage"),
    "a picture that did not load offers Reload Image"
  );
  await menuClosed(menu);
});

add_task(async function a_video_offers_its_controls() {
  const tab = await openPage(MENU_PAGE);
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const video = content.document.getElementById("video");
    await ContentTaskUtils.waitForCondition(
      () => video.readyState > 0,
      "the video has data"
    );
  });
  const menu = await menuOn(tab.linkedBrowser, "#video");
  checkItems(
    menu,
    [
      "context-media-unmute",
      "context-media-loop",
      "context-media-showcontrols",
      "context-video-fullscreen",
      "context-video-pictureinpicture",
      "context-copyvideourl",
      "context-savevideo",
    ],
    ["context-media-mute", "context-savepage", "context-viewimage"],
    "a video"
  );
  Assert.notStrictEqual(
    shows(menu, "context-media-play"),
    shows(menu, "context-media-pause"),
    "the video offers one of Play and Pause"
  );
  Assert.equal(
    document
      .getElementById("context-video-pictureinpicture")
      .getAttribute("key"),
    "key_togglePictureInPicture",
    "Watch in Picture-in-Picture names its key"
  );
  await menuClosed(menu);
});

add_task(async function a_field_offers_editing() {
  const tab = await openPage(MENU_PAGE);
  let menu = await menuOn(tab.linkedBrowser, "#field");
  checkItems(
    menu,
    [
      "context-undo",
      "context-redo",
      "context-cut",
      "context-copy",
      "context-paste",
      "context-delete",
      "context-selectall",
    ],
    [
      "context-savepage",
      "context-take-screenshot",
      "context-reveal-password",
      "context-viewsource",
    ],
    "a text field"
  );
  await menuClosed(menu);

  menu = await menuOn(tab.linkedBrowser, "#password");
  checkItems(
    menu,
    ["context-reveal-password", "context-paste"],
    ["context-take-screenshot", "context-savepage"],
    "a password field"
  );
  Assert.ok(
    !document.getElementById("context-reveal-password").hasAttribute("checked"),
    "Reveal Password starts unchecked"
  );
  await choose(menu, "context-reveal-password");
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const field = content.document.getElementById("password");
    await ContentTaskUtils.waitForCondition(
      () => field.revealPassword,
      "the password shows"
    );
  });
});

add_task(async function a_frame_has_no_frame_menu() {
  const tab = await openPage(MENU_PAGE);
  const frame = await SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () => content.document.getElementById("frame").browsingContext
  );
  const menu = await menuOn(frame, "#inner");
  checkItems(
    menu,
    ["context-savepage", "context-selectall", "context-viewsource"],
    [],
    "a frame"
  );
  Assert.ok(!document.getElementById("frame"), "there is no This Frame menu");
  await menuClosed(menu);
});

add_task(async function a_page_source_offers_its_settings() {
  const tab = await openPage("view-source:" + MENU_PAGE);
  const menu = await menuOn(tab.linkedBrowser, "body");
  checkItems(
    menu,
    [
      "context-viewsource-goToLine",
      "context-viewsource-wrapLongLines",
      "context-viewsource-highlightSyntax",
    ],
    [],
    "a page's source"
  );
  const wrap = document.getElementById("context-viewsource-wrapLongLines");
  Assert.ok(!wrap.hasAttribute("checked"), "Wrap Long Lines starts off");
  // Choosing it changes the pref, which the file's end then puts back.
  await SpecialPowers.pushPrefEnv({
    set: [["view_source.wrap_long_lines", false]],
  });
  await choose(menu, "context-viewsource-wrapLongLines");
  Assert.ok(
    Services.prefs.getBoolPref("view_source.wrap_long_lines"),
    "choosing Wrap Long Lines turns it on"
  );
});

add_task(async function a_pdf_offers_the_page_items() {
  const tab = await openPage(PDF);
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    await ContentTaskUtils.waitForCondition(
      () => content.document.querySelector(".textLayer span"),
      "the PDF's text drawn"
    );
  });
  const menu = await menuOn(tab.linkedBrowser, ".textLayer span");
  checkItems(
    menu,
    ["context-savepage", "context-selectall"],
    [
      "context-pdfjs-undo",
      "context-pdfjs-copy-page",
      "context-pdfjs-highlight-selection",
      "context-viewimage",
    ],
    "a PDF"
  );
  await menuClosed(menu);
});

/**
 * @param {Element} el
 * @param {string} name A custom property.
 * @returns {string} its computed value on `el`, trimmed.
 */
function token(el, name) {
  return getComputedStyle(el).getPropertyValue(name).trim();
}

add_task(async function the_menu_wears_svals_menu_look() {
  const tab = await openPage(MENU_PAGE);
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    const audio = content.document.getElementById("audio");
    await ContentTaskUtils.waitForCondition(
      () => Number.isFinite(audio.duration),
      "the audio has its length"
    );
  });
  const menu = await menuOn(tab.linkedBrowser, "#audio");
  Assert.equal(menu.getAttribute("sval-menu"), "", "a Sval menu");
  const content = menu.shadowRoot.querySelector('[part~="content"]');
  Assert.equal(
    getComputedStyle(content).borderTopLeftRadius,
    token(menu, "--sval-menu-radius"),
    "the menu takes Sval's corner"
  );

  // Firefox's `menu.css` sizes and colours items, separators and arrows by
  // these properties; none of them reaches the page menu.
  const item = document.getElementById("context-media-loop");
  item.style.setProperty("--menuitem-padding", "31px");
  item.style.setProperty("--menuitem-border-radius", "13px");
  Assert.notEqual(
    getComputedStyle(item).paddingTop,
    "31px",
    "Firefox's item padding does not reach an item"
  );
  Assert.equal(
    getComputedStyle(item).borderTopLeftRadius,
    token(menu, "--sval-menu-item-radius"),
    "an item takes Sval's corner"
  );
  item.style.removeProperty("--menuitem-padding");
  item.style.removeProperty("--menuitem-border-radius");

  const line = [...menu.children].find(
    child => child.localName === "menuseparator" && child.checkVisibility()
  );
  line.style.setProperty("--panel-separator-color", "rgb(255, 0, 0)");
  Assert.notEqual(
    getComputedStyle(line, "::before").borderTopColor,
    "rgb(255, 0, 0)",
    "Firefox's separator colour does not reach a line"
  );
  line.style.removeProperty("--panel-separator-color");

  const speed = document.getElementById("context-media-playbackrate");
  Assert.ok(speed.checkVisibility(), "the audio offers its speeds");
  speed.style.setProperty("--menu-arrow-size", "37px");
  Assert.notEqual(
    getComputedStyle(speed, "::after").width,
    "37px",
    "Firefox's arrow size does not reach it"
  );
  speed.style.removeProperty("--menu-arrow-size");

  const list = speed.menupopup;
  const shown = BrowserTestUtils.waitForPopupEvent(list, "shown");
  speed.openMenu(true);
  await within(shown, 10_000, "the Speed list showing");
  Assert.equal(list.getAttribute("sval-menu"), "", "the submenu is Sval's");
  Assert.equal(
    getComputedStyle(list.shadowRoot.querySelector('[part~="content"]'))
      .borderTopLeftRadius,
    token(list, "--sval-menu-radius"),
    "and takes Sval's corner"
  );
  await menuClosed(menu);
});

add_task(async function back_and_forward_are_circles() {
  if (AppConstants.platform == "macosx") {
    // macOS shows them as text items.
    return;
  }
  const tab = await openPage(MENU_PAGE);
  const menu = await menuOn(tab.linkedBrowser, "#text");
  const icon = document
    .getElementById("context-back")
    .querySelector(".menu-icon");
  Assert.ok(icon.checkVisibility(), "Back shows its icon");
  Assert.equal(
    getComputedStyle(icon).borderTopLeftRadius,
    "50%",
    "Back is a circle"
  );
  await menuClosed(menu);
});

add_task(async function the_menu_stays_inside_a_small_window() {
  const win = await smallHistoryWindow(500, 300);
  const tab = await openPage(MENU_PAGE, win);
  const menu = await menuOn(tab.linkedBrowser, "#text", win);
  await checkInsideWindow(menu, win, "the page menu");
  await menuClosed(menu);
});
