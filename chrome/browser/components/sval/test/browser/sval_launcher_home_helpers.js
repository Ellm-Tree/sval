/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* The file that loads this one imports `SvalLauncherTestUtils`. */
/* global SvalLauncherTestUtils */

/**
 * What the Launcher's tests on Home's field share: a home tab in the tree,
 * and the page's list and the address bar's view read alike, so a test
 * compares the two row for row.
 */

/* exported homeTab, treeTab, homeList, urlbarItems, closeUrlbarWithItems,
   typeInHomeField, untilHomeLists */

/**
 * A home page tab in this window, filed in the tree, closed when the task
 * ends if it is still open, and its node removed if the tab moved away.
 *
 * @returns {Promise<{tab: object, id: string}>}
 */
async function homeTab() {
  const tab = await openPage("about:home");
  await SpecialPowers.spawn(tab.linkedBrowser, [], () =>
    ContentTaskUtils.waitForCondition(
      () => !!content.document.querySelector(".search input").placeholder,
      "the page is answered"
    )
  );
  await within(
    SvalPanel.observer.settled(),
    10_000,
    "SvalPanel.observer settling"
  );
  const id = SvalPanel.observer.nodeIdFor(tab);
  Assert.ok(id, "the home tab is in the tree");
  atTaskEnd(async () => {
    if (gBrowser.tabs.includes(tab)) {
      BrowserTestUtils.removeTab(tab);
      await within(
        SvalPanel.observer.settled(),
        10_000,
        "SvalPanel.observer settling"
      );
      return;
    }
    const nodes = (await SvalPanel.engine.tree()).nodes ?? {};
    if (nodes[id]) {
      await SvalPanel.engine.mutate({ kind: "remove", id, now: Date.now() });
    }
  });
  return { tab, id };
}

/**
 * A tab of the workspace `parent` that no window shows, removed when the
 * task ends.
 *
 * @param {string} parent
 * @param {string} name
 * @param {string} url
 * @returns {Promise<string>} its node.
 */
async function treeTab(parent, name, url) {
  const id = await SvalPanel.engine.mutate({
    kind: "addTab",
    parent,
    name,
    url,
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(async () => {
    await SvalPanel.engine.mutate({ kind: "remove", id, now: Date.now() });
    await SvalPanel.refresh();
  });
  await SvalPanel.refresh();
  return id;
}

/**
 * The page's list as the user sees it: headings as `## heading`, then each
 * row's kind, title, address, the node or command it stands for (a tip's
 * button, or the action of a row a provider draws), and the workspace chip
 * of an open tab elsewhere; the selected row marked `>`.
 *
 * @param {object} browser
 * @returns {Promise<object>} `{ hidden, value, placeholder, chip, items,
 *   selection }`, `selection` the field's selected range.
 */
function homeList(browser) {
  return SpecialPowers.spawn(browser, [], () => {
    const doc = content.document;
    const input = doc.querySelector(".search input");
    const list = doc.querySelector(".suggestions");
    return {
      hidden: list.hidden,
      value: input.value,
      placeholder: input.placeholder,
      selection: [input.selectionStart, input.selectionEnd],
      // A command's chip, or the search mode the engine button shows.
      chip:
        doc.querySelector(".search .chip-label")?.textContent ??
        (doc.querySelector(".search.in-mode .engine-title")?.textContent ||
          null),
      // A section's heading leads its group of rows. A closed list keeps its
      // rows drawn while its card shrinks away, and lists nothing.
      items: [
        ...(list.hidden ? [] : list.querySelectorAll(".group, .result")),
      ].map(li =>
        li.classList.contains("group")
          ? `## ${li.textContent}`
          : [
              li.getAttribute("aria-selected") == "true" ? ">" : " ",
              li.dataset.kind,
              li.querySelector(".title, .sval-answer-value").textContent,
              li.querySelector(".url")?.textContent ?? "",
              li.dataset.nodeId ??
                li.dataset.commandId ??
                li.querySelector(".tip-button")?.textContent ??
                (li.dataset.kind == "dynamic" ||
                li.dataset.kind == "recent-calculation"
                  ? li.querySelector(".action")?.textContent
                  : "") ??
                "",
              li.querySelector(".sval-chip")?.textContent ?? "",
            ].join(" | ")
      ),
    };
  });
}

/**
 * The open address bar view's rows, as {@link homeList} lists the page's.
 *
 * @returns {Promise<string[]>}
 */
async function urlbarItems() {
  const items = [];
  for (const row of await SvalLauncherTestUtils.rows(window)) {
    if (row.heading) {
      items.push(`## ${row.heading}`);
    }
    let kind = { search: "search", tab: "tab", tip: "tip" }[row.kind] ?? "url";
    if (row.kind == "dynamic") {
      kind = row.provider == "SvalLauncherCommands" ? "command" : "dynamic";
    }
    if (row.provider == "SvalCalculator") {
      kind = row.answer ? "answer" : "recent-calculation";
    }
    if (row.offersSearchMode) {
      kind = "searchmode";
    }
    const drawn =
      kind == "dynamic" || kind == "recent-calculation" ? row.partTexts : null;
    let title = drawn?.title ?? row.shownTitle;
    if (kind == "recent-calculation") {
      title = row.shownTitle;
    }
    if (row.answer) {
      title = `${row.answer.value}${row.answer.unit}`;
    }
    items.push(
      [
        row.holdsSelection ? ">" : " ",
        kind,
        title,
        row.takesEnter || kind == "searchmode" || kind == "tip"
          ? ""
          : (row.shownUrl ?? ""),
        row.nodeId ??
          row.commandId ??
          (kind == "tip" ? row.tipButtonText : drawn?.action) ??
          "",
        row.chip?.text ?? "",
      ].join(" | ")
    );
  }
  return items;
}

/**
 * The open address bar view's rows, as {@link homeList} lists the page's;
 * then closes the view.
 *
 * @returns {Promise<string[]>}
 */
async function closeUrlbarWithItems() {
  const items = await urlbarItems();
  await within(
    SvalLauncherTestUtils.close(window),
    10_000,
    "the address bar's results closing"
  );
  gURLBar.handleRevert();
  return items;
}

/**
 * Types `text` into the page's field, as a person does.
 *
 * @param {object} browser
 * @param {string} text
 */
async function typeInHomeField(browser, text) {
  browser.focus();
  await SpecialPowers.spawn(browser, [text], value => {
    const input = content.document.querySelector(".search input");
    input.focus();
    input.setUserInput(value);
  });
}

/**
 * Waits until the page lists `items`.
 *
 * @param {object} browser
 * @param {string[]} items
 * @returns {Promise<object>} {@link homeList}'s answer.
 */
async function untilHomeLists(browser, items) {
  let home;
  await TestUtils.waitForCondition(async () => {
    home = await homeList(browser);
    return JSON.stringify(home.items) === JSON.stringify(items);
  }, "the field lists every row the address bar does");
  return home;
}
