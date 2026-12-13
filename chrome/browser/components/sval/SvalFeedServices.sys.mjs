/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What each Satellite Feed service asks for and what it answers (feeds spec
 * §2). Each service turns a feed's source into one request, and that
 * request's response into the items the feed shows, newest first. Nothing
 * here touches the network or the tree, so every service is read the same
 * way by the desktop's fetcher and checked by tests on plain text.
 *
 * An item is `{ key, url, title, detail, updated }`: `key` is the service's
 * own identity for it, `detail` the row's second line, and `updated` the
 * service's update time in milliseconds, or null.
 */

/** The most items a feed shows (feeds spec §3). */
export const ITEM_LIMIT = 25;

/** How a response that is not a list of items is read. */
export const Outcome = Object.freeze({
  /** The service wants a sign-in, or refused the one it was given. */
  SIGNED_OUT: "signed-out",
  /** The service answered with an error of its own. */
  SERVICE_ERROR: "service-error",
});

/** The presets each service offers, by id, with the query each writes. */
export const PRESETS = Object.freeze({
  github: Object.freeze({
    "my-pull-requests": "is:pr is:open author:@me",
    "review-requests": "is:pr is:open review-requested:@me",
    "assigned-to-me": "is:open assignee:@me",
    mentions: "is:open mentions:@me",
  }),
  forgejo: Object.freeze({
    "my-pull-requests": "type=pulls&created=true",
    "review-requests": "type=pulls&review_requested=true",
    "assigned-to-me": "assigned=true",
    mentions: "mentioned=true",
  }),
  // GitLab's lists filter by the signed-in user through `scope` alone, and
  // no scope finds mentions.
  gitlab: Object.freeze({
    "my-pull-requests": "type=merge_requests&scope=created_by_me",
    "review-requests": "type=merge_requests&scope=reviews_for_me",
    "assigned-to-me": "type=issues&scope=assigned_to_me",
  }),
});

/** The Forgejo search parameters a query may set; others are dropped. */
const FORGEJO_FILTERS = new Set([
  "type",
  "q",
  "created",
  "assigned",
  "mentioned",
  "review_requested",
  "reviewed",
  "owner",
  "labels",
  "milestones",
]);

/** The GitLab list parameters a query may set; others are dropped. */
const GITLAB_FILTERS = new Set([
  "scope",
  "search",
  "labels",
  "milestone",
  "author_username",
  "assignee_username",
  "reviewer_username",
]);

/**
 * The one request that reads `source`.
 *
 * @param {{service: string, host: string, query: string}} source
 * @param {?string} secret The token this device holds for the feed, or null.
 * @returns {{url: string, headers: object}}
 */
export function requestFor(source, secret) {
  switch (source.service) {
    case "rss":
      if (!isWebAddress(source.query)) {
        throw new Error("a feed's address is a web page's");
      }
      // A Basic credential is the password itself, readable by anyone on the
      // path of a plain http request, so it goes over https alone.
      return {
        url: source.query,
        headers: rssHeaders(
          new URL(source.query).protocol === "https:" ? secret : null
        ),
      };
    case "github":
      return githubRequest(source, secret);
    case "forgejo":
      return forgejoRequest(source, secret);
    case "gitlab":
      return gitlabRequest(source, secret);
    default:
      throw new Error(`no such service: ${source.service}`);
  }
}

/**
 * The items a response holds, newest first and at most `ITEM_LIMIT`, or an
 * `Outcome` when it holds none to show.
 *
 * @param {string} service
 * @param {number} status The HTTP status.
 * @param {string} text The body as text.
 * @param {string} [address] The source's `query`: an RSS or Atom feed's own
 *   address, which a relative link in the feed is read against.
 * @returns {Array<object>|string}
 */
export function itemsFrom(service, status, text, address) {
  if (status === 401) {
    return Outcome.SIGNED_OUT;
  }
  if (status < 200 || status >= 300) {
    return Outcome.SERVICE_ERROR;
  }
  const read = {
    rss: rssItems,
    github: githubText,
    forgejo: forgejoText,
    gitlab: gitlabText,
  }[service];
  let items;
  try {
    items = read(text, address);
  } catch {
    return Outcome.SERVICE_ERROR;
  }
  return newestFirst(items.filter(item => isWebAddress(item.url)));
}

/**
 * The page an RSS or Atom feed names as its site, or null.
 *
 * @param {string} text The feed.
 * @param {string} [address] The feed's own address.
 * @returns {?string}
 */
export function rssSite(text, address) {
  let root;
  try {
    root = new DOMParser().parseFromString(text, "text/xml").documentElement;
  } catch {
    return null;
  }
  let url = "";
  if (root?.namespaceURI === ATOM && root.localName === "feed") {
    const links = [...root.children].filter(
      c => c.namespaceURI === ATOM && c.localName === "link"
    );
    url =
      links
        .find(l => (l.getAttribute("rel") ?? "alternate") === "alternate")
        ?.getAttribute("href") ?? "";
  } else if (root?.localName === "rss") {
    const channel = [...root.children].find(el => el.localName === "channel");
    url = channel ? textOf(child(channel, "link")) : "";
  } else if (root?.localName === "RDF") {
    const channel = [...root.children].find(
      el => el.namespaceURI === RSS1 && el.localName === "channel"
    );
    url = channel ? textOf(child(channel, "link", RSS1)) : "";
  }
  const site = linkFrom(url.trim(), address);
  return isWebAddress(site) ? site : null;
}

/**
 * Whether an item page's answer is its service turning away a browser that
 * is not signed in: GitHub and Forgejo answer a private item with 404, so
 * as not to say it exists, and GitLab sends the browser to its sign-in page.
 * A feed reads its items with a token, which the browser's own session
 * does not share (feeds spec §4).
 *
 * @param {{service: string, host: string}} source
 * @param {number} status The item page's HTTP status.
 * @param {?string} location Its `Location` header, if any.
 * @returns {boolean}
 */
export function signedOutAnswer(source, status, location) {
  switch (source.service) {
    case "github":
    case "forgejo":
      return status === 404;
    case "gitlab":
      if (status < 300 || status >= 400 || !location) {
        return false;
      }
      return (
        URL.parse(location, `https://${source.host}/`)?.pathname ===
        "/users/sign_in"
      );
    default:
      return false;
  }
}

/**
 * The page where the browser signs in to a feed's service and comes back to
 * `itemUrl`, as the service's own Sign in link does: GitHub's `return_to`
 * takes the whole address, Forgejo's `redirect_to` the path on its own
 * site. GitLab keeps where a signed-out browser was going and sends it
 * there once signed in, so the item's own page starts its sign-in.
 *
 * @param {{service: string, host: string}} source
 * @param {string} itemUrl The turned-away item's page.
 * @returns {?string}
 */
export function signInPageFor(source, itemUrl) {
  const item = URL.parse(itemUrl);
  if (!item) {
    return null;
  }
  switch (source.service) {
    case "github":
      return `https://${source.host}/login?return_to=${encodeURIComponent(item.href)}`;
    case "forgejo":
      return `https://${source.host}/user/login?redirect_to=${encodeURIComponent(
        item.pathname + item.search + item.hash
      )}`;
    case "gitlab":
      return item.href;
    default:
      return null;
  }
}

/**
 * The page to open to find what a feed shows: an RSS feed's site, or the
 * feed's own address when the feed names none; GitHub's search for the
 * feed's query; a Forgejo or GitLab server's list of the issues or pull
 * requests the feed reads.
 *
 * @param {{service: string, host: string, query: string}} source
 * @param {?string} site An RSS feed's site, from {@link rssSite}.
 * @returns {?string}
 */
export function siteFor(source, site) {
  switch (source.service) {
    case "rss":
      return site ?? (isWebAddress(source.query) ? source.query : null);
    case "github": {
      const base =
        source.host === "github.com"
          ? "https://github.com"
          : `https://${source.host}`;
      return `${base}/search?${new URLSearchParams({ q: source.query, type: "issues" })}`;
    }
    case "forgejo": {
      const pulls = new URLSearchParams(source.query).get("type") === "pulls";
      return `https://${source.host}/${pulls ? "pulls" : "issues"}`;
    }
    case "gitlab": {
      const merges = new URLSearchParams(source.query).get("type") !== "issues";
      return `https://${source.host}/dashboard/${merges ? "merge_requests" : "issues"}`;
    }
    default:
      return null;
  }
}

/**
 * The milliseconds to wait before the service is asked again, or null when
 * it asked for no pause: `Retry-After`, or GitHub's rate-limit reset once
 * none are left (feeds spec §3).
 *
 * @param {number} status
 * @param {Headers} headers
 * @param {number} now Milliseconds since the epoch.
 * @returns {?number}
 */
export function pauseFrom(status, headers, now) {
  const retry = headers.get("retry-after");
  if (retry) {
    const seconds = Number(retry);
    if (Number.isFinite(seconds)) {
      return Math.max(0, seconds * 1000);
    }
    const at = Date.parse(retry);
    if (Number.isFinite(at)) {
      return Math.max(0, at - now);
    }
  }
  if (
    (status === 403 || status === 429) &&
    headers.get("x-ratelimit-remaining") === "0"
  ) {
    const reset = Number(headers.get("x-ratelimit-reset"));
    if (Number.isFinite(reset)) {
      return Math.max(0, reset * 1000 - now);
    }
  }
  return null;
}

function rssHeaders(secret) {
  const headers = {
    Accept:
      "application/rss+xml, application/atom+xml, application/rdf+xml, application/xml;q=0.9, text/xml;q=0.9",
  };
  if (secret) {
    headers.Authorization = `Basic ${secret}`;
  }
  return headers;
}

/**
 * A server's name and port alone. A host is written into a request's
 * address, and one carrying a path, a query or a user would send the
 * request, and its token, somewhere the user never named.
 *
 * @param {string} host
 */
function checkHost(host) {
  if (!/^[A-Za-z0-9.-]+(:\d{1,5})?$/.test(host)) {
    throw new Error("a host is a server's name");
  }
}

function githubRequest(source, secret) {
  checkHost(source.host);
  // GitHub Enterprise Server serves the REST API under /api/v3 on its own
  // host; github.com serves it from api.github.com.
  const base =
    source.host === "github.com"
      ? "https://api.github.com"
      : `https://${source.host}/api/v3`;
  const params = new URLSearchParams({
    q: source.query,
    sort: "updated",
    order: "desc",
    per_page: String(ITEM_LIMIT),
  });
  const headers = {
    Accept: "application/vnd.github+json",
    "X-GitHub-Api-Version": "2022-11-28",
  };
  if (secret) {
    headers.Authorization = `Bearer ${secret}`;
  }
  return { url: `${base}/search/issues?${params}`, headers };
}

function forgejoRequest(source, secret) {
  checkHost(source.host);
  const params = new URLSearchParams();
  for (const [name, value] of new URLSearchParams(source.query)) {
    if (FORGEJO_FILTERS.has(name)) {
      params.append(name, value);
    }
  }
  params.set("state", "open");
  params.set("sort", "recentupdate");
  params.set("limit", String(ITEM_LIMIT));
  const headers = { Accept: "application/json" };
  if (secret) {
    headers.Authorization = `token ${secret}`;
  }
  return {
    url: `https://${source.host}/api/v1/repos/issues/search?${params}`,
    headers,
  };
}

function gitlabRequest(source, secret) {
  checkHost(source.host);
  const query = new URLSearchParams(source.query);
  // Issues and merge requests are two lists in GitLab's API.
  const list = query.get("type") === "issues" ? "issues" : "merge_requests";
  const params = new URLSearchParams();
  for (const [name, value] of query) {
    if (GITLAB_FILTERS.has(name)) {
      params.append(name, value);
    }
  }
  params.set("state", "opened");
  params.set("order_by", "updated_at");
  params.set("sort", "desc");
  params.set("per_page", String(ITEM_LIMIT));
  const headers = { Accept: "application/json" };
  if (secret) {
    headers.Authorization = `Bearer ${secret}`;
  }
  return {
    url: `https://${source.host}/api/v4/${list}?${params}`,
    headers,
  };
}

const RSS1 = "http://purl.org/rss/1.0/";
const ATOM = "http://www.w3.org/2005/Atom";
const DC = "http://purl.org/dc/elements/1.1/";

/**
 * Items from RSS 2.0, RSS 1.0 or Atom. Gecko has no feed parser, so the
 * document is read as XML and each field as text: a title that holds markup
 * shows the markup's text, and nothing in it is ever rendered.
 *
 * @param {string} text
 * @param {string} [address] The feed's own address.
 * @returns {Array<object>}
 */
function rssItems(text, address) {
  const doc = new DOMParser().parseFromString(text, "text/xml");
  const root = doc.documentElement;
  if (!root || root.localName === "parsererror") {
    throw new Error("not XML");
  }
  if (root.namespaceURI === ATOM && root.localName === "feed") {
    return [...root.children]
      .filter(el => el.namespaceURI === ATOM && el.localName === "entry")
      .map(el => atomEntry(el, address));
  }
  if (root.localName === "rss") {
    const channel = [...root.children].find(el => el.localName === "channel");
    return [...(channel?.children ?? [])]
      .filter(el => el.localName === "item" && !el.namespaceURI)
      .map(el => rss2Item(el, address));
  }
  if (root.localName === "RDF") {
    return [...root.children]
      .filter(el => el.namespaceURI === RSS1 && el.localName === "item")
      .map(el => rss1Item(el, address));
  }
  throw new Error("not a feed");
}

function child(el, name, ns = null) {
  return [...el.children].find(
    c => c.localName === name && (c.namespaceURI ?? null) === ns
  );
}

function textOf(el) {
  return (el?.textContent ?? "").replace(/\s+/g, " ").trim();
}

/**
 * A link as a feed writes it, as an address: one written relative is read
 * against the feed's own. An address written whole is kept as written, since
 * an item's key can be its link.
 *
 * @param {string} link
 * @param {string} [address] The feed's own address.
 * @returns {string}
 */
function linkFrom(link, address) {
  if (!link || isWebAddress(link)) {
    return link;
  }
  return URL.parse(link, address)?.href ?? link;
}

function rss2Item(el, address) {
  // An item with no link is found at its guid, which is its permalink unless
  // `isPermaLink` says otherwise (RSS 2.0, "guid").
  const guid = child(el, "guid");
  const permalink =
    guid?.getAttribute("isPermaLink") !== "false" && isWebAddress(textOf(guid))
      ? textOf(guid)
      : "";
  const url = linkFrom(textOf(child(el, "link")), address) || permalink;
  return {
    key: textOf(guid) || url,
    url,
    title: textOf(child(el, "title")) || url,
    detail: textOf(child(el, "creator", DC)) || textOf(child(el, "author")),
    updated: timeOf(
      textOf(child(el, "pubDate")) || textOf(child(el, "date", DC))
    ),
  };
}

function rss1Item(el, address) {
  const url = linkFrom(textOf(child(el, "link", RSS1)), address);
  return {
    key:
      el.getAttributeNS(
        "http://www.w3.org/1999/02/22-rdf-syntax-ns#",
        "about"
      ) || url,
    url,
    title: textOf(child(el, "title", RSS1)) || url,
    detail: textOf(child(el, "creator", DC)),
    updated: timeOf(textOf(child(el, "date", DC))),
  };
}

function atomEntry(el, address) {
  const links = [...el.children].filter(
    c => c.namespaceURI === ATOM && c.localName === "link"
  );
  const link =
    links.find(l => (l.getAttribute("rel") ?? "alternate") === "alternate") ??
    links[0];
  const url = linkFrom(link?.getAttribute("href")?.trim() ?? "", address);
  const author = child(el, "author", ATOM);
  return {
    key: textOf(child(el, "id", ATOM)) || url,
    url,
    title: textOf(child(el, "title", ATOM)) || url,
    detail: author ? textOf(child(author, "name", ATOM)) : "",
    updated: timeOf(
      textOf(child(el, "updated", ATOM)) || textOf(child(el, "published", ATOM))
    ),
  };
}

function githubText(text) {
  return githubItems(JSON.parse(text));
}

function forgejoText(text) {
  return forgejoItems(JSON.parse(text));
}

function gitlabText(text) {
  const json = JSON.parse(text);
  if (!Array.isArray(json)) {
    throw new Error("not a list of issues");
  }
  return json.map(item => {
    // `references.full` names the project and the number, with `#` for an
    // issue and `!` for a merge request.
    const where = String(item.references?.full ?? "");
    const author = item.author?.username;
    return {
      key: String(item.id ?? item.web_url),
      url: item.web_url,
      title: String(item.title ?? ""),
      detail: author ? `${where} by ${author}`.trim() : where,
      updated: timeOf(item.updated_at),
    };
  });
}

function githubItems(json) {
  if (!Array.isArray(json?.items)) {
    throw new Error("not a search result");
  }
  return json.items.map(item => ({
    key: String(item.node_id ?? item.html_url),
    url: item.html_url,
    title: String(item.title ?? ""),
    detail: detailOf(
      String(item.repository_url ?? "").split("/repos/")[1],
      item.number,
      item.user?.login
    ),
    updated: timeOf(item.updated_at),
  }));
}

function forgejoItems(json) {
  if (!Array.isArray(json)) {
    throw new Error("not a list of issues");
  }
  return json.map(item => ({
    key: String(item.id ?? item.html_url),
    url: item.html_url,
    title: String(item.title ?? ""),
    detail: detailOf(item.repository?.full_name, item.number, item.user?.login),
    updated: timeOf(item.updated_at),
  }));
}

/**
 * The second line of an issue's row: `owner/repo #number by author`.
 *
 * @param {?string} repo
 * @param {?number} number
 * @param {?string} author
 * @returns {string}
 */
function detailOf(repo, number, author) {
  const where = [repo, number != null ? `#${number}` : ""]
    .filter(Boolean)
    .join(" ");
  return author ? `${where} by ${author}`.trim() : where;
}

function timeOf(text) {
  const at = Date.parse(text ?? "");
  return Number.isFinite(at) ? at : null;
}

function isWebAddress(url) {
  try {
    const { protocol } = new URL(url);
    return protocol === "https:" || protocol === "http:";
  } catch {
    return false;
  }
}

/**
 * The first `ITEM_LIMIT` items, newest first by the service's update time,
 * each key once. Items with no time keep the service's own order, after
 * those with one.
 *
 * @param {Array<object>} items
 * @returns {Array<object>}
 */
function newestFirst(items) {
  const seen = new Set();
  const unique = items.filter(item => {
    if (!item.key || seen.has(item.key)) {
      return false;
    }
    seen.add(item.key);
    return true;
  });
  return unique
    .map((item, index) => ({ item, index }))
    .sort(
      (a, b) =>
        (b.item.updated ?? -Infinity) - (a.item.updated ?? -Infinity) ||
        a.index - b.index
    )
    .slice(0, ITEM_LIMIT)
    .map(({ item }) => item);
}
