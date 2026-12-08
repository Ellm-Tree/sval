/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from sval_favorites_menu_helpers.js */

/**
 * An extension's items for a bookmark, the menus API's `bookmark` context,
 * show in the Favorites context menu on a favorite and on a folder, and
 * choosing one hands the extension the id its `bookmarks` API knows the
 * item by.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_favorites_menu_helpers.js",
  this
);

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;

const EXTENSION_ID = "favorites-menu@sval.invalid";
const A = "https://example.com/a";
const B = "https://example.com/b";

/**
 * Loads an extension with one item for `contexts`, which reports what its
 * menus events are given, and the name its `bookmarks` API gives the item
 * chosen on.
 *
 * @param {string[]} contexts The item's contexts.
 * @returns {Promise<object>} the started extension.
 */
async function itemExtension(contexts) {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: EXTENSION_ID } },
      permissions: ["menus", "bookmarks"],
    },
    background() {
      const { browser } = this;
      browser.menus.onShown.addListener(info => {
        browser.test.sendMessage("shown", {
          contexts: info.contexts,
          bookmarkId: info.bookmarkId,
        });
      });
      browser.menus.onClicked.addListener(async info => {
        const [bookmark] = await browser.bookmarks.get(info.bookmarkId);
        browser.test.sendMessage("clicked", {
          menuItemId: info.menuItemId,
          bookmarkId: info.bookmarkId,
          title: bookmark.title,
        });
      });
      browser.test.onMessage.addListener(itemContexts => {
        browser.menus.create(
          { id: "item", title: "Extension item", contexts: itemContexts },
          () => browser.test.sendMessage("created")
        );
      });
    },
    useAddonManager: "temporary",
  });
  await extension.startup();
  atTaskEnd(() => extension.unload());
  extension.sendMessage(contexts);
  await within(extension.awaitMessage("created"), 10_000, "the item made");
  return extension;
}

/**
 * Puts favorite A at the top and favorite B in a folder named "Folder".
 *
 * @returns {Promise<{favorite: string, folder: string}>} their guids.
 */
async function seed() {
  await emptyFavorites();
  const [favorite, folder] = await favoritesStore().insertTree([
    { title: "A", url: A },
    { title: "Folder", children: [{ title: "B", url: B }] },
  ]);
  return { favorite, folder };
}

/**
 * @param {Element} menu
 * @returns {?Element} the extension's item in the menu.
 */
function extensionItemIn(menu) {
  return menu.querySelector(
    `#${CSS.escape(`${makeWidgetId(EXTENSION_ID)}-menuitem-_item`)}`
  );
}

/**
 * Opens the context menu on the item `match` finds in the Favorites menu,
 * chooses the extension's item there, and checks what the extension hears.
 *
 * @param {object} extension
 * @param {Function} match As `itemIn` takes it.
 * @param {string} guid The item's guid.
 * @param {string} title Its name.
 */
async function chooseOn(extension, match, guid, title) {
  atTaskEnd(closeMenus);
  const popup = await openFavorites();
  const menu = await contextOn(await itemIn(popup, match));
  Assert.deepEqual(
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
    { contexts: ["bookmark"], bookmarkId: guid },
    "the extension hears the menu show for the item"
  );
  const item = extensionItemIn(menu);
  Assert.ok(item, "the menu holds the extension's item");
  await chooseMenuItem(item, menu, "the extension's item");
  Assert.deepEqual(
    await within(extension.awaitMessage("clicked"), 10_000, "menus.onClicked"),
    { menuItemId: "item", bookmarkId: guid, title },
    "choosing it hands the extension the item's bookmark"
  );
  Assert.ok(!item.isConnected, "the item goes with the closed menu");
}

add_setup(async function () {
  await TestUtils.waitForCondition(() => SvalPanel._els?.favoritesMenu);
  await favoritesFixture();
});

add_task(async function a_favorites_menu_offers_an_extensions_bookmark_item() {
  const { favorite } = await seed();
  const extension = await itemExtension(["bookmark"]);
  await chooseOn(extension, n => n.uri === A, favorite, "A");
});

add_task(async function a_folders_menu_offers_an_extensions_bookmark_item() {
  const { folder } = await seed();
  const extension = await itemExtension(["bookmark"]);
  await chooseOn(extension, n => n.title === "Folder", folder, "Folder");
});

add_task(async function an_item_for_pages_stays_out_of_the_menu() {
  const { favorite } = await seed();
  const extension = await itemExtension(["page"]);
  atTaskEnd(closeMenus);
  const popup = await openFavorites();
  const menu = await contextOn(await itemIn(popup, n => n.uri === A));
  Assert.deepEqual(
    await within(extension.awaitMessage("shown"), 10_000, "menus.onShown"),
    { contexts: ["bookmark"], bookmarkId: favorite },
    "the extension hears the menu show"
  );
  Assert.equal(extensionItemIn(menu), null, "with none of its items in it");
});
