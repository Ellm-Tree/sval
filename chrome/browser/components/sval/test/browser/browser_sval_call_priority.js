/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A tab on a call keeps its CPU priority behind another tab, though the call
 * makes no sound, and drops to a background tab's once the call ends.
 */

const PRIORITY_TOPIC =
  "process-priority-manager:TEST-ONLY:process-priority-set";

const CALL_PAGE = "https://example.com/document-builder.sjs?html=call";
const OTHER_PAGE = "https://example.org/document-builder.sjs?html=other";

/** Each content process's latest priority, by child id. */
const priorities = new Map();

add_setup(async () => {
  const observer = (_subject, _topic, data) => {
    const [childID, priority] = data.split(":");
    priorities.set(Number(childID), priority);
  };
  Services.obs.addObserver(observer, PRIORITY_TOPIC);
  registerCleanupFunction(() =>
    Services.obs.removeObserver(observer, PRIORITY_TOPIC)
  );
  // Makes ProcessPriorityManager report each change it makes.
  await SpecialPowers.pushPrefEnv({
    set: [["dom.ipc.processPriorityManager.testMode", true]],
  });
});

function childOf(tab) {
  return tab.linkedBrowser.browsingContext.currentWindowGlobal.domProcess
    .childID;
}

function waitForPriority(tab, priority, what) {
  return TestUtils.waitForCondition(
    () => priorities.get(childOf(tab)) === priority,
    what
  );
}

add_task(async function test_a_silent_call_keeps_its_priority() {
  const call = await openPage(CALL_PAGE);
  await waitForPriority(call, "FOREGROUND", "the tab in front is raised");
  await SpecialPowers.spawn(call.linkedBrowser, [], () => {
    content.svalCall = new content.RTCPeerConnection();
  });

  await openPage(OTHER_PAGE);
  await waitForPriority(
    call,
    "BACKGROUND_PERCEIVABLE",
    "the call behind another tab is not treated as idle"
  );

  await SpecialPowers.spawn(call.linkedBrowser, [], () => {
    content.svalCall.close();
    delete content.svalCall;
  });
  await waitForPriority(
    call,
    "BACKGROUND",
    "the tab is a background tab once the call ends"
  );
});
