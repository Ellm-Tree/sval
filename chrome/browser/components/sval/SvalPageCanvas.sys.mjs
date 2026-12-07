/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Registers `SvalPageCanvas`, the actor `SvalSlide` asks about the page a box
 * slides beside (`SvalPageCanvasChild`). It has no parent side: the parent
 * only asks.
 */

let registered = false;

export const SvalPageCanvas = {
  /** Registers the actor. Runs once, at startup. */
  init() {
    if (registered) {
      return;
    }
    registered = true;
    // No remote types: a box slides beside Sval's own pages too, such as the
    // home page in the privileged about: process.
    ChromeUtils.registerWindowActor("SvalPageCanvas", {
      child: {
        esModuleURI:
          "moz-src:///browser/components/sval/SvalPageCanvasChild.sys.mjs",
      },
    });
  },
};
