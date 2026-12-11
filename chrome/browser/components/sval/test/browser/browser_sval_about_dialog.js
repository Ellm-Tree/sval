/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The About dialog names no Firefox channel, and links to r/Sval and Sval's
 * Bluesky, each drawn as its service's logo. The test opens no page: the
 * harness allows no connection to a host off its own server.
 */

add_task(async function about_links_to_sval_on_reddit_and_bluesky() {
  const opened = BrowserTestUtils.domWindowOpenedAndLoaded(
    null,
    win => win.document.documentElement.id == "aboutDialog"
  );
  openAboutDialog();
  const about = await within(opened, 10_000, "the About dialog opening");
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(about), 10_000, "the dialog closing")
  );
  const doc = about.document;
  Assert.ok(!doc.getElementById("release"), "no Extended Support Release");
  for (const [id, url, logo] of [
    ["svalReddit", "https://www.reddit.com/r/Sval/", "reddit.svg"],
    [
      "svalBluesky",
      "https://bsky.app/profile/sval-browser.bsky.social",
      "bluesky.svg",
    ],
  ]) {
    const link = doc.getElementById(id);
    await TestUtils.waitForCondition(
      () => link.getAttribute("aria-label"),
      `${id} has its name`
    );
    Assert.equal(link.getAttribute("href"), url, `${id} leads to its page`);
    Assert.ok(
      about.getComputedStyle(link).backgroundImage.includes(logo),
      `${id} is drawn as its logo`
    );
    Assert.ok(link.checkVisibility(), `${id} shows`);
  }
});
