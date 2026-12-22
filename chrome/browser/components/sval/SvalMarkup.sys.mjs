/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Markup, as the engine's `markup` document holds them: the only copy
 * (markup spec §1). Each note is one W3C Web Annotation. Its page is the
 * page node's address, and the record keeps the rest of its target.
 *
 * Every change is one engine batch. Reads go to the engine each time, so
 * nothing here keeps a copy of the document to fall out of step with it.
 *
 * **A note's text and its page's address are never logged** (Sval
 * `CONTRIBUTING.md` rule 10). Ids and counts are enough.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { SvalProcessInstance } from "moz-src:///browser/components/sval/SvalEngine.sys.mjs";
import { readCard } from "moz-src:///browser/components/sval/SvalCard.sys.mjs";
import { syncableAddress } from "moz-src:///browser/components/sval/SvalSyncableAddress.sys.mjs";
import { siteOf } from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import {
  DONE,
  OPEN,
  SVAL_CONTEXT,
  W3C_CONTEXT,
  plainText,
} from "moz-src:///browser/components/sval/SvalMarkupRecord.sys.mjs";

export {
  DONE,
  MAX_TEXT,
  OPEN,
  SVAL_CONTEXT,
  W3C_CONTEXT,
  plainText,
} from "moz-src:///browser/components/sval/SvalMarkupRecord.sys.mjs";

/** The engine document markup live in. */
export const MARKUP_DOCUMENT = "markup";

/**
 * Notified after every change to markup. The subject of a change this
 * device wrote wraps `{ pages }`, the addresses whose notes it changed. A
 * change with no subject, such as a pass's, may be to any page.
 */
export const MARKUP_CHANGED_TOPIC = "sval-markup-changed";

/**
 * This person's author id, made the first time they make a note. It
 * syncs, so every device of one person is one author (markup spec §1).
 */
export const AUTHOR_PREF = "browser.sval.markup.author";

/**
 * Whether pages show their markup outside the mode: the markup tab's
 * eye (markup spec §4). One choice for every page, and it syncs.
 */
export const SHOWN_PREF = "browser.sval.markup.shown";

const AUTHOR_ID =
  /^urn:uuid:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

/** Sync rules for the author id: any device writes one well-formed id. */
export const SYNC_RULES = Object.freeze({
  [AUTHOR_PREF]: Object.freeze({
    accepts: value => typeof value === "string" && AUTHOR_ID.test(value),
  }),
  [SHOWN_PREF]: Object.freeze({
    accepts: value => typeof value === "boolean",
  }),
});

/**
 * Whether `page` takes markup: a web page, http or https, whose address
 * may leave this device (markup spec, "Rules"). Markup sync, so a page
 * kept to this device takes none.
 *
 * @param {string} page
 * @returns {boolean}
 */
export function takesMarkup(page) {
  const url = URL.parse(page);
  return (
    (url?.protocol === "https:" || url?.protocol === "http:") &&
    syncableAddress(page)
  );
}

/**
 * This person as a note's `creator`: their author id, minted and saved the
 * first time, and their Sval Card's title and seed when they have a Card.
 *
 * @returns {object}
 */
export function currentAuthor() {
  let id = Services.prefs.getStringPref(AUTHOR_PREF, "");
  if (!AUTHOR_ID.test(id)) {
    id = `urn:uuid:${crypto.randomUUID()}`;
    Services.prefs.setStringPref(AUTHOR_PREF, id);
  }
  const card = readCard();
  return {
    id,
    type: "Person",
    ...(card ? { nickname: card.title, "sval:seed": card.seed } : {}),
  };
}

/**
 * Whether the user wrote `record`: its creator is this person's author id,
 * and it came from none of the links the user kept. Every link the user
 * shares carries their author id, so a link can claim it (markup spec
 * §7.2): a note from a link is someone else's, whatever it says.
 *
 * @param {object} record
 * @returns {boolean}
 */
export function isOwn(record) {
  const id = Services.prefs.getStringPref(AUTHOR_PREF, "");
  return !!id && record?.creator?.id === id && !record["sval:shared"];
}

/**
 * A to-do's state, from its own record and its replies, latest last: the
 * state the latest reply carrying one sets, else the to-do's own
 * (markup spec §3.3). Null for a note that is not a to-do.
 *
 * @param {object} record The note's record.
 * @param {object[]} replies Its replies' records, oldest first.
 * @returns {?string} {@link OPEN}, {@link DONE} or null.
 */
export function todoState(record, replies) {
  const own = record?.["sval:status"];
  if (own !== OPEN && own !== DONE) {
    return null;
  }
  let state = own;
  for (const reply of replies) {
    const set = reply?.["sval:status"];
    if (set === OPEN || set === DONE) {
      state = set;
    }
  }
  return state;
}

/**
 * A note as its thread leaves it: pinned where the latest reply carrying
 * `sval:anchor` moved it, as when a change replaced the text it was on
 * (markup spec §3.3), else where it was made. A move is a reply, as a
 * to-do's state is, so nobody edits another's record and the thread keeps
 * where the note was.
 *
 * @param {object} record The note's record.
 * @param {object[]} thread Its replies' rows, oldest first.
 * @returns {object}
 */
function movedBy(record, thread) {
  let anchor = null;
  for (const row of thread) {
    const moved = row.annotation?.["sval:anchor"];
    if (Array.isArray(moved?.selector) && moved.selector.length) {
      anchor = moved;
    }
  }
  if (!anchor) {
    return record;
  }
  const target = { ...record.target, selector: anchor.selector };
  delete target["sval:label"];
  // A reply can come from another device or a link, so its label is
  // cleaned as a note's own is when it is made.
  if (typeof anchor["sval:label"] === "string") {
    target["sval:label"] = plainText(anchor["sval:label"]).slice(0, 80);
  }
  return { ...record, target };
}

/**
 * @param {object[]} thread A note's reply rows, oldest first.
 * @returns {?string} The id of the latest reply that sets the to-do's
 *   state, or null when none does.
 */
function latestStatusOf(thread) {
  let latest = null;
  for (const row of thread) {
    const status = row.annotation?.["sval:status"];
    if (status === OPEN || status === DONE) {
      latest = row.id;
    }
  }
  return latest;
}

/** The process's one instance, over the profile's engine. */
const shared = new SvalProcessInstance(
  (engine, options) => new SvalMarkupStore({ engine, ...options })
);

/** Markup over one engine (markup spec §1). */
export class SvalMarkupStore {
  #engine;
  #requestPass;
  #now;

  #started = false;
  #stopped = false;

  /** Every read and write, in order. */
  #queue = new SvalSerialQueue("markup");

  #listeners = new Set();

  /**
   * The to-dos someone else checked off on this device that the user has
   * not opened since, which stay on the page until the user looks
   * (markup spec §3.3): note id to the id of the reply that checked it
   * off. A to-do waits only while that reply is still its latest state, so
   * an entry whose to-do changed again, or never got its reply, waits for
   * nothing. This device's and this run's.
   */
  #unreviewed = new Map();

  #ready;
  #resolveReady;
  #rejectReady;

  /**
   * @param {object} options
   * @param {object} options.engine The profile's engine.
   * @param {Function} [options.requestPass] Asks for a pass soon.
   * @param {() => number} [options.now] Milliseconds since the epoch.
   */
  constructor({
    engine,
    requestPass = () => engine.requestPass(),
    now = () => SvalClock.now(),
  }) {
    this.#engine = engine;
    this.#requestPass = requestPass;
    this.#now = now;
    this.#ready = new Promise((resolve, reject) => {
      this.#resolveReady = resolve;
      this.#rejectReady = reject;
    });
    // A store stopped before anything waited on it rejects with nobody to
    // hear it, which automation would fail as uncaught.
    this.#ready.catch(() => {});
  }

  /**
   * Registers the document, as the profile's engine starts. Idempotent.
   *
   * @returns {Promise<void>}
   */
  async start() {
    if (this.#started) {
      return this.#ready;
    }
    this.#started = true;
    try {
      await this.#engine.openDocument(MARKUP_DOCUMENT, report =>
        this.#queue.post(() => this.#afterPass(report))
      );
    } catch (err) {
      this.#rejectReady(err);
      throw err;
    }
    if (!this.#stopped) {
      this.#resolveReady();
    }
    return this.#ready;
  }

  stop() {
    this.#stopped = true;
    this.#listeners.clear();
    this.#rejectReady(new DOMException("sval: Markup stopped", "AbortError"));
  }

  /** @returns {Promise<void>} once the document is registered. */
  whenReady() {
    return this.#ready;
  }

  /** @returns {Promise<void>} once every read and write asked for is done. */
  whenIdle() {
    return this.#queue.idle();
  }

  /**
   * Calls `fn(pages)` after each change: the store's own writes, with the
   * addresses whose notes they changed, and each pass that changed the
   * document, with null, since a pass names no page. A listener reads the
   * page it shows again.
   *
   * @param {(pages: ?string[]) => void} fn
   * @returns {Function} removes `fn`.
   */
  addChangeListener(fn) {
    this.#listeners.add(fn);
    return () => this.#listeners.delete(fn);
  }

  // ----------------------------------------------------------------- reads

  /**
   * Every note on `page`, each with its replies.
   *
   * @param {string} page The page's address (markup spec §1).
   * @returns {Promise<object[]>} `{ id, record, offset, todo, own, replies }`
   *   in page order, `todo` the to-do's state or null, `own` whether the
   *   user wrote it, and each reply `{ id, record, own }`, oldest first.
   */
  async markup(page) {
    await this.#ready;
    return this.#queue.run(() => this.#read(page));
  }

  /**
   * The pages of `site` with notes, for its page in Settings.
   *
   * @param {string} site As `siteOf` names it.
   * @returns {Promise<Array<{page: string, notes: number}>>} by address,
   *   `notes` counting each page's own notes.
   */
  async pagesOn(site) {
    await this.#ready;
    return this.#queue.run(async () => this.#pagesOn(site));
  }

  /**
   * Removes every note on every page of `site`, in one write.
   *
   * @param {string} site As `siteOf` names it.
   * @returns {Promise<void>}
   */
  async removeOn(site) {
    await this.#ready;
    const pages = await this.#queue.run(async () => {
      const found = await this.#pagesOn(site);
      if (!found.length) {
        return [];
      }
      const ops = [];
      for (const { page } of found) {
        // A page node takes its notes and their replies with it.
        ops.push({ kind: "remove", id: await this.#engine.markupPageId(page) });
      }
      await this.#apply(ops);
      return found.map(row => row.page);
    });
    this.#changed(pages);
  }

  async #pagesOn(site) {
    const pages = await this.#engine.markupPages(MARKUP_DOCUMENT);
    return pages.filter(row => siteOf(row.page) === site);
  }

  async #read(page) {
    const rows = await this.#engine.markup(MARKUP_DOCUMENT, page);
    const withPage = record => ({
      ...record,
      target:
        record.motivation === "replying"
          ? record.target
          : { ...record.target, source: page },
    });
    const repliesTo = new Map();
    for (const row of rows) {
      if (row.replyTo) {
        const list = repliesTo.get(row.replyTo) ?? [];
        list.push(row);
        repliesTo.set(row.replyTo, list);
      }
    }
    // Every node under a note is in its one thread, so a reply to a
    // reply is listed beside the rest, in the order they were written.
    const threadOf = id => {
      const out = [];
      const walk = at => {
        for (const row of repliesTo.get(at) ?? []) {
          out.push(row);
          walk(row.id);
        }
      };
      walk(id);
      return out.sort((a, b) => a.contentAt - b.contentAt);
    };
    return rows
      .filter(row => !row.replyTo)
      .map(row => {
        const thread = threadOf(row.id);
        return {
          id: row.id,
          record: withPage(movedBy(row.annotation, thread)),
          offset: row.offset ?? null,
          todo: todoState(
            row.annotation,
            thread.map(r => r.annotation)
          ),
          own: isOwn(row.annotation),
          unreviewed: this.#unreviewed.get(row.id) === latestStatusOf(thread),
          replies: thread.map(r => ({
            id: r.id,
            record: r.annotation,
            own: isOwn(r.annotation),
          })),
        };
      });
  }

  // ---------------------------------------------------------------- writes

  /**
   * Adds a note to `page`: a highlight when it has no text, else a note,
   * and a to-do when `todo` is set.
   *
   * @param {string} page The page's address.
   * @param {object} note
   * @param {object[]} [note.selector] The W3C selectors of its anchor, or
   *   none for a note on the page as a whole.
   * @param {string} [note.label] What the sidebar calls a note pinned
   *   to an element.
   * @param {string} [note.text]
   * @param {boolean} [note.todo]
   * @param {?{x: number, y: number}} [note.offset]
   * @param {object} [note.author] The `creator` of a note an agent adds
   *   (markup spec §6.2); the user when absent.
   * @returns {Promise<string>} the new note's id.
   */
  async add(
    page,
    {
      selector = null,
      label = null,
      text = "",
      todo = false,
      offset = null,
      author = null,
    }
  ) {
    const id = crypto.randomUUID();
    const body = plainText(text);
    const record = {
      ...this.#fresh(id, author),
      motivation: body || !selector ? "commenting" : "highlighting",
      ...(body ? { body: textBody(body) } : {}),
      ...(selector
        ? {
            target: {
              selector,
              ...(label ? { "sval:label": plainText(label).slice(0, 80) } : {}),
            },
          }
        : {}),
      ...(todo ? { "sval:status": OPEN } : {}),
    };
    await this.#write(page, [
      {
        kind: "addMarkupNote",
        id,
        page,
        annotationJson: JSON.stringify(record),
        ...(offset ? { offset } : {}),
      },
    ]);
    return id;
  }

  /**
   * Replies to note `to`, with text, a to-do state, or both. A state on
   * a note that is no to-do sets nothing (markup spec §3.3).
   *
   * @param {string} page The page's address.
   * @param {string} to The note answered.
   * @param {object} reply
   * @param {string} [reply.text]
   * @param {string} [reply.status] {@link OPEN} or {@link DONE}.
   * @param {object} [reply.author] As `add`'s.
   * @param {?{selector: object[], label?: string}} [reply.anchor] Where
   *   the note is pinned from now on (`movedBy`).
   * @returns {Promise<string>} the reply's id.
   */
  async reply(
    page,
    to,
    { text = "", status = null, author = null, anchor = null }
  ) {
    const id = crypto.randomUUID();
    const body = plainText(text);
    const record = {
      ...this.#fresh(id, author),
      motivation: "replying",
      ...(body ? { body: textBody(body) } : {}),
      target: `urn:uuid:${to}`,
      ...(status === OPEN || status === DONE ? { "sval:status": status } : {}),
      ...(anchor?.selector?.length
        ? {
            "sval:anchor": {
              selector: anchor.selector,
              ...(anchor.label
                ? { "sval:label": plainText(anchor.label).slice(0, 80) }
                : {}),
            },
          }
        : {}),
    };
    // A to-do someone else checks off waits on the page for the user to
    // see it done; the user's own answer needs no review. Set before the
    // write, whose listeners read it, and honoured only once this reply is
    // the to-do's latest state.
    if (status === DONE && author) {
      this.#unreviewed.set(to, id);
    } else if (status) {
      this.#unreviewed.delete(to);
    }
    await this.#write(
      page,
      [
        {
          kind: "addMarkupNote",
          id,
          page,
          parent: to,
          annotationJson: JSON.stringify(record),
        },
      ],
      [to]
    );
    return id;
  }

  /**
   * The user has opened a to-do someone else checked off, which may now
   * leave the page as any done to-do does.
   *
   * @param {string} id
   */
  reviewed(id) {
    if (this.#unreviewed.delete(id)) {
      this.#notify();
    }
  }

  /**
   * Sets the text of a note the user wrote. A note someone else wrote
   * keeps its text: an annotation's text changes only on its author's side
   * (markup spec §7.2).
   *
   * @param {string} page
   * @param {string} id
   * @param {string} text
   * @returns {Promise<boolean>} whether it changed.
   */
  async setText(page, id, text) {
    return this.#edit(page, id, record => {
      const body = plainText(text);
      const rest = { ...record };
      delete rest.body;
      let motivation = "highlighting";
      if (record.motivation === "replying") {
        motivation = "replying";
      } else if (body || !record.target?.selector) {
        motivation = "commenting";
      }
      return {
        ...rest,
        motivation,
        ...(body ? { body: textBody(body) } : {}),
      };
    });
  }

  /**
   * Makes a note the user wrote a to-do, or a to-do a comment again.
   *
   * @param {string} page
   * @param {string} id
   * @param {boolean} todo
   * @returns {Promise<boolean>} whether it changed.
   */
  async setTodo(page, id, todo) {
    return this.#edit(page, id, record => {
      const rest = { ...record };
      delete rest["sval:status"];
      return todo ? { ...rest, "sval:status": OPEN } : rest;
    });
  }

  /**
   * Moves a note's card, any note's: dragging is the reader's own
   * arrangement (markup spec §7.2).
   *
   * @param {string} page
   * @param {string} id
   * @param {{x: number, y: number}} offset
   * @returns {Promise<void>}
   */
  async move(page, id, { x, y }) {
    await this.#write(page, [{ kind: "setMarkupNoteOffset", id, x, y }], [id]);
  }

  /**
   * Removes a note with its replies, and its page's node with its last
   * note, in one write.
   *
   * @param {string} page
   * @param {string} id
   * @returns {Promise<void>}
   */
  async remove(page, id) {
    await this.#ready;
    await this.#queue.run(async () => {
      const markup = await this.#read(page);
      requireOnPage(markup, [id]);
      const left = markup.filter(c => c.id !== id);
      const ops = [{ kind: "remove", id }];
      this.#unreviewed.delete(id);
      if (!left.length) {
        ops.push({
          kind: "remove",
          id: await this.#engine.markupPageId(page),
        });
      }
      await this.#apply(ops);
    });
    this.#changed([page]);
  }

  /**
   * Keeps notes shared in a link (markup spec §7.2), in one write. They
   * merge with the page's own by id: a note of the user's keeps the user's
   * version, someone else's takes the newer of the two (`modified`), and
   * replies the page lacks attach to their threads.
   *
   * @param {string} page
   * @param {object[]} notes As `SvalMarkupShare.recordsOf` makes them.
   * @returns {Promise<void>}
   */
  async keep(page, notes) {
    if (!takesMarkup(page)) {
      throw new DOMException(
        "sval: this page takes no markup",
        "NotAllowedError"
      );
    }
    await this.#ready;
    await this.#queue.run(async () => {
      const stored = new Map();
      for (const note of await this.#read(page)) {
        stored.set(note.id, note);
        for (const reply of note.replies) {
          stored.set(reply.id, reply);
        }
      }
      const ops = [];
      const put = (id, record, extra) => {
        const json = JSON.stringify(storedRecord(record));
        const have = stored.get(id);
        if (!have) {
          ops.push({
            kind: "addMarkupNote",
            id,
            page,
            annotationJson: json,
            ...extra,
          });
        } else if (
          !have.own &&
          Date.parse(record.modified) > Date.parse(have.record?.modified)
        ) {
          ops.push({ kind: "setMarkupNote", id, annotationJson: json });
        }
      };
      for (const note of notes) {
        put(note.id, note.record, note.offset ? { offset: note.offset } : {});
        for (const reply of note.replies) {
          put(reply.id, reply.record, {
            parent: reply.record.target.replace(/^urn:uuid:/, ""),
          });
        }
      }
      if (ops.length) {
        await this.#apply(ops);
      }
    });
    this.#changed([page]);
  }

  /**
   * Removes every note on `page`, their replies and its page node, in one
   * write.
   *
   * @param {string} page
   * @returns {Promise<void>}
   */
  async removeAll(page) {
    await this.#ready;
    await this.#queue.run(async () => {
      const markup = await this.#read(page);
      if (!markup.length) {
        return;
      }
      await this.#apply([
        ...markup.map(c => ({ kind: "remove", id: c.id })),
        { kind: "remove", id: await this.#engine.markupPageId(page) },
      ]);
    });
    this.#changed([page]);
  }

  #fresh(id, author) {
    const at = new Date(this.#now()).toISOString();
    return {
      "@context": [W3C_CONTEXT, SVAL_CONTEXT],
      id: `urn:uuid:${id}`,
      type: "Annotation",
      created: at,
      modified: at,
      creator: author ?? currentAuthor(),
    };
  }

  async #edit(page, id, change) {
    await this.#ready;
    const changed = await this.#queue.run(async () => {
      // The stored record, never the view `#read` makes of it, which a
      // reply may have moved (`movedBy`).
      const row = (await this.#engine.markup(MARKUP_DOCUMENT, page)).find(
        r => r.id === id
      );
      if (!row || !isOwn(row.annotation)) {
        return false;
      }
      const record = {
        ...change(row.annotation),
        modified: new Date(this.#now()).toISOString(),
      };
      // The page node holds the page, so a stored record leaves it out.
      if (record.motivation !== "replying" && record.target) {
        record.target = { ...record.target };
        delete record.target.source;
      }
      await this.#apply([
        { kind: "setMarkupNote", id, annotationJson: JSON.stringify(record) },
      ]);
      return true;
    });
    if (changed) {
      this.#changed([page]);
    }
    return changed;
  }

  /**
   * Applies `ops`, which change `page`'s notes, as one write. `ids` names
   * the notes the ops act on, which must be on `page`: a page only ever
   * changes its own notes.
   *
   * @param {string} page
   * @param {object[]} ops
   * @param {?string[]} ids
   */
  async #write(page, ops, ids = null) {
    for (const op of ops) {
      if (op.kind === "addMarkupNote" && !takesMarkup(op.page)) {
        throw new DOMException(
          "sval: this page takes no markup",
          "NotAllowedError"
        );
      }
    }
    await this.#ready;
    await this.#queue.run(async () => {
      if (ids) {
        requireOnPage(await this.#read(page), ids);
      }
      await this.#apply(ops);
    });
    this.#changed([page]);
  }

  #apply(ops) {
    return this.#engine.mutate({
      kind: "batch",
      document: MARKUP_DOCUMENT,
      ops,
      now: this.#now(),
    });
  }

  /** @param {string[]} pages The addresses whose notes a write changed. */
  #changed(pages) {
    this.#requestPass();
    this.#notify(pages);
  }

  async #afterPass(report) {
    if (this.#stopped) {
      return;
    }
    if (report?.changedIds?.length || report?.removedIds?.length) {
      this.#notify();
    }
  }

  /**
   * @param {?string[]} [pages] The addresses whose notes changed, or null
   *   when the change names none.
   */
  #notify(pages = null) {
    for (const fn of this.#listeners) {
      try {
        fn(pages);
      } catch (err) {
        SvalLog.warn(`markup: a listener failed: ${SvalLog.errorName(err)}`);
      }
    }
    Services.obs.notifyObservers(
      pages ? { wrappedJSObject: { pages } } : null,
      MARKUP_CHANGED_TOPIC
    );
  }

  /** @returns {?object} `{ engine, sync }` for the process's instance. */
  static get shared() {
    return shared.shared;
  }

  /** Stops the process's instance and forgets it, for tests and shutdown. */
  static stopShared() {
    return shared.stop();
  }

  /** @returns {SvalMarkupStore|null} The process's instance, once made. */
  static get instance() {
    return shared.instance;
  }

  /**
   * Starts the store for `engine`, once for the process, and settles once
   * it is ready.
   *
   * @param {object} engine The profile's engine.
   * @param {object} [options] As the constructor takes, beside `engine`.
   * @returns {Promise<SvalMarkupStore>}
   */
  static startFor(engine, options = {}) {
    return shared.startFor(engine, options);
  }
}

/**
 * Refuses an id that is neither a note on the page read nor a reply to
 * one, so a page never names another page's note.
 *
 * @param {object[]} markup A page's markup, as `markup` reads them.
 * @param {string[]} ids
 */
function requireOnPage(markup, ids) {
  const known = new Set(
    markup.flatMap(c => [c.id, ...c.replies.map(r => r.id)])
  );
  if (!ids.every(id => known.has(id))) {
    throw new DOMException("sval: no such note on this page", "NotFoundError");
  }
}

/**
 * A shared note's record as the store keeps it: without its page, which
 * the page node holds, and marked as shared for good.
 *
 * @param {object} record
 * @returns {object}
 */
function storedRecord(record) {
  const out = { ...record, "sval:shared": true };
  if (out.motivation !== "replying" && out.target) {
    out.target = { ...out.target };
    delete out.target.source;
  }
  return out;
}

function textBody(value) {
  return { type: "TextualBody", value, format: "text/plain" };
}
