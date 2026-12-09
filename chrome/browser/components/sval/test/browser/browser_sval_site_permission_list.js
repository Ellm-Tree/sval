/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * A site's permissions as the site page lists them (site page spec §3). At
 * one address: every permission Page Info offers, the five the site menu
 * lists first, and the cookie exception last. A port is an address of its
 * own, and an address's https and http origins are one row until they hold
 * different answers. For the whole site: only what each address holds. A
 * change writes each origin of the row's address and no other address.
 */

const {
  LISTED_PERMISSIONS,
  addressesWithPermissions,
  permissionLabel,
  permissionsAt,
  savedPermissions,
  setPermission,
  clearPermission,
  sitesWithPermissions,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs"
);
const { addressForURI, addressOfEntry, addressOrigins, siteForURI } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSite.sys.mjs"
  );

const SITE = "a.com";

/**
 * The permissions an address offers, held or not: the listed five, then
 * each other one Page Info offers, by label.
 */
function offered() {
  const others = new Set([
    ...LISTED_PERMISSIONS,
    "autoplay-media",
    "https-only-load-insecure",
    "open-protocol-handler",
    "cookie",
  ]);
  return [
    ...LISTED_PERMISSIONS,
    ...SitePermissions.listPermissions()
      .filter(id => !others.has(id) && permissionLabel(id))
      .sort((a, b) => permissionLabel(a).localeCompare(permissionLabel(b))),
  ];
}

/**
 * @param {string} origin
 * @param {object} [attrs]
 * @returns {nsIPrincipal}
 */
function principalOf(origin, attrs = {}) {
  return Services.scriptSecurityManager.createContentPrincipal(
    Services.io.newURI(origin),
    attrs
  );
}

/**
 * @param {string} origin
 * @param {string} id
 * @returns {number} The state the origin itself holds.
 */
function stateAt(origin, id) {
  return SitePermissions.getForPrincipal(principalOf(origin), id).state;
}

/**
 * @param {object} row
 * @returns {string} The row as "id scheme state held", for comparing lists.
 */
function describe(row) {
  return [row.id, row.scheme ?? "both", row.state, row.held].join(" ");
}

function removeAll() {
  for (const perm of Services.perms.all) {
    if (siteForURI(perm.principal.URI) === SITE) {
      Services.perms.removePermission(perm);
    }
  }
}

add_setup(async function () {
  removeAll();
  registerCleanupFunction(removeAll);
});

add_task(async function a_port_is_an_address_of_its_own() {
  const address = spec => addressForURI(Services.io.newURI(spec));
  // eslint-disable-next-line sdl/no-insecure-url
  Assert.equal(address("http://127.0.0.1:8799/x"), "127.0.0.1:8799", "a port");
  Assert.equal(address("https://a.com/"), "a.com", "a scheme's own port");
  Assert.equal(address("https://a.com:443/"), "a.com", "written out or not");
  Assert.equal(address("about:blank"), null, "a page with no site");
  Assert.deepEqual(
    addressOrigins("a.com:8443").map(uri => uri.prePath),
    // eslint-disable-next-line sdl/no-insecure-url
    ["https://a.com:8443", "http://a.com:8443"],
    "an address is its https and http origins"
  );
  Assert.deepEqual(
    addressOrigins("a.com:443").map(uri => uri.prePath),
    // eslint-disable-next-line sdl/no-insecure-url
    ["http://a.com:443"],
    "https on its own port is the address without the port"
  );
  Assert.deepEqual(
    addressOfEntry(" 127.0.0.1:8533 "),
    { site: "127.0.0.1", address: "127.0.0.1:8533" },
    "a typed address keeps its port"
  );
  Assert.deepEqual(
    // eslint-disable-next-line sdl/no-insecure-url
    addressOfEntry("http://mail.a.com:8080/inbox"),
    { site: "a.com", address: "mail.a.com:8080" },
    "typed with a scheme and a path"
  );
  Assert.equal(addressOfEntry("").error, "empty", "nothing typed");
  Assert.equal(addressOfEntry("ftp://a.com").error, "not-a-site", "no site");
});

add_task(async function an_addresss_permissions_in_the_pages_order() {
  removeAll();
  const SP = SitePermissions;
  SP.setForPrincipal(principalOf("https://a.com"), "camera", SP.ALLOW);
  SP.setForPrincipal(
    principalOf("https://mail.a.com"),
    "desktop-notification",
    SP.BLOCK
  );
  SP.setForPrincipal(principalOf("https://a.com:8443"), "geo", SP.ALLOW);
  SP.setForPrincipal(
    principalOf("https://a.com"),
    "cookie",
    SP.ALLOW_COOKIES_FOR_SESSION
  );
  SP.setForPrincipal(principalOf("https://a.com"), "screen", SP.BLOCK);
  // The address's http origin holds another answer.
  // eslint-disable-next-line sdl/no-insecure-url
  SP.setForPrincipal(principalOf("http://a.com"), "camera", SP.BLOCK);
  SP.setForPrincipal(principalOf("https://mail.a.com"), "cookie", SP.ALLOW);
  // An internal permission with no row of its own.
  Services.perms.addFromPrincipal(
    principalOf("https://a.com"),
    "3rdPartyStorage^https://x.com",
    Services.perms.ALLOW_ACTION
  );
  // A permission no row shows, and one from a private window.
  SP.setForPrincipal(principalOf("https://a.com"), "autoplay-media", SP.ALLOW);
  SP.setForPrincipal(
    principalOf("https://a.com", { privateBrowsingId: 1 }),
    "microphone",
    SP.ALLOW,
    SP.SCOPE_SESSION
  );

  const rows = permissionsAt("a.com");
  Assert.ok(offered().includes("install"), "installing is offered");
  Assert.deepEqual(
    rows.map(describe),
    [
      ...offered().flatMap(id => {
        if (id === "camera") {
          return [
            `camera https ${SP.ALLOW} true`,
            `camera http ${SP.BLOCK} true`,
          ];
        }
        return id === "screen"
          ? [`screen both ${SP.BLOCK} true`]
          : [`${id} both ${SP.getDefault(id)} false`];
      }),
      `cookie both ${SP.ALLOW_COOKIES_FOR_SESSION} true`,
    ],
    "every permission, the two schemes' answers apart, then cookies"
  );
  Assert.ok(
    rows.every(row => row.address === "a.com"),
    "no other address's permission is among them"
  );

  Assert.deepEqual(
    permissionsAt("a.com:8443")
      .filter(row => row.held)
      .map(describe),
    [`geo both ${SP.ALLOW} true`],
    "a port holds only its own"
  );
  Assert.deepEqual(
    permissionsAt("a.com:8533").filter(row => row.held),
    [],
    "and another port holds none of it"
  );

  Assert.deepEqual(
    savedPermissions(SITE).map(({ address, rows: held }) => [
      address,
      held.map(describe),
    ]),
    [
      [
        "a.com",
        [
          `camera https ${SP.ALLOW} true`,
          `camera http ${SP.BLOCK} true`,
          `screen both ${SP.BLOCK} true`,
          `cookie both ${SP.ALLOW_COOKIES_FOR_SESSION} true`,
        ],
      ],
      ["a.com:8443", [`geo both ${SP.ALLOW} true`]],
      [
        "mail.a.com",
        [
          `desktop-notification both ${SP.BLOCK} true`,
          `cookie both ${SP.ALLOW} true`,
        ],
      ],
    ],
    "the whole site lists only what each address holds"
  );
  Assert.deepEqual(
    addressesWithPermissions(SITE),
    ["a.com", "a.com:8443", "mail.a.com"],
    "the addresses holding a permission"
  );
  Assert.ok(
    sitesWithPermissions().includes(SITE),
    "the site is among the sites holding permissions"
  );
  removeAll();
});

add_task(async function a_change_writes_the_rows_address_alone() {
  removeAll();
  const SP = SitePermissions;
  // eslint-disable-next-line sdl/no-insecure-url
  const [HTTP_8799, HTTP_8533] = ["http://a.com:8799", "http://a.com:8533"];
  SP.setForPrincipal(principalOf(HTTP_8799), "camera", SP.BLOCK);

  const rowAt = (address, id) =>
    permissionsAt(address).find(row => row.id === id);
  Assert.equal(
    describe(rowAt("a.com:8799", "camera")),
    `camera both ${SP.BLOCK} true`,
    "one scheme's answer is the address's"
  );

  setPermission(rowAt("a.com:8799", "camera"), SP.ALLOW);
  Assert.equal(stateAt(HTTP_8799, "camera"), SP.ALLOW, "its http origin");
  Assert.equal(
    stateAt("https://a.com:8799", "camera"),
    SP.ALLOW,
    "and its https origin take the change"
  );
  Assert.equal(
    stateAt(HTTP_8533, "camera"),
    SP.getDefault("camera"),
    "another port keeps its default"
  );
  Assert.equal(
    stateAt("https://a.com", "camera"),
    SP.getDefault("camera"),
    "and so does the address without a port"
  );

  setPermission(rowAt("a.com:8533", "camera"), SP.BLOCK);
  Assert.deepEqual(
    [stateAt(HTTP_8799, "camera"), stateAt(HTTP_8533, "camera")],
    [SP.ALLOW, SP.BLOCK],
    "two ports of one host hold different answers"
  );

  clearPermission(rowAt("a.com:8799", "camera"));
  Assert.deepEqual(
    addressesWithPermissions(SITE),
    ["a.com:8533"],
    "a cleared address holds nothing"
  );

  // Where the two schemes differ, each row writes its own scheme.
  SP.setForPrincipal(principalOf("https://a.com"), "geo", SP.ALLOW);
  // eslint-disable-next-line sdl/no-insecure-url
  SP.setForPrincipal(principalOf("http://a.com"), "geo", SP.BLOCK);
  const http = permissionsAt("a.com").find(
    row => row.id === "geo" && row.scheme === "http"
  );
  clearPermission(http);
  Assert.equal(
    stateAt("https://a.com", "geo"),
    SP.ALLOW,
    "https keeps its own"
  );
  Assert.equal(
    describe(rowAt("a.com", "geo")),
    `geo both ${SP.ALLOW} true`,
    "and the two are one row again"
  );
  removeAll();
});

add_task(async function cookies_are_offered_with_nothing_held() {
  removeAll();
  const rows = permissionsAt("a.com");
  Assert.deepEqual(
    rows.map(r => r.id),
    [...offered(), "cookie"],
    "an address holding nothing still offers every permission and Cookies"
  );
  Assert.equal(
    rows.at(-1).state,
    SitePermissions.getDefault("cookie"),
    "Cookies at their default"
  );
  Assert.deepEqual(savedPermissions(SITE), [], "the site lists nothing");
  Assert.ok(
    !sitesWithPermissions().includes(SITE),
    "and the site holds no permissions"
  );
});
