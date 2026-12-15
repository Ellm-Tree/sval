/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* globals browser */

/**
 * An extension's sidebar page uses the camera and microphone the user
 * allowed it: its stream starts, plays and stops, and neither start nor
 * stop logs an error (webrtc-sidebar-sharing.patch,
 * webrtc-extension-sidebar-sharing.patch).
 */

const { makeWidgetId } = ChromeUtils.importESModule(
  "resource://gre/modules/ExtensionCommon.sys.mjs"
).ExtensionCommon;

const ID = "sidebar-media@sval.invalid";

add_setup(async function () {
  failOnConsoleErrors();
  await within(SvalPanel.started, 10_000, "the panel's startup");
  // The harness's own camera and microphone, as Mozilla's WebRTC tests use.
  await SpecialPowers.pushPrefEnv({
    set: [["media.navigator.streams.fake", true]],
  });
});

add_task(async function its_sidebar_shares_and_stops_sharing() {
  const extension = ExtensionTestUtils.loadExtension({
    manifest: {
      browser_specific_settings: { gecko: { id: ID } },
      sidebar_action: { default_panel: "sidebar.html" },
    },
    files: {
      "sidebar.html":
        '<!DOCTYPE html><meta charset="utf-8"><script src="sidebar.js"></script>',
      "sidebar.js": () => {
        let stream = null;
        browser.test.onMessage.addListener(async question => {
          if (question === "share") {
            try {
              stream = await navigator.mediaDevices.getUserMedia({
                audio: true,
                video: true,
              });
              browser.test.sendMessage(
                "share",
                stream.getTracks().map(track => track.readyState)
              );
            } catch (e) {
              browser.test.sendMessage("share", e.name);
            }
          } else {
            const tracks = stream.getTracks();
            tracks.forEach(track => track.stop());
            browser.test.sendMessage(
              "stop",
              tracks.map(track => track.readyState)
            );
          }
        });
        window.onload = () => browser.test.sendMessage("sidebar");
      },
    },
    useAddonManager: "temporary",
  });
  await within(extension.startup(), 10_000, "the extension starting");
  atTaskEnd(() => within(extension.unload(), 10_000, "its unloading"));

  // The user allowed the extension the camera and microphone before.
  const { principal } = WebExtensionPolicy.getByID(ID).extension;
  for (const kind of ["camera", "microphone"]) {
    Services.perms.addFromPrincipal(
      principal,
      kind,
      Services.perms.ALLOW_ACTION
    );
  }
  atTaskEnd(() => {
    for (const kind of ["camera", "microphone"]) {
      Services.perms.removeFromPrincipal(principal, kind);
    }
  });

  const sidebarId = `${makeWidgetId(ID)}-sidebar-action`;
  window.SvalSidebar.toggle(sidebarId);
  atTaskEnd(() => {
    if (window.SvalSidebar.isOpen) {
      window.SvalSidebar.toggle(sidebarId);
    }
  });
  await within(extension.awaitMessage("sidebar"), 10_000, "its sidebar page");

  extension.sendMessage("share");
  Assert.deepEqual(
    await within(extension.awaitMessage("share"), 10_000, "the stream"),
    ["live", "live"],
    "the page's stream starts with a live track for each device"
  );
  extension.sendMessage("stop");
  Assert.deepEqual(
    await within(extension.awaitMessage("stop"), 10_000, "the stop"),
    ["ended", "ended"],
    "and stops"
  );
});
