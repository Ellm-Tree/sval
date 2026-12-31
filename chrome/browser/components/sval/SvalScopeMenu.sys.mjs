/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The scope dropdown (host-scoped rules spec §4): where a choice made on a
 * page is saved, the page's host or its whole site. A button
 * names the scope, and opens a listbox of the two, each with what it covers.
 * The site menu, the Privacy and Security panel, the extensions menu and the
 * element picker's card draw it, each starting at the host.
 *
 * The picker's overlay takes every event at the window root before any
 * element of it hears one (`SvalElementPickerChild`), so the dropdown acts on
 * keys and clicks through `key` and `click`, which a surface hands it, and
 * `listen` hands them over in a document whose events reach their targets.
 * Its look is in `sval-scope.css`.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { hostOfName } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/site.ftl");

/**
 * @returns {string} What the narrow scope covers, under its name in a list
 *   of scopes.
 */
export const narrowSub = () => text("site-scope-narrow-sub");

/**
 * @returns {string} What the site's scope covers, under its name or in
 *   place of it.
 */
export const wideSub = () => text("site-scope-wide-sub");

/**
 * @param {{site: string, host: string, choice: boolean}} scope As
 *   `scopeOfName` gives it.
 * @returns {Array<{name: string, label: string, sub: string}>} The
 *   dropdown's options, narrowest first. Each is named by its own name, and
 *   the line under it says how far it reaches.
 */
export function scopeChoices(scope) {
  return [
    {
      name: scope.host,
      label: scope.host,
      sub: text("site-scope-narrow-sub"),
    },
    { name: scope.site, label: scope.site, sub: text("site-scope-wide-sub") },
  ];
}

/**
 * @param {string} name A scope narrower than its site, as `scopeOfName`
 *   names it.
 * @returns {string} Where a page there gets a setting the name lacks.
 */
export function followsWords(name) {
  const host = hostOfName(name);
  if (host === name) {
    return text("site-scope-follows-site", { name });
  }
  const port = name.slice(name.lastIndexOf(":") + 1);
  return text("site-scope-follows-host", { port, host });
}

/**
 * @param {string} name A scope narrower than its site.
 * @returns {string} What a setting saved there covers, and where the page
 *   gets one it lacks: the line under a field that takes the name.
 */
export function coversWords(name) {
  const host = hostOfName(name);
  if (host === name) {
    return text("site-scope-covers-host", { name });
  }
  const port = name.slice(name.lastIndexOf(":") + 1);
  return text("site-scope-covers-port", { name, port, host });
}

/**
 * The one line a surface shows at the site's scope while the host holds
 * choices of its own, which the site's choice does not reach.
 *
 * @param {string} host
 * @param {string[]} kinds What the host holds, each as a sentence names it
 *   in the language the UI is in.
 * @returns {?string} Null where it holds none.
 */
export function keepsLine(host, kinds) {
  if (!kinds.length) {
    return null;
  }
  const list = new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
    type: "conjunction",
  }).format(kinds);
  return text("site-scope-keeps", { host, list, count: kinds.length });
}

/**
 * The dropdown's elements and what they do. `root` is what a surface places.
 */
export class ScopeDropdown {
  /** @type {Element} */
  root;
  /** @type {Element} */
  button;
  /** @type {Element} */
  menu;
  #doc;
  #choices;
  #options;
  #value;
  #active = 0;
  #onPick;
  #escape = null;
  #scroll = null;

  /**
   * @param {Document} doc
   * @param {object} options
   * @param {string} options.id Prefix of the elements' ids, which stay the
   *   same across a surface's redraws, so focus can find the button again.
   * @param {Array<{name: string, label: string, sub: string}>}
   *   options.choices From `scopeChoices`.
   * @param {string} options.current The name of the scope shown.
   * @param {"title"|"pill"} [options.look] A surface's title, or a pill
   *   that finishes a line's words.
   * @param {Element[]} [options.labelledBy] What names the button before
   *   its value; the value alone otherwise.
   * @param {(name: string) => void} options.onPick Called with the name of
   *   a scope picked other than the current one.
   */
  constructor(
    doc,
    { id, choices, current, look = "title", labelledBy = [], onPick }
  ) {
    this.#doc = doc;
    this.#choices = choices;
    this.#onPick = onPick;
    this.#value = htmlElement(doc, "span", {
      className: "sval-scope-value",
      id: `${id}-value`,
    });
    this.button = htmlElement(
      doc,
      "button",
      {
        type: "button",
        className: "sval-scope-button",
        id: `${id}-button`,
        attrs: {
          "aria-haspopup": "listbox",
          "aria-expanded": "false",
          "aria-controls": `${id}-menu`,
        },
      },
      this.#value,
      htmlElement(doc, "span", {
        className: "sval-scope-chevron",
        attrs: { "aria-hidden": "true" },
      })
    );
    this.button.ariaLabelledByElements = [...labelledBy, this.#value];
    this.#options = choices.map(({ name, label, sub }, index) =>
      htmlElement(
        doc,
        "div",
        {
          className: "sval-scope-option",
          id: `${id}-option-${index}`,
          dataset: { scope: name },
          attrs: { role: "option" },
        },
        htmlElement(doc, "span", {
          className: "sval-scope-check",
          attrs: { "aria-hidden": "true" },
        }),
        htmlElement(
          doc,
          "span",
          { className: "sval-scope-words" },
          htmlElement(doc, "span", { className: "sval-scope-name" }, label),
          htmlElement(doc, "span", { className: "sval-scope-sub" }, sub)
        )
      )
    );
    this.menu = htmlElement(
      doc,
      "div",
      {
        className: "sval-scope-menu",
        id: `${id}-menu`,
        // The listbox holds the focus and names its option through
        // `aria-activedescendant`. Hidden while closed, it is never a tab
        // stop then.
        tabIndex: 0,
        hidden: true,
        attrs: { role: "listbox" },
      },
      ...this.#options
    );
    this.menu.ariaLabelledByElements = [this.#value];
    this.root = htmlElement(
      doc,
      "div",
      {
        className: "sval-scope",
        dataset: { look },
      },
      this.button,
      this.menu
    );
    this.#show(current);
  }

  /** @returns {string} The name of the scope shown. */
  get current() {
    return this.#choices[this.#currentIndex].name;
  }

  /** @returns {boolean} Whether the menu is open. */
  get isOpen() {
    return !this.menu.hidden;
  }

  get #currentIndex() {
    return Math.max(
      0,
      this.#options.findIndex(o => o.getAttribute("aria-selected") === "true")
    );
  }

  /** @param {string} name */
  #show(name) {
    const at = Math.max(
      0,
      this.#choices.findIndex(c => c.name === name)
    );
    for (const [index, option] of this.#options.entries()) {
      option.setAttribute("aria-selected", String(index === at));
    }
    this.#value.textContent = this.#choices[at].label;
    this.root.dataset.scope = this.#choices[at].name;
  }

  /** @param {number} index */
  #mark(index) {
    this.#active = index;
    for (const [each, option] of this.#options.entries()) {
      option.toggleAttribute("data-active", each === index);
    }
    this.menu.setAttribute("aria-activedescendant", this.#options[index].id);
  }

  /** Opens the menu on the current scope and gives it the focus. */
  open() {
    if (this.isOpen) {
      return;
    }
    this.menu.hidden = false;
    this.#place();
    this.button.setAttribute("aria-expanded", "true");
    this.#mark(this.#currentIndex);
    this.menu.focus({ focusVisible: true });
    if (this.#escape) {
      this.#doc.defaultView.addEventListener("keydown", this.#escape, true);
      this.#doc.defaultView.addEventListener("scroll", this.#scroll, true);
    }
  }

  /**
   * Places the open menu over the surface, against its containing block,
   * which is the surface's own since `.sval-scope` is none, so no box
   * between the two that scrolls or clips cuts the menu off. The menu stays
   * inside the outermost of those boxes, which is what the surface shows of
   * itself: under the button, or over it where only that side has room, and
   * from the button's start edge, or its end edge where the menu would pass
   * the box's. A choice cut short by the box's width shows its whole text
   * as its tooltip.
   */
  #place() {
    const { menu } = this;
    const win = this.#doc.defaultView;
    for (const prop of ["left", "top", "max-width", "max-height"]) {
      menu.style.removeProperty(prop);
    }
    const holder = menu.offsetParent;
    if (!holder) {
      return;
    }
    let bounds = holder;
    for (
      let el = this.root.parentElement ?? this.root.getRootNode().host;
      el && el !== holder;
      el = el.parentElement ?? el.getRootNode().host
    ) {
      const { overflowX, overflowY } = win.getComputedStyle(el);
      if (overflowX !== "visible" || overflowY !== "visible") {
        bounds = el;
      }
    }
    const MARGIN = 8;
    const GAP = 4;
    const box = bounds.getBoundingClientRect();
    menu.style.maxWidth = `${Math.max(0, box.width - 2 * MARGIN)}px`;
    const button = this.button.getBoundingClientRect();
    const { width, height } = menu.getBoundingClientRect();
    const rtl = win.getComputedStyle(this.root).direction === "rtl";
    const fromStart = rtl ? button.right - width : button.left;
    const fromEnd = rtl ? button.left : button.right - width;
    const fits = left =>
      left >= box.left + MARGIN && left + width <= box.right - MARGIN;
    let left = fits(fromStart) || !fits(fromEnd) ? fromStart : fromEnd;
    left = Math.max(
      box.left + MARGIN,
      Math.min(left, box.right - MARGIN - width)
    );
    const below = box.bottom - MARGIN - (button.bottom + GAP);
    const above = button.top - GAP - (box.top + MARGIN);
    const down = height <= below || below >= above;
    const room = Math.max(0, down ? below : above);
    if (height > room) {
      menu.style.maxHeight = `${room}px`;
    }
    const top = down
      ? button.bottom + GAP
      : button.top - GAP - Math.min(height, room);
    const origin = holder.getBoundingClientRect();
    menu.style.left = `${left - origin.left - holder.clientLeft + holder.scrollLeft}px`;
    menu.style.top = `${top - origin.top - holder.clientTop + holder.scrollTop}px`;
    for (const option of this.#options) {
      const cut = [
        ...option.querySelectorAll(".sval-scope-name, .sval-scope-sub"),
      ].some(line => line.scrollWidth > line.clientWidth);
      if (cut) {
        option.title = option.querySelector(".sval-scope-words").innerText;
      } else {
        option.removeAttribute("title");
      }
    }
  }

  /**
   * @param {object} [options]
   * @param {boolean} [options.focus] Gives the button the focus back.
   */
  close({ focus = false } = {}) {
    if (this.#escape) {
      this.#doc.defaultView?.removeEventListener("keydown", this.#escape, true);
      this.#doc.defaultView?.removeEventListener("scroll", this.#scroll, true);
    }
    if (!this.isOpen) {
      return;
    }
    this.menu.hidden = true;
    this.button.setAttribute("aria-expanded", "false");
    if (focus) {
      this.button.focus({ focusVisible: true });
    }
  }

  /** @param {number} index */
  #pick(index) {
    const { name } = this.#choices[index];
    const changed = name !== this.current;
    this.#show(name);
    this.close({ focus: true });
    if (changed) {
      this.#onPick(name);
    }
  }

  /**
   * Acts on a key pressed on the button or in the menu: Enter, Space or
   * Down opens it, Up and Down move, Enter and Space pick, Escape closes it
   * and Tab leaves it.
   *
   * @param {KeyboardEvent} event
   * @returns {boolean} Whether the dropdown used the key, which the caller
   *   then keeps from the page and the surface. Tab is never used.
   */
  key(event) {
    if (event.ctrlKey || event.altKey || event.metaKey) {
      return false;
    }
    const target = event.originalTarget;
    if (!this.isOpen) {
      if (
        target === this.button &&
        ["Enter", " ", "ArrowDown"].includes(event.key)
      ) {
        this.open();
        return true;
      }
      return false;
    }
    if (target !== this.button && !this.menu.contains(target)) {
      return false;
    }
    const last = this.#options.length - 1;
    switch (event.key) {
      case "ArrowDown":
        this.#mark(Math.min(this.#active + 1, last));
        return true;
      case "ArrowUp":
        this.#mark(Math.max(this.#active - 1, 0));
        return true;
      case "Home":
        this.#mark(0);
        return true;
      case "End":
        this.#mark(last);
        return true;
      case "Enter":
      case " ":
        this.#pick(this.#active);
        return true;
      case "Escape":
        this.close({ focus: true });
        return true;
      case "Tab":
        this.close();
        return false;
    }
    return false;
  }

  /**
   * Acts on a click: the button opens or closes the menu, an option picks
   * its scope, and a click anywhere else closes an open menu.
   *
   * @param {?Node} target What was clicked.
   * @returns {boolean} Whether the click was on the dropdown.
   */
  click(target) {
    const node = target?.nodeType === 1 ? target : target?.parentElement;
    if (node && this.button.contains(node)) {
      if (this.isOpen) {
        this.close({ focus: true });
      } else {
        this.open();
      }
      return true;
    }
    const option = node?.closest?.(".sval-scope-option");
    if (option && this.menu.contains(option)) {
      this.#pick(this.#options.indexOf(option));
      return true;
    }
    this.close();
    return false;
  }

  /**
   * Hands the dropdown its own events, in a document whose events reach
   * their targets. Escape is taken at the window, ahead of a panel's popup
   * manager, which closes the whole panel on it (`nsXULPopupManager`'s
   * capturing key listener on the document), while the menu is open. A
   * scroll closes the open menu, which `place` put where the button was.
   *
   * @returns {this}
   */
  listen() {
    this.#scroll = event => {
      if (!this.menu.contains(event.originalTarget)) {
        this.close();
      }
    };
    this.#escape = event => {
      if (!this.root.isConnected) {
        this.close();
        return;
      }
      if (
        event.key === "Escape" &&
        this.isOpen &&
        this.root.contains(event.originalTarget)
      ) {
        event.preventDefault();
        event.stopPropagation();
        this.close({ focus: true });
      }
    };
    this.root.addEventListener("click", event => {
      this.click(event.originalTarget);
    });
    this.root.addEventListener("keydown", event => {
      if (this.key(event)) {
        event.preventDefault();
        event.stopPropagation();
      }
    });
    this.menu.addEventListener("focusout", event => {
      if (
        !this.menu.contains(event.relatedTarget) &&
        event.relatedTarget !== this.button
      ) {
        this.close();
      }
    });
    return this;
  }
}
