/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The header's panels Firefox makes, the overflow », the extensions panel,
 * the downloads panel and the doorhangers, drawn as Sval's popovers
 * (`SvalPopover.adopt`): in a solid window each grows from its button with
 * its stem in the window's popup colours, and in a see-through window each
 * keeps its stem and wears the window's colour over the system's backdrop,
 * which takes the stem's shape.
 */

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
});

/** Where `sval-stem.css` draws no stem inside the popup. */
const OPAQUE_POPUPS = window.matchMedia(
  "(-moz-platform: linux) and (not (-moz-gtk-csd-transparency-available))"
).matches;

/**
 * @param {Element} popup
 * @returns {Element} its content box, which draws its fill and edge.
 */
function contentOf(popup) {
  return popup.shadowRoot.querySelector('[part~="content"]');
}

/**
 * @param {string} color
 * @returns {number[]} its channels, rounded, to compare colours however
 *   each was written.
 */
function rgba(color) {
  const { r, g, b, a } = InspectorUtils.colorToRGBA(color);
  return [r, g, b].map(Math.round).concat(+a.toFixed(3));
}

/**
 * @param {Element} popup
 * @param {string} name A colour role, a custom property.
 * @returns {number[]} the role's colour on `popup`.
 */
function role(popup, name) {
  const doc = popup.ownerDocument;
  const probe = doc.createElement("div");
  probe.style.color = popup.documentGlobal
    .getComputedStyle(popup)
    .getPropertyValue(name);
  doc.documentElement.append(probe);
  const color = popup.documentGlobal.getComputedStyle(probe).color;
  probe.remove();
  return rgba(color);
}

/**
 * @param {Element} popup
 * @returns {string} where `popup`, its content, the face it grows from and
 *   its window stood, for a stem that never grows.
 */
function stoodAt(popup) {
  const win = popup.documentGlobal;
  const face = win.document.querySelector("[sval-stem-anchor]");
  const at = el => el && JSON.stringify(el.getBoundingClientRect());
  return JSON.stringify({
    stem: popup.getAttribute("sval-stem"),
    side: popup.getAttribute("sval-stem-side"),
    pending: popup.hasAttribute("sval-stem-pending"),
    state: popup.state,
    anchor: popup.anchorNode?.id || popup.anchorNode?.className,
    anchorAt: at(popup.anchorNode),
    button: at(popup.anchorNode?.closest("toolbarbutton")),
    face: at(face),
    outer: popup.getOuterScreenRect(),
    frame: at(popup),
    content: at(contentOf(popup)),
    margin: win.getComputedStyle(popup).margin,
    window: [
      win.mozInnerScreenX,
      win.mozInnerScreenY,
      win.innerWidth,
      win.innerHeight,
    ],
    screen: [
      win.screen.availLeft,
      win.screen.availTop,
      win.screen.availWidth,
      win.screen.availHeight,
    ],
  });
}

/**
 * Asserts `popup`, open in a solid window, is drawn by Sval's sheet with its
 * stem from its button, in its panel colours.
 *
 * @param {Element} popup
 * @param {string} what
 */
async function checkSolid(popup, what) {
  const win = popup.documentGlobal;
  Assert.ok(popup.hasAttribute("sval-popover"), `${what} is Sval's popover`);
  const style = win.getComputedStyle(popup);
  Assert.equal(style.appearance, "none", `${what} has no system look`);
  Assert.equal(
    style.backgroundColor,
    "rgba(0, 0, 0, 0)",
    `${what}'s popup window has no fill of its own`
  );
  // Firefox's popup tokens decide nothing on it.
  popup.style.setProperty("--arrowpanel-background", "rgb(255, 0, 0)");
  popup.style.setProperty("--background-color-canvas", "rgb(255, 0, 0)");
  atTaskEnd(() => {
    popup.style.removeProperty("--arrowpanel-background");
    popup.style.removeProperty("--background-color-canvas");
  });
  if (OPAQUE_POPUPS) {
    Assert.deepEqual(
      rgba(win.getComputedStyle(contentOf(popup)).backgroundColor),
      role(popup, "--panel-background-color"),
      `${what} is filled in its panel colour`
    );
    return;
  }
  await TestUtils.waitForCondition(
    () => popup.getAttribute("sval-stem") === "placed",
    `${what} grows its stem`
  ).catch(error => {
    throw new Error(`${error.message}: ${stoodAt(popup)}`);
  });
  Assert.deepEqual(
    rgba(
      win.getComputedStyle(
        popup.shadowRoot.querySelector('[part~="sval-stem-fill"]')
      ).fill
    ),
    role(popup, "--panel-background-color"),
    `${what}'s shape is filled in its panel colour`
  );
  Assert.deepEqual(
    rgba(win.getComputedStyle(contentOf(popup)).color),
    role(popup, "--panel-text-color"),
    `${what}'s text is its panel text`
  );
}

/**
 * Asserts `popup`, open in a see-through window, keeps its stem and wears
 * the window's colour over the system's backdrop in the stem's shape.
 *
 * @param {Element} popup
 * @param {string} what
 */
async function checkSeeThrough(popup, what) {
  const win = popup.documentGlobal;
  const root = win.document.documentElement;
  const accent = win
    .getComputedStyle(root)
    .getPropertyValue("--sval-tint-accent");
  Assert.ok(accent, "the window wears a colour over its backdrop");
  await checkSeeThroughLook(popup, accent, what);
}

/**
 * Opens `id` with `open` in `win`, runs `check` on it, and closes it with
 * `close`.
 *
 * @param {Window} win
 * @param {string} id
 * @param {() => any} open
 * @param {(popup: Element) => any} check
 * @param {(popup: Element) => void} close
 */
async function whileOpen(win, id, open, check, close) {
  const shown = BrowserTestUtils.waitForEvent(
    win.document,
    "popupshown",
    false,
    event => event.target.id === id
  );
  await open();
  const popup = (await within(shown, 10_000, `${id} opening`)).target;
  await check(popup);
  const hidden = BrowserTestUtils.waitForPopupEvent(popup, "hidden");
  close(popup);
  await within(hidden, 10_000, `${id} closing`);
}

/**
 * Checks the panel `id` in a solid window, then in a see-through one.
 *
 * @param {Window} win
 * @param {string} id
 * @param {() => any} open
 * @param {(popup: Element) => void} close
 * @param {string} what
 * @param {(popup: Element) => any} [also] More to check on each opening.
 */
async function solidThenSeeThrough(
  win,
  id,
  open,
  close,
  what,
  also = () => {}
) {
  await windowSeeThrough(false, win);
  await whileOpen(
    win,
    id,
    open,
    async popup => {
      await checkSolid(popup, what);
      await also(popup);
    },
    close
  );
  await windowSeeThrough(true, win);
  if (!seeThroughWindow(win)) {
    Assert.ok(true, "this window cannot be see-through");
    return;
  }
  await whileOpen(
    win,
    id,
    open,
    async popup => {
      await checkSeeThrough(popup, what);
      await also(popup);
    },
    close
  );
}

/**
 * Asserts the » panel, once the header has moved all it will into it, is
 * as wide as its rows, with none cut off and nothing to scroll across.
 *
 * @param {Element} popup
 * @param {Window} win
 */
async function checkFitsItsRows(popup, win) {
  const { SvalToolbar } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
  );
  await within(SvalToolbar.fitted(win), 10_000, "the toolbar fitting");
  await TestUtils.waitForCondition(
    () => !popup.hasAttribute("sval-stem-pending"),
    "the » panel shows"
  );
  for (const scroller of popup.querySelectorAll(
    ":scope > panelmultiview, :scope panelview[mainview]"
  )) {
    Assert.lessOrEqual(
      scroller.scrollWidth,
      scroller.clientWidth,
      `the » panel's ${scroller.localName} fits its rows across: ${stoodAt(popup)}`
    );
  }
}

add_task(async function the_overflow_panel() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  // Narrow enough that the header's controls overflow into the » panel.
  const button = win.document.getElementById("sval-overflow-button");
  const resized = BrowserTestUtils.waitForEvent(win, "resize");
  win.resizeTo(1, win.outerHeight);
  await within(resized, 10_000, "the window narrowing");
  await TestUtils.waitForCondition(
    () => button.checkVisibility(),
    "the » button shows"
  );
  await windowStill(win);
  const { SvalToolbar } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
  );
  await solidThenSeeThrough(
    win,
    "widget-overflow",
    () => SvalToolbar.openOverflow(win),
    popup => win.PanelMultiView.hidePopup(popup),
    "the » panel",
    popup => checkFitsItsRows(popup, win)
  );
});

add_task(async function the_extensions_panel() {
  await solidThenSeeThrough(
    window,
    "unified-extensions-panel",
    () => gUnifiedExtensions.openPanel(),
    popup => PanelMultiView.hidePopup(popup),
    "the extensions panel"
  );
});

add_task(async function the_downloads_panel() {
  await solidThenSeeThrough(
    window,
    DOWNLOADS_PANEL_ID,
    () => SvalDownloadsPanel.open(window),
    () => SvalDownloadsPanel.close(window),
    "the downloads panel"
  );
});

add_task(async function a_doorhanger() {
  const xpi = ExtensionTestCommon.generateXPI({
    manifest: {
      browser_specific_settings: { gecko: { id: "prompted@sval.invalid" } },
      name: "Prompted",
      permissions: ["tabs"],
    },
  });
  registerCleanupFunction(() => xpi.remove(false));
  const browser = gBrowser.selectedBrowser;
  await solidThenSeeThrough(
    window,
    "notification-popup",
    async () => {
      // Firefox's permission prompt, on the extensions button.
      const install = await AddonManager.getInstallForFile(xpi);
      AddonManager.installAddonFromAOMWithOptions(
        browser,
        gBrowser.currentURI,
        install,
        {}
      );
    },
    () =>
      PopupNotifications.getNotification(
        "addon-webext-permissions",
        browser
      )?.remove(),
    "a doorhanger"
  );
});

/**
 * @param {Element} popup An open popover.
 * @param {Element} el An element in it.
 * @returns {number} How far `el`'s content starts inside the popover's
 *   border.
 */
function insetIn(popup, el) {
  const box = contentOf(popup);
  const border = parseFloat(getComputedStyle(box).borderInlineStartWidth);
  const padding = parseFloat(getComputedStyle(el).paddingInlineStart);
  return (
    el.getBoundingClientRect().left +
    padding -
    box.getBoundingClientRect().left -
    border
  );
}

/**
 * A prompt is inset as Sval's own popovers are, the Privacy and Security
 * panel's words as far in as the prompt's, and its close button is a
 * circle.
 */
add_task(async function a_prompt_is_inset_as_sval_popovers_are() {
  await BrowserTestUtils.withNewTab("https://example.com/", async browser => {
    const protection = document.getElementById("sval-protection-panel");
    const opened = BrowserTestUtils.waitForEvent(protection, "popupshown");
    document.getElementById("sval-protection-button").click();
    await within(opened, 5_000, "the Privacy and Security panel");
    const inset = insetIn(
      protection,
      protection.querySelector(".sval-prot-head")
    );
    const closed = BrowserTestUtils.waitForEvent(protection, "popuphidden");
    protection.hidePopup();
    await within(closed, 5_000, "the Privacy and Security panel hiding");

    const panel = PopupNotifications.panel;
    const shown = BrowserTestUtils.waitForEvent(panel, "popupshown");
    const notification = PopupNotifications.show(
      browser,
      "sval-test-prompt",
      "A prompt",
      "addons-notification-icon",
      { label: "OK", accessKey: "O", callback() {} },
      [{ label: "Not now", accessKey: "N", callback() {} }]
    );
    await within(shown, 5_000, "the prompt");
    const prompt = panel.querySelector("popupnotification");
    const box = contentOf(panel).getBoundingClientRect();
    const border = parseFloat(
      getComputedStyle(contentOf(panel)).borderTopWidth
    );
    const words = prompt
      .querySelector(".popup-notification-body")
      .getBoundingClientRect();
    const answers = prompt
      .querySelector(".panel-footer")
      .getBoundingClientRect();
    info(`the Privacy and Security panel's words start ${inset}px in`);
    for (const [what, length] of [
      ["above the words", words.top - box.top - border],
      ["before the words", words.left - box.left - border],
      ["before the answers", answers.left - box.left - border],
      ["after the answers", box.right - border - answers.right],
      ["below the answers", box.bottom - border - answers.bottom],
    ]) {
      sameLength(length, inset, `the panel's inset ${what}`);
    }
    const close = prompt.querySelector(".popup-notification-closebutton");
    const ring = close.getBoundingClientRect();
    sameLength(ring.width, ring.height, "the close button is as wide as tall");
    for (const state of [null, ":hover", ":focus-visible"]) {
      if (state) {
        InspectorUtils.addPseudoClassLock(close, state);
      }
      Assert.greaterOrEqual(
        parseFloat(getComputedStyle(close).borderTopLeftRadius),
        ring.height / 2,
        `and round${state ? ` at ${state}` : ""}`
      );
      if (state) {
        InspectorUtils.removePseudoClassLock(close, state);
      }
    }
    const hidden = BrowserTestUtils.waitForEvent(panel, "popuphidden");
    notification.remove();
    await within(hidden, 5_000, "the prompt hiding");
  });
});

/** What decides how a popup's window is filled, popup and content box. */
const FILL_PROPS = [
  "appearance",
  "-moz-default-appearance",
  "-moz-window-shadow",
  "-moz-window-opacity",
  "opacity",
  "color-scheme",
  "background-color",
];

/**
 * @param {Element} popup
 * @returns {object} how `popup` and its content box are filled.
 */
function fillOf(popup) {
  const of = el => {
    const style = getComputedStyle(el);
    return Object.fromEntries(
      FILL_PROPS.map(name => [name, style.getPropertyValue(name)])
    );
  };
  return { popup: of(popup), content: of(contentOf(popup)) };
}

add_task(async function each_firefox_panel_is_filled_as_a_popover_is() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  await BrowserTestUtils.withNewTab("https://example.com/", async () => {
    // A dark Workspace's colour, some of what is behind the window showing.
    if (!seeThroughWindow(window)) {
      // Where the window cannot see through, nothing shows behind it.
      Assert.ok(true, "this window cannot be see-through");
      return;
    }
    const siteMenu = document.getElementById("sval-site-menu");
    const shown = BrowserTestUtils.waitForPopupEvent(siteMenu, "shown");
    document.getElementById("sval-site-menu-button").click();
    await within(shown, 10_000, "the site menu opening");
    const popover = fillOf(siteMenu);
    const hidden = BrowserTestUtils.waitForPopupEvent(siteMenu, "hidden");
    siteMenu.hidePopup();
    await within(hidden, 10_000, "the site menu closing");

    for (const [id, open, close] of [
      [
        "unified-extensions-panel",
        () => gUnifiedExtensions.openPanel(),
        popup => PanelMultiView.hidePopup(popup),
      ],
      [
        DOWNLOADS_PANEL_ID,
        () => SvalDownloadsPanel.open(window),
        () => SvalDownloadsPanel.close(window),
      ],
    ]) {
      await whileOpen(
        window,
        id,
        open,
        popup =>
          Assert.deepEqual(
            fillOf(popup),
            popover,
            `${id} is filled as the site menu, a SvalPopover, is`
          ),
        close
      );
    }
  });
});
