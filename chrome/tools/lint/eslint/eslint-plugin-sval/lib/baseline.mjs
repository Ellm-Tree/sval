/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file The files not yet migrated: tests to the helpers in the browser
 * tests' head.js, and modules to `SvalTabBrowser.of` (`bare-gbrowser`), to
 * `SvalDom` (`local-element-builder`) and to Fluent files for their text
 * (`code-text`). For each, by
 * path from the top of the tree, how many hits of each baselined rule it
 * still has.
 *
 * It only shrinks. A file migrated loses its entry in the same pull request.
 * A rule fails a file with more hits than its entry allows, naming them all;
 * `sval/stale-baseline` warns about an entry that allows more than the file
 * has, naming the count to lower it to. That is a warning rather than an
 * error because a pull request branched before the entry was written can
 * remove hits without this check in its own CI, and its merge must not turn
 * main red.
 *
 * An entry reads:
 *
 *   "browser/components/sval/test/browser/browser_sval_example.js": {
 *     "unbounded-wait": 2,
 *   },
 */

export default {
  "browser/components/sval/SvalAddonsNav.sys.mjs": {
    "code-text": 5,
  },
  "browser/components/sval/SvalAddressDisplay.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalAgentAlerts.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalAgentArgs.sys.mjs": {
    "code-text": 8,
  },
  "browser/components/sval/SvalAgentAsk.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalAgentClients.sys.mjs": {
    "code-text": 10,
  },
  "browser/components/sval/SvalAgentErrors.sys.mjs": {
    "code-text": 33,
  },
  "browser/components/sval/SvalAgentGate.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalAgentMarking.sys.mjs": {
    "code-text": 18,
  },
  "browser/components/sval/SvalAgentPageChild.sys.mjs": {
    "code-text": 1,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalAgentPageParent.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalAgentPageTools.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalAgentPermissions.sys.mjs": {
    "code-text": 46,
  },
  "browser/components/sval/SvalAgentRequestLine.sys.mjs": {
    "code-text": 9,
  },
  "browser/components/sval/SvalAgentSession.sys.mjs": {
    "code-text": 19,
  },
  "browser/components/sval/SvalAgentToolCall.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalAgentToolRunner.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalAgentToolSchema.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalAgentToolsEmulation.sys.mjs": {
    "code-text": 7,
  },
  "browser/components/sval/SvalAgentToolsInput.sys.mjs": {
    "code-text": 28,
  },
  "browser/components/sval/SvalAgentToolsMarkup.sys.mjs": {
    "code-text": 29,
  },
  "browser/components/sval/SvalAgentToolsNetwork.sys.mjs": {
    "code-text": 13,
  },
  "browser/components/sval/SvalAgentToolsRead.sys.mjs": {
    "code-text": 42,
  },
  "browser/components/sval/SvalAgentToolsScript.sys.mjs": {
    "code-text": 12,
  },
  "browser/components/sval/SvalAgentToolsSite.sys.mjs": {
    "code-text": 8,
  },
  "browser/components/sval/SvalAgentToolsTabs.sys.mjs": {
    "code-text": 12,
  },
  "browser/components/sval/SvalAgentToolsWorkspace.sys.mjs": {
    "code-text": 23,
  },
  "browser/components/sval/SvalAgentWrites.sys.mjs": {
    "code-text": 5,
  },
  "browser/components/sval/SvalAppNotices.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalBackupKey.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalBackups.sys.mjs": {
    "code-text": 9,
  },
  "browser/components/sval/SvalBatterySaver.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalBlocking.sys.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/SvalBlockingLists.sys.mjs": {
    "code-text": 13,
  },
  "browser/components/sval/SvalCardArt.sys.mjs": {
    "code-text": 1,
    "local-element-builder": 3,
  },
  "browser/components/sval/SvalCloudSignIn.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalColor.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalColorPicker.sys.mjs": {
    "code-text": 21,
    "local-element-builder": 2,
  },
  "browser/components/sval/SvalCritical.sys.mjs": {
    "code-text": 7,
  },
  "browser/components/sval/SvalDeviceNames.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalDirect.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalDirectPlaces.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalEdge.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalElementPickerChild.sys.mjs": {
    "code-text": 18,
  },
  "browser/components/sval/SvalElementPointing.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalEmojiData.sys.mjs": {
    "code-text": 30,
  },
  "browser/components/sval/SvalEmojiPicker.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalEngine.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalExport.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalExportModel.sys.mjs": {
    "code-text": 43,
  },
  "browser/components/sval/SvalExtensionButtonMenu.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalExtensionCompat.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalExtensionSites.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalExtensionSync.sys.mjs": {
    "code-text": 12,
  },
  "browser/components/sval/SvalExtensionsMenu.sys.mjs": {
    "code-text": 18,
    "local-element-builder": 4,
  },
  "browser/components/sval/SvalFavorites.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalFavoritesMenu.sys.mjs": {
    "code-text": 39,
  },
  "browser/components/sval/SvalFavoritesStore.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalFavoritesView.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalFeedback.sys.mjs": {
    "code-text": 19,
  },
  "browser/components/sval/SvalFeedbackForm.sys.mjs": {
    "code-text": 34,
  },
  "browser/components/sval/SvalFingerprinting.sys.mjs": {
    "code-text": 110,
  },
  "browser/components/sval/SvalFirstRunModel.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalForgetSite.sys.mjs": {
    "code-text": 16,
  },
  "browser/components/sval/SvalHistorySidebar.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalHistorySync.sys.mjs": {
    "code-text": 1,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalHomeSearchParent.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalIdentifyAsChrome.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalIdentity.sys.mjs": {
    "code-text": 5,
  },
  "browser/components/sval/SvalImportArc.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalImportChromium.sys.mjs": {
    "code-text": 14,
  },
  "browser/components/sval/SvalImportFirefox.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalImportModel.sys.mjs": {
    "code-text": 8,
  },
  "browser/components/sval/SvalImportOrion.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalImportSources.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalImportZen.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalKeyJoin.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalKeys.sys.mjs": {
    "code-text": 4,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalLauncher.sys.mjs": {
    "code-text": 2,
    "local-element-builder": 2,
  },
  "browser/components/sval/SvalLauncherView.mjs": {
    "local-element-builder": 2,
  },
  "browser/components/sval/SvalLoginItem.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalMarkupChild.sys.mjs": {
    "code-text": 26,
  },
  "browser/components/sval/SvalMarkupRecord.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalMarkupUI.sys.mjs": {
    "code-text": 11,
  },
  "browser/components/sval/SvalMediaLog.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalMenuBar.sys.mjs": {
    "code-text": 32,
  },
  "browser/components/sval/SvalMenuBarOverflow.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalMenuBarReveal.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalNoticesButton.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalOwnNotices.sys.mjs": {
    "code-text": 9,
  },
  "browser/components/sval/SvalPageAddress.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalPageMenu.sys.mjs": {
    "code-text": 7,
  },
  "browser/components/sval/SvalPanelDrag.sys.mjs": {
    "code-text": 4,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalPanelModel.sys.mjs": {
    "code-text": 167,
  },
  "browser/components/sval/SvalPanelReveal.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalPanelRowMenu.sys.mjs": {
    "code-text": 67,
  },
  "browser/components/sval/SvalPanelSlide.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalPanelStrip.sys.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/SvalPanelSwitcher.sys.mjs": {
    "code-text": 19,
    "local-element-builder": 4,
  },
  "browser/components/sval/SvalPasswordManager.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalPeek.sys.mjs": {
    "code-text": 29,
  },
  "browser/components/sval/SvalPinPages.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalPinsRow.sys.mjs": {
    "code-text": 35,
  },
  "browser/components/sval/SvalProfiler.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalProtectionButton.sys.mjs": {
    "code-text": 116,
  },
  "browser/components/sval/SvalQuickPeek.sys.mjs": {
    "code-text": 13,
  },
  "browser/components/sval/SvalReloadMenu.sys.mjs": {
    "code-text": 3,
  },
  "browser/components/sval/SvalRemoteFolder.sys.mjs": {
    "code-text": 17,
  },
  "browser/components/sval/SvalScopeMenu.sys.mjs": {
    "code-text": 7,
  },
  "browser/components/sval/SvalSearchConfig.sys.mjs": {
    "code-text": 68,
  },
  "browser/components/sval/SvalSearchFlip.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalSecretStore.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalSecureDns.sys.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/SvalShortcuts.sys.mjs": {
    "code-text": 54,
  },
  "browser/components/sval/SvalSidebar.sys.mjs": {
    "code-text": 5,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalSiteControls.sys.mjs": {
    "code-text": 94,
  },
  "browser/components/sval/SvalSitePermissionList.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalSiteProtections.sys.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/SvalSiteStylePanel.sys.mjs": {
    "code-text": 20,
  },
  "browser/components/sval/SvalSiteStyles.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalSlide.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalStem.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalTabDragOut.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalTabHoverPreview.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalTabSwitcher.sys.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/SvalTailnet.sys.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/SvalToolbar.sys.mjs": {
    "code-text": 34,
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalTransparency.sys.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/SvalUndoMessage.sys.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/SvalWindow.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalWindowEdges.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/SvalWorkspaceEntries.sys.mjs": {
    "code-text": 5,
  },
  "browser/components/sval/SvalZeroGRoom.sys.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/about-dialog.js": {
    "code-text": 2,
  },
  "browser/components/sval/agent-blocked.mjs": {
    "code-text": 4,
  },
  "browser/components/sval/backup-key.js": {
    "code-text": 6,
  },
  "browser/components/sval/card/card-dialog.js": {
    "code-text": 4,
  },
  "browser/components/sval/clear-history.js": {
    "code-text": 24,
  },
  "browser/components/sval/console-origin-filters.js": {
    "code-text": 5,
  },
  "browser/components/sval/elements/sval-button.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/elements/sval-choice.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/elements/sval-launcher.mjs": {
    "local-element-builder": 1,
  },
  "browser/components/sval/elements/sval-list.mjs": {
    "code-text": 2,
  },
  "browser/components/sval/export.js": {
    "code-text": 2,
  },
  "browser/components/sval/ext-bookmarks.js": {
    "code-text": 2,
  },
  "browser/components/sval/favorites-editor.js": {
    "code-text": 4,
  },
  "browser/components/sval/feed-form.js": {
    "code-text": 37,
  },
  "browser/components/sval/first-run-intro.js": {
    "local-element-builder": 2,
  },
  "browser/components/sval/first-run.js": {
    "code-text": 142,
  },
  "browser/components/sval/history-panel.mjs": {
    "code-text": 35,
  },
  "browser/components/sval/home/favorites.js": {
    "code-text": 3,
  },
  "browser/components/sval/home/home.js": {
    "local-element-builder": 1,
  },
  "browser/components/sval/import-picker.js": {
    "code-text": 48,
  },
  "browser/components/sval/import.js": {
    "code-text": 1,
  },
  "browser/components/sval/kagi-tokens.js": {
    "code-text": 1,
  },
  "browser/components/sval/markup-sidebar.mjs": {
    "code-text": 9,
    "local-element-builder": 1,
  },
  "browser/components/sval/new-workspace.js": {
    "code-text": 5,
    "local-element-builder": 2,
  },
  "browser/components/sval/settings-advanced.js": {
    "code-text": 11,
  },
  "browser/components/sval/settings-agent-policy.js": {
    "code-text": 104,
  },
  "browser/components/sval/settings-agents-tailnet.js": {
    "code-text": 84,
  },
  "browser/components/sval/settings-agents.js": {
    "code-text": 42,
  },
  "browser/components/sval/settings-appearance.js": {
    "code-text": 50,
  },
  "browser/components/sval/settings-archive.js": {
    "code-text": 9,
  },
  "browser/components/sval/settings-battery-saver.js": {
    "code-text": 8,
  },
  "browser/components/sval/settings-blocking.js": {
    "code-text": 68,
  },
  "browser/components/sval/settings-cookies.js": {
    "code-text": 8,
  },
  "browser/components/sval/settings-devices.js": {
    "code-text": 12,
  },
  "browser/components/sval/settings-extensions.js": {
    "code-text": 60,
  },
  "browser/components/sval/settings-feeds.js": {
    "code-text": 2,
  },
  "browser/components/sval/settings-fingerprinting.js": {
    "code-text": 15,
  },
  "browser/components/sval/settings-kagi.js": {
    "code-text": 10,
  },
  "browser/components/sval/settings-keyboard.js": {
    "code-text": 18,
  },
  "browser/components/sval/settings-links.js": {
    "code-text": 51,
  },
  "browser/components/sval/settings-pairing.js": {
    "code-text": 26,
  },
  "browser/components/sval/settings-passwords.js": {
    "code-text": 5,
  },
  "browser/components/sval/settings-secure-dns.js": {
    "code-text": 6,
  },
  "browser/components/sval/settings-site-defaults.js": {
    "code-text": 6,
  },
  "browser/components/sval/settings-site-page.js": {
    "code-text": 74,
  },
  "browser/components/sval/settings-sites.js": {
    "code-text": 45,
  },
  "browser/components/sval/settings-storage.js": {
    "code-text": 30,
  },
  "browser/components/sval/settings-tracking.js": {
    "code-text": 14,
  },
  "browser/components/sval/settings-ui.js": {
    "code-text": 4,
  },
  "browser/components/sval/settings/settings-page.mjs": {
    "code-text": 6,
  },
  "browser/components/sval/settings/settings-panes-config.mjs": {
    "code-text": 20,
  },
  "browser/components/sval/settings/settings-sections.mjs": {
    "code-text": 108,
  },
  "browser/components/sval/settings/sval-advanced.mjs": {
    "code-text": 1,
  },
  "browser/components/sval/sval-panel-edits.js": {
    "code-text": 17,
  },
  "browser/components/sval/sval-panel-first-run.js": {
    "code-text": 2,
  },
  "browser/components/sval/sval-panel-folder.js": {
    "code-text": 16,
  },
  "browser/components/sval/sval-panel-layout.js": {
    "code-text": 1,
  },
  "browser/components/sval/sval-panel-rows.js": {
    "code-text": 30,
  },
  "browser/components/sval/sval-panel-splits.js": {
    "code-text": 4,
  },
  "browser/components/sval/sval-panel-switcher.js": {
    "code-text": 6,
  },
  "browser/components/sval/sval-panel-sync.js": {
    "code-text": 2,
  },
  "browser/components/sval/sval-panel.js": {
    "code-text": 13,
    "local-element-builder": 2,
  },
  "browser/components/sval/test/browser/browser_sval_addons_page.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_alerts.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_agent_apps.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_clipboard.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_download_permission.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_agent_focus.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_hand_over.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_handoff.js": {
    "bare-click": 6,
  },
  "browser/components/sval/test/browser/browser_sval_agent_marking.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_on_pages.js": {
    "bare-click": 2,
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_agent_on_peeks_and_quick_peeks.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_agent_on_workspaces.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_overlay.js": {
    "bare-click": 11,
    "bare-key": 15,
  },
  "browser/components/sval/test/browser/browser_sval_agent_overlay_fullscreen.js":
    {
      "bare-click": 2,
    },
  "browser/components/sval/test/browser/browser_sval_agent_quick_peek.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_settings.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_settings_tools.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_stop.js": {
    "bare-click": 2,
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_agent_tab_owner.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_take_control_hands_over.js":
    {
      "bare-click": 4,
      "bare-key": 5,
    },
  "browser/components/sval/test/browser/browser_sval_agent_take_control_kept.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_agent_uploads.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_watched_tabs.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_window_nodes.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_archive.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_back_after_address_bar_load.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_back_to_opener.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_battery_saver.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_blocking_settings.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_button.js": {
    "bare-click": 11,
    "bare-key": 15,
  },
  "browser/components/sval/test/browser/browser_sval_choice.js": {
    "bare-click": 1,
    "bare-key": 13,
  },
  "browser/components/sval/test/browser/browser_sval_color_picker.js": {
    "bare-key": 22,
  },
  "browser/components/sval/test/browser/browser_sval_console_origin.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_credentials.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_critical.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab_keys.js": {
    "bare-key": 14,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab_list.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab_marks.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab_splits.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_ctrl_tab_wheel.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_default_browser_prompt.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_deleted_page_leaves_tabs.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_dialog.js": {
    "bare-key": 12,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_fit.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_frosted.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_frosted_layers.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_dialog_hold.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_pages.js": {
    "bare-key": 8,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_palette.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_dialog_sheets.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_dropdowns.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker.js": {
    "bare-click": 2,
    "bare-key": 22,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker_keys.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker_scope.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_element_snip.js": {
    "bare-click": 15,
    "bare-key": 7,
  },
  "browser/components/sval/test/browser/browser_sval_emoji_picker.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_export.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_extension_sites_settings.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_extension_update_wait.js":
    {
      "bare-key": 2,
    },
  "browser/components/sval/test/browser/browser_sval_extensions_settings.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_favorites.js": {
    "bare-click": 2,
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_favorites_menu.js": {
    "bare-click": 1,
    "bare-key": 6,
  },
  "browser/components/sval/test/browser/browser_sval_feedback_dialog.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_feedback_form.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_field.js": {
    "bare-key": 11,
  },
  "browser/components/sval/test/browser/browser_sval_firefox.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_firefox_questions.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_escape.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_join_code.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_join_remote.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_first_run_new_path.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_shared_new.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_tour.js": {
    "bare-key": 9,
  },
  "browser/components/sval/test/browser/browser_sval_form_setting_control.js": {
    "bare-click": 2,
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_fullscreen.js": {
    "bare-key": 7,
  },
  "browser/components/sval/test/browser/browser_sval_group_color_preview.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_header.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_history_unstored_visits.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_history_workspaces.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_home_favorites.js": {
    "bare-click": 4,
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_home_page.js": {
    "bare-click": 4,
    "bare-key": 8,
  },
  "browser/components/sval/test/browser/browser_sval_icon_audit.js": {
    "bare-click": 2,
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_import_a11y.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_isolated_workspaces_windows.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_keep_links.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_keyboard_shortcuts.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_across_workspaces.js":
    {
      "bare-key": 6,
    },
  "browser/components/sval/test/browser/browser_sval_launcher_agent_commands.js":
    {
      "bare-key": 6,
    },
  "browser/components/sval/test/browser/browser_sval_launcher_commands.js": {
    "bare-key": 9,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_copy_address.js":
    {
      "bare-click": 1,
      "bare-key": 2,
    },
  "browser/components/sval/test/browser/browser_sval_launcher_engine_suggestions.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_launcher_enter.js": {
    "bare-key": 25,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_float.js": {
    "bare-key": 17,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_home.js": {
    "bare-click": 2,
    "bare-key": 12,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_home_keys.js": {
    "bare-click": 5,
    "bare-key": 16,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_list.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_new_window.js": {
    "bare-key": 6,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_rows.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_sections.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_tabs.js": {
    "bare-key": 15,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_top_sites.js": {
    "bare-click": 2,
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_link_routing.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_list.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_list_reorder.js": {
    "bare-key": 6,
  },
  "browser/components/sval/test/browser/browser_sval_local_addresses.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_long_host.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_media_gate_tab.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_media_prompt.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_menu.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_new_peek.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_new_workspace.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_page_popup.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_panel.js": {
    "bare-key": 21,
  },
  "browser/components/sval/test/browser/browser_sval_panel_accessible.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_panel_context_menu.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_panel_edge_reveal.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_panel_menus.js": {
    "bare-key": 8,
  },
  "browser/components/sval/test/browser/browser_sval_panel_multiselect.js": {
    "bare-key": 9,
  },
  "browser/components/sval/test/browser/browser_sval_panel_resize.js": {
    "bare-key": 6,
  },
  "browser/components/sval/test/browser/browser_sval_panel_toolbar.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_panel_toolbar_widths.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_panel_undo.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_peek.js": {
    "bare-key": 7,
  },
  "browser/components/sval/test/browser/browser_sval_peek_launcher.js": {
    "bare-key": 9,
  },
  "browser/components/sval/test/browser/browser_sval_peek_shown.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_peek_undo_close.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_pins.js": {
    "bare-click": 8,
    "bare-key": 8,
  },
  "browser/components/sval/test/browser/browser_sval_pins_draw.js": {
    "bare-click": 11,
  },
  "browser/components/sval/test/browser/browser_sval_pins_folders.js": {
    "bare-click": 2,
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_pins_launch.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_pins_links.js": {
    "bare-click": 5,
  },
  "browser/components/sval/test/browser/browser_sval_pins_menus.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_pins_numbers.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_preferences_layout.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_private_page_window.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_private_peek.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_private_sessions.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_prompt_dialog.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_prompt_page.js": {
    "bare-click": 2,
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_protection_access.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_protection_connection.js":
    {
      "bare-key": 2,
    },
  "browser/components/sval/test/browser/browser_sval_protection_search_terms.js":
    {
      "bare-key": 3,
    },
  "browser/components/sval/test/browser/browser_sval_protection_sites.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek.js": {
    "bare-click": 15,
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_click.js": {
    "bare-click": 2,
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_prompts.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_protection.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_reserved_keys.js": {
    "bare-key": 11,
  },
  "browser/components/sval/test/browser/browser_sval_search_keywords.js": {
    "bare-key": 7,
  },
  "browser/components/sval/test/browser/browser_sval_search_opens_alike.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_select_icons.js": {
    "bare-click": 3,
    "bare-key": 9,
  },
  "browser/components/sval/test/browser/browser_sval_settings_choices.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_settings_dialogs.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_settings_engine_select.js":
    {
      "bare-key": 2,
    },
  "browser/components/sval/test/browser/browser_sval_settings_fields.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_settings_reorder.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_settings_switches.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_site_controls.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_site_controls_elements.js":
    {
      "bare-click": 1,
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_site_menu_scope.js": {
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_site_styles.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/browser_sval_site_styles_editor.js": {
    "bare-click": 2,
    "bare-key": 14,
  },
  "browser/components/sval/test/browser/browser_sval_site_zoom.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_sites_category.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_sites_extension_switches.js":
    {
      "bare-key": 1,
    },
  "browser/components/sval/test/browser/browser_sval_split_row.js": {
    "bare-click": 1,
    "bare-key": 12,
  },
  "browser/components/sval/test/browser/browser_sval_split_view.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_surrogate_pair_keys.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switch.js": {
    "bare-click": 6,
    "bare-key": 5,
  },
  "browser/components/sval/test/browser/browser_sval_switch_lands.js": {
    "bare-click": 2,
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_kept_tabs.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_menu.js": {
    "bare-click": 1,
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_strip.js": {
    "bare-click": 1,
    "bare-key": 6,
  },
  "browser/components/sval/test/browser/browser_sval_sync_key.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_tab_actions.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_tab_hover_preview.js": {
    "bare-key": 3,
  },
  "browser/components/sval/test/browser/browser_sval_tabs.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_tailnet_settings.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_translate_cell.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_undo_close_window.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/browser_sval_window_keys.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/browser_sval_zero_g.js": {
    "bare-key": 4,
  },
  "browser/components/sval/test/browser/sval_agent_on_helpers.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/sval_agent_sites_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_ctrl_tab_helpers.js": {
    "bare-key": 2,
  },
  "browser/components/sval/test/browser/sval_panel_startup_helpers.js": {
    "bare-key": 1,
  },
  "browser/components/sval/test/browser/sval_private_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_switcher_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_take_control_helpers.js": {
    "bare-click": 2,
    "bare-key": 1,
  },
  "browser/components/sval/workspace-form.js": {
    "code-text": 3,
  },
};
