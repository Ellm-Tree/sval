/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Opens a tab's video in Picture-in-Picture from outside the tab, for the
 * now-playing card's button. Each frame says through `SvalMediaVideo`
 * (`SvalMediaVideoChild`) whether it holds the video Firefox's
 * Picture-in-Picture key would pick there, and the frame chosen is sent
 * that key's own message.
 */

const PIP_ENABLED_PREF = "media.videocontrols.picture-in-picture.enabled";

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
};
