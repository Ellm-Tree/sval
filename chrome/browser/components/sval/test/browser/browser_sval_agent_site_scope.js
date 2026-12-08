/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from head.js */
/* import-globals-from sval_agent_sites_helpers.js */

/**
 * The first-visit alert on a host under its site: its
 * "Remember for" choice starts at the host, and the answer is saved for the
 * scope picked, so a sibling host asks again or follows the site.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_agent_sites_helpers.js",
  this
);

const HOST_PAGE = PAGE.replace("://example.com/", "://test1.example.com/");
const SIBLING_PAGE = PAGE2.replace("://example.com/", "://test2.example.com/");

add_setup(async function () {
  await within(SvalPanel.started, 10_000, "the panel's startup");
  SvalAgents.registerPageActorForTests();
});

/** Allow, left at the host, covers that host alone. */
add_task(async function an_answer_starts_at_the_host() {
  const { agent, store, call, alerts } = await agentSetup();
  const opening = call("open_tab", { url: HOST_PAGE });
  const doc = await alertIn();
  const scope = doc.querySelector(".sval-request-scope sval-choice");
  await choiceDrawn(scope);
  Assert.ok(scope.checkVisibility(), "the alert offers where to save it");
  Assert.equal(scope.value, "test1.example.com", "it starts at the host");
  await choose(doc, "allow");
  Assert.equal((await opening).url, HOST_PAGE);
  Assert.deepEqual(store.policyOf(agent.agentId).sites, {
    "test1.example.com": "ask-before-writes",
  });

  const sibling = call("open_tab", { url: SIBLING_PAGE });
  await choose(await alertIn(), "deny");
  Assert.equal((await sibling).status, 403, "a sibling host is asked again");
  Assert.equal(alerts.opened, 2);
  Assert.equal(
    (await call("open_tab", { url: HOST_PAGE })).url,
    HOST_PAGE,
    "the host keeps its own answer"
  );
  Assert.equal(alerts.opened, 2, "and is not asked again");
});

/** Deny for the whole site, picked under "Remember for". */
add_task(async function an_answer_for_the_site_covers_its_hosts() {
  const { agent, store, call, alerts } = await agentSetup();
  const opening = call("open_tab", { url: HOST_PAGE });
  const doc = await alertIn();
  const scope = doc.querySelector(".sval-request-scope sval-choice");
  await pickChoice(scope, "example.com");
  Assert.equal(scope.value, "example.com", "the site is picked");
  await choose(doc, "deny");
  Assert.equal((await opening).status, 403);
  Assert.deepEqual(store.policyOf(agent.agentId).sites, {
    "example.com": "blocked",
  });
  Assert.equal(
    (await call("open_tab", { url: SIBLING_PAGE })).status,
    403,
    "a sibling host follows the site"
  );
  Assert.equal(alerts.opened, 1, "unasked");
});

/** A site's own address has nothing to choose. */
add_task(async function a_site_offers_no_scope() {
  const { call } = await agentSetup();
  const opening = call("open_tab", { url: PAGE });
  const doc = await alertIn();
  Assert.ok(!doc.querySelector(".sval-request-scope"), "no choice");
  await choose(doc, "allow");
  await opening;
});
