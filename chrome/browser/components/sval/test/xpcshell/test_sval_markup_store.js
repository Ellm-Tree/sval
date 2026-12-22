/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Markup over the engine's document (markup spec §1): they reach another
 * device, a to-do's state is its latest status reply, only its author
 * changes a note's text, and a page's last note takes its page along.
 */

const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { SvalEngine } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalEngine.sys.mjs"
);
const { AUTHOR_PREF, MARKUP_DOCUMENT, DONE, OPEN, SvalMarkupStore, plainText } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMarkup.sys.mjs"
  );
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

const TREE = "workspace-under-test";
const PAGE = "https://example.com/article";
const QUOTE = [
  {
    type: "TextQuoteSelector",
    exact: "rates fell",
    prefix: "the ",
    suffix: " in",
  },
];

/** Two devices on one folder, each with its own engine and markup. */
async function twoDevices() {
  const root = await makeTempDir("sval-markup-store");
  const keyBytes = crypto.getRandomValues(new Uint8Array(32));
  let tick = Date.now();
  const now = () => (tick += 1000);
  const made = [];
  registerCleanupFunction(() =>
    made.forEach(d => {
      d.store.stop();
      d.engine.terminate();
    })
  );
  const make = async () => {
    const engine = new SvalEngine({
      root,
      sharedRoot: root,
      keyBytes,
      deviceId: crypto.getRandomValues(new Uint8Array(16)),
    });
    const store = new SvalMarkupStore({ engine, requestPass: () => {}, now });
    const heard = [];
    store.addChangeListener(pages => heard.push(pages));
    await store.start();
    const device = {
      engine,
      store,
      heard: () => heard.length,
      lastHeard: () => heard.at(-1),
      pass: async () => {
        await engine.sync(TREE, now());
        await within(store.whenIdle(), 10_000, "store going idle");
      },
    };
    made.push(device);
    return device;
  };
  return { make };
}

add_setup(() => {
  registerCleanupFunction(() => Services.prefs.clearUserPref(AUTHOR_PREF));
});

add_task(async function a_note_made_on_one_device_shows_on_another() {
  const { make } = await twoDevices();
  const laptop = await make();
  const phone = await make();

  const id = await laptop.store.add(PAGE, {
    selector: QUOTE,
    text: "check this claim",
    offset: { x: 12, y: -4 },
  });
  Assert.deepEqual(
    laptop.lastHeard(),
    [PAGE],
    "a write names the page it changed"
  );
  await laptop.pass();
  const heardBefore = phone.heard();
  await phone.pass();

  const [note] = await phone.store.markup(PAGE);
  Assert.equal(note.id, id);
  Assert.equal(note.record.body.value, "check this claim");
  Assert.equal(note.record.motivation, "commenting");
  Assert.equal(note.record.target.source, PAGE, "the page fills the target");
  Assert.deepEqual(note.record.target.selector, QUOTE);
  Assert.deepEqual(note.offset, { x: 12, y: -4 });
  Assert.equal(note.todo, null, "a note is no to-do");
  Assert.greater(phone.heard(), heardBefore, "the pass is heard");
  Assert.equal(phone.lastHeard(), null, "and names no page");
});

add_task(async function a_highlight_is_a_note_with_no_text() {
  const { make } = await twoDevices();
  const device = await make();
  await device.store.add(PAGE, { selector: QUOTE });
  const [note] = await device.store.markup(PAGE);
  Assert.equal(note.record.motivation, "highlighting");
  Assert.ok(!("body" in note.record));
});

add_task(async function a_to_do_s_state_is_its_latest_status_reply() {
  const { make } = await twoDevices();
  const device = await make();
  const todo = await device.store.add(PAGE, {
    selector: QUOTE,
    text: "handle up to 477",
    todo: true,
  });
  const read = async () => (await device.store.markup(PAGE))[0];
  Assert.equal((await read()).todo, OPEN);

  await device.store.reply(PAGE, todo, {
    text: "it pages at 50",
    status: DONE,
  });
  Assert.equal((await read()).todo, DONE);
  await device.store.reply(PAGE, todo, { text: "clips at 300", status: OPEN });
  const reopened = await read();
  Assert.equal(reopened.todo, OPEN);
  Assert.deepEqual(
    reopened.replies.map(r => r.record.body.value),
    ["it pages at 50", "clips at 300"],
    "the thread keeps both"
  );
  Assert.equal(
    reopened.replies[0].record.target,
    `urn:uuid:${todo}`,
    "a reply targets the note it answers"
  );
});

add_task(async function only_its_author_changes_a_note_s_text() {
  const { make } = await twoDevices();
  const device = await make();
  const mine = await device.store.add(PAGE, { selector: QUOTE, text: "mine" });
  Assert.ok(await device.store.setText(PAGE, mine, "still mine"));
  Assert.equal(
    (await device.store.markup(PAGE))[0].record.body.value,
    "still mine"
  );

  // Another person's: the same note, read as someone else's.
  Services.prefs.setStringPref(AUTHOR_PREF, `urn:uuid:${crypto.randomUUID()}`);
  const [theirs] = await device.store.markup(PAGE);
  Assert.ok(!theirs.own);
  Assert.ok(!(await device.store.setText(PAGE, mine, "rewritten")));
  Assert.ok(!(await device.store.setTodo(PAGE, mine, true)));
  Assert.equal(
    (await device.store.markup(PAGE))[0].record.body.value,
    "still mine"
  );
});

/** An agent's note and reply carry the agent as their author, never the user. */
add_task(async function an_agent_writes_as_itself() {
  const { make } = await twoDevices();
  const device = await make();
  const agent = {
    id: `urn:uuid:${crypto.randomUUID()}`,
    type: ["Software", "Agent"],
    nickname: "Claude",
  };
  const id = await device.store.add(PAGE, {
    selector: QUOTE,
    text: "a source?",
    author: agent,
  });
  await device.store.reply(PAGE, id, { text: "here", author: agent });
  const [note] = await device.store.markup(PAGE);
  Assert.deepEqual(note.record.creator, agent);
  Assert.ok(!note.own, "the note is not the user's");
  Assert.deepEqual(note.replies[0].record.creator, agent);
  Assert.ok(
    !(await device.store.setText(PAGE, id, "rewritten")),
    "and keeps its text from the user's edits"
  );
});

add_task(async function a_page_s_last_note_takes_its_page_along() {
  const { make } = await twoDevices();
  const device = await make();
  const first = await device.store.add(PAGE, { selector: QUOTE, text: "a" });
  const second = await device.store.add(PAGE, { text: "on the page" });
  await device.store.reply(PAGE, first, { text: "reply" });

  await device.store.remove(PAGE, first);
  const left = await device.store.markup(PAGE);
  Assert.deepEqual(
    left.map(c => c.id),
    [second]
  );
  await device.store.remove(PAGE, second);
  Assert.deepEqual(await device.store.markup(PAGE), []);
  const pageId = await device.engine.markupPageId(PAGE);
  const doc = JSON.parse(await device.engine.exportJson(MARKUP_DOCUMENT));
  Assert.ok(!(pageId in doc.nodes), "the page node goes with its last note");
});

add_task(async function a_page_that_may_not_leave_the_device_takes_no_markup() {
  const { make } = await twoDevices();
  const device = await make();
  for (const page of ["about:blank", "file:///tmp/notes.html"]) {
    await Assert.rejects(
      device.store.add(page, { text: "kept here" }),
      /takes no markup/
    );
    Assert.deepEqual(await device.store.markup(page), []);
  }
});

add_task(async function a_page_changes_only_its_own_markup() {
  const { make } = await twoDevices();
  const device = await make();
  const OTHER = "https://example.com/other";
  const theirs = await device.store.add(OTHER, { text: "on another page" });
  await Assert.rejects(
    device.store.remove(PAGE, theirs),
    /no such note/,
    "a page removes no other page's note"
  );
  await Assert.rejects(
    device.store.move(PAGE, theirs, { x: 1, y: 1 }),
    /no such note/
  );
  await Assert.rejects(
    device.store.reply(PAGE, theirs, { text: "hi" }),
    /no such note/
  );
  Assert.equal((await device.store.markup(OTHER)).length, 1);
  Assert.equal((await device.store.markup(OTHER))[0].replies.length, 0);
});

add_task(async function a_site_lists_its_pages_and_deletes_all_their_notes() {
  const device = await (await twoDevices()).make();
  const store = device.store;
  const other = "https://www.example.com/other";
  const elsewhere = "https://example.org/";
  const first = await store.add(PAGE, { text: "one" });
  await store.reply(PAGE, first, { text: "a reply" });
  await store.add(PAGE, { text: "two" });
  await store.add(other, { text: "three" });
  await store.add(elsewhere, { text: "kept" });
  Assert.deepEqual(
    await store.pagesOn("example.com"),
    [
      { page: PAGE, notes: 2 },
      { page: other, notes: 1 },
    ],
    "the site's pages, each with its own notes counted"
  );
  await store.removeAll(PAGE);
  Assert.deepEqual(
    await store.pagesOn("example.com"),
    [{ page: other, notes: 1 }],
    "deleting a page's notes takes the page off the list"
  );
  await store.removeOn("example.com");
  Assert.deepEqual(await store.pagesOn("example.com"), [], "the site has none");
  Assert.equal(
    (await store.markup(elsewhere)).length,
    1,
    "another site keeps its notes"
  );
});

add_task(function plain_text_drops_what_could_make_a_note_misread() {
  Assert.equal(plainText("call ‮1234‬ now"), "call 1234 now");
  Assert.equal(plainText("a\u0007b\tc\nd"), "ab\tc\nd");
  Assert.equal(plainText("x".repeat(20_000)).length, 10_000);
});
