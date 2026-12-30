/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Identify as Chrome (`SvalIdentifyAsChrome`): what a site's server and its
 * pages' scripts read on a site with the switch on, and that no other site
 * reads it.
 */

ChromeUtils.defineESModuleGetters(this, {
  CHROME_USER_AGENT:
    "moz-src:///browser/components/sval/SvalIdentifyAsChrome.sys.mjs",
  SITE_BRANCH:
    "moz-src:///browser/components/sval/SvalIdentifyAsChrome.sys.mjs",
  SvalIdentifyAsChrome:
    "moz-src:///browser/components/sval/SvalIdentifyAsChrome.sys.mjs",
});

const IC_PATH =
  "/browser/browser/components/sval/test/browser/sval_identify_as_chrome.sjs";
const IC_PAGE = `https://example.com${IC_PATH}`;
const IC_OTHER_PAGE = `https://example.org${IC_PATH}`;

const firefox = Cc["@mozilla.org/network/protocol;1?name=http"].getService(
  Ci.nsIHttpProtocolHandler
).userAgent;

registerCleanupFunction(() => clearPrefBranches(SITE_BRANCH));

/**
 * @param {BrowsingContext} context A page of `sval_identify_as_chrome.sjs`.
 * @returns {Promise<object>} What its first script saw.
 */
function seenIn(context) {
  return SpecialPowers.spawn(context, [], () =>
    Cu.cloneInto(content.wrappedJSObject.seen, {})
  );
}

/**
 * @param {BrowsingContext} context A page of `sval_identify_as_chrome.sjs`.
 * @returns {Promise<object>} What its fetch sends and what its worker reads.
 */
function askedBy(context) {
  return SpecialPowers.spawn(context, [IC_PATH], async path => {
    const page = content.wrappedJSObject;
    const answer = await page.fetch(`${path}?headers`);
    const fetched = JSON.parse(await answer.text());
    const worker = await new Promise((resolve, reject) => {
      const made = new content.Worker(`${path}?worker`);
      made.onmessage = ({ data }) => resolve(Cu.cloneInto(data, {}));
      made.onerror = () => reject(new Error("the worker failed"));
    });
    return { fetched, worker };
  });
}

function assertChrome(seen, what) {
  Assert.equal(seen.sent["User-Agent"], CHROME_USER_AGENT, `${what}: request`);
  Assert.ok(
    seen.sent["Sec-CH-UA"]?.includes('"Google Chrome"'),
    `${what}: client hints`
  );
  Assert.equal(seen.userAgent, CHROME_USER_AGENT, `${what}: userAgent`);
  Assert.equal(seen.blankFrame, CHROME_USER_AGENT, `${what}: blank frame`);
  Assert.equal(
    seen.appVersion,
    CHROME_USER_AGENT.replace("Mozilla/", ""),
    `${what}: appVersion`
  );
  Assert.equal(seen.vendor, "Google Inc.", `${what}: vendor`);
  Assert.equal(seen.productSub, "20030107", `${what}: productSub`);
  Assert.ok(seen.brands?.includes("Google Chrome"), `${what}: userAgentData`);
  Assert.ok(seen.chrome, `${what}: window.chrome`);
  Assert.ok(!seen.oscpu, `${what}: no oscpu`);
  Assert.ok(!seen.mozInnerScreenX, `${what}: no mozInnerScreenX`);
}

function assertFirefox(seen, what) {
  Assert.deepEqual(seen.sent, { "User-Agent": firefox }, `${what}: request`);
  Assert.equal(seen.userAgent, firefox, `${what}: userAgent`);
  Assert.equal(seen.blankFrame, firefox, `${what}: blank frame`);
  Assert.equal(seen.vendor, "", `${what}: vendor`);
  Assert.equal(seen.brands, null, `${what}: no userAgentData`);
  Assert.ok(!seen.chrome, `${what}: no window.chrome`);
}

add_task(async function a_site_with_the_switch_on_meets_chrome() {
  SvalIdentifyAsChrome.setOn("example.com", true);
  await BrowserTestUtils.withNewTab(IC_PAGE, async browser => {
    const context = browser.browsingContext;
    assertChrome(await seenIn(context), "the page");
    const frame = context.children.find(child =>
      child.currentWindowGlobal.documentURI.spec.startsWith(IC_OTHER_PAGE)
    );
    assertChrome(await seenIn(frame), "another site's frame");
    const { fetched, worker } = await askedBy(context);
    Assert.equal(fetched["User-Agent"], CHROME_USER_AGENT, "a fetch");
    Assert.equal(worker.userAgent, CHROME_USER_AGENT, "a dedicated worker");
    Assert.equal(
      worker.sent["User-Agent"],
      CHROME_USER_AGENT,
      "a dedicated worker's fetch"
    );
  });
  SvalIdentifyAsChrome.removeRule("example.com");
});

add_task(async function other_sites_meet_firefox() {
  SvalIdentifyAsChrome.setOn("example.com", true);
  await BrowserTestUtils.withNewTab(IC_OTHER_PAGE, async browser => {
    assertFirefox(await seenIn(browser.browsingContext), "another site");
  });
  const redirect = `${IC_PAGE}?to=${encodeURIComponent(IC_OTHER_PAGE)}`;
  await BrowserTestUtils.withNewTab(
    { gBrowser, url: redirect, waitForLoad: false },
    async browser => {
      await pageReady(browser, IC_OTHER_PAGE);
      assertFirefox(
        await seenIn(browser.browsingContext),
        "a site the site redirects to"
      );
    }
  );
  SvalIdentifyAsChrome.removeRule("example.com");
});

add_task(async function the_pdf_viewer_runs_no_identity_script() {
  SvalIdentifyAsChrome.setOn("example.com", true);
  const pdf =
    "https://example.com/browser/browser/components/sval/test/browser/sval_agent_doc.pdf";
  await BrowserTestUtils.withNewTab(pdf, async browser => {
    Assert.ok(
      browser.contentPrincipal.schemeIs("resource"),
      "the PDF viewer opened"
    );
    Assert.ok(
      await SpecialPowers.spawn(
        browser,
        [],
        () => !("chrome" in content.wrappedJSObject)
      ),
      "the viewer's window has no window.chrome"
    );
  });
  SvalIdentifyAsChrome.removeRule("example.com");
});

add_task(async function turning_the_switch_off_brings_firefox_back() {
  SvalIdentifyAsChrome.setOn("example.com", true);
  SvalIdentifyAsChrome.setOn("example.com", false);
  Assert.ok(!SvalIdentifyAsChrome.hasRule("example.com"), "no rule is left");
  await BrowserTestUtils.withNewTab(IC_PAGE, async browser => {
    assertFirefox(await seenIn(browser.browsingContext), "the page");
  });
});
