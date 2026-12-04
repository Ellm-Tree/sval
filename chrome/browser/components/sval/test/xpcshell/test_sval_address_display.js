/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * What the address field shows while it is not focused
 * (`SvalAddressDisplay`), and the toolbar's controls in their sets
 * (`SvalToolbar`).
 */

const { addressTail, displayDomain, tailChunks } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAddressDisplay.sys.mjs"
);
const { ROW_LEAVE, SET_CONTROLS, SET_LEAVE } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalToolbar.sys.mjs"
);

const uri = spec => Services.io.newURI(spec);

add_task(function only_a_web_page_is_shortened_to_its_host() {
  Assert.equal(
    displayDomain(uri("https://www.example.com/a?b#c")),
    "example.com"
  );
  Assert.equal(
    displayDomain(uri("http://sub.example.org:8080/")),
    "sub.example.org"
  );
  Assert.equal(
    displayDomain(uri("https://wwwx.example.com/")),
    "wwwx.example.com"
  );
  Assert.equal(displayDomain(uri("about:license")), "");
  Assert.equal(displayDomain(uri("file:///tmp/x.html")), "");
  Assert.equal(displayDomain(null), "");
});

add_task(function the_tail_is_the_path_with_the_query_on_request() {
  const page = uri("https://git.example.com/owner/repo/pulls/1?a=1&b=2#c");
  const decoded = "https://git.example.com/owner/repo/pulls/1?a=1&b=2#c";
  Assert.equal(addressTail(page, decoded, "path"), "/owner/repo/pulls/1");
  Assert.equal(
    addressTail(page, decoded, "full"),
    "/owner/repo/pulls/1?a=1&b=2#c"
  );
  Assert.equal(
    addressTail(uri("https://example.com/"), "https://example.com/", "full"),
    "",
    "the site's root has no tail"
  );
  Assert.equal(
    addressTail(
      uri("http://example.com:8080/a"),
      "http://example.com:8080/a",
      "path"
    ),
    "/a",
    "a port stays with the host"
  );
});

add_task(function a_route_in_the_fragment_is_the_path() {
  const path = spec => addressTail(uri(spec), spec, "path");
  Assert.equal(
    path("https://portal.azure.com/#@tenant.example/resource/billing"),
    "/#@tenant.example/resource/billing",
    "a fragment holding a path stands in for the bare root"
  );
  Assert.equal(
    path("https://mail.example.com/?x=1#inbox/123?compose=new"),
    "/#inbox/123",
    "the page's query and the route's own are dropped"
  );
  Assert.equal(path("https://example.com/#top"), "", "an anchor stays hidden");
  Assert.equal(
    path("https://example.com/docs/#/section"),
    "/docs/",
    "a real path keeps its fragment hidden"
  );
});

add_task(function the_tail_splits_at_its_punctuation() {
  Assert.deepEqual(tailChunks("/hello/world/this?x=1&y=2#z"), [
    "/hello",
    "/world",
    "/this",
    "?x=1",
    "&y=2",
    "#z",
  ]);
  Assert.deepEqual(tailChunks("/dir/"), ["/dir", "/"]);
  Assert.deepEqual(tailChunks(""), []);
});

/**
 * Each control stands in one set, and each rule for leaving names only
 * controls of its own set, or of the row.
 */
add_task(function each_control_stands_in_one_set() {
  const all = Object.values(SET_CONTROLS).flat();
  Assert.equal(new Set(all).size, all.length, "no control is in two sets");
  for (const id of ROW_LEAVE) {
    Assert.ok(all.includes(id), `${id} leaves the row from a set`);
  }
  for (const [set, rule] of Object.entries(SET_LEAVE)) {
    for (const id of [...rule.leave, ...(rule.column ?? [])]) {
      Assert.ok(SET_CONTROLS[set].includes(id), `${id} leaves ${set}`);
    }
  }
});
