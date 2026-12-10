/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The content side of an agent's page actor. It runs only where the parent
 * asks for it: the actor declares no events, so `getActor` from the parent is
 * the only thing that creates one.
 *
 * An actor belongs to one window global, so its refs belong to one document.
 * A page the tab navigates to gets a fresh actor with no refs at all, which
 * is what makes a ref from an older page answer `stale_ref`.
 *
 * Input goes through Gecko's own WebDriver event module, as Marionette and
 * WebDriver BiDi send it from their content actors. Its mouse events go
 * through `windowUtils` and its keys through TextInputProcessor, so the page
 * sees them as trusted, the way it sees a person's.
 */

import {
  ConsoleWatch,
  MAX_CONSOLE_MESSAGES,
  textOf,
} from "moz-src:///browser/components/sval/SvalAgentConsole.sys.mjs";
import {
  isSecret,
  MASK,
  MAX_NEW_REFS,
  RefTable,
  snapshotOf,
  SOURCE_CHUNK_DEFAULT,
  SOURCE_CHUNK_MAX,
  cap,
} from "moz-src:///browser/components/sval/SvalAgentSnapshot.sys.mjs";
import {
  describeElement,
  describeRange,
  findElement,
  findQuote,
  fragmentNamesElement,
  labelOf,
} from "moz-src:///browser/components/sval/SvalMarkupAnchors.sys.mjs";

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  addDebuggerToGlobal: "resource://gre/modules/jsdebugger.sys.mjs",
  event: "chrome://remote/content/shared/webdriver/Event.sys.mjs",
  getFramesFromStack: "chrome://remote/content/shared/Stack.sys.mjs",
  isChromeFrame: "chrome://remote/content/shared/Stack.sys.mjs",
  keyData: "chrome://remote/content/shared/webdriver/KeyData.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
});

/**
 * The one `Debugger` an agent's scripts are run through, made as WebDriver
 * BiDi makes its own (`Realm.sys.mjs`). It debugs no global:
 * `makeGlobalObjectReference` names a page's global without adding it as a
 * debuggee.
 */
ChromeUtils.defineLazyGetter(lazy, "dbg", () => {
  // eslint-disable-next-line mozilla/reject-globalThis-modification
  lazy.addDebuggerToGlobal(globalThis);
  return new Debugger();
});

const POLL_MS = 200;
/** The longest `wait_for_text` goes without reading the page's text. */
const RECHECK_MS = 1000;
/** The most frames, and the most boxes, one human-verification check reports. */
const MAX_CHALLENGE_FRAMES = 50;
/**
 * The fields reCAPTCHA, hCaptcha, Turnstile and MTCaptcha put their answer
 * in, in the page that embeds them, once the person has completed the
 * widget.
 */
const CHALLENGE_ANSWERS =
  'textarea[name="g-recaptcha-response"], textarea[name="h-captcha-response"], input[name="cf-turnstile-response"], input[name="mtcaptcha-verifiedtoken"]';
/**
 * The boxes vendors draw a puzzle in inside the page itself, by vendor:
 * HUMAN's Press & Hold, which its Advanced Blocking Response shows over
 * the page, and Fastly's embedded challenge, which stays hidden unless
 * Fastly asks the visitor to type a code. Each is in the page while no
 * one needs to act, hidden or empty, so only a box a person could see and
 * use counts.
 */
const CHALLENGE_BOXES = [
  ["perimeterx", "#px-captcha"],
  ["fastly", ".fastly-challenge"],
];
const MAX_WAIT_MS = 30_000;

const STALE_REF = { error: "stale_ref" };
const ANCHOR_NOT_FOUND = { error: "anchor_not_found" };
const NO_DOCUMENT = { error: "no_document" };
const PAGE_CHANGED = { error: "page_changed" };
const NOT_VISIBLE = { error: "not_visible" };
const CLICK_INTERCEPTED = { error: "click_intercepted" };
const PRESS_INTERCEPTED = { error: "press_intercepted" };
const NOT_CLICKABLE = { error: "not_clickable" };
const OPENS_FILE_PICKER = { error: "opens_file_picker" };
const NOT_FILE_INPUT = { error: "not_file_input" };
const OPENS_NO_PICKER = { error: "opens_no_picker" };
const PAGE_UNRESPONSIVE = { error: "page_unresponsive" };

/** What Gecko tells observers as a file input's picker starts to open. */
const PICKER_OPENING = "file-input-picker-opening";
/** How long after a click a page has to open its file input. */
const PICKER_WAIT_MS = 500;
/** How long a refused picker takes, at most, to come back to the page. */
const PICKER_ANSWER_MS = 5000;
const DIALOG_OPEN = { error: "dialog_open" };

/** What `#input` throws when a dialog holds the page. */
const HELD_BY_DIALOG = Symbol("held by a dialog");

/** What `#input` throws once the user has taken control of the tab. */
const HELD_BY_USER = Symbol("held by the user");
const USER_IN_CONTROL = { error: "user_in_control" };
const BAD_FILE = { error: "bad_file" };

/** The keys that activate a focused control, as a click would. */
const ACTIVATING_KEYS = new Set(["Enter", "Space", " "]);

/** Elements whose content is another document, which a click would enter. */
const FRAME_LIKE = new Set(["iframe", "frame", "embed", "object"]);

/**
 * Interactive content, inside which a click does not activate the label
 * around it (`nsContentUtils::IsInInteractiveHTMLContent`, as
 * HTMLLabelElement::PostHandleEvent asks it).
 */
const INTERACTIVE =
  "a[href], area[href], button, details, summary, embed, iframe, frame, " +
  "object, input:not([type=hidden]), select, textarea, label, " +
  "audio[controls], video[controls], img[usemap]";
const NOT_EDITABLE = { error: "not_editable" };
const NOT_FOCUSABLE = { error: "not_focusable" };
const NOT_A_SELECT = { error: "not_a_select" };
const ONE_OPTION = { error: "one_option" };
const NO_SUCH_OPTION = { error: "no_such_option" };
const UNKNOWN_KEY = { error: "unknown_key" };

/** The most of a field's value `type` answers with. */
const MAX_TYPED_VALUE = 10_000;

/**
 * The keys an agent may name, as WebDriver's code points for them, which
 * `keyData.getData` maps to a key and code (KeyData.sys.mjs).
 */
const NAMED_KEYS = {
  Backspace: "\uE003",
  Tab: "\uE004",
  Enter: "\uE006",
  Escape: "\uE00C",
  Space: "\uE00D",
  PageUp: "\uE00E",
  PageDown: "\uE00F",
  End: "\uE010",
  Home: "\uE011",
  ArrowLeft: "\uE012",
  ArrowUp: "\uE013",
  ArrowRight: "\uE014",
  ArrowDown: "\uE015",
  Delete: "\uE017",
};

/**
 * WebDriver gives code points in the Private Use Area meanings of its own:
 * U+E009 is Control, and `sendKeys` holds a modifier down for the rest of
 * the string. Text an agent types is text, so these are typed as the
 * characters they are.
 */
const WEBDRIVER_KEYS = /^[\uE000-\uF8FF]$/;

/** Inputs typed into with keys. */
const KEYED_INPUTS = new Set([
  "text",
  "email",
  "password",
  "search",
  "tel",
  "url",
  "number",
]);

/**
 * Inputs whose value is set directly, as Marionette does
 * (`interaction.setFormControlValue`): keys go to the browser's own picker
 * fields, not to the value.
 */
const PICKER_INPUTS = new Set([
  "date",
  "datetime-local",
  "month",
  "time",
  "week",
]);

/**
 * @param {string} c One character.
 * @returns {object} The key data that types `c`.
 */
function charData(c) {
  return WEBDRIVER_KEYS.test(c)
    ? { key: c, location: 0, printable: true, shifted: false }
    : lazy.keyData.getData(c);
}

/**
 * @param {Element} el
 * @returns {"keys"|"picker"|null} How text is put into `el`, or null when a
 *   person could not type into it.
 */
function editKind(el) {
  if (el.isContentEditable) {
    return "keys";
  }
  if (el.localName !== "input" && el.localName !== "textarea") {
    return null;
  }
  if (el.matches(":disabled, :read-only")) {
    return null;
  }
  if (el.localName === "textarea" || KEYED_INPUTS.has(el.type)) {
    return "keys";
  }
  return PICKER_INPUTS.has(el.type) ? "picker" : null;
}

/**
 * @param {Element|null} el
 * @returns {boolean}
 */
function isFileInput(el) {
  return el?.localName === "input" && el.type === "file";
}

/**
 * Whether a click on `target` would open a file picker: it is a file input,
 * or the click reaches a label whose control is one. A click on a label's
 * content goes to its control unless interactive content nearer the target
 * takes it first (HTMLLabelElement::PostHandleEvent), which is the walk
 * {@link clickReaches} makes too.
 *
 * @param {Node|null} target
 * @returns {boolean}
 */
function opensFilePicker(target) {
  for (let node = target; node; node = node.flattenedTreeParentNode) {
    if (!Element.isInstance(node)) {
      continue;
    }
    if (isFileInput(node)) {
      return true;
    }
    if (node.localName === "label") {
      return isFileInput(node.control);
    }
    if (node.matches(INTERACTIVE)) {
      return false;
    }
  }
  return false;
}

/**
 * The element that has focus, looked for through open and closed shadow
 * roots. A frame that has focus is where the search stops.
 *
 * @param {Document} document
 * @returns {Element|null}
 */
function focusedElement(document) {
  let active = document.activeElement;
  while (active?.openOrClosedShadowRoot?.activeElement) {
    active = active.openOrClosedShadowRoot.activeElement;
  }
  return active;
}

/**
 * Whether keys sent now reach `el`: it has focus, or it is inside the
 * editing host that has. Read from `el`'s own root, so a field in a shadow
 * tree is compared with that tree's focused element.
 *
 * @param {Element} el
 * @returns {boolean}
 */
function holdsFocus(el) {
  const active = el.getRootNode().activeElement;
  if (active === el) {
    return true;
  }
  return (
    el.isContentEditable && !!active?.isContentEditable && active.contains(el)
  );
}

/**
 * The middle of the part of `rect` inside the viewport, in whole CSS pixels,
 * as Marionette clicks (`dom.getInViewCentrePoint`,
 * remote/shared/DOM.sys.mjs). The viewport is measured without its
 * scrollbars, from the scrolling element, so a point on a scrollbar is
 * never taken for one on the page.
 *
 * @param {DOMRect} rect
 * @param {Window} win
 * @returns {{x: number, y: number}|null} null when none of `rect` is in
 *   view.
 */
function inViewCentre(rect, win) {
  const viewport = win.document.scrollingElement;
  const width = Math.min(win.innerWidth, viewport?.clientWidth || Infinity);
  const height = Math.min(win.innerHeight, viewport?.clientHeight || Infinity);
  const left = Math.max(0, rect.left);
  const right = Math.min(width, rect.right);
  const top = Math.max(0, rect.top);
  const bottom = Math.min(height, rect.bottom);
  if (right <= left || bottom <= top) {
    return null;
  }
  return {
    x: Math.floor((left + right) / 2),
    y: Math.floor((top + bottom) / 2),
  };
}

/**
 * Whether `node` is `ancestor` or below it in the flattened tree: through
 * the slot it is assigned to, and from a shadow tree to its host. That is the
 * path a click's events take, and so which elements a click activates.
 *
 * @param {Node} ancestor
 * @param {Node} node
 * @returns {boolean}
 */
function flattenedContains(ancestor, node) {
  for (; node; node = node.flattenedTreeParentNode) {
    if (node === ancestor) {
      return true;
    }
  }
  return false;
}

/**
 * Whether a click at (`x`, `y`) would reach `el`, as Marionette's
 * `dom.isObscured` asks, and nothing else would take it.
 *
 * - The hit is read from the document, whatever tree `el` is in. Read from a
 *   shadow root, a hit outside that tree is skipped
 *   (`DocumentOrShadowRoot::Retarget` gives null for it), so a cover in the
 *   light DOM would not count. Shadow trees, closed ones too, are then
 *   searched down to the element there. Hit testing passes over
 *   `pointer-events: none`.
 * - A frame, embed or object there takes the click into another document,
 *   even inside `el`.
 * - The click reaches `el` when the hit is `el` or below it in the flattened
 *   tree, so text slotted into a component's button reaches that button.
 * - A checkbox or radio drawn by its label is reached through the label when
 *   the first interactive element on the hit's flattened-tree path is that
 *   label. Gecko walks the same path (`IsInInteractiveHTMLContent`), and a
 *   click on interactive content inside a label activates that content
 *   instead of the label.
 *
 * @param {Element} el
 * @param {number} x
 * @param {number} y
 * @returns {boolean}
 */
function clickReaches(el, x, y) {
  let deepest = el.ownerDocument.elementFromPoint(x, y);
  if (!deepest) {
    return false;
  }
  for (
    let shadow = deepest.openOrClosedShadowRoot;
    shadow;
    shadow = deepest.openOrClosedShadowRoot
  ) {
    const inner = shadow.elementFromPoint(x, y);
    if (!inner || inner === deepest) {
      break;
    }
    deepest = inner;
  }
  if (FRAME_LIKE.has(deepest.localName)) {
    return false;
  }
  if (flattenedContains(el, deepest)) {
    return true;
  }
  if (
    el.localName !== "input" ||
    (el.type !== "checkbox" && el.type !== "radio")
  ) {
    return false;
  }
  for (let node = deepest; node; node = node.flattenedTreeParentNode) {
    if (Element.isInstance(node) && node.matches(INTERACTIVE)) {
      return node.localName === "label" && node.control === el;
    }
  }
  return false;
}

/**
 * The element a wheel turned at the middle of the viewport would scroll: the
 * nearest one under that point that can still scroll that way. Null means
 * the page itself.
 *
 * @param {Window} win
 * @param {boolean} horizontal
 * @param {number} sign -1 toward the top or left, 1 toward the bottom or
 *   right.
 * @returns {Element|null}
 */
function scrollerAt(win, horizontal, sign) {
  const doc = win.document;
  let el = doc.elementFromPoint(win.innerWidth / 2, win.innerHeight / 2);
  while (el && el !== doc.documentElement && el !== doc.body) {
    const style = win.getComputedStyle(el);
    const overflow = horizontal ? style.overflowX : style.overflowY;
    if (overflow === "auto" || overflow === "scroll") {
      const position = horizontal ? el.scrollLeft : el.scrollTop;
      const end = horizontal
        ? el.scrollWidth - el.clientWidth
        : el.scrollHeight - el.clientHeight;
      if (sign > 0 ? position < end : position > 0) {
        return el;
      }
    }
    el = el.parentElement ?? el.getRootNode().host ?? null;
  }
  return null;
}

/**
 * Runs `scroll` and, when it moved something, waits for the page to see it:
 * for its `scroll` event, or for its next animation frame. Gecko runs a
 * document's scroll steps and then its animation frame callbacks in the same
 * refresh tick (`nsRefreshDriver::Tick`), and throttles a hidden document's
 * frame callbacks to a tick of their own, so the frame never comes before
 * the scroll steps have run. A page that is not painting ticks on a throttled
 * timer whose interval doubles while it keeps ticking
 * (`InactiveRefreshDriverTimer`), so no fixed wait covers it. The frame also
 * ends the wait for a scroll whose event never reaches the window: `scroll`
 * is not composed, so one inside a shadow root stays there, and a scroller
 * destroyed before the tick revokes its event. The listener is in the system
 * group, so it runs after every listener the page added for the same event.
 * A page that goes away first ends the wait.
 *
 * @param {Window} win
 * @param {() => boolean} scroll Scrolls, and says whether anything moved.
 */
async function scrolled(win, scroll) {
  const { promise, resolve } = Promise.withResolvers();
  const options = { capture: true, mozSystemGroup: true };
  win.addEventListener("scroll", resolve, options);
  win.addEventListener("pagehide", resolve, options);
  let frame = null;
  try {
    if (scroll()) {
      frame = win.requestAnimationFrame(resolve);
      await promise;
    }
  } finally {
    if (frame !== null) {
      win.cancelAnimationFrame(frame);
    }
    win.removeEventListener("scroll", resolve, options);
    win.removeEventListener("pagehide", resolve, options);
  }
}

/**
 * @param {Element} el
 * @returns {string} What the field holds now, as the agent may see it.
 */
function fieldValue(el) {
  const value = el.isContentEditable ? el.innerText : el.value;
  if (isSecret(el)) {
    return value ? MASK : "";
  }
  return cap(value, MAX_TYPED_VALUE);
}

/** Elements whose content a secret field keeps: a textarea's is its value. */
const FIELDS = "input, textarea";

/**
 * @param {unknown} value
 * @param {number} fallback
 * @param {number} max
 * @returns {number} `value` as a whole number from 0 to `max`, or `fallback`
 *   when it is not a number.
 */
function clamp(value, fallback, max) {
  const number = Number.isFinite(value) ? Math.floor(value) : fallback;
  return Math.min(Math.max(number, 0), max);
}

/**
 * The most characters, as JSON, of what a script answers with or of an
 * element's styles: well inside a reply frame (`MAX_FRAME_BYTES`) even when
 * every character takes three bytes.
 */
const MAX_DEVTOOLS_CHARS = 256 * 1024;

/** How deep `jsonOf` reads into arrays and objects. */
const MAX_JSON_DEPTH = 32;

/** The most characters of an exception's message or stack kept. */
const MAX_EXCEPTION_TEXT = 10_000;

/** The most characters of one declared or computed CSS value kept. */
const MAX_CSS_VALUE = 2000;

/** The most properties `get_css_styles` gives computed values for. */
const MAX_COMPUTED = 300;

/**
 * The source name an agent's script runs under, which is the DevTools
 * console's (`WebConsoleUtils.removeFramesAboveDebuggerEval`), so its frames
 * read as the console's in a stack.
 */
const EVAL_URL = "debugger eval code";

/**
 * @param {unknown} value
 * @returns {string} `value` as the console's text for it (`textOf`), an
 *   error of any class read as its class and message. The class is the
 *   engine's own name for it, and the message an Xray reads only as a
 *   string (`XrayWrapper.cpp`), so neither runs the page's code.
 */
function describe(value) {
  let className = null;
  try {
    if (typeof value === "object" && value !== null) {
      className = ChromeUtils.getClassName(value, true);
    }
  } catch {}
  if (className && (/Error$/.test(className) || className === "DOMException")) {
    try {
      const message = value.message;
      return typeof message === "string" && message
        ? `${className}: ${message}`
        : className;
    } catch {
      return className;
    }
  }
  return textOf(value);
}

/**
 * A value as JSON-shaped data, read as `textOf` reads a console argument:
 * through an Xray, so none of the page's code runs, no getter, `toString`
 * or `toJSON` among it. Arrays and plain objects keep their shape, as far
 * as the Xray shows their own data properties. A value JSON cannot hold
 * comes back as the console's text for it: `undefined`, a function, a
 * `Map`, a number that is not finite, an object met again inside itself.
 * A node is named as a tag, with its snapshot ref when it has one.
 *
 * @param {unknown} value
 * @param {(node: Node) => string} describeNode
 * @returns {{value: unknown, truncated: boolean}} Cut short past
 *   `MAX_DEVTOOLS_CHARS`, which `truncated` says.
 */
function jsonOf(value, describeNode) {
  let left = MAX_DEVTOOLS_CHARS;
  let truncated = false;
  const inside = new Set();
  const walk = (v, depth) => {
    if (left <= 0) {
      truncated = true;
      return null;
    }
    switch (typeof v) {
      case "string": {
        const kept = v.length > left ? v.slice(0, left) : v;
        truncated ||= kept !== v;
        left -= kept.length + 2;
        return kept;
      }
      case "boolean":
        left -= 5;
        return v;
      case "number":
        if (Number.isFinite(v) && !Object.is(v, -0)) {
          left -= 24;
          return v;
        }
        left -= 9;
        return Object.is(v, -0) ? "-0" : String(v);
      case "bigint":
        return walk(`${v}n`, depth);
      case "object":
        break;
      default:
        return walk(textOf(v), depth);
    }
    if (v === null) {
      left -= 4;
      return null;
    }
    if (Node.isInstance(v)) {
      return walk(describeNode(v), depth);
    }
    if (inside.has(v)) {
      return walk("[cycle]", depth);
    }
    let className;
    try {
      className = ChromeUtils.getClassName(v, true);
    } catch {
      return walk(textOf(v), depth);
    }
    const isArray = Array.isArray(v);
    if ((!isArray && className !== "Object") || depth >= MAX_JSON_DEPTH) {
      return walk(describe(v), depth);
    }
    inside.add(v);
    try {
      if (isArray) {
        const out = [];
        for (let i = 0; i < v.length; i++) {
          if (left <= 0) {
            truncated = true;
            break;
          }
          left -= 1;
          out.push(walk(v[i], depth + 1));
        }
        return out;
      }
      const out = {};
      for (const key of Object.keys(v)) {
        if (left <= 0) {
          truncated = true;
          break;
        }
        left -= key.length + 4;
        out[key] = walk(v[key], depth + 1);
      }
      return out;
    } catch {
      return walk(describe(v), depth);
    } finally {
      inside.delete(v);
    }
  };
  const out = walk(value, 0);
  return { value: out, truncated };
}

/**
 * @param {object|null} stack A `SavedFrame`.
 * @returns {string} The stack's frames, one a line, as `name@url:line:col`,
 *   with Sval's and Gecko's own frames left out: the call into the page
 *   runs from them.
 */
function stackText(stack) {
  const frames = (lazy.getFramesFromStack(stack) ?? []).filter(
    frame =>
      !lazy.isChromeFrame(frame) && !frame.filename.startsWith("moz-src:")
  );
  return cap(
    frames
      .map(
        f => `${f.functionName}@${f.filename}:${f.lineNumber}:${f.columnNumber}`
      )
      .join("\n"),
    MAX_EXCEPTION_TEXT
  );
}

/**
 * @param {unknown} value
 * @returns {boolean} Whether a completion value is a `Debugger.Object`,
 *   which every object in one is.
 */
const isObject = value =>
  (typeof value === "object" && value !== null) || typeof value === "function";

/**
 * @param {unknown} value A completion value of `executeInGlobal`.
 * @returns {unknown} The page's value itself, an object seen through an
 *   Xray.
 */
const rawOf = value => (isObject(value) ? value.unsafeDereference() : value);

/**
 * @param {unknown} thrown What the script threw, or its promise's reason.
 * @param {object|null} stack Where it was thrown, as a `SavedFrame`.
 * @returns {{exception: {message: string, stack: string}}}
 */
function exceptionOf(thrown, stack) {
  return {
    exception: {
      message: cap(describe(thrown), MAX_EXCEPTION_TEXT),
      stack: stackText(stack),
    },
  };
}

/**
 * @param {CSSStyleDeclaration} style
 * @returns {Array<{property: string, value: string, priority?: string}>}
 *   Each declaration, longhand by longhand, as the CSSOM lists them.
 */
function declarationsOf(style) {
  const out = [];
  for (let i = 0; i < style.length; i++) {
    const property = style.item(i);
    const priority = style.getPropertyPriority(property);
    out.push({
      property,
      value: cap(style.getPropertyValue(property), MAX_CSS_VALUE),
      ...(priority ? { priority } : {}),
    });
  }
  return out;
}

/**
 * @param {CSSRule} rule
 * @returns {CSSStyleRule|null} The style rule whose selector `rule` is
 *   under: `rule` itself, or for nested declarations the rule around them.
 */
function styleRuleOf(rule) {
  for (let at = rule; at; at = at.parentRule) {
    if (ChromeUtils.getClassName(at) === "CSSStyleRule") {
      return at;
    }
  }
  return null;
}

/** Answers the parent's queries about this window global's page. */
export class SvalAgentPageChild extends JSWindowActorChild {
  #refs = new RefTable();
  #destroyed = false;
  /** Wakes the waits in progress, which end when the actor does. */
  #wakes = new Set();
  /**
   * Whether the user has taken control of this tab, as the parent last said
   * (`SvalAgentPageParent`'s `userHeld`). Checked next to every input this
   * actor dispatches, so input of the agent's that is still under way when
   * the user takes the tab stops there.
   */
  #userHeld = false;
  /** What the page writes to the console, from the actor's start on. */
  #console = null;

  actorCreated() {
    try {
      this.#console = new ConsoleWatch(this.manager.innerWindowId);
    } catch {}
  }

  didDestroy() {
    this.#destroyed = true;
    this.#console?.stop();
    for (const wake of this.#wakes) {
      wake();
    }
  }

  /**
   * @param {{name: string, data: object}} message
   * @returns {object|Promise<object>|null}
   */
  receiveMessage(message) {
    if (message.name === "userHeld") {
      this.#userHeld = message.data?.held === true;
      return null;
    }
    // Sent as each page in an agent's tab is created: the actor's creation
    // starts its console watch (`actorCreated`), and the message asks
    // nothing more.
    if (message.name === "watchConsole") {
      return null;
    }
    const refusal = err => {
      if (err === HELD_BY_DIALOG) {
        return DIALOG_OPEN;
      }
      if (err === HELD_BY_USER) {
        return USER_IN_CONTROL;
      }
      throw err;
    };
    let answer;
    try {
      answer = this.#receive(message);
    } catch (err) {
      return refusal(err);
    }
    return answer instanceof Promise ? answer.catch(refusal) : answer;
  }

  /**
   * @param {{name: string, data: object}} message
   * @returns {object|Promise<object>|null}
   */
  #receive({ name, data }) {
    switch (name) {
      case "snapshot":
        return this.#snapshot(data ?? {});
      case "console":
        return this.#consoleMessages(data ?? {});
      case "source":
        return this.#source(data ?? {});
      case "text":
        return this.#text(data ?? {});
      case "waitForText":
        return this.#waitForText(data ?? {});
      case "click":
        return this.#click(data ?? {});
      case "type":
        return this.#type(data ?? {});
      case "select":
        return this.#select(data ?? {});
      case "press":
        return this.#press(data ?? {});
      case "scroll":
        return this.#scroll(data ?? {});
      case "fileInput":
        return this.#fileInput(data ?? {});
      case "upload":
        return this.#upload(data ?? {});
      case "draw":
        return this.#draw(data ?? {});
      case "challenge":
        return this.#challenge();
      case "markupAnchors":
        return this.#markupAnchors(data ?? {});
      case "markupTarget":
        return this.#markupTarget(data ?? {});
      case "evaluate":
        return this.#evaluate(data ?? {});
      case "styles":
        return this.#styles(data ?? {});
    }
    return null;
  }

  /**
   * Throws `HELD_BY_DIALOG` when a dialog holds the page: nothing the page
   * would see, an input or a focus change, is made while it is stopped.
   * Throws `HELD_BY_USER` once the user has taken control of the tab.
   */
  #refuseIfHeld() {
    if (this.#userHeld) {
      throw HELD_BY_USER;
    }
    if (this.contentWindow?.windowUtils.isInModalState()) {
      throw HELD_BY_DIALOG;
    }
  }

  /**
   * Runs `dispatch` the way Marionette does (MarionetteCommandsChild
   * `#dispatchEvent`). This message arrives as a WebIDL callback, which has
   * raised the microtask level, so microtasks the events queue would wait
   * for it to return. Setting it to 0 lets them run between events, as they
   * do for a person's input.
   *
   * @param {(win: Window) => any} dispatch
   * @returns {Promise<any>}
   */
  async #input(dispatch) {
    const win = this.contentWindow;
    const windowUtils = win.windowUtils;
    // A page held by a dialog is in a nested event loop with its events
    // suppressed (`nsGlobalWindowOuter::EnterModalState`): an input sent now
    // would be delivered after the dialog closes, as nobody meant it. A
    // query reaches here in that state when a dialog opens between the
    // parent's check and the query's arrival.
    this.#refuseIfHeld();
    const microTaskLevel = windowUtils.microTaskLevel;
    windowUtils.microTaskLevel = 0;
    try {
      return await dispatch(win);
    } finally {
      windowUtils.microTaskLevel = microTaskLevel;
    }
  }

  /**
   * Where each of a page's notes is (markup spec §6.1), found as Markup
   * finds them to draw them, with the ref a snapshot gave the element it
   * sits on, or the nearest element around it with one.
   *
   * @param {{selectors: Array<object[]|null>}} data Each note's W3C
   *   selectors, null for a note on the page as a whole.
   * @returns {{fragmentNamesElement: boolean, anchors: Array<{found:
   *   boolean, ref?: string}>}|object}
   */
  #markupAnchors({ selectors }) {
    const document = this.document;
    if (!document?.documentElement) {
      return NO_DOCUMENT;
    }
    const anchors = (Array.isArray(selectors) ? selectors : []).map(each => {
      if (!each) {
        return { found: true };
      }
      const range = findQuote(document, each);
      let at = range?.startContainer ?? findElement(document, each);
      if (!at) {
        return { found: false };
      }
      for (; at; at = at.parentNode) {
        const ref = Element.isInstance(at) ? this.#refs.refOf(at) : null;
        if (ref) {
          return { found: true, ref };
        }
      }
      return { found: true };
    });
    return { fragmentNamesElement: fragmentNamesElement(document), anchors };
  }

  /**
   * The W3C selectors of what an agent pins a note to (markup spec §6.2):
   * the text a quote names, with its context and position as a person's
   * selection records them, or the element a ref names.
   *
   * @param {{quote?: {exact: string, prefix?: string, suffix?: string},
   *   ref?: string}} data
   * @returns {{fragmentNamesElement: boolean, selector: object[], label:
   *   string|null}|object}
   */
  #markupTarget({ quote, ref }) {
    const document = this.document;
    if (!document?.documentElement) {
      return NO_DOCUMENT;
    }
    let selector = null;
    let label = null;
    if (quote) {
      const range = findQuote(document, [
        { type: "TextQuoteSelector", ...quote },
      ]);
      selector = range ? describeRange(range) : null;
    } else {
      const element = this.#refs.resolve(document, ref);
      if (element) {
        selector = describeElement(element);
        label = labelOf(element);
      }
    }
    if (!selector) {
      return ANCHOR_NOT_FOUND;
    }
    return {
      fragmentNamesElement: fragmentNamesElement(document),
      selector,
      label,
    };
  }

  /**
   * @param {unknown} ref
   * @returns {Element|object} The element `ref` names, or the answer that
   *   says why there is none.
   */
  #element(ref) {
    const document = this.document;
    if (!document?.documentElement) {
      return NO_DOCUMENT;
    }
    return this.#refs.resolve(document, ref) ?? STALE_REF;
  }

  async #click({ ref }) {
    const el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    // A frame's content is another document, which may be another site's
    // page with the person signed in. A page can give a frame any role, so
    // a ref to one is never clicked into.
    if (FRAME_LIKE.has(el.localName)) {
      return NOT_CLICKABLE;
    }
    // Files reach a page only through `upload_file` (spec §4.4).
    if (opensFilePicker(el)) {
      return OPENS_FILE_PICKER;
    }
    // A page's own `click()` on a hidden file input asks for a picker that
    // the click above cannot foresee. The picker is refused, and the answer
    // tells the agent the element opens one (`#inputOpenedBy`).
    const document = this.document;
    let filePicker = false;
    const observer = subject => {
      filePicker ||= isFileInput(subject) && subject.ownerDocument === document;
    };
    Services.obs.addObserver(observer, PICKER_OPENING);
    let refused;
    try {
      refused = await this.#clickOn(el, { picker: false });
    } finally {
      Services.obs.removeObserver(observer, PICKER_OPENING);
    }
    return refused ?? (filePicker ? { ref, filePicker } : { ref });
  }

  /**
   * Clicks `el` where a person would, once it is in view and nothing covers
   * it.
   *
   * @param {Element} el
   * @param {object} options
   * @param {boolean} options.picker Whether the click may land on a file
   *   input or a label for one. Only `upload_file` lets it, to learn which
   *   input the element opens.
   * @returns {Promise<object|null>} The answer that says why the click was
   *   refused, or null once it is made.
   */
  async #clickOn(el, { picker }) {
    // Instantly, so the box read next is where the element ends up even on
    // a page that scrolls smoothly.
    el.scrollIntoView({
      block: "center",
      inline: "center",
      behavior: "instant",
    });
    // The first box with an area, as Marionette takes it
    // (`dom.getFirstNonZeroRect`): a link that wraps has one box per line,
    // and the middle of their union can fall between the lines.
    const rect = [...el.getClientRects()].find(r => r.width && r.height);
    if (!rect) {
      return NOT_VISIBLE;
    }
    // The checks and both halves of the click run in this one callback, so
    // no page script runs between a check and the event it allows except
    // the press's own handlers, which the second check is for.
    return this.#input(async win => {
      const point = inViewCentre(rect, win);
      if (!point) {
        return NOT_VISIBLE;
      }
      const { x, y } = point;
      if (!clickReaches(el, x, y)) {
        return CLICK_INTERCEPTED;
      }
      // What the click lands on can be a label of its own inside `el`.
      if (!picker && opensFilePicker(el.ownerDocument.elementFromPoint(x, y))) {
        return OPENS_FILE_PICKER;
      }
      await lazy.event.synthesizeMouseAtPoint(x, y, { type: "mousedown" }, win);
      // The user can take the tab while the press is handled. The button is
      // let go away from the page, so no click lands for the agent.
      if (this.#userHeld) {
        await lazy.event.synthesizeMouseAtPoint(
          -1,
          -1,
          { type: "mouseup" },
          win
        );
        return USER_IN_CONTROL;
      }
      // A press handler can raise a cover, or move the element, before the
      // release. Released there, the click would go to what is there now.
      if (!el.isConnected || !clickReaches(el, x, y)) {
        await lazy.event.synthesizeMouseAtPoint(
          -1,
          -1,
          { type: "mouseup" },
          win
        );
        return PRESS_INTERCEPTED;
      }
      await lazy.event.synthesizeMouseAtPoint(x, y, { type: "mouseup" }, win);
      return null;
    });
  }

  /**
   * Types `text` into the field `ref` names, over what it holds unless
   * `clear` is false. A date or time field takes `text` as its value, as
   * the browser's picker would set it.
   *
   * @param {{ref: string, text: string, clear?: boolean}} options
   * @returns {Promise<object>}
   */
  async #type({ ref, text, clear }) {
    const el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    const kind = editKind(el);
    if (!kind || typeof text !== "string") {
      return NOT_EDITABLE;
    }
    if (kind === "picker") {
      // The value is set without keys, so nothing about the input itself
      // would stop it; a field a person could not reach is refused here.
      if (
        el.disabled ||
        el.closest("[inert]") ||
        !el.checkVisibility({ checkVisibilityCSS: true })
      ) {
        return NOT_FOCUSABLE;
      }
      this.#refuseIfHeld();
      el.focus();
      if (!holdsFocus(el)) {
        return NOT_FOCUSABLE;
      }
      await this.#input(win => {
        el.value = text;
        el.dispatchEvent(new win.Event("input", { bubbles: true }));
        el.dispatchEvent(new win.Event("change", { bubbles: true }));
      });
      return { value: fieldValue(el) };
    }
    // Keys go to whatever has focus. A field that cannot take focus, or a
    // page that moves focus away when it does, would put the text in
    // another field, so nothing is typed unless the field holds focus.
    this.#refuseIfHeld();
    el.focus();
    if (!holdsFocus(el)) {
      return NOT_FOCUSABLE;
    }
    const selection = this.contentWindow.getSelection();
    if (clear === false) {
      if (el.isContentEditable) {
        selection.selectAllChildren(el);
        selection.collapseToEnd();
      } else if (el.selectionStart !== null) {
        el.setSelectionRange(el.value.length, el.value.length);
      }
    } else if (el.isContentEditable) {
      selection.selectAllChildren(el);
    } else {
      el.select();
    }
    const emptying = clear !== false && text === "" && fieldValue(el) !== "";
    const toEnd =
      clear === false && !el.isContentEditable && el.selectionStart === null;
    const keys = [];
    if (toEnd) {
      // `email` and `number` inputs have no selection API to move the caret
      // with, so it is moved the way a person would.
      keys.push(lazy.keyData.getData(NAMED_KEYS.End));
    }
    if (emptying) {
      keys.push(lazy.keyData.getData(NAMED_KEYS.Backspace));
    }
    for (const c of text) {
      keys.push(charData(c));
    }
    // A key's handlers can move focus too, so focus is checked before each.
    const kept = await this.#input(win => {
      for (const key of keys) {
        this.#refuseIfHeld();
        if (!holdsFocus(el)) {
          return false;
        }
        lazy.event.sendSingleKey(key, win);
      }
      return true;
    });
    return kept ? { value: fieldValue(el) } : NOT_FOCUSABLE;
  }

  async #select({ ref, values }) {
    const el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    if (el.localName !== "select") {
      return NOT_A_SELECT;
    }
    if (el.matches(":disabled")) {
      return NOT_EDITABLE;
    }
    if (!Array.isArray(values) || !values.length) {
      return NO_SUCH_OPTION;
    }
    if (!el.multiple && values.length > 1) {
      return ONE_OPTION;
    }
    const options = [...el.options].filter(o => !o.matches(":disabled"));
    const chosen = new Set();
    for (const value of values) {
      const option = options.find(
        o => o.value === value || o.label.trim() === value
      );
      if (!option) {
        return NO_SUCH_OPTION;
      }
      chosen.add(option);
    }
    await this.#input(win => {
      for (const option of el.options) {
        // A disabled option keeps its state, as it does for a person.
        if (
          (el.multiple || chosen.has(option)) &&
          !option.matches(":disabled")
        ) {
          option.selected = chosen.has(option);
        }
      }
      el.dispatchEvent(new win.Event("input", { bubbles: true }));
      el.dispatchEvent(new win.Event("change", { bubbles: true }));
    });
    return {};
  }

  async #press({ keys }) {
    if (!Array.isArray(keys)) {
      return UNKNOWN_KEY;
    }
    // Every key is checked before any is sent, so a bad key sends nothing.
    const data = [];
    for (const key of keys) {
      if (typeof key !== "string") {
        return UNKNOWN_KEY;
      }
      if (Object.hasOwn(NAMED_KEYS, key)) {
        data.push(lazy.keyData.getData(NAMED_KEYS[key]));
      } else if ([...key].length === 1) {
        data.push(charData(key));
      } else {
        return UNKNOWN_KEY;
      }
    }
    // A key that activates a focused file input opens its picker, as a
    // click would.
    if (
      keys.some(key => ACTIVATING_KEYS.has(key)) &&
      isFileInput(focusedElement(this.document))
    ) {
      return OPENS_FILE_PICKER;
    }
    await this.#input(win => {
      for (const key of data) {
        this.#refuseIfHeld();
        lazy.event.sendSingleKey(key, win);
      }
    });
    return {};
  }

  /**
   * @param {Element} el A file input.
   * @param {number} count How many files it is to take.
   * @returns {object|null} The answer that says why `el` cannot take
   *   `count` files, or null when it can. A disabled input is one a person
   *   could not use either.
   */
  #refusesFiles(el, count) {
    if (el.disabled) {
      return NOT_EDITABLE;
    }
    if (!Number.isInteger(count) || count < 1 || (count > 1 && !el.multiple)) {
      return BAD_FILE;
    }
    return null;
  }

  /**
   * Checks `ref` before the user is asked about an upload. A ref to another
   * element is checked only for being one a click could reach: which input
   * it opens is learnt by clicking it, which waits for the user's answer.
   *
   * @param {{ref: unknown, count: number}} options
   * @returns {object}
   */
  #fileInput({ ref, count }) {
    const el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    if (!isFileInput(el)) {
      return FRAME_LIKE.has(el.localName) ? NOT_FILE_INPUT : {};
    }
    return this.#refusesFiles(el, count) ?? {};
  }

  /**
   * The file input a click on `el` opens. Pages commonly hide their file
   * input and open it from a button of their own with `click()`, sometimes
   * on an input they never put in the document. Gecko names the input
   * whose picker is opening (`HTMLInputElement::InitFilePicker`), the
   * notification WebDriver BiDi's `input.fileDialogOpened` is made from.
   *
   * No picker shows: `refusesFilePicker` turns down every picker in a tab
   * an agent controls, and the input then fires `cancel`. The page is
   * given files in place of a choice, so that `cancel` is kept from it, and
   * the files are given once it has come, after the picker has closed.
   *
   * @param {Element} el
   * @returns {Promise<Element|object>} The input, or the answer that says
   *   why there is none.
   */
  async #inputOpenedBy(el) {
    const document = this.document;
    const { promise: cancelled, resolve } = Promise.withResolvers();
    let opened = null;
    const observer = subject => {
      if (
        opened ||
        !isFileInput(subject) ||
        subject.ownerDocument !== document
      ) {
        return;
      }
      opened = subject;
      // Listened for where the event starts its way to the input, so the
      // page's own listeners on the way never see it: the window root for an
      // input in the document, and the root of a shadow tree or of an input
      // outside the document, which a `cancel` does not leave.
      const root = subject.getRootNode();
      const target = root === document ? this.contentWindow.windowRoot : root;
      const swallow = event => {
        if (event.target !== subject) {
          return;
        }
        event.stopImmediatePropagation();
        target.removeEventListener("cancel", swallow, true);
        resolve();
      };
      target.addEventListener("cancel", swallow, true);
    };
    Services.obs.addObserver(observer, PICKER_OPENING);
    let refused;
    try {
      refused = await this.#clickOn(el, { picker: true });
      if (!refused && !opened) {
        // A page can open its input from a microtask or a timer the click
        // started.
        await new Promise(r => lazy.setTimeout(r, PICKER_WAIT_MS));
      }
    } finally {
      Services.obs.removeObserver(observer, PICKER_OPENING);
    }
    if (refused) {
      return refused;
    }
    if (!opened) {
      return OPENS_NO_PICKER;
    }
    let timer;
    const late = new Promise(r => {
      timer = lazy.setTimeout(() => r(true), PICKER_ANSWER_MS);
    });
    const timedOut = await Promise.race([cancelled, late]);
    lazy.clearTimeout(timer);
    if (timedOut) {
      // Only a tab the user took back shows its picker, and then the picker
      // is theirs.
      this.#refuseIfHeld();
      return PAGE_UNRESPONSIVE;
    }
    return opened;
  }

  /**
   * Gives the input its files the way WebDriver BiDi's `input.setFiles` does
   * (remote/webdriver-bidi/modules/windowglobal/input.sys.mjs):
   * `mozSetFileArray`, then the `input` and `change` events a picker fires.
   * The parent made the files from bytes it read (`SvalAgentPageParent.upload`).
   * A ref to another element gives its files to the input a click on it
   * opens (`#inputOpenedBy`).
   *
   * @param {{ref: string, files: File[]}} options
   * @returns {Promise<object>}
   */
  async #upload({ ref, files }) {
    if (!Array.isArray(files) || !files.every(f => File.isInstance(f))) {
      return BAD_FILE;
    }
    let el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    if (!isFileInput(el)) {
      if (FRAME_LIKE.has(el.localName)) {
        return NOT_FILE_INPUT;
      }
      el = await this.#inputOpenedBy(el);
      if (!Element.isInstance(el)) {
        return el;
      }
    }
    const refused = this.#refusesFiles(el, files.length);
    if (refused) {
      return refused;
    }
    await this.#input(win => {
      el.mozSetFileArray(files);
      el.dispatchEvent(
        new win.Event("input", { bubbles: true, composed: true })
      );
      el.dispatchEvent(new win.Event("change", { bubbles: true }));
    });
    return {};
  }

  /**
   * Scrolls `ref` into view, or scrolls toward `direction` by `amount`
   * times 80% of the scroller's size.
   *
   * The scroll is made directly and at once. A synthesized wheel event
   * scrolls through the async scroll path, which moves only on refresh
   * driver ticks, and an agent's window is often not painting.
   *
   * The answer waits for the page to see the scroll (`scrolled`), so what
   * it sends from its scroll listeners falls in the input's action window.
   *
   * @param {{ref?: string, direction?: string, amount?: number}} options
   * @returns {Promise<object>}
   */
  async #scroll({ ref, direction, amount }) {
    if (ref !== undefined && ref !== null) {
      const el = this.#element(ref);
      if (!Element.isInstance(el)) {
        return el;
      }
      await scrolled(this.contentWindow, () => {
        const before = el.getBoundingClientRect();
        el.scrollIntoView({
          block: "center",
          inline: "center",
          behavior: "instant",
        });
        const after = el.getBoundingClientRect();
        return before.top !== after.top || before.left !== after.left;
      });
      return {};
    }
    const win = this.contentWindow;
    if (!win?.document?.documentElement) {
      return NO_DOCUMENT;
    }
    const steps = Number.isInteger(amount)
      ? Math.min(Math.max(amount, 1), 10)
      : 1;
    const horizontal = direction === "left" || direction === "right";
    const sign = direction === "up" || direction === "left" ? -1 : 1;
    const target = scrollerAt(win, horizontal, sign);
    const screen = target
      ? target[horizontal ? "clientWidth" : "clientHeight"]
      : win[horizontal ? "innerWidth" : "innerHeight"];
    const by = sign * screen * 0.8 * steps;
    const position = () =>
      target
        ? target[horizontal ? "scrollLeft" : "scrollTop"]
        : win[horizontal ? "scrollX" : "scrollY"];
    await scrolled(win, () => {
      const before = position();
      (target ?? win).scrollBy({
        left: horizontal ? by : 0,
        top: horizontal ? 0 : by,
        behavior: "instant",
      });
      return position() !== before;
    });
    return {};
  }

  /**
   * What `SvalAgentChallenge.classify` needs to tell a human-verification
   * check: the page's own markers of one, and each frame a person could see,
   * by its address and size, and each box a vendor draws its puzzle in
   * (`CHALLENGE_BOXES`), by its vendor and size. Only booleans, frame
   * addresses, vendor names and sizes leave the page, and they go to the
   * parent alone, which answers the agent with a vendor name at most.
   * Nothing here runs the page's script.
   *
   * @returns {{frames: Array<{src: string, width: number, height: number, visible: boolean}>, boxes: Array<{vendor: string, width: number, height: number, visible: boolean}>, markers: object}}
   */
  #challenge() {
    const win = this.contentWindow;
    const doc = win?.document;
    if (!doc?.documentElement) {
      return { frames: [], boxes: [], markers: {} };
    }
    const markers = {
      perimeterx: !!doc.querySelector(
        'meta[name="description"][content="px-captcha"]'
      ),
      responded: [...doc.querySelectorAll(CHALLENGE_ANSWERS)].some(
        el => typeof el.value === "string" && el.value !== ""
      ),
    };
    const measure = el => {
      const rect = el.getBoundingClientRect();
      const inView =
        rect.right > 0 &&
        rect.bottom > 0 &&
        rect.left < win.innerWidth &&
        rect.top < win.innerHeight;
      return {
        width: rect.width,
        height: rect.height,
        visible:
          inView &&
          el.checkVisibility({ checkOpacity: true, checkVisibilityCSS: true }),
      };
    };
    const frames = [];
    for (const el of doc.querySelectorAll("iframe")) {
      if (frames.length >= MAX_CHALLENGE_FRAMES) {
        break;
      }
      const src = el.src;
      if (!/^https?:/i.test(src)) {
        continue;
      }
      frames.push({ src, ...measure(el) });
    }
    const boxes = [];
    for (const [vendor, selector] of CHALLENGE_BOXES) {
      for (const el of doc.querySelectorAll(selector)) {
        if (boxes.length >= MAX_CHALLENGE_FRAMES) {
          break;
        }
        boxes.push({ vendor, ...measure(el) });
      }
    }
    return { frames, boxes, markers };
  }

  /**
   * Draws the part of the page the tab shows, as WebDriver BiDi's screenshot
   * takes it for the viewport (`_getScreenshotRect`), `scale` pixels to a
   * CSS pixel, with `drawWindow` in this process.
   *
   * A frame in another process is left blank, because its pixels are not in
   * this one: drawing to a canvas that does not record, layout draws a remote
   * frame as nothing (nsSubDocumentFrame.cpp `nsDisplayRemote::Paint`). With
   * Fission every frame from another site is in another process. A frame in
   * this process is drawn, so the documents of those frames are listed, in
   * the same turn as the draw, for the parent to check. The canvas is read
   * with willReadFrequently, which keeps it in software and off the GPU
   * process's recording canvas.
   *
   * `drawWindow` paints a video's decrypted frames, though Gecko keeps them
   * out of a page's own canvas (nsLayoutUtils `SurfaceFromElement` refuses
   * `ContainsRestrictedContent`), so every video holding MediaKeys is painted
   * over in the same turn as the draw, before any of the page's script can
   * run. A Widevine Verified Media Path audit reviews every capture path.
   *
   * @param {object} data
   * @param {number} data.scale Pixels drawn per CSS pixel.
   * @returns {{data: string, frames: number[]}|object} The drawing as a
   *   base64 PNG, and the inner window ids of the frames it drew.
   */
  #draw({ scale }) {
    const win = this.contentWindow;
    if (!win?.document?.documentElement) {
      return NO_DOCUMENT;
    }
    if (!(scale > 0 && scale <= 1)) {
      throw new Error("bad scale");
    }
    const x = win.visualViewport.pageLeft;
    const y = win.visualViewport.pageTop;
    const width = win.innerWidth;
    const height = win.innerHeight;
    if (!(width > 0 && height > 0)) {
      throw new Error("empty viewport");
    }
    const canvas = win.document.createElementNS(
      "http://www.w3.org/1999/xhtml",
      "canvas"
    );
    canvas.width = Math.max(1, Math.round(width * scale));
    canvas.height = Math.max(1, Math.round(height * scale));
    const ctx = canvas.getContext("2d", { willReadFrequently: true });
    ctx.scale(scale, scale);
    const frames = this.#framesInProcess();
    ctx.drawWindow(win, x, y, width, height, "rgb(255,255,255)");
    for (const id of this.#framesInProcess()) {
      if (!frames.includes(id)) {
        frames.push(id);
      }
    }
    this.#coverProtectedVideos(ctx, win.scrollX - x, win.scrollY - y);
    const url = canvas.toDataURL("image/png");
    return { data: url.slice(url.indexOf(",") + 1), frames };
  }

  /**
   * Paints black over every video holding MediaKeys in the page and its
   * frames in this process, shadow trees included. `getBoxQuads` relative to
   * the top document gives each video's corners in its viewport, with
   * transforms and frame offsets applied; `dx` and `dy` move them to the
   * canvas. The outline is stroked as well as filled, so no antialiased
   * edge of the frame survives.
   *
   * @param {CanvasRenderingContext2D} ctx Scaled to CSS pixels.
   * @param {number} dx
   * @param {number} dy
   */
  #coverProtectedVideos(ctx, dx, dy) {
    const top = this.contentWindow.document;
    const videos = [];
    const collect = root => {
      for (const el of root.querySelectorAll("*")) {
        if (HTMLVideoElement.isInstance(el) && el.mediaKeys) {
          videos.push(el);
        }
        if (el.openOrClosedShadowRoot) {
          collect(el.openOrClosedShadowRoot);
        }
      }
    };
    for (const context of this.browsingContext.getAllBrowsingContextsInSubtree()) {
      const doc = context.docShell?.domWindow?.document;
      if (doc) {
        collect(doc);
      }
    }
    ctx.fillStyle = "rgb(0,0,0)";
    ctx.strokeStyle = "rgb(0,0,0)";
    ctx.lineWidth = 2;
    for (const video of videos) {
      for (const quad of video.getBoxQuads({ relativeTo: top })) {
        ctx.beginPath();
        for (const p of [quad.p1, quad.p2, quad.p3, quad.p4]) {
          ctx.lineTo(p.x + dx, p.y + dy);
        }
        ctx.closePath();
        ctx.fill();
        ctx.stroke();
      }
    }
  }

  /**
   * @returns {number[]} The inner window ids of the documents in this
   *   process that the page's frames, at any depth, show now. A frame here
   *   with no window is 0, which names no document and so is refused.
   */
  #framesInProcess() {
    const top = this.browsingContext;
    const ids = [];
    for (const context of top.getAllBrowsingContextsInSubtree()) {
      if (context !== top && context.docShell) {
        ids.push(
          context.docShell.domWindow?.windowGlobalChild?.innerWindowId ?? 0
        );
      }
    }
    return ids;
  }

  /**
   * @param {{after?: number, limit?: number}} options
   * @returns {object} `ConsoleWatch.read`'s answer.
   */
  #consoleMessages({ after, limit }) {
    if (!this.#console) {
      return { error: "page_failed" };
    }
    return this.#console.read({
      after: clamp(after, 0, Number.MAX_SAFE_INTEGER),
      limit: clamp(limit, 1, MAX_CONSOLE_MESSAGES) || 1,
    });
  }

  /**
   * Runs an agent's script in the page's own global, where the page's
   * variables and libraries are, as WebDriver BiDi's `script.evaluate` runs
   * one (`WindowRealm.executeInRealm`): through `Debugger`, so the page's
   * own CSP does not stop it and its code cannot see the call. A promise it
   * answers with is awaited, as BiDi's `awaitPromise` does.
   *
   * @param {{expression: string}} data
   * @returns {Promise<object>} `{type, value, truncated}` for the
   *   completion value (`jsonOf`), or `{exception}` for what it threw.
   */
  async #evaluate({ expression }) {
    const win = this.contentWindow;
    if (!win || typeof expression !== "string") {
      return NO_DOCUMENT;
    }
    // A script run while a dialog holds the page would run inside the
    // dialog's nested event loop, and one run once the user holds the tab
    // would act in their page.
    this.#refuseIfHeld();
    const global = lazy.dbg.makeGlobalObjectReference(win);
    const completion = global.executeInGlobal(expression, {
      url: EVAL_URL,
      bypassCSP: true,
    });
    // A script the slow script dialog stopped ends with no completion.
    if (!completion) {
      return exceptionOf("The script was stopped.", null);
    }
    if ("throw" in completion) {
      return exceptionOf(rawOf(completion.throw), completion.stack);
    }
    const answer = completion.return;
    if (isObject(answer) && answer.isPromise) {
      let settledValue;
      try {
        settledValue = await answer.unsafeDereference();
      } catch (reason) {
        return exceptionOf(
          reason,
          answer.promiseResolutionSite || answer.promiseAllocationSite
        );
      }
      if (this.#destroyed) {
        return PAGE_CHANGED;
      }
      return this.#scriptValue(settledValue);
    }
    return this.#scriptValue(rawOf(answer));
  }

  /**
   * @param {unknown} value A value of the page's, seen through an Xray.
   * @returns {{type: string, value: unknown, truncated?: boolean}}
   */
  #scriptValue(value) {
    const { value: json, truncated } = jsonOf(value, node =>
      this.#describeNode(node)
    );
    return {
      type: value === null ? "null" : typeof value,
      value: json,
      ...(truncated ? { truncated } : {}),
    };
  }

  /**
   * @param {Node} node
   * @returns {string} The node as a tag, with its id and classes, and the
   *   ref the agent's snapshot gave it, so the agent can act on it.
   */
  #describeNode(node) {
    if (!Element.isInstance(node)) {
      return node.nodeName;
    }
    let tag = `<${node.localName}`;
    const id = node.getAttribute("id");
    if (id) {
      tag += ` id="${cap(id, 100)}"`;
    }
    const classes = node.getAttribute("class");
    if (classes) {
      tag += ` class="${cap(classes, 200)}"`;
    }
    tag += ">";
    const ref = this.#refs.refOf(node);
    return ref ? `${tag} [${ref}]` : tag;
  }

  /**
   * The CSS rules that style the element `ref` names, as the DevTools
   * Rules view finds them (`CssLogic`): the page's own style sheets'
   * rules from `InspectorUtils.getMatchingCSSRules`, most specific last,
   * then the element's `style` attribute. Rules of the browser's own
   * sheets are left out. Past `MAX_DEVTOOLS_CHARS`, the least specific
   * rules go first.
   *
   * @param {{ref: string, properties?: string[], pseudo?: string}} data
   *   `properties` names the computed values wanted, which are otherwise
   *   those of every property the rules set. `pseudo` reads a pseudo
   *   element of the element's, such as `::before`.
   * @returns {{rules: object[], computed: object, truncated?: boolean}|object}
   */
  #styles({ ref, properties, pseudo }) {
    const el = this.#element(ref);
    if (!Element.isInstance(el)) {
      return el;
    }
    const pseudoName = typeof pseudo === "string" ? pseudo : "";
    const sheetRules = [];
    let attribute = null;
    for (const rule of InspectorUtils.getMatchingCSSRules(el, pseudoName) ??
      []) {
      if (rule.declarationOrigin === "style-attribute") {
        attribute = {
          source: "style attribute",
          declarations: declarationsOf(rule.style),
        };
        continue;
      }
      const sheet = rule.parentStyleSheet;
      if (rule.declarationOrigin || sheet?.parsingMode !== "author") {
        continue;
      }
      const styleRule = styleRuleOf(rule);
      let matched = null;
      for (let i = 0; styleRule && i < styleRule.selectorCount; i++) {
        if (styleRule.selectorMatchesElement(i, el, pseudoName)) {
          matched = styleRule.selectorTextAt(i);
          break;
        }
      }
      sheetRules.push({
        selector: styleRule?.selectorText ?? null,
        matched_selector: matched,
        source: sheet.href ?? "inline",
        line: InspectorUtils.getRuleLine(rule),
        column: InspectorUtils.getRuleColumn(rule),
        declarations: declarationsOf(rule.style),
      });
    }
    let left = MAX_DEVTOOLS_CHARS;
    let truncated = false;
    const rules = [];
    for (const rule of [attribute, ...sheetRules.reverse()]) {
      if (!rule) {
        continue;
      }
      left -= JSON.stringify(rule).length;
      if (left < 0) {
        truncated = true;
        break;
      }
      rules.unshift(rule);
    }
    const names = Array.isArray(properties)
      ? properties.filter(p => typeof p === "string")
      : [
          ...new Set(
            rules.flatMap(rule => rule.declarations.map(d => d.property))
          ),
        ];
    const style = this.contentWindow.getComputedStyle(el, pseudoName || null);
    const computed = {};
    for (const name of names.slice(0, MAX_COMPUTED)) {
      computed[name] = cap(style.getPropertyValue(name), MAX_CSS_VALUE);
    }
    return { rules, computed, ...(truncated ? { truncated } : {}) };
  }

  /**
   * @param {object} data
   * @param {number} data.firstRef Where the tab's ref numbers are up to. A
   *   page the tab showed before had its own table, so this table numbers
   *   new refs from there, and no ref number is ever used twice in a tab.
   * @param {string} [data.ref] Outlines this element's subtree alone.
   * @param {boolean} [data.viewportOnly] Lists only what shows in the
   *   viewport.
   * @returns {object}
   */
  #snapshot({ firstRef, ref, viewportOnly }) {
    const document = this.document;
    if (!document?.documentElement) {
      return NO_DOCUMENT;
    }
    let root;
    if (ref !== undefined && ref !== null) {
      root = this.#refs.resolve(document, ref);
      if (!root) {
        return STALE_REF;
      }
    }
    if (Number.isSafeInteger(firstRef) && firstRef > 0) {
      this.#refs.startAt(firstRef);
    }
    const start = this.#refs.next;
    const outline = snapshotOf(document, this.#refs, {
      root,
      viewportOnly: viewportOnly === true,
    });
    const nextRef = this.#refs.next;
    if (nextRef - start > MAX_NEW_REFS) {
      // The parent reserved only this many numbers for the snapshot.
      throw new Error("snapshot handed out more refs than reserved");
    }
    return {
      ...outline,
      nextRef,
      fragmentNamesElement: fragmentNamesElement(document),
    };
  }

  /**
   * `element`'s markup with every secret field's value taken out. The copy
   * is made in a document of its own, which has no window, so cloning loads
   * no images and runs none of the page's code. Fields are matched between
   * the page and the copy by their order in the tree, which `importNode`
   * keeps.
   *
   * @param {Element} element
   * @returns {string}
   */
  #cleanMarkup(element) {
    const inert = element.ownerDocument.implementation.createHTMLDocument("");
    const copy = inert.importNode(element, true);
    const fields = [...element.querySelectorAll(FIELDS)];
    const copies = [...copy.querySelectorAll(FIELDS)];
    if (element.matches(FIELDS)) {
      fields.unshift(element);
      copies.unshift(copy);
    }
    fields.forEach((field, i) => {
      if (isSecret(field)) {
        copies[i].removeAttribute("value");
        copies[i].textContent = "";
      }
    });
    return copy.outerHTML;
  }

  /**
   * @param {string} text
   * @param {number} offset
   * @param {number} chunk
   * @returns {{offset: number, nextOffset: number|null, total: number}} where
   *   the chunk of `text` that starts at `offset` runs to, in the shape
   *   `get_page_source` and `get_page_text` both answer with.
   */
  #chunkOf(text, offset, chunk) {
    const total = text.length;
    const start = clamp(offset, 0, total);
    const size =
      clamp(chunk, SOURCE_CHUNK_DEFAULT, SOURCE_CHUNK_MAX) ||
      SOURCE_CHUNK_DEFAULT;
    const end = Math.min(start + size, total);
    return {
      offset: start,
      nextOffset: end < total ? end : null,
      total,
      slice: text.slice(start, end),
    };
  }

  /**
   * @param {unknown} ref An element's ref, or absent for the whole page.
   * @returns {Element|{error: string}} the element, or the error that
   *   answers when the page or the ref is gone.
   */
  #scope(ref) {
    const document = this.document;
    if (!document?.documentElement) {
      return NO_DOCUMENT;
    }
    if (ref === undefined || ref === null) {
      return document.documentElement;
    }
    return this.#refs.resolve(document, ref) ?? STALE_REF;
  }

  #source({ ref, offset, chunk }) {
    const element = this.#scope(ref);
    if (!Element.isInstance(element)) {
      return element;
    }
    const { slice, ...where } = this.#chunkOf(
      this.#cleanMarkup(element),
      offset,
      chunk
    );
    return { html: slice, ...where };
  }

  /**
   * The text `ref`'s element, or the page, draws, in reading order: what
   * `innerText` gives, which takes no value from a field. An element the
   * page does not render is refused, because `innerText` answers its
   * `textContent` instead, which holds the source of scripts and the text of
   * a secret field that `get_page_source` blanks.
   *
   * @param {object} data
   * @param {string} [data.ref] An element's ref; the whole page when absent.
   * @param {number} [data.offset]
   * @param {number} [data.chunk]
   * @returns {object}
   */
  #text({ ref, offset, chunk }) {
    const element = this.#scope(ref);
    if (!Element.isInstance(element)) {
      return element;
    }
    if (!element.checkVisibility()) {
      return STALE_REF;
    }
    const { slice, ...where } = this.#chunkOf(
      element.innerText ?? element.textContent ?? "",
      offset,
      chunk
    );
    return { text: slice, ...where };
  }

  /**
   * Waits for `text` in the page's rendered text. It is read again once the
   * document has changed, at most once every `POLL_MS`, since reading
   * `innerText` lays the page out and serializes all of its text. Attribute
   * changes count: a class or a `hidden` can show text a page already holds.
   * What changes no node, as a style sheet or a transition finishing, is
   * seen within `RECHECK_MS`.
   *
   * @param {{text: string, timeoutMs: number}} data
   * @returns {Promise<{found: boolean}|object>}
   */
  async #waitForText({ text, timeoutMs }) {
    if (typeof text !== "string") {
      return { found: false };
    }
    const deadline = Date.now() + clamp(timeoutMs, 0, MAX_WAIT_MS);
    const gone = () =>
      this.#destroyed ||
      !this.manager?.isCurrentGlobal ||
      this.manager.windowContext?.isInBFCache;
    if (gone()) {
      return PAGE_CHANGED;
    }
    const win = this.contentWindow;
    let changed = true;
    let wake = null;
    const observer = new win.MutationObserver(() => {
      changed = true;
      wake?.();
    });
    observer.observe(this.document, {
      subtree: true,
      childList: true,
      characterData: true,
      attributes: true,
    });
    const onGone = () => {
      changed = true;
      wake?.();
    };
    const options = { mozSystemGroup: true };
    win.addEventListener("pagehide", onGone, options);
    this.#wakes.add(onGone);
    const sleep = (ms, wakes) =>
      new Promise(resolve => {
        const timer = lazy.setTimeout(resolve, ms);
        if (wakes) {
          wake = () => {
            lazy.clearTimeout(timer);
            resolve();
          };
        }
      }).finally(() => {
        wake = null;
      });
    try {
      for (;;) {
        if (gone()) {
          return PAGE_CHANGED;
        }
        if (changed) {
          changed = false;
          if (this.document?.body?.innerText.includes(text)) {
            return { found: true };
          }
        }
        if (deadline - Date.now() <= 0) {
          return { found: false };
        }
        await sleep(Math.min(POLL_MS, deadline - Date.now()), false);
        if (!changed && !gone() && deadline - Date.now() > 0) {
          await sleep(Math.min(RECHECK_MS, deadline - Date.now()), true);
          changed = true;
        }
      }
    } finally {
      this.#wakes.delete(onGone);
      observer.disconnect();
      win.removeEventListener("pagehide", onGone, options);
    }
  }
}

/**
 * The events at which a secret field's value can leave its page, all heard
 * from inside a shadow root: `focusout` and `keydown` are composed, and a
 * listener on the tab's chrome event handler hears them before the page
 * does, so a value is sent before a page's own handler for the blur, the
 * click that caused it or Enter reads the field. `DOMFormBeforeSubmit` is
 * sent to chrome alone before every form submission, a script's `submit()`
 * included (`HTMLFormElement::SubmitSubmission`), wherever the form is.
 * `change` is not composed, so it is heard from fields outside a shadow
 * root alone.
 */
const SECRET_EVENTS = [
  "change",
  "focusout",
  "keydown",
  "DOMFormBeforeSubmit",
  "pagehide",
];

/**
 * @param {Document|ShadowRoot} root
 * @returns {Element[]} The `input` and `textarea` elements under `root`,
 *   those in open and closed shadow roots included.
 */
function fieldsIn(root) {
  const fields = [];
  const roots = [root];
  while (roots.length) {
    const next = roots.pop();
    fields.push(...next.querySelectorAll("input, textarea"));
    for (const el of next.querySelectorAll("*")) {
      const shadow = el.openOrClosedShadowRoot;
      if (shadow && !shadow.isUAWidget()) {
        roots.push(shadow);
      }
    }
  }
  return fields;
}

/**
 * Reports the values of one document's secret fields (`isSecret`), which
 * a snapshot never shows, so the network tools blank them wherever a
 * request carried them (`SvalAgentNetwork.noteSecrets`). It runs in every
 * document of an agent's tab, its frames' included, since a frame's form
 * sends its fields as the top page's does. A value is sent each time it is
 * seen, since the recorder may have let it go since (`noteSecrets`).
 */
export class SvalAgentSecretsChild extends JSWindowActorChild {
  /** Where the events are heard, once they are listened for. */
  #events = null;

  actorCreated() {
    try {
      this.#events = this.docShell.chromeEventHandler;
      for (const type of SECRET_EVENTS) {
        this.#events.addEventListener(type, this, true);
      }
      this.#report(fieldsIn(this.document));
    } catch {}
  }

  didDestroy() {
    for (const type of SECRET_EVENTS) {
      this.#events?.removeEventListener(type, this, true);
    }
  }

  /**
   * @param {{name: string}} message `watch`, which makes the actor and asks
   *   nothing more, or `rescan`, sent as the user takes or gives back a
   *   tab: what they typed while they held it is in the page.
   */
  receiveMessage({ name }) {
    if (name === "rescan") {
      this.#report(fieldsIn(this.document));
    }
  }

  /**
   * @param {Event} event
   */
  handleEvent(event) {
    try {
      if (event.type === "keydown" && event.key !== "Enter") {
        return;
      }
      // Inside a shadow root, `target` is the host; `composedTarget` is the
      // field itself.
      const target = event.composedTarget ?? event.target;
      const doc = target?.ownerDocument ?? target;
      // The handler hears every document of the tab in this process, each
      // with an actor of its own.
      if (doc?.defaultView?.browsingContext !== this.browsingContext) {
        return;
      }
      // A form's fields can sit outside it (`form=`), so a submission or a
      // pagehide reads the whole document.
      const whole =
        event.type === "DOMFormBeforeSubmit" || event.type === "pagehide";
      this.#report(whole ? fieldsIn(doc) : [target]);
    } catch {}
  }

  /**
   * @param {Element[]} fields
   */
  #report(fields) {
    const values = [];
    for (const el of fields) {
      if (isSecret(el) && el.value) {
        values.push(el.value);
      }
    }
    if (values.length) {
      this.sendAsyncMessage("secrets", { values });
    }
  }
}
