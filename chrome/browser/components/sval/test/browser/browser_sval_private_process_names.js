/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Any app of the user's can read a process's name, and macOS copies it into
 * its diagnostic reports. Each child process's name is a plain label that
 * says what the process does and never names a site, also while a private
 * window is open. The name read is the one the OS hands other apps: the
 * LaunchServices name Activity Monitor shows on macOS, and `comm` on Linux,
 * which the kernel cuts to 15 bytes.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);

const PRIVATE_SITE = "https://example.org/";
const NORMAL_SITE = "https://example.com/";

const LABELS = [
  "Website Renderer",
  "Website Service Worker",
  "Local File Renderer",
  "Helper (Extensions)",
  "Helper (Built-in Pages)",
  "Helper (Inference)",
  "Helper (Media Decoder)",
  "Helper (GPU)",
  "Helper (Utility)",
  "Helper (Network)",
];

/**
 * The fork server Linux starts each child from keeps the name Gecko gives
 * it in `ForkServer::ForkServer`, which names no site.
 */
const FORK_SERVER = "forkserver";

/**
 * @param {number} pid
 * @returns {Promise<string>} The name the OS gives other apps for `pid`.
 */
async function osNameOf(pid) {
  if (AppConstants.platform == "linux") {
    // procfs reports a size of 0 for `comm`, and `IOUtils.readUTF8` reads as
    // many bytes as the size says, so the read names its own limit.
    let bytes;
    try {
      bytes = await IOUtils.read(`/proc/${pid}/comm`, { maxBytes: 64 });
    } catch (e) {
      if (e.name == "NotFoundError") {
        return "";
      }
      throw e;
    }
    return new TextDecoder().decode(bytes).replace(/\n$/, "");
  }
  const proc = await Subprocess.call({
    command: "/usr/bin/lsappinfo",
    arguments: ["info", String(pid)],
  });
  const out = await within(
    proc.stdout.readString(),
    10_000,
    "lsappinfo answering"
  );
  await within(proc.wait(), 10_000, "lsappinfo exiting");
  // The record opens on the display name, quoted, then the ASN. `-only name`
  // prints `"LSDisplayName"="..."` on macOS 26 and the record's opening line
  // on macOS 27, so the full record is the one shape both versions share.
  return /^"(.*)" ASN:/m.exec(out)?.[1] ?? "";
}

/**
 * @param {string} name A child process's OS name.
 * @returns {boolean} Whether `name` is one of the plain labels, after the
 *   app's own name on macOS.
 */
function isPlainLabel(name) {
  if (AppConstants.platform == "linux") {
    return (
      name == FORK_SERVER || LABELS.some(label => label.slice(0, 15) == name)
    );
  }
  return LABELS.some(label => name.endsWith(` ${label}`));
}

add_task(async function no_child_process_name_carries_a_site() {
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
  const privateTab = await openPage(PRIVATE_SITE, win);
  const normalTab = await openPage(NORMAL_SITE);

  const info = await ChromeUtils.requestProcInfo();
  const serving = tab =>
    info.children.find(child =>
      child.windows.some(
        shown => shown.outerWindowId === tab.linkedBrowser.outerWindowID
      )
    );
  for (const [tab, what] of [
    [privateTab, "the private page's"],
    [normalTab, "the normal page's"],
  ]) {
    const child = serving(tab);
    Assert.ok(child, `Gecko reports ${what} process`);
    const name = await osNameOf(child.pid);
    Assert.ok(
      isPlainLabel(name),
      `${what} process's name, "${name}", is a plain label`
    );
  }

  for (const child of info.children) {
    const name = await osNameOf(child.pid);
    if (!name) {
      // The process ended after Gecko listed it.
      continue;
    }
    Assert.ok(
      !name.includes("example"),
      `the ${child.type} process's name, "${name}", names no site`
    );
    Assert.ok(isPlainLabel(name), `"${name}" is a plain label`);
  }
});
