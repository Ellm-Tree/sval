/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import {
  html,
  ifDefined,
  live,
} from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";
import { SvalFormControl } from "chrome://browser/content/sval/elements/sval-form-control.mjs";

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/common.ftl");

/** The looks a choice is drawn in (`sval-choice.css`). */
const LOOKS = new Set(["segments", "cards", "tiles", "list"]);

/**
 * Sval's choice of one among a few: a radio group of `sval-choice-option`
 * children, drawn in one of four looks.
 *
 * - `segments`: one track of equal segments, the chosen one filled.
 * - `cards`: a bordered card per option, with its radio, its label, a line
 *   on what it does and a picture of it.
 * - `tiles`: the cards side by side, each with its picture over its radio
 *   and label.
 * - `list`: a radio and its label per row.
 *
 * Each option holds a native radio in its own shadow root, which takes the
 * focus, Space, the click and the accessible state. Radios in separate
 * trees make separate groups, so the group keeps one Tab stop on its
 * chosen option and moves the choice with the arrow keys itself, checking
 * each option it passes as native radios do
 * (`HTMLInputElement::PostHandleEvent`), and as Firefox's
 * `SelectControlBaseElement` does.
 *
 * `value` is the chosen option's value. Setting it fires nothing, and a
 * value no option holds leaves every option unchosen. A user's pick fires
 * `input` and `change` from the group.
 *
 * Attributes, besides `SvalFormControl`'s:
 * - `look`: `segments`, `cards`, `tiles` or `list` (the default).
 * - `value`: the first choice, unless an option is `checked`.
 */
export class SvalChoice extends SvalFormControl {
  static stylesheet = "chrome://browser/content/sval/elements/sval-choice.css";

  static properties = {
    look: { type: String, reflect: true },
    value: { type: String, noAccessor: true },
  };

  static queries = {
    groupEl: "#control",
  };

  #value;
  #seeded = false;

  constructor() {
    super();
    this.look = "list";
    this.addEventListener("keydown", event => this.#onKeydown(event));
    this.addEventListener("sval-choice-pick", event => this.#onPick(event));
  }

  get nativeControl() {
    return this.groupEl;
  }

  get value() {
    return this.#value ?? "";
  }

  set value(value) {
    const old = this.#value;
    this.#value = value == null ? undefined : String(value);
    this.requestUpdate("value", old);
    this.drawNow();
  }

  /**
   * The options, in order: the element's `sval-choice-option` children,
   * upgraded so their properties are their own.
   *
   * @returns {SvalChoiceOption[]}
   */
  get options() {
    const options = [...this.children].filter(
      el => el.localName === "sval-choice-option"
    );
    for (const option of options) {
      customElements.upgrade(option);
    }
    return options;
  }

  /** @returns {?SvalChoiceOption} The chosen option. */
  get selectedOption() {
    return (
      this.options.find(
        option => this.#value !== undefined && option.value === this.#value
      ) ?? null
    );
  }

  /** The options a user can reach, in order. */
  get #reachable() {
    return this.options.filter(option => !option.disabled && !option.hidden);
  }

  /** The option that holds the group's one Tab stop. */
  get #tabStop() {
    const chosen = this.selectedOption;
    if (chosen && !chosen.disabled && !chosen.hidden) {
      return chosen;
    }
    return this.#reachable[0] ?? null;
  }

  connectedCallback() {
    super.connectedCallback();
    // The `value` attribute, or an option's `checked` attribute, is the
    // first choice, unless code chose before the group first connected.
    if (!this.#seeded) {
      this.#seeded = true;
      if (this.#value === undefined && this.hasAttribute("value")) {
        this.#value = this.getAttribute("value");
      }
    }
    // The options show through the group's slot, so the group draws as it
    // connects: a redraw that builds a choice and focuses one of its
    // options in the same task, as `SvalSettingsUI._keepFocus` does, finds
    // it laid out.
    this.requestUpdate();
    this.performUpdate();
  }

  /**
   * Focuses the chosen option's radio, or the first one a user can reach
   * when none is chosen, as Tab into a native radio group does.
   *
   * @param {FocusOptions} [options]
   */
  focus(options) {
    if (this.isConnected) {
      this.performUpdate();
    }
    this.#tabStop?.focus(options);
  }

  formValue() {
    return this.#value ?? null;
  }

  formResetCallback() {
    this.value = this.getAttribute("value") ?? undefined;
  }

  /**
   * A required group with nothing chosen is missing its value. Its message
   * points at the radio that holds the Tab stop.
   */
  syncForm() {
    let invalid = null;
    if (this.required && !this.selectedOption) {
      invalid = {
        flags: { valueMissing: true },
        message: text("elements-choice-missing"),
        anchor: this.#tabStop?.radio,
      };
    }
    this.setFormState(this.formValue(), invalid);
  }

  willUpdate(changes) {
    super.willUpdate?.(changes);
    if (this.#value === undefined) {
      const seeded = this.options.find(option => option.defaultChecked);
      if (seeded) {
        this.#value = seeded.value;
      }
    }
  }

  updated(changes) {
    super.updated(changes);
    if (this.label) {
      this.groupEl.ariaLabelledByElements = [
        this.renderRoot.getElementById("label"),
      ];
    }
    this.#syncOptions();
  }

  /** Hands each option its state: chosen, its look, its Tab stop. */
  #syncOptions() {
    const look = LOOKS.has(this.look) ? this.look : "list";
    const tabStop = this.#tabStop;
    const disabled = this.isDisabled;
    for (const option of this.options) {
      option.checked =
        this.#value !== undefined && option.value === this.#value;
      // A tile is a card laid out by the group's tokens.
      option.look = look === "tiles" ? "cards" : look;
      option.groupDisabled = disabled;
      option.tabStop = option === tabStop;
    }
  }

  /**
   * An option's radio was checked by a user: the group takes its value and
   * says so, as a native radio's `input` and `change` do.
   *
   * @param {Event} event
   */
  #onPick(event) {
    event.stopPropagation();
    const option = event.target;
    if (this.isDisabled || option.value === this.#value) {
      this.#syncOptions();
      return;
    }
    this.value = option.value;
    this.dispatchEvent(new Event("input", { bubbles: true, composed: true }));
    this.commit();
  }

  /**
   * The arrow keys move the choice to the next option a user can reach,
   * around the ends, and check it. Right is forward and Left back, swapped
   * in a right-to-left page.
   *
   * @param {KeyboardEvent} event
   */
  #onKeydown(event) {
    if (
      event.defaultPrevented ||
      event.altKey ||
      event.ctrlKey ||
      event.metaKey ||
      event.target.parentElement !== this
    ) {
      return;
    }
    const rtl = this.matches(":dir(rtl)");
    let step = 0;
    switch (event.key) {
      case "ArrowDown":
        step = 1;
        break;
      case "ArrowUp":
        step = -1;
        break;
      case "ArrowRight":
        step = rtl ? -1 : 1;
        break;
      case "ArrowLeft":
        step = rtl ? 1 : -1;
        break;
      default:
        return;
    }
    // The radio would otherwise look for the next radio of its own group,
    // which holds it alone.
    event.preventDefault();
    const reachable = this.#reachable;
    if (!reachable.length || this.isDisabled) {
      return;
    }
    const at = reachable.indexOf(event.target);
    const next =
      reachable[(at + step + reachable.length) % reachable.length] ??
      reachable[0];
    next.focus({ focusVisible: true });
    next.radio?.click();
  }

  /** Re-reads the options after one is added, removed or changed. */
  #onSlotChange() {
    this.requestUpdate();
  }

  labelTemplate() {
    if (!this.label) {
      return super.labelTemplate();
    }
    // The base sets the `labelled` state. Its `<label>` would name nothing
    // here, as a group is not labelable, so the group names itself by the
    // label's id in `updated`.
    super.labelTemplate();
    return html`<span id="label" part="label">${this.label}</span>`;
  }

  controlTemplate() {
    return html`<div
      id="control"
      part="control"
      role="radiogroup"
      aria-disabled=${ifDefined(this.isDisabled ? "true" : undefined)}
      aria-required=${ifDefined(this.required ? "true" : undefined)}
    >
      <slot @slotchange=${this.#onSlotChange}></slot>
    </div>`;
  }
}

/**
 * One option of a `sval-choice`. Its text is its label, or its `label`
 * attribute when it has no text. Slots take the rest:
 * - `description`: a line on what it does, which describes its radio.
 * - `icon`: a picture before the label, in place of the `icon` attribute's.
 * - `preview`: a picture after the words, in the `cards` look.
 * - `extra`: controls that belong to the option, under it and outside its
 *   label, as a control inside a label would be the label's own control.
 *
 * Attributes: `value`, `label`, `description`, `icon` (an icon's URL,
 * drawn in the label's colour, as `sval-button`'s), `disabled`, and
 * `checked`, which chooses it when its group has no value.
 */
export class SvalChoiceOption extends MozLitElement {
  static properties = {
    value: { type: String, noAccessor: true },
    label: { type: String },
    description: { type: String },
    icon: { type: String },
    disabled: { type: Boolean, reflect: true },
    look: { type: String, reflect: true },
    described: { type: Boolean, state: true },
    checked: { type: Boolean, attribute: false },
    groupDisabled: { type: Boolean, attribute: false },
    tabStop: { type: Boolean, attribute: false },
  };

  static queries = {
    radio: "#radio",
  };

  #internals;

  constructor() {
    super();
    this.#internals = this.attachInternals();
    this.disabled = false;
    this.checked = false;
    this.groupDisabled = false;
    this.tabStop = false;
    this.described = false;
  }

  /**
   * The option's value is its `value` attribute, set at once, so a selector
   * finds an option by its value as soon as code gives it one.
   *
   * @returns {string}
   */
  get value() {
    return this.getAttribute("value") ?? "";
  }

  set value(value) {
    const old = this.value;
    const next = value == null ? "" : String(value);
    if (next !== old) {
      this.setAttribute("value", next);
    }
    this.requestUpdate("value", old);
  }

  get defaultChecked() {
    return this.hasAttribute("checked");
  }

  /** @returns {?SvalChoice} The group the option belongs to. */
  get group() {
    const holder = this.parentElement;
    return holder?.localName === "sval-choice" ? holder : null;
  }

  connectedCallback() {
    super.connectedCallback();
    // Drawn at once, as its group is, so its radio can take the focus.
    this.requestUpdate();
    this.performUpdate();
  }

  focus(options) {
    if (this.isConnected) {
      this.performUpdate();
    }
    this.radio?.focus(options);
  }

  click() {
    if (this.isConnected) {
      this.performUpdate();
    }
    this.radio?.click();
  }

  updated(changes) {
    super.updated(changes);
    if (this.checked) {
      this.#internals.states.add("checked");
    } else {
      this.#internals.states.delete("checked");
    }
    if (this.disabled || this.groupDisabled) {
      this.#internals.states.add("disabled");
    } else {
      this.#internals.states.delete("disabled");
    }
    if (this.described || this.description) {
      this.#internals.states.add("described");
    } else {
      this.#internals.states.delete("described");
    }
    // The group reads its options' values and states when it draws.
    if (
      changes.has("value") ||
      changes.has("disabled") ||
      changes.has("hidden")
    ) {
      this.group?.requestUpdate();
    }
  }

  #onDescriptionChange(event) {
    this.described = !!event.target.assignedNodes().length;
  }

  #onChange(event) {
    event.stopPropagation();
    this.dispatchEvent(new Event("sval-choice-pick", { bubbles: true }));
  }

  render() {
    const disabled = this.disabled || this.groupDisabled;
    return html`
      <link
        rel="stylesheet"
        href="chrome://browser/content/sval/elements/sval-choice-option.css"
      />
      <label id="option" part="option">
        <input
          id="radio"
          part="radio"
          type="radio"
          tabindex=${this.tabStop ? 0 : -1}
          .checked=${live(this.checked)}
          ?disabled=${disabled}
          aria-labelledby="label"
          aria-describedby=${ifDefined(
            this.described || this.description ? "description" : undefined
          )}
          @change=${this.#onChange}
          @input=${event => event.stopPropagation()}
        />
        <slot name="icon"
          >${this.icon
            ? html`<img
                class="icon"
                part="icon"
                src=${this.icon}
                role="presentation"
              />`
            : null}</slot
        >
        <span class="words" part="words">
          <span id="label" part="label"><slot>${this.label}</slot></span>
          <span id="description" part="description"
            ><slot name="description" @slotchange=${this.#onDescriptionChange}
              >${this.description}</slot
            ></span
          >
        </span>
        <slot name="preview"></slot>
      </label>
      <slot name="extra"></slot>
    `;
  }
}

customElements.define("sval-choice", SvalChoice);
customElements.define("sval-choice-option", SvalChoiceOption);
