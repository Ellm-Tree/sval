/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The tools that read the requests an agent's tab made (agent developer
 * tools spec §4), from what `SvalAgentNetwork` keeps. Each is a row of
 * `SvalAgentToolTable`.
 *
 * Both need the Developer tools answer for the site of the tab's top-level
 * page, which covers every request the page made, a third party's included
 * (spec §4, "Permission"). What a frame sent is left out while the agent
 * may not read the frame's site, as a screenshot leaves the frame blank,
 * and so is a navigation's hop through such a site. The values of the
 * page's secret fields are blanked wherever they show.
 */

import { ToolError } from "moz-src:///browser/components/sval/SvalAgentErrors.sys.mjs";
import { hostOfDocument } from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";
import { MAX_REQUESTS } from "moz-src:///browser/components/sval/SvalAgentNetwork.sys.mjs";
import { PAGE } from "moz-src:///browser/components/sval/SvalAgentToolCall.sys.mjs";
import {
  input,
  MAX_ID,
  PAGE_WROTE,
  READ_ONLY,
  TAB,
} from "moz-src:///browser/components/sval/SvalAgentToolSchema.sys.mjs";

/** How many requests one call lists unless it asks for fewer. */
const LIST_LIMIT_DEFAULT = 100;

/**
 * The most characters of requests, as JSON, one list answers: well inside
 * a reply frame (`MAX_FRAME_BYTES`) even when every character takes three
 * bytes.
 */
const LIST_MAX_CHARS = 256 * 1024;

/** The most characters of an address a list item shows. */
const LIST_URL_CHARS = 2048;

/**
 * The most characters of each body, and of the address, one
 * `get_network_request` answers. Two bodies of that many characters fit a
 * reply frame at three bytes a character.
 */
const BODY_CHUNK = 100_000;

/** The most characters of one header's value shown. */
const HEADER_CHARS = 8192;

/**
 * @param {string} text
 * @param {number} max
 * @returns {string}
 */
function cut(text, max) {
  return text.length <= max ? text : `${text.slice(0, max)}…`;
}

/**
 * Leaves out what a request does not have yet, such as the status of one
 * still in flight.
 *
 * @param {object} fields
 * @returns {object}
 */
function present(fields) {
  return Object.fromEntries(
    Object.entries(fields).filter(([, value]) => value !== null)
  );
}

/**
 * @param {object} record A `SvalAgentNetwork` request.
 * @param {number} urlChars
 * @param {(text: string) => string} mask Blanks the tab's secret values.
 * @returns {object} The request as a list names it.
 */
function summaryOf(record, urlChars, mask) {
  return present({
    id: record.id,
    method: record.method,
    url: cut(mask(record.url), urlChars),
    type: record.type,
    status: record.status,
    mime_type: record.mimeType,
    size: record.size,
    started: record.started,
    duration_ms:
      record.total ??
      (record.ended ? Math.max(record.endedAt - record.started, 0) : null),
    from_cache: record.fromCache,
    error: record.error,
  });
}

/**
 * @param {Array<{name: string, value: string}>} headers
 * @param {(text: string) => string} mask
 * @returns {Array<{name: string, value: string}>}
 */
function headersOf(headers, mask) {
  return headers.map(({ name, value }) => ({
    name,
    value: cut(mask(value), HEADER_CHARS),
  }));
}

/**
 * @param {object|null} body A body as `SvalAgentNetwork` keeps it.
 * @param {number} offset Where in its text to start.
 * @param {(text: string) => string} mask
 * @returns {object|null} The body as the agent reads it: text in chunks, or
 *   the type and size of one kept only as that.
 */
function bodyOf(body, offset, mask) {
  if (!body) {
    return null;
  }
  if (typeof body.text !== "string") {
    return present({
      mime_type: body.mimeType,
      size: body.size,
      dropped: body.dropped || null,
    });
  }
  // Blanked whole before it is cut, so no chunk holds part of a secret.
  const text = mask(body.text);
  const from = Math.min(offset, text.length);
  const end = Math.min(from + BODY_CHUNK, text.length);
  return present({
    text: text.slice(from, end),
    offset: from || null,
    next_offset: end < text.length ? end : null,
    truncated: body.truncated || null,
  });
}

/**
 * Asks for the site's Developer tools answer, and refuses once the tab has
 * moved on while the user decided.
 *
 * @param {object} call The `ToolCall`.
 * @param {string} tool The tool's name, for the agent to call again.
 * @returns {Promise<{windowGlobal: object, site: string|null}>}
 */
async function allowedPage(call, tool) {
  const { browser } = call;
  const windowGlobal = browser.browsingContext?.currentWindowGlobal;
  const site = hostOfDocument(windowGlobal);
  if (site === null) {
    // A blank page, or Sval's own about:agentblocked: nothing of a site's
    // to ask about, and no request of a site's kept.
    return { windowGlobal, site };
  }
  await call.sites.allowDevtools(call.agent, site, call.task);
  call.refuseIfDialogOpen();
  if (browser.browsingContext?.currentWindowGlobal !== windowGlobal) {
    throw new ToolError(
      "page_changed",
      `The tab moved to another page while the user decided. Call ${tool} again.`
    );
  }
  call.checkPage();
  if (!call.sites.devtoolsAllowed(call.agent, site)) {
    throw new ToolError(
      "devtools_denied",
      `The user has not allowed this agent to use developer tools on ${site}.`
    );
  }
  return { windowGlobal, site };
}

export const listNetworkRequests = {
  name: "list_network_requests",
  title: "List network requests",
  description:
    "List the requests the tab's page made, its own load included, with id, status, type and timing. A request still loading has no status and is listed again once it ends. Pass back cursor to get only what changed since. Sval asks the user the first time you use developer tools on a site.",
  inputSchema: input(
    {
      tab: TAB,
      cursor: {
        type: "string",
        maxLength: MAX_ID,
        description: "The cursor from your last list_network_requests call.",
      },
      max_requests: {
        type: "integer",
        minimum: 1,
        maximum: MAX_REQUESTS,
        description: "The most requests to return.",
      },
    },
    ["tab"]
  ),
  annotations: READ_ONLY,
  page: PAGE,
  activity: "Reading network requests",
  did: "Finished reading network requests",
  async run(call, { tab, cursor, max_requests: limit = LIST_LIMIT_DEFAULT }) {
    const { windowGlobal, site } = await allowedPage(
      call,
      "list_network_requests"
    );
    const page = windowGlobal.innerWindowId;
    if (site === null) {
      return call.reply({
        tab,
        ...call.shown(),
        requests: [],
        cursor: `${page}:0`,
        more: false,
      });
    }
    // A cursor names its page, so one from an earlier page reads this page
    // from its first request.
    const [cursorPage, cursorSeq] = String(cursor ?? "").split(":");
    const after =
      Number(cursorPage) === page && Number.isSafeInteger(Number(cursorSeq))
        ? Math.max(Number(cursorSeq), 0)
        : 0;
    const { browserId } = call.browser.browsingContext;
    const read = call.gate.network.read(browserId, page, {
      after,
      limit,
      mayRead: ownSite => call.mayRead(ownSite),
    });
    const mask = call.gate.network.maskerFor(browserId);
    // Taken in the order they changed, so the cursor covers every one
    // answered, and answered in the order they started.
    const taken = [];
    let size = 0;
    let last = read.last;
    for (const record of read.requests) {
      const item = summaryOf(record, LIST_URL_CHARS, mask);
      size += JSON.stringify(item).length;
      if (taken.length && size > LIST_MAX_CHARS) {
        break;
      }
      taken.push({ item, order: record.order });
      last = record.update;
    }
    const requests = taken
      .sort((a, b) => a.order - b.order)
      .map(({ item }) => item);
    return call.reply({
      tab,
      ...call.shown(),
      requests,
      cursor: `${page}:${last}`,
      more: read.more || requests.length < read.requests.length,
      ...(read.dropped ? { dropped: read.dropped } : {}),
    });
  },
};

export const getNetworkRequest = {
  name: "get_network_request",
  title: "Read a network request",
  description: `Read one request by its id from list_network_requests: its headers, timings, and its request and response bodies, text in chunks of ${BODY_CHUNK} characters. Pass a body's next_offset as response_offset or request_offset for the next chunk. Sval asks the user the first time you use developer tools on a site. ${PAGE_WROTE}`,
  inputSchema: input(
    {
      tab: TAB,
      request: {
        type: "string",
        maxLength: MAX_ID,
        description: "A request id from list_network_requests.",
      },
      response_offset: {
        type: "integer",
        minimum: 0,
        description:
          "Where to start reading the response body: its next_offset from before.",
      },
      request_offset: {
        type: "integer",
        minimum: 0,
        description:
          "Where to start reading the request body: its next_offset from before.",
      },
    },
    ["tab", "request"]
  ),
  annotations: READ_ONLY,
  page: PAGE,
  activity: "Reading a network request",
  did: "Finished reading a network request",
  async run(call, { tab, request, response_offset = 0, request_offset = 0 }) {
    const { windowGlobal, site } = await allowedPage(
      call,
      "get_network_request"
    );
    const { browserId } = call.browser.browsingContext;
    const record =
      site === null
        ? null
        : call.gate.network.find(
            browserId,
            windowGlobal.innerWindowId,
            request,
            ownSite => call.mayRead(ownSite)
          );
    if (!record) {
      throw new ToolError(
        "request_gone",
        "The tab no longer keeps that request: its page changed, or the page made so many requests that it was dropped. Call list_network_requests again."
      );
    }
    const mask = call.gate.network.maskerFor(browserId);
    return call.reply({
      tab,
      ...call.shown(),
      request: {
        ...summaryOf(record, BODY_CHUNK, mask),
        request_headers: headersOf(record.requestHeaders, mask),
        response_headers: headersOf(record.responseHeaders, mask),
        timings: record.timings,
        request_body: bodyOf(record.requestBody, request_offset, mask),
        response_body: bodyOf(record.responseBody, response_offset, mask),
      },
    });
  },
};
