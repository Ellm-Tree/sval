/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_downloads_helpers.js */

/**
 * A downloaded file Sval opens in a tab, as it opens a PDF once it is
 * saved, goes where its download came from, whatever row the panel has
 * selected: beside the tab whose page downloaded it, or at the end of the
 * Workspace when that page was in a Peek.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_downloads_helpers.js",
  this
);

const { SvalPeek } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPeek.sys.mjs"
);

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * @param {string} name
 * @returns {string} The address of a PDF served as an attachment.
 */
const pdfNamed = name => `${DOWNLOAD_URL}?pdf&name=${name}`;

/**
 * @returns {Promise<object>} The tab this window opens next on a file, as
 *   Sval opens a PDF it has downloaded.
 */
function fileTabOpens() {
  return within(
    BrowserTestUtils.waitForNewTab(gBrowser, url => url.startsWith("file:")),
    30_000,
    "the downloaded PDF opening in a tab"
  ).then(tab => {
    expectOpened(tab);
    atTaskEnd(() => BrowserTestUtils.removeTab(tab));
    return tab;
  });
}

add_task(async function a_pdf_from_a_peek_opens_outside_the_selected_group() {
  await downloadsGoToATempFolder();
  const { workspace } = await viewingAGroupedTab();
  const fileTab = fileTabOpens();
  const opened = BrowserTestUtils.domWindowOpened();
  runCommandLine(["-url", pdfNamed("receipt.pdf")]);
  const peek = await within(opened, 20_000, "the Peek opening");
  Assert.ok(SvalPeek.isOpening(peek), "the link opened a Peek");
  await within(
    BrowserTestUtils.domWindowClosed(peek),
    20_000,
    "the Peek closing once its page is a download"
  );
  Assert.deepEqual(
    await filedAt(await fileTab),
    { parent: workspace, last: true },
    "the PDF is at the end of the Workspace, outside the selected group"
  );
});

add_task(async function a_pdf_opens_beside_the_tab_that_downloaded_it() {
  await downloadsGoToATempFolder();
  const { workspace, group } = await viewingAGroupedTab();
  const source = gBrowser.selectedTab;
  const other = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PAGE),
    10_000,
    "a second page opening"
  );
  atTaskEnd(() => BrowserTestUtils.removeTab(other));
  await within(SvalPanel.observer.settled(), 10_000, "the observer settling");
  await SvalPanel.engine.mutate({
    kind: "moveNode",
    id: SvalPanel.observer.nodeIdFor(other),
    newParent: workspace,
    before: null,
    after: null,
    now: Date.now(),
  });
  await SvalPanel.refresh();
  Assert.equal(
    await SvalPanel._newTabParent(),
    workspace,
    "the selected tab is outside the group"
  );

  const fileTab = fileTabOpens();
  // A person's click, as a person downloads: a download a page starts on
  // its own is asked about after its site's first (`SvalAutoDownloads`).
  await SpecialPowers.spawn(
    source.linkedBrowser,
    [pdfNamed("statement.pdf")],
    url => {
      SpecialPowers.wrap(content.document).notifyUserGestureActivation();
      const link = content.document.createElement("a");
      link.href = url;
      content.document.body.append(link);
      link.click();
    }
  );
  Assert.equal(
    (await filedAt(await fileTab)).parent,
    group,
    "the PDF is in the group of the tab that downloaded it"
  );
});
