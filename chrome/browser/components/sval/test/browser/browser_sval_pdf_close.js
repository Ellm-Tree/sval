/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */
"use strict";

/* Closing a PDF nobody typed on closes it at once, with no Undo message. The
 * PDF viewer's page holds colour fields that have a value from the start. */

const { SvalFirefox } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFirefox.sys.mjs"
);

const PDF =
  "https://example.com/browser/browser/components/sval/test/browser/sval_agent_doc.pdf";

add_task(async function a_pdf_nobody_typed_on_closes_at_once() {
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, PDF),
    10_000,
    "the PDF opening"
  );
  await SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
    await ContentTaskUtils.waitForCondition(
      () => content.wrappedJSObject.PDFViewerApplication?.pdfViewer?.pagesCount,
      "the PDF's pages"
    );
    // What the session store collects a page's fields on.
    const zoom = content.document.getElementById("scaleSelect");
    zoom.dispatchEvent(new content.Event("input", { bubbles: true }));
  });
  await SvalFirefox.flushState(window, tab);
  Assert.ok(!SvalFirefox.hasTypedText(tab), "the PDF holds no typed text");

  const closing = within(
    BrowserTestUtils.waitForTabClosing(tab),
    10_000,
    "the tab closing"
  );
  document.getElementById("cmd_close").doCommand();
  await closing;
  Assert.ok(
    !document.querySelector(".sval-undo-region > .sval-undo"),
    "no Undo is offered"
  );
});
