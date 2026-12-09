/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What a site is, and the names a choice for one can be saved under.
 * A site is a registrable domain by the Public Suffix List,
 * so `www.ebay.co.uk` and `pay.ebay.co.uk` are one. Hosts with no registrable
 * domain (IP literals, `localhost`, single-label intranet names) are their
 * own site. Only http and https addresses have one.
 *
 * A choice is saved under a name: the site, a host under it, or either with
 * a port (`192.168.1.7:8443`), since two ports of one host can be two
 * unrelated servers. A name with a port covers that port alone, on the host
 * and on the names under it.
 */

/**
 * The site of an http or https URI's host, by the Public Suffix List.
 *
 * @param {string} uriHost `nsIURI.host`.
 * @returns {{site: string, host: string, suffix?: true}|null} The site and
 *   the host it was read from, or null for a host this cannot classify. A
 *   host that is itself a public suffix, such as `github.io`, is its own
 *   site and has `suffix`.
 */
function siteOfHost(uriHost) {
  // `example.com.` and `example.com` are one site: a trailing dot must not
  // let a page dodge the decision made for the name without it. Any other
  // empty label, such as a second trailing dot, names no host, and would
  // otherwise be a site of its own.
  const host = uriHost.replace(/\.$/, "");
  if (!host || host.split(".").includes("")) {
    return null;
  }
  try {
    return { site: Services.eTLD.getBaseDomainFromHost(host), host };
  } catch (e) {
    // An IP literal, `localhost` or a single-label host has no registrable
    // domain, so the host is the site. Any other failure is a host this
    // function cannot classify.
    if (e.result === Cr.NS_ERROR_HOST_IS_IP_ADDRESS) {
      return { site: host, host };
    }
    if (e.result === Cr.NS_ERROR_INSUFFICIENT_DOMAIN_LEVELS) {
      return host.includes(".")
        ? { site: host, host, suffix: true }
        : { site: host, host };
    }
    return null;
  }
}

/**
 * @param {string} name A host, with its port where it has one: what
 *   `nsIURI.hostPort` gives, or the name a rule is saved under.
 * @returns {{host: string, port: ?string}} Its host, an IPv6 literal without
 *   its brackets as `nsIURI.host` gives one, and its port.
 */
function partsOf(name) {
  const bracketed = /^\[(.*)\](?::(\d+))?$/.exec(name);
  if (bracketed) {
    return { host: bracketed[1], port: bracketed[2] ?? null };
  }
  // A bare IPv6 literal has several colons and no port.
  const ported = /^([^:]*):(\d+)$/.exec(name);
  return ported
    ? { host: ported[1], port: ported[2] }
    : { host: name, port: null };
}

/**
 * @param {string} host As `nsIURI.host` gives one.
 * @param {?string} port
 * @returns {string} The name of `host` at `port`, as `nsIURI.hostPort`
 *   writes it, or `host` itself where there is no port.
 */
function nameAt(host, port) {
  if (!port) {
    return host;
  }
  return host.includes(":") ? `[${host}]:${port}` : `${host}:${port}`;
}

/**
 * The scopes a choice made on a page of `name` can be saved at: the page's
 * own name, and the site above it. A page offers the choice only when its
 * name differs from its site. `www.` of a site is the site, and an IP
 * address, `localhost` and a public suffix are their own sites, so on its
 * scheme's own port none of them offers it. A page on any other port always
 * does, under its host and that port.
 *
 * @param {string} name A host, with its port where it has one, as
 *   `nsIURI.hostPort` gives it.
 * @returns {{site: string, host: string, choice: boolean}|null} The site,
 *   the name a narrower rule is saved under (the site where there is no
 *   choice), and whether there is a choice; null for a host `siteOfHost`
 *   cannot classify.
 */
export function scopeOfName(name) {
  const { host: uriHost, port } = partsOf(name);
  const found = siteOfHost(uriHost);
  if (!found) {
    return null;
  }
  const { site, host } = found;
  const under = !found.suffix && host !== site && host !== `www.${site}`;
  return {
    site,
    host: nameAt(under ? host : site, port),
    choice: under || !!port,
  };
}

/**
 * @param {string} urlString An http or https address.
 * @returns {{site: string, host: string, choice: boolean}|null} Its scopes,
 *   as `scopeOfName` gives them, or null for any other address.
 */
export function scopeOf(urlString) {
  let uri;
  try {
    uri = Services.io.newURI(urlString);
  } catch {
    return null;
  }
  if (uri.scheme !== "http" && uri.scheme !== "https") {
    return null;
  }
  return scopeOfName(uri.hostPort);
}

/**
 * The names whose rules can decide for `name`, most specific first: the
 * host, each name above it, then its site, all at the page's port where it
 * has one, and then the same names without a port. A rule covers the names
 * under its own, so the first of these holding a rule for a control decides
 * it. A port's rules come first because a port can be a server of its own.
 * Gecko's lookups walk the same names (`SvalPolicyAllowsScript`,
 * `SvalHostInSites`, `SvalRFPService::NarrowFirstPartyDomain`).
 *
 * @param {string} name A site or a narrower name, as `scopeOfName` names it.
 * @returns {string[]}
 */
export function scopeChain(name) {
  const { host, port } = partsOf(name);
  const found = siteOfHost(host);
  if (!found) {
    return [];
  }
  const names = [];
  let above = found.host;
  while (above !== found.site && above.endsWith(`.${found.site}`)) {
    names.push(above);
    above = above.slice(above.indexOf(".") + 1);
  }
  names.push(found.site);
  return port ? [...names.map(each => nameAt(each, port)), ...names] : names;
}

/**
 * @param {string} name A site or a narrower name.
 * @returns {string|null} The site it is under.
 */
export function siteOfName(name) {
  return siteOfHost(partsOf(name).host)?.site ?? null;
}

/**
 * @param {string} name A site or a narrower name.
 * @returns {string} Its host, without the port a name can carry.
 */
export function hostOfName(name) {
  return partsOf(name).host;
}

/**
 * The first answer `ruleOf` gives along `host`'s scope chain.
 *
 * @template T
 * @param {string} host
 * @param {(name: string) => T|undefined} ruleOf A store's own rule for a
 *   name, undefined where it holds none.
 * @returns {{name: string, rule: T}|null} The rule that decides and the
 *   name it is saved under, or null where no name holds one.
 */
export function mostSpecificRule(host, ruleOf) {
  for (const name of scopeChain(host)) {
    const rule = ruleOf(name);
    if (rule !== undefined) {
      return { name, rule };
    }
  }
  return null;
}

/**
 * The answer `ruleOf` gives for the nearest name above `name`: what `name`
 * gets without a rule of its own.
 *
 * @template T
 * @param {string} name A site or a narrower name.
 * @param {(name: string) => T|undefined} ruleOf As for `mostSpecificRule`.
 * @returns {{name: string, rule: T}|null}
 */
export function inheritedRule(name, ruleOf) {
  for (const above of scopeChain(name).slice(1)) {
    const rule = ruleOf(above);
    if (rule !== undefined) {
      return { name: above, rule };
    }
  }
  return null;
}

/**
 * @param {string} urlString
 * @returns {string|null} The address's site, or null for an address that
 *   has none: anything but an http or https page of a host `scopeOfName`
 *   can classify.
 */
export function siteOf(urlString) {
  return scopeOf(urlString)?.site ?? null;
}

/**
 * The site a rule the user types covers: what they typed, read as a host or
 * as an address, cut to its registrable domain by the Public Suffix List as
 * `siteOf` cuts a page's address, so the rule is the one a page of it is
 * decided by.
 *
 * @param {string} text
 * @returns {{site: string, host: string, suffix?: true}|{error: string}}
 *   The site and the host it was read from, or why there is none: `"empty"`
 *   or `"not-a-site"`. A host that is itself a public suffix, such as
 *   `github.io`, is its own site, as in `siteOf`, and has `suffix`: the
 *   rule covers that host alone, since each name under it is a site of its
 *   own.
 */
export function siteOfEntry(text) {
  const uri = uriOfEntry(text);
  return uri.error ? uri : (siteOfHost(uri.host) ?? { error: "not-a-site" });
}

/**
 * @param {string} text What the user typed: a host or an address.
 * @returns {nsIURI|{error: string}} The http or https address it names, read
 *   as https where it gives no scheme, or why there is none: `"empty"` or
 *   `"not-a-site"`.
 */
function uriOfEntry(text) {
  const trimmed = String(text ?? "").trim();
  if (!trimmed) {
    return { error: "empty" };
  }
  const spec = /^[a-z][a-z0-9+.-]*:\/\//i.test(trimmed)
    ? trimmed
    : `https://${trimmed}`;
  let uri;
  try {
    uri = Services.io.newURI(spec);
  } catch {
    return { error: "not-a-site" };
  }
  if (uri.scheme !== "http" && uri.scheme !== "https") {
    return { error: "not-a-site" };
  }
  return uri;
}

/** The schemes a site's own origins are made of (`siteOrigins`). */
export const SITE_SCHEMES = Object.freeze(["http", "https"]);

/**
 * The site a page address has a rule under, or null for an address no rule
 * can cover: anything but an http or https page.
 *
 * @param {nsIURI} uri
 * @returns {string|null}
 */
export function siteForURI(uri) {
  return uri ? siteOf(uri.spec) : null;
}

/**
 * The scopes a choice made on a page address can be saved at, or null for
 * an address no rule can cover.
 *
 * @param {nsIURI} uri
 * @returns {{site: string, host: string, choice: boolean}|null} As
 *   `scopeOf` gives them.
 */
export function scopeForURI(uri) {
  return uri ? scopeOf(uri.spec) : null;
}

/**
 * The scopes a rule kept as a filter line can be saved at for a page: those
 * of its host alone, since a filter names a host and has no way to name a
 * port. Null for an address no rule can cover.
 *
 * @param {nsIURI} uri
 * @returns {{site: string, host: string, choice: boolean}|null}
 */
export function hostScopeForURI(uri) {
  return uri && siteOf(uri.spec) ? scopeOfName(uri.host) : null;
}

/**
 * The root address of a rule's name under each scheme, leaving out any that
 * does not parse. A name whose port is one scheme's own has no address under
 * that scheme, where the same page is named without the port.
 *
 * @param {string} name A site or a narrower name, as `scopeOfName` names it.
 * @param {string[]} schemes
 * @returns {nsIURI[]}
 */
export function siteOrigins(name, schemes) {
  const { host, port } = partsOf(name);
  // `siteOf` gives an IPv6 literal without its brackets.
  const authority = port
    ? nameAt(host, port)
    : (host.includes(":") && `[${host}]`) || host;
  const uris = [];
  for (const scheme of schemes) {
    try {
      const uri = Services.io.newURI(`${scheme}://${authority}/`);
      if (!port || uri.port !== -1) {
        uris.push(uri);
      }
    } catch {
      // A name that is no host has no address, and so nothing to enter.
    }
  }
  return uris;
}

/**
 * The address a permission is saved for: a page's host, with its port where
 * the port is other than its scheme's own. Gecko keeps a permission per
 * origin (`PermissionManager::GetPermissionObject`), so two ports of one host
 * hold separate permissions. The http and https origins of one host and port
 * are one address, as Firefox's exception lists add both for a host typed
 * without a scheme (`addPermission` in preferences' `permissions.js`).
 *
 * @param {nsIURI} uri
 * @returns {string|null} Such as `example.com` or `127.0.0.1:8080`, an IPv6
 *   literal in its brackets, or null for an address with no site.
 */
export function addressForURI(uri) {
  return siteForURI(uri) ? uri.hostPort : null;
}

/**
 * @param {string} text An address as the user typed it, with or without a
 *   scheme or a port.
 * @returns {{site: string, address: string}|{error: string}} The address
 *   and its site, or why there is none, as `siteOfEntry` says it.
 */
export function addressOfEntry(text) {
  const uri = uriOfEntry(text);
  if (uri.error) {
    return uri;
  }
  const site = siteOfHost(uri.host)?.site;
  return site ? { site, address: uri.hostPort } : { error: "not-a-site" };
}

/**
 * @param {string} address As `addressForURI` gives one.
 * @returns {nsIURI[]} Its https and http origins, https first. A port that
 *   is one scheme's own names only the other scheme's origin, since under
 *   its own scheme the address is the host without the port.
 */
export function addressOrigins(address) {
  const uris = [];
  for (const scheme of ["https", "http"]) {
    try {
      const uri = Services.io.newURI(`${scheme}://${address}/`);
      if (uri.hostPort === address) {
        uris.push(uri);
      }
    } catch {
      // Text that is no address has no origin.
    }
  }
  return uris;
}

/**
 * @param {string} a An address.
 * @param {string} b An address.
 * @returns {number} Their order in a list: by host, then by port as a
 *   number, the host without a port first.
 */
export function compareAddresses(a, b) {
  const parts = address => {
    const [, host, port] = /^(.*?)(?::(\d+))?$/.exec(address);
    return [host, port ? Number(port) : -1];
  };
  const [hostA, portA] = parts(a);
  const [hostB, portB] = parts(b);
  return (hostA > hostB) - (hostA < hostB) || portA - portB;
}
