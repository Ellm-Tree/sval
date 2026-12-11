/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { PictureInPictureChild } from "resource://gre/actors/PictureInPictureChild.sys.mjs";

/**
 * Answers `SvalMediaVideo` for one frame: whether it holds a video with a
 * picture that Firefox's Picture-in-Picture key would open, and whether
 * that video plays.
 */
export class SvalMediaVideoChild extends JSWindowActorChild {
  receiveMessage(message) {
    if (message.name != "SvalMediaVideo:Find") {
      return null;
    }
    const doc = this.document;
    if (!doc) {
      return null;
    }
    // The launcher's own choice, so the frame named here holds the video
    // its `PictureInPicture:KeyToggle` opens.
    const video = this.contentWindow.windowGlobalChild
      .getActor("PictureInPictureLauncher")
      .findVideoToPiP(doc);
    // A `<video>` that plays only sound, as an audio player can use, has
    // no picture to watch: its `videoWidth` stays 0.
    if (!video?.videoWidth) {
      return null;
    }
    return { playing: PictureInPictureChild.videoIsPlaying(video) };
  }
}
