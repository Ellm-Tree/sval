/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Launcher's answers to what is typed: a sum, a conversion or a date
 * sum (`SvalCalculatorProvider` draws them as the list's first row).
 *
 * {@link evaluate} reads the text and gives one of three outcomes: an
 * answer; "unfinished", for text that stops parsing only because it ends
 * mid-expression, such as `12 * (3 +`, so the host can keep the last answer
 * dimmed; or "none", for text that is not one of these at all. A number on
 * its own is none.
 *
 * Units, temperatures and time zones are the converters' in
 * `browser/components/urlbar/unitconverters/`, whose answers are used as
 * they are. A conversion's other forms are the same converter's answers to
 * the same quantity in each unit of a fixed list for its kind. Data sizes
 * and date sums are this module's. The grammar's words ("of", "today",
 * "days until") are English, as the converters' are.
 *
 * What a user reads is given as Fluent messages (`{id, args}`) of
 * `sval/launcher.ftl` or as text; the provider words them.
 */

import { UnitConverterSimple } from "moz-src:///browser/components/urlbar/unitconverters/UnitConverterSimple.sys.mjs";
import { UnitConverterTemperature } from "moz-src:///browser/components/urlbar/unitconverters/UnitConverterTemperature.sys.mjs";
import { UnitConverterTimezone } from "moz-src:///browser/components/urlbar/unitconverters/UnitConverterTimezone.sys.mjs";
import { UrlbarUtils } from "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs";

const simple = new UnitConverterSimple();
const temperature = new UnitConverterTemperature();
const timezone = new UnitConverterTimezone();

const FUNCTIONS = Object.freeze({
  sqrt: Math.sqrt,
  cbrt: Math.cbrt,
  abs: Math.abs,
  sin: Math.sin,
  cos: Math.cos,
  tan: Math.tan,
  asin: Math.asin,
  acos: Math.acos,
  atan: Math.atan,
  log: Math.log10,
  ln: Math.log,
  exp: Math.exp,
  round: Math.round,
  floor: Math.floor,
  ceil: Math.ceil,
});

const CONSTANTS = Object.freeze({
  pi: Math.PI,
  π: Math.PI,
  e: Math.E,
  tau: 2 * Math.PI,
});

/** Every word the grammar knows, for telling a word still being typed. */
const WORDS = [
  ...Object.keys(FUNCTIONS),
  ...Object.keys(CONSTANTS),
  "ans",
  "of",
  "off",
];

/** How the echo writes a word. */
const WORD_GLYPHS = Object.freeze({ pi: "π", tau: "τ", sqrt: "√" });

const SYMBOLS = Object.freeze({
  "+": "+",
  "-": "-",
  "−": "-",
  "*": "*",
  "×": "*",
  "/": "/",
  "÷": "/",
  "^": "^",
  "**": "^",
  "%": "%",
  "!": "!",
  "(": "(",
  ")": ")",
  "√": "√",
});

const SUPERSCRIPT = Object.freeze({
  0: "⁰",
  1: "¹",
  2: "²",
  3: "³",
  4: "⁴",
  5: "⁵",
  6: "⁶",
  7: "⁷",
  8: "⁸",
  9: "⁹",
  "-": "⁻",
});

/** Unicode's fraction characters, each a number of its own. */
const VULGAR = Object.freeze({
  "½": [1, 2],
  "⅓": [1, 3],
  "⅔": [2, 3],
  "¼": [1, 4],
  "¾": [3, 4],
  "⅕": [1, 5],
  "⅖": [2, 5],
  "⅗": [3, 5],
  "⅘": [4, 5],
  "⅙": [1, 6],
  "⅚": [5, 6],
  "⅐": [1, 7],
  "⅛": [1, 8],
  "⅜": [3, 8],
  "⅝": [5, 8],
  "⅞": [7, 8],
  "⅑": [1, 9],
  "⅒": [1, 10],
});

/** A value this large or this small, other than 0, shows in powers of ten. */
const SCI_ABOVE = 1e15;
const SCI_BELOW = 1e-6;

/** Twelve significant digits hide binary rounding, as in `0.1 + 0.2`. */
const PRECISION = 12;

/** The largest denominator a decimal's Fraction form is tried with. */
const MAX_DENOMINATOR = 64;

/**
 * Each kind of unit `UnitConverterSimple` converts, with the units its
 * other forms are tried in.
 */
const UNIT_KINDS = Object.freeze([
  { kind: "length", targets: ["km", "m", "cm", "mi", "ft", "in"] },
  { kind: "mass", targets: ["kg", "g", "lb", "oz"] },
  { kind: "speed", targets: ["km/h", "mph", "m/s", "knot"] },
  { kind: "angle", targets: ["degree", "radian", "gradian"] },
  { kind: "force", targets: ["newton", "kgf", "lbf"] },
]);
const TEMPERATURES = Object.freeze(["c", "f", "k"]);
const TIMEZONES = Object.freeze(["utc", "here"]);

/** At most this many other forms of a conversion. */
const MAX_UNIT_FORMS = 4;

/** Data sizes in bytes, by the unit as typed, case folded. */
const DATA_UNITS = Object.freeze({
  b: ["B", 1],
  byte: ["B", 1],
  bytes: ["B", 1],
  kb: ["KB", 1e3],
  mb: ["MB", 1e6],
  gb: ["GB", 1e9],
  tb: ["TB", 1e12],
  kib: ["KiB", 2 ** 10],
  mib: ["MiB", 2 ** 20],
  gib: ["GiB", 2 ** 30],
});
/** The units a data size's other forms are in. */
const DATA_FORMS = Object.freeze(["KB", "MB", "GB", "GiB"]);

/** The separators a conversion is typed with, as the converters read them. */
const CONVERSION =
  /^(-?\d+(?:\.\d+)?)\s*(.+?)(?:\s+(?:in|to)\s+|\s*=\s*)(.+)$/i;

const MONTHS = [
  "jan",
  "feb",
  "mar",
  "apr",
  "may",
  "jun",
  "jul",
  "aug",
  "sep",
  "oct",
  "nov",
  "dec",
];

const DAY_MS = 864e5;

/** Thrown where the text ends before the expression does. */
class Unfinished extends Error {}
/** Thrown where the text is no expression the grammar knows. */
class Invalid extends Error {}

/**
 * @returns {string} the locale Firefox's converters format their answers in
 *   (`UrlbarUtils.formatUnitConversionResult`).
 */
function appLocale() {
  return Services.locale.appLocaleAsBCP47;
}

/**
 * @param {Date} date
 * @returns {Date} midnight at the start of `date`'s day.
 */
function startOfDay(date) {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate());
}

/**
 * @param {string} text
 * @returns {string} `text` safe in a regular expression.
 */
function escaped(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/**
 * The locale's number separators.
 *
 * @param {string} locale
 * @returns {{group: string, decimal: string}}
 */
function separatorsOf(locale) {
  const parts = new Intl.NumberFormat(locale).formatToParts(12345.6);
  return {
    group: parts.find(p => p.type == "group")?.value ?? ",",
    decimal: parts.find(p => p.type == "decimal")?.value ?? ".",
  };
}

// ------------------------------------------------------------ numbers

/**
 * @param {number} value
 * @returns {number} `value` at twelve significant digits, and 0 for a value
 *   that rounding left next to it.
 */
function clean(value) {
  if (Math.abs(value) < 1e-12) {
    return 0;
  }
  return parseFloat(value.toPrecision(PRECISION));
}

/**
 * @param {number} value Clean.
 * @returns {boolean} whether `value` shows in powers of ten.
 */
function isScientific(value) {
  const size = Math.abs(value);
  return value !== 0 && (size >= SCI_ABOVE || size < SCI_BELOW);
}

/**
 * @param {string} digits As `"-12"`.
 * @returns {string} the digits raised, as `"⁻¹²"`.
 */
function raised(digits) {
  return [...digits].map(c => SUPERSCRIPT[c]).join("");
}

/**
 * @param {number} value Clean.
 * @param {string} locale
 * @returns {string} `value` as "1.2346 × 10¹⁵".
 */
function scientific(value, locale) {
  const [mantissa, exponent] = value.toExponential(4).split("e");
  const number = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 4,
  }).format(parseFloat(mantissa));
  return `${number} × 10${raised(String(parseInt(exponent, 10)))}`;
}

/**
 * @param {number} value
 * @param {string} locale
 * @returns {string} `value` as the card shows it: grouped, with up to ten
 *   decimals, or in powers of ten past either end.
 */
function shown(value, locale) {
  const v = clean(value);
  if (isScientific(v)) {
    return scientific(v, locale);
  }
  return new Intl.NumberFormat(locale, { maximumFractionDigits: 10 }).format(v);
}

/**
 * @param {number} value
 * @param {string} locale
 * @returns {string} `value` as Enter copies it: ungrouped, with the locale's
 *   decimal mark, or in e-notation past either end.
 */
function plain(value, locale) {
  const v = clean(value);
  if (isScientific(v)) {
    return v.toExponential().replace("e+", "e");
  }
  return new Intl.NumberFormat(locale, {
    maximumFractionDigits: 10,
    useGrouping: false,
  }).format(v);
}

/**
 * @param {number} value
 * @returns {?string} `value` as a fraction whose denominator is at most
 *   {@link MAX_DENOMINATOR}, as "7/8" or "1 3/4"; null when none is exact.
 */
function fraction(value) {
  const sign = value < 0 ? "-" : "";
  const size = Math.abs(value);
  for (let d = 2; d <= MAX_DENOMINATOR; d++) {
    const n = Math.round(size * d);
    if (Math.abs(n / d - size) < 1e-9) {
      const whole = Math.floor(n / d);
      const rest = n % d;
      return whole ? `${sign}${whole} ${rest}/${d}` : `${sign}${n}/${d}`;
    }
  }
  return null;
}

/**
 * A sum's other forms: a whole number's Hex and Binary, and a decimal's
 * Fraction, Rounded and Sci.
 *
 * @param {number} value
 * @param {string} locale
 * @returns {object[]} `[{label, value, copy}]`.
 */
function numberForms(value, locale) {
  const v = clean(value);
  if (Number.isSafeInteger(v)) {
    const sign = v < 0 ? "-" : "";
    const hex = `0x${Math.abs(v).toString(16).toUpperCase()}`;
    const bits = Math.abs(v).toString(2);
    return [
      {
        label: { id: "launcher-answer-form-hex" },
        value: `${v < 0 ? "−" : ""}${hex}`,
        copy: `${sign}${hex}`,
      },
      {
        label: { id: "launcher-answer-form-binary" },
        value: `${v < 0 ? "−" : ""}${bits.replace(/\B(?=(\d{4})+$)/g, " ")}`,
        copy: `${sign}${bits}`,
      },
    ];
  }
  const forms = [];
  const exact = fraction(v);
  if (exact) {
    const words = exact.replace("-", "−");
    const drawn = words.split(/[\s−]/).at(-1);
    forms.push({
      label: { id: "launcher-answer-form-fraction" },
      value: words,
      fractions: [[words.length - drawn.length, drawn.length]],
      copy: exact,
    });
  }
  const rounded = new Intl.NumberFormat(locale, {
    maximumFractionDigits: 2,
    useGrouping: false,
  }).format(v);
  forms.push({
    label: { id: "launcher-answer-form-rounded" },
    value: rounded,
    copy: rounded,
  });
  forms.push({
    label: { id: "launcher-answer-form-scientific" },
    value: scientific(v, locale),
    copy: v.toExponential().replace("e+", "e"),
  });
  return forms;
}

// ------------------------------------------------------------ sums

/**
 * @param {object} token
 * @returns {boolean} whether `token` ends a value, after which "x" is a
 *   times sign.
 */
function endsValue(token) {
  if (!token) {
    return false;
  }
  if (token.type == "num") {
    return true;
  }
  if (token.type == "op") {
    return [")", "%", "!"].includes(token.value);
  }
  return token.value in CONSTANTS || token.value == "ans";
}

/**
 * Splits a sum into numbers, words and signs. A written fraction is one
 * number: a mixed number, as "9 1/2", where a whole number and a fraction
 * stand side by side with no sign between them, and a fraction written
 * with a fraction character or the fraction slash, as "½" or "1⁄2".
 *
 * @param {string} text
 * @param {string} locale
 * @returns {object[]} `[{type: "num"|"word"|"op", value, raw, start, end,
 *   fraction}]`, `fraction` being `{whole, n, d}` for a written fraction.
 * @throws {Unfinished} for a number that ends on its decimal or group mark.
 * @throws {Invalid} for anything else the grammar has no token for.
 */
function tokenize(text, locale) {
  const { group, decimal } = separatorsOf(locale);
  const g = escaped(group);
  const d = escaped(decimal);
  const number = `\\d{1,3}(?:${g}\\d{3})+(?:${d}\\d+)?|\\d+(?:${d}\\d+)?|${d}\\d+`;
  const vulgar = `[${Object.keys(VULGAR).join("")}]`;
  // A mixed number's whole and a fraction's parts are whole numbers, and
  // its fraction ends where no digit follows.
  const written = [
    `(\\d+)?\\s*(${vulgar})`,
    `(?:(\\d+)\\s+)?(\\d+)⁄(\\d+)`,
    `(\\d+)\\s+(\\d+)/(\\d+)(?!\\d|${d}\\d)`,
  ].join("|");
  const re = new RegExp(
    `\\s*(?:${written}|(${number})|([a-zA-Zπ]+)|(\\*\\*|[-+*/×÷−^%!()√⁄]))`,
    "y"
  );
  const tokens = [];
  let at = 0;
  while (at < text.length) {
    if (!text.slice(at).trim()) {
      break;
    }
    re.lastIndex = at;
    const m = re.exec(text);
    if (!m) {
      const rest = text.slice(at).trimStart();
      if (
        (rest == decimal || rest == group) &&
        tokens.at(-1)?.type == "num" &&
        /\d$/.test(text.slice(0, at))
      ) {
        throw new Unfinished();
      }
      throw new Invalid();
    }
    const start = at + m[0].length - m[0].trimStart().length;
    at = re.lastIndex;
    const span = { raw: text.slice(start, at), start, end: at };
    if (m[2] || m[5] || m[8]) {
      let parts = [m[6], m[7], m[8]];
      if (m[2]) {
        parts = [m[1], ...VULGAR[m[2]]];
      } else if (m[5]) {
        parts = [m[3], m[4], m[5]];
      }
      const [whole, n, under] = parts;
      const parsed = {
        whole: whole === undefined ? null : Number(whole),
        n: Number(n),
        d: Number(under),
      };
      if (!parsed.d) {
        throw new Invalid();
      }
      tokens.push({
        type: "num",
        value: (parsed.whole ?? 0) + parsed.n / parsed.d,
        fraction: parsed,
        ...span,
      });
    } else if (m[9]) {
      const normal = m[9].split(group).join("").replace(decimal, ".");
      tokens.push({ type: "num", value: parseFloat(normal), ...span });
    } else if (m[10]) {
      const word = m[10].toLowerCase();
      if (word == "x" && endsValue(tokens.at(-1))) {
        tokens.push({ type: "op", value: "*", ...span });
      } else {
        tokens.push({ type: "word", value: word, ...span });
      }
    } else if (m[11] == "⁄") {
      // A fraction slash outside a written fraction is a part of one still
      // being typed.
      throw new Unfinished();
    } else {
      tokens.push({ type: "op", value: SYMBOLS[m[11]], ...span });
    }
  }
  return tokens;
}

/**
 * @param {number} n
 * @returns {number} n!
 * @throws {Invalid} for a number with no factorial here.
 */
function factorial(n) {
  if (!Number.isInteger(n) || n < 0 || n > 170) {
    throw new Invalid();
  }
  let product = 1;
  for (let k = 2; k <= n; k++) {
    product *= k;
  }
  return product;
}

/**
 * A precedence parser of a sum's tokens. Each node is `{v, pct}`, `pct`
 * marking a percentage, which `+`, `-`, "of" and "off" read as a share of
 * the other side.
 */
class Parser {
  #tokens;
  #at = 0;
  #ans;
  /** How many operations the sum has: a lone number or constant has none. */
  operations = 0;

  /**
   * @param {object[]} tokens
   * @param {?number} ans The last answer copied.
   */
  constructor(tokens, ans) {
    this.#tokens = tokens;
    this.#ans = ans;
  }

  /** @returns {number} the sum's value. */
  parse() {
    const { v } = this.#expression(0);
    if (this.#at < this.#tokens.length) {
      throw new Invalid();
    }
    return v;
  }

  #peek() {
    return this.#tokens[this.#at];
  }

  /** @returns {object} the next token, which the sum needs. */
  #need() {
    if (this.#at >= this.#tokens.length) {
      throw new Unfinished();
    }
    return this.#tokens[this.#at++];
  }

  #prefix() {
    const token = this.#need();
    if (token.type == "num") {
      // A written fraction alone is a sum, as "9 1/2" is 9 + 1/2.
      if (token.fraction) {
        this.operations++;
      }
      return { v: token.value };
    }
    if (token.type == "op") {
      switch (token.value) {
        case "-":
          return { v: -this.#expression(25).v };
        case "+":
          return { v: this.#expression(25).v };
        case "√":
          this.operations++;
          return { v: Math.sqrt(this.#expression(35).v) };
        case "(": {
          const inner = this.#expression(0);
          const close = this.#need();
          if (close.type != "op" || close.value != ")") {
            throw new Invalid();
          }
          return { v: inner.v };
        }
      }
      throw new Invalid();
    }
    const word = token.value;
    if (word == "ans") {
      if (this.#ans === null) {
        throw new Invalid();
      }
      this.operations++;
      return { v: this.#ans };
    }
    if (word in CONSTANTS) {
      return { v: CONSTANTS[word] };
    }
    if (word in FUNCTIONS) {
      this.operations++;
      return { v: FUNCTIONS[word](this.#expression(35).v) };
    }
    throw new Invalid();
  }

  /**
   * @param {object} token
   * @returns {?{power: number, kind: string}} how tightly `token` binds after
   *   a value, or null for a token that ends the expression.
   */
  #infix(token) {
    if (token.type == "op") {
      switch (token.value) {
        case "+":
        case "-":
          return { power: 10, kind: token.value };
        case "*":
        case "/":
          return { power: 20, kind: token.value };
        case "^":
          return { power: 30, kind: "^" };
        case "%":
        case "!":
          return { power: 40, kind: token.value };
        case "(":
        case "√":
          return { power: 20, kind: "times" };
      }
      return null;
    }
    if (token.type == "word") {
      if (token.value == "of" || token.value == "off") {
        return { power: 15, kind: token.value };
      }
      return { power: 20, kind: "times" };
    }
    return null;
  }

  #expression(min) {
    let left = this.#prefix();
    for (;;) {
      const token = this.#peek();
      const op = token && this.#infix(token);
      if (!op) {
        break;
      }
      const { power, kind } = op;
      // `^` binds to its right; the rest to their left.
      if (power < min || (power == min && kind != "^")) {
        break;
      }
      if (kind != "times") {
        this.#at++;
      }
      this.operations++;
      if (kind == "%") {
        left = { v: left.v / 100, pct: true };
        continue;
      }
      if (kind == "!") {
        left = { v: factorial(left.v) };
        continue;
      }
      const right = this.#expression(kind == "^" ? power : power + 1);
      switch (kind) {
        case "+":
          left = { v: right.pct ? left.v * (1 + right.v) : left.v + right.v };
          break;
        case "-":
          left = { v: right.pct ? left.v * (1 - right.v) : left.v - right.v };
          break;
        case "*":
        case "times":
          left = { v: left.v * right.v };
          break;
        case "/":
          left = { v: left.v / right.v };
          break;
        case "^":
          left = { v: left.v ** right.v };
          break;
        case "of":
        case "off":
          if (!left.pct) {
            throw new Invalid();
          }
          left = {
            v: kind == "of" ? left.v * right.v : right.v * (1 - left.v),
          };
          break;
      }
    }
    return left;
  }
}

/**
 * @param {object[]} tokens
 * @param {number} i
 * @returns {boolean} whether `tokens[i]`, a `+` or `-`, is a sign rather
 *   than an operation.
 */
function isSign(tokens, i) {
  const before = tokens[i - 1];
  return (
    !before ||
    (before.type == "op" && !endsValue(before)) ||
    (before.type == "word" &&
      (before.value in FUNCTIONS ||
        before.value == "of" ||
        before.value == "off"))
  );
}

/**
 * Echoes a sum as the card shows it above its answer: × ÷ − for the typed
 * signs, a power of a whole number raised, and √ and π for their words. A
 * written fraction is a fraction the hosts draw, and every other `/` is a
 * division and shows as ÷, so the echo is the sum that was worked out.
 * Each operation's sign is a highlight, which the hosts draw in the accent.
 *
 * @param {object[]} tokens
 * @returns {{text: string, highlights: Array<[number, number]>, fractions:
 *   Array<[number, number]>}} `fractions` being where each "n/d" a host
 *   draws as a fraction sits.
 */
function echo(tokens) {
  let text = "";
  const highlights = [];
  const fractions = [];
  const sign = glyph => {
    text = `${text.trimEnd()} `;
    highlights.push([text.length, glyph.length]);
    text += `${glyph} `;
  };
  for (let i = 0; i < tokens.length; i++) {
    const token = tokens[i];
    const next = tokens[i + 1];
    if (token.fraction) {
      const { whole, n, d } = token.fraction;
      const drawn = `${n}/${d}`;
      text += whole === null ? "" : `${whole} `;
      fractions.push([text.length, drawn.length]);
      text += drawn;
      continue;
    }
    if (token.type == "num") {
      text += token.raw.replace(/\s+/g, " ");
      continue;
    }
    if (token.type == "word") {
      if (token.value == "of" || token.value == "off") {
        text = `${text.trimEnd()} ${token.value} `;
        continue;
      }
      text += WORD_GLYPHS[token.value] ?? token.raw.toLowerCase();
      if (
        token.value in FUNCTIONS &&
        token.value != "sqrt" &&
        next &&
        !(next.type == "op" && next.value == "(")
      ) {
        text += " ";
      }
      continue;
    }
    switch (token.value) {
      case "*":
        sign("×");
        break;
      case "/":
        sign("÷");
        break;
      case "+":
        if (isSign(tokens, i)) {
          text += "+";
        } else {
          sign("+");
        }
        break;
      case "-":
        if (isSign(tokens, i)) {
          text += "−";
        } else {
          sign("−");
        }
        break;
      case "^": {
        const negative = next?.type == "op" && next.value == "-";
        const power = negative ? tokens[i + 2] : next;
        if (power?.type == "num" && /^\d+$/.test(power.raw)) {
          text += raised(`${negative ? "-" : ""}${power.raw}`);
          i += negative ? 2 : 1;
        } else {
          highlights.push([text.length, 1]);
          text += "^";
        }
        break;
      }
      default:
        text += token.value;
    }
  }
  // Trimming the start moves every highlight with it.
  const lead = text.length - text.trimStart().length;
  return {
    text: text.trim(),
    highlights: highlights.map(([at, n]) => [at - lead, n]),
    fractions: fractions.map(([at, n]) => [at - lead, n]),
  };
}

/**
 * @param {string} text Trimmed.
 * @returns {boolean} whether `text` ends in part of a word the grammar
 *   knows, as one still being typed.
 */
function endsInPartWord(text) {
  const last = /([a-zA-Z]+)$/.exec(text)?.[1].toLowerCase();
  return !!last && WORDS.some(w => w.startsWith(last) && w != last);
}

/**
 * @param {object[]} tokens
 * @param {?number} ans
 * @returns {boolean} whether `tokens` hold something the grammar has no
 *   place for, before wherever they end.
 */
function isInvalid(tokens, ans) {
  try {
    new Parser(tokens, ans).parse();
  } catch (e) {
    if (e instanceof Invalid) {
      return true;
    }
    if (!(e instanceof Unfinished)) {
      throw e;
    }
  }
  return false;
}

/**
 * @param {string} text
 * @param {object} options
 * @param {?number} options.ans The last answer copied.
 * @param {string} options.locale
 * @returns {object} an outcome of {@link evaluate}.
 */
function sumOf(text, { ans, locale }) {
  let tokens;
  try {
    tokens = tokenize(text, locale);
  } catch (e) {
    if (e instanceof Unfinished) {
      return { status: "unfinished", expr: { text, highlights: [] } };
    }
    if (e instanceof Invalid) {
      return { status: "none" };
    }
    throw e;
  }
  const parser = new Parser(tokens, ans);
  let value;
  try {
    value = parser.parse();
  } catch (e) {
    if (e instanceof Unfinished) {
      return { status: "unfinished", expr: echo(tokens) };
    }
    if (e instanceof Invalid) {
      return endsInPartWord(text) && !isInvalid(tokens.slice(0, -1), ans)
        ? { status: "unfinished", expr: echo(tokens.slice(0, -1)) }
        : { status: "none" };
    }
    throw e;
  }
  if (!parser.operations || !Number.isFinite(value)) {
    return { status: "none" };
  }
  return {
    status: "answer",
    answer: {
      kind: "math",
      heading: { id: "launcher-section-calculator" },
      expr: echo(tokens),
      value: shown(value, locale),
      unit: null,
      meta: null,
      copy: plain(value, locale),
      number: clean(value),
      forms: numberForms(value, locale),
    },
  };
}

// ------------------------------------------------------------ conversions

/**
 * @param {string} answer A converter's answer, as "3.1 mi" or "22°C".
 * @returns {{value: string, unit: string}}
 */
function splitAnswer(answer) {
  const m = /^(-?[\d.,\s]*\d(?:e[+-]?\d+)?)\s?(.*)$/i.exec(answer);
  return m ? { value: m[1], unit: m[2] } : { value: answer, unit: "" };
}

/**
 * @param {string} answer
 * @returns {number} the number a converter's answer starts with.
 */
function leadingNumber(answer) {
  return parseFloat(splitAnswer(answer).value.replace(/[^\d.e+-]/gi, ""));
}

/**
 * @param {string} from The text of a quantity, as "5 km".
 * @param {string} to The unit typed after "in".
 * @returns {{text: string, highlights: Array<[number, number]>}}
 */
function conversionEcho(from, to) {
  const text = `${from} → ${to}`;
  return { text, highlights: [[from.length + 1, 1]] };
}

/**
 * Other forms of a conversion: the converter's answers for each of
 * `targets` it answers, except the units typed.
 *
 * @param {object} converter
 * @param {string} quantity As "5 km".
 * @param {string[]} targets
 * @param {string} answer The conversion's own answer.
 * @param {Function} same Whether a target is the unit typed or the one
 *   converted to.
 * @returns {object[]}
 */
function unitForms(converter, quantity, targets, answer, same) {
  const forms = [];
  for (const target of targets) {
    if (forms.length >= MAX_UNIT_FORMS || same(target)) {
      continue;
    }
    const other = converter.convert(`${quantity} to ${target}`);
    if (other && other != answer) {
      forms.push({ label: splitAnswer(other).unit, value: other, copy: other });
    }
  }
  return forms;
}

/**
 * @param {object} converter
 * @param {string} a
 * @param {string} b
 * @returns {boolean} whether the converter takes one `a` to one `b`.
 */
function sameUnit(converter, a, b) {
  const one = converter.convert(`1 ${a} to ${b}`);
  return !!one && leadingNumber(one) === 1;
}

/**
 * A conversion by Firefox's converters.
 *
 * @param {string} text Trimmed.
 * @returns {?object} an answer, or null when no converter answers.
 */
function firefoxConversion(text) {
  const parts = CONVERSION.exec(text);
  const simpleAnswer = simple.convert(text);
  if (simpleAnswer && parts) {
    const [, number, from, to] = parts;
    const quantity = `${number} ${from.trim()}`;
    // A unit's kind is the list both units convert into: "m" is a minute
    // of angle beside "rad", and a metre beside "km".
    const found = UNIT_KINDS.find(({ targets }) =>
      [from, to].every(unit =>
        targets.some(t => simple.convert(`1 ${unit.trim()} to ${t}`) !== null)
      )
    );
    return conversionAnswer({
      kind: found?.kind ?? null,
      answer: simpleAnswer,
      echo: conversionEcho(quantity, to.trim()),
      forms: found
        ? unitForms(simple, quantity, found.targets, simpleAnswer, t =>
            [from.trim(), to.trim()].some(u => sameUnit(simple, t, u))
          )
        : [],
    });
  }
  const temperatureAnswer = temperature.convert(text);
  if (temperatureAnswer && parts) {
    const [, number, from, to] = parts;
    const quantity = `${number} ${from.trim()}`;
    return conversionAnswer({
      kind: "temperature",
      answer: temperatureAnswer,
      echo: conversionEcho(quantity, to.trim()),
      forms: unitForms(
        temperature,
        quantity,
        TEMPERATURES,
        temperatureAnswer,
        t =>
          [from, to].some(u => u.trim().replace("°", "").toLowerCase()[0] == t)
      ),
    });
  }
  const timeAnswer = timezone.convert(text);
  if (timeAnswer) {
    const m = /^(.*?)(?:\s+(?:in|to)\s+|\s*=\s*)(\S+)$/i.exec(text);
    const when = m ? m[1].trim() : text;
    const to = m ? m[2] : "";
    return conversionAnswer({
      kind: "timezone",
      answer: timeAnswer,
      echo: conversionEcho(when, to),
      split: false,
      forms: unitForms(
        timezone,
        when,
        TIMEZONES,
        timeAnswer,
        t => t == to.toLowerCase()
      ),
    });
  }
  return null;
}

/**
 * @param {object} options
 * @param {?string} options.kind
 * @param {string} options.answer The converter's answer.
 * @param {object} options.echo
 * @param {object[]} options.forms
 * @param {boolean} [options.split] Whether the answer's unit is drawn
 *   smaller after its number; a time is drawn whole.
 * @returns {object} an answer.
 */
function conversionAnswer({ kind, answer, echo: expr, forms, split = true }) {
  const { value, unit } = split
    ? splitAnswer(answer)
    : { value: answer, unit: "" };
  return {
    kind: "convert",
    heading: { id: "launcher-section-convert" },
    expr,
    value,
    unit: unit || null,
    meta: kind ? { id: `launcher-answer-kind-${kind}` } : null,
    copy: answer,
    number: null,
    forms,
  };
}

/**
 * A data size in another unit: `1.5 GB in MB`.
 *
 * @param {string} text Trimmed.
 * @returns {?object} an answer, or null.
 */
function dataConversion(text) {
  const m = CONVERSION.exec(text);
  if (!m) {
    return null;
  }
  const from = DATA_UNITS[m[2].trim().toLowerCase()];
  const to = DATA_UNITS[m[3].trim().toLowerCase()];
  if (!from || !to) {
    return null;
  }
  const bytes = Number(m[1]) * from[1];
  const inUnit = label => {
    const size = Object.values(DATA_UNITS).find(([l]) => l == label)[1];
    return `${UrlbarUtils.formatUnitConversionResult(bytes / size)} ${label}`;
  };
  const answer = inUnit(to[0]);
  const forms = DATA_FORMS.filter(l => l != from[0] && l != to[0]).map(l => ({
    label: l,
    value: inUnit(l),
    copy: inUnit(l),
  }));
  return conversionAnswer({
    kind: "data",
    answer,
    echo: conversionEcho(`${m[1]} ${from[0]}`, to[0]),
    forms,
  });
}

// ------------------------------------------------------------ dates

/**
 * @param {Date} date
 * @param {number} months
 * @returns {Date} `date` `months` later, on the month's last day where the
 *   month is shorter.
 */
function addMonths(date, months) {
  const target = new Date(date.getFullYear(), date.getMonth() + months, 1);
  const last = new Date(
    target.getFullYear(),
    target.getMonth() + 1,
    0
  ).getDate();
  target.setDate(Math.min(date.getDate(), last));
  return target;
}

/**
 * @param {Date} a
 * @param {Date} b
 * @returns {number} whole days from `a` to `b`, across clock changes.
 */
function daysBetween(a, b) {
  return Math.round((startOfDay(b) - startOfDay(a)) / DAY_MS);
}

/**
 * @param {Date} today
 * @param {Date} until
 * @returns {number} the weekdays after `today` up to `until`.
 */
function workdays(today, until) {
  let count = 0;
  const day = new Date(today);
  while (day < until) {
    day.setDate(day.getDate() + 1);
    const weekday = day.getDay();
    if (weekday != 0 && weekday != 6) {
      count++;
    }
  }
  return count;
}

/**
 * @param {Date} date
 * @returns {string} `date` as YYYY-MM-DD, on the local calendar.
 */
function isoDate(date) {
  const pad = n => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

/**
 * A date sum or a count of days: `today + 90 days`, `today - 2 weeks`,
 * `days until mar 1`.
 *
 * @param {string} text Trimmed.
 * @param {object} options
 * @param {Date} options.today
 * @param {string} options.locale
 * @returns {?object} an answer, or null.
 */
function dateAnswer(text, { today, locale }) {
  const lower = text.toLowerCase().replace(/\s+/g, " ");
  let m = /^today ?([+−-]) ?(\d+) ?(days?|weeks?|months?|years?)$/.exec(lower);
  if (m) {
    const count = Number(m[2]) * (m[1] == "+" ? 1 : -1);
    let date;
    if (m[3].startsWith("day")) {
      date = new Date(
        today.getFullYear(),
        today.getMonth(),
        today.getDate() + count
      );
    } else if (m[3].startsWith("week")) {
      date = new Date(
        today.getFullYear(),
        today.getMonth(),
        today.getDate() + 7 * count
      );
    } else if (m[3].startsWith("month")) {
      date = addMonths(today, count);
    } else {
      date = addMonths(today, 12 * count);
    }
    const sign = m[1] == "+" ? "+" : "−";
    const head = "today ";
    const weeks = daysBetween(today, date) / 7;
    const value = date.toLocaleDateString(locale, {
      year: "numeric",
      month: "long",
      day: "numeric",
    });
    return {
      kind: "date",
      heading: { id: "launcher-section-date" },
      expr: {
        text: `${head}${sign} ${m[2]} ${m[3]}`,
        highlights: [[head.length, 1]],
      },
      value,
      unit: null,
      meta: date.toLocaleDateString(locale, { weekday: "long" }),
      copy: value,
      number: null,
      forms: [
        {
          label: { id: "launcher-answer-form-iso" },
          value: isoDate(date),
          copy: isoDate(date),
        },
        {
          label: { id: "launcher-answer-form-weeks" },
          value: new Intl.NumberFormat(locale, {
            maximumFractionDigits: 1,
          }).format(weeks),
          copy: new Intl.NumberFormat(locale, {
            maximumFractionDigits: 1,
            useGrouping: false,
          }).format(weeks),
        },
      ],
    };
  }
  m = /^days (?:until|till|to) ([a-z]+)\.? (\d{1,2})(?:,? (\d{4}))?$/.exec(
    lower
  );
  if (!m) {
    return null;
  }
  const month = MONTHS.findIndex(
    (name, i) =>
      m[1].startsWith(name) &&
      new Intl.DateTimeFormat("en-US", { month: "long" })
        .format(new Date(2000, i, 1))
        .toLowerCase()
        .startsWith(m[1])
  );
  if (month < 0) {
    return null;
  }
  const day = Number(m[2]);
  const year = m[3] ? Number(m[3]) : today.getFullYear();
  let date = new Date(year, month, day);
  if (date.getMonth() != month) {
    return null;
  }
  if (date < today) {
    if (m[3]) {
      return null;
    }
    date = new Date(year + 1, month, day);
  }
  const days = daysBetween(today, date);
  const value = new Intl.NumberFormat(locale).format(days);
  return {
    kind: "date",
    heading: { id: "launcher-section-date" },
    expr: {
      text: `days until ${date.toLocaleDateString(locale, {
        month: "short",
        day: "numeric",
        year: "numeric",
      })}`,
      highlights: [],
    },
    value,
    unit: { id: "launcher-answer-days", args: { count: days } },
    meta: date.toLocaleDateString(locale, {
      weekday: "short",
      month: "short",
      day: "numeric",
      year: "numeric",
    }),
    copy: null,
    number: null,
    forms: [
      {
        label: { id: "launcher-answer-form-weeks" },
        value: {
          id: "launcher-answer-weeks-days",
          args: { weeks: Math.floor(days / 7), days: days % 7 },
        },
        copy: null,
      },
      {
        label: { id: "launcher-answer-form-workdays" },
        value: new Intl.NumberFormat(locale).format(workdays(today, date)),
        copy: String(workdays(today, date)),
      },
    ],
  };
}

/**
 * @param {string} text Trimmed and case folded.
 * @returns {boolean} whether `text` is the start of a conversion or a date
 *   sum that has not reached its last part.
 */
function startsConversionOrDate(text) {
  return (
    /^today(?: ?[+−-](?: ?\d+(?: ?[a-z]*)?)?)?$/.test(text) ||
    /^days (?:until|till|to)\b/.test(text) ||
    /^-?\d+(?:\.\d+)?\s*\S+(?:\s+(?:in|to)|\s*=)(?:\s+\S*)?$/.test(text)
  );
}

// ------------------------------------------------------------ the answer

/**
 * What the Launcher answers to `text`.
 *
 * @param {string} text What was typed.
 * @param {object} [options]
 * @param {Date} [options.today] The day dates count from, today's by default.
 * @param {?number} [options.ans] The last answer copied, which `ans` is.
 * @param {string} [options.locale] The locale numbers and dates are read and
 *   written in, the app's by default.
 * @returns {object} `{status: "answer", answer}`, `{status: "unfinished",
 *   expr}` or `{status: "none"}`. An answer is `{kind, heading, expr: {text,
 *   highlights, fractions}, value, unit, meta, copy, number, forms: [{label,
 *   value, fractions, copy}]}`, `fractions` being where each "n/d" a host
 *   draws as a fraction sits, and absent where there is none. `heading`, a
 *   `unit`, `meta`, a form's `label` and a form's `value` may be a message,
 *   and a null `copy` is the words shown.
 */
export function evaluate(
  text,
  { today = new Date(), ans = null, locale = appLocale() } = {}
) {
  const trimmed = String(text ?? "").trim();
  if (!trimmed) {
    return { status: "none" };
  }
  const options = { today: startOfDay(today), ans, locale };
  const converted = firefoxConversion(trimmed) ?? dataConversion(trimmed);
  if (converted) {
    return { status: "answer", answer: converted };
  }
  const dated = dateAnswer(trimmed, options);
  if (dated) {
    return { status: "answer", answer: dated };
  }
  const folded = trimmed.toLowerCase();
  if (startsConversionOrDate(folded)) {
    return { status: "unfinished", expr: { text: trimmed, highlights: [] } };
  }
  return sumOf(trimmed, options);
}
