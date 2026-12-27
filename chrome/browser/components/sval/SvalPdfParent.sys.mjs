/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { PDFJS_ORIGIN } from "moz-src:///browser/components/sval/SvalAgentPolicy.sys.mjs";
import { SvalPdfBar } from "moz-src:///browser/components/sval/SvalPdfBar.sys.mjs";

/**
 * Keeps the bar above a tab's PDF in step with the viewer (`SvalPdf`).
 */
export class SvalPdfParent extends JSWindowActorParent {
  #bar = null;
  #browser = null;
  #state = null;

  receiveMessage({ name, data }) {
    switch (name) {
      case "SvalPdf:Open":
        return this.#open();
      case "SvalPdf:Close":
        this.#close();
        break;
      case "SvalPdf:State":
        this.#state = data;
        this.#bar?.update(data);
        break;
    }
    return undefined;
  }

  didDestroy() {
    this.#close();
  }

  /**
   * Moves the bar along as the page goes to another window with its tab.
   *
   * @param {CustomEvent} event
   */
  handleEvent(event) {
    if (event.type !== "SwapDocShells") {
      return;
    }
    const next = event.detail;
    this.#close();
    next.addEventListener(
      "EndSwapDocShells",
      () => {
        if (this.#open()) {
          this.#bar.update(this.#state);
        }
      },
      { once: true }
    );
  }

  /**
   * Shows the bar.
   *
   * Any page's process can ask for one, so what the page is comes from the
   * browser's own record of it.
   *
   * @returns {boolean} Whether the window has one for this page: a PDF that
   *   is a tab's page does. An agent works the toolbar in the page, so a page
   *   in an agent's Workspace keeps the toolbar there.
   */
  #open() {
    this.#close();
    if (
      this.browsingContext.parent ||
      !this.manager.isCurrentGlobal ||
      this.manager.documentPrincipal.originNoSuffix !== PDFJS_ORIGIN
    ) {
      return false;
    }
    const browser = this.browsingContext.embedderElement;
    const container = browser?.closest(".browserContainer");
    if (
      !container ||
      browser.ownerDocument.documentElement.hasAttribute("data-sval-agent")
    ) {
      return false;
    }
    this.#browser = browser;
    browser.addEventListener("SwapDocShells", this);
    this.#bar = new SvalPdfBar(browser, container, (name, data) =>
      this.sendAsyncMessage(`SvalPdf:${name}`, data)
    );
    return true;
  }

  #close() {
    this.#browser?.removeEventListener("SwapDocShells", this);
    this.#browser = null;
    this.#bar?.remove();
    this.#bar = null;
  }
}
