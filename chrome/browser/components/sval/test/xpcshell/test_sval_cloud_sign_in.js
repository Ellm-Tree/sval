/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * Signing in to a cloud provider (`SvalCloudSignIn`): the page it opens, the
 * redirect it claims, and the code it trades for a refresh token.
 */

const { SvalCloudSignIn, PROVIDERS, authorizeURL, challengeFor } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalCloudSignIn.sys.mjs"
  );
const { within, waitForCondition } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);

const { HttpServer } = ChromeUtils.importESModule(
  "resource://testing-common/httpd.sys.mjs"
);
const { XPCShellContentUtils } = ChromeUtils.importESModule(
  "resource://testing-common/XPCShellContentUtils.sys.mjs"
);

XPCShellContentUtils.init(this);
do_get_profile();

const WAIT_MS = 5000;

const REDIRECT = PROVIDERS.dropbox.redirect;

/** Stands in for the Peek the page opens in: one `close()` call to count. */
function fakePage() {
  const opened = [];
  SvalCloudSignIn._watchPage = false;
  SvalCloudSignIn._openPage = url => {
    const win = {
      url,
      closed: false,
      close() {
        this.closed = true;
      },
    };
    opened.push(win);
    return win;
  };
  return opened;
}

function redirect(params) {
  return Services.io.newURI(`${REDIRECT}?${new URLSearchParams(params)}`);
}

add_task(async function the_challenge_is_rfc_7636s() {
  // RFC 7636 appendix B's example.
  Assert.equal(
    await challengeFor("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"),
    "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"
  );
});

add_task(function the_page_asks_for_a_lasting_sign_in_without_a_secret() {
  const url = new URL(authorizeURL("dropbox", { challenge: "c", state: "s" }));
  Assert.equal(url.origin, "https://www.dropbox.com");
  const query = Object.fromEntries(url.searchParams);
  Assert.deepEqual(query, {
    client_id: PROVIDERS.dropbox.clientId,
    response_type: "code",
    code_challenge: "c",
    code_challenge_method: "S256",
    token_access_type: "offline",
    redirect_uri: REDIRECT,
    state: "s",
  });
});

add_task(async function a_sign_in_trades_its_code_for_a_refresh_token() {
  const opened = fakePage();
  const asked = [];
  SvalCloudSignIn._fetch = async (url, init) => {
    asked.push({ url, body: new URLSearchParams(init.body), init });
    return {
      ok: true,
      status: 200,
      json: async () => ({ refresh_token: "refresh" }),
    };
  };
  const signedIn = SvalCloudSignIn.signIn("dropbox");
  await waitForCondition(() => opened.length, "Dropbox's page");
  const page = new URL(opened[0].url);
  const state = page.searchParams.get("state");

  SvalCloudSignIn.claimRedirect(redirect({ code: "c1", state: "other" }));
  Assert.ok(!opened[0].closed, "another sign-in's redirect settles nothing");

  SvalCloudSignIn.claimRedirect(redirect({ code: "c1", state }));
  Assert.equal(await within(signedIn, WAIT_MS, "the token"), "refresh");
  Assert.ok(opened[0].closed, "the page closes");

  Assert.equal(asked.length, 1);
  Assert.equal(asked[0].url, "https://api.dropboxapi.com/oauth2/token");
  Assert.equal(asked[0].init.credentials, "omit");
  Assert.equal(asked[0].body.get("code"), "c1");
  Assert.equal(asked[0].body.get("grant_type"), "authorization_code");
  Assert.equal(
    await challengeFor(asked[0].body.get("code_verifier")),
    page.searchParams.get("code_challenge"),
    "the verifier is the one the challenge was made from"
  );
});

add_task(async function declining_cancels_the_sign_in() {
  const opened = fakePage();
  const signedIn = SvalCloudSignIn.signIn("dropbox");
  await waitForCondition(() => opened.length, "Dropbox's page");
  const state = new URL(opened[0].url).searchParams.get("state");
  SvalCloudSignIn.claimRedirect(redirect({ error: "access_denied", state }));
  await Assert.rejects(
    within(signedIn, WAIT_MS, "the refusal"),
    err => err.name === "SignInCancelled"
  );
});

/**
 * Runs a sign-in to the point Dropbox sends Sval back with a code, with the
 * token endpoint answering `answer`.
 *
 * @param {object} answer What `fetch` resolves to.
 * @returns {Promise<string>} the sign-in.
 */
async function signInAnswered(answer) {
  const opened = fakePage();
  SvalCloudSignIn._fetch = async () => answer;
  const signedIn = SvalCloudSignIn.signIn("dropbox");
  await waitForCondition(() => opened.length, "Dropbox's page");
  const state = new URL(opened[0].url).searchParams.get("state");
  SvalCloudSignIn.claimRedirect(redirect({ code: "c3", state }));
  return signedIn;
}

add_task(async function a_refused_exchange_fails_the_sign_in() {
  await Assert.rejects(
    within(
      signInAnswered({ ok: false, status: 400, json: async () => ({}) }),
      WAIT_MS,
      "the refused exchange"
    ),
    err => err.name !== "SignInCancelled",
    "as a failure, which the page reports"
  );
  await Assert.rejects(
    within(
      signInAnswered({
        ok: true,
        status: 200,
        json: async () => ({ access_token: "only" }),
      }),
      WAIT_MS,
      "the exchange with no refresh token"
    ),
    err => err.name !== "SignInCancelled",
    "and an exchange that gives no lasting sign-in fails too"
  );
});

add_task(async function a_new_sign_in_cancels_the_one_before() {
  const opened = fakePage();
  const first = SvalCloudSignIn.signIn("dropbox");
  await waitForCondition(() => opened.length, "the first page");
  const second = SvalCloudSignIn.signIn("dropbox");
  await Assert.rejects(
    within(first, WAIT_MS, "the first sign-in"),
    err => err.name === "SignInCancelled"
  );
  Assert.ok(opened[0].closed, "its page closes");
  await waitForCondition(() => opened.length === 2, "the second page");
  const state = new URL(opened[1].url).searchParams.get("state");
  SvalCloudSignIn.claimRedirect(redirect({ error: "access_denied", state }));
  await Assert.rejects(
    within(second, WAIT_MS, "the second sign-in"),
    err => err.name === "SignInCancelled"
  );
});

/**
 * A response as `http-on-examine-response` hands it to `_examine`.
 *
 * @param {number} status
 * @param {string} [location] Its `Location` header.
 * @returns {object}
 */
function response(status, location) {
  const channel = {
    URI: Services.io.newURI("https://www.dropbox.com/oauth2/authorize_submit"),
    responseStatus: status,
    cancelled: null,
    QueryInterface: () => channel,
    getResponseHeader(name) {
      if (name !== "Location" || !location) {
        throw Components.Exception("", Cr.NS_ERROR_NOT_AVAILABLE);
      }
      return location;
    },
    cancel(why) {
      this.cancelled = why;
    },
  };
  return channel;
}

add_task(async function dropboxs_302_settles_the_sign_in_and_goes_no_further() {
  const opened = fakePage();
  SvalCloudSignIn._fetch = async () => ({
    ok: true,
    status: 200,
    json: async () => ({ refresh_token: "refresh" }),
  });
  const signedIn = SvalCloudSignIn.signIn("dropbox");
  await waitForCondition(() => opened.length, "Dropbox's page");
  const state = new URL(opened[0].url).searchParams.get("state");

  const page = response(200);
  SvalCloudSignIn._examine(page);
  const elsewhere = response(302, "https://www.dropbox.com/home");
  SvalCloudSignIn._examine(elsewhere);
  Assert.equal(page.cancelled, null, "a page loads as it would");
  Assert.equal(elsewhere.cancelled, null, "and so does a redirect elsewhere");

  const back = response(
    302,
    `${REDIRECT}?${new URLSearchParams({ code: "c2", state })}`
  );
  SvalCloudSignIn._examine(back);
  Assert.equal(back.cancelled, Cr.NS_BINDING_ABORTED, "the redirect stops");
  Assert.equal(await within(signedIn, WAIT_MS, "the token"), "refresh");
  Assert.ok(opened[0].closed, "and the page closes");
});

add_task(function onedrives_page_asks_for_the_users_files() {
  const url = new URL(authorizeURL("onedrive", { challenge: "c", state: "s" }));
  Assert.equal(url.origin, "https://login.microsoftonline.com");
  Assert.deepEqual(Object.fromEntries(url.searchParams), {
    client_id: PROVIDERS.onedrive.clientId,
    response_type: "code",
    code_challenge: "c",
    code_challenge_method: "S256",
    redirect_uri: "http://localhost/sval/signed-in",
    state: "s",
    scope: "Files.ReadWrite offline_access",
  });
});

/**
 * Signs in to OneDrive from a page a local server gives, which sends itself
 * to the redirect as `answer` says, through real loads.
 *
 * @param {Function} answer Answers the page's request, given the redirect
 *   with its code.
 * @returns {Promise<object>} what the token request asked for.
 */
async function signInThroughAPage(answer) {
  const server = new HttpServer();
  let back = null;
  server.registerPathHandler("/page", (request, reply) => answer(reply, back));
  server.start(-1);
  registerCleanupFunction(() => new Promise(done => server.stop(done)));

  let asked = null;
  SvalCloudSignIn._watchPage = false;
  SvalCloudSignIn._fetch = async (url, init) => {
    asked = { url, body: new URLSearchParams(init.body) };
    return {
      ok: true,
      status: 200,
      json: async () => ({ refresh_token: "refresh" }),
    };
  };
  let page = null;
  SvalCloudSignIn._openPage = url => {
    const state = new URL(url).searchParams.get("state");
    const query = new URLSearchParams({ code: "c9", state });
    back = `${PROVIDERS.onedrive.redirect}?${query}`;
    const loading = XPCShellContentUtils.loadContentPage(
      `http://localhost:${server.identity.primaryPort}/page`
    ).then(
      loaded => (page = loaded),
      () => {}
    );
    registerCleanupFunction(() => loading);
    return { closed: false, close() {} };
  };
  const token = await within(
    SvalCloudSignIn.signIn("onedrive"),
    15_000,
    "the token"
  );
  Assert.equal(token, "refresh");
  await page?.close();
  return asked;
}

add_task(async function a_page_that_redirects_with_a_302_signs_in() {
  const asked = await signInThroughAPage((reply, back) => {
    reply.setStatusLine("1.1", 302, "Found");
    reply.setHeader("Location", back);
  });
  Assert.equal(asked.url, PROVIDERS.onedrive.token);
  Assert.equal(asked.body.get("code"), "c9");
  Assert.equal(asked.body.get("scope"), "Files.ReadWrite offline_access");
});

add_task(async function a_page_that_goes_there_by_script_signs_in() {
  const asked = await signInThroughAPage((reply, back) => {
    reply.setHeader("Content-Type", "text/html");
    reply.write(`<script>location = ${JSON.stringify(back)}</script>`);
  });
  Assert.equal(asked.body.get("code"), "c9");
});
