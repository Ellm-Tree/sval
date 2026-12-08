/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * When a note or a reply was made, as its card and the Markup sidebar say
 * it (markup spec §3.2): the time today, the day and time this year, the
 * date before, and the full date and time for its tooltip.
 *
 * @param {?string} iso A record's `created`.
 * @param {Date} [now]
 * @returns {?{text: string, full: string, iso: string}} null for a time
 *   that does not read.
 */
export function whenOf(iso, now = new Date()) {
  const at = iso ? new Date(iso) : null;
  if (!at || Number.isNaN(at.getTime())) {
    return null;
  }
  let options = { dateStyle: "medium" };
  if (at.toDateString() === now.toDateString()) {
    options = { timeStyle: "short" };
  } else if (at.getFullYear() === now.getFullYear()) {
    options = {
      month: "short",
      day: "numeric",
      hour: "numeric",
      minute: "2-digit",
    };
  }
  return {
    text: new Intl.DateTimeFormat(undefined, options).format(at),
    full: new Intl.DateTimeFormat(undefined, {
      dateStyle: "full",
      timeStyle: "short",
    }).format(at),
    iso: at.toISOString(),
  };
}
