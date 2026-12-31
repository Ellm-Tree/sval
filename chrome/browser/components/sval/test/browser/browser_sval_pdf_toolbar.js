/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A PDF's toolbar is part of the window: it stands above the page, shows
 * what the PDF viewer says and works it. A PDF inside a web page keeps its
 * toolbar in its frame.
 */

const PDF =
  "https://example.com/browser/toolkit/components/pdfjs/test/file_pdfjs_test.pdf";

const barOf = browser =>
  browser.closest(".browserContainer").querySelector(":scope > .sval-pdf-bar");
const control = (bar, id) => bar.querySelector(`[data-control="${id}"]`);
const pageOf = bar => bar.querySelector(".sval-pdf-page");

/**
 * Opens the PDF in a tab, and gives its bar once the PDF has loaded.
 *
 * @param {Window} [win]
 * @returns {Promise<{tab: Element, browser: Element, bar: Element}>}
 */
async function openPDF(win = window) {
  const tab = BrowserTestUtils.addTab(win.gBrowser, PDF);
  expectOpened(tab);
  await selectTab(tab);
  const browser = tab.linkedBrowser;
  await TestUtils.waitForCondition(
    () => barOf(browser)?.hasAttribute("data-ready"),
    "the bar shows the PDF's pages"
  );
  return { tab, browser, bar: barOf(browser) };
}

add_task(async function the_bar_stands_above_the_page_and_turns_it() {
  const { browser, bar } = await openPDF();
  const box = element => element.getBoundingClientRect();
  Assert.lessOrEqual(
    box(bar).bottom,
    box(browser).top,
    "the page starts under the bar"
  );
  Assert.equal(
    getComputedStyle(bar).backgroundColor,
    getComputedStyle(browser.closest(".browserContainer")).backgroundColor,
    "the bar and what shows behind the page's corners are one colour"
  );
  await SpecialPowers.spawn(browser, [], () => {
    const { visibility } = content.getComputedStyle(
      content.document.getElementById("next")
    );
    Assert.equal(visibility, "hidden", "the page shows no toolbar of its own");
    Assert.equal(
      content.document.getElementById("viewerContainer").getBoundingClientRect()
        .top,
      0,
      "and the document takes its room"
    );
  });

  Assert.equal(pageOf(bar).value, "1", "it opens on the first page");
  Assert.ok(control(bar, "previous").disabled, "with none before it");
  await clickOn(control(bar, "next"), "Next page");
  await TestUtils.waitForCondition(
    () => pageOf(bar).value === "2" && !control(bar, "previous").disabled,
    "the bar shows the second page"
  );

  pageOf(bar).focus();
  pageOf(bar).value = "4";
  await keyOn(pageOf(bar), "KEY_Enter", "going to a page");
  await TestUtils.waitForCondition(
    () => pageOf(bar).value === "4",
    "the bar shows the page typed"
  );
  Assert.equal(
    await SpecialPowers.spawn(
      browser,
      [],
      () => content.wrappedJSObject.PDFViewerApplication.page
    ),
    4,
    "and the PDF is there"
  );
});

add_task(async function the_menus_work_the_viewer_inside_the_window() {
  const { browser, bar } = await openPDF();
  // The popup's own window reaches past what it draws, by the room its neck
  // and shadow take.
  const checkInWindow = (popup, what) => {
    const outer = popup.getOuterScreenRect();
    const own = popup.getBoundingClientRect();
    const drawn = popup.shadowRoot
      .querySelector('[part~="content"]')
      .getBoundingClientRect();
    const left = outer.left + drawn.left - own.left - window.mozInnerScreenX;
    const top = outer.top + drawn.top - own.top - window.mozInnerScreenY;
    Assert.greaterOrEqual(left, 0, `${what} starts inside the window`);
    Assert.greaterOrEqual(top, 0, `${what} lies below the window's top`);
    Assert.lessOrEqual(
      left + drawn.width,
      window.innerWidth,
      `${what} ends inside the window`
    );
    Assert.lessOrEqual(
      top + drawn.height,
      window.innerHeight,
      `${what} lies above the window's foot`
    );
  };
  const open = async (button, id) => {
    const shown = BrowserTestUtils.waitForEvent(window, "popupshown");
    await clickOn(button, id);
    await within(shown, 10_000, `${id} opening`);
    return document.getElementById(id);
  };
  const choose = async (popup, id) => {
    const hidden = BrowserTestUtils.waitForEvent(popup, "popuphidden");
    popup.activateItem(popup.querySelector(`[data-sval-menu-id="${id}"]`));
    await within(hidden, 10_000, "the menu closing");
  };

  const zoom = await open(
    bar.querySelector(".sval-pdf-zoom"),
    "sval-pdf-zoom-menu"
  );
  checkInWindow(zoom, "the zoom menu");
  await choose(zoom, "2");
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.wrappedJSObject.PDFViewerApplication.pdfViewer
            .currentScale === 2
      ),
    "the PDF is at 200%"
  );

  const more = await open(control(bar, "more"), "sval-pdf-menu");
  checkInWindow(more, "the menu");
  Assert.equal(
    more.getAttribute("sval-stem"),
    "placed",
    "joined to its button"
  );
  Assert.ok(
    more.querySelector('[data-sval-menu-id="rotate-right"][acceltext="R"]'),
    "and shows the viewer's keys"
  );
  await choose(more, "last");
  await TestUtils.waitForCondition(
    () => control(bar, "next").disabled,
    "the PDF is on its last page"
  );
});

/** @returns {Element|undefined} The tool popover that is open. */
const toolPopover = () =>
  [...document.querySelectorAll("panel[sval-stem-host]")].find(
    panel => panel.state === "open" && panel.querySelector(".sval-pdf-options")
  );

/**
 * Turns a tool on and gives its popover, joined to its button.
 *
 * @param {Element} bar
 * @param {string} id The tool's button in the bar.
 * @returns {Promise<Element>}
 */
async function openTool(bar, id) {
  await clickOn(control(bar, id), id);
  await TestUtils.waitForCondition(
    () =>
      toolPopover()?.querySelector(`[data-tool="${id}"]`) &&
      toolPopover().getAttribute("sval-stem") === "placed",
    `${id}'s popover is joined to its button`
  );
  return toolPopover();
}

/**
 * Waits for a tool to be off, and its popover closed.
 *
 * @param {Element} bar
 * @param {string} id
 * @param {Element} popover
 */
async function toolOff(bar, id, popover) {
  await TestUtils.waitForCondition(
    () =>
      popover.state === "closed" &&
      control(bar, id).getAttribute("aria-pressed") === "false",
    `${id} is off and its popover closed`
  );
}

add_task(async function a_press_on_the_page_keeps_the_tool() {
  const { browser, bar } = await openPDF();
  const popover = await openTool(bar, "draw");
  popover.hidePopup(true);
  await TestUtils.waitForCondition(
    () => popover.state === "closed",
    "the popover closes"
  );
  Assert.equal(
    control(bar, "draw").getAttribute("aria-pressed"),
    "true",
    "the tool stays on to draw with"
  );
  await keyOn(browser, "KEY_Escape", "the page");
  await toolOff(bar, "draw", popover);
});

add_task(async function a_tools_popover_sets_the_tool() {
  const { browser, bar } = await openPDF();
  const viewer = (id, name) =>
    SpecialPowers.spawn(browser, [id, name], (idIn, nameIn) => {
      const element = content.document.querySelector(idIn);
      return nameIn === "value" ? element.value : element.getAttribute(nameIn);
    });

  let panel = await openTool(bar, "highlight");
  const swatches = panel.querySelectorAll(".sval-pdf-swatch");
  Assert.equal(swatches[0].getAttribute("aria-pressed"), "true", "the first");
  await clickOn(swatches[2], "another color");
  await TestUtils.waitForCondition(
    () =>
      panel
        .querySelectorAll(".sval-pdf-swatch")[2]
        .getAttribute("aria-pressed") === "true",
    "the panel shows the color chosen"
  );
  Assert.equal(
    await viewer(
      "#editorHighlightColorPicker button:nth-child(3)",
      "aria-selected"
    ),
    "true",
    "and the viewer has it"
  );

  await keyOn(panel, "KEY_Escape", "the popover");
  await toolOff(bar, "highlight", panel);

  panel = await openTool(bar, "draw");
  const slider = panel.querySelector('[data-field="draw-thickness"]');
  slider.focus();
  await keyOn(slider, "KEY_ArrowRight", "a thicker line");
  await TestUtils.waitForCondition(
    async () => (await viewer("#editorInkThickness", "value")) === "2",
    "the viewer draws thicker"
  );

  await keyOn(panel, "KEY_Escape", "the popover");
  await toolOff(bar, "draw", panel);
});

add_task(async function escape_turns_every_tool_off() {
  const { browser, bar } = await openPDF();
  for (const id of ["highlight", "text", "draw", "comment"]) {
    const popover = await openTool(bar, id);
    await keyOn(popover, "KEY_Escape", `${id}'s popover`);
    await toolOff(bar, id, popover);
  }

  const popover = await openTool(bar, "signature");
  await clickOn(popover.querySelector('[data-key="signature-new"]'), "New");
  const dialogOpen = () =>
    SpecialPowers.spawn(
      browser,
      [],
      () => content.document.getElementById("addSignatureDialog").open
    );
  await TestUtils.waitForCondition(dialogOpen, "the dialog opens");
  await TestUtils.waitForCondition(
    () => popover.state === "closed",
    "and the popover closes for it"
  );
  await keyOn(browser, "KEY_Escape", "the dialog");
  await TestUtils.waitForCondition(
    async () => !(await dialogOpen()),
    "Escape closes the dialog"
  );
});

add_task(async function the_keyboard_and_a_screen_reader_follow_the_toolbar() {
  const { bar } = await openPDF();
  const said = () =>
    document
      .getElementById("a11y-announcement")
      .firstChild?.getAttribute("aria-label");
  control(bar, "next").focus();
  await keyOn(control(bar, "next"), "KEY_Enter", "Next page");
  await TestUtils.waitForCondition(
    () => said() === "Page 2 of 5",
    "the page turned to is said"
  );
  control(bar, "previous").focus();
  await keyOn(control(bar, "previous"), "KEY_Enter", "Previous page");
  await TestUtils.waitForCondition(
    () => control(bar, "previous").disabled,
    "the first page has none before it"
  );
  Assert.equal(
    document.activeElement,
    control(bar, "next"),
    "the keyboard stays in the toolbar"
  );

  const zoom = bar.querySelector(".sval-pdf-zoom");
  Assert.deepEqual(
    zoom.ariaLabelledByElements.map(el => el.textContent),
    ["Zoom", "Automatic"],
    "the zoom button is named for what it sets and what it is set to"
  );
  await clickOn(control(bar, "zoom-in"), "Zoom in");
  await TestUtils.waitForCondition(
    () => /^\d+%$/.test(said()),
    "the zoom chosen is said"
  );

  const draw = control(bar, "draw");
  Assert.equal(draw.getAttribute("aria-haspopup"), "dialog", "Draw opens one");
  await TestUtils.waitForCondition(
    () => !draw.disabled,
    "the viewer has its tools ready"
  );
  draw.focus();
  await keyOn(draw, "KEY_Enter", "Draw");
  await TestUtils.waitForCondition(
    () => toolPopover()?.contains(document.activeElement),
    "a key that opens a tool goes into its popover"
  );
  const popover = toolPopover();
  Assert.equal(draw.getAttribute("aria-expanded"), "true", "which is open");
  Assert.equal(
    popover.querySelector('[data-field="draw-opacity"]').ariaValueText,
    fluentText("sval/pdf.ftl", "sval-pdf-option-draw-opacity-value", {
      args: { percent: 100 },
    }),
    "opacity is said as a percentage"
  );
  await keyOn(popover, "KEY_Escape", "the popover");
  await toolOff(bar, "draw", popover);
  Assert.equal(document.activeElement, draw, "Escape goes back to the button");
});

add_task(async function the_keys_the_menu_shows_work_the_viewer() {
  const { browser } = await openPDF();
  const read = () =>
    SpecialPowers.spawn(browser, [], () => {
      const app = content.wrappedJSObject.PDFViewerApplication;
      return {
        page: app.page,
        pages: app.pagesCount,
        rotation: app.pdfViewer.pagesRotation,
        hand:
          content.document
            .getElementById("cursorHandTool")
            .getAttribute("aria-checked") === "true",
      };
    });
  const mac = AppConstants.platform === "macosx";
  const { pages } = await read();
  const press = async (key, modifiers, done, what) => {
    browser.focus();
    await keyOn(browser, key, what, modifiers);
    await TestUtils.waitForCondition(async () => done(await read()), what);
  };
  await press(
    mac ? "KEY_ArrowDown" : "KEY_End",
    { accelKey: mac },
    state => state.page === pages,
    "the last page"
  );
  await press(
    mac ? "KEY_ArrowUp" : "KEY_Home",
    { accelKey: mac },
    state => state.page === 1,
    "the first page"
  );
  await press("r", {}, state => state.rotation === 90, "rotated right");
  await press(
    "R",
    { shiftKey: true },
    state => state.rotation === 0,
    "rotated left"
  );
  await press("h", {}, state => state.hand, "dragging scrolls");
  await press("s", {}, state => !state.hand, "dragging selects text");
});

add_task(async function a_browser_that_cannot_print_offers_no_print() {
  await SpecialPowers.pushPrefEnv({ set: [["print.enabled", false]] });
  const { bar } = await openPDF();
  Assert.ok(
    BrowserTestUtils.isHidden(control(bar, "print")),
    "the bar has no Print button"
  );
  Assert.ok(BrowserTestUtils.isVisible(control(bar, "save")), "and keeps Save");
});

add_task(async function the_bar_goes_and_comes_back_with_its_page() {
  const { browser } = await openPDF();
  const url = "https://example.com/browser/?after-pdf";
  BrowserTestUtils.startLoadingURIString(browser, url);
  await pageReady(browser, url);
  await TestUtils.waitForCondition(
    () => !barOf(browser),
    "a web page has no bar"
  );
  browser.goBack();
  await TestUtils.waitForCondition(
    () => barOf(browser)?.hasAttribute("data-ready"),
    "the PDF has its bar again"
  );
});

add_task(async function a_torn_off_tab_takes_its_bar_along() {
  const { tab } = await openPDF();
  const opened = BrowserTestUtils.waitForNewWindow();
  expectOpened(gBrowser.replaceTabWithWindow(tab));
  const win = await within(opened, 10_000, "the new window");
  await TestUtils.waitForCondition(
    () => barOf(win.gBrowser.selectedBrowser)?.hasAttribute("data-ready"),
    "the new window has the bar"
  );
  const bar = barOf(win.gBrowser.selectedBrowser);
  await clickOn(control(bar, "next"), "Next page");
  await TestUtils.waitForCondition(
    () => pageOf(bar).value === "2",
    "and the bar still works the PDF"
  );
});

add_task(async function only_a_pdf_gets_the_toolbar() {
  const { linkedBrowser: browser } = await openPage(
    "https://example.com/browser/?no-pdf"
  );
  const given = await SpecialPowers.spawn(browser, [], () =>
    content.windowGlobalChild.getActor("SvalPdf").sendQuery("SvalPdf:Open")
  );
  Assert.ok(!given, "a web page that asks for the bar is refused");
  Assert.ok(!barOf(browser), "and the window shows none");
});

add_task(async function a_pdf_in_a_web_page_keeps_its_toolbar() {
  const url = "https://example.com/browser/?pdf-frame";
  const { linkedBrowser: browser } = await openPage(url);
  const frame = await SpecialPowers.spawn(browser, [PDF], async src => {
    const iframe = content.document.createElement("iframe");
    iframe.style = "width: 900px; height: 500px";
    iframe.src = src;
    content.document.body.append(iframe);
    await ContentTaskUtils.waitForEvent(iframe, "load");
    return iframe.browsingContext;
  });
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(frame, [], () => {
        const next = content.document.getElementById("next");
        return (
          content.document.documentElement.dataset.svalToolbar === "page" &&
          content.getComputedStyle(next).visibility === "visible" &&
          next.getBoundingClientRect().height > 0
        );
      }),
    "the frame shows the toolbar"
  );
  Assert.ok(!barOf(browser), "and the window has none for it");
});
