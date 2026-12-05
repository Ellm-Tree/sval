/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_agent_sites_helpers.js */

/**
 * Settings › Agents › Agent access through Tailscale before the node is
 * signed in (tailnet agents spec §6): a node that never signed in offers
 * Sign In to Tailscale as soon as access is on, the button waits for the
 * helper's sign-in link and opens it in a page's popup window, and signing
 * in closes that window and brings Settings forward. The card's heading,
 * its mark and its place in the category are here too. Tailscale access is
 * a stand-in that reports what a task sets, so no helper starts.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_sites_helpers.js",
  this
);

const { SvalTailnet, DEFAULT_RULES, isSignInWindow } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTailnet.sys.mjs"
  );
const { isPagePopup } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPagePopup.sys.mjs"
);

/**
 * @returns {Promise<string[]>} The address of every tab the Workspace tree
 *   holds.
 */
async function treeURLs() {
  const { nodes } = await SvalPanel.engine.tree();
  return Object.values(nodes ?? {})
    .map(node => node.content?.url)
    .filter(Boolean);
}

/** A sign-in link the harness's server answers. */
const SIGN_IN_URL = "https://example.com/tailscale-sign-in";

/**
 * Puts a stand-in in place of Tailscale access, on, until the task ends.
 *
 * @param {object} start
 * @param {object} start.status What the helper reports.
 * @param {boolean} start.signedIn Whether the node has signed in before.
 * @returns {object}
 */
function standIn({ status, signedIn }) {
  const stand = {
    reported: status,
    signedIn,
    async isOn() {
      return true;
    },
    async status() {
      return this.reported;
    },
    async hasSignedIn() {
      return this.signedIn;
    },
    async settings() {
      return { rules: structuredClone(DEFAULT_RULES), allowed: [] };
    },
  };
  SvalTailnet.setForTests(stand);
  atTaskEnd(() => SvalTailnet.setForTests(null));
  return stand;
}

/**
 * Opens Settings › Agents with agent access on.
 *
 * @returns {Promise<{view: object, page: Window, byId: Function}>}
 */
async function openCard() {
  await agentAccessForTask();
  const view = await SvalSettingsTestUtils.open({});
  atTaskEnd(() => view.close());
  await view.show("agents");
  const page = view.window;
  return { view, page, byId: id => page.document.getElementById(id) };
}

add_task(async function the_card_is_named_with_tailscales_mark() {
  standIn({ status: { state: "off", peers: [] }, signedIn: true });
  const { view, byId } = await openCard();
  const ids = view.sectionIds("agents");
  Assert.less(
    ids.indexOf("svalAgentsPaired"),
    ids.indexOf("svalAgentsTailnet"),
    "Paired agents comes before the Tailscale card"
  );
  const heading = byId("sval-agents-tailnet-heading");
  const mark = heading.querySelector("img");
  Assert.equal(mark.getAttribute("alt"), "", "the mark is decorative");
  Assert.strictEqual(heading.firstElementChild, mark, "before the words");
  await TestUtils.waitForCondition(
    () => mark.complete && mark.naturalWidth > 0,
    "Tailscale's mark loads"
  );
  const box = mark.getBoundingClientRect();
  const line = heading.getBoundingClientRect();
  sameLength(
    box.top + box.height / 2,
    line.top + line.height / 2,
    "the mark is centred on the heading's line"
  );
});

add_task(async function a_node_that_never_signed_in_offers_sign_in_at_once() {
  const stand = standIn({
    status: { state: "starting", peers: [] },
    signedIn: false,
  });
  const { byId } = await openCard();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in"),
    "the card offers sign-in"
  );
  Assert.ok(!byId("sval-tailnet-state"), "and says nothing of connecting");
  Assert.ok(!byId("sval-tailnet-sign-in").disabled, "it can be pressed");
  Assert.ok(byId("sval-tailnet-key"), "with the auth key in Advanced");

  stand.signedIn = true;
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-state")?.dataset.state === "starting",
    "a node that signed in before connects on its own"
  );
  Assert.ok(
    byId("sval-tailnet-state").classList.contains("sval-agents-loading"),
    "with the loading spinner"
  );
  Assert.ok(!byId("sval-tailnet-sign-in"), "with no sign-in");
});

add_task(async function sign_in_opens_the_link_in_a_popup_window() {
  const stand = standIn({
    status: { state: "starting", peers: [] },
    signedIn: false,
  });
  const { byId } = await openCard();
  let button;
  await TestUtils.waitForCondition(() => {
    button = byId("sval-tailnet-sign-in");
    return button && !button.disabled;
  }, "the card offers sign-in");
  button.scrollIntoView({ block: "center" });
  button.click();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in")?.busy,
    "the button shows it waits for the link"
  );

  const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
  stand.reported = {
    state: "needs_login",
    authURL: SIGN_IN_URL,
    peers: [],
  };
  const popup = await within(opened, 10_000, "the sign-in window opening");
  atTaskEnd(async () => {
    if (!popup.closed) {
      await within(
        BrowserTestUtils.closeWindow(popup),
        10_000,
        "the sign-in window closing"
      );
    }
  });
  await pageReady(popup.gBrowser.selectedBrowser, SIGN_IN_URL);
  Assert.ok(isPagePopup(popup), "a page's popup, with its address shown");
  Assert.ok(!popup.toolbar.visible, "no toolbar");
  Assert.equal(
    popup.gBrowser.tabs.length,
    1,
    "one page, in no tab of a window of mine"
  );
  Assert.notEqual(popup, window, "a window of its own");
  Assert.ok(isSignInWindow(popup), "marked as Settings' sign-in window");
  Assert.ok(
    !(await treeURLs()).includes(SIGN_IN_URL),
    "no Workspace holds the sign-in page while the window is open"
  );
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in") && !byId("sval-tailnet-sign-in").busy,
    "the button is ready again"
  );

  const closed = BrowserTestUtils.domWindowClosed(popup);
  stand.reported = {
    state: "running",
    dnsName: "box-sval.example.ts.net",
    login: "me@example.com",
    peers: [],
  };
  await within(closed, 10_000, "signing in closes the sign-in window");
  Assert.ok(!(await treeURLs()).includes(SIGN_IN_URL), "nor once it closes");
  await TestUtils.waitForCondition(
    () => Services.focus.activeWindow === window,
    "the Settings window comes forward"
  );
});

add_task(async function the_sign_in_window_closes_with_settings() {
  standIn({
    status: { state: "needs_login", authURL: SIGN_IN_URL, peers: [] },
    signedIn: false,
  });
  await agentAccessForTask();
  const view = await SvalSettingsTestUtils.open({});
  await view.show("agents");
  const byId = id => view.window.document.getElementById(id);
  let button;
  await TestUtils.waitForCondition(() => {
    button = byId("sval-tailnet-sign-in");
    return button && !button.disabled;
  }, "the card offers sign-in");
  const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
  button.scrollIntoView({ block: "center" });
  button.click();
  const popup = await within(opened, 10_000, "the sign-in window opening");
  atTaskEnd(async () => {
    if (!popup.closed) {
      await within(
        BrowserTestUtils.closeWindow(popup),
        10_000,
        "the sign-in window closing"
      );
    }
  });
  const closed = BrowserTestUtils.domWindowClosed(popup);
  await view.close();
  await within(closed, 10_000, "closing Settings closes the sign-in window");
});

/**
 * Only the window Settings opens and marks counts as the user's. Any other
 * popup on no Workspace may have lost its agent opener, so agent access
 * still refuses its first load.
 */
add_task(async function an_unmarked_popup_on_no_workspace_is_refused() {
  await agentAccessForTask();
  const args = Cc["@mozilla.org/supports-string;1"].createInstance(
    Ci.nsISupportsString
  );
  args.data = SIGN_IN_URL;
  const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
  BrowserWindowTracker.openWindow({
    all: false,
    features: "titlebar,close,resizable,location,status,scrollbars",
    args,
  });
  const popup = await within(opened, 10_000, "the popup opening");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(popup), 10_000, "the popup closing")
  );
  Assert.ok(isPagePopup(popup) && !isSignInWindow(popup), "an unmarked popup");
  await blockedPage(popup.gBrowser.selectedBrowser, "tabNotFiled");
});
