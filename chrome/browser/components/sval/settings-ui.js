/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The parts every section of Settings drawn by script is built from, so a
 * kind of thing is drawn one way everywhere: icons, an
 * empty list, a notice, a status line with an Undo, a confirmation, an
 * Advanced, an add row, a list's search and filter with its "N of M", field
 * labels, choices, and the redraw that keeps the keyboard's place.
 *
 * `settings-page.mjs` loads this as a classic script before every section's
 * script, which takes it as `window.SvalSettingsUI`.
 */

"use strict";

{
  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    iconURL: "moz-src:///browser/components/sval/SvalIcons.sys.mjs",
  });

  /** How many confirmations the page has asked, for each one's ids. */
  let confirmCount = 0;

  const SvalSettingsUI = {
    /**
     * A `sval-choice` in the segments look of `options`, `value` chosen.
     *
     * @param {object} props As `htmlElement` takes them.
     * @param {Element[]} options Its `sval-choice-option` children.
     * @param {string} value
     * @returns {Element}
     */
    _choice(props, options, value) {
      const choice = htmlElement(
        document,
        "sval-choice",
        { look: "segments", ...props },
        ...options
      );
      choice.value = value;
      return choice;
    },

    /**
     * What a list says while it has nothing in it, in the form every list in
     * settings shares: a title, and one line on how something gets there.
     *
     * @param {string} title
     * @param {string} note
     * @returns {Element}
     */
    _emptyState(title, note) {
      return htmlElement(
        document,
        "div",
        { className: "sval-empty" },
        htmlElement(document, "p", { className: "sval-empty-title" }, title),
        htmlElement(document, "p", { className: "sval-note" }, note)
      );
    },

    /**
     * A notice in a card: a tinted box holding a title and lines, or lines
     * alone. The one way Settings sets a note, a warning or an error apart
     * from the card around it.
     *
     * @param {"note"|"warn"|"error"} tone
     * @param {object} words
     * @param {string} [words.title]
     * @param {...(Node|string)} lines
     * @returns {Element}
     */
    _notice(tone, { title } = {}, ...lines) {
      return htmlElement(
        document,
        "div",
        {
          className: "sval-notice",
          dataset: { tone },
          attrs: { role: tone === "note" ? "note" : "alert" },
        },
        title
          ? htmlElement(
              document,
              "p",
              { className: "sval-notice-title" },
              title
            )
          : null,
        ...lines.map(line =>
          typeof line === "string" ? htmlElement(document, "p", {}, line) : line
        )
      );
    },

    /**
     * A card's status line: where what a change did is said, with its Undo,
     * through `_say`.
     *
     * @param {object} [props] As `htmlElement` takes them, such as its `id`.
     * @returns {Element}
     */
    _statusLine(props = {}) {
      return htmlElement(document, "p", {
        className: "sval-status-line",
        attrs: { role: "status", "aria-live": "polite" },
        ...props,
      });
    },

    /**
     * An Advanced disclosure holding `children` (`sval-advanced`).
     *
     * @param {object} [props] As `htmlElement` takes them: `note`, `label`, `id`.
     * @param {...Node} children
     * @returns {Element}
     */
    _advanced(props = {}, ...children) {
      return htmlElement(document, "sval-advanced", props, ...children);
    },

    /**
     * Opens every Advanced that holds `el`, so that it shows.
     *
     * @param {Element} el
     */
    _openAdvanced(el) {
      customElements.get("sval-advanced").reveal(el);
    },

    /**
     * Shows `dialog`, one of the page's own modal dialogs, and settles with
     * the `data-button` of the answer that closed it, "" for Escape. A click
     * on the dimmed page around it does nothing, as around a window's dialog
     * (`gDialogBox`), so a stray click never answers or throws away what was
     * typed. A press of an answer marked `data-button` closes it with that
     * answer, unless the press's own listener calls `preventDefault`.
     *
     * Every dialog is the body's, outside the categories, so it shows
     * whichever category asked.
     *
     * @param {HTMLDialogElement} dialog
     * @returns {Promise<string>}
     */
    _openModal(dialog) {
      if (dialog.parentElement !== document.body) {
        document.body.append(dialog);
      }
      return new Promise(resolve => {
        const onClick = event => {
          const answer = event.target.closest?.("[data-button]");
          if (
            answer &&
            dialog.contains(answer) &&
            !answer.disabled &&
            !event.defaultPrevented
          ) {
            dialog.close(answer.dataset.button);
          }
        };
        dialog.addEventListener("click", onClick);
        dialog.addEventListener(
          "close",
          () => {
            dialog.removeEventListener("click", onClick);
            resolve(dialog.returnValue);
          },
          { once: true }
        );
        dialog.returnValue = "";
        // The card marks the answer that takes the focus as it draws, for
        // `showModal` to focus, so a card drawn for this asking opens once
        // it has drawn.
        const card = dialog.querySelector("sval-dialog");
        if (!card || card.hasUpdated) {
          dialog.showModal();
          return;
        }
        card.updateComplete.then(() => {
          if (dialog.isConnected && !dialog.open) {
            dialog.showModal();
          }
        });
      });
    },

    /**
     * Asks to confirm one action in a modal dialog, and settles with the
     * answer. Cancel has the focus in a danger dialog, so a stray Enter does
     * nothing that cannot be undone.
     *
     * @param {object} ask
     * @param {string} ask.title A question or a verb phrase.
     * @param {string} [ask.body] One sentence saying what happens.
     * @param {string} ask.ok The confirming button's label: a verb.
     * @param {"default"|"danger"} [ask.tone]
     * @param {string} [ask.icon] The head's tile (`sval-dialog`'s `icon`).
     * @param {string} [ask.state] Which case the dialog asks, as its
     *   `data-state`, for a reader that tells cases apart without reading
     *   their wording.
     * @param {?Node} [ask.details] A well under the body.
     * @param {?string} [ask.extra] A third answer's label, before the
     *   confirming one.
     * @param {?{label: string, checked?: boolean}} [ask.checkbox]
     * @param {?function(Element): boolean} [ask.hold] Sees each press of
     *   the confirming answer, given the dialog, and returns whether the
     *   dialog stays open: a question whose figures are still coming, or
     *   whose subject changed while it was open, does.
     * @returns {Promise<{ok: boolean, extra: boolean, checked: boolean}>}
     *   The answer. Its `dialog` is the dialog, which shows until it
     *   settles, for a question that changes while it is open.
     */
    _confirm({
      title,
      body = "",
      ok,
      tone = "default",
      icon,
      state,
      details = null,
      extra = null,
      checkbox = null,
      hold = null,
    }) {
      const id = `sval-confirm-${++confirmCount}`;
      const box = checkbox
        ? htmlElement(document, "sval-checkbox", {
            id: `${id}-check`,
            checked: !!checkbox.checked,
          })
        : null;
      const button = (answer, label, type) =>
        htmlElement(
          document,
          "sval-button",
          {
            slot: "actions",
            id: `${id}-${answer}`,
            dataset: { button: answer },
            ...(type ? { type } : {}),
          },
          label
        );
      const card = htmlElement(
        document,
        "sval-dialog",
        { tone, ...(icon ? { icon } : {}) },
        htmlElement(
          document,
          "h2",
          { slot: "title", id: `${id}-title` },
          title
        ),
        body
          ? htmlElement(document, "p", { slot: "body", id: `${id}-body` }, body)
          : null,
        details
          ? htmlElement(
              document,
              "div",
              { className: "sval-well", id: `${id}-details` },
              details
            )
          : null,
        box
          ? htmlElement(
              document,
              "label",
              { className: "sval-checkbox-row" },
              box,
              htmlElement(document, "span", {}, checkbox.label)
            )
          : null,
        button("cancel", text("settings-ui-cancel")),
        extra ? button("extra", extra) : null,
        button("ok", ok, tone === "danger" ? "danger" : "primary")
      );
      const dialog = htmlElement(
        document,
        "dialog",
        {
          className: "sval-confirm",
          id,
          dataset: state ? { state } : {},
          attrs: { "aria-labelledby": `${id}-title` },
        },
        card
      );
      if (body || details) {
        dialog.setAttribute(
          "aria-describedby",
          [body && `${id}-body`, details && `${id}-details`]
            .filter(Boolean)
            .join(" ")
        );
      }
      // A question whose answer can't be undone is an alert.
      if (tone === "danger") {
        dialog.setAttribute("role", "alertdialog");
      }
      if (hold) {
        // Before `_openModal`'s listener on the dialog, which closes it
        // unless the press is cancelled.
        dialog
          .querySelector('[data-button="ok"]')
          .addEventListener("click", event => {
            if (hold(dialog)) {
              event.preventDefault();
            }
          });
      }
      const asked = this._openModal(dialog).then(answer => {
        dialog.remove();
        return {
          ok: answer === "ok",
          extra: answer === "extra",
          checked: !!box?.checked,
        };
      });
      asked.dialog = dialog;
      return asked;
    },

    /**
     * A button that is its icon alone, such as a row's Remove, named for
     * what it does and saying so on hover too.
     *
     * @param {string} icon Its name in `SvalIcons`.
     * @param {string} label What it does, with what: "Remove example.com".
     * @param {object} [props] As `htmlElement` takes them, such as `dataset`.
     * @returns {Element}
     */
    _iconButton(icon, label, props = {}) {
      return htmlElement(document, "sval-button", {
        type: "icon",
        size: "small",
        icon: lazy.iconURL(icon),
        attrs: { "aria-label": label },
        title: label,
        ...props,
      });
    },

    /**
     * The row that adds an item to a list: a field under its label, any
     * other inputs the item needs, Add and Cancel, and a line under the row
     * saying what Add will do. Enter adds and Escape cancels, from the
     * field.
     *
     * @param {object} row
     * @param {string} row.id The field's id.
     * @param {string} row.key What the row's controls' `data-sval-key`s
     *   start with, for `_keepFocus`.
     * @param {string} row.label The field's label.
     * @param {string} row.name The row's accessible name: "Add a site".
     * @param {string} [row.placeholder]
     * @param {string} [row.text] What the field holds.
     * @param {boolean} [row.mono] Whether the field's text is code.
     * @param {Array<Element|{label?: string, input: Element}>} [row.inputs]
     *   Other inputs: an element sits after the field, and one in an object
     *   takes a line of its own under the field, under its label if it has
     *   one, which puts Add and Cancel on the row's last line. An input that
     *   labels itself, such as `sval-switch`, comes without one.
     * @param {function(string): {can: boolean, error?: string, words?: string}} row.read
     *   Whether `text` can be added: `error` shows on the field, `words`
     *   under the row.
     * @param {function(string): void} [row.onInput] Keeps the field's text.
     * @param {function(string): void} row.onAdd
     * @param {function(): void} row.onCancel
     * @returns {Element} The row. Its `describe()` reads the field again,
     *   for an input in `inputs` that changes what Add does.
     */
    _addRow({
      id,
      key,
      label,
      name,
      placeholder = "",
      text: held = "",
      mono = true,
      inputs = [],
      read,
      onInput,
      onAdd,
      onCancel,
    }) {
      const input = htmlElement(document, "sval-field", {
        size: "compact",
        mono,
        className: "sval-add-input",
        id,
        placeholder,
        spellcheck: false,
        value: held,
        dataset: { svalKey: key },
      });
      const add = htmlElement(
        document,
        "sval-button",
        {
          type: "primary",
          size: "small",
          dataset: { svalKey: `${key}-add` },
        },
        text("settings-ui-add")
      );
      const cancel = htmlElement(
        document,
        "sval-button",
        { size: "small", dataset: { svalKey: `${key}-cancel` } },
        text("settings-ui-cancel")
      );
      const preview = htmlElement(document, "p", {
        className: "sval-note",
        id: `${id}-preview`,
        attrs: { "aria-live": "polite" },
      });
      input.setAttribute("aria-describedby", preview.id);
      const describe = () => {
        const { can, error = "", words = "" } = read(input.value);
        add.disabled = !can;
        input.error = error;
        preview.textContent = error ? "" : words;
      };
      const submit = () => {
        if (read(input.value).can) {
          onAdd(input.value.trim());
        }
      };
      input.addEventListener("input", () => {
        onInput?.(input.value);
        describe();
      });
      input.addEventListener("keydown", event => {
        if (event.key === "Enter") {
          event.preventDefault();
          submit();
        } else if (event.key === "Escape") {
          event.preventDefault();
          event.stopPropagation();
          onCancel();
        }
      });
      add.addEventListener("click", submit);
      cancel.addEventListener("click", () => onCancel());
      const beside = inputs.filter(each => Element.isInstance(each));
      const lines = inputs.filter(each => !Element.isInstance(each));
      const line = (...children) =>
        htmlElement(
          document,
          "div",
          { className: "sval-add-row-controls" },
          ...children
        );
      const row = htmlElement(
        document,
        "div",
        {
          className: "sval-add-row",
          attrs: { role: "group", "aria-label": name },
        },
        this._fieldLabel(input, label),
        ...(lines.length
          ? [
              line(input, ...beside),
              ...lines.flatMap(each => {
                each.input.id ||= `${id}-${lines.indexOf(each)}`;
                return each.label
                  ? [this._fieldLabel(each.input, each.label), line(each.input)]
                  : [line(each.input)];
              }),
              preview,
              line(add, cancel),
            ]
          : [line(input, ...beside, add, cancel), preview])
      );
      row.toggleAttribute("data-lines", !!lines.length);
      row.describe = describe;
      describe();
      return row;
    },

    /**
     * A list's tools: its search field, a filter, and a button, such as
     * Add, in one row over the list.
     *
     * @param {object} tools
     * @param {{id: string, label: string, value: string, onInput: function(string): void}} tools.search
     *   The search field: `label` is its placeholder and name ("Find a
     *   site").
     * @param {{id: string, label: string, options: Array<[string, string]>, value: string, onChange: function(string): void}} [tools.filter]
     *   The filter: `label` is its visible label, `options` each value and
     *   label.
     * @param {?Element} [tools.button]
     * @returns {Element}
     */
    _listTools({ search, filter, button = null }) {
      const field = htmlElement(document, "sval-field", {
        type: "search",
        size: "compact",
        id: search.id,
        className: "sval-list-search",
        placeholder: search.label,
        spellcheck: false,
        value: search.value,
        dataset: { svalKey: search.id },
        attrs: { "aria-label": search.label },
      });
      field.addEventListener("input", () => search.onInput(field.value));
      let select = null;
      if (filter) {
        select = htmlElement(document, "sval-select", {
          id: filter.id,
          dataset: { svalKey: filter.id },
        });
        select.options = filter.options;
        select.value = filter.value;
        select.addEventListener("change", () => filter.onChange(select.value));
      }
      return htmlElement(
        document,
        "div",
        { className: "sval-list-tools" },
        field,
        select
          ? htmlElement(
              document,
              "span",
              { className: "sval-list-filter" },
              htmlElement(
                document,
                "label",
                { htmlFor: select.id },
                filter.label
              ),
              select
            )
          : null,
        button
      );
    },

    /**
     * Says how many of a list's items show, as "N of M", in `line` while a
     * search or a filter narrows the list, and nothing otherwise (spec
     * §10.8, "Like interactions look alike"). The line is a status line, so
     * a screen reader speaks the count as it changes.
     *
     * @param {Element} line A permanent `role="status"` element under the
     *   list's tools.
     * @param {number} shown
     * @param {number} total
     * @param {boolean} narrowed
     */
    _found(line, shown, total, narrowed) {
      this._say(
        line,
        narrowed ? text("settings-ui-found", { shown, total }) : ""
      );
      line.dataset.shown = narrowed ? shown : "";
      line.dataset.total = narrowed ? total : "";
    },

    /**
     * The visible label above an add row's field, which also names it.
     *
     * @param {Element} input The `sval-field`, with its id set.
     * @param {string} label
     * @returns {HTMLLabelElement}
     */
    _fieldLabel(input, label) {
      return htmlElement(
        document,
        "label",
        { className: "sval-field-label", htmlFor: input.id },
        label
      );
    },

    /**
     * @param {string} name An icon in `icons/`.
     * @param {string} [extra] Another class.
     * @returns {Element} The icon, drawn in the element's text colour.
     */
    _glyph(name, extra = "") {
      return htmlElement(document, "span", {
        className: `sval-glyph sval-glyph-${name} ${extra}`.trim(),
        attrs: { "aria-hidden": "true" },
      });
    },

    /**
     * Writes `words` into `el` only when it differs. This page redraws after
     * every pass Sval runs, and rewriting identical text costs a paint (see
     * `SvalPanel.drawIndicator`).
     *
     * @param {Element} el
     * @param {string} words
     */
    _setText(el, words) {
      if (el.textContent !== words) {
        el.textContent = words;
      }
    },

    /**
     * Puts a done line's words, and an Undo when there is one, in a card's
     * one status line. The line is always in the page, and its contents
     * change only when the words do, so a screen reader speaks each message
     * once, however often the card redraws.
     *
     * @param {Element} line A permanent `role="status"` element.
     * @param {string} words Nothing, to empty it.
     * @param {?Function} [onUndo] What Undo does, or null for no Undo.
     * @param {string} [key] The Undo's `data-sval-key`.
     */
    _say(line, words, onUndo = null, key = "") {
      const said = JSON.stringify([words, !!onUndo]);
      if (line.dataset.said !== said) {
        line.dataset.said = said;
        line.replaceChildren();
        if (words) {
          line.append(htmlElement(document, "span", {}, words));
        }
        if (words && onUndo) {
          line.append(
            htmlElement(
              document,
              "sval-button",
              {
                type: "quiet",
                size: "small",
                dataset: { svalKey: key },
              },
              text("settings-ui-undo")
            )
          );
        }
      }
      const undo = line.querySelector("sval-button");
      if (undo) {
        undo.onclick = onUndo;
      }
    },

    /**
     * Redraws part of a card and keeps the keyboard's place in it. The
     * control that had focus is found again by its `data-sval-key`, with a
     * field's caret where it was. When the redraw took that control away,
     * focus goes to the first of `next` it drew that can take focus: the
     * control a change names for that case, such as its Undo or the row that
     * took the removed one's place. `next` applies too when focus had
     * already fallen to the page, since a store's notification can redraw,
     * and take the control away, before the change that caused it redraws.
     *
     * A change that removes the row it was made from passes `take`: `next`
     * then gets focus wherever focus was. Pressing a control does not always
     * focus it: VoiceOver presses without moving focus, and on macOS a click
     * leaves a button or a switch unfocused, so the press can come from a
     * row while focus is still on the page's search field.
     *
     * @param {Element} container Holds everything `draw` replaces.
     * @param {Function} draw
     * @param {?(string|string[])} [next] Keys to fall back on, in order.
     * @param {boolean} [take] Whether `next` takes focus from anywhere.
     */
    _keepFocus(container, draw, next = null, take = false) {
      const active = document.activeElement;
      const held = active && container.contains(active) ? active : null;
      const lost =
        !active ||
        active === document.body ||
        active === document.documentElement;
      const key = held?.dataset.svalKey;
      const caret =
        held?.localName === "sval-field" &&
        typeof held.selectionStart === "number"
          ? held.selectionStart
          : null;

      draw();

      const find = k => {
        const found =
          k && container.querySelector(`[data-sval-key="${CSS.escape(k)}"]`);
        return found && !found.disabled ? found : null;
      };
      const again = find(key);
      if (again) {
        again.focus();
        if (caret !== null) {
          again.setSelectionRange(caret, caret);
        }
        return;
      }
      if (take || lost || (held && !held.isConnected)) {
        [next ?? []].flat().map(find).find(Boolean)?.focus();
      }
    },

    /**
     * Chooses `value` in the `sval-choice` of `name`, and nothing when `value`
     * matches no option.
     *
     * @param {string} name The group's `name`.
     * @param {?string} value
     */
    _selectRadio(name, value) {
      const group = document.querySelector(`sval-choice[name="${name}"]`);
      if (group) {
        group.value = value;
      }
    },

    /**
     * Calls `pick` with each value a user chooses in the `sval-choice` of
     * `name`.
     *
     * @param {string} name The group's `name`.
     * @param {function(string): void} pick
     */
    _onChoice(name, pick) {
      const group = document.querySelector(`sval-choice[name="${name}"]`);
      group.addEventListener("change", () => pick(group.value));
    },

    /**
     * Switches a group on or off, so a change in flight is not followed by a
     * second one that would finish out of order.
     *
     * @param {string} name The group's `name`.
     * @param {boolean} disabled
     */
    _disableRadios(name, disabled) {
      const group = document.querySelector(`sval-choice[name="${name}"]`);
      if (group) {
        group.disabled = disabled;
      }
    },

    /**
     * The head of a category, or of a page a category shows in place of its
     * own contents, such as a site's: Back to the category, for a page, then
     * the title wearing its picture, so every page has one head. `_showSubPage` hides the category's head while the
     * page shows.
     *
     * @param {object} head
     * @param {string} head.id What its parts' ids start with: Back is
     *   `${id}-back` and the title `${id}-title`.
     * @param {string} [head.back] The category's title, which Back names,
     *   for a page of a category's.
     * @param {function(): void} head.onBack
     * @param {string} [head.title]
     * @param {string} [head.icon] The title's picture's address; the
     *   title's `--sval-pane-icon` holds it.
     * @returns {Element} The head. Its title is where focus lands as the
     *   page opens, and Tab skips it.
     */
    _subPageHead({ id, back = "", onBack, title = "", icon = "" }) {
      let backButton = null;
      if (back) {
        backButton = this._iconButton(
          "back",
          text("settings-ui-back", { category: back }),
          {
            className: "sval-settings-back",
            id: `${id}-back`,
            size: "default",
          }
        );
        backButton.addEventListener("click", () => onBack());
      }
      const heading = htmlElement(
        document,
        "h1",
        { className: "sval-pane-title", id: `${id}-title`, tabIndex: -1 },
        title
      );
      if (icon) {
        heading.style.setProperty("--sval-pane-icon", `url("${icon}")`);
      }
      return htmlElement(
        document,
        "header",
        {
          className: back
            ? "sval-pane-head sval-sub-page-head"
            : "sval-pane-head",
        },
        backButton,
        heading
      );
    },

    /**
     * Shows or hides `page`, which a `_subPageHead` heads, in place of its
     * category's contents. While it shows, the category's own head is
     * hidden (`data-sub-page`).
     *
     * @param {Element} page
     * @param {boolean} shown
     */
    _showSubPage(page, shown) {
      page.hidden = !shown;
      page
        .closest(".sval-settings-pane")
        ?.toggleAttribute("data-sub-page", shown);
    },
  };

  window.SvalSettingsUI = SvalSettingsUI;
}
