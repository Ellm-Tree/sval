/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * One row of the Downloads panel (`SvalDownloadsPanel`): a download's file
 * icon, name and status line, its progress while it runs, and the buttons
 * for what can be done with it in the state it is in, and the commands those
 * buttons and the row's menu run.
 *
 * The download engine holds every fact a row shows: a session's `Download`,
 * or the `HistoryDownload` that history keeps for a finished one
 * (`DownloadHistory`). A row reads it again each time the
 * download changes, and keeps only the time-left estimate it smooths from
 * one change to the next.
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/downloads.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  BrowserUtils: "resource://gre/modules/BrowserUtils.sys.mjs",
  chipElement: "moz-src:///browser/components/sval/SvalLauncherRows.sys.mjs",
  DownloadUtils: "resource://gre/modules/DownloadUtils.sys.mjs",
  Downloads: "resource://gre/modules/Downloads.sys.mjs",
  DownloadsCommon:
    "moz-src:///browser/components/downloads/DownloadsCommon.sys.mjs",
  FileUtils: "resource://gre/modules/FileUtils.sys.mjs",
});

/**
 * What a row can be, by what the user can do with its download:
 *
 * - `starting`: on the list, not yet under way.
 * - `downloading`: under way.
 * - `paused`: stopped with what it fetched kept, so it can go on.
 * - `done`: finished, its file where it was saved.
 * - `missing`: finished, its file moved or gone since.
 * - `deleted`: its file deleted from the panel or by a block.
 * - `failed`: stopped by an error, and can be tried again.
 * - `canceled`: stopped by the user, and can be tried again.
 * - `review`: held back as possibly harmful, its data kept until the user
 *   chooses to allow or delete it.
 * - `blocked`: refused for good, by a block nothing overrides.
 */
export const STATES = Object.freeze([
  "starting",
  "downloading",
  "paused",
  "done",
  "missing",
  "deleted",
  "failed",
  "canceled",
  "review",
  "blocked",
]);

/**
 * @param {object} download
 * @returns {string} One of {@link STATES}, read in the order of
 *   `DownloadsCommon.stateOfDownload`.
 */
export function stateOf(download) {
  if (!download.stopped) {
    return "downloading";
  }
  if (download.deleted) {
    return "deleted";
  }
  if (download.succeeded) {
    return download.target.exists ? "done" : "missing";
  }
  const { error } = download;
  if (error) {
    if (
      error.becauseBlockedByReputationCheck ||
      error.becauseBlockedByContentAnalysis
    ) {
      return download.hasBlockedData ? "review" : "blocked";
    }
    return error.becauseBlockedByParentalControls ? "blocked" : "failed";
  }
  if (download.canceled) {
    return download.hasPartialData ? "paused" : "canceled";
  }
  return "starting";
}

/** The states a row's remove button and Remove from List take off. */
const REMOVABLE = new Set([
  "done",
  "missing",
  "deleted",
  "failed",
  "canceled",
  "review",
  "blocked",
]);

/**
 * @param {object} download
 * @returns {boolean} Whether the user can take `download` off the list:
 *   one that has stopped and can't go on.
 */
export function canRemove(download) {
  return REMOVABLE.has(stateOf(download));
}

/**
 * The button beside each state's row, by the command it runs, with its
 * label's message.
 *
 * @type {{[state: string]: {command: string, label: string}}}
 */
const ACTIONS = {
  show: { command: "show", label: "downloads-action-show" },
  cancel: { command: "cancel", label: "downloads-action-cancel" },
  retry: { command: "retry", label: "downloads-action-retry" },
  review: { command: "review", label: "downloads-action-review" },
};

/** @type {{[state: string]: string}} Each state's button, from `ACTIONS`. */
const ACTION_OF = {
  starting: "cancel",
  downloading: "cancel",
  paused: "cancel",
  done: "show",
  failed: "retry",
  canceled: "retry",
  review: "review",
};

/**
 * @type {{[state: string]: string}} What a press of a row runs, in each state
 *   a press does something in.
 */
const MAIN_OF = {
  downloading: "openWhenDone",
  paused: "resume",
  done: "open",
  failed: "retry",
  canceled: "retry",
  review: "review",
};

/**
 * @param {object} download
 * @returns {?string} The command a press of `download`'s row runs, or null
 *   where it runs none.
 */
export function mainCommandOf(download) {
  return MAIN_OF[stateOf(download)] ?? null;
}

/**
 * @param {object} download
 * @returns {string} The site a download came from, as the address bar
 *   shows its base domain, or "" for an address with none, such as a
 *   `data:` address.
 */
function siteOf(download) {
  const uri = URL.parse(download.source?.url ?? "")?.URI;
  if (!uri || !["http", "https"].includes(uri.scheme)) {
    return "";
  }
  return lazy.BrowserUtils.formatURIForDisplay(uri, { onlyBaseDomain: true });
}

/**
 * @param {object} download
 * @returns {string} The file's name, or the address it came from for a
 *   record so old it kept no file.
 */
export function nameOf(download) {
  return download.target.path
    ? PathUtils.filename(download.target.path)
    : download.source.url;
}

/**
 * @param {number} bytes
 * @returns {string} Such as "1.5 MB".
 */
function sizeText(bytes) {
  const [size, unit] = lazy.DownloadUtils.convertByteUnits(bytes);
  return text("downloads-size", { size, unit });
}

/**
 * @param {number} seconds
 * @returns {?string} Such as "2 min", or null for less than five seconds,
 *   which a status line says in words of its own.
 */
function durationText(seconds) {
  if (seconds < 5) {
    return null;
  }
  if (seconds < 60) {
    return text("downloads-duration-seconds", { seconds: Math.round(seconds) });
  }
  const minutes = Math.round(seconds / 60);
  if (minutes < 60) {
    return text("downloads-duration-minutes", { minutes });
  }
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return rest
    ? text("downloads-duration-hours-minutes", { hours, minutes: rest })
    : text("downloads-duration-hours", { hours });
}

/**
 * @param {string} reason The start of a reason's three message ids.
 * @returns {{status: string, title: string, body: string}}
 */
function blocked(reason) {
  return {
    status: text(`${reason}-status`),
    title: text(`${reason}-title`),
    body: text(`${reason}-body`),
  };
}

/**
 * What a held-back or refused download's row and its review say, by the
 * reason it was held: the row's status, the review's title and its body.
 *
 * @param {object} download
 * @returns {{status: string, title: string, body: string, learnMore?:
 *   boolean}} `learnMore` where the review links the page that says how
 *   Sval knows.
 */
export function blockedText(download) {
  const verdicts = lazy.Downloads.Error;
  const { error } = download;
  if (error?.becauseBlockedByParentalControls) {
    return {
      ...blocked("downloads-blocked-parental"),
    };
  }
  if (error?.becauseBlockedByContentAnalysis) {
    if (error.reputationCheckVerdict === verdicts.BLOCK_VERDICT_MALWARE) {
      return {
        ...blocked("downloads-blocked-organization"),
      };
    }
    return {
      ...blocked("downloads-flagged-organization"),
    };
  }
  switch (error?.reputationCheckVerdict) {
    case verdicts.BLOCK_VERDICT_UNCOMMON:
      return {
        ...blocked("downloads-uncommon"),
      };
    case verdicts.BLOCK_VERDICT_POTENTIALLY_UNWANTED:
      return {
        ...blocked("downloads-unwanted"),
      };
    case verdicts.BLOCK_VERDICT_INSECURE:
      return {
        ...blocked("downloads-insecure"),
      };
    default:
      return {
        ...blocked("downloads-harmful"),
        learnMore: true,
      };
  }
}

/**
 * The status line a row shows for `download`.
 *
 * @param {object} download
 * @param {object} estimate The row's `{ seconds }`, the time left it last
 *   showed, which smooths the next one (`DownloadUtils.getTimeLeft`).
 * @returns {string}
 */
export function statusOf(download, estimate) {
  const state = stateOf(download);
  switch (state) {
    case "starting":
      return text("downloads-status-starting");
    case "downloading": {
      const total = download.hasProgress ? download.totalBytes : -1;
      const transfer = lazy.DownloadUtils.getTransferTotal(
        download.currentBytes,
        total
      );
      const speed = download.speed;
      const seconds =
        speed > 0 && total > 0 ? (total - download.currentBytes) / speed : -1;
      let time = null;
      const timed = seconds >= 0;
      if (timed) {
        // The text `getTimeLeft` gives is Firefox's wording; the seconds it
        // smooths to are what this row shows in its own.
        [, estimate.seconds] = lazy.DownloadUtils.getTimeLeft(
          seconds,
          estimate.seconds
        );
        time = durationText(estimate.seconds);
      }
      if (download.launchWhenSucceeded) {
        if (!timed) {
          return text("downloads-status-opens-when-done");
        }
        return time
          ? text("downloads-status-opens-in", { time })
          : text("downloads-status-opens-soon");
      }
      const rate =
        speed > 0 && Number.isFinite(speed)
          ? text("downloads-rate", { size: sizeText(speed) })
          : null;
      if (!timed) {
        return rate
          ? text("downloads-status-transfer-rate", { transfer, rate })
          : transfer;
      }
      const soon = time ? "" : "-soon";
      return rate
        ? text(`downloads-status-left${soon}-rate`, { time, rate })
        : text(`downloads-status-left${soon}`, { time });
    }
    case "paused": {
      const total = download.hasProgress ? download.totalBytes : -1;
      return text("downloads-status-paused", {
        transfer: lazy.DownloadUtils.getTransferTotal(
          download.currentBytes,
          total
        ),
      });
    }
    case "done": {
      const size =
        download.target.size === undefined
          ? ""
          : sizeText(download.target.size);
      const site = siteOf(download);
      if (size && site) {
        return text("downloads-status-done-size-site", { size, site });
      }
      if (size) {
        return size;
      }
      return site
        ? text("downloads-status-done-site", { site })
        : text("downloads-status-done");
    }
    case "missing":
      return text("downloads-status-missing");
    case "deleted":
      return text("downloads-status-deleted");
    case "failed":
      return text("downloads-status-failed");
    case "canceled":
      return text("downloads-status-canceled");
    default:
      return blockedText(download).status;
  }
}

/** Gives each row's parts ids of their own for its labels. */
let nextId = 0;

/**
 * The file's own icon, as the system draws it for the file's type, and
 * for the file itself once it exists, such as an app's.
 *
 * @param {object} download
 * @returns {string}
 */
function iconOf(download) {
  if (!download.target.path) {
    return "moz-icon://.unknown?size=32";
  }
  // `moz-icon` reads the file again only for a new address, and the
  // finished file's icon can differ from its type's.
  return `moz-icon://${download.target.path}?size=32${
    download.succeeded ? "&state=normal" : ""
  }`;
}

/**
 * The parts of one row, and what keeps them showing their download.
 */
export class DownloadRow {
  /**
   * @param {Document} doc
   * @param {object} download
   */
  constructor(doc, download) {
    this.download = download;
    /** The time left the status line last showed (`statusOf`). */
    this.estimate = { seconds: Infinity };
    const id = `sval-download-${nextId++}`;
    this.name = htmlElement(doc, "span", {
      id: `${id}-name`,
      className: "sval-download-name",
    });
    this.status = htmlElement(doc, "span", {
      id: `${id}-status`,
      className: "sval-download-status",
    });
    this.fromText = htmlElement(doc, "span", {
      id: `${id}-from`,
      className: "sval-downloads-from-description",
      hidden: true,
    });
    this.icon = htmlElement(doc, "img", {
      className: "sval-download-icon",
      alt: "",
    });
    this.line = htmlElement(
      doc,
      "span",
      { className: "sval-download-line" },
      this.status
    );
    this.main = htmlElement(
      doc,
      "div",
      {
        className: "sval-download-main",
        tabIndex: -1,
        draggable: true,
        attrs: {
          role: "button",
          "aria-labelledby": this.name.id,
          "aria-describedby": this.status.id,
        },
      },
      this.icon,
      htmlElement(
        doc,
        "span",
        { className: "sval-download-text" },
        this.name,
        this.line
      ),
      this.fromText
    );
    this.bar = htmlElement(doc, "span", {
      className: "sval-download-progress-bar",
    });
    this.progress = htmlElement(
      doc,
      "span",
      {
        className: "sval-download-progress",
        attrs: {
          role: "progressbar",
          "aria-labelledby": this.name.id,
          "aria-valuemin": "0",
          "aria-valuemax": "100",
        },
      },
      this.bar
    );
    this.action = htmlElement(doc, "button", {
      type: "button",
      className: "sval-download-action",
      tabIndex: -1,
    });
    this.remove = htmlElement(doc, "button", {
      type: "button",
      className: "sval-downloads-remove",
      tabIndex: -1,
    });
    this.el = htmlElement(
      doc,
      "div",
      { className: "sval-download", attrs: { role: "listitem" } },
      this.main,
      this.progress,
      this.action,
      this.remove
    );
    this.update();
  }

  /** Shows what the download is now. */
  update() {
    const { download } = this;
    const state = stateOf(download);
    if (this.el.dataset.state !== state) {
      this.el.dataset.state = state;
      // A finished download's file may have an icon of its own.
      this.icon.src = iconOf(download);
      this.estimate.seconds = Infinity;
    }
    const name = nameOf(download);
    if (this.name.textContent !== name) {
      this.name.textContent = name;
      this.name.title = name;
    }
    const status = statusOf(download, this.estimate);
    if (this.status.textContent !== status) {
      this.status.textContent = status;
    }
    this.el.toggleAttribute(
      "data-opens-when-done",
      !!download.launchWhenSucceeded
    );
    const main = MAIN_OF[state];
    this.main.dataset.command = main ?? "";
    if (main) {
      this.main.removeAttribute("aria-disabled");
    } else {
      this.main.setAttribute("aria-disabled", "true");
    }
    const running = ["starting", "downloading", "paused"].includes(state);
    this.progress.hidden = !running;
    if (running && download.hasProgress) {
      const value = String(Math.round(download.progress));
      this.progress.setAttribute("aria-valuenow", value);
      this.progress.removeAttribute("data-indeterminate");
      this.bar.style.width = `${download.progress}%`;
    } else {
      this.progress.removeAttribute("aria-valuenow");
      this.progress.toggleAttribute("data-indeterminate", running);
      this.bar.style.width = "";
    }
    const action = ACTIONS[ACTION_OF[state]];
    this.action.hidden = !action;
    if (action) {
      this.action.dataset.command = action.command;
      const label = text(action.label);
      this.action.title = label;
      this.action.setAttribute("aria-label", label);
    }
    this.remove.hidden = !REMOVABLE.has(state);
    const remove = text("downloads-remove-from-list");
    if (this.remove.title !== remove) {
      this.remove.title = remove;
      this.remove.setAttribute("aria-label", remove);
    }
  }

  /**
   * Says which Workspace the download is from, as a chip
   * (`SvalLauncherRows.chipElement`) at the start of its status line, or
   * nothing.
   *
   * @param {?object} from `SvalDownloadWorkspaces.labelOf`'s answer, or
   *   null for no label.
   */
  drawFrom(from) {
    this.line.querySelector(".sval-chip")?.remove();
    if (!from) {
      this.fromText.textContent = "";
      this.main.setAttribute("aria-describedby", this.status.id);
      return;
    }
    const chip = lazy.chipElement(this.el.ownerDocument, from.chip);
    chip.dataset.kind = from.kind;
    chip.title = from.description;
    this.line.prepend(chip);
    this.fromText.textContent = from.description;
    this.main.setAttribute(
      "aria-describedby",
      `${this.fromText.id} ${this.status.id}`
    );
  }
}

/**
 * Opens a finished download's file the way its type opens
 * (`Download.launch`), as a new tab for a file Sval shows itself.
 *
 * @param {object} download
 */
export function open(download) {
  lazy.DownloadsCommon.openDownload(download, { openWhere: "tab" });
}

/**
 * Shows the file, or the folder it is being saved in, in the system's file
 * manager.
 *
 * @param {object} download
 */
export function show(download) {
  lazy.DownloadsCommon.showDownloadedFile(
    new lazy.FileUtils.File(download.target.path)
  );
}

/**
 * Stops a download and deletes what it fetched.
 *
 * @param {object} download
 */
export function cancel(download) {
  // Cancelling first and removing the data after is the order
  // `Download.removePartialData` expects.
  download.cancel().catch(() => {});
  download
    .removePartialData()
    .catch(console.error)
    .finally(() => download.target.refresh());
}

/**
 * Pauses a download that is under way, keeping what it fetched.
 *
 * @param {object} download
 */
export function pause(download) {
  download.cancel().catch(() => {});
}

/**
 * Starts a paused download again from where it stopped.
 *
 * @param {object} download
 */
export function resume(download) {
  download.start().catch(() => {});
}

/**
 * Downloads a failed or cancelled file again: the same download for one of
 * this session, or a new one from its address for a record from history,
 * which asks where to save it, as a save does.
 *
 * @param {object} download
 * @param {Window} win
 */
export function retry(download, win) {
  if (download.start) {
    // A retry that fails shows as the download's own failure.
    download.start().catch(() => {});
    return;
  }
  win.DownloadURL(
    download.source.url,
    download.target.path ? PathUtils.filename(download.target.path) : null,
    win.document
  );
}

/**
 * @param {object} download
 * @returns {boolean} Whether `download` can pause: one under way from a
 *   server that lets it go on later (`Download.hasPartialData`).
 */
export function canPause(download) {
  return (
    stateOf(download) === "downloading" &&
    download.hasPartialData &&
    !download.error
  );
}

/**
 * @param {object} download
 * @returns {boolean} Whether the file, or the part of it saved so far, is
 *   on the disk.
 */
export function hasFile(download) {
  const { target } = download;
  return !download.deleted && !!(target.exists || target.partFileExists);
}

/**
 * @param {object} download
 * @returns {?nsIURI} The page the download was started from, if one is
 *   known.
 */
export function pageOf(download) {
  const referrer = download.source?.referrerInfo?.originalReferrer;
  return referrer && referrer.asciiSpec !== "about:blank" ? referrer : null;
}

/**
 * Deletes the file a download saved, or the part of it saved so far, and
 * keeps the row, which then says the file was deleted. With
 * `browser.download.clearHistoryOnDelete`, the row goes too, as
 * `DownloadsCommon.deleteDownloadFiles` reads it.
 *
 * @param {object} download
 */
export function deleteFile(download) {
  lazy.DownloadsCommon.deleteDownloadFiles(
    download,
    Services.prefs.getIntPref("browser.download.clearHistoryOnDelete", 0)
  ).catch(console.error);
}

/**
 * Lets a held-back download through, and opens its file when `opening`.
 *
 * @param {object} download
 * @param {boolean} opening
 */
export function allow(download, opening) {
  download
    .unblock()
    .then(() => opening && open(download))
    .catch(console.error);
}
