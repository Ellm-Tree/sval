/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's dialog for picking one item of a long list: a search field over
 * the list, the field focused as the dialog opens, so typing narrows the
 * list at once. A click on an item, or Enter on the item the arrow keys
 * mark, picks it and closes the dialog. The arrow keys and Enter work in
 * the field and in the list, which Tab reaches after the field.
 *
 * Its opener passes `{ title, placeholder, none, items, result }` as
 * `window.arguments[0]`, each item `{ value, label }`, and reads `result`
 * once the dialog has closed: the picked item's value, or null.
 *
 * A classic script in a chrome document, like `new-workspace.js`.
 */

"use strict";

const SvalListPicker = {
  start() {
    this._args = window.arguments?.[0] ?? {};
    this._args.result = null;
    this._els = {
      form: document.querySelector(".sval-lp"),
      title: document.getElementById("sval-lp-title"),
      search: document.getElementById("sval-lp-search"),
      list: document.getElementById("sval-lp-list"),
      none: document.getElementById("sval-lp-none"),
      cancel: document.querySelector(".sval-lp-cancel"),
    };
    // `SubDialog` follows `DOMTitleChanged`, so the frame's title follows.
    document.title = this._args.title ?? "";
    this._els.title.textContent = this._args.title ?? "";
    this._els.search.placeholder = this._args.placeholder ?? "";
    this._els.none.textContent = this._args.none ?? "";

    this._items = (this._args.items ?? []).map(({ value, label }, i) => {
      const el = document.createElement("div");
      el.id = `sval-lp-item-${i}`;
      el.className = "sval-lp-item";
      el.setAttribute("role", "option");
      el.dataset.value = value;
      el.textContent = label;
      el.addEventListener("click", () => this._pick(value));
      this._els.list.append(el);
      return { el, value, words: label.toLocaleLowerCase() };
    });
    this._mark(this._shown()[0] ?? null);

    this._els.search.addEventListener("input", () => this._filter());
    this._els.search.addEventListener("keydown", event =>
      this._onKeydown(event)
    );
    this._els.list.addEventListener("keydown", event => {
      if (event.key === "Enter" && this._marked) {
        event.preventDefault();
        this._pick(this._marked.value);
        return;
      }
      this._onKeydown(event);
    });
    this._els.cancel.addEventListener("click", () => window.close());
    this._els.form.addEventListener("submit", event => {
      event.preventDefault();
      if (this._marked) {
        this._pick(this._marked.value);
      }
    });
    const card = document.querySelector("sval-dialog");
    card.defaultFocus = this._els.search;
    card.focusDefault();
  },

  /** @returns {object[]} The items the search leaves showing. */
  _shown() {
    return this._items.filter(item => !item.el.hidden);
  },

  _filter() {
    const query = this._els.search.value.trim().toLocaleLowerCase();
    for (const item of this._items) {
      item.el.hidden = !!query && !item.words.includes(query);
    }
    const shown = this._shown();
    this._els.none.hidden = !!shown.length;
    this._mark(shown[0] ?? null);
  },

  /**
   * Marks `item` as the one Enter picks, as the active descendant of the
   * field and of the list.
   *
   * @param {?object} item
   */
  _mark(item) {
    this._marked?.el.removeAttribute("aria-selected");
    this._marked = item;
    this._els.search.ariaActiveDescendant = item?.el.id ?? null;
    if (item) {
      this._els.list.setAttribute("aria-activedescendant", item.el.id);
    } else {
      this._els.list.removeAttribute("aria-activedescendant");
    }
    if (item) {
      item.el.setAttribute("aria-selected", "true");
      item.el.scrollIntoView({ block: "nearest" });
    }
  },

  /** @param {KeyboardEvent} event */
  _onKeydown(event) {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!step) {
      return;
    }
    event.preventDefault();
    const shown = this._shown();
    const at = shown.indexOf(this._marked);
    const next = shown[Math.min(Math.max(at + step, 0), shown.length - 1)];
    if (next) {
      this._mark(next);
    }
  },

  /** @param {string} value */
  _pick(value) {
    this._args.result = value;
    window.close();
  },
};

window.SvalListPicker = SvalListPicker;

// Not `defer`: a chrome page served as XHTML runs its scripts as the parser
// reaches them, so this script runs before the body exists.
if (document.readyState === "loading") {
  window.addEventListener("DOMContentLoaded", () => SvalListPicker.start(), {
    once: true,
  });
} else {
  SvalListPicker.start();
}
