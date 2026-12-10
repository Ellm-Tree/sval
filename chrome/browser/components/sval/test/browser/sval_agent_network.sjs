/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// The network tools' test site, by query:
// - `page=<tag>`: a page that, once loaded, fetches `cookie=<tag>`, then
//   `json=<tag>` with the cookie that set, then posts JSON to `echo=<tag>`,
//   and marks its body `data-done` once those have ended, however they
//   ended. A message to the page fetches `json=<message>`. With `&keep`,
//   the page may be kept in the back-forward cache.
// - `cookie=<tag>`: sets the cookie `sval_net`.
// - `json=<tag>`: a JSON object naming the tag.
// - `echo=<tag>`: answers a post with how many bytes it carried.
// - `redirect=<tag>`: redirects to `page=<tag>`.
// - `to=<address>`: redirects to the address.
// - `login`: a page with a password field in a form that posts to
//   `page=done`, another in a form that gets `page=got` with the password
//   in its address, and a Fetch button that posts the first one's value to
//   `echo=fetch` as JSON.
// - `shadow=<open|closed>`: a password field in a form that posts to
//   `page=done`, inside a shadow root of that mode. `submitForm()` submits
//   it.
// Nothing else is cached, so each load goes to the server.

function handleRequest(request, response) {
  const params = {};
  for (const part of request.queryString.split("&")) {
    const [key, value = ""] = part.split("=");
    params[key] = decodeURIComponent(value);
  }
  if (!("keep" in params)) {
    response.setHeader("Cache-Control", "no-store", false);
  }
  if ("to" in params) {
    response.setStatusLine(request.httpVersion, 302, "Found");
    response.setHeader("Location", params.to, false);
    return;
  }
  if ("login" in params) {
    response.setHeader("Content-Type", "text/html; charset=utf-8", false);
    response.write(`<!doctype html>
<html><head><meta charset="utf-8"><title>Login</title></head>
<body>
  <form method="post" action="sval_agent_network.sjs?page=done">
    <input type="password" id="pw" name="pw" aria-label="Password">
    <button>Sign in</button>
  </form>
  <form method="get" action="sval_agent_network.sjs">
    <input type="hidden" name="page" value="got">
    <input type="password" id="pw2" name="pw" aria-label="Other password">
    <button>Go</button>
  </form>
  <button id="fetch">Fetch</button>
  <script>
    document.getElementById("fetch").addEventListener("click", () =>
      fetch("sval_agent_network.sjs?echo=fetch", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          password: document.getElementById("pw").value,
        }),
      })
    );
  </script>
</body></html>`);
    return;
  }
  if ("shadow" in params) {
    response.setHeader("Content-Type", "text/html; charset=utf-8", false);
    response.write(`<!doctype html>
<html><head><meta charset="utf-8"><title>Shadow login</title></head>
<body>
  <div id="host"></div>
  <script>
    const root = document.getElementById("host").attachShadow({
      mode: ${JSON.stringify(params.shadow)},
    });
    root.innerHTML =
      '<form method="post" action="sval_agent_network.sjs?page=done">' +
      '<input type="password" name="pw"><button>Sign in</button></form>';
    const form = root.querySelector("form");
    window.submitForm = () => form.requestSubmit();
  </script>
</body></html>`);
    return;
  }
  if ("redirect" in params) {
    response.setStatusLine(request.httpVersion, 302, "Found");
    response.setHeader(
      "Location",
      `sval_agent_network.sjs?page=${encodeURIComponent(params.redirect)}`,
      false
    );
    return;
  }
  if ("cookie" in params) {
    response.setHeader("Set-Cookie", "sval_net=secret; Path=/", false);
    response.setHeader("Content-Type", "application/json", false);
    response.write(JSON.stringify({ cookie: params.cookie }));
    return;
  }
  if ("json" in params) {
    response.setHeader("Content-Type", "application/json", false);
    response.write(JSON.stringify({ tag: params.json, ok: true }));
    return;
  }
  if ("echo" in params) {
    const body = request.bodyInputStream;
    response.setHeader("Content-Type", "application/json", false);
    response.write(JSON.stringify({ received: body.available() }));
    return;
  }
  const tag = params.page ?? "";
  response.setHeader("Content-Type", "text/html; charset=utf-8", false);
  response.write(`<!doctype html>
<html><head><meta charset="utf-8"><title>Network ${tag}</title></head>
<body>
  <h1>Network</h1>
  <script>
    const tag = ${JSON.stringify(tag)};
    const at = query => fetch("sval_agent_network.sjs?" + query);
    (async () => {
      await at("cookie=" + tag);
      await at("json=" + tag);
      await fetch("sval_agent_network.sjs?echo=" + tag, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ posted: tag }),
      });
    })().finally(() => {
      document.body.dataset.done = "true";
    });
    addEventListener("message", e => at("json=" + e.data));
  </script>
</body></html>`);
}
