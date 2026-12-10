/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_take_control_helpers.js */

/**
 * An agent reaching Sval over Tailscale works with nobody at the host to
 * answer a prompt (tailnet-agents spec §5). A page in its tab asking for the
 * camera, the microphone or the location is refused at once, and no prompt
 * appears, even for a site the user always allowed. A navigation that turns
 * into a download the host's rules refuse fails with their reason.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_take_control_helpers.js",
  this
);

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { SvalTestAgentClient } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestAgentClient.sys.mjs"
);
const { createAgentTabs } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentTabs.sys.mjs"
);
const { DEFAULT_POLICY } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentStore.sys.mjs"
);
const { setPolite } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentPolite.sys.mjs"
);

const { openGates } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentHooks.sys.mjs"
);
const { agentHomeOfId, awaitsFiling } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentTabRegistry.sys.mjs"
);

const CALL_PAGE = ROOT + "sval_capture_page.html";
const SITE = Services.scriptSecurityManager.createContentPrincipalFromOrigin(
  "https://example.com"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
  await SpecialPowers.pushPrefEnv({
    set: [["media.navigator.streams.fake", true]],
  });
});

/**
 * Saves Always allow for `kinds` on the test site until the task ends, so a
 * refusal is the unattended tab's own.
 *
 * @param {string[]} kinds
 */
function alwaysAllow(kinds) {
  for (const kind of kinds) {
    SitePermissions.setForPrincipal(SITE, kind, SitePermissions.ALLOW);
  }
  atTaskEnd(() => {
    for (const kind of kinds) {
      SitePermissions.removeFromPrincipal(SITE, kind);
    }
  });
}

/**
 * The Tailscale access pairing, connected as sval-mcp connects it, with a
 * tab of its own on `url`.
 *
 * @param {string} url
 * @returns {Promise<{win: Window, browser: object}>}
 */
async function unattendedTabOn(url) {
  const { port, token } = await agentAccessForTask();
  const store = SvalAgents.store;
  const { agentId, secret } = await store.pairUnattended({
    label: "Agent access through Tailscale",
    isolated: false,
    policy: {
      ...DEFAULT_POLICY,
      sites: { "example.com": "allow" },
      changes: { "example.com": "allow" },
    },
  });
  setPolite(agentId, false);
  const client = await SvalTestAgentClient.connect(port, token);
  let ws = null;
  atTaskEnd(async () => {
    client.close();
    if (!SvalAgents.store) {
      await agentAccessForTask();
    }
    await SvalAgents.unpair(agentId);
    await endAgentAccessOfTask();
    if (ws) {
      await removeWorkspace(ws);
    }
  });
  client.sendFrame({
    hello: AGENT_HELLO,
    agent_id: agentId,
    secret,
    proof: client.proof,
    launch: {
      id: crypto.randomUUID().replaceAll("-", "").slice(0, 16),
      dir: "",
      started: Date.now(),
    },
    caller: {
      login: "someone@example.com",
      node: "nDevbox",
      device: "devbox",
      tags: [],
      client: "Test Agent",
    },
  });
  await client.waitFor(f => f.ctl?.ready === "paired");
  let nextId = 1;
  const callRaw = async (name, args) => {
    const id = nextId++;
    client.sendFrame({
      mcp: {
        jsonrpc: "2.0",
        id,
        method: "tools/call",
        params: { name, arguments: args },
      },
      client: { name: AGENT_LABEL },
    });
    const { mcp } = await client.waitFor(
      f => f.mcp?.id === id && !f.mcp.method,
      AGENT_REPLY_MS
    );
    return mcp.result;
  };
  const call = async (name, args) => {
    const result = await callRaw(name, args);
    Assert.ok(!result.isError, `${name} succeeds`);
    return result;
  };
  await call("set_task", { task: AGENT_LABEL });
  ws = JSON.parse((await call("list_tabs", {})).content[0].text).workspace_id;
  const { tab } = JSON.parse((await call("open_tab", { url })).content[0].text);
  const tabs = createAgentTabs({
    engine: SvalPanel.engine,
    gate: SvalAgents.gate,
  });
  const agent = {
    agentId,
    label: "Agent access through Tailscale",
    workspaceId: ws,
  };
  const found = await tabs.tabIn(agent, tab);
  const { win } = found;
  await showTab(win, found.tab);
  Assert.ok(
    found.browser.browsingContext.svalAgentTab,
    "the tab is marked as an agent's"
  );
  return { win, browser: found.browser, tab, callRaw };
}

/**
 * @param {object} browser
 * @param {string} [ask] The call page's function that makes its request.
 * @returns {Promise<string>} The call page's state once it has an answer.
 */
function callAnswer(browser, ask = "start") {
  return within(
    SpecialPowers.spawn(browser, [ask], async request => {
      // A screen, and a window the page opens, need the user's gesture.
      content.document.notifyUserGestureActivation();
      content.wrappedJSObject[request]();
      await ContentTaskUtils.waitForCondition(
        () => content.wrappedJSObject.state !== "idle",
        "the page has its answer"
      );
      return content.wrappedJSObject.state;
    }),
    10_000,
    "the call page's answer"
  );
}

/**
 * @param {object} browser
 * @returns {Promise<string>} The page's answer to its location request.
 */
function locationAnswer(browser) {
  return within(
    SpecialPowers.spawn(browser, [], async () => {
      const answer = await new Promise(resolve =>
        content.navigator.geolocation.getCurrentPosition(
          () => resolve("granted"),
          error =>
            resolve(
              error.code === error.PERMISSION_DENIED ? "denied" : "unavailable"
            )
        )
      );
      return answer;
    }),
    10_000,
    "the page's location answer"
  );
}

add_task(async function a_camera_request_is_refused_unshown() {
  alwaysAllow(["camera", "microphone"]);
  const { win, browser } = await unattendedTabOn(CALL_PAGE);
  Assert.equal(
    await callAnswer(browser),
    "NotAllowedError",
    "the page is refused"
  );
  Assert.ok(
    !win.PopupNotifications.getNotification("webRTC-shareDevices", browser),
    "with no prompt"
  );
});

add_task(async function a_location_request_is_refused_unshown() {
  alwaysAllow(["geo"]);
  const { win, browser } = await unattendedTabOn(INPUT);
  Assert.equal(await locationAnswer(browser), "denied", "the page is refused");
  Assert.ok(
    !win.PopupNotifications.getNotification("geolocation", browser),
    "with no prompt"
  );
});

add_task(async function a_microphone_request_is_refused_unshown() {
  alwaysAllow(["microphone"]);
  const { win, browser } = await unattendedTabOn(CALL_PAGE);
  Assert.equal(
    await callAnswer(browser, "startMicrophone"),
    "NotAllowedError",
    "the page is refused"
  );
  Assert.ok(
    !win.PopupNotifications.getNotification("webRTC-shareDevices", browser),
    "with no prompt"
  );
});

add_task(async function a_screen_request_is_refused_unshown() {
  const { win, browser } = await unattendedTabOn(CALL_PAGE);
  Assert.equal(
    await callAnswer(browser, "shareScreen"),
    "NotAllowedError",
    "the page is refused"
  );
  Assert.ok(
    !win.PopupNotifications.getNotification("webRTC-shareDevices", browser),
    "with no prompt"
  );
});

/**
 * A window the agent's page opens is the agent's before the tree has filed
 * its tab, so a request it makes at once is refused too.
 */
add_task(async function a_request_from_a_window_the_page_opens_is_refused() {
  alwaysAllow(["camera", "microphone"]);
  const { win, browser } = await unattendedTabOn(CALL_PAGE);
  // The gate's answer as the opened tab exists, before the tree has filed
  // it: whether the end-to-end request below lands before or after its
  // filing is a race, so the unfiled case is asserted here.
  const atOpen = Promise.withResolvers();
  const onOpen = ({ target: tab }) => {
    const bc = tab.linkedBrowser.browsingContext;
    atOpen.resolve({
      unfiled: awaitsFiling(tab.linkedBrowser),
      home: agentHomeOfId(bc.browserId),
      refused: [...openGates()].some(gate => gate.refusesDevices(bc)),
    });
  };
  win.gBrowser.tabContainer.addEventListener("TabOpen", onOpen, {
    once: true,
  });
  atTaskEnd(() =>
    win.gBrowser.tabContainer.removeEventListener("TabOpen", onOpen)
  );
  const answer = await callAnswer(browser, "startInOpenedWindow");
  Assert.deepEqual(
    await within(atOpen.promise, 10_000, "the opened tab"),
    { unfiled: true, home: null, refused: true },
    "a tab not yet filed is refused for the agent that opened it"
  );
  Assert.equal(answer, "NotAllowedError", "the opened window is refused");
  const opened = [...Services.wm.getEnumerator("navigator:browser")]
    .flatMap(w => w.gBrowser.tabs)
    .find(
      t => t.linkedBrowser.browsingContext?.opener === browser.browsingContext
    );
  Assert.ok(opened, "the page opened a tab");
  expectOpened(opened);
  Assert.ok(
    !opened.documentGlobal.PopupNotifications.getNotification(
      "webRTC-shareDevices",
      opened.linkedBrowser
    ),
    "with no prompt"
  );
});

/**
 * A navigation that turns into a download the host's rules refuse fails at
 * once with their reason, as a refused console read does, and the download
 * is listed as refused.
 */
add_task(async function a_download_the_host_refuses_fails_the_navigation() {
  const { tab, callRaw } = await unattendedTabOn(CALL_PAGE);
  const result = await callRaw("navigate_tab", {
    tab,
    to: `${ROOT}sval_agent_download.sjs?name=refused.txt`,
  });
  Assert.ok(result.isError, "the navigation fails");
  const refusal = JSON.parse(result.content[0].text);
  Assert.equal(refusal.error, "download_denied");
  Assert.equal(refusal.reason, "host_rules", "naming the host's rules");
  const listed = JSON.parse(
    (await callRaw("list_downloads", {})).content[0].text
  ).downloads;
  Assert.deepEqual(
    listed.map(d => [d.state, d.reason]),
    [["denied", "host_rules"]],
    "and the download is listed as refused"
  );
});
