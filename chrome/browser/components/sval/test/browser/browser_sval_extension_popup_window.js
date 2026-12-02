/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * A popup window an extension opens, such as a password manager's passkey
 * prompt, belongs to no Workspace: it leaves no tab behind when the
 * extension closes it, and it wears the look of the window it opened over
 * (`SvalPanel._startLoose`), in a titlebar Sval draws with the page's title
 * (`popup-custom-titlebar.patch`, `SvalWindow` `mountPopupTitle`).
 */

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
});

/**
 * Loads an extension that opens its own page in a popup window on "open"
 * and closes that window with `windows.remove` on "close", as Bitwarden's
 * passkey prompt does. The page says "loaded" once its extension context is
 * up: a window closed before then logs "FrameData missing"
 * (`ExtensionPageChild` `initExtensionContext`).
 *
 * @returns {Promise<object>}
 */
async function loadPromptExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    background() {
      let id = null;
      browser.test.onMessage.addListener(async message => {
        if (message === "open") {
          const created = await browser.windows.create({
            type: "popup",
            url: "prompt.html",
            width: 380,
            height: 630,
          });
          id = created.id;
          browser.test.sendMessage("opened");
        } else if (message === "close") {
          await browser.windows.remove(id);
          browser.test.sendMessage("closed");
        }
      });
    },
    files: {
      "prompt.html":
        '<!DOCTYPE html><title>Prompt</title><script src="prompt.js"></script><p>Prompt</p>',
      "prompt.js": () => browser.test.sendMessage("loaded"),
    },
  });
  await within(extension.startup(), 20_000, "the extension starting");
  atTaskEnd(() =>
    within(extension.unload(), 10_000, "the extension unloading")
  );
  return extension;
}

add_task(async function an_extensions_popup_leaves_no_tab_behind() {
  const extension = await loadPromptExtension();
  const rows = drawnRows().length;

  const popup = await newWindowAfter(async () => {
    extension.sendMessage("open");
    await within(extension.awaitMessage("opened"), 20_000, "the popup opening");
    await within(
      extension.awaitMessage("loaded"),
      20_000,
      "the prompt loading"
    );
  });
  Assert.ok(!popup.toolbar.visible, "the extension opened a popup");
  Assert.equal(
    SvalWindowWorkspace.of(popup).id,
    null,
    "the popup shows no Workspace"
  );
  Assert.equal(
    popup.document.documentElement.hasAttribute("customtitlebar"),
    document.documentElement.hasAttribute("customtitlebar"),
    "the popup draws its titlebar as its parent window does"
  );
  const title = popup.document.getElementById("sval-popup-title");
  await within(
    TestUtils.waitForCondition(() => title.value === "Prompt", "the title"),
    10_000,
    "the popup's title"
  );
  Assert.ok(
    BrowserTestUtils.isVisible(title),
    "the popup's titlebar shows its page's title"
  );

  const closed = BrowserTestUtils.domWindowClosed(popup);
  extension.sendMessage("close");
  await within(extension.awaitMessage("closed"), 10_000, "the popup closing");
  await within(closed, 10_000, "the popup's window going");
  await SvalPanel.refresh();
  Assert.equal(drawnRows().length, rows, "the panel gains no row");
});

add_task(async function an_extensions_popup_wears_its_parents_look() {
  seeThroughWindow(window);
  const extension = await loadPromptExtension();

  const popup = await newWindowAfter(async () => {
    extension.sendMessage("open");
    await within(extension.awaitMessage("opened"), 20_000, "the popup opening");
    await within(
      extension.awaitMessage("loaded"),
      20_000,
      "the prompt loading"
    );
  });
  atTaskEnd(async () => {
    if (!popup.closed) {
      await within(
        BrowserTestUtils.closeWindow(popup),
        10_000,
        "the popup closing"
      );
    }
  });

  const parent = document.documentElement;
  const root = popup.document.documentElement;
  for (const name of [
    "data-sval-tint",
    "data-sval-ink",
    "data-sval-see-through",
    "data-sval-translucent",
  ]) {
    Assert.equal(
      root.getAttribute(name),
      parent.getAttribute(name),
      `the popup's ${name} is its parent's`
    );
  }
  Assert.ok(SvalPanel._tintProperties.length, "the parent wears a colour");
  for (const name of SvalPanel._tintProperties) {
    Assert.equal(
      root.style.getPropertyValue(name),
      parent.style.getPropertyValue(name),
      `the popup's ${name} is its parent's`
    );
  }
  // Before the extension unloads, which takes the popup's page context away.
  await within(
    BrowserTestUtils.closeWindow(popup),
    10_000,
    "the popup closing"
  );
});
