/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import rule from "../lib/rules/local-element-builder.mjs";
import { ruleTester } from "./helpers.mjs";

const MODULE = "/tree/browser/components/sval/SvalExample.sys.mjs";
const ok = code => ({ code, filename: MODULE });
const bad = (code, ...messageIds) => ({
  code,
  filename: MODULE,
  errors: messageIds.map(messageId => ({ messageId })),
});

ruleTester.run("local-element-builder", rule, {
  valid: [
    ok('const row = htmlElement(doc, "div", { className: "row" });'),
    ok('const row = doc.createElementNS(HTML_NS, "div");'),
    ok('const item = doc.createXULElement("menuitem");'),
    // The tag is the function's own choice, so it builds one thing.
    ok('function spacer(doc) { return doc.createElement("span"); }'),
    ok(
      'function cell(doc, wide) { const tag = wide ? "th" : "td"; return doc.createElement(tag); }'
    ),
    // A comment may cite the namespace.
    ok("// In http://www.w3.org/1999/xhtml, as a XUL document needs.\nrun();"),
    ok('const SVG_NS = "http://www.w3.org/2000/svg";'),
  ],
  invalid: [
    bad('const NS = "http://www.w3.org/1999/xhtml";', "namespace"),
    bad(
      'const row = doc.createElementNS("http://www.w3.org/1999/xhtml", "div");',
      "namespace"
    ),
    bad("const ns = `http://www.w3.org/1999/xhtml`;", "namespace"),
    bad(
      "function make(doc, tag) { return doc.createElementNS(HTML_NS, tag); }",
      "builder"
    ),
    bad(
      "const make = (tag, attrs = {}) => { const el = document.createElement(tag); for (const [name, value] of Object.entries(attrs)) { el.setAttribute(name, value); } return el; };",
      "builder"
    ),
    bad(
      "const view = { _html(tag) { return document.createElementNS(HTML_NS, tag); } };",
      "builder"
    ),
    bad(
      "class Strip { #html(tag) { return this.win.document.createElementNS(HTML_NS, tag); } }",
      "builder"
    ),
    bad(
      'function el(doc, tag = "div") { return doc.createElement(tag); }',
      "builder"
    ),
    bad(
      'const html = tag => document.createElementNS("http://www.w3.org/1999/xhtml", tag);',
      "builder",
      "namespace"
    ),
  ],
});
