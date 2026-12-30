/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

const { textFrom } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
);

const text = textFrom("sval/downloads.ftl");

/** A message comes back at once, with its values in place. */
add_task(function a_message_is_formatted_with_its_values() {
  Assert.equal(
    text("downloads-status-paused", { transfer: "1.5 of 20 MB" }),
    "Paused at 1.5 of 20 MB"
  );
});

/** Sval's name in a message is the brand's, which a fork replaces. */
add_task(function a_message_names_the_brand() {
  const name = Services.strings
    .createBundle("chrome://branding/locale/brand.properties")
    .GetStringFromName("brandShortName");
  Assert.ok(
    text("downloads-stopped-status").includes(name),
    "the message holds the brand's short name"
  );
});

/**
 * An id the file lacks is the caller's mistake, and shows as one in a
 * test, where a blank label would pass unseen.
 */
add_task(function an_id_the_file_lacks_throws() {
  Assert.throws(
    () => text("downloads-no-such-message"),
    /downloads-no-such-message/
  );
});

/**
 * The accented pseudo-language changes every Fluent message, which is how
 * text still written in code is found: it alone stays plain.
 */
add_task(function the_pseudo_language_reaches_the_text() {
  const plain = text("downloads-status-starting");
  Services.prefs.setStringPref("intl.l10n.pseudo", "accented");
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("intl.l10n.pseudo")
  );
  Assert.notEqual(text("downloads-status-starting"), plain);
});
