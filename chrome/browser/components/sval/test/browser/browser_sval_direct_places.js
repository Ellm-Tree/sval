/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Picking up where the user was reading (direct sync spec §6.2): a tab the
 * user comes to scrolls to where another device read it since, once, and
 * says so with Go Back. Where a tab is read here goes to the other devices.
 * The run direct sync holds is stood in for by one that keeps what it sends.
 */

const { SvalDirectPlaces, PLACES_PREF } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs"
);

const { TabStateFlusher } = ChromeUtils.importESModule(
  "resource:///modules/sessionstore/TabStateFlusher.sys.mjs"
);

const OWN = "aa".repeat(16);
const OTHER = "bb".repeat(16);

/** A page taller than any window, in numbered paragraphs. */
const LONG_PAGE =
  "https://example.com/document-builder.sjs?html=" +
  encodeURIComponent(
    Array.from(
      { length: 20 },
      (_, n) => `<p style="height:600px;margin:0">Paragraph number ${n}.</p>`
    ).join("")
  );

/** Another page of the same kind. */
const NEXT_PAGE = `${LONG_PAGE}%3C!--next--%3E`;

/** @returns {object[]} What this device sends, as the run is handed it. */
function attached() {
  const sent = [];
  SvalDirectPlaces.attach({ own: OWN, send: places => sent.push(...places) });
  atTaskEnd(() => SvalDirectPlaces.attach(null));
  return sent;
}

/** Waits for what the panel has queued. */
function settled() {
  return within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
}

/**
 * A long page's tab, with another tab in front of it.
 *
 * @returns {Promise<{tab: object, id: string, front: object}>}
 */
async function longTabBehind() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, LONG_PAGE),
    20_000,
    "the long page loading"
  );
  await settled();
  const id = SvalPanel.observer.nodeIdFor(tab);
  const front = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    20_000,
    "a tab in front"
  );
  await settled();
  atTaskEnd(() => {
    BrowserTestUtils.removeTab(front);
    BrowserTestUtils.removeTab(tab);
  });
  return { tab, id, front };
}

/**
 * A place another device read paragraph `n` of the long page at.
 *
 * @param {string} id
 * @param {number} n
 * @param {object} [more]
 */
function placeAt(id, n, more = {}) {
  return {
    tab: id,
    url: LONG_PAGE,
    at: n / 20,
    quote: { exact: `Paragraph number ${n}.`, prefix: "", suffix: "" },
    device: OTHER,
    age: 0,
    ...more,
  };
}

/** @returns {Promise<number>} The first paragraph on screen. */
function firstParagraph() {
  return SpecialPowers.spawn(gBrowser.selectedBrowser, [], () =>
    [...content.document.querySelectorAll("p")].findIndex(
      p => p.getBoundingClientRect().bottom > 2
    )
  );
}

/**
 * Waits until paragraph `n` is the first on screen.
 *
 * @param {number} n
 * @param {string} what
 */
async function reading(n, what) {
  let first = null;
  await TestUtils.waitForCondition(async () => {
    first = await firstParagraph();
    return first === n;
  }, what).catch(() => {});
  Assert.equal(first, n, what);
}

/** @returns {?Element} The picked-up message over the page in front. */
function message() {
  return gBrowser.selectedBrowser.parentNode.querySelector(
    ".sval-page-message"
  );
}

add_task(async function test_a_tab_comes_to_where_another_device_read_it() {
  attached();
  const { tab, id } = await longTabBehind();
  Assert.deepEqual(
    SvalDirectPlaces.take([placeAt(id, 7)]).map(place => place.tab),
    [id],
    "a newer place is passed on"
  );
  Assert.deepEqual(
    SvalDirectPlaces.take([placeAt(id, 7)]),
    [],
    "the same place, come back younger by another device, is not passed on"
  );
  await selectTab(tab);
  await reading(7, "the page is where the other device was reading");
  await TestUtils.waitForCondition(message, "the page says it moved");
  await TestUtils.waitForCondition(
    () => message()?.dataset.exact === "true",
    "the message says the page is at the place"
  );
  Assert.equal(
    message().dataset.device,
    OTHER,
    "the message names the device the place came from"
  );

  info("Go Back returns to this device's own place.");
  await clickOn(message().querySelector(".sval-undo-button"), "Go Back");
  await reading(0, "the page is back where it was here");
  Assert.ok(!message(), "the message goes");

  info("The place is used up: coming back leaves the page alone.");
  await selectTab(gBrowser.tabs.at(-1));
  await selectTab(tab);
  Assert.ok(!message(), "nothing says it moved");
  Assert.equal(await firstParagraph(), 0, "the page stays where it is");
});

add_task(async function test_hidden_text_comes_to_the_text_before_it() {
  attached();
  const { tab, id } = await longTabBehind();
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const paragraphs = content.document.querySelectorAll("p");
    for (const n of [8, 9, 10]) {
      paragraphs[n].style.display = "none";
    }
  });
  SvalDirectPlaces.take([placeAt(id, 10, { at: 0.9 })]);
  await selectTab(tab);
  await reading(7, "the page is at the last text shown before the place");
  await TestUtils.waitForCondition(
    () => message()?.dataset.exact === "false",
    "the message says the page is near the place"
  );
});

add_task(async function test_a_tab_read_elsewhere_while_in_front_waits() {
  attached();
  const { tab, id, front } = await longTabBehind();
  await selectTab(tab);
  SvalDirectPlaces.take([placeAt(id, 9)]);
  Assert.ok(!message(), "nothing says it moved");
  Assert.equal(await firstParagraph(), 0, "a tab on screen never moves");
  info("Leaving the tab is no use of it.");
  await selectTab(front);
  await selectTab(tab);
  await reading(9, "the page is where the other device was reading");
});

add_task(async function test_a_tab_used_since_stays() {
  attached();
  const { tab, id, front } = await longTabBehind();
  await selectTab(tab);
  SvalDirectPlaces.take([placeAt(id, 9)]);
  SvalDirectPlaces.use(tab.linkedBrowser);
  await selectTab(front);
  await selectTab(tab);
  Assert.ok(!message(), "nothing says it moved");
  Assert.equal(await firstParagraph(), 0, "the page stays where it is");
});

add_task(async function test_a_place_older_than_this_devices_use_is_left() {
  attached();
  const { tab, id } = await longTabBehind();
  SvalDirectPlaces.take([placeAt(id, 9, { age: 600_000 })]);
  await selectTab(tab);
  Assert.ok(!message(), "nothing says it moved");
  Assert.equal(await firstParagraph(), 0, "the page stays where it is");
});

add_task(async function test_the_same_place_read_again_is_a_new_reading() {
  attached();
  const { tab, id, front } = await longTabBehind();
  const top = age => ({ ...placeAt(id, 0, { age }), quote: undefined });
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelectorAll("p")[7].scrollIntoView()
  );
  info("The other device is at the top while this one has the tab in front.");
  SvalDirectPlaces.take([top(60_000)]);
  await selectTab(tab);
  await selectTab(front);
  info("It comes back to the top once this device has left the tab.");
  SvalDirectPlaces.take([top(0)]);
  await selectTab(tab);
  await reading(0, "the page is at the top, as on the other device");
});

add_task(async function test_an_unloaded_tab_comes_back_at_the_place() {
  attached();
  const { tab, id } = await longTabBehind();
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelectorAll("p")[14].scrollIntoView()
  );
  await within(
    TabStateFlusher.flush(tab.linkedBrowser),
    10_000,
    "this device's own place being kept"
  );
  Assert.ok(gBrowser.discardBrowser(tab, true), "the tab unloads");
  SvalDirectPlaces.take([placeAt(id, 7)]);
  const restored = BrowserTestUtils.waitForEvent(tab, "SSTabRestored");
  await selectTab(tab);
  await within(restored, 20_000, "the tab coming back");
  await reading(7, "the page is where the other device was reading");
  await clickOn(message().querySelector(".sval-undo-button"), "Go Back");
  await reading(14, "Go Back returns to this device's own place");
});

add_task(async function test_a_tab_goes_to_the_page_read_elsewhere() {
  const sent = attached();
  const { tab, id } = await longTabBehind();
  sent.length = 0;
  SvalDirectPlaces.take([placeAt(id, 9, { url: NEXT_PAGE })]);
  await selectTab(tab);
  await pageReady(tab.linkedBrowser, NEXT_PAGE);
  await reading(9, "the page is where the other device was reading");
  Assert.deepEqual(sent, [], "a page Sval opened sends no place");
  await clickOn(message().querySelector(".sval-undo-button"), "Go Back");
  await pageReady(tab.linkedBrowser, LONG_PAGE);
  await reading(0, "and to its place there");
});

add_task(async function test_an_unloaded_tab_goes_to_the_page_read_elsewhere() {
  attached();
  const { tab, id } = await longTabBehind();
  Assert.ok(gBrowser.discardBrowser(tab, true), "the tab unloads");
  SvalDirectPlaces.take([placeAt(id, 9, { url: NEXT_PAGE })]);
  await selectTab(tab);
  await pageReady(tab.linkedBrowser, NEXT_PAGE);
  await reading(9, "the page is where the other device was reading");
});

add_task(async function test_a_tab_with_typed_text_stays_on_its_page() {
  attached();
  const { tab, id } = await longTabBehind();
  await selectTab(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const field = content.document.createElement("input");
    field.id = "field";
    content.document.body.append(field);
    SpecialPowers.wrap(field).setUserInput("a draft");
  });
  SvalDirectPlaces.take([placeAt(id, 9, { url: NEXT_PAGE })]);
  await within(
    SvalDirectPlaces.cameTo(window, tab),
    10_000,
    "Sval deciding whether the tab may leave its page"
  );
  Assert.equal(SvalDirectPlaces.heldCount, 0, "the place is used up");
  Assert.ok(!message(), "nothing says the tab went anywhere");
  Assert.equal(
    tab.linkedBrowser.currentURI.spec,
    LONG_PAGE,
    "the tab stays on its page"
  );
});

add_task(async function test_where_a_tab_is_read_goes_to_the_other_devices() {
  const sent = attached();
  const { tab, id } = await longTabBehind();
  await selectTab(tab);
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelectorAll("p")[5].scrollIntoView()
  );
  await TestUtils.waitForCondition(() => sent.length, "a place is sent");
  const [place] = sent;
  Assert.equal(place.tab, id, "it names the tab");
  Assert.equal(place.url, LONG_PAGE, "it names the page");
  Assert.equal(place.device, OWN, "it names this device");
  Assert.stringContains(
    place.quote.exact,
    "Paragraph number 5.",
    "it holds the text at the top of the screen"
  );
});

add_task(async function test_a_page_cannot_send_another_sites_address() {
  const sent = attached();
  const { tab } = await longTabBehind();
  await selectTab(tab);
  sent.length = 0;
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.windowGlobalChild
      .getActor("SvalHandoff")
      .sendAsyncMessage("SvalHandoff:Read", {
        url: "https://example.org/",
        at: 0.3,
      })
  );
  await TestUtils.waitForCondition(
    () => sent.some(place => place.at === 0.3),
    "the place is sent"
  );
  Assert.equal(
    sent.find(place => place.at === 0.3).url,
    LONG_PAGE,
    "it names the page the tab is at"
  );
});

add_task(async function test_a_private_tab_sends_nothing() {
  const sent = attached();
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 20_000, "the window closing")
  );
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(win.gBrowser, LONG_PAGE),
    20_000,
    "the long page loading"
  );
  SvalDirectPlaces.read(tab.linkedBrowser, { url: LONG_PAGE, at: 0.3 });
  Assert.deepEqual(sent, [], "nothing is sent");
});

add_task(async function test_with_places_off_none_is_sent_or_taken() {
  await SpecialPowers.pushPrefEnv({ set: [[PLACES_PREF, false]] });
  const sent = attached();
  const { tab, id } = await longTabBehind();
  Assert.deepEqual(
    SvalDirectPlaces.take([placeAt(id, 7)]),
    [],
    "no place is taken"
  );
  await selectTab(tab);
  Assert.ok(!message(), "nothing says it moved");
  Assert.equal(await firstParagraph(), 0, "the page stays where it is");
  SvalDirectPlaces.read(tab.linkedBrowser, { url: LONG_PAGE, at: 0.3 });
  Assert.deepEqual(sent, [], "nothing is sent");
});
