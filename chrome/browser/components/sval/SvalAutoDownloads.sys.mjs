/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Downloads Sval stops by the site's `automatic-download` permission, which
 * Gecko checks before each download (`nsExternalAppHandler::IsDownloadSpam`):
 * - Ask, the default: each click from the user lets the site start one
 *   download. The site's first download goes through, and a later one the
 *   site starts without a click is stopped.
 * - Allow: every download goes through.
 * - Block: every download from the site is stopped, clicks included.
 * The user chooses the permission on the site's page in Settings, where
 * `SitePermissions` offers it as Downloads. A stopped download is never
 * silent: Gecko reports it with the channel it came on
 * (`sval-automatic-download-stopped`), and the tab's window lists it in its
 * Downloads panel, one row for each site, opening the panel and marking the
 * Downloads button until the user answers, or the tabs it came from leave
 * the site or close. An agent's tab never reaches here: Gecko leaves its
 * downloads to the agent's own rules.
 *
 * The row of a site at Ask offers:
 * - Allow Once: downloads the stopped files, and nothing more.
 * - Always Allow: sets the site's permission to Allow, and downloads the
 *   stopped files.
 * - Don't Allow: drops the stopped files. The site stays at Ask, so its
 *   next download without a click is stopped again.
 * - Never Allow: sets the site's permission to Block, and drops the
 *   stopped files.
 * - Site Settings: opens the site's page in Settings.
 *
 * The row of a site set to Block offers Allow Once, which leaves the site
 * at Block, and Site Settings.
 *
 * A private window's answer is its private session's alone: the page's own
 * principal carries the session, and Always Allow there lasts only as long
 * as the session.
 */

import {
  addressForURI,
  siteForURI,
} from "moz-src:///browser/components/sval/SvalSite.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  NetUtil: "resource://gre/modules/NetUtil.sys.mjs",
  SvalDownloadsButton:
    "moz-src:///browser/components/sval/SvalDownloadsButton.sys.mjs",
  SvalDownloadsPanel:
    "moz-src:///browser/components/sval/SvalDownloadsPanel.sys.mjs",
  SvalProtectionButton:
    "moz-src:///browser/components/sval/SvalProtectionButton.sys.mjs",
});

export const STOPPED_TOPIC = "sval-automatic-download-stopped";
export const AUTOMATIC_DOWNLOAD = "automatic-download";

/**
 * window -> site -> the downloads the site started on its own in the
 * window's tabs and Sval stopped: `{site, principal, blocked, tabs}`, `tabs`
 * a Map of each tab's browser to what starts its files again.
 *
 * @type {WeakMap<Window, Map<string, object>>}
 */
const stoppedIn = new WeakMap();

/** @type {WeakMap<Window, Set<Function>>} Who is told of a window's rows. */
const watchers = new WeakMap();

let started = false;

/**
 * @param {Window} win
 * @returns {Map<string, object>}
 */
function sitesOf(win) {
  let sites = stoppedIn.get(win);
  if (!sites) {
    sites = new Map();
    stoppedIn.set(win, sites);
  }
  return sites;
}

/**
 * Tells the window's panel and Downloads button its stopped downloads
 * changed.
 *
 * @param {Window} win
 */
function changed(win) {
  for (const watch of watchers.get(win) ?? []) {
    watch();
  }
  lazy.SvalDownloadsButton.stoppedChanged(win, !!sitesOf(win).size);
}

/**
 * @param {nsIChannel} channel
 * @returns {string} The file's name as the site gave it, or the last part
 *   of its address.
 */
function fileNameOf(channel) {
  try {
    if (channel.contentDispositionFilename) {
      return channel.contentDispositionFilename;
    }
  } catch {}
  const name = channel.URI.QueryInterface(Ci.nsIURL).fileName;
  return name ? decodeURIComponent(name) : "download";
}

/**
 * Notes a download Gecko stopped, lists it in the tab's window's Downloads
 * panel, and opens the panel there.
 *
 * @param {nsIChannel} channel
 * @param {string} why "ask" or "block": the site's permission.
 */
function onStopped(channel, why) {
  channel.QueryInterface(Ci.nsIChannel);
  const { loadInfo } = channel;
  const top = loadInfo.browsingContext?.top;
  const browser = top?.embedderElement;
  const win = top?.topChromeWindow;
  if (
    !lazy.SvalTabBrowser.of(win) ||
    !lazy.SvalTabBrowser.of(win).browsers.includes(browser)
  ) {
    return;
  }
  const principal = loadInfo.triggeringPrincipal;
  const site = siteForURI(principal.URI) ?? principal.host;
  let referrerInfo = null;
  if (channel instanceof Ci.nsIHttpChannel) {
    referrerInfo = channel.referrerInfo;
  }
  const file = {
    url: channel.URI.spec,
    name: fileNameOf(channel),
    attachment: isAttachment(channel),
    referrerInfo,
    cookieJarSettings: loadInfo.cookieJarSettings,
    browsingContextId: top.id,
    principal,
  };
  const sites = sitesOf(win);
  let entry = sites.get(site);
  const added = !entry;
  if (added) {
    entry = { site, blocked: false, tabs: new Map() };
    sites.set(site, entry);
  }
  // A row gathers every address of the site, and one of them set to Block
  // makes it a Block row, so it never offers Always Allow for that address.
  entry.blocked ||= why === "block";
  entry.tabs.set(browser, [...(entry.tabs.get(browser) ?? []), file]);
  changed(win);
  // The user is to decide: the panel opens for it as for a download that
  // starts, holding its rows for a moment (`SvalDownloadsPanel`). Only a
  // new row opens it, so a site that keeps starting downloads can't keep
  // the panel's hold on the keyboard.
  if (added) {
    lazy.SvalDownloadsPanel.open(win);
  }
}

/**
 * Sets `entry`'s site to `action` on each address its stopped files came
 * from, which is where Gecko reads it (`nsExternalAppHandler::IsDownloadSpam`).
 * In a private window it holds for the private session alone.
 *
 * @param {object} entry
 * @param {number} action
 */
function setOnEveryOrigin(entry, action) {
  const principals = new Map();
  for (const files of entry.tabs.values()) {
    for (const { principal } of files) {
      principals.set(principal.origin, principal);
    }
  }
  for (const principal of principals.values()) {
    Services.perms.addFromPrincipal(
      principal,
      AUTOMATIC_DOWNLOAD,
      action,
      principal.privateBrowsingId > 0
        ? Services.perms.EXPIRE_SESSION
        : Services.perms.EXPIRE_NEVER
    );
  }
}

/**
 * @param {nsIChannel} channel
 * @returns {boolean} Whether the channel's file comes as an attachment: by
 *   its header, or by the link's `download` attribute, which the docshell
 *   sets as the channel's disposition.
 */
function isAttachment(channel) {
  try {
    return channel.contentDisposition === Ci.nsIChannel.DISPOSITION_ATTACHMENT;
  } catch {
    // No disposition at all: the channel throws `NS_ERROR_NOT_AVAILABLE`.
    return false;
  }
}

/**
 * Downloads a stopped file again, as the site asked for it, once the user
 * has allowed it: from its address, with the page's principal, cookies and
 * referrer, handed to Gecko's helper app service as a download the user
 * clicked is. That service files it under the tab, so it joins the tab's
 * Workspace (`SvalDownloadWorkspaces`), and asks where to save it or saves
 * it in the downloads folder as the user's setting says
 * (`browser.download.useDownloadDir`, read by `HelperAppDlg`).
 *
 * @param {object} file
 */
function downloadAgain(file) {
  const context = BrowsingContext.get(file.browsingContextId);
  if (!context) {
    return;
  }
  const channel = lazy.NetUtil.newChannel({
    uri: file.url,
    loadingPrincipal: file.principal,
    contentPolicyType: Ci.nsIContentPolicy.TYPE_SAVEAS_DOWNLOAD,
    securityFlags: Ci.nsILoadInfo.SEC_ALLOW_CROSS_ORIGIN_INHERITS_SEC_CONTEXT,
  });
  // The user's press on the row's button is the gesture the site's own
  // download lacked, so Gecko's check of the site's permission passes it,
  // under Block too (`nsExternalAppHandler::IsDownloadSpam`).
  channel.loadInfo.hasValidUserGestureActivation = true;
  channel.loadInfo.cookieJarSettings = file.cookieJarSettings;
  if (file.attachment) {
    channel.contentDisposition = Ci.nsIChannel.DISPOSITION_ATTACHMENT;
    channel.contentDispositionFilename = file.name;
  }
  if (channel instanceof Ci.nsIPrivateBrowsingChannel) {
    channel.setPrivate(file.principal.privateBrowsingId > 0);
  }
  if (file.referrerInfo && channel instanceof Ci.nsIHttpChannel) {
    channel.referrerInfo = file.referrerInfo;
  }
  channel.loadFlags |= Ci.nsIChannel.LOAD_CALL_CONTENT_SNIFFERS;
  let handler = null;
  channel.asyncOpen({
    onStartRequest(request) {
      if (!Components.isSuccessCode(request.status)) {
        SvalLog.warn(
          `downloads: one the user allowed did not start: ${ChromeUtils.getXPCOMErrorName(request.status)}`
        );
        return;
      }
      handler = Cc["@mozilla.org/uriloader/external-helper-app-service;1"]
        .getService(Ci.nsIExternalHelperAppService)
        .createListener(channel.contentType, channel, context, false);
      handler.onStartRequest(request);
    },
    onDataAvailable(request, stream, offset, count) {
      handler?.onDataAvailable(request, stream, offset, count);
    },
    onStopRequest(request, status) {
      handler?.onStopRequest(request, status);
    },
  });
}

/**
 * Takes the site's row out of `win`'s panel, and gives what it held.
 *
 * @param {Window} win
 * @param {string} site
 * @returns {?object}
 */
function take(win, site) {
  const sites = sitesOf(win);
  const entry = sites.get(site);
  if (entry) {
    sites.delete(site);
    changed(win);
  }
  return entry ?? null;
}

/**
 * The tab left its site, or closed: the files it started leave its
 * window's row, which goes once no tab has any.
 *
 * @param {Window} win
 * @param {Element} browser
 * @param {?string} site The site it shows now, null once closed.
 */
function leftSite(win, browser, site) {
  let changes = false;
  const sites = sitesOf(win);
  for (const [name, entry] of sites) {
    if (name !== site && entry.tabs.delete(browser)) {
      changes = true;
      if (!entry.tabs.size) {
        sites.delete(name);
      }
    }
  }
  if (changes) {
    changed(win);
  }
}

export const SvalAutoDownloads = {
  /** Follows the downloads Gecko stops, once per session. */
  start() {
    if (started) {
      return;
    }
    started = true;
    Services.obs.addObserver(
      (subject, topic, data) => onStopped(subject, data),
      STOPPED_TOPIC
    );
  },

  /**
   * Follows `win`'s tabs, whose stopped files end as a tab leaves its
   * site or closes.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    this.start();
    const listener = {
      onLocationChange(browser, webProgress, request, location, flags) {
        if (
          !webProgress?.isTopLevel ||
          flags & Ci.nsIWebProgressListener.LOCATION_CHANGE_SAME_DOCUMENT
        ) {
          return;
        }
        leftSite(win, browser, siteForURI(location));
      },
    };
    lazy.SvalTabBrowser.of(win).addTabsProgressListener(listener);
    const onClose = event => leftSite(win, event.target.linkedBrowser, null);
    lazy.SvalTabBrowser.of(win).tabContainer.addEventListener(
      "TabClose",
      onClose
    );
    win.addEventListener(
      "unload",
      () => {
        lazy.SvalTabBrowser.of(win).removeTabsProgressListener(listener);
        lazy.SvalTabBrowser.of(win).tabContainer.removeEventListener(
          "TabClose",
          onClose
        );
      },
      { once: true }
    );
  },

  /**
   * @param {Window} win
   * @returns {Array<{site: string, blocked: boolean}>} The sites whose
   *   downloads Sval stopped in `win`, newest last.
   */
  stopped(win) {
    return [...sitesOf(win).values()].map(entry => ({
      site: entry.site,
      blocked: entry.blocked,
    }));
  },

  /**
   * Calls `onChange` whenever `win`'s stopped downloads change.
   *
   * @param {Window} win
   * @param {Function} onChange
   */
  watch(win, onChange) {
    let set = watchers.get(win);
    if (!set) {
      set = new Set();
      watchers.set(win, set);
    }
    set.add(onChange);
  },

  /**
   * Allow Once: downloads the site's stopped files. The site's permission
   * stays as it was.
   *
   * @param {Window} win
   * @param {string} site
   */
  allowOnce(win, site) {
    const entry = take(win, site);
    for (const files of entry?.tabs.values() ?? []) {
      for (const file of files) {
        downloadAgain(file);
      }
    }
  },

  /**
   * Always Allow: the site's permission becomes Allow, and its stopped
   * files download.
   *
   * @param {Window} win
   * @param {string} site
   */
  allowAlways(win, site) {
    const entry = take(win, site);
    if (!entry) {
      return;
    }
    setOnEveryOrigin(entry, Services.perms.ALLOW_ACTION);
    for (const files of entry.tabs.values()) {
      for (const file of files) {
        downloadAgain(file);
      }
    }
  },

  /**
   * Don't Allow: drops the site's stopped files.
   *
   * @param {Window} win
   * @param {string} site
   */
  dontAllow(win, site) {
    take(win, site);
  },

  /**
   * Never Allow: the site's permission becomes Block, and its stopped files
   * are dropped.
   *
   * @param {Window} win
   * @param {string} site
   */
  neverAllow(win, site) {
    const entry = take(win, site);
    if (entry) {
      setOnEveryOrigin(entry, Services.perms.DENY_ACTION);
    }
  },

  /**
   * Site Settings: opens the site's page in Settings at its permissions.
   * The page shows one address's permissions at a time, so it opens at the
   * address the row's files came from, or at the whole site for a row that
   * gathers more than one address. The row stays until it is answered.
   *
   * @param {Window} win
   * @param {string} site
   */
  openSettings(win, site) {
    const addresses = new Set();
    for (const files of sitesOf(win).get(site)?.tabs.values() ?? []) {
      for (const { principal } of files) {
        addresses.add(addressForURI(principal.URI));
      }
    }
    const [address] = addresses.size === 1 ? addresses : [];
    lazy.SvalProtectionButton.forWindow(win)?.manageSite(site, {
      section: "permissions",
      address: address ?? undefined,
    });
  },
};
