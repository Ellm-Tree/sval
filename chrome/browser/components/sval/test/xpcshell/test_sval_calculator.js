/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What the Launcher's answer card answers (`SvalCalculator.evaluate`): the
 * grammar of a sum, the percent rules, each answer's other forms, data
 * sizes, conversions by Firefox's converters, date sums from a fixed today,
 * and text that is unfinished against text that is no sum at all.
 */

const { evaluate } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalCalculator.sys.mjs"
);

const LOCALE = "en-US";
// Monday, 8 December 2026.
const TODAY = new Date(2026, 11, 8);

function answer(text, options = {}) {
  const outcome = evaluate(text, { locale: LOCALE, today: TODAY, ...options });
  Assert.equal(outcome.status, "answer", `"${text}" is answered`);
  return outcome.answer;
}

function valueOf(text, options) {
  return answer(text, options).value;
}

/**
 * @param {{text: string, fractions: Array<[number, number]>}} shown An echo
 *   or a form.
 * @returns {string[]} the stretches of its text the hosts draw as fractions.
 */
function drawnIn({ text, value, fractions }) {
  return fractions.map(([at, n]) => (text ?? value).substr(at, n));
}

function formsOf(text) {
  return Object.fromEntries(
    answer(text).forms.map(form => [form.label.id ?? form.label, form])
  );
}

add_task(function test_operators() {
  const cases = [
    ["1 + 2", "3"],
    ["7 - 10", "-3"],
    ["6 * 7", "42"],
    ["6 × 7", "42"],
    ["6 x 7", "42"],
    ["6x7", "42"],
    ["84 / 2", "42"],
    ["84 ÷ 2", "42"],
    ["50 − 8", "42"],
    ["2 ^ 10", "1,024"],
    ["2 ** 10", "1,024"],
    ["12 * (3 + 4)^2", "588"],
    ["2 ^ 3 ^ 2", "512"],
    ["-3^2", "-9"],
    ["(-3)^2", "9"],
    ["2^-1", "0.5"],
    ["0.1 + 0.2", "0.3"],
    ["1,000 * 3", "3,000"],
    [".5 * 4", "2"],
  ];
  for (const [text, expected] of cases) {
    Assert.equal(valueOf(text), expected, text);
  }
});

add_task(function test_functions_and_constants() {
  const cases = [
    ["sqrt 16", "4"],
    ["sqrt(16) + 1", "5"],
    ["√16", "4"],
    ["cbrt 27", "3"],
    ["abs(-4)", "4"],
    ["sin 0", "0"],
    ["cos 0", "1"],
    ["tan 0", "0"],
    ["asin 1 * 2", "3.1415926536"],
    ["acos 1", "0"],
    ["atan 0", "0"],
    ["log 1000", "3"],
    ["ln e", "1"],
    ["exp 0", "1"],
    ["round 2.5", "3"],
    ["floor 2.7", "2"],
    ["ceil 2.1", "3"],
    ["5!", "120"],
    ["2pi", "6.2831853072"],
    ["2π", "6.2831853072"],
    ["tau / 2", "3.1415926536"],
    ["3(4 + 1)", "15"],
    ["(1 + 1)(2 + 2)", "8"],
  ];
  for (const [text, expected] of cases) {
    Assert.equal(valueOf(text), expected, text);
  }
});

add_task(function test_percentages() {
  Assert.equal(valueOf("15% of 80"), "12", "a share of a number");
  Assert.equal(valueOf("80 + 15%"), "92", "adds that share of the left");
  Assert.equal(valueOf("80 - 15%"), "68", "takes that share of the left");
  Assert.equal(valueOf("20% off 49.99"), "39.992", "a discount");
  Assert.equal(valueOf("50 * 10%"), "5", "a percent is a hundredth");
  Assert.equal(valueOf("15%"), "0.15", "a percent alone is a sum");
});

add_task(function test_ans() {
  Assert.equal(valueOf("ans * 2", { ans: 21 }), "42", "the last answer copied");
  Assert.equal(
    evaluate("ans * 2", { locale: LOCALE }).status,
    "none",
    "with no answer copied, ans is no sum"
  );
});

add_task(function test_locale_separators() {
  Assert.equal(
    evaluate("1.234,5 * 2", { locale: "de-DE" }).answer.value,
    "2.469",
    "a locale's group and decimal marks"
  );
});

add_task(function test_echo() {
  const { expr } = answer("12 * (3 + 4)^2 - 1 / 2");
  Assert.equal(expr.text, "12 × (3 + 4)² − 1 ÷ 2", "the signs as drawn");
  const signs = expr.highlights.map(([at, n]) => expr.text.substr(at, n));
  Assert.deepEqual(signs, ["×", "+", "−", "÷"], "each sign is in the accent");
  Assert.equal(answer("sqrt 2 * pi").expr.text, "√2 × π", "√ and π");
  Assert.equal(answer("-3 + 1").expr.text, "−3 + 1", "a sign before a number");
});

add_task(function test_written_fractions() {
  Assert.equal(valueOf("9 1/2"), "9.5", "a mixed number is one number");
  Assert.equal(valueOf("9 1/2 * 2"), "19", "a mixed number in a sum");
  Assert.equal(valueOf("-9 1/2 + 1"), "-8.5", "a sign takes the whole of it");
  Assert.equal(valueOf("9½ + 1"), "10.5", "a fraction character");
  Assert.equal(
    valueOf("9 ¾ + 1"),
    "10.75",
    "a fraction character after a space"
  );
  Assert.equal(valueOf("13⁄16 + 1"), "1.8125", "the fraction slash");
  Assert.equal(
    valueOf("2 13⁄16 + 1"),
    "3.8125",
    "a mixed number's fraction slash"
  );
  Assert.equal(valueOf("12*3(4+9*1/2)"), "306", "a division in a sum");

  for (const [text, shown, drawn] of [
    ["9  3/16 * 2", "9 3/16 × 2", ["3/16"]],
    ["9½ + 1", "9 1/2 + 1", ["1/2"]],
    ["2 13⁄16 + 1 3/8", "2 13/16 + 1 3/8", ["13/16", "3/8"]],
    ["96 / (3/16)", "96 ÷ (3 ÷ 16)", []],
    ["96 / 3/16", "96 ÷ 3 ÷ 16", []],
  ]) {
    const { expr } = answer(text);
    Assert.equal(expr.text, shown, `"${text}" shows as it is worked out`);
    Assert.deepEqual(drawnIn(expr), drawn, `"${text}" draws its fractions`);
  }
  Assert.deepEqual(
    drawnIn(evaluate("9 1/2 *", { locale: LOCALE }).expr),
    ["1/2"],
    "an unfinished sum draws its fractions"
  );
  Assert.equal(valueOf("96 / (3/16)"), "512", "a division by a fraction");
  for (const [text, shown] of [
    ["12*3(4+9*3/16)", "12 × 3(4 + 9 × 3 ÷ 16)"],
    ["1/2pi", "1 ÷ 2π"],
    ["6 / 4", "6 ÷ 4"],
  ]) {
    Assert.equal(answer(text).expr.text, shown, `"${text}" shows its division`);
  }

  Assert.equal(
    evaluate("9 1⁄", { locale: LOCALE }).status,
    "unfinished",
    "a fraction slash with nothing after it is unfinished"
  );
});

add_task(function test_forms_of_a_whole_number() {
  const forms = formsOf("6 * 7");
  Assert.deepEqual(Object.keys(forms), [
    "launcher-answer-form-hex",
    "launcher-answer-form-binary",
  ]);
  Assert.equal(forms["launcher-answer-form-hex"].value, "0x2A");
  Assert.equal(forms["launcher-answer-form-binary"].value, "10 1010");
  Assert.equal(forms["launcher-answer-form-binary"].copy, "101010");
  Assert.equal(answer("6 * 7").copy, "42", "Enter copies the number");
  Assert.equal(answer("6 * 7").number, 42, "and keeps it for ans");
});

add_task(function test_forms_of_a_decimal() {
  const forms = formsOf("7 / 8");
  Assert.deepEqual(Object.keys(forms), [
    "launcher-answer-form-fraction",
    "launcher-answer-form-rounded",
    "launcher-answer-form-scientific",
  ]);
  Assert.equal(forms["launcher-answer-form-fraction"].value, "7/8");
  Assert.equal(forms["launcher-answer-form-rounded"].value, "0.88");
  Assert.equal(forms["launcher-answer-form-scientific"].value, "8.75 × 10⁻¹");
  Assert.equal(
    formsOf("7 / 4")["launcher-answer-form-fraction"].value,
    "1 3/4"
  );
  for (const [text, drawn] of [
    ["7 / 8", "7/8"],
    ["7 / 4", "3/4"],
    ["-7 / 4", "3/4"],
    ["-7 / 8", "7/8"],
  ]) {
    Assert.deepEqual(
      drawnIn(formsOf(text)["launcher-answer-form-fraction"]),
      [drawn],
      `the Fraction of "${text}" draws its fraction`
    );
  }
  Assert.ok(
    !("launcher-answer-form-fraction" in formsOf("1 / 67")),
    "no fraction when no denominator up to 64 is exact"
  );
  Assert.equal(
    valueOf("10 ^ 20"),
    "1 × 10²⁰",
    "a large answer in powers of ten"
  );
});

add_task(function test_data_sizes() {
  const card = answer("1.5 gb in mb");
  Assert.equal(card.kind, "convert");
  Assert.equal(card.value, "1,500");
  Assert.equal(card.unit, "MB");
  Assert.deepEqual(card.meta, { id: "launcher-answer-kind-data" });
  Assert.deepEqual(
    card.forms.map(f => f.value),
    ["1,500,000 KB", "1.3969838619 GiB"],
    "the other units, but those typed"
  );
  Assert.equal(answer("2048 kib to mib").value, "2", "binary units");
});

add_task(function test_firefox_conversions() {
  const card = answer("5 km in mi");
  Assert.equal(card.kind, "convert");
  Assert.deepEqual(card.meta, { id: "launcher-answer-kind-length" });
  Assert.equal(card.expr.text, "5 km → mi");
  Assert.ok(card.copy.endsWith(" mi"), "Enter copies the converter's answer");
  Assert.ok(card.forms.length, "the same length in other units");
  Assert.ok(
    card.forms.every(f => !f.value.endsWith(" km") && !f.value.endsWith(" mi")),
    "but in those typed"
  );
  for (const text of ["5 km in miles", "10 pounds in kg", "3 meters in ft"]) {
    Assert.equal(answer(text).kind, "convert", `"${text}" is converted`);
  }
  Assert.equal(
    answer("5 km in miles").value,
    answer("5 km in mi").value,
    "a unit in the plural is the unit"
  );
  const heat = answer("100 c to f");
  Assert.equal(heat.value, "212");
  Assert.deepEqual(heat.meta, { id: "launcher-answer-kind-temperature" });
  const { UnitConverterTemperature } = ChromeUtils.importESModule(
    "moz-src:///browser/components/urlbar/unitconverters/UnitConverterTemperature.sys.mjs"
  );
  Assert.deepEqual(
    heat.forms.map(f => f.value),
    [new UnitConverterTemperature().convert("100 c to k")],
    "a temperature's other unit, as the converter answers it"
  );
});

add_task(function test_dates() {
  const later = answer("today + 90 days");
  Assert.equal(later.kind, "date");
  Assert.equal(later.value, "March 8, 2027");
  Assert.equal(later.meta, "Monday");
  Assert.equal(later.expr.text, "today + 90 days");
  const forms = Object.fromEntries(later.forms.map(f => [f.label.id, f]));
  Assert.equal(forms["launcher-answer-form-iso"].value, "2027-03-08");
  Assert.equal(forms["launcher-answer-form-weeks"].value, "12.9");

  Assert.equal(valueOf("today - 2 weeks"), "November 24, 2026");
  Assert.equal(valueOf("today + 3 months"), "March 8, 2027");
  Assert.equal(
    evaluate("today + 2 months", {
      locale: LOCALE,
      today: new Date(2026, 11, 31),
    }).answer.value,
    "February 28, 2027",
    "a month later keeps to the month's last day"
  );

  const until = answer("days until mar 1");
  Assert.equal(until.value, "83", "rolls to next year once the date is past");
  Assert.deepEqual(until.unit, {
    id: "launcher-answer-days",
    args: { count: 83 },
  });
  const untilForms = Object.fromEntries(until.forms.map(f => [f.label.id, f]));
  Assert.deepEqual(untilForms["launcher-answer-form-weeks"].value, {
    id: "launcher-answer-weeks-days",
    args: { weeks: 11, days: 6 },
  });
  Assert.equal(untilForms["launcher-answer-form-workdays"].value, "59");
  Assert.equal(valueOf("days until dec 25"), "17", "this year's when to come");
});

add_task(function test_unfinished_and_none() {
  for (const text of [
    "12 * (3 +",
    "12 *",
    "2 ^",
    "15% of",
    "3x",
    "2 + sq",
    "4.",
    "today +",
    "today + 9",
    "days until ma",
    "5 km in",
  ]) {
    Assert.equal(
      evaluate(text, { locale: LOCALE, today: TODAY }).status,
      "unfinished",
      `"${text}" is unfinished`
    );
  }
  Assert.equal(
    evaluate("12 * (3 +", { locale: LOCALE }).expr.text,
    "12 × (3 +",
    "an unfinished sum is echoed as far as it goes"
  );
  for (const text of [
    "",
    "255",
    "-5",
    "pi",
    "1,234",
    "hello",
    "hello world + 2",
    "1 2",
    "192.168.1.1",
    "1 / 0",
    "sqrt(-1)",
    "3 of 80",
    "2 apples a",
  ]) {
    Assert.equal(
      evaluate(text, { locale: LOCALE, today: TODAY }).status,
      "none",
      `"${text}" is no sum`
    );
  }
});
