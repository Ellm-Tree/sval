/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */
/* globals browser */

/**
 * Settings' Extensions category: the list and its switch, an
 * extension's page with its switches, its own settings page and Remove,
 * extensions' shortcuts in Keyboard shortcuts and on each extension's page,
 * and search finding the category.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

ChromeUtils.defineESModuleGetters(this, {
  AddonManager: "resource://gre/modules/AddonManager.sys.mjs",
  ExtensionPermissions: "resource://gre/modules/ExtensionPermissions.sys.mjs",
  ExtensionTestCommon: "resource://testing-common/ExtensionTestCommon.sys.mjs",
  Management: "resource://gre/modules/Extension.sys.mjs",
  PromptTestUtils: "resource://testing-common/PromptTestUtils.sys.mjs",
});

const ID = "settings@sval.invalid";
const NAME = "Settings test extension";
const PRIVATE = "internal:privateBrowsingAllowed";

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel starting");
});

/**
 * Resolves when the extension next finishes starting, after a reload or an
 * enable (`Management`'s `ready`).
 *
 * @returns {Promise<void>}
 */
function nextStart() {
  return new Promise(resolve => {
    const ready = (kind, started) => {
      if (started.id === ID) {
        Management.off("ready", ready);
        resolve();
      }
    };
    Management.on("ready", ready);
  });
}

const EXTENSION = {
  manifest: {
    browser_specific_settings: { gecko: { id: ID } },
    name: NAME,
    description: "Does nothing at all",
    permissions: ["tabs"],
    optional_permissions: ["bookmarks"],
    options_ui: { page: "options.html" },
    commands: {
      "do-nothing": {
        suggested_key: { default: "Alt+Shift+9" },
        description: "Do nothing",
      },
    },
  },
  files: { "options.html": "<!doctype html><title>Options</title>" },
};

/** Installs the extension a task uses, as about:addons' tests do. */
async function installExtension() {
  const extension = ExtensionTestUtils.loadExtension({
    ...EXTENSION,
    useAddonManager: "temporary",
  });
  await extension.startup();
  return extension;
}

/**
 * Installs the extension without `ExtensionTestUtils`, whose wrapper stops
 * following an add-on that something else uninstalls
 * (`AOMExtensionWrapper.onUninstalled`). What the task leaves is removed at
 * its end.
 */
async function installRemovable() {
  const xpi = ExtensionTestCommon.generateXPI(EXTENSION);
  atTaskEnd(async () => {
    await (await AddonManager.getAddonByID(ID))?.uninstall();
    Services.obs.notifyObservers(xpi, "flush-cache-entry");
    xpi.remove(false);
  });
  await AddonManager.installTemporaryAddon(xpi);
}

/**
 * Opens Settings on the Extensions category with the extension listed.
 *
 * @returns {Promise<object>} as `openSettings`, with `row()`.
 */
async function openExtensions() {
  const ui = await openPane(
    "extensions",
    ({ byId }) =>
      byId("sval-extensions-list").querySelector(`[data-extension-id="${ID}"]`),
    "the extension is listed"
  );
  ui.row = () =>
    ui
      .byId("sval-extensions-list")
      .querySelector(`[data-extension-id="${ID}"]`);
  return ui;
}

/**
 * Opens the extension's page from its row.
 *
 * @param {object} ui
 */
async function openExtensionPage(ui) {
  ui.row().querySelector(".sval-extension-link").click();
  await TestUtils.waitForCondition(
    () =>
      !ui.byId("sval-extension-page").hidden &&
      ui.byId("sval-extension-cards").querySelector("[data-extension-card]"),
    "the extension's page shows"
  );
}

add_task(async function the_list_shows_and_switches_an_extension() {
  const extension = await installExtension();
  const ui = await openExtensions();
  Assert.ok(
    !ui.byId("addonsButton")?.checkVisibility(),
    "Firefox's footer link to add-ons is hidden"
  );
  const row = ui.row();
  Assert.equal(
    row.querySelector(".sval-extension-link").textContent,
    NAME,
    "the row names the extension"
  );
  Assert.equal(
    row.querySelector(".sval-extension-line").textContent,
    "Does nothing at all",
    "with its description"
  );
  Assert.ok(
    ui.byId("sval-extensions-empty").hidden,
    "the empty state is hidden"
  );

  const toggle = row.querySelector("sval-switch");
  Assert.ok(toggle.checked, "the switch is on");
  const hash = ui.page.location.hash;
  toggle.click();
  Assert.equal(
    ui.page.location.hash,
    hash,
    "pressing the switch leaves the extension's page closed"
  );
  const addon = await AddonManager.getAddonByID(ID);
  await TestUtils.waitForCondition(
    () => addon.userDisabled && !ui.row().querySelector("sval-switch").checked,
    "the switch turns the extension off"
  );
  const started = nextStart();
  ui.row().querySelector("sval-switch").click();
  await TestUtils.waitForCondition(
    () => !addon.userDisabled && ui.row().querySelector("sval-switch").checked,
    "and on again"
  );
  await within(started, 10_000, "the extension's restart");
  await extension.unload();
  await TestUtils.waitForCondition(
    () => !ui.row(),
    "an uninstalled extension leaves the list"
  );
});

add_task(async function an_extensions_page_changes_what_it_may_do() {
  const extension = await installExtension();
  const ui = await openExtensions();
  await openExtensionPage(ui);

  Assert.equal(
    ui.tab.linkedBrowser.currentURI.spec,
    SvalSettingsTestUtils.address(
      "extensions",
      `extension?id=${encodeURIComponent(ID)}`
    ),
    "the page has an address of its own"
  );
  Assert.equal(ui.byId("sval-extension-title").textContent, NAME);
  Assert.equal(
    ui.byId("sval-extension-back").ariaLabel,
    "Back to Extensions",
    "its Back leads to Extensions"
  );
  Assert.ok(!ui.byId("sval-extensions").checkVisibility(), "the list hides");

  const privateSwitch = () => ui.byId("sval-extension-page-private");
  const allowed = async () =>
    (await ExtensionPermissions.get(ID)).permissions.includes(PRIVATE);
  const before = await allowed();
  Assert.equal(privateSwitch().checked, before, "private windows as set");
  const reloaded = nextStart();
  privateSwitch().click();
  await TestUtils.waitForCondition(
    async () => (await allowed()) !== before,
    "Run in private windows changes the permission"
  );
  await TestUtils.waitForCondition(
    () => privateSwitch()?.checked === !before,
    "and the switch follows it"
  );
  await within(reloaded, 10_000, "the extension's reload");

  const permissions = ui.byId("sval-extension-cards");
  Assert.ok(
    permissions.querySelector(".sval-extension-permissions sval-row"),
    "its permissions are listed in words"
  );
  const optional = permissions.querySelector("#sval-extension-page-optional-0");
  Assert.ok(optional && !optional.checked, "an optional one is off");
  optional.click();
  await TestUtils.waitForCondition(
    async () =>
      (await ExtensionPermissions.get(ID)).permissions.includes("bookmarks"),
    "its switch grants it"
  );

  const settingsCard = () =>
    permissions.querySelector('[data-extension-card="settings"]');
  const settings = () => settingsCard().querySelector("sval-advanced");
  Assert.ok(!settings().open, "the extension's own settings start collapsed");
  // The extension's reload above replaces the card, collapsed again, so
  // each check opens the card as it is and finds its page.
  await TestUtils.waitForCondition(
    () =>
      (settings().open || !ui.view.summaryOf(settings()).click()) &&
      permissions
        .querySelector(
          '[data-extension-card="settings"] inline-options-browser browser'
        )
        ?.browsingContext?.currentURI?.spec.endsWith("/options.html"),
    "the extension's own settings page shows in its card"
  );

  ui.byId("sval-extension-back").click();
  await TestUtils.waitForCondition(
    () =>
      ui.byId("sval-extension-page").hidden &&
      ui.page.document.activeElement ===
        ui.row()?.querySelector(".sval-extension-link"),
    "Back returns to the list, on the extension"
  );
  await extension.unload();
});

/**
 * An extension asking for its options page, as its own button for them
 * does, gets an answer, and the page opens in Settings' Extensions
 * category in a page process of its own, with the extension's APIs at
 * work in it.
 */
add_task(async function an_extensions_own_request_opens_its_page_in_settings() {
  await SvalSettingsTestUtils.closeAll();
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      name: NAME,
      options_ui: { page: "options.html" },
    },
    background() {
      browser.test.onMessage.addListener(async () => {
        await browser.runtime.openOptionsPage();
        browser.test.sendMessage("asked");
      });
    },
    files: {
      "options.html":
        '<!doctype html><meta charset="utf-8"><script src="options.js"></script>',
      "options.js": () => {
        browser.test.sendMessage("options", browser.runtime.getManifest().name);
      },
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));
  const settingsTab = () =>
    gBrowser.tabs.find(tab =>
      /^about:(preferences|settings)([#?]|$)/.test(
        tab.linkedBrowser.currentURI?.spec ?? ""
      )
    );

  // A page on screen, so Settings opens in a tab of its own.
  await openPage(PAGE);
  extension.sendMessage("open");
  await within(extension.awaitMessage("asked"), 15_000, "its request's answer");
  Assert.equal(
    await within(extension.awaitMessage("options"), 15_000, "its page"),
    NAME,
    "its page runs with the extension's APIs"
  );
  const tab = settingsTab();
  Assert.ok(tab, "Settings opened");
  expectOpened(tab);
  const browser = tab.linkedBrowser.contentDocument.querySelector(
    '[data-extension-card="settings"] inline-options-browser browser'
  );
  Assert.ok(
    browser?.browsingContext?.currentURI?.spec.endsWith("/options.html"),
    "the page shows in its card in Settings"
  );
  Assert.ok(browser.isRemoteBrowser, "in a page process");
  Assert.ok(
    !gBrowser.tabs.some(
      t => t.linkedBrowser.currentURI?.spec === "about:addons"
    ),
    "with no add-ons page"
  );
});

/**
 * An extension's options page asks its own questions, such as whether to
 * reset, with the page's dialogs.
 */
add_task(async function an_options_page_in_settings_can_ask_a_question() {
  await SvalSettingsTestUtils.closeAll();
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      name: NAME,
      options_ui: { page: "options.html" },
    },
    background() {
      browser.test.onMessage.addListener(() =>
        browser.runtime.openOptionsPage()
      );
    },
    files: {
      "options.html":
        '<!doctype html><meta charset="utf-8"><script src="options.js"></script>',
      "options.js": () => {
        // eslint-disable-next-line no-alert
        browser.test.sendMessage("answer", window.confirm("Reset?"));
      },
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));

  await openPage(PAGE);
  const opened = BrowserTestUtils.waitForNewTab(
    gBrowser,
    url => url.startsWith("about:preferences"),
    true
  );
  extension.sendMessage("open");
  const tab = await within(opened, 15_000, "Settings opening");
  expectOpened(tab);
  const prompt = await within(
    PromptTestUtils.waitForPrompt(tab.linkedBrowser, {
      modalType: Services.prompt.MODAL_TYPE_CONTENT,
      promptType: "confirm",
    }),
    15_000,
    "the page's question"
  );
  await within(
    PromptTestUtils.handlePrompt(prompt, { buttonNumClick: 0 }),
    10_000,
    "the question closing"
  );
  Assert.equal(
    await within(extension.awaitMessage("answer"), 15_000, "its answer"),
    true,
    "the page is told what the user chose"
  );
});

add_task(async function select_all_and_deselect_all_set_its_workspaces() {
  const { SvalExtensionWorkspaces } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalExtensionWorkspaces.sys.mjs"
  );
  const extension = await installExtension();
  atTaskEnd(() => SvalExtensionWorkspaces.setAvailableIn(ID, null));
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a second window opening"
  );
  await within(win.SvalPanel.started, 20_000, "its panel starting");
  const other = SvalWindowWorkspace.of(win).id;
  atTaskEnd(async () => {
    if (SvalPanel.nodes[other]) {
      await removeWorkspace(other);
    }
  });
  const ui = await openExtensions();
  await openExtensionPage(ui);
  const cards = ui.byId("sval-extension-cards");
  const boxes = () => [
    ...cards.querySelectorAll('[data-row="extension-workspaces"] sval-switch'),
  ];
  const button = key => cards.querySelector(`[data-sval-key="${key}"]`);
  Assert.greaterOrEqual(boxes().length, 2, "a box per Workspace");
  Assert.ok(
    boxes().every(box => box.checked),
    "every Workspace to start"
  );

  button("page-workspaces-none").click();
  Assert.ok(
    boxes().every(box => !box.checked),
    "Deselect all unchecks them"
  );
  await TestUtils.waitForCondition(
    () => SvalExtensionWorkspaces.availableIn(ID)?.length === 0,
    "and keeps the extension out of every Workspace"
  );
  Assert.ok(
    !SvalExtensionWorkspaces.isAvailableIn(
      ID,
      SvalWindowWorkspace.of(window).id
    ),
    "this window's Workspace included"
  );

  const box = boxes().find(each => each.dataset.workspace === other);
  box.click();
  await TestUtils.waitForCondition(
    () => SvalExtensionWorkspaces.availableIn(ID)?.join() === other,
    "checking one keeps it to that Workspace"
  );

  button("page-workspaces-all").click();
  await TestUtils.waitForCondition(
    () => SvalExtensionWorkspaces.availableIn(ID) === null,
    "Select all puts it in every Workspace"
  );
  await TestUtils.waitForCondition(
    () => boxes().length && boxes().every(each => each.checked),
    "and every box shows checked"
  );
  await extension.unload();
});

add_task(async function remove_asks_first() {
  await installRemovable();
  const ui = await openExtensions();
  await openExtensionPage(ui);
  const remove = () =>
    ui
      .byId("sval-extension-cards")
      .querySelector('[data-sval-key="page-remove"]');

  remove().click();
  await ui.view.confirmation("remove-extension");
  await ui.view.answer("cancel", "remove-extension");
  Assert.ok(await AddonManager.getAddonByID(ID), "Cancel keeps the extension");

  remove().click();
  await ui.view.answer("ok", "remove-extension");
  await TestUtils.waitForCondition(
    async () => !(await AddonManager.getAddonByID(ID)),
    "Remove removes it"
  );
  await TestUtils.waitForCondition(
    () => ui.byId("sval-extension-page").hidden && !ui.row(),
    "and the list shows without it"
  );
  Assert.stringContains(
    ui.byId("sval-extensions-message").textContent,
    NAME,
    "the list says which extension went"
  );
  Assert.equal(
    ui.byId("sval-extensions-empty").hidden,
    !!ui.byId("sval-extensions-list").children.length,
    "the empty state shows when nothing is listed"
  );
});

add_task(async function extensions_shortcuts_are_in_keyboard_shortcuts() {
  const extension = await installExtension();
  const ui = await openExtensions();
  await ui.view.show("keyboard");
  const card = await TestUtils.waitForCondition(
    () =>
      ui
        .byId("sval-keys-extensions-list")
        .querySelector(`[data-extension-id="${ID}"]`),
    "the extension's shortcuts are listed"
  );
  Assert.ok(ui.byId("sval-keys-extensions").checkVisibility(), "and shown");
  Assert.equal(card.querySelector("h2").textContent, NAME, "under its name");
  const table = card.querySelector("table");
  Assert.equal(
    (await accessibleOf(table)).name,
    NAME,
    "the table is named by its card's heading"
  );
  const row = card.querySelector(".sval-keys-row");
  Assert.equal(row.querySelector("th").textContent, "Do nothing");
  Assert.ok(
    row.querySelector(".sval-keys-shortcut").textContent.endsWith("9"),
    "with its key"
  );
  Assert.ok(!row.querySelector("button, sval-button"), "read-only");

  card.querySelector(`[data-sval-key="keys-change:${ID}"]`).click();
  const editable = await TestUtils.waitForCondition(
    () =>
      ui.byId("sval-extension-page").checkVisibility() &&
      ui
        .byId("sval-extension-cards")
        .querySelector(
          '[data-extension-card="shortcuts"] [data-command="do-nothing"]'
        ),
    "Change leads to the extension's own shortcuts"
  );
  const heading = editable
    .closest("section")
    .querySelector(".sval-site-card-title");
  Assert.equal(
    ui.page.document.activeElement,
    heading,
    "with the focus on that card"
  );
  Assert.equal(
    (await accessibleOf(editable.closest("table"))).name,
    heading.textContent,
    "whose heading names its table"
  );
  const commands = WebExtensionPolicy.getByID(ID).extension.shortcuts;
  editable.querySelector('[data-action="clear"]').click();
  await TestUtils.waitForCondition(
    async () =>
      !(await commands.allCommands()).find(c => c.name === "do-nothing")
        .shortcut,
    "Clear takes the shortcut away"
  );
  const reset = await TestUtils.waitForCondition(
    () =>
      ui
        .byId("sval-extension-cards")
        .querySelector(
          '[data-command="do-nothing"] [data-action="reset"]:not([hidden])'
        ),
    "and Reset is offered"
  );
  reset.click();
  await TestUtils.waitForCondition(
    async () =>
      (await commands.allCommands()).find(c => c.name === "do-nothing")
        .shortcut,
    "Reset puts the extension's own shortcut back"
  );

  const editing = await TestUtils.waitForCondition(
    () =>
      ui
        .byId("sval-extension-cards")
        .querySelector(
          '[data-command="do-nothing"] [data-action="reset"][hidden]'
        )
        ?.closest("[data-command]"),
    "the card drawn with the shortcut back"
  );
  editing.querySelector('[data-action="change"]').click();
  const field = editing.querySelector(".sval-keys-new");
  Assert.equal(field.localName, "sval-field", "Change opens Sval's field");
  Assert.ok(field.checkVisibility(), "which shows");
  Assert.equal(
    field.shadowRoot.activeElement,
    fieldInner(field),
    "with the focus in it"
  );
  Assert.ok(fieldInner(field).readOnly, "taking keys, never text");
  EventUtils.synthesizeKey("K", { altKey: true, shiftKey: true }, ui.page);
  await TestUtils.waitForCondition(
    async () =>
      (await commands.allCommands()).find(c => c.name === "do-nothing")
        .shortcut === "Alt+Shift+K",
    "the keys pressed in it are the new shortcut"
  );
  await extension.unload();
});

add_task(async function search_finds_the_extensions_category() {
  await panelWithFolder(null);
  const ui = await openSettings();
  await ui.view.search("install from file");
  const pane = ui.view.paneElement("extensions");
  Assert.ok(
    !pane.hidden && !pane.classList.contains("visually-hidden"),
    "the Extensions category is found"
  );
});
