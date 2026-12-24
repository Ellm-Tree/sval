/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Sval's Linux packages put a symlink to Sval on the PATH, and their desktop
 * entries run it by name. These tests lay an install out that way and ask the
 * desktop, through GLib, which browser is the default.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

const SVAL_ENTRY = "app.sval.sval.desktop";

const entry = extra => `[Desktop Entry]
Version=1.0
Type=Application
Name=Sval
Exec=sval %u
${extra}`;

const WEB =
  "MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;\n";

let gMimeApps;
let gShell;

add_setup(async function lay_out_an_install() {
  const root = await makeTempDir("sval-default-browser");
  const dir = async (...parts) => {
    const path = PathUtils.join(root, ...parts);
    await IOUtils.makeDirectory(path, { createAncestors: true });
    return path;
  };
  const bin = await dir("bin");
  const program = PathUtils.join(await dir("opt", "sval"), "sval");
  const applications = await dir("system", "applications");
  const config = await dir("config");

  await IOUtils.writeUTF8(program, "#!/bin/sh\n");
  await IOUtils.setPermissions(program, 0o755);
  const ln = await Subprocess.call({
    command: await Subprocess.pathSearch("ln"),
    arguments: ["-s", program, PathUtils.join(bin, "sval")],
  });
  Assert.equal((await ln.wait()).exitCode, 0, "the symlink was made");

  const entries = {
    [SVAL_ENTRY]: entry(WEB),
    // The entries that name Sval's other windows run the same command.
    "sval-agent.desktop": entry("NoDisplay=true\n"),
    "sval-peek.desktop": entry("NoDisplay=true\n"),
    "sval-pip.desktop": entry("NoDisplay=true\n"),
  };
  for (const [id, text] of Object.entries(entries)) {
    await IOUtils.writeUTF8(PathUtils.join(applications, id), text);
  }

  gMimeApps = PathUtils.join(config, "mimeapps.list");
  Services.env.set("XDG_CONFIG_HOME", config);
  Services.env.set("XDG_CONFIG_DIRS", await dir("system-config"));
  Services.env.set("XDG_DATA_HOME", await dir("data"));
  Services.env.set("XDG_DATA_DIRS", PathUtils.join(root, "system"));
  Services.env.set("PATH", `${bin}:${Services.env.get("PATH")}`);
  // The running program is xpcshell, so this names the installed one.
  Services.env.set("MOZ_APP_LAUNCHER", program);

  // GLib reads mimeapps.list at its first lookup and learns of a later write
  // only from a file monitor, so the choice is in place before that lookup.
  // The file holds what `xdg-settings set default-web-browser` writes.
  await IOUtils.writeUTF8(
    gMimeApps,
    `[Default Applications]
x-scheme-handler/http=${SVAL_ENTRY}
x-scheme-handler/https=${SVAL_ENTRY}
text/html=${SVAL_ENTRY}
`
  );
  gShell = Cc["@mozilla.org/browser/shell-service;1"].getService(
    Ci.nsIShellService
  );
});

add_task(function sval_chosen_in_the_desktop_is_the_default() {
  Assert.ok(
    gShell.isDefaultBrowser(false),
    "Sval knows the desktop opens links in it"
  );
});

add_task(async function sval_s_own_button_chooses_the_installed_app() {
  gShell.setDefaultBrowser(false);
  const chosen = await IOUtils.readUTF8(gMimeApps);
  for (const type of [
    "x-scheme-handler/http",
    "x-scheme-handler/https",
    "application/xhtml+xml",
  ]) {
    Assert.ok(
      chosen.split("\n").includes(`${type}=${SVAL_ENTRY}`),
      `${type} opens in the installed Sval`
    );
  }
  Assert.ok(gShell.isDefaultBrowser(false), "Sval is the default");
});
