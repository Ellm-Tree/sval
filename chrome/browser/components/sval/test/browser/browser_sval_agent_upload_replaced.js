/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_upload_helpers.js */

/**
 * An upload sends the file Sval checked or nothing (agent-control spec
 * §4.4): a file put in its place is never sent, whether that happens while
 * the user decides, as the page is given the file, or once the page holds it.
 * The agent and the user are both told.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_upload_helpers.js",
  this
);

/**
 * Asserts that the notices popover opened itself on one notice, which names
 * each file and the site, and has its two buttons.
 *
 * @param {...string} names
 */
async function userIsToldOf(...names) {
  const panel = document.getElementById("sval-notices-panel");
  const drawn = () => [
    ...panel.querySelectorAll(
      ".sval-notice:has(.sval-notice-tile[data-icon=agent])"
    ),
  ];
  await TestUtils.waitForCondition(
    () =>
      panel.state == "open" &&
      drawn().length == 1 &&
      names.every(name => drawn()[0].textContent.includes(name)),
    `the user is told of ${names.join(", ")}`
  );
  const [notice] = drawn();
  Assert.ok(notice.textContent.includes("example.com"), "it names the site");
  Assert.equal(notice.querySelectorAll("button").length, 2, "and has buttons");
}

/**
 * Puts another file at `path`, as a program that saves through a rename does.
 *
 * @param {string} path
 */
async function replaceFile(path) {
  const other = `${path}.new`;
  await IOUtils.writeUTF8(other, "the replacement");
  await IOUtils.move(other, path);
}

/**
 * @param {object} browser
 * @returns {Promise<Array<string|null>>} What the page reads from each file
 *   it holds: its contents, or null when the read fails.
 */
const readsIn = browser =>
  SpecialPowers.spawn(browser, [], () =>
    Promise.all(
      Array.from(content.document.getElementById("many").files, f =>
        f.text().catch(() => null)
      )
    )
  );

/**
 * `uploadSetup` with files the agent may upload unasked.
 *
 * @param {...string} names
 * @returns {Promise<object>}
 */
async function allowedSetup(...names) {
  const setup = await uploadSetup();
  const files = await filesNamed(...names);
  await setup.store.allowUploadFolders(
    setup.agent.agentId,
    "example.com",
    [files.dir],
    true
  );
  return { ...setup, ...files };
}

add_task(async function a_file_replaced_while_the_user_decides_is_not_sent() {
  const { call, tab, browser, many } = await uploadSetup();
  const { paths } = await filesNamed("a.txt", "b.txt");
  const uploading = call("upload_file", { tab, ref: many, paths });
  const doc = await alertIn();
  await replaceFile(paths[1]);
  await choose(doc, "allow");
  await Assert.rejects(
    uploading,
    e =>
      e.code === "file_replaced" &&
      e.message.includes('"b.txt"') &&
      !e.message.includes('"a.txt"'),
    "the agent is told which file was replaced"
  );
  Assert.deepEqual(await filesIn(browser, "many"), [], "the page got neither");
  await userIsToldOf("b.txt");

  const again = call("upload_file", { tab, ref: many, paths });
  await choose(await alertIn(), "allow");
  Assert.deepEqual(
    (await again).files,
    ["a.txt", "b.txt"],
    "asked for again, the file there now is sent"
  );
  Assert.deepEqual(await readsIn(browser), [
    "contents of a.txt",
    "the replacement",
  ]);
});

/**
 * A page that holds a file can read it at any time. Once another file is in
 * its place, the read fails, and the agent hears of it on its next call.
 */
add_task(async function a_file_replaced_once_the_page_holds_it_is_not_read() {
  const { call, tab, browser, many, paths } = await allowedSetup(
    "a.txt",
    "b.txt"
  );
  await call("upload_file", { tab, ref: many, paths });
  Assert.deepEqual(
    await readsIn(browser),
    ["contents of a.txt", "contents of b.txt"],
    "the page reads the files it was given"
  );
  Assert.equal(replacedNotices().length, 0, "the user is told nothing yet");

  await replaceFile(paths[0]);
  Assert.deepEqual(
    await readsIn(browser),
    [null, "contents of b.txt"],
    "the page reads nothing of the replacement, and the other file still"
  );
  await userIsToldOf("a.txt");

  const told = await call("scroll_page", { tab, direction: "down" });
  Assert.deepEqual(told.files_replaced, ["a.txt"], "the agent is told");
  Assert.ok(told.files_replaced_message.includes('"a.txt"'), "in words too");
  const after = await call("scroll_page", { tab, direction: "down" });
  Assert.ok(!("files_replaced" in after), "once");

  await replaceFile(paths[1]);
  Assert.deepEqual(await readsIn(browser), [null, null]);
  await userIsToldOf("a.txt", "b.txt");
});

/**
 * Most pages read a file as they are given it. When the file is replaced just
 * before that, the upload itself fails.
 */
add_task(async function a_file_replaced_as_the_page_takes_it_fails_the_call() {
  const { call, gate, tab, browser, many, paths } = await allowedSetup("a.txt");
  await SpecialPowers.spawn(browser, [], () => {
    const input = content.document.getElementById("many");
    input.addEventListener("change", () => {
      input.files[0].text().then(
        text => (input.dataset.read = text),
        () => (input.dataset.read = "failed")
      );
    });
  });
  // The gate runs the input once the files have been checked and made.
  const { act } = gate;
  gate.act = async (...args) => {
    await replaceFile(paths[0]);
    return act.apply(gate, args);
  };
  atTaskEnd(() => {
    gate.act = act;
  });
  await Assert.rejects(
    call("upload_file", { tab, ref: many, paths }),
    e => e.code === "file_replaced" && e.message.includes('"a.txt"'),
    "the upload fails"
  );
  Assert.equal(
    await SpecialPowers.spawn(
      browser,
      [],
      () => content.document.getElementById("many").dataset.read
    ),
    "failed",
    "and the page read nothing of the replacement"
  );
  await userIsToldOf("a.txt");
});

/**
 * An agent that may not read a file can still make a link to it. A link put
 * where the checked file was, or where a folder on the way to it was, leads
 * the page nowhere.
 */
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function a_link_put_in_the_files_place_is_not_followed() {
    const { call, tab, browser, many, dir, paths } =
      await allowedSetup("photo.jpg");
    const secret = await filesNamed("secret.txt");
    const folder = PathUtils.join(dir, "folder");
    const nested = PathUtils.join(folder, "secret.txt");
    await IOUtils.makeDirectory(folder);
    await IOUtils.writeUTF8(nested, "harmless");
    await call("upload_file", { tab, ref: many, paths: [paths[0], nested] });

    await IOUtils.remove(paths[0]);
    await symlink(secret.paths[0], paths[0]);
    await IOUtils.move(folder, `${folder}.old`);
    await symlink(secret.dir, folder);
    Assert.equal(
      await IOUtils.readUTF8(nested),
      "contents of secret.txt",
      "the path leads to the secret now"
    );
    Assert.deepEqual(
      await readsIn(browser),
      [null, null],
      "the page reads neither"
    );
    await userIsToldOf("photo.jpg", "secret.txt");
  }
);

/** A junction needs no privilege on Windows, where a symlink does. */
add_task(
  { skip_if: () => AppConstants.platform != "win" },
  async function a_junction_put_in_a_folders_place_is_not_followed() {
    const { call, tab, browser, many, dir } = await allowedSetup();
    const secret = await filesNamed("secret.txt");
    const folder = PathUtils.join(dir, "folder");
    const nested = PathUtils.join(folder, "secret.txt");
    await IOUtils.makeDirectory(folder);
    await IOUtils.writeUTF8(nested, "harmless");
    await call("upload_file", { tab, ref: many, paths: [nested] });

    await IOUtils.move(folder, `${folder}.old`);
    const proc = await Subprocess.call({
      command: await Subprocess.pathSearch("cmd.exe"),
      arguments: ["/c", "mklink", "/J", folder, secret.dir],
    });
    Assert.equal((await proc.wait()).exitCode, 0, "the junction was made");
    atTaskEnd(() => IOUtils.remove(folder).catch(() => {}));
    Assert.deepEqual(
      await readsIn(browser),
      [null],
      "the page reads nothing through it"
    );
    await userIsToldOf("secret.txt");
  }
);

/** A program that writes into the same file has replaced nothing. */
add_task(async function a_file_edited_in_place_is_still_sent() {
  const { call, tab, browser, many, paths } = await allowedSetup("a.txt");
  await call("upload_file", { tab, ref: many, paths });
  await IOUtils.writeUTF8(paths[0], "CONTENTS OF a.txt", { mode: "overwrite" });
  Assert.deepEqual(await readsIn(browser), ["CONTENTS OF a.txt"]);
  Assert.equal(replacedNotices().length, 0, "the user is told nothing");
});

/** An agent often deletes what it made for an upload, which swaps nothing. */
add_task(async function a_deleted_file_raises_no_notice() {
  const { call, tab, browser, many, paths } = await allowedSetup("a.txt");
  await call("upload_file", { tab, ref: many, paths });
  await IOUtils.remove(paths[0]);
  const [read] = await readsIn(browser);
  Assert.notEqual(read, "contents of a.txt", "the page can't read it");
  const after = await call("scroll_page", { tab, direction: "down" });
  Assert.ok(!("files_replaced" in after), "the agent is told of no swap");
  Assert.equal(replacedNotices().length, 0, "nor is the user");
});
