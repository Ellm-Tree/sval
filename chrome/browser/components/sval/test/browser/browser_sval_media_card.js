/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_switcher_helpers.js */
/* import-globals-from sval_media_helpers.js */

/**
 * The window's now-playing card (spec §10.7), across the top of the panel's
 * footer, shows media playing in a tab the window does not show, and
 * controls it: play and pause, the position, the page's track buttons and
 * Stop. Its tab button goes to the tab.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_switcher_helpers.js",
  this
);
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_media_helpers.js",
  this
);

const SvalWorkspaceEntries = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalWorkspaceEntries.sys.mjs"
);

add_setup(failOnConsoleErrors);

add_setup(mediaPlaysWithoutAsking);

/**
 * @param {Element} tab
 * @returns {Promise<number>} where its video is, in seconds.
 */
function videoTime(tab) {
  return SpecialPowers.spawn(
    tab.linkedBrowser,
    [],
    () => content.document.querySelector("video").currentTime
  );
}

add_task(async function the_card_controls_what_plays_in_another_workspace() {
  const { ids, observer } = await withSwitcherTabs();
  const [first, second] = ids.workspaces;
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  Assert.ok(parts.bar.hidden, "with nothing playing the footer shows no card");

  await playVideo(tab);
  Assert.ok(parts.bar.hidden, "nor while the tab playing is the one shown");
  Assert.ok(
    await SvalWindowWorkspace.of(window).switchTo(second),
    "the window switched"
  );
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden,
    "the card shows for the workspace left playing"
  );
  const item = SvalPanelModel.switcherItemOf(SvalPanel.nodes, first, second);
  Assert.equal(
    parts.place.textContent,
    `In ${SvalWorkspaceEntries.switcherItemLabel(item)}`,
    "naming the workspace it plays in"
  );
  Assert.ok(parts.title.textContent, "and what plays");
  Assert.equal(
    parts.bar.getAttribute("data-media"),
    "pause",
    "offering to pause"
  );

  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video pauses");
  await TestUtils.waitForCondition(
    () => parts.bar.getAttribute("data-media") === "play",
    "and the card offers to play"
  );
  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(
    async () => !(await videoPaused(tab)),
    "the card plays it again"
  );

  await clickOn(parts.tabButton, "the tab button");
  await TestUtils.waitForCondition(
    () => SvalWindowWorkspace.of(window).id === first,
    "its tab goes to the workspace it plays in"
  );
  await switchDone();
  Assert.equal(gBrowser.selectedTab, tab, "and shows the tab");
  await TestUtils.waitForCondition(
    () => parts.bar.hidden,
    "where the card, its tab shown, hides"
  );
});

add_task(async function the_scrubber_shows_and_moves_the_position() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden && !parts.position.hidden,
    "the card shows the position"
  );
  Assert.equal(parts.length.textContent, "0:05", "and the length");
  Assert.equal(Number(parts.scrubber.max), 5, "which the scrubber spans");
  Assert.ok(!parts.scrubber.disabled, "a video can be moved to a time");
  const shown = parts.time.textContent;
  await TestUtils.waitForCondition(
    () => parts.time.textContent !== shown,
    "the time played moves on as it plays"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.document.querySelector("video").pause();
  });
  parts.scrubber.value = "4";
  parts.scrubber.dispatchEvent(new Event("input"));
  Assert.equal(parts.time.textContent, "0:04", "a drag shows its time");
  parts.scrubber.dispatchEvent(new Event("change"));
  await TestUtils.waitForCondition(
    async () => Math.abs((await videoTime(tab)) - 4) < 0.5,
    "and its release moves the video there"
  );
});

add_task(async function track_buttons_follow_what_the_page_offers() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  Assert.ok(
    parts.previous.disabled && parts.next.disabled,
    "a page with no tracks leaves both track buttons disabled"
  );
  Assert.ok(
    !parts.previous.hidden && !parts.next.hidden,
    "and shown, so the card keeps its shape"
  );

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.setActionHandler("nexttrack", () => {
      content.document.body.dataset.next = "yes";
    });
  });
  await TestUtils.waitForCondition(
    () => !parts.next.disabled,
    "next track is enabled"
  );
  Assert.ok(parts.previous.disabled, "and previous, which it lacks, is not");
  await clickOn(parts.next, "the next");
  await TestUtils.waitForCondition(
    () =>
      SpecialPowers.spawn(
        tab.linkedBrowser,
        [],
        () => content.document.body.dataset.next === "yes"
      ),
    "and plays it"
  );
});

add_task(async function the_card_goes_with_the_tab_that_played() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  await untilRestored(observer.tabFor(ids.tabs[0]));
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(
      gBrowser,
      TITLED_TAB_URL.replace("%s", "media")
    ),
    10_000,
    "a tab of its own opening"
  );
  await playVideo(tab);
  await selectTab(observer.tabFor(ids.tabs[0]));
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "heard, it shows");
  BrowserTestUtils.removeTab(tab);
  await TestUtils.waitForCondition(
    () => parts.bar.hidden,
    "with the tab that played gone, nothing is left to control"
  );
});

add_task(async function the_card_spans_the_top_of_the_footer() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  // The footer's content box, inside the room at each side of the panel's
  // content (`sval-panel.css`).
  const footerEl = SvalPanel._els.footer;
  const footer = footerEl.getBoundingClientRect();
  const style = window.getComputedStyle(footerEl);
  const own = parts.bar.getBoundingClientRect();
  sameLength(
    own.left,
    footer.left + parseFloat(style.paddingLeft),
    "from the footer's start"
  );
  sameLength(
    own.right,
    footer.right - parseFloat(style.paddingRight),
    "to its end"
  );
  Assert.lessOrEqual(
    own.bottom,
    SvalPanel._els.favorites.parentElement.getBoundingClientRect().top + 2,
    "above Favorites"
  );
});

add_task(async function play_works_after_the_next_track() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  // A player that swaps in the next track paused, and plays through its own
  // Media Session handler, as video sites do.
  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    const session = content.navigator.mediaSession;
    session.setActionHandler("nexttrack", () => {
      const old = content.document.querySelector("video");
      const next = content.document.createElement("video");
      next.src = old.src;
      next.loop = true;
      next.addEventListener("play", () => (session.playbackState = "playing"));
      next.addEventListener("pause", () => (session.playbackState = "paused"));
      old.pause();
      old.remove();
      content.document.body.append(next);
    });
    session.setActionHandler("play", () =>
      content.document.querySelector("video").play()
    );
  });
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden && !parts.next.disabled,
    "next track is enabled"
  );
  await clickOn(parts.next, "the next");
  await TestUtils.waitForCondition(
    () => parts.bar.getAttribute("data-media") === "play",
    "the next track waits, paused"
  );
  await clickOn(parts.toggle, "the toggle");
  await TestUtils.waitForCondition(
    async () => !(await videoPaused(tab)),
    "and play plays it"
  );
});

add_task(async function stop_ends_the_media_and_puts_the_card_away() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  await clickOn(parts.stop, "the stop");
  await TestUtils.waitForCondition(() => videoPaused(tab), "its video stops");
  await TestUtils.waitForCondition(() => parts.bar.hidden, "the card goes");
  await TestUtils.waitForTick();
  Assert.ok(parts.bar.hidden, "and stays away while the tab is stopped");

  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    content.document.querySelector("video").play()
  );
  await TestUtils.waitForCondition(
    () => !parts.bar.hidden,
    "the card comes back once the tab plays again"
  );
});

add_task(async function the_card_shows_the_pages_artwork() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  Assert.ok(
    !parts.art.parentElement.hasAttribute("data-art"),
    "a page with no artwork shows its tab's icon"
  );

  const cover =
    "data:image/svg+xml," +
    encodeURIComponent(
      "<svg xmlns='http://www.w3.org/2000/svg' width='8' height='8'/>"
    );
  await SpecialPowers.spawn(tab.linkedBrowser, [cover], src => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "A Song",
      artwork: [
        { src: "https://example.com/small.png", sizes: "96x96" },
        { src, sizes: "512x512" },
      ],
    });
  });
  await TestUtils.waitForCondition(
    () => parts.art.parentElement.hasAttribute("data-art"),
    "the page's artwork shows"
  );
  Assert.ok(
    parts.art.parentElement.hasAttribute("data-art"),
    "filling the frame"
  );
  const remote = new URL(parts.art.getAttribute("src"));
  Assert.equal(remote.protocol, "moz-remote-image:", "decoded outside");
  Assert.equal(
    remote.searchParams.get("url"),
    cover,
    "the window, from the page's largest artwork"
  );
  Assert.equal(
    remote.searchParams.get("innerWindowId"),
    String(tab.linkedBrowser.browsingContext.currentWindowGlobal.innerWindowId),
    "loaded for the page that named it"
  );
  await TestUtils.waitForCondition(
    () => parts.art.complete && parts.art.naturalWidth > 0,
    "and it draws"
  );
});

add_task(async function artwork_that_fails_to_load_leaves_its_icon() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  await SpecialPowers.spawn(tab.linkedBrowser, [], () => {
    content.navigator.mediaSession.metadata = new content.MediaMetadata({
      title: "A Song",
      artwork: [
        { src: "https://example.com/no-such-cover.png", sizes: "512x512" },
      ],
    });
  });
  await TestUtils.waitForCondition(
    () => parts.title.textContent === "A Song",
    "the card takes the page's metadata"
  );
  await TestUtils.waitForCondition(
    () => !parts.art.parentElement.hasAttribute("data-art"),
    "artwork that fails gives way to the tab's icon"
  );
  const shown = parts.time.textContent;
  await TestUtils.waitForCondition(
    () => parts.time.textContent !== shown,
    "the card redraws as the video plays"
  );
  Assert.ok(
    !parts.art.parentElement.hasAttribute("data-art"),
    "and stays given way as the card redraws"
  );
});

add_task(async function a_narrower_panel_drops_controls_in_stages() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");
  const footer = SvalPanel._els.footer;
  const style = window.getComputedStyle(footer);
  const sides =
    style.boxSizing === "border-box"
      ? parseFloat(style.paddingLeft) + parseFloat(style.paddingRight)
      : 0;
  const shown = el => el.getBoundingClientRect().width > 0;
  // The card at a footer this wide inside its padding; reading a box lays
  // the footer out, its container queries included.
  const at = width => {
    footer.style.maxWidth = `${width + sides}px`;
    const own = parts.bar.getBoundingClientRect();
    Assert.lessOrEqual(
      own.right,
      footer.getBoundingClientRect().right + 1,
      `at ${width}px the card keeps inside the footer`
    );
    for (const button of [parts.previous, parts.toggle, parts.next]) {
      if (shown(button)) {
        Assert.lessOrEqual(
          button.getBoundingClientRect().right,
          own.right + 1,
          `at ${width}px each button keeps inside the card`
        );
      }
    }
  };
  try {
    at(250);
    Assert.ok(
      [
        parts.tabButton,
        parts.position,
        parts.pictureInPicture,
        parts.previous,
        parts.stop,
      ].every(shown),
      "a wide card shows all it holds"
    );
    const pip = parts.pictureInPicture.getBoundingClientRect();
    const stop = parts.stop.getBoundingClientRect();
    const play = parts.toggle.getBoundingClientRect();
    sameLength(
      play.left + play.width / 2 - pip.left,
      stop.right - (play.left + play.width / 2),
      "Play/Pause stands midway between Picture-in-Picture and Stop"
    );
    at(180);
    Assert.ok(
      !shown(parts.stop) && !shown(parts.pictureInPicture),
      "narrower, it drops Picture-in-Picture and Stop"
    );
    Assert.ok(
      shown(parts.tabButton) && shown(parts.position),
      "and keeps its tab and position"
    );
    at(150);
    Assert.ok(
      !shown(parts.tabButton) && !shown(parts.position),
      "narrower still, it drops those"
    );
    Assert.ok(
      [parts.previous, parts.toggle, parts.next].every(shown),
      "keeping the three buttons"
    );
    const full = parts.toggle.getBoundingClientRect().width;
    at(120);
    Assert.less(
      parts.toggle.getBoundingClientRect().width,
      full,
      "which then shrink"
    );
    Assert.ok(shown(parts.previous), "all three");
    at(80);
    Assert.ok(
      !shown(parts.previous) && !shown(parts.next) && shown(parts.toggle),
      "until Play/Pause is left alone"
    );
    Assert.ok(parts.toggle.title, "naming what plays on hover");
  } finally {
    footer.style.removeProperty("max-width");
  }
});

add_task(async function the_narrowest_panel_keeps_the_card_to_its_button() {
  const { ids, observer } = await withSwitcherTabs();
  const parts = card();
  const tab = observer.tabFor(ids.tabs[0]);
  await untilRestored(tab);
  await playVideo(tab);
  await showAnotherTab();
  await TestUtils.waitForCondition(() => !parts.bar.hidden, "the card shows");

  atTaskEnd(() => {
    SvalPanel.settings.panelWidth = null;
    SvalPanel._applyPanelWidth();
  });
  SvalPanel.settings.panelWidth = 48;
  SvalPanel._applyPanelWidth();
  const own = parts.bar.getBoundingClientRect();
  const button = parts.toggle.getBoundingClientRect();
  Assert.greater(button.height, 0, "Play/Pause shows");
  Assert.lessOrEqual(
    own.height,
    button.height + 12,
    "in a card no taller than it needs"
  );
  const footer = SvalPanel._els.footer.getBoundingClientRect();
  for (const [el, what] of [
    [SvalPanel._els.favorites.parentElement, "Favorites"],
    [SvalPanel._els.footer.querySelector(".sval-feedback-button"), "Feedback"],
  ]) {
    const box = el.getBoundingClientRect();
    Assert.ok(
      box.height > 0 && box.bottom <= footer.bottom + 1,
      `${what} still shows below it`
    );
  }
});
