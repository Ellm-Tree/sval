/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Downloads panel's workspace views (`SvalDownloadWorkspaces`): the
 * switch between "This Workspace" and "All Workspaces" at the top of the
 * list, the rows each view lists, the workspace each row is from under All
 * workspaces, the two empty states, and the controls that delete rows: each
 * row's remove button and the footer's Clear list. Firefox's `DownloadsView`
 * keeps every download history holds with the session's, newest first, and
 * calls in here to show the ones its window's view lists. A private
 * window's list is its session's alone, which history never holds.
 *
 * A finished download's one record is its visit in history
 * (`DownloadHistory`): the session's list keeps a finished download only
 * until Sval quits (`DownloadIntegration.shouldPersistDownload`). Deleting a
 * row deletes that record, with the session's copy, so a restart brings
 * nothing back.
 */

import {
  listAll,
  labelOf,
  listed,
  listsAll,
} from "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs";
import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalColor: "moz-src:///browser/components/sval/SvalColor.sys.mjs",
  DownloadHistory: "resource://gre/modules/DownloadHistory.sys.mjs",
  Downloads: "resource://gre/modules/Downloads.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

const STYLESHEET = "chrome://browser/content/sval/sval-downloads.css";

const VIEWS = Object.freeze([
  { all: false, label: "This Workspace" },
  { all: true, label: "All Workspaces" },
]);

/**
 * The view switch, a `sval-choice` track: arrow keys move between its two
 * segments and choose as they move, and Tab moves on into the list.
 *
 * @param {Window} win
 * @returns {Element}
 */
function viewSwitch(win) {
  const doc = win.document;
  const group = htmlElement(
    doc,
    "sval-choice",
    {
      id: "sval-downloads-views",
      look: "segments",
      attrs: { "aria-label": "Show downloads from" },
    },
    ...VIEWS.map(view =>
      htmlElement(
        doc,
        "sval-choice-option",
        { className: "sval-downloads-view", value: String(view.all) },
        view.label
      )
    )
  );
  group.addEventListener("change", () => listAll(win, group.value === "true"));
  return group;
}

/**
 * The empty states: nothing in this workspace while others have downloads,
 * with a way to list them, and nothing anywhere.
 *
 * @param {Window} win
 * @returns {Element}
 */
function emptyState(win) {
  const doc = win.document;
  const show = htmlElement(
    doc,
    "button",
    { type: "button", className: "sval-downloads-empty-show" },
    "Show all Workspaces"
  );
  show.addEventListener("click", () => {
    listAll(win, true);
    doc.getElementById("sval-downloads-views")?.focus();
  });
  return htmlElement(
    doc,
    "div",
    { id: "sval-downloads-empty", attrs: { role: "status" } },
    htmlElement(doc, "span", { className: "sval-downloads-empty-icon" }),
    htmlElement(doc, "span", { className: "sval-downloads-empty-title" }),
    htmlElement(doc, "span", { className: "sval-downloads-empty-body" }),
    show
  );
}

/**
 * @param {object} download
 * @returns {boolean} Whether Clear list takes `download`: a stopped one, by
 *   the rule of `DownloadList.removeFinished`, which keeps one that can
 *   resume.
 */
function clearable(download) {
  return download.stopped && (!download.hasPartialData || !!download.error);
}

/**
 * @param {Window} win
 * @returns {object[]} The downloads Clear list takes from `win`'s panel.
 */
function clearing(win) {
  return win.DownloadsView._downloads.filter(
    download => listed(win, download) && clearable(download)
  );
}

/**
 * @param {Window} win
 * @returns {boolean} Whether `win`'s panel lists a download Clear list takes.
 */
export function canClear(win) {
  return !!clearing(win).length;
}

/**
 * Deletes the stopped downloads `win`'s panel lists, and leaves other
 * views' downloads alone: their records in history first, so history's list
 * has nothing to show once the session's copies go
 * (`DownloadHistoryList.onDownloadRemoved`).
 *
 * @param {Window} win
 */
export async function clear(win) {
  const downloads = clearing(win);
  const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
  if (!isPrivate && downloads.length) {
    await lazy.PlacesUtils.history.remove([
      ...new Set(downloads.map(lazy.DownloadHistory.historyUrlOf)),
    ]);
  }
  const list = await lazy.Downloads.getList(
    isPrivate ? lazy.Downloads.PRIVATE : lazy.Downloads.PUBLIC
  );
  list.removeFinished(download => downloads.includes(download));
}

/**
 * The footer's Clear list.
 *
 * @param {Window} win
 * @returns {Element}
 */
function clearButton(win) {
  const button = win.document.createXULElement("button");
  button.id = "sval-downloads-clear";
  button.className =
    "downloadsPanelFooterButton subviewbutton panel-subview-footer-button toolbarbutton-1";
  button.setAttribute("label", "Clear list");
  button.setAttribute("flex", "1");
  button.setAttribute("pack", "start");
  button.addEventListener("command", () => clear(win));
  return button;
}

/**
 * Focuses the footer: Clear list while it shows, or else the view switch.
 *
 * @param {Window} win
 * @param {object} [options] `focus()`'s options.
 */
export function focusFooter(win, options) {
  const doc = win.document;
  const button = doc.getElementById("sval-downloads-clear");
  (button.hidden ? doc.getElementById("sval-downloads-views") : button)?.focus(
    options
  );
}

/**
 * Adds the workspace views to `win`'s panel, once, when Firefox first sets
 * the panel up (`DownloadsPanel.initialize`).
 *
 * @param {Window} win
 */
export function mount(win) {
  const doc = win.document;
  if (doc.getElementById("sval-downloads-views")) {
    return;
  }
  win.windowUtils.loadSheetUsingURIString(
    STYLESHEET,
    win.windowUtils.AUTHOR_SHEET
  );
  const list = doc.getElementById("downloadsListBox");
  // A private window is a session of its own, and lists its own downloads
  // alone, so it has no other view.
  if (!lazy.PrivateBrowsingUtils.isWindowPrivate(win)) {
    list.before(viewSwitch(win));
  }
  list.after(emptyState(win));
  doc.getElementById("downloadsFooterButtons").append(clearButton(win));
  draw(win, 0, 0);
}

/**
 * @param {Window} win
 * @param {object[]} downloads Every download of the session.
 * @returns {number} How many `win`'s panel lists.
 */
export function listedCount(win, downloads) {
  return downloads.filter(download => listed(win, download)).length;
}

/**
 * Shows the switch's choice and the empty state that fits.
 *
 * @param {Window} win
 * @param {number} shown How many downloads the view lists.
 * @param {number} total How many the session has.
 */
function draw(win, shown, total) {
  const doc = win.document;
  const all = listsAll(win);
  const views = doc.getElementById("sval-downloads-views");
  if (views) {
    views.value = String(all);
  }
  const empty = doc.getElementById("sval-downloads-empty");
  if (!empty) {
    return;
  }
  // The footer holds Clear list alone, under its divider, and goes with it.
  doc.getElementById("sval-downloads-clear").hidden = !shown;
  doc.getElementById("downloadsFooter").hidden = !shown;
  const isPrivate = lazy.PrivateBrowsingUtils.isWindowPrivate(win);
  const elsewhere = !isPrivate && !shown && total > 0 && !all;
  empty.hidden = shown > 0;
  empty.toggleAttribute("elsewhere", elsewhere);
  empty.querySelector(".sval-downloads-empty-title").textContent = elsewhere
    ? "No downloads in this Workspace"
    : "No downloads yet";
  let body = "Files you download in any Workspace will appear here.";
  if (isPrivate) {
    body = "Files you download in this window will appear here.";
  } else if (elsewhere) {
    body =
      "Files downloaded in your other Workspaces are listed under All Workspaces.";
  }
  empty.querySelector(".sval-downloads-empty-body").textContent = body;
  empty.querySelector(".sval-downloads-empty-show").hidden = !elsewhere;
}

/**
 * Shows in `view` (`DownloadsView`) every one of its downloads `win`'s
 * panel lists, in order, and updates its count.
 *
 * @param {Window} win
 * @param {object} view
 */
export function relist(win, view) {
  const shown = view._downloads.filter(download => listed(win, download));
  for (const download of [...view._visibleViewItems.keys()]) {
    if (!shown.includes(download)) {
      view._removeViewItem(download);
    }
  }
  let before = view.richListBox.firstElementChild;
  for (const download of shown) {
    if (!view._visibleViewItems.has(download)) {
      view._addViewItem(download, false);
    }
    const item = view._visibleViewItems.get(download);
    if (item.element !== before) {
      view.richListBox.insertBefore(item.element, before);
    }
    before = item.element.nextElementSibling;
    decorate(win, item);
  }
  draw(win, shown.length, view._downloads.length);
  view._itemCountChanged();
}

/**
 * Gives a row its remove button, which runs the row's `cmd_delete`, as the
 * Delete key and the context menu's Remove From History do. The item enables
 * it once the download has stopped.
 *
 * @param {Window} win
 * @param {object} item A `DownloadsViewItem`.
 */
function addRemoveButton(win, item) {
  const row = item.element;
  if (row.querySelector(".sval-downloads-remove")) {
    return;
  }
  const button = htmlElement(win.document, "button", {
    type: "button",
    className: "sval-downloads-remove",
    title: "Remove from list",
    tabIndex: -1,
    attrs: { "aria-label": "Remove from list" },
  });
  button.addEventListener("click", () =>
    win.DownloadsView.itemForElement(row).doCommand("cmd_delete")
  );
  row.append(button);
}

/**
 * Gives a row its remove button, and says which workspace its download is
 * from, at the start of its status line, while the panel lists every
 * workspace's.
 *
 * @param {Window} win
 * @param {object} item A `DownloadsViewItem`.
 */
export function decorate(win, item) {
  const doc = win.document;
  const row = item.element;
  const container = row.querySelector(".downloadContainer");
  if (!container) {
    return;
  }
  addRemoveButton(win, item);
  let label = container.querySelector(".sval-downloads-from");
  const from = listsAll(win) ? labelOf(win, item.download) : null;
  if (!from) {
    label?.remove();
    row.removeAttribute("aria-description");
    return;
  }
  if (!label) {
    label = htmlElement(doc, "span", { className: "sval-downloads-from" });
    container.querySelector(".downloadDetailsNormal")?.before(label);
  }
  const disc = htmlElement(doc, "span", {
    className: "sval-downloads-from-disc",
  });
  let name;
  let description;
  if (from.unknown) {
    label.dataset.kind = "unknown";
    name = "Unknown Workspace";
    description = "From a tab Sval could not find";
  } else if (from.deleted) {
    label.dataset.kind = "deleted";
    name = "Deleted Workspace";
    description = "From a Workspace that was deleted";
  } else if (from.agent) {
    label.dataset.kind = "agent";
    name = from.name;
    description = `From ${from.name} (agent Workspace)`;
  } else {
    label.dataset.kind = "workspace";
    name = from.name;
    description = `From ${from.name}`;
  }
  if (from.mark) {
    disc.dataset.mark = "";
    disc.style.setProperty("--sval-dl-mark", `url("${from.mark}")`);
  } else {
    disc.textContent = from.emoji ?? "";
  }
  if (from.color) {
    label.dataset.color = "";
    label.style.setProperty(
      "--sval-dl-from-color",
      lazy.SvalColor.markOf(from.color)
    );
  } else {
    delete label.dataset.color;
    label.style.removeProperty("--sval-dl-from-color");
  }
  label.replaceChildren(
    disc,
    htmlElement(doc, "span", { className: "sval-downloads-from-name" }, name)
  );
  label.title = description;
  row.setAttribute("aria-description", description);
}

export const SvalDownloadsPanel = {
  mount,
  listedCount,
  relist,
  decorate,
  canClear,
  clear,
  focusFooter,
};
