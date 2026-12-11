/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

// A file a service worker caches at install, answered after a moment so
// several requests overlap. `?run=<key>&file=<n>` serves one and counts the
// requests in flight for that run, and `?stats=<key>` answers
// {"inFlight": <in flight now>, "most": <most in flight at once>,
// "served": <files served>}. With `&hold=1` a file is answered once
// `?release=<key>` has been asked for. `?page=1` answers at once, as a
// page's own load.
const { setTimeout } = ChromeUtils.importESModule(
  "resource://gre/modules/Timer.sys.mjs"
);

function stateKey(key) {
  return `sval_sw_install_slow:${key}`;
}

function read(key) {
  const text = getState(stateKey(key));
  return text ? JSON.parse(text) : { inFlight: 0, most: 0, served: 0 };
}

function write(key, stats) {
  setState(stateKey(key), JSON.stringify(stats));
}

function released(key) {
  return getState(`sval_sw_install_slow:release:${key}`) == "1";
}

function handleRequest(request, response) {
  const query = new URLSearchParams(request.queryString);
  response.setHeader("Cache-Control", "no-store", false);
  response.setHeader("Content-Type", "text/plain", false);
  if (query.has("page")) {
    response.write("page");
    return;
  }
  if (query.has("release")) {
    setState(`sval_sw_install_slow:release:${query.get("release")}`, "1");
    response.write("released");
    return;
  }
  if (query.has("stats")) {
    const { inFlight, most, served } = read(query.get("stats"));
    response.setHeader("Content-Type", "application/json", false);
    response.write(JSON.stringify({ inFlight, most, served }));
    return;
  }
  const key = query.get("run");
  const stats = read(key);
  stats.inFlight++;
  stats.most = Math.max(stats.most, stats.inFlight);
  write(key, stats);
  response.processAsync();
  const answer = () => {
    const after = read(key);
    after.inFlight--;
    after.served++;
    write(key, after);
    response.write(`file ${query.get("file")}`);
    response.finish();
  };
  if (!query.has("hold")) {
    setTimeout(answer, 300);
    return;
  }
  // A file held past 20 seconds is answered anyway: a browser that sends
  // the install's files on every connection to this server sends the
  // release on none, and the run would never end.
  const giveUp = Date.now() + 20_000;
  const poll = () =>
    released(key) || Date.now() > giveUp ? answer() : setTimeout(poll, 50);
  poll();
}
