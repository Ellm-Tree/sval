/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/* exported SVAL_ENTRY, layOutInstall */

"use strict";

/**
 * Lays Sval out as its Linux packages install it, in a directory of the
 * test's own: a symlink to Sval on the PATH, and desktop entries that run it
 * by name. GLib reads the environment and the lists of default applications
 * once per process, so a test file has one install and one starting choice.
 */

const { Subprocess } = ChromeUtils.importESModule(
  "resource://gre/modules/Subprocess.sys.mjs"
);
const { makeTempDir } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestTemp.sys.mjs"
).SvalTestTemp;

const SVAL_ENTRY = "app.sval.sval.desktop";

const WEB =
  "MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;\n";

const desktopEntry = (command, extra) => `[Desktop Entry]
Version=1.0
Type=Application
Name=${command}
Exec=${command} %u
${extra}`;

const defaultsList = id => `[Default Applications]
x-scheme-handler/http=${id}
x-scheme-handler/https=${id}
text/html=${id}
`;

/**
 * @param {object} options
 * @param {string} options.chosen
 *   The entry mimeapps.list names as the default browser, as
 *   `xdg-settings set default-web-browser` writes it.
 * @param {string[]} [options.others]
 *   Other programs to install, each with an entry named for it.
 * @param {string} [options.desktop]
 *   The desktop that is running, as XDG_CURRENT_DESKTOP names it.
 * @param {string} [options.desktopChosen]
 *   The entry that desktop's own list names, which GLib reads first.
 * @returns {Promise<{shell: nsIShellService, mimeApps: string}>}
 *   The shell service, and the path of mimeapps.list.
 */
async function layOutInstall({
  chosen,
  others = [],
  desktop = "SvalTest",
  desktopChosen,
}) {
  const root = await makeTempDir("sval-default-browser");
  const dir = async (...parts) => {
    const path = PathUtils.join(root, ...parts);
    await IOUtils.makeDirectory(path, { createAncestors: true });
    return path;
  };
  const makeProgram = async path => {
    await IOUtils.writeUTF8(path, "#!/bin/sh\n");
    await IOUtils.setPermissions(path, 0o755);
  };
  const bin = await dir("bin");
  const program = PathUtils.join(await dir("opt", "sval"), "sval");
  const applications = await dir("system", "applications");
  const config = await dir("config");

  await makeProgram(program);
  const ln = await Subprocess.call({
    command: await Subprocess.pathSearch("ln"),
    arguments: ["-s", program, PathUtils.join(bin, "sval")],
  });
  Assert.equal((await ln.wait()).exitCode, 0, "the symlink was made");

  const entries = {
    [SVAL_ENTRY]: desktopEntry("sval", WEB),
    // The entries that name Sval's other windows run the same command.
    "sval-agent.desktop": desktopEntry("sval", "NoDisplay=true\n"),
    "sval-peek.desktop": desktopEntry("sval", "NoDisplay=true\n"),
    "sval-pip.desktop": desktopEntry("sval", "NoDisplay=true\n"),
  };
  for (const name of others) {
    await makeProgram(PathUtils.join(bin, name));
    entries[`${name}.desktop`] = desktopEntry(name, WEB);
  }
  for (const [id, text] of Object.entries(entries)) {
    await IOUtils.writeUTF8(PathUtils.join(applications, id), text);
  }

  const mimeApps = PathUtils.join(config, "mimeapps.list");
  await IOUtils.writeUTF8(mimeApps, defaultsList(chosen));
  if (desktopChosen) {
    await IOUtils.writeUTF8(
      PathUtils.join(config, `${desktop.toLowerCase()}-mimeapps.list`),
      defaultsList(desktopChosen)
    );
  }

  Services.env.set("XDG_CONFIG_HOME", config);
  Services.env.set("XDG_CONFIG_DIRS", await dir("system-config"));
  Services.env.set("XDG_DATA_HOME", await dir("data"));
  Services.env.set("XDG_DATA_DIRS", PathUtils.join(root, "system"));
  Services.env.set("XDG_CURRENT_DESKTOP", desktop);
  Services.env.set("PATH", `${bin}:${Services.env.get("PATH")}`);
  // The running program is xpcshell, so this names the installed one.
  Services.env.set("MOZ_APP_LAUNCHER", program);

  const shell = Cc["@mozilla.org/browser/shell-service;1"].getService(
    Ci.nsIShellService
  );
  return { shell, mimeApps };
}
