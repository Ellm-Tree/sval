/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's dialog for a workspace or group: a name, a colour and an emoji,
 * opened by `SvalNewWorkspace.sys.mjs`, which passes the title and the submit
 * button's label. Creating one and editing one are the same dialog.
 *
 * It answers through `window.arguments[0].result`, which the opener reads once
 * the dialog has closed: `{ action, name, color, desktopStart, transparency,
 * emoji, isolated, autoArchive, lookError }` where `action` is `create`,
 * `pickEmoji`, `openSettings` or `cancel`; `create` is the submit button, whatever its label says. A dialog
 * closed any other way leaves `result` null, which the opener reads as a
 * cancel.
 *
 * An opener that passes `save(fields)` has the submit button wait for it with
 * Save disabled. It answers `{ ok: true }` and the dialog closes, or
 * `{ ok: false, field: "look" }` and the dialog stays open with the colour and
 * emoji as chosen, saying so under the picker, for Save to try again. A
 * `save` that throws leaves the dialog open the same way, with a general line
 * in the same place.
 *
 * The fields are `SvalWorkspaceForm`'s (`workspace-form.js`). A classic
 * script in a chrome document, like `emoji-picker.js`, so the modules come
 * through `ChromeUtils`.
 */

/* import-globals-from workspace-form.js */
/* import-globals-from feed-form.js */

"use strict";

const { SvalLog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLog.sys.mjs"
);
const { pickerTiming } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColorPicker.sys.mjs"
);
const { paintTint } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDialogBox.sys.mjs"
);
const { turnedOnly } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalColor.sys.mjs"
);

const SvalNewWorkspace = {
  /** Formats a message of `sval/panel.ftl`. */
  _text: ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  ).textFrom("sval/panel.ftl"),

  /**
   * What the opener passed in: `{ title, purpose, submitLabel, tintsWindow,
   * blockSurface, name, color, transparency, emoji, isolated, focus,
   * preview, result }`. `preview(fields, done)`, for a workspace the window
   * shows or a group, puts each colour on the window or the group's rows
   * while the dialog is open. `purpose` is
   * what the dialog is for: `new-workspace`, `new-group`, `edit-workspace`
   * or `edit-group`, set on the form as `data-purpose`. `isolated` is absent
   * for a group and for an edit, which offer no choice of jar (isolated
   * workspaces spec §5). `autoArchive`, for an edit of a workspace whose
   * tabs can be archived, is `{ choices: [{ value, label }], value }`: the
   * workspace's own choice, "" following the global one (idle-tab archive
   * spec §5). `focus` is `emoji` when the dialog reopens from the picker, so
   * focus returns to the button that opened it. `save` is the opener's write
   * of the fields, and `lookError` is true when the dialog reopens from the
   * picker with the colour and emoji not saved. `overriddenBy`, for an edit,
   * is the name of the extension whose colours the window or the group
   * shows in place of its own (`SvalExtensionTheme`,
   * `SvalExtensionGroupColors`). `desktop`, for a Workspace on a desktop
   * whose theme Sval takes, is the theme's background, and
   * `desktopStart` the Workspace's start from it on this device; the
   * answer carries `desktopStart` as chosen.
   */
  _args: null,

  /** @type {boolean} Whether `save` is running, so a second submit waits. */
  _saving: false,

  /** @type {boolean} Whether the line under the picker says the look was refused. */
  _lookFailed: false,

  start() {
    this._args = window.arguments?.[0] ?? {};
    // A group's colour section draws a sample of its block with the
    // window's panel rows, which take the panel's stylesheet and Firefox's
    // design tokens it is written in.
    const panel = this._args.tintsWindow
      ? null
      : (window.browsingContext.topChromeWindow?.SvalPanel ?? null);
    if (panel) {
      for (const href of [
        "chrome://global/skin/design-system/tokens-platform.css",
        "chrome://browser/content/sval/sval-panel.css",
      ]) {
        const link = document.createElementNS(
          "http://www.w3.org/1999/xhtml",
          "link"
        );
        link.rel = "stylesheet";
        link.href = href;
        document.head.prepend(link);
      }
    }
    const title = document.getElementById("sval-nw-title");
    title.after(...SvalWorkspaceForm.fields(document));
    // A group's dialog opens with Group or Satellite Feed at its top, and a
    // Satellite Feed's service and fields between Name and Color (feeds
    // spec §4).
    const feedArgs = this._args.feed;
    if (feedArgs) {
      title.after(
        SvalFeedForm.about(document),
        SvalFeedForm.kindSwitch(document)
      );
      const color = document.querySelector(".sval-nw-color");
      color.before(SvalFeedForm.fields(document));
      color.after(
        SvalFeedForm.hideReadToggle(document),
        SvalFeedForm.signInSection(document)
      );
    }
    this._noteOverride();
    this._els = {
      form: document.querySelector(".sval-nw"),
      lookError: document.getElementById("sval-nw-look-error"),
      create: document.querySelector(".sval-nw-create"),
      cancel: document.querySelector(".sval-nw-cancel"),
      isolated: document.querySelector(".sval-nw-isolated"),
      archive: document.querySelector(".sval-nw-archive"),
      archiveChoice: document.querySelector(".sval-nw-archive-choice"),
    };
    if (this._args.autoArchive) {
      const { choices, value } = this._args.autoArchive;
      for (const choice of choices) {
        const option = document.createElement("option");
        option.value = choice.value;
        option.textContent = choice.label;
        this._els.archiveChoice.append(option);
      }
      this._els.archiveChoice.value = value;
      this._els.archive.hidden = false;
    }
    if (typeof this._args.isolated === "boolean") {
      this._els.isolated.hidden = false;
      this._els.isolated.querySelector("sval-checkbox").checked =
        this._args.isolated;
    }
    if (this._args.purpose) {
      this._els.form.dataset.purpose = this._args.purpose;
    }
    if (this._args.title) {
      // `SubDialog` follows `DOMTitleChanged`, so the frame's title follows.
      document.title = this._args.title;
      document.getElementById("sval-nw-title").textContent = this._args.title;
    }
    if (this._args.submitLabel) {
      this._els.create.textContent = this._args.submitLabel;
    }
    this._form = new SvalWorkspaceForm(this._els.form, {
      tintsWindow: this._args.tintsWindow,
      blockSurface: this._args.blockSurface ?? null,
      name: this._args.name ?? "",
      color: this._args.color ?? null,
      transparency: this._args.transparency ?? 0,
      emoji: this._args.emoji ?? "",
      desktop: this._args.desktop ?? null,
      desktopStart: this._args.desktopStart ?? null,
      onChange: (field, done = true) => {
        if (field === "color") {
          // The refusal was of the look chosen before.
          this._showSaveError(null);
          pickerTiming.time("dialog", () => this._syncTint(done));
          pickerTiming.time("window", () =>
            this._args.preview?.(this._fields(), done)
          );
          // The window first: a dialog's flush flushes the window it sits
          // in too.
          pickerTiming.flush(
            "window style and layout",
            window.browsingContext.topChromeWindow.document
          );
          pickerTiming.flush("dialog style and layout", document);
        }
      },
      onPickEmoji: () => this._finish("pickEmoji"),
      onOpenSettings: () => this._finish("openSettings"),
      panel,
    });
    if (this._args.colorLocked) {
      this._lockColor(this._args.colorLocked);
    }
    if (feedArgs) {
      this._namedByUser = !!this._args.name;
      this._form.els.name.addEventListener("input", () => {
        this._namedByUser = true;
      });
      this._feed = new SvalFeedForm(this._els.form, {
        ...feedArgs,
        onChange: () => this._feed && this._syncFeed(),
      });
      this._syncFeed();
    }
    // The card reads the window's colour as it fits the box (`fitFrame`),
    // and the choice is painted over that.
    Promise.resolve(document.mozSubdialogReady).then(() => this._syncTint());
    this._showSaveError(this._args.lookError ? "look" : null);

    this._els.form.addEventListener("submit", event => {
      event.preventDefault();
      this._submit();
    });
    this._els.cancel.addEventListener("click", () => this._finish("cancel"));
    const card = document.querySelector("sval-dialog");
    card.defaultFocus =
      this._args.focus === "emoji" ? this._form.els.emoji : this._form.els.name;
    card.focusDefault();
  },

  /**
   * Follows the Group or Satellite Feed switch: the title, the emoji field,
   * which a Satellite Feed has none of since its row shows the service's
   * glyph, and the name a preset gives the feed until the user types one.
   */
  _syncFeed() {
    const feed = this._feed.isFeed;
    const editing = this._args.purpose?.startsWith("edit-");
    let title;
    if (feed) {
      title = this._text(
        editing ? "panel-edit-feed-title" : "panel-new-feed-title"
      );
    } else {
      title = this._text(
        editing ? "panel-edit-title-group" : "panel-new-group-title"
      );
    }
    document.title = title;
    document.getElementById("sval-nw-title").textContent = title;
    this._form.els.emoji.closest(".sval-dialog-field").hidden = feed;
    this._form.picker.sampleFeed(feed ? this._feed.service : null);
    const suggested = this._feed.suggestedName;
    if (suggested && !this._namedByUser) {
      this._form.els.name.value = suggested;
    }
  },

  /**
   * Says above the colours that an extension's colours show in place of
   * the one chosen here, which is saved all the same.
   */
  _noteOverride() {
    const name = this._args.overriddenBy;
    if (!name) {
      return;
    }
    const note = document.createElementNS("http://www.w3.org/1999/xhtml", "p");
    note.className = "sval-nw-override";
    note.dataset.extension = name;
    note.textContent = this._text(
      this._args.tintsWindow
        ? "panel-form-colors-overridden"
        : "panel-form-color-overridden",
      { extension: name }
    );
    document.querySelector(".sval-nw-color").before(note);
  },

  /**
   * Keeps the colour as it is: the section takes no input, and a veil over
   * it says why when the pointer rests on it.
   *
   * @param {string} why
   */
  _lockColor(why) {
    const section = this._els.form.querySelector(".sval-nw-color");
    for (const child of section.children) {
      child.inert = true;
    }
    section.toggleAttribute("data-locked", true);
    const veil = document.createElement("div");
    veil.className = "sval-nw-color-veil";
    veil.title = why;
    section.append(veil);
  },

  /**
   * Paints a Workspace's card in the window it will get, opaque, with the
   * colours drawn on it, as a dialog over a tinted window is painted
   * (`SvalDialogBox.paintTint`). A group's card keeps the window's look,
   * as every dialog in the window does: its picker draws the group's block.
   *
   * @param {boolean} [done] False while a drag goes on.
   */
  _syncTint(done = true) {
    if (!this._args.tintsWindow) {
      return;
    }
    const { windowColor: color, transparency } = this._form;
    const painted = this._painted;
    // While a drag on the ring goes on, only the gradient's angle changes.
    const turning =
      !done &&
      !!painted &&
      painted.transparency === transparency &&
      turnedOnly(painted.color, color);
    paintTint(document, color, { transparency, turning });
    this._painted = { color, transparency };
  },

  /**
   * Says under the picker that the changes were not saved, or clears it. The
   * line is an alert, so a screen reader reads it when it appears.
   *
   * @param {"look"|"other"|null} failure `look` for a refused colour or
   *   emoji, `other` for any other failure of `save`, null for none.
   */
  _showSaveError(failure) {
    this._lookFailed = failure === "look";
    this._els.lookError.dataset.failure = failure ?? "";
    const message = {
      look: "panel-form-look-not-saved",
      other: "panel-form-not-saved",
    }[failure];
    this._els.lookError.textContent = message ? this._text(message) : "";
  },

  /**
   * @returns {object} What the dialog holds, as the opener reads it.
   */
  _fields() {
    return {
      name: this._form.name,
      color: this._form.color,
      desktopStart: this._form.desktopStart,
      transparency: this._form.transparency,
      emoji: this._feed?.isFeed ? "" : this._form.emoji,
      isolated: this._els.isolated.hidden
        ? undefined
        : this._els.isolated.querySelector("sval-checkbox").checked,
      autoArchive: this._els.archive.hidden
        ? undefined
        : this._els.archiveChoice.value,
      feed: this._feed?.feed ?? null,
    };
  },

  /**
   * Answers and closes the dialog.
   *
   * @param {string} action `create`, `pickEmoji`, `openSettings` or
   *   `cancel`.
   */
  _finish(action) {
    this._args.result = {
      action,
      ...this._fields(),
      lookError: this._lookFailed,
    };
    window.close();
  },

  /**
   * The submit button. A blank name is refused here. Otherwise the opener's
   * `save` runs first when it passed one, and the dialog closes only on
   * success.
   */
  async _submit() {
    if (this._saving) {
      return;
    }
    // Create stays enabled, so a keyboard user can reach it and hear why it
    // did not answer.
    if (!this._form.checkName() || (this._feed && !this._feed.check())) {
      return;
    }
    if (!this._args.save) {
      this._finish("create");
      return;
    }
    const { create } = this._els;
    this._saving = true;
    create.disabled = true;
    this._showSaveError(null);
    let outcome;
    try {
      outcome = await this._args.save(this._fields());
    } catch (err) {
      // Anything but a refused look, such as a failed rename.
      SvalLog.warn(`new workspace: the save failed: ${SvalLog.errorName(err)}`);
      outcome = { ok: false, field: "other" };
    }
    this._saving = false;
    create.disabled = false;
    if (outcome?.ok) {
      this._finish("create");
      return;
    }
    this._showSaveError(outcome?.field === "other" ? "other" : "look");
    // Disabling the focused button dropped focus; Save is where a retry is.
    create.focus();
  },
};

// Not `defer`: a chrome page served as XHTML runs its scripts as the parser
// reaches them, so this script runs before the body exists.
if (document.readyState === "loading") {
  window.addEventListener("DOMContentLoaded", () => SvalNewWorkspace.start(), {
    once: true,
  });
} else {
  SvalNewWorkspace.start();
}
