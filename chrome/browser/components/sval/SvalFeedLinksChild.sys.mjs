/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The page's side of `SvalFeedLinks`: the addresses of the RSS and Atom
 * feeds its `<link rel="alternate">` elements name, in document order.
 */

const FEED_TYPES = new Set([
  "application/rss+xml",
  "application/atom+xml",
  "application/rdf+xml",
]);

/** Answers `SvalFeedLinks.firstFeed` with the page's feed addresses. */
export class SvalFeedLinksChild extends JSWindowActorChild {
  receiveMessage(message) {
    if (message.name !== "feeds") {
      return null;
    }
    const urls = [];
    for (const link of this.document.querySelectorAll(
      'link[rel~="alternate" i][href]'
    )) {
      const type = (link.type ?? "").split(";")[0].trim().toLowerCase();
      if (!FEED_TYPES.has(type)) {
        continue;
      }
      // `href` is resolved against the document's base.
      const { protocol } = new URL(link.href);
      if (protocol === "https:" || protocol === "http:") {
        urls.push(link.href);
      }
    }
    return urls;
  }
}
