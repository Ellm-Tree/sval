/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Where a note sits on its page (markup spec §5): a text range recorded
 * as a W3C text quote with its position, or an element recorded as a CSS
 * selector, and the range or element each finds again on a later visit,
 * where the page may have changed.
 *
 * The text is the page's rendered text nodes in document order, the same
 * text whichever device reads it, so a quote and its position mean the same
 * on every device.
 */

import { nameOf } from "moz-src:///browser/components/sval/SvalElementCandidates.sys.mjs";

/** How many characters of context a quote keeps on each side. */
export const CONTEXT = 32;

// Elements whose text a person never reads on the page.
const UNREAD = new Set([
  "SCRIPT",
  "STYLE",
  "NOSCRIPT",
  "TEMPLATE",
  "TEXTAREA",
  "SELECT",
  "OPTION",
]);

/**
 * The page's text: every text node under `root` a person can read, in
 * document order, with where each starts in the joined text.
 *
 * @param {Element} root
 * @returns {{text: string, nodes: Text[], starts: number[]}}
 */
export function pageText(root) {
  const doc = root.ownerDocument;
  const walker = doc.createTreeWalker(
    root,
    doc.defaultView.NodeFilter.SHOW_TEXT,
    {
      acceptNode(node) {
        for (
          let el = node.parentElement;
          el && el !== root;
          el = el.parentElement
        ) {
          if (UNREAD.has(el.tagName)) {
            return doc.defaultView.NodeFilter.FILTER_REJECT;
          }
        }
        return doc.defaultView.NodeFilter.FILTER_ACCEPT;
      },
    }
  );
  const nodes = [];
  const starts = [];
  let text = "";
  for (let node = walker.nextNode(); node; node = walker.nextNode()) {
    nodes.push(node);
    starts.push(text.length);
    text += node.data;
  }
  return { text, nodes, starts };
}

/**
 * The offset in the page's text where `container`'s `offset` falls, or -1
 * when the text has no node there.
 *
 * @param {object} index
 * @param {Node} container
 * @param {number} offset
 */
function textOffset(index, container, offset) {
  if (container.nodeType === container.TEXT_NODE) {
    const at = index.nodes.indexOf(container);
    return at < 0 ? -1 : index.starts[at] + offset;
  }
  // A boundary between children: the text of everything before it.
  const doc = container.ownerDocument;
  const probe = doc.createRange();
  probe.setStart(container, offset);
  for (let i = 0; i < index.nodes.length; i++) {
    if (probe.comparePoint(index.nodes[i], 0) >= 0) {
      return index.starts[i];
    }
  }
  return index.text.length;
}

/**
 * The selectors that record `range`: a text quote with its context and the
 * text position, as the W3C model has them.
 *
 * @param {Range} range
 * @returns {?object[]} null when the range holds no readable text.
 */
export function describeRange(range) {
  const index = pageText(range.startContainer.ownerDocument.body);
  const start = textOffset(index, range.startContainer, range.startOffset);
  const end = textOffset(index, range.endContainer, range.endOffset);
  if (start < 0 || end <= start) {
    return null;
  }
  const exact = index.text.slice(start, end);
  if (!exact.trim()) {
    return null;
  }
  return [
    {
      type: "TextQuoteSelector",
      exact,
      prefix: index.text.slice(Math.max(0, start - CONTEXT), start),
      suffix: index.text.slice(end, end + CONTEXT),
    },
    { type: "TextPositionSelector", start, end },
  ];
}

/**
 * The selector that records `element`: the path of `tag:nth-of-type` steps
 * from the nearest ancestor with an id no other element has, or from
 * `body`. It names this one element when the note is made, and content a
 * page adds later elsewhere, as lazy images and menus filled on demand
 * are, leaves it naming the same one. A class or an attribute names every
 * element that carries it, and a page adds more of those as it fills in.
 *
 * @param {Element} element
 * @returns {object[]}
 */
export function describeElement(element) {
  return [{ type: "CssSelector", value: pathTo(element) }];
}

/**
 * @param {Element} element
 * @returns {string} The path `describeElement` records.
 */
function pathTo(element) {
  const doc = element.ownerDocument;
  const steps = [];
  for (
    let node = element;
    node && node !== doc.documentElement;
    node = node.parentElement
  ) {
    if (node.localName === "body") {
      steps.unshift("body");
      break;
    }
    const id = node.id ? `#${CSS.escape(node.id)}` : null;
    if (id && doc.querySelectorAll(id).length === 1) {
      steps.unshift(id);
      break;
    }
    let n = 1;
    for (
      let sibling = node.previousElementSibling;
      sibling;
      sibling = sibling.previousElementSibling
    ) {
      if (sibling.localName === node.localName) {
        n++;
      }
    }
    steps.unshift(`${CSS.escape(node.localName)}:nth-of-type(${n})`);
  }
  return steps.join(" > ");
}

/**
 * How many characters `a` ends with that `b` ends with.
 *
 * @param {string} a
 * @param {string} b
 */
function sharedEnd(a, b) {
  let n = 0;
  while (
    n < a.length &&
    n < b.length &&
    a[a.length - 1 - n] === b[b.length - 1 - n]
  ) {
    n++;
  }
  return n;
}

/**
 * How many characters `a` starts with that `b` starts with.
 *
 * @param {string} a
 * @param {string} b
 */
function sharedStart(a, b) {
  let n = 0;
  while (n < a.length && n < b.length && a[n] === b[n]) {
    n++;
  }
  return n;
}

/**
 * The range the quote in `selectors` names on the page, or null when the
 * page no longer has its text. Where the text shows more than once, an
 * occurrence the page shows wins over one it hides, as a collapsed menu
 * does: a person can select only what they see. Then the occurrence whose
 * context matches most wins, and of those the one nearest the recorded
 * position.
 *
 * @param {Document} document
 * @param {object[]} selectors
 * @returns {?Range}
 */
export function findQuote(document, selectors) {
  const quote = selectors?.find(s => s.type === "TextQuoteSelector");
  if (!quote?.exact || !document.body) {
    return null;
  }
  const position = selectors.find(s => s.type === "TextPositionSelector");
  const index = pageText(document.body);
  let best = null;
  for (
    let at = index.text.indexOf(quote.exact);
    at >= 0;
    at = index.text.indexOf(quote.exact, at + 1)
  ) {
    const end = at + quote.exact.length;
    const context =
      sharedEnd(
        index.text.slice(Math.max(0, at - CONTEXT), at),
        quote.prefix ?? ""
      ) + sharedStart(index.text.slice(end, end + CONTEXT), quote.suffix ?? "");
    const distance = position ? Math.abs(position.start - at) : 0;
    const shown = isShown(index, at);
    if (
      !best ||
      (shown && !best.shown) ||
      (shown === best.shown &&
        (context > best.context ||
          (context === best.context && distance < best.distance)))
    ) {
      best = { at, end, context, distance, shown };
    }
  }
  return best ? rangeOf(document, index, best.at, best.end) : null;
}

/**
 * @param {object} index The page's text (`pageText`).
 * @param {number} at An offset in it.
 * @returns {boolean} Whether the page shows the text at `at`.
 */
function isShown(index, at) {
  let i = 0;
  while (i + 1 < index.nodes.length && index.starts[i + 1] <= at) {
    i++;
  }
  return !!index.nodes[i]?.parentElement?.checkVisibility({
    visibilityProperty: true,
  });
}

function rangeOf(document, index, start, end) {
  const locate = (offset, isEnd) => {
    // The last node starting at or before the offset; an end that falls on
    // a node's start belongs to the node before it.
    let i = 0;
    while (
      i + 1 < index.nodes.length &&
      (isEnd ? index.starts[i + 1] < offset : index.starts[i + 1] <= offset)
    ) {
      i++;
    }
    return [index.nodes[i], offset - index.starts[i]];
  };
  const range = document.createRange();
  range.setStart(...locate(start, false));
  range.setEnd(...locate(end, true));
  return range;
}

/**
 * The element the CSS selector in `selectors` names, or null when the page
 * has none, or more than one, so a pin never lands on the wrong element.
 *
 * @param {Document} document
 * @param {object[]} selectors
 * @returns {?Element}
 */
export function findElement(document, selectors) {
  const css = selectors?.find(s => s.type === "CssSelector")?.value;
  if (!css) {
    return null;
  }
  let found;
  try {
    found = document.querySelectorAll(css);
  } catch {
    return null;
  }
  return found.length === 1 ? found[0] : null;
}

/**
 * What the sidebar calls a note pinned to `el`: the start of what it says,
 * in quotes, or the kind of thing it is, as the element picker names it.
 *
 * @param {Element} el
 * @returns {string}
 */
export function labelOf(el) {
  const said = (
    el.getAttribute("aria-label") ||
    el.getAttribute("alt") ||
    el.textContent ||
    ""
  )
    .replace(/\s+/g, " ")
    .trim();
  return said ? `“${said.slice(0, 60)}”` : nameOf(el);
}

/**
 * Whether the fragment of `document`'s address names one of its elements,
 * as a browser's scroll to a fragment finds one: by id, or by an anchor's
 * name. Such a fragment is an in-page jump, and a page's notes belong to
 * the address without it (markup spec §1).
 *
 * @param {Document} document
 * @returns {boolean}
 */
export function fragmentNamesElement(document) {
  const hash = document.location?.hash.slice(1);
  if (!hash) {
    return false;
  }
  let id = hash;
  try {
    id = decodeURIComponent(hash);
  } catch {}
  return (
    !!document.getElementById(id) || !!document.getElementsByName(id).length
  );
}
