/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_media_helpers.js */

/**
 * The now-playing card's artwork is the page's own load, as its server sees
 * it (remote-image-for-page.patch): the page's content security policy
 * decides whether it is requested, and the request carries the cookies the
 * page's partition holds. The page's policy logs its refusal as a console
 * error, so this file leaves out `failOnConsoleErrors`.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_media_helpers.js",
  this
);

const ARTWORK_SERVER =
  "https://example.org/browser/browser/components/sval/test/browser/sval_media_artwork.sjs";

add_setup(async function media_plays_without_asking() {
  await SpecialPowers.pushPrefEnv({
    set: [["media.autoplay.site-permission-only.default", 1]],
  });
});

/**
 * @param {string} key
 * @returns {Promise<?{cookie: string}>} what the artwork's server saw of the
 *   request for `key`, or null if it saw none.
 */
async function artworkRequest(key) {
  const response = await fetch(
    `${ARTWORK_SERVER}?seen=${encodeURIComponent(key)}`
  );
  return response.json();
}

/**
 * Has the page in `tab` name the server's picture for `key` as its artwork.
 *
 * @param {Element} tab
 * @param {string} key
 */
async function nameArtwork(tab, key) {
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [`${ARTWORK_SERVER}?key=${encodeURIComponent(key)}`],
    src => {
      content.navigator.mediaSession.metadata = new content.MediaMetadata({
        title: "A Song",
        artwork: [{ src, sizes: "512x512" }],
      });
    }
  );
}

add_task(async function artwork_the_pages_policy_refuses_is_never_requested() {
  const { ids, observer } = await withSwitcherTabs({
    body: `<meta http-equiv="Content-Security-Policy" content="img-src 'self'">`,
  });
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  const shown = [];
  const recording = new MutationObserver(() =>
    shown.push(parts.art.getAttribute("src") ?? "")
  );
  recording.observe(parts.art, { attributeFilter: ["src"] });
  const key = `refused-${Math.random()}`;
  await nameArtwork(tab, key);
  await TestUtils.waitForCondition(
    () =>
      shown.some(src => src.includes(encodeURIComponent(key))) &&
      !parts.art.parentElement.hasAttribute("data-art"),
    "the card tries the artwork and gives way to the tab's icon"
  );
  recording.disconnect();
  Assert.equal(
    await artworkRequest(key),
    null,
    "artwork the page's img-src refuses never reaches its server"
  );
});

add_task(async function artwork_is_requested_with_the_pages_own_cookies() {
  // The artwork's host sets one cookie as a site of its own, and another,
  // framed by the page, in the page's partition.
  await BrowserTestUtils.withNewTab(`${ARTWORK_SERVER}?cookie=top`, () => {});
  atTaskEnd(() =>
    within(
      new Promise(resolve =>
        Services.clearData.deleteDataFromSite(
          "example.org",
          {},
          true,
          Ci.nsIClearDataService.CLEAR_COOKIES,
          resolve
        )
      ),
      10_000,
      "clearing the artwork server's cookies"
    )
  );
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await SpecialPowers.spawn(
    tab.linkedBrowser,
    [`${ARTWORK_SERVER}?cookie=partitioned`],
    src => {
      const frame = content.document.createElement("iframe");
      frame.src = src;
      const loaded = new Promise(resolve =>
        frame.addEventListener("load", () => resolve(), { once: true })
      );
      content.document.body.append(frame);
      return loaded;
    }
  );
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  const key = `cookies-${Math.random()}`;
  await nameArtwork(tab, key);
  await TestUtils.waitForCondition(
    () =>
      parts.art.parentElement.hasAttribute("data-art") &&
      parts.art.complete &&
      parts.art.naturalWidth > 0,
    "the page's artwork draws"
  );
  Assert.deepEqual(
    await artworkRequest(key),
    { cookie: "art=partitioned" },
    "the server sees the cookie the page's partition holds for it"
  );
});
