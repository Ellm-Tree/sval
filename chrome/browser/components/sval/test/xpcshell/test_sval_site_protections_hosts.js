/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Protections, video and audio, and fingerprinting exceptions for one host
 * under its site: each field resolves on its own from the
 * most specific name holding it, and Gecko's stores give each origin that
 * name's choice.
 */

const { OVERRIDE_PREFS, SITE_BRANCH, SvalSiteProtections } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs"
  );

do_get_profile();

const { ALLOW_ACTION, DENY_ACTION, UNKNOWN_ACTION } = Ci.nsIPermissionManager;

/**
 * @param {string} origin
 * @returns {nsIPrincipal}
 */
function principalOf(origin) {
  return Services.scriptSecurityManager.createContentPrincipal(
    Services.io.newURI(origin),
    {}
  );
}

/**
 * @param {string} origin
 * @returns {number} The content-blocking allow list's answer for a page of
 *   `origin`: ALLOW lifts its protections (`ContentBlockingAllowList::Check`).
 */
function allowList(origin) {
  return Services.perms.testPermissionFromPrincipal(
    principalOf(origin),
    "trackingprotection"
  );
}

/**
 * @param {string} origin
 * @returns {number} The media permission Gecko's gate reads for `origin`.
 */
function media(origin) {
  return Services.perms.testExactPermissionFromPrincipal(
    principalOf(origin),
    "autoplay-media"
  );
}

function clearRules() {
  for (const name of Services.prefs.getChildList(SITE_BRANCH)) {
    Services.prefs.clearUserPref(name);
  }
}

add_setup(function () {
  SvalSiteProtections.start();
  registerCleanupFunction(clearRules);
});

add_task(function a_hosts_protections_on_under_its_sites_off() {
  SvalSiteProtections.setProtections("app.example.com", "on");
  Assert.deepEqual(
    SvalSiteProtections.ruleFor("app.example.com"),
    {},
    "on, as its site is, stores nothing"
  );

  SvalSiteProtections.setProtections("example.com", "off");
  SvalSiteProtections.setProtections("app.example.com", "on");
  Assert.deepEqual(SvalSiteProtections.ruleFor("app.example.com"), {
    protections: "on",
  });
  Assert.equal(allowList("https://app.example.com"), DENY_ACTION, "the host");
  Assert.equal(
    allowList("https://deep.app.example.com"),
    DENY_ACTION,
    "a name under the host"
  );
  Assert.equal(
    allowList("https://other.example.com"),
    ALLOW_ACTION,
    "its sibling keeps the site's protections off"
  );
  Assert.equal(
    SvalSiteProtections.protectionsFor("deep.app.example.com"),
    "on"
  );
  Assert.equal(SvalSiteProtections.protectionsFor("other.example.com"), "off");

  SvalSiteProtections.setProtections("example.com", "on");
  Assert.equal(
    allowList("https://other.example.com"),
    UNKNOWN_ACTION,
    "the site's choice goes from its hosts"
  );
  Assert.deepEqual(
    SvalSiteProtections.ruleFor("app.example.com"),
    { protections: "on" },
    "and leaves the host's own"
  );

  SvalSiteProtections.setRule("app.example.com", null);
  Assert.notEqual(
    allowList("https://app.example.com"),
    ALLOW_ACTION,
    "the host's reset leaves its protections on"
  );
  clearRules();
});

add_task(function a_hosts_protections_off_survives_its_sites_reset() {
  SvalSiteProtections.setProtections("example.com", "off");
  SvalSiteProtections.setProtections("app.example.com", "off");
  Assert.deepEqual(
    SvalSiteProtections.ruleFor("app.example.com"),
    {},
    "off, as its site is, stores nothing"
  );
  SvalSiteProtections.setProtections("example.com", "on");
  SvalSiteProtections.setProtections("app.example.com", "off");
  SvalSiteProtections.setRule("example.com", null);
  Assert.equal(allowList("https://app.example.com"), ALLOW_ACTION);
  Assert.equal(allowList("https://example.com"), UNKNOWN_ACTION);
  clearRules();
});

add_task(function a_hosts_media_rule() {
  SvalSiteProtections.setMedia("example.com", "block");
  SvalSiteProtections.setMedia("app.example.com", "allow");
  Assert.equal(
    SvalSiteProtections.ruleFor("app.example.com").protections,
    undefined,
    "a media rule holds no protections"
  );
  Assert.equal(media("https://app.example.com"), ALLOW_ACTION, "the host");
  Assert.equal(media("https://example.com"), DENY_ACTION, "the site");

  SvalSiteProtections.coverOrigin(principalOf("https://deep.app.example.com"));
  SvalSiteProtections.coverOrigin(principalOf("https://other.example.com"));
  Assert.equal(
    media("https://deep.app.example.com"),
    ALLOW_ACTION,
    "a page under the host takes the host's choice as it loads"
  );
  Assert.equal(
    media("https://other.example.com"),
    DENY_ACTION,
    "its sibling takes the site's"
  );
  Assert.equal(SvalSiteProtections.mediaFor("deep.app.example.com"), "allow");

  SvalSiteProtections.setMedia("example.com", "ask");
  Assert.equal(
    media("https://deep.app.example.com"),
    ALLOW_ACTION,
    "a choice at the site leaves the host's origins alone"
  );
  Assert.equal(
    media("https://other.example.com"),
    Ci.nsIAutoplay.BLOCKED_ALL,
    "and reaches the rest"
  );

  SvalSiteProtections.setMedia("app.example.com", "");
  Assert.equal(
    media("https://deep.app.example.com"),
    Ci.nsIAutoplay.BLOCKED_ALL,
    "the host's reset gives its origins the site's choice"
  );
  clearRules();
});

add_task(function a_hosts_fingerprinting_exception() {
  SvalSiteProtections.setExceptions("app.example.com", ["fonts"]);
  SvalSiteProtections.setMedia("media.example.com", "allow");
  const entries = JSON.parse(
    Services.prefs.getDefaultBranch("").getStringPref(OVERRIDE_PREFS[0], "")
  );
  Assert.deepEqual(
    entries.map(entry => entry.firstPartyDomain),
    ["app.example.com"],
    "the host's entry is named by the host, and a host with only media has none"
  );
  Assert.deepEqual(SvalSiteProtections.exceptionsFor("deep.app.example.com"), [
    "fonts",
  ]);
  Assert.deepEqual(SvalSiteProtections.exceptionsFor("example.com"), []);
  clearRules();
});

add_task(function a_ports_choices_are_that_ports_alone() {
  SvalSiteProtections.setProtections("192.168.1.7:8443", "off");
  SvalSiteProtections.setMedia("192.168.1.7:8443", "allow");
  Assert.deepEqual(SvalSiteProtections.ruleFor("192.168.1.7:8443"), {
    protections: "off",
    media: "allow",
  });
  Assert.equal(allowList("https://192.168.1.7:8443"), ALLOW_ACTION, "the port");
  Assert.equal(media("http://192.168.1.7:8443"), ALLOW_ACTION, "its media");
  Assert.equal(
    allowList("https://192.168.1.7:9000"),
    UNKNOWN_ACTION,
    "another port keeps its protections"
  );
  Assert.equal(
    allowList("https://192.168.1.7"),
    UNKNOWN_ACTION,
    "and so does the host's own port"
  );
  Assert.equal(SvalSiteProtections.protectionsFor("192.168.1.7:8443"), "off");
  Assert.equal(SvalSiteProtections.protectionsFor("192.168.1.7:9000"), "on");
  Assert.equal(SvalSiteProtections.mediaFor("192.168.1.7:8443"), "allow");
  clearRules();
});

add_task(function a_port_follows_its_host_until_it_has_a_choice() {
  SvalSiteProtections.setProtections("192.168.1.7", "off");
  SvalSiteProtections.setMedia("192.168.1.7", "allow");
  Assert.equal(SvalSiteProtections.protectionsFor("192.168.1.7:8443"), "off");
  SvalSiteProtections.setProtections("192.168.1.7:9000", "off");
  Assert.deepEqual(
    SvalSiteProtections.ruleFor("192.168.1.7:9000"),
    {},
    "off, as its host is, stores nothing"
  );

  SvalSiteProtections.coverOrigin(principalOf("http://192.168.1.7:8443"));
  Assert.equal(
    allowList("https://192.168.1.7:8443"),
    ALLOW_ACTION,
    "a page on a port takes its host's protections as it loads"
  );
  Assert.equal(
    media("http://192.168.1.7:8443"),
    ALLOW_ACTION,
    "and its media choice"
  );

  SvalSiteProtections.setProtections("192.168.1.7:8443", "on");
  Assert.deepEqual(SvalSiteProtections.ruleFor("192.168.1.7:8443"), {
    protections: "on",
  });
  Assert.equal(
    allowList("https://192.168.1.7:8443"),
    DENY_ACTION,
    "the port's own choice beats its host's"
  );

  SvalSiteProtections.setRule("192.168.1.7:8443", null);
  Assert.equal(
    allowList("https://192.168.1.7:8443"),
    ALLOW_ACTION,
    "the port's reset gives it its host's again"
  );
  SvalSiteProtections.setProtections("192.168.1.7", "on");
  Assert.equal(
    allowList("https://192.168.1.7:8443"),
    UNKNOWN_ACTION,
    "the host's choice goes from its ports"
  );
  clearRules();
});

add_task(function a_ports_fingerprinting_exception() {
  SvalSiteProtections.setExceptions("app.example.com:8443", ["fonts"]);
  const entries = JSON.parse(
    Services.prefs.getDefaultBranch("").getStringPref(OVERRIDE_PREFS[0], "")
  );
  Assert.deepEqual(
    entries.map(entry => entry.firstPartyDomain),
    ["app.example.com:8443"],
    "the port's entry is named by the host and its port"
  );
  Assert.deepEqual(SvalSiteProtections.exceptionsFor("app.example.com:8443"), [
    "fonts",
  ]);
  Assert.deepEqual(SvalSiteProtections.exceptionsFor("app.example.com"), []);
  clearRules();
});

add_task(function rules_list_sites_and_hosts() {
  SvalSiteProtections.setMedia("example.com", "allow");
  SvalSiteProtections.setMedia("app.example.com", "block");
  Services.prefs.setStringPref(
    SITE_BRANCH + "www.example.com",
    JSON.stringify({ media: "block" })
  );
  Services.prefs.setStringPref(
    SITE_BRANCH + "www.example.com:8443",
    JSON.stringify({ media: "block" })
  );
  SvalSiteProtections.setMedia("example.com:8443", "block");
  Assert.deepEqual(
    [...SvalSiteProtections.rules().keys()],
    ["app.example.com", "example.com", "example.com:8443"],
    "a name that is no scope of its own, as www. of a site, is dropped"
  );
  clearRules();
});
