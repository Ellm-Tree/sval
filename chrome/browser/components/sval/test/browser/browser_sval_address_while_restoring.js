/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A tab brought back from the last session loads its page when it is first
 * selected. The address bar shows that page's address for as long as the
 * page takes to answer.
 */

const SLOW = `${ROOT}sval_agent_slow.sjs`;

add_task(async function a_restored_tab_shows_its_address_while_it_loads() {
  const key = crypto.randomUUID();
  const url = `${SLOW}?hold=${key}`;
  const release = () => fetch(`${SLOW}?release=${key}`);
  const tab = gBrowser.addTrustedTab(null, {
    createLazyBrowser: true,
    skipLoad: true,
  });
  atTaskEnd(() => BrowserTestUtils.removeTab(tab));
  SvalSessionStore.setTabState(tab, {
    entries: [
      {
        url,
        title: "Slow",
        triggeringPrincipal_base64: E10SUtils.SERIALIZED_SYSTEMPRINCIPAL,
      },
    ],
    index: 1,
  });

  const switched = selectTab(tab);
  try {
    Assert.equal(
      gURLBar.untrimmedValue,
      url,
      "the address shows as soon as the tab is selected"
    );
    await TestUtils.waitForCondition(
      () => tab.hasAttribute("busy"),
      "the page is loading"
    );
    Assert.equal(gURLBar.untrimmedValue, url, "and while its page loads");
  } finally {
    await release();
  }
  await switched;
  await TestUtils.waitForCondition(
    () => gURLBar.getAttribute("pageproxystate") === "valid",
    "the page answers"
  );
  Assert.equal(gURLBar.untrimmedValue, url, "the loaded page keeps it");
});
