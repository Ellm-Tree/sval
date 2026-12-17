/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The tools that run an agent's script in a page and read an element's
 * styles (agent developer tools spec §5, §6). Each is a row of
 * `SvalAgentToolTable`.
 */

import { ToolError } from "moz-src:///browser/components/sval/SvalAgentErrors.sys.mjs";
import { pageActor } from "moz-src:///browser/components/sval/SvalAgentPageParent.sys.mjs";
import { hostOfDocument } from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";
import { settled } from "moz-src:///browser/components/sval/SvalAgentTabs.sys.mjs";
import {
  ON_PAGE,
  PAGE,
} from "moz-src:///browser/components/sval/SvalAgentToolCall.sys.mjs";
import {
  ACTS,
  input,
  PAGE_WROTE,
  READ_ONLY,
  REF,
  TAB,
  WRITES,
} from "moz-src:///browser/components/sval/SvalAgentToolSchema.sys.mjs";

/** The most characters of script one call runs. */
const MAX_EXPRESSION = 100_000;

/** The most properties one `get_css_styles` call names. */
const MAX_PROPERTIES = 100;

/** What the script's input answers when the gate holds one of its writes. */
const HELD = Object.freeze({ heldWrite: true });

/**
 * @param {string} site
 * @returns {ToolError}
 */
const denied = site =>
  new ToolError(
    "devtools_denied",
    `The user has not allowed this agent to use developer tools on ${site}.`
  );

export const evaluateScript = {
  name: "evaluate_script",
  title: "Run a script",
  description: `Run JavaScript in the page's own global, as the browser console does, and get its value back as JSON. A promise is awaited. What it throws comes back as exception. Sval asks the user the first time you use developer tools on a site, and judges what the script sends as it judges a click's writes. ${PAGE_WROTE} ${WRITES}`,
  inputSchema: input(
    {
      tab: TAB,
      expression: {
        type: "string",
        maxLength: MAX_EXPRESSION,
        description:
          "The JavaScript to run. Its last expression's value is returned.",
      },
    },
    ["tab", "expression"]
  ),
  annotations: ACTS,
  page: PAGE,
  actsOn: ON_PAGE,
  activity: "Running a script",
  did: "Ran a script",
  async run(call, { tab, expression }) {
    const { browser } = call;
    const windowGlobal = browser.browsingContext?.currentWindowGlobal;
    const site = hostOfDocument(windowGlobal);
    if (site === null) {
      // A blank page, or Sval's own about:agentblocked: no site's page to
      // run in.
      throw new ToolError("no_document");
    }
    await call.sites.allowDevtools(call.agent, site, call.task);
    // The user can take a while, and the tab can move on meanwhile: the
    // script runs in the page the answer was about, or not at all.
    call.refuseIfDialogOpen();
    const moved = () =>
      browser.browsingContext?.currentWindowGlobal !== windowGlobal;
    if (moved()) {
      throw new ToolError(
        "page_changed",
        "The tab moved to another page while the user decided. Nothing ran. Call evaluate_script again."
      );
    }
    call.checkPage();
    // A script can wait on its own write, which the gate holds until the
    // action window closes, so the input ends at the first held write and
    // the user is asked about it. The script's value is then lost to the
    // agent, and what the script sends after the window closes escapes the
    // gate (spec §5).
    const held = Promise.withResolvers();
    const { done, failed } = await call.act(
      () => {
        // Read again just before the script runs, with nothing awaited
        // between, since either can change while the gate waits its turn.
        if (moved()) {
          throw new ToolError(
            "page_changed",
            "The tab moved to another page before the script ran. Nothing ran. Call evaluate_script again."
          );
        }
        if (!call.sites.devtoolsAllowed(call.agent, site)) {
          throw denied(site);
        }
        return call.answered(
          Promise.race([
            pageActor(browser).evaluate({ expression }),
            held.promise,
          ])
        );
      },
      undefined,
      { onHold: () => held.resolve(HELD) }
    );
    if (failed) {
      return failed;
    }
    const { writes, held: count } = done;
    if (!call.sites.devtoolsAllowed(call.agent, site)) {
      const err = denied(site);
      return call.replyFailed(err.code, err.message, {
        tab,
        writes,
        held: count,
      });
    }
    // A script that navigates is waited for, as a click is. A held write
    // may be that navigation, which cannot finish until the user answers.
    if (writes !== "awaiting_approval" && !done.dialogOpened) {
      await settled(browser);
    }
    let answer = {};
    if (done.heldWrite) {
      answer = { unfinished: true };
    } else if (done.exception) {
      answer = {
        exception: {
          message: String(done.exception.message ?? ""),
          stack: String(done.exception.stack ?? ""),
        },
      };
    } else if (!done.dialogOpened) {
      answer = {
        type: String(done.type),
        value: done.value,
        ...(done.truncated ? { truncated: true } : {}),
      };
    }
    return call.reply({
      tab,
      ...call.shown(),
      ...answer,
      writes,
      held: count,
    });
  },
};

export const getCssStyles = {
  name: "get_css_styles",
  title: "Read an element's styles",
  description:
    "Read the CSS rules that match an element, by ref, most specific last, with each rule's stylesheet, line and declarations, its style attribute last. Also gives what each property those rules set computes to, or each property you name.",
  inputSchema: input(
    {
      tab: TAB,
      ref: REF,
      properties: {
        type: "array",
        maxItems: MAX_PROPERTIES,
        items: { type: "string", maxLength: 100 },
        description:
          "The CSS properties to give computed values for, like color or margin-top.",
      },
      pseudo: {
        type: "string",
        maxLength: 64,
        description: "A pseudo-element of the element's, like ::before.",
      },
    },
    ["tab", "ref"]
  ),
  annotations: READ_ONLY,
  page: PAGE,
  activity: "Reading styles",
  did: "Finished reading styles",
  async run(call, { tab, ref, properties, pseudo }) {
    const { rules, computed, truncated } = await pageActor(call.browser).styles(
      { ref, properties, pseudo }
    );
    return call.reply({
      tab,
      rules,
      computed,
      ...(truncated ? { truncated: true } : {}),
    });
  },
};
