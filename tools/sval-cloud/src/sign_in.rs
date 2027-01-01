// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Signing in to a provider with OAuth 2 and PKCE, for the phone apps. The
//! desktop opens the page from the browser (`SvalCloudSignIn.sys.mjs`), and
//! trades Google's code here, where the secret that takes is.

use crate::google_drive::{self, Client};
use crate::http::{agent, encoded, read_json, status_error, str_of, transport_error, Trust};
use crate::{onedrive, RemoteError, Result};
use sha2::{Digest, Sha256};

/// Where a provider signs a user in, and what Sval asks it for.
#[derive(Clone, Copy)]
pub struct Provider {
    authorize: &'static str,
    token: &'static str,
    client_id: &'static str,
    client_secret: Option<&'static str>,
    scope: &'static str,
    /// What the page's address carries besides OAuth's own fields.
    asks: &'static [(&'static str, &'static str)],
}

/// Google, with the registration of the platform Sval runs on.
pub const fn google_drive(client: Client) -> Provider {
    Provider {
        authorize: "https://accounts.google.com/o/oauth2/v2/auth",
        token: google_drive::TOKEN_URL,
        client_id: client.id,
        client_secret: client.secret,
        scope: google_drive::SCOPE,
        // Google gives a refresh token only to an app that asks for offline
        // access, and again only when the user is asked again.
        asks: &[("access_type", "offline"), ("prompt", "consent")],
    }
}

pub const ONEDRIVE: Provider = Provider {
    authorize: "https://login.microsoftonline.com/common/oauth2/v2.0/authorize",
    token: onedrive::TOKEN_URL,
    client_id: onedrive::CLIENT_ID,
    client_secret: None,
    scope: onedrive::SCOPE,
    asks: &[],
};

/// A sign-in begun: the page to open, the state its redirect must carry, and
/// the verifier [`finish`] takes.
pub struct Begun {
    pub url: String,
    pub state: String,
    pub verifier: String,
}

fn base64url(bytes: &[u8]) -> String {
    const LETTERS: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    let mut out = String::new();
    for chunk in bytes.chunks(3) {
        let word = chunk.iter().fold(0u32, |word, &b| word << 8 | u32::from(b));
        let word = word << (8 * (3 - chunk.len()));
        for i in 0..=chunk.len() {
            out.push(LETTERS[(word >> (18 - 6 * i) & 63) as usize] as char);
        }
    }
    out
}

fn random<const N: usize>() -> Result<String> {
    let mut bytes = [0u8; N];
    getrandom::fill(&mut bytes).map_err(|_| RemoteError::Other)?;
    Ok(base64url(&bytes))
}

/// The PKCE challenge for `verifier` (RFC 7636 §4.2).
fn challenge_for(verifier: &str) -> String {
    base64url(&Sha256::digest(verifier.as_bytes()))
}

/// Begins a sign-in that sends the user back to `redirect`.
pub fn begin(provider: &Provider, redirect: &str) -> Result<Begun> {
    let verifier = random::<48>()?;
    let state = random::<16>()?;
    let query = [
        ("client_id", provider.client_id),
        ("response_type", "code"),
        ("code_challenge", &challenge_for(&verifier)),
        ("code_challenge_method", "S256"),
        ("redirect_uri", redirect),
        ("state", &state),
        ("scope", provider.scope),
    ]
    .iter()
    .chain(provider.asks)
    .map(|(name, value)| format!("{name}={}", encoded(value).replace('/', "%2F")))
    .collect::<Vec<_>>()
    .join("&");
    Ok(Begun {
        url: format!("{}?{query}", provider.authorize),
        state,
        verifier,
    })
}

/// Trades the code the provider sent back for a refresh token.
pub fn finish(provider: &Provider, verifier: &str, code: &str, redirect: &str) -> Result<String> {
    finish_at(provider.token, provider, verifier, code, redirect)
}

fn finish_at(
    url: &str,
    provider: &Provider,
    verifier: &str,
    code: &str,
    redirect: &str,
) -> Result<String> {
    let mut form = vec![
        ("grant_type", "authorization_code"),
        ("code", code),
        ("client_id", provider.client_id),
        ("code_verifier", verifier),
        ("redirect_uri", redirect),
        ("scope", provider.scope),
    ];
    form.extend(
        provider
            .client_secret
            .map(|secret| ("client_secret", secret)),
    );
    let mut response = agent(Trust::Public)
        .post(url)
        .send_form(form)
        .map_err(transport_error)?;
    match response.status().as_u16() {
        200 => {}
        400 => return Err(RemoteError::SignIn),
        status => return Err(status_error(status)),
    }
    let body = read_json(&mut response)?;
    match str_of(&body, "refresh_token") {
        "" => Err(RemoteError::Other),
        token => Ok(token.to_owned()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::test_server::{ok, status, Server};
    use serde_json::json;

    #[test]
    fn the_challenge_is_rfc_7636s() {
        // RFC 7636 appendix B's example.
        assert_eq!(
            challenge_for("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"),
            "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"
        );
    }

    #[test]
    fn the_page_asks_for_a_lasting_sign_in_without_a_secret() {
        let begun = begin(&ONEDRIVE, "msauth.app.sval.ios://auth").unwrap();
        assert!(begun
            .url
            .starts_with("https://login.microsoftonline.com/common/oauth2/v2.0/authorize?"));
        for part in [
            "&redirect_uri=msauth.app.sval.ios%3A%2F%2Fauth&",
            "&code_challenge_method=S256&",
            "&scope=Files.ReadWrite%20offline_access",
            &format!("&state={}&", begun.state),
        ] {
            assert!(begun.url.contains(part), "{part}");
        }
        assert!(!begun.url.contains("client_secret"));
        assert!(begun.verifier.len() >= 43);
        assert_ne!(begin(&ONEDRIVE, "x").unwrap().state, begun.state);
    }

    #[test]
    fn google_is_asked_for_a_lasting_sign_in_and_sent_the_desktops_secret() {
        let google = google_drive(google_drive::desktop(Some("s")));
        let begun = begin(&google, "http://127.0.0.1/sval").unwrap();
        for part in [
            "&access_type=offline",
            "&prompt=consent",
            "%2Fauth%2Fdrive.file&",
        ] {
            assert!(begun.url.contains(part), "{part}");
        }
        assert!(!begun.url.contains("client_secret"));
        let server = Server::start(|_| Some(ok(json!({ "refresh_token": "r" }))));
        finish_at(&server.base, &google, "v", "code", "x").unwrap();
        finish_at(
            &server.base,
            &google_drive(google_drive::IOS),
            "v",
            "code",
            "x",
        )
        .unwrap();
        let sent = server.seen();
        assert_eq!(sent[0].form()["client_secret"], "s");
        assert!(!sent[1].form().contains_key("client_secret"));
    }

    #[test]
    fn a_code_is_traded_for_a_refresh_token() {
        let server = Server::start(|request| {
            Some(match request.form()["code"].as_str() {
                "good" => ok(json!({ "access_token": "a", "refresh_token": "r" })),
                "brief" => ok(json!({ "access_token": "a" })),
                _ => status(400),
            })
        });
        let trade = |code| finish_at(&server.base, &ONEDRIVE, "v", code, "x://y");
        assert_eq!(trade("good"), Ok("r".into()));
        assert_eq!(trade("brief"), Err(RemoteError::Other), "one that lasts");
        assert_eq!(trade("bad"), Err(RemoteError::SignIn));
        assert_eq!(server.seen()[0].form()["code_verifier"], "v");
    }
}
