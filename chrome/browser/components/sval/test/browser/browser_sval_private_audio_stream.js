/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * PulseAudio and PipeWire list each app's audio streams, by name, to every
 * app, and volume controls show them. A page's audio stream is named after
 * its title, except a private page's, which carries none. `pactl` reads the
 * list as another app would.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);

/** @returns {Promise<string>} The sound server's list of playing streams. */
async function streamList() {
  const pactl = await Subprocess.pathSearch("pactl");
  const proc = await Subprocess.call({
    command: pactl,
    arguments: ["list", "sink-inputs"],
  });
  let out = "";
  for (;;) {
    const chunk = await within(
      proc.stdout.readString(),
      10_000,
      "pactl answering"
    );
    if (!chunk) {
      break;
    }
    out += chunk;
  }
  await within(proc.wait(), 10_000, "pactl exiting");
  return out;
}

const PAGE_URL = ROOT + "sval_media_gate_page.html";

/**
 * Opens a page in `win`, lets it play as a person does, and plays a tone in
 * it under the title `mark`. Sval asks first before a site plays, and a
 * click on the page allows nothing, so the page's first try is blocked and
 * the person answers the media prompt's "Allow for this visit", which
 * reloads the page. The prompt shows only in the active window.
 *
 * A Web Audio graph and an `<audio>` element each name their stream in a
 * code path of their own, so `source` picks which one plays the tone. The
 * element plays a looping WAV made in the page.
 *
 * @param {Window} win
 * @param {string} mark
 * @param {"graph"|"element"} source
 * @returns {Promise<Element>} The page's tab.
 */
async function playTitled(win, mark, source = "graph") {
  await within(SimpleTest.promiseFocus(win), 10_000, "the window's focus");
  const tab = await openPage(PAGE_URL, win);
  const browser = tab.linkedBrowser;
  const panel = win.PopupNotifications.panel;
  const shown = BrowserTestUtils.waitForEvent(panel, "popupshown");
  await within(
    SpecialPowers.spawn(browser, [], () => {
      content.blockedContext = new content.AudioContext();
    }),
    10_000,
    "the page's first try to play"
  );
  await within(shown, 10_000, "the media prompt");
  const prompt = panel.firstElementChild;
  Assert.equal(prompt.notification.id, "sval-media", "the media prompt opens");
  await clickOn(prompt.button, "Allow for this visit");
  // The context asked with is not the sound under test.
  await within(
    SpecialPowers.spawn(browser, [], () => content.blockedContext.close()),
    10_000,
    "the page closing its first context"
  );
  await within(
    SpecialPowers.spawn(browser, [mark, source], async (title, kind) => {
      content.document.title = title;
      if (kind === "graph") {
        const context = new content.AudioContext();
        const tone = context.createOscillator();
        tone.connect(context.destination);
        tone.start();
        await context.resume();
        return;
      }
      const rate = 8000;
      const samples = rate;
      const bytes = new DataView(new ArrayBuffer(44 + samples * 2));
      const text = (at, value) =>
        [...value].forEach((c, i) => bytes.setUint8(at + i, c.charCodeAt(0)));
      text(0, "RIFF");
      bytes.setUint32(4, 36 + samples * 2, true);
      text(8, "WAVEfmt ");
      bytes.setUint32(16, 16, true);
      bytes.setUint16(20, 1, true);
      bytes.setUint16(22, 1, true);
      bytes.setUint32(24, rate, true);
      bytes.setUint32(28, rate * 2, true);
      bytes.setUint16(32, 2, true);
      bytes.setUint16(34, 16, true);
      text(36, "data");
      bytes.setUint32(40, samples * 2, true);
      for (let i = 0; i < samples; i++) {
        const value = Math.sin((2 * Math.PI * 440 * i) / rate) * 8000;
        bytes.setInt16(44 + i * 2, value, true);
      }
      const blob = new content.Blob([bytes.buffer], { type: "audio/wav" });
      const audio = content.document.createElement("audio");
      audio.src = content.URL.createObjectURL(blob);
      audio.loop = true;
      content.document.body.append(audio);
      await audio.play();
    }),
    15_000,
    "the page's audio starting"
  );
  return tab;
}

/**
 * Reads the sound server's list until `isDone` holds of it. The sound server
 * learns of a stream, and of its name, after the page's audio has started.
 *
 * @param {(list: string) => boolean} isDone
 * @param {string} what
 * @returns {Promise<string>} The list that satisfied `isDone`.
 */
async function streamListWhen(isDone, what) {
  let list = "";
  await TestUtils.waitForCondition(async () => {
    list = await streamList();
    return isDone(list);
  }, what);
  return list;
}

function marker() {
  return `svalmark${crypto.randomUUID().replaceAll("-", "")}`;
}

add_task(async function a_private_pages_audio_stream_carries_no_title() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "a private window opening"
  );
  atTaskEnd(
    () =>
      !win.closed &&
      within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  const hidden = marker();
  await playTitled(win, hidden);
  const whilePrivate = await streamList();
  Assert.stringContains(
    whilePrivate,
    "Sink Input #",
    "the sound server lists the private page's stream"
  );
  Assert.ok(
    !whilePrivate.includes(hidden),
    "and no stream is named after the private page"
  );

  const shown = marker();
  await playTitled(window, shown);
  Assert.stringContains(
    await streamList(),
    shown,
    "a normal page's stream is named after its title"
  );
});

add_task(
  async function a_private_pages_media_element_stream_carries_no_title() {
    const win = await within(
      BrowserTestUtils.openNewBrowserWindow({ private: true }),
      20_000,
      "a private window opening"
    );
    atTaskEnd(
      () =>
        !win.closed &&
        within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
    );
    const hidden = marker();
    const privateTab = await playTitled(win, hidden, "element");
    await TestUtils.waitForCondition(
      () => privateTab.soundPlaying,
      "the private page playing sound"
    );
    const whilePrivate = await streamListWhen(
      list => list.includes("Sink Input #"),
      "the sound server listing the private page's stream"
    );
    Assert.ok(
      !whilePrivate.includes(hidden),
      "no stream is named after the private page"
    );

    const shown = marker();
    await playTitled(window, shown, "element");
    Assert.stringContains(
      await streamListWhen(
        list => list.includes(shown),
        "a stream named after the normal page"
      ),
      shown,
      "a normal page's media element stream is named after its title"
    );
  }
);
