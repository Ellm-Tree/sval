/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Starts what Sval runs once for the whole process and that needs no window.
 *
 * `sval.manifest` registers {@link SvalStartup.init} under
 * `browser-before-ui-startup`, which `BrowserGlue._beforeUIStartup` calls once,
 * before the first window opens. Each start below needs to come before any
 * window can have loaded a page or a settings tab, and before settings sync
 * starts, so a switch it applies reaches the fingerprinting overrides; that
 * hook is earlier than all of them. What touches a window stays in
 * `SvalWindow`.
 */

import { SvalAlwaysPrivate } from "moz-src:///browser/components/sval/SvalAlwaysPrivate.sys.mjs";
import { SvalAddonsNav } from "moz-src:///browser/components/sval/SvalAddonsNav.sys.mjs";
import { SvalMarkupUI } from "moz-src:///browser/components/sval/SvalMarkupUI.sys.mjs";
import { SvalCalculatorProvider } from "moz-src:///browser/components/sval/SvalCalculatorProvider.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { SvalDesktopTheme } from "moz-src:///browser/components/sval/SvalDesktopTheme.sys.mjs";
import { start as startFingerprinting } from "moz-src:///browser/components/sval/SvalFingerprinting.sys.mjs";
import { SvalSecureDns } from "moz-src:///browser/components/sval/SvalSecureDns.sys.mjs";
import { SvalFavoritesProvider } from "moz-src:///browser/components/sval/SvalFavoritesProvider.sys.mjs";
import { SvalBackups } from "moz-src:///browser/components/sval/SvalBackups.sys.mjs";
import { SvalHistorySync } from "moz-src:///browser/components/sval/SvalHistorySync.sys.mjs";
import { SvalHomePage } from "moz-src:///browser/components/sval/SvalHomePage.sys.mjs";
import { SvalIdentifyAsChrome } from "moz-src:///browser/components/sval/SvalIdentifyAsChrome.sys.mjs";
import { SvalJavascript } from "moz-src:///browser/components/sval/SvalJavascript.sys.mjs";
import { SvalKeepLinks } from "moz-src:///browser/components/sval/SvalKeepLinks.sys.mjs";
import { SvalLanguages } from "moz-src:///browser/components/sval/SvalLanguages.sys.mjs";
import { SvalLauncherCommands } from "moz-src:///browser/components/sval/SvalLauncherCommands.sys.mjs";
import { SvalLauncherTabs } from "moz-src:///browser/components/sval/SvalLauncherTabs.sys.mjs";
import { SvalPageStyle } from "moz-src:///browser/components/sval/SvalPageStyle.sys.mjs";
import { SvalPdf } from "moz-src:///browser/components/sval/SvalPdf.sys.mjs";
import { SvalPins } from "moz-src:///browser/components/sval/SvalPins.sys.mjs";
import { SvalReleaseCandidates } from "moz-src:///browser/components/sval/SvalReleaseCandidates.sys.mjs";
import { SvalSession } from "moz-src:///browser/components/sval/SvalSession.sys.mjs";
import { SvalSiteProtections } from "moz-src:///browser/components/sval/SvalSiteProtections.sys.mjs";
import { SvalPanelUndo } from "moz-src:///browser/components/sval/SvalPanelUndo.sys.mjs";
import { SvalZeroGRoom } from "moz-src:///browser/components/sval/SvalZeroGRoom.sys.mjs";
import { startConsoleCapture } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

export const SvalStartup = {
  init() {
    // First, so browser code's errors from the rest of startup reach the log.
    startConsoleCapture();
    // Before the first window opens, which is private under the setting.
    SvalAlwaysPrivate.moveGeckoSetting();
    // A private session that was killed leaves its sites' storage in the
    // profile, in folders whose metadata names each site. Gecko removes them
    // as its quota manager is made (`QuotaManager::GetOrCreate`), which is
    // whenever something first uses storage. This asks for the same removal
    // before any window opens.
    Services.qms.clearStoragesForPrivateBrowsing();
    // The labels a device stamps take corrected time once it has a reading,
    // and the timers that archive or delete data wait for this session's,
    // so it asks for one now.
    SvalClock.start();
    SvalAddonsNav.start();
    // Before any window opens, so the first draws the desktop theme's
    // colours as soon as the palette is read.
    SvalDesktopTheme.start();
    SvalHomePage.registerSearchActor();
    SvalHomePage.registerFavoritesActor();
    SvalHomePage.registerWorkspaceActor();
    // Before any page loads, so its first paint is in Sval's design.
    SvalPageStyle.registerActor();
    // Before any page loads, so a link in a pin's page to another site opens
    // a Quick Peek (pins spec §5).
    SvalPins.registerActor();
    // Before any page loads, so a page shown in Zero-G can take the room
    // above it.
    SvalZeroGRoom.registerActor();
    // Before any page loads, so a PDF's toolbar is part of the window.
    SvalPdf.registerActor();
    SvalPanelUndo.registerActor();
    // Before any page loads, so a page with markup shows them from its
    // first paint.
    SvalMarkupUI.registerActor();
    SvalHomePage.watchNewTabs();
    SvalHomePage.watchNewTabAddress();
    SvalHistorySync.watchClears();
    SvalBackups.watchHistory();
    // Before any window's address bar or home page field queries.
    SvalFavoritesProvider.register();
    SvalLauncherTabs.register();
    SvalLauncherCommands.register();
    SvalCalculatorProvider.register();
    SvalJavascript.start();
    SvalKeepLinks.start();
    SvalIdentifyAsChrome.start();
    startFingerprinting();
    SvalSecureDns.start();
    SvalSiteProtections.start();
    SvalReleaseCandidates.start();
    SvalLanguages.start();
    // Last, since it starts settings sync, which the fingerprinting overrides
    // must precede. The engine starts and reads this device's copy while the
    // first window opens, so the window draws the workspaces as it opens.
    SvalSession.launch();
  },
};
