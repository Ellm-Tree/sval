/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * `set_cache` and `emulate` (developer tools spec §7, §8): an agent switches
 * its tab's cache off and sets its viewport, color scheme and network, each
 * of which the page sees, and each ends when the agent passes null, the
 * user takes control or the tab closes (spec §2).
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { emulationOf } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentEmulation.sys.mjs"
);
const { requestScheme } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSiteStyles.sys.mjs"
);

const NOTHING = Object.freeze({
  cache: "on",
  viewport: null,
  color_scheme: null,
  network: null,
});

const EMULATION_PAGE = ROOT + "sval_agent_emulation.html";
const COUNTER = ROOT + "sval_agent_emulation_count.sjs";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/**
 * An agent's tab on `url`.
 *
 * @param {string} url
 * @returns {Promise<object>}
 */
async function emulationSetup(url = EMULATION_PAGE) {
  const setup = await agentSetup({
    sites: { "example.com": "allow", "example.org": "allow" },
    changes: { "example.com": "allow", "example.org": "allow" },
  });
  const { tab } = await setup.call("open_tab", { url });
  const { browser } = await setup.tabs.tabIn(setup.agent, tab);
  return { ...setup, tab, browser };
}

/**
 * @param {string} key
 * @returns {Promise<number>} How many requests for the counter page
 *   `key` reached the server.
 */
async function served(key) {
  const response = await fetch(`${COUNTER}?read=${key}`, {
    cache: "no-store",
  });
  return Number(await response.text());
}

/**
 * Loads the counter page `key` in the agent's tab, from another page, so
 * the load is a navigation the cache may answer.
 *
 * @param {Function} call
 * @param {string} tab
 * @param {string} key
 */
async function navigateToCounter(call, tab, key) {
  await call("navigate_tab", { tab, to: PAGE });
  await call("navigate_tab", { tab, to: `${COUNTER}?key=${key}` });
}

/**
 * @param {object} browser
 * @returns {Promise<object>} What the page's own code sees of its size and
 *   color scheme.
 */
function looks(browser) {
  return SpecialPowers.spawn(browser, [], () => ({
    width: content.innerWidth,
    height: content.innerHeight,
    // The page's own code reads the override: a system caller reads the
    // display's (`nsGlobalWindowInner::GetDevicePixelRatio`).
    ratio: content.wrappedJSObject.eval("devicePixelRatio"),
    dark: content.matchMedia("(prefers-color-scheme: dark)").matches,
  }));
}

/**
 * @param {object} browser On the emulation page.
 * @returns {Promise<object>} What the page, its frame and its worker see of
 *   the network: whether each is online and whether a fetch from each, and
 *   a keep-alive fetch from the page, reaches the server.
 */
function network(browser) {
  return SpecialPowers.spawn(browser, [`${COUNTER}?read=net`], async url => {
    const page = content.wrappedJSObject;
    const frame = content.document.getElementById("frame").contentWindow;
    const worker = await page.workerFetches(url);
    return {
      online: content.navigator.onLine,
      fetches: await page.fetches(url),
      keepalive: await page.fetches(
        url,
        Cu.cloneInto({ keepalive: true }, content)
      ),
      frameOnline: frame.navigator.onLine,
      frameFetches: await frame.fetch(url, { cache: "no-store" }).then(
        () => true,
        () => false
      ),
      workerOnline: worker.online,
      workerFetches: worker.ok,
    };
  });
}

const ONLINE = Object.freeze({
  online: true,
  fetches: true,
  keepalive: true,
  frameOnline: true,
  frameFetches: true,
  workerOnline: true,
  workerFetches: true,
});

add_task(async function the_cache_switched_off_sends_each_load_to_the_server() {
  const { call, tab } = await emulationSetup(PAGE);
  const key = crypto.randomUUID();
  await navigateToCounter(call, tab, key);
  await navigateToCounter(call, tab, key);
  Assert.equal(await served(key), 1, "the cache answers the second load");

  const off = await call("set_cache", { tab, enabled: false });
  Assert.equal(off.cache, "off", "the result says the cache is off");
  await navigateToCounter(call, tab, key);
  Assert.equal(await served(key), 2, "with the cache off, the server does");
  await call("navigate_tab", { tab, to: "reload" });
  Assert.equal(await served(key), 3, "and again on a reload");

  const on = await call("set_cache", { tab, enabled: true });
  Assert.equal(on.cache, "on", "the result says the cache is on");
  await navigateToCounter(call, tab, key);
  Assert.equal(await served(key), 3, "back on, the cache answers again");
});

add_task(async function a_viewport_sizes_the_page_until_it_ends() {
  const { call, tab, browser, win } = await emulationSetup();
  const before = await looks(browser);

  const set = await call("emulate", {
    tab,
    viewport: { width: 400, height: 300, device_scale_factor: 2 },
  });
  Assert.deepEqual(
    set.viewport,
    { width: 400, height: 300, device_scale_factor: 2 },
    "the result names the viewport"
  );
  const small = await looks(browser);
  Assert.equal(small.width, 400, "the page is laid out 400 wide");
  Assert.equal(small.height, 300, "and 300 high");
  Assert.equal(small.ratio, 2, "at the scale asked for");
  const box = browser.getBoundingClientRect();
  sameLength(box.width, 400, "the tab's box holds the width");
  sameLength(box.height, 300, "and the height");

  // Wider than the window: the page is laid out at the width asked for,
  // and the window shows what fits.
  const wide = Math.ceil(win.innerWidth) + 300;
  await call("emulate", { tab, viewport: { width: wide, height: 400 } });
  Assert.equal((await looks(browser)).width, wide, "wider than the window");
  Assert.equal((await looks(browser)).ratio, before.ratio, "at its own scale");

  // A page of another site is loaded in a new top context of the tab.
  await call("emulate", {
    tab,
    viewport: { width: 500, height: 400, device_scale_factor: 1.5 },
  });
  const firstContext = browser.browsingContext;
  await call("navigate_tab", {
    tab,
    to: EMULATION_PAGE.replace("://example.com/", "://example.org/"),
  });
  Assert.notEqual(browser.browsingContext, firstContext, "a new context");
  Assert.deepEqual(
    await looks(browser),
    { width: 500, height: 400, ratio: 1.5, dark: before.dark },
    "the viewport and scale hold on the other site"
  );

  const ended = await call("emulate", { tab, viewport: null });
  Assert.equal(ended.viewport, null, "null ends the viewport");
  Assert.deepEqual(
    await looks(browser),
    before,
    "the page is back to its size"
  );
  Assert.equal(browser.style.width, "", "the tab's box has its own width");
});

add_task(async function a_color_scheme_is_what_the_page_is_told() {
  const { call, tab, browser } = await emulationSetup();
  const { dark: before } = await looks(browser);
  for (const scheme of ["dark", "light"]) {
    const set = await call("emulate", { tab, color_scheme: scheme });
    Assert.equal(set.color_scheme, scheme, "the result names the scheme");
    Assert.equal((await looks(browser)).dark, scheme === "dark", scheme);
  }
  await call("emulate", { tab, color_scheme: "dark" });
  await call("navigate_tab", {
    tab,
    to: EMULATION_PAGE.replace("://example.com/", "://example.org/"),
  });
  Assert.ok((await looks(browser)).dark, "the scheme holds on another site");
  const ended = await call("emulate", { tab, color_scheme: null });
  Assert.equal(ended.color_scheme, null, "null ends the scheme");
  Assert.equal((await looks(browser)).dark, before, "the page's own scheme");
});

add_task(async function offline_reaches_the_frames_and_workers() {
  const { call, tab, browser } = await emulationSetup();
  Assert.deepEqual(await network(browser), ONLINE, "online to begin with");

  const set = await call("emulate", { tab, network: "offline" });
  Assert.equal(set.network, "offline", "the result names the network");
  Assert.deepEqual(
    await network(browser),
    {
      online: false,
      fetches: false,
      keepalive: false,
      frameOnline: false,
      frameFetches: false,
      // A worker takes its onLine from the process (`WorkerPrivate`), and
      // its fetch from the tab.
      workerOnline: true,
      workerFetches: false,
    },
    "the page, its frame and its worker are offline"
  );

  const ended = await call("emulate", { tab, network: null });
  Assert.equal(ended.network, null, "null ends it");
  Assert.deepEqual(await network(browser), ONLINE, "online again");
});

add_task(async function a_speed_is_set_and_ended() {
  const { call, tab, browser } = await emulationSetup();
  for (const speed of ["2g", "3g", "4g"]) {
    const set = await call("emulate", { tab, network: speed });
    Assert.equal(set.network, speed, `the result names ${speed}`);
  }
  Assert.deepEqual(
    await network(browser),
    ONLINE,
    "a slowed tab still loads everything"
  );
  const ended = await call("emulate", { tab, network: null });
  Assert.equal(ended.network, null, "null ends it");
  Assert.equal(emulationOf(browser.browsingContext.browserId).network, null);
});

add_task(async function arguments_out_of_bounds_are_refused() {
  const { call, tab } = await emulationSetup();
  for (const viewport of [
    { width: 100, height: 400 },
    { width: 400, height: 20_000 },
    { width: 400, height: 400, device_scale_factor: 8 },
    { width: 400 },
  ]) {
    await Assert.rejects(
      call("emulate", { tab, viewport }),
      e => e.code === "invalid_arguments",
      JSON.stringify(viewport)
    );
  }
  await Assert.rejects(
    call("emulate", { tab, network: "5g" }),
    e => e.code === "invalid_arguments",
    "an unknown speed"
  );
});

add_task(async function taking_control_ends_every_change() {
  const { call, tab, win, browser } = await layerSetup();
  const before = await looks(browser);
  const context = () => browser.browsingContext;
  await call("set_cache", { tab, enabled: false });
  await call("emulate", {
    tab,
    viewport: { width: 400, height: 300, device_scale_factor: 2 },
    color_scheme: before.dark ? "light" : "dark",
    network: "offline",
  });
  Assert.ok(
    context().defaultLoadFlags & Ci.nsIRequest.LOAD_BYPASS_CACHE,
    "the cache is off"
  );
  Assert.ok(context().forceOffline, "the tab is offline");

  await takeControlOf(win, browser);
  const after = await looks(browser);
  const box = browser.getBoundingClientRect();
  Assert.deepEqual(
    [after.width, after.ratio, after.dark],
    [before.width, before.ratio, before.dark],
    "the user gets the page at its own width, scale and scheme"
  );
  sameLength(after.height, box.height, "and as high as the tab's box");
  Assert.equal(browser.style.height, "", "which has its own height");
  Assert.ok(
    !(context().defaultLoadFlags & Ci.nsIRequest.LOAD_BYPASS_CACHE),
    "with the cache on"
  );
  Assert.ok(!context().forceOffline, "online");
  Assert.ok(
    await SpecialPowers.spawn(browser, [], () => content.navigator.onLine),
    "as the page sees it"
  );
  Assert.deepEqual(
    emulationOf(context().browserId),
    { cache: "on", viewport: null, color_scheme: null, network: null },
    "and nothing is emulated"
  );
});

add_task(async function closing_the_tab_ends_every_change() {
  const { call, tab, browser } = await emulationSetup();
  const browserId = browser.browsingContext.browserId;
  await call("set_cache", { tab, enabled: false });
  await call("emulate", {
    tab,
    viewport: { width: 400, height: 300 },
    color_scheme: "dark",
    network: "3g",
  });
  await call("close_tab", { tab });
  Assert.deepEqual(
    emulationOf(browserId),
    { cache: "on", viewport: null, color_scheme: null, network: null },
    "nothing is kept for a closed tab"
  );
});

/**
 * A call that waits on the user as it enters the page, here to ask about a
 * site the user browsed to, changes nothing once the user has taken the tab
 * meanwhile.
 */
add_task(async function a_tab_taken_while_the_call_asks_is_left_alone() {
  const { call, tab, win, browser } = await layerSetup();
  await takeControlOf(win, browser);
  const loaded = BrowserTestUtils.browserLoaded(browser, false, ORG_PAGE);
  BrowserTestUtils.startLoadingURIString(browser, ORG_PAGE);
  await within(loaded, 10_000, "the user's load");
  await giveBackFrom(win, browser);
  const before = await looks(browser);

  const asking = call("emulate", {
    tab,
    viewport: { width: 400, height: 300, device_scale_factor: 2 },
    color_scheme: before.dark ? "light" : "dark",
  });
  await alertIn();
  pressTakeControl(browser);
  // The line the alert drew first is gone by now, so it is found again,
  // and its buttons wait for its window to be the active one.
  await within(SimpleTest.promiseFocus(window), 10_000, "the alert's focus");
  await choose(await alertIn(), "allow");
  await Assert.rejects(
    asking,
    e => e.code === "user_in_control",
    "the call is refused"
  );
  Assert.deepEqual(
    emulationOf(browser.browsingContext.browserId),
    NOTHING,
    "nothing is emulated"
  );
  const after = await looks(browser);
  Assert.deepEqual(
    [after.width, after.ratio, after.dark],
    [before.width, before.ratio, before.dark],
    "the user's page keeps its own width, scale and scheme"
  );
});

/**
 * A page the back-forward cache brings back has its own top context: it
 * shows the agent's scheme and scale while they last, and its own once the
 * user takes control, as the page the agent left does.
 */
add_task(async function pages_in_the_back_forward_cache_end_with_the_rest() {
  const { call, tab, win, browser } = await layerSetup({
    sites: { "example.com": "allow", "example.org": "allow" },
    changes: { "example.com": "allow", "example.org": "allow" },
  });
  const first = browser.browsingContext;
  const before = await looks(browser);
  await call("navigate_tab", { tab, to: ORG_PAGE });
  const second = browser.browsingContext;
  Assert.notEqual(second, first, "the other site has a context of its own");
  await call("emulate", {
    tab,
    viewport: { width: 400, height: 300, device_scale_factor: 2 },
    color_scheme: before.dark ? "light" : "dark",
  });

  await call("navigate_tab", { tab, to: "back" });
  Assert.equal(browser.browsingContext, first, "the first page came back");
  let shown = await looks(browser);
  Assert.deepEqual(
    [shown.ratio, shown.dark],
    [2, !before.dark],
    "with the agent's scale and scheme"
  );

  await takeControlOf(win, browser);
  shown = await looks(browser);
  Assert.deepEqual(
    [shown.ratio, shown.dark],
    [before.ratio, before.dark],
    "the user gets the page's own"
  );
  const forward = BrowserTestUtils.waitForLocationChange(
    win.gBrowser,
    ORG_PAGE
  );
  browser.goForward();
  await within(forward, 10_000, "the user going forward");
  await pageReady(browser, ORG_PAGE);
  Assert.equal(browser.browsingContext, second, "from the cache");
  shown = await looks(browser);
  Assert.deepEqual(
    [shown.ratio, shown.dark],
    [before.ratio, before.dark],
    "and the page the agent left is back to its own too"
  );
});

/**
 * A site style's theme and the agent's scheme ask for the same field. The
 * agent's wins while it is set, the theme's returns when the agent's ends,
 * and either ending leaves the other's in place.
 */
add_task(async function the_agents_scheme_and_a_site_styles_theme_share() {
  const { call, tab, browser } = await emulationSetup(PAGE);
  const context = () => browser.browsingContext;
  const dark = async () => (await looks(browser)).dark;
  atTaskEnd(() => requestScheme(context(), "theme", null));

  requestScheme(context(), "theme", "light");
  Assert.ok(!(await dark()), "the site style's theme");
  await call("emulate", { tab, color_scheme: "dark" });
  Assert.ok(await dark(), "the agent's scheme wins");
  await call("emulate", { tab, color_scheme: null });
  Assert.ok(!(await dark()), "the site style's theme is back");

  await call("emulate", { tab, color_scheme: "dark" });
  requestScheme(context(), "theme", null);
  Assert.ok(await dark(), "the site style ending leaves the agent's");
  Assert.equal(emulationOf(context().browserId).color_scheme, "dark");
  await call("emulate", { tab, color_scheme: null });
  Assert.equal(
    context().prefersColorSchemeOverride,
    "none",
    "with both gone, the tab's own"
  );
});
