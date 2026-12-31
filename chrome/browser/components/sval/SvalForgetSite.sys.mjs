/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Forget this site (site page spec §2): what Sval and Firefox hold for a
 * site, counted part by part for the confirm, and all of it forgotten.
 *
 * Firefox's parts go through `Services.clearData` with Forget About This
 * Site's flags, in every jar. Sval's are its stored choices, its My filters
 * lines, its Favorites and pins and its archived tabs, each the site's own
 * and those of every host under it. The choices are the site's rules, its site
 * styles, the link rules that name it and the allowed domains of it. The
 * rules paired agents hold for the site go with its permissions. A private
 * window's own state is none of
 * these: Forget is never offered there (spec §5).
 */

import { htmlElement } from "moz-src:///browser/components/sval/SvalDom.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/site.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  DownloadHistory: "resource://gre/modules/DownloadHistory.sys.mjs",
  DownloadUtils: "resource://gre/modules/DownloadUtils.sys.mjs",
  FROM_PROPERTY:
    "moz-src:///browser/components/sval/SvalDownloadWorkspaces.sys.mjs",
  Downloads: "resource://gre/modules/Downloads.sys.mjs",
  PlacesUtils: "resource://gre/modules/PlacesUtils.sys.mjs",
  SvalAgents: "moz-src:///browser/components/sval/SvalAgents.sys.mjs",
  SvalArchive: "moz-src:///browser/components/sval/SvalArchive.sys.mjs",
  SvalBackups: "moz-src:///browser/components/sval/SvalBackups.sys.mjs",
  SvalBlocking: "moz-src:///browser/components/sval/SvalBlocking.sys.mjs",
  SvalFavoritesStore:
    "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs",
  SvalLinkRules: "moz-src:///browser/components/sval/SvalLinkRules.sys.mjs",
  SvalSiteChoices: "moz-src:///browser/components/sval/SvalSiteChoices.sys.mjs",
  SvalSiteData: "moz-src:///browser/components/sval/SvalSiteData.sys.mjs",
  SvalSiteProtections:
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
  APPLIED_PERMISSIONS:
    "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs",
  forgetSite: "moz-src:///browser/components/sval/SvalElementRules.sys.mjs",
  permissionCount:
    "moz-src:///browser/components/sval/SvalSitePermissionList.sys.mjs",
  scopeOfName: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  siteOf: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  siteOfEntry: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  siteOrigins: "moz-src:///browser/components/sval/SvalSite.sys.mjs",
  openSvalDialog: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
  openSvalDialogPage: "moz-src:///browser/components/sval/SvalDialog.sys.mjs",
});

/**
 * The parts Forget clears, in the confirm's order (design 8a): the synced
 * ones first, then this device's.
 */
export const PARTS = Object.freeze([
  "choices",
  "exceptions",
  "hiddenLines",
  "favorites",
  "archive",
  "history",
  "downloads",
  "data",
  "caches",
  "permissions",
  "certExceptions",
]);

/**
 * The `nsIClearDataService` flags of each part Firefox clears. "data" is
 * the rest of `CLEAR_FORGET_ABOUT_SITE`, so the parts together are that
 * flag, and a failed flag names its part.
 *
 * @returns {Map<string, number>}
 */
function clearFlags() {
  const CD = Ci.nsIClearDataService;
  const flags = new Map([
    ["history", CD.CLEAR_HISTORY],
    ["downloads", CD.CLEAR_DOWNLOADS],
    ["caches", CD.CLEAR_ALL_CACHES],
    ["permissions", CD.CLEAR_PERMISSIONS],
    ["certExceptions", CD.CLEAR_CERT_EXCEPTIONS],
  ]);
  let named = 0;
  for (const flag of flags.values()) {
    named |= flag;
  }
  flags.set("data", CD.CLEAR_FORGET_ABOUT_SITE & ~named);
  return flags;
}

/**
 * @param {string} site
 * @returns {object[]} The favorite rows, pins among them, whose address is
 *   of the site.
 */
function favoritesOf(site) {
  return (lazy.SvalFavoritesStore.instance?.all() ?? []).filter(
    row => row.kind === "favorite" && lazy.siteOf(row.url) === site
  );
}

/**
 * @param {string} site
 * @returns {(entry: object) => boolean} Whether an Archive entry is a tab of
 *   the site.
 */
function archivedOf(site) {
  return entry => lazy.siteOf(entry.url) === site;
}

/**
 * @returns {?SvalArchive} The Archive once its entries can be listed, which
 *   is once this device's sync key is settled.
 */
function archive() {
  const instance = lazy.SvalArchive.instance;
  return instance?.ready ? instance : null;
}

/**
 * @param {string} site
 * @returns {Promise<number>} The archived tabs of the site.
 */
async function countArchived(site) {
  const entries = (await archive()?.entries()) ?? [];
  return entries.filter(archivedOf(site)).length;
}

/**
 * @param {string} site
 * @returns {boolean} Whether the site is a host that is itself a public
 *   suffix, such as `github.io`. Each name under it is another site, so its
 *   history is its own host's alone.
 */
function isSuffixSite(site) {
  return !!lazy.siteOfEntry(site).suffix;
}

/**
 * @param {string} site
 * @returns {Promise<number>} The visits `clearData` removes: those to the
 *   site's pages, its subdomains' included, as `History.removeByFilter`
 *   matches a `.host` filter, or those to the one host of a site that is a
 *   public suffix, as it matches a `host` one.
 */
async function countVisits(site) {
  const [uri] = lazy.siteOrigins(site, ["https"]);
  if (!uri) {
    return 0;
  }
  const revHost = lazy.PlacesUtils.getReversedHost(uri).slice(0, -1);
  const hosts = isSuffixSite(site)
    ? "h.rev_host = :revHost || '.'"
    : "h.rev_host BETWEEN :revHost || '.' AND :revHost || '/'";
  const db = await lazy.PlacesUtils.promiseDBConnection();
  const rows = await db.executeCached(
    `SELECT count(*) AS visits FROM moz_historyvisits v
     JOIN moz_places h ON h.id = v.place_id
     WHERE ${hosts}`,
    { revHost }
  );
  return rows[0].getResultByName("visits");
}

/**
 * @param {object} download
 * @param {string} site
 * @returns {boolean} Whether Forget removes the download: one of the site's
 *   that `DownloadList.removeFinished` takes, which leaves one in progress.
 *   A download is each site's it came from (`FROM_PROPERTY`), and its own
 *   address's.
 */
function forgets(download, site) {
  const origins = download._unknownProperties?.[lazy.FROM_PROPERTY] ?? [];
  return (
    download.stopped &&
    (!download.hasPartialData || !!download.error) &&
    [download.source.url, ...origins].some(url => lazy.siteOf(url) === site)
  );
}

/**
 * @param {string} site
 * @returns {Promise<object[]>} The site's downloads Forget removes outside
 *   private windows: this session's, and the records history keeps of
 *   earlier ones (`DownloadHistory.getList`).
 */
async function siteDownloads(site) {
  const list = await lazy.DownloadHistory.getList();
  return (await list.getAll()).filter(download => forgets(download, site));
}

/**
 * @param {string} site
 * @returns {Promise<number>} The site's downloads Forget removes, outside
 *   private windows.
 */
async function countDownloads(site) {
  return (await siteDownloads(site)).length;
}

/**
 * Removes the site's downloads as `DownloadList.removeFinished` does, with
 * their records in history, and settles once they are gone.
 * `DownloadsCleaner.deleteBySite` starts that removal without waiting for
 * it, so the clear's callback comes before the list has changed.
 * `DownloadList.remove` ignores a download already gone.
 *
 * @param {string} site
 * @returns {Promise<void>}
 */
async function removeDownloads(site) {
  const records = (await siteDownloads(site)).map(
    lazy.DownloadHistory.historyUrlOf
  );
  if (records.length) {
    await lazy.PlacesUtils.history.remove([...new Set(records)]);
  }
  const list = await lazy.Downloads.getList(lazy.Downloads.ALL);
  for (const download of (await list.getAll()).filter(d => forgets(d, site))) {
    await list.remove(download);
    const sameFile = (await list.getAll()).some(
      other => other.target.path == download.target.path && !other.error
    );
    await download.finalize(!sameFile);
  }
}

/**
 * @param {string} site
 * @returns {number} The certificate exceptions for the site's hosts outside
 *   private windows.
 */
function countCertExceptions(site) {
  const service = Cc["@mozilla.org/security/certoverride;1"].getService(
    Ci.nsICertOverrideService
  );
  return service.getOverrides().filter(override => {
    if (override.originAttributes.privateBrowsingId) {
      return false;
    }
    const [uri] = lazy.siteOrigins(override.asciiHost, ["https"]);
    return !!uri && lazy.siteOf(uri.spec) === site;
  }).length;
}

/**
 * @param {string} site
 * @param {number} flags
 * @returns {Promise<number>} The flags that failed to clear.
 */
async function clearData(site, flags) {
  // `HistoryCleaner.deleteBySite` removes the visits of every host under the
  // site, and the hosts under a public suffix are other sites.
  // `HistoryCleaner.deleteByPrincipal` removes those of the principal's host
  // alone.
  const [uri] = lazy.siteOrigins(site, ["https"]);
  const history =
    uri && isSuffixSite(site)
      ? flags & Ci.nsIClearDataService.CLEAR_HISTORY
      : 0;
  const left = await Promise.all([
    new Promise(resolve => {
      Services.clearData.deleteDataFromSite(
        Services.eTLD.getSchemelessSiteFromHost(site),
        {},
        true,
        flags & ~history,
        resolve
      );
    }),
    history &&
      new Promise(resolve => {
        Services.clearData.deleteDataFromPrincipal(
          Services.scriptSecurityManager.createContentPrincipal(uri, {}),
          true,
          history,
          resolve
        );
      }),
  ]);
  return left[0] | left[1];
}

/**
 * @param {string} site
 * @param {Iterable<string>} names Sites and hosts a store holds rules for.
 * @returns {string[]} The site, and each of `names` that is a host grouped
 *   under it.
 */
function scopesOf(site, names) {
  const scopes = new Set([site]);
  for (const name of names) {
    if (lazy.scopeOfName(name)?.site === site) {
      scopes.add(name);
    }
  }
  return [...scopes];
}

/**
 * The stores the `choices` part forgets whole (`SvalSiteChoices`). A site's
 * protections are not among them: the part leaves their fingerprinting
 * exceptions, which are the `exceptions` part.
 *
 * @returns {object[]}
 */
function wholeChoices() {
  return lazy.SvalSiteChoices.CHOICES.filter(
    choice => choice.forget === "choices" && choice.id !== "protections"
  );
}

/**
 * @param {string} site
 * @returns {Promise<Array<{agentId: string, name: string}>>} Each paired
 *   agent's rules for the site and its hosts, by the name the rule is under.
 */
async function agentRulesOf(site) {
  const held = await lazy.SvalAgents.withStore(store =>
    store.agents().flatMap(({ agentId }) => {
      const names = store.ruledSites(agentId);
      return scopesOf(site, names)
        .filter(name => names.includes(name))
        .map(name => ({ agentId, name }));
    })
  );
  return held ?? [];
}

/**
 * @param {object} rule A link rule.
 * @param {string} site
 * @returns {boolean} Whether the rule is for the site or a host under it. A
 *   rule for text an address contains names no site.
 */
function namesSite(rule, site) {
  return (
    rule.kind === lazy.SvalLinkRules.SITE &&
    lazy.scopeOfName(rule.value)?.site === site
  );
}

/**
 * @param {string} site
 * @returns {string[]} The allowed domains that are the site or under it.
 */
function allowedDomainsOf(site) {
  return lazy.SvalBlocking.allowedDomains().filter(
    domain => lazy.scopeOfName(domain)?.site === site
  );
}

/**
 * Sval's own parts, each forgetting the share of one store held by the site
 * and its hosts.
 */
const SVAL_PARTS = {
  choices(site) {
    const protections = lazy.SvalSiteProtections;
    for (const name of scopesOf(site, protections.rules().keys())) {
      const { exceptions } = protections.ruleFor(name);
      protections.setRule(name, exceptions ? { exceptions } : null);
    }
    const names = scopesOf(site, lazy.SvalSiteChoices.read().names());
    for (const { id } of wholeChoices()) {
      for (const name of names) {
        lazy.SvalSiteChoices.clear(id, name);
      }
    }
    const linkRules = lazy.SvalLinkRules.rules();
    const kept = linkRules.filter(rule => !namesSite(rule, site));
    if (kept.length < linkRules.length) {
      lazy.SvalLinkRules.setRules(kept);
    }
    for (const domain of allowedDomainsOf(site)) {
      lazy.SvalBlocking.removeAllowedDomain(domain);
    }
  },

  exceptions(site) {
    const protections = lazy.SvalSiteProtections;
    for (const name of scopesOf(site, protections.rules().keys())) {
      const { exceptions, ...rest } = protections.ruleFor(name);
      if (exceptions) {
        protections.setRule(name, Object.keys(rest).length ? rest : null);
      }
    }
  },

  hiddenLines(site) {
    const { text: filters, removed } = lazy.forgetSite(
      lazy.SvalBlocking.myFilters,
      site
    );
    if (removed) {
      lazy.SvalBlocking.setMyFilters(filters);
    }
  },

  async archive(site) {
    await archive()?.forget(archivedOf(site));
  },

  // Paired agents' rules are this device's alone, as Gecko's permissions are.
  async permissions(site) {
    await lazy.SvalAgents.withStore(async store => {
      for (const { agentId } of store.agents()) {
        const names = store.ruledSites(agentId);
        for (const name of scopesOf(site, names)) {
          await store.removeSite(agentId, name);
        }
      }
    });
  },

  async favorites(site) {
    const store = lazy.SvalFavoritesStore.instance;
    if (!store) {
      return;
    }
    await store.whenReady();
    let failed = null;
    for (const row of favoritesOf(site)) {
      try {
        await store.delete(row.guid, { undoable: false });
      } catch (err) {
        failed = err;
      }
    }
    if (failed) {
      throw failed;
    }
  },
};

/** The message that names each part. */
const LABEL_IDS = {
  choices: "site-forget-part-choices",
  exceptions: "site-forget-part-exceptions",
  hiddenLines: "site-forget-part-hidden-lines",
  favorites: "site-forget-part-favorites",
  archive: "site-forget-part-archive",
  history: "site-forget-part-history",
  downloads: "site-forget-part-downloads",
  data: "site-forget-part-data",
  caches: "site-forget-part-caches",
  permissions: "site-forget-part-permissions",
  certExceptions: "site-forget-part-cert-exceptions",
};

/**
 * What the confirm and a failed Forget call each part, read from the Fluent
 * file each time a part's label is read.
 */
export const LABELS = Object.freeze(
  Object.defineProperties(
    {},
    Object.fromEntries(
      Object.entries(LABEL_IDS).map(([part, id]) => [
        part,
        { enumerable: true, get: () => text(id) },
      ])
    )
  )
);

/**
 * The parts Forget removes from every device, through sync. History goes
 * as each page's visits do (history-sync spec §4.2).
 */
export const SYNCED_PARTS = new Set([
  "choices",
  "exceptions",
  "hiddenLines",
  "favorites",
  "archive",
  "history",
]);

/**
 * @returns {string} Why a part was not forgotten: {@link SvalForgetSite.retry}
 *   puts every failure down to the disk.
 */
export function failedReason() {
  return text("site-forget-failed-reason");
}

/** The page the confirm shows in outside Settings. */
const CONFIRM_URL = "chrome://browser/content/sval/forget-site.xhtml";

/**
 * A part's figure in the confirm.
 *
 * @param {string} part From `PARTS`.
 * @param {object} counts From `countsFor`.
 * @param {boolean} [waiting] Whether stored data is still being read.
 * @returns {?string} Null for a part holding nothing, "" for Caches, which
 *   have no size of their own and are listed when the site stores data, and
 *   the message `site-forget-counting` for a part still being counted.
 */
export function figureOf(part, counts, waiting = false) {
  const n = counts[part];
  switch (part) {
    case "history":
      return n ? text("site-forget-visits", { count: n }) : null;
    case "data": {
      if (waiting || counts.dataJars === null) {
        return text("site-forget-counting");
      }
      if (!counts.dataJars) {
        return null;
      }
      // A jar with cookies and no stored data has no size to show.
      if (!counts.dataBytes) {
        return text("site-forget-cookies-only");
      }
      const [size, unit] = lazy.DownloadUtils.convertByteUnits(
        counts.dataBytes
      );
      return text("site-forget-size", { size, unit });
    }
    case "caches":
      if (waiting || counts.dataBytes === null) {
        return text("site-forget-counting");
      }
      return counts.dataBytes ? "" : null;
    default:
      return n ? String(n) : null;
  }
}

/**
 * The title of the note naming the parts a Forget left.
 *
 * @param {string} site
 * @param {number} n How many parts failed.
 * @returns {string}
 */
export function notForgottenTitle(site, n) {
  return text("site-forget-failed-title", { site, count: n });
}

/**
 * The hosts under `site` holding a choice of their own in any store the
 * site page's scoped cards read, by name. Forget takes their choices with
 * the site's.
 *
 * @param {string} site
 * @param {?number} [session] A private session's, or null for the profile's.
 * @returns {string[]}
 */
export function hostsWithChoices(site, session = null) {
  return [...lazy.SvalSiteChoices.read(session, { scoped: true }).names()]
    .filter(name => name !== site && lazy.siteOfEntry(name).site === site)
    .sort();
}

/**
 * Draws the confirm's list in its well, in two groups, and its foot line,
 * with its answer unavailable while stored data is still being counted.
 * Drawn in place, so focus in the dialog stays where it is.
 *
 * @param {object} view As {@link SvalForgetSite.confirm} makes it.
 */
function drawConfirm(view) {
  const { counts, details, site } = view;
  if (!details) {
    return;
  }
  const doc = details.ownerDocument;
  const waiting = view.waiting(view);
  const counting = text("site-forget-counting");
  const groups = [
    ["every", text("site-forget-on-every-device"), []],
    ["this", text("site-forget-on-this-device"), []],
  ];
  for (const part of PARTS) {
    const figure = figureOf(part, counts, waiting);
    if (figure === null) {
      continue;
    }
    groups[SYNCED_PARTS.has(part) ? 0 : 1][2].push(
      htmlElement(
        doc,
        "sval-row",
        { className: "sval-forget-row", dataset: { part } },
        htmlElement(
          doc,
          "span",
          { className: "sval-forget-part" },
          LABELS[part]
        ),
        htmlElement(
          doc,
          "span",
          {
            className: "sval-forget-count",
            dataset: { counting: String(figure === counting) },
          },
          figure
        )
      )
    );
  }
  // Forget takes the choices of the site's hosts with its own, which the
  // synced parts count, and names them.
  if (view.hosts.length) {
    groups[0][2].push(
      htmlElement(
        doc,
        "sval-row",
        {
          className: "sval-forget-row",
          dataset: { part: "hosts" },
          title: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
            type: "unit",
            style: "short",
          }).format(view.hosts),
        },
        htmlElement(
          doc,
          "span",
          { className: "sval-forget-part" },
          text("site-forget-part-hosts", { site })
        ),
        htmlElement(
          doc,
          "span",
          { className: "sval-forget-count" },
          text("site-forget-hosts", { count: view.hosts.length })
        )
      )
    );
  }
  const lists = groups
    .filter(([, , rows]) => rows.length)
    .map(([device, head, rows]) =>
      htmlElement(
        doc,
        "div",
        { className: "sval-forget-group", dataset: { device } },
        htmlElement(
          doc,
          "p",
          {
            className: "sval-eyebrow sval-forget-subhead",
            id: `sval-forget-${device}`,
          },
          head
        ),
        htmlElement(
          doc,
          "sval-list",
          {
            className: "sval-forget-rows",
            ariaLabelledby: `sval-forget-${device}`,
          },
          ...rows
        )
      )
    );
  // A visit another device has not published yet is out of the forgetting
  // device's reach, as it is out of a clear's.
  const unsynced = !!counts.history;
  details.replaceChildren(
    ...lists,
    htmlElement(
      doc,
      "p",
      { className: "sval-forget-foot", dataset: { unsynced } },
      text(unsynced ? "site-forget-foot-unsynced" : "site-forget-foot", {
        site,
      })
    )
  );
  if (waiting) {
    view.ok?.setAttribute("aria-disabled", "true");
  } else {
    view.ok?.removeAttribute("aria-disabled");
  }
}

/**
 * Shows the confirm in `win`'s modal box (`forget-site.xhtml`), as Sval's
 * dialogs show (`openSvalDialogPage`).
 *
 * @param {Window} win A browser window.
 * @param {object} spec The confirm's words and its `hold`.
 * @returns {Promise<{answer: Promise<boolean>, details: Element,
 *   ok: Element}>} once the page shows.
 */
function askInWindow(win, spec) {
  return new Promise(resolve => {
    const args = {
      ...spec,
      result: null,
      shown: shown => resolve({ answer, ...shown }),
    };
    const answer = Promise.resolve(
      lazy.openSvalDialogPage(win, CONFIRM_URL, args)
    ).then(() => args.result === "ok");
    // A window with no modal box has nowhere to ask.
    answer.then(() => resolve({ answer, details: null, ok: null }));
  });
}

/**
 * Forgets the site from a window outside Settings, and names any part left
 * in Sval's dialog, which offers to try those again.
 *
 * @param {Window} win A browser window.
 * @param {string} site
 * @param {string[]} parts
 * @param {object} counts From `countsFor`, for the figures.
 */
async function forgetFromWindow(win, site, parts, counts) {
  let failed;
  try {
    ({ failed } = await SvalForgetSite.retry(site, parts));
  } catch (err) {
    SvalLog.warn(`forgetting a site failed: ${SvalLog.errorName(err)}`);
    failed = parts.map(part => ({ part, reason: "disk" }));
  }
  if (!failed.length) {
    return;
  }
  const answer = await lazy.openSvalDialog(win, {
    icon: "critical",
    tone: "danger",
    state: "forget-failed",
    title: notForgottenTitle(site, failed.length),
    body: failedReason(),
    details: failed.map(({ part }) => [
      LABELS[part],
      figureOf(part, counts) || "",
    ]),
    primary: text("site-forget-try-again"),
  });
  if (answer.ok) {
    await forgetFromWindow(
      win,
      site,
      failed.map(({ part }) => part),
      counts
    );
  }
}

export const SvalForgetSite = {
  PARTS,

  /**
   * Forget this site's confirm (site page spec §2, design 8a): what Forget
   * clears for the site, part by part, on every device and on this one,
   * and on a yes, the forgetting. Its answer waits while stored data is
   * still being counted, so Forget never runs on figures it does not have.
   *
   * Settings' site page shows it in the page and keeps the counts current
   * itself, through the options. Anywhere else it shows in the window's
   * modal box, after reading stored data, and names any part left in a
   * dialog of its own.
   *
   * @param {Window} win The window it is asked in.
   * @param {string} site As `siteOf` cuts one.
   * @param {object} [options]
   * @param {() => Promise<?object>} [options.count] The counts, or null to
   *   ask nothing.
   * @param {string[]} [options.hosts] The hosts whose choices go with the
   *   site's (`hostsWithChoices`).
   * @param {(view: object) => boolean} [options.waiting] Whether the
   *   figures wait for stored data.
   * @param {(spec: object) => Promise<{answer: Promise<boolean>,
   *   details: ?Element, ok: ?Element}>|object} [options.ask] Shows the
   *   confirm: its words, and `hold`, which a press of its answer calls and
   *   which keeps it up while it answers true.
   * @param {(view: object) => void} [options.run] Forgets, on a yes.
   * @param {(view: object) => void} [options.shown] Learns of the confirm
   *   once it shows, before it is drawn.
   * @param {object} [options.extra] More of the view's fields.
   * @returns {Promise<?object>} the view once the confirm closes, or null
   *   for none asked. `view.redraw()` draws its figures again.
   */
  async confirm(win, site, options = {}) {
    const {
      count = async () => {
        await lazy.SvalSiteData.update();
        return this.countsFor(site);
      },
      hosts = hostsWithChoices(site),
      waiting = view => view.counts.dataJars === null,
      ask = spec => askInWindow(win, spec),
      run = view =>
        forgetFromWindow(win, view.site, PARTS, view.counts).catch(err =>
          SvalLog.warn(`forgetting a site failed: ${SvalLog.errorName(err)}`)
        ),
      shown = () => {},
      extra = {},
    } = options;
    let counts;
    try {
      counts = await count();
    } catch (err) {
      SvalLog.warn(
        `counting a site to forget failed: ${SvalLog.errorName(err)}`
      );
      return null;
    }
    if (!counts) {
      return null;
    }
    const view = {
      ...extra,
      site,
      counts,
      hosts,
      waiting,
      details: null,
      ok: null,
      redraw: () => drawConfirm(view),
    };
    const asked = await ask({
      title: text("site-forget-title", { site }),
      body: text("site-forget-body"),
      ok: text("site-forget-ok", { site }),
      tone: "danger",
      icon: "trash",
      state: "forget",
      hold: () => {
        if (waiting(view)) {
          return true;
        }
        run(view);
        return false;
      },
    });
    view.details = asked.details;
    view.ok = asked.ok;
    shown(view);
    view.redraw();
    await asked.answer;
    return view;
  },

  /**
   * What Forget would clear for the site, one figure for each part of the
   * confirm. Caches have no size of their own (`SiteDataManager` keeps
   * none per site), so they have no figure here. A jar holding cookies
   * alone has no usage, so `dataJars` says the site holds data when
   * `dataBytes` is 0. Data and permissions count everything Forget clears,
   * in jars and of types the page has no row for too, except the
   * permissions that apply the site's choices, which `choices` counts.
   *
   * @param {string} site As `siteOf` cuts one.
   * @returns {Promise<{choices: number, exceptions: number,
   *   hiddenLines: number, favorites: number, archive: number,
   *   history: number,
   *   downloads: number, dataBytes: ?number, dataJars: ?number,
   *   permissions: number, certExceptions: number}>} `dataBytes` and
   *   `dataJars`, the jars holding the site's data, are null until
   *   `SvalSiteData` has read the site data.
   */
  async countsFor(site) {
    const protections = lazy.SvalSiteProtections;
    const rules = scopesOf(site, protections.rules().keys()).map(name =>
      protections.ruleFor(name)
    );
    const saved = lazy.SvalSiteChoices.read();
    const whole = scopesOf(site, saved.names()).flatMap(name => {
      const own = saved.at(name);
      return wholeChoices()
        .filter(choice => choice.id in own)
        .map(choice => choice.count(own[choice.id]));
    });
    const data = lazy.SvalSiteData.ready
      ? lazy.SvalSiteData.heldFor(site)
      : null;
    await lazy.SvalFavoritesStore.instance?.whenReady();
    const [history, downloads, agentRules, archived] = await Promise.all([
      countVisits(site),
      countDownloads(site),
      agentRulesOf(site),
      countArchived(site),
    ]);
    return {
      choices:
        rules.reduce(
          (sum, rule) =>
            sum + Number(!!rule.protections) + Number(!!rule.media),
          0
        ) +
        whole.reduce((sum, count) => sum + count, 0) +
        lazy.SvalLinkRules.rules().filter(rule => namesSite(rule, site))
          .length +
        allowedDomainsOf(site).length,
      exceptions: rules.reduce(
        (sum, rule) => sum + (rule.exceptions?.length ?? 0),
        0
      ),
      hiddenLines: lazy.forgetSite(lazy.SvalBlocking.myFilters, site).removed,
      favorites: favoritesOf(site).length,
      archive: archived,
      history,
      downloads,
      dataBytes: data?.usage ?? null,
      dataJars: data?.jars ?? null,
      permissions:
        lazy.permissionCount(site, lazy.APPLIED_PERMISSIONS) +
        agentRules.length,
      certExceptions: countCertExceptions(site),
    };
  },

  /**
   * @param {object} counts From `countsFor`.
   * @returns {boolean} Whether any part holds something.
   */
  holdsAnything(counts) {
    return Object.values(counts).some(value => value > 0);
  },

  /**
   * Forgets every part for the site.
   *
   * @param {string} site
   * @returns {Promise<{failed: Array<{part: string,
   *   reason: "disk"}>}>}
   */
  forget(site) {
    return this.retry(site, PARTS);
  },

  /**
   * Forgets the named parts for the site. A part that fails leaves the
   * others to run.
   *
   * `Services.clearData` reports only which flags failed, so a failed
   * Firefox part is put down to the disk. The Favorites store writes this
   * device's copy and syncs it later, so a failed delete is the disk's too.
   *
   * @param {string} site
   * @param {string[]} parts From `PARTS`.
   * @throws {Error} for a name not in `PARTS`.
   * @returns {Promise<{failed: Array<{part: string,
   *   reason: "disk"}>}>} in `PARTS` order.
   */
  async retry(site, parts) {
    const unknown = parts.filter(part => !PARTS.includes(part));
    if (unknown.length) {
      throw new RangeError(
        `sval: no such part to forget: ${unknown.join(", ")}`
      );
    }
    const failed = new Set();
    // A backup of the Workspaces holds the tabs of its day, and a tab of the
    // site closed since is among them. Either part says the user wants no
    // trace of where the site's tabs went.
    const tabs = ["archive", "history"].find(part => parts.includes(part));
    if (tabs && !(await lazy.SvalBackups.forget())) {
      failed.add(tabs);
    }
    // Sval's parts go first: the choices part takes the stored rule that
    // Gecko's permissions for the site are applied from, and clearing those
    // permissions first could leave the rule without them.
    for (const part of parts) {
      if (!SVAL_PARTS[part]) {
        continue;
      }
      try {
        await SVAL_PARTS[part](site);
      } catch (err) {
        failed.add(part);
        SvalLog.warn(
          `forget: the ${part} part failed: ${SvalLog.errorName(err)}`
        );
      }
    }
    const flags = clearFlags();
    let wanted = 0;
    for (const part of parts) {
      wanted |= flags.get(part) ?? 0;
    }
    if (wanted) {
      let left;
      try {
        left = await clearData(site, wanted >>> 0);
      } catch (err) {
        left = wanted;
        SvalLog.warn(
          `forget: site data not cleared: ${SvalLog.errorName(err)}`
        );
      }
      for (const [part, flag] of flags) {
        if (left & flag & wanted) {
          failed.add(part);
        }
      }
      if (left) {
        SvalLog.warn(`forget: site data not fully cleared: flags ${left}`);
      }
    }
    if (parts.includes("downloads")) {
      try {
        await removeDownloads(site);
      } catch (err) {
        failed.add("downloads");
        SvalLog.warn(
          `forget: downloads not removed: ${SvalLog.errorName(err)}`
        );
      }
    }
    if (wanted & flags.get("data")) {
      try {
        await lazy.SvalSiteData.update();
      } catch (err) {
        SvalLog.warn(
          `forget: site data not read again: ${SvalLog.errorName(err)}`
        );
      }
    }
    return {
      failed: PARTS.filter(part => failed.has(part)).map(part => ({
        part,
        reason: "disk",
      })),
    };
  },
};
