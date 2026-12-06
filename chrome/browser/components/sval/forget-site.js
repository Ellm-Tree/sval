/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Forget this site's confirm in a browser window's modal box
 * (`forget-site.xhtml`). `window.arguments[0]` is what
 * `SvalForgetSite.confirm` asks with: the words, `hold`, which a press of
 * the answer calls and which keeps the card up while it answers true, and
 * `shown`, which takes the well and the answer to draw in. The answer is
 * `result`, "ok", and anything else is a cancel.
 *
 * Every string is set as text, never parsed as markup: the title names a
 * site, which is not Sval's.
 */

"use strict";

const SvalForgetSitePage = {
  start() {
    const args = window.arguments?.[0] ?? {};
    const card = document.querySelector("sval-dialog");
    card.state = String(args.state ?? "forget");
    const title = String(args.title ?? "");
    document.getElementById("sval-forget-title").textContent = title;
    // `SubDialog` follows `DOMTitleChanged`, so the frame is named for it.
    document.title = title;
    document.getElementById("sval-forget-body").textContent = String(
      args.body ?? ""
    );
    const ok = card.querySelector('[data-button="ok"]');
    ok.textContent = String(args.ok ?? "");
    const cancel = card.querySelector('[data-button="cancel"]');
    cancel.addEventListener("click", () => window.close());
    ok.addEventListener("click", () => {
      if (ok.getAttribute("aria-disabled") === "true" || args.hold?.()) {
        return;
      }
      args.result = "ok";
      window.close();
    });
    // The well's figures arrive and change while the card is up, and
    // `SubDialog` measured the page once, at load.
    const details = document.getElementById("sval-forget-details");
    new ResizeObserver(() => {
      if (document.readyState === "complete") {
        const focused = document.activeElement;
        window.resizeDialog?.();
        focused?.focus();
      }
    }).observe(card);
    // A danger question's safe answer has the focus, so a stray Enter
    // forgets nothing.
    card.defaultFocus = cancel;
    card.focusDefault();
    args.shown?.({ details, ok });
  },
};

if (document.readyState === "loading") {
  document.addEventListener(
    "DOMContentLoaded",
    () => SvalForgetSitePage.start(),
    { once: true }
  );
} else {
  SvalForgetSitePage.start();
}
