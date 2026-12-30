// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! Link Docking's rules (link routing spec §6), read as the desktop's
//! `SvalLinkRules` reads them. The rules are one synced setting,
//! `browser.sval.links.rules`: a JSON list, in the order the rules are tried.

use serde_json::Value;
use url::Url;

/// The shortest text an "address contains" rule may hold, in UTF-16 units,
/// as JavaScript counts a string.
const CONTAINS_MIN: usize = 3;

struct Rule {
    kind: Kind,
    workspace: String,
}

enum Kind {
    /// A site and its subdomains.
    Site(String),
    /// Text anywhere in the address, in lower case.
    Contains(String),
}

/// The Workspaces the rules in `rules_json` send `url`'s links to, by the
/// tree's ids, first match first. A Workspace may be gone from the tree, so
/// the caller takes the first a link may open in. Empty for an address that
/// is no web page, and for a list with a rule this build can't read, which
/// the desktop leaves unread whole.
#[uniffi::export]
pub fn link_docking_workspaces(rules_json: String, url: String) -> Vec<String> {
    let Ok(url) = Url::parse(&url) else {
        return Vec::new();
    };
    if !matches!(url.scheme(), "http" | "https") {
        return Vec::new();
    }
    let forms = address_forms(&url);
    let host = url.host_str().unwrap_or_default();
    let host = host.trim_start_matches('[').trim_end_matches(']');
    let host = host.strip_suffix('.').unwrap_or(host);
    parse(&rules_json)
        .unwrap_or_default()
        .into_iter()
        .filter(|rule| match &rule.kind {
            Kind::Site(site) => host
                .strip_suffix(site.as_str())
                .is_some_and(|before| before.is_empty() || before.ends_with('.')),
            Kind::Contains(text) => forms.iter().any(|form| form.contains(text.as_str())),
        })
        .map(|rule| rule.workspace)
        .collect()
}

/// The list's rules, or none when it is no list of rules (`parse`).
fn parse(json: &str) -> Option<Vec<Rule>> {
    let list: Value = serde_json::from_str(json).ok()?;
    list.as_array()?.iter().map(rule).collect()
}

/// One rule as it is saved, or none for one this build can't apply
/// (`isRule`).
fn rule(saved: &Value) -> Option<Rule> {
    let value = saved.get("value")?.as_str()?;
    let kind = match saved.get("kind")?.as_str()? {
        "site" => {
            let host = |c: char| {
                c.is_ascii_lowercase() || c.is_ascii_digit() || matches!(c, '.' | '_' | ':' | '-')
            };
            (!value.is_empty() && value.chars().all(host)).then(|| Kind::Site(value.into()))?
        }
        "contains" => {
            let whole = value.encode_utf16().count() >= CONTAINS_MIN
                && !value.contains(char::is_whitespace)
                && value.to_lowercase() == value;
            whole.then(|| Kind::Contains(value.into()))?
        }
        _ => return None,
    };
    let workspace = saved
        .get("workspace")?
        .as_str()
        .filter(|id| !id.is_empty())?;
    // Skip the Peek, which says nothing to a phone: it has no Peek.
    if saved
        .get("tab")
        .is_some_and(|tab| tab != &Value::Bool(true))
    {
        return None;
    }
    Some(Rule {
        kind,
        workspace: workspace.into(),
    })
}

/// An address as it is sent, and as a person reads it: the host in Unicode
/// and the path decoded, so text typed with accents matches too
/// (`addressForms`). In lower case.
fn address_forms(url: &Url) -> Vec<String> {
    let sent = url.as_str().to_owned();
    let mut forms = vec![sent.to_lowercase()];
    let shown = match url.domain() {
        Some(host) => sent.replacen(host, &url::quirks::domain_to_unicode(host), 1),
        None => sent,
    };
    if let Some(read) = decode_uri(&shown) {
        forms.push(read.to_lowercase());
    }
    forms.push(shown.to_lowercase());
    forms
}

/// `text` with its percent-escapes decoded as JavaScript's `decodeURI`
/// decodes them: one for a character with a meaning in an address stays.
/// None when an escape is malformed or not UTF-8.
fn decode_uri(text: &str) -> Option<String> {
    let mut out = Vec::with_capacity(text.len());
    let mut rest = text.as_bytes();
    while let [first, after @ ..] = rest {
        if *first != b'%' {
            out.push(*first);
            rest = after;
            continue;
        }
        let digits = after.get(..2)?;
        let digit = |at: usize| (digits[at] as char).to_digit(16);
        let byte = (digit(0)? * 16 + digit(1)?) as u8;
        if b";/?:@&=+$,#".contains(&byte) {
            out.extend_from_slice(&rest[..3]);
        } else {
            out.push(byte);
        }
        rest = &after[2..];
    }
    String::from_utf8(out).ok()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn docked(rules: &str, url: &str) -> Vec<String> {
        link_docking_workspaces(rules.into(), url.into())
    }

    fn site(value: &str) -> String {
        format!(r#"[{{"kind":"site","value":"{value}","workspace":"w"}}]"#)
    }

    fn contains(value: &str) -> String {
        format!(r#"[{{"kind":"contains","value":"{value}","workspace":"w"}}]"#)
    }

    #[test]
    fn a_site_rule_takes_the_site_and_its_subdomains() {
        let rules = site("notion.so");
        for url in [
            "https://notion.so/",
            "http://www.notion.so/page",
            "https://a.b.NOTION.so:8443/",
            "https://notion.so./",
        ] {
            assert_eq!(docked(&rules, url), ["w"], "{url}");
        }
        for url in [
            "https://mynotion.so/",
            "https://notion.so.example/",
            "https://example.com/?to=notion.so",
            "mailto:me@notion.so",
            "not an address",
        ] {
            assert!(docked(&rules, url).is_empty(), "{url}");
        }
        assert_eq!(docked(&site("::1"), "http://[::1]:8080/"), ["w"]);
    }

    #[test]
    fn a_contains_rule_reads_the_address_as_sent_and_as_shown() {
        for (text, url) in [
            ("codeberg.org/acme", "https://codeberg.org/Acme/repo"),
            ("münchen", "https://xn--mnchen-3ya.example/"),
            ("xn--mnchen", "https://münchen.example/"),
            ("/café", "https://example.com/caf%C3%A9"),
            ("caf%c3%a9", "https://example.com/café"),
            // An escaped slash is no slash.
            ("a%2fb", "https://example.com/a%2Fb"),
        ] {
            assert_eq!(docked(&contains(text), url), ["w"], "{text} in {url}");
        }
        assert!(docked(&contains("a/b"), "https://example.com/a%2Fb").is_empty());
        // Escapes that are not UTF-8 leave the address as it is sent.
        assert_eq!(docked(&contains("%ff"), "https://example.com/%FF"), ["w"]);
    }

    #[test]
    fn matches_come_in_the_lists_order() {
        let rules = r#"[
            {"kind":"contains","value":"/acme","workspace":"one","tab":true},
            {"kind":"site","value":"example.org","workspace":"two"},
            {"kind":"site","value":"example.com","workspace":"three"}
        ]"#;
        assert_eq!(docked(rules, "https://example.com/acme"), ["one", "three"]);
    }

    #[test]
    fn a_list_the_desktop_leaves_unread_sends_no_link() {
        let good = r#"{"kind":"site","value":"example.com","workspace":"w"}"#;
        for bad in [
            r#"{"kind":"regex","value":"example","workspace":"w"}"#,
            r#"{"kind":"site","value":"Example.com","workspace":"w"}"#,
            r#"{"kind":"contains","value":"ab","workspace":"w"}"#,
            r#"{"kind":"contains","value":"a b c","workspace":"w"}"#,
            r#"{"kind":"site","value":"example.com","workspace":""}"#,
            r#"{"kind":"site","value":"example.com","workspace":"w","tab":false}"#,
        ] {
            let rules = format!("[{good},{bad}]");
            assert!(docked(&rules, "https://example.com/").is_empty(), "{bad}");
        }
        for text in ["", "{}", "["] {
            assert!(docked(text, "https://example.com/").is_empty(), "{text:?}");
        }
    }
}
