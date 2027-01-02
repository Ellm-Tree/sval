// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

// Runs after Readability's own two files, in a script world the page can't
// reach.

/** Sites whose pages look like articles and aren't (`Readerable.js`). */
const NOT_ARTICLES = [
  "amazon.com",
  "github.com",
  "mail.google.com",
  "pinterest.com",
  "reddit.com",
  "twitter.com",
  "youtube.com",
  "app.slack.com",
];

/** Whether the page looks like an article, told without reading it whole. */
function canRead() {
  const { protocol, hostname, pathname } = location;
  if (!/^https?:$/.test(protocol) || pathname === "/") {
    return false;
  }
  if (NOT_ARTICLES.some(site => hostname === site || hostname.endsWith("." + site))) {
    return false;
  }
  return isProbablyReaderable(document, node => node.clientHeight > 0 && node.clientWidth > 0);
}

/** The attributes kept on each element an article may hold. */
const KEPT = {
  a: ["href"],
  img: ["src", "srcset", "sizes", "alt", "width", "height"],
  source: ["srcset", "sizes", "media", "type"],
  ol: ["start", "reversed", "type"],
  li: ["value"],
  td: ["colspan", "rowspan"],
  th: ["colspan", "rowspan", "scope"],
  time: ["datetime"],
};
for (const name of (
  "abbr address article aside b bdi bdo blockquote br caption cite code col colgroup dd del details dfn div dl dt " +
  "em figcaption figure footer h1 h2 h3 h4 h5 h6 header hr i ins kbd main mark p picture pre q rp rt ruby s samp " +
  "section small span strong sub summary sup table tbody tfoot thead tr u ul var wbr"
).split(" ")) {
  KEPT[name] = [];
}
const KEPT_ON_ALL = ["id", "dir", "lang", "title"];

/** Elements left out with everything in them. Any other unlisted element gives way to its contents. */
const DROPPED = new Set(
  ("script style template noscript link meta base title iframe frame object embed applet svg math canvas video audio " +
    "form input button select textarea dialog").split(" ")
);

const LINKS = new Set(["http:", "https:", "mailto:", "tel:"]);

function linkable(value) {
  try {
    return LINKS.has(new URL(value, document.baseURI).protocol);
  } catch {
    return false;
  }
}

function picture(value) {
  return /^(https?:|data:image\/)/i.test(value.trim());
}

/** Copies `from`'s children into `into`, listed elements and attributes alone. */
function copyInto(into, from) {
  for (const node of from.childNodes) {
    if (node.nodeType === Node.TEXT_NODE) {
      into.append(node.data);
      continue;
    }
    if (node.nodeType !== Node.ELEMENT_NODE) {
      continue;
    }
    const name = node.localName;
    if (DROPPED.has(name)) {
      continue;
    }
    if (!Object.hasOwn(KEPT, name)) {
      copyInto(into, node);
      continue;
    }
    const copy = into.ownerDocument.createElement(name);
    for (const key of [...KEPT_ON_ALL, ...KEPT[name]]) {
      const value = node.getAttribute(key);
      if (value === null || (key === "href" && !linkable(value)) || (key === "src" && !picture(value))) {
        continue;
      }
      copy.setAttribute(key, value);
    }
    copyInto(copy, node);
    into.append(copy);
  }
}

/**
 * The page's article as markup for the body of a document of the app's own,
 * or null where Readability finds none. Readability changes the document it
 * reads, so it reads a copy.
 */
function readArticle() {
  const article = new Readability(document.cloneNode(true)).parse();
  if (!article?.content || !article.textContent?.trim()) {
    return null;
  }
  const made = document.implementation.createHTMLDocument("");
  const main = made.createElement("main");
  const lang = article.lang || document.documentElement.lang;
  if (lang) {
    main.lang = lang;
  }
  main.dir = article.dir || "auto";

  const header = made.createElement("header");
  const line = (name, text, className) => {
    if (!text?.trim()) {
      return;
    }
    const element = made.createElement(name);
    element.className = className;
    element.textContent = text.trim();
    header.append(element);
  };
  line("p", article.siteName || location.hostname.replace(/^www\./, ""), "site");
  line("h1", article.title || document.title, "title");
  line("p", article.byline, "byline");
  main.append(header);

  const parsed = new DOMParser().parseFromString(article.content, "text/html");
  const body = made.createElement("div");
  body.className = "article";
  copyInto(body, parsed.body);
  main.append(body);
  return main.outerHTML;
}
