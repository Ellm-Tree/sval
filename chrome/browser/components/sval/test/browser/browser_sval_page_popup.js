/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A page's popup, such as a sign-in a page opens with `window.open` and
 * window features, shows one row: the window buttons, then the page's
 * address as text with its host in bold, a shield that opens the
 * protection panel for the page, and the extensions button. The address can't be edited or focused,
 * Open Location does nothing, and the page keeps its opener.
 */

const { SvalProtectionButton } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);
const { POPUP_ADDRESS_ID, POPUP_LOAD_LINE_ID } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPagePopup.sys.mjs"
);

const SIGN_IN = `${PAGE2}?sign-in`;

add_setup(async function () {
  await within(SvalPanel.started, 40_000, "the panel's startup");
});

/**
 * Opens a tab whose page opens SIGN_IN in a popup of `width` by `height`.
 *
 * @param {number} width
 * @param {number} height
 * @returns {Promise<Window>} the popup, once its page has loaded and its
 *   address shows.
 */
async function openSignIn(width, height) {
  const tab = await openPage(PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const opened = BrowserTestUtils.waitForNewWindow({ url: SIGN_IN });
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [SIGN_IN, `popup,width=${width},height=${height}`],
    (url, features) => {
      content.window.open(url, "", features);
    }
  );
  const popup = await within(opened, 10_000, "the page's popup");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(popup), 10_000, "the popup closing")
  );
  await pageReady(popup.gBrowser.selectedBrowser, SIGN_IN);
  const address = popup.document.getElementById(POPUP_ADDRESS_ID);
  await TestUtils.waitForCondition(
    () =>
      address.checkVisibility() &&
      address.querySelector(".sval-page-shield").checkVisibility(),
    "the popup's address and shield show"
  );
  return popup;
}

/**
 * @param {Window} popup
 * @returns {Element[]} the controls a person could reach in the popup's row,
 *   leaving out the window's own buttons.
 */
function rowControls(popup) {
  return [
    ...popup.document
      .getElementById("nav-bar")
      .querySelectorAll("toolbarbutton, button, input, [role=button]"),
  ].filter(
    control =>
      control.checkVisibility() &&
      !control.closest(".titlebar-buttonbox-container")
  );
}

add_task(async function a_page_popup_shows_its_address_and_two_controls() {
  const popup = await openSignIn(480, 520);
  const doc = popup.document;
  const address = doc.getElementById(POPUP_ADDRESS_ID);
  Assert.ok(
    doc.getElementById("nav-bar").contains(address),
    "the address is in the window's one row"
  );
  Assert.equal(
    address.querySelector(".sval-page-host").textContent,
    "example.com",
    "the host shows"
  );
  Assert.equal(
    address.querySelector(".sval-page-rest").textContent,
    new URL(SIGN_IN).pathname + new URL(SIGN_IN).search,
    "and the rest of the address after it"
  );
  const row = doc.getElementById("nav-bar").getBoundingClientRect();
  const line = doc.getElementById(POPUP_LOAD_LINE_ID).getBoundingClientRect();
  sameLength(
    line.bottom,
    row.bottom,
    "the loading line runs along the row's foot"
  );
  Assert.greater(line.width, row.width / 2, "across the row");
  const page = popup.gBrowser.selectedBrowser.getBoundingClientRect();
  sameLength(
    page.left,
    popup.innerWidth - page.right,
    "the page stands as far from the window's left edge as from its right"
  );
  Assert.ok(
    popup.gBrowser.selectedBrowser.parentNode.contains(
      doc.getElementById("statuspanel")
    ),
    "the status line stands in the page's frame, with no tab ever switched"
  );
  Assert.ok(
    !doc.getElementById("urlbar").checkVisibility(),
    "the address field is hidden"
  );
  Assert.deepEqual(
    rowControls(popup),
    [
      address.querySelector(".sval-page-shield"),
      doc.getElementById("unified-extensions-button"),
    ],
    "the row's controls are the shield and the extensions button"
  );
  Assert.ok(
    !doc
      .getElementById("sval-toolbar-host")
      ?.checkVisibility({ visibilityProperty: true }),
    "and no toolbar shows"
  );
  Assert.ok(
    await SpecialPowers.spawn(
      popup.gBrowser.selectedBrowser,
      [],
      () => !!content.opener
    ),
    "the page keeps its opener"
  );
});

add_task(async function a_page_popups_address_cannot_be_edited() {
  const popup = await openSignIn(480, 520);
  const doc = popup.document;
  const address = doc.getElementById(POPUP_ADDRESS_ID);
  Assert.equal(
    address.querySelector("input, [contenteditable]"),
    null,
    "the address has no field"
  );
  Assert.equal(
    popup.getComputedStyle(address).userSelect,
    "none",
    "and its text can't be selected"
  );
  await SimpleTest.promiseFocus(popup);
  popup.gBrowser.selectedBrowser.focus();
  await clickOn(address.querySelector(".sval-page-host"), ".sval-page-host");
  Assert.ok(!popup.gURLBar.focused, "a click on it focuses no field");

  Assert.ok(
    doc.getElementById("Browser:OpenLocation").hasAttribute("disabled"),
    "Open Location is off"
  );
  let commands = 0;
  doc
    .getElementById("Browser:OpenLocation")
    .addEventListener("command", () => commands++, true);
  EventUtils.synthesizeKey("l", { accelKey: true }, popup);
  Assert.equal(commands, 0, "⌘L runs nothing");
  Assert.ok(!popup.gURLBar.focused, "and focuses no field");
  Assert.ok(!popup.gURLBar.view.isOpen, "and opens no Launcher");
  Assert.ok(address.checkVisibility(), "the address still shows");
});

add_task(async function a_page_popups_shield_opens_the_protection_panel() {
  const popup = await openSignIn(400, 420);
  const shield = popup.document.querySelector(
    `#${POPUP_ADDRESS_ID} > .sval-page-shield`
  );
  Assert.ok(shield.getAttribute("aria-label"), "the shield is named");
  const panel = SvalProtectionButton.forWindow(popup).popover.popup;
  const shown = BrowserTestUtils.waitForPopupEvent(panel, "shown");
  await clickOn(shield, "the shield");
  await within(shown, 10_000, "the protection panel opening");
  Assert.equal(panel.anchorNode, shield, "it grows from the shield");
  Assert.equal(
    panel.querySelector(".sval-prot-domain")?.textContent,
    "example.com",
    "for the popup's page"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the panel closing");
});

add_task(async function a_blank_popup_its_opener_controls_shows_its_address() {
  const tab = await openPage(PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  const opened = BrowserTestUtils.waitForNewWindow();
  // The page's own script opens the popup and keeps it, as a page would:
  // the test's sandbox has no right to the page's popup.
  const runInPage = code =>
    SpecialPowers.spawn(tab.linkedBrowser, [code], text => {
      const script = content.document.createElement("script");
      script.textContent = text;
      content.document.body.append(script);
    });
  await runInPage(
    `window.blankPopup = open("", "", "popup,width=480,height=520");`
  );
  const popup = await within(opened, 10_000, "the page's popup");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(popup), 10_000, "the popup closing")
  );
  const address = popup.document.getElementById(POPUP_ADDRESS_ID);
  const shown = () =>
    address.querySelector(".sval-page-host").textContent +
    address.querySelector(".sval-page-rest").textContent;
  await TestUtils.waitForCondition(
    () => shown() == "about:blank",
    "a blank page its opener can write into names itself"
  );

  // Writing the page gives it the opener's address (`Document::Open`).
  await runInPage(`blankPopup.document.write("<p>Sign in</p>");`);
  await TestUtils.waitForCondition(
    () => shown() == "example.com" + new URL(PAGE).pathname,
    "the page the opener wrote shows the opener's address"
  );
});

/**
 * A site is told its window is at (0,0), and works out where to put a popup
 * from there. The popup opens that far from the window's real corner, on the
 * screen the window is on, and neither page learns where that is.
 */
add_task(async function a_page_popup_opens_by_the_window_that_opened_it() {
  if (Services.appinfo.isWayland) {
    info("Wayland places every window itself");
    return;
  }
  const { screenX, screenY } = window;
  atTaskEnd(() => window.moveTo(screenX, screenY));
  window.moveTo(screen.availLeft + 80, screen.availTop + 60);
  await TestUtils.waitForCondition(
    () => window.screenX === screen.availLeft + 80,
    "the window moves"
  );
  const tab = await openPage(PAGE);
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  // Read by the page's own script: the test's sandbox is told the real place.
  const told = (browser, name) =>
    SpecialPowers.spawn(browser, [name], key =>
      content.wrappedJSObject.eval(key)
    );
  Assert.equal(await told(tab.linkedBrowser, "screenX"), 0, "the page's x");
  Assert.equal(await told(tab.linkedBrowser, "screenY"), 0, "the page's y");

  const opened = BrowserTestUtils.waitForNewWindow({ url: SIGN_IN });
  await SpecialPowers.spawn(tab.linkedBrowser, [SIGN_IN], url => {
    content.window.open(url, "", "popup,width=300,height=300,left=50,top=40");
  });
  const popup = await within(opened, 10_000, "the page's popup");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(popup), 10_000, "the popup closing")
  );
  Assert.equal(popup.screenX, window.screenX + 50, "from the window's left");
  Assert.equal(popup.screenY, window.screenY + 40, "and from its top");
  const page = popup.gBrowser.selectedBrowser;
  Assert.equal(await told(page, "screenX"), 0, "the popup isn't told its x");
  Assert.equal(await told(page, "screenY"), 0, "or its y");
});
