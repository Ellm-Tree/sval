/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A Satellite Feed's service: `?posts` answers an RSS feed of two posts,
// `?empty` one of none, `?signed-out` refuses with a 401, `?broken` fails
// with a 500, and
// `?sign-in` answers the two posts only to the user "ann" with the
// password "pw", and a 401 to anyone else.
function handleRequest(request, response) {
  const signedIn =
    request.hasHeader("Authorization") &&
    request.getHeader("Authorization") === "Basic YW5uOnB3";
  if (
    request.queryString === "signed-out" ||
    (request.queryString === "sign-in" && !signedIn)
  ) {
    response.setStatusLine(request.httpVersion, 401, "Unauthorized");
    return;
  }
  if (request.queryString === "broken") {
    response.setStatusLine(request.httpVersion, 500, "Server Error");
    return;
  }
  response.setHeader("Content-Type", "application/rss+xml", false);
  const items =
    request.queryString === "posts" || request.queryString === "sign-in"
      ? `<item><title>Newer post</title><link>https://example.com/newer</link>
          <guid>p2</guid><pubDate>Tue, 08 Dec 2026 10:00:00 GMT</pubDate>
          <dc:creator>Ann</dc:creator></item>
        <item><title>Older post</title><link>https://example.com/older</link>
          <guid>p1</guid><pubDate>Mon, 07 Dec 2026 10:00:00 GMT</pubDate></item>`
      : "";
  response.write(
    `<?xml version="1.0"?><rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"><channel><title>Notes</title>${items}</channel></rss>`
  );
}
