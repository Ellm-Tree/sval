/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A frosted dialog's box blurs only what WebRender draws in the box's own
 * picture cache slice, and WebRender gives a tab's page a slice of its own
 * unless a stacking context holds it. With a dialog open over a see-through
 * window, WebRender draws the window and the page in one slice, so the blur
 * reaches the page, whatever else the window shows. The test reads that
 * from WebRender's own capture of the frame
 * (`nsIDOMWindowUtils.wrCapture`), on each platform's renderer, with the
 * status panel, whose mask holds the page by other means, hidden.
 */

const { openSvalDialog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDialog.sys.mjs"
);

/**
 * Where WebRender writes a capture (`generate_capture_path` in
 * `gfx/webrender_bindings/src/bindings.rs`).
 *
 * @returns {string}
 */
function captureRoot() {
  return (
    Services.env.get("MOZ_UPLOAD_DIR") ||
    Services.dirsvc.get("Home", Ci.nsIFile).path
  );
}

/**
 * @returns {Promise<string[]>} The capture directories under
 *   {@link captureRoot}.
 */
async function captures() {
  const children = await IOUtils.getChildren(captureRoot());
  return children.filter(path =>
    PathUtils.filename(path).startsWith("wr-capture")
  );
}

/**
 * Captures the frame WebRender draws for this window and counts the picture
 * cache slices it built.
 *
 * @returns {Promise<number>}
 */
async function slicesNow() {
  const before = new Set(await captures());
  window.windowUtils.wrCapture();
  let dir;
  await TestUtils.waitForCondition(async () => {
    dir ??= (await captures()).find(path => !before.has(path));
    return !!dir;
  }, "WebRender starts its capture");
  // The render backend, the scene builder and the renderer each write their
  // part on a thread of their own, the renderer `profiler-stats.txt` last
  // (`Renderer::save_capture`), and a part still being written fails the
  // process when its directory goes. The capture is read, and removed, once
  // every part is there and no file has grown since the last look.
  const PARTS = ["profiler-stats.txt", "scene-", "built-primitives-"];
  let last = "";
  let file;
  await TestUtils.waitForCondition(async () => {
    const entries = [];
    for (const path of await IOUtils.getChildren(dir)) {
      const { size } = await IOUtils.stat(path);
      entries.push(`${PathUtils.filename(path)}:${size}`);
    }
    const now = entries.sort().join("|");
    const settled =
      now === last &&
      PARTS.every(part => entries.some(entry => entry.startsWith(part)));
    last = now;
    return settled;
  }, "WebRender finishes its capture");
  registerCleanupFunction(() => IOUtils.remove(dir, { recursive: true }));
  file = (await IOUtils.getChildren(dir)).find(path =>
    PathUtils.filename(path).startsWith("built-primitives-")
  );
  const text = await IOUtils.readUTF8(file);
  return text.split("composite_mode: Some(TileCache(").length - 1;
}

add_setup(async function a_see_through_window() {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  registerCleanupFunction(closeLeftoverDialog);
  await windowSeeThrough(true);
});

add_task(async function a_frosted_dialog_shares_the_pages_slice() {
  const status = document.getElementById("statuspanel");
  const hidden = status.hidden;
  status.hidden = true;
  atTaskEnd(() => {
    status.hidden = hidden;
  });
  const answer = openSvalDialog(window, {
    title: "Rename this Workspace?",
    body: "Its tabs stay where they are.",
    primary: "Rename",
  });
  const { doc } = await openedSvalDialog();
  const box = doc.defaultView.frameElement.closest(".dialogBox");
  Assert.equal(
    getComputedStyle(box).backdropFilter,
    "blur(24px)",
    "the dialog is frosted"
  );
  Assert.equal(
    await slicesNow(),
    1,
    "WebRender draws the window and the page in one slice"
  );
  EventUtils.synthesizeKey("KEY_Escape", {}, doc.defaultView);
  await within(answer, 10_000, "the dialog's answer");
});
