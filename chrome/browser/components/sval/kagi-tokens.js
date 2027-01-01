/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Says when the private-window allowance resets. The page has the system
 * principal, so it reads the date from `SvalKagiPrivacyPass` itself.
 */
const { SvalKagiPrivacyPass } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalKagiPrivacyPass.sys.mjs"
);
const { onLanguageChange } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);

const until = SvalKagiPrivacyPass.outUntil();

/**
 * Names the day in the page's line, as the line's own message: Gecko then
 * writes the line, and writes it again when Sval's language changes. The
 * day is written in the language of the moment, so a change names it again.
 */
function showReset() {
  const date = new Date(until).toLocaleDateString(undefined, {
    month: "long",
    day: "numeric",
  });
  document.l10n.setAttributes(
    document.getElementById("sval-kagi-tokens-reset"),
    "settings-kagi-tokens-reset",
    { date }
  );
}

if (until > Date.now()) {
  showReset();
  onLanguageChange(window, showReset);
}
