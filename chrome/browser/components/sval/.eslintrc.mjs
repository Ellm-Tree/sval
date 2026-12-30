/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's own lint rules (`tools/lint/eslint/eslint-plugin-sval`), and the files
 * each covers. The tree's `eslint-subdirs.config.mjs` loads this file and
 * puts this directory in front of each `files` pattern; `ignores` patterns
 * are taken as they are, from the top of the tree.
 */

import sval from "../../../tools/lint/eslint/eslint-plugin-sval/lib/index.mjs";

const HERE = "browser/components/sval";

/**
 * The files that keep a promise chain of their own, and why
 * `SvalSerialQueue` does not fit.
 */
export const HAND_ROLLED_QUEUES = [
  // The queue itself.
  `${HERE}/SvalSerialQueue.sys.mjs`,
  // A frame lets the next one go ahead while it waits on the user
  // (`onWaiting`), before its own work has ended.
  `${HERE}/SvalAgents.sys.mjs`,
  // A worker has no `Cu`, so it cannot tell automation from a release.
  `${HERE}/SvalSync.worker.mjs`,
];

const TESTS = ["test/**/*.js", "test/**/*.mjs"];

export default [
  {
    files: TESTS,
    plugins: { sval },
    rules: {
      "sval/cleanup-wait": "error",
      "sval/frame-wait": "error",
      "sval/numbered-name": "error",
      "sval/panel-getter": "error",
      "sval/stale-baseline": "warn",
      "sval/tick-loop": "error",
      "sval/timer-wait": "error",
      "sval/ui-wording": "error",
      "sval/unawaited-detach": "error",
      "sval/unbounded-wait": "error",
    },
  },
  {
    // head.js is where an engine is stopped, a page is waited for, a tab is
    // selected, an accessible is read, a native mouse event is sent, two
    // lengths are compared, a control is clicked and a key is pressed.
    files: ["test/browser/*.js"],
    ignores: [`${HERE}/test/browser/head.js`],
    plugins: { sval },
    rules: {
      "sval/accessible-read": "error",
      "sval/address-wait": "error",
      "sval/bare-click": "error",
      "sval/bare-key": "error",
      "sval/bare-terminate": "error",
      "sval/hand-rolled-tolerance": "error",
      "sval/native-input": "error",
      "sval/tab-switch": "error",
    },
  },
  {
    // The browser tests' head.js puts SvalTestWait's waitForCondition in
    // place of Mozilla's for the whole run of a browser test.
    files: TESTS,
    ignores: [`${HERE}/test/browser/**`, `${HERE}/test/shares/browser/**`],
    plugins: { sval },
    rules: {
      "sval/raw-condition-wait": "error",
    },
  },
  {
    files: ["**/*.js", "**/*.mjs"],
    ignores: [
      `${HERE}/test/**`,
      `${HERE}/sval_core.mjs`,
      ...HAND_ROLLED_QUEUES,
    ],
    plugins: { sval },
    rules: {
      "sval/hand-rolled-queue": "error",
    },
  },
  {
    files: ["**/*.js", "**/*.mjs"],
    ignores: [`${HERE}/sval_core.mjs`],
    plugins: { sval },
    rules: {
      "sval/error-name": "error",
    },
  },
  {
    // SvalTabBrowser is a window's tab model, bound as its `gBrowser`, and
    // every other module asks `SvalTabBrowser.of` for it. SvalPrivateJars
    // reads a window's tabs itself: test_sval_private.js lets it import
    // nothing that can write, and SvalTabBrowser imports modules that do.
    files: ["**/*.js", "**/*.mjs"],
    ignores: [
      `${HERE}/test/**`,
      `${HERE}/sval_core.mjs`,
      `${HERE}/SvalTabBrowser.sys.mjs`,
      `${HERE}/SvalPrivateJars.sys.mjs`,
    ],
    plugins: { sval },
    rules: {
      "sval/bare-gbrowser": "error",
      "sval/stale-baseline": "warn",
    },
  },
  {
    // SvalDom has the one element builder and the namespace's one name.
    files: ["**/*.js", "**/*.mjs"],
    ignores: [
      `${HERE}/test/**`,
      `${HERE}/sval_core.mjs`,
      `${HERE}/SvalDom.sys.mjs`,
    ],
    plugins: { sval },
    rules: {
      "sval/local-element-builder": "error",
    },
  },
  {
    // The UI's text lives in Fluent files. tracker-owners holds companies'
    // names, which no language translates.
    files: ["**/*.js", "**/*.mjs"],
    ignores: [
      `${HERE}/test/**`,
      `${HERE}/sval_core.mjs`,
      `${HERE}/tracker-owners/**`,
    ],
    plugins: { sval },
    rules: {
      "sval/code-text": "error",
    },
  },
];
