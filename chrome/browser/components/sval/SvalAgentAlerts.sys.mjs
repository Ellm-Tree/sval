/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The alerts agents raise (agent-control spec §5.1, §5.2, §5.6): the
 * Pair/Deny request a pairing raises, and a generic one that asks one
 * question with a choice of answers. Each is a line in the notices popover
 * (`SvalAgentRequestLine`), which opens itself in the window the user is
 * using. The agent's own window is usually behind the user's, and a
 * window-modal dialog would block the window the user browses in.
 */

import { STATE_TOPIC } from "moz-src:///browser/components/sval/SvalAgentConst.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { onLanguageChange } from "moz-src:///browser/components/sval/SvalText.sys.mjs";
import {
  clearInterval,
  clearTimeout,
  setInterval,
  setTimeout,
} from "resource://gre/modules/Timer.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
});

/**
 * How many seconds a tool call waits for the user's answer to an alert, as
 * Settings › Agents sets it. Read as each call first waits.
 */
export const APPROVAL_WAIT_PREF = "browser.sval.agents.approvalWaitSeconds";

/** The wait when the setting holds nothing usable: an hour. */
export const DEFAULT_APPROVAL_WAIT_SECONDS = 3600;

/**
 * @returns {number} How long a call waits for the user, in milliseconds
 *   (`APPROVAL_WAIT_PREF`).
 */
export function approvalWaitMs() {
  const seconds = Services.prefs.getIntPref(
    APPROVAL_WAIT_PREF,
    DEFAULT_APPROVAL_WAIT_SECONDS
  );
  return (seconds > 0 ? seconds : DEFAULT_APPROVAL_WAIT_SECONDS) * 1000;
}

/** How often a waiting call that carries a progress token is told so. */
export const PROGRESS_EVERY_MS = 10_000;

/** What a waiting call's progress says, which the agent's client shows. */
export const WAITING_MESSAGE = "Waiting for you to answer in Sval";

/**
 * How many of one connection's calls may wait for the user at once. Each
 * holds an alert open, or a place in one, and the agent can start more while
 * they wait.
 */
export const MAX_WAITING_CALLS = 8;

/** The longest string Sval takes as a progress token. */
const MAX_TOKEN_CHARS = 256;

/**
 * @param {unknown} token A tool call's `params._meta.progressToken`.
 * @returns {boolean} Whether it is a progress token: MCP's are a string or
 *   a number. Sval echoes it in every notification, so a long one is none.
 */
function isProgressToken(token) {
  return (
    (typeof token === "string" && token.length <= MAX_TOKEN_CHARS) ||
    (typeof token === "number" && Number.isFinite(token))
  );
}

/**
 * Something that ends once, such as a connection closing or agent access
 * going off, which every wait listening to it hears at once.
 */
export class Ending {
  #ended = false;
  #listeners = new Set();

  get ended() {
    return this.#ended;
  }

  /** How many are listening, which ends with each wait. */
  get listening() {
    return this.#listeners.size;
  }

  /**
   * @param {() => void} fn Called once, when it ends, or at once if it has.
   * @returns {() => void} Stops listening.
   */
  onEnd(fn) {
    if (this.#ended) {
      fn();
      return () => {};
    }
    this.#listeners.add(fn);
    return () => this.#listeners.delete(fn);
  }

  end() {
    if (this.#ended) {
      return;
    }
    this.#ended = true;
    const listeners = [...this.#listeners];
    this.#listeners.clear();
    for (const fn of listeners) {
      try {
        fn();
      } catch (err) {
        SvalLog.warn(`an ending's listener failed: ${SvalLog.errorName(err)}`);
      }
    }
  }
}

/**
 * One tool call's wait for the user's answer to an alert (agent-control spec
 * §5.6). Every alert a call can wait on waits through one of these.
 *
 * The answer ends the wait at once, whatever it is. So does any ending it
 * listens to: the call's connection closing, agent access going off, or the
 * agent cancelling the call (`notifications/cancelled`). A cancelled call
 * gives up every wait at once from then on. Otherwise the call waits until
 * one deadline, `approvalWaitMs()` from when it first waits. A call that
 * carries a progress token is sent `notifications/progress` as each wait
 * begins and every `PROGRESS_EVERY_MS` while it lasts, so the client shows
 * why it is waiting. `progress` rises across every wait of the call, as
 * MCP requires of one token. Nothing is sent once a wait has ended.
 *
 * At most `MAX_WAITING_CALLS` waits that share `slots`, one connection's,
 * run at once. A wait beyond that gives up at once, and `full` lets a caller
 * refuse before it raises an alert.
 *
 * Giving up never closes the alert. The answer goes on being awaited by
 * whoever else holds it, so a retry attaches to the same alert.
 */
export class ApprovalWait {
  #token;
  #notify;
  #progress = 0;
  #deadline = null;
  #ending;
  #cancel = new Ending();
  #answered = new Ending();
  #slots;
  #onWaiting;

  /**
   * @param {object} [options]
   * @param {unknown} [options.progressToken] The call's
   *   `params._meta.progressToken`; anything but a string of at most
   *   `MAX_TOKEN_CHARS` or a finite number counts as none.
   * @param {(notification: object) => void} [options.notify] Sends a
   *   notification to the agent.
   * @param {Ending} [options.ending] Ends when the call's caller is gone.
   * @param {{waiting: number}} [options.slots] How many of the connection's
   *   calls are waiting, shared by all of them.
   * @param {() => void} [options.onWaiting] Told each time a wait begins, so
   *   the connection can go on to the agent's next request meanwhile.
   */
  constructor({
    progressToken,
    notify = () => {},
    ending = null,
    slots = { waiting: 0 },
    onWaiting = () => {},
  } = {}) {
    this.#token = isProgressToken(progressToken) ? progressToken : null;
    this.#notify = notify;
    this.#ending = ending;
    this.#slots = slots;
    this.#onWaiting = onWaiting;
  }

  /** Whether the connection already has as many calls waiting as it may. */
  get full() {
    return this.#slots.waiting >= MAX_WAITING_CALLS;
  }

  get cancelled() {
    return this.#cancel.ended;
  }

  /**
   * Whether nobody is left to hear the call's answer: the agent cancelled
   * the call, or its connection closed.
   */
  get abandoned() {
    return this.#cancel.ended || !!this.#ending?.ended;
  }

  /**
   * Lets the connection go on to the agent's next request while this call
   * waits for something other than the user, such as its turn on a site
   * (`SvalAgentPolite`).
   */
  standAside() {
    try {
      this.#onWaiting();
    } catch (err) {
      SvalLog.warn(`a wait could not say it began: ${SvalLog.errorName(err)}`);
    }
  }

  /** The agent cancelled the call: every wait of it gives up, now and later. */
  cancel() {
    this.#cancel.end();
  }

  /**
   * The call was answered without waiting on its tool, as when the user
   * stops the agent: every wait of it gives up, now and later, and sends no
   * more progress for a call that has had its reply.
   */
  answeredElsewhere() {
    this.#answered.end();
  }

  #report(endings) {
    if (endings.some(e => e.ended)) {
      return;
    }
    this.#progress++;
    try {
      this.#notify({
        jsonrpc: "2.0",
        method: "notifications/progress",
        params: {
          progressToken: this.#token,
          progress: this.#progress,
          message: WAITING_MESSAGE,
        },
      });
    } catch (err) {
      SvalLog.warn(
        `agent progress could not be sent: ${SvalLog.errorName(err)}`
      );
    }
  }

  /**
   * @param {Promise<T>} answer
   * @param {() => U} onGiveUp What to settle with when the wait runs out, an
   *   ending ends, or the connection is full. A throw rejects.
   * @param {...Ending} others Endings besides the call's own, such as agent
   *   access going off.
   * @returns {Promise<T|U>}
   * @template T, U
   */
  async until(answer, onGiveUp, ...others) {
    const endings = [
      this.#cancel,
      this.#answered,
      this.#ending,
      ...others,
    ].filter(Boolean);
    if (endings.some(e => e.ended) || this.full) {
      return onGiveUp();
    }
    this.#deadline ??= ChromeUtils.now() + approvalWaitMs();
    this.standAside();
    this.#slots.waiting++;
    const stops = [];
    let timer = null;
    let ticker = null;
    const givenUp = new Promise(resolve => {
      timer = setTimeout(
        resolve,
        Math.max(this.#deadline - ChromeUtils.now(), 0)
      );
      for (const ending of endings) {
        stops.push(ending.onEnd(resolve));
      }
    });
    if (this.#token !== null) {
      this.#report(endings);
      ticker = setInterval(() => this.#report(endings), PROGRESS_EVERY_MS);
    }
    const GAVE_UP = {};
    try {
      const settled = await Promise.race([answer, givenUp.then(() => GAVE_UP)]);
      return settled === GAVE_UP ? onGiveUp() : settled;
    } finally {
      clearTimeout(timer);
      if (ticker !== null) {
        clearInterval(ticker);
      }
      for (const stop of stops) {
        stop();
      }
      this.#slots.waiting--;
    }
  }
}

/**
 * The requests waiting for the user's answer, oldest first. Each is a line
 * in the notices popover of every browser window that is not private
 * (`SvalNoticesButton`), so the user answers in whichever window they are
 * using. A request leaves the list once it is answered, or once the window
 * it is tied to closes.
 *
 * @type {Array<{kind: string, args: object, settle: (result: object|null) => void}>}
 */
const requests = [];

/** Told whenever a request comes or goes. */
const watchers = new Set();

// A request's text is formatted as its line is drawn, so the lines are
// drawn again.
onLanguageChange(requests, () => changed());

function changed() {
  for (const fn of [...watchers]) {
    try {
      fn();
    } catch (err) {
      SvalLog.warn(`a request watcher failed: ${SvalLog.errorName(err)}`);
    }
  }
}

/**
 * @returns {object[]} The requests waiting for an answer, oldest first. Each
 *   is `{kind, args, picks, answer(result)}`: `kind` is `"pair"` or `"ask"`,
 *   `args` what the line shows, `picks` what the user has picked in it so
 *   far, which its line shows again when a popover opens, and `answer` settles the
 *   request.
 */
export function pendingRequests() {
  return requests.slice();
}

/**
 * @param {() => void} fn Told whenever a request comes or goes.
 * @returns {() => void} Stops telling it.
 */
export function watchRequests(fn) {
  watchers.add(fn);
  return () => watchers.delete(fn);
}

/**
 * Adds a request, draws the user's attention to Sval, and waits for the
 * answer.
 *
 * @param {"pair"|"ask"} kind
 * @param {object|(() => object)} args What the line shows. A request waits
 *   for its answer, which a change of Sval's language may come before, so
 *   a function is called each time the line is drawn and formats its text
 *   then.
 * @param {Window|null} tiedTo A window whose closing withdraws the request.
 * @param {() => string|null} [decided] As `ask`'s.
 * @returns {Promise<object|null>} What the user answered, or null once
 *   `tiedTo` closed first.
 */
function raise(kind, args, tiedTo, decided = () => null) {
  return new Promise(resolve => {
    let onUnload = null;
    const onPolicy = () => {
      const choice = decided();
      if (choice) {
        request.answer({ choice });
      }
    };
    const request = {
      kind,
      get args() {
        return typeof args === "function" ? args() : args;
      },
      picks: {},
      answer(result) {
        const at = requests.indexOf(request);
        if (at === -1) {
          return;
        }
        requests.splice(at, 1);
        Services.obs.removeObserver(onPolicy, STATE_TOPIC);
        if (onUnload) {
          tiedTo.removeEventListener("unload", onUnload);
        }
        resolve(result);
        changed();
      },
    };
    if (tiedTo) {
      onUnload = () => request.answer(null);
      tiedTo.addEventListener("unload", onUnload, { once: true });
    }
    Services.obs.addObserver(onPolicy, STATE_TOPIC);
    requests.push(request);
    changed();
    const top = topWindow();
    if (top) {
      drawAttention(top);
    }
  });
}

/**
 * The window the user is using, which a request's line opens in: never a
 * private one, where an agent has no business.
 *
 * @returns {Window|null}
 */
function topWindow() {
  // An agent's window in front is where the user is watching the agent, and
  // its line shows above the overlay.
  return lazy.BrowserWindowTracker.getTopWindow({
    private: false,
    allowAgentWindows: true,
  });
}

/**
 * Asks the user whether to pair an agent, and waits for the answer.
 *
 * @param {string} label The agent's name, as its workspace will be named.
 * @param {string[]|(() => string[])} [facts] Lines of what Sval knows of
 *   the agent beside the name it gave (`launchLines`), or what formats
 *   them, called each time the request is drawn.
 * @param {boolean} [isolated] Whether the agent asked for an isolated
 *   workspace, which the line offers and the user may change.
 * @param {boolean} [again] Whether the app has a pairing on record, whose
 *   policy and workspaces this one keeps (`SvalAgentStore.pair`). The line
 *   says so.
 * @returns {Promise<{action: "allow"|"deny"|"no_window", isolated?: boolean}>}
 *   `isolated` is the kind the user allowed. With no browser window to ask
 *   in, the user gave no answer, which is `no_window`.
 */
export async function askToPair(
  label,
  facts = [],
  isolated = false,
  again = false
) {
  if (!topWindow()) {
    return { action: "no_window" };
  }
  return raise(
    "pair",
    () => ({
      label,
      facts: typeof facts === "function" ? facts() : facts,
      isolated,
      again,
    }),
    null
  );
}

/**
 * Asks the user one question, and waits for the answer.
 *
 * Everything shown is set as text, never parsed as markup: a question names
 * an agent and a site, and both come from outside Sval.
 *
 * @param {Window|null} win The agent's window. Its closing withdraws the
 *   question, since what it asks about goes with it.
 * @param {object|(() => object)} asked The question, or what formats
 *   it: a function is called each time the question is drawn, so that its
 *   text is in the language Sval is in then. Each call gives the same
 *   choices by id, the same `defaultChoice` and the same `decided`.
 * @param {string} [asked.kind] What the question asks about, set on its
 *   line as `data-kind`.
 * @param {string} asked.question
 * @param {string} [asked.detail] A line below the question.
 * @param {Array<string|{text: string, data: object}>} [asked.items] A
 *   list below the detail. An item's `data` is set on its row as `data-`
 *   attributes.
 * @param {Array<{id: string, label: string}>} asked.choices One button
 *   each: the default first, then the others in this order.
 * @param {string} asked.defaultChoice The answer that grants nothing.
 * @param {{label: string, value: string, choices: Array<{id: string, label: string}>}} [asked.options]
 *   One radio each above the buttons, `value` checked to begin with. They
 *   grant nothing themselves: the caller reads the one checked with the
 *   choice.
 * @param {{value: string, choices: Array<{id: string, label: string, sub: string}>}} [asked.scope]
 *   The "Remember for" menu above the buttons (host-scoped rules spec §4),
 *   `value` picked to begin with. Like `options`, it grants nothing itself.
 * @param {() => string|null} [asked.decided] The choice the agent's policy
 *   makes by itself, or null while it leaves the question to the user. An
 *   answer the user saves, in another request or in Settings, answers every
 *   request it decides.
 * @returns {Promise<string|{choice: string, option: string, scope: string}>}
 *   The id chosen, or `"no_window"` when there was no window, or the
 *   agent's window closed before the user answered. With `options` or
 *   `scope`, that id as `choice`, the radio checked as `option` and the
 *   menu's pick as `scope`.
 */
export async function ask(win, asked) {
  const read = typeof asked === "function" ? asked : () => asked;
  const {
    choices,
    defaultChoice,
    options,
    scope,
    decided = () => null,
  } = read();
  const picked = (given, from) =>
    from?.choices.some(o => o.id === given) ? given : (from?.value ?? null);
  const answer = (choice, result = null) =>
    options || scope
      ? {
          choice,
          option: picked(result?.option, options),
          scope: picked(result?.scope, scope),
        }
      : choice;
  const already = decided();
  if (already) {
    return answer(already);
  }
  if (!win || win.closed || !topWindow()) {
    return answer("no_window");
  }
  const result = await raise(
    "ask",
    () => {
      const now = read();
      return {
        kind: now.kind,
        question: now.question,
        detail: now.detail,
        items: now.items,
        choices: now.choices,
        defaultChoice: now.defaultChoice,
        options: now.options,
        scope: now.scope,
      };
    },
    win,
    decided
  );
  if (!result) {
    return answer("no_window");
  }
  return answer(
    choices.some(c => c.id === result.choice) ? result.choice : defaultChoice,
    result
  );
}

/**
 * Brings a request, or a workspace an agent handed the user, to the user's
 * notice. An agent asks while Sval is usually behind the agent's own app, and
 * a request nobody sees holds the agent's call.
 * `focus` raises the window, whose activation opens the notices popover.
 * `getAttention` still signals wherever that raise is refused. Neither is
 * worth losing the request over, so a throw is only logged.
 *
 * @param {Window} win The window the request shows in, or the workspace is
 *   in.
 */
export function drawAttention(win) {
  for (const method of ["focus", "getAttention"]) {
    try {
      win[method]();
    } catch (err) {
      SvalLog.warn(`agent alert ${method} failed: ${SvalLog.errorName(err)}`);
    }
  }
}
