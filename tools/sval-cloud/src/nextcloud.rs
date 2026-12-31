// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Signing in to a Nextcloud with its Login Flow v2, for the phone apps. The
//! desktop signs in from the browser (`SvalCloudSignIn.sys.mjs`). The
//! server's own page asks the user, and gives Sval a password of its own,
//! which the user can revoke on the server.

use crate::http::{encoded, read_json, str_of, Contact, Response, Trust};
use crate::webdav::{basic, decoded_path};
use crate::{RemoteError, Result};
use serde_json::Value;

/// Where a server the user typed is: its host, with `:port` if any, and the
/// decoded path after it, without a `/` at either end.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Address {
    pub host: String,
    pub path: String,
}

/// Reads an address as the user typed it, with or without `https://`. None
/// when it can't be one.
pub fn address(typed: &str) -> Option<Address> {
    let typed = typed.trim();
    let rest = match typed.split_once("://") {
        Some((scheme, rest)) => {
            let known = ["https", "http", "webdav", "webdavs", "dav", "davs"];
            let scheme = scheme.to_ascii_lowercase();
            known.contains(&scheme.as_str()).then_some(rest)?
        }
        None => typed,
    };
    let rest = rest.split(['?', '#']).next().unwrap_or("");
    let (host, path) = rest.split_once('/').unwrap_or((rest, ""));
    let named = |b: u8| b.is_ascii_alphanumeric() || b"-._:[]".contains(&b);
    if host.is_empty() || !host.bytes().all(named) {
        return None;
    }
    let path = decoded_path(path)?;
    let segments: Vec<&str> = path.split('/').filter(|part| !part.is_empty()).collect();
    if segments.iter().any(|part| matches!(*part, "." | "..")) {
        return None;
    }
    Some(Address {
        host: host.to_ascii_lowercase(),
        path: segments.join("/"),
    })
}

/// A sign-in under way: the page to open, and what asks whether it is done.
pub struct SignIn {
    /// The server's page, where the user allows Sval.
    pub page: String,
    contact: Contact,
    scheme: &'static str,
    host: String,
    /// The server's own path, below which everything it serves is.
    path: String,
    endpoint: String,
    token: String,
}

/// What a finished sign-in gives.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Account {
    pub username: String,
    pub password: String,
    /// Where the server keeps the user's files.
    pub files: String,
}

/// Begins a sign-in to the Nextcloud at `at`. `NotFound` when the server
/// offers none.
pub fn begin(at: &Address) -> Result<SignIn> {
    begin_over("https", at)
}

fn begin_over(scheme: &'static str, at: &Address) -> Result<SignIn> {
    let contact = Contact::new(Trust::Device);
    let path = server_path(&at.path);
    let url = below(scheme, &at.host, &path, "index.php/login/v2");
    let mut response = send(&contact, &url, &[])?;
    match response.status().as_u16() {
        200 => {}
        429 | 500..=599 => return Err(contact.refused(&mut response)),
        _ => return Err(RemoteError::NotFound),
    }
    let answer = read_json(&mut response).map_err(|_| RemoteError::NotFound)?;
    let poll = answer.get("poll").unwrap_or(&Value::Null);
    let page = secured(scheme, str_of(&answer, "login")).ok_or(RemoteError::NotFound)?;
    let endpoint = secured(scheme, str_of(poll, "endpoint")).ok_or(RemoteError::NotFound)?;
    Ok(SignIn {
        page,
        contact,
        scheme,
        host: at.host.clone(),
        path,
        endpoint,
        token: str_of(poll, "token").to_owned(),
    })
}

impl SignIn {
    /// The account, once the user has allowed Sval, or None until then. The
    /// server gives it once.
    pub fn finished(&self) -> Result<Option<Account>> {
        let mut response = send(&self.contact, &self.endpoint, &[("token", &self.token)])?;
        match response.status().as_u16() {
            200 => {}
            404 => return Ok(None),
            _ => return Err(self.contact.refused(&mut response)),
        }
        let answer = read_json(&mut response)?;
        let username = str_of(&answer, "loginName").to_owned();
        let password = str_of(&answer, "appPassword").to_owned();
        if username.is_empty() || password.is_empty() {
            return Err(RemoteError::Other);
        }
        // The files are kept by the user's id, which the name they sign in
        // with, such as an email address, need not be.
        let who = "ocs/v2.php/cloud/user?format=json";
        let mut response = self
            .contact
            .agent
            .get(below(self.scheme, &self.host, &self.path, who))
            .config()
            .max_redirects(0)
            .max_redirects_will_error(false)
            .build()
            .header("OCS-APIRequest", "true")
            .header("Authorization", basic(&username, &password))
            .call()
            .map_err(|err| self.contact.unanswered(err))?;
        if response.status().as_u16() != 200 {
            return Err(self.contact.refused(&mut response));
        }
        let answer = read_json(&mut response)?;
        let id = answer.pointer("/ocs/data/id").and_then(Value::as_str);
        let id = id.filter(|id| !id.is_empty()).ok_or(RemoteError::Other)?;
        Ok(Some(Account {
            username,
            password,
            files: crate::join(&self.path, &format!("remote.php/dav/files/{id}")),
        }))
    }
}

/// The path of the server itself in an address that may go on past it, as
/// one copied from a browser or from Nextcloud's settings does.
fn server_path(path: &str) -> String {
    let own = |part: &&str| !["index.php", "remote.php", "apps", "login"].contains(part);
    let parts: Vec<&str> = path.split('/').take_while(own).collect();
    parts.join("/")
}

fn below(scheme: &str, host: &str, path: &str, rest: &str) -> String {
    let path = encoded(path);
    let gap = if path.is_empty() { "" } else { "/" };
    format!("{scheme}://{host}/{path}{gap}{rest}")
}

/// `url` over `scheme`, or None when it is not a web address. A Nextcloud
/// behind a proxy may think it is on plain HTTP and name its pages so.
fn secured(scheme: &str, url: &str) -> Option<String> {
    let rest = url
        .strip_prefix("https://")
        .or_else(|| url.strip_prefix("http://"))?;
    (!rest.is_empty()).then(|| format!("{scheme}://{rest}"))
}

fn send(contact: &Contact, url: &str, form: &[(&str, &str)]) -> Result<Response> {
    contact
        .agent
        .post(url)
        .config()
        .max_redirects(0)
        .max_redirects_will_error(false)
        .build()
        // The server names the password it makes after this.
        .header("User-Agent", "Sval")
        .header("OCS-APIRequest", "true")
        .send_form(form.iter().copied())
        .map_err(|err| contact.unanswered(err))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::test_server::{ok, status, Server};
    use serde_json::json;
    use std::sync::atomic::{AtomicUsize, Ordering};

    #[test]
    fn reads_an_address_however_it_is_typed() {
        let at = |host: &str, path: &str| {
            Some(Address {
                host: host.into(),
                path: path.into(),
            })
        };
        for typed in [
            "nas.example.com:5006/dav/My files",
            " https://nas.example.com:5006/dav/My%20files/ ",
            "HTTPS://NAS.example.com:5006//dav/My%20files?x=1",
        ] {
            assert_eq!(address(typed), at("nas.example.com:5006", "dav/My files"));
        }
        assert_eq!(address("nas"), at("nas", ""));
        for typed in [
            "",
            "https://",
            "a b/c",
            "nas/%zz",
            "ftp://nas",
            "me@nas",
            "nas/../x",
        ] {
            assert_eq!(address(typed), None, "{typed:?}");
        }
    }

    #[test]
    fn a_sign_in_gives_a_password_once_the_user_allows_it() {
        let polls = AtomicUsize::new(0);
        let server = Server::start(move |request| {
            Some(match request.path.as_str() {
                "/cloud/index.php/login/v2" => ok(json!({
                    "poll": { "token": "t 1", "endpoint": format!("http://{}/cloud/poll", request.headers["host"]) },
                    "login": "http://public.example/cloud/flow",
                })),
                "/cloud/poll" if polls.fetch_add(1, Ordering::SeqCst) == 0 => status(404),
                "/cloud/poll" => ok(json!({ "loginName": "me@x", "appPassword": "pw" })),
                "/cloud/ocs/v2.php/cloud/user?format=json" => {
                    ok(json!({ "ocs": { "data": { "id": "me 1" } } }))
                }
                _ => status(404),
            })
        });
        let host = server.base.strip_prefix("http://").unwrap().to_owned();
        let at = Address {
            host: host.clone(),
            path: "cloud/apps/files".into(),
        };
        let begun = begin_over("http", &at).unwrap();
        assert_eq!(begun.page, "http://public.example/cloud/flow");
        assert_eq!(begun.finished(), Ok(None));
        let account = Account {
            username: "me@x".into(),
            password: "pw".into(),
            files: "cloud/remote.php/dav/files/me 1".into(),
        };
        assert_eq!(begun.finished(), Ok(Some(account)));
        let seen = server.seen();
        assert_eq!(seen[0].headers["user-agent"], "Sval");
        assert_eq!(seen[1].form()["token"], "t+1");
        assert_eq!(seen[3].headers["authorization"], basic("me@x", "pw"));

        let elsewhere = Address {
            host,
            path: "other".into(),
        };
        assert_eq!(
            begin_over("http", &elsewhere).err(),
            Some(RemoteError::NotFound)
        );
    }

    #[test]
    fn only_a_web_page_is_opened() {
        assert_eq!(
            secured("https", "http://a/b").as_deref(),
            Some("https://a/b")
        );
        for refused in ["file:///etc", "javascript:x", "tel:1", "/b", "", "https://"] {
            assert_eq!(secured("https", refused), None, "{refused:?}");
        }
    }
}
