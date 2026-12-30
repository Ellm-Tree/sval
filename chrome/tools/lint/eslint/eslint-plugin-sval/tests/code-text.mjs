/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/code-text.mjs";
import { ruleTester } from "./helpers.mjs";

const MODULE = "/tree/browser/components/sval/SvalExample.sys.mjs";
const ok = code => ({ code, filename: MODULE });
const bad = (code, count = 1) => ({
  code,
  filename: MODULE,
  errors: Array.from({ length: count }, () => ({ messageId: "text" })),
});

ruleTester.run("code-text", rule, {
  valid: [
    ok('button.title = text("downloads-review-back");'),
    ok('const row = htmlElement(doc, "div", { className: "row" });'),
    // Ids, keys, event names and addresses are not text.
    ok('win.addEventListener("TabClose", this);'),
    ok('if (event.key === "Enter") { run(); }'),
    ok('const url = "chrome://browser/content/sval/home/app-icon.svg";'),
    ok('const item = { id: "open", label: text("downloads-menu-open") };'),
    ok("const id = `sval-download-${next}`;"),
    ok("bar.style.width = `${download.progress}%`;"),
    // Nobody reads an error's or a log's words in the UI.
    ok('throw new Error("No message in the file");'),
    ok('const err = new TypeError("The value is not a string");'),
    ok("log.warn(`downloads: one did not start: ${name}`);"),
    // Two words between values are as often a diagnostic as a sentence.
    ok("path += `queued by ${frame} from:\\n${origin}`;"),
    ok('Assert.ok(done, "The download finished");'),
    ok('switch (state) { case "Not started": run(); }'),
    ok('if (reason === "No such file") { run(); }'),
  ],
  invalid: [
    bad('const title = "Welcome to Sval";'),
    bad('const status = seconds < 5 ? "A few seconds left" : "Done";'),
    bad("row.textContent = `Paused at ${transfer}`;"),
    bad("row.textContent = `${site} is attempting to download files.`;"),
    bad('const body = "Files you download " + "show up in this list.";'),
    // A single word, where an element's text goes.
    bad('const item = { id: "open", label: "Open" };'),
    bad('const field = { placeholder: "Search…" };'),
    bad('button.title = "Back";'),
    bad('button.setAttribute("aria-label", "Back");'),
    bad('const more = htmlElement(doc, "a", { hidden: true }, "More");'),
    bad('const attrs = { "aria-label": "Downloads", title: "Downloads" };', 2),
  ],
});
