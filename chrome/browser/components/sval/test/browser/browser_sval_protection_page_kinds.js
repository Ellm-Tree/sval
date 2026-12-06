/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What the Privacy and Security button says of each kind of page, read from
 * Gecko's own answers: Sval's own pages, an extension's page, a file, a
 * page on this computer's loopback address, which reads as secure, a PDF
 * shown by the PDF viewer, which reads as the address it came from, and an
 * `about:blank` page a site made, which takes the site's identity.
 */

const { HttpServer } = ChromeUtils.importESModule(
  "resource://testing-common/httpd.sys.mjs"
);
const { stateOf } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);

/** The smallest PDF the viewer opens: one empty page. */
const PDF = [
  "%PDF-1.4",
  "1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj",
  "2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj",
  "3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] >> endobj",
  "trailer << /Root 1 0 R >>",
  "%%EOF",
].join("\n");

function buttonIn(win = window) {
  return win.document.getElementById("sval-protection-button");
}

/**
 * A server on this computer's loopback address, serving a page and a PDF.
 *
 * @returns {string} The server's address, by IP address.
 */
function loopbackServer() {
  const server = new HttpServer();
  server.registerPathHandler("/", (request, response) => {
    response.setHeader("Content-Type", "text/html", false);
    response.write("<!doctype html><title>Local</title><p>On this computer");
  });
  server.registerPathHandler("/doc.pdf", (request, response) => {
    response.setHeader("Content-Type", "application/pdf", false);
    response.write(PDF);
  });
  server.start(-1);
  atTaskEnd(() => new Promise(resolve => server.stop(resolve)));
  // eslint-disable-next-line sdl/no-insecure-url
  return `http://127.0.0.1:${server.identity.primaryPort}/`;
}

/**
 * @param {string} kind The connection's kind, as `data-connection` reads it.
 * @param {string} what
 * @returns {Promise<void>} Settles once the button shows the selected page
 *   as `kind`.
 */
async function buttonReads(kind, what) {
  await within(
    BrowserTestUtils.waitForCondition(
      () =>
        buttonIn().dataset.connection === kind && buttonIn().checkVisibility(),
      what
    ),
    5_000,
    what
  );
}

add_task(async function svals_own_page_reads_as_svals() {
  await BrowserTestUtils.withNewTab("about:preferences", async () => {
    await buttonReads("internal", "about:preferences reads as internal");
    Assert.equal(buttonIn().dataset.page, "sval", "as Sval's own page");
  });
});

add_task(async function a_file_reads_as_a_file() {
  const dir = await makeTempDir("sval-page-kinds");
  const path = PathUtils.join(dir, "page.html");
  await IOUtils.writeUTF8(path, "<!doctype html><title>File</title>A file");
  const url = PathUtils.toFileURI(path);
  await BrowserTestUtils.withNewTab(url, async () => {
    await buttonReads("internal", "a file reads as internal");
    Assert.equal(buttonIn().dataset.page, "file", "as a file");
  });
});

add_task(async function a_loopback_page_reads_as_secure() {
  const base = loopbackServer();
  await BrowserTestUtils.withNewTab(base, async () => {
    await buttonReads("secure", "the loopback page reads as secure");
    Assert.equal(buttonIn().dataset.tone, "", "with no warning colour");
    Assert.equal(stateOf(window).site, "127.0.0.1", "for its address");
  });
});

add_task(async function a_pdf_reads_as_the_address_it_came_from() {
  const base = loopbackServer();
  await BrowserTestUtils.withNewTab(`${base}doc.pdf`, async browser => {
    await within(
      BrowserTestUtils.waitForCondition(
        () => browser.contentPrincipal?.originNoSuffix === "resource://pdf.js",
        "the PDF viewer"
      ),
      10_000,
      "the PDF viewer"
    );
    await buttonReads("secure", "the PDF on the loopback address");
    Assert.equal(stateOf(window).site, "127.0.0.1", "for its address");
  });
});

add_task(async function a_blank_page_a_site_made_takes_its_identity() {
  await BrowserTestUtils.withNewTab("https://example.com/", async browser => {
    const opened = BrowserTestUtils.waitForNewTab(gBrowser, "about:blank");
    await SpecialPowers.spawn(browser, [], () => {
      content.document.notifyUserGestureActivation();
      content.open("", "_blank");
    });
    const tab = await within(opened, 5_000, "the page's new blank tab");
    atTaskEnd(() => BrowserTestUtils.removeTab(tab));
    await selectTab(tab);
    await buttonReads("associated", "the blank page reads as associated");
    const state = stateOf(window);
    Assert.equal(state.site, "example.com", "with the site that made it");
    Assert.equal(state.connection.tone, null, "and no warning colour");
  });
});
