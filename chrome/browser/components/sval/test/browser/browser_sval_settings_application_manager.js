/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * General's Files and applications: a file type's Manage apps opens
 * Firefox's application manager over Settings, which lists the apps the
 * type can open in and removes the one the user picks.
 */

/* import-globals-from head.js */

const TYPE = "application/pdf";
const MANAGER =
  "chrome://browser/content/preferences/dialogs/applicationManager.xhtml";
const APP_NAME = "Sval test app";
const APP_TEMPLATE = "https://example.com/sval-test-app?u=%s";

const handlerService = Cc[
  "@mozilla.org/uriloader/handler-service;1"
].getService(Ci.nsIHandlerService);

/** The type's handler info as the handler service has it stored. */
function handlerInfo() {
  return Cc["@mozilla.org/mime;1"]
    .getService(Ci.nsIMIMEService)
    .getFromTypeAndExtension(TYPE, "pdf");
}

/** Whether the type lists the test's app among the apps it can open in. */
function listsTestApp() {
  return [...handlerInfo().possibleApplicationHandlers.enumerate()].some(
    app => app instanceof Ci.nsIWebHandlerApp && app.uriTemplate == APP_TEMPLATE
  );
}

add_setup(function () {
  const app = Cc["@mozilla.org/uriloader/web-handler-app;1"].createInstance(
    Ci.nsIWebHandlerApp
  );
  app.name = APP_NAME;
  app.uriTemplate = APP_TEMPLATE;
  const info = handlerInfo();
  info.possibleApplicationHandlers.appendElement(app);
  handlerService.store(info);
  registerCleanupFunction(() => {
    const stored = handlerInfo();
    const apps = stored.possibleApplicationHandlers;
    for (let i = apps.length - 1; i >= 0; i--) {
      const each = apps.queryElementAt(i, Ci.nsIHandlerApp);
      if (
        each instanceof Ci.nsIWebHandlerApp &&
        each.uriTemplate == APP_TEMPLATE
      ) {
        apps.removeElementAt(i);
      }
    }
    handlerService.store(stored);
  });
});

add_task(async function manage_apps_lists_the_app_and_removes_it() {
  const ui = await openSvalSettings();
  await ui.view.show("general");
  const doc = ui.page.document;
  let menu;
  await within(
    TestUtils.waitForCondition(() => {
      menu = doc.querySelector(`moz-box-item[type="${TYPE}"] .actionsMenu`);
      return menu?.querySelector('option[value="manage-app"]');
    }, "the type's row offers Manage apps"),
    20_000,
    "the applications list"
  );
  menu.value = "manage-app";
  menu.dispatchEvent(new CustomEvent("change"));

  let dialog;
  atTaskEnd(() => dialog?.close());
  await within(
    TestUtils.waitForCondition(() => {
      dialog = ui.page.gSubDialog._topDialog;
      return dialog?._frame.contentDocument?.documentURI == MANAGER;
    }, "the application manager opens"),
    10_000,
    "the application manager opening"
  );
  await within(dialog._dialogReady, 10_000, "the application manager loading");
  const managerDoc = dialog._frame.contentDocument;
  const list = managerDoc.getElementById("appList");
  // The dialog fills its list after an asynchronous step of its load
  // (`gAppManagerDialog.init`).
  let item;
  await within(
    TestUtils.waitForCondition(() => {
      item = [...list.itemChildren].find(
        each => each.app.uriTemplate == APP_TEMPLATE
      );
      return item;
    }, "the dialog lists the type's app"),
    10_000,
    "the dialog's list filling"
  );
  Assert.equal(
    item.querySelector("label").value,
    APP_NAME,
    "under the app's name"
  );

  list.selectedItem = item;
  const remove = managerDoc.getElementById("remove");
  await within(
    TestUtils.waitForCondition(() => !remove.disabled, "Remove is enabled"),
    5_000,
    "Remove enabling"
  );
  remove.click();
  Assert.ok(
    ![...list.itemChildren].includes(item),
    "the app leaves the dialog's list"
  );
  const closed = BrowserTestUtils.waitForEvent(
    dialog._frame.contentWindow,
    "unload"
  );
  managerDoc.querySelector("dialog").acceptDialog();
  await within(closed, 10_000, "the application manager closing");
  Assert.ok(!listsTestApp(), "the type no longer lists the app");
  BrowserTestUtils.removeTab(ui.tab);
});
