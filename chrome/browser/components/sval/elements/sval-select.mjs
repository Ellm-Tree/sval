/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import {
  html,
  nothing,
  repeat,
} from "chrome://global/content/vendor/lit.all.mjs";
import { SvalFormControl } from "chrome://browser/content/sval/elements/sval-form-control.mjs";

const { AppConstants } = ChromeUtils.importESModule(
  "resource://gre/modules/AppConstants.sys.mjs"
);
const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalMenu: "moz-src:///browser/components/sval/SvalMenu.sys.mjs",
});

/**
 * The keys that step a closed select's choice, as a native select's do off
 * macOS, where they open its list instead.
 */
const STEP_KEYS = new Map([
  ["ArrowUp", -1],
  ["ArrowDown", 1],
  ["Home", -Infinity],
  ["End", Infinity],
]);

/**
 * Sval's select: a native `<select>` in the shadow root, drawn by
 * `sval-select.css` from the `--sval-field-*` tokens a surface sets.
 *
 * Its choices are `options`, a list of `[value, label, disabled, icon]`, or
 * the `<option>` elements in it, an option's `icon` attribute naming its
 * icon. Those are never slotted, since a native select draws only its own
 * children: the element copies them into the shadow root's select and
 * copies them again whenever one is added, removed or relabelled. An
 * `<option selected>` is the reset value.
 *
 * A native select's list draws no images, so a select whose choices carry
 * icons draws a button in its place, showing the chosen choice's icon and
 * label, whose list is a Sval dropdown's (`SvalMenu.choose` with `list`),
 * each choice with its icon. Gecko keys that list as a select's, and the
 * button keys as a closed select does: it opens the list on a press, on
 * Alt with Up or Down and on F4, and on Up or Down on macOS; elsewhere Up,
 * Down, Home and End step its choice. Assistive technology reads it as a
 * combobox and its list as the combobox's options, as a native select.
 *
 * `value` is the chosen option's value, reflected to `data-value`, so a
 * sheet tells choices apart with `[data-value="…"]`. Setting it fires
 * nothing; a user's pick fires `input` and `change`, as a native select's.
 * A value no option has shows as no choice, as on a native select.
 */
export class SvalSelect extends SvalFormControl {
  static stylesheet = "chrome://browser/content/sval/elements/sval-select.css";

  static properties = {
    value: {
      type: String,
      reflect: true,
      attribute: "data-value",
      noAccessor: true,
    },
    options: { type: Array, attribute: false },
    childOptions: { type: Array, state: true },
    open: { type: Boolean, state: true },
  };

  static queries = {
    selectEl: "#control",
  };

  #observer = null;

  /** The `<option selected>`'s value, the reset value. */
  #marked = null;

  /** @type {?Element} The list while it shows. */
  #list = null;

  constructor() {
    super();
    this.options = null;
    this.childOptions = [];
    this.open = false;
  }

  get nativeControl() {
    return this.selectEl;
  }

  /** The list of a select whose choices carry icons, while it shows. */
  get listPopup() {
    return this.#list;
  }

  #value = undefined;

  /** The chosen value, a string whatever code sets, as on a native select. */
  get value() {
    return this.#value;
  }

  set value(value) {
    const old = this.#value;
    this.#value = value == null ? undefined : String(value);
    this.requestUpdate("value", old);
    this.drawNow();
  }

  connectedCallback() {
    super.connectedCallback();
    this.#observer ??= new MutationObserver(() => this.#readChildren());
    this.#observer.observe(this, {
      childList: true,
      subtree: true,
      characterData: true,
      attributes: true,
      attributeFilter: [
        "value",
        "label",
        "disabled",
        "selected",
        "hidden",
        "icon",
      ],
    });
    this.#readChildren();
  }

  disconnectedCallback() {
    super.disconnectedCallback();
    this.#observer?.disconnect();
    this.#list?.hidePopup();
  }

  /** The `<option>` elements in the element, as choices. */
  #readChildren() {
    const options = [...this.querySelectorAll("option")].filter(
      option => !option.hidden
    );
    // An option outside a select keeps its own selectedness, from its
    // `selected` attribute or property.
    this.#marked = options.find(option => option.selected)?.value ?? null;
    this.childOptions = options.map(option => [
      option.value,
      option.label,
      option.disabled,
      option.getAttribute("icon"),
    ]);
    if (this.value === undefined && !this.options) {
      this.value = this.#defaultChoice() ?? undefined;
    }
  }

  /**
   * The choices the select offers, from `options` or the children, as
   * `[value, label, disabled, icon]`.
   */
  get choices() {
    return (this.options ?? this.childOptions).map(
      ([value, label, disabled, icon]) => [
        String(value),
        label,
        !!disabled,
        icon || null,
      ]
    );
  }

  /** Whether a choice carries an icon, so its list is Sval's. */
  get hasIcons() {
    return this.choices.some(([, , , icon]) => icon);
  }

  /**
   * Whether the select draws its list itself: a choice carries an icon, or
   * the page asks for it (`data-sval-own-lists` on its root). The system's
   * list of a `<select>` is drawn in the browser window, in the Workspace's
   * colour, which a page that keeps its own colour, as Settings does, would
   * not match.
   */
  get ownList() {
    return (
      this.hasIcons ||
      this.ownerDocument.documentElement.hasAttribute("data-sval-own-lists")
    );
  }

  /** The `<option selected>`, else the first enabled choice. */
  #defaultChoice() {
    if (this.#marked !== null) {
      return this.#marked;
    }
    return this.choices.find(([, , disabled]) => !disabled)?.[0] ?? null;
  }

  willUpdate(changes) {
    super.willUpdate(changes);
    if (
      (changes.has("options") || changes.has("childOptions")) &&
      this.value === undefined
    ) {
      this.value = this.#defaultChoice() ?? undefined;
    }
  }

  /** The chosen option's index among the choices, or -1. */
  get selectedIndex() {
    return this.choices.findIndex(([value]) => value === this.value);
  }

  set selectedIndex(index) {
    this.value = this.choices[index]?.[0];
  }

  /** The chosen choice's label, or "". */
  get selectedLabel() {
    return this.choices[this.selectedIndex]?.[1] ?? "";
  }

  formValue() {
    return this.selectedIndex === -1 ? null : this.value;
  }

  /** Enter on a native select submits nothing. */
  handleEnter() {}

  formResetCallback() {
    this.value = this.#defaultChoice() ?? undefined;
  }

  #onChange() {
    this.value = this.selectEl.value;
    this.syncForm();
    this.commit();
  }

  /**
   * A user's pick of `value` in the select's own list or by its keys: the
   * events a native select fires, when the choice changes.
   *
   * @param {string} value
   */
  #pick(value) {
    if (value === this.value) {
      return;
    }
    this.value = value;
    this.syncForm();
    this.dispatchEvent(new Event("input", { bubbles: true, composed: true }));
    this.commit();
  }

  /** Opens the list of a select that draws its own ({@link ownList}). */
  async openList() {
    if (this.#list || this.isDisabled) {
      return;
    }
    const button = this.selectEl;
    const choices = this.choices.map(([value, label, disabled, icon]) => ({
      value,
      label,
      disabled,
      icon: icon ?? undefined,
    }));
    this.open = true;
    const picked = await lazy.SvalMenu.choose(button, choices, this.value, {
      list: true,
      position: "after_start",
      onShown: popup => {
        this.#list = popup;
        this.dispatchEvent(new CustomEvent("sval-select-shown"));
      },
    });
    this.#list = null;
    this.open = false;
    if (picked !== null) {
      this.#pick(picked);
    }
  }

  /** @param {MouseEvent} event */
  #onButtonClick(event) {
    event.preventDefault();
    this.openList();
  }

  /**
   * The keys of a closed select.
   *
   * @param {KeyboardEvent} event
   */
  #onButtonKeydown(event) {
    if (this.#list || event.ctrlKey || event.metaKey || event.shiftKey) {
      return;
    }
    const arrow = event.key === "ArrowUp" || event.key === "ArrowDown";
    if (
      event.key === "F4" ||
      (arrow && (event.altKey || AppConstants.platform === "macosx"))
    ) {
      event.preventDefault();
      this.openList();
      return;
    }
    const step = !event.altKey && STEP_KEYS.get(event.key);
    if (!step) {
      return;
    }
    event.preventDefault();
    const enabled = this.choices.filter(([, , disabled]) => !disabled);
    if (!enabled.length) {
      return;
    }
    const at = enabled.findIndex(([value]) => value === this.value);
    let to = at === -1 ? 0 : at + step;
    to = Math.max(0, Math.min(enabled.length - 1, to));
    this.#pick(enabled[to][0]);
  }

  updated(changes) {
    super.updated(changes);
    // The select's own value follows its options, which draw after it.
    const select = this.selectEl;
    const index = this.selectedIndex;
    if (select.localName === "select" && select.selectedIndex !== index) {
      select.selectedIndex = index;
    }
  }

  /** A select whose choices carry icons: a button that opens Sval's list. */
  buttonTemplate() {
    const icon = this.choices[this.selectedIndex]?.[3];
    return html`<button
      id="control"
      part="control"
      type="button"
      role="combobox"
      aria-haspopup="listbox"
      aria-expanded=${this.open ? "true" : "false"}
      ?disabled=${this.isDisabled}
      @click=${this.#onButtonClick}
      @keydown=${this.#onButtonKeydown}
    >
      ${icon
        ? html`<img class="icon" src=${icon} role="presentation" />`
        : nothing}
      <span class="label">${this.selectedLabel}</span>
    </button>`;
  }

  controlTemplate() {
    if (this.ownList) {
      return this.buttonTemplate();
    }
    return html`<select
      id="control"
      part="control"
      ?disabled=${this.isDisabled}
      ?required=${this.required}
      @change=${this.#onChange}
    >
      ${repeat(
        this.choices,
        ([value]) => value,
        ([value, label, disabled]) =>
          html`<option
            .value=${value}
            .textContent=${label}
            ?disabled=${disabled}
            ?selected=${value === this.value}
          ></option>`
      )}
    </select>`;
  }
}

customElements.define("sval-select", SvalSelect);
