/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Launcher's answer card: a sum, a conversion or a date sum
 * (`SvalCalculator.evaluate`), as the first row of the address bar's list
 * and of Home's field, which share this provider.
 *
 * The card is the row Enter takes. It comes with the heuristic, since the
 * provider is a heuristic one, so the list's first batch holds it and it
 * never blinks out while the user types; its row stays a row of its own
 * above the heuristic, which keeps the search for what was typed one ↓
 * away. Enter or the card's Copy button copies the answer, and Tab reaches
 * its other forms, which Enter or a click copy instead. Each copy shows the
 * window's `ConfirmationHint`, and a sum's copy becomes `ans`.
 *
 * Text that only ends mid-expression keeps the field's last answer, marked
 * unfinished, which the card dims.
 *
 * **Recent calculations.** `=` alone lists the calculations copied, newest
 * first; picking one puts it back in the field. They are kept in form
 * history under {@link CALCULATOR_FIELD}, as the address bar keeps its
 * searches, so clearing form history clears them, and a private window
 * keeps none. ⇧Delete removes one.
 *
 * **No expression or answer is ever logged** (Sval `CONTRIBUTING.md` rule
 * 10).
 */

import {
  UrlbarProvider,
  UrlbarUtils,
} from "moz-src:///browser/components/urlbar/UrlbarUtils.sys.mjs";
import { evaluate } from "moz-src:///browser/components/sval/SvalCalculator.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  FormHistory: "resource://gre/modules/FormHistory.sys.mjs",
  ProvidersManager:
    "moz-src:///browser/components/urlbar/UrlbarProvidersManager.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  UrlbarResult: "chrome://browser/content/urlbar/UrlbarResult.mjs",
  copyAndConfirm: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
});

ChromeUtils.defineLazyGetter(
  lazy,
  "l10n",
  () => new Localization(["sval/launcher.ftl"])
);

/** The provider, as a result's `providerName`. */
export const ANSWER_PROVIDER = "SvalCalculator";

/** The card's `dynamicType`. */
export const ANSWER_TYPE = "svalAnswer";

/** A recent calculation's `dynamicType`. */
export const RECENT_TYPE = "svalRecentCalculation";

/** The form history field the calculations copied are kept under. */
export const CALCULATOR_FIELD = "sval-calculator";

/** What lists the recent calculations. */
const RECENT_TRIGGER = "=";

/** How many recent calculations `=` lists. */
const RECENT_COUNT = 6;

/** The card's Copy button, by its `data-name`. */
const COPY_BUTTON = "copy";

/**
 * The last sum copied, which `ans` stands for, in normal windows and in
 * private ones apart, so a private window's answer never reaches a normal
 * one. The private one goes with the last private window.
 */
const lastCopied = { normal: null, private: null };

/**
 * @param {boolean} isPrivate
 * @returns {?number} what `ans` stands for in such a window.
 */
function ansFor(isPrivate) {
  return lastCopied[isPrivate ? "private" : "normal"];
}

/**
 * Each field's last answer, worded, by its controller, which the card keeps
 * dimmed while the text is unfinished.
 *
 * @type {WeakMap<object, object>}
 */
const lastAnswers = new WeakMap();

/**
 * Words a message or keeps a text.
 *
 * @param {Array<string|{id: string, args?: object}|null>} items
 * @returns {Promise<Array<string|null>>}
 */
async function worded(items) {
  const messages = items.filter(i => i && typeof i == "object");
  const words = messages.length ? await lazy.l10n.formatValues(messages) : [];
  let next = 0;
  return items.map(i => (i && typeof i == "object" ? words[next++] : i));
}

/**
 * An answer of `evaluate` with every message worded.
 *
 * @param {object} answer
 * @param {string} source The text that gave it.
 * @returns {Promise<object>}
 */
async function wordAnswer(answer, source) {
  const forms = answer.forms;
  const [unit, meta, ...formWords] = await worded([
    answer.unit,
    answer.meta,
    ...forms.flatMap(f => [f.label, f.value]),
  ]);
  const value = answer.value;
  return {
    kind: answer.kind,
    heading: answer.heading,
    expr: answer.expr,
    value,
    unit,
    meta,
    copy: answer.copy ?? [value, unit].filter(Boolean).join(" "),
    number: answer.number,
    source,
    forms: forms.map((f, i) => {
      const label = formWords[2 * i];
      const formValue = formWords[2 * i + 1];
      return {
        label,
        value: formValue,
        fractions: f.fractions ?? [],
        copy: f.copy ?? formValue,
      };
    }),
  };
}

/**
 * The card for `answer`, worded.
 *
 * @param {object} queryContext
 * @param {object} answer {@link wordAnswer}'s.
 * @param {object} [unfinished] The unfinished text's echo, when the card
 *   keeps the last answer for it.
 * @returns {Promise<UrlbarResult>}
 */
async function cardFor(queryContext, answer, unfinished = null) {
  const [meta] = unfinished
    ? await worded([{ id: "launcher-answer-unfinished" }])
    : [answer.meta];
  const expr = unfinished ?? answer.expr;
  return new lazy.UrlbarResult({
    type: UrlbarUtils.RESULT_TYPE.DYNAMIC,
    source: UrlbarUtils.RESULT_SOURCE.OTHER_LOCAL,
    // The first row, above the heuristic.
    suggestedIndex: 0,
    rowLabel: answer.heading,
    payload: {
      dynamicType: ANSWER_TYPE,
      // What the field keeps while the card is selected.
      input: queryContext.searchString,
      kind: answer.kind,
      expr: expr.text,
      exprHighlights: expr.highlights,
      exprFractions: expr.fractions ?? [],
      value: answer.value,
      unit: answer.unit,
      meta,
      unfinished: !!unfinished,
      copy: answer.copy,
      number: answer.number,
      source: answer.source,
      // The Copy button, then a button for each other form, which the
      // address bar's view draws as the row's buttons and Tab reaches.
      buttons: [
        {
          name: COPY_BUTTON,
          l10n: { id: "launcher-answer-copy" },
          keyboardInaccessible: true,
        },
        ...answer.forms.map((form, i) => ({
          name: `form-${i}`,
          label: form.label,
          value: form.value,
          fractions: form.fractions,
          copy: form.copy,
        })),
      ],
    },
  });
}

/**
 * The recent calculations, newest first, each with its answer as it is now.
 *
 * @param {object} queryContext
 * @returns {Promise<UrlbarResult[]>}
 */
async function recentRows(queryContext) {
  const entries = await lazy.FormHistory.search(["value", "lastUsed"], {
    fieldname: CALCULATOR_FIELD,
  });
  entries.sort((a, b) => b.lastUsed - a.lastUsed);
  const rows = [];
  for (const { value } of entries) {
    if (rows.length == RECENT_COUNT) {
      break;
    }
    // A page's form can save a field of the same name, so an entry shows
    // only when the calculator answers it.
    const outcome = evaluate(value, { ans: ansFor(queryContext.isPrivate) });
    if (outcome.status != "answer") {
      continue;
    }
    const answer = await wordAnswer(outcome.answer, value);
    rows.push(
      new lazy.UrlbarResult({
        type: UrlbarUtils.RESULT_TYPE.DYNAMIC,
        source: UrlbarUtils.RESULT_SOURCE.HISTORY,
        suggestedIndex: rows.length,
        rowLabel: { id: "launcher-section-recent-calculations" },
        payload: {
          dynamicType: RECENT_TYPE,
          // What the field keeps while the row is selected, which lets Enter
          // pick the row (`UrlbarInput.handleNavigation`).
          input: queryContext.searchString,
          // The calculation, which the field takes once the row is picked.
          expression: value,
          title: answer.expr.text,
          titleHighlights: answer.expr.highlights,
          titleFractions: answer.expr.fractions ?? [],
          answer: `= ${[answer.value, answer.unit].filter(Boolean).join(" ")}`,
        },
      })
    );
  }
  return rows;
}

/** The answer card and the recent calculations. */
export class SvalCalculatorProvider extends UrlbarProvider {
  /** @type {WeakMap<object, UrlbarResult[]>} rows by query context. */
  #rows = new WeakMap();

  get name() {
    return ANSWER_PROVIDER;
  }

  /**
   * A heuristic provider is queried at once, and the list waits for it
   * before it shows the heuristic (`ProvidersManager`), so the card and the
   * search for the same text show together.
   *
   * @returns {Values<typeof UrlbarUtils.PROVIDER_TYPE>}
   */
  get type() {
    return UrlbarUtils.PROVIDER_TYPE.HEURISTIC;
  }

  async isActive(queryContext, controller) {
    if (queryContext.sapName !== "urlbar" || queryContext.searchMode) {
      return false;
    }
    const text = queryContext.searchString;
    if (text.trim() == RECENT_TRIGGER) {
      const rows = await recentRows(queryContext);
      this.#rows.set(queryContext, rows);
      return !!rows.length;
    }
    const outcome = evaluate(text, { ans: ansFor(queryContext.isPrivate) });
    let card = null;
    if (outcome.status == "answer") {
      const answer = await wordAnswer(outcome.answer, text.trim());
      lastAnswers.set(controller, answer);
      card = await cardFor(queryContext, answer);
    } else if (outcome.status == "unfinished" && lastAnswers.has(controller)) {
      card = await cardFor(
        queryContext,
        lastAnswers.get(controller),
        outcome.expr
      );
    } else {
      lastAnswers.delete(controller);
    }
    this.#rows.set(queryContext, card ? [card] : []);
    return !!card;
  }

  async startQuery(queryContext, addCallback) {
    for (const result of this.#rows.get(queryContext) ?? []) {
      addCallback(this, result);
    }
  }

  getViewTemplate(result) {
    if (result.payload.dynamicType == RECENT_TYPE) {
      return {
        name: "recent",
        attributes: { selectable: true },
        children: [
          {
            name: "icon",
            tag: "img",
            classList: ["urlbarView-favicon"],
            attributes: { alt: "", "aria-hidden": "true" },
          },
          {
            name: "title",
            tag: "span",
            classList: ["urlbarView-title", "sval-answer-expr"],
          },
          { name: "action", tag: "span", classList: ["urlbarView-action"] },
        ],
      };
    }
    return {
      name: "card",
      attributes: { selectable: true },
      classList: ["sval-answer"],
      children: [
        { name: "expr", tag: "div", classList: ["sval-answer-expr"] },
        {
          name: "value",
          tag: "div",
          classList: ["sval-answer-value"],
          children: [
            { name: "number", tag: "span" },
            { name: "unit", tag: "span", classList: ["sval-answer-unit"] },
          ],
        },
        { name: "meta", tag: "div", classList: ["sval-answer-meta"] },
      ],
    };
  }

  getViewUpdate(result) {
    const { payload } = result;
    if (payload.dynamicType == RECENT_TYPE) {
      return {
        title: {
          textContent: payload.title,
          highlights: payload.titleHighlights,
          fractions: payload.titleFractions,
        },
        action: { textContent: payload.answer },
      };
    }
    return {
      card: { attributes: { unfinished: payload.unfinished } },
      expr: {
        textContent: payload.expr,
        highlights: payload.exprHighlights,
        fractions: payload.exprFractions,
      },
      number: { textContent: payload.value },
      unit: { textContent: payload.unit ?? "" },
      meta: { textContent: payload.meta ?? "" },
    };
  }

  onEngagement(queryContext, controller, details) {
    const { result, selType } = details;
    const { payload } = result;
    if (payload.dynamicType == RECENT_TYPE) {
      if (selType == "dismiss") {
        lazy.FormHistory.update({
          op: "remove",
          fieldname: CALCULATOR_FIELD,
          value: payload.expression,
        }).catch(err =>
          lazy.SvalLog.warn(
            `a recent calculation was not removed: ${lazy.SvalLog.errorName(err)}`
          )
        );
        controller.removeResult(result);
        return;
      }
      controller.input.search?.(payload.expression);
      return;
    }
    if (selType == "dismiss") {
      return;
    }
    SvalCalculatorProvider.copy(
      controller.browserWindow,
      payload,
      SvalCalculatorProvider.formOf(payload, details.element),
      queryContext?.isPrivate ?? false
    );
  }

  /**
   * @param {object} payload The card's.
   * @param {?Element} element The part of the card picked.
   * @returns {?object} the card's button `element` names, or null for the
   *   answer itself.
   */
  static formOf(payload, element) {
    const name = element?.dataset?.name;
    return (
      payload.buttons.find(b => b.name == name && name != COPY_BUTTON) ?? null
    );
  }

  /**
   * Copies from the card a click picked, keeping the list open, so one can
   * copy another form or go on with the sum (`UrlbarInput.pickResult`).
   * Enter copies and closes the list, as a pick by key does on every row.
   *
   * @param {object} input A `UrlbarInput`.
   * @param {UrlbarResult} result
   * @param {?Event} event
   * @param {?Element} element The part of the row picked.
   * @returns {boolean} Whether the pick was handled here.
   */
  static copyInPlace(input, result, event, element) {
    if (
      result.providerName !== ANSWER_PROVIDER ||
      result.payload.dynamicType == RECENT_TYPE ||
      !input.window.MouseEvent.isInstance(event)
    ) {
      return false;
    }
    SvalCalculatorProvider.copy(
      input.window,
      result.payload,
      SvalCalculatorProvider.formOf(result.payload, element),
      input.isPrivate
    );
    return true;
  }

  /**
   * Copies the card's answer, or one of its other forms, confirms it, and
   * keeps the calculation: as `ans` for a sum, and in form history outside
   * a private window.
   *
   * @param {Window} win The browser window the card is in.
   * @param {object} payload The card's.
   * @param {?object} form One of the card's buttons, or null for the answer.
   * @param {boolean} isPrivate
   */
  static copy(win, payload, form, isPrivate) {
    lazy.copyAndConfirm(
      win,
      form ? form.copy : payload.copy,
      "launcher-answer-copied"
    );
    if (payload.number !== null && payload.number !== undefined) {
      lastCopied[isPrivate ? "private" : "normal"] = payload.number;
    }
    if (isPrivate) {
      return;
    }
    lazy.FormHistory.update({
      op: "bump",
      fieldname: CALCULATOR_FIELD,
      value: payload.source,
    }).catch(err =>
      lazy.SvalLog.warn(
        `a calculation was not kept: ${lazy.SvalLog.errorName(err)}`
      )
    );
  }

  /**
   * Whether `provider` is this one, whose card the query keeps whatever
   * sources it is limited to (`launcher-answer-card.patch`): the address
   * bar reads a sum's last sign, as in `12 * (3 +`, as a restriction to one
   * source, and the card answers the whole text.
   *
   * @param {object} provider
   * @returns {boolean}
   */
  static answersAnySource(provider) {
    return provider.name === ANSWER_PROVIDER;
  }

  /** Registers the provider, once for the process. */
  static register() {
    const manager = lazy.ProvidersManager.getInstanceForSap("urlbar");
    if (!manager.getProvider(ANSWER_PROVIDER)) {
      manager.registerProvider(new SvalCalculatorProvider());
      Services.obs.addObserver(() => {
        lastCopied.private = null;
      }, "last-pb-context-exited");
      // Recent calculations are history too: clearing browsing history
      // clears the ones made since the time it clears from, which the
      // topic carries (`SessionHistoryCleaner.deleteByRange`), or all.
      Services.obs.addObserver((subject, topic, since) => {
        const change = { op: "remove", fieldname: CALCULATOR_FIELD };
        if (since) {
          change.firstUsedStart = Number(since);
        }
        lazy.FormHistory.update(change).catch(err =>
          lazy.SvalLog.warn(
            `recent calculations were not cleared: ${lazy.SvalLog.errorName(err)}`
          )
        );
      }, "browser:purge-session-history");
    }
  }
}
