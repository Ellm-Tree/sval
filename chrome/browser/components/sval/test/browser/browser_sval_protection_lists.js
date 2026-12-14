/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The Privacy and Security panel's lists: a count row opens the sites it
 * counts on the page's site under the companies that own them, each
 * company's heading opening its sites, each site's full addresses in its
 * tooltip and copied whole from its round button. Esc goes back to the
 * panel. The panel's notes say when the connection is checked by this
 * computer and when Gecko blocked insecure parts of a secure page.
 */

/* import-globals-from sval_blocking_helpers.js */
Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_blocking_helpers.js",
  this
);

const { stateOf } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs"
);

const PROT_PAGE = "https://example.com/";
const MIXED_PAGE =
  "https://example.com/browser/browser/components/sval/test/browser/sval_mixed_active.html";

function buttonIn(win = window) {
  return win.document.getElementById("sval-protection-button");
}

function panelIn(win = window) {
  return win.document.getElementById("sval-protection-panel");
}

function viewIn() {
  return panelIn().querySelector(".sval-prot-body").dataset.view ?? "main";
}

async function openPanel() {
  const shown = BrowserTestUtils.waitForEvent(panelIn(), "popupshown");
  buttonIn().click();
  await within(shown, 5_000, "the panel's popupshown");
  // The pointer reaches a row once the panel has uncovered it.
  await TestUtils.waitForCondition(
    () =>
      !panelIn().hasAttribute("sval-stem-pending") &&
      !panelIn().hasAttribute("sval-stem-growing"),
    "the panel at its full size"
  );
  return panelIn();
}

async function closePanel() {
  if (panelIn().state === "closed") {
    return;
  }
  const hidden = BrowserTestUtils.waitForEvent(panelIn(), "popuphidden");
  panelIn().hidePopup();
  await within(hidden, 5_000, "the panel's popuphidden");
}

/**
 * Moves the pointer onto `el` and resolves with the tooltip the window
 * shows for it.
 *
 * @param {Element} el
 * @returns {Promise<Element>}
 */
async function tooltipFor(el) {
  const shown = new Promise(resolve => {
    const listener = event => {
      const tip = event.originalTarget;
      if (tip.localName === "tooltip" && el.contains(tip.triggerNode)) {
        window.removeEventListener("popupshown", listener, true);
        resolve(tip);
      }
    };
    window.addEventListener("popupshown", listener, true);
  });
  EventUtils.synthesizeMouseAtCenter(el, { type: "mousemove" });
  EventUtils.synthesizeMouse(el, 4, 4, { type: "mousemove" });
  const tip = await within(shown, 5_000, "the row's tooltip");
  atTaskEnd(() => tip.hidePopup());
  return tip;
}

add_task(async function a_count_row_lists_its_sites_under_their_owners() {
  await useTestLists({ block: ["||example.org^"] });
  const urls = [
    "https://example.org/browser/one.js",
    "https://www.example.org/browser/two.js",
  ];
  await BrowserTestUtils.withNewTab(PROT_PAGE, async browser => {
    await fetchAll(browser, urls);
    await within(
      TestUtils.waitForCondition(
        () => stateOf(window).log.blocked === 2,
        "both trackers counted"
      ),
      10_000,
      "both trackers counted"
    );
    const panel = await openPanel();
    atTaskEnd(closePanel);
    const row = panel.querySelector("#sval-prot-row-trackers");
    Assert.equal(row.localName, "button", "a row with a count opens a list");
    Assert.equal(
      panel.querySelector("#sval-prot-row-ads").localName,
      "div",
      "a row of none opens nothing"
    );
    row.click();
    Assert.equal(viewIn(), "list", "the list shows");
    Assert.equal(
      document.activeElement,
      panel.querySelector("#sval-prot-back"),
      "the focus is on the way back"
    );
    await within(
      TestUtils.waitForCondition(
        () => panel.querySelector(".sval-prot-owner"),
        "the sites under their owners"
      ),
      10_000,
      "the sites under their owners"
    );
    const owners = [...panel.querySelectorAll(".sval-prot-owner")];
    Assert.deepEqual(
      owners.map(owner => owner.dataset.owner),
      [""],
      "a site no company is known to own stands under Other"
    );
    Assert.equal(
      panel.querySelector(".sval-prot-subhead-domain").dataset.site,
      "example.com",
      "the list is named for the page's site"
    );
    const heading = owners[0].querySelector(".sval-prot-owner-toggle");
    Assert.equal(
      heading.querySelector(".sval-prot-owner-count").textContent,
      "2",
      "with the heading's count"
    );
    const sitesBody = owners[0].querySelector(".sval-prot-owner-sites");
    Assert.equal(heading.localName, "button", "the heading is a button");
    Assert.equal(
      heading.getAttribute("aria-expanded"),
      "false",
      "closed as the list opens"
    );
    Assert.ok(sitesBody.inert, "its sites take no focus while closed");
    heading.focus();
    await keyOn(heading, "KEY_Enter", "the company's heading");
    Assert.equal(
      heading.getAttribute("aria-expanded"),
      "true",
      "Enter opens it"
    );
    await keyOn(heading, " ", "the company's heading");
    Assert.equal(
      heading.getAttribute("aria-expanded"),
      "false",
      "Space closes it"
    );
    heading.click();
    Assert.equal(
      heading.getAttribute("aria-expanded"),
      "true",
      "a click opens it"
    );
    Assert.ok(!sitesBody.inert, "its sites take focus");
    await within(
      Promise.all(
        sitesBody.getAnimations().map(animation => animation.finished)
      ),
      5_000,
      "the sites opening"
    );
    const sites = owners[0].querySelectorAll(".sval-prot-site-row");
    Assert.equal(sites.length, 1, "the two origins are one site");
    const site = sites[0];
    Assert.equal(site.dataset.site, "example.org", "named by its domain");
    Assert.equal(
      site.querySelector(".sval-prot-count").textContent,
      "2",
      "counted by its blocked requests"
    );
    Assert.ok(
      !panel.querySelector("button.sval-prot-site-row, .sval-prot-details"),
      "a site opens nothing further"
    );
    const heads = heading.getBoundingClientRect();
    Assert.greater(
      site.querySelector(".sval-prot-site-name").getBoundingClientRect().left,
      heading.querySelector(".sval-prot-owner-name").getBoundingClientRect()
        .left,
      "indented under its owner's name"
    );
    Assert.greater(site.getBoundingClientRect().top, heads.top, "below it");

    const tip = await tooltipFor(site.querySelector(".sval-prot-site-name"));
    const shown = tip.getAttribute("label");
    Assert.deepEqual(
      shown.split("\n").sort(),
      urls,
      "hovering the site shows each full address, one a line"
    );

    const copy = site.querySelector(".sval-prot-copy");
    await within(copy.updateComplete, 5_000, "the copy button drawn");
    const inner = copy.buttonEl.getBoundingClientRect();
    sameLength(inner.width, inner.height, "the copy button is as wide as tall");
    Assert.greaterOrEqual(
      parseFloat(getComputedStyle(copy.buttonEl).borderTopLeftRadius),
      inner.height / 2,
      "and round"
    );
    await within(
      SimpleTest.promiseClipboardChange(shown, () => copy.click()),
      5_000,
      "the copy reaching the clipboard"
    );

    copy.focus();
    await keyOn(copy, "KEY_Escape", "the copy button");
    Assert.equal(viewIn(), "main", "Esc goes back to the panel");
    Assert.equal(
      document.activeElement,
      panel.querySelector("#sval-prot-row-trackers"),
      "onto the row"
    );
  });
});

add_task(async function a_computers_own_root_is_a_calm_note() {
  await BrowserTestUtils.withNewTab(PROT_PAGE, async browser => {
    const secInfo = browser.securityUI.secInfo;
    const custom = !secInfo.isBuiltCertChainRootBuiltInRoot;
    const panel = await openPanel();
    atTaskEnd(closePanel);
    Assert.equal(
      panel.querySelector("#sval-prot-conn").dataset.note,
      custom ? "custom-root" : "",
      "the connection line names a root this computer installed"
    );
    Assert.equal(
      !!panel.querySelector('.sval-prot-conn-note[data-note="custom-root"]'),
      custom,
      "with its note"
    );
    Assert.equal(buttonIn().dataset.tone, "", "and no warning colour");
    Assert.ok(!panel.querySelector(".sval-prot-card"), "nor a warning card");
  });
});

add_task(async function blocked_insecure_parts_are_a_note() {
  await BrowserTestUtils.withNewTab(MIXED_PAGE, async browser => {
    await within(
      TestUtils.waitForCondition(
        () =>
          browser.securityUI.state &
          Ci.nsIWebProgressListener.STATE_BLOCKED_MIXED_ACTIVE_CONTENT,
        "the insecure script blocked"
      ),
      10_000,
      "the insecure script blocked"
    );
    const panel = await openPanel();
    atTaskEnd(closePanel);
    Assert.equal(
      stateOf(window).connection.kind,
      "secure",
      "the page reads secure"
    );
    Assert.ok(
      panel.querySelector('.sval-prot-conn-note[data-note="blocked-parts"]'),
      "with a note that Sval blocked its insecure parts"
    );
    Assert.equal(buttonIn().dataset.tone, "", "and the shield's own colour");
  });
});
