/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The answer card's rows (`SvalCalculatorProvider`): a field keeps its last
 * answer while what it holds is unfinished, and "=" lists the calculations
 * kept in form history, newest first.
 */

const { SvalCalculatorProvider, CALCULATOR_FIELD } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCalculatorProvider.sys.mjs"
);
const { UrlbarQueryContext } = ChromeUtils.importESModule(
  "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs"
);
const { FormHistory } = ChromeUtils.importESModule(
  "resource://gre/modules/FormHistory.sys.mjs"
);

const { waitForCondition } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

do_get_profile();

/**
 * @param {object} provider
 * @param {object} controller
 * @param {string} searchString
 * @returns {Promise<object[]>} the rows the provider gives.
 */
async function rowsFor(provider, controller, searchString) {
  const context = new UrlbarQueryContext({
    searchString,
    sapName: "urlbar",
    isPrivate: false,
    maxResults: 10,
    allowAutofill: false,
  });
  const rows = [];
  if (await provider.isActive(context, controller)) {
    await provider.startQuery(context, (_, result) => rows.push(result));
  }
  return rows;
}

add_task(async function test_unfinished_keeps_the_fields_last_answer() {
  const provider = new SvalCalculatorProvider();
  const field = {};
  const other = {};
  let [card] = await rowsFor(provider, field, "12 * 3");
  Assert.equal(card.payload.value, "36");
  Assert.ok(!card.payload.unfinished);
  [card] = await rowsFor(provider, field, "12 * (3 +");
  Assert.equal(card.payload.value, "36", "the last answer stays");
  Assert.ok(card.payload.unfinished, "marked unfinished");
  Assert.equal(card.payload.source, "12 * 3", "and copies as what gave it");
  Assert.deepEqual(
    await rowsFor(provider, other, "12 * (3 +"),
    [],
    "another field has no last answer"
  );
  Assert.deepEqual(
    await rowsFor(provider, field, "hello"),
    [],
    "no card for what is no sum"
  );
  Assert.deepEqual(
    await rowsFor(provider, field, "12 * (3 +"),
    [],
    "and the last answer goes with it"
  );
});

add_task(async function test_equals_lists_recent_calculations() {
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
  const now = Date.now() * 1000;
  await FormHistory.update([
    {
      op: "add",
      fieldname: CALCULATOR_FIELD,
      value: "2 + 2",
      lastUsed: now - 60e6,
    },
    { op: "add", fieldname: CALCULATOR_FIELD, value: "3 * 3", lastUsed: now },
    // What a page's form of the same field name could save.
    {
      op: "add",
      fieldname: CALCULATOR_FIELD,
      value: "Visit example.com",
      lastUsed: now + 1,
    },
  ]);
  const rows = await rowsFor(new SvalCalculatorProvider(), {}, "=");
  Assert.deepEqual(
    rows.map(r => [r.payload.expression, r.payload.title, r.payload.answer]),
    [
      ["3 * 3", "3 × 3", "= 9"],
      ["2 + 2", "2 + 2", "= 4"],
    ],
    "newest first, each with its answer"
  );
  Assert.deepEqual(
    rows.map(r => r.rowLabel),
    [
      { id: "launcher-section-recent-calculations" },
      { id: "launcher-section-recent-calculations" },
    ]
  );
  await FormHistory.update({ op: "remove", fieldname: CALCULATOR_FIELD });
});

/**
 * Clearing browsing history clears the recent calculations made since the
 * time it clears from, and all of them when it clears everything.
 */
add_task(async function test_clearing_history_clears_them() {
  SvalCalculatorProvider.register();
  const kept = () => FormHistory.count({ fieldname: CALCULATOR_FIELD });
  const now = Date.now() * 1000;
  await FormHistory.update([
    {
      op: "add",
      fieldname: CALCULATOR_FIELD,
      value: "2 + 2",
      firstUsed: now - 7200e6,
      lastUsed: now - 7200e6,
    },
    {
      op: "add",
      fieldname: CALCULATOR_FIELD,
      value: "3 * 3",
      firstUsed: now,
      lastUsed: now,
    },
  ]);

  await new Promise(resolve =>
    Services.clearData.deleteDataInTimeRange(
      now - 3600e6,
      now + 3600e6,
      true,
      Ci.nsIClearDataService.CLEAR_HISTORY,
      resolve
    )
  );
  await waitForCondition(
    async () => (await kept()) == 1,
    "the last hour's calculation goes"
  );
  Assert.equal(
    (await FormHistory.search(["value"], { fieldname: CALCULATOR_FIELD }))[0]
      .value,
    "2 + 2",
    "an older one stays"
  );

  await new Promise(resolve =>
    Services.clearData.deleteData(Ci.nsIClearDataService.CLEAR_HISTORY, resolve)
  );
  await waitForCondition(
    async () => (await kept()) == 0,
    "clearing all history clears them all"
  );
});
