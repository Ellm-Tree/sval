/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_panel_helpers.js */

/**
 * Making and editing a Satellite Feed in New group (feeds spec §4): the
 * Group or Satellite Feed switch, the service's fields, Create saying which
 * field a feed lacks, and Edit fixing the kind and service.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_helpers.js",
  this
);

const { SvalFeeds } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
);

const FEED =
  getRootDirectory(gTestPath).replace(
    "chrome://mochitests/content",
    "https://example.com"
  ) + "sval_feed.sjs?posts";

/**
 * Types `text` into the `sval-field` inside `container`, as a person does.
 *
 * @param {Element} container
 * @param {string} text
 */
function typeInto(container, text) {
  const input = container.querySelector("sval-field");
  input.value = text;
  input.dispatchEvent(
    new input.documentGlobal.Event("input", { bubbles: true })
  );
}

/**
 * @param {string} feed
 * @returns {Promise<number>} how many tabs the feed holds in the tree.
 */
async function itemsOf(feed) {
  const { nodes } = await within(SvalPanel.engine.tree(), 10_000, "the tree");
  return Object.values(nodes).filter(n => n.placement?.parent === feed).length;
}

/** @param {Element} el @returns {boolean} whether `el` is drawn. */
function shown(el) {
  return !el.closest("[hidden]");
}

add_task(async function a_satellite_feed_is_made_in_new_group() {
  const { ids } = await withFreshPanel();
  // The panel's engine, which the fixture made, is the one feeds file in.
  await within(
    SvalFeeds.startFor(SvalPanel.engine),
    10_000,
    "Satellite Feeds starting"
  );
  // A plain group from the header goes inside this tab's group, and a feed
  // goes at the top of the Workspace.
  await viewTab(ids.tab1);
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  const kind = doc.querySelector(".sval-nw-kind");
  const emoji = doc.querySelector(".sval-nw-emoji");
  const create = doc.querySelector(".sval-nw-create");
  Assert.equal(kind.value, "group", "Group is chosen when the dialog opens");
  Assert.ok(!shown(doc.querySelector(".sval-nw-feed")));
  Assert.ok(shown(emoji));

  await clickOn(
    kind.querySelector('sval-choice-option[value="feed"]'),
    "Satellite Feed"
  );
  await TestUtils.waitForCondition(
    () => shown(doc.querySelector(".sval-nw-feed")),
    "the feed's fields show"
  );
  Assert.ok(!shown(emoji), "a Satellite Feed has no emoji");
  const hideRead = doc.querySelector(".sval-nw-feed-hide-read");
  Assert.ok(shown(hideRead), "an RSS feed offers to hide read posts");
  Assert.ok(
    !hideRead.querySelector("sval-checkbox").checked,
    "off, as Settings starts it"
  );
  Assert.ok(
    hideRead.compareDocumentPosition(doc.querySelector(".sval-nw-color")) &
      Node.DOCUMENT_POSITION_PRECEDING,
    "at the bottom of the form, under Color"
  );
  const sample = doc.querySelector(".sval-cp-sample .sval-row");
  Assert.equal(
    sample.getAttribute("data-feed"),
    "rss",
    "the sample shows the service's glyph"
  );
  Assert.ok(!shown(sample.querySelector(".sval-row-folder")), "not a folder");
  Assert.ok(
    doc
      .querySelector(".sval-nw-feed")
      .compareDocumentPosition(doc.querySelector(".sval-nw-color")) &
      Node.DOCUMENT_POSITION_FOLLOWING,
    "Color comes after the feed's fields"
  );

  typeInto(doc.querySelector(".sval-nw-feed-address-field"), FEED);
  Assert.equal(
    doc.querySelector(".sval-nw-name").value,
    "example.com",
    "the name fills itself until the user types one"
  );
  create.click();
  await dialogGone(doc);
  await within(done, 10_000, "the feed being made");

  const [id, node] = Object.entries(SvalPanel.nodes).find(([, n]) => n.source);
  Assert.deepEqual(
    {
      service: node.source.service,
      query: node.source.query,
      every: node.source.every_minutes,
    },
    { service: "rss", query: FEED, every: 30 }
  );
  Assert.equal(
    node.placement.parent,
    ids.workspace,
    "at the top level of the Workspace, outside the viewed tab's group"
  );
  Assert.ok(!node.appearance?.emoji, "no emoji");
  const feeds = SvalFeeds.current;
  await TestUtils.waitForCondition(
    () => feeds.statusOf(id).status,
    "the feed's first fetch"
  );
  Assert.equal(feeds.statusOf(id).status, "ok");
  await TestUtils.waitForCondition(
    async () => (await itemsOf(id)) === 2,
    "the feed fills with its posts"
  );
});

add_task(async function edit_fixes_a_feeds_kind_and_adds_refresh_every() {
  const feed = crypto.randomUUID();
  await withFreshPanel({
    async before({ engine, ids }) {
      await engine.mutate({
        kind: "batch",
        now: Date.now(),
        ops: [
          { kind: "addGroup", parent: ids.workspace, name: "Notes", id: feed },
          {
            kind: "setSource",
            id: feed,
            service: "rss",
            host: "example.com",
            query: FEED,
            everyMinutes: 30,
          },
        ],
      });
    },
  });
  const done = SvalPanel.run("edit", { id: feed });
  const doc = await dialogDocument(".sval-nw-kind");
  const kind = doc.querySelector(".sval-nw-kind");
  Assert.equal(kind.value, "feed");
  Assert.ok(kind.disabled, "a feed never becomes a group of tabs");
  Assert.ok(doc.querySelector(".sval-nw-service").disabled);
  const every = doc.querySelector(".sval-nw-feed-every-field");
  Assert.ok(shown(every), "Edit offers Refresh every");
  every.querySelector("sval-select").value = "60";
  every
    .querySelector("sval-select")
    .dispatchEvent(new doc.defaultView.Event("change", { bubbles: true }));
  doc.querySelector(".sval-nw-create").click();
  await dialogGone(doc);
  await within(done, 10_000, "the edit being saved");
  Assert.equal(SvalPanel.nodes[feed].source.every_minutes, 60);
});

add_task(async function a_group_of_tabs_never_becomes_a_feed() {
  const { ids } = await withFreshPanel();
  const done = SvalPanel.run("edit", { id: ids.groupA });
  const doc = await dialogDocument(".sval-nw-name");
  Assert.ok(
    !doc.querySelector(".sval-nw-kind"),
    "a group's Edit offers no Satellite Feed"
  );
  doc.querySelector(".sval-nw-cancel").click();
  await dialogGone(doc);
  await within(done, 10_000, "the dialog's answer");
});

add_task(async function a_gitlab_feed_names_its_server_and_takes_a_token() {
  await withFreshPanel();
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  await clickOn(
    doc.querySelector('.sval-nw-kind sval-choice-option[value="feed"]'),
    "Satellite Feed"
  );
  await clickOn(
    doc.querySelector('.sval-nw-service sval-choice-option[value="gitlab"]'),
    "GitLab"
  );
  const server = doc.querySelector(".sval-nw-feed-server-field");
  await TestUtils.waitForCondition(() => shown(server), "Server shows");
  Assert.equal(
    server.querySelector("sval-field").value,
    "gitlab.com",
    "GitLab starts on gitlab.com"
  );
  Assert.ok(
    doc.querySelector('.sval-nw-feed-show-field option[value="mentions"]')
      .hidden,
    "GitLab can't list mentions"
  );
  Assert.equal(
    doc.querySelector(".sval-cp-sample .sval-row").getAttribute("data-feed"),
    "gitlab"
  );
  const create = doc.querySelector(".sval-nw-create");
  const token = doc.querySelector(".sval-nw-feed-token-field sval-field");
  create.scrollIntoView({ block: "nearest" });
  await clickOn(create, "Create, with no token");
  Assert.ok(token.error, "the token says it is needed");
  Assert.equal(doc.activeElement, token, "and takes the focus");
  typeInto(doc.querySelector(".sval-nw-feed-token-field"), "tok");
  Assert.ok(!token.error, "typing clears what it said");

  await clickOn(
    doc.querySelector('.sval-nw-service sval-choice-option[value="forgejo"]'),
    "Forgejo"
  );
  await TestUtils.waitForCondition(
    () => server.querySelector("sval-field").value === "",
    "Forgejo's server is the user's to name"
  );
  Assert.equal(
    token.value,
    "",
    "a token typed for GitLab never goes to Forgejo's server"
  );
  const opened = [];
  const openInPeek = SvalPanel._openInPeek;
  SvalPanel._openInPeek = url => opened.push(url);
  atTaskEnd(() => {
    SvalPanel._openInPeek = openInPeek;
  });
  const tokenPage = doc.querySelector(".sval-nw-feed-token-page");
  tokenPage.click();
  Assert.deepEqual(opened, [], "no server named, no page opens");
  typeInto(server, "git.example");
  tokenPage.click();
  Assert.deepEqual(
    opened,
    ["https://git.example/user/settings/applications"],
    "the named server's token page opens"
  );
  Assert.ok(
    !doc.querySelector('.sval-nw-feed-show-field option[value="mentions"]')
      .hidden,
    "Forgejo lists mentions"
  );
  doc.querySelector(".sval-nw-cancel").click();
  await dialogGone(doc);
  await within(done, 10_000, "the dialog's answer");
});

/**
 * Satellite Feed says what it is under the title, with a link to its docs,
 * and Cancel closes the dialog with nothing typed.
 */
add_task(async function a_new_feed_says_what_it_is_and_cancels() {
  await withFreshPanel();
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  const about = doc.querySelector(".sval-nw-feed-about");
  Assert.ok(!shown(about), "a group of tabs has no such line");
  await clickOn(
    doc.querySelector('.sval-nw-kind sval-choice-option[value="feed"]'),
    "Satellite Feed"
  );
  await TestUtils.waitForCondition(() => shown(about), "the line shows");
  Assert.ok(
    about.querySelector("sval-link").href.endsWith("/satellite-feeds"),
    "Learn more leads to the Satellite Feeds docs"
  );
  // Create with a name and no address says what the address needs.
  const name = doc.querySelector(".sval-nw-name");
  name.value = "News";
  name.dispatchEvent(new doc.defaultView.Event("input", { bubbles: true }));
  const address = doc.querySelector(".sval-nw-feed-address-field sval-field");
  const create = doc.querySelector(".sval-nw-create");
  create.scrollIntoView({ block: "nearest" });
  await clickOn(create, "Create, with no address");
  Assert.ok(address.error, "the address says what it needs");
  Assert.equal(doc.activeElement, address, "and takes the focus");
  Assert.ok(!doc.defaultView.closed, "the dialog stays open");
  typeInto(doc.querySelector(".sval-nw-feed-address-field"), "x");
  Assert.ok(!address.error, "typing clears what it said");
  doc.querySelector(".sval-nw-cancel").click();
  await dialogGone(doc);
  await within(done, 10_000, "the dialog's answer");
});

/**
 * Forgejo's and GitLab's Custom search take words and a kind of item, and
 * the feed is made with them.
 */
add_task(async function a_custom_search_on_a_server_takes_words_and_a_type() {
  for (const [service, query] of [
    ["forgejo", "type=issues&q=crash"],
    ["gitlab", "type=issues&scope=all&search=crash"],
  ]) {
    await withFreshPanel();
    const done = SvalPanel.run("addGroup");
    const doc = await dialogDocument(".sval-nw-kind");
    await clickOn(
      doc.querySelector('.sval-nw-kind sval-choice-option[value="feed"]'),
      "Satellite Feed"
    );
    await clickOn(
      doc.querySelector(
        `.sval-nw-service sval-choice-option[value="${service}"]`
      ),
      service
    );
    const search = doc.querySelector(".sval-nw-feed-search-field");
    const type = doc.querySelector(".sval-nw-feed-type-field");
    await TestUtils.waitForCondition(
      () => shown(doc.querySelector(".sval-nw-feed-show-field")),
      "Show shows"
    );
    Assert.ok(!shown(search) && !shown(type), `${service}: a preset asks none`);
    const show = doc.querySelector(".sval-nw-feed-show-field sval-select");
    show.value = "custom";
    show.dispatchEvent(new doc.defaultView.Event("change", { bubbles: true }));
    await TestUtils.waitForCondition(
      () => shown(search) && shown(type),
      `${service}: Custom search asks for words and a type`
    );
    const server = doc.querySelector(".sval-nw-feed-server-field sval-field");
    server.value = "example.com";
    server.dispatchEvent(new doc.defaultView.Event("input", { bubbles: true }));
    typeInto(search, "crash");
    const kind = type.querySelector("sval-select");
    kind.value = "issues";
    kind.dispatchEvent(new doc.defaultView.Event("change", { bubbles: true }));
    typeInto(doc.querySelector(".sval-nw-feed-token-field"), "tok");
    const before = new Set(
      Object.keys(SvalPanel.nodes).filter(id => SvalPanel.nodes[id].source)
    );
    const create = doc.querySelector(".sval-nw-create");
    create.scrollIntoView({ block: "nearest" });
    await clickOn(create, "Create");
    await dialogGone(doc);
    await within(done, 10_000, "the feed being made");
    const [, made] = Object.entries(SvalPanel.nodes).find(
      ([id, n]) => n.source && !before.has(id)
    );
    Assert.equal(made.source.query, query, `${service}'s query`);
  }
});

/**
 * Custom search starts blank after any preset on every service, with its
 * examples under Search, and blank again after the service changes.
 */
add_task(async function custom_search_starts_blank_after_any_preset() {
  await withFreshPanel();
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  const change = el =>
    el.dispatchEvent(new doc.defaultView.Event("change", { bubbles: true }));
  await clickOn(
    doc.querySelector('.sval-nw-kind sval-choice-option[value="feed"]'),
    "Satellite Feed"
  );
  const show = doc.querySelector(".sval-nw-feed-show-field sval-select");
  const searchField = doc.querySelector(".sval-nw-feed-search-field");
  const search = searchField.querySelector("sval-field");
  const typeField = doc.querySelector(".sval-nw-feed-type-field");
  const type = typeField.querySelector("sval-select");
  const note = doc.querySelector(".sval-nw-feed-search-note");
  Assert.equal(type.value, "pulls", "Type starts on Pull requests");
  Assert.equal(
    type.querySelector("option").value,
    "pulls",
    "listed first, the kind most asked for"
  );
  Assert.ok(
    typeField.compareDocumentPosition(searchField) &
      Node.DOCUMENT_POSITION_FOLLOWING,
    "Type comes before Search"
  );
  let chosen = "pulls";
  for (const service of ["github", "forgejo", "gitlab"]) {
    await clickOn(
      doc.querySelector(
        `.sval-nw-service sval-choice-option[value="${service}"]`
      ),
      service
    );
    const presets = [...show.querySelectorAll("option")]
      .filter(option => !option.hidden && option.value !== "custom")
      .map(option => option.value);
    Assert.ok(presets.length, `${service} offers presets`);
    for (const preset of presets) {
      show.value = preset;
      change(show);
      Assert.ok(!shown(searchField), `${service} ${preset}: no Search`);
      Assert.ok(!shown(note), `${service} ${preset}: no examples`);
      show.value = "custom";
      change(show);
      Assert.ok(shown(searchField), `${service}: Custom search asks`);
      Assert.equal(search.value, "", `${service} after ${preset}: blank`);
      Assert.ok(shown(note), `${service}: with its examples`);
      Assert.equal(
        shown(typeField),
        service !== "github",
        `${service}: Type for a server's search alone`
      );
      Assert.equal(
        type.value,
        chosen,
        `${service}: Type keeps the last kind chosen`
      );
      // What is typed stays while it is typed, whatever it reads.
      search.value = "is:open mentions:@me";
      search.dispatchEvent(
        new doc.defaultView.Event("input", { bubbles: true })
      );
      Assert.equal(show.value, "custom", `${service}: Show stays put`);
      chosen = chosen === "pulls" ? "issues" : "pulls";
      type.value = chosen;
      change(type);
    }
  }
  await clickOn(
    doc.querySelector('.sval-nw-service sval-choice-option[value="forgejo"]'),
    "Forgejo"
  );
  show.value = "custom";
  change(show);
  Assert.equal(search.value, "", "a new service starts blank");
  Assert.equal(type.value, chosen, "and keeps the last kind chosen");
  doc.querySelector(".sval-nw-cancel").click();
  await dialogGone(doc);
  await within(done, 10_000, "the dialog's answer");
});

add_task(async function a_page_that_names_a_feed_offers_it() {
  await withFreshPanel();
  const page =
    getRootDirectory(gTestPath).replace(
      "chrome://mochitests/content",
      "https://example.com"
    ) + "sval_feed_page.html";
  const tab = await openPage(page);
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  Assert.equal(
    doc.querySelector(".sval-nw-kind").value,
    "feed",
    "New group opens on Satellite Feed"
  );
  Assert.equal(doc.querySelector(".sval-nw-service").value, "rss");
  Assert.equal(
    doc.querySelector(".sval-nw-feed-address-field sval-field").value,
    new URL("sval_feed.sjs?posts", page).href,
    "with the page's feed filled in"
  );
  doc.querySelector(".sval-nw-cancel").click();
  await dialogGone(doc);
  await within(done, 10_000, "the dialog's answer");
  BrowserTestUtils.removeTab(tab);
});

add_task(
  async function choosing_an_emoji_keeps_group_chosen_over_a_pages_feed() {
    await withFreshPanel();
    const tab = await openPage(
      getRootDirectory(gTestPath).replace(
        "chrome://mochitests/content",
        "https://example.com"
      ) + "sval_feed_page.html"
    );
    const done = SvalPanel.run("addGroup");
    const doc = await dialogDocument(".sval-nw-kind");
    const kind = doc.querySelector(".sval-nw-kind");
    Assert.equal(kind.value, "feed", "the page's feed is offered first");
    await clickOn(
      kind.querySelector('sval-choice-option[value="group"]'),
      "Group"
    );
    const emoji = doc.querySelector(".sval-nw-emoji");
    await TestUtils.waitForCondition(
      () => shown(emoji),
      "a group has an emoji"
    );
    const name = doc.querySelector(".sval-nw-name");
    name.value = "News";
    name.dispatchEvent(new doc.defaultView.Event("input", { bubbles: true }));
    emoji.click();

    const picker = await dialogDocument(".sval-emoji-choice");
    const choice = [...picker.querySelectorAll(".sval-emoji-choice")].find(
      button => !button.hidden
    );
    const chosen = choice.textContent;
    choice.click();

    const reopened = await dialogDocument(".sval-nw-kind");
    Assert.equal(
      reopened.querySelector(".sval-nw-kind").value,
      "group",
      "Group is still chosen after the emoji picker"
    );
    reopened.querySelector(".sval-nw-create").click();
    await dialogGone(reopened);
    await within(done, 10_000, "the group being made");
    const made = Object.values(SvalPanel.nodes).find(
      n => n.content?.name === "News"
    );
    Assert.ok(made, "the group is made");
    Assert.ok(!made.source, "as a plain group");
    Assert.equal(made.appearance?.emoji, chosen, "with the emoji chosen");
    BrowserTestUtils.removeTab(tab);
  }
);

add_task(async function an_rss_feed_takes_a_user_name_and_password() {
  await withFreshPanel();
  // The panel's engine, which the fixture made, is the one feeds file in.
  await within(
    SvalFeeds.startFor(SvalPanel.engine),
    10_000,
    "Satellite Feeds starting"
  );
  const feedsBefore = new Set(
    Object.keys(SvalPanel.nodes).filter(id => SvalPanel.nodes[id].source)
  );
  const done = SvalPanel.run("addGroup");
  const doc = await dialogDocument(".sval-nw-kind");
  await clickOn(
    doc.querySelector('.sval-nw-kind sval-choice-option[value="feed"]'),
    "Satellite Feed"
  );
  const user = doc.querySelector(".sval-nw-feed-user-field");
  const password = doc.querySelector(".sval-nw-feed-password-field");
  const section = doc.querySelector(".sval-nw-feed-signin");
  await TestUtils.waitForCondition(
    () => shown(section),
    "RSS offers a sign-in"
  );
  Assert.ok(!section.open, "closed, since most feeds ask for none");
  const summary = section.querySelector("summary");
  summary.scrollIntoView({ block: "nearest" });
  await clickOn(summary, "User name and password");
  await TestUtils.waitForCondition(() => section.open, "the section opens");
  typeInto(
    doc.querySelector(".sval-nw-feed-address-field"),
    // eslint-disable-next-line sdl/no-insecure-url
    "http://example.com/feed.xml"
  );
  const insecure = doc.querySelector(".sval-nw-feed-insecure");
  Assert.ok(
    !shown(user) && !shown(password) && shown(insecure),
    "a password never goes to a plain http feed, and the form says so"
  );
  typeInto(doc.querySelector(".sval-nw-feed-address-field"), "example.com");
  Assert.ok(
    shown(user) && shown(password) && !shown(insecure),
    "an address with no scheme is read as https"
  );
  typeInto(
    doc.querySelector(".sval-nw-feed-address-field"),
    FEED.replace("?posts", "?sign-in").replace(/^https:\/\//, "")
  );
  Assert.ok(shown(user) && shown(password), "an https feed takes one");
  typeInto(user, "ann");
  typeInto(password, "pw");
  const create = doc.querySelector(".sval-nw-create");
  await TestUtils.waitForCondition(() => !create.disabled, "Create is on");
  create.click();
  await dialogGone(doc);
  await within(done, 10_000, "the feed being made");
  const [id] = Object.entries(SvalPanel.nodes).find(
    ([nodeId, n]) => n.source && !feedsBefore.has(nodeId)
  );
  await TestUtils.waitForCondition(
    () => SvalFeeds.current.statusOf(id).status,
    "the feed's first fetch"
  );
  Assert.equal(
    SvalFeeds.current.statusOf(id).status,
    "ok",
    "the first fetch carries the password"
  );
  await TestUtils.waitForCondition(
    async () => (await itemsOf(id)) === 2,
    "and the feed fills with its posts"
  );
  Assert.ok(
    await within(SvalFeeds.current.hasSecret(id), 10_000, "the store"),
    "the password stays on this device"
  );

  const edit = SvalPanel.run("edit", { id });
  const editDoc = await dialogDocument(".sval-nw-kind");
  Assert.ok(
    editDoc.querySelector(".sval-nw-feed-signin").open,
    "Edit opens on the saved sign-in"
  );
  const forget = editDoc.querySelector(".sval-nw-feed-forget");
  forget.scrollIntoView({ block: "center" });
  await clickOn(forget, "Delete saved sign-in");
  Assert.ok(!shown(forget), "the sign-in is marked to go");
  editDoc.querySelector(".sval-nw-create").click();
  await dialogGone(editDoc);
  await within(edit, 10_000, "the edit being saved");
  Assert.ok(
    !(await within(SvalFeeds.current.hasSecret(id), 10_000, "the store")),
    "Save deletes the saved sign-in"
  );
});
