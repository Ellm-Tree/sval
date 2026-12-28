/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from shared_folder_head.js */

/**
 * Satellite Feeds (feeds spec): each service's response read as the items a
 * feed shows, and those items filed as tabs that stay on the device that
 * fetched them.
 */

const {
  ITEM_LIMIT,
  Outcome,
  PRESETS,
  itemsFrom,
  pauseFrom,
  requestFor,
  rssSite,
  signInPageFor,
  signedOutAnswer,
  siteFor,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFeedServices.sys.mjs"
);
const { NetUtil } = ChromeUtils.importESModule(
  "resource://gre/modules/NetUtil.sys.mjs"
);
const { Feeds, FeedStatus } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
);
const { SvalSecretStore, MemoryKeyStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs"
);

add_setup(() => {
  SvalSecretStore.keyStore = new MemoryKeyStore();
});

const RSS = `<?xml version="1.0"?>
<rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"><channel>
  <title>Night Notes</title>
  <item><title>Older &lt;b&gt;post&lt;/b&gt;</title><link>https://notes.example/1</link>
    <guid>n1</guid><pubDate>Mon, 07 Dec 2026 10:00:00 GMT</pubDate><dc:creator>Ann</dc:creator></item>
  <item><title>Newer post</title><link>https://notes.example/2</link>
    <guid>n2</guid><pubDate>Tue, 08 Dec 2026 10:00:00 GMT</pubDate></item>
  <item><title>Not a page</title><link>javascript:alert(1)</link><guid>n3</guid></item>
</channel></rss>`;

const ATOM = `<?xml version="1.0"?>
<feed xmlns="http://www.w3.org/2005/Atom"><title>Log</title>
  <entry><id>tag:a,1</id><title>First</title>
    <link rel="self" href="https://log.example/self"/>
    <link href="https://log.example/1"/>
    <updated>2026-12-01T00:00:00Z</updated><author><name>Bo</name></author></entry>
</feed>`;

const RDF = `<?xml version="1.0"?>
<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
  xmlns="http://purl.org/rss/1.0/" xmlns:dc="http://purl.org/dc/elements/1.1/">
  <channel rdf:about="https://old.example/"><title>Old</title></channel>
  <item rdf:about="https://old.example/a"><title>A</title><link>https://old.example/a</link>
    <dc:date>2026-11-01T00:00:00Z</dc:date></item>
</rdf:RDF>`;

add_task(function rss_items_come_newest_first_as_text() {
  const items = itemsFrom("rss", 200, RSS);
  Assert.deepEqual(
    items.map(item => [item.key, item.title, item.detail]),
    [
      ["n2", "Newer post", ""],
      ["n1", "Older <b>post</b>", "Ann"],
    ],
    "the newer post leads, markup in a title stays text, and a javascript: link gets no item"
  );
});

add_task(function atom_and_rdf_feeds_are_read() {
  Assert.deepEqual(
    itemsFrom("rss", 200, ATOM).map(item => [item.key, item.url, item.detail]),
    [["tag:a,1", "https://log.example/1", "Bo"]],
    "an Atom entry links to its alternate page"
  );
  Assert.deepEqual(
    itemsFrom("rss", 200, RDF).map(item => [item.key, item.title]),
    [["https://old.example/a", "A"]]
  );
});

add_task(function a_relative_link_is_read_against_the_feeds_address() {
  const address = "https://blog.example/notes/feed.xml";
  Assert.deepEqual(
    itemsFrom(
      "rss",
      200,
      `<feed xmlns="http://www.w3.org/2005/Atom">
        <entry><id>a1</id><title>Rooted</title><link href="/posts/hello/"/>
          <updated>2026-12-02T00:00:00Z</updated></entry>
        <entry><id>a2</id><title>Beside</title><link href="bye.html"/>
          <updated>2026-12-01T00:00:00Z</updated></entry>
      </feed>`,
      address
    ).map(item => [item.key, item.url]),
    [
      ["a1", "https://blog.example/posts/hello/"],
      ["a2", "https://blog.example/notes/bye.html"],
    ],
    "an Atom entry's relative link"
  );
  Assert.deepEqual(
    itemsFrom(
      "rss",
      200,
      `<rss version="2.0"><channel>
        <item><title>Relative</title><link>/2026/one</link><guid>r1</guid>
          <pubDate>Thu, 03 Dec 2026 10:00:00 GMT</pubDate></item>
        <item><title>By its guid</title><guid>https://blog.example/2026/two</guid>
          <pubDate>Wed, 02 Dec 2026 10:00:00 GMT</pubDate></item>
        <item><title>An id alone</title><guid>r3</guid></item>
        <item><title>No permalink</title>
          <guid isPermaLink="false">https://blog.example/id/4</guid></item>
        <item><title>Not a page</title><link>javascript:alert(1)</link><guid>r5</guid></item>
      </channel></rss>`,
      address
    ).map(item => [item.key, item.url]),
    [
      ["r1", "https://blog.example/2026/one"],
      ["https://blog.example/2026/two", "https://blog.example/2026/two"],
    ],
    "an RSS item's relative link, and its guid where it has no link; an item with no page gets no item"
  );
  Assert.equal(
    rssSite(
      `<rss version="2.0"><channel><link>/notes/</link></channel></rss>`,
      address
    ),
    "https://blog.example/notes/",
    "the feed's site"
  );
});

add_task(function a_response_with_no_items_to_show_says_why() {
  Assert.equal(itemsFrom("rss", 401, ""), Outcome.SIGNED_OUT);
  Assert.equal(itemsFrom("github", 500, "{}"), Outcome.SERVICE_ERROR);
  Assert.equal(itemsFrom("rss", 200, "<html><body>hi"), Outcome.SERVICE_ERROR);
  Assert.equal(itemsFrom("forgejo", 200, "{}"), Outcome.SERVICE_ERROR);
});

add_task(function a_feed_keeps_at_most_its_limit() {
  const entries = Array.from(
    { length: ITEM_LIMIT + 5 },
    (_, i) =>
      `<item><title>P${i}</title><link>https://p.example/${i}</link><guid>${i}</guid>` +
      `<pubDate>${new Date(Date.UTC(2026, 0, 1 + i)).toUTCString()}</pubDate></item>`
  ).join("");
  const items = itemsFrom(
    "rss",
    200,
    `<rss version="2.0"><channel>${entries}</channel></rss>`
  );
  Assert.equal(items.length, ITEM_LIMIT);
  Assert.equal(items[0].key, String(ITEM_LIMIT + 4), "the newest leads");
});

add_task(function github_and_forgejo_items_name_their_repository() {
  const github = itemsFrom(
    "github",
    200,
    JSON.stringify({
      items: [
        {
          node_id: "PR_1",
          html_url: "https://github.com/o/r/pull/7",
          title: "Fix it",
          repository_url: "https://api.github.com/repos/o/r",
          number: 7,
          user: { login: "ann" },
          updated_at: "2026-12-01T00:00:00Z",
        },
      ],
    })
  );
  Assert.deepEqual(
    github.map(item => [item.key, item.detail]),
    [["PR_1", "o/r #7 by ann"]]
  );
  const forgejo = itemsFrom(
    "forgejo",
    200,
    JSON.stringify([
      {
        id: 42,
        html_url: "https://git.example/o/r/issues/3",
        title: "Broken",
        number: 3,
        repository: { full_name: "o/r" },
        user: { login: "bo" },
        updated_at: "2026-12-01T00:00:00Z",
      },
    ])
  );
  Assert.deepEqual(
    forgejo.map(item => [item.key, item.detail]),
    [["42", "o/r #3 by bo"]]
  );
});

add_task(function each_service_asks_its_documented_api() {
  const github = requestFor(
    { service: "github", host: "github.com", query: "is:pr is:open" },
    "tok"
  );
  const url = new URL(github.url);
  Assert.equal(
    url.origin + url.pathname,
    "https://api.github.com/search/issues"
  );
  Assert.equal(url.searchParams.get("q"), "is:pr is:open");
  Assert.equal(github.headers.Authorization, "Bearer tok");
  Assert.ok(
    requestFor(
      { service: "github", host: "ghe.example", query: "x" },
      null
    ).url.startsWith("https://ghe.example/api/v3/search/issues?"),
    "GitHub Enterprise Server answers on its own host"
  );

  const forgejo = new URL(
    requestFor(
      {
        service: "forgejo",
        host: "git.example",
        query: "type=pulls&review_requested=true&state=closed&page=9",
      },
      "tok"
    ).url
  );
  Assert.equal(forgejo.pathname, "/api/v1/repos/issues/search");
  Assert.equal(forgejo.searchParams.get("state"), "open", "only open items");
  Assert.equal(forgejo.searchParams.get("review_requested"), "true");
  Assert.equal(forgejo.searchParams.get("page"), null, "no paging");
});

add_task(function forgejos_assigned_and_mentions_find_pull_requests_too() {
  for (const preset of ["assigned-to-me", "mentions"]) {
    const query = new URLSearchParams(PRESETS.forgejo[preset]);
    Assert.equal(
      query.get("type"),
      null,
      `${preset} asks for issues and pull requests, as GitHub's does`
    );
  }
});

add_task(function gitlab_asks_for_its_lists_of_the_signed_in_user() {
  const reviews = requestFor(
    {
      service: "gitlab",
      host: "gitlab.example",
      query: PRESETS.gitlab["review-requests"] + "&state=closed&page=4",
    },
    "tok"
  );
  const url = new URL(reviews.url);
  Assert.equal(
    url.origin + url.pathname,
    "https://gitlab.example/api/v4/merge_requests"
  );
  Assert.equal(url.searchParams.get("scope"), "reviews_for_me");
  Assert.equal(url.searchParams.get("state"), "opened", "only open items");
  Assert.equal(url.searchParams.get("page"), null, "no paging");
  Assert.equal(url.searchParams.get("type"), null, "the list says the type");
  Assert.equal(reviews.headers.Authorization, "Bearer tok");
  Assert.equal(
    new URL(
      requestFor(
        {
          service: "gitlab",
          host: "gitlab.com",
          query: PRESETS.gitlab["assigned-to-me"],
        },
        null
      ).url
    ).pathname,
    "/api/v4/issues"
  );
  Assert.throws(
    () =>
      requestFor({ service: "gitlab", host: "a@b.example", query: "" }, "tok"),
    /server's name/
  );
});

add_task(function gitlab_items_name_their_project() {
  const items = itemsFrom(
    "gitlab",
    200,
    JSON.stringify([
      {
        id: 99,
        iid: 5,
        web_url: "https://gitlab.example/g/p/-/merge_requests/5",
        title: "Add it",
        references: { full: "g/p!5" },
        author: { username: "cy" },
        updated_at: "2026-12-01T00:00:00Z",
      },
    ])
  );
  Assert.deepEqual(
    items.map(item => [item.key, item.url, item.detail]),
    [["99", "https://gitlab.example/g/p/-/merge_requests/5", "g/p!5 by cy"]]
  );
  Assert.equal(itemsFrom("gitlab", 200, "{}"), Outcome.SERVICE_ERROR);
  Assert.equal(itemsFrom("gitlab", 401, ""), Outcome.SIGNED_OUT);
  Assert.equal(
    siteFor({
      service: "gitlab",
      host: "gitlab.example",
      query: PRESETS.gitlab["review-requests"],
    }),
    "https://gitlab.example/dashboard/merge_requests"
  );
});

add_task(function a_request_goes_only_to_the_server_named() {
  for (const host of ["evil.example/x?", "a@b.example", "git.example#x"]) {
    Assert.throws(
      () => requestFor({ service: "forgejo", host, query: "" }, "tok"),
      /server's name/,
      host
    );
  }
  Assert.throws(
    () =>
      requestFor(
        { service: "rss", host: "x", query: "file:///etc/passwd" },
        null
      ),
    /web page's/
  );
});

add_task(function a_service_that_asks_for_a_pause_gets_it() {
  const now = Date.UTC(2026, 11, 9);
  Assert.equal(
    pauseFrom(503, new Headers({ "retry-after": "120" }), now),
    120_000
  );
  Assert.equal(
    pauseFrom(
      403,
      new Headers({
        "x-ratelimit-remaining": "0",
        "x-ratelimit-reset": String(now / 1000 + 60),
      }),
      now
    ),
    60_000
  );
  Assert.equal(pauseFrom(200, new Headers(), now), null);
});

/**
 * A device with one Satellite Feed, fetched through `respond`.
 *
 * @param {string} name
 * @param {Function} respond `(url, options) => response`, or a throw.
 * @param {object} [options]
 * @param {boolean} [options.hideRead] Whether the feed hides read posts.
 * @param {?object} [options.source] The service, host and query, for a feed
 *   that is not RSS.
 * @param {Function} [options.icon] `site => icon`, or a throw.
 */
async function aFeed(
  name,
  respond,
  { hideRead = false, source = null, icon = () => null } = {}
) {
  const dev = await device(name);
  const engine = dev.make();
  const ws = await engine.mutate({
    kind: "addWorkspace",
    name: "W",
    now: 1000,
  });
  const feed = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    now: 1000,
    ops: [
      { kind: "addGroup", parent: ws, name: "Night Notes", id: feed },
      {
        kind: "setSource",
        id: feed,
        service: "rss",
        host: "notes.example",
        query: "https://notes.example/feed.xml",
        ...source,
        everyMinutes: 30,
        hideRead,
      },
    ],
  });
  const requests = [];
  const iconRequests = [];
  const feeds = new Feeds(engine, {
    fetchIcon: async site => {
      iconRequests.push(site);
      return icon(site);
    },
    statePath: PathUtils.join(
      await makeTempDir(`sval-${name}-feeds`),
      "f.json"
    ),
    fetch: async (url, options) => {
      requests.push({ url, options });
      return respond(url, options);
    },
  });
  registerCleanupFunction(async () => {
    await within(feeds.settled(), 10_000, "the feed's work settling");
    feeds.stop();
  });
  return { dev, engine, ws, feed, feeds, requests, iconRequests };
}

function served(text, headers = {}) {
  return { status: 200, headers: new Headers(headers), text };
}

async function itemTabs(engine, feed) {
  const { nodes } = await engine.tree();
  return Object.entries(nodes)
    .filter(([, node]) => node.placement?.parent === feed)
    .sort(([, a], [, b]) => (a.placement.order < b.placement.order ? -1 : 1))
    .map(([id, node]) => ({ id, ...node.content }));
}

add_task(async function items_are_local_tabs_in_the_services_order() {
  const { engine, feed, feeds } = await aFeed("feed-items", () => served(RSS));
  await feeds.start();
  await feeds.refresh(feed);
  const tabs = await itemTabs(engine, feed);
  Assert.deepEqual(
    tabs.map(tab => [tab.name, tab.local]),
    [
      ["Newer post", true],
      ["Older <b>post</b>", true],
    ]
  );
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.OK);
  Assert.deepEqual(feeds.itemOf(feed, tabs[1].id), {
    detail: "Ann",
    title: "Older <b>post</b>",
    url: tabs[1].url,
    unread: true,
  });
  feeds.markOpened(feed, tabs[1].id);
  Assert.equal(feeds.itemOf(feed, tabs[1].id).unread, false);
});

/**
 * A build that shows a feed as an ordinary group can put a tab or a group in
 * it. That stays the user's, and moves out to just after the feed.
 */
add_task(async function what_an_older_build_put_in_a_feed_moves_out() {
  // The service lists the same posts again: unchanged since it last
  // answered, the case a refresh meets most often.
  let answered = false;
  const { engine, ws, feed, feeds } = await aFeed("feed-strays", () => {
    if (answered) {
      return { status: 304, headers: new Headers(), text: "" };
    }
    answered = true;
    return served(RSS, { etag: '"one"' });
  });
  await feeds.start();
  await feeds.refresh(feed);
  const next = crypto.randomUUID();
  const tab = crypto.randomUUID();
  const group = crypto.randomUUID();
  await engine.mutate({
    kind: "batch",
    now: 2000,
    ops: [
      {
        kind: "addTab",
        parent: ws,
        name: "Next",
        url: "https://next.example/",
        id: next,
        before: feed,
      },
      {
        kind: "addTab",
        parent: feed,
        name: "Mine",
        url: "https://mine.example/",
        id: tab,
      },
      { kind: "addGroup", parent: feed, name: "Kept", id: group },
    ],
  });
  const children = parent =>
    engine.tree().then(({ nodes }) =>
      Object.entries(nodes)
        .filter(([, node]) => node.placement?.parent === parent)
        .sort(([, a], [, b]) =>
          a.placement.order < b.placement.order ? -1 : 1
        )
        .map(([id]) => id)
    );
  const strays = (await children(feed)).filter(
    id => id === tab || id === group
  );
  await feeds.refresh(feed, { asked: true });
  const { nodes } = await engine.tree();
  Assert.ok(nodes[tab] && nodes[group], "nothing the user put there goes");
  const order = await children(ws);
  Assert.deepEqual(
    order.slice(order.indexOf(feed)),
    [feed, ...strays, next],
    "each moves out to just after the feed, in its order"
  );
  Assert.deepEqual(
    (await itemTabs(engine, feed)).map(item => item.local),
    [true, true],
    "the feed holds its items alone"
  );
});

add_task(async function another_device_gets_the_feed_and_none_of_its_items() {
  const { dev, engine, feed, feeds } = await aFeed("feed-peer", () =>
    served(RSS)
  );
  await feeds.start();
  await feeds.refresh(feed);
  await engine.sync(WORKSPACE, 2000);

  const peer = dev.make({
    root: await makeTempDir("sval-feed-peer-other"),
    deviceId: crypto.getRandomValues(new Uint8Array(16)),
  });
  await peer.sync(WORKSPACE, 3000);
  const { nodes } = await peer.tree();
  Assert.equal(nodes[feed]?.source?.query, "https://notes.example/feed.xml");
  Assert.deepEqual(await itemTabs(peer, feed), [], "no item reached the peer");
});

add_task(
  async function a_closed_item_stays_closed_until_the_service_drops_it() {
    let body = RSS;
    const { engine, feed, feeds } = await aFeed("feed-dismiss", () =>
      served(body)
    );
    await feeds.start();
    await feeds.refresh(feed);
    const [newer] = await itemTabs(engine, feed);
    await engine.mutate({ kind: "remove", id: newer.id, now: 2000 });

    await feeds.refresh(feed);
    Assert.deepEqual(
      (await itemTabs(engine, feed)).map(tab => tab.name),
      ["Older <b>post</b>"],
      "the closed item does not come back"
    );

    body = RSS.replace(/<item><title>Newer[\s\S]*?<\/item>/, "");
    await feeds.refresh(feed);
    body = RSS;
    await feeds.refresh(feed);
    Assert.deepEqual(
      (await itemTabs(engine, feed)).map(tab => tab.name),
      ["Newer post", "Older <b>post</b>"],
      "listed again after the service dropped it, the item is new"
    );
  }
);

add_task(async function a_failed_fetch_changes_no_tab() {
  let fail = false;
  const { engine, feed, feeds } = await aFeed("feed-fail", () => {
    if (fail) {
      throw new Error("network error");
    }
    return served(RSS, { etag: '"v1"' });
  });
  await feeds.start();
  await feeds.refresh(feed);
  const before = await itemTabs(engine, feed);

  fail = true;
  await feeds.refresh(feed);
  Assert.deepEqual(await itemTabs(engine, feed), before);
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.OFFLINE);
  Assert.ok(feeds.statusOf(feed).updatedAt, "the last success is kept");
});

add_task(
  async function a_conditional_request_that_changed_nothing_keeps_the_tabs() {
    let calls = 0;
    const { engine, feed, feeds, requests } = await aFeed("feed-304", () =>
      ++calls === 1
        ? served(RSS, { etag: '"v1"' })
        : { status: 304, headers: new Headers(), text: "" }
    );
    await feeds.start();
    await feeds.refresh(feed);
    const before = await itemTabs(engine, feed);
    await feeds.refresh(feed);
    Assert.equal(requests.at(-1).options.headers["If-None-Match"], '"v1"');
    Assert.deepEqual(await itemTabs(engine, feed), before);
    Assert.equal(feeds.statusOf(feed).status, FeedStatus.OK);
  }
);

add_task(async function a_refused_sign_in_marks_the_feed_signed_out() {
  const { engine, feed, feeds } = await aFeed("feed-401", () => ({
    status: 401,
    headers: new Headers(),
    text: "",
  }));
  await feeds.start();
  await feeds.refresh(feed);
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.SIGNED_OUT);
  Assert.deepEqual(await itemTabs(engine, feed), []);
});

add_task(async function a_reordered_list_reorders_the_tabs() {
  let body = RSS;
  const { engine, feed, feeds } = await aFeed("feed-order", () => served(body));
  await feeds.start();
  await feeds.refresh(feed);
  body = RSS.replace("Mon, 07 Dec 2026", "Wed, 09 Dec 2026");
  await feeds.refresh(feed);
  Assert.deepEqual(
    (await itemTabs(engine, feed)).map(tab => tab.name),
    ["Older <b>post</b>", "Newer post"]
  );
});

add_task(async function a_feed_reads_with_its_workspaces_cookies_and_token() {
  const { feed, feeds, requests } = await aFeed("feed-secret", () =>
    served(RSS)
  );
  await feeds.start();
  Assert.ok(!(await feeds.hasSecret(feed)), "no password yet");
  await feeds.setSecret(feed, "dXNlcjpwdw==");
  Assert.ok(await feeds.hasSecret(feed), "an RSS feed keeps its password");
  const last = requests.at(-1);
  Assert.equal(last.options.headers.Authorization, "Basic dXNlcjpwdw==");
  Assert.equal(last.options.userContextId, 0, "a shared Workspace's jar");
});

add_task(function a_password_never_goes_over_plain_http() {
  const plain = requestFor(
    { service: "rss", host: "notes.example", query: "http://notes.example/f" },
    "dXNlcjpwdw=="
  );
  Assert.equal(plain.headers.Authorization, undefined);
  const secure = requestFor(
    { service: "rss", host: "notes.example", query: "https://notes.example/f" },
    "dXNlcjpwdw=="
  );
  Assert.equal(secure.headers.Authorization, "Basic dXNlcjpwdw==");
});

add_task(async function an_http_feed_sends_no_saved_password() {
  const { engine, feed, feeds, requests } = await aFeed("feed-plain", () =>
    served(RSS)
  );
  await feeds.start();
  await feeds.setSecret(feed, "dXNlcjpwdw==");
  await engine.mutate({
    kind: "setSource",
    id: feed,
    service: "rss",
    host: "notes.example",
    query: "http://notes.example/feed.xml",
    everyMinutes: 30,
    now: 5000,
  });
  await engine.tree();
  await feeds.refresh(feed);
  const last = requests.at(-1);
  Assert.equal(new URL(last.url).protocol, "http:");
  Assert.equal(last.options.headers.Authorization, undefined);
});

add_task(async function a_token_never_follows_the_feed_to_another_server() {
  const { engine, feed, feeds, requests } = await aFeed("feed-moved", () =>
    served(RSS)
  );
  await feeds.start();
  await feeds.setSecret(feed, "dXNlcjpwdw==");
  await engine.mutate({
    kind: "setSource",
    id: feed,
    service: "rss",
    host: "elsewhere.example",
    query: "https://elsewhere.example/feed.xml",
    everyMinutes: 30,
    now: 5000,
  });
  await engine.tree();
  await feeds.refresh(feed);
  const last = requests.at(-1);
  Assert.equal(new URL(last.url).host, "elsewhere.example");
  Assert.equal(last.options.headers.Authorization, undefined);
});

add_task(async function a_new_address_is_asked_afresh() {
  const { engine, feed, feeds, requests } = await aFeed("feed-readdress", () =>
    served(RSS, {
      etag: '"old"',
      "last-modified": "Mon, 07 Dec 2026 10:00:00 GMT",
    })
  );
  await feeds.start();
  await feeds.refresh(feed);
  await engine.mutate({
    kind: "setSource",
    id: feed,
    service: "rss",
    host: "elsewhere.example",
    query: "https://elsewhere.example/feed.xml",
    everyMinutes: 30,
    now: 5000,
  });
  await engine.tree();
  await feeds.refresh(feed);
  const last = requests.find(
    request => new URL(request.url).host === "elsewhere.example"
  );
  Assert.ok(last, "the new address is asked");
  Assert.equal(
    last.options.headers["If-None-Match"],
    undefined,
    "the old address's version is no answer for the new one"
  );
  Assert.equal(last.options.headers["If-Modified-Since"], undefined);
});

add_task(async function a_search_changed_while_a_fetch_runs_is_fetched() {
  let release, asked;
  const gate = new Promise(resolve => (release = resolve));
  const fetching = new Promise(resolve => (asked = resolve));
  const OTHER = RSS.replace("Newer post", "Elsewhere post");
  const { engine, feed, feeds, requests } = await aFeed(
    "feed-changed-mid-fetch",
    async url => {
      if (url.includes("notes.example")) {
        asked();
        await gate;
        return served(RSS);
      }
      return served(OTHER);
    }
  );
  await feeds.start();
  const first = feeds.refresh(feed);
  await within(fetching, 10_000, "the first fetch asking");
  await engine.mutate({
    kind: "setSource",
    id: feed,
    service: "rss",
    host: "elsewhere.example",
    query: "https://elsewhere.example/feed.xml",
    everyMinutes: 30,
    now: 5000,
  });
  await engine.tree();
  const second = feeds.refresh(feed);
  release();
  await first;
  await second;
  Assert.equal(
    new URL(requests.at(-1).url).host,
    "elsewhere.example",
    "the new address is fetched"
  );
  Assert.deepEqual(
    (await itemTabs(engine, feed)).map(tab => tab.name),
    ["Elsewhere post", "Older <b>post</b>"],
    "with none of the old address's posts filed under it"
  );
});

add_task(async function show_hidden_during_a_fetch_files_each_item_once() {
  let gate = null;
  let asked;
  const { engine, feed, feeds } = await aFeed(
    "feed-show-mid-fetch",
    async () => {
      if (gate) {
        asked();
        await gate;
      }
      return served(RSS);
    }
  );
  await feeds.start();
  await feeds.refresh(feed);
  const [newer] = await itemTabs(engine, feed);
  await engine.mutate({ kind: "remove", id: newer.id, now: 2000 });
  await feeds.refresh(feed);

  let release;
  gate = new Promise(resolve => (release = resolve));
  const fetching = new Promise(resolve => (asked = resolve));
  const fetched = feeds.refresh(feed);
  await within(fetching, 10_000, "the fetch asking");
  feeds.setShowHidden(feed, true);
  release();
  await fetched;
  await within(feeds.settled(), 10_000, "the filing settling");
  Assert.deepEqual(
    (await itemTabs(engine, feed)).map(tab => tab.name),
    ["Newer post", "Older <b>post</b>"],
    "the hidden item comes back once"
  );
});

add_task(async function try_again_fetches_through_a_pause() {
  let calls = 0;
  const { feed, feeds, requests } = await aFeed("feed-try-again", () =>
    ++calls === 1
      ? {
          status: 503,
          headers: new Headers({ "retry-after": "3600" }),
          text: "",
        }
      : served(RSS)
  );
  await feeds.start();
  await feeds.refresh(feed);
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.OFFLINE);
  const asked = requests.length;
  await feeds.refresh(feed);
  Assert.equal(
    requests.length,
    asked,
    "a fetch of its own waits out the pause"
  );
  await feeds.refresh(feed, { asked: true });
  Assert.equal(requests.length, asked + 1, "Try Again asks at once");
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.OK);
});

add_task(async function try_again_replaces_a_request_that_hangs() {
  let hang = false;
  let hung;
  const hanging = new Promise(resolve => (hung = resolve));
  const { feed, feeds, requests } = await aFeed(
    "feed-hung",
    (url, { signal }) => {
      if (!hang) {
        return served(RSS);
      }
      hang = false;
      hung();
      return new Promise((_, reject) =>
        signal.addEventListener("abort", () => reject(new Error("cancelled")))
      );
    }
  );
  await feeds.start();
  await feeds.refresh(feed);
  const before = requests.length;
  hang = true;
  const stuck = feeds.refresh(feed);
  await within(hanging, 10_000, "the request hanging");
  const again = feeds.refresh(feed, { asked: true });
  await within(stuck, 10_000, "the hung request ending");
  Assert.equal(
    feeds.statusOf(feed).status,
    FeedStatus.OK,
    "a request the user replaced does not mark the feed offline"
  );
  await within(again, 10_000, "Try Again's own request");
  Assert.equal(requests.length, before + 2, "Try Again sends its own");
  Assert.equal(feeds.statusOf(feed).status, FeedStatus.OK);
  Assert.ok(!feeds.statusOf(feed).busy, "the feed stops spinning");
});

add_task(async function an_item_tab_the_user_moved_on_is_left_alone() {
  const { engine, feed, feeds } = await aFeed("feed-browsed", () =>
    served(RSS)
  );
  await feeds.start();
  await feeds.refresh(feed);
  const [newer] = await itemTabs(engine, feed);
  await engine.mutate({
    kind: "setContent",
    id: newer.id,
    name: "The page's own title",
    url: "https://notes.example/2#comments",
    icon: "https://notes.example/icon.png",
    local: true,
    now: 2000,
  });
  await feeds.refresh(feed);
  const [after] = await itemTabs(engine, feed);
  Assert.deepEqual(
    [after.name, after.url, after.icon],
    [
      "The page's own title",
      "https://notes.example/2#comments",
      "https://notes.example/icon.png",
    ],
    "a fetch that lists the item as before leaves its tab as the user has it"
  );
});

const { HttpServer } = ChromeUtils.importESModule(
  "resource://testing-common/httpd.sys.mjs"
);
const { fetchSiteIcon, fetchSource, iconsNamed, MAX_RESPONSE_BYTES } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalFeeds.sys.mjs"
  );

/** A local server for the network read, stopped when the file ends. */
function aServer() {
  const server = new HttpServer();
  server.start(-1);
  registerCleanupFunction(() => new Promise(resolve => server.stop(resolve)));
  return {
    server,
    origin: `http://localhost:${server.identity.primaryPort}`,
  };
}

add_task(async function a_feed_reads_with_its_jars_cookies_alone() {
  const { server, origin } = aServer();
  server.registerPathHandler("/feed", (request, response) => {
    response.setHeader("Content-Type", "text/plain", false);
    response.write(
      request.hasHeader("Cookie") ? request.getHeader("Cookie") : "none"
    );
  });
  Services.cookies.add(
    "localhost",
    "/",
    "jar",
    "two",
    false,
    false,
    false,
    Date.now() + 3600 * 1000,
    { userContextId: 2 },
    Ci.nsICookie.SAMESITE_LAX,
    Ci.nsICookie.SCHEME_HTTP
  );
  registerCleanupFunction(() => Services.cookies.removeAll());

  const isolated = await fetchSource(`${origin}/feed`, {
    headers: {},
    userContextId: 2,
  });
  Assert.equal(isolated.text, "jar=two", "the Workspace's own jar answers");
  const shared = await fetchSource(`${origin}/feed`, {
    headers: {},
    userContextId: 0,
  });
  Assert.equal(shared.text, "none", "another jar's cookies stay there");
});

add_task(async function a_feed_is_read_in_the_encoding_it_names() {
  const { server, origin } = aServer();
  // "Café" in ISO-8859-1: é is the one byte 0xE9.
  const latin1 = '<?xml version="1.0" encoding="ISO-8859-1"?><t>Caf\u00e9</t>';
  server.registerPathHandler("/declared", (request, response) => {
    response.setHeader("Content-Type", "application/rss+xml", false);
    response.write(latin1);
  });
  server.registerPathHandler("/header", (request, response) => {
    response.setHeader(
      "Content-Type",
      "application/rss+xml; charset=windows-1252",
      false
    );
    response.write("<t>Caf\u00e9</t>");
  });
  for (const [path, what] of [
    ["/declared", "the XML declaration's encoding"],
    ["/header", "the Content-Type's charset"],
  ]) {
    const { text } = await fetchSource(`${origin}${path}`, {
      headers: {},
      userContextId: 0,
    });
    Assert.ok(text.includes("Caf\u00e9"), `read in ${what}`);
  }
});

add_task(async function a_response_past_the_limit_is_refused() {
  const { server, origin } = aServer();
  server.registerPathHandler("/big", (request, response) => {
    response.setHeader("Content-Type", "text/plain", false);
    response.write("x".repeat(MAX_RESPONSE_BYTES + 1));
  });
  await Assert.rejects(
    fetchSource(`${origin}/big`, { headers: {}, userContextId: 0 }),
    /too large/
  );
});

add_task(async function a_server_that_never_answers_is_given_up_on() {
  const { server, origin } = aServer();
  const held = [];
  let reached;
  server.registerPathHandler("/hang", (request, response) => {
    response.processAsync();
    held.push(response);
    reached?.();
  });
  const release = () => held.splice(0).forEach(response => response.finish());
  // The server stops only once its responses end.
  registerCleanupFunction(release);

  await Assert.rejects(
    fetchSource(`${origin}/hang`, {
      headers: {},
      userContextId: 0,
      timeoutMs: 100,
    }),
    /timed out/
  );

  const asked = new Promise(resolve => (reached = resolve));
  const cancel = new AbortController();
  const cancelled = fetchSource(`${origin}/hang`, {
    headers: {},
    userContextId: 0,
    signal: cancel.signal,
  });
  await within(asked, 10_000, "the server being asked");
  cancel.abort();
  await Assert.rejects(
    within(cancelled, 10_000, "the request ending"),
    /cancelled/
  );
  release();
});

add_task(async function a_token_is_never_carried_through_a_redirect() {
  const { server, origin } = aServer();
  let reached = false;
  server.registerPathHandler("/moved", (request, response) => {
    response.setStatusLine(request.httpVersion, 302, "Found");
    response.setHeader("Location", `${origin}/elsewhere`, false);
  });
  server.registerPathHandler("/elsewhere", (request, response) => {
    reached = true;
    response.write("ok");
  });
  await Assert.rejects(
    fetchSource(`${origin}/moved`, {
      headers: { Authorization: "Bearer tok" },
      userContextId: 0,
    }),
    /network error/
  );
  Assert.ok(!reached, "the redirect's target was never asked");
  const plain = await fetchSource(`${origin}/moved`, {
    headers: {},
    userContextId: 0,
  });
  Assert.equal(plain.text, "ok", "a feed with no token follows a redirect");
  Assert.equal(plain.status, 200, "and reads the answer it led to");
  Assert.equal(plain.url, `${origin}/elsewhere`);
});

add_task(function a_websites_icons_are_ranked_for_a_row() {
  Assert.deepEqual(
    iconsNamed(
      `<link rel="stylesheet" href="a.css">
       <link rel="icon" sizes="16x16" href="16.png">
       <link rel="icon" sizes="192x192" href="192.png">
       <link rel="shortcut icon" sizes="32x32" href="32.png">
       <link rel="icon" media="(prefers-color-scheme: dark)" href="dark.svg">
       <link rel="icon" href="javascript:alert(1)">
       <link rel="icon" href="/y.svg">`,
      "https://news.example/front/"
    ),
    [
      "https://news.example/y.svg",
      "https://news.example/front/32.png",
      "https://news.example/front/192.png",
      "https://news.example/front/16.png",
    ]
  );
});

add_task(async function a_websites_icon_is_read_without_cookies() {
  const { server, origin } = aServer();
  const asked = [];
  const serve = (path, type, body) =>
    server.registerPathHandler(path, (request, response) => {
      asked.push([path, request.hasHeader("Cookie")]);
      response.setHeader("Content-Type", type, false);
      response.setHeader("Set-Cookie", "left=1", false);
      response.write(body);
    });
  serve("/named", "text/html", '<link rel="icon" href="/y.png">');
  serve("/y.png", "image/png", "named");
  serve("/gone", "text/html", '<link rel="icon" href="/missing.png">');
  serve("/favicon.ico", "image/x-icon", "root");
  Services.cookies.removeAll();
  Services.cookies.add(
    "localhost",
    "/",
    "jar",
    "one",
    false,
    false,
    false,
    Date.now() + 3600 * 1000,
    {},
    Ci.nsICookie.SAMESITE_LAX,
    Ci.nsICookie.SCHEME_HTTP
  );
  const options = { userContextId: 0, draw: async url => url };
  Assert.equal(
    await fetchSiteIcon(`${origin}/named`, options),
    `data:image/png;base64,${btoa("named")}`
  );
  Assert.equal(
    await fetchSiteIcon(`${origin}/gone`, options),
    `data:image/x-icon;base64,${btoa("root")}`,
    "the site's own favicon stands in for a named icon that is missing"
  );
  Assert.deepEqual(asked, [
    ["/named", false],
    ["/y.png", false],
    ["/gone", false],
    ["/favicon.ico", false],
  ]);
  Assert.equal(Services.cookies.cookies.length, 1, "no cookie was kept");
  Services.cookies.removeAll();
});

add_task(async function a_feed_keeps_its_websites_icon() {
  let reachable = false;
  const { feed, feeds, iconRequests } = await aFeed(
    "feed-icon",
    () =>
      served(
        `<rss version="2.0"><channel><link>https://news.example/</link></channel></rss>`
      ),
    {
      icon() {
        if (!reachable) {
          throw new Error("network error");
        }
        return "data:image/png;base64,AA==";
      },
    }
  );
  const fetched = async () => {
    await feeds.refresh(feed);
    await within(feeds.settled(), 10_000, "the icon's fetch");
  };
  await feeds.start();
  await fetched();
  Assert.equal(feeds.iconOf(feed), null);
  Assert.equal(iconRequests[0], "https://news.example/");

  reachable = true;
  await fetched();
  Assert.equal(feeds.iconOf(feed), "data:image/png;base64,AA==");
  const asked = iconRequests.length;
  await fetched();
  Assert.equal(
    iconRequests.length,
    asked,
    "a kept icon is not asked for again"
  );
});

add_task(async function a_feeds_items_go_with_it() {
  const { engine, ws, feed, feeds } = await aFeed("feed-gone", () =>
    served(RSS)
  );
  await feeds.start();
  await feeds.refresh(feed);
  const items = (await itemTabs(engine, feed)).map(tab => tab.id);
  // As another device's delete leaves them: the group gone, its local items
  // filed where it stood.
  await engine.mutate({ kind: "removeKeepingChildren", id: feed, now: 6000 });
  await engine.tree();
  await within(feeds.settled(), 10_000, "the feed's work settling");
  const { nodes } = await engine.tree();
  Assert.ok(
    items.every(id => !nodes[id]),
    "the feed's items are removed"
  );
  Assert.ok(nodes[ws], "the Workspace stays");
});

add_task(async function a_read_post_leaves_a_feed_that_hides_them() {
  const { engine, feed, feeds } = await aFeed("feed-read", () => served(RSS), {
    hideRead: true,
  });
  await feeds.start();
  await feeds.refresh(feed);
  const [newer, older] = await itemTabs(engine, feed);
  feeds.markOpened(feed, newer.id);
  Assert.ok(feeds.markRead(feed, newer.id), "the read post's tab closes");
  await engine.mutate({ kind: "remove", id: newer.id, now: Date.now() });
  await feeds.refresh(feed);
  await within(feeds.settled(), 10_000, "the feed's work settling");
  Assert.deepEqual(
    (await itemTabs(engine, feed)).map(tab => tab.id),
    [older.id],
    "the read post stays out of the feed"
  );

  feeds.setShowHidden(feed, true);
  await within(feeds.settled(), 10_000, "the feed's work settling");
  const shown = await itemTabs(engine, feed);
  Assert.deepEqual(
    shown.map(tab => tab.name),
    ["Newer post", "Older <b>post</b>"],
    "Show Hidden Items brings it back"
  );

  feeds.markUnread(feed, shown[0].id);
  feeds.setShowHidden(feed, false);
  await within(feeds.settled(), 10_000, "the feed's work settling");
  const back = await itemTabs(engine, feed);
  Assert.equal(back.length, 2, "an item marked unread stays in the feed");
  Assert.ok(feeds.itemOf(feed, back[0].id).unread, "with its dot");
});

add_task(async function a_feed_that_keeps_read_posts_keeps_them() {
  const { engine, feed, feeds } = await aFeed("feed-keep", () => served(RSS));
  await feeds.start();
  await feeds.refresh(feed);
  const [newer] = await itemTabs(engine, feed);
  feeds.markOpened(feed, newer.id);
  Assert.ok(!feeds.markRead(feed, newer.id), "the read post's tab stays");
});

add_task(function a_feeds_site_is_where_to_find_what_it_showed() {
  Assert.equal(rssSite(RSS), null, "this feed names no site");
  Assert.equal(
    rssSite(
      `<rss version="2.0"><channel><link>https://notes.example/</link></channel></rss>`
    ),
    "https://notes.example/"
  );
  Assert.equal(
    rssSite(
      `<feed xmlns="http://www.w3.org/2005/Atom"><link rel="self" href="https://log.example/feed"/><link href="https://log.example/"/></feed>`
    ),
    "https://log.example/"
  );
  Assert.equal(
    siteFor(
      { service: "rss", host: "n", query: "https://n.example/feed.xml" },
      null
    ),
    "https://n.example/feed.xml",
    "a feed with no site opens itself"
  );
  const github = new URL(
    siteFor({ service: "github", host: "github.com", query: "is:pr is:open" })
  );
  Assert.equal(github.origin + github.pathname, "https://github.com/search");
  Assert.equal(github.searchParams.get("q"), "is:pr is:open");
  Assert.equal(
    siteFor({
      service: "forgejo",
      host: "git.example",
      query: "type=pulls&review_requested=true",
    }),
    "https://git.example/pulls"
  );
});

add_task(
  async function a_read_post_leaves_even_when_the_feed_has_not_changed() {
    let calls = 0;
    const { engine, feed, feeds } = await aFeed(
      "feed-read-304",
      () =>
        ++calls === 1
          ? served(RSS, { etag: '"v1"' })
          : { status: 304, headers: new Headers(), text: "" },
      { hideRead: true }
    );
    await feeds.start();
    await feeds.refresh(feed);
    await feeds.refresh(feed);
    const [newer, older] = await itemTabs(engine, feed);
    feeds.markOpened(feed, newer.id);
    Assert.ok(feeds.markRead(feed, newer.id), "the read post's tab closes");
    await engine.mutate({ kind: "remove", id: newer.id, now: Date.now() });
    await feeds.refresh(feed);
    await within(feeds.settled(), 10_000, "the feed's work settling");
    Assert.deepEqual(
      (await itemTabs(engine, feed)).map(tab => tab.id),
      [older.id]
    );
  }
);

add_task(function each_service_turns_a_signed_out_browser_away_its_own_way() {
  const at = service => ({ service, host: "git.example" });
  Assert.ok(signedOutAnswer(at("forgejo"), 404, null));
  Assert.ok(signedOutAnswer(at("github"), 404, null));
  Assert.ok(!signedOutAnswer(at("forgejo"), 200, null));
  Assert.ok(
    signedOutAnswer(at("gitlab"), 302, "https://git.example/users/sign_in")
  );
  Assert.ok(signedOutAnswer(at("gitlab"), 302, "/users/sign_in"));
  Assert.ok(!signedOutAnswer(at("gitlab"), 404, null));
  Assert.ok(!signedOutAnswer(at("gitlab"), 302, "/o/r/-/issues/3"));
  Assert.ok(!signedOutAnswer(at("rss"), 404, null));
});

/**
 * Each service's sign-in page brings the browser back to the turned-away
 * item, as the service's own Sign in link does.
 */
add_task(function each_sign_in_page_returns_to_the_item() {
  const at = service => ({ service, host: "git.example" });
  Assert.equal(
    signInPageFor(
      { service: "github", host: "github.com" },
      "https://github.com/o/r/pull/3"
    ),
    "https://github.com/login?return_to=https%3A%2F%2Fgithub.com%2Fo%2Fr%2Fpull%2F3"
  );
  Assert.equal(
    signInPageFor(at("forgejo"), "https://git.example/o/r/pulls/3"),
    "https://git.example/user/login?redirect_to=%2Fo%2Fr%2Fpulls%2F3"
  );
  // GitLab keeps where a signed-out browser was going and sends it there
  // once signed in, so the item's own page starts the sign-in.
  Assert.equal(
    signInPageFor(at("gitlab"), "https://git.example/o/r/-/issues/3"),
    "https://git.example/o/r/-/issues/3"
  );
});

/**
 * An item page a token feed's service turns away marks the feed, which the
 * next item page that opens clears.
 */
add_task(async function an_item_page_turned_away_asks_for_a_sign_in() {
  const server = new HttpServer();
  server.registerPathHandler("/o/r/issues/3", (request, response) => {
    response.setStatusLine(request.httpVersion, 404, "Not Found");
  });
  server.registerPathHandler("/o/r/issues/4", (request, response) => {
    response.write("open");
  });
  server.start(-1);
  registerCleanupFunction(() => new Promise(done => server.stop(done)));
  const host = `localhost:${server.identity.primaryPort}`;
  const item = number => ({
    id: number,
    html_url: `http://${host}/o/r/issues/${number}`,
    title: `Issue ${number}`,
    number,
    repository: { full_name: "o/r" },
    user: { login: "bo" },
    updated_at: "2026-12-01T00:00:00Z",
  });
  const { engine, feed, feeds } = await aFeed(
    "feed-sign-in-page",
    () => served(JSON.stringify([item(3), item(4)])),
    { source: { service: "forgejo", host, query: "type=issues" } }
  );
  await feeds.start();
  await feeds.refresh(feed);
  const [turnedAway, opens] = await itemTabs(engine, feed);
  const load = url =>
    new Promise(done =>
      NetUtil.asyncFetch(
        NetUtil.newChannel({
          uri: url,
          loadUsingSystemPrincipal: true,
          contentPolicyType: Ci.nsIContentPolicy.TYPE_DOCUMENT,
        }),
        () => done()
      )
    );
  Assert.equal(feeds.statusOf(feed).signInItem, null);
  await within(load(turnedAway.url), 10_000, "the turned-away page");
  Assert.equal(
    feeds.statusOf(feed).signInItem,
    turnedAway.id,
    "the 404 asks for a sign-in"
  );
  await within(load(opens.url), 10_000, "an item page that opens");
  Assert.equal(feeds.statusOf(feed).signInItem, null, "an open item clears it");
});
