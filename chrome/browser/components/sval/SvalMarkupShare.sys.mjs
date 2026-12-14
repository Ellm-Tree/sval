/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Markup Notes in a link (markup spec §7): the page's notes packed into the
 * `sval=` part of the address's fragment directive, and back.
 *
 * The packed form is a compact JSON array, deflated and base64url-encoded:
 *
 *     [1, authors, notes]
 *     author: [id, kind, nickname, seed, app]  kind 0 a person, 1 an agent
 *     note:   [id, author, created, modified, anchor, text, status, offset,
 *              replies]
 *     anchor: null for the page, [0, exact, prefix, suffix, start] for text,
 *             [1, css, label] for an element
 *     reply:  [id, author, created, modified, text, status, to]
 *
 * Ids are UUIDs, times are seconds since the epoch, a status is 0, 1 for
 * open or 2 for done, an offset is [x, y] or null, and a reply's `to` is
 * the reply it answers or null for the note.
 *
 * A link comes from anyone, so `unpack` takes nothing on trust: inflating
 * stops at a fixed size, every count and length is checked, and a payload
 * that fails any check is refused whole (§7.3). Text is plain text, with
 * the characters that could make it misread removed. The records `recordsOf`
 * builds are new objects, so nothing of the payload but checked values
 * reaches them.
 */

/* globals CompressionStream, DecompressionStream */

import {
  DONE,
  MAX_TEXT,
  OPEN,
  SVAL_CONTEXT,
  W3C_CONTEXT,
  plainText,
} from "moz-src:///browser/components/sval/SvalMarkupRecord.sys.mjs";

/** The name of the fragment directive's part that holds the notes. */
export const SHARE_DIRECTIVE = "sval";

/** The longest link Share copies; a longer one goes in a file (§7.1). */
export const MAX_LINK = 4000;

/** The packed form's version, its first element. */
const VERSION = 1;

/** The most bytes a payload inflates to before it is refused. */
const MAX_INFLATED = 512 * 1024;

/**
 * The most characters of base64url `unpack` reads: four times what Share
 * puts in a link, for links made by hand or by another app.
 */
const MAX_PACKED = 4 * MAX_LINK;

const MAX_AUTHORS = 100;
/** The most notes of one page a link or a file carries. */
export const MAX_NOTES = 500;
/** The most replies, over all of a page's notes, a link or a file carries. */
export const MAX_REPLIES = 2000;
/**
 * The most characters of a text anchor's quote: as many as a note's text,
 * which is what an agent may quote (`SvalAgentToolsMarkup`).
 */
const MAX_QUOTE = MAX_TEXT;
const MAX_CONTEXT = 64;
const MAX_SELECTOR = 2000;
const MAX_LABEL = 80;
const MAX_NICKNAME = 80;
const MAX_OFFSET = 100_000;

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const APP = /^[a-z0-9-]{1,40}$/;

/** A payload that fails a check. */
class Refused extends Error {
  name = "SvalShareRefused";
}

function refuse() {
  throw new Refused("sval: the shared notes are malformed");
}

// --------------------------------------------------------------- packing

/**
 * @param {string} urn As a record's id, `urn:uuid:…`.
 * @returns {?string} The bare UUID, or null.
 */
function bareId(urn) {
  const id = String(urn ?? "").replace(/^urn:uuid:/, "");
  return UUID.test(id) ? id : null;
}

const seconds = iso => {
  const ms = Date.parse(iso ?? "");
  return Number.isFinite(ms) ? Math.round(ms / 1000) : 0;
};

const statusOf = record => {
  const status = record?.["sval:status"];
  if (status === OPEN) {
    return 1;
  }
  return status === DONE ? 2 : 0;
};

/**
 * Packs a page's notes, as `SvalMarkupStore.markup` reads them, into the
 * `sval=` value of a link.
 *
 * @param {object[]} markup
 * @returns {Promise<string>}
 */
export async function pack(markup) {
  // Checked as `unpack` checks it, so Share never writes what it refuses.
  const json = JSON.stringify(checked(compact(markup)));
  const deflated = await transform(
    new TextEncoder().encode(json),
    new CompressionStream("deflate-raw")
  );
  return ChromeUtils.base64URLEncode(deflated, { pad: false });
}

/**
 * Whether a page's notes are more than `checked` takes, so that `pack`
 * throws for them and `readFile` refuses a file of them.
 *
 * @param {object[]} markup As `pack` takes it.
 * @returns {boolean}
 */
export function tooMany(markup) {
  const [, , notes] = compact(markup);
  const replies = notes.reduce((sum, note) => sum + note.at(-1).length, 0);
  return notes.length > MAX_NOTES || replies > MAX_REPLIES;
}

/**
 * @param {object[]} markup As `pack` takes it.
 * @returns {Array} The packed form, before deflating.
 */
function compact(markup) {
  const authors = [];
  const authorIndex = new Map();
  const authorOf = record => {
    const creator = record?.creator ?? {};
    const id = bareId(creator.id) ?? "00000000-0000-0000-0000-000000000000";
    if (!authorIndex.has(id)) {
      const agent = [creator.type].flat().includes("Agent");
      authorIndex.set(id, authors.length);
      authors.push([
        id,
        agent ? 1 : 0,
        String(creator.nickname ?? "").slice(0, MAX_NICKNAME),
        Number.isInteger(creator["sval:seed"]) ? creator["sval:seed"] : null,
        agent && APP.test(creator["sval:app"] ?? "")
          ? creator["sval:app"]
          : null,
      ]);
    }
    return authorIndex.get(id);
  };
  const notes = [];
  for (const note of markup) {
    const anchor = anchorOf(note.record);
    const text = note.record?.body?.value ?? "";
    // A note on the page with no text shows nothing to whoever opens it.
    if (anchor === null && !text) {
      continue;
    }
    notes.push([
      bareId(note.record?.id) ?? note.id,
      authorOf(note.record),
      seconds(note.record?.created),
      seconds(note.record?.modified),
      anchor,
      text,
      statusOf(note.record),
      note.offset
        ? [Math.round(note.offset.x), Math.round(note.offset.y)]
        : null,
      threadOf(note.replies).map(({ reply, to }) => [
        reply.id,
        authorOf(reply.record),
        seconds(reply.record?.created),
        seconds(reply.record?.modified),
        reply.record?.body?.value ?? "",
        statusOf(reply.record),
        to,
      ]),
    ]);
  }
  return [VERSION, authors, notes];
}

/**
 * A note's replies in the order the packed form takes them: each after the
 * reply it answers. A reply with no text and no status is left out: it
 * moved the note, which the note's anchor shows, and a reply that answered
 * it answers what it answered.
 *
 * @param {object[]} replies `{ id, record }` each.
 * @returns {Array<{reply: object, to: ?string}>} `to` is the id of the
 *   reply each answers, or null for the note.
 */
function threadOf(replies) {
  const byId = new Map(replies.map(reply => [reply.id, reply]));
  const says = reply => !!(reply.record?.body?.value || statusOf(reply.record));
  const answers = reply => {
    const passed = new Set([reply.id]);
    let to = bareId(reply.record?.target);
    while (byId.has(to) && !passed.has(to)) {
      if (says(byId.get(to))) {
        return to;
      }
      passed.add(to);
      to = bareId(byId.get(to).record?.target);
    }
    return null;
  };
  const thread = [];
  const placed = new Set();
  let left = replies.filter(says).map(reply => ({ reply, to: answers(reply) }));
  while (left.length) {
    const held = [];
    for (const item of left) {
      if (item.to === null || placed.has(item.to)) {
        thread.push(item);
        placed.add(item.reply.id);
      } else {
        held.push(item);
      }
    }
    // Replies that answer only each other answer the note.
    left =
      held.length === left.length
        ? held.map(({ reply }) => ({ reply, to: null }))
        : held;
  }
  return thread;
}

/**
 * @param {object} record
 * @returns {?Array} The packed anchor of a note's record.
 */
function anchorOf(record) {
  const selectors = record?.target?.selector;
  if (!selectors) {
    return null;
  }
  const quote = selectors.find(s => s.type === "TextQuoteSelector");
  if (quote) {
    const position = selectors.find(s => s.type === "TextPositionSelector");
    return [
      0,
      // A highlight made by hand has no length limit, so one past the
      // limit is shared by its start, where it still finds its place.
      typeof quote.exact === "string"
        ? quote.exact.slice(0, MAX_QUOTE)
        : quote.exact,
      quote.prefix ?? "",
      quote.suffix ?? "",
      Number.isInteger(position?.start) ? position.start : null,
    ];
  }
  const css = selectors.find(s => s.type === "CssSelector");
  return [1, css?.value ?? "", record.target["sval:label"] ?? ""];
}

/**
 * The most bytes given to the decompressor at once. Deflate grows a byte
 * to about a thousand at most, and the stream inflates each write whole,
 * so each write holds what inflating takes in memory before the limit is
 * checked.
 */
const SLICE = 1024;

/**
 * @param {Uint8Array} bytes
 * @param {TransformStream} stream
 * @param {number} [limit] The most bytes to take out, past which the
 *   stream is cancelled and the payload refused.
 * @returns {Promise<Uint8Array>}
 */
async function transform(bytes, stream, limit = Infinity) {
  const writer = stream.writable.getWriter();
  // Each slice is written once the stream wants more, which it does only
  // as its output is read, so reading stops the writing at the limit.
  (async () => {
    for (let at = 0; at < bytes.byteLength; at += SLICE) {
      await writer.ready;
      await writer.write(bytes.subarray(at, at + SLICE));
    }
    await writer.close();
  })().catch(() => {});
  const reader = stream.readable.getReader();
  const chunks = [];
  let size = 0;
  for (;;) {
    let step;
    try {
      step = await reader.read();
    } catch {
      refuse();
    }
    if (step.done) {
      break;
    }
    size += step.value.byteLength;
    if (size > limit) {
      reader.cancel().catch(() => {});
      refuse();
    }
    chunks.push(step.value);
  }
  const out = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) {
    out.set(chunk, at);
    at += chunk.byteLength;
  }
  return out;
}

// ------------------------------------------------------------- unpacking

/**
 * Inflates and checks the `sval=` value of a link.
 *
 * @param {string} data
 * @returns {Promise<Array>} The packed form, checked; it throws when any
 *   check fails.
 */
export async function unpack(data) {
  if (typeof data !== "string" || !data || data.length > MAX_PACKED) {
    refuse();
  }
  let bytes;
  try {
    bytes = ChromeUtils.base64URLDecode(data, { padding: "ignore" });
  } catch {
    refuse();
  }
  const inflated = await transform(
    new Uint8Array(bytes),
    new DecompressionStream("deflate-raw"),
    MAX_INFLATED
  );
  let parsed;
  try {
    parsed = JSON.parse(
      new TextDecoder("utf-8", { fatal: true }).decode(inflated)
    );
  } catch {
    refuse();
  }
  return checked(parsed);
}

const isArray = (value, max) => Array.isArray(value) && value.length <= max;
const isString = (value, max) =>
  typeof value === "string" && value.length <= max;
const isTime = value =>
  Number.isInteger(value) && value >= 0 && value < 2 ** 33;
const isStatus = value => value === 0 || value === 1 || value === 2;

/**
 * Checks a packed form, as `unpack` gives it or as a content process sent
 * it, and gives it back. It throws on the first thing that fails.
 *
 * @param {*} value
 * @returns {Array}
 */
export function checked(value) {
  if (!isArray(value, 3) || value.length !== 3 || value[0] !== VERSION) {
    refuse();
  }
  const [, authors, notes] = value;
  if (!isArray(authors, MAX_AUTHORS) || !isArray(notes, MAX_NOTES)) {
    refuse();
  }
  for (const author of authors) {
    if (
      !isArray(author, 5) ||
      author.length !== 5 ||
      !UUID.test(author[0]) ||
      (author[1] !== 0 && author[1] !== 1) ||
      !isString(author[2], MAX_NICKNAME) ||
      !(
        author[3] === null ||
        (Number.isInteger(author[3]) && author[3] >= 0 && author[3] < 2 ** 32)
      ) ||
      !(author[4] === null || (author[1] === 1 && APP.test(author[4])))
    ) {
      refuse();
    }
  }
  const ids = new Set();
  const fresh = id => {
    if (typeof id !== "string" || !UUID.test(id) || ids.has(id)) {
      refuse();
    }
    ids.add(id);
  };
  const isAuthor = index =>
    Number.isInteger(index) && index >= 0 && index < authors.length;
  let replies = 0;
  for (const note of notes) {
    if (!isArray(note, 9) || note.length !== 9) {
      refuse();
    }
    const [
      id,
      author,
      created,
      modified,
      anchor,
      text,
      status,
      offset,
      thread,
    ] = note;
    fresh(id);
    if (
      !isAuthor(author) ||
      !isTime(created) ||
      !isTime(modified) ||
      !isString(text, MAX_TEXT) ||
      !isStatus(status) ||
      !isAnchor(anchor) ||
      !isOffset(offset) ||
      !isArray(thread, MAX_REPLIES)
    ) {
      refuse();
    }
    // A page note says something: a highlight needs a place on the page.
    if (anchor === null && !text) {
      refuse();
    }
    replies += thread.length;
    if (replies > MAX_REPLIES) {
      refuse();
    }
    const inThread = new Set();
    for (const reply of thread) {
      if (!isArray(reply, 7) || reply.length !== 7) {
        refuse();
      }
      const [rid, rauthor, rcreated, rmodified, rtext, rstatus, to] = reply;
      fresh(rid);
      if (
        !isAuthor(rauthor) ||
        !isTime(rcreated) ||
        !isTime(rmodified) ||
        !isString(rtext, MAX_TEXT) ||
        !isStatus(rstatus) ||
        !(to === null || inThread.has(to)) ||
        (!rtext && !rstatus)
      ) {
        refuse();
      }
      inThread.add(rid);
    }
  }
  return value;
}

function isAnchor(anchor) {
  if (anchor === null) {
    return true;
  }
  if (!Array.isArray(anchor)) {
    return false;
  }
  if (anchor[0] === 0) {
    return (
      anchor.length === 5 &&
      isString(anchor[1], MAX_QUOTE) &&
      !!anchor[1].trim() &&
      isString(anchor[2], MAX_CONTEXT) &&
      isString(anchor[3], MAX_CONTEXT) &&
      (anchor[4] === null || (Number.isInteger(anchor[4]) && anchor[4] >= 0))
    );
  }
  return (
    anchor[0] === 1 &&
    anchor.length === 3 &&
    isString(anchor[1], MAX_SELECTOR) &&
    !!anchor[1] &&
    isString(anchor[2], MAX_LABEL)
  );
}

function isOffset(offset) {
  return (
    offset === null ||
    (Array.isArray(offset) &&
      offset.length === 2 &&
      offset.every(n => Number.isFinite(n) && Math.abs(n) <= MAX_OFFSET))
  );
}

// --------------------------------------------------------------- records

const iso = s => new Date(s * 1000).toISOString();

const STATUS = [null, OPEN, DONE];

/**
 * A packed form's notes as `SvalMarkupStore.markup` reads notes, each
 * record marked as shared (`sval:shared`), for the page `page`. `own` is
 * left for the caller, which knows the user's author id.
 *
 * @param {Array} packed As `checked` passed it.
 * @param {string} page The page's address.
 * @returns {object[]} `{ id, record, offset, replies }`, each reply
 *   `{ id, record }`.
 */
export function recordsOf(packed, page) {
  const [, authors, notes] = checked(packed);
  const creators = authors.map(([id, kind, nickname, seed, app]) => ({
    id: `urn:uuid:${id}`,
    type: kind === 1 ? ["Software", "Agent"] : "Person",
    ...(nickname ? { nickname: plainText(nickname) } : {}),
    ...(seed !== null ? { "sval:seed": seed } : {}),
    ...(app ? { "sval:app": app } : {}),
  }));
  const base = (id, author, created, modified) => ({
    "@context": [W3C_CONTEXT, SVAL_CONTEXT],
    id: `urn:uuid:${id}`,
    type: "Annotation",
    created: iso(created),
    modified: iso(Math.max(created, modified)),
    creator: { ...creators[author] },
    "sval:shared": true,
  });
  const body = text =>
    text
      ? {
          body: {
            type: "TextualBody",
            format: "text/plain",
            value: plainText(text),
          },
        }
      : {};
  const status = code => (code ? { "sval:status": STATUS[code] } : {});
  return notes.map(
    ([id, author, created, modified, anchor, text, code, offset, thread]) => {
      const record = {
        ...base(id, author, created, modified),
        motivation: text || !anchor ? "commenting" : "highlighting",
        ...body(text),
        target: { source: page, ...targetOf(anchor) },
        ...status(code),
      };
      return {
        id,
        record,
        offset: offset ? { x: offset[0], y: offset[1] } : null,
        replies: thread.map(
          ([rid, rauthor, rcreated, rmodified, rtext, rcode, to]) => ({
            id: rid,
            record: {
              ...base(rid, rauthor, rcreated, rmodified),
              motivation: "replying",
              ...body(rtext),
              target: `urn:uuid:${to ?? id}`,
              ...status(rcode),
            },
          })
        ),
      };
    }
  );
}

function targetOf(anchor) {
  if (!anchor) {
    return {};
  }
  if (anchor[0] === 0) {
    const [, quote, before, after, start] = anchor;
    const exact = plainText(quote);
    return {
      selector: [
        {
          type: "TextQuoteSelector",
          exact,
          prefix: plainText(before),
          suffix: plainText(after),
        },
        ...(start !== null
          ? [{ type: "TextPositionSelector", start, end: start + exact.length }]
          : []),
      ],
    };
  }
  const [, value, label] = anchor;
  return {
    selector: [{ type: "CssSelector", value: plainText(value) }],
    ...(label ? { "sval:label": plainText(label) } : {}),
  };
}

// ----------------------------------------------------------------- shares

/**
 * The link that shares a page's notes (markup spec §7.1): the page's
 * address, its own fragment kept, then the fragment directive with the
 * text directives and the packed notes.
 *
 * @param {string} page The page's address.
 * @param {string[]} directives Text directives, as `text=…`.
 * @param {string} packed As `pack` gives it.
 * @returns {string}
 */
export function shareLink(page, directives, packed) {
  const parts = [...directives, `${SHARE_DIRECTIVE}=${packed}`];
  return `${page}${page.includes("#") ? "" : "#"}:~:${parts.join("&")}`;
}

/**
 * A page's notes as a `.sval` file (markup spec §7.1): a W3C annotation
 * collection, every note and reply one annotation, a card's place on its
 * note as `sval:offset`.
 *
 * @param {object[]} markup As `SvalMarkupStore.markup` reads it.
 * @returns {string}
 */
export function shareFile(markup) {
  const items = [];
  for (const note of markup) {
    items.push({
      ...note.record,
      ...(note.offset ? { "sval:offset": note.offset } : {}),
    });
    items.push(...note.replies.map(reply => reply.record));
  }
  return JSON.stringify(
    {
      "@context": [W3C_CONTEXT, SVAL_CONTEXT],
      type: "AnnotationCollection",
      total: items.length,
      first: { type: "AnnotationPage", items },
    },
    null,
    2
  );
}

/** The most characters of a `.sval` file Sval reads. */
export const MAX_FILE = 8 * 1024 * 1024;

/**
 * A `.sval` file's notes (markup spec §7.1), checked as a link's are, and
 * the page they are on: the page of its first note. Notes on any other
 * page are left out.
 *
 * @param {string} text The file's contents.
 * @returns {{page: string, packed: Array}} It throws when the file is no
 *   such file or fails a check.
 */
export function readFile(text) {
  let items;
  try {
    if (typeof text !== "string" || text.length > MAX_FILE) {
      refuse();
    }
    const file = JSON.parse(text);
    items = file?.type === "AnnotationCollection" ? file.first?.items : null;
  } catch {
    refuse();
  }
  // More than a link may hold is refused before anything is built from it.
  if (!Array.isArray(items) || items.length > MAX_NOTES + MAX_REPLIES) {
    refuse();
  }
  const notes = items.filter(
    item => item?.motivation !== "replying" && typeof item?.target === "object"
  );
  const page = notes[0]?.target?.source;
  if (typeof page !== "string" || !URL.canParse(page)) {
    refuse();
  }
  const onPage = notes.filter(note => note.target.source === page);
  const repliesTo = new Map();
  for (const item of items) {
    if (item?.motivation === "replying" && typeof item.target === "string") {
      const to = bareId(item.target);
      if (!repliesTo.has(to)) {
        repliesTo.set(to, []);
      }
      repliesTo.get(to).push(item);
    }
  }
  const markup = onPage.map(record => {
    const id = bareId(record.id);
    // Each id is walked once, so replies that answer each other end.
    const replies = [];
    const seen = new Set([id]);
    const walk = at => {
      for (const reply of repliesTo.get(at) ?? []) {
        const rid = bareId(reply.id);
        if (replies.length >= MAX_REPLIES || seen.has(rid)) {
          continue;
        }
        seen.add(rid);
        replies.push({ id: rid, record: reply });
        walk(rid);
      }
    };
    walk(id);
    const offset = record["sval:offset"];
    return {
      id,
      record,
      offset:
        Number.isFinite(offset?.x) && Number.isFinite(offset?.y)
          ? { x: offset.x, y: offset.y }
          : null,
      replies,
    };
  });
  return { page, packed: checked(compact(markup)) };
}
