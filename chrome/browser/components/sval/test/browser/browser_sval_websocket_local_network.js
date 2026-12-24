/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A page's WebSocket to an app on this computer waits for the user's answer:
 * Allow connects it, and Block keeps the page from the app.
 */

const { require } = ChromeUtils.importESModule(
  "resource://devtools/shared/loader/Loader.sys.mjs"
);
const WebSocketServer = require("resource://devtools/server/socket/websocket-server.js");

const PERMISSION = "loopback-network";

/** The app on this computer, and how many WebSockets it has opened. */
const app = { port: 0, opened: 0 };

add_setup(async function () {
  const sockets = [];
  const server = Cc["@mozilla.org/network/server-socket;1"].createInstance(
    Ci.nsIServerSocket
  );
  server.init(-1, true, -1);
  server.asyncListen({
    async onSocketAccepted(_server, transport) {
      const input = transport
        .openInputStream(0, 0, 0)
        .QueryInterface(Ci.nsIAsyncInputStream);
      const output = transport
        .openOutputStream(0, 0, 0)
        .QueryInterface(Ci.nsIAsyncOutputStream);
      try {
        sockets.push(await WebSocketServer.accept(transport, input, output));
        app.opened++;
      } catch {
        // Gecko closes a connection it has not let the page use.
      }
    },
    onStopListening() {},
  });
  app.port = server.port;
  registerCleanupFunction(() => {
    sockets.forEach(socket => socket.close());
    server.close();
  });

  // The harness serves every site from this computer, so its own address has
  // to count as a public one for the page to be a site on the internet.
  await SpecialPowers.pushPrefEnv({
    set: [["network.lna.address_space.public.override", "127.0.0.1:4443"]],
  });
});

/**
 * A page no other test has loaded. Gecko reads where a cached page came from
 * out of its cache entry, which can lack it, and then asks nothing.
 *
 * @param {string} name
 * @returns {string}
 */
function siteFor(name) {
  return `${PAGE2}?${name}`;
}

/**
 * Opens a WebSocket from the page to the app, and waits for the prompt.
 *
 * @param {Element} browser
 * @returns {Promise<Element>} The prompt's popupnotification.
 */
async function connectAndAsk(browser) {
  const shown = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popupshown"
  );
  await SpecialPowers.spawn(browser, [app.port], port => {
    const page = content.wrappedJSObject;
    page.eval(`
      window.answer = "waiting";
      window.socket = new WebSocket("ws://localhost:${port}/");
      socket.onopen = () => (window.answer = "open");
      socket.onerror = () => (window.answer = "error");
    `);
  });
  await within(shown, 10_000, "the prompt");
  const prompt = PopupNotifications.panel.firstElementChild;
  Assert.equal(
    prompt.notification.id,
    PERMISSION,
    "the prompt asks about apps on this computer"
  );
  Assert.equal(await answerOf(browser), "waiting", "the page has no answer");
  return prompt;
}

function answerOf(browser) {
  return SpecialPowers.spawn(browser, [], () => content.wrappedJSObject.answer);
}

/**
 * Presses a button of the prompt and waits for the page's answer.
 *
 * @param {Element} browser
 * @param {Element} button
 * @param {string} what
 * @returns {Promise<string>} What the page's WebSocket did.
 */
async function press(browser, button, what) {
  const hidden = BrowserTestUtils.waitForEvent(
    PopupNotifications.panel,
    "popuphidden"
  );
  await clickOn(button, what);
  await within(hidden, 5_000, "the prompt closing");
  await TestUtils.waitForCondition(
    async () => (await answerOf(browser)) !== "waiting",
    "the page has its answer"
  );
  return answerOf(browser);
}

function forget(browser) {
  SitePermissions.removeFromPrincipal(
    browser.contentPrincipal,
    PERMISSION,
    browser
  );
}

add_task(async function block_keeps_the_page_from_the_app() {
  await BrowserTestUtils.withNewTab(siteFor("block"), async browser => {
    const before = app.opened;
    const prompt = await connectAndAsk(browser);
    Assert.equal(
      await press(browser, prompt.secondaryButton, "Block"),
      "error",
      "the page's WebSocket fails"
    );
    Assert.equal(app.opened, before, "and the app never heard from the page");
    forget(browser);
  });
});

add_task(async function allow_connects_the_page_to_the_app() {
  await BrowserTestUtils.withNewTab(siteFor("allow"), async browser => {
    const prompt = await connectAndAsk(browser);
    Assert.equal(
      await press(browser, prompt.button, "Allow"),
      "open",
      "the page's WebSocket opens"
    );
    forget(browser);
  });
});
