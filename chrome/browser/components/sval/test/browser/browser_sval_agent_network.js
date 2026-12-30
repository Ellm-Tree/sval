/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * `list_network_requests` and `get_network_request` (agent developer tools
 * spec §4): an agent reads the requests its tab's page made, their headers
 * and bodies, once the user allows the site, and nothing of another tab's
 * or an earlier page's.
 */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);

const NETWORK = ROOT + "sval_agent_network.sjs";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
  // The pages set a cookie in the jar their Workspace uses.
  registerCleanupFunction(() => Services.cookies.removeAll());
});

/**
 * An agent allowed developer tools on example.com, with a tab on the
 * network page tagged `tag`.
 *
 * @param {object} [options] For `agentSetup`.
 * @param {string} [tag]
 * @returns {Promise<object>}
 */
async function networkSetup(options, tag = "a") {
  const setup = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
    ...options,
  });
  await setup.store.setFilePermission(
    setup.agent.agentId,
    "devtools",
    "example.com",
    "allow"
  );
  const { tab } = await setup.call("open_tab", {
    url: `${NETWORK}?page=${tag}`,
  });
  return { ...setup, tab };
}

/**
 * @param {object} read A `list_network_requests` answer.
 * @param {string} query
 * @returns {object|undefined} The listed request for `NETWORK?query`.
 */
function listed(read, query) {
  return read.requests.find(r => r.url === `${NETWORK}?${query}`);
}

/**
 * Lists the tab's requests until the one for `query` has ended.
 *
 * @param {Function} call
 * @param {string} tab
 * @param {string} query
 * @returns {Promise<object>} The last answer.
 */
async function listedOnceEnded(call, tab, query) {
  let read;
  await TestUtils.waitForCondition(async () => {
    read = await call("list_network_requests", { tab });
    return "status" in (listed(read, query) ?? {});
  }, `the request for ${query} ending`);
  return read;
}

add_task(async function a_pages_load_and_bodies_are_read() {
  const { call, tab } = await networkSetup();
  const read = await listedOnceEnded(call, tab, "echo=a");
  Assert.deepEqual(
    read.requests.map(r => r.url),
    ["page=a", "cookie=a", "json=a", "echo=a"].map(q => `${NETWORK}?${q}`),
    "the page's own load, then what it fetched, oldest first"
  );
  const [doc, , json, echo] = read.requests;
  Assert.equal(doc.type, "document");
  Assert.equal(doc.status, 200);
  Assert.equal(doc.mime_type, "text/html");
  Assert.equal(json.method, "GET");
  Assert.equal(json.status, 200);
  Assert.equal(json.mime_type, "application/json");
  Assert.equal(echo.method, "POST");
  for (const request of read.requests) {
    Assert.ok(Number.isFinite(request.started), "each says when it started");
    Assert.ok(Number.isFinite(request.duration_ms), "and how long it took");
    Assert.ok(!("error" in request), "and none failed");
  }

  const { request: jsonRead } = await call("get_network_request", {
    tab,
    request: json.id,
  });
  Assert.deepEqual(JSON.parse(jsonRead.response_body.text), {
    tag: "a",
    ok: true,
  });
  Assert.ok(!jsonRead.response_body.truncated, "a short body is whole");
  Assert.equal(jsonRead.request_body, null, "a GET sends no body");
  Assert.ok(
    jsonRead.response_headers.some(
      h => h.name.toLowerCase() === "content-type"
    ),
    "the response's headers are listed"
  );
  for (const key of ["blocked", "dns", "connect", "tls", "wait", "receive"]) {
    Assert.ok(Number.isFinite(jsonRead.timings[key]), `a ${key} timing`);
  }

  const { request: echoRead } = await call("get_network_request", {
    tab,
    request: echo.id,
  });
  Assert.deepEqual(JSON.parse(echoRead.request_body.text), { posted: "a" });
  Assert.deepEqual(JSON.parse(echoRead.response_body.text), {
    received: JSON.stringify({ posted: "a" }).length,
  });

  await Assert.rejects(
    call("get_network_request", { tab, request: "999999" }),
    e => e.code === "request_gone",
    "a request the tab never kept is gone"
  );
});

/**
 * @param {Array<{name: string, value: string}>} headers A request's
 *   headers, as `get_network_request` answers them.
 * @param {string} name A lowercase header name.
 * @returns {string|undefined} The value of its header `name`.
 */
function headerOf(headers, name) {
  return headers.find(h => h.name.toLowerCase() === name)?.value;
}

/**
 * Reads the Set-Cookie of the `cookie=` response and the Cookie the next
 * request sent with it.
 *
 * @param {Function} call
 * @param {string} tab
 * @returns {Promise<{setCookie: string, cookie: string}>}
 */
async function signInHeaders(call, tab) {
  const read = await listedOnceEnded(call, tab, "echo=a");
  const { request: set } = await call("get_network_request", {
    tab,
    request: listed(read, "cookie=a").id,
  });
  const { request: sent } = await call("get_network_request", {
    tab,
    request: listed(read, "json=a").id,
  });
  return {
    setCookie: headerOf(set.response_headers, "set-cookie"),
    cookie: headerOf(sent.request_headers, "cookie"),
  };
}

add_task(async function a_shared_workspaces_cookies_are_blank() {
  const { call, tab } = await networkSetup();
  Assert.deepEqual(
    await signInHeaders(call, tab),
    { setCookie: "", cookie: "" },
    "the headers are listed with their values blank"
  );
});

add_task(async function an_isolated_workspaces_cookies_are_shown() {
  const { call, tab } = await networkSetup({ isolated: true });
  const { setCookie, cookie } = await signInHeaders(call, tab);
  Assert.ok(setCookie.startsWith("sval_net=secret"), "Set-Cookie is shown");
  Assert.equal(cookie, "sval_net=secret", "and the Cookie sent with it");
});

add_task(async function a_denied_site_gives_no_requests() {
  const { call, alerts, store, agent } = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  const { tab } = await call("open_tab", { url: `${NETWORK}?page=a` });
  const asking = call("list_network_requests", { tab });
  const doc = await alertIn();
  Assert.equal(doc.dataset.kind, "devtools");
  await choose(doc, "deny");
  await Assert.rejects(
    asking,
    e => e.code === "devtools_denied" && !("requests" in (e.details ?? {})),
    "a denied site answers devtools_denied and no requests"
  );
  Assert.equal(store.policyOf(agent.agentId).devtools["example.com"], "deny");
  await Assert.rejects(
    call("get_network_request", { tab, request: "1" }),
    e => e.code === "devtools_denied",
    "and reads no request either"
  );
  Assert.equal(alerts.opened, 1, "without asking again");
});

add_task(async function a_cursor_reads_only_what_came_since() {
  const { call, tab, tabs, agent } = await networkSetup();
  const first = await listedOnceEnded(call, tab, "echo=a");
  const before = new Set(first.requests.map(r => r.id));
  // A request is listed again as it ends, which can come after its status.
  let none = first;
  await TestUtils.waitForCondition(async () => {
    none = await call("list_network_requests", {
      tab,
      cursor: none.cursor,
    });
    return !none.requests.length;
  }, "every request the page made has ended");
  const { browser } = await tabs.tabIn(agent, tab);
  await SpecialPowers.spawn(browser, [], () => {
    content.postMessage("later", "*");
  });
  let since;
  await TestUtils.waitForCondition(async () => {
    since = await call("list_network_requests", {
      tab,
      cursor: none.cursor,
    });
    return "status" in (listed(since, "json=later") ?? {});
  }, "the page fetches again");
  Assert.ok(
    since.requests.every(
      r => r.url === `${NETWORK}?json=later` && !before.has(r.id)
    ),
    "only the request made since"
  );
});

add_task(async function another_tabs_requests_never_appear() {
  const { call, tab } = await networkSetup();
  const second = await call("open_tab", { url: `${NETWORK}?page=b` });
  await listedOnceEnded(call, second.tab, "echo=b");
  const read = await listedOnceEnded(call, tab, "echo=a");
  Assert.ok(
    read.requests.every(r => !r.url.endsWith("=b")),
    "the first tab holds none of the second tab's requests"
  );
});

add_task(async function a_new_page_starts_a_new_list() {
  const { call, tab } = await networkSetup();
  const old = await listedOnceEnded(call, tab, "echo=a");
  await call("navigate_tab", { tab, to: `${NETWORK}?redirect=c` });
  const read = await listedOnceEnded(call, tab, "echo=c");
  Assert.deepEqual(
    read.requests.map(r => r.url),
    ["redirect=c", "page=c", "cookie=c", "json=c", "echo=c"].map(
      q => `${NETWORK}?${q}`
    ),
    "the navigation with its redirect, then the new page's requests"
  );
  Assert.equal(read.requests[0].status, 302);
  await Assert.rejects(
    call("get_network_request", { tab, request: listed(old, "json=a").id }),
    e => e.code === "request_gone",
    "the earlier page's requests are gone"
  );
});

/**
 * Waits until the page in `bc` has made its requests, however they ended.
 *
 * @param {BrowsingContext|object} bc A browsing context, or a `<browser>`.
 * @param {string} what
 */
async function pageDone(bc, what) {
  await within(
    SpecialPowers.spawn(bc, [], () =>
      ContentTaskUtils.waitForCondition(
        () => content.document.body?.dataset.done === "true",
        "the page's requests"
      )
    ),
    10_000,
    what
  );
}

/**
 * Adds a frame at `src` to `browser`'s page, and waits for the frame's page
 * to have made its requests.
 *
 * @param {object} browser
 * @param {string} src
 */
async function addFrame(browser, src) {
  const bc = await SpecialPowers.spawn(browser, [src], async frameSrc => {
    const frame = content.document.createElement("iframe");
    frame.src = frameSrc;
    const loaded = new Promise(resolve =>
      frame.addEventListener("load", resolve, { once: true })
    );
    content.document.body.append(frame);
    await loaded;
    return frame.browsingContext;
  });
  await pageDone(bc, `the frame at ${src}`);
}

/**
 * What a frame sends is the frame's site's: it is left out while the agent
 * may not read that site, as a screenshot leaves the frame blank.
 */
add_task(async function an_unreadable_frames_requests_are_left_out() {
  const { call, tab, tabs, agent } = await networkSetup({
    sites: { "example.com": "allow", "example.org": "deny" },
    changes: { "example.com": "allow" },
  });
  await listedOnceEnded(call, tab, "echo=a");
  const { browser } = await tabs.tabIn(agent, tab);
  await addFrame(
    browser,
    `${NETWORK.replace("://example.com/", "://example.org/")}?page=f`
  );
  await addFrame(browser, `${NETWORK}?page=g`);
  const read = await listedOnceEnded(call, tab, "echo=g");
  Assert.ok(listed(read, "page=g"), "a readable frame's load is listed");
  Assert.ok(listed(read, "json=g"), "and what it fetched");
  Assert.ok(
    read.requests.every(r => !r.url.startsWith("https://example.org/")),
    "nothing the example.org frame sent is listed"
  );
  const ids = new Set(read.requests.map(r => Number(r.id)));
  const hidden = [...Array(Math.max(...ids)).keys()]
    .map(i => i + 1)
    .find(id => !ids.has(id));
  Assert.ok(hidden, "the tab recorded the frame's requests");
  await Assert.rejects(
    call("get_network_request", { tab, request: String(hidden) }),
    e => e.code === "request_gone",
    "and none of them is read"
  );
});

/**
 * Whether sign-ins are blanked follows the Workspace (spec §2): an
 * isolated tab in a shared Workspace has a jar of its own, and its
 * cookies are still blank.
 */
add_task(async function an_isolated_tab_in_a_shared_workspace_is_blank() {
  const { call, tab, tabs, agent, win } = await networkSetup();
  await listedOnceEnded(call, tab, "echo=a");
  await SvalPanel.engine.mutate({
    kind: "setIsolation",
    id: tab,
    isolated: true,
    now: Date.now(),
  });
  await within(win.SvalPanel.refresh(), 10_000, "the agent's panel redraw");
  await TestUtils.waitForCondition(
    async () => (await tabs.tabIn(agent, tab)).tab.userContextId !== 0,
    "the tab reopens in a jar of its own"
  );
  Assert.deepEqual(
    await signInHeaders(call, tab),
    { setCookie: "", cookie: "" },
    "the headers are listed with their values blank"
  );
});

/**
 * A tab another agent's Workspace takes keeps nothing the first agent's
 * recording held.
 */
add_task(async function a_tab_moved_to_another_agent_carries_no_requests() {
  const first = await networkSetup();
  await listedOnceEnded(first.call, first.tab, "echo=a");
  const second = await agentSetup({
    sites: { "example.com": "allow" },
    changes: { "example.com": "allow" },
  });
  await second.store.setFilePermission(
    second.agent.agentId,
    "devtools",
    "example.com",
    "allow"
  );
  const { tab: found } = await first.tabs.tabIn(first.agent, first.tab);
  const moved = second.win.gBrowser.adoptTab(found, { selectTab: false });
  await TestUtils.waitForCondition(
    () =>
      second.gate.agentOf(moved.linkedBrowser)?.agentId ===
      second.agent.agentId,
    "the tab is the second agent's"
  );
  await within(
    second.win.SvalPanel.observer.settled(),
    10_000,
    "the second agent's window filing the tab"
  );
  const read = await second.call("list_network_requests", {
    tab: first.tab,
  });
  Assert.deepEqual(read.requests, [], "none of the first agent's requests");
});

/**
 * A page the user loaded while holding the tab opens its own list once
 * they give it back, with nothing they loaded in it.
 */
add_task(async function a_page_loaded_while_the_user_held_the_tab() {
  const { giveBackWorkspace, holdWorkspace } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  );
  const { call, tab, tabs, agent, ws } = await networkSetup();
  await listedOnceEnded(call, tab, "echo=a");
  const { browser } = await tabs.tabIn(agent, tab);
  holdWorkspace(ws, true);
  atTaskEnd(() => giveBackWorkspace(ws));
  const url = `${NETWORK}?page=u`;
  const loaded = BrowserTestUtils.browserLoaded(browser, false, url);
  BrowserTestUtils.startLoadingURIString(browser, url);
  await within(loaded, 10_000, "the user's load");
  await pageDone(browser, "the user's page making its requests");
  giveBackWorkspace(ws);
  await SpecialPowers.spawn(browser, [], () => {
    content.postMessage("back", "*");
  });
  const read = await listedOnceEnded(call, tab, "json=back");
  Assert.deepEqual(
    read.requests.map(r => r.url),
    [`${NETWORK}?json=back`],
    "only what the page sent once it was given back"
  );
});

/**
 * A page shown again from the back-forward cache is created with no new
 * document, and what it sends then is listed as its own.
 */
add_task(async function a_page_back_from_the_cache_lists_its_requests() {
  const { call, tab, tabs, agent } = await networkSetup(undefined, "a&keep");
  await listedOnceEnded(call, tab, "echo=a");
  const { browser } = await tabs.tabIn(agent, tab);
  const kept = browser.browsingContext.currentWindowGlobal.innerWindowId;
  await call("navigate_tab", { tab, to: `${NETWORK}?page=c` });
  await listedOnceEnded(call, tab, "echo=c");
  await call("navigate_tab", { tab, to: "back" });
  Assert.equal(
    browser.browsingContext.currentWindowGlobal.innerWindowId,
    kept,
    "the first page comes back from the back-forward cache"
  );
  await SpecialPowers.spawn(browser, [], () => {
    content.postMessage("again", "*");
  });
  const read = await listedOnceEnded(call, tab, "json=again");
  Assert.deepEqual(
    read.requests.map(r => r.url),
    [`${NETWORK}?json=again`],
    "what the page sent since, and nothing of the page before"
  );
});

/**
 * A navigation's hop through a site the agent may not read is left out, as
 * a frame of that site is, and judged as the tools answer.
 */
add_task(async function a_redirect_through_an_unreadable_site_is_left_out() {
  const { call, tab, store, agent } = await networkSetup({
    sites: { "example.com": "allow", "example.org": "allow" },
    changes: { "example.com": "allow", "example.org": "allow" },
  });
  await listedOnceEnded(call, tab, "echo=a");
  const via = `${NETWORK.replace("://example.com/", "://example.org/")}?to=${encodeURIComponent(`${NETWORK}?page=c`)}`;
  const start = `${NETWORK}?to=${encodeURIComponent(via)}`;
  await call("navigate_tab", { tab, to: start });
  const before = await listedOnceEnded(call, tab, "echo=c");
  const hop = before.requests.find(r => r.url === via);
  Assert.ok(hop, "the hop through example.org is recorded");
  await store.setSiteOpen(agent.agentId, "example.org", "deny");
  const after = await call("list_network_requests", { tab });
  Assert.deepEqual(
    after.requests.map(r => r.url),
    [
      start,
      ...["page=c", "cookie=c", "json=c", "echo=c"].map(q => `${NETWORK}?${q}`),
    ],
    "the hop is left out once the agent may not read its site"
  );
  await Assert.rejects(
    call("get_network_request", { tab, request: hop.id }),
    e => e.code === "request_gone",
    "and it is not read"
  );
});

/** A password with characters each encoding writes its own way. */
const SECRET = 's3cr3t p@ss&"word"';

/**
 * @param {string} text
 * @returns {boolean} Whether `text` holds the secret in any form a request
 *   could carry it.
 */
function holdsSecret(text) {
  return [
    SECRET,
    encodeURIComponent(SECRET),
    new URLSearchParams({ s: SECRET }).toString().slice(2),
    JSON.stringify(SECRET).slice(1, -1),
  ].some(form => text.includes(form));
}

/**
 * An agent's tab on the login page, with `field` filled with the secret
 * while the user held the tab, then given back.
 *
 * @param {string} field The password field's id.
 * @returns {Promise<object>}
 */
async function loginSetup(field) {
  const { giveBackWorkspace, holdWorkspace } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  );
  const setup = await networkSetup();
  const { call, tab, tabs, agent, ws } = setup;
  await listedOnceEnded(call, tab, "echo=a");
  await call("navigate_tab", { tab, to: `${NETWORK}?login` });
  const { browser } = await tabs.tabIn(agent, tab);
  holdWorkspace(ws, true);
  atTaskEnd(() => giveBackWorkspace(ws));
  await SpecialPowers.spawn(browser, [field, SECRET], (id, secret) => {
    content.document.getElementById(id).setUserInput(secret);
  });
  giveBackWorkspace(ws);
  return setup;
}

/**
 * A secret field's value never comes back from the network tools, though
 * the request that carried it went out once the user gave the tab back and
 * its page is gone.
 */
add_task(async function a_posted_password_is_blank() {
  const { call, tab } = await loginSetup("pw");
  await call("click_element", {
    tab,
    ref: await refFor(call, tab, /button "Sign in" \[(e\d+)\]/),
  });
  const read = await listedOnceEnded(call, tab, "echo=done");
  const post = listed(read, "page=done");
  Assert.equal(post.method, "POST", "the form's post loaded the page");
  const { request } = await call("get_network_request", {
    tab,
    request: post.id,
  });
  Assert.ok(
    request.request_body.text.startsWith("pw="),
    "the post's body is read"
  );
  Assert.ok(!holdsSecret(request.request_body.text), "without the password");
  Assert.ok(request.request_body.text.includes("••••"), "which is masked");
});

add_task(async function a_password_in_a_forms_address_is_blank() {
  const { call, tab } = await loginSetup("pw2");
  await call("click_element", {
    tab,
    ref: await refFor(call, tab, /button "Go" \[(e\d+)\]/),
  });
  const read = await listedOnceEnded(call, tab, "echo=got");
  const get = read.requests.find(r => r.url.startsWith(`${NETWORK}?page=got&`));
  Assert.ok(get, "the form's address is listed");
  Assert.ok(!holdsSecret(get.url), "without the password");
  const { request } = await call("get_network_request", {
    tab,
    request: get.id,
  });
  Assert.ok(!holdsSecret(request.url), "in either tool");
  for (const later of read.requests) {
    const { request: sent } = await call("get_network_request", {
      tab,
      request: later.id,
    });
    Assert.ok(
      sent.request_headers.every(h => !holdsSecret(h.value)),
      `nor in a header of ${later.url}, such as its Referer`
    );
  }
});

add_task(async function a_password_a_page_fetches_with_is_blank() {
  const { call, tab } = await loginSetup("pw");
  await call("click_element", {
    tab,
    ref: await refFor(call, tab, /button "Fetch" \[(e\d+)\]/),
  });
  const read = await listedOnceEnded(call, tab, "echo=fetch");
  const { request } = await call("get_network_request", {
    tab,
    request: listed(read, "echo=fetch").id,
  });
  Assert.deepEqual(
    JSON.parse(request.request_body.text),
    { password: "••••" },
    "the JSON body is read with the password masked"
  );
});

/**
 * A value a script set, with no event the page sees, is still caught as
 * the form submits (`DOMFormBeforeSubmit`).
 */
add_task(async function a_password_a_script_set_is_blank_when_posted() {
  const { call, tab, tabs, agent } = await networkSetup();
  await listedOnceEnded(call, tab, "echo=a");
  await call("navigate_tab", { tab, to: `${NETWORK}?login` });
  const { browser } = await tabs.tabIn(agent, tab);
  await SpecialPowers.spawn(browser, [SECRET], secret => {
    content.document.getElementById("pw").value = secret;
  });
  await call("click_element", {
    tab,
    ref: await refFor(call, tab, /button "Sign in" \[(e\d+)\]/),
  });
  const read = await listedOnceEnded(call, tab, "echo=done");
  const { request } = await call("get_network_request", {
    tab,
    request: listed(read, "page=done").id,
  });
  Assert.ok(!holdsSecret(request.request_body.text), "the post holds none");
  Assert.ok(request.request_body.text.includes("••••"), "it is masked");
});

/**
 * Past the most secret values a tab keeps, the tab's requests go with the
 * oldest value, so none is answered with a value no longer blanked.
 */
add_task(async function past_the_secret_cap_earlier_requests_go() {
  const { noteSecrets } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentNetwork.sys.mjs"
  );
  const { call, tab, tabs, agent } = await networkSetup();
  await listedOnceEnded(call, tab, "echo=a");
  await call("navigate_tab", { tab, to: `${NETWORK}?login` });
  const { browser } = await tabs.tabIn(agent, tab);
  await SpecialPowers.spawn(browser, [SECRET], secret => {
    content.document.getElementById("pw").value = secret;
  });
  noteSecrets(browser.browserId, [SECRET]);
  await call("click_element", {
    tab,
    ref: await refFor(call, tab, /button "Fetch" \[(e\d+)\]/),
  });
  const read = await listedOnceEnded(call, tab, "echo=fetch");
  const { id } = listed(read, "echo=fetch");
  const { request } = await call("get_network_request", { tab, request: id });
  Assert.ok(!holdsSecret(request.request_body.text), "blanked while kept");

  noteSecrets(
    browser.browserId,
    Array.from({ length: 32 }, (_, i) => `other secret ${i}`)
  );
  await Assert.rejects(
    call("get_network_request", { tab, request: id }),
    e => e.code === "request_gone",
    "the request that carried the oldest value is gone with it"
  );
  const after = await call("list_network_requests", {
    tab,
    cursor: read.cursor,
  });
  Assert.deepEqual(after.requests, [], "and nothing earlier is listed");
  const fresh = await call("list_network_requests", { tab });
  Assert.deepEqual(fresh.requests, [], "from any cursor");
  Assert.greater(
    (
      await call("list_network_requests", {
        tab,
        cursor: `${read.cursor.split(":")[0]}:0`,
      })
    ).dropped,
    0,
    "the dropped requests are counted"
  );
});

/**
 * @param {object} browser
 * @param {string} src
 * @returns {Promise<BrowsingContext>} A frame at `src` added to the page,
 *   once it has loaded.
 */
async function frameAt(browser, src) {
  return SpecialPowers.spawn(browser, [src], async frameSrc => {
    const frame = content.document.createElement("iframe");
    frame.src = frameSrc;
    const loaded = new Promise(resolve =>
      frame.addEventListener("load", resolve, { once: true })
    );
    content.document.body.append(frame);
    await loaded;
    return frame.browsingContext;
  });
}

/**
 * A password the user typed in a frame's form while they held the tab is
 * blank in the post the frame sends later.
 *
 * @param {string} origin The frame's origin's address of the test site.
 */
async function framePasswordIsBlank(origin) {
  const { giveBackWorkspace, holdWorkspace } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
  );
  const { call, tab, tabs, agent, ws } = await networkSetup({
    sites: { "example.com": "allow", "example.org": "allow" },
    changes: { "example.com": "allow", "example.org": "allow" },
  });
  await listedOnceEnded(call, tab, "echo=a");
  const { browser } = await tabs.tabIn(agent, tab);
  const frame = await frameAt(browser, `${origin}?login`);
  holdWorkspace(ws, true);
  atTaskEnd(() => giveBackWorkspace(ws));
  await SpecialPowers.spawn(frame, [SECRET], secret => {
    content.document.getElementById("pw").setUserInput(secret);
  });
  giveBackWorkspace(ws);
  await SpecialPowers.spawn(frame, [], () => {
    content.document.forms[0].submit();
  });
  let post;
  await TestUtils.waitForCondition(async () => {
    const read = await call("list_network_requests", { tab });
    post = read.requests.find(
      r => r.url === `${origin}?page=done` && "status" in r
    );
    return post;
  }, "the frame's post");
  const { request } = await call("get_network_request", {
    tab,
    request: post.id,
  });
  Assert.ok(
    request.request_body.text.startsWith("pw="),
    "the frame's post is read"
  );
  Assert.ok(!holdsSecret(request.request_body.text), "without the password");
}

add_task(async function a_password_in_a_same_site_frame_is_blank() {
  await framePasswordIsBlank(NETWORK);
});

add_task(async function a_password_in_a_cross_site_frame_is_blank() {
  await framePasswordIsBlank(
    NETWORK.replace("://example.com/", "://example.org/")
  );
});

/**
 * A password field inside a shadow root, open or closed, is found as its
 * form submits.
 */
add_task(async function a_password_in_a_shadow_root_is_blank() {
  for (const mode of ["open", "closed"]) {
    const { call, tab, tabs, agent } = await networkSetup();
    await listedOnceEnded(call, tab, "echo=a");
    await call("navigate_tab", { tab, to: `${NETWORK}?shadow=${mode}` });
    const { browser } = await tabs.tabIn(agent, tab);
    await SpecialPowers.spawn(browser, [SECRET], secret => {
      const host = content.document.getElementById("host");
      host.openOrClosedShadowRoot.querySelector("input").value = secret;
      content.wrappedJSObject.submitForm();
    });
    const read = await listedOnceEnded(call, tab, "echo=done");
    const { request } = await call("get_network_request", {
      tab,
      request: listed(read, "page=done").id,
    });
    Assert.ok(
      !holdsSecret(request.request_body.text),
      `the ${mode} shadow root's password is blank`
    );
    Assert.ok(request.request_body.text.includes("••••"), "and masked");
  }
});

/**
 * A request a page drops while its secure connection is still being made
 * has no security details to report, and logs nothing about their absence.
 */
add_task(async function a_request_dropped_mid_handshake_logs_nothing() {
  // Accepts connections and never answers, so no handshake ends.
  const server = Cc["@mozilla.org/network/server-socket;1"].createInstance(
    Ci.nsIServerSocket
  );
  server.init(-1, true, -1);
  const transports = [];
  const accepted = Promise.withResolvers();
  server.asyncListen({
    onSocketAccepted(_server, transport) {
      transports.push(transport);
      accepted.resolve();
    },
    onStopListening() {},
  });
  const messages = [];
  const ConsoleAPIStorage = Cc["@mozilla.org/consoleAPI-storage;1"].getService(
    Ci.nsIConsoleAPIStorage
  );
  const onConsole = event => {
    messages.push(event.wrappedJSObject?.arguments?.map(String).join(" "));
  };
  ConsoleAPIStorage.addLogEventListener(
    onConsole,
    Services.scriptSecurityManager.getSystemPrincipal()
  );
  try {
    const { call, tab, tabs, agent } = await networkSetup();
    await listedOnceEnded(call, tab, "echo=a");
    const { browser } = await tabs.tabIn(agent, tab);
    const url = `https://127.0.0.1:${server.port}/`;
    await SpecialPowers.spawn(browser, [url], address => {
      content.dropped = new content.AbortController();
      content
        .fetch(address, { mode: "no-cors", signal: content.dropped.signal })
        .catch(() => {});
    });
    await accepted.promise;
    await SpecialPowers.spawn(browser, [], () => content.dropped.abort());
    await TestUtils.waitForCondition(async () => {
      const read = await call("list_network_requests", { tab });
      return "error" in (read.requests.find(r => r.url === url) ?? {});
    }, "the dropped request ending");
    Assert.deepEqual(
      messages.filter(m => /STATE_IS_/.test(m)),
      [],
      "nothing was logged about the missing security details"
    );
  } finally {
    ConsoleAPIStorage.removeLogEventListener(onConsole);
    server.close();
    for (const transport of transports) {
      transport.close(Cr.NS_ERROR_ABORT);
    }
  }
});
