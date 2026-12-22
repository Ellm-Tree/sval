/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Markup' side in the parent for one page (markup spec §1, §3, §4): it
 * decides the page's address, reads and writes the page's markup through
 * `SvalMarkupStore`, and tells the page each time they change.
 *
 * A page's own process is not trusted to name the page, as the element
 * picker's is not trusted to name a rule's site: the address comes from the
 * window global, and the page says only whether its fragment names one of its
 * elements, which only the page can tell.
 *
 * **Note text and addresses are never logged** (Sval `CONTRIBUTING.md`
 * rule 10).
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BRAND_SLUGS: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
  brandURL: "moz-src:///browser/components/sval/SvalAgentBrands.sys.mjs",
  MARKUP_CHANGED_TOPIC: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
  SvalMarkupStore: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
  SvalMarkupUI: "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs",
  cleanAddressOf: "moz-src:///browser/components/sval/SvalTabActions.sys.mjs",
  MAX_LINK: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  pack: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  recordsOf: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  shareFile: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  shareLink: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  tooMany: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  SHARE_DIRECTIVE: "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs",
  takesMarkup: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
  todoState: "moz-src:///browser/components/sval/SvalMarkup.sys.mjs",
});

/** Each agent app's mark as SVG markup, by its slug, once read. */
const brands = new Map();

/**
 * The mark of the app an agent's note names (markup spec §6.2), as SVG
 * markup the page draws inline in its text color: a page may not load
 * Sval's own chrome files.
 *
 * @param {object} record A note's or reply's record.
 * @returns {Promise<string|null>}
 */
async function brandOf(record) {
  // A link only claims who wrote its notes, so a shared note shows no
  // app's mark (markup spec §7.2).
  if (record?.["sval:shared"]) {
    return null;
  }
  const slug = record?.creator?.["sval:app"];
  if (!lazy.BRAND_SLUGS.includes(slug)) {
    return null;
  }
  if (!brands.has(slug)) {
    // The mark takes a chrome icon's context fill, which a page has none
    // of, so the page's text color takes its place.
    const svg = (await (await fetch(lazy.brandURL(slug))).text())
      .replace(/\sfill-opacity="context-fill-opacity"/, "")
      .replace('fill="context-fill black"', 'fill="currentColor"');
    brands.set(slug, svg);
  }
  return brands.get(slug);
}

/**
 * @param {object[]} markup A page's notes, as the store reads them.
 * @returns {Promise<object[]>} The same, each note and reply an agent
 *   wrote carrying its app's mark as `brand`.
 */
async function withBrands(markup) {
  const marked = async entry => {
    const brand = await brandOf(entry.record);
    return brand ? { ...entry, brand } : entry;
  };
  return Promise.all(
    markup.map(async note => ({
      ...(await marked(note)),
      replies: await Promise.all(note.replies.map(marked)),
    }))
  );
}

/** Notified with the browser as subject when its page's markup change. */
export const PAGE_MARKUP_TOPIC = "sval-page-markup";

/** Notified with the browser as subject when Esc in its page leaves the mode. */
export const ESCAPE_TOPIC = "sval-markup-escape";

/** Every live actor, each told of a change that may be to its page. */
const live = new Set();
let observing = false;

const SHOWN_PREF = "browser.sval.markup.shown";
const OPEN_PREF = "browser.sval.markup.open";
const SHOW_DONE_PREF = "browser.sval.markup.showDone";

/**
 * @param {?nsISupports} subject `MARKUP_CHANGED_TOPIC`'s: the pages a write
 *   changed, or nothing for a change that names none.
 */
function onMarkupChanged(subject) {
  const pages = subject?.wrappedJSObject?.pages ?? null;
  for (const actor of live) {
    actor.storeChanged(pages);
  }
}

/** One of the prefs every page's notes are drawn by changed. */
function onLookChanged() {
  for (const actor of live) {
    actor.lookChanged();
  }
}

/**
 * The address markup on a page belong to (markup spec §1): the page's
 * address without the tracking parameters Copy Clean Address strips, and
 * without its fragment when the fragment names an element of the page, as an
 * in-page jump does. A fragment that names none, an app's route, stays.
 *
 * @param {nsIURI} uri The document's address, fragment directive removed.
 * @param {boolean} fragmentNamesElement
 * @returns {string}
 */
export function pageAddress(uri, fragmentNamesElement) {
  let page = Services.io.createExposableURI(uri);
  page = lazy.cleanAddressOf(page) ?? page;
  // A fragment directive is never part of the page: the browser drops it
  // before the page reads its address.
  const fragment = page.hasRef ? page.ref.split(":~:")[0] : "";
  page = page
    .mutate()
    .setRef(fragmentNamesElement ? "" : fragment)
    .finalize();
  return page.spec.replace(/#$/, "");
}

/**
 * The notes a link carries (markup spec §7.1): the `sval=` part of the
 * address's fragment directive, which the page's own document never sees.
 *
 * @param {?nsIURI} uri The address the browser shows, directive and all.
 * @returns {?string}
 */
export function sharedNotesIn(uri) {
  const directive = uri?.hasRef ? uri.ref.split(":~:")[1] : null;
  const prefix = `${lazy.SHARE_DIRECTIVE}=`;
  const part = directive?.split("&").find(p => p.startsWith(prefix));
  return part ? part.slice(prefix.length) : null;
}

/** Notes from a `.sval` file, by the browser the file's page is opening in. */
const fromFiles = new WeakMap();

/**
 * Hands the next page `browser` shows the notes of a `.sval` file (markup
 * spec §7.1), as a link would, if it is the file's page. The user opened
 * the file, so no text directive has to say they did.
 *
 * @param {Element} browser
 * @param {string} page The file's page.
 * @param {Array} packed The file's notes, checked (`SvalMarkupShare`).
 */
export function expectSharedNotes(browser, page, packed) {
  fromFiles.set(browser, { page, packed });
}

/** Markup for one web page: its notes from the store, and its changes to them. */
export class SvalMarkupParent extends JSWindowActorParent {
  /** The page's address, or null before the page says hello or one that takes none. */
  #page = null;

  /** The markup the page was last told of. */
  #markup = [];

  /** The window's colours the page was last told of ({@link colors}). */
  #colors = null;

  /**
   * Where the page found each note: `{ order, lost, hidden }` of ids, the
   * found in page order, those the page no longer has, and those whose
   * anchor takes no space now.
   */
  #placed = { order: [], lost: [], hidden: [] };

  /**
   * The notes the page's link carries, until the user keeps them or the
   * page goes (markup spec §7.2): each as the store reads a note, with
   * `fromLink` set.
   */
  #shared = [];

  get page() {
    return this.#page;
  }

  get markup() {
    return this.#markup;
  }

  /**
   * The notes from the page's link the user has not kept: notes the page
   * lacks, and notes it holds that the link brings replies to.
   */
  get shared() {
    return this.#markup.filter(note => note.fromLink || note.linked);
  }

  get placed() {
    return this.#placed;
  }

  get #browser() {
    return this.browsingContext.top.embedderElement;
  }

  get #store() {
    return lazy.SvalMarkupStore.instance;
  }

  actorCreated() {
    live.add(this);
    if (!observing) {
      observing = true;
      Services.obs.addObserver(onMarkupChanged, lazy.MARKUP_CHANGED_TOPIC);
      Services.prefs.addObserver(SHOWN_PREF, onLookChanged);
      Services.prefs.addObserver(OPEN_PREF, onLookChanged);
      Services.prefs.addObserver(SHOW_DONE_PREF, onLookChanged);
    }
  }

  didDestroy() {
    live.delete(this);
  }

  async receiveMessage(msg) {
    switch (msg.name) {
      case "Markup:Hello":
        return this.#hello(msg.data);
      case "Markup:Escape":
        if (this.#browser) {
          Services.obs.notifyObservers(this.#browser, ESCAPE_TOPIC);
        }
        return undefined;
      case "Markup:Placed":
        this.#placed = {
          order: [...(msg.data?.order ?? [])],
          lost: [...(msg.data?.lost ?? [])],
          hidden: this.#placed.hidden,
        };
        this.#tellWindow();
        return undefined;
      case "Markup:Hidden":
        this.#placed = {
          order: this.#placed.order,
          lost: this.#placed.lost,
          hidden: [...(msg.data?.hidden ?? [])],
        };
        this.#tellWindow();
        return undefined;
      case "Markup:Reviewed": {
        // The user opened a to-do someone else checked off: a view of this
        // device's, which writes nothing, and only of this page's notes.
        const id = String(msg.data?.id ?? "");
        if (this.#markup.some(note => note.id === id)) {
          this.#store?.reviewed(id);
        }
        return undefined;
      }
    }
    return this.write(msg.name, msg.data ?? {});
  }

  /**
   * Makes one change to the page's markup, from the page or the sidebar.
   *
   * @param {string} change The change's message name, as `Markup:Add`.
   * @param {object} data
   * @returns {Promise<*>} what the store answers, or null when the page
   *   takes no markup or the change failed.
   */
  async write(change, data) {
    // A note only the link holds lives here; one the page holds too takes
    // its changes in the store, as any note does.
    if (
      change === "Markup:Drop" ||
      this.#markup.some(note => note.id === data.id && note.fromLink)
    ) {
      return this.#writeShared(change, data);
    }
    if (change === "Markup:Keep") {
      return this.#keep();
    }
    if (!this.#page || !this.#store || this.#private) {
      return null;
    }
    try {
      return await this.#write(change, data);
    } catch (err) {
      SvalLog.warn(`markup: ${change} failed: ${SvalLog.errorName(err)}`);
      return null;
    }
  }

  get #private() {
    return this.browsingContext.usePrivateBrowsing;
  }

  async #hello({ fragmentNamesElement }) {
    const uri = this.manager.documentURI;
    const page = uri ? pageAddress(uri, !!fragmentNamesElement) : null;
    this.#page = page && lazy.takesMarkup(page) ? page : null;
    this.#shared = await this.#unpackShared();
    if (!live.has(this)) {
      return;
    }
    await this.refresh();
    // The page may have gone while its notes were read.
    if (!live.has(this)) {
      return;
    }
    const browser = this.#browser;
    if (browser) {
      lazy.SvalMarkupUI.pageLoaded(browser, !!this.shared.length);
    }
  }

  /**
   * Reads the notes of a link that took the page to a new place in itself,
   * as pasting a share of the page it shows does: no new page loads, so no
   * hello comes.
   *
   * @returns {Promise<void>}
   */
  async linkChanged() {
    const shared = await this.#unpackShared(true);
    // A change the page refused leaves the notes shown as they are.
    if (!live.has(this) || !shared.length) {
      return;
    }
    this.#shared = shared;
    await this.refresh();
    const browser = this.#browser;
    if (browser && this.shared.length) {
      lazy.SvalMarkupUI.pageLoaded(browser, true);
    }
  }

  /**
   * The notes the page's link carries, which the page unpacks and checks
   * in its own process, and which are checked again here (markup spec
   * §7.3). The page answers only when Gecko applied the link's text
   * directives, which a link opened by a person is and a page's own
   * navigation often is not (§7.2).
   *
   * @param {boolean} [sameDocument] Whether the link took the page to a
   *   place within itself, whose directives must be new to the page.
   * @returns {Promise<object[]>}
   */
  async #unpackShared(sameDocument = false) {
    const browser = this.#browser;
    const filed = browser ? fromFiles.get(browser) : null;
    if (filed) {
      fromFiles.delete(browser);
    }
    const data = sharedNotesIn(this.browsingContext.currentURI);
    if (!this.#page || (!data && filed?.page !== this.#page)) {
      return [];
    }
    try {
      const packed =
        filed?.page === this.#page
          ? filed.packed
          : await this.sendQuery("Markup:Unpack", { data, sameDocument });
      if (!packed) {
        return [];
      }
      return lazy.recordsOf(packed, this.#page).map(note => {
        const replies = note.replies.map(reply => ({ ...reply, own: false }));
        return {
          ...note,
          own: false,
          todo: lazy.todoState(
            note.record,
            replies.map(r => r.record)
          ),
          replies,
          fromLink: true,
        };
      });
    } catch (err) {
      SvalLog.warn(`markup: shared notes refused: ${SvalLog.errorName(err)}`);
      return [];
    }
  }

  /**
   * A change to a note from the page's link, which lives here until it is
   * kept: removing it lets it go, and moving it moves it on this page.
   * Nothing else changes a note the user has not kept. `Markup:Drop` lets
   * the link's copy of a note go, the page's own copy staying.
   *
   * @param {string} name
   * @param {object} data
   */
  #writeShared(name, data) {
    if (name === "Markup:Remove" || name === "Markup:Drop") {
      this.#shared = this.#shared.filter(note => note.id !== data.id);
    } else if (name === "Markup:Move" && data.offset) {
      this.#shared = this.#shared.map(note =>
        note.id === data.id
          ? { ...note, offset: { x: data.offset.x, y: data.offset.y } }
          : note
      );
    } else {
      return null;
    }
    return this.refresh();
  }

  /** Saves the notes from the page's link (markup spec §7.2). */
  async #keep() {
    const notes = this.shared;
    if (!notes.length || !this.#page || !this.#store || this.#private) {
      return null;
    }
    const kept = this.#shared.filter(note =>
      notes.some(shown => shown.id === note.id)
    );
    try {
      await this.#store.keep(this.#page, kept);
    } catch (err) {
      SvalLog.warn(`markup: keeping failed: ${SvalLog.errorName(err)}`);
      return null;
    }
    this.#shared = [];
    return this.refresh();
  }

  async #write(name, data) {
    const store = this.#store;
    const page = this.#page;
    switch (name) {
      case "Markup:Add":
        return store.add(page, {
          selector: data.selector ?? null,
          label: typeof data.label === "string" ? data.label : null,
          text: data.text ?? "",
          todo: !!data.todo,
          offset: data.offset ?? null,
        });
      case "Markup:Reply":
        return store.reply(page, data.to, {
          text: data.text ?? "",
          status: data.status ?? null,
        });
      case "Markup:SetText":
        return store.setText(page, data.id, data.text ?? "");
      case "Markup:SetTodo":
        return store.setTodo(page, data.id, !!data.todo);
      case "Markup:Move":
        return store.move(page, data.id, data.offset);
      case "Markup:Remove":
        return store.remove(page, data.id);
      case "Markup:RemoveAll":
        return store.removeAll(page);
    }
    return null;
  }

  /**
   * The page's notes to share (markup spec §7.1): a link, or past
   * `MAX_LINK` characters, or when the page gives no text to point at, a
   * `.sval` file's contents. Null for a page with no notes of its own, and
   * `tooMany` for a page with more notes or replies than either carries
   * (`MAX_NOTES`, `MAX_REPLIES`).
   *
   * @returns {Promise<?{url: string}|{file: string}|{tooMany: true}>}
   */
  async share() {
    const store = this.#store;
    if (!this.#page || !store || this.#private) {
      return null;
    }
    const notes = await store.markup(this.#page);
    if (!notes.length) {
      return null;
    }
    if (lazy.tooMany(notes)) {
      return { tooMany: true };
    }
    const directives = await this.sendQuery("Markup:Directives", {
      ids: notes.map(note => note.id),
    });
    const url = lazy.shareLink(this.#page, directives, await lazy.pack(notes));
    return directives.length && url.length <= lazy.MAX_LINK
      ? { url }
      : { file: lazy.shareFile(notes) };
  }

  /**
   * The page's notes as a `.sval` file's contents (markup spec §7.1), the
   * file Share saves for notes too many for a link. Null for a page with
   * no notes of its own, and `tooMany` as `share` answers it.
   *
   * @returns {Promise<?{file: string}|{tooMany: true}>}
   */
  async file() {
    const store = this.#store;
    if (!this.#page || !store || this.#private) {
      return null;
    }
    const notes = await store.markup(this.#page);
    if (!notes.length) {
      return null;
    }
    return lazy.tooMany(notes)
      ? { tooMany: true }
      : { file: lazy.shareFile(notes) };
  }

  /**
   * The store's notes changed: on `pages`, or on any page when a pass
   * brought the change, which names none. A page the change leaves as it
   * was is told nothing.
   *
   * @param {?string[]} pages
   */
  storeChanged(pages) {
    // Such a page shows no note of the store's.
    if (!this.#page || this.#private) {
      return;
    }
    if (!pages) {
      this.refresh({ unlessSame: true });
    } else if (pages.includes(this.#page)) {
      this.refresh();
    }
  }

  /** Tells the page the notes it holds with the prefs they are drawn by. */
  lookChanged() {
    this.#show();
  }

  /**
   * The window's root changed, which may have changed the colours the
   * page's cards wear: a page whose colours differ from those it was last
   * told of is told the notes it holds with them.
   */
  windowLookChanged() {
    // A page that takes no markup draws no card.
    if (!this.#page) {
      return;
    }
    if (JSON.stringify(this.colors) !== JSON.stringify(this.#colors)) {
      this.#show();
    }
  }

  /**
   * Reads the page's markup again and tells the page.
   *
   * @param {object} [options]
   * @param {boolean} [options.unlessSame] Tell the page only when the notes
   *   read differ from those it was last told of.
   */
  async refresh({ unlessSame = false } = {}) {
    const store = this.#store;
    let markup = [];
    if (this.#page && store && !this.#private) {
      try {
        markup = await store.markup(this.#page);
      } catch (err) {
        SvalLog.warn(`markup: a read failed: ${SvalLog.errorName(err)}`);
        return;
      }
    }
    // A note from the link the page already holds shows as the page holds
    // it, with the replies the link adds; Keep brings in its newer text,
    // when it isn't the user's, and those replies.
    const fromLink = new Map(this.#shared.map(note => [note.id, note]));
    markup = markup.map(note => {
      const linked = fromLink.get(note.id);
      fromLink.delete(note.id);
      const had = new Set(note.replies.map(reply => reply.id));
      const added = (linked?.replies ?? [])
        .filter(reply => !had.has(reply.id))
        .map(reply => ({ ...reply, fromLink: true }));
      return added.length
        ? { ...note, replies: [...note.replies, ...added], linked: true }
        : note;
    });
    markup = await withBrands([...markup, ...fromLink.values()]);
    if (!live.has(this)) {
      return;
    }
    if (unlessSame && JSON.stringify(markup) === JSON.stringify(this.#markup)) {
      return;
    }
    this.#markup = markup;
    this.#show();
  }

  #show() {
    this.#colors = this.colors;
    this.sendAsyncMessage("Markup:Show", {
      markup: this.#markup,
      shown: Services.prefs.getBoolPref(SHOWN_PREF, true),
      open: Services.prefs.getBoolPref(OPEN_PREF, false),
      showDone: Services.prefs.getBoolPref(SHOW_DONE_PREF, false),
      colors: this.#colors,
    });
    this.#tellWindow();
  }

  /**
   * The colours of the window the page shows in, which take the Workspace's
   * (`sval-header.css`): the card wears the window's colour and ink, its
   * field the address bar's fill, and its focus the accent.
   */
  get colors() {
    const win = this.#browser?.documentGlobal;
    if (!win) {
      return null;
    }
    const style = win.getComputedStyle(win.document.documentElement);
    const read = name => style.getPropertyValue(name).trim() || null;
    return {
      surface: read("--sval-window-color"),
      ink: read("--toolbar-text-color"),
      field: read("--sval-cluster-bg"),
      border: read("--sval-cluster-border"),
      accent: read("--sval-accent"),
    };
  }

  #tellWindow() {
    const browser = this.#browser;
    if (browser) {
      Services.obs.notifyObservers(browser, PAGE_MARKUP_TOPIC);
    }
  }

  /**
   * The actor for `browser`'s page, or null when it has none.
   *
   * @param {Element} browser
   * @returns {?SvalMarkupParent}
   */
  static of(browser) {
    try {
      return (
        browser?.browsingContext?.currentWindowGlobal?.getExistingActor(
          "SvalMarkup"
        ) ?? null
      );
    } catch {
      return null;
    }
  }
}
