/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Where a link from another app opens (link routing spec §3).
 *
 * Every platform hands Sval such a link as a command line, to a running Sval
 * or at a cold start: macOS as `-url <address>` from its Apple Events,
 * Windows as the shell's `-osint -url <address>`, and Linux as the address
 * alone, from `xdg-open` and the desktop entry's `Exec=sval %u`. That holds
 * whether Sval is the default browser or a link router or `open -a` sent it.
 * Firefox's `nsDefaultCommandLineHandler` ("x-default") opens what is left of
 * it as a new tab in the frontmost window, in its workspace's jar
 * (`workspace-jar-for-new-tabs.patch`).
 *
 * This handler runs before Firefox's, under an entry that sorts before
 * "m-browser", and takes each address whose page {@link destinationFor} sends
 * elsewhere, leaving the rest of the command line to Firefox. A tab handed
 * over from an iPhone or iPad arrives the same way, as a link of Sval's own
 * (`SvalHandoff`). It is
 * registered at `browser-before-ui-startup`, which runs before the first
 * command line
 * (`final-ui-startup` precedes `nsCommandLine::Run` in `XREMain::XRE_mainRun`).
 * A `components.conf` entry would be compiled into libxul and move the Gecko
 * key for a handler written in JS.
 */

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  SvalAlwaysPrivate:
    "moz-src:///browser/components/sval/SvalAlwaysPrivate.sys.mjs",
  BrowserWindowTracker: "resource:///modules/BrowserWindowTracker.sys.mjs",
  ENABLED_PREF: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalSessionStore:
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs",
  SvalHandoff: "moz-src:///browser/components/sval/SvalHandoff.sys.mjs",
  SvalLinkDownloads:
    "moz-src:///browser/components/sval/SvalLinkDownloads.sys.mjs",
  SvalLinkRules: "moz-src:///browser/components/sval/SvalLinkRules.sys.mjs",
  SvalLocalSettings:
    "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalMacWindowOrder:
    "moz-src:///browser/components/sval/SvalMacWindowOrder.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
});

/** The handler's entry in the `command-line-handler` category. */
export const CATEGORY_ENTRY = "l-sval-external-links";

/**
 * Where a page from another app opens: in a Peek of its own, docked in the
 * workspace a Link Docking rule names when one matches, or as a tab there
 * when that rule skips the Peek; in a rule's workspace; in the frontmost
 * ordinary window; or, as null, where Firefox
 * opens it. Only a web page goes anywhere but Firefox's way; a file, or
 * anything else a command line can name, is Firefox's.
 *
 * Every decision about a link from another app is made here, once. Rules
 * apply whether the Peek is on or off (link routing spec §2): with the Peek
 * on, a matching page opens in a Peek docked in the rule's workspace, and
 * with it off, as a tab in that workspace. Which of a match's workspaces
 * still exists is read from the tree as the page opens, so a rule's
 * workspace may turn out to be gone: the next match applies, with its own
 * choice of Peek or tab, and with none left the page goes where it would
 * have gone with no rule. With the Peek on, an address whose file extension
 * names a type Gecko does not show is a download, and goes to a rule's
 * workspace or the frontmost ordinary window, where the Downloads panel
 * announces it (`SvalLinkDownloads`).
 *
 * @param {nsIURI} uri
 * @returns {{kind: "quick", rules: object[]}
 *   |{kind: "rule", workspaces: string[]}|{kind: "window"}|null}
 */
export function destinationFor(uri) {
  if (!uri.schemeIs("https") && !uri.schemeIs("http")) {
    return null;
  }
  // A Peek or a rule's workspace would show the page outside a private
  // window.
  if (lazy.SvalAlwaysPrivate.on) {
    return { kind: "window" };
  }
  const enabled = Services.prefs.getBoolPref(lazy.ENABLED_PREF, false);
  const rules = lazy.SvalLinkRules.rulesFor(uri);
  if (enabled && lazy.SvalLinkDownloads.rendersInline(uri)) {
    return { kind: "quick", rules };
  }
  const workspaces = rules.map(rule => rule.workspace);
  if (workspaces.length) {
    return { kind: "rule", workspaces };
  }
  return enabled ? { kind: "window" } : null;
}

/**
 * Opens a page as Firefox opens a link from another app with no Peek:
 * a new tab in the frontmost window, in its workspace's jar
 * (`BrowserContentHandler` `handURIToExistingBrowser`).
 *
 * @param {nsIURI} uri
 * @returns {?Window} the window the page opened in front in, or null when it
 *   opened a window of its own.
 */
function openAsFirefoxDoes(uri) {
  const isPrivate = lazy.SvalAlwaysPrivate.on;
  const win = lazy.BrowserWindowTracker.getTopWindow({ private: isPrivate });
  if (!win) {
    // With no window open, as macOS allows, the page opens a window of its
    // own, as `handURIToExistingBrowser` opens one.
    const args = Cc["@mozilla.org/supports-string;1"].createInstance(
      Ci.nsISupportsString
    );
    args.data = uri.spec;
    lazy.BrowserWindowTracker.openWindow({ private: isPrivate, args });
    return null;
  }
  lazy.SvalLinkDownloads.opened(
    win.browserDOMWindow.openURI(
      uri,
      null,
      Ci.nsIBrowserDOMWindow.OPEN_DEFAULTWINDOW,
      Ci.nsIBrowserDOMWindow.OPEN_EXTERNAL,
      Services.scriptSecurityManager.getSystemPrincipal()
    )
  );
  lazy.SvalMacWindowOrder.bringForward(win);
  return win;
}

/**
 * @param {object} destination From {@link destinationFor}.
 * @returns {boolean} whether it may open as a Peek and nothing else: a
 *   rule that skips the Peek needs a window.
 */
function peekOnly(destination) {
  return (
    destination.kind === "quick" && !destination.rules.some(rule => rule.tab)
  );
}

/**
 * Opens one page where {@link destinationFor} sent it, or the tab handed over
 * from an iPhone where that tab is: in a Peek, docked in
 * the first of its rules' workspaces still there, or as a tab in that
 * workspace when its rule skips the Peek; in the first of those
 * workspaces; or else as Firefox does.
 *
 * @param {nsIURI} uri
 * @param {object} destination
 * @returns {Promise<void>}
 */
async function openAt(uri, destination) {
  if (destination.kind === "handoff") {
    const { handoff } = destination;
    // The tab's Workspace, and an isolated tab, show in a normal window.
    if (lazy.SvalAlwaysPrivate.on) {
      const win = openAsFirefoxDoes(uri);
      if (win) {
        lazy.SvalHandoff.scrollNewTab(win, handoff);
      }
      return;
    }
    if (!(await lazy.SvalHandoff.goTo(handoff))) {
      const win = handoff.apart
        ? await lazy.SvalHandoff.openIsolated(uri)
        : openAsFirefoxDoes(uri);
      if (win) {
        lazy.SvalHandoff.scrollNewTab(win, handoff);
      }
    }
    return;
  }
  if (destination.kind === "quick") {
    const workspaces = destination.rules.map(rule => rule.workspace);
    if (!peekOnly(destination)) {
      const first = await lazy.SvalPeek.firstDestination(workspaces);
      const winner = destination.rules.find(rule => rule.workspace === first);
      if (
        winner?.tab &&
        (await lazy.SvalPeek.openInFirstWorkspace(uri, [first], {
          byRule: true,
        }))
      ) {
        return;
      }
    }
    await lazy.SvalPeek.openDocked(uri, workspaces);
    return;
  }
  if (
    destination.kind === "rule" &&
    (await lazy.SvalPeek.openInFirstWorkspace(uri, destination.workspaces, {
      byRule: true,
    }))
  ) {
    return;
  }
  openAsFirefoxDoes(uri);
}

/**
 * Opens one of the user's windows over a Peek-only launch when this profile
 * still owes first run, which runs in that window's panel.
 *
 * @returns {Promise<void>}
 */
async function openWindowForFirstRun() {
  if (!Services.prefs.getBoolPref("browser.sval.firstRun.enabled", false)) {
    return;
  }
  const settings = await lazy.SvalLocalSettings.openProfile();
  if (!settings.firstRunDone && !lazy.SvalPeek.openOrdinaryWindow()) {
    await lazy.SvalPeek.ordinaryWindow();
  }
}

const handler = {
  classDescription: "Sval: links from other apps",
  contractID: "@sval/external-links-clh;1",
  classID: Components.ID("{7f1d8a52-3c64-4b0e-9a3e-5e0d2c6b8f17}"),
  QueryInterface: ChromeUtils.generateQI(["nsICommandLineHandler"]),

  createInstance(iid) {
    return this.QueryInterface(iid);
  },

  /**
   * Takes every address whose page goes elsewhere. A cold start whose pages
   * all open in Peeks opens those alone. Any other cold start leaves the
   * rest to Firefox, which opens the first window as it always does, with the
   * session restored, and the pages open over it once that has happened. A
   * running Sval opens them at once, and Firefox is told it has nothing more
   * to open, which would otherwise be a new window.
   *
   * @param {nsICommandLine} cmdLine
   */
  handle(cmdLine) {
    // Firefox's handler, which takes `--private`, runs after this one, and
    // where a page goes depends on it.
    if (cmdLine.findFlag("private", false) >= 0) {
      lazy.SvalAlwaysPrivate.turnOnForThisRun();
    }
    const taken = [];
    let leftToFirefox = false;
    for (let i = 0; i < cmdLine.length; ) {
      const arg = cmdLine.getArgument(i);
      const flag = arg.startsWith("-");
      const isUrlFlag = arg.toLowerCase() === "-url";
      // `-url <address>`, or an address standing alone, as Linux's desktop
      // entry passes it (`Exec=sval %u`) and `nsDefaultCommandLineHandler`
      // reads any argument that is not a flag's value.
      const before = i ? cmdLine.getArgument(i - 1) : "";
      const alone =
        !flag && (!before.startsWith("-") || before.toLowerCase() === "-osint");
      if (!isUrlFlag && !alone) {
        i++;
        continue;
      }
      const at = isUrlFlag ? i + 1 : i;
      const spec = at < cmdLine.length ? cmdLine.getArgument(at) : "";
      const handoff = lazy.SvalHandoff.parse(spec);
      let uri = handoff?.uri ?? null;
      try {
        uri ??= spec ? Services.io.newURI(spec) : null;
      } catch {
        // Not an address on its own: Firefox's fix-up has the say.
      }
      const destination = handoff
        ? { kind: "handoff", handoff }
        : uri && destinationFor(uri);
      if (!destination) {
        leftToFirefox = true;
        i = at + 1;
        continue;
      }
      cmdLine.removeArguments(i, at);
      taken.push([uri, destination]);
    }
    if (!taken.length) {
      if (
        leftToFirefox &&
        cmdLine.state !== Ci.nsICommandLine.STATE_INITIAL_LAUNCH
      ) {
        // Firefox opens the page in its top window and focuses that window
        // (`handURIToExistingBrowser`), which does not bring it forward when
        // it was kept behind as Sval was activated for the page.
        lazy.SvalMacWindowOrder.bringForward(
          lazy.BrowserWindowTracker.getTopWindow({
            private: lazy.SvalAlwaysPrivate.on,
          })
        );
      }
      return;
    }
    // In order, one at a time: a rule's page waits for the tree, and for its
    // window's switch, and the next link's page must not land in the middle
    // of it.
    const open = async () => {
      for (const [uri, destination] of taken) {
        try {
          await openAt(uri, destination);
        } catch (err) {
          lazy.SvalLog.error(
            `could not open a link from another app: ${lazy.SvalLog.errorName(err)}`
          );
        }
      }
    };
    if (
      cmdLine.state === Ci.nsICommandLine.STATE_INITIAL_LAUNCH &&
      !leftToFirefox &&
      taken.every(([, destination]) => peekOnly(destination))
    ) {
      // A launch for pages that each open in a Peek opens the Peeks alone.
      // The session waits for the user's first window (`SvalSessionStore`
      // gives it to no Peek), and a profile that still owes
      // first run opens that window at once, since first run runs there.
      cmdLine.preventDefault = true;
      open();
      openWindowForFirstRun().catch(err =>
        lazy.SvalLog.warn(
          `could not check first run after a Peek: ${lazy.SvalLog.errorName(err)}`
        )
      );
      return;
    }
    if (cmdLine.state === Ci.nsICommandLine.STATE_INITIAL_LAUNCH) {
      // Once the session is restored and the first window Firefox opens for
      // this command line has started, so the pages open over it: a window
      // shown later comes in front of them where the window manager raises
      // each new window (Windows). Firefox opens that window after this
      // handler, so it is looked for once the command line has run, as
      // `handURIToExistingBrowser` waits for a pending window.
      lazy.SvalSessionStore.promiseAllWindowsRestored
        .then(() => new Promise(r => Services.tm.dispatchToMainThread(r)))
        .then(() =>
          lazy.BrowserWindowTracker.getPendingWindow({
            private: lazy.SvalAlwaysPrivate.on,
          })
        )
        .then(open);
    } else {
      cmdLine.preventDefault = true;
      open();
    }
  },

  helpInfo: "",
};

export const SvalExternalLinks = {
  destinationFor,

  /**
   * `browser-before-ui-startup`: registers the handler, once.
   */
  init() {
    if (Cc[handler.contractID]) {
      return;
    }
    Components.manager
      .QueryInterface(Ci.nsIComponentRegistrar)
      .registerFactory(
        handler.classID,
        handler.classDescription,
        handler.contractID,
        handler
      );
    Services.catMan.addCategoryEntry(
      "command-line-handler",
      CATEGORY_ENTRY,
      handler.contractID,
      false,
      true
    );
  },
};
