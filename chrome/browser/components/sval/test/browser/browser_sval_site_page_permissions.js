/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_site_page_helpers.js */

/**
 * The site page's Permissions card (site page spec, Permissions). For the
 * whole site it lists only what each address holds, under that address. At
 * an address, picked in "Applies to", it has a row for every permission of
 * that address alone, a port being an address with choices of its own. A
 * change writes the row's address and no other, Default clears it, the
 * cookie exception is last, and changes made elsewhere are followed.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_site_page_helpers.js",
  this
);

const { SvalProtectionButton } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);

const SITE = "example.com";
const HOME = "https://example.com";
const SUB = "https://alerts.example.com";
const SUB_ADDRESS = "alerts.example.com";
const PORT_ADDRESS = "example.com:8443";
/* eslint-disable sdl/no-insecure-url */
const HTTP_HOME = "http://example.com";
const LOCAL = "127.0.0.1";
const PORT_A = "http://127.0.0.1:8799";
const PORT_B = "http://127.0.0.1:8533";
/* eslint-enable sdl/no-insecure-url */

/** The "Applies to" select's value for the whole site. */
const ALL = "+all";

const principalOf = origin =>
  Services.scriptSecurityManager.createContentPrincipalFromOrigin(origin);

const held = (origin, id) =>
  Services.perms.testExactPermissionFromPrincipal(principalOf(origin), id);

const key = (address, id) => `site-perm:${address}:${id}`;

const hold = (origin, id, action) =>
  Services.perms.addFromPrincipal(principalOf(origin), id, action);

/**
 * @param {object} ui
 * @returns {?Element} The "Applies to" select.
 */
function scopeSelect(ui) {
  const select = ui.byId("sval-site-scope-select");
  return select?.checkVisibility() ? select : null;
}

/**
 * @param {object} ui
 * @returns {string[]} The page's cards and headings, top down, by name.
 */
function cardsOf(ui) {
  return [
    ...ui.doc.querySelectorAll("#sval-site-cards > [data-site-card]"),
  ].map(card => card.dataset.siteCard);
}

/**
 * @param {object} ui
 * @returns {Element[]} The Permissions card's selects, top down.
 */
function permissionSelects(ui) {
  return [
    ...ui.doc.querySelectorAll('[data-site-card="permissions"] sval-select'),
  ];
}

add_setup(function () {
  Services.perms.removeAll();
  registerCleanupFunction(() => Services.perms.removeAll());
});

add_task(async function the_whole_site_lists_what_each_address_holds() {
  Services.perms.removeAll();
  hold(SUB, "camera", Services.perms.ALLOW_ACTION);
  hold(`https://${PORT_ADDRESS}`, "geo", Services.perms.DENY_ACTION);
  const { page } = await openAt(PAGE_URL(SITE));
  const ui = await untilSitePage(page, SITE);
  const select = () => ui.byKey(key(SUB_ADDRESS, "camera"));
  await until(select, "the subdomain's camera row");
  Assert.deepEqual(
    permissionSelects(ui).map(el => el.dataset.svalKey),
    [key(SUB_ADDRESS, "camera"), key(PORT_ADDRESS, "geo")],
    "only what the addresses hold, by address"
  );
  Assert.deepEqual(
    [
      ...ui.doc.querySelectorAll(
        '[data-site-card="permissions"] .sval-site-address-head'
      ),
    ].map(head => head.textContent),
    [SUB_ADDRESS, PORT_ADDRESS],
    "each under its address"
  );
  ok(!ui.byKey("site-perm-none"), "no line saying nothing is saved");
  const label = SitePermissions.getPermissionLabel("camera");
  await fieldDrawn(select());
  const { name } = await accessibleOf(fieldInner(select()));
  ok(
    name.includes(label) && name.includes(SUB_ADDRESS),
    "named for its permission and address"
  );
  Assert.deepEqual(
    scopeSelect(ui).options.map(([value]) => value),
    [ALL, SUB_ADDRESS, PORT_ADDRESS, "+add-host"],
    "Applies to lists each address"
  );

  change(select(), String(SitePermissions.BLOCK));
  await until(
    () => held(SUB, "camera") === Services.perms.DENY_ACTION,
    "the subdomain's camera blocked"
  );
  is(
    held(HOME, "camera"),
    Services.perms.UNKNOWN_ACTION,
    "the site's own address untouched"
  );

  is(select().options[0][0], "", "Default comes first");
  is(
    select().closest(".sval-site-row").dataset.byDefault,
    String(SitePermissions.UNKNOWN),
    "Default says what the address gets without a choice"
  );
  change(select(), "");
  await until(
    () => held(SUB, "camera") === Services.perms.UNKNOWN_ACTION,
    "Default clearing the subdomain's camera"
  );
  await until(() => !select(), "the cleared row leaving the card");
  ok(
    !ui.doc.querySelector(
      '[data-site-card="permissions"] .sval-site-row button'
    ),
    "the rows have no clear button: Default clears"
  );
  change(ui.byKey(key(PORT_ADDRESS, "geo")), "");
  await until(
    () => ui.byKey("site-perm-none"),
    "the card saying nothing is saved"
  );
});

add_task(async function a_port_has_permissions_of_its_own() {
  Services.perms.removeAll();
  hold(PORT_A, "camera", Services.perms.DENY_ACTION);
  hold(PORT_B, "camera", Services.perms.DENY_ACTION);
  const { page } = await openAt(PAGE_URL(LOCAL));
  const ui = await untilSitePage(page, LOCAL);
  await until(() => scopeSelect(ui), "Applies to");
  Assert.deepEqual(
    scopeSelect(ui).options.map(([value]) => value),
    [ALL, "127.0.0.1:8533", "127.0.0.1:8799", "+add-host"],
    "each port is an address to pick"
  );

  change(scopeSelect(ui), "127.0.0.1:8799");
  const camera = () => ui.byKey(key("127.0.0.1:8799", "camera"));
  await until(camera, "the port's camera row");
  is(camera().value, String(SitePermissions.BLOCK), "it reads the port's own");
  ok(
    permissionSelects(ui).every(el =>
      el.dataset.svalKey.startsWith("site-perm:127.0.0.1:8799:")
    ),
    "the card holds that port's rows alone"
  );
  ok(
    !ui.doc.querySelector('[data-site-card="permissions"] .sval-site-host'),
    "no row names an address"
  );
  ok(
    ui.byKey(key("127.0.0.1:8799", "microphone")),
    "with a row for a permission the port has no choice for"
  );
  const cards = cardsOf(ui);
  ok(
    cards.indexOf("protections") < cards.indexOf("permissions") &&
      cards.indexOf("permissions") < cards.indexOf("whole"),
    "Permissions stands with the port's choices, above the whole site's cards"
  );
  ok(!cards.includes("choices"), "with no heading between them");
  ok(
    page.location.hash.includes(
      new URLSearchParams({ scope: "127.0.0.1:8799" })
    ),
    "the address is kept in the page's own"
  );

  change(camera(), String(SitePermissions.ALLOW));
  await until(
    () => held(PORT_A, "camera") === Services.perms.ALLOW_ACTION,
    "the port's camera allowed"
  );
  is(
    held("https://127.0.0.1:8799", "camera"),
    Services.perms.ALLOW_ACTION,
    "over https too"
  );
  is(
    held(PORT_B, "camera"),
    Services.perms.DENY_ACTION,
    "the other port keeps its own answer"
  );

  change(scopeSelect(ui), "127.0.0.1:8533");
  await until(
    () =>
      ui.byKey(key("127.0.0.1:8533", "camera"))?.value ===
      String(SitePermissions.BLOCK),
    "the other port's own answer"
  );
});

add_task(async function the_sites_own_name_has_permissions_alone() {
  Services.perms.removeAll();
  const { page } = await openAt(`${PAGE_URL(SITE)}&scope=${SITE}`);
  const ui = await untilSitePage(page, SITE);
  await until(() => ui.byKey(key(SITE, "camera")), "the name's camera row");
  Assert.deepEqual(
    cardsOf(ui).slice(0, 3),
    ["permissions", "choices", "protections"],
    "Permissions leads, and a heading says what the other cards cover"
  );
});

add_task(async function a_host_with_choices_keeps_its_cards_together() {
  Services.perms.removeAll();
  const { page } = await openAt(`${PAGE_URL(SITE)}&scope=${SUB_ADDRESS}`);
  const ui = await untilSitePage(page, SITE);
  await until(
    () => ui.byKey(key(SUB_ADDRESS, "camera")),
    "the host's camera row"
  );
  const cards = cardsOf(ui);
  ok(
    cards.indexOf("protections") < cards.indexOf("permissions") &&
      cards.indexOf("permissions") < cards.indexOf("whole"),
    "Permissions stands with the host's choices, above the whole site's cards"
  );
  ok(!cards.includes("choices"), "with no heading between them");
});

add_task(async function the_two_schemes_answers_show_apart() {
  Services.perms.removeAll();
  hold(HOME, "geo", Services.perms.ALLOW_ACTION);
  hold(HTTP_HOME, "geo", Services.perms.DENY_ACTION);
  const { page } = await openAt(`${PAGE_URL(SITE)}&scope=${SITE}`);
  const ui = await untilSitePage(page, SITE);
  const row = scheme => ui.byKey(`${key(SITE, "geo")}:${scheme}`);
  await until(() => row("http"), "the http answer's row");
  is(row("https").value, String(SitePermissions.ALLOW), "https reads its own");
  is(row("http").value, String(SitePermissions.BLOCK), "and http its own");
  is(
    row("http").closest(".sval-site-row").querySelector(".sval-site-host")
      ?.textContent,
    "http",
    "a chip names the scheme"
  );
  change(row("http"), String(SitePermissions.ALLOW));
  await until(() => ui.byKey(key(SITE, "geo")), "the two becoming one row");
  ok(!row("http"), "with no row per scheme");
});

add_task(async function the_cookie_row_writes_the_cookie_permission() {
  Services.perms.removeAll();
  const { page } = await openAt(`${PAGE_URL(SITE)}&scope=${SITE}`);
  const ui = await untilSitePage(page, SITE);
  const select = () => ui.byKey(key(SITE, "cookie"));
  await until(select, "the cookie row");
  is(permissionSelects(ui).at(-1), select(), "the cookie row is last");
  is(select().value, "", "it reads Default");
  Assert.deepEqual(
    select().options.map(([value]) => value),
    [
      "",
      String(SitePermissions.ALLOW),
      String(SitePermissions.ALLOW_COOKIES_FOR_SESSION),
      String(SitePermissions.BLOCK),
    ],
    "its values"
  );
  is(
    select().closest(".sval-site-row").dataset.byDefault,
    String(SitePermissions.ALLOW),
    "Default allows"
  );
  ok(
    select().closest(".sval-site-row").querySelector(".sval-site-row-sub"),
    "its line"
  );
  change(select(), String(SitePermissions.ALLOW_COOKIES_FOR_SESSION));
  await until(
    () => held(HOME, "cookie") === SitePermissions.ALLOW_COOKIES_FOR_SESSION,
    "the cookie exception written"
  );
  change(select(), String(SitePermissions.ALLOW));
  await until(
    () => held(HOME, "cookie") === Services.perms.ALLOW_ACTION,
    "Allow written even where it is the default"
  );
  await until(
    () => select().value === String(SitePermissions.ALLOW),
    "redrawn"
  );
  change(select(), "");
  await until(
    () => held(HOME, "cookie") === Services.perms.UNKNOWN_ACTION,
    "Default removing the exception"
  );
});

add_task(async function a_change_made_elsewhere_shows() {
  Services.perms.removeAll();
  const { page } = await openAt(PAGE_URL(SITE));
  const ui = await untilSitePage(page, SITE);
  await until(() => ui.byKey("site-perm-none"), "nothing saved");
  ok(!scopeSelect(ui), "and no address to pick");
  hold(SUB, "microphone", Services.perms.DENY_ACTION);
  await until(
    () =>
      ui.byKey(key(SUB_ADDRESS, "microphone"))?.value ===
      String(SitePermissions.BLOCK),
    "the new permission's row"
  );
  await until(
    () => scopeSelect(ui)?.options.some(([value]) => value === SUB_ADDRESS),
    "Applies to listing its address"
  );
  change(scopeSelect(ui), SUB_ADDRESS);
  await until(
    () => ui.byKey(key(SUB_ADDRESS, "camera")),
    "the address's camera row"
  );
  SitePermissions.setForPrincipal(
    principalOf(SUB),
    "camera",
    SitePermissions.ALLOW
  );
  await until(
    () =>
      ui.byKey(key(SUB_ADDRESS, "camera")).value ===
      String(SitePermissions.ALLOW),
    "the camera row following the site menu's change"
  );
  await until(
    () => ui.byKey("site-forget") && !ui.byKey("site-forget").disabled,
    "a permission counting as held"
  );
});

add_task(async function another_sites_change_leaves_the_page_alone() {
  Services.perms.removeAll();
  const { page } = await openAt(`${PAGE_URL(SITE)}&scope=${SITE}`);
  const ui = await untilSitePage(page, SITE);
  await until(() => ui.byKey(key(SITE, "camera")), "the camera row");
  const drawn = ui.byKey(key(SITE, "camera"));
  // The permission manager notifies observers before its call returns.
  hold("https://example.net", "camera", Services.perms.ALLOW_ACTION);
  is(
    ui.byKey(key(SITE, "camera")),
    drawn,
    "another site's change leaves the cards as drawn"
  );
  hold(SUB, "geo", Services.perms.ALLOW_ACTION);
  isnot(
    ui.byKey(key(SITE, "camera")),
    drawn,
    "the site's own change redraws them"
  );
});

add_task(async function add_an_address_takes_a_port() {
  Services.perms.removeAll();
  const { page } = await openAt(PAGE_URL(LOCAL));
  const ui = await untilSitePage(page, LOCAL);
  ok(
    !ui.doc.querySelector('[data-site-card="permissions"] sval-button'),
    "the card has no button of its own"
  );
  ui.byId("sval-site-more").click();
  await until(
    () => ui.byId("sval-site-more-menu").hasAttribute("open"),
    "the ⋯ menu opening"
  );
  ui.byId("sval-site-add-host").click();
  await until(() => ui.byKey("site-add-host"), "the Add an address field");
  const input = ui.byKey("site-add-host");
  is(
    input.placeholder,
    "127.0.0.1:8080",
    "a site with no names under it has a port as its example"
  );
  input.value = "127.0.0.2:8080";
  input.dispatchEvent(new Event("input"));
  ok(ui.byKey("site-add-host-add").disabled, "another site is refused");
  input.value = "127.0.0.1:8080";
  input.dispatchEvent(new Event("input"));
  await clickOn(ui.byKey("site-add-host-add"), "Add");
  await until(
    () => scopeSelect(ui)?.value === "127.0.0.1:8080",
    "the port in view"
  );
  ok(
    ui.byKey(key("127.0.0.1:8080", "camera")),
    "with a row for each permission"
  );
});

add_task(async function the_page_opens_at_an_address() {
  Services.perms.removeAll();
  hold(PORT_A, "camera", Services.perms.DENY_ACTION);
  const { page } = await openAt(PAGE_URL(SITE));
  await untilSitePage(page, SITE);
  SvalProtectionButton.forWindow(window).manageSite(LOCAL, {
    section: "permissions",
    address: "127.0.0.1:8799",
  });
  const ui = await untilSitePage(page, LOCAL);
  await until(
    () => scopeSelect(ui)?.value === "127.0.0.1:8799",
    "the page at the address it was asked for"
  );
  is(
    ui.byKey(key("127.0.0.1:8799", "camera")).value,
    String(SitePermissions.BLOCK),
    "showing that address's own answer"
  );
});
