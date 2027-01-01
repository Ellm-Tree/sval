/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Direct sync (direct sync spec): this computer's connections to the user's
 * other devices on the same network.
 *
 * Three parts do the work. `sval-direct`, a helper started here, owns every
 * socket and never sees a key. The engine's worker holds each connection's
 * protocol. This module carries bytes between the two, and decides whom to
 * connect to and which of two connections to keep.
 */

import {
  clearInterval,
  clearTimeout,
  setInterval,
  setTimeout,
} from "resource://gre/modules/Timer.sys.mjs";
import {
  SvalLog,
  describeError,
} from "moz-src:///browser/components/sval/SvalLog.sys.mjs";
import { SvalClock } from "moz-src:///browser/components/sval/SvalClock.sys.mjs";
import { SvalProcessInstance } from "moz-src:///browser/components/sval/SvalEngine.sys.mjs";
import { SvalSerialQueue } from "moz-src:///browser/components/sval/SvalSerialQueue.sys.mjs";
import { SvalSettingsRegistry } from "moz-src:///browser/components/sval/SvalSettingsRegistry.sys.mjs";
import { SYNC_DOCUMENT } from "moz-src:///browser/components/sval/SvalTree.sys.mjs";
import { KEY_PREFIX as NAME_PREFIX } from "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs";
import { toHex } from "moz-src:///browser/components/sval/SvalBytes.sys.mjs";
import {
  PLACES_PREF,
  SvalDirectPlaces,
} from "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs";
import { encodeFrame } from "moz-src:///browser/components/sval/SvalAgentWire.sys.mjs";
import {
  drain,
  environment,
  helperPath,
  readFrame,
} from "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs";
import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/settings-sync.ftl");

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  Subprocess: "resource://gre/modules/Subprocess.sys.mjs",
  removeNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
  showNotice: "moz-src:///browser/components/sval/SvalAppNotices.sys.mjs",
});

const { SETTINGS_DOCUMENT } = SvalSettingsRegistry;

/** Whether this device syncs directly. This device's own, and never synced. */
export const DIRECT_PREF = "browser.sval.direct.enabled";

/** Whether this device's user has answered whether to sync directly. */
export const ASKED_PREF = "browser.sval.direct.asked";

/** The notice that offers direct sync, by its `SvalAppNotices` key. */
const OFFER_NOTICE = "crosslink-offer";

/** The port this device listens at, kept so a firewall rule goes on working. */
export const PORT_PREF = "browser.sval.direct.port";

/** The setting each computer says where it can be reached under. */
export const ADDRESSES_PREFIX = "sval.device.direct.";

/** Notified when a device connects or goes. */
export const DIRECT_TOPIC = "sval-direct-changed";

/** The protocol spoken with the helper (`HELLO` in its `serve.rs`). */
const HELPER_HELLO = 1;

/** How often a held connection is checked. */
const TICK_MS = 5000;

/** How long after a place waits its connection is advanced (spec §6.1). */
const PLACE_WAIT_MS = 1000;

/** How long this device's addresses hold still before they are published. */
const SETTLED_MS = 60 * 1000;

/** The first wait before a device is tried again, which doubles to the last. */
const RETRY_FIRST_MS = 5000;
const RETRY_LAST_MS = 5 * 60 * 1000;

/**
 * How long a computer found on the network is kept after word that it has
 * gone. Anyone on the network can send that word, so a computer that
 * announces itself again within it is never dropped.
 */
const GONE_MS = 60 * 1000;

/** How long after the helper ends another is started. */
const RESTART_MS = 30 * 1000;

/** The most of one device's addresses that are tried. */
const MOST_ADDRESSES = 8;

/** How many bytes one frame to the helper carries, below its limit in base64. */
const CHUNK = 512 * 1024;

const OBSERVED = ["network:link-status-changed", "wake_notification"];

/**
 * Where a computer says it can be reached, as addresses with its port.
 *
 * @param {*} value The setting another device wrote.
 * @returns {string[]} Empty for a value in another form.
 */
export function placesOf(value) {
  const { port, addresses } = Object(value);
  if (
    !Number.isInteger(port) ||
    port < 1 ||
    port > 65535 ||
    !Array.isArray(addresses)
  ) {
    return [];
  }
  return addresses
    .filter(address => typeof address === "string")
    .slice(0, MOST_ADDRESSES)
    .map(address =>
      address.includes(":") ? `[${address}]:${port}` : `${address}:${port}`
    );
}

/**
 * A found computer's addresses once a sighting has named `heard`. Anyone on
 * the network can copy an announcement and name other addresses under it, so
 * none is dropped for a later sighting's sake. One joins in place of the
 * oldest that failed to reach the computer, so a copy can never push out an
 * address that works, and one that has stopped working makes room. One that
 * has ever proved itself is never pushed out.
 *
 * @param {string[]} had The addresses held, the earliest first.
 * @param {string[]} heard The sighting's.
 * @param {Set<string>} failed Those of `had` whose last try failed.
 * @param {Set<string>} proved Those of `had` that have proved themselves.
 * @returns {string[]}
 */
export function joinPlaces(had, heard, failed, proved) {
  const places = [...had];
  for (const place of heard) {
    if (places.includes(place)) {
      continue;
    }
    if (places.length >= MOST_ADDRESSES) {
      const stale = places.findIndex(
        one => failed.has(one) && !proved.has(one)
      );
      if (stale < 0) {
        continue;
      }
      places.splice(stale, 1);
    }
    places.push(place);
  }
  return places;
}

/**
 * The connections to close when one device is joined by several.
 *
 * When each of two devices opened one to the other, both keep the one the
 * lower id opened, which the engine answers as `isKept`. Of several this
 * device opened, at a computer's several addresses, it keeps the first. The
 * other end leaves that choice to the device that opened them, so the two
 * never close different ones.
 *
 * @param {object[]} joined `{ opened, isKept }` each, the earliest first.
 * @returns {object[]}
 */
export function surplus(joined) {
  const kept = joined.some(one => one.isKept)
    ? joined.filter(one => one.isKept)
    : joined;
  const first = kept.find(one => one.opened);
  return joined.filter(
    one => !kept.includes(one) || (one.opened && one !== first)
  );
}

/**
 * The key of a computer found on the network. A stranger picks the name, so
 * it is kept apart from the device ids.
 *
 * @param {string} name As announced.
 * @returns {string}
 */
const foundKey = name => `found:${name}`;

/** Direct sync over one engine, from one start of the helper to its end. */
class Run {
  #engine;
  #options;
  #onEnd;

  #proc = null;
  #ended = false;

  /**
   * Work with the engine and its connections, in order. Each step's bytes
   * are sealed under a counter, so they are sent in the order they were made.
   */
  #steps = new SvalSerialQueue("direct sync");

  /** The port the helper listens at, or null when it does not. */
  #port = null;

  /** Whether the helper takes connections to open. */
  #ready = false;

  /**
   * Every socket that is open or opening, by id, the earliest first:
   * `{ id, opened, target, device, isKept }`. `opened` is whether this
   * device opened it, for `target`, and `device` the other end once it has
   * proved that it holds the sync key.
   */
  #connections = new Map();
  #opened = 0;

  /**
   * The computers to connect to, by device id for a saved address and by
   * {@link foundKey} for one found on this network: `{ saved, places, device,
   * wait, timer, gone, failed, proved }`. `device` is null for a found one
   * until it has joined, `gone` runs once word that a found one has gone is
   * old, `failed` holds the places whose last try ended before the other end
   * proved itself, and `proved` those where it ever has.
   */
  #targets = new Map();

  #tick = null;
  #placeWait = null;
  #addresses = null;
  #settling = null;

  /**
   * @param {object} engine The profile's engine.
   * @param {object} options As {@link SvalDirectSync} takes.
   * @param {Function} onEnd Called once when the helper ends by itself.
   */
  constructor(engine, options, onEnd) {
    this.#engine = engine;
    this.#options = options;
    this.#onEnd = onEnd;
  }

  /** The hex ids of the devices connected now. */
  get devices() {
    return new Set(
      [...this.#connections.values()]
        .map(connection => connection.device)
        .filter(Boolean)
    );
  }

  /** The port other devices reach this one at, or null. */
  get port() {
    return this.#port;
  }

  async start() {
    const command = this.#options.command ?? helperPath("sval-direct");
    if (!(await IOUtils.exists(command))) {
      throw new Error("the direct sync helper is not beside the browser");
    }
    const proc = await lazy.Subprocess.call({
      command,
      arguments: [],
      environment: environment(),
      stderr: "pipe",
    });
    this.#proc = proc;
    if (this.#ended) {
      proc.stdin.close().catch(() => {});
      return;
    }
    drain(proc.stderr);
    this.#ask({
      hello: HELPER_HELLO,
      build: Services.appinfo.appBuildID,
      loopback: !!this.#options.loopback,
    });
    const { hello } = await readFrame(proc.stdout);
    if (hello !== HELPER_HELLO && hello !== HELPER_HELLO - 1) {
      // A Linux package upgrade replaced the helper under this browser.
      throw new Error("the direct sync helper speaks another protocol");
    }
    this.#listen(proc.stdout);
    const port = Services.prefs.getIntPref(PORT_PREF, 0);
    this.#ask({ op: "listen", port: this.#options.loopback ? 0 : port });
  }

  stop() {
    this.#end();
  }

  #end() {
    if (this.#ended) {
      return false;
    }
    this.#ended = true;
    clearInterval(this.#tick);
    clearTimeout(this.#placeWait);
    clearTimeout(this.#settling);
    for (const target of this.#targets.values()) {
      clearTimeout(target.timer);
      clearTimeout(target.gone);
    }
    const ids = [...this.#connections.keys()];
    const had = this.devices.size;
    this.#connections.clear();
    if (ids.length && !this.#engine.terminated) {
      this.#engine.closeDirect(ids).catch(() => {});
    }
    // The helper closes every socket and exits once its stdin has closed.
    this.#proc?.stdin.close().catch(() => {});
    if (had) {
      Services.obs.notifyObservers(null, DIRECT_TOPIC);
    }
    return true;
  }

  /** @param {object} message A frame for the helper. */
  #ask(message) {
    this.#proc?.stdin.write(encodeFrame(message)).catch(() => {
      // The helper has gone, which its output ending reports.
    });
  }

  /** @param {object} pipe The helper's output, read until it ends. */
  async #listen(pipe) {
    let why = "it exited";
    try {
      while (!this.#ended) {
        // Awaited, so a device that sends faster than the engine takes it in
        // is held up at its own socket.
        await this.#hear(await readFrame(pipe));
      }
    } catch (err) {
      why = describeError(err);
    }
    if (this.#end()) {
      SvalLog.warn(`the direct sync helper ended: ${why}`);
      this.#onEnd();
    }
  }

  async #hear(message) {
    if (this.#ended) {
      return;
    }
    switch (message.event) {
      case "listening":
        await this.#listening(message.port);
        break;
      case "not-listening":
        SvalLog.warn(`direct sync can't listen: ${message.error}`);
        // This computer still connects to the others.
        this.#ready = true;
        this.look();
        break;
      case "not-finding":
        SvalLog.warn(`direct sync can't search this network: ${message.error}`);
        break;
      case "addresses":
        this.#settle(message.addresses);
        break;
      case "found":
        await this.#found(message);
        break;
      case "lost":
        this.#lose(foundKey(message.name));
        break;
      case "opened":
        await this.#open(message.id);
        break;
      case "data":
        await this.#step(message.id, () =>
          this.#engine.receiveDirect(
            message.id,
            Uint8Array.fromBase64(message.data)
          )
        );
        break;
      case "closed":
        this.#closed(message.id);
        break;
    }
  }

  async #listening(port) {
    this.#port = port;
    this.#ready = true;
    if (!this.#options.loopback) {
      Services.prefs.setIntPref(PORT_PREF, port);
    }
    this.look();
    const nonce = crypto.getRandomValues(new Uint8Array(16));
    const tag = await this.#engine.directTag(nonce);
    this.#ask({ op: "find", nonce: toHex(nonce), tag: toHex(tag) });
  }

  /**
   * Reads this device's addresses again and tries every device now: the
   * network has changed, or the computer has woken.
   */
  look() {
    this.#ask({ op: "look" });
    for (const target of this.#targets.values()) {
      target.wait = RETRY_FIRST_MS;
      this.#dial(target);
    }
  }

  // Where the other devices are.

  async #found({ name, nonce, tag, at }) {
    const expected = await this.#engine.directTag(Uint8Array.fromHex(nonce));
    // Another tag is another user's computer.
    if (!this.#ended && toHex(expected) === tag) {
      const had = this.#targets.get(foundKey(name));
      const places = had
        ? joinPlaces(had.places, at, had.failed, had.proved)
        : at;
      // One pushed out has no try left to remember.
      for (const place of had?.failed ?? []) {
        if (!places.includes(place)) {
          had.failed.delete(place);
        }
      }
      this.#aim(foundKey(name), places, null);
    }
  }

  /**
   * Takes in where the other devices say they can be reached.
   *
   * @param {Map<string, string[]>} saved Addresses by hex device id.
   */
  setSaved(saved) {
    for (const [key, target] of this.#targets) {
      if (target.saved && !saved.has(key)) {
        this.#forget(key);
      }
    }
    for (const [device, places] of saved) {
      this.#aim(device, places, device);
    }
  }

  #aim(key, places, device) {
    const had = this.#targets.get(key);
    clearTimeout(had?.gone);
    if (had) {
      had.gone = null;
    }
    if (had && had.places.join() === places.join()) {
      return;
    }
    const target = had ?? {
      saved: !!device,
      device,
      timer: null,
      gone: null,
      failed: new Set(),
      proved: new Set(),
    };
    target.places = places;
    target.wait = RETRY_FIRST_MS;
    this.#targets.set(key, target);
    this.#dial(target);
  }

  #forget(key) {
    clearTimeout(this.#targets.get(key)?.timer);
    clearTimeout(this.#targets.get(key)?.gone);
    this.#targets.delete(key);
  }

  /** @param {string} key A found computer said to have gone. */
  #lose(key) {
    const target = this.#targets.get(key);
    if (!target || target.gone) {
      return;
    }
    target.gone = setTimeout(() => {
      if (this.#targets.get(key) === target) {
        this.#forget(key);
      }
    }, GONE_MS);
  }

  /**
   * Connects to `target` at every address at once, unless its device is
   * connected or being tried.
   *
   * @param {object} target One of `#targets`.
   */
  #dial(target) {
    clearTimeout(target.timer);
    target.timer = null;
    const trying = [...this.#connections.values()].some(
      one => one.target === target
    );
    if (
      this.#ended ||
      !this.#ready ||
      trying ||
      (target.device && this.devices.has(target.device))
    ) {
      return;
    }
    for (const at of target.places) {
      const id = `o${++this.#opened}`;
      this.#connections.set(id, {
        id,
        opened: true,
        target,
        at,
        device: null,
        isKept: false,
      });
      this.#ask({ op: "connect", id, at });
    }
  }

  /** @param {object} target Tried again later, once nothing to it is open. */
  #retry(target) {
    const live = [...this.#targets.values()].includes(target);
    const trying = [...this.#connections.values()].some(
      one => one.target === target
    );
    if (this.#ended || !live || trying || target.timer) {
      return;
    }
    target.timer = setTimeout(() => this.#dial(target), target.wait);
    target.wait = Math.min(target.wait * 2, RETRY_LAST_MS);
  }

  // The connections.

  async #open(id) {
    const opened = id.startsWith("o");
    if (!opened) {
      this.#connections.set(id, {
        id,
        opened,
        target: null,
        device: null,
        isKept: false,
      });
    }
    this.#tick ??= setInterval(() => this.advance(), TICK_MS);
    await this.#step(id, () =>
      this.#engine.openDirect(id, SYNC_DOCUMENT, opened)
    );
  }

  /**
   * Runs one step of connection `id` after those before it.
   *
   * @param {string} id
   * @param {Function} work Asks the engine, for the step.
   * @returns {Promise<void>}
   */
  #step(id, work) {
    return this.#steps.run(async () => {
      if (this.#ended || !this.#connections.has(id)) {
        return;
      }
      try {
        this.#took(await work());
      } catch (err) {
        SvalLog.warn(`a direct sync step failed: ${describeError(err)}`);
        this.#close(id);
      }
    });
  }

  /**
   * Gives every connection what its other end lacks: this device's copies
   * have been saved, or it is time to check on them.
   */
  advance() {
    this.#steps.post(async () => {
      if (this.#ended || !this.#connections.size) {
        return;
      }
      try {
        for (const step of await this.#engine.advanceDirect()) {
          this.#took(step);
        }
      } catch (err) {
        SvalLog.warn(`direct sync did not advance: ${describeError(err)}`);
      }
    });
  }

  /** @param {object} step As the worker answers. */
  #took(step) {
    const connection = this.#connections.get(step.id);
    if (this.#ended || !connection) {
      return;
    }
    if (step.closed) {
      SvalLog.debug(`a direct connection ended: ${step.closed}`);
      this.#close(step.id);
      return;
    }
    for (let at = 0; at < step.output.length; at += CHUNK) {
      this.#ask({
        op: "send",
        id: step.id,
        data: step.output.subarray(at, at + CHUNK).toBase64(),
      });
    }
    if (step.changed) {
      this.#engine.requestArrivalPass();
    }
    if (step.other && !connection.device) {
      this.#joined(connection, step);
    }
    if (step.places?.length) {
      const passed = SvalDirectPlaces.take(step.places);
      const others = [...this.#connections.values()]
        .filter(one => one.device && one.id !== step.id)
        .map(one => one.id);
      this.#place(others, passed);
    }
  }

  /**
   * Sends where tabs are being read to every device connected now.
   *
   * @param {object[]} places
   */
  sendPlaces(places) {
    const ids = [...this.#connections.values()]
      .filter(one => one.device)
      .map(one => one.id);
    this.#place(ids, places);
  }

  /**
   * @param {string[]} ids
   * @param {object[]} places
   */
  #place(ids, places) {
    if (!ids.length || !places.length) {
      return;
    }
    this.#steps.post(async () => {
      if (this.#ended) {
        return;
      }
      try {
        const { steps, waits } = await this.#engine.placeDirect(ids, places);
        for (const step of steps) {
          this.#took(step);
        }
        if (waits && !this.#placeWait) {
          this.#placeWait = setTimeout(() => {
            this.#placeWait = null;
            this.advance();
          }, PLACE_WAIT_MS);
        }
      } catch (err) {
        SvalLog.warn(`a place did not send: ${describeError(err)}`);
      }
    });
  }

  #joined(connection, { id, other, isKept }) {
    connection.device = other;
    connection.isKept = isKept;
    this.#ask({ op: "proved", id });
    if (connection.target) {
      connection.target.device = other;
      connection.target.wait = RETRY_FIRST_MS;
      connection.target.failed.delete(connection.at);
      connection.target.proved.add(connection.at);
    }
    const joined = [...this.#connections.values()].filter(
      one => one.device === other
    );
    for (const extra of surplus(joined)) {
      this.#close(extra.id);
    }
    if (this.#connections.has(id)) {
      this.#place([id], SvalDirectPlaces.all());
    }
    SvalLog.debug(`direct sync: ${this.devices.size} devices connected`);
    Services.obs.notifyObservers(null, DIRECT_TOPIC);
  }

  /**
   * Closes a connection.
   *
   * @param {string} id
   */
  #close(id) {
    this.#ask({ op: "close", id });
    this.#closed(id);
  }

  /** @param {string} id A connection whose socket has closed. */
  #closed(id) {
    const connection = this.#connections.get(id);
    if (!connection) {
      return;
    }
    this.#connections.delete(id);
    this.#engine.closeDirect([id]).catch(() => {});
    if (!this.#connections.size) {
      clearInterval(this.#tick);
      this.#tick = null;
    }
    const { device } = connection;
    if (connection.target && !device) {
      connection.target.failed.add(connection.at);
    }
    for (const target of this.#targets.values()) {
      if (
        target === connection.target ||
        (device && target.device === device)
      ) {
        this.#retry(target);
      }
    }
    if (device && !this.devices.has(device)) {
      Services.obs.notifyObservers(null, DIRECT_TOPIC);
    }
  }

  // Where this device is.

  /**
   * Publishes this device's addresses once they have held still, so a laptop
   * moving between networks costs one write for each.
   *
   * @param {string[]} addresses Sorted, as the helper lists them.
   */
  #settle(addresses) {
    if (!this.#port || this.#addresses?.join() === addresses.join()) {
      return;
    }
    this.#addresses = addresses;
    clearTimeout(this.#settling);
    this.#settling = setTimeout(
      () =>
        this.#publish({ port: this.#port, addresses }).catch(err =>
          SvalLog.warn(`addresses did not publish: ${describeError(err)}`)
        ),
      SETTLED_MS
    );
  }

  async #publish(value) {
    const key = ADDRESSES_PREFIX + this.#engine.deviceIdHex;
    const synced = await this.#engine.settings(SETTINGS_DOCUMENT);
    const valueJson = JSON.stringify(value);
    if (this.#ended || JSON.stringify(synced[key]) === valueJson) {
      return;
    }
    await this.#engine.mutate({
      kind: "setSetting",
      document: SETTINGS_DOCUMENT,
      key,
      valueJson,
      now: SvalClock.now(),
    });
  }
}

/**
 * Direct sync for an engine: one {@link Run} at a time, while the user has it
 * on, this device syncs through a folder, and another device does too.
 */
export class SvalDirectSync {
  #engine;
  #options;
  #run = null;
  #restart = null;
  #stops = [];
  #started = false;

  /** The other devices' names and addresses have been read. */
  #others = { any: false, saved: new Map() };

  /**
   * Whether the user is still to be offered direct sync: this device synced
   * when Sval started, and nobody has answered. A folder chosen while Sval
   * runs asks in its own way, so it never brings the offer.
   */
  #offers = false;

  /**
   * @param {object} engine The profile's engine, settings sync started.
   * @param {object} [options]
   * @param {string} [options.command] The helper, for a test.
   * @param {boolean} [options.loopback] Stay on this machine alone, for a
   *   test.
   * @param {object} [options.settings] The profile's `SvalLocalSettings`
   *   store. With it, a user who has not answered is offered direct sync.
   */
  constructor(engine, options = {}) {
    this.#engine = engine;
    this.#options = options;
  }

  /** The hex ids of the devices connected now. */
  get devices() {
    return this.#run?.devices ?? new Set();
  }

  /** The port other devices reach this one at, or null. */
  get port() {
    return this.#run?.port ?? null;
  }

  async start() {
    if (this.#started) {
      return;
    }
    this.#started = true;
    const engine = this.#engine;
    // A first run still under way asks about it itself. A profile that never
    // had one records none as done.
    const { settings } = this.#options;
    this.#offers =
      !!settings &&
      (settings.firstRunDone || !settings.firstRunStarted) &&
      engine.shares &&
      !this.#isOn &&
      !Services.prefs.getBoolPref(ASKED_PREF, false);
    const observer = {
      observe: (_subject, topic) => {
        if (topic === "quit-application") {
          this.stop();
        } else {
          this.#run?.look();
        }
      },
    };
    for (const topic of [...OBSERVED, "quit-application"]) {
      Services.obs.addObserver(observer, topic);
      this.#stops.push(() => Services.obs.removeObserver(observer, topic));
    }
    const read = () =>
      this.#readOthers().catch(err =>
        SvalLog.warn(`device addresses did not read: ${describeError(err)}`)
      );
    Services.prefs.addObserver(DIRECT_PREF, read);
    const placesSwitched = () => SvalDirectPlaces.forget();
    Services.prefs.addObserver(PLACES_PREF, placesSwitched);
    const answered = () => this.#withdrawOffer();
    Services.prefs.addObserver(ASKED_PREF, answered);
    this.#stops.push(
      () => Services.prefs.removeObserver(DIRECT_PREF, read),
      () => Services.prefs.removeObserver(PLACES_PREF, placesSwitched),
      () => Services.prefs.removeObserver(ASKED_PREF, answered),
      engine.addSavedListener(() => this.#run?.advance()),
      engine.addSharingListener(() => {
        // Each connection is made under the key and folder it started with.
        this.#halt();
        this.#withdrawOffer();
        this.#update();
      }),
      engine.addDocumentListener(SETTINGS_DOCUMENT, report => {
        if (report.changedIds?.length || report.removedIds?.length) {
          read();
        }
      })
    );
    await this.#readOthers();
  }

  stop() {
    this.#started = false;
    this.#withdrawOffer();
    for (const stop of this.#stops.splice(0)) {
      stop();
    }
    this.#halt();
  }

  /** Reads which other devices there are and where each can be reached. */
  async #readOthers() {
    const own = this.#engine.deviceIdHex;
    const synced = await this.#engine.settings(SETTINGS_DOCUMENT);
    if (!this.#started) {
      return;
    }
    let any = false;
    const saved = new Map();
    for (const [key, value] of Object.entries(synced)) {
      if (key.startsWith(NAME_PREFIX)) {
        any ||= !!value && key.slice(NAME_PREFIX.length) !== own;
      } else if (key.startsWith(ADDRESSES_PREFIX)) {
        const device = key.slice(ADDRESSES_PREFIX.length);
        const places = device === own ? [] : placesOf(value);
        if (places.length) {
          saved.set(device, places);
        }
      }
    }
    this.#others = { any: any || !!saved.size, saved };
    if (this.#offers && this.#others.any) {
      this.#offers = false;
      this.#showOffer();
    }
    this.#update();
    this.#run?.setSaved(saved);
    if (!this.#isOn && synced[ADDRESSES_PREFIX + own]) {
      // The other devices stop trying to reach this one.
      await this.#engine.mutate({
        kind: "setSetting",
        document: SETTINGS_DOCUMENT,
        key: ADDRESSES_PREFIX + own,
        valueJson: null,
        now: SvalClock.now(),
      });
    }
  }

  /** Offers direct sync on the notices button, until the user answers. */
  #showOffer() {
    lazy.showNotice(
      OFFER_NOTICE,
      () => text("settings-sync-direct-offer-body"),
      [
        {
          label: () => text("settings-sync-direct-offer-turn-on"),
          run: () => SvalDirect.answer(true),
        },
        {
          label: () => text("settings-sync-direct-offer-not-now"),
          run: () => SvalDirect.answer(false),
        },
      ],
      {
        place: "toolbar",
        title: () => text("settings-sync-direct-offer-title"),
        icon: "crosslink",
      }
    );
  }

  #withdrawOffer() {
    this.#offers = false;
    lazy.removeNotice(OFFER_NOTICE);
  }

  get #isOn() {
    return Services.prefs.getBoolPref(DIRECT_PREF, false);
  }

  /** Starts or stops, as the setting, the folder and the devices ask. */
  #update() {
    const wanted =
      this.#started && this.#isOn && this.#engine.shares && this.#others.any;
    if (!wanted) {
      this.#halt();
      return;
    }
    if (this.#run || this.#restart) {
      return;
    }
    const again = () => {
      if (this.#run === run) {
        this.#run = null;
        this.#restart = setTimeout(() => {
          this.#restart = null;
          this.#update();
        }, RESTART_MS);
      }
    };
    const run = new Run(this.#engine, this.#options, again);
    this.#run = run;
    SvalDirectPlaces.attach({
      own: this.#engine.deviceIdHex,
      send: places => run.sendPlaces(places),
    });
    run.setSaved(this.#others.saved);
    run.start().catch(err => {
      SvalLog.warn(`direct sync did not start: ${describeError(err)}`);
      run.stop();
      again();
    });
  }

  #halt() {
    clearTimeout(this.#restart);
    this.#restart = null;
    if (this.#run) {
      SvalDirectPlaces.attach(null);
    }
    this.#run?.stop();
    this.#run = null;
  }
}

const shared = new SvalProcessInstance(
  (engine, options) => new SvalDirectSync(engine, options)
);

export const SvalDirect = {
  /**
   * Starts direct sync for the profile, once settings sync has. It does
   * nothing until the user turns it on.
   *
   * @param {object} engine The profile's engine.
   * @param {object} [options] As {@link SvalDirectSync} takes.
   * @returns {Promise<SvalDirectSync>}
   */
  startFor(engine, options = {}) {
    return shared.startFor(engine, options);
  },

  /**
   * Whether the device with hex id `device` is connected now.
   *
   * @param {string} device
   * @returns {boolean}
   */
  isConnected(device) {
    return shared.instance?.devices.has(device) ?? false;
  },

  /**
   * Records the user's answer to whether this device syncs directly, from
   * first run, a sync folder chosen in Settings or the notice that offers it.
   *
   * @param {boolean} on
   */
  answer(on) {
    Services.prefs.setBoolPref(DIRECT_PREF, on);
    Services.prefs.setBoolPref(ASKED_PREF, true);
  },

  /** Stops it, for tests. */
  stop() {
    return shared.stop();
  },
};
