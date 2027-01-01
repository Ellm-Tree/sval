/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What Sval says about itself on the notices button (messages spec §5): a
 * pairing that ended without joining, a default search engine Sval had to
 * change, and a file Sval kept an agent from sending. Each is a notice of the
 * whole app, which every window shows until the user answers it.
 */

import { printable } from "moz-src:///browser/components/sval/SvalAgentArgs.sys.mjs";
import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/window.ftl");
const agentText = textFrom("sval/agents.ftl");

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  removeNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
  showNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
});

const PAIRING_NOTICE = "pairing-ended";
const SEARCH_NOTICE = "search-engine-changed";

/**
 * Why a pairing ended, by the reason {@link sayPairingEnded} is given, as a
 * message id.
 */
const PAIRING_ENDED = {
  refused: "notices-pairing-refused",
  stopped: "notices-pairing-stopped",
};

/**
 * Says that the pairing first run left claiming ended without joining, with
 * the way to pair again. Settings pairs only through an ordinary window, so
 * the button opens Settings in one, whichever window it is pressed in.
 *
 * @param {"refused"|"stopped"} why Whether the code was refused, or no
 *   ordinary window was left to claim it.
 */
export function sayPairingEnded(why) {
  lazy.showNotice(
    PAIRING_NOTICE,
    () => text(PAIRING_ENDED[why]),
    [
      {
        key: "enter-code",
        label: () => text("notices-pairing-enter-code"),
        run: async () => {
          const win = await lazy.SvalPeek.ordinaryWindow();
          win.SvalPanel.openSettingsPage("claim");
        },
      },
      { key: "dismiss", label: () => text("notices-pairing-dismiss") },
    ],
    {
      place: "toolbar",
      title: () => text("notices-pairing-title"),
      icon: "sync",
    }
  );
}

/** Takes the pairing notice away once this device has joined another. */
export function forgetPairingEnded() {
  lazy.removeNotice(PAIRING_NOTICE);
}

function saySearchEngineChanged(message) {
  lazy.showNotice(
    SEARCH_NOTICE,
    message,
    [
      {
        key: "search-settings",
        label: () => text("notices-search-settings"),
        run: async () => {
          const win = await lazy.SvalPeek.ordinaryWindow();
          win.openPreferences("paneSearch");
        },
      },
      { key: "dismiss", label: () => text("notices-search-dismiss") },
    ],
    {
      place: "toolbar",
      title: () => text("notices-search-title"),
      icon: "search",
    }
  );
}

/**
 * Says that the default search engine is gone and another took its place.
 *
 * @param {string} oldEngine
 * @param {string} newEngine
 */
export function saySearchEngineRemoved(oldEngine, newEngine) {
  saySearchEngineChanged(() =>
    text("notices-search-engine-removed", { oldEngine, newEngine })
  );
}

/**
 * Says that the search settings could not be read, so the default search
 * engine went back to Sval's own.
 *
 * @param {string} newEngine
 */
export function saySearchSettingsReset(newEngine) {
  saySearchEngineChanged(() =>
    text("notices-search-settings-reset", { newEngine })
  );
}

/**
 * The names each notice about replaced files lists, by the notice's key,
 * until the user answers it.
 *
 * @type {Map<string, Set<string>>}
 */
const replacedFiles = new Map();

/**
 * Says that files an agent asked to upload were replaced after Sval checked
 * them, so Sval sent nothing in their place. One notice gathers an agent's
 * files for one site.
 *
 * @param {{agentId: string, label: string}} agent
 * @param {string} site
 * @param {string[]} replaced The files' names.
 */
export function sayFilesReplaced(agent, site, replaced) {
  SvalLog.warn(
    `${replaced.length} of an agent's files were replaced; not sent`
  );
  const key = `files-replaced ${agent.agentId} ${site}`;
  const files = replacedFiles.get(key) ?? new Set();
  replacedFiles.set(key, files);
  for (const name of replaced) {
    files.add(printable(name));
  }
  const answered = () => replacedFiles.delete(key);
  lazy.showNotice(
    key,
    agentText("agents-files-replaced", {
      agent: agent.label,
      site,
      count: files.size,
      files: new Intl.ListFormat(Services.locale.appLocaleAsBCP47, {
        type: "conjunction",
      }).format(files),
    }),
    [
      {
        key: "agent-settings",
        label: agentText("agents-files-replaced-settings"),
        run: async () => {
          answered();
          const win = await lazy.SvalPeek.ordinaryWindow();
          win.openPreferences("agents");
        },
      },
      {
        key: "dismiss",
        label: agentText("agents-files-replaced-dismiss"),
        run: answered,
      },
    ],
    {
      place: "toolbar",
      title: agentText("agents-files-replaced-title", { count: files.size }),
      icon: "agent",
    }
  );
}
