/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A site's permissions as the site page lists them (site page spec §3), and
 * the permission constants the site menu (`SvalSiteControls`) shares with it.
 *
 * A row is one permission at one address (`addressForURI`): a host and its
 * port, so each port of a host has rows of its own. A change to a row
 * writes the address's https and http origins alike, which is every origin
 * Firefox's permission manager keys under that address. Permissions a
 * private window holds are never listed, because the page never lists
 * private data.
 */

import {
  addressForURI,
  addressOrigins,
  compareAddresses,
  siteForURI,
} from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/site.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SitePermissions: "resource:///modules/SitePermissions.sys.mjs",
});

export const MEDIA_PERMISSION = "autoplay-media";

/**
 * The permissions the site menu always lists, whatever the site holds; any
 * other the site holds follows them.
 */
export const LISTED_PERMISSIONS = [
  "camera",
  "microphone",
  "geo",
  "desktop-notification",
  "popup",
];

/**
 * Permissions the site menu leaves out: media has its own row, and
 * HTTPS-Only's exception lives in the certificate view.
 */
export const UNLISTED_PERMISSIONS = new Set([
  MEDIA_PERMISSION,
  "https-only-load-insecure",
]);

/** A permission's glyph in the site menu. */
export const PERMISSION_ICONS = {
  camera: "sc-camera",
  microphone: "sc-mic",
  screen: "sc-screen",
  geo: "sc-location",
  "desktop-notification": "sc-bell",
  popup: "sc-popup",
  "persistent-storage": "sc-storage",
  "storage-access": "sc-storage",
  "local-network": "sc-network",
  "loopback-network": "sc-laptop",
  xr: "sc-glasses",
  serial: "sc-usb",
};

/** The cookie exception Manage Exceptions writes; the page lists it last. */
const COOKIE_PERMISSION = "cookie";

/** The permission that lets a site offer to install an extension. */
const INSTALL_PERMISSION = "install";

/**
 * Permissions the page offers a row for only once held. Page Info leaves
 * this one out too (`EXCLUDE_PERMS` in pageinfo/permissions.js): it is held
 * per scheme, under a type the scheme is appended to.
 */
const HELD_ONLY_PERMISSIONS = new Set(["open-protocol-handler"]);

let words = null;

/**
 * @returns {Map<number, string>} The word a permission select shows for each
 *   `SitePermissions` state it offers. Unknown and Prompt both read "Ask".
 *   Only the cookie exception offers the session state
 *   (`SitePermissions.getAvailableStates`).
 */
export function permissionWords() {
  if (!words) {
    const SP = lazy.SitePermissions;
    words = new Map([
      [SP.ALLOW, text("site-permission-allow")],
      [SP.ALLOW_COOKIES_FOR_SESSION, text("site-permission-allow-session")],
      [SP.BLOCK, text("site-permission-block")],
      [SP.UNKNOWN, text("site-permission-ask")],
      [SP.PROMPT, text("site-permission-ask")],
    ]);
  }
  return words;
}

/**
 * @param {string} type
 * @returns {?string} What a permission is called in the site menu, on the
 *   site page and in the Sites list: Firefox's label, except that Sval names
 *   add-ons extensions.
 */
export function permissionLabel(type) {
  if (type === INSTALL_PERMISSION) {
    return text("site-permission-install");
  }
  return lazy.SitePermissions.getPermissionLabel(type);
}

/**
 * @param {string} type A permission's type.
 * @returns {?string} The link type a permission to open links in an
 *   application is held for, such as "mailto": the scheme Firefox appends
 *   to the type (`SitePermissions.PERM_KEY_DELIMITER`). Null for any other
 *   permission.
 */
export function linkTypeOf(type) {
  const [id, scheme] = type.split(lazy.SitePermissions.PERM_KEY_DELIMITER);
  return id === "open-protocol-handler" && scheme ? scheme : null;
}

/**
 * @param {{type: string, capability: number, isDefault: boolean}} perm
 * @param {?string} host The address it is held for, named when it is not
 *   the site's own.
 * @returns {string} What a held permission lets the site do, in a phrase
 *   for the Sites list, such as "Use the camera: allowed". One the defaults
 *   file grants says so, since the user never chose it.
 */
export function permissionPhrase(perm, host = null) {
  const SP = lazy.SitePermissions;
  let phrase;
  if (perm.type === INSTALL_PERMISSION) {
    phrase =
      perm.capability === SP.BLOCK
        ? text("site-permission-install-blocked")
        : text("site-permission-install-allowed");
  } else {
    const label = permissionLabel(perm.type);
    // The states `SitePermissions.getCurrentStateLabel` has a label for.
    const state = {
      [SP.PROMPT]: "ask",
      [SP.ALLOW]: "allowed",
      [SP.ALLOW_COOKIES_FOR_SESSION]: "session",
      [SP.BLOCK]: "blocked",
    }[perm.capability];
    phrase = state
      ? text("site-permission-phrase-state", { label, state })
      : label;
  }
  if (host) {
    phrase = text("site-permission-phrase-on-host", { phrase, host });
  }
  return perm.isDefault
    ? text("site-permission-phrase-default", { phrase })
    : phrase;
}

/**
 * @param {string} type
 * @returns {boolean} Whether a permission of this type gets a row: one
 *   `SitePermissions` manages and names, as the site menu lists them.
 */
function shown(type) {
  const SP = lazy.SitePermissions;
  return (
    !UNLISTED_PERMISSIONS.has(type) &&
    SP.listPermissions().includes(type) &&
    !!SP.getPermissionLabel(type)
  );
}

/**
 * @returns {nsIPermission[]} Every permission a row may show, leaving out a
 *   private window's.
 */
function shownPermissions() {
  return Services.perms.all.filter(
    perm => !perm.principal.privateBrowsingId && shown(perm.type)
  );
}

/**
 * @param {nsIPrincipal} principal
 * @returns {?string} The site the principal's address belongs to.
 */
function siteOfPrincipal(principal) {
  return siteForURI(principal.URI);
}

/**
 * @param {string} id
 * @returns {number} Where the permission sorts among one address's rows.
 */
function rank(id) {
  const listed = LISTED_PERMISSIONS.indexOf(id);
  return listed == -1 ? LISTED_PERMISSIONS.length : listed;
}

/**
 * @param {string} a A permission's type.
 * @param {string} b A permission's type.
 * @returns {number} Their order among one address's rows: the listed
 *   permissions, the others by label, then the cookie exception.
 */
function byPermission(a, b) {
  const last = id => id === COOKIE_PERMISSION;
  return (
    last(a) - last(b) ||
    rank(a) - rank(b) ||
    (permissionLabel(a) ?? a).localeCompare(permissionLabel(b) ?? b)
  );
}

/**
 * @param {string} address
 * @returns {Array<{scheme: string, principal: nsIPrincipal}>} The origins a
 *   permission at the address is kept under, https first.
 */
function originsOf(address) {
  return addressOrigins(address).map(uri => ({
    scheme: uri.scheme,
    principal: Services.scriptSecurityManager.createContentPrincipal(uri, {}),
  }));
}

/**
 * One permission at one address. The address's https and http origins make
 * one row while they agree, or only one of them holds the permission. Where
 * the two hold different answers each has a row of its own, named by its
 * `scheme`, so neither answer is hidden behind the other.
 *
 * @param {string} address
 * @param {string} id The permission's type.
 * @param {Array<{scheme: string, principal: nsIPrincipal}>} origins From
 *   `originsOf`.
 * @returns {Array<{id: string, address: string, scheme: ?string,
 *   principals: nsIPrincipal[], state: number, held: boolean,
 *   isDefault: boolean}>} `principals` are the origins a change writes;
 *   `held` when the user chose the state; `isDefault` when the state is the
 *   defaults file's grant (`nsIPermission.isDefault`).
 */
function rowsOf(address, id, origins) {
  const stored = origins
    .map(origin => ({
      ...origin,
      perm: Services.perms.getPermissionObject(origin.principal, id, true),
    }))
    .filter(origin => origin.perm);
  const row = (scheme, principals, perm) => ({
    id,
    address,
    scheme,
    principals,
    state: perm ? perm.capability : lazy.SitePermissions.getDefault(id),
    held: !!perm && !perm.isDefault,
    isDefault: !!perm?.isDefault,
  });
  const [first, second] = stored;
  if (
    second &&
    (first.perm.capability !== second.perm.capability ||
      first.perm.isDefault !== second.perm.isDefault)
  ) {
    return stored.map(({ scheme, principal, perm }) =>
      row(scheme, [principal], perm)
    );
  }
  return [
    row(
      null,
      origins.map(origin => origin.principal),
      first?.perm
    ),
  ];
}

/**
 * @param {string} site As `siteOf` cuts one.
 * @returns {Map<string, Set<string>>} The types of permission each address
 *   of the site holds, by address.
 */
function heldByAddress(site) {
  const held = new Map();
  for (const perm of shownPermissions()) {
    if (siteOfPrincipal(perm.principal) !== site) {
      continue;
    }
    const address = addressForURI(perm.principal.URI);
    held.set(address, (held.get(address) ?? new Set()).add(perm.type));
  }
  return held;
}

/**
 * @param {string} site As `siteOf` cuts one.
 * @returns {string[]} Every address of the site that holds a permission a
 *   row would show, in `compareAddresses`' order.
 */
export function addressesWithPermissions(site) {
  return [...heldByAddress(site).keys()].sort(compareAddresses);
}

/**
 * Every permission one address can hold, in the page's order: the listed
 * permissions, then every other permission Page Info offers and any other
 * the address holds, by label, each held or at its default; then the cookie
 * exception, offered even when unset.
 *
 * @param {string} address As `addressForURI` gives one.
 * @returns {object[]} Rows, as `rowsOf` makes them.
 */
export function permissionsAt(address) {
  const SP = lazy.SitePermissions;
  const origins = originsOf(address);
  const kept = new Set(origins.map(origin => origin.principal.origin));
  const held = shownPermissions()
    .filter(perm => kept.has(perm.principal.origin))
    .map(perm => perm.type);
  const offered = SP.listPermissions().filter(
    id => shown(id) && !HELD_ONLY_PERMISSIONS.has(id)
  );
  const ids = new Set([
    ...LISTED_PERMISSIONS,
    ...offered,
    ...held,
    COOKIE_PERMISSION,
  ]);
  return [...ids]
    .sort(byPermission)
    .flatMap(id => rowsOf(address, id, origins));
}

/**
 * The permissions a site's addresses hold, and nothing they could hold.
 *
 * @param {string} site As `siteOf` cuts one.
 * @returns {Array<{address: string, rows: object[]}>} Each address holding
 *   a permission, in `compareAddresses`' order, with a row per permission it
 *   holds, as `rowsOf` makes them.
 */
export function savedPermissions(site) {
  return [...heldByAddress(site)]
    .sort(([a], [b]) => compareAddresses(a, b))
    .map(([address, ids]) => {
      const origins = originsOf(address);
      return {
        address,
        rows: [...ids]
          .sort(byPermission)
          .flatMap(id => rowsOf(address, id, origins)),
      };
    });
}

/**
 * Saves a row's permission on each origin of its address.
 *
 * @param {object} row From `permissionsAt` or `savedPermissions`.
 * @param {number} state A `SitePermissions` state other than UNKNOWN, which
 *   is no choice: `clearPermission` gives the row its default.
 */
export function setPermission(row, state) {
  for (const principal of row.principals) {
    lazy.SitePermissions.setForPrincipal(principal, row.id, state);
  }
}

/**
 * Removes a row's permission from each origin of its address.
 *
 * @param {object} row From `permissionsAt` or `savedPermissions`.
 */
export function clearPermission(row) {
  for (const principal of row.principals) {
    lazy.SitePermissions.removeFromPrincipal(principal, row.id);
  }
}

/**
 * @returns {Map<string, nsIPermission[]>} Every permission a row would show,
 *   by the site it is of.
 */
export function permissionsBySite() {
  const bySite = new Map();
  for (const perm of shownPermissions()) {
    const site = siteOfPrincipal(perm.principal);
    if (site) {
      bySite.set(site, [...(bySite.get(site) ?? []), perm]);
    }
  }
  return bySite;
}

/**
 * @returns {string[]} Every site holding a permission a row would show.
 */
export function sitesWithPermissions() {
  return [...permissionsBySite().keys()];
}

/**
 * @param {string} site As `siteOf` cuts one.
 * @param {string[]} [except] Types left out of the count.
 * @returns {number} Every other permission outside private windows whose
 *   origin is of the site, rows or not, as forgetting the site clears them.
 */
export function permissionCount(site, except = []) {
  return Services.perms.all.filter(
    perm =>
      !perm.principal.privateBrowsingId &&
      !except.includes(perm.type) &&
      siteOfPrincipal(perm.principal) === site
  ).length;
}
