/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The tools that change how an agent's tab loads and draws: the cache and
 * emulation (developer tools spec §7, §8). They read nothing of the site's,
 * so they ask nothing (spec §2). Each is a row of `SvalAgentToolTable`, and
 * `SvalAgentEmulation` keeps and ends what they set.
 */

import {
  emulationOf,
  NETWORKS,
  setCacheOff,
  setColorScheme,
  setNetwork,
  setViewport,
} from "moz-src:///browser/components/sval/SvalAgentEmulation.sys.mjs";
import { refuseIfUserHolds } from "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs";
import { PAGE } from "moz-src:///browser/components/sval/SvalAgentToolCall.sys.mjs";
import {
  input,
  MOVES,
  TAB,
} from "moz-src:///browser/components/sval/SvalAgentToolSchema.sys.mjs";

/** The smallest and largest viewport side, in CSS pixels. */
const MIN_SIDE = 200;
const MAX_SIDE = 10_000;

/**
 * @param {object} call The `ToolCall`.
 * @returns {object} The result: what the tab emulates now.
 */
function emulating(call) {
  return call.reply({
    tab: call.tab,
    ...call.shown(),
    ...emulationOf(call.browser.browsingContext.browserId),
  });
}

export const setCache = {
  name: "set_cache",
  title: "Switch the cache",
  description:
    "Switch the tab's HTTP cache off (enabled: false), so every load in the tab fetches fresh copies from its sites, or back on. It stays off until you switch it on or the user takes control.",
  inputSchema: input(
    {
      tab: TAB,
      enabled: { type: "boolean", description: "Whether the cache is used." },
    },
    ["tab", "enabled"]
  ),
  annotations: MOVES,
  page: PAGE,
  run(call, { enabled }) {
    // Entering the page can wait on the user, who can take the tab
    // meanwhile, and a take ends only what was set before it.
    refuseIfUserHolds(call.browser);
    setCacheOff(call.browser.browsingContext.browserId, !enabled);
    return emulating(call);
  },
};

export const emulate = {
  name: "emulate",
  title: "Emulate a device",
  description:
    "Set the tab's viewport size, color scheme or network speed. Leave one out to keep it, or pass null to put back the tab's own. Each lasts until you change it or the user takes control.",
  inputSchema: input(
    {
      tab: TAB,
      viewport: {
        type: ["object", "null"],
        properties: {
          width: { type: "integer", minimum: MIN_SIDE, maximum: MAX_SIDE },
          height: { type: "integer", minimum: MIN_SIDE, maximum: MAX_SIDE },
          device_scale_factor: { type: "number", minimum: 0.5, maximum: 4 },
        },
        required: ["width", "height"],
        additionalProperties: false,
        description:
          "The page's size in CSS pixels, and its device pixel ratio.",
      },
      color_scheme: {
        type: ["string", "null"],
        enum: ["light", "dark", null],
        description: "The color scheme the page is told the user prefers.",
      },
      network: {
        type: ["string", "null"],
        enum: [...NETWORKS, null],
        description: "Offline, or a mobile network's speed.",
      },
    },
    ["tab"]
  ),
  annotations: MOVES,
  page: PAGE,
  run(call, { viewport, color_scheme: scheme, network }) {
    const { browser } = call;
    refuseIfUserHolds(browser);
    const browserId = browser.browsingContext.browserId;
    if (viewport !== undefined) {
      setViewport(browser, viewport);
    }
    if (scheme !== undefined) {
      setColorScheme(browserId, scheme);
    }
    if (network !== undefined) {
      setNetwork(browserId, network);
    }
    return emulating(call);
  },
};
