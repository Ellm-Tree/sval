/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' text fields as a person uses them: a required field of the SMB
 * dialog stops Connect until it is filled, and its password shows with the
 * eye; the device name is kept on Enter; and each add row that refuses
 * what was typed says so on its field and marks it invalid, until the
 * typing changes.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

// The blocking level and the prefs Sval and Firefox derive from it, as this
// file found them: a task that reads the filter lists chooses Custom, the
// one level that draws them.
keepPrefs(
  "browser.sval.adblock.",
  "privacy.trackingprotection.",
  "privacy.query_stripping.",
  "browser.contentblocking.category"
);

/**
 * Whether `field` shows an error and is marked invalid to assistive
 * technology.
 *
 * @param {Element} field A `sval-field`.
 * @returns {Promise<boolean>}
 */
async function showsError(field) {
  await fieldDrawn(field);
  return (
    field.shadowRoot.getElementById("error").checkVisibility() &&
    fieldInner(field).getAttribute("aria-invalid") === "true"
  );
}

add_task(async function connect_waits_for_the_servers_required_fields() {
  const ui = await openSettings();
  await ui.view.show("sync");
  ui.page.SvalStorageSettings.chooseServerFolder();
  const dialog = ui.byId("sval-server-dialog");
  Assert.ok(dialog.open, "the SMB dialog asks");
  const host = ui.byId("sval-server-host");
  const share = ui.byId("sval-server-share");
  for (const field of [host, share]) {
    await typeInto(field, "");
  }
  host.focus();
  EventUtils.synthesizeKey("KEY_Enter", {}, ui.page);
  Assert.ok(dialog.open, "Enter with no server leaves the dialog up");
  Assert.ok(host.validity.valueMissing, "the server is missing");
  Assert.equal(ui.page.document.activeElement, host, "which takes the focus");

  await typeInto(host, "nas.local");
  share.focus();
  EventUtils.synthesizeKey("KEY_Enter", {}, ui.page);
  Assert.ok(dialog.open, "nor with no share");
  Assert.equal(ui.page.document.activeElement, share, "the share takes it");

  const password = ui.byId("sval-server-password");
  await typeInto(password, "secret");
  Assert.equal(
    fieldInner(password).type,
    "password",
    "the password is hidden as it is typed"
  );
  Assert.ok(await pressReveal(password), "the eye shows it");
  Assert.ok(!(await pressReveal(password)), "and hides it again");

  EventUtils.synthesizeKey("KEY_Escape", {}, ui.page);
  await TestUtils.waitForCondition(() => !dialog.open, "Escape closes it");
});

add_task(async function the_device_name_is_kept_on_enter() {
  await SpecialPowers.pushPrefEnv({ set: [["browser.sval.device.name", ""]] });
  const ui = await openSettings();
  await ui.view.show("sync");
  const name = await TestUtils.waitForCondition(
    () => ui.byId("sval-device-name"),
    "the list of devices drawn"
  );
  // The name is this device's row, the first of the list of devices, with
  // the other devices after it or a line that says there are none.
  const { SvalDeviceNames } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs"
  );
  const list = ui.byId("sval-device-list");
  const row = name.closest("sval-row");
  Assert.equal(list.firstElementChild, row, "this device's row comes first");
  Assert.equal(row.dataset.device, "this", "and says it is this device's");
  Assert.equal(ui.view.sectionOf(list), "svalYourDevices", "in Your devices");
  Assert.ok(!ui.view.holds("svalDeviceName"), "the name is no setting's row");
  const others = SvalDeviceNames.others();
  Assert.equal(
    list.children.length,
    1 + others.length,
    "a row for each other device follows"
  );
  Assert.equal(
    !!ui.byId("sval-device-empty").textContent.trim(),
    !others.length,
    "and with none, a line says so"
  );
  name.scrollIntoView();
  await typeInto(name, "Desk  Mac");
  Assert.equal(
    Services.prefs.getStringPref("browser.sval.device.name"),
    "",
    "typing alone keeps nothing"
  );
  EventUtils.synthesizeKey("KEY_Enter", {}, ui.page);
  Assert.equal(
    Services.prefs.getStringPref("browser.sval.device.name"),
    "Desk Mac",
    "Enter keeps the name, its spaces tidied"
  );
});

add_task(async function a_refused_domain_says_so_on_its_field() {
  const ui = await openSettings();
  await ui.view.show("privacy");
  const allowed = ui.byId("sval-allowed");
  ui.page.SvalSettingsUI._openAdvanced(allowed);
  allowed.querySelector('[data-sval-key="add-domain"]').click();
  const field = allowed.querySelector("sval-field");
  await typeInto(field, "not a domain");
  allowed.querySelector('[data-sval-key="adding-domain-add"]').click();
  await TestUtils.waitForCondition(() => field.error, "the domain is refused");
  Assert.ok(await showsError(field), "on its field");
  await typeInto(field, "cdn.example.com", { replace: false });
  Assert.ok(!(await showsError(field)), "typing again clears it");
});

add_task(async function a_list_address_that_is_not_https_says_so() {
  // Only Custom draws the lists, and offers to add one.
  const { SvalBlocking } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalBlocking.sys.mjs"
  );
  await SvalBlocking.customize();
  const ui = await openSettings();
  await ui.view.show("privacy");
  const lists = ui.byId("sval-blocking-lists");
  ui.page.SvalSettingsUI._openAdvanced(lists);
  await TestUtils.waitForCondition(
    () => lists.querySelector('[data-sval-key="add-list"]'),
    "the lists drawn"
  );
  lists.querySelector('[data-sval-key="add-list"]').click();
  const field = () => lists.querySelector("sval-field");
  await TestUtils.waitForCondition(field, "the add row opening");
  await typeInto(field(), "example.org/list.txt");
  Assert.ok(await showsError(field()), "an address with no https is refused");
  Assert.ok(
    lists.querySelector('[data-sval-key="adding-list-add"]').disabled,
    "and Add waits"
  );
  await typeInto(field(), "https://example.org/list.txt");
  Assert.ok(!(await showsError(field())), "an https address is not");
});

add_task(async function a_link_rule_that_matches_nothing_says_so() {
  const ui = await openSettings();
  await ui.view.show("links");
  ui.byId("sval-link-rules-add").click();
  const form = ui
    .byId("sval-link-rules-body")
    .querySelector('[data-form="adding"]');
  const field = form.querySelector("sval-field");
  await typeInto(field, "not a site");
  Assert.ok(await showsError(field), "a site with a space is refused");
  await typeInto(field, "notion.so");
  Assert.ok(!(await showsError(field)), "a site is not");
});
