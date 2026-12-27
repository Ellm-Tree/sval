/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The PDF viewer's toolbar as part of the window (`SvalPdfBar`).
 *
 * The viewer keeps its own toolbar in the page, out of sight, and stays the
 * one source of what each control does and whether it is on. `SvalPdfChild`
 * reads that toolbar and works it. `SvalPdfParent` hands what it reads to the
 * bar above the page, and the bar's clicks back.
 *
 * A PDF's document has the PDF's own address, which no actor's `matches` can
 * tell from a web page's, so `PdfStreamConverter` starts the actor itself
 * once the viewer has loaded.
 */

const ACTOR = "SvalPdf";

let registered = false;

export const SvalPdf = {
  /** Registers the actor. Called once, before any page can load. */
  registerActor() {
    if (registered) {
      return;
    }
    registered = true;
    ChromeUtils.registerWindowActor(ACTOR, {
      parent: {
        esModuleURI: "moz-src:///browser/components/sval/SvalPdfParent.sys.mjs",
      },
      child: {
        esModuleURI: "moz-src:///browser/components/sval/SvalPdfChild.sys.mjs",
      },
      allFrames: true,
    });
  },
};
