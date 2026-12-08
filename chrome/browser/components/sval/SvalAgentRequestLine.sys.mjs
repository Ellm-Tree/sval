/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * An agent's request as a line in the notices popover (agent-control spec
 * §5.1, §5.2, §5.6): the pairing request, or a question with a choice of
 * answers (`SvalAgentAlerts`). The line holds everything the user decides
 * with, so the answer takes one click in the window they are using.
 *
 * Every string is set as text, never parsed as markup: a request names an
 * agent and a site, and both come from outside Sval.
 *
 * Every answer that grants something is held through the dialog delay
 * ({@link holdGrants}). The answer that grants nothing never is.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  EnableDelayHelper: "resource://gre/modules/PromptUtils.sys.mjs",
});

/** Numbers each line's radio groups, whose names are unique in a window. */
let drawn = 0;

/**
 * Holds `buttons` disabled until the window has been in front for
 * `security.dialog_enable_delay`, as Firefox's own prompts are
 * (`EnableDelayHelper`). A request's line can open under a click the user
 * meant for the page, and that click must not land on a grant.
 *
 * While the timer runs, each grant is a `held` `sval-button`, whose fill
 * sweeps across it over the delay, so the wait shows without words. The
 * timer restarts when the window comes back from behind another. Keys are
 * left alone: the popover opens without taking the focus, so a key the user
 * holds goes to the page, and `EnableDelayHelper`'s key listeners on the
 * browser window would swallow the user's typing there.
 *
 * @param {Window} win The browser window the popover is in.
 * @param {Element[]} buttons The grants, `sval-button`s.
 * @returns {() => void} Stops the hold, as the line goes.
 */
export function holdGrants(win, buttons) {
  const sweep = delay => {
    for (const button of buttons) {
      button.hold(delay);
    }
  };
  const set = held => {
    for (const button of buttons) {
      button.disabled = held;
      button.held = false;
    }
  };
  /** `EnableDelayHelper`, held by the window's activation. */
  class Hold extends lazy.EnableDelayHelper {
    // The window's activation stands for the dialog's focus: the page in
    // the window holds the focus, and its focus and blur events go to the
    // page's own window.
    handleEvent(event) {
      if (event.type === "activate") {
        this.onFocus();
      } else if (event.type === "deactivate") {
        this.onBlur();
      } else {
        super.handleEvent(event);
      }
    }

    onFocus() {
      if (buttons.some(button => button.disabled)) {
        super.onFocus();
      }
    }

    // `startOnFocusDelay` returns early while a timer runs, so a sweep
    // starts only where the call made a new timer.
    startOnFocusDelay() {
      const running = this._focusTimer;
      super.startOnFocusDelay();
      if (this._focusTimer && this._focusTimer !== running) {
        sweep(this.delayTime);
      }
    }
  }
  const hold = new Hold({
    disableDialog: () => set(true),
    enableDialog: () => set(false),
    focusTarget: win,
  });
  for (const type of ["focus", "blur"]) {
    win.removeEventListener(type, hold);
  }
  win.removeEventListener("keyup", hold, true);
  win.removeEventListener("keydown", hold, true);
  win.addEventListener("activate", hold);
  win.addEventListener("deactivate", hold);
  return () => {
    win.removeEventListener("activate", hold);
    win.removeEventListener("deactivate", hold);
    if (hold.focusTarget) {
      hold.onUnload();
    }
  };
}

/**
 * @param {Document} doc
 * @param {string} className
 * @param {string} text
 * @returns {Element}
 */
const para = (doc, className, text) =>
  htmlElement(doc, "p", { className }, String(text));

/**
 * @param {Document} doc
 * @param {Array<string|{text: string, data?: object}>} items
 * @returns {Element|null} The list, or null for no items.
 */
function listOf(doc, items) {
  if (!items?.length) {
    return null;
  }
  return htmlElement(
    doc,
    "ul",
    { className: "sval-request-list" },
    ...items.map(item =>
      htmlElement(
        doc,
        "li",
        {
          dataset: Object.fromEntries(
            Object.entries(item?.data ?? {}).map(([k, v]) => [k, String(v)])
          ),
        },
        String(item?.text ?? item)
      )
    )
  );
}

/**
 * A radio group under a label.
 *
 * @param {Document} doc
 * @param {string} className
 * @param {string} label
 * @param {Array<{id: string, label: string, sub?: string}>} choices
 * @param {string} value The choice checked to begin with.
 * @param {(id: string) => void} pick
 * @returns {Element}
 */
function radios(doc, className, label, choices, value, pick) {
  const name = `sval-request-${++drawn}`;
  const legend = htmlElement(
    doc,
    "span",
    { className: "sval-request-label", id: `${name}-label` },
    String(label)
  );
  const ids = new Map();
  const group = htmlElement(
    doc,
    "sval-choice",
    {
      name,
      look: "list",
      attrs: { "aria-labelledby": legend.id },
    },
    ...choices.map(({ id, label: text, sub }) => {
      const option = htmlElement(
        doc,
        "sval-choice-option",
        { value: String(id), ...(sub ? { description: String(sub) } : {}) },
        String(text)
      );
      ids.set(option.value, id);
      return option;
    })
  );
  group.value = String(value);
  group.addEventListener("change", () => pick(ids.get(group.value)));
  return htmlElement(doc, "div", { className }, legend, group);
}

/**
 * @param {Document} doc
 * @param {string} label
 * @param {object} [options]
 * @param {boolean} [options.primary] Whether it is the line's main answer.
 * @param {object} [options.data] Its `data-` attributes.
 * @returns {Element} A pill.
 */
function pill(doc, label, { primary = false, data = {} } = {}) {
  return htmlElement(
    doc,
    "sval-button",
    { dataset: data, attrs: primary ? { type: "primary" } : {} },
    String(label)
  );
}

/**
 * The pairing request's body, `{label, facts, isolated, again}`: who is
 * asking, what pairing gives, and the kind of workspace it asked for, which
 * the user may change (isolated workspaces spec §7).
 *
 * @param {Window} win
 * @param {object} request
 * @returns {{parts: Element[], start: () => () => void}}
 */
function pairing(win, request) {
  const doc = win.document;
  const { label, facts, isolated, again } = request.args;
  // Pairing again gives the app what its earlier pairing was allowed, which
  // the question alone would not say.
  const list = listOf(doc, [
    ...(again === true
      ? [
          {
            text: `“${label}” was paired before. Workspaces and permissions are kept from previous sessions.`,
            data: { again: "true" },
          },
        ]
      : []),
    ...(Array.isArray(facts) ? facts : []),
  ]);
  const asked = isolated === true;
  const pillMark = htmlElement(
    doc,
    "span",
    { className: "sval-request-iso-pill", attrs: { "aria-hidden": "true" } },
    "Isolated"
  );
  const requestLine = htmlElement(
    doc,
    "div",
    { className: "sval-request-kind" },
    htmlElement(
      doc,
      "span",
      { dataset: { asked: asked ? "isolated" : "shared" } },
      asked
        ? `${label} asked for an isolated Workspace. It starts signed out of every site.`
        : `${label} asked for a shared Workspace. It can use your sign-ins on every site.`
    ),
    pillMark
  );
  const override = htmlElement(doc, "sval-checkbox");
  const overrideRow = htmlElement(
    doc,
    "label",
    { className: "sval-request-override" },
    override,
    htmlElement(
      doc,
      "span",
      {},
      asked
        ? "Let it use my sign-ins instead"
        : "Isolate it instead, so it starts signed out"
    )
  );
  const isolates = () => asked !== override.checked;
  const showKind = () => (pillMark.hidden = !isolates());
  override.addEventListener("change", showKind);
  showKind();
  const deny = pill(doc, "Deny", { data: { choice: "deny" } });
  const allow = pill(doc, "Pair", { primary: true, data: { choice: "allow" } });
  deny.addEventListener("click", () => request.answer({ action: "deny" }));
  allow.addEventListener("click", () =>
    request.answer({ action: "allow", isolated: isolates() })
  );
  return {
    parts: [
      para(doc, "sval-request-question", `Pair agent “${label}” with Sval?`),
      para(
        doc,
        "sval-request-detail",
        "It gets its own window and Workspace, and it can browse there while you watch."
      ),
      list,
      requestLine,
      overrideRow,
      htmlElement(
        doc,
        "div",
        { className: "sval-request-buttons" },
        deny,
        allow
      ),
    ].filter(Boolean),
    start: () => holdGrants(win, [allow]),
  };
}

/**
 * A question's body, `SvalAgentAlerts.ask`'s options: the question, its
 * detail and list, the radios and the "Remember for" choice, then one pill
 * per answer. Two answers share a row, the safe one first and the grant at
 * the end. More than two do not fit a row, so they stack, the grants from
 * the top and the safe answer last.
 *
 * @param {Window} win
 * @param {object} request
 * @returns {{parts: Element[], start: () => () => void}}
 */
function question(win, request) {
  const doc = win.document;
  const {
    question: text,
    detail,
    items,
    choices,
    defaultChoice,
    options,
  } = request.args;
  const scope = request.args.scope;
  const picks = { option: options?.value ?? null, scope: scope?.value ?? null };
  const parts = [para(doc, "sval-request-question", text ?? "")];
  if (detail) {
    parts.push(para(doc, "sval-request-detail", detail));
  }
  const list = listOf(doc, Array.isArray(items) ? items : []);
  if (list) {
    parts.push(list);
  }
  // Radios grant nothing on their own, so the delay never holds them: they
  // say what a grant covers.
  if (options && Array.isArray(options.choices)) {
    parts.push(
      radios(
        doc,
        "sval-request-options",
        options.label ?? "",
        options.choices,
        options.value,
        id => (picks.option = id)
      )
    );
  }
  if (scope && Array.isArray(scope.choices)) {
    parts.push(
      radios(
        doc,
        "sval-request-scope",
        "Remember for",
        scope.choices,
        scope.value,
        id => (picks.scope = id)
      )
    );
  }
  let safe = null;
  const grants = [];
  for (const { id, label } of choices ?? []) {
    const isGrant = id !== defaultChoice;
    const button = pill(doc, label, {
      primary: isGrant && !grants.length,
      data: { choice: String(id) },
    });
    button.addEventListener("click", () =>
      request.answer({ choice: id, ...picks })
    );
    if (isGrant) {
      grants.push(button);
    } else {
      safe = button;
    }
  }
  const stacked = grants.length > 1;
  const row = htmlElement(
    doc,
    "div",
    {
      className: "sval-request-buttons",
      dataset: stacked ? { stacked: "true" } : {},
    },
    ...(stacked ? [...grants, safe] : [safe, ...grants]).filter(Boolean)
  );
  parts.push(row);
  return { parts, start: () => holdGrants(win, grants) };
}

/**
 * Draws `request` as a line of the notices popover in `win`.
 *
 * @param {Window} win A browser window.
 * @param {object} request From `SvalAgentAlerts.pendingRequests`.
 * @returns {{line: Element, start: () => () => void}} The line, and what
 *   starts its hold once the line is in the popover, returning what stops
 *   the hold once the line goes. A `sval-button` sweeps only once drawn.
 */
export function drawRequest(win, request) {
  const doc = win.document;
  const { parts, start } =
    request.kind === "pair" ? pairing(win, request) : question(win, request);
  const tile = htmlElement(doc, "span", {
    className: "sval-notice-tile sval-request-tile",
  });
  tile.setAttribute("aria-hidden", "true");
  const body = htmlElement(
    doc,
    "div",
    { className: "sval-notice-body" },
    ...parts
  );
  const line = htmlElement(
    doc,
    "div",
    {
      className: "sval-notice sval-request",
      dataset: {
        request: request.kind,
        ...(request.args.kind ? { kind: String(request.args.kind) } : {}),
      },
      attrs: { role: "group" },
    },
    tile,
    body
  );
  // The description is what the line asks the user to decide on: what the
  // agent would send, and the sites or files.
  line.ariaLabelledByElements = [parts[0]];
  line.ariaDescribedByElements = parts.filter(el =>
    el.matches(".sval-request-detail, .sval-request-list, .sval-request-kind")
  );
  return { line, start };
}
