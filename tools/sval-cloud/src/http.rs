// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! What every provider's connector does over HTTP: the client and its TLS,
//! reading an answer, turning a refresh token into access tokens, and
//! waiting as long as a busy provider asks.

use crate::{RemoteError, Result};
use serde_json::Value;
use std::io::Read;
use std::sync::Mutex;
use std::time::{Duration, Instant};

pub type Response = ureq::http::Response<ureq::Body>;

/// How long one call may take. Under the 20 s deadline of a request to the
/// desktop's helper, so a provider that has stopped answering fails the
/// request with an answer.
const TIMEOUT: Duration = Duration::from_secs(15);

/// How many calls run at once where a provider has none that does several
/// things: a step's first read of a folder downloads every document in it,
/// which one at a time could run past the request's deadline.
const PARALLEL: usize = 8;

/// An access token is renewed this long before the provider says it expires.
const TOKEN_MARGIN: Duration = Duration::from_secs(60);

/// The largest JSON answer read, a listing page included.
const MAX_JSON_BYTES: u64 = 16 * 1024 * 1024;

/// The most failures kept for the log.
const MAX_FAILURES: usize = 8;

/// The longest wait a provider's `Retry-After` is held to.
const MAX_WAIT: Duration = Duration::from_secs(60 * 60);

/// The certificates a connector trusts.
#[derive(Clone, Copy, PartialEq)]
pub enum Trust {
    /// The public authorities, for a provider's own servers.
    Public,
    /// What the device trusts, for a server of the user's own, whose
    /// authority may be one they installed.
    Device,
}

pub fn agent(trust: Trust) -> ureq::Agent {
    let tls = ureq::tls::TlsConfig::builder();
    // Android's verifier has to be handed the app's JVM first, which the
    // app doesn't do, so there every server is held to the public ones.
    #[cfg(not(any(windows, target_os = "android")))]
    let tls = match trust {
        Trust::Public => tls,
        Trust::Device => tls.root_certs(ureq::tls::RootCerts::PlatformVerifier),
    };
    #[cfg(any(windows, target_os = "android"))]
    let _ = trust;
    // SChannel with the roots Windows trusts; elsewhere rustls with
    // Mozilla's, ureq's defaults.
    #[cfg(windows)]
    let tls = tls
        .provider(ureq::tls::TlsProvider::NativeTls)
        .root_certs(ureq::tls::RootCerts::PlatformVerifier);
    ureq::Agent::config_builder()
        .timeout_global(Some(TIMEOUT))
        .http_status_as_error(false)
        .allow_non_standard_methods(true)
        .tls_config(tls.build())
        .build()
        .new_agent()
}

/// The failure a status that is not a success, nor one the call explains
/// itself, means.
pub fn status_error(status: u16) -> RemoteError {
    match status {
        401 => RemoteError::SignIn,
        403 => RemoteError::Denied,
        404 => RemoteError::NotFound,
        429 | 500..=599 => RemoteError::Unreachable,
        _ => RemoteError::Other,
    }
}

/// The status a provider refused a call with and the error code it gave,
/// such as `404 itemNotFound`, for the log. The code is a word from the
/// provider's documentation. Its message can name the user's files, so it is
/// left out.
fn refusal(response: &mut Response) -> String {
    let mut said = response.status().as_u16().to_string();
    let Ok(body) = read_json(response) else {
        return said;
    };
    let error = body.get("error").unwrap_or(&Value::Null);
    let inner = error.get("innerError").and_then(|inner| inner.get("code"));
    // Google's code is the status again, and its word is the reason.
    let reason = error.pointer("/errors/0/reason");
    for code in [Some(error), error.get("code"), inner, reason] {
        let code = code.and_then(Value::as_str).unwrap_or("");
        let is_word = |c: char| c.is_ascii_alphanumeric() || c == '_';
        if !code.is_empty() && code.len() <= 60 && code.chars().all(is_word) {
            said.push(' ');
            said.push_str(code);
        }
    }
    said
}

/// Why a call got no answer, for the log.
fn unanswered(err: &ureq::Error) -> &'static str {
    match err {
        ureq::Error::Timeout(_) => "timeout",
        ureq::Error::HostNotFound => "host_not_found",
        ureq::Error::ConnectionFailed => "connection_failed",
        // What rustls makes of a certificate it refuses, on its way through
        // the stream.
        ureq::Error::Io(err) if err.kind() == std::io::ErrorKind::InvalidData => "tls",
        ureq::Error::Io(_) => "connection_lost",
        ureq::Error::TooManyRedirects | ureq::Error::RedirectFailed => "bad_redirect",
        ureq::Error::Tls(_) => "tls",
        ureq::Error::Protocol(_) | ureq::Error::Http(_) => "bad_http",
        _ => "no_answer",
    }
}

pub fn transport_error(_: ureq::Error) -> RemoteError {
    RemoteError::Unreachable
}

/// At most `limit` bytes of an answer's body.
pub fn read_bytes(response: &mut Response, limit: u64) -> Result<Vec<u8>> {
    let mut bytes = Vec::new();
    response
        .body_mut()
        .with_config()
        .limit(u64::MAX)
        .reader()
        .take(limit)
        .read_to_end(&mut bytes)
        .map_err(|_| RemoteError::Unreachable)?;
    Ok(bytes)
}

pub fn read_json(response: &mut Response) -> Result<Value> {
    serde_json::from_slice(&read_bytes(response, MAX_JSON_BYTES)?).map_err(|_| RemoteError::Other)
}

pub fn str_of<'a>(entry: &'a Value, key: &str) -> &'a str {
    entry.get(key).and_then(Value::as_str).unwrap_or("")
}

/// `path` with each segment percent-encoded (RFC 3986's unreserved
/// characters are left as they are).
pub fn encoded(path: &str) -> String {
    let mut out = String::with_capacity(path.len());
    for byte in path.bytes() {
        match byte {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'.' | b'_' | b'~' | b'/' => {
                out.push(byte as char)
            }
            _ => out.push_str(&format!("%{byte:02X}")),
        }
    }
    out
}

/// `each` of `items`, in order, several at a time.
pub fn in_parallel<T: Sync, R: Send>(
    items: &[T],
    each: impl Fn(&T) -> Result<R> + Sync,
) -> Vec<Result<R>> {
    let each = &each;
    let mut out = Vec::with_capacity(items.len());
    for chunk in items.chunks(PARALLEL) {
        std::thread::scope(|scope| {
            let running: Vec<_> = chunk
                .iter()
                .map(|item| scope.spawn(move || each(item)))
                .collect();
            for thread in running {
                out.push(thread.join().unwrap_or(Err(RemoteError::Other)));
            }
        });
    }
    out
}

/// The calls made to one provider or server: the client, how long it asked
/// Sval to wait, and what failed.
pub struct Contact {
    pub agent: ureq::Agent,
    /// When the provider next takes a call, after it asked Sval to wait.
    paused_until: Mutex<Option<Instant>>,
    /// What each call that failed since the last [`Contact::take_failures`]
    /// came to: [`refusal`], or [`unanswered`].
    failures: Mutex<Vec<String>>,
}

/// A signed-in account: its refresh token, and the access tokens got with
/// it.
pub struct Account {
    contact: Contact,
    token_url: String,
    /// What the token request sends besides the grant and the refresh token.
    fields: Vec<(&'static str, &'static str)>,
    refresh_token: String,
    /// The access token and when to renew it, once one is had.
    access: Option<(String, Instant)>,
    renewed: Option<String>,
}

impl std::ops::Deref for Account {
    type Target = Contact;
    fn deref(&self) -> &Contact {
        &self.contact
    }
}

impl Account {
    pub fn new(
        token_url: String,
        fields: Vec<(&'static str, &'static str)>,
        refresh_token: &str,
    ) -> Self {
        Account {
            contact: Contact::new(Trust::Public),
            token_url,
            fields,
            refresh_token: refresh_token.to_owned(),
            access: None,
            renewed: None,
        }
    }

    /// An access token, renewed when it is about to lapse or `stale` says
    /// the provider refused it.
    pub fn token(&mut self, stale: bool) -> Result<String> {
        self.may_call()?;
        match &self.access {
            Some((token, until)) if !stale && Instant::now() < *until => Ok(token.clone()),
            _ => self.refresh(),
        }
    }

    fn refresh(&mut self) -> Result<String> {
        let mut form = vec![
            ("grant_type", "refresh_token"),
            ("refresh_token", self.refresh_token.as_str()),
        ];
        form.extend(self.fields.iter().copied());
        let mut response = self
            .agent
            .post(&self.token_url)
            .send_form(form)
            .map_err(|err| self.unanswered(err))?;
        match response.status().as_u16() {
            200 => {}
            // `invalid_grant`: the refresh token has expired, or the user
            // took Sval's access away.
            400 => {
                self.refused(&mut response);
                return Err(RemoteError::SignIn);
            }
            _ => return Err(self.refused(&mut response)),
        }
        let body = self.json(&mut response)?;
        let token = body
            .get("access_token")
            .and_then(Value::as_str)
            .ok_or_else(|| self.unexpected("no_access_token"))?
            .to_owned();
        let lasts = body.get("expires_in").and_then(Value::as_u64).unwrap_or(0);
        let until = Instant::now() + Duration::from_secs(lasts).saturating_sub(TOKEN_MARGIN);
        self.access = Some((token.clone(), until));
        let next = str_of(&body, "refresh_token");
        if !next.is_empty() && next != self.refresh_token {
            self.refresh_token = next.to_owned();
            self.renewed = Some(next.to_owned());
        }
        Ok(token)
    }

    /// The refresh token the provider gave in place of the last, once.
    pub fn take_renewed(&mut self) -> Option<String> {
        self.renewed.take()
    }

    /// Makes `call` with an access token, and once more with a fresh one if
    /// the provider says the first has lapsed.
    pub fn call(
        &mut self,
        call: impl Fn(&ureq::Agent, &str) -> std::result::Result<Response, ureq::Error>,
    ) -> Result<Response> {
        let token = self.token(false)?;
        let response = call(&self.agent, &token).map_err(|err| self.unanswered(err))?;
        if response.status().as_u16() != 401 {
            return Ok(response);
        }
        let token = self.token(true)?;
        call(&self.agent, &token).map_err(|err| self.unanswered(err))
    }
}

impl Contact {
    pub fn new(trust: Trust) -> Self {
        Contact {
            agent: agent(trust),
            paused_until: Mutex::new(None),
            failures: Mutex::new(Vec::new()),
        }
    }

    /// The failure `response` means. One that asks Sval to wait holds every
    /// later call back until then.
    pub fn refused(&self, response: &mut Response) -> RemoteError {
        let status = response.status().as_u16();
        let said = refusal(response);
        // Google answers 403, its status for a refused access, for these too
        // ("Resolve errors").
        let google = match said.split_once(' ') {
            Some(("403", "rateLimitExceeded" | "userRateLimitExceeded")) => {
                Some(RemoteError::Unreachable)
            }
            Some(("403", "storageQuotaExceeded")) => Some(RemoteError::Other),
            _ => None,
        };
        self.note(said);
        if let Some(err) = google {
            return err;
        }
        if matches!(status, 429 | 503) {
            let wait = response
                .headers()
                .get("retry-after")
                .and_then(|value| value.to_str().ok())
                .and_then(|value| value.trim().parse().ok())
                .map(Duration::from_secs);
            if let Some(wait) = wait {
                *self.paused_until.lock().unwrap_or_else(|e| e.into_inner()) =
                    Some(Instant::now() + wait.min(MAX_WAIT));
            }
        }
        status_error(status)
    }

    fn note(&self, failure: String) {
        let mut failures = self.failures.lock().unwrap_or_else(|e| e.into_inner());
        if failures.len() == MAX_FAILURES {
            failures.remove(0);
        }
        failures.push(failure);
    }

    /// The failure of a call that got no answer.
    pub fn unanswered(&self, err: ureq::Error) -> RemoteError {
        self.note(unanswered(&err).to_owned());
        transport_error(err)
    }

    /// The JSON in `response`, an answer the provider gave to a call that
    /// succeeded.
    pub fn json(&self, response: &mut Response) -> Result<Value> {
        read_json(response).inspect_err(|err| {
            self.note(match err {
                RemoteError::Unreachable => "answer_cut_short".into(),
                _ => "answer_not_json".into(),
            })
        })
    }

    /// The failure of an answer that is not one the provider documents.
    pub fn unexpected(&self, what: &str) -> RemoteError {
        self.note(what.to_owned());
        RemoteError::Other
    }

    /// What each call that failed since this was last asked came to, oldest
    /// first and separated by commas, for the log.
    pub fn take_failures(&self) -> Option<String> {
        let failures =
            std::mem::take(&mut *self.failures.lock().unwrap_or_else(|e| e.into_inner()));
        (!failures.is_empty()).then(|| failures.join(", "))
    }

    /// Refuses while the provider's `Retry-After` still runs.
    pub fn may_call(&self) -> Result<()> {
        match *self.paused_until.lock().unwrap_or_else(|e| e.into_inner()) {
            Some(until) if Instant::now() < until => Err(RemoteError::Unreachable),
            _ => Ok(()),
        }
    }
}
