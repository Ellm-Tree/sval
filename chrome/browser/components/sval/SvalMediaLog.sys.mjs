/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Logs each camera, microphone and speaker request a page makes, and how it
 * was answered, so a device Sval did not offer can be traced from the log
 * after the fact.
 *
 * `WebRTCParent` calls in as each request arrives and is answered. A request
 * lists the devices that fit the page's constraints: a page that asks for one
 * device by id gets a list of one. The page's own `enumerateDevices` is
 * filtered later, in `MediaDevices::FilterExposedDevices`, and none of that
 * filtering shows here.
 *
 * A capture device's name is the hardware's and says nothing about what the
 * user is browsing, so the lines name each device. A screen share's list is
 * windows and screens, whose names are window titles, so it is counted
 * instead. Nothing is logged for a private window's request.
 */

import { SvalLog } from "moz-src:///browser/components/sval/SvalLog.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  PrivateBrowsingUtils: "resource://gre/modules/PrivateBrowsingUtils.sys.mjs",
});

/**
 * @param {JSWindowActorParent} actor The `WebRTCParent` the request came to.
 * @returns {boolean} Whether its tab is in a private window.
 */
function isPrivate(actor) {
  const browser = actor.browsingContext.top.embedderElement;
  return !browser || lazy.PrivateBrowsingUtils.isBrowserPrivate(browser);
}

/**
 * The request's devices by kind, each as the log shows it.
 *
 * @param {object} request The `webrtc:Request` message's data.
 * @returns {Array<[string, string[]]>} Each kind the request asks for, with
 *   its devices' names in the request's order, most fitting first.
 */
function kinds(request) {
  const video = request.sharingScreen ? "screens" : "cameras";
  const lists = [
    [video, request.videoInputDevices],
    ["mics", request.audioInputDevices],
    ["speakers", request.audioOutputDevices],
  ];
  return lists
    .filter(([, devices]) => devices?.length)
    .map(([kind, devices]) => [
      kind,
      kind === "screens"
        ? [`${devices.length} windows and screens`]
        : devices.map(device => device.name),
    ]);
}

export const SvalMediaLog = {
  /**
   * @param {JSWindowActorParent} actor
   * @param {object} request The `webrtc:Request` message's data.
   */
  request(actor, request) {
    if (isPrivate(actor)) {
      return;
    }
    const listed = kinds(request)
      .map(([kind, devices]) => `${kind} [${devices.join(", ")}]`)
      .join(", ");
    SvalLog.info(`media request ${request.callID}: ${listed}`);
  },

  /**
   * @param {JSWindowActorParent} actor
   * @param {object} request The `webrtc:Request` message's data.
   * @param {Array<number|string>} indexes The `deviceIndex` of each device
   *   the answer allows.
   * @param {string} how What answered: the prompt or a saved permission.
   */
  allowed(actor, request, indexes, how) {
    if (isPrivate(actor)) {
      return;
    }
    const lists = [
      [request.sharingScreen ? "screen" : "camera", request.videoInputDevices],
      ["mic", request.audioInputDevices],
      ["speaker", request.audioOutputDevices],
    ];
    const chosen = [];
    for (const index of indexes) {
      for (const [kind, devices] of lists) {
        const device = devices?.find(d => d.deviceIndex == index);
        if (device) {
          chosen.push(kind === "screen" ? kind : `${kind} ${device.name}`);
          break;
        }
      }
    }
    SvalLog.info(
      `media request ${request.callID} allowed by ${how}: ${chosen.join(", ")}`
    );
  },

  /**
   * @param {JSWindowActorParent} actor
   * @param {object} request The `webrtc:Request` message's data.
   * @param {boolean} [noOSPermission] Whether the system refused Sval the
   *   device, rather than the user or the site's saved Block.
   */
  blocked(actor, request, noOSPermission = false) {
    if (isPrivate(actor)) {
      return;
    }
    SvalLog.info(
      `media request ${request.callID} blocked` +
        (noOSPermission ? ": the system denied Sval the device" : "")
    );
  },
};
