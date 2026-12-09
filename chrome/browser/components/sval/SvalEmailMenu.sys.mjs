/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * "Email <address>" in the page's context menu, for an email address selected
 * as plain text. It opens a new message to the address in the app the system
 * or the user's settings choose for `mailto:` links.
 *
 * It reads only the selection `nsContextMenu` already holds, when the menu
 * opens (`SvalPageMenu`), and adds nothing to the page, so a page cannot
 * tell it is there.
 */

/** RFC 5321's limit on a whole address. */
const MAX_ADDRESS = 254;

const LOCAL_CHAR = "[\\p{L}\\p{N}!#$%&'*+/=?^_`{|}~-]";
const DOMAIN_LABEL = String.raw`[\p{L}\p{N}](?:[\p{L}\p{N}-]*[\p{L}\p{N}])?`;

/**
 * A dot-atom local part, then a domain of at least two labels whose last is
 * letters, which keeps out `user@localhost` and IP literals: an address in
 * running text is on the public internet.
 */
const ADDRESS = new RegExp(
  `^${LOCAL_CHAR}+(?:\\.${LOCAL_CHAR}+)*@(?:${DOMAIN_LABEL}\\.)+\\p{L}{2,}$`,
  "u"
);

/**
 * What a selection drags in around an address in prose: quotes, brackets,
 * and the sentence's own punctuation after it.
 */
const WRAPPING = /^[\s<(["'“‘]+|[\s>)\]"'”’.,;:!?]+$/gu;

/**
 * The email address `text` is, once the quotes, brackets and punctuation a
 * selection picks up around one are dropped, or null when it is anything
 * more or less than one address.
 *
 * @param {string} text
 * @returns {string|null}
 */
export function emailAddressIn(text) {
  let address = text.replace(WRAPPING, "");
  if (/^mailto:/i.test(address)) {
    address = address.slice("mailto:".length);
  }
  if (address.length > MAX_ADDRESS || !ADDRESS.test(address)) {
    return null;
  }
  return address;
}

/**
 * The `mailto:` URL that starts a message to `address`. The local part may
 * hold `?`, `#`, `%` or `&`, which a `mailto:` URL reads as its own syntax
 * (RFC 6068 §2), so everything but the `@` is escaped.
 *
 * @param {string} address
 * @returns {string}
 */
export function mailtoFor(address) {
  return `mailto:${encodeURIComponent(address).replace("%40", "@")}`;
}

export const SvalEmailMenu = {
  /**
   * The address the page menu's "Email <address>" writes to: the selection
   * `menu` opened on, when it is one email address outside a link, since a
   * link has its own items for its address. Null where the item does not
   * show.
   *
   * @param {object} menu A window's `nsContextMenu`.
   * @returns {string|null}
   */
  addressFromMenu(menu) {
    return menu?.isTextSelected && !menu.onLink
      ? emailAddressIn(menu.selectionInfo.fullText)
      : null;
  },

  /**
   * Hands a message to `address` to the `mailto:` handler, as Firefox's own
   * "Email Link…" does (`MailIntegration`), so the user's choice in Settings
   * and Gecko's ask-first dialog apply. The system principal is the user's
   * own click in the browser's menu; the page asked for nothing.
   *
   * @param {string} address
   * @param {BrowsingContext} browsingContext The page's, where a dialog shows.
   */
  compose(address, browsingContext) {
    Cc["@mozilla.org/uriloader/external-protocol-service;1"]
      .getService(Ci.nsIExternalProtocolService)
      .loadURI(
        Services.io.newURI(mailtoFor(address)),
        Services.scriptSecurityManager.getSystemPrincipal(),
        null,
        browsingContext
      );
  },
};
