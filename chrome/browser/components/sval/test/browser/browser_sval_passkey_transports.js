/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * A site asking for passkeys Sval can't reach is refused at once, so it can
 * offer its other ways to sign in, while a passkey on a reachable transport
 * still signs in. CI has no security key, so a virtual authenticator on USB
 * stands in for one: the soft token prefs swap the virtual authenticators in
 * for the USB token manager, and the bridge reaches their transports in its
 * place.
 */

const PASSKEY_SITE = "https://example.com/";

add_setup(async function () {
  await SpecialPowers.pushPrefEnv({
    set: [
      ["security.webauth.webauthn_enable_softtoken", true],
      ["security.webauth.webauthn_enable_usbtoken", false],
    ],
  });
  const service = Cc["@mozilla.org/webauthn/service;1"].getService(
    Ci.nsIWebAuthnService
  );
  const id = service.addVirtualAuthenticator(
    "ctap2_1",
    "usb",
    true,
    true,
    true,
    true
  );
  registerCleanupFunction(() => service.removeVirtualAuthenticator(id));
});

/**
 * Creates a passkey for the page's site and returns its id.
 *
 * @param {Element} browser
 * @returns {Promise<number[]>}
 */
function createPasskey(browser) {
  return SpecialPowers.spawn(browser, [], async () => {
    const credential = await content.navigator.credentials.create({
      publicKey: {
        rp: { id: content.document.domain, name: "Example" },
        user: {
          id: content.crypto.getRandomValues(new Uint8Array(16)),
          name: "user",
          displayName: "User",
        },
        challenge: content.crypto.getRandomValues(new Uint8Array(16)),
        pubKeyCredParams: [{ type: "public-key", alg: -7 }],
      },
    });
    return Array.from(new Uint8Array(credential.rawId));
  });
}

/**
 * Asks the page's site for a passkey and returns what the page got:
 * "signed in" or the error's name.
 *
 * @param {Element} browser
 * @param {number[]} passkeyId
 * @param {string[]} transports where the site lists the passkey.
 * @returns {Promise<string>}
 */
function signIn(browser, passkeyId, transports) {
  return SpecialPowers.spawn(
    browser,
    [passkeyId, transports],
    async (id, listed) => {
      try {
        await content.navigator.credentials.get({
          publicKey: {
            challenge: content.crypto.getRandomValues(new Uint8Array(16)),
            rpId: content.document.domain,
            allowCredentials: [
              {
                type: "public-key",
                id: new Uint8Array(id),
                transports: listed,
              },
            ],
          },
        });
        return "signed in";
      } catch (e) {
        return e.name;
      }
    }
  );
}

add_task(async function test_unreachable_passkey_is_refused() {
  const tab = await openPage(PASSKEY_SITE);
  const id = await within(
    createPasskey(tab.linkedBrowser),
    10_000,
    "a passkey on the virtual security key"
  );

  is(
    await within(
      signIn(tab.linkedBrowser, id, ["internal", "hybrid"]),
      10_000,
      "a request for a passkey on a computer or phone"
    ),
    "NotAllowedError",
    "a passkey listed only on a computer or a phone is refused"
  );
  is(
    await within(
      signIn(tab.linkedBrowser, id, ["internal", "usb"]),
      10_000,
      "a request for a passkey that may be on a security key"
    ),
    "signed in",
    "a passkey listed on a security key among others signs in"
  );
  is(
    await within(
      signIn(tab.linkedBrowser, id, []),
      10_000,
      "a request for a passkey listed with no transports"
    ),
    "signed in",
    "a passkey listed with no transports signs in"
  );

  BrowserTestUtils.removeTab(tab);
});

// Windows' own WebAuthn dialog answers there, and Sval's prompt never shows.
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function test_prompt_for_any_passkey() {
    await SpecialPowers.pushPrefEnv({
      set: [
        ["security.webauth.webauthn_enable_softtoken", false],
        ["security.webauth.webauthn_enable_usbtoken", true],
        ["security.webauthn.enable_macos_passkeys", false],
      ],
    });
    const tab = await openPage(PASSKEY_SITE);
    const shown = BrowserTestUtils.waitForEvent(
      PopupNotifications.panel,
      "popupshown"
    );
    const request = SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
      await content.navigator.credentials.get({
        publicKey: {
          challenge: content.crypto.getRandomValues(new Uint8Array(16)),
          rpId: content.document.domain,
          allowCredentials: [],
        },
      });
    });
    await within(shown, 10_000, "the security key prompt");

    ok(
      PopupNotifications.getNotification(
        "webauthn-prompt-presence",
        tab.linkedBrowser
      ),
      "a request for any passkey asks for a security key"
    );
    is(
      PopupNotifications.panel.anchorNode?.id,
      "webauthn-notification-icon",
      "the prompt opens from the passkey icon"
    );
    await within(
      TestUtils.waitForCondition(
        () => PopupNotifications.panel.getAttribute("sval-stem") === "placed"
      ),
      5_000,
      "the prompt's stem joining the passkey icon"
    );
    const name = PopupNotifications.panel.querySelector(
      ".popup-notification-description-name"
    );
    is(
      getComputedStyle(name).wordBreak,
      "normal",
      "the site's name moves to the next line whole"
    );

    // Closing the tab ends the request with its page.
    request.catch(() => {});
    BrowserTestUtils.removeTab(tab);
    await SpecialPowers.popPrefEnv();
  }
);

// Windows' own service offers its passkeys. A test build has no entitlement
// for macOS's, and Linux has none to offer.
add_task(
  { skip_if: () => AppConstants.platform == "win" },
  async function test_sites_learn_only_security_keys_work() {
    await SpecialPowers.pushPrefEnv({
      set: [
        ["security.webauth.webauthn_enable_softtoken", false],
        ["security.webauth.webauthn_enable_usbtoken", true],
      ],
    });
    const tab = await openPage(PASSKEY_SITE);
    const told = await within(
      SpecialPowers.spawn(tab.linkedBrowser, [], async () => {
        const capabilities =
          await content.PublicKeyCredential.getClientCapabilities();
        return [
          capabilities.hybridTransport,
          capabilities.passkeyPlatformAuthenticator,
          capabilities.userVerifyingPlatformAuthenticator,
        ];
      }),
      10_000,
      "the page's question about passkeys"
    );
    Assert.deepEqual(
      told,
      [false, false, false],
      "a site learns Sval can't use passkeys on this device or a phone"
    );
    BrowserTestUtils.removeTab(tab);
    await SpecialPowers.popPrefEnv();
  }
);
