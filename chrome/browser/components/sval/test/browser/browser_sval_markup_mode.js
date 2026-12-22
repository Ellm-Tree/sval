/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

// Markup (markup spec §3, §4): dragging across text with Text opens a
// draft that Enter saves, as a highlight when left empty, and Esc lets go; a
// click with Element pins one to an element and follows no link; a card's
// field takes typing the page never sees; Esc on the page leaves the mode;
// the sidebar and the Markup tab follow the page; a card points at its
// anchor, saves a change with Save and sends a reply with Send; and the
// page's notes show again after a reload.

const { SvalMarkupUI } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
);
const { SvalMarkupStore, MARKUP_CHANGED_TOPIC } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkup.sys.mjs"
);
const { SvalMarkupParent, PAGE_MARKUP_TOPIC } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs"
);

const MARKUP_PAGE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_markup.html";

function store() {
  return SvalMarkupStore.instance;
}

async function markupNow() {
  return store().markup(MARKUP_PAGE);
}

async function removeAll() {
  for (const note of await markupNow()) {
    await store().remove(MARKUP_PAGE, note.id);
  }
}

/**
 * The client rectangle of `text` inside the element `id`, in the page.
 *
 * @param {Element} browser
 * @param {string} id
 * @param {string} text
 */
function rectOf(browser, id, text) {
  return SpecialPowers.spawn(browser, [id, text], (elId, needle) => {
    const node = content.document.getElementById(elId).firstChild;
    const at = node.data.indexOf(needle);
    const range = content.document.createRange();
    range.setStart(node, at);
    range.setEnd(node, at + needle.length);
    const r = range.getBoundingClientRect();
    return { left: r.left, right: r.right, top: r.top, bottom: r.bottom };
  });
}

/**
 * Presses at the start of `text`, drags to its end, and lets go.
 *
 * @param {Element} browser
 * @param {string} id
 * @param {string} text
 */
async function dragAcross(browser, id, text) {
  const r = await rectOf(browser, id, text);
  const y = (r.top + r.bottom) / 2;
  const down = { type: "mousedown" };
  await BrowserTestUtils.synthesizeMouse(null, r.left + 1, y, down, browser);
  for (const x of [r.left + 10, (r.left + r.right) / 2, r.right - 1]) {
    await BrowserTestUtils.synthesizeMouse(
      null,
      x,
      y,
      { type: "mousemove", buttons: 1 },
      browser
    );
  }
  await BrowserTestUtils.synthesizeMouse(
    null,
    r.right - 1,
    y,
    { type: "mouseup" },
    browser
  );
}

function pageSaw(browser) {
  return SpecialPowers.spawn(browser, [], () => ({
    ...content.wrappedJSObject.seen,
  }));
}

function drawnState(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    if (!root) {
      return null;
    }
    const focused = Services.focus.focusedElement;
    return {
      highlights: root.querySelectorAll(".highlight:not(.preview)").length,
      markers: root.querySelectorAll(".marker").length,
      cards: root.querySelectorAll(".note-card").length,
      fieldFocused:
        focused?.getRootNode() === root && focused.matches(".field"),
    };
  });
}

add_setup(async () => {
  await store().whenReady();
  registerCleanupFunction(async () => {
    await removeAll();
    Services.prefs.clearUserPref("browser.sval.markup.author");
    Services.prefs.clearUserPref("browser.sval.markup.shown");
  });
});

/**
 * Leaves the mode and waits for the sidebar to finish going.
 *
 * @param {Element} browser
 */
async function leave(browser) {
  SvalMarkupUI.exit(browser);
  await BrowserTestUtils.waitForCondition(
    () => !window.SvalSidebar.isOpen,
    "the Markup sidebar goes with the mode"
  );
}

/** The Markup sidebar's page, once it shows in this window. */
async function sidebarPage() {
  await BrowserTestUtils.waitForCondition(
    () =>
      window.SvalSidebar.isOpen &&
      window.SvalSidebar.currentID === "viewMarkupSidebar" &&
      window.SvalSidebar.browser.contentDocument?.documentURI ===
        "chrome://browser/content/sval/markup-sidebar.html" &&
      window.SvalSidebar.browser.contentDocument.readyState === "complete",
    "the Markup sidebar shows"
  );
  return window.SvalSidebar.browser.contentDocument;
}

add_task(async function a_note_left_empty_stays_a_highlight() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === MARKUP_PAGE,
    "the page says hello"
  );
  SvalMarkupUI.enter(browser);
  await sidebarPage();
  const cursor = () =>
    SpecialPowers.spawn(
      browser,
      [],
      () =>
        content.getComputedStyle(content.document.getElementById("away")).cursor
    );
  await BrowserTestUtils.waitForCondition(
    async () => (await cursor()) === "text",
    "the Text tool shows the text cursor over the page, links included"
  );
  SvalMarkupUI.setTool(browser, "element");
  await BrowserTestUtils.waitForCondition(
    async () => (await cursor()) !== "text",
    "the Element tool leaves the page's cursor alone"
  );
  SvalMarkupUI.setTool(browser, "text");

  await dragAcross(browser, "claim", "rates fell sharply");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "a drag opens a note card ready to type"
  );
  ok(!(await markupNow()).length, "a draft is saved only when asked");
  await keyOn(browser, "KEY_Escape", "the card's field");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.cards === 0,
    "Esc in the field lets the draft go"
  );
  ok(SvalMarkupUI.isOn(browser), "Esc in a card's field keeps the mode");
  is((await markupNow()).length, 0, "a draft let go saves nothing");

  await dragAcross(browser, "claim", "rates fell sharply");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "the next drag opens a card"
  );
  await keyOn(browser, "KEY_Enter", "the card's field");
  await BrowserTestUtils.waitForCondition(
    async () => (await markupNow()).length === 1,
    "Enter saves it"
  );
  const [highlight] = await markupNow();
  is(highlight.record.motivation, "highlighting", "it stays a highlight");
  const quote = highlight.record.target.selector.find(
    s => s.type === "TextQuoteSelector"
  );
  ok(
    quote.exact.includes("rates fell"),
    `the quote is the text dragged across: ${quote.exact}`
  );
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights > 0,
    "the highlight drawn"
  );
  await BrowserTestUtils.waitForCondition(
    () =>
      window.SvalSidebar.browser.contentDocument.querySelectorAll("li[data-id]")
        .length === 1,
    "the sidebar lists it"
  );
  // The sidebar's page is a document of its own, so the click goes to its
  // window, which `clickOn` does not reach.
  const done = (await sidebarPage()).querySelector("[data-action=done]");
  await BrowserTestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(done),
    "the sidebar's Done shows"
  );
  const sidebarBox = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !sidebarBox.hasAttribute("sval-sliding") &&
      !sidebarBox.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  // A click lands where the sidebar stands once it has slid in.
  await clickOn(done, "the sidebar's Done");
  await BrowserTestUtils.waitForCondition(
    () => !SvalMarkupUI.isOn(browser),
    "Done leaves the mode"
  );
  await BrowserTestUtils.waitForCondition(
    () => !window.SvalSidebar.isOpen,
    "the sidebar goes with the mode"
  );
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

/**
 * A note whose text the page no longer has stays in its kind's section,
 * marked as not found, and its card opens from its row, so its thread can
 * be read (markup spec §3.1, §5).
 */
add_task(async function a_note_the_page_lost_still_opens() {
  await removeAll();
  const id = await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "words this page never had",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Is this still here?",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.placed?.lost.includes(id),
    "the page can't find the note"
  );
  SvalMarkupUI.enter(browser);
  const doc = await sidebarPage();
  const row = () =>
    doc.querySelector(`[data-section="comment"] li[data-id="${id}"]`);
  await BrowserTestUtils.waitForCondition(
    () => row()?.querySelector('.away[data-away="lost"]'),
    "the note's row stays with the comments, marked as not found"
  );
  const sidebarBox = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !sidebarBox.hasAttribute("sval-sliding") &&
      !sidebarBox.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  // A click lands where the sidebar stands once it has slid in.
  await clickOn(row().querySelector(".words"), "the lost note's row");
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(browser, [], () => {
        const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
        const line = root?.querySelector(".note-card .detached");
        return !!line && !line.hidden && line.dataset.why === "lost";
      }),
    "its card opens, marked as not found"
  );
  await leave(browser);
  await removeAll();
});

/**
 * @param {Element} browser
 * @returns {Promise<?string>} Why the open card's note shows with the page
 *   notes, or null when it is beside its anchor or no card is open.
 */
function detachedWhy(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    const line = root?.querySelector(".note-card .detached");
    return line && !line.hidden ? line.dataset.why : null;
  });
}

/**
 * A note on an element that takes no space, as a closed menu's, shows with
 * the page notes, its marker in their stack, and goes back beside its
 * element once the element shows again (markup spec §5).
 */
add_task(async function a_note_on_a_hidden_element_stacks_with_page_notes() {
  await removeAll();
  const page = await store().add(MARKUP_PAGE, { text: "On the whole page" });
  const shown = await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "hold steady",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Says who?",
  });
  const id = await store().add(MARKUP_PAGE, {
    selector: [{ type: "CssSelector", value: "nav" }],
    label: "the page's menu",
    text: "Where does this go?",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.placed?.hidden.includes(id),
    "the page finds the note's element hidden"
  );
  const tops = () =>
    SpecialPowers.spawn(browser, [page, id], (pageId, hiddenId) => {
      const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
      const box = noteId =>
        root
          ?.querySelector(`.marker[data-id="${noteId}"]`)
          ?.getBoundingClientRect();
      const of = box(pageId);
      const hidden = box(hiddenId);
      return of && hidden ? { pageBottom: of.bottom, top: hidden.top } : null;
    });
  let stacked = null;
  await BrowserTestUtils.waitForCondition(
    async () => (stacked = await tops()),
    "both markers show"
  );
  Assert.greaterOrEqual(
    stacked.top,
    stacked.pageBottom,
    "the hidden note's marker stacks under the page note's"
  );
  await clickDrawn(browser, `.marker[data-id="${id}"]`);
  await BrowserTestUtils.waitForCondition(
    async () => (await detachedWhy(browser)) === "hidden",
    "its card says its element is hidden now"
  );

  SvalMarkupUI.enter(browser);
  const doc = await sidebarPage();
  const rows = () => [
    ...doc.querySelectorAll('[data-section="comment"] li[data-id]'),
  ];
  await BrowserTestUtils.waitForCondition(
    () => rows().length === 3,
    "the three notes are listed as comments"
  );
  Assert.deepEqual(
    rows().map(r => r.dataset.id),
    [page, shown, id],
    "the page note first, then the page's order, the hidden note last"
  );
  Assert.ok(
    rows().at(-1).querySelector('.away[data-away="hidden"]'),
    "the hidden note's row is marked as hidden"
  );
  Assert.ok(
    !rows()[1].querySelector(".away"),
    "and a note the page shows has no mark"
  );

  await SpecialPowers.spawn(browser, [], () => {
    content.document.querySelector("nav").hidden = false;
  });
  await BrowserTestUtils.waitForCondition(
    async () => (await detachedWhy(browser)) === null,
    "once the element shows, the note is back beside it"
  );
  await BrowserTestUtils.waitForCondition(
    () =>
      doc.querySelector(`li[data-id="${id}"]`) &&
      !doc.querySelector(`li[data-id="${id}"] .away`),
    "and its row loses the mark"
  );
  await leave(browser);
  BrowserTestUtils.removeTab(tab);
  await removeAll();
});

add_task(async function the_markup_tab_stands_on_a_split_pane_s_footer() {
  const { SvalFirefox } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFirefox.sys.mjs"
  );
  await removeAll();
  await store().add(MARKUP_PAGE, { text: "on the page" });
  const other = await openPage("https://example.org/");
  const tab = await openPage(MARKUP_PAGE);
  // Firefox notes the first split in a pref.
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.tabs.splitview.hasUsed")
  );
  SvalFirefox.showSplit(window, [tab, other]);
  const corner = document.getElementById("sval-markup-tab");
  const footer = gBrowser
    .getPanel(tab.linkedBrowser)
    .querySelector("split-view-footer");
  await BrowserTestUtils.waitForCondition(
    () =>
      !corner.hidden &&
      !corner.hasAttribute("inactive") &&
      footer.parentNode.contains(corner) &&
      BrowserTestUtils.isVisible(footer),
    "the pane shows its footer and the Markup tab"
  );
  // Over the line along the footer's top, and no further.
  sameLength(
    corner.getBoundingClientRect().bottom,
    footer.getBoundingClientRect().top,
    "the Markup tab leaves the footer's menu clear"
  );
  const look = element => {
    const { backgroundColor, backgroundImage, color } =
      getComputedStyle(element);
    return { backgroundColor, backgroundImage, color };
  };
  Assert.deepEqual(
    look(corner.querySelector("#sval-markup-tab-label")),
    look(footer),
    "the tab wears the footer's fill and ink"
  );
  BrowserTestUtils.removeTab(other);
  BrowserTestUtils.removeTab(tab);
  await removeAll();
});

add_task(async function the_markup_tab_counts_a_page_s_markup() {
  await removeAll();
  await store().add(MARKUP_PAGE, { text: "on the page" });
  const tab = await openPage(MARKUP_PAGE);
  const corner = document.getElementById("sval-markup-tab");
  await BrowserTestUtils.waitForCondition(
    () => corner && !corner.hidden && !corner.hasAttribute("inactive"),
    "the markup tab shows"
  );
  is(corner.querySelector(".count").dataset.count, "1", "it counts the note");
  // A see-through window cuts the tab's shape out of the page, as wide as
  // the tab's label, once the tab has risen.
  const root = document.documentElement;
  root.setAttribute("data-sval-see-through", "");
  const pane = tab.linkedBrowser.closest(".browserSidebarContainer");
  await BrowserTestUtils.waitForCondition(
    () =>
      getComputedStyle(pane)
        .getPropertyValue("--sval-markup-hole-drop")
        .trim() === "0px",
    "the page is cut where the Markup tab stands"
  );
  sameLength(
    parseFloat(getComputedStyle(pane).getPropertyValue("--sval-markup-w")),
    corner.querySelector("#sval-markup-tab-label").getBoundingClientRect()
      .width,
    "the cut is as wide as the tab's label"
  );
  root.removeAttribute("data-sval-see-through");
  await clickOn(corner.querySelector(".count"), "the markup tab's count");
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(tab.linkedBrowser),
    "the count enters the mode"
  );
  await leave(tab.linkedBrowser);
  await removeAll();
  await BrowserTestUtils.waitForCondition(
    () => corner.hidden,
    "a page with no markup has no tab"
  );
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_note_takes_typing_the_page_never_sees() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === MARKUP_PAGE,
    "the page says hello"
  );
  SvalMarkupUI.enter(browser);
  await sidebarPage();
  const before = await pageSaw(browser);

  await dragAcross(browser, "other", "hold steady");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "the new note's field opens ready to type"
  );
  EventUtils.sendString("check this");
  await keyOn(browser, "KEY_Enter", "the card's field", { shiftKey: true });
  EventUtils.sendString("claim");
  await keyOn(browser, "KEY_Enter", "the card's field");
  await BrowserTestUtils.waitForCondition(
    async () =>
      (await markupNow())[0]?.record.body?.value === "check this\nclaim",
    "Shift+Enter adds a line and Enter saves the note"
  );
  is((await markupNow())[0].todo, "open", "a note is a to-do unless chosen");
  const after = await pageSaw(browser);
  is(after.keys, before.keys, "the page saw none of the typing");
  is(after.pointers, before.pointers, "the page saw none of the drag");
  ok(SvalMarkupUI.isOn(browser), "saving keeps the mode");
  await keyOn(browser, "KEY_Escape", "the page");
  await BrowserTestUtils.waitForCondition(
    () => !SvalMarkupUI.isOn(browser),
    "Esc on the page leaves the mode"
  );
  await BrowserTestUtils.waitForCondition(
    () => !window.SvalSidebar.isOpen,
    "the sidebar goes with the mode"
  );
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_click_pins_a_note_and_follows_no_link() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === MARKUP_PAGE,
    "the page says hello"
  );
  SvalMarkupUI.enter(browser);
  SvalMarkupUI.setTool(browser, "element");
  await sidebarPage();
  const before = await pageSaw(browser);
  // The mode's overlay takes the click, so the link never sees it.
  const link = await rectOf(browser, "away", "Read the full analysis");
  await BrowserTestUtils.synthesizeMouse(
    null,
    (link.left + link.right) / 2,
    (link.top + link.bottom) / 2,
    {},
    browser
  );
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "a click with Element opens a card ready to type"
  );
  const pinnedTo = await SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    return root.querySelector(".note-card .depth-selector")?.textContent;
  });
  ok(pinnedTo, `the card names what it is pinned to: ${pinnedTo}`);
  const cardAt = () =>
    SpecialPowers.spawn(browser, [], () => {
      const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
      const r = root.querySelector(".note-card").getBoundingClientRect();
      return { x: r.left, y: r.top };
    });
  const placed = await cardAt();
  // The far end of the track: the widest stop.
  const end = await SpecialPowers.spawn(browser, [], () => {
    const r = content.windowGlobalChild
      .getActor("SvalMarkup")
      .drawn.querySelector(".note-card .slider")
      .getBoundingClientRect();
    return { x: r.right - 4, y: (r.top + r.bottom) / 2 };
  });
  await BrowserTestUtils.synthesizeMouse(null, end.x, end.y, {}, browser);
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.windowGlobalChild
            .getActor("SvalMarkup")
            .drawn.querySelector(".note-card .slider")
            .getAttribute("aria-valuenow") !== "1"
      ),
    "the slider widens the note"
  );
  Assert.deepEqual(
    await cardAt(),
    placed,
    "widening leaves the card, and the slider under the pointer, in place"
  );
  await clickDrawn(browser, ".note-card .field");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "the field takes the keys again"
  );
  EventUtils.sendString("the link to check");
  await keyOn(browser, "KEY_Enter", "the card's field");
  await BrowserTestUtils.waitForCondition(
    async () => (await markupNow()).length === 1,
    "a note pinned to the link"
  );
  const [pinned] = await markupNow();
  ok(
    pinned.record.target.selector.some(s => s.type === "CssSelector"),
    "it is pinned to an element"
  );
  is(browser.currentURI.spec, MARKUP_PAGE, "the link was not followed");
  is((await pageSaw(browser)).clicks, before.clicks, "the page saw no click");
  await leave(browser);
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

/**
 * The centre of what `selector` matches in the drawn Markup, in the page.
 *
 * @param {Element} browser
 * @param {string} selector
 */
function drawnCentre(browser, selector) {
  return SpecialPowers.spawn(browser, [selector], sel => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    const el = root?.querySelector(sel);
    if (!el || el.closest("[hidden]")) {
      return null;
    }
    const r = el.getBoundingClientRect();
    return { x: (r.left + r.right) / 2, y: (r.top + r.bottom) / 2 };
  });
}

/**
 * Clicks what `selector` matches in the drawn Markup, once it shows.
 *
 * @param {Element} browser
 * @param {string} selector
 */
async function clickDrawn(browser, selector) {
  let at = null;
  await BrowserTestUtils.waitForCondition(
    async () => (at = await drawnCentre(browser, selector)),
    `${selector} shows`
  );
  await BrowserTestUtils.synthesizeMouse(null, at.x, at.y, {}, browser);
}

function cardState(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    const card = root?.querySelector(".note-card");
    if (!card) {
      return null;
    }
    return {
      tail: !card.querySelector(".tail").hidden,
      curve: !!root.querySelector(".lines svg"),
      todoBox: !card.querySelector(".state").hidden,
      saveDisabled: card.querySelector(".save").disabled,
      sendDisabled: card.querySelector(".send").disabled,
      stamped: !!card.querySelector(".edit-row .when").getAttribute("datetime"),
    };
  });
}

add_task(async function a_card_saves_with_save_and_replies_with_send() {
  await removeAll();
  const id = await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "rates fell sharply",
        prefix: "claims that ",
        suffix: " in the",
      },
    ],
    text: "fix this",
    todo: true,
  });
  await store().reply(MARKUP_PAGE, id, { text: "on it" });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.markup.length === 1,
    "the page has its note"
  );
  const eye = document.querySelector("#sval-markup-tab .shown");
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  const sidebarBox = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !sidebarBox.hasAttribute("sval-sliding") &&
      !sidebarBox.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  const element = sidebar.querySelector("sval-choice-option[value=element]");
  await clickOn(element, "the sidebar's Element choice");
  await BrowserTestUtils.waitForCondition(
    () => element.checked && SvalMarkupUI.toolOf(browser) === "element",
    "Element shows chosen and is the tool"
  );
  ok(
    !sidebar.querySelector("sval-choice-option[value=text]").checked,
    "Text shows not chosen"
  );
  ok(
    !sidebar.querySelector("[data-section=todo]").hidden,
    "the to-do is listed under To-dos"
  );

  // The eye hides notes in the mode too.
  ok(BrowserTestUtils.isVisible(eye), "the eye shows in the mode");
  await clickOn(eye, "the eye");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights === 0,
    "the eye hides the note's highlight in the mode"
  );
  await clickOn(eye, "the eye");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights > 0,
    "and shows it again"
  );
  // The eye keeps the focus. A person's click into the page moves it to
  // the page; `clickDrawn`'s click is dispatched inside the page and
  // moves none, so the focus goes there as that click would take it.
  browser.focus();

  await clickDrawn(browser, ".highlight");
  await BrowserTestUtils.waitForCondition(
    async () => (await cardState(browser))?.tail,
    "the card beside its highlight points at it with its tail"
  );
  let state = await cardState(browser);
  ok(!state.curve, "a card with its tail out draws no curve");
  ok(state.todoBox, "a to-do shows its box");
  ok(state.saveDisabled, "Save waits for a change");
  ok(state.sendDisabled, "Send waits for a reply");
  ok(state.stamped, "the note says when it was made");

  await clickDrawn(browser, ".segment[data-kind=comment]");
  await BrowserTestUtils.waitForCondition(
    async () => !(await cardState(browser)).todoBox,
    "choosing Comment takes the to-do's box away"
  );
  ok(!(await cardState(browser)).saveDisabled, "the change can be saved");
  await clickDrawn(browser, ".save");
  await BrowserTestUtils.waitForCondition(
    async () => (await markupNow())[0]?.todo === null,
    "Save makes the to-do a comment"
  );

  await clickDrawn(browser, ".highlight");
  await clickDrawn(browser, ".reply-field");
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(browser, [], () =>
        Services.focus.focusedElement?.matches?.(".reply-field")
      ),
    "the reply field takes the keys"
  );
  EventUtils.sendString("looks right");
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.windowGlobalChild
            .getActor("SvalMarkup")
            .drawn.querySelector(".reply-field").value === "looks right"
      ),
    "the reply is typed"
  );
  await BrowserTestUtils.waitForCondition(
    async () => !(await cardState(browser)).sendDisabled,
    "a reply typed can be sent"
  );
  await clickDrawn(browser, ".send");
  await BrowserTestUtils.waitForCondition(
    async () =>
      (await markupNow())[0]?.replies.some(
        r => r.record.body?.value === "looks right"
      ),
    "Send sends the reply"
  );
  ok(await cardState(browser), "sending a reply keeps the card open");
  const replies = async () => (await markupNow())[0]?.replies.length ?? 0;
  const before = await replies();
  await clickDrawn(browser, ".reply:last-child [data-action=delete-reply]");
  await BrowserTestUtils.waitForCondition(
    async () => (await replies()) === before - 1,
    "a reply's delete button deletes it"
  );

  await leave(browser);
  await clickDrawn(browser, ".marker");
  await BrowserTestUtils.waitForCondition(
    async () => !!(await cardState(browser)),
    "a marker opens its card outside the mode"
  );
  await clickDrawn(browser, ".close");
  await BrowserTestUtils.waitForCondition(
    async () => !(await cardState(browser)),
    "Close closes the card"
  );
  await clickDrawn(browser, ".marker");
  await BrowserTestUtils.waitForCondition(
    async () => !!(await cardState(browser)),
    "the marker opens it again"
  );
  await keyOn(browser, "KEY_Escape", "the page");
  await BrowserTestUtils.waitForCondition(
    async () => !(await cardState(browser)),
    "Esc closes the card outside the mode"
  );
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

add_task(async function the_mode_outlasts_its_sidebar_s_page_loading_again() {
  await removeAll();
  await store().add(MARKUP_PAGE, { text: "a comment" });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.markup.length === 1,
    "the page has its note"
  );
  SvalMarkupUI.enter(browser);
  await sidebarPage();
  const first = window.SvalSidebar.browser.contentDocument;
  window.SvalSidebar.browser.reload();
  await BrowserTestUtils.waitForCondition(
    () => window.SvalSidebar.browser.contentDocument !== first,
    "the sidebar's page loads again"
  );
  await sidebarPage();
  ok(
    SvalMarkupUI.isOn(browser),
    "the sidebar's page loading again keeps the mode"
  );

  // Page note is a tool, and choosing it opens a page note.
  SvalMarkupUI.setTool(browser, "page");
  await BrowserTestUtils.waitForCondition(
    async () => !!(await cardState(browser)),
    "choosing Page note opens a card for the page"
  );

  // Open All shows every note with text open at once.
  await keyOn(browser, "KEY_Escape", "the card's field");
  await SpecialPowers.pushPrefEnv({
    set: [["browser.sval.markup.open", true]],
  });
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.windowGlobalChild
            .getActor("SvalMarkup")
            .drawn.querySelectorAll(".bubble").length === 1
      ),
    "Open All shows the note open"
  );
  await SpecialPowers.popPrefEnv();
  await leave(browser);
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

add_task(async function the_sidebar_showing_is_the_mode() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === MARKUP_PAGE,
    "the page says hello"
  );
  // As a window does on opening, showing the sidebar it last showed.
  await window.SvalSidebar.show("viewMarkupSidebar");
  await sidebarPage();
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the Markup sidebar showing puts the tab in the mode"
  );
  await BrowserTestUtils.waitForCondition(
    async () => !!(await drawnState(browser)),
    "and the page hears it"
  );
  const before = await pageSaw(browser);
  await dragAcross(browser, "claim", "rates fell sharply");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.fieldFocused,
    "its tools work"
  );
  is((await pageSaw(browser)).pointers, before.pointers, "the page saw none");
  window.SvalSidebar.hide();
  await BrowserTestUtils.waitForCondition(
    () => !SvalMarkupUI.isOn(browser),
    "the sidebar closing takes the tab out of the mode"
  );
  BrowserTestUtils.removeTab(tab);
});

add_task(async function the_sidebar_s_switches_show_and_open_notes() {
  await removeAll();
  await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "rates fell sharply",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Source?",
  });
  atTaskEnd(() => {
    Services.prefs.clearUserPref("browser.sval.markup.shown");
    Services.prefs.clearUserPref("browser.sval.markup.open");
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.markup.length === 1,
    "the page has its note"
  );
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  const box = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !box.hasAttribute("sval-sliding") && !box.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  const show = sidebar.querySelector("sval-switch.shown");
  const openAll = sidebar.querySelector("sval-switch.open-all");
  const eye = document.querySelector("#sval-markup-tab .shown");
  ok(show.checked, "Show is on");
  ok(!openAll.checked && !openAll.disabled, "Open All is off, and can be on");

  await clickOn(show.inputEl, "the sidebar's Show switch");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights === 0,
    "Show off hides the note's highlight"
  );
  is(eye.getAttribute("aria-pressed"), "false", "the eye follows");
  ok(openAll.disabled, "Open All waits for notes to show");

  await clickOn(eye, "the eye");
  await BrowserTestUtils.waitForCondition(
    () => show.checked && !openAll.disabled,
    "the switch follows the eye"
  );

  await clickOn(openAll.inputEl, "the sidebar's Open All switch");
  await BrowserTestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        browser,
        [],
        () =>
          content.windowGlobalChild
            .getActor("SvalMarkup")
            .drawn.querySelectorAll(".bubble").length === 1
      ),
    "Open All shows the note open"
  );
  is(
    document
      .querySelector("#sval-markup-tab .open-all")
      .getAttribute("aria-pressed"),
    "true",
    "the tab's Open All follows"
  );
  await leave(browser);
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

add_task(async function the_sidebar_s_title_keeps_to_one_line() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  const box = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !box.hasAttribute("sval-sliding") && !box.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  const title = sidebar.querySelector(".head .title");
  const lines = () => {
    const range = sidebar.createRange();
    range.selectNodeContents(title);
    return range.getClientRects().length;
  };
  const done = sidebar.querySelector(".head [data-action=done]");
  const sidebarWidth = box.style.width;
  atTaskEnd(() => (box.style.width = sidebarWidth));
  for (const width of [200, 400]) {
    box.style.width = `${width}px`;
    await BrowserTestUtils.waitForCondition(
      () => sidebar.body.getBoundingClientRect().width < width,
      `the sidebar is ${width}px wide`
    );
    is(lines(), 1, `the title keeps to one line at ${width}px`);
    const head = sidebar.querySelector(".head").getBoundingClientRect();
    const button = done.getBoundingClientRect();
    sameLength(
      button.right,
      head.right,
      `Done ends where the head does at ${width}px`
    );
  }
  await leave(browser);
  BrowserTestUtils.removeTab(tab);
});

add_task(async function a_done_to_do_leaves_the_page_unless_asked_for() {
  await removeAll();
  const id = await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "rates fell sharply",
        prefix: "claims that ",
        suffix: " in the",
      },
    ],
    text: "fix this",
    todo: true,
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights > 0,
    "the open to-do shows"
  );
  await store().reply(MARKUP_PAGE, id, { status: "done" });
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights === 0,
    "done, it fades off the page"
  );
  const done = sidebar.querySelector("[data-section=done]");
  await BrowserTestUtils.waitForCondition(
    () => !done.hidden && sidebar.querySelector("[data-section=todo]").hidden,
    "the sidebar lists it under Completed To-dos"
  );
  const sidebarBox = document.getElementById("sval-sidebar");
  await BrowserTestUtils.waitForCondition(
    () =>
      !sidebarBox.hasAttribute("sval-sliding") &&
      !sidebarBox.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  await clickOn(done.querySelector(".show-done"), "Completed To-dos' switch");
  await BrowserTestUtils.waitForCondition(
    async () => (await drawnState(browser))?.highlights > 0,
    "Completed To-dos' switch shows it again"
  );
  ok(!done.open, "the switch, in the section's header, leaves it folded");
  Services.prefs.clearUserPref("browser.sval.markup.showDone");
  await leave(browser);
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

/**
 * A change to one page's notes reaches the tabs on that page. A tab on
 * another page keeps the notes it was told of, whether the change names its
 * page, as a write here does, or names none, as a pass's does.
 */
add_task(async function a_change_reaches_only_its_own_page_s_tabs() {
  await removeAll();
  const otherPage = MARKUP_PAGE.replace("example.com", "example.org");
  const shownOn = page =>
    TestUtils.topicObserved(
      PAGE_MARKUP_TOPIC,
      subject => SvalMarkupParent.of(subject)?.page === page
    );
  const opened = [shownOn(MARKUP_PAGE), shownOn(otherPage)];
  const browser = (await openPage(MARKUP_PAGE)).linkedBrowser;
  const other = (await openPage(otherPage)).linkedBrowser;
  await within(Promise.all(opened), 10_000, "both pages' notes shown");
  const toldOf = count =>
    BrowserTestUtils.waitForCondition(
      () => SvalMarkupParent.of(browser).markup.length === count,
      `the page is told of ${count} of its notes`
    );
  const held = SvalMarkupParent.of(other).markup;

  await store().add(MARKUP_PAGE, { text: "only here" });
  await toldOf(1);
  Assert.equal(
    SvalMarkupParent.of(other).markup,
    held,
    "a write to one page tells another page's tab nothing"
  );

  Services.obs.notifyObservers(null, MARKUP_CHANGED_TOPIC);
  await store().add(MARKUP_PAGE, { text: "and this" });
  await toldOf(2);
  Assert.equal(
    SvalMarkupParent.of(other).markup,
    held,
    "a change that names no page tells a tab whose notes are the same nothing"
  );

  // The window's colour changes, as a Workspace's does, with no note
  // changed: each page's cards take it.
  const surface = () =>
    SpecialPowers.spawn(browser, [], () =>
      content.windowGlobalChild
        .getActor("SvalMarkup")
        .drawn?.querySelector(".markup")
        ?.style.getPropertyValue("--ws-surface")
    );
  const rootStyle = document.documentElement.style;
  const before = rootStyle.getPropertyValue("--sval-window-color");
  atTaskEnd(() =>
    before
      ? rootStyle.setProperty("--sval-window-color", before)
      : rootStyle.removeProperty("--sval-window-color")
  );
  rootStyle.setProperty("--sval-window-color", "rgb(120, 30, 90)");
  await BrowserTestUtils.waitForCondition(
    async () => (await surface()) === "rgb(120, 30, 90)",
    "the cards of a tab with no note change take the window's new colour"
  );

  await removeAll();
  BrowserTestUtils.removeTab(gBrowser.getTabForBrowser(other));
  BrowserTestUtils.removeTab(gBrowser.getTabForBrowser(browser));
});

add_task(async function a_page_s_notes_show_again_after_a_reload() {
  await removeAll();
  await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "rates fell sharply",
        prefix: "claims that ",
        suffix: " in the",
      },
    ],
    text: "check the source",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(async () => {
    const state = await drawnState(browser);
    return state?.highlights > 0 && state?.markers === 1 && state?.cards === 0;
  }, "a highlight and a marker, the card folded away");
  await removeAll();
  BrowserTestUtils.removeTab(tab);
});

/**
 * A note pinned to an element names that element alone, and still finds it
 * after the page adds more elements of its kind, as a page loading its
 * images lazily does.
 */
add_task(async function an_element_note_survives_the_page_filling_in() {
  const tab = await openPage(MARKUP_PAGE);
  const found = await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const { describeElement, findElement } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalMarkupAnchors.sys.mjs"
    );
    const doc = content.document;
    const figure = doc.createElement("figure");
    const photo = doc.createElement("img");
    photo.className = "photo";
    figure.append(photo);
    doc.body.append(figure);
    const selectors = describeElement(photo);
    const more = doc.createElement("div");
    for (let i = 0; i < 3; i++) {
      const later = doc.createElement("img");
      later.className = "photo";
      more.append(later);
    }
    doc.body.append(more);
    return {
      same: findElement(doc, selectors) === photo,
      ofItsKind: doc.querySelectorAll(".photo").length,
    };
  });
  Assert.equal(found.ofItsKind, 4, "the page has more of its kind");
  Assert.ok(found.same, "the note still finds its own element");
});

/**
 * The page takes no key in the mode, and a browser shortcut still works
 * there: ⌘F (Ctrl+F) opens Find in page.
 */
add_task(async function find_in_page_opens_in_the_mode() {
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.page === MARKUP_PAGE,
    "the page says hello"
  );
  SvalMarkupUI.enter(browser);
  await sidebarPage();
  browser.focus();
  // Find counts its first openings down in this pref (`startFind`).
  atTaskEnd(() =>
    Services.prefs.clearUserPref("accessibility.typeaheadfind.flashBar")
  );
  const findbar = await gBrowser.getFindBar(tab);
  const opened = BrowserTestUtils.waitForEvent(findbar, "findbaropen");
  await keyOn(browser, "f", "⌘F on the page", { accelKey: true });
  await within(opened, 10_000, "Find in page opening");
  Assert.ok(!findbar.hidden, "Find in page shows");
  findbar.close(true);
  await leave(browser);
});

/**
 * An element's outline is drawn above the page, so it is left out while
 * the page draws something over the element, as an open menu does, and
 * comes back once that goes.
 */
add_task(async function an_outline_leaves_while_the_page_covers_it() {
  await removeAll();
  await store().add(MARKUP_PAGE, {
    selector: [{ type: "CssSelector", value: "#chart" }],
    text: "Redraw",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  const outlines = () =>
    SpecialPowers.spawn(
      browser,
      [],
      () =>
        content.windowGlobalChild
          .getActor("SvalMarkup")
          .drawn?.querySelectorAll(".pinned").length ?? 0
    );
  await BrowserTestUtils.waitForCondition(
    async () => (await outlines()) === 1,
    "the chart is outlined"
  );
  await SpecialPowers.spawn(browser, [], () => {
    const chart = content.document
      .getElementById("chart")
      .getBoundingClientRect();
    const menu = content.document.createElement("div");
    menu.id = "menu";
    Object.assign(menu.style, {
      position: "fixed",
      left: `${chart.left}px`,
      top: `${chart.top}px`,
      width: `${chart.width}px`,
      height: `${chart.height / 2}px`,
      background: "white",
    });
    content.document.body.append(menu);
  });
  await BrowserTestUtils.waitForCondition(
    async () => (await outlines()) === 0,
    "a menu over the chart hides its outline"
  );
  await SpecialPowers.spawn(browser, [], () =>
    content.document.getElementById("menu").remove()
  );
  await BrowserTestUtils.waitForCondition(
    async () => (await outlines()) === 1,
    "the outline comes back once the menu goes"
  );
  // A float over the chart's box, as a page's infobox lies over the
  // paragraphs beside it, is no layer over it.
  await SpecialPowers.spawn(browser, [], () => {
    const chart = content.document.getElementById("chart");
    const float = content.document.createElement("div");
    float.id = "float";
    Object.assign(float.style, {
      float: "left",
      width: "40px",
      height: "40px",
      marginBottom: "-40px",
      background: "white",
    });
    chart.before(float);
  });
  await BrowserTestUtils.waitForCondition(
    async () => (await outlines()) === 1,
    "and a float over the chart's corner leaves it drawn"
  );
  await removeAll();
});

/**
 * A note's card dragged by its head stays where it is let go, and the
 * note keeps the place.
 */
add_task(async function a_dragged_card_stays_where_it_is_let_go() {
  await removeAll();
  const id = await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "hold steady",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Move me",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.markup.length === 1,
    "the note is shown"
  );
  SvalMarkupParent.of(browser).sendAsyncMessage("Markup:Reveal", { id });
  const cardBox = () =>
    SpecialPowers.spawn(browser, [], () => {
      const card = content.windowGlobalChild
        .getActor("SvalMarkup")
        .drawn?.querySelector(".note-card");
      const head = card?.querySelector(".author")?.getBoundingClientRect();
      const box = card?.getBoundingClientRect();
      return box && head
        ? { left: box.left, top: box.top, x: head.left + 2, y: head.top + 4 }
        : null;
    });
  await BrowserTestUtils.waitForCondition(
    async () => !!(await cardBox()),
    "the card opens"
  );
  const before = await cardBox();
  const move = (x, y, type, buttons = 1) =>
    BrowserTestUtils.synthesizeMouse(null, x, y, { type, buttons }, browser);
  await move(before.x, before.y, "mousedown");
  for (let step = 1; step <= 5; step++) {
    await move(before.x + step * 12, before.y + step * 10, "mousemove");
  }
  await move(before.x + 60, before.y + 50, "mouseup", 0);
  await BrowserTestUtils.waitForCondition(
    async () => (await store().markup(MARKUP_PAGE))[0]?.offset,
    "the note keeps its card's place"
  );
  // A frame for anything that would put the card back.
  await BrowserTestUtils.waitForCondition(async () => {
    const after = await cardBox();
    return lengthsMatch(after.left, before.left + 60);
  }, "the card stays where it was let go");
  await removeAll();
});

/** Two notes on one line have tabs one under the other, never overlapping. */
add_task(async function tabs_on_one_line_stack() {
  await removeAll();
  const quote = exact => [
    { type: "TextQuoteSelector", exact, prefix: "", suffix: "" },
  ];
  await store().add(MARKUP_PAGE, {
    selector: quote("rates fell"),
    text: "One",
  });
  await store().add(MARKUP_PAGE, {
    selector: quote("second half"),
    text: "Two",
  });
  const tab = await openPage(MARKUP_PAGE);
  const tops = () =>
    SpecialPowers.spawn(tab.linkedBrowser, [], () =>
      [
        ...(content.windowGlobalChild
          .getActor("SvalMarkup")
          .drawn?.querySelectorAll(".marker") ?? []),
      ].map(m => {
        const box = m.getBoundingClientRect();
        return { top: box.top, bottom: box.bottom };
      })
    );
  await BrowserTestUtils.waitForCondition(
    async () => (await tops()).length === 2,
    "both tabs drawn"
  );
  const [first, second] = (await tops()).sort((a, b) => a.top - b.top);
  Assert.lessOrEqual(
    first.bottom,
    second.top,
    "the second sits under the first"
  );
  await removeAll();
});

/** The pointer on a tab shows its note, who wrote it and when. */
add_task(async function a_tab_shows_its_note_on_hover() {
  await removeAll();
  await store().add(MARKUP_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "hold steady",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Source?",
  });
  const tab = await openPage(MARKUP_PAGE);
  const browser = tab.linkedBrowser;
  const marker = () =>
    SpecialPowers.spawn(browser, [], () => {
      const box = content.windowGlobalChild
        .getActor("SvalMarkup")
        .drawn?.querySelector(".marker")
        ?.getBoundingClientRect();
      return box
        ? { x: box.left + box.width / 2, y: box.top + box.height / 2 }
        : null;
    });
  await BrowserTestUtils.waitForCondition(
    async () => !!(await marker()),
    "the tab is drawn"
  );
  const at = await marker();
  await BrowserTestUtils.synthesizeMouse(
    null,
    at.x,
    at.y,
    { type: "mousemove" },
    browser
  );
  const tip = () =>
    SpecialPowers.spawn(browser, [], () => {
      const el = content.windowGlobalChild
        .getActor("SvalMarkup")
        .drawn?.querySelector(".tip");
      return el
        ? {
            said: el.querySelector(".said").textContent,
            by: !!el.querySelector(".by").textContent,
            when: el.querySelector(".when").getAttribute("datetime"),
          }
        : null;
    });
  await BrowserTestUtils.waitForCondition(
    async () => !!(await tip()),
    "the tip shows"
  );
  const shown = await tip();
  Assert.equal(shown.said, "Source?", "what the note says");
  Assert.ok(shown.by, "who wrote it");
  Assert.ok(shown.when, "and when");

  // As the pointer comes onto the tab, Gecko sends the page's element a
  // `mouseout`, after the `mousemove` as often as before it.
  const out = (x, y) =>
    SpecialPowers.spawn(browser, [x, y], (clientX, clientY) => {
      content.document.body.dispatchEvent(
        new content.MouseEvent("mouseout", { bubbles: true, clientX, clientY })
      );
    });
  await out(at.x, at.y);
  Assert.ok(await tip(), "the tip stays while the pointer is on its tab");
  await out(at.x + 200, at.y + 200);
  Assert.ok(!(await tip()), "and goes once the pointer is off it");
  await removeAll();
});
