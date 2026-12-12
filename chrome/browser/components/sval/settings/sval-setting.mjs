/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import {
  Directive,
  directive,
  html,
  ifDefined,
  noChange,
  nothing,
  repeat,
  staticHtml,
  unsafeStatic,
} from "chrome://global/content/vendor/lit.all.mjs";
import { MozLitElement } from "chrome://global/content/lit-utils.mjs";
import { textOf } from "chrome://browser/content/sval/settings/settings-text.mjs";

/** @import { Setting } from "chrome://global/content/preferences/Setting.mjs" */

const { KEY_CAP_MARK } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
);

/**
 * A row's words with each key they name (`markedCaps`) as a key cap.
 *
 * @param {string} words
 * @returns {string|Array}
 */
function withKeyCaps(words) {
  if (!words?.includes(KEY_CAP_MARK)) {
    return words;
  }
  return words
    .split(KEY_CAP_MARK)
    .map((part, i) =>
      i % 2 ? html`<kbd class="sval-keycap">${part}</kbd>` : part
    );
}

const { iconURL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
);

/**
 * How each control a setting's config names is drawn. A config names
 * Firefox's controls (`moz-*`) or Sval's; each name here draws one of Sval's
 * elements, so one kind of setting looks the same in every section.
 *
 * - `place`: `end`, the control at the row's end beside its words; `below`,
 *   under them, for a control that needs the row's width; `action`, a button
 *   that is the row; `box`, a row a press on which opens a dialog, a page or
 *   a link; `item`, a row of a list; `list`, a list of rows; `group`, a
 *   heading over nested settings; `notice`, a heading and a message; `part`,
 *   one of Sval's own controls that is no setting, such as a list with its
 *   tools, which the config gives as its `part` element.
 * - `tag`: the element drawn.
 * - `option`: the element each of its options is.
 *
 * A name not here is drawn as the element it names, as Firefox draws it,
 * with its own words.
 *
 * Each kind of setting has one drawing, wherever it shows:
 * - on or off is a `sval-switch` at the row's end;
 * - one of a few is a `sval-choice`: in the `segments` look for up to four
 *   options of a word or two each, in the `cards` look for options that
 *   each need a line of their own, and in the `tiles` look for a picture
 *   of each, as Firefox's visual pickers draw theirs;
 * - one of more, or of longer options, is a `sval-select` at the row's end;
 * - a list of things is a `sval-list` of `sval-row`s, which the user
 *   reorders where its config's `type` is `reorderable-list`;
 * - an action is a `sval-button`, and a way to another page a `sval-link`.
 */
const KINDS = new Map([
  ["switch", { tag: "sval-switch", place: "end", checkable: true }],
  ["moz-checkbox", { tag: "sval-switch", place: "end", checkable: true }],
  ["moz-toggle", { tag: "sval-switch", place: "end", checkable: true }],
  ["sval-switch", { tag: "sval-switch", place: "end", checkable: true }],
  ["sval-checkbox", { tag: "sval-switch", place: "end", checkable: true }],
  ["moz-select", { tag: "sval-select", place: "end", option: "option" }],
  ["sval-select", { tag: "sval-select", place: "end", option: "option" }],
  [
    "moz-radio-group",
    { tag: "sval-choice", place: "below", option: "sval-choice-option" },
  ],
  [
    "sval-choice",
    { tag: "sval-choice", place: "below", option: "sval-choice-option" },
  ],
  [
    "moz-visual-picker",
    {
      tag: "sval-choice",
      place: "below",
      option: "sval-choice-option",
      look: "tiles",
    },
  ],
  ["moz-button", { tag: "sval-button", place: "action" }],
  ["sval-button", { tag: "sval-button", place: "action" }],
  ["moz-box-button", { tag: "sval-row", place: "box" }],
  ["moz-box-link", { tag: "sval-row", place: "box", link: true }],
  ["moz-box-item", { tag: "sval-row", place: "item" }],
  ["moz-box-group", { tag: "sval-list", place: "list" }],
  ["moz-input-text", { tag: "sval-field", place: "below" }],
  ["moz-input-search", { tag: "sval-field", place: "below", type: "search" }],
  ["moz-input-url", { tag: "sval-field", place: "below", type: "url" }],
  ["moz-input-email", { tag: "sval-field", place: "below", type: "email" }],
  [
    "moz-input-password",
    { tag: "sval-field", place: "below", type: "password" },
  ],
  ["moz-input-number", { tag: "sval-field", place: "end", type: "number" }],
  ["sval-field", { tag: "sval-field", place: "below" }],
  ["sval-part", { place: "part" }],
  ["moz-fieldset", { place: "group" }],
  ["moz-message-bar", { place: "notice" }],
  ["moz-promo", { place: "notice" }],
]);

/** The names Firefox gives an option of a choice or a select. */
const OPTION_NAMES = new Set([
  "moz-option",
  "moz-radio",
  "moz-visual-picker-item",
  "option",
  "sval-choice-option",
]);

/**
 * Firefox's illustrations, which Settings never draws: its words are its
 * section's or its row's.
 */
const NEVER_DRAWN = new Set(["moz-card"]);

/** A Firefox button's `type`, as `sval-button`'s. */
const BUTTON_TYPES = new Map([
  ["primary", "primary"],
  ["destructive", "danger"],
  ["ghost", "quiet"],
  ["icon", "icon"],
  ["icon ghost", "icon"],
]);

/**
 * Where a child goes in a row: what Firefox puts in a box's `actions` and
 * `actions-start` slots goes at the row's end and before its words.
 */
const ROW_SLOTS = new Map([
  ["actions", "end"],
  ["actions-start", "start"],
]);

/**
 * The words a config carries in `controlAttrs`, which the row draws, so no
 * control draws them a second time.
 */
const WORD_ATTRS = new Set([
  "label",
  "description",
  "heading",
  "message",
  "searchkeywords",
  "data-l10n-attrs",
]);

/**
 * Where a list's option or setting goes, by its `slot`: a list's heading
 * and closing rows, and a row Firefox keeps out of a reorderable list's
 * order, keep their places.
 */
const FIXED_SLOTS = new Set(["header", "footer", "static"]);

/**
 * @param {?string} control A config's `control`.
 * @returns {object} How it is drawn.
 */
export function kindOf(control) {
  return (
    KINDS.get(control ?? "switch") ?? {
      tag: control,
      place: "own",
    }
  );
}

/**
 * Applies a config's `controlAttrs` to the element it is on, as Lit's
 * bindings do: `.name` a property, `?name` a boolean attribute, `class`
 * classes beside the element's own, any other name an attribute. A value
 * seen last time is left alone, so an element's own changes stay.
 */
class AttrsDirective extends Directive {
  #last = {};

  render() {
    return nothing;
  }

  update(part, [attrs, ownWords = false]) {
    const el = part.element;
    for (const [key, value] of Object.entries(attrs)) {
      if (value === this.#last[key] || (!ownWords && WORD_ATTRS.has(key))) {
        continue;
      }
      if (key === "class") {
        // The classes add to those the element is drawn with.
        const words = v =>
          String(v ?? "")
            .split(/\s+/)
            .filter(Boolean);
        el.classList.remove(...words(this.#last[key]));
        el.classList.add(...words(value));
      } else if (key.startsWith("?")) {
        el.toggleAttribute(key.slice(1), !!value);
      } else if (key.startsWith(".")) {
        el[key.slice(1)] = value;
      } else if (value == null) {
        el.removeAttribute(key);
      } else {
        el.setAttribute(key, String(value));
      }
    }
    this.#last = attrs;
    return noChange;
  }
}

const attrsOf = directive(AttrsDirective);

/**
 * One setting: its label, a line under it, and its control, drawn from the
 * setting's config (`SettingControlConfig`) and kept in step with its
 * `Setting` (`Setting.mjs`): the control shows `value`, hides with
 * `visible`, is disabled while the setting is disabled, locked, controlled
 * by an extension that allows no change, or nested under a row that is off;
 * a user's change goes to `userChange`, and a press of a button, a box or a
 * link to `userClick`.
 *
 * The row draws its words itself, from the config's Fluent message or its
 * `controlAttrs` (`settings-text.mjs`), so every kind of control has the same
 * row. Settings nested in the config's `items` follow as rows of their own,
 * indented under this one.
 *
 * Properties:
 * - `config`: the setting's config.
 * - `setting`: its `Setting`.
 * - `getSetting`: finds a nested setting's `Setting` by id.
 * - `parentDisabled`: the row it is nested under is off or disabled.
 */
export class SvalSetting extends MozLitElement {
  static properties = {
    config: { type: Object, attribute: false },
    setting: { type: Object, attribute: false },
    getSetting: { type: Object, attribute: false },
    parentDisabled: { type: Boolean, attribute: false },
    value: { state: true },
  };

  /** @type {?Setting} */
  #watched = null;

  /** The config as the setting gives it for this draw. */
  shown = null;

  constructor() {
    super();
    this.config = null;
    this.setting = null;
    this.getSetting = null;
    this.parentDisabled = false;
    this.addEventListener("change", this.#onChange);
    this.addEventListener("click", this.#onClick);
    this.addEventListener("reorder", this.#onReorder);
  }

  createRenderRoot() {
    return this;
  }

  /**
   * The control a user turns, picks, types in or presses, or what stands
   * for the setting where it has none: its group or its notice.
   */
  get controlEl() {
    return this.querySelector(
      ":scope > .sval-setting-row .sval-setting-control, :scope > :is(.sval-setting-group, .sval-notice[data-place])"
    );
  }

  /** The words the row draws: its label and the line under it. */
  get words() {
    return this.#words(this.shown) ?? { label: "", description: "" };
  }

  focus(options) {
    this.controlEl?.focus(options);
  }

  disconnectedCallback() {
    super.disconnectedCallback();
    this.#watched?.off("change", this.#onSettingChange);
    this.#watched = null;
  }

  connectedCallback() {
    super.connectedCallback();
    if (this.setting && !this.#watched) {
      this.#watch();
    }
  }

  async getUpdateComplete() {
    const result = await super.getUpdateComplete();
    await Promise.all(
      [
        ...this.querySelectorAll(
          ".sval-setting-control, sval-setting, sval-row, sval-list"
        ),
      ].map(el => el.updateComplete)
    );
    return result;
  }

  #onSettingChange = () => {
    this.value = this.setting.value;
    this.requestUpdate();
  };

  #watch() {
    this.#watched?.off("change", this.#onSettingChange);
    this.#watched = this.setting;
    this.setting?.on("change", this.#onSettingChange);
    this.value = this.setting?.value;
  }

  /**
   * @param {?object} config
   * @returns {?object} The words of `config`, or null while Fluent formats
   *   them.
   */
  #words(config) {
    return config ? textOf(this.ownerDocument, config, this.#redraw) : null;
  }

  #redraw = () => this.requestUpdate();

  /** The extension controlling the setting, if it controls it. */
  get #extension() {
    const info = this.setting?.controllingExtensionInfo;
    return info?.id && info?.name ? info : null;
  }

  /** Whether the setting can't be changed here. */
  get disabled() {
    return !!(
      this.parentDisabled ||
      this.setting?.disabled ||
      this.setting?.locked ||
      (this.#extension && !this.#extension.allowControl)
    );
  }

  willUpdate(changes) {
    super.willUpdate(changes);
    if (changes.has("setting") && this.setting !== this.#watched) {
      this.#watch();
    }
    if (!this.setting) {
      throw new Error(`No setting "${this.config?.id}"`);
    }
    // A setting may give its config its options or its words as it draws.
    this.shown = this.setting.getControlConfig(this.config);
    this.id = `sval-setting-${this.shown.id}`;
    this.dataset.settingId = this.shown.id;
    if (this.shown.subcategory) {
      this.dataset.subcategory = this.shown.subcategory;
    }
    const hidden = !this.setting.visible || NEVER_DRAWN.has(this.shown.control);
    if (hidden !== this.hidden) {
      this.hidden = hidden;
      this.dispatchEvent(new Event("visibility-change", { bubbles: true }));
    }
    const words = this.#words(this.shown);
    this.dataset.searchKeywords = [
      this.shown.controlAttrs?.searchkeywords,
      words?.attrs.searchkeywords,
    ]
      .filter(Boolean)
      .join(" ");
  }

  updated() {
    const control = this.controlEl;
    if (!control) {
      return;
    }
    const kind = kindOf(this.shown.control);
    if (kind.checkable || control.constructor.activatedProperty) {
      control[control.constructor.activatedProperty ?? "checked"] =
        !!this.value;
    } else if (kind.option) {
      control.value = this.value == null ? "" : String(this.value);
    } else if ("checked" in control) {
      control.checked = this.value;
    } else if ("pressed" in control) {
      control.pressed = this.value;
    } else if ("value" in control && kind.place !== "action") {
      control.value = this.value ?? "";
    }
    control.requestUpdate?.();
  }

  /**
   * The element `event` reached that this row drew for its setting: the
   * nearest one up from the event's target that names this row as its
   * control.
   *
   * @param {Event} event
   * @returns {?Element}
   */
  #ownTarget(event) {
    for (let el = event.target; el && el !== this; el = el.parentElement) {
      if (el.control === this) {
        return el;
      }
    }
    return null;
  }

  /**
   * A user changed a control's value.
   *
   * @param {Event} event
   */
  #onChange(event) {
    const el = this.#ownTarget(event);
    if (!el || el !== event.target) {
      return;
    }
    this.setting.userChange(this.#valueOf(el));
  }

  /**
   * The value a control holds as its setting reads it: whether a switch is
   * on, the chosen option's value as its config gives it, a folder, or a
   * field's text.
   *
   * @param {Element} el
   * @returns {any}
   */
  #valueOf(el) {
    if (el.constructor.activatedProperty) {
      return el[el.constructor.activatedProperty];
    }
    if (el.localName === "moz-input-folder") {
      return el.folder;
    }
    if (el === this.controlEl && kindOf(this.shown.control).option) {
      const option = (this.shown.options ?? []).find(
        opt => String(this.#optionValue(opt)) === el.value
      );
      return option ? this.#optionValue(option) : el.value;
    }
    return "value" in el ? el.value : null;
  }

  #optionValue(option) {
    return option.value ?? option.controlAttrs?.value;
  }

  /**
   * A user pressed a button, a box or a link this row drew.
   *
   * @param {MouseEvent} event
   */
  #onClick(event) {
    const el = this.#ownTarget(event);
    if (
      !el ||
      el.disabled ||
      el.matches(
        ".sval-setting-control:is(sval-switch, sval-choice, sval-select, sval-field)"
      )
    ) {
      return;
    }
    if (el.localName === "sval-row" && el.hasAttribute("clickable")) {
      // The row's own control does what the row does, so a press on the
      // row presses it, and a press on it is handled once.
      const end = el.querySelector(":scope > .sval-setting-box-end");
      if (end && !event.composedPath().includes(end)) {
        end.click();
        return;
      }
    }
    if (el.dataset.href) {
      event.preventDefault();
      window.browsingContext.topChromeWindow?.openTrustedLinkIn(
        el.dataset.href,
        "tab"
      );
    }
    this.setting.userClick(event);
  }

  #onReorder(event) {
    if (this.#ownTarget(event) === event.target) {
      this.setting.userReorder(event);
    }
  }

  /**
   * The address a link names: its `href`, or the support page its
   * `support-page` names under Sval's support address.
   *
   * @param {object} config
   * @returns {?string}
   */
  #hrefOf(config) {
    const attrs = config.controlAttrs ?? {};
    if (attrs.href) {
      return attrs.href;
    }
    if (config.supportPage) {
      return (
        Services.urlFormatter.formatURLPref("app.support.baseURL") +
        config.supportPage
      );
    }
    return null;
  }

  /**
   * The `supportPage` link after a row's line, as Firefox draws it.
   *
   * @param {object} config
   */
  supportLinkTemplate(config) {
    if (!config.supportPage || kindOf(config.control).link) {
      return nothing;
    }
    return html` <a
      is="moz-support-link"
      class="sval-setting-support"
      support-page=${config.supportPage}
    ></a>`;
  }

  /**
   * A row's words: its label, a line under it and its support link.
   *
   * @param {object} config
   * @param {object} [how]
   * @param {string} [how.labelFor] The control's id, for a label that
   *   names and presses it.
   * @param {string} [how.idBase] What the label's and the line's ids start
   *   with.
   */
  wordsTemplate(config, { labelFor, idBase } = {}) {
    const words = this.#words(config);
    if (!words) {
      return nothing;
    }
    let label = nothing;
    if (words.label && labelFor) {
      label = html`<label
        class="sval-setting-label"
        id=${ifDefined(idBase && `${idBase}-label`)}
        for=${labelFor}
        >${withKeyCaps(words.label)}</label
      >`;
    } else if (words.label) {
      label = html`<span
        class="sval-setting-label"
        id=${ifDefined(idBase && `${idBase}-label`)}
        >${withKeyCaps(words.label)}</span
      >`;
    }
    const description =
      words.description || config.supportPage
        ? html`<span
            class="sval-setting-description"
            id=${ifDefined(idBase && `${idBase}-description`)}
            >${withKeyCaps(words.description)}${this.supportLinkTemplate(
              config
            )}</span
          >`
        : nothing;
    if (label === nothing && description === nothing) {
      return nothing;
    }
    return html`<div class="sval-setting-text">${label}${description}</div>`;
  }

  /**
   * Settings nested under this one, or under one of its options, as rows
   * of their own.
   *
   * @param {object[]} items Their configs.
   * @param {object} how
   * @param {boolean} how.off Whether what they are nested under is off.
   * @param {string} [how.slot]
   */
  nestedTemplate(items, { off, slot } = {}) {
    if (!items?.length) {
      return nothing;
    }
    return html`<div class="sval-setting-nested" slot=${ifDefined(slot)}>
      ${repeat(
        items,
        item => item.key ?? item.id,
        item => this.itemTemplate(item, off)
      )}
    </div>`;
  }

  /**
   * One nested setting, by its config.
   *
   * @param {object} item
   * @param {boolean} off Whether the row it is nested under is off.
   * @param {string} [slot]
   * @param {boolean} [fixed] Whether it keeps its place in a reorderable
   *   list.
   */
  itemTemplate(item, off, slot, fixed = false) {
    return html`<sval-setting
      .config=${item}
      .setting=${this.getSetting(item.id)}
      .getSetting=${this.getSetting}
      .parentDisabled=${!!off}
      slot=${ifDefined(slot)}
      ?fixed=${fixed}
    ></sval-setting>`;
  }

  /**
   * The children of a row or an own element: its nested settings and its
   * options, each drawn as its own kind.
   *
   * @param {object} config
   * @param {object} [how]
   * @param {boolean} [how.inRow] Whether they go in a row's slots.
   */
  childrenTemplate(config, { inRow = false } = {}) {
    const off = this.disabled;
    if (config.items?.length) {
      return repeat(
        config.items,
        item => item.key ?? item.id,
        item =>
          this.itemTemplate(
            item,
            off,
            inRow ? (ROW_SLOTS.get(item.slot) ?? item.slot) : item.slot
          )
      );
    }
    return repeat(
      (config.options ?? []).filter(opt => !opt.hidden),
      (opt, i) => opt.key ?? opt.id ?? i,
      opt => this.childTemplate(opt, { inRow })
    );
  }

  /**
   * One option that is an element of its own: a button in a row, a row in
   * a list, a link.
   *
   * @param {object} opt
   * @param {object} how
   * @param {boolean} [how.inRow] Whether it goes in a row's slots.
   * @param {boolean} [how.fixed] Whether a row keeps its place in a
   *   reorderable list.
   */
  childTemplate(opt, { inRow = false, fixed = false } = {}) {
    const control = opt.control ?? "div";
    const kind = kindOf(control);
    const slot = inRow ? (ROW_SLOTS.get(opt.slot) ?? opt.slot) : opt.slot;
    if (kind.place === "item" || kind.place === "box") {
      return this.rowTemplate(opt, kind, { slot, fixed });
    }
    if (kind.place === "action") {
      return this.buttonTemplate(opt, { slot });
    }
    if (kind.place === "list") {
      return this.listTemplate(opt, { slot });
    }
    if (control === "a" && opt.controlAttrs?.is === "moz-support-link") {
      return html`<a
        is="moz-support-link"
        slot=${ifDefined(slot)}
        support-page=${ifDefined(opt.supportPage)}
        data-l10n-id=${ifDefined(opt.l10nId)}
        data-l10n-args=${ifDefined(
          opt.l10nArgs && JSON.stringify(opt.l10nArgs)
        )}
        .control=${this}
      ></a>`;
    }
    const tag = unsafeStatic(kind.tag);
    return staticHtml`<${tag}
      id=${ifDefined(opt.id)}
      slot=${ifDefined(slot)}
      data-l10n-id=${ifDefined(opt.l10nId)}
      data-l10n-args=${ifDefined(opt.l10nArgs && JSON.stringify(opt.l10nArgs))}
      .iconSrc=${opt.iconSrc}
      .supportPage=${opt.supportPage}
      .value=${opt.value}
      .control=${this}
      .setting=${this.setting}
      ${attrsOf(opt.controlAttrs ?? {})}
    >${this.childrenTemplate(opt)}</${tag}>`;
  }

  /**
   * A button: a pill holding its label, or its icon alone.
   *
   * @param {object} config
   * @param {object} [how]
   * @param {string} [how.slot]
   * @param {boolean} [how.control] Whether it is the setting's control.
   */
  buttonTemplate(config, { slot, control = false } = {}) {
    const words = this.#words(config) ?? { label: "", attrs: {} };
    const attrs = config.controlAttrs ?? {};
    const iconOnly = !!config.iconSrc && !words.label;
    return html`<sval-button
      class=${control ? "sval-setting-control" : "sval-setting-button"}
      id=${ifDefined(attrs.id ?? config.id)}
      slot=${ifDefined(slot)}
      type=${BUTTON_TYPES.get(attrs.type) ?? (iconOnly ? "icon" : "secondary")}
      size=${ifDefined(control ? undefined : "small")}
      .icon=${config.iconSrc}
      .label=${words.label || ""}
      aria-label=${ifDefined(
        words.attrs["aria-label"] ?? (iconOnly ? words.attrs.title : undefined)
      )}
      title=${ifDefined(words.attrs.title ?? words.attrs.tooltiptext)}
      ?disabled=${this.disabled || !!config.disabled}
      .control=${this}
      ${attrsOf({ ...attrs, type: undefined, id: undefined })}
    ></sval-button>`;
  }

  /**
   * A row: its words, and its children at its end. A row a press on which
   * opens something is clickable and ends in the control that opens it.
   * Firefox's icon shows only in a row outside a box. A `logoSrc`, the logo
   * of the service a row of Sval's leads to, shows in any row.
   *
   * @param {object} config
   * @param {object} kind How it is drawn (`KINDS`).
   * @param {object} [how]
   * @param {string} [how.slot]
   * @param {boolean} [how.control] Whether it is the setting's control.
   * @param {boolean} [how.fixed] Whether it keeps its place in a
   *   reorderable list.
   */
  rowTemplate(config, kind, { slot, control = false, fixed = false } = {}) {
    const words = this.#words(config) ?? { label: "", description: "" };
    const box = kind.place === "box";
    const href = kind.link ? this.#hrefOf(config) : null;
    const attrs = config.controlAttrs ?? {};
    const start = [];
    const end = [];
    for (const child of [config.items ?? [], config.options ?? []].flat()) {
      (ROW_SLOTS.get(child.slot) === "start" ? start : end).push(child);
    }
    // The row places each child itself, before its words or at its end,
    // so a child keeps no `slot` of Firefox's, which the row has none of.
    const childTemplate = child =>
      child.id && this.getSetting(child.id) && !child.control?.startsWith?.("a")
        ? this.itemTemplate(child, this.disabled)
        : this.childTemplate({ ...child, slot: undefined });
    return html`<sval-row
      class=${[
        control ? "sval-setting-control" : "",
        box ? "sval-setting-box" : "sval-setting-item",
      ].join(" ")}
      id=${ifDefined(attrs.id ?? config.id)}
      slot=${ifDefined(slot)}
      ?clickable=${box && !this.disabled}
      ?disabled=${box && this.disabled}
      ?fixed=${fixed}
      .label=${words.label}
      data-href=${ifDefined(href ?? undefined)}
      .control=${this}
      ${attrsOf({ ...attrs, id: undefined, type: undefined })}
    >
      ${start.map(childTemplate)}
      ${config.iconSrc && !box
        ? html`<img class="sval-setting-icon" src=${config.iconSrc} alt="" />`
        : nothing}
      ${config.logoSrc
        ? html`<img class="sval-setting-icon" src=${config.logoSrc} alt="" />`
        : nothing}
      <div class="sval-setting-text">
        ${words.label
          ? html`<span class="sval-setting-label">${words.label}</span>`
          : nothing}
        ${words.description
          ? html`<span class="sval-setting-description"
              >${words.description}</span
            >`
          : nothing}
      </div>
      ${end.length
        ? html`<div class="sval-setting-row-end" slot="end">
            ${end.map(childTemplate)}
          </div>`
        : nothing}
      ${box
        ? html`<sval-button
            class="sval-setting-box-end"
            slot="end"
            type="icon"
            size="small"
            .icon=${iconURL(kind.link ? "open-external" : "next")}
            aria-label=${words.label}
            ?disabled=${this.disabled}
            data-href=${ifDefined(href ?? undefined)}
            .control=${this}
          ></sval-button>`
        : nothing}
    </sval-row>`;
  }

  /**
   * A list: its header rows, its rows, its footer rows. In a reorderable
   * list the rows between move, and a move goes to the setting's
   * `userReorder`.
   *
   * @param {object} config
   * @param {object} [how]
   * @param {string} [how.slot]
   * @param {boolean} [how.control] Whether it is the setting's control.
   */
  listTemplate(config, { slot, control = false } = {}) {
    const attrs = config.controlAttrs ?? {};
    const options = (config.options ?? []).filter(opt => !opt.hidden);
    const ordered = [
      ...options.filter(opt => opt.slot === "header"),
      ...options.filter(opt => opt.slot !== "header" && opt.slot !== "footer"),
      ...options.filter(opt => opt.slot === "footer"),
    ];
    const items = config.items ?? [];
    return html`<sval-list
      class=${control
        ? "sval-setting-control sval-setting-list"
        : "sval-setting-list"}
      id=${ifDefined(attrs.id ?? config.id)}
      slot=${ifDefined(slot)}
      ?reorderable=${attrs.type === "reorderable-list" && !this.disabled}
      .control=${this}
    >
      ${repeat(
        items,
        item => item.key ?? item.id,
        item =>
          this.itemTemplate(
            item,
            this.disabled,
            undefined,
            FIXED_SLOTS.has(item.slot)
          )
      )}
      ${repeat(
        ordered,
        (opt, i) => opt.key ?? opt.id ?? i,
        opt =>
          this.childTemplate(
            { ...opt, slot: undefined },
            { fixed: FIXED_SLOTS.has(opt.slot) }
          )
      )}
    </sval-list>`;
  }

  /**
   * A control of Firefox's that Sval has no element for, drawn as the
   * element its config names, with the words its config gives it.
   *
   * @param {object} config
   */
  ownTemplate(config) {
    const tag = unsafeStatic(config.control);
    return staticHtml`<${tag}
      class="sval-setting-control"
      id=${ifDefined(config.id)}
      data-l10n-id=${ifDefined(config.l10nId)}
      data-l10n-args=${ifDefined(
        config.l10nArgs && JSON.stringify(config.l10nArgs)
      )}
      .iconSrc=${config.iconSrc}
      .supportPage=${config.supportPage}
      .setting=${this.setting}
      .control=${this}
      .config=${config}
      .parentDisabled=${this.parentDisabled}
      ?disabled=${this.disabled}
      ${attrsOf(config.controlAttrs ?? {}, true)}
    >${this.childrenTemplate(config)}</${tag}>`;
  }

  /**
   * The options of a choice or a select, as their elements.
   *
   * @param {object} kind How the choice is drawn (`KINDS`).
   * @param {object[]} options Their configs.
   */
  optionsTemplate(kind, options) {
    const off = this.disabled;
    return repeat(
      options.filter(
        opt => !opt.hidden && (!opt.control || OPTION_NAMES.has(opt.control))
      ),
      opt => opt.key ?? this.#optionValue(opt),
      opt => {
        const words = this.#words(opt) ?? { label: "", description: "" };
        const value = String(this.#optionValue(opt) ?? "");
        if (kind.option === "option") {
          return html`<option
            value=${value}
            ?disabled=${!!opt.disabled}
            icon=${ifDefined(opt.iconSrc)}
          >
            ${words.label}
          </option>`;
        }
        const chosen = String(this.value) === value;
        // No text between the tags: any would be the option's label, in
        // place of `label`.
        const nested = opt.items?.length
          ? this.nestedTemplate(opt.items, {
              off: off || !chosen,
              slot: "extra",
            })
          : nothing;
        // A picture is the option's `preview` element, drawn by the code
        // that declared it, or its image.
        let picture = opt.preview ?? nothing;
        if (!opt.preview && opt.controlAttrs?.imagesrc) {
          picture = html`<img
            class="sval-setting-preview"
            slot="preview"
            src=${opt.controlAttrs.imagesrc}
            alt=""
          />`;
        }
        return html`<sval-choice-option
          value=${value}
          ?disabled=${!!opt.disabled}
          .label=${words.label}
          .description=${words.description}
          id=${ifDefined(opt.id ?? opt.controlAttrs?.id)}
          >${picture}${nested}</sval-choice-option
        >`;
      }
    );
  }

  /**
   * The control itself, drawn as its kind.
   *
   * @param {object} kind (`KINDS`)
   */
  controlTemplate(kind) {
    const config = this.shown;
    const attrs = config.controlAttrs ?? {};
    const id = attrs.id ?? config.id;
    const words = this.#words(config) ?? { label: "", attrs: {} };
    const labelled = words.label ? `${this.id}-label` : undefined;
    const described = words.description ? `${this.id}-description` : undefined;
    if (kind.place === "action") {
      return this.buttonTemplate(config, { control: true });
    }
    if (kind.place === "box" || kind.place === "item") {
      return this.rowTemplate(config, kind, { control: true });
    }
    if (kind.place === "list") {
      return this.listTemplate(config, { control: true });
    }
    if (kind.place === "own") {
      return this.ownTemplate(config);
    }
    const tag = unsafeStatic(kind.tag);
    return staticHtml`<${tag}
      class="sval-setting-control"
      id=${id}
      type=${ifDefined(kind.type ?? (kind.tag === "sval-field" ? attrs.type : undefined))}
      look=${ifDefined(kind.look ?? attrs.look)}
      placeholder=${ifDefined(words.attrs.placeholder)}
      ?disabled=${this.disabled}
      aria-labelledby=${ifDefined(kind.checkable ? undefined : labelled)}
      aria-label=${ifDefined(labelled ? undefined : words.attrs["aria-label"])}
      aria-describedby=${ifDefined(described)}
      .control=${this}
      ${attrsOf({ ...attrs, id: undefined, type: undefined })}
    >${kind.option ? this.optionsTemplate(kind, config.options ?? []) : nothing}</${tag}>`;
  }

  /** Whether settings nested under the control are off: it is off. */
  get #nestedOff() {
    const kind = kindOf(this.shown.control);
    return this.disabled || (kind.checkable && !this.value);
  }

  /** What the extension controlling the setting says, and its button. */
  extensionTemplate() {
    const info = this.#extension;
    if (!info) {
      return nothing;
    }
    const words = this.#words({
      l10nId: info.l10nId,
      l10nArgs: { name: info.name },
    });
    return html`<div class="sval-notice" data-tone="note" role="status">
      <span class="sval-setting-description"
        >${words?.label ?? ""}${info.supportPage
          ? html` <a
              is="moz-support-link"
              support-page=${info.supportPage}
            ></a>`
          : nothing}</span
      >
      ${info.mayDisable
        ? html`<sval-button
            size="small"
            data-l10n-id="disable-extension"
            @click=${() => this.setting.disableControllingExtension()}
          ></sval-button>`
        : nothing}
    </div>`;
  }

  noticeTemplate() {
    const config = this.shown;
    const attrs = config.controlAttrs ?? {};
    const words = this.#words(config) ?? { label: "", description: "" };
    return html`<div
      class="sval-setting-row sval-notice"
      id=${config.controlAttrs?.id ?? config.id}
      data-place="notice"
      data-tone=${attrs.type === "error" || attrs.type === "warning"
        ? "warn"
        : "note"}
      role=${attrs.type === "error" || attrs.type === "warning"
        ? "alert"
        : "status"}
    >
      <div class="sval-setting-text">
        ${words.label
          ? html`<span class="sval-setting-label">${words.label}</span>`
          : nothing}
        ${words.description
          ? html`<span class="sval-setting-description"
              >${words.description}${this.supportLinkTemplate(config)}</span
            >`
          : nothing}
      </div>
      ${this.childrenTemplate(config, { inRow: false })}
      ${attrs.dismissable != null
        ? html`<sval-button
            class="sval-setting-dismiss"
            type="icon"
            size="small"
            .icon=${iconURL("close")}
            data-l10n-id="close-button"
            @click=${event => this.setting.messageBarDismiss(event)}
          ></sval-button>`
        : nothing}
    </div>`;
  }

  render() {
    if (!this.shown || this.hidden) {
      return nothing;
    }
    const config = this.shown;
    const kind = kindOf(config.control);
    if (kind.place === "notice") {
      return this.noticeTemplate();
    }
    if (kind.place === "part") {
      return html`<div class="sval-setting-part">${config.part}</div>`;
    }
    if (kind.place === "group") {
      const words = this.#words(config) ?? { label: "", description: "" };
      return html`<div
        class="sval-setting-group"
        id=${config.controlAttrs?.id ?? config.id}
        role="group"
        aria-labelledby=${ifDefined(
          words.label ? `${this.id}-label` : undefined
        )}
      >
        ${words.label
          ? html`<h3 class="sval-setting-group-label" id=${`${this.id}-label`}>
              ${words.label}
            </h3>`
          : nothing}
        ${words.description
          ? html`<p class="sval-setting-description">
              ${words.description}${this.supportLinkTemplate(config)}
            </p>`
          : nothing}
        ${repeat(
          config.items ?? [],
          item => item.key ?? item.id,
          item => this.itemTemplate(item, this.disabled)
        )}
      </div>`;
    }
    const attrs = config.controlAttrs ?? {};
    const drawsOwnWords = ["action", "box", "item", "list", "own"].includes(
      kind.place
    );
    const controlId = attrs.id ?? config.id;
    return html`${this.extensionTemplate()}
      <div class="sval-setting-row" data-place=${kind.place}>
        ${config.logoSrc && !drawsOwnWords
          ? html`<img class="sval-setting-icon" src=${config.logoSrc} alt="" />`
          : nothing}
        ${drawsOwnWords
          ? nothing
          : this.wordsTemplate(config, {
              labelFor:
                kind.checkable ||
                kind.tag === "sval-field" ||
                kind.tag === "sval-select"
                  ? controlId
                  : undefined,
              idBase: this.id,
            })}
        ${this.controlTemplate(kind)}
      </div>
      ${["item", "box", "list", "own"].includes(kind.place) ||
      kind.option === "sval-choice-option"
        ? nothing
        : this.nestedTemplate(config.items, { off: this.#nestedOff })}`;
  }
}

customElements.define("sval-setting", SvalSetting);
