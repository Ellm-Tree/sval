/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

// The names a choice can be saved under: a site, a host under it, and either
// on one port, with the order a lookup walks them in.

const {
  hostOfName,
  hostScopeForURI,
  inheritedRule,
  mostSpecificRule,
  scopeChain,
  scopeOf,
  scopeOfName,
  siteOfName,
  siteOrigins,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSite.sys.mjs"
);

add_task(function a_page_on_its_schemes_own_port() {
  Assert.deepEqual(scopeOf("https://app.example.com/a"), {
    site: "example.com",
    host: "app.example.com",
    choice: true,
  });
  Assert.deepEqual(
    scopeOf("https://www.example.com:443/"),
    { site: "example.com", host: "example.com", choice: false },
    "www. of a site is the site, and https's own port names no port"
  );
  Assert.deepEqual(
    scopeOf("http://192.168.1.7/"),
    { site: "192.168.1.7", host: "192.168.1.7", choice: false },
    "an IP address is its own site"
  );
  Assert.equal(scopeOf("about:blank"), null, "no site, no scope");
});

add_task(function a_page_on_another_port() {
  Assert.deepEqual(
    scopeOf("http://192.168.1.7:8443/admin"),
    { site: "192.168.1.7", host: "192.168.1.7:8443", choice: true },
    "a port of an IP address is a scope of its own"
  );
  Assert.deepEqual(scopeOf("https://app.example.com:8443/"), {
    site: "example.com",
    host: "app.example.com:8443",
    choice: true,
  });
  Assert.deepEqual(
    scopeOf("https://www.example.com:8443/"),
    { site: "example.com", host: "example.com:8443", choice: true },
    "www. on a port is the site on that port"
  );
  Assert.deepEqual(
    scopeOf("http://[::1]:8080/"),
    { site: "::1", host: "[::1]:8080", choice: true },
    "an IPv6 address is in brackets before its port"
  );
  Assert.deepEqual(
    scopeOf("http://example.com:443/"),
    { site: "example.com", host: "example.com:443", choice: true },
    "a port that is another scheme's own is still a port here"
  );
  Assert.deepEqual(scopeOfName("192.168.1.7:8443"), {
    site: "192.168.1.7",
    host: "192.168.1.7:8443",
    choice: true,
  });
});

add_task(function the_names_a_lookup_walks() {
  Assert.deepEqual(scopeChain("deep.app.example.com"), [
    "deep.app.example.com",
    "app.example.com",
    "example.com",
  ]);
  Assert.deepEqual(
    scopeChain("app.example.com:8443"),
    [
      "app.example.com:8443",
      "example.com:8443",
      "app.example.com",
      "example.com",
    ],
    "the names on the port come before those without one"
  );
  Assert.deepEqual(scopeChain("192.168.1.7:8443"), [
    "192.168.1.7:8443",
    "192.168.1.7",
  ]);
  Assert.deepEqual(scopeChain("[::1]:8080"), ["[::1]:8080", "::1"]);
  Assert.deepEqual(scopeChain("::1"), ["::1"]);
});

add_task(function the_rule_that_decides() {
  const rules = new Map([
    ["example.com", "site"],
    ["app.example.com", "host"],
    ["example.com:8443", "port"],
  ]);
  const ruleOf = name => rules.get(name);
  Assert.deepEqual(mostSpecificRule("app.example.com", ruleOf), {
    name: "app.example.com",
    rule: "host",
  });
  Assert.deepEqual(
    mostSpecificRule("app.example.com:8443", ruleOf),
    { name: "example.com:8443", rule: "port" },
    "a rule for the port beats a rule for the host"
  );
  Assert.deepEqual(
    mostSpecificRule("app.example.com:9000", ruleOf),
    { name: "app.example.com", rule: "host" },
    "another port follows the host"
  );
  Assert.deepEqual(
    inheritedRule("example.com:8443", ruleOf),
    { name: "example.com", rule: "site" },
    "without its own rule the port gets its site's"
  );
  Assert.deepEqual(
    inheritedRule("app.example.com:8443", ruleOf),
    { name: "example.com:8443", rule: "port" },
    "a host on the port gets the port's"
  );
  Assert.equal(inheritedRule("example.com", ruleOf), null, "a site has none");
});

add_task(function a_names_addresses() {
  const specs = (name, schemes = ["http", "https"]) =>
    siteOrigins(name, schemes).map(uri => uri.spec);
  Assert.deepEqual(specs("example.com"), [
    "http://example.com/",
    "https://example.com/",
  ]);
  Assert.deepEqual(specs("192.168.1.7:8443"), [
    "http://192.168.1.7:8443/",
    "https://192.168.1.7:8443/",
  ]);
  Assert.deepEqual(specs("[::1]:8080"), [
    "http://[::1]:8080/",
    "https://[::1]:8080/",
  ]);
  Assert.deepEqual(specs("::1"), ["http://[::1]/", "https://[::1]/"]);
  Assert.deepEqual(
    specs("example.com:443"),
    ["http://example.com:443/"],
    "under https the page is named without its port, so the name has no https address"
  );
});

add_task(function a_names_parts() {
  Assert.equal(hostOfName("192.168.1.7:8443"), "192.168.1.7");
  Assert.equal(hostOfName("[::1]:8080"), "::1");
  Assert.equal(hostOfName("app.example.com"), "app.example.com");
  Assert.equal(siteOfName("app.example.com:8443"), "example.com");
  Assert.equal(siteOfName("192.168.1.7:8443"), "192.168.1.7");
});

add_task(function a_filter_rules_scopes_leave_the_port_out() {
  const uri = Services.io.newURI("http://app.example.com:8443/");
  Assert.deepEqual(hostScopeForURI(uri), {
    site: "example.com",
    host: "app.example.com",
    choice: true,
  });
  Assert.deepEqual(
    hostScopeForURI(Services.io.newURI("http://192.168.1.7:8443/")),
    { site: "192.168.1.7", host: "192.168.1.7", choice: false }
  );
  Assert.equal(hostScopeForURI(Services.io.newURI("about:blank")), null);
});
