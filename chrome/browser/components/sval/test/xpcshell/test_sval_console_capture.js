/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Browser code's warnings and errors reach Sval's log file (feedback spec
 * §3.7): once each, marked `console`, by their name, file and line, and
 * with nothing of their message's own words.
 */

"use strict";

const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;
const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { SvalLog, SVAL_LOG_FILE, _SvalLogFileForTests, startConsoleCapture } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalLog.sys.mjs"
  );

const MARKERS = [
  "title-marker",
  "https://url-marker.example/page",
  "host-marker.example.com",
  "/Users/path-marker/Documents",
];

let dir;

add_setup(async () => {
  do_get_profile();
  dir = await makeTempDir("sval-console-capture");
  _SvalLogFileForTests.use(dir);
  registerCleanupFunction(async () => {
    await _SvalLogFileForTests.written();
    _SvalLogFileForTests.use(null);
  });
  startConsoleCapture();
});

async function logText() {
  await _SvalLogFileForTests.written();
  return IOUtils.readUTF8(PathUtils.join(dir, SVAL_LOG_FILE)).catch(() => "");
}

/**
 * Waits until the log holds `text`, which the console hands over async.
 *
 * @param {string} text
 * @returns {Promise<string>} The log.
 */
async function untilLogged(text) {
  await within(
    (async () => {
      while (!(await logText()).includes(text)) {
        await new Promise(resolve => Services.tm.dispatchToMainThread(resolve));
      }
    })(),
    10_000,
    `the log line holding ${text}`
  );
  return logText();
}

add_task(async function an_uncaught_error_reaches_the_log() {
  // Browser code is a system-principal script with a privileged address; the
  // engine reports its uncaught error as chrome JavaScript, from that file.
  const browserCode = Cu.Sandbox(
    Services.scriptSecurityManager.getSystemPrincipal()
  );
  browserCode.Services = Services;
  browserCode.markers = MARKERS.join(" ");
  Cu.evalInSandbox(
    "Services.tm.dispatchToMainThread(() => {\n" +
      "  throw new TypeError(`${markers}`);\n" +
      "});",
    browserCode,
    null,
    "resource://sval-test/BrowserCode.sys.mjs",
    1
  );
  const text = await untilLogged("(BrowserCode.sys.mjs:2)");
  const lines = text.split("\n").filter(l => l.includes("BrowserCode"));
  Assert.equal(lines.length, 1, "once");
  Assert.ok(
    / error console: TypeError \(BrowserCode\.sys\.mjs:2\)$/.test(lines[0]),
    `named, as an error, with its file and line: ${lines[0]}`
  );
  for (const marker of MARKERS) {
    Assert.ok(!text.includes(marker), `without ${marker}`);
  }
});

add_task(async function an_engine_error_carries_its_template_id() {
  const browserCode = Cu.Sandbox(
    Services.scriptSecurityManager.getSystemPrincipal()
  );
  browserCode.Services = Services;
  Cu.evalInSandbox(
    "Services.tm.dispatchToMainThread(() => {\n" +
      "  const tab = undefined; tab.title;\n" +
      "});",
    browserCode,
    null,
    "resource://sval-test/EngineError.sys.mjs",
    1
  );
  const text = await untilLogged("(EngineError.sys.mjs:2)");
  Assert.ok(
    / error console: TypeError JSMSG_\w+ \(EngineError\.sys\.mjs:2\)/.test(
      text
    ),
    "named by its class and the engine's id for it"
  );
});

add_task(async function a_console_call_keeps_only_an_errors_name() {
  console.warn(MARKERS.join(" "));
  console.error(new RangeError(MARKERS.join(" ")));
  const text = await untilLogged(" error console: RangeError");
  Assert.ok(/ warn console: /.test(text), "the warning is kept, as a warning");
  for (const marker of MARKERS) {
    Assert.ok(!text.includes(marker), `without ${marker}`);
  }
});

add_task(async function sval_lines_are_not_kept_twice() {
  SvalLog.warn("own-marker");
  console.warn(new SyntaxError());
  const text = await untilLogged(" warn console: SyntaxError");
  const lines = text.split("\n").filter(l => /own-marker$/.test(l));
  Assert.equal(lines.length, 1, "SvalLog's own line is in the file once");
  Assert.ok(lines[0].includes(" warn sval: "), "marked as Sval's");
});

add_task(async function a_private_window_error_is_not_kept() {
  const report = (file, fromPrivateWindow) => {
    const error = Cc["@mozilla.org/scripterror;1"].createInstance(
      Ci.nsIScriptError
    );
    error.init(
      "Error: a message",
      `resource://sval-test/${file}`,
      7,
      0,
      Ci.nsIScriptError.errorFlag,
      "chrome javascript",
      fromPrivateWindow,
      true
    );
    Services.console.logMessage(error);
  };
  report("PrivateWindow.sys.mjs", true);
  report("PublicAfterPrivate.sys.mjs", false);
  // The console hands messages over in order, so once the later one is in
  // the log the private one has been passed over.
  const log = await untilLogged("PublicAfterPrivate.sys.mjs");
  Assert.ok(
    !log.includes("PrivateWindow.sys.mjs"),
    "an error from a private window stays out of the log"
  );
});
