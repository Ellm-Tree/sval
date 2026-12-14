/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

// A `.sval` file opens its page with its notes, as a link does.
//
// Share Markup (markup spec §7.1) copies a link that brings the page's
// notes back, with a text directive even for notes on elements alone, and
// a page with too many for a link shares a file of W3C annotations.
//
// Opening a link with Markup Notes in it (markup spec §7.2): its notes show
// in the mode, marked as shared and saved nowhere until Keep; a note
// removed first is not kept; a note of the user's own keeps the user's
// version, and the link's replies join its thread; and a link whose text
// the page lacks shows nothing, since Gecko applied none of it.

const { SvalMarkupUI } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
);
const { SvalMarkupStore, AUTHOR_PREF, currentAuthor } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMarkup.sys.mjs"
  );
const { SvalMarkupParent, PAGE_MARKUP_TOPIC } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs"
);
const { pack, MAX_LINK, MAX_NOTES, MAX_REPLIES, shareFile } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs"
  );

const NOTES_PAGE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_markup.html";

/** Someone else, as their links name them. */
const FRIEND = {
  id: "urn:uuid:11111111-1111-4111-8111-111111111111",
  type: "Person",
  nickname: "POLAR SKYWATCHER",
  "sval:seed": 1643288786,
};

const store = () => SvalMarkupStore.instance;

add_setup(async function () {
  await store().removeAll(NOTES_PAGE);
  registerCleanupFunction(() => {
    Services.prefs.clearUserPref(AUTHOR_PREF);
    return within(store().removeAll(NOTES_PAGE), 10_000, "the notes' removal");
  });
});

/**
 * A note as the store reads one, quoting `exact` on the test page.
 *
 * @param {string} id
 * @param {string} exact
 * @param {string} text
 * @param {object} [creator]
 * @returns {object}
 */
function note(id, exact, text, creator = FRIEND) {
  const at = new Date().toISOString();
  return {
    id,
    offset: null,
    record: {
      id: `urn:uuid:${id}`,
      type: "Annotation",
      created: at,
      modified: at,
      creator,
      motivation: "commenting",
      body: { type: "TextualBody", format: "text/plain", value: text },
      target: {
        source: NOTES_PAGE,
        selector: [
          { type: "TextQuoteSelector", exact, prefix: "", suffix: "" },
        ],
      },
    },
    replies: [],
  };
}

/**
 * The test page's address carrying `markup` and a text directive for
 * `text`.
 *
 * @param {object[]} markup
 * @param {string} [text]
 * @returns {Promise<string>}
 */
async function linkTo(markup, text = "rates fell sharply") {
  return `${NOTES_PAGE}#:~:text=${encodeURIComponent(text)}&sval=${await pack(markup)}`;
}

/** The Markup sidebar's page, once it shows in this window. */
async function sidebarPage() {
  await BrowserTestUtils.waitForCondition(
    () =>
      window.SvalSidebar.isOpen &&
      window.SvalSidebar.currentID === "viewMarkupSidebar" &&
      window.SvalSidebar.browser.contentDocument?.readyState === "complete",
    "the Markup sidebar shows"
  );
  const box = document.getElementById("sval-sidebar");
  // A click lands where the sidebar stands once it has slid in.
  await BrowserTestUtils.waitForCondition(
    () =>
      !box.hasAttribute("sval-sliding") && !box.hasAttribute("sval-collapsed"),
    "the sidebar finished sliding in"
  );
  return window.SvalSidebar.browser.contentDocument;
}

/**
 * Leaves the mode and waits for the sidebar to go.
 *
 * @param {Element} browser
 */
async function leave(browser) {
  // A link's notes open the mode as the page loads, and it is on, to be
  // left, once its sidebar has shown.
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the page in the mode"
  );
  SvalMarkupUI.exit(browser);
  await BrowserTestUtils.waitForCondition(
    () => !window.SvalSidebar.isOpen,
    "the Markup sidebar goes with the mode"
  );
}

/**
 * Waits for the page in `browser` to show `count` notes from its link.
 *
 * @param {Element} browser
 * @param {number} count
 */
function sharedShown(browser, count) {
  return BrowserTestUtils.waitForCondition(
    () => SvalMarkupParent.of(browser)?.shared.length === count,
    `the page shows ${count} notes from its link`
  );
}

/**
 * Opens `url` in a new tab and waits until its page has shown its notes
 * for the first time, its link's included.
 *
 * @param {string} url
 * @returns {Promise<Element>} the tab's browser.
 */
async function openAndShow(url) {
  const shown = TestUtils.topicObserved(
    PAGE_MARKUP_TOPIC,
    subject => SvalMarkupParent.of(subject)?.page === NOTES_PAGE
  );
  const { linkedBrowser } = await openPage(url);
  await within(shown, 10_000, "the page's notes shown");
  return linkedBrowser;
}

const A = "33333333-3333-4333-8333-333333333333";
const B = "44444444-4444-4444-8444-444444444444";

add_task(async function a_links_notes_show_and_keep_saves_them() {
  const link = await linkTo([
    note(A, "rates fell sharply", "Source?"),
    note(B, "hold steady", "Really?"),
  ]);
  const browser = await openAndShow(link);
  await sharedShown(browser, 2);
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the page is in the mode"
  );
  Assert.deepEqual(
    await store().markup(NOTES_PAGE),
    [],
    "nothing is saved yet"
  );

  const doc = await sidebarPage();
  const section = doc.querySelector(".shared");
  await BrowserTestUtils.waitForCondition(
    () => !section.hidden && section.querySelectorAll("li").length === 2,
    "the sidebar lists the link's notes"
  );
  const markers = await SpecialPowers.spawn(browser, [], () =>
    [
      ...content.windowGlobalChild
        .getActor("SvalMarkup")
        .drawn.querySelectorAll(".marker"),
    ].map(m => m.hasAttribute("data-shared"))
  );
  Assert.deepEqual(markers, [true, true], "each marked as shared");
  Assert.equal(
    await SpecialPowers.spawn(
      browser,
      [],
      () => content.document.fragmentDirective.getTextDirectiveRanges().length
    ),
    0,
    "the browser's own highlights of the link's text are taken away"
  );

  // One goes before the rest are kept.
  await clickOn(
    section.querySelector(`li[data-id="${B}"] [data-action=remove]`),
    "the second note's Delete"
  );
  await sharedShown(browser, 1);
  await clickOn(section.querySelector("[data-action=keep]"), "Keep");
  await sharedShown(browser, 0);
  const kept = await store().markup(NOTES_PAGE);
  Assert.deepEqual(
    kept.map(n => n.id),
    [A],
    "Keep saves the notes left"
  );
  Assert.ok(kept[0].record["sval:shared"], "still marked as shared");
  Assert.ok(!kept[0].own, "and as someone else's");
  Assert.deepEqual(kept[0].record.creator, FRIEND);
  await leave(browser);
  await store().removeAll(NOTES_PAGE);
});

add_task(async function a_note_of_the_users_own_keeps_their_version() {
  const mine = await store().add(NOTES_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "hold steady",
        prefix: "",
        suffix: "",
      },
    ],
    text: "My version",
  });
  const [saved] = await store().markup(NOTES_PAGE);
  const echoed = note(
    mine,
    "hold steady",
    "Changed in the link",
    saved.record.creator
  );
  echoed.record.modified = new Date(Date.now() + 60_000).toISOString();
  echoed.replies = [
    {
      id: B,
      record: {
        ...note(B, "x", "A reply", FRIEND).record,
        motivation: "replying",
        target: `urn:uuid:${mine}`,
      },
    },
  ];
  const browser = await openAndShow(await linkTo([echoed]));
  const [shown] = SvalMarkupParent.of(browser).markup;
  Assert.equal(
    shown.record.body.value,
    "My version",
    "a note the page holds shows as the page holds it"
  );
  Assert.deepEqual(
    shown.replies.map(r => [r.id, !!r.fromLink]),
    [[B, true]],
    "with the reply the link adds"
  );
  await SvalMarkupParent.of(browser).write("Markup:Keep", {});
  const [after] = await store().markup(NOTES_PAGE);
  Assert.equal(after.record.body.value, "My version", "the user's text stays");
  Assert.deepEqual(
    after.replies.map(r => r.id),
    [B],
    "and the link's reply joins its thread"
  );
  await leave(browser);
  await store().removeAll(NOTES_PAGE);
});

add_task(async function a_link_to_the_page_shown_shows_its_notes() {
  const browser = await openAndShow(NOTES_PAGE);
  const link = await linkTo([note(A, "rates fell sharply", "Source?")]);
  // Only the fragment changes, so the page stays and no new one says hello.
  BrowserTestUtils.startLoadingURIString(browser, link);
  await sharedShown(browser, 1);
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the page is in the mode"
  );

  // The page puts other notes in its own address, which applies no text
  // directive of its own.
  const planted = await linkTo([note(B, "hold steady", "Call us now")]);
  const changed = BrowserTestUtils.waitForLocationChange(gBrowser, planted);
  await SpecialPowers.spawn(browser, [planted], url =>
    content.history.pushState(null, "", url)
  );
  await within(changed, 10_000, "the page's own change of address");
  await within(store().whenIdle(), 10_000, "the store's reads");
  Assert.deepEqual(
    SvalMarkupParent.of(browser).shared.map(n => n.id),
    [A],
    "the page's own address brings no notes"
  );
  await leave(browser);
});

add_task(async function a_held_note_in_the_link_moves_as_the_page_holds_it() {
  const mine = await store().add(NOTES_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "hold steady",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Mine",
  });
  const [saved] = await store().markup(NOTES_PAGE);
  const browser = await openAndShow(
    await linkTo([note(mine, "hold steady", "Mine", saved.record.creator)])
  );
  await SvalMarkupParent.of(browser).write("Markup:Move", {
    id: mine,
    offset: { x: 40, y: 30 },
  });
  const [moved] = await store().markup(NOTES_PAGE);
  Assert.deepEqual(moved.offset, { x: 40, y: 30 }, "the page's note moves");
  await store().removeAll(NOTES_PAGE);
});

add_task(async function a_page_opened_with_highlights_plants_no_notes() {
  // A plain highlight link, with no notes in it.
  const browser = await openAndShow(
    `${NOTES_PAGE}#:~:text=${encodeURIComponent("rates fell sharply")}`
  );
  const planted = await linkTo([note(B, "hold steady", "Call us now")]);
  const changed = BrowserTestUtils.waitForLocationChange(gBrowser, planted);
  await SpecialPowers.spawn(browser, [planted], url =>
    content.history.pushState(null, "", url)
  );
  await within(changed, 10_000, "the page's own change of address");
  await within(store().whenIdle(), 10_000, "the store's reads");
  Assert.equal(
    SvalMarkupParent.of(browser).shared.length,
    0,
    "the highlights it opened with don't vouch for notes it adds"
  );
});

add_task(async function a_link_that_claims_the_user_wrote_it_is_not_theirs() {
  // Every link the user shares names their author id, so anyone can copy it.
  const forged = note(A, "rates fell sharply", "Call us now", currentAuthor());
  const browser = await openAndShow(await linkTo([forged]));
  await sharedShown(browser, 1);
  Assert.ok(!SvalMarkupParent.of(browser).shared[0].own, "shown as another's");
  await SvalMarkupParent.of(browser).write("Markup:Keep", {});
  const [kept] = await store().markup(NOTES_PAGE);
  Assert.ok(!kept.own, "and kept as another's");
  Assert.ok(
    !(await store().setText(NOTES_PAGE, A, "Edited")),
    "so its text stays its author's"
  );
  await leave(browser);
  await store().removeAll(NOTES_PAGE);
});

add_task(async function a_links_notes_stay_out_of_history() {
  const { PlacesTestUtils } = ChromeUtils.importESModule(
    "resource://testing-common/PlacesTestUtils.sys.mjs"
  );
  const link = await linkTo([note(A, "rates fell sharply", "Between us")]);
  const visited = PlacesTestUtils.waitForNotification("page-visited", events =>
    events.some(event => event.url.startsWith(NOTES_PAGE))
  );
  const browser = await openAndShow(link);
  const events = await within(visited, 10_000, "the page's visit");
  const urls = events
    .map(event => event.url)
    .filter(url => url.startsWith(NOTES_PAGE));
  Assert.ok(
    urls.every(url => !url.includes(":~:")),
    "History records the page without the link's notes"
  );
  await leave(browser);
});

add_task(async function a_link_whose_text_the_page_lacks_shows_nothing() {
  const link = await linkTo(
    [note(A, "rates fell sharply", "Source?")],
    "words this page never had"
  );
  const browser = await openAndShow(link);
  Assert.equal(SvalMarkupParent.of(browser).shared.length, 0);
});

/**
 * Clicks the Markup tab's Share, and waits for the link it copies and the
 * confirmation, which it then closes.
 *
 * @returns {Promise<string>} the link.
 */
async function shareFromTab() {
  const panel = () => document.getElementById("confirmation-hint");
  const shown = BrowserTestUtils.waitForEvent(
    window,
    "popupshown",
    false,
    event => event.target.id === "confirmation-hint"
  );
  const share = document.querySelector("#sval-markup-tab .share");
  await within(
    SimpleTest.promiseClipboardChange(
      text => text.includes(":~:"),
      () => clickOn(share, "the Markup tab's Share")
    ),
    10_000,
    "the link on the clipboard"
  );
  await within(shown, 10_000, "the confirmation");
  const hidden = BrowserTestUtils.waitForPopupEvent(panel(), "hidden");
  panel().hidePopup();
  await within(hidden, 10_000, "the confirmation closing");
  return SpecialPowers.getClipboardData("text/plain");
}

add_task(async function share_copies_a_link_that_brings_the_notes_back() {
  const quote = exact => [
    { type: "TextQuoteSelector", exact, prefix: "", suffix: "" },
  ];
  const ids = [
    await store().add(NOTES_PAGE, {
      selector: quote("rates fell"),
      text: "Source?",
    }),
    await store().add(NOTES_PAGE, {
      selector: [{ type: "CssSelector", value: "#chart" }],
      text: "Redraw",
      todo: true,
    }),
    await store().add(NOTES_PAGE, { text: "Read later" }),
  ];
  await openAndShow(NOTES_PAGE);
  const link = await shareFromTab();
  Assert.ok(link.startsWith(`${NOTES_PAGE}#:~:text=`), "a text directive");
  Assert.ok(link.includes("&sval="), "and the notes");
  Assert.lessOrEqual(link.length, MAX_LINK);

  await store().removeAll(NOTES_PAGE);
  const browser = await openAndShow(link);
  await sharedShown(browser, 3);
  Assert.deepEqual(
    SvalMarkupParent.of(browser)
      .shared.map(n => n.id)
      .sort(),
    ids.sort(),
    "the link brings every note back"
  );
  await leave(browser);
});

add_task(async function notes_on_elements_alone_still_point_at_text() {
  await store().add(NOTES_PAGE, {
    selector: [{ type: "CssSelector", value: "#chart" }],
    text: "Redraw",
  });
  await openAndShow(NOTES_PAGE);
  const link = await shareFromTab();
  Assert.ok(
    link.includes(":~:text="),
    "a text directive for the text before the pin"
  );
  await store().removeAll(NOTES_PAGE);
  const browser = await openAndShow(link);
  await sharedShown(browser, 1);
  await leave(browser);
});

add_task(async function too_many_notes_for_a_link_share_a_file() {
  // Text that deflating can't shrink: what it says is random.
  const random = () =>
    Array.from({ length: 5 }, () => crypto.randomUUID()).join(" ");
  for (let i = 0; i < 30; i++) {
    await store().add(NOTES_PAGE, {
      selector: [
        {
          type: "TextQuoteSelector",
          exact: "hold steady",
          prefix: "",
          suffix: "",
        },
      ],
      text: random(),
    });
  }
  const browser = await openAndShow(NOTES_PAGE);
  const shared = await SvalMarkupParent.of(browser).share();
  Assert.ok(!shared.url, "no link");
  const file = JSON.parse(shared.file);
  Assert.equal(file.type, "AnnotationCollection");
  Assert.equal(file.first.items.length, 30, "every note, as W3C annotations");
  Assert.equal(file.first.items[0].target.source, NOTES_PAGE);
  await store().removeAll(NOTES_PAGE);
});

/**
 * Clicks `button` and waits for the message that the page has too many
 * notes to share, which it then closes.
 *
 * @param {Element} button
 * @param {string} what The button, for a failure.
 */
async function saysTooMany(button, what) {
  const shown = BrowserTestUtils.waitForEvent(
    window,
    "popupshown",
    false,
    event => event.target.id === "confirmation-hint"
  );
  await clickOn(button, what);
  const { target: panel } = await within(shown, 10_000, `${what}'s message`);
  Assert.equal(
    panel.getAttribute("data-message-id"),
    "markup-share-too-many",
    `${what} says the page has too many notes`
  );
  const limits = document.getElementById("confirmation-hint-description");
  Assert.ok(!limits.hidden, "with the limits under it");
  Assert.deepEqual(
    document.l10n.getAttributes(limits),
    {
      id: "markup-share-too-many-limits",
      args: { notes: MAX_NOTES, replies: MAX_REPLIES },
    },
    "which are the format's own"
  );
  const hidden = BrowserTestUtils.waitForPopupEvent(panel, "hidden");
  panel.hidePopup();
  await within(hidden, 10_000, "the message closing");
}

add_task(async function too_many_notes_share_nothing_and_say_so() {
  const MockFilePicker = SpecialPowers.MockFilePicker;
  MockFilePicker.init(window.browsingContext);
  atTaskEnd(() => MockFilePicker.cleanup());
  let asked = false;
  MockFilePicker.showCallback = () => {
    asked = true;
  };
  MockFilePicker.returnValue = MockFilePicker.returnCancel;

  atTaskEnd(() =>
    within(store().removeAll(NOTES_PAGE), 10_000, "the notes' removal")
  );
  await store().keep(
    NOTES_PAGE,
    Array.from({ length: MAX_NOTES + 1 }, () =>
      note(crypto.randomUUID(), "hold steady", "Really?")
    )
  );
  const browser = await openAndShow(NOTES_PAGE);
  const before = "what the clipboard held";
  await within(
    SimpleTest.promiseClipboardChange(before, () =>
      SpecialPowers.clipboardCopyString(before)
    ),
    10_000,
    "the clipboard set"
  );

  await saysTooMany(
    document.querySelector("#sval-markup-tab .share"),
    "the Markup tab's Share"
  );
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  await saysTooMany(sidebar.querySelector(".share"), "the sidebar's Share");
  await saysTooMany(
    sidebar.querySelector(".save"),
    "the sidebar's Save Markup Notes as a File"
  );

  Assert.equal(
    SpecialPowers.getClipboardData("text/plain"),
    before,
    "no link was copied"
  );
  Assert.ok(!asked, "and no file was offered");
  await leave(browser);
});

add_task(async function save_as_a_file_saves_notes_a_link_could_carry() {
  const { tempPath } = ChromeUtils.importESModule(
    "resource://testing-common/SvalTestTemp.sys.mjs"
  ).SvalTestTemp;
  const path = tempPath("sval-saved", ".sval");
  const MockFilePicker = SpecialPowers.MockFilePicker;
  MockFilePicker.init(window.browsingContext);
  atTaskEnd(() => MockFilePicker.cleanup());
  let named;
  MockFilePicker.showCallback = picker => {
    named = picker.defaultString;
  };
  const { FileUtils } = ChromeUtils.importESModule(
    "resource://gre/modules/FileUtils.sys.mjs"
  );
  MockFilePicker.setFiles([new FileUtils.File(path)]);
  MockFilePicker.returnValue = MockFilePicker.returnOK;

  await store().add(NOTES_PAGE, {
    selector: [
      {
        type: "TextQuoteSelector",
        exact: "rates fell",
        prefix: "",
        suffix: "",
      },
    ],
    text: "Source?",
  });
  const browser = await openAndShow(NOTES_PAGE);
  Assert.ok(
    (await SvalMarkupParent.of(browser).share()).url,
    "a note Share puts in a link"
  );
  SvalMarkupUI.enter(browser);
  const sidebar = await sidebarPage();
  await clickOn(
    sidebar.querySelector(".save"),
    "the sidebar's Save Markup Notes as a File"
  );
  // The file is whole once it reads as JSON.
  let file;
  await BrowserTestUtils.waitForCondition(async () => {
    try {
      file = JSON.parse(await IOUtils.readUTF8(path));
      return true;
    } catch {
      return false;
    }
  }, "the file written");
  Assert.ok(
    named.endsWith(" - Markup Notes.sval"),
    "a .sval file, named for the page's notes"
  );
  Assert.equal(file.first.items.length, 1, "the page's note");
  Assert.equal(file.first.items[0].target.source, NOTES_PAGE);
  await leave(browser);
  await store().removeAll(NOTES_PAGE);
});

add_task(async function a_markup_file_opens_its_page_with_its_notes() {
  const { tempPath } = ChromeUtils.importESModule(
    "resource://testing-common/SvalTestTemp.sys.mjs"
  ).SvalTestTemp;
  const path = tempPath("sval-shared", ".sval");
  await IOUtils.writeUTF8(
    path,
    shareFile([
      note(A, "rates fell sharply", "Source?"),
      note(B, "hold steady", "Really?"),
    ])
  );
  const shown = TestUtils.topicObserved(
    PAGE_MARKUP_TOPIC,
    subject => SvalMarkupParent.of(subject)?.shared.length === 2
  );
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      PathUtils.toFileURI(path),
      false
    ),
    10_000,
    "a tab opening the file"
  );
  await within(shown, 10_000, "the file's notes shown on its page");
  const browser = tab.linkedBrowser;
  Assert.equal(SvalMarkupParent.of(browser).page, NOTES_PAGE, "its page");
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the page is in the mode"
  );
  Assert.deepEqual(await store().markup(NOTES_PAGE), [], "saved nowhere");
  await leave(browser);
});
