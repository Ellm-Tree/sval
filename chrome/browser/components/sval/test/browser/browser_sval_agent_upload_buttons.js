/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_upload_helpers.js */

/**
 * `upload_file` given the button a page opens its hidden file input from
 * (agent-control spec §4.4): the files go to the input the button opens, the
 * page sees them as picked, and never hears of the refused picker.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_upload_helpers.js",
  this
);

/**
 * Adds the page's upload buttons to the agent's tab, and allows uploads
 * from `dir` so the user is not asked.
 *
 * @param {string} dir
 * @returns {Promise<object>}
 */
async function buttonSetup(dir) {
  const setup = await uploadSetup();
  const { call, store, agent, tab, browser } = setup;
  await store.allowUploadFolders(agent.agentId, "example.com", [dir], false);
  await SpecialPowers.spawn(browser, [], () => {
    const doc = content.document;
    const holder = doc.createElement("div");
    // A button that opens the hidden input beside it, as React Aria's
    // `FileTrigger` does; a label around a hidden input; a button that
    // opens an input it never puts in the document; and one that opens
    // nothing.
    holder.innerHTML =
      "<button onclick='this.nextElementSibling.click()'>Add photos</button>" +
      "<input type=file id=sibling multiple style='display:none'>" +
      "<label><span role=button>Choose file</span>" +
      "<input type=file id=labelled hidden></label>" +
      "<button id=attach>Attach</button>" +
      "<button>Nothing</button>";
    doc.body.prepend(holder);
    doc.body.dataset.cancels = "0";
    const record = input => {
      for (const type of ["input", "change"]) {
        input.addEventListener(type, () => {
          doc.body.dataset.events += `${input.id}:${type} `;
        });
      }
      input.addEventListener("cancel", () => doc.body.dataset.cancels++);
    };
    record(doc.getElementById("sibling"));
    record(doc.getElementById("labelled"));
    doc.getElementById("attach").addEventListener("click", () => {
      const input = doc.createElement("input");
      input.type = "file";
      input.id = "detached";
      record(input);
      input.addEventListener("change", () => {
        doc.body.dataset.detached = Array.from(input.files, f => f.name).join(
          ","
        );
      });
      input.click();
    });
  });
  const { snapshot } = await call("get_snapshot", { tab });
  const ref = re => snapshot.match(re)[1];
  return {
    ...setup,
    sibling: ref(/button "Add photos" \[(e\d+)\]/),
    labelled: ref(/button "Choose file" \[(e\d+)\]/),
    attach: ref(/button "Attach" \[(e\d+)\]/),
    nothing: ref(/button "Nothing" \[(e\d+)\]/),
  };
}

const cancelsIn = browser =>
  SpecialPowers.spawn(browser, [], () =>
    Number(content.document.body.dataset.cancels)
  );

add_task(async function a_button_gives_its_hidden_input_the_files() {
  const { paths, dir } = await filesNamed("a.txt", "b.txt");
  const { call, tab, browser, sibling, labelled, attach } =
    await buttonSetup(dir);

  const result = await call("upload_file", { tab, ref: sibling, paths });
  Assert.deepEqual(result.files, ["a.txt", "b.txt"]);
  Assert.deepEqual(await contentsIn(browser, "sibling"), [
    "contents of a.txt",
    "contents of b.txt",
  ]);

  await call("upload_file", { tab, ref: labelled, paths: [paths[0]] });
  Assert.deepEqual(await filesIn(browser, "labelled"), ["a.txt"]);

  await call("upload_file", { tab, ref: attach, paths: [paths[1]] });
  Assert.equal(
    await SpecialPowers.spawn(
      browser,
      [],
      () => content.document.body.dataset.detached
    ),
    "b.txt",
    "an input outside the document gets the file"
  );

  Assert.equal(
    await eventsIn(browser),
    "sibling:input sibling:change labelled:input labelled:change " +
      "detached:input detached:change",
    "each input saw its files picked"
  );
  Assert.equal(await cancelsIn(browser), 0, "the page saw no cancel");
});

add_task(async function a_button_that_opens_no_input_is_refused() {
  const { paths, dir } = await filesNamed("a.txt", "b.txt");
  const { call, tab, browser, labelled, nothing } = await buttonSetup(dir);
  await Assert.rejects(
    call("upload_file", { tab, ref: nothing, paths: [paths[0]] }),
    e => e.code === "not_file_input",
    "a button that opens no picker is no file input"
  );
  await Assert.rejects(
    call("upload_file", { tab, ref: labelled, paths }),
    e => e.code === "bad_file",
    "two files for an input that takes one"
  );
  Assert.deepEqual(await filesIn(browser, "labelled"), [], "nothing was given");
  Assert.equal(await cancelsIn(browser), 0, "the page saw no cancel");
});
