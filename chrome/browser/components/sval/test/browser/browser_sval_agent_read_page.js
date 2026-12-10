/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */

/**
 * `read_page`, which opens an address or a search in a new tab and reads
 * its text in one call (agent-control spec §4), and the tools a client
 * keeps whole in its model's context.
 */

const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { SearchTestUtils } = ChromeUtils.importESModule(
  "resource://testing-common/SearchTestUtils.sys.mjs"
);
SearchTestUtils.init(this);

const SITES = { "example.com": "allow" };
const CHANGES = { "example.com": "allow" };

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

add_task(async function read_page_opens_an_address_and_reads_it() {
  const { call } = await agentSetup({ sites: SITES, changes: CHANGES });
  const read = await call("read_page", { url: PAGE });
  Assert.ok(read.tab, "the page opened in a tab of its own");
  Assert.equal(read.url, PAGE);
  Assert.equal(read.status, 200);
  Assert.ok(read.text.includes("Plain words here."));
  Assert.strictEqual(read.next_offset, null);
  Assert.equal(read.total, read.text.length);

  const start = await call("read_page", { url: PAGE, max_chars: 5 });
  Assert.equal(start.text, read.text.slice(0, 5), "max_chars sizes the text");
  Assert.equal(start.next_offset, 5);
  const rest = await call("get_page_text", {
    tab: start.tab,
    offset: start.next_offset,
  });
  Assert.equal(
    start.text + rest.text,
    read.text,
    "get_page_text reads on from next_offset"
  );
});

add_task(async function read_page_searches_on_the_users_engine() {
  await SearchTestUtils.installSearchExtension(
    {
      name: "Agent test engine",
      search_url: PAGE,
      search_url_get_params: "q={searchTerms}",
    },
    { setAsDefault: true }
  );
  const { call } = await agentSetup({ sites: SITES, changes: CHANGES });
  const read = await call("read_page", { search: "plain words" });
  Assert.equal(read.url, `${PAGE}?q=plain+words`);
  Assert.ok(read.text.includes("Plain words here."));
});

add_task(async function read_page_takes_an_address_or_a_search() {
  const { call } = await agentSetup({ sites: SITES, changes: CHANGES });
  for (const args of [{}, { url: PAGE, search: "plain words" }]) {
    await Assert.rejects(
      call("read_page", args),
      e => e.code === "invalid_arguments",
      `refused: ${JSON.stringify(args)}`
    );
  }
});

/**
 * Claude Code shows a model only the names of an MCP server's tools until
 * the model searches for one, unless the server marks the tool.
 */
add_task(async function the_tools_to_start_with_are_marked_to_load_whole() {
  const { toolList } = await agentSetup({
    sites: SITES,
    changes: CHANGES,
    openWindow: false,
  });
  const marked = (await toolList())
    .filter(tool => tool._meta?.["anthropic/alwaysLoad"] === true)
    .map(tool => tool.name)
    .sort();
  Assert.deepEqual(marked, ["read_page", "set_task"]);
});
