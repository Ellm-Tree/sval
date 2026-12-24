/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What the open gate answers Gecko with. Gecko asks Sval about every content
 * tab: whose a file picker, a clipboard write, a launch of another
 * application, a download, a PDF.js save or a new tab is
 * (`SvalAgentGate`, `SvalAgentDownloads`, `SvalAgentRouting`). The gate of
 * the listen answers for its agents' tabs, with one object it puts here as
 * it opens. With agent access off there is none, and no tab is an agent's.
 */

/**
 * The gate's answers. Each function answers null, or false, for a tab none
 * of the gate's agents works in.
 *
 * @typedef {object} GateAnswers
 * @property {(top: BrowsingContext) => boolean} holdsTab Whether an agent
 *   of the gate's controls the tab and the user has not taken it.
 * @property {(top: BrowsingContext) => boolean} refusesDevices Whether the
 *   tab is an unattended agent's, the user has not taken it, and so a
 *   page's request for a camera, a microphone, a screen or the location is
 *   refused unshown.
 * @property {(uri: nsIURI, principal: nsIPrincipal|null, bc: BrowsingContext, appName: string|null) => Promise<boolean>|null} decideApp
 *   Whether a page may hand an address to another application.
 * @property {(bc: BrowsingContext, startSite?: string|null) => object|null} downloadHandler
 *   The download handler of the agent working in the tab, deciding for
 *   `startSite` when it is given:
 *   `{site, decide(): "allow"|"deny"|"ask", ask(): Promise<string>, track(entry)}`.
 * @property {(id: number) => object|null} startOf The latest load the gate
 *   recorded in a browsing context (`createLoadStarts`).
 * @property {(browser: Element) => Function|null} pdfSaver The save handler
 *   of the agent working in the tab whose PDF.js viewer asks to save.
 * @property {(opener: Element) => {window: Window|null, open: () => Promise<Window>}|null} routeTab
 *   For the `<browser>` of a page that asks for a new tab, the agent's full
 *   window, null while it has none, and how to open one.
 */

/** @type {GateAnswers|null} */
let gate = null;

/**
 * @param {GateAnswers} answers The answers of a gate that opens.
 * @returns {() => void} Takes the gate out, as it closes.
 * @throws {Error} While a gate is open: its tabs would be answered for
 *   twice.
 */
export function openGate(answers) {
  if (gate) {
    throw new Error("a gate is already open");
  }
  gate = answers;
  return () => {
    if (gate === answers) {
      gate = null;
    }
  };
}

/** @returns {GateAnswers|null} The open gate's answers. */
export function gateAnswers() {
  return gate;
}
