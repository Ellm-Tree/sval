/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Signing in to a cloud provider, for a shared folder kept with it (desktop
 * connectors spec §3, cloud connectors spec §2.4). Sval signs in with OAuth 2
 * and PKCE, and asks for a refresh token, which the helper turns into access
 * tokens (`Account` in `tools/sval-cloud/src/http.rs`). Google alone also
 * wants a secret, which only the helper's build is given, so the helper trades
 * its code.
 *
 * The provider's page opens in a Peek. Once the user allows Sval, the
 * provider sends the page to its `redirect`, an address nothing answers. A
 * scheme no app on the computer handles would be dropped at
 * `nsExtProtocolChannel::OpenURL` before any dispatcher sees it, and a
 * loopback address would fail to connect. So while a sign-in is under way
 * Sval reads each HTTP response as it arrives (`http-on-examine-response`)
 * for a redirect there, and each request as it starts
 * (`http-on-modify-request`) for a page that goes there by itself. It cancels
 * the load and settles the sign-in from the address.
 */

import { textFrom } from "moz-src:///browser/components/sval/SvalText.sys.mjs";

const text = textFrom("sval/first-run.ftl");

const lazy = {};

ChromeUtils.defineESModuleGetters(lazy, {
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  SvalLog: "moz-src:///browser/components/sval/SvalLog.sys.mjs",
  SvalPeek: "moz-src:///browser/components/sval/SvalPeek.sys.mjs",
  SvalSharedFolder:
    "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs",
  clearTimeout: "resource://gre/modules/Timer.sys.mjs",
  setTimeout: "resource://gre/modules/Timer.sys.mjs",
});

const DROPBOX_KEY = "94ncbej3k9vjzo7";

/**
 * Each provider: what an error calls it, the address of its sign-in page and of its token
 * endpoint (null for the one whose codes the helper trades), Sval's app there, where it sends a sign-in back, the hosts its
 * page's loads are told apart by in the log, and what its two requests carry
 * besides OAuth's own fields. The ids are public, and each is the connector's
 * in `tools/sval-cloud`.
 */
export const PROVIDERS = Object.freeze({
  dropbox: {
    name: "Dropbox",
    authorize: "https://www.dropbox.com/oauth2/authorize",
    token: "https://api.dropboxapi.com/oauth2/token",
    clientId: DROPBOX_KEY,
    // The scheme Dropbox sends a phone app's sign-in back through, which it
    // accepts without the app listing it.
    redirect: `db-${DROPBOX_KEY}://2/token`,
    hosts: /(^|\.)dropbox(api)?\.com$/,
    authorizeFields: { token_access_type: "offline" },
    tokenFields: {},
  },
  onedrive: {
    name: "OneDrive",
    authorize: "https://login.microsoftonline.com/common/oauth2/v2.0/authorize",
    token: "https://login.microsoftonline.com/common/oauth2/v2.0/token",
    clientId: "b6eed83f-43d0-427b-a529-36f3320ae31b",
    // Microsoft takes a loopback address from an app with no secret.
    redirect: "http://localhost/sval/signed-in",
    hosts: /(^|\.)(microsoftonline|live|microsoft)\.com$/,
    authorizeFields: { scope: "Files.ReadWrite offline_access" },
    tokenFields: { scope: "Files.ReadWrite offline_access" },
  },
  googledrive: {
    authorize: "https://accounts.google.com/o/oauth2/v2/auth",
    token: null,
    clientId:
      "929884126485-jalol67uc8qa374jujdl6ge8l3vvrevl.apps.googleusercontent.com",
    redirect: "http://127.0.0.1/sval/signed-in",
    hosts: /(^|\.)google\.com$/,
    // Google gives a refresh token only to an app that asks for offline
    // access, and again only when the user is asked again.
    authorizeFields: {
      scope: "https://www.googleapis.com/auth/drive.file",
      access_type: "offline",
      prompt: "consent",
    },
    tokenFields: {},
  },
});

/** How long the helper may take to trade a code. */
const REDEEM_MS = 20_000;

/** How often a Nextcloud is asked whether the user has allowed Sval. */
const NEXTCLOUD_POLL_MS = 2000;

/** How long a Nextcloud may take over one answer. */
const NEXTCLOUD_ANSWER_MS = 15_000;

/** Thrown when an address has no Nextcloud to sign in to. */
export class NotNextcloud extends Error {
  constructor() {
    super("not a Nextcloud");
    this.name = "NotNextcloud";
  }
}

/** Thrown when the user closes the provider's page or declines to allow Sval. */
export class SignInCancelled extends Error {
  constructor() {
    super("The sign-in was cancelled");
    this.name = "SignInCancelled";
  }
}

function base64url(bytes) {
  return btoa(String.fromCharCode(...bytes))
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function randomText(length) {
  return base64url(crypto.getRandomValues(new Uint8Array(length)));
}

/**
 * The PKCE challenge for `verifier`: its SHA-256, base64url-encoded (RFC 7636
 * §4.2).
 *
 * @param {string} verifier
 * @returns {Promise<string>}
 */
export async function challengeFor(verifier) {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(verifier)
  );
  return base64url(new Uint8Array(digest));
}

/**
 * A provider's sign-in page, asking for a lasting sign-in.
 *
 * @param {string} service A key of `PROVIDERS`.
 * @param {object} params
 * @param {string} params.challenge
 * @param {string} params.state
 * @returns {string}
 */
export function authorizeURL(service, { challenge, state }) {
  const provider = PROVIDERS[service];
  const url = new URL(provider.authorize);
  for (const [name, value] of Object.entries({
    client_id: provider.clientId,
    response_type: "code",
    code_challenge: challenge,
    code_challenge_method: "S256",
    redirect_uri: provider.redirect,
    state,
    ...provider.authorizeFields,
  })) {
    url.searchParams.set(name, value);
  }
  return url.href;
}

/**
 * Whether `uri` is where `provider` sends a sign-in back.
 *
 * @param {object} provider One of `PROVIDERS`.
 * @param {nsIURI} uri
 * @returns {boolean}
 */
function isRedirect(provider, uri) {
  return uri.spec.split(/[?#]/, 1)[0] === provider.redirect;
}

/**
 * The sign-in under way: what its redirect must carry, and how to settle it.
 * Null when none is.
 */
let pending = null;

/** How many of the page's last loads a failed sign-in's warning lists. */
const KEPT_LOADS = 12;

/** How long the page may sit after its last load before Sval says so. */
const IDLE_MS = 15_000;

/**
 * Follows what the sign-in page does, so a sign-in that never comes back
 * says where it stopped. Each load is kept as its kind, scheme, whether its
 * host is the provider's, and how it ended: never an address, a code or a token
 * (`CONTRIBUTING.md` rule 10).
 */
class PageWatch {
  constructor(win, provider) {
    this.win = win;
    this.provider = provider;
    this.loads = [];
    this.idle = null;
    this.browser = null;
    this.onResponse = subject => this._response(subject);
    this.listener = {
      QueryInterface: ChromeUtils.generateQI([
        "nsIWebProgressListener",
        "nsISupportsWeakReference",
      ]),
      onStateChange: (browser, progress, request, flags, status) =>
        this._state(browser, progress, request, flags, status),
      onLocationChange: (browser, progress, request, location) =>
        this._location(browser, progress, location),
    };
    Services.obs.addObserver(this.onResponse, "http-on-examine-response");
    this._attach();
  }

  /** The page's tabs, once the Peek has started. */
  _attach() {
    if (lazy.SvalTabBrowser.of(this.win)) {
      lazy.SvalTabBrowser.of(this.win).addTabsProgressListener(this.listener);
      this.browser = lazy.SvalTabBrowser.of(this.win).selectedBrowser;
      return;
    }
    this.started = subject => {
      if (subject !== this.win) {
        return;
      }
      Services.obs.removeObserver(
        this.started,
        "browser-delayed-startup-finished"
      );
      this.started = null;
      this._attach();
    };
    Services.obs.addObserver(this.started, "browser-delayed-startup-finished");
  }

  _note(entry) {
    this.loads.push(entry);
    if (this.loads.length > KEPT_LOADS) {
      this.loads.shift();
    }
    lazy.SvalLog.info(`sign-in: page ${entry}`);
    lazy.clearTimeout(this.idle);
    this.idle = lazy.setTimeout(() => this._idle(), IDLE_MS);
  }

  place(uri) {
    if (!uri) {
      return "none";
    }
    let host = "";
    try {
      host = uri.host;
    } catch {}
    return `${uri.scheme}${this.provider.hosts.test(host) ? "(provider)" : ""}`;
  }

  _ours(browsingContext) {
    return (
      !!this.browser && browsingContext?.top === this.browser.browsingContext
    );
  }

  _response(subject) {
    let channel;
    try {
      channel = subject.QueryInterface(Ci.nsIHttpChannel);
    } catch {
      return;
    }
    const info = channel.loadInfo;
    if (
      !this._ours(info?.browsingContext) ||
      info.externalContentPolicyType !== Ci.nsIContentPolicy.TYPE_DOCUMENT
    ) {
      return;
    }
    let entry = `response ${this.place(channel.URI)} ${channel.responseStatus}`;
    try {
      const to = Services.io.newURI(
        channel.getResponseHeader("Location"),
        null,
        channel.URI
      );
      entry += ` redirect-to ${this.place(to)}`;
    } catch {}
    this._note(entry);
  }

  _state(browser, progress, request, flags, status) {
    if (browser !== this.browser || !progress.isTopLevel) {
      return;
    }
    const { STATE_STOP, STATE_IS_DOCUMENT } = Ci.nsIWebProgressListener;
    if (!(flags & STATE_STOP) || !(flags & STATE_IS_DOCUMENT)) {
      return;
    }
    let scheme = "none";
    try {
      scheme = this.place(request.QueryInterface(Ci.nsIChannel).URI);
    } catch {}
    const ended = status ? ChromeUtils.getXPCOMErrorName(status) : "ok";
    this._note(`stopped ${scheme} ${ended}`);
  }

  _location(browser, progress, location) {
    if (browser !== this.browser || !progress.isTopLevel) {
      return;
    }
    this._note(`at ${this.place(location)}`);
  }

  /** The page has done nothing for a while with no redirect back to Sval. */
  _idle() {
    lazy.SvalLog.warn(
      `sign-in: the page has sat ${IDLE_MS / 1000} s without ` +
        `sending Sval back; its last loads: ${this.summary()}`
    );
  }

  summary() {
    return this.loads.join("; ") || "none";
  }

  stop() {
    if (this.started) {
      Services.obs.removeObserver(
        this.started,
        "browser-delayed-startup-finished"
      );
      this.started = null;
    }
    lazy.clearTimeout(this.idle);
    Services.obs.removeObserver(this.onResponse, "http-on-examine-response");
    try {
      if (lazy.SvalTabBrowser.of(this.win)) {
        lazy.SvalTabBrowser.of(this.win).removeTabsProgressListener(
          this.listener
        );
      }
    } catch {}
  }
}

export const SvalCloudSignIn = {
  // Replaced in tests, whose servers have no certificate.
  _nextcloudScheme: "https",
  _nextcloudPollMs: NEXTCLOUD_POLL_MS,
  _nextcloudAnswerMs: NEXTCLOUD_ANSWER_MS,

  /**
   * Signs in to a Nextcloud with its Login Flow v2: the server's own page
   * asks the user, with a second factor where they use one, and gives Sval a
   * password of its own, which the user can revoke on the server.
   *
   * @param {{host: string, path: string}} address Where the server is
   *   (`serverAddress`). A folder's address there serves too.
   * @returns {Promise<{host: string, base: string, username: string,
   *   password: string}>} `base` is where the server keeps the user's files.
   * @throws {SignInCancelled} when the user closes the page.
   * @throws {NotNextcloud} when the server offers no such sign-in.
   */
  async signInToNextcloud({ host, path }) {
    pending?.reject(new SignInCancelled());
    // An address copied from a browser or from Nextcloud's settings goes on
    // past the server's own.
    const at = path.replace(
      /(^|\/)(index\.php|remote\.php|apps|login)(\/.*)?$/,
      ""
    );
    const below = at.split("/").filter(Boolean).map(encodeURIComponent);
    const server = [`${this._nextcloudScheme}://${host}`, ...below].join("/");
    // The server names the password it makes after this.
    const headers = { "User-Agent": "Sval", "OCS-APIRequest": "true" };
    const ask = (url, init = {}) => {
      // `AbortSignal.timeout` needs a window, which a system module has none
      // of. The timer runs on after the answer, whose body it covers too.
      const late = new AbortController();
      lazy.setTimeout(() => late.abort(), this._nextcloudAnswerMs);
      return this._fetch(url, {
        credentials: "omit",
        redirect: "error",
        signal: late.signal,
        ...init,
        headers: { ...headers, ...init.headers },
      });
    };
    const begun = await ask(`${server}/index.php/login/v2`, { method: "POST" });
    const flow = begun.ok ? await begun.json().catch(() => null) : null;
    // Only a web address is opened or asked. A Nextcloud behind a proxy may
    // think it is on plain HTTP and name its pages so, and Sval sends nothing
    // there. The host may be another than the one typed: a server reached by
    // its address at home names its public one.
    const secured = url => {
      const named = typeof url === "string" ? URL.parse(url) : null;
      if (!["http:", "https:"].includes(named?.protocol)) {
        return null;
      }
      named.protocol = `${this._nextcloudScheme}:`;
      return named.href;
    };
    const { token } = flow?.poll ?? {};
    const endpoint = secured(flow?.poll?.endpoint);
    const login = secured(flow?.login);
    if (typeof token !== "string" || !endpoint || !login) {
      throw new NotNextcloud();
    }
    const given = await this._whileOpen(login, async isOver => {
      while (!isOver()) {
        await new Promise(done => lazy.setTimeout(done, this._nextcloudPollMs));
        // 404 until the user has allowed Sval, then 200 once.
        const answer = isOver()
          ? null
          : await ask(endpoint, {
              method: "POST",
              body: new URLSearchParams({ token }),
            }).catch(() => null);
        if (answer?.ok) {
          return answer.json();
        }
      }
      return null;
    });
    const username = given?.loginName;
    const password = given?.appPassword;
    if (typeof username !== "string" || typeof password !== "string") {
      throw new Error("Nextcloud gave no password");
    }
    // The files are kept by the user's id, which the name they sign in with,
    // such as an email address, need not be.
    const basic = btoa(
      String.fromCharCode(
        ...new TextEncoder().encode(`${username}:${password}`)
      )
    );
    const who = await ask(`${server}/ocs/v2.php/cloud/user?format=json`, {
      headers: { Authorization: `Basic ${basic}` },
    });
    const id = who.ok ? (await who.json())?.ocs?.data?.id : null;
    if (typeof id !== "string" || !id) {
      throw new Error(`Nextcloud didn't name the user: ${who.status}`);
    }
    const base = [at, "remote.php/dav/files", id].filter(Boolean).join("/");
    return { host, base, username, password };
  },

  /**
   * Why `signInToNextcloud` failed, for the dialog that asked the address.
   *
   * @param {Error} err What it threw.
   * @param {string} host
   * @returns {?string} null when the user gave up.
   */
  nextcloudProblem(err, host) {
    if (err?.name === "SignInCancelled") {
      return null;
    }
    lazy.SvalLog.warn(
      `signing in to nextcloud failed: ${lazy.SvalLog.errorName(err)}`
    );
    if (err?.name === "NotNextcloud") {
      return text("first-run-remote-nextcloud-missing", { host });
    }
    // What `fetch` throws when nothing answers, at once or in time.
    if (["TypeError", "AbortError"].includes(err?.name)) {
      return text("first-run-remote-webdav-unreachable", { host });
    }
    return text("first-run-remote-nextcloud-sign-in-failed");
  },

  /**
   * Opens a sign-in page and closes it once `work` is done. The user closing
   * the page, or another sign-in, ends the wait.
   *
   * @param {string} url
   * @param {Function} work Called with a function that says whether the wait
   *   is over.
   * @returns {Promise<*>} what `work` resolved to.
   * @throws {SignInCancelled}
   */
  async _whileOpen(url, work) {
    let over = false;
    let win = null;
    const mine = {};
    const closed = Promise.withResolvers();
    mine.reject = err => closed.reject(err);
    const onClosed = subject => {
      if (subject === win) {
        win = null;
        closed.reject(new SignInCancelled());
      }
    };
    pending = mine;
    Services.obs.addObserver(onClosed, "domwindowclosed");
    try {
      win = this._openPage(url);
      return await Promise.race([work(() => over), closed.promise]);
    } finally {
      over = true;
      Services.obs.removeObserver(onClosed, "domwindowclosed");
      if (pending === mine) {
        pending = null;
      }
      if (win && !win.closed) {
        win.close();
      }
    }
  },

  // Replaced in tests.
  _fetch: (...args) => fetch(...args),
  _openPage: url => lazy.SvalPeek.open(Services.io.newURI(url)),
  /** Whether a sign-in follows its page's loads; tests' pages have none. */
  _watchPage: true,

  /**
   * Signs in: opens the provider's page, waits for the user to allow Sval,
   * and trades the code for a refresh token. A sign-in already under way is
   * cancelled.
   *
   * @param {string} service A key of `PROVIDERS`.
   * @returns {Promise<string>} the refresh token.
   * @throws {SignInCancelled} when the user closes the page or declines.
   */
  async signIn(service) {
    const provider = PROVIDERS[service];
    pending?.reject(new SignInCancelled());
    const verifier = randomText(48);
    const state = randomText(16);
    const challenge = await challengeFor(verifier);
    lazy.SvalLog.info(`sign-in: started with ${service}`);
    const code = await new Promise((resolve, reject) => {
      const mine = {
        provider,
        state,
        resolve,
        reject,
        win: null,
        watch: null,
      };
      pending = mine;
      const onResponse = subject => this._examine(subject);
      const onRequest = subject => this._examineRequest(subject);
      const settle = () => {
        if (pending === mine) {
          pending = null;
        }
        Services.obs.removeObserver(onClosed, "domwindowclosed");
        Services.obs.removeObserver(onResponse, "http-on-examine-response");
        Services.obs.removeObserver(onRequest, "http-on-modify-request");
        mine.watch?.stop();
        if (mine.win && !mine.win.closed) {
          mine.win.close();
        }
      };
      const onClosed = subject => {
        if (subject === mine.win) {
          mine.win = null;
          lazy.SvalLog.warn(
            "sign-in: the page closed before the provider sent Sval " +
              `back; its last loads: ${mine.watch?.summary() ?? "none"}`
          );
          mine.reject(new SignInCancelled());
        }
      };
      mine.resolve = value => {
        settle();
        resolve(value);
      };
      mine.reject = err => {
        settle();
        reject(err);
      };
      Services.obs.addObserver(onClosed, "domwindowclosed");
      Services.obs.addObserver(onResponse, "http-on-examine-response");
      Services.obs.addObserver(onRequest, "http-on-modify-request");
      mine.win = this._openPage(authorizeURL(service, { challenge, state }));
      if (this._watchPage) {
        mine.watch = new PageWatch(mine.win, provider);
      }
      lazy.SvalLog.info("sign-in: page opened");
    });
    lazy.SvalLog.info("sign-in: the provider sent Sval back with a code");
    return provider.token
      ? this._redeem(provider, code, verifier)
      : this._redeemInHelper(service, code, verifier);
  },

  /**
   * Trades a sign-in's code for a refresh token.
   *
   * @param {object} provider One of `PROVIDERS`.
   * @param {string} code
   * @param {string} verifier
   * @returns {Promise<string>}
   */
  async _redeem(provider, code, verifier) {
    const response = await this._fetch(provider.token, {
      method: "POST",
      credentials: "omit",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        code,
        grant_type: "authorization_code",
        client_id: provider.clientId,
        code_verifier: verifier,
        redirect_uri: provider.redirect,
        ...provider.tokenFields,
      }).toString(),
    });
    lazy.SvalLog.info(
      `sign-in: the code's exchange answered ${response.status}`
    );
    if (!response.ok) {
      throw new Error(
        `${provider.name} refused the sign-in: ${response.status}`
      );
    }
    const token = (await response.json())?.refresh_token;
    if (typeof token !== "string" || !token) {
      throw new Error(`${provider.name} gave no refresh token`);
    }
    return token;
  },

  /**
   * Has the helper trade a sign-in's code for a refresh token.
   *
   * @param {string} service A key of `PROVIDERS`.
   * @param {string} code
   * @param {string} verifier
   * @returns {Promise<string>}
   */
  async _redeemInHelper(service, code, verifier) {
    const { redirect } = PROVIDERS[service];
    const answer = await lazy.SvalSharedFolder.signIn({
      root: `${service}:/`,
      code,
      verifier,
      redirect,
      deadline: Date.now() + REDEEM_MS,
    });
    const token = answer.refreshToken;
    if (!answer.reachable || typeof token !== "string" || !token) {
      throw new Error(
        `${service} refused the sign-in: ${answer.error ?? answer.reason}`
      );
    }
    return token;
  },

  /**
   * Takes a response that redirects to the provider's `redirect`: the load
   * stops there, and the address settles the sign-in.
   *
   * @param {nsISupports} subject An `http-on-examine-response` channel.
   */
  _examine(subject) {
    let channel;
    let to;
    try {
      channel = subject.QueryInterface(Ci.nsIHttpChannel);
      const status = channel.responseStatus;
      if (status < 300 || status > 399) {
        return;
      }
      to = Services.io.newURI(
        channel.getResponseHeader("Location"),
        null,
        channel.URI
      );
    } catch {
      return;
    }
    if (pending?.provider && isRedirect(pending.provider, to)) {
      channel.cancel(Cr.NS_BINDING_ABORTED);
      this.claimRedirect(to);
    }
  },

  /**
   * Takes a request to the provider's `redirect`, which its page may go to by
   * itself, before it connects to anything.
   *
   * @param {nsISupports} subject An `http-on-modify-request` channel.
   */
  _examineRequest(subject) {
    const channel = subject.QueryInterface(Ci.nsIHttpChannel);
    if (pending?.provider && isRedirect(pending.provider, channel.URI)) {
      channel.cancel(Cr.NS_BINDING_ABORTED);
      this.claimRedirect(channel.URI);
    }
  },

  /**
   * Settles the sign-in under way from its provider's redirect. One whose
   * state is another sign-in's is dropped.
   *
   * @param {nsIURI} uri
   */
  claimRedirect(uri) {
    if (!pending || !isRedirect(pending.provider, uri)) {
      return;
    }
    let params;
    try {
      params = new URL(uri.spec).searchParams;
    } catch {
      return;
    }
    if (params.get("state") !== pending.state) {
      lazy.SvalLog.warn("sign-in: a redirect whose state is another's");
      return;
    }
    const code = params.get("code");
    if (code) {
      pending.resolve(code);
    } else {
      // Both answer `error=access_denied` when the user declines.
      lazy.SvalLog.warn(
        `sign-in: the provider sent Sval back without a code: ${params.get("error") ?? "no error named"}`
      );
      pending.reject(new SignInCancelled());
    }
  },
};
