/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * A shared folder Sval reaches over the network itself, with no help from
 * the operating system: a folder on an SMB share or with a cloud provider
 * (desktop connectors spec §2, cloud connectors spec §4). The chosen folder is
 * kept as a root string the helper reads (`Location` in `tools/sval-folder/src/remote/mod.rs`):
 * `smb://[user@]host[:port]/share/folder...`, `dropbox:/folder...` or
 * `onedrive:/folder...`, each segment percent-encoded.
 *
 * **The password or token is kept with the sync key** (`SvalSecretStore`), never in
 * the root or the settings file, and goes to the helper in each request's
 * `auth`. One secret holds the sign-ins of the roots chosen, by root, so a
 * failed change of folder leaves the folder in use signed in.
 */

const lazy = {};

// Lazy, so the panel model can name a remote folder without loading the
// secret store.
ChromeUtils.defineESModuleGetters(lazy, {
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
  folderProblem: "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs",
  SvalSecretStore: "moz-src:///browser/components/sval/SvalSecretStore.sys.mjs",
  SvalSharedFolder:
    "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs",
});

/** The secret that holds every remote root's sign-in. */
export const SIGN_INS_SECRET = "shared-folder-sign-ins";

const SMB = "smb://";

/**
 * The cloud providers Sval reaches, by the scheme of their roots, and the
 * name each goes by.
 */
export const CLOUDS = Object.freeze({
  dropbox: "Dropbox",
  onedrive: "OneDrive",
});

/**
 * The image of a cloud provider's mark, which its name always stands beside.
 *
 * @param {string} service A key of `CLOUDS`.
 * @returns {string}
 */
export function cloudMark(service) {
  return `chrome://browser/content/sval/sync-services/${service}.svg`;
}

/**
 * Where a remote folder is, as the folder browser's heading for its list.
 *
 * @param {string} root An SMB or cloud folder.
 * @returns {string}
 */
export function folderTrail(root) {
  const smb = parseSmbRoot(root);
  const top = smb ? [smb.host, smb.share] : [parseCloudRoot(root).name];
  const { folder } = smb ?? parseCloudRoot(root);
  return [...top, ...folder.split("/").filter(Boolean)].join(" › ");
}

/**
 * How old a kept sign-in is before a renewed one replaces it. Microsoft's
 * last 90 days and stay good once renewed, and each write may cost a
 * Keychain prompt.
 */
const RENEW_AFTER_MS = 7 * 24 * 60 * 60 * 1000;

/**
 * The sign-ins read from the secret store, by root, kept for the run: each
 * shared step asks for one, and on macOS a read may cost a Keychain prompt.
 * Null until first read.
 */
let signIns = null;

/**
 * Whether `root` names a remote folder. A root that does is never a path on
 * any platform.
 *
 * @param {string|null} root
 * @returns {boolean}
 */
export function isRemoteRoot(root) {
  return (
    typeof root === "string" && (root.startsWith(SMB) || cloudOf(root) !== null)
  );
}

/**
 * @param {string} root
 * @returns {?string} the key of `CLOUDS` whose folder `root` names.
 */
function cloudOf(root) {
  const service = /^([a-z]+):\//.exec(root)?.[1];
  return service && Object.hasOwn(CLOUDS, service) ? service : null;
}

/**
 * The parts of a cloud provider's root, or null when `root` is not one.
 *
 * @param {string} root
 * @returns {?{service: string, name: string, folder: string}} `service` is a
 *   key of `CLOUDS` and `name` what it goes by. `folder` is `/`-separated,
 *   empty for the top of the user's files there.
 */
export function parseCloudRoot(root) {
  const service = typeof root === "string" ? cloudOf(root) : null;
  if (!service) {
    return null;
  }
  try {
    const folder = root
      .slice(service.length + 2)
      .split("/")
      .filter(Boolean)
      .map(decodeURIComponent)
      .join("/");
    return { service, name: CLOUDS[service], folder };
  } catch {
    return null;
  }
}

/**
 * The root for a folder with a cloud provider.
 *
 * @param {string} service A key of `CLOUDS`.
 * @param {string} folder `/`-separated, empty for the top of the user's files.
 * @returns {string}
 */
export function cloudRoot(service, folder) {
  const segments = folder.split("/").filter(Boolean).map(encodeSegment);
  return `${service}:/${segments.join("/")}`;
}

function encodeSegment(segment) {
  return encodeURIComponent(segment);
}

/**
 * The parts of an SMB root, or null when `root` is not one.
 *
 * @param {string} root
 * @returns {?{host: string, port: number, share: string, folder: string,
 *   username: string}} `folder` is `/`-separated, empty for the share.
 */
export function parseSmbRoot(root) {
  if (typeof root !== "string" || !root.startsWith(SMB)) {
    return null;
  }
  const rest = root.slice(SMB.length);
  const slash = rest.indexOf("/");
  if (slash < 0) {
    return null;
  }
  const authority = rest.slice(0, slash);
  const at = authority.lastIndexOf("@");
  let username = "";
  let hostport = authority;
  try {
    if (at >= 0) {
      username = decodeURIComponent(authority.slice(0, at));
      hostport = authority.slice(at + 1);
    }
    const colon = hostport.lastIndexOf(":");
    let host = hostport;
    let port = 445;
    if (colon >= 0 && !hostport.slice(colon).includes("]")) {
      host = hostport.slice(0, colon);
      port = Number(hostport.slice(colon + 1));
    }
    const segments = rest
      .slice(slash + 1)
      .split("/")
      .filter(Boolean)
      .map(decodeURIComponent);
    if (!host || !segments.length || !Number.isInteger(port)) {
      return null;
    }
    return {
      host,
      port,
      share: segments[0],
      folder: segments.slice(1).join("/"),
      username,
    };
  } catch {
    return null;
  }
}

/**
 * The root for a folder on an SMB share. `server` is what the user typed: a
 * host name or address, with `:port` when the server does not listen on 445.
 * `folder` is `/`- or `\`-separated, and may start with the share's name.
 *
 * @param {object} where
 * @param {string} where.server
 * @param {string} where.share
 * @param {string} [where.folder]
 * @param {string} [where.username]
 * @returns {string|null} null when a part is missing or cannot be a name.
 */
export function smbRoot({ server, share, folder = "", username = "" }) {
  const host = server
    .trim()
    .replace(/^smb:\/\//i, "")
    .replace(/^[\\/]+/, "")
    .replace(/[\\/].*$/, "");
  const segments = [share, ...folder.split(/[\\/]+/)]
    .map(segment => segment.trim())
    .filter(Boolean);
  if (!host || !segments.length || /\s/.test(host)) {
    return null;
  }
  if (segments.some(segment => segment === "." || segment === "..")) {
    return null;
  }
  const user = username.trim();
  const authority = user ? `${encodeSegment(user)}@${host}` : host;
  return `${SMB}${authority}/${segments.map(encodeSegment).join("/")}`;
}

/**
 * The name the folder goes by: its own name, or the share's.
 *
 * @param {string} root
 * @returns {string}
 */
export function remoteFolderName(root) {
  const cloud = parseCloudRoot(root);
  if (cloud) {
    return cloud.folder.split("/").at(-1) || cloud.name;
  }
  const smb = parseSmbRoot(root);
  if (!smb) {
    return root;
  }
  return smb.folder ? smb.folder.split("/").at(-1) : smb.share;
}

/**
 * Where the folder is, as the user would type it to find it again:
 * `smb://server/share/folder`, without the username, or `Dropbox/folder`.
 *
 * @param {string} root
 * @returns {string}
 */
export function remoteFolderPlace(root) {
  const cloud = parseCloudRoot(root);
  if (cloud) {
    return [cloud.name, cloud.folder].filter(Boolean).join("/");
  }
  const smb = parseSmbRoot(root);
  if (!smb) {
    return root;
  }
  const server = smb.port === 445 ? smb.host : `${smb.host}:${smb.port}`;
  return `${SMB}${[server, smb.share, smb.folder].filter(Boolean).join("/")}`;
}

/**
 * The last segment of a remote root's folder, as `PathUtils.filename` gives a
 * path's. Null for a share's root, which has no folder above it.
 *
 * @param {string} root
 * @returns {string|null}
 */
export function remoteFilename(root) {
  const cloud = parseCloudRoot(root);
  if (cloud) {
    return cloud.folder.split("/").at(-1) || null;
  }
  const smb = parseSmbRoot(root);
  return smb?.folder ? smb.folder.split("/").at(-1) : null;
}

/**
 * The root of the folder that holds `root`'s, as `PathUtils.parent` gives a
 * path's. Null for a share's root.
 *
 * @param {string} root
 * @returns {string|null}
 */
export function remoteParent(root) {
  const cloud = parseCloudRoot(root);
  if (cloud) {
    return cloud.folder
      ? cloudRoot(cloud.service, cloud.folder.split("/").slice(0, -1).join("/"))
      : null;
  }
  const smb = parseSmbRoot(root);
  if (!smb?.folder) {
    return null;
  }
  const server = smb.port === 445 ? smb.host : `${smb.host}:${smb.port}`;
  return smbRoot({
    server,
    share: smb.share,
    folder: smb.folder.split("/").slice(0, -1).join("/"),
    username: smb.username,
  });
}

/**
 * The root of `segments` below `root`'s folder, as `PathUtils.join` gives a
 * path's. `remoteParent` and `remoteFilename` take it apart again.
 *
 * @param {string} root
 * @param {...string} segments
 * @returns {string|null} null when `root` is not a remote root.
 */
export function remoteJoin(root, ...segments) {
  const cloud = parseCloudRoot(root);
  if (cloud) {
    return cloudRoot(cloud.service, [cloud.folder, ...segments].join("/"));
  }
  const smb = parseSmbRoot(root);
  if (!smb) {
    return null;
  }
  const server = smb.port === 445 ? smb.host : `${smb.host}:${smb.port}`;
  return smbRoot({
    server,
    share: smb.share,
    folder: [smb.folder, ...segments].join("/"),
    username: smb.username,
  });
}

async function readSignIns() {
  if (!signIns) {
    const bytes = await lazy.SvalSecretStore.read(SIGN_INS_SECRET);
    let stored = {};
    if (bytes) {
      try {
        stored = JSON.parse(new TextDecoder().decode(bytes));
      } catch {
        stored = {};
      }
    }
    signIns = new Map(
      Object.entries(stored ?? {}).filter(
        ([, auth]) =>
          typeof auth?.password === "string" ||
          typeof auth?.refreshToken === "string"
      )
    );
  }
  return signIns;
}

async function writeSignIns(map) {
  signIns = map;
  if (!map.size) {
    await lazy.SvalSecretStore.remove(SIGN_INS_SECRET);
    return;
  }
  const bytes = new TextEncoder().encode(
    JSON.stringify(Object.fromEntries(map))
  );
  await lazy.SvalSecretStore.write(SIGN_INS_SECRET, bytes);
}

export const SvalRemoteFolder = {
  isRemoteRoot,
  parseSmbRoot,
  smbRoot,
  parseCloudRoot,
  cloudRoot,
  folderTrail,
  remoteFolderName,
  remoteFolderPlace,
  remoteFilename,
  remoteParent,
  remoteJoin,

  /**
   * The sign-in a request for `root` carries, or null for a local root or
   * one with no sign-in kept.
   *
   * @param {string} root
   * @returns {Promise<?{password: string}|{refreshToken: string}>}
   */
  async authFor(root) {
    if (!isRemoteRoot(root)) {
      return null;
    }
    return (await readSignIns()).get(root) ?? null;
  },

  /**
   * Keeps `auth` as the sign-in for the folder at `root`: `{ password }` for
   * an SMB folder, `{ refreshToken }` for a cloud provider's.
   *
   * @param {string} root
   * @param {{password: string}|{refreshToken: string}} auth
   */
  async keepSignIn(root, auth) {
    const map = new Map(await readSignIns());
    map.set(root, auth);
    await writeSignIns(map);
  },

  /**
   * Keeps the refresh token a provider gave in place of `used`, once the one
   * kept is old enough to be worth replacing. A folder signed in to again,
   * or no longer chosen, keeps what it has.
   *
   * @param {string} root
   * @param {string} used The refresh token the provider answered.
   * @param {string} renewed
   */
  async renewSignIn(root, used, renewed) {
    const map = new Map(await readSignIns());
    const auth = map.get(root);
    if (auth?.refreshToken !== used) {
      return;
    }
    const age = Date.now() - (auth.savedAt ?? 0);
    if (age >= 0 && age < RENEW_AFTER_MS) {
      return;
    }
    map.set(root, { refreshToken: renewed, savedAt: Date.now() });
    await writeSignIns(map);
  },

  /**
   * Keeps the sign-in kept for `from` as `to`'s, for a folder the user named
   * by the folder inside it.
   *
   * @param {string} from
   * @param {string} to
   */
  async moveSignIn(from, to) {
    const map = new Map(await readSignIns());
    const auth = map.get(from);
    if (!auth) {
      return;
    }
    map.delete(from);
    map.set(to, auth);
    await writeSignIns(map);
  },

  /**
   * Drops every sign-in but `root`'s, once `root` is the folder in use, or
   * every one when no remote folder is.
   *
   * @param {string|null} root
   */
  async keepOnly(root) {
    const map = await readSignIns();
    const kept = new Map([...map].filter(([at]) => at === root));
    if (kept.size !== map.size) {
      await writeSignIns(kept);
    }
  },

  /**
   * Lists `root` with `auth`, before the folder is chosen, so a server or a
   * cloud folder Sval can't reach is said in the panel or dialog that
   * names it, and is never made the sync folder.
   *
   * @param {string} root An SMB or cloud folder.
   * @param {{password: string}|{refreshToken: string}} auth Its sign-in.
   * @param {number} deadline When the helper must have answered.
   * @returns {Promise<?{problem: string, text: string}>} null once the
   *   folder answers; otherwise what `problemOf` says.
   */
  async reachProblem(root, auth, deadline) {
    const answer = await lazy.SvalSharedFolder.listFolders({
      root,
      auth,
      deadline,
    });
    return answer.reachable ? null : this.problemOf(root, answer);
  },

  /**
   * What an answer that did not reach `root` means, for the panel or dialog
   * that names the folder.
   *
   * @param {string} root An SMB or cloud folder.
   * @param {object} answer The helper's unreachable answer.
   * @returns {{problem: string, text: string}} `problem`, `sign-in`,
   *   `denied`, `gone`, `setting-up`, `refused`, `unreadable` or
   *   `unreachable`, and the sentence that says it. `refused` is a provider
   *   that answered with a fault of its own.
   */
  problemOf(root, answer) {
    // The last call's status and error code, when the provider answered it.
    const code = /(?:^|, )(\d{3}[\w ]*)$/.exec(answer.failures ?? "")?.[1];
    let problem = code ? "refused" : "unreachable";
    if (answer.error === "SignInError") {
      problem = "sign-in";
    } else if (answer.error === "SettingUpError") {
      problem = "setting-up";
    } else if (cloudOf(root) && answer.error === "UnknownError" && !code) {
      problem = "unreadable";
    } else {
      const kind = lazy.folderProblem(answer.reason, answer.error);
      if (kind === "gone" || kind === "denied") {
        problem = kind;
      }
    }
    const smb = parseSmbRoot(root);
    const host = smb?.host;
    const smbPlace = smb?.folder ? "folder you chose" : "share you entered";
    const cloud = parseCloudRoot(root);
    const name = cloud?.name;
    const cloudGone = cloud?.folder
      ? `Sval can't find the folder you chose in your ${name}.`
      : `Sval can't find any storage in your ${name}. Open ${name} in a ` +
        `browser tab to set up your storage, then try again.`;
    const text = {
      "sign-in": smb
        ? `${host} didn't accept the username and password you entered.`
        : `${name} didn't accept Sval's sign-in.`,
      denied: smb
        ? `${host} accepted the username and password, but the account ` +
          `doesn't have access to the ${smbPlace}.`
        : `Your ${name} doesn't let Sval open the folder you chose.`,
      gone: smb ? `Sval can't find the ${smbPlace} on ${host}.` : cloudGone,
      refused: `Sval couldn't open your ${name} because ${name} sent back an error: ${code}.`,
      unreadable: `Sval couldn't open your ${name} because Sval couldn't read what ${name} sent back.`,
      "setting-up": `${name} is still setting up your storage. Try again in a few minutes.`,
      unreachable: smb
        ? `Sval can't reach ${host}. Check the server address and make ` +
          `sure this device is on the same network as the server.`
        : `Sval can't reach ${name}. Check your internet connection.`,
    }[problem];
    return { problem, text };
  },

  /**
   * The folders in a remote folder that is not yet chosen. An account that
   * has never used the provider has its storage made by the first request,
   * so the folder is asked for again until that is done.
   *
   * @param {string} root An SMB or cloud folder.
   * @param {{password: string}|{refreshToken: string}} auth Its sign-in.
   * @param {number} within How long one request may take, in ms.
   * @param {Function} [settingUp] Told each time the storage is still being
   *   made. False stops the asking.
   * @returns {Promise<object>} as `SvalSharedFolder.listFolders`.
   */
  async listFolders(root, auth, within, settingUp = () => true) {
    const giveUp = Date.now() + this._settingUpMs;
    for (;;) {
      const answer = await lazy.SvalSharedFolder.listFolders({
        root,
        auth,
        deadline: Date.now() + within,
      });
      if (
        answer.error !== "SettingUpError" ||
        Date.now() > giveUp ||
        settingUp() === false
      ) {
        return answer;
      }
      await new Promise(resolve => lazy.setTimeout(resolve, this._askAgainMs));
    }
  },

  /** How long a new account's storage is waited for, and how often asked. */
  _settingUpMs: 120_000,
  _askAgainMs: 3_000,

  /**
   * Makes a folder, and any missing on the way to it, before it is chosen.
   *
   * @param {object} where
   * @param {string} where.top The share, or the top of the user's files.
   * @param {string} where.folder `/`-separated, below `top`.
   * @param {{password: string}|{refreshToken: string}} where.auth The
   *   sign-in for it.
   * @param {number} where.deadline When the helper must have answered.
   * @returns {Promise<?{problem: string, text: string}>} null once the folder
   *   is there; otherwise as `problemOf`, or `not-made` for one the server
   *   would not make.
   */
  async makeFolder({ top, folder, auth, deadline }) {
    const answer = await lazy.SvalSharedFolder.makeDir({
      root: top,
      path: folder,
      auth,
      deadline,
    });
    if (answer.reachable) {
      return null;
    }
    const name = parseCloudRoot(top)?.name ?? parseSmbRoot(top).host;
    // A provider answers 400 or 409 to a name it won't take. Another code
    // is a fault that a different name wouldn't mend.
    const code = /(?:^|, )(\d{3}[\w ]*)$/.exec(answer.failures ?? "")?.[1];
    if (answer.error === "UnknownError" && code && !/^4(00|09)/.test(code)) {
      return {
        problem: "refused",
        text: `Sval couldn't make the folder because ${name} sent back an error: ${code}.`,
      };
    }
    if (["UnknownError", "Exists", "InvalidRequest"].includes(answer.error)) {
      return {
        problem: "not-made",
        text:
          `${name} couldn't make a folder with that name. Try a different ` +
          `name.`,
      };
    }
    const { problem, text } = this.problemOf(top, answer);
    const said = {
      denied: `${name} doesn't let Sval make the folder.`,
      refused: `Sval couldn't make the folder because ${name} sent back an error: ${code}.`,
    };
    return { problem, text: said[problem] ?? text };
  },

  /**
   * The note an SMB or cloud panel shows on a Mac whose secrets the
   * Keychain keeps: saving the sign-in is what makes macOS ask.
   *
   * @returns {string}
   */
  keychainNote() {
    return (
      `If macOS asks whether Sval can use ` +
      `“${lazy.SvalSecretStore.userLabel()}”, choose Always Allow.`
    );
  },

  /** Forgets what was read, so a test starts from the store. */
  _reset() {
    signIns = null;
  },
};
