/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_blocking_helpers.js */

// With the content classifier on, the URL classifier steps aside for the
// tracking lists the content classifier replaces (protections spec §1.1),
// even with its own tables set and its tracking protection on. It keeps
// Mozilla's harmful add-on protection, which still blocks.

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_blocking_helpers.js",
  this
);

const { SvalBlocking } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBlocking.sys.mjs"
);
const { SvalBlockingLists } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalBlockingLists.sys.mjs"
);
const { UrlClassifierTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/UrlClassifierTestUtils.sys.mjs"
);

add_setup(async function () {
  // The level, and the prefs Sval and Firefox derive from it, as this file
  // found them.
  keepPrefs(
    "browser.sval.adblock.",
    "privacy.trackingprotection.",
    "privacy.query_stripping.",
    "browser.contentblocking.category"
  );
  await SpecialPowers.pushPrefEnv({
    set: [["privacy.trackingprotection.content.testing", true]],
  });
  await UrlClassifierTestUtils.addTestTrackers();
  await serveLists({ "sval-easylist": "||ads.example.org^" });
  registerCleanupFunction(async () => {
    UrlClassifierTestUtils.cleanupTestTrackers();
    SvalBlocking.setLevel("off");
    await IOUtils.remove(SvalBlockingLists.dir, {
      recursive: true,
      ignoreAbsent: true,
    });
  });
  SvalBlocking.setLevel("off");
  SvalBlocking.setListEnabled("sval-easylist", true);
  SvalBlocking.flush();
  await SvalBlockingLists.update("sval-easylist");
  await listsInForce();
});

add_task(async function the_harmful_add_on_protection_still_blocks() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      host_permissions: ["https://example.org/*"],
    },
    background() {
      const { browser } = this;
      browser.test.onMessage.addListener(async url => {
        let loaded;
        try {
          await fetch(url);
          loaded = true;
        } catch {
          loaded = false;
        }
        browser.test.sendMessage("loaded", loaded);
      });
    },
  });
  await extension.startup();
  const url =
    "https://example.org/browser/browser/components/sval/test/browser/sval_agent_page.html";

  extension.sendMessage(`${url}?before`);
  ok(await extension.awaitMessage("loaded"), "the add-on loads it unlisted");

  await SpecialPowers.pushPrefEnv({
    set: [
      ["urlclassifier.features.harmfuladdon.blocklistHosts", "example.org"],
    ],
  });
  extension.sendMessage(`${url}?listed`);
  ok(
    !(await extension.awaitMessage("loaded")),
    "listed as harmful for add-ons, it is blocked"
  );
  await SpecialPowers.popPrefEnv();
  await extension.unload();
});

const PATH =
  "/browser/browser/components/sval/test/browser/sval_agent_page.html";
const SKIP_URL_CLASSIFIER =
  "privacy.trackingprotection.urlclassifier.disable_for_channel_classifier";
// The URL classifier's own tracking protection.
const URL_CLASSIFIER_PROTECTION = "privacy.trackingprotection.enabled";

/**
 * A request the page in `browser` makes for `host`, as the network sees it.
 *
 * @param {Element} browser
 * @param {string} host
 * @returns {Promise<{loaded: boolean, flags: number}>} whether it loaded, and
 *   the classification flags it reached the server with, or 0 if it never
 *   did.
 */
async function requestTo(browser, host) {
  const url = `https://${host}${PATH}`;
  let flags = 0;
  const observe = subject => {
    const channel = subject.QueryInterface(Ci.nsIChannel);
    if (channel.URI.host == host) {
      flags = channel.QueryInterface(
        Ci.nsIClassifiedChannel
      ).classificationFlags;
    }
  };
  Services.obs.addObserver(observe, "http-on-examine-response");
  try {
    const loaded = await within(
      requestLoads(browser, url),
      10_000,
      `the request to ${host}`
    );
    return { loaded, flags };
  } finally {
    Services.obs.removeObserver(observe, "http-on-examine-response");
  }
}

const { CLASSIFIED_ANY_BASIC_TRACKING } = Ci.nsIClassifiedChannel;

add_task(async function the_url_classifiers_tracking_lists_step_aside() {
  await SpecialPowers.pushPrefEnv({
    set: [[URL_CLASSIFIER_PROTECTION, true]],
  });
  await BrowserTestUtils.withNewTab(REQUEST_PAGE, async browser => {
    const blocked = await requestTo(browser, "tracking.example.com");
    Assert.ok(
      blocked.loaded,
      "a host on the URL classifier's blocking table loads"
    );
    Assert.equal(
      blocked.flags & CLASSIFIED_ANY_BASIC_TRACKING,
      0,
      "and reaches its server untagged"
    );
    const tagged = await requestTo(browser, "tracking.example.org");
    Assert.equal(
      tagged.flags & CLASSIFIED_ANY_BASIC_TRACKING,
      0,
      "a host on its annotation table reaches its server untagged"
    );

    // The same requests with the URL classifier's tracking features on,
    // which is what the pref turns off.
    await SpecialPowers.pushPrefEnv({ set: [[SKIP_URL_CLASSIFIER, false]] });
    Assert.ok(
      !(await requestTo(browser, "tracking.example.com")).loaded,
      "with the URL classifier's tracking features on, the host is blocked"
    );
    Assert.notEqual(
      (await requestTo(browser, "tracking.example.org")).flags &
        CLASSIFIED_ANY_BASIC_TRACKING,
      0,
      "and the annotated host is tagged as a tracker"
    );
    await SpecialPowers.popPrefEnv();
  });
  await SpecialPowers.popPrefEnv();
});
