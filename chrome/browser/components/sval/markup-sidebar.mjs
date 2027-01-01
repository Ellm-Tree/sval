/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Markup sidebar's page (markup spec §3.1). It reads the selected
 * tab's notes from its page's `SvalMarkupParent` each time they change,
 * keeps nothing of its own, and leaves the mode when it goes.
 */

const { SvalMarkupUI, MODE_TOPIC, SHOWN_PREF, OPEN_PREF } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs"
  );
const { SvalMarkupParent, PAGE_MARKUP_TOPIC } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupParent.sys.mjs"
);
const { SvalTabBrowser } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs"
);
const { iconURL } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalIcons.sys.mjs"
);
const { openSvalDialog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDialog.sys.mjs"
);
const { AWAY_LABELS } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupRecord.sys.mjs"
);
const { whenOf } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupWhen.sys.mjs"
);
const { textFrom, onLanguageChange } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);
const text = textFrom("sval/markup.ftl");

const win = window.browsingContext.topChromeWindow;

function browser() {
  return SvalTabBrowser.of(win).selectedBrowser;
}

function actor() {
  return SvalMarkupParent.of(browser());
}

function el(tag, attrs = {}, ...children) {
  const node = document.createElement(tag);
  for (const [attr, value] of Object.entries(attrs)) {
    if (value != null) {
      node.setAttribute(attr, String(value));
    }
  }
  node.append(...children);
  return node;
}

/**
 * What a row says: the note, else the text highlighted, else what is pinned.
 *
 * @param {object} note
 */
function excerptOf(note) {
  const record = note.record ?? {};
  if (record.body?.value) {
    return record.body.value;
  }
  const selector = record.target?.selector;
  const quote = selector?.find(s => s.type === "TextQuoteSelector")?.exact;
  if (quote) {
    return text("markup-quote", { quote });
  }
  if (record.target?.["sval:label"]) {
    return record.target["sval:label"];
  }
  return selector ? text("markup-part-of-page") : text("markup-note-on-page");
}

/**
 * The mark beside a note's time when the page doesn't show what the note is
 * pinned to: the page no longer has it, or hides it now.
 *
 * @param {"lost"|"hidden"} away
 * @returns {Element}
 */
function awayMark(away) {
  const label = text(AWAY_LABELS[away]);
  return el("span", {
    class: "away",
    "data-away": away,
    role: "img",
    "aria-label": label,
    title: label,
  });
}

/**
 * One note's row: a to-do's box, what it says and when it was made, a mark
 * when the page doesn't show what it is pinned to, and its delete button.
 *
 * @param {object} note
 * @param {?("lost"|"hidden")} [away]
 * @returns {Element}
 */
function row(note, away = null) {
  const item = el("li", {
    "data-id": note.id,
    "data-own": note.own,
    "data-shared": note.record?.["sval:shared"] ? "" : null,
  });
  if (note.todo && !note.fromLink) {
    const done = note.todo === "done";
    const label = text(done ? "markup-reopen" : "markup-mark-done");
    item.append(
      el("sval-button", {
        type: "icon",
        "data-action": "toggle-done",
        icon: iconURL(done ? "markup-done" : "markup-open"),
        "aria-pressed": done,
        "aria-label": label,
        title: label,
      })
    );
  }
  const when = whenOf(note.record?.created);
  item.append(
    el(
      "button",
      { type: "button", class: "words" },
      el("span", { class: "excerpt" }, excerptOf(note)),
      note.own
        ? ""
        : el(
            "span",
            { class: "who" },
            note.record?.["sval:shared"]
              ? text("markup-shared-by", { name: authorName(note) })
              : authorName(note)
          ),
      el(
        "span",
        { class: "meta" },
        el(
          "time",
          { class: "when", datetime: when?.iso, title: when?.full },
          when?.text ?? ""
        ),
        away ? awayMark(away) : ""
      )
    ),
    el("sval-button", {
      type: "icon",
      "data-action": "remove",
      icon: iconURL("delete"),
      "aria-label": text("markup-delete"),
      title: text("markup-delete"),
    })
  );
  return item;
}

/**
 * @param {object} note
 * @returns {string} Who wrote a note someone else wrote, as the note claims.
 */
function authorName(note) {
  return note.record?.creator?.nickname ?? "";
}

/**
 * The section a note's row goes in.
 *
 * @param {object} note
 * @returns {string}
 */
function sectionOf(note) {
  if (note.todo === "done") {
    return "done";
  }
  if (note.todo) {
    return "todo";
  }
  return note.record?.body?.value ? "comment" : "highlight";
}

/** Asks, then deletes every note on the page. */
async function removeAll() {
  const page = actor();
  const count = page?.markup.filter(note => !note.fromLink).length ?? 0;
  if (!count) {
    return;
  }
  const { ok } = await openSvalDialog(win, {
    icon: "trash",
    tone: "danger",
    title: text("markup-clear-title"),
    body: text("markup-clear-body", { count }),
    primary: text("markup-clear-confirm"),
    secondary: text("markup-clear-cancel"),
  });
  if (ok) {
    page.write("Markup:RemoveAll", {});
  }
}

function draw() {
  const tools = document.querySelector(".tools");
  tools.value = SvalMarkupUI.toolOf(browser()) ?? "text";
  const page = actor();
  const markup = page?.markup ?? [];
  const placed = page?.placed ?? {};
  const lost = new Set(placed.lost ?? []);
  const hidden = new Set(placed.hidden ?? []);
  const byId = new Map(markup.map(c => [c.id, c]));
  const rows = { todo: [], done: [], comment: [], highlight: [] };
  const shared = [];
  // A note keeps its kind's section wherever its anchor is: those the page
  // shows in page order, then those it lost or hides now, oldest first, as
  // they have no place on the page to sort by.
  const away = [];
  for (const id of placed.order ?? []) {
    if (hidden.has(id)) {
      away.push(id);
    } else {
      place(id);
    }
  }
  away.push(...lost);
  away
    .map(id => byId.get(id))
    .filter(Boolean)
    .sort((a, b) =>
      String(a.record?.created ?? "").localeCompare(
        String(b.record?.created ?? "")
      )
    )
    .forEach(note => place(note.id));
  function place(id) {
    const note = byId.get(id);
    if (note?.fromLink || note?.linked) {
      shared.push(note);
    } else if (note) {
      rows[sectionOf(note)].push(note);
    }
  }
  const where = id => {
    if (lost.has(id)) {
      return "lost";
    }
    return hidden.has(id) ? "hidden" : null;
  };
  const from = document.querySelector(".shared");
  from.hidden = !shared.length;
  from
    .querySelector(".list")
    .replaceChildren(...shared.map(note => row(note, where(note.id))));
  from.querySelector(".count").textContent = String(shared.length);
  // A private window keeps no notes, so a link's notes only show there.
  from.querySelector("[data-action=keep]").hidden =
    browser().browsingContext?.usePrivateBrowsing ?? false;
  for (const [kind, notes] of Object.entries(rows)) {
    const section = document.querySelector(`[data-section=${kind}]`);
    section.hidden = !notes.length;
    section
      .querySelector(".list")
      .replaceChildren(...notes.map(note => row(note, where(note.id))));
    section.querySelector(".count").textContent = String(notes.length);
  }
  document.querySelector(".empty").hidden = !!markup.length;
  const kept = markup.length - shared.length;
  document.querySelector(".show-done").checked = Services.prefs.getBoolPref(
    SHOW_DONE_PREF,
    false
  );
  document.querySelector(".foot").hidden = !kept;
  document.querySelector(".share").disabled = !kept;
  document.querySelector(".save").disabled = !kept;
  drawVisibility();
}

/** The switches for the prefs the markup tab's eye and Open All set too. */
function drawVisibility() {
  const shown = Services.prefs.getBoolPref(SHOWN_PREF, true);
  const opened = Services.prefs.getBoolPref(OPEN_PREF, false);
  document.querySelector("sval-switch.shown").checked = shown;
  const openAll = document.querySelector("sval-switch.open-all");
  openAll.checked = opened;
  // Open notes show only while notes show.
  openAll.disabled = !shown;
  // Each icon is the markup tab's button's for the same state.
  document.querySelector(".glyph.shown").toggleAttribute("data-off", !shown);
  const openIcon = document.querySelector(".glyph.open-all");
  openIcon.toggleAttribute("data-off", !opened);
  openIcon.toggleAttribute("data-disabled", !shown);
}

const SHOW_DONE_PREF = "browser.sval.markup.showDone";

document
  .querySelector(".show-done")
  .addEventListener("change", event =>
    Services.prefs.setBoolPref(SHOW_DONE_PREF, event.currentTarget.checked)
  );

for (const [selector, pref] of [
  ["sval-switch.shown", SHOWN_PREF],
  ["sval-switch.open-all", OPEN_PREF],
]) {
  document
    .querySelector(selector)
    .addEventListener("change", event =>
      Services.prefs.setBoolPref(pref, event.currentTarget.checked)
    );
}

document.querySelector(".tools").addEventListener("change", event => {
  SvalMarkupUI.setTool(browser(), event.currentTarget.value);
  // The tool is used on the page, which takes the keys from here on.
  browser().focus();
});

document.addEventListener("click", event => {
  const button = event.target.closest("[data-action]");
  const item = event.target.closest("li[data-id]");
  const id = item?.dataset.id;
  switch (button?.dataset.action) {
    case "done":
      SvalMarkupUI.exit(browser());
      return;
    case "remove":
      // Under Shared notes, Delete lets the link's copy go: a note the page
      // holds too stays.
      actor()?.write(
        item.closest(".shared") ? "Markup:Drop" : "Markup:Remove",
        { id }
      );
      return;
    case "remove-all":
      removeAll();
      return;
    case "keep":
      actor()?.write("Markup:Keep", {});
      return;
    case "share":
      SvalMarkupUI.share(browser(), button);
      return;
    case "save":
      SvalMarkupUI.saveFile(browser(), button);
      return;
    case "toggle-done": {
      const note = actor()?.markup.find(c => c.id === id);
      actor()?.write("Markup:Reply", {
        to: id,
        status: note?.todo === "done" ? "open" : "done",
      });
      return;
    }
  }
  if (id) {
    browser().focus();
    actor()?.sendAsyncMessage("Markup:Reveal", { id, byUser: true });
  }
});

// Esc here does what it does on the page: closes the open card, and with
// none open leaves the mode.
document.addEventListener("keydown", event => {
  if (event.key === "Escape" && !event.defaultPrevented) {
    event.preventDefault();
    actor()?.sendAsyncMessage("Markup:Dismiss", {});
  }
});

const onChange = subject => {
  if (subject === browser()) {
    draw();
  }
};
Services.obs.addObserver(onChange, PAGE_MARKUP_TOPIC);
Services.obs.addObserver(onChange, MODE_TOPIC);
Services.prefs.addObserver(SHOWN_PREF, drawVisibility);
Services.prefs.addObserver(OPEN_PREF, drawVisibility);
SvalTabBrowser.of(win).tabContainer.addEventListener("TabSelect", draw);
window.addEventListener(
  "unload",
  () => {
    Services.obs.removeObserver(onChange, PAGE_MARKUP_TOPIC);
    Services.obs.removeObserver(onChange, MODE_TOPIC);
    Services.prefs.removeObserver(SHOWN_PREF, drawVisibility);
    Services.prefs.removeObserver(OPEN_PREF, drawVisibility);
    SvalTabBrowser.of(win).tabContainer.removeEventListener("TabSelect", draw);
  },
  { once: true }
);
document.querySelector(".share").setAttribute("icon", iconURL("markup-share"));
document.querySelector(".save").setAttribute("icon", iconURL("markup-save"));
draw();
// The rows are written by script, and the rest is markup that Gecko
// translates again itself.
onLanguageChange(window, draw);
