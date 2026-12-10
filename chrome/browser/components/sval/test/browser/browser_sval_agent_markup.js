/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * An agent's Markup tools (markup spec §6): it reads a page's notes once
 * the user lets it read that site's, adds and answers notes as itself once
 * the user lets it add notes, and removes a note it didn't add only once
 * the user lets it do that too.
 */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { SvalMarkupStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkup.sys.mjs"
);
const { FORMAT_TOKENS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentToolsMarkup.sys.mjs"
);
const { SvalMarkupUI } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
);

const NOTES_PAGE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_markup.html";

/** The claim's text, which the page shows once. */
const CLAIM = "rates fell sharply";

const store = () => SvalMarkupStore.instance;

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
  await store().removeAll(NOTES_PAGE);
  // The user's author id is minted with their first note.
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.sval.markup.author")
  );
  registerCleanupFunction(() =>
    within(store().removeAll(NOTES_PAGE), 10_000, "the notes' removal")
  );
});

/**
 * An agent with a tab on the notes page, which holds no notes.
 *
 * @returns {Promise<object>}
 */
async function notesSetup() {
  await store().removeAll(NOTES_PAGE);
  const setup = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  const { tab } = await setup.call("open_tab", { url: NOTES_PAGE });
  return { ...setup, tab };
}

/**
 * Adds a note of the user's pinned to `exact`.
 *
 * @param {string} exact
 * @param {object} [note] For the store's `add`.
 * @returns {Promise<string>} its id.
 */
function userNote(exact, note = {}) {
  return store().add(NOTES_PAGE, {
    selector: [{ type: "TextQuoteSelector", exact, prefix: "", suffix: "" }],
    text: "the user's note",
    ...note,
  });
}

/**
 * Answers the alert `win` shows, which asks of `kind`.
 *
 * @param {Window} win
 * @param {string} kind
 * @param {"allow"|"deny"} choice
 */
async function answer(win, kind, choice) {
  const doc = await alertIn();
  Assert.equal(doc.dataset.kind, kind);
  await choose(doc, choice);
}

/**
 * Lets `agent` read and add the notes on the test page's site.
 *
 * @param {object} agents The agent store.
 * @param {object} agent
 */
function allowMarkup(agents, agent) {
  return agents.setFilePermission(
    agent.agentId,
    "markup",
    "example.com",
    "allow"
  );
}

add_task(async function the_format_is_served_with_its_size() {
  const { call } = await notesSetup();
  const { format } = await call("get_markup_note_format", {});
  Assert.ok(format.startsWith("# Sval's Markup Notes"), "Sval's reference");
  Assert.ok(!format.includes("SPDX"), "without the file's notice");
  Assert.equal(
    Math.round(format.length / 4 / 100) * 100,
    FORMAT_TOKENS,
    "its description gives its size, counted from the file"
  );
});

add_task(async function a_snapshot_names_the_pages_notes() {
  const { call, tab } = await notesSetup();
  let { snapshot } = await call("get_snapshot", { tab });
  Assert.ok(!snapshot.includes("Markup Note"), "a page with none says none");
  await userNote(CLAIM);
  await userNote("hold steady");
  ({ snapshot } = await call("get_snapshot", { tab }));
  Assert.equal(
    snapshot.split("\n")[0],
    "This page has 2 Markup Notes. Call get_markup_notes to read them."
  );
});

/**
 * One answer per site covers reading and adding notes, asked at the agent's
 * first Markup call on the site, a page with no notes included.
 */
add_task(async function markup_is_asked_per_site() {
  const { call, win, alerts, store: agents, agent, tab } = await notesSetup();
  let asking = call("get_markup_notes", { tab });
  await answer(win, "markup", "deny");
  await Assert.rejects(asking, e => e.code === "markup_denied");
  Assert.equal(agents.policyOf(agent.agentId).markup["example.com"], "deny");
  await Assert.rejects(
    call("add_markup_note", { tab, quote: { exact: CLAIM }, note: "Source?" }),
    e => e.code === "markup_denied",
    "the answer covers adding, without asking again"
  );
  Assert.equal(alerts.opened, 1);

  await agents.removeFilePermission(agent.agentId, "markup", "example.com");
  asking = call("get_markup_notes", { tab });
  await answer(win, "markup", "allow");
  const empty = await asking;
  Assert.deepEqual(empty.notes, [], "a page with no notes, once allowed");
  Assert.equal(empty.format.model, "https://www.w3.org/TR/annotation-model/");

  await userNote(CLAIM);
  const { notes } = await call("get_markup_notes", { tab });
  Assert.equal(alerts.opened, 2, "notes added later are read without asking");
  Assert.equal(notes.length, 1);
  Assert.equal(notes[0].author, "user");
  Assert.equal(notes[0].anchor, CLAIM);
  Assert.ok(notes[0].found);
  Assert.equal(notes[0].annotation.body.value, "the user's note");
});

add_task(
  async function a_note_gives_its_elements_ref_and_whether_it_is_found() {
    const { call, store: agents, agent, tab } = await notesSetup();
    await allowMarkup(agents, agent);
    const link = "Read the full analysis";
    await userNote(link, { todo: true });
    await userNote("text the page never had");
    const { snapshot } = await call("get_snapshot", { tab });
    const line = snapshot.split("\n").find(l => l.includes(link));
    const ref = line?.match(/\b(e\d+)\b/)?.[1];
    Assert.ok(ref, "the snapshot gives the link a ref");
    const { notes } = await call("get_markup_notes", { tab });
    const [onLink, lost] = notes;
    Assert.equal(onLink.ref, ref, "a note on the link carries its ref");
    Assert.equal(onLink.state, "open", "and a to-do's state");
    Assert.ok(!lost.found, "a note whose text is gone is not found");
    Assert.ok(!("ref" in lost));
  }
);

add_task(async function adding_is_asked_once_and_signed_by_the_agent() {
  const { call, win, alerts, store: agents, agent, tab } = await notesSetup();
  await Assert.rejects(
    call("add_markup_note", { tab, quote: { exact: CLAIM }, ref: "e1" }),
    e => e.code === "invalid_arguments",
    "quote or ref, never both"
  );
  await Assert.rejects(
    call("add_markup_note", { tab, quote: { exact: "not on the page" } }),
    e => e.code === "anchor_not_found"
  );
  Assert.equal(alerts.opened, 0, "a refused call asks nothing");

  const asking = call("add_markup_note", {
    tab,
    quote: { exact: CLAIM },
    note: "Source?",
  });
  await answer(win, "markup", "allow");
  const { id } = await asking;
  Assert.equal(agents.policyOf(agent.agentId).markup["example.com"], "allow");
  const [saved] = await store().markup(NOTES_PAGE);
  Assert.equal(saved.id, id);
  Assert.ok(!saved.own, "an agent's note is not the user's");
  Assert.deepEqual(saved.record.creator.type, ["Software", "Agent"]);
  Assert.equal(saved.record.creator.nickname, agent.label);
  const quote = saved.record.target.selector.find(
    s => s.type === "TextQuoteSelector"
  );
  Assert.equal(quote.exact, CLAIM);
  Assert.ok(quote.prefix.endsWith("claims that "), "with the page's context");

  const { snapshot } = await call("get_snapshot", { tab });
  const ref = snapshot
    .split("\n")
    .find(l => l.includes("Read the full analysis"))
    ?.match(/\b(e\d+)\b/)?.[1];
  await call("add_markup_note", { tab, ref, note: "Follow this", todo: true });
  Assert.equal(alerts.opened, 1, "adding is asked once");
  const pinned = (await store().markup(NOTES_PAGE)).find(n => n.todo);
  Assert.ok(
    pinned.record.target.selector.some(s => s.type === "CssSelector"),
    "a ref pins to the element"
  );
  const { notes } = await call("get_markup_notes", { tab });
  Assert.equal(alerts.opened, 1, "reading takes the same answer");
  Assert.deepEqual(
    notes.map(n => n.author),
    ["agent", "agent"],
    "the agent reads its own notes as its own"
  );
});

add_task(async function an_agents_note_shows_its_apps_mark() {
  await store().removeAll(NOTES_PAGE);
  await userNote(CLAIM, {
    author: {
      id: "urn:uuid:00000000-0000-8000-8000-000000000001",
      type: ["Software", "Agent"],
      nickname: "Claude Code",
      "sval:app": "claudecode",
    },
  });
  const { linkedBrowser: browser } = await openPage(NOTES_PAGE);
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("browser.sval.markup.open")
  );
  await clickOn(
    document.querySelector("#sval-markup-tab .open-all"),
    "Open All Markup Notes"
  );
  const mark = await SpecialPowers.spawn(browser, [], async () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    await ContentTaskUtils.waitForCondition(
      () => root.querySelector(".bubble .brand"),
      "the open note's head draws the mark"
    );
    const svg = root.querySelector(".bubble .brand");
    return {
      tag: svg.localName,
      fill: content.getComputedStyle(svg.querySelector("path")).fill,
      color: content.getComputedStyle(svg.parentElement).color,
    };
  });
  Assert.equal(mark.tag, "svg", "the mark is drawn inline");
  Assert.equal(mark.fill, mark.color, "in its head's text color");
});

/**
 * The text of the card open on the page in `browser`, or null.
 *
 * @param {Element} browser
 * @returns {Promise<?string>}
 */
function openCard(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    const card = root?.querySelector(".note-card");
    return card && !card.closest("[hidden]")
      ? card.querySelector(".field").value
      : null;
  });
}

add_task(async function the_user_sees_each_change_as_it_lands() {
  const { call, tabs, store: agents, agent, tab } = await notesSetup();
  await allowMarkup(agents, agent);
  const { browser } = await tabs.tabIn(agent, tab);
  await call("add_markup_note", {
    tab,
    quote: { exact: CLAIM },
    note: "Source?",
  });
  await BrowserTestUtils.waitForCondition(
    () => SvalMarkupUI.isOn(browser),
    "the tab is in Markup mode"
  );
  await BrowserTestUtils.waitForCondition(
    async () => (await openCard(browser)) === "Source?",
    "with the agent's note open"
  );
  await call("get_snapshot", { tab });
  await BrowserTestUtils.waitForCondition(
    async () => (await openCard(browser)) === null,
    "the agent's next call closes the note"
  );
  Assert.ok(SvalMarkupUI.isOn(browser), "and the mode stays");
});

add_task(async function a_reply_ticks_off_a_to_do() {
  const { call, store: agents, agent, tab } = await notesSetup();
  await allowMarkup(agents, agent);
  const todo = await userNote(CLAIM, { todo: true });
  const comment = await userNote("hold steady");
  await Assert.rejects(
    call("reply_to_markup_note", { tab, note_id: comment, todo: "done" }),
    e => e.code === "invalid_arguments",
    "a comment has no state"
  );
  await Assert.rejects(
    call("reply_to_markup_note", { tab, note_id: "no-such-note", note: "hi" }),
    e => e.code === "note_not_found"
  );
  await call("reply_to_markup_note", {
    tab,
    note_id: todo,
    todo: "done",
    note: "Done",
  });
  const ticked = (await store().markup(NOTES_PAGE)).find(n => n.id === todo);
  Assert.equal(ticked.todo, "done", "the agent ticks off the user's to-do");
  Assert.equal(ticked.replies[0].record.creator.nickname, agent.label);
});

/**
 * A reply can move its note to what replaced its text (markup spec §3.3):
 * the note is pinned there from then on, and the user's record keeps where
 * it was made.
 */
add_task(async function a_reply_moves_a_note() {
  const { call, store: agents, agent, tab } = await notesSetup();
  await allowMarkup(agents, agent);
  const id = await userNote(CLAIM, { todo: true });
  await call("reply_to_markup_note", {
    tab,
    note_id: id,
    todo: "done",
    quote: { exact: "hold steady" },
  });
  const moved = (await store().markup(NOTES_PAGE)).find(n => n.id === id);
  const quote = moved.record.target.selector.find(
    s => s.type === "TextQuoteSelector"
  );
  Assert.equal(quote.exact, "hold steady", "the note is pinned anew");
  Assert.ok(
    moved.replies[0].record["sval:anchor"],
    "by a reply, which keeps the move in the thread"
  );
});

/**
 * @param {Element} browser
 * @returns {Promise<string[]>} The ids of the notes whose markers the page
 *   draws.
 */
function markedIds(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const root = content.windowGlobalChild.getActor("SvalMarkup").drawn;
    return [...(root?.querySelectorAll(".marker") ?? [])].map(
      m => m.dataset.id
    );
  });
}

/**
 * A to-do the agent checks off stays on the page, done, until the user
 * opens it (markup spec §3.3): the agent's own showing of its change is no
 * review, and the user's click on its marker is.
 */
add_task(async function an_agents_check_off_waits_for_the_user() {
  const { call, tabs, store: agents, agent, tab } = await notesSetup();
  await allowMarkup(agents, agent);
  const { browser } = await tabs.tabIn(agent, tab);
  const id = await userNote(CLAIM, { todo: true });
  await call("reply_to_markup_note", { tab, note_id: id, todo: "done" });
  await call("get_snapshot", { tab });
  await BrowserTestUtils.waitForCondition(
    async () => (await openCard(browser)) === null,
    "the agent's next call closes the card its change opened"
  );
  const note = async () =>
    (await store().markup(NOTES_PAGE)).find(n => n.id === id);
  Assert.equal((await note()).todo, "done");
  Assert.ok((await note()).unreviewed, "the agent's showing is no review");
  await BrowserTestUtils.waitForCondition(
    async () => (await markedIds(browser)).includes(id),
    "and the to-do stays on the page"
  );
  const at = await SpecialPowers.spawn(browser, [id], noteId => {
    const marker = content.windowGlobalChild
      .getActor("SvalMarkup")
      .drawn.querySelector(`.marker[data-id="${noteId}"]`);
    const r = marker.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  });
  await BrowserTestUtils.synthesizeMouse(null, at.x, at.y, {}, browser);
  await BrowserTestUtils.waitForCondition(
    async () => !(await note()).unreviewed,
    "the user's click on its marker is the review"
  );
  // A click on the page away from the card closes it, as a person closes
  // a card they've read.
  const away = await SpecialPowers.spawn(browser, [], () => {
    const r = content.document.getElementById("chart").getBoundingClientRect();
    return { x: r.left + 4, y: r.top + 4 };
  });
  await BrowserTestUtils.synthesizeMouse(null, away.x, away.y, {}, browser);
  await BrowserTestUtils.waitForCondition(
    async () => !(await markedIds(browser)).includes(id),
    "and once its card closes, the to-do leaves the page"
  );
});

add_task(async function removing_anothers_note_is_asked_on_its_own() {
  const { call, win, alerts, store: agents, agent, tab } = await notesSetup();
  await allowMarkup(agents, agent);
  const { id: own } = await call("add_markup_note", {
    tab,
    quote: { exact: "hold steady" },
  });
  await call("remove_markup_note", { tab, note_id: own });
  Assert.equal(alerts.opened, 0, "an agent removes its own without asking");

  // The agent's own note with the user's reply under it takes the reply
  // along, so it asks as a note the agent didn't add does.
  const { id: answered } = await call("add_markup_note", {
    tab,
    quote: { exact: "hold steady" },
  });
  await store().reply(NOTES_PAGE, answered, { text: "the user's reply" });
  let asking = call("remove_markup_note", { tab, note_id: answered });
  await answer(win, "notes", "deny");
  await Assert.rejects(asking, e => e.code === "notes_denied");
  Assert.equal(
    (await store().markup(NOTES_PAGE)).length,
    1,
    "the thread stays"
  );
  await agents.setNotePermission(agent.agentId, "removeNotes", "ask");

  // So does the agent's own reply with the user's answer under it.
  const { id: mine } = await call("reply_to_markup_note", {
    tab,
    note_id: answered,
    note: "the agent's reply",
  });
  await store().reply(NOTES_PAGE, mine, { text: "the user's answer" });
  asking = call("remove_markup_note", { tab, note_id: mine });
  await answer(win, "notes", "deny");
  await Assert.rejects(asking, e => e.code === "notes_denied");
  const [thread] = await store().markup(NOTES_PAGE);
  Assert.equal(thread.replies.length, 3, "the replies stay");
  await agents.setNotePermission(agent.agentId, "removeNotes", "ask");
  await store().removeAll(NOTES_PAGE);

  const users = await userNote(CLAIM);
  asking = call("remove_markup_note", { tab, note_id: users });
  await answer(win, "notes", "deny");
  await Assert.rejects(asking, e => e.code === "notes_denied");
  Assert.equal(agents.policyOf(agent.agentId).removeNotes, "deny");
  Assert.equal((await store().markup(NOTES_PAGE)).length, 1, "the note stays");

  await agents.setNotePermission(agent.agentId, "removeNotes", "ask");
  asking = call("remove_markup_note", { tab, note_id: users });
  await answer(win, "notes", "allow");
  await asking;
  Assert.deepEqual(await store().markup(NOTES_PAGE), [], "the note is gone");
});
