/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_site_page_helpers.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * Settings' lists are `sval-list`s of `sval-row`s, drawn from the rows'
 * tokens with the same space above and below each row and a divider
 * between two rows: Sites with its hosts a level down and its names as
 * `sval-link`s, blocking's lists and allowed domains, and a site page's
 * rows. Their rows draw no fill of their own, so a see-through window and
 * a Workspace's colours show through.
 */

for (const helpers of [
  "sval_site_page_helpers.js",
  "sval_preferences_helpers.js",
]) {
  Services.scriptloader.loadSubScript(
    getRootDirectory(gTestPath) + helpers,
    this
  );
}

const { SvalSiteProtections, SITE_BRANCH } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
);
const { SvalJavascript, SITE_BRANCH: JS_BRANCH } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalJavascript.sys.mjs"
);

// No page is ever served from these names, so nothing else holds them.
// The blocking level and the prefs Sval and Firefox derive from it, as this
// file found them: the task that reads the filter lists chooses Custom, the
// one level that draws them.
keepPrefs(
  "browser.sval.adblock.",
  "privacy.trackingprotection.",
  "privacy.query_stripping.",
  "browser.contentblocking.category"
);

const SITE = "sval-lists-test.com";
const HOST = `app.${SITE}`;
const OTHER = "sval-lists-other.com";

function reset() {
  clearPrefBranches(SITE_BRANCH, JS_BRANCH);
}

add_setup(function () {
  registerCleanupFunction(reset);
});

/**
 * @param {Element} row A `sval-row`.
 * @returns {CSSStyleDeclaration} The style of the box it draws.
 */
function boxStyle(row) {
  const box = row.shadowRoot.getElementById("row");
  return box.documentGlobal.getComputedStyle(box);
}

/**
 * @param {Element} el
 * @param {string} name A role's name without `--sval-`.
 * @returns {string} The colour the role resolves to at `el`.
 */
function role(el, name) {
  const probe = el.ownerDocument.createElement("span");
  probe.style.color = `var(--sval-${name})`;
  el.append(probe);
  const colour = el.documentGlobal.getComputedStyle(probe).color;
  probe.remove();
  return colour;
}

add_task(async function sites_is_a_list_of_rows_and_links() {
  reset();
  SvalJavascript.setEnabled(SITE, false);
  SvalJavascript.setEnabled(OTHER, false);
  SvalSiteProtections.setMedia(HOST, "allow");
  const { page } = await openAt(SvalSettingsTestUtils.address("sites"));
  const ui = partsOf(page);
  await until(ui.sitesShown, "the Sites list showing");
  const row = name =>
    ui.doc.querySelector(`#sval-sites-body sval-row[data-site="${name}"]`);
  await until(() => row(HOST), "the host's row");
  const list = row(SITE).parentElement;
  Assert.equal(list.localName, "sval-list", "the rows are a sval-list");
  const acc = await accessibleOf(list);
  Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_LIST);
  Assert.equal(acc.name, "Your sites");

  await fieldDrawn(row(SITE));
  await fieldDrawn(row(HOST));
  const site = boxStyle(row(SITE));
  Assert.equal(site.minHeight, "52px", "a site's row keeps its height");
  Assert.equal(site.paddingTop, "8px", "and its padding");
  Assert.equal(site.paddingBottom, "8px", "the same below its words");
  Assert.equal(site.paddingLeft, "12px");
  Assert.equal(site.marginLeft, "-12px", "reaching into the card's padding");
  const sites = [...list.children].filter(r => r.level === 1);
  Assert.greater(sites.length, 1, "two sites listed");
  for (const r of sites) {
    await fieldDrawn(r);
  }
  Assert.equal(sites[0], list.firstElementChild, "a site's row leads");
  Assert.equal(
    boxStyle(sites[0]).borderTopWidth,
    "0px",
    "with no line over it"
  );
  Assert.equal(
    boxStyle(sites[1]).borderTopWidth,
    "1px",
    "a divider between two sites"
  );
  Assert.equal(
    boxStyle(sites[1]).borderTopColor,
    role(list, "border"),
    "in the border role"
  );
  Assert.equal(
    InspectorUtils.colorToRGBA(site.backgroundColor).a,
    0,
    "and no fill of its own"
  );
  const host = boxStyle(row(HOST));
  Assert.equal(host.minHeight, "44px", "a host's row is shorter");
  Assert.equal(host.paddingLeft, "36px", "and set in under its site");
  Assert.equal(
    host.borderTopColor,
    role(list, "border-subtle"),
    "behind a fainter divider"
  );
  InspectorUtils.addPseudoClassLock(row(SITE), ":hover");
  Assert.equal(
    boxStyle(row(SITE)).backgroundColor,
    role(list, "card-hover"),
    "a row fills under the pointer"
  );
  InspectorUtils.removePseudoClassLock(row(SITE), ":hover");
  Assert.ok(row(SITE).clickable, "the whole row opens the site");

  const link = row(SITE).querySelector(".sval-sites-link");
  Assert.equal(link.localName, "sval-link", "the site's name is a sval-link");
  Assert.equal(link.look, "plain");
  await fieldDrawn(link);
  const inner = link.shadowRoot.querySelector("a");
  const named = await accessibleOf(inner);
  Assert.equal(named.role, Ci.nsIAccessibleRole.ROLE_LINK);
  Assert.equal(named.name, SITE, "named by the site");
  Assert.ok(named.description, "and described by what differs");
  inner.scrollIntoView({ block: "center" });
  await clickOn(inner, "the inner");
  await until(() => ui.shown(), "the site's page");
  Assert.equal(ui.title(), SITE, "the link opens the site's page");
  // The page redraws its data and Forget cards as the read of stored data
  // and the count it began answer, which replaces their rows.
  await until(
    () => !ui.byId("sval-site-page").hasAttribute("data-busy"),
    "the site's page reading what the site holds"
  );

  // A site page's rows are rows of a card, not list items.
  const rows = [...ui.doc.querySelectorAll("#sval-site-cards .sval-site-row")];
  Assert.greater(rows.length, 1, "the page has rows");
  for (const r of rows) {
    Assert.equal(r.localName, "sval-row");
    await fieldDrawn(r);
  }
  const lone = await accessibleOf(rows[0]);
  Assert.notEqual(lone?.role, Ci.nsIAccessibleRole.ROLE_LISTITEM);
  const second = rows.find(r =>
    r.previousElementSibling?.classList.contains("sval-site-row")
  );
  Assert.ok(second, "two rows of a card sit together");
  Assert.equal(boxStyle(second).borderTopWidth, "1px", "a divider between");
  Assert.equal(boxStyle(second).paddingTop, "12px", "with its space");
  Assert.equal(boxStyle(second).columnGap, "16px", "and its parts' gap");
  for (const r of rows) {
    const after = r.nextElementSibling?.classList.contains("sval-site-row");
    Assert.equal(
      boxStyle(r).paddingBottom,
      after ? "12px" : "0px",
      "a row's foot matches the next row's top, and the last meets the card's"
    );
  }
});

add_task(async function blocking_lists_are_lists_of_rows() {
  // Only Custom draws the filter lists.
  const { SvalBlocking } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalBlocking.sys.mjs"
  );
  await SvalBlocking.customize();
  const ui = await openSettings();
  await ui.view.show("privacy");
  const drawn = () =>
    ui.page.document.querySelectorAll(
      "#sval-blocking-lists sval-list.sval-blocking-list"
    );
  await TestUtils.waitForCondition(
    () => drawn().length,
    "Custom draws blocking's lists"
  );
  const lists = drawn();
  Assert.greater(lists.length, 0, "blocking's lists are sval-lists");
  const [list] = lists;
  const acc = await accessibleOf(list);
  Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_LIST);
  Assert.ok(acc.name, "named by its category's heading");
  const rows = [...list.children];
  Assert.ok(rows.every(row => row.localName === "sval-row"));
  for (const row of rows) {
    await fieldDrawn(row);
  }
  Assert.equal(
    (await accessibleOf(rows[0])).role,
    Ci.nsIAccessibleRole.ROLE_LISTITEM
  );
  Assert.equal(
    boxStyle(rows[0]).borderTopWidth,
    "0px",
    "no line over the first"
  );
  Assert.equal(boxStyle(rows[0]).paddingTop, "8px", "its padding");
  Assert.equal(boxStyle(rows[0]).paddingBottom, "8px", "the same below");
  if (rows[1]) {
    Assert.equal(boxStyle(rows[1]).borderTopWidth, "1px", "a line between");
  }
});
