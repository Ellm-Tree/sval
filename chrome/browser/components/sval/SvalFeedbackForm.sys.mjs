/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Send Feedback form (feedback spec §2, §4, §5): a popover out of the
 * feedback button at the end of the workspace panel's footer, one per
 * window. It is not modal. Esc, a click outside it or the button again close
 * it and keep the draft (the message, the email, the ticks and the context)
 * in this process until Sval quits; Cancel drops the draft.
 *
 * It is one of Sval's popovers (`SvalPopover`), growing sideways from the
 * button with the popovers' stem (`SvalStem`) and wearing their fill, edge
 * and backdrop. Its body is Sval's dialog card (`sval-dialog`), its answers
 * `sval-button`s.
 *
 * The report is `SvalFeedback`'s: built once as the form opens, viewed and
 * posted as built (spec §4).
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { iconURL } from "moz-src:///browser/components/sval/SvalIcons.sys.mjs";
import { SvalPopover } from "moz-src:///browser/components/sval/SvalPopover.sys.mjs";
import {
  onLanguageChange,
  textFrom,
} from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/feedback.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  DownloadUtils: "resource://gre/modules/DownloadUtils.sys.mjs",
  MIN_DESCRIPTION: "moz-src:///browser/components/sval/SvalFeedback.sys.mjs",
  SvalFeedback: "moz-src:///browser/components/sval/SvalFeedback.sys.mjs",
  crashTime: "moz-src:///browser/components/sval/SvalFeedback.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  slides: "moz-src:///browser/components/sval/SvalSlide.sys.mjs",
});

/** The footer's feedback button (`sval-panel.js`). */
export const FEEDBACK_BUTTON_CLASS = "sval-feedback-button";

/** @returns {string} What a report button says (spec §2). */
export function sendReportLabel() {
  return text("feedback-send-report");
}

/** @returns {string} What a report button says once the form has sent. */
export function reportSentLabel() {
  return text("feedback-report-sent");
}

const POPOVER_CLASS = "sval-feedback";
/** The popover's id, which tests and `sval-feedback.css` find it by. */
export const FEEDBACK_PANEL_ID = "sval-feedback-panel";

/**
 * What the form says for each way a send can fail (spec §5), as messages of
 * `sval/feedback.ftl`. A body takes the server's answer as `$status`.
 */
const FAILURES = {
  unreachable: {
    title: "feedback-unreachable-title",
    body: "feedback-unreachable-body",
  },
  offline: {
    title: "feedback-offline-title",
    body: "feedback-offline-body",
  },
  server: {
    title: "feedback-server-title",
    body: "feedback-server-body",
    // No answer within a minute of connecting has no status to give.
    bodyWithoutStatus: "feedback-server-body-no-status",
  },
  rejected: {
    title: "feedback-rejected-title",
    body: "feedback-rejected-body",
    bodyWithoutStatus: "feedback-rejected-body-no-status",
  },
};

const COLLECT_FAILURE = {
  title: "feedback-collect-title",
  body: "feedback-collect-body",
};

/**
 * The draft, kept across closes and windows until Sval quits (spec §2), or
 * null once Cancel or a send has ended it. `ticks` holds the boxes the user
 * changed, by part id; every other part keeps its default.
 *
 * @type {{ message: string, email: string, context: string|null,
 *   ticks: Map<string, boolean> }|null}
 */
let draft = null;

/** Per window, its form once built. */
const forms = new WeakMap();

function bytes(size) {
  return lazy.DownloadUtils.convertByteUnits(size).join(" ");
}

/**
 * @param {Document} doc
 * @param {string} className
 * @param {string} label
 * @param {Function} onClick
 * @param {object} [attrs] The `sval-button`'s attributes: its `type`,
 *   `size` or `icon`.
 * @returns {Element} an `sval-button`.
 */
function button(doc, className, label, onClick, attrs = {}) {
  const node = htmlElement(doc, "sval-button", { className, attrs }, label);
  node.addEventListener("click", onClick);
  return node;
}

/**
 * The window's feedback button, while its panel draws one.
 *
 * @param {Window} win
 * @returns {Element|null}
 */
function buttonIn(win) {
  return (
    win.document?.querySelector(
      `#sval-panel-container:not([hidden]) .${FEEDBACK_BUTTON_CLASS}`
    ) ?? null
  );
}

/**
 * The window the form opens in: `win`, or, for a window with no panel (a
 * Peek), the most recent one with a panel.
 *
 * @param {Window} win
 * @returns {Window|null}
 */
function windowFor(win) {
  if (buttonIn(win)) {
    return win;
  }
  return lazy.BrowserWindowTracker.orderedWindows.find(buttonIn) ?? null;
}

/**
 * Brings a slid-away panel back, so the popover can grow from its button.
 *
 * @param {Window} win
 * @returns {Promise<void>} settled once the panel is in place.
 */
function showPanel(win) {
  const container = win.document.getElementById("sval-panel-container");
  if (!container?.hasAttribute("sval-collapsed")) {
    return Promise.resolve();
  }
  const shown = lazy.slides(container)
    ? new Promise(resolve => {
        const done = event => {
          if (
            event.target === container &&
            event.propertyName === "transform"
          ) {
            container.removeEventListener("transitionend", done);
            resolve();
          }
        };
        container.addEventListener("transitionend", done);
      })
    : Promise.resolve();
  win.SvalPanel.toggleVisible();
  return shown;
}

/** One window's popover. */
class FeedbackForm {
  constructor(win) {
    this.win = win;
    this.doc = win.document;
    /** `"form"`, `"view"`, `"sending"`, `"sent"` or `"failed"`. */
    this.state = "form";
    this.report = null;
    /** The `collect` whose answer the form is waiting for. */
    this.collecting = null;
    /** Whether the last `collect` threw, which leaves no report to send. */
    this.collectFailed = false;
    this.failure = null;
    this.reference = "";
    this.sending = null;
    /** Resolves the open that showed the form, with whether it sent. */
    this.settle = null;
    /** Whether View shows a part in place of the list. */
    this.viewing = false;
    /** Whether the form held the focus as its popover began to hide. */
    this.hadFocus = false;
    this.build();
  }

  get open() {
    return this.popover.isOpen();
  }

  build() {
    const { doc } = this;
    const root = htmlElement(doc, "div", { className: POPOVER_CLASS });

    const box = htmlElement(doc, "sval-dialog", {
      className: "sval-feedback-box",
    });
    const title = htmlElement(doc, "h2", {
      className: "sval-feedback-title",
      attrs: { slot: "title" },
    });
    title.id = "sval-feedback-title";
    const context = htmlElement(doc, "p", {
      className: "sval-feedback-context",
      attrs: { slot: "body" },
    });

    const message = htmlElement(doc, "sval-field", {
      className: "sval-feedback-message",
      multiline: true,
    });
    message.addEventListener("input", () => {
      this.keep();
      this.drawSend();
    });
    const email = htmlElement(doc, "sval-field", {
      className: "sval-feedback-email",
    });
    email.type = "email";
    email.addEventListener("input", () => this.keep());
    const replyTitle = htmlElement(doc, "p", {
      className: "sval-feedback-reply-title",
    });
    const replyBody = htmlElement(doc, "p", {
      className: "sval-feedback-reply-body",
    });
    const reply = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-reply" },
      htmlElement(doc, "span", { className: "sval-feedback-reply-icon" }),
      htmlElement(doc, "div", {}, replyTitle, replyBody)
    );
    const note = htmlElement(doc, "p", { className: "sval-feedback-note" });
    const left = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-left" },
      message,
      email,
      reply,
      note
    );

    const listTitle = htmlElement(doc, "span", {
      className: "sval-feedback-list-title",
    });
    const listMeta = htmlElement(doc, "span", {
      className: "sval-feedback-list-meta",
    });
    const list = htmlElement(doc, "div", { className: "sval-feedback-list" });
    list.setAttribute("role", "list");
    const listing = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-listing" },
      htmlElement(
        doc,
        "div",
        { className: "sval-feedback-list-head" },
        listTitle,
        listMeta
      ),
      list
    );
    const viewer = htmlElement(doc, "div", {
      className: "sval-feedback-viewer",
    });
    viewer.hidden = true;
    const right = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-right" },
      listing,
      viewer
    );
    const grid = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-grid" },
      left,
      right
    );

    const failure = htmlElement(doc, "div", {
      className: "sval-feedback-failure",
    });
    failure.setAttribute("role", "alert");
    failure.hidden = true;

    const thanks = htmlElement(doc, "p", {
      className: "sval-feedback-thanks",
    });
    const reference = htmlElement(doc, "p", {
      className: "sval-feedback-reference",
    });
    const sent = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-sent" },
      thanks,
      reference
    );
    sent.hidden = true;

    const answer = { slot: "actions" };
    const cancel = button(
      doc,
      "sval-feedback-action",
      "",
      () => this.cancel(),
      { ...answer, "data-button": "cancel" }
    );
    const send = button(
      doc,
      "sval-feedback-action sval-feedback-send",
      "",
      () => this.send(),
      { ...answer, type: "primary" }
    );
    const close = button(doc, "sval-feedback-action", "", () => this.close(), {
      ...answer,
      type: "primary",
    });

    box.append(title, context, grid, sent, failure, cancel, send, close);
    root.append(box);
    root.addEventListener("keydown", event => this.onKey(event));
    this.popover = SvalPopover.create(doc, {
      name: FEEDBACK_PANEL_ID,
      labelledBy: "sval-feedback-title",
      // The card keeps the room inside its edge.
      className: "panel-no-padding",
      // An arrow panel's default flip shrinks a popover that reaches past
      // the screen (`nsMenuPopupFrame::FlipOrResize`), cutting off its
      // content; a slide moves it whole (`nsMenuPopupFrame::SlideOrResize`).
      attributes: { flip: "slide", orient: "vertical" },
      stem: {},
      onShown: () => {
        if (this.state === "form" || this.state === "failed") {
          this.els.message.focus();
        }
      },
      onHidden: () => this.closed(),
    });
    this.popover.popup.append(root);
    // The popup moves the focus out of itself as it hides, before
    // `popuphidden`, so whether the form held it is read here.
    this.popover.popup.addEventListener("popuphiding", event => {
      if (event.target === this.popover.popup) {
        this.hadFocus = root.contains(doc.activeElement);
      }
    });
    // Until the card first draws, its shadow root has no slots, so nothing
    // in it is laid out or can take the focus `show` gives the message in
    // this same task. Lit would draw it on a later microtask.
    box.performUpdate();

    this.root = root;
    this.els = {
      box,
      context,
      message,
      email,
      left,
      grid,
      listing,
      listMeta,
      list,
      viewer,
      failure,
      sent,
      reference,
      cancel,
      send,
      close,
    };
    // The form is kept for its window, so its fixed words follow Sval's
    // language; what was typed stays in its fields.
    const label = () => {
      title.textContent = text("feedback-title");
      message.placeholder = text("feedback-message-placeholder");
      message.setAttribute("aria-label", text("feedback-message-label"));
      email.placeholder = text("feedback-email");
      email.setAttribute("aria-label", text("feedback-email"));
      replyTitle.textContent = text("feedback-reply-title");
      replyBody.textContent = text("feedback-reply-body");
      note.textContent = text("feedback-privacy-note");
      listTitle.textContent = text("feedback-list-title");
      list.setAttribute("aria-label", text("feedback-list-title"));
      thanks.textContent = text("feedback-thanks");
      cancel.textContent = text("feedback-cancel");
      close.textContent = text("feedback-close");
    };
    label();
    onLanguageChange(this.win, () => {
      label();
      this.draw();
    });
  }

  /**
   * Shows the form, from the draft when there is one.
   *
   * @param {string|null} context
   * @returns {Promise<boolean>} whether this opening sent a report, settled
   *   when the form closes or sends.
   */
  show(context) {
    this.settle?.(false);
    const settled = new Promise(resolve => {
      this.settle = resolve;
    });
    const wasOpen = this.open;
    if (!wasOpen) {
      draft ??= { message: "", email: "", context: null, ticks: new Map() };
      if (context) {
        draft.context = context;
      }
      this.els.message.value = draft.message;
      this.els.email.value = draft.email;
      this.openFrom(buttonIn(this.win));
    } else if (context && draft) {
      draft.context = context;
    }
    // Built as the form opens (spec §4), and again when a Send Report…
    // brings another context to an open form. A send under way or done
    // keeps the report it posted.
    const busy = this.state === "sending" || this.state === "sent";
    if (
      !busy &&
      (!wasOpen || this.report?.context !== (draft?.context ?? null))
    ) {
      this.collect();
    }
    this.draw();
    if (wasOpen && (this.state === "form" || this.state === "failed")) {
      this.els.message.focus();
    }
    return settled;
  }

  /**
   * Opens the popover out of `anchor`, on the side of it away from the
   * window's edge the panel stands at, its foot level with the button's.
   *
   * @param {Element} anchor The footer's feedback button.
   */
  openFrom(anchor) {
    const { popup } = this.popover;
    const container = this.doc.getElementById("sval-panel-container");
    const panel = container.getBoundingClientRect();
    const width = this.doc.documentElement.getBoundingClientRect().width;
    const right = panel.left + panel.width / 2 > width / 2;
    popup.setAttribute("sval-stem-side", right ? "left" : "right");
    this.popover.openFrom(
      anchor,
      right ? "bottomleft bottomright" : "bottomright bottomleft"
    );
  }

  /** Back to an empty form, once a report has been sent. */
  reset() {
    this.state = "form";
    this.report = null;
    this.failure = null;
    this.reference = "";
  }

  /** Builds the report for the draft's context (spec §4). */
  collect() {
    const context = draft?.context ?? null;
    this.report = null;
    this.collectFailed = false;
    const collecting = lazy.SvalFeedback.collect(context ? { context } : {});
    this.collecting = collecting;
    collecting.then(
      report => {
        if (this.collecting === collecting) {
          this.collecting = null;
          this.report = report;
          this.draw();
        }
      },
      err => {
        lazy.SvalLog.error(
          `feedback: the report could not be built: ${lazy.SvalLog.errorName(err)}`
        );
        if (this.collecting === collecting) {
          this.collecting = null;
          this.collectFailed = true;
          this.draw();
        }
      }
    );
  }

  /** Writes the form's fields back to the draft. */
  keep() {
    if (draft) {
      draft.message = this.els.message.value;
      draft.email = this.els.email.value;
    }
  }

  ticked(part) {
    if (part.locked) {
      return true;
    }
    if (part.sent || part.tooLarge) {
      return false;
    }
    return draft?.ticks.get(part.id) ?? part.checked;
  }

  /** @returns {Set<string>} the ids of the parts that will be sent. */
  checked() {
    return new Set(
      (this.report?.parts ?? [])
        .filter(part => this.ticked(part))
        .map(part => part.id)
    );
  }

  draw() {
    const { els, state } = this;
    const sending = state === "sending";
    const sent = state === "sent";
    this.root.dataset.state = state;
    els.context.textContent = draft?.context ?? "";
    els.context.hidden = sent || !draft?.context;
    els.grid.hidden = sent;
    els.sent.hidden = !sent;
    els.left.inert = sending;
    els.listing.inert = sending;
    els.viewer.inert = sending;
    els.cancel.hidden = sent;
    els.send.hidden = sent;
    els.close.hidden = !sent;
    const sendLabels = {
      sending: "feedback-sending",
      failed: "feedback-send-again",
    };
    els.send.textContent = text(sendLabels[state] ?? "feedback-send");
    els.send.busy = sending;
    els.reference.textContent = sent
      ? text("feedback-reference", { reference: String(this.reference) })
      : "";
    this.drawFailure();
    this.drawList();
    this.drawSend();
  }

  drawSend() {
    const { message, send } = this.els;
    send.disabled =
      this.state === "sending" ||
      !this.report ||
      message.value.trim().length < lazy.MIN_DESCRIPTION;
  }

  drawFailure() {
    const { failure } = this.els;
    const shown = this.collectFailed
      ? COLLECT_FAILURE
      : this.state === "failed" && FAILURES[this.failure?.cause];
    failure.hidden = !shown;
    if (!shown) {
      delete failure.dataset.cause;
      failure.replaceChildren();
      return;
    }
    failure.dataset.cause = this.collectFailed ? "collect" : this.failure.cause;
    const status = this.collectFailed ? null : this.failure.status;
    const body =
      status || !shown.bodyWithoutStatus
        ? text(shown.body, { status: String(status) })
        : text(shown.bodyWithoutStatus);
    const { doc } = this;
    failure.replaceChildren(
      htmlElement(doc, "span", { className: "sval-feedback-failure-icon" }),
      htmlElement(
        doc,
        "div",
        { className: "sval-feedback-failure-text" },
        htmlElement(
          doc,
          "p",
          { className: "sval-feedback-failure-title" },
          text(shown.title)
        ),
        htmlElement(doc, "p", { className: "sval-feedback-failure-body" }, body)
      )
    );
    if (this.collectFailed) {
      failure.append(
        button(
          doc,
          "sval-feedback-action sval-feedback-retry",
          text("feedback-try-again"),
          () => {
            this.collect();
            this.draw();
          },
          { size: "small" }
        )
      );
    }
  }

  drawList() {
    const { list, listMeta } = this.els;
    const { doc, report } = this;
    if (!report) {
      list.replaceChildren();
      listMeta.textContent = "";
      return;
    }
    const checked = this.checked();
    const count = checked.size;
    listMeta.textContent = text("feedback-list-meta", {
      count,
      size: bytes(lazy.SvalFeedback.totalSize(report, checked)),
    });
    const focused = doc.activeElement?.closest?.(".sval-feedback-row");
    const focusedId = focused?.dataset.part;
    const focusedView =
      doc.activeElement?.classList.contains("sval-feedback-view");
    list.replaceChildren(
      ...report.parts.map(part => this.drawRow(part, checked.has(part.id)))
    );
    if (focusedId) {
      const row = list.querySelector(`[data-part="${CSS.escape(focusedId)}"]`);
      row
        ?.querySelector(
          focusedView ? ".sval-feedback-view" : ".sval-feedback-tick"
        )
        ?.focus();
    }
  }

  drawRow(part, ticked) {
    const { doc } = this;
    const row = htmlElement(doc, "div", { className: "sval-feedback-row" });
    row.setAttribute("role", "listitem");
    row.dataset.part = part.id;
    row.toggleAttribute("too-large", !!part.tooLarge);
    const titleId = `sval-feedback-part-${CSS.escape(part.id)}`;

    let tick;
    if (part.locked || part.sent) {
      tick = htmlElement(doc, "span", {
        className: "sval-feedback-tick-space",
      });
    } else {
      tick = htmlElement(doc, "sval-checkbox", {
        className: "sval-feedback-tick",
      });
      tick.checked = ticked;
      tick.disabled = !!part.tooLarge;
      tick.setAttribute("aria-labelledby", titleId);
      tick.addEventListener("change", () => {
        draft?.ticks.set(part.id, tick.checked);
        this.drawList();
      });
    }

    const title = htmlElement(
      doc,
      "span",
      { className: "sval-feedback-part-title" },
      part.title
    );
    title.id = titleId;
    const titleRow = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-part-head" },
      title
    );
    if (part.locked) {
      titleRow.append(
        htmlElement(
          doc,
          "span",
          { className: "sval-feedback-tag" },
          text("feedback-tag-always")
        )
      );
    } else if (part.sent) {
      titleRow.append(
        htmlElement(
          doc,
          "span",
          { className: "sval-feedback-tag sval-feedback-tag-sent" },
          text("feedback-tag-sent")
        )
      );
    }
    const words = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-part-text" },
      titleRow,
      htmlElement(
        doc,
        "p",
        { className: "sval-feedback-part-description" },
        part.description
      )
    );
    if (part.tooLarge) {
      words.append(
        htmlElement(
          doc,
          "p",
          { className: "sval-feedback-part-note" },
          text("feedback-too-large")
        )
      );
    } else if (ticked && part.warning) {
      words.append(
        htmlElement(
          doc,
          "p",
          { className: "sval-feedback-part-warning" },
          part.warning
        )
      );
    }
    const view = button(
      doc,
      "sval-feedback-view",
      text("feedback-view"),
      () => this.view(part),
      { size: "small" }
    );
    view.setAttribute("aria-describedby", titleId);
    row.append(
      tick,
      words,
      htmlElement(
        doc,
        "span",
        { className: "sval-feedback-part-size" },
        bytes(part.size)
      ),
      view
    );
    return row;
  }

  /**
   * View: the part as it will be sent, in place of the list (spec §4).
   *
   * @param {object} part
   */
  async view(part) {
    let shown;
    try {
      shown = await part.view();
    } catch (err) {
      lazy.SvalLog.error(
        `feedback: a part could not be viewed: ${lazy.SvalLog.errorName(err)}`
      );
      return;
    }
    if (!this.open || this.report?.parts.includes(part) !== true) {
      return;
    }
    const { doc } = this;
    const { viewer, listing } = this.els;
    const back = button(
      doc,
      "sval-feedback-back",
      text("feedback-back"),
      () => this.back(),
      { size: "small", icon: iconURL("previous") }
    );
    const meta = text(
      part.tooLarge ? "feedback-view-meta-too-large" : "feedback-view-meta",
      { size: bytes(part.size) }
    );
    const head = htmlElement(
      doc,
      "div",
      { className: "sval-feedback-viewer-head" },
      back,
      htmlElement(
        doc,
        "div",
        { className: "sval-feedback-viewer-titles" },
        htmlElement(
          doc,
          "p",
          { className: "sval-feedback-viewer-title" },
          part.title
        ),
        htmlElement(doc, "p", { className: "sval-feedback-viewer-meta" }, meta)
      )
    );
    let body;
    if (shown.kind === "crash") {
      body = this.crashView(shown);
    } else {
      body = htmlElement(
        doc,
        "pre",
        { className: "sval-feedback-text" },
        shown.text
      );
      body.tabIndex = 0;
      body.setAttribute("aria-label", part.title);
    }
    viewer.replaceChildren(head, body);
    viewer.dataset.part = part.id;
    viewer.hidden = false;
    listing.hidden = true;
    this.viewing = true;
    back.focus();
  }

  crashView(crash) {
    const { doc } = this;
    const details = htmlElement(doc, "dl", {
      className: "sval-feedback-crash-details",
    });
    const time = lazy.crashTime(new Date(crash.time));
    for (const [key, value] of [
      ["feedback-crash-size", bytes(crash.size)],
      ["feedback-crash-time", time],
      ["feedback-crash-process", crash.processType],
      ["feedback-crash-id", crash.crashID],
    ]) {
      details.append(
        htmlElement(doc, "dt", {}, text(key)),
        htmlElement(doc, "dd", {}, value)
      );
    }
    const libraries = htmlElement(doc, "ul", {
      className: "sval-feedback-libraries",
    });
    libraries.tabIndex = 0;
    libraries.setAttribute(
      "aria-label",
      text("feedback-crash-libraries-label")
    );
    libraries.append(
      ...crash.libraries.map(name => htmlElement(doc, "li", {}, name))
    );
    return htmlElement(
      doc,
      "div",
      { className: "sval-feedback-crash" },
      htmlElement(
        doc,
        "p",
        { className: "sval-feedback-crash-explanation" },
        text("feedback-crash-explanation")
      ),
      details,
      htmlElement(
        doc,
        "p",
        { className: "sval-feedback-list-title" },
        text("feedback-crash-libraries", { count: crash.libraries.length })
      ),
      libraries,
      htmlElement(
        doc,
        "p",
        { className: "sval-feedback-list-title" },
        text("feedback-crash-annotations")
      ),
      htmlElement(
        doc,
        "pre",
        { className: "sval-feedback-text" },
        crash.annotations
      )
    );
  }

  /** Back from View to the list, with focus on the row's View. */
  back() {
    const { viewer, listing, list } = this.els;
    const id = viewer.dataset.part;
    viewer.hidden = true;
    viewer.replaceChildren();
    listing.hidden = false;
    this.viewing = false;
    list
      .querySelector(
        `[data-part="${CSS.escape(id ?? "")}"] .sval-feedback-view`
      )
      ?.focus();
  }

  async send() {
    if (this.els.send.disabled) {
      return;
    }
    this.keep();
    const controller = new AbortController();
    this.sending = controller;
    this.state = "sending";
    this.failure = null;
    this.draw();
    let answer;
    try {
      answer = await lazy.SvalFeedback.send(
        this.report,
        {
          description: this.els.message.value,
          email: this.els.email.value.trim(),
          checked: this.checked(),
        },
        { signal: controller.signal }
      );
    } catch (err) {
      lazy.SvalLog.error(
        `feedback: the send failed: ${lazy.SvalLog.errorName(err)}`
      );
      answer = { ok: false, cause: "unreachable" };
    }
    if (this.sending !== controller) {
      return;
    }
    this.sending = null;
    if (answer.ok) {
      draft = null;
      this.state = "sent";
      this.reference = answer.reference;
      if (this.viewing) {
        this.back();
      }
    } else {
      this.state = "failed";
      this.failure = answer;
    }
    this.draw();
    if (this.open) {
      (answer.ok ? this.els.close : this.els.send).focus();
    }
    this.settle?.(answer.ok);
    this.settle = null;
  }

  /** Cancel: stops a send under way, closes and drops the draft. */
  cancel() {
    this.sending?.abort();
    this.sending = null;
    draft = null;
    this.reset();
    this.close();
  }

  /** Closes the form; the draft stays (spec §2). */
  close() {
    if (this.open) {
      this.popover.close();
    }
  }

  /**
   * After the popover hides, however it was closed: by Close or Cancel, Esc,
   * a press outside it or its button.
   */
  closed() {
    this.keep();
    if (this.viewing) {
      this.back();
    }
    // Sent, once seen, gives way to an empty form. A send that ends while
    // the form is closed is shown when it opens.
    if (this.state === "sent") {
      this.reset();
    }
    if (this.hadFocus) {
      buttonIn(this.win)?.focus();
    }
    // A send under way goes on, and its answer is what the form shows when
    // it opens again, and what the opening that started it hears.
    if (!this.sending) {
      this.settle?.(false);
      this.settle = null;
    }
  }

  /**
   * Esc while View shows a part goes back to the list. Otherwise it closes
   * the popover, as Esc closes any popup.
   *
   * @param {KeyboardEvent} event
   */
  onKey(event) {
    if (event.key !== "Escape" || event.defaultPrevented || !this.viewing) {
      return;
    }
    event.preventDefault();
    event.stopPropagation();
    this.back();
  }
}

export const SvalFeedbackForm = {
  /**
   * Opens the popover from the window's footer button, with an optional
   * context line (spec §2). A window with no panel opens it in the most
   * recent window that has one, and a slid-away panel slides back first.
   *
   * @param {Window} win A browser window.
   * @param {object} [options]
   * @param {string} [options.context] The context line a Send Report button
   *   gives.
   * @returns {Promise<boolean>} whether this opening sent a report, settled
   *   when it sends or the form closes.
   */
  async open(win, { context } = {}) {
    const target = windowFor(win);
    if (!target) {
      return false;
    }
    if (target !== win) {
      target.focus();
    }
    await showPanel(target);
    let form = forms.get(target);
    if (!form) {
      form = new FeedbackForm(target);
      forms.set(target, form);
    }
    return form.show(context ?? null);
  },

  /**
   * The footer button: opens the form, or closes it, keeping the draft.
   *
   * @param {Window} win
   */
  toggle(win) {
    const form = forms.get(win);
    if (form?.open) {
      form.close();
      return;
    }
    this.open(win);
  },

  /**
   * A Send Report… button (spec §2): opens the form with `context`, and once
   * the form has sent, says so and is done.
   *
   * @param {Element} reportButton
   * @param {Window} win The browser window the page is in.
   * @param {string} context
   */
  async report(reportButton, win, context) {
    if (await this.open(win, { context })) {
      reportButton.textContent = reportSentLabel();
      reportButton.disabled = true;
    }
  },
};
