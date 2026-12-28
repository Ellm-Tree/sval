/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Opens a tab's video in Picture-in-Picture from outside the tab, for the
 * now-playing card's button. Each frame says through `SvalMediaVideo`
 * (`SvalMediaVideoChild`) whether it holds the video Firefox's
 * Picture-in-Picture key would pick there, and the frame chosen is sent
 * that key's own message.
 *
 * It also opens the video playing in a tab as the user leaves the tab
 * ({@link SvalMediaVideo.openAsTabIsLeft}).
 */

import { SvalTabBrowser } from "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PictureInPicture: "resource://gre/modules/PictureInPicture.sys.mjs",
});

const PIP_ENABLED_PREF = "media.videocontrols.picture-in-picture.enabled";
const PIP_ON_SWITCH_PREF =
  "media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled";

let registered = false;

export const SvalMediaVideo = {
  /** Registers the actor. Runs once, at startup. */
  init() {
    if (registered) {
      return;
    }
    registered = true;
    ChromeUtils.registerWindowActor("SvalMediaVideo", {
      child: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalMediaVideoChild.sys.mjs",
      },
      allFrames: true,
      messageManagerGroups: ["browsers"],
    });
  },

  /**
   * The frame of `tab` whose video Picture-in-Picture would open: the first
   * whose video plays, or else the first with a video at all. The page's
   * own frame comes first.
   *
   * @param {object} tab A tab {@link SvalFirefox.nowPlayingOf} chose.
   * @returns {Promise<?BrowsingContext>} Null while Picture-in-Picture is
   *   turned off, or when no frame has a video.
   */
  async videoFrameOf(tab) {
    if (!Services.prefs.getBoolPref(PIP_ENABLED_PREF, false)) {
      return null;
    }
    const top = tab.linkedBrowser?.browsingContext;
    if (!top) {
      return null;
    }
    const frames = top.getAllBrowsingContextsInSubtree();
    const answers = await Promise.all(
      frames.map(frame =>
        frame.currentWindowGlobal
          ?.getActor("SvalMediaVideo")
          .sendQuery("SvalMediaVideo:Find")
          .catch(() => null)
      )
    );
    const playing = answers.findIndex(answer => answer?.playing);
    const index = playing >= 0 ? playing : answers.findIndex(answer => answer);
    return index >= 0 ? frames[index] : null;
  },

  /**
   * Opens `tab`'s video in Picture-in-Picture, as the View:PictureInPicture
   * key does for the frame it is sent to (`PictureInPicture.onCommand`).
   *
   * @param {object} tab A tab {@link SvalFirefox.nowPlayingOf} chose.
   * @returns {Promise<boolean>} Whether a frame with a video was found.
   */
  async open(tab) {
    const frame = await this.videoFrameOf(tab);
    const global = frame?.currentWindowGlobal;
    if (!global) {
      return false;
    }
    global
      .getActor("PictureInPictureLauncher")
      .sendAsyncMessage("PictureInPicture:KeyToggle");
    return true;
  },

  /**
   * Opens the video playing in `tab` in Picture-in-Picture as the user
   * leaves the tab, before its page is told it is hidden. A page can pause
   * its video on that news, and a paused video is left where it is.
   *
   * The page counts as shown until every frame has answered, as it does
   * while its video is in Picture-in-Picture. With no video opened it is
   * then hidden like any other tab left. A page making no sound is hidden at
   * once, and `PictureInPictureToggleChild` asks for its video's window as
   * the page goes.
   *
   * @param {object} tab The tab just left.
   */
  async openAsTabIsLeft(tab) {
    const browser = tab.linkedBrowser;
    const top = browser?.browsingContext;
    if (
      !top ||
      tab.closing ||
      !(tab.soundPlaying || top.mediaController?.isPlaying) ||
      !Services.prefs.getBoolPref(PIP_ENABLED_PREF, false) ||
      !Services.prefs.getBoolPref(PIP_ON_SWITCH_PREF, false) ||
      SvalTabBrowser.of(tab.documentGlobal).selectedBrowsers.includes(
        browser
      ) ||
      lazy.PictureInPicture.isOriginatingBrowser(browser)
    ) {
      return;
    }
    lazy.PictureInPicture.addPiPBrowserToWeakMap(browser);
    try {
      await Promise.all(
        top.getAllBrowsingContextsInSubtree().map(frame =>
          frame.currentWindowGlobal
            ?.getActor("PictureInPictureLauncher")
            .sendQuery("PictureInPicture:AutoToggle")
            // A frame that goes before it answers has no video to open.
            .catch(() => {})
        )
      );
    } finally {
      lazy.PictureInPicture.removePiPBrowserFromWeakMap(browser);
    }
  },
};
