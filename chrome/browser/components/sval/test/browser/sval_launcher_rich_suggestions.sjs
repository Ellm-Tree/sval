/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A search engine's suggestions in the form Google's engine sends them,
// with the details Firefox reads from `google:suggestdetail`: a rich
// suggestion with an image and words and a plain one, or for text that ends
// in " tail", a tail suggestion that ends what was typed.
const IMAGE =
  "data:image/svg+xml," +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28"><rect width="28" height="28" rx="6" fill="#1f6bff"/></svg>'
  );

function handleRequest(request, response) {
  const query = new URLSearchParams(request.queryString).get("q") ?? "";
  response.setHeader("Cache-Control", "no-store", false);
  response.setHeader("Content-Type", "application/json", false);
  // An engine sends tail suggestions alone, for text it can only end.
  const [suggestions, details] = query.endsWith(" tail")
    ? [[`${query} ending`], [{ mp: "\u2026 ", t: "tail ending" }]]
    : [
        [`${query} rich`, `${query} plain`],
        [{ i: IMAGE, a: "A suggestion with its picture" }, {}],
      ];
  // The response is written byte for byte, so a character past Latin-1, as
  // the tail's ellipsis, goes as JSON's escape.
  response.write(
    JSON.stringify([
      query,
      suggestions,
      [],
      [],
      { "google:suggestdetail": details },
    ]).replace(
      /[\u0080-\uffff]/g,
      c => `\\u${c.charCodeAt(0).toString(16).padStart(4, "0")}`
    )
  );
}
