/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// `?headers` answers with the identity the request carried, as JSON,
// `?worker` with a worker that posts its user agent and what its fetch sent,
// and `?to=<url>` with a redirect. Anything else is a page that records what
// its own first script saw, with a frame from another site.
const NAMES = [
  "User-Agent",
  "Sec-CH-UA",
  "Sec-CH-UA-Mobile",
  "Sec-CH-UA-Platform",
];

function handleRequest(request, response) {
  const params = new URLSearchParams(request.queryString);
  response.setHeader("Cache-Control", "no-store", false);
  const sent = Object.fromEntries(
    NAMES.filter(name => request.hasHeader(name)).map(name => [
      name,
      request.getHeader(name),
    ])
  );
  if (params.has("to")) {
    response.setStatusLine(request.httpVersion, 302, "Found");
    response.setHeader("Location", params.get("to"), false);
    return;
  }
  if (params.has("headers")) {
    response.setHeader("Content-Type", "application/json", false);
    response.setHeader("Access-Control-Allow-Origin", "*", false);
    response.write(JSON.stringify(sent));
    return;
  }
  if (params.has("worker")) {
    response.setHeader("Content-Type", "text/javascript", false);
    response.write(`fetch("?headers")
  .then(answer => answer.json())
  .then(sent => postMessage({ userAgent: navigator.userAgent, sent }));`);
    return;
  }
  const frame = params.has("frame")
    ? ""
    : `<iframe id="other" src="https://example.org${request.path}?frame"></iframe>`;
  response.setHeader("Content-Type", "text/html; charset=utf-8", false);
  response.write(`<!doctype html><meta charset="utf-8"><title>Identity</title>
<script>
  const blank = document.createElement("iframe");
  document.documentElement.append(blank);
  window.seen = {
    sent: ${JSON.stringify(sent)},
    userAgent: navigator.userAgent,
    blankFrame: blank.contentWindow.navigator.userAgent,
    appVersion: navigator.appVersion,
    vendor: navigator.vendor,
    productSub: navigator.productSub,
    brands: navigator.userAgentData?.brands.map(({ brand }) => brand) ?? null,
    chrome: "chrome" in window,
    oscpu: "oscpu" in navigator,
    mozInnerScreenX: "mozInnerScreenX" in window,
  };
</script>
${frame}`);
}
