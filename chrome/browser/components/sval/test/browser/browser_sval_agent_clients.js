/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Agents settings connects an AI app to Sval (sval-mcp-ships-with-sval spec §5):
 * every app Sval knows is listed, one found on the machine can be connected
 * and disconnected, and any other app gets sval-mcp's path and JSON to copy.
 * The machine is a temporary home of this file's own, so no real app's
 * settings are read or changed.
 */

const { SvalAgentClients, shimPath } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentClients.sys.mjs"
);

let home;

/**
 * @param {object} [changes] What differs from the file's machine.
 * @returns {object} The machine `SvalAgentClients` reads, in `home`.
 */
function machine(changes = {}) {
  return {
    platform: AppConstants.platform,
    home,
    appData: PathUtils.join(home, "AppData"),
    codexHome: null,
    shim: shimPath(),
    installShim: async () => true,
    recordPath: PathUtils.join(home, "clients.json"),
    find: async () => null,
    run: async () => ({ exitCode: 0, output: "" }),
    ...changes,
  };
}

add_setup(async function a_machine_with_only_cursor() {
  home = await makeTempDir("sval-clients-ui");
  await IOUtils.makeDirectory(PathUtils.join(home, ".cursor"));
  SvalAgentClients.setEnvForTests(machine());
  registerCleanupFunction(() => SvalAgentClients.setEnvForTests(null));
});

/**
 * @param {Element} list The list of apps.
 * @returns {number} How many apps' settings are still being read.
 */
function appsBeingRead(list) {
  return [...list.children].filter(row => row.dataset.state === "reading")
    .length;
}

/**
 * Opens Agents settings, opens the setup instructions, and waits for its
 * list of apps.
 *
 * @returns {Promise<{doc: Document, row: Function}>}
 */
async function openClients() {
  const { page, view } = await openSvalSettings();
  await view.show("agents");
  const doc = page.document;
  const setup = doc.getElementById("sval-agent-clients-setup");
  setup.open = true;
  await setup.updateComplete;
  const list = doc.getElementById("sval-agent-clients-list");
  await TestUtils.waitForCondition(
    () => list.children.length === 5 && !appsBeingRead(list),
    "every app sval knows is listed, with its settings read"
  );
  const row = label =>
    [...list.children].find(
      r => r.querySelector(".sval-agent-label")?.textContent === label
    );
  return { doc, row, list };
}

/**
 * The setup instructions open with the page while it lists no agent, under
 * a summary that names them and shows the mark of each app they cover.
 */
add_task(async function the_setup_instructions_open_while_no_agent_is_paired() {
  const { page, view } = await openSvalSettings();
  await view.show("agents");
  const setup = page.document.getElementById("sval-agent-clients-setup");
  await setup.updateComplete;
  Assert.ok(setup.open, "open");
  Assert.ok(
    page.document.getElementById("sval-agent-clients-list").checkVisibility(),
    "with the apps showing"
  );
  const marks = [
    ...setup.shadowRoot.querySelectorAll("summary .marks img"),
  ].map(img => img.getAttribute("src").split("/").at(-1));
  Assert.deepEqual(
    marks,
    ["claudecode.svg", "claude.svg", "codex.svg", "cursor.svg", "mistral.svg"],
    "each app's mark, once"
  );
  Assert.equal(
    setup.shadowRoot
      .querySelector("summary .marks")
      .getAttribute("aria-hidden"),
    "true",
    "the marks are decorative"
  );
  await TestUtils.waitForCondition(
    () =>
      [...setup.shadowRoot.querySelectorAll("summary .marks img")].every(
        img => img.complete && img.naturalWidth > 0
      ),
    "every mark loads"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

/** Once an agent is paired, the page opens with the instructions collapsed. */
add_task(async function the_setup_instructions_start_collapsed_with_an_agent() {
  const { SvalAgents } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
  );
  await SpecialPowers.pushPrefEnv({ set: [[SvalAgents.PREF, true]] });
  await TestUtils.waitForCondition(() => SvalAgents.store, "access is open");
  const { agentId } = await SvalAgents.store.pair({
    label: "Codex",
    workspaceId: "gone",
  });
  atTaskEnd(() => SvalAgents.unpair(agentId));
  const { page, view } = await openSvalSettings();
  await view.show("agents");
  const setup = page.document.getElementById("sval-agent-clients-setup");
  await setup.updateComplete;
  Assert.ok(!setup.open, "collapsed");
  Assert.ok(
    !page.document.getElementById("sval-agent-clients-list").checkVisibility(),
    "the apps wait for it to open"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

/**
 * Every app has its row before its settings are read, so the card under the
 * list stays where it is when the answers come.
 */
add_task(async function the_card_below_keeps_its_place_while_apps_are_read() {
  let found;
  const finding = new Promise(resolve => (found = resolve));
  SvalAgentClients.setEnvForTests(machine({ find: () => finding }));
  atTaskEnd(() => SvalAgentClients.setEnvForTests(machine()));
  const { page, view } = await openSvalSettings();
  await view.show("agents");
  const doc = page.document;
  await doc.getElementById("sval-agent-clients-setup").updateComplete;
  const list = doc.getElementById("sval-agent-clients-list");
  Assert.equal(list.children.length, 5, "every app has its row");
  Assert.equal(appsBeingRead(list), 5, "before its settings are read");
  const drawn = () =>
    Promise.all([...list.children].map(row => row.updateComplete));
  const below = doc.getElementById("sval-agents-paired");
  await drawn();
  const before = below.getBoundingClientRect().top;
  found(null);
  await TestUtils.waitForCondition(
    () => !appsBeingRead(list),
    "the apps' settings are read"
  );
  await drawn();
  sameLength(
    below.getBoundingClientRect().top,
    before,
    "the card under the list is where it was"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

add_task(async function each_app_shows_its_mark() {
  const { list } = await openClients();
  const marks = [...list.children].map(row => {
    const img = row.querySelector("img.sval-app-mark");
    Assert.equal(img.getAttribute("alt"), "", "decorative");
    Assert.ok(
      img.compareDocumentPosition(row.querySelector(".sval-agent-label")) &
        Node.DOCUMENT_POSITION_FOLLOWING,
      "before the app's name"
    );
    return img.getAttribute("src").split("/").at(-1);
  });
  Assert.deepEqual(marks, [
    "claudecode.svg",
    "claude.svg",
    "codex.svg",
    "cursor.svg",
    "mistral.svg",
  ]);
  const setup = list.closest("sval-advanced");
  const body = setup.shadowRoot.querySelector(".body");
  Assert.greater(
    parseFloat(setup.documentGlobal.getComputedStyle(body).paddingInlineStart),
    0,
    "what the disclosure holds sits in from its summary"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

add_task(async function an_app_on_the_machine_connects_and_disconnects() {
  const { doc, row } = await openClients();
  Assert.equal(
    row("Claude Desktop").dataset.state,
    "missing",
    "an app that is not installed says so"
  );
  Assert.ok(
    !row("Claude Desktop").querySelector("button, sval-button"),
    "and has nothing to press"
  );

  const message = doc.getElementById("sval-agent-clients-message");
  row("Cursor").querySelector("sval-button").click();
  await TestUtils.waitForCondition(
    () =>
      message.dataset.state === "connected" &&
      message.textContent.includes("Cursor"),
    "connecting says to restart the app"
  );
  const file = PathUtils.join(home, ".cursor", "mcp.json");
  Assert.deepEqual(await IOUtils.readJSON(file), {
    mcpServers: { sval: { command: shimPath() } },
  });
  await TestUtils.waitForCondition(
    () => row("Cursor")?.dataset.state === "connected",
    "Cursor is shown connected"
  );

  row("Cursor").querySelector("sval-button").click();
  await TestUtils.waitForCondition(
    () =>
      message.dataset.state === "disconnected" &&
      message.textContent.includes("Cursor"),
    "disconnecting says so"
  );
  Assert.deepEqual(await IOUtils.readJSON(file), { mcpServers: {} });
});

add_task(async function any_other_app_gets_the_path_and_json_to_copy() {
  const { doc } = await openClients();
  Assert.equal(doc.getElementById("sval-agent-clients-path").value, shimPath());
  Assert.deepEqual(
    JSON.parse(doc.getElementById("sval-agent-clients-json").value),
    { mcpServers: { sval: { command: shimPath() } } }
  );
  for (const [button, field] of [
    ["sval-agent-clients-copy-path", "sval-agent-clients-path"],
    ["sval-agent-clients-copy-json", "sval-agent-clients-json"],
  ]) {
    const copy = doc.getElementById(button);
    const text = doc.getElementById(field).value;
    await within(
      SimpleTest.promiseClipboardChange(text, () => copy.click()),
      5_000,
      `${button} copying`
    );
    Assert.ok(copy.done, `${button} says it copied`);
  }
});

add_task(async function gnome_on_wayland_is_told_how_to_keep_sval_behind() {
  const real = SvalAgentClients.opensInFrontOnGnome;
  for (const gnome of [false, true]) {
    SvalAgentClients.opensInFrontOnGnome = () => gnome;
    try {
      const { doc } = await openClients();
      const note = doc.getElementById("sval-agent-clients-gnome");
      Assert.equal(BrowserTestUtils.isVisible(note), gnome);
      if (gnome) {
        Assert.stringContains(
          note.textContent.replace(/\s+/g, " "),
          "gsettings set org.gnome.desktop.wm.preferences focus-new-windows strict"
        );
      }
      BrowserTestUtils.removeTab(gBrowser.selectedTab);
    } finally {
      SvalAgentClients.opensInFrontOnGnome = real;
    }
  }
});

/**
 * An entry Sval wrote for an install that has moved is another app's file, so
 * opening Settings, or coming back to it, only says so; Connect rewrites it.
 */
add_task(async function a_moved_entry_changes_only_when_connect_is_pressed() {
  const file = PathUtils.join(home, ".cursor", "mcp.json");
  const recordPath = PathUtils.join(home, "clients.json");
  await IOUtils.writeJSON(file, {
    mcpServers: { sval: { command: "/old/sval-mcp" } },
  });
  await IOUtils.writeJSON(recordPath, { cursor: "/old/sval-mcp" });
  registerCleanupFunction(async () => {
    await IOUtils.remove(file, { ignoreAbsent: true });
    await IOUtils.remove(recordPath, { ignoreAbsent: true });
  });

  const { doc, row } = await openClients();
  await TestUtils.waitForCondition(
    () => row("Cursor")?.dataset.state === "moved",
    "the list says Cursor's entry points at a Sval that has moved"
  );
  // The list is drawn from what it read, so the read that drew Cursor's row
  // has ended.
  Assert.deepEqual(
    await IOUtils.readJSON(file),
    { mcpServers: { sval: { command: "/old/sval-mcp" } } },
    "opening Settings leaves Cursor's settings as they are"
  );

  row("Cursor").querySelector("sval-button").click();
  await TestUtils.waitForCondition(
    () =>
      doc.getElementById("sval-agent-clients-message").dataset.state ===
      "connected",
    "Connect says to restart the app"
  );
  Assert.deepEqual(await IOUtils.readJSON(file), {
    mcpServers: { sval: { command: shimPath() } },
  });
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});

/**
 * An entry Sval did not write, whose command file is gone, is shown as broken,
 * and only its Fix button points it at this install's shim.
 */
add_task(async function a_broken_entry_changes_only_when_fix_is_pressed() {
  const file = PathUtils.join(home, ".cursor", "mcp.json");
  const gone = PathUtils.join(home, "gone", "sval-mcp");
  await IOUtils.writeJSON(file, { mcpServers: { sval: { command: gone } } });
  registerCleanupFunction(() => IOUtils.remove(file, { ignoreAbsent: true }));

  const { doc, row } = await openClients();
  await TestUtils.waitForCondition(
    () => row("Cursor")?.dataset.state === "broken",
    "the list says Cursor's entry is broken"
  );
  Assert.deepEqual(
    await IOUtils.readJSON(file),
    { mcpServers: { sval: { command: gone } } },
    "opening Settings leaves Cursor's settings as they are"
  );

  row("Cursor").querySelector("sval-button").click();
  await TestUtils.waitForCondition(
    () =>
      doc.getElementById("sval-agent-clients-message").dataset.state ===
      "connected",
    "Fix says to restart the app"
  );
  Assert.deepEqual(await IOUtils.readJSON(file), {
    mcpServers: { sval: { command: shimPath() } },
  });
  await TestUtils.waitForCondition(
    () => row("Cursor")?.dataset.state === "connected",
    "Cursor is shown connected"
  );
  BrowserTestUtils.removeTab(gBrowser.selectedTab);
});
