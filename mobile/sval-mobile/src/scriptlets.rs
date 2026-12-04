// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The lists' scriptlets on the iPhone (mobile spec §4.1), as the desktop
//! runs them (protections spec §5.3): uBlock Origin's scriptlet library at
//! the commit the desktop pins, each file checked against its SHA-256,
//! converted into adblock-rust resources, and an engine that answers each
//! page's `injected_script`.
//!
//! uBlock Origin's files are GPL-3.0 and never enter Sval's tree: the app
//! fetches them as data. The pin is the desktop's `UBO_PIN`, read from
//! `SvalScriptlets.sys.mjs` as this crate is built, so the two can't drift.
//! The conversion mirrors that file's `moduleScript` and `convertUbo`: the
//! script built here defines each module as a function of its importers, the
//! app evaluates it in a JavaScriptCore context of its own, and
//! `ubo_resources` turns what it returns into resources.

use std::collections::{BTreeSet, HashSet};
use std::sync::LazyLock;

use adblock::Engine;
use adblock::lists::{FilterSet, ParseOptions, RuleTypes};
use adblock::resources::{PermissionMask, Resource};
use base64::Engine as _;
use regex::Regex;
use serde_json::{Value, json};
use sha2::{Digest, Sha256};

use crate::filter_syntax::resolve_directives;

/// The desktop's scriptlet module, whose `UBO_PIN` is the one pin.
const DESKTOP_SCRIPTLETS: &str =
    include_str!("../../../chrome/browser/components/sval/SvalScriptlets.sys.mjs");

/// The module whose `builtinScriptlets` lists uBlock Origin's scriptlets.
const UBO_ENTRY: &str = "src/js/resources/scriptlets.js";

/// The permission bit a uBlock Origin trusted scriptlet needs, the desktop's
/// `TRUSTED_PERMISSION`.
const TRUSTED_PERMISSION: u8 = 1;

/// The start of the name uBlock Origin gives a scriptlet that takes
/// arbitrary content from its rule. Its `trusted-prevent-xhr` is registered
/// without `requiresTrust`, so the name counts as well as the mark.
const TRUSTED_NAME: &str = "trusted-";

static IMPORT_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(?m)^import\s*(?:\{([^}]*)\}\s*from\s*)?'([^']+)';?[ \t]*$").unwrap()
});
static EXPORT_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(
        r"(?m)^export\s+(?:(?:async\s+)?function\*?|class|const|let)\s+([A-Za-z_$][A-Za-z0-9_$]*)",
    )
    .unwrap()
});
static EXPORT_START_RE: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^export\s+").unwrap());
static IMPORT_NAME_RE: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"^([A-Za-z_$][A-Za-z0-9_$]*)(?:\s+as\s+([A-Za-z_$][A-Za-z0-9_$]*))?$").unwrap()
});
static MODULE_FORM_RE: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"(?m)^\s*(import|export)\b").unwrap());

/// Why the library can't be used. Each message is fixed text, safe for the
/// log.
#[derive(Debug, PartialEq, thiserror::Error, uniffi::Error)]
pub enum ScriptletError {
    #[error("the files do not match the pin")]
    NotPinned,
    #[error("an import outside the pinned files")]
    OutsideImport,
    #[error("an import sval cannot read")]
    UnreadableImport,
    #[error("a module form sval cannot read")]
    UnreadableModule,
    #[error("the scriptlets did not convert")]
    NotConverted,
    #[error("the scriptlet library was refused")]
    Refused,
}

/// One pinned file: its path in uBlock Origin's repository and the SHA-256
/// of its bytes at the commit, in hex.
#[derive(Debug, Clone, PartialEq, uniffi::Record)]
pub struct PinnedFile {
    pub path: String,
    pub sha256: String,
}

/// uBlock Origin's commit and files, as the desktop's `UBO_PIN` gives them.
/// A file's address is `base`, `commit`, a slash and its path.
#[derive(Debug, Clone, PartialEq, uniffi::Record)]
pub struct UboPin {
    pub base: String,
    pub commit: String,
    pub files: Vec<PinnedFile>,
}

/// A fetched file, by its path in the pin.
#[derive(Debug, Clone, uniffi::Record)]
pub struct UboFile {
    pub path: String,
    pub text: String,
}

/// The desktop's pin, or none when `SvalScriptlets.sys.mjs` holds no pin
/// this reads: its test fails then.
#[uniffi::export]
pub fn ubo_pin() -> Option<UboPin> {
    PIN.clone()
}

static PIN: LazyLock<Option<UboPin>> = LazyLock::new(|| parse_pin(DESKTOP_SCRIPTLETS));

/// `UBO_PIN` from the desktop module's text: its string literals in order
/// are the base, the commit, then each file's path and hash.
fn parse_pin(module: &str) -> Option<UboPin> {
    let start = module.find("export const UBO_PIN = Object.freeze({")?;
    let block = &module[start..];
    let block = &block[..block.find("\n});")?];
    let strings: Vec<&str> = block.split('"').skip(1).step_by(2).collect();
    let [base, commit, files @ ..] = strings.as_slice() else {
        return None;
    };
    if files.is_empty() || files.len() % 2 != 0 {
        return None;
    }
    let files: Vec<PinnedFile> = files
        .chunks(2)
        .map(|pair| PinnedFile {
            path: pair[0].to_owned(),
            sha256: pair[1].to_owned(),
        })
        .collect();
    let hex = |text: &str, len: usize| {
        text.len() == len && text.bytes().all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
    };
    (base.starts_with("https://")
        && hex(commit, 40)
        && files.iter().all(|file| hex(&file.sha256, 64)))
    .then(|| UboPin {
        base: (*base).to_owned(),
        commit: (*commit).to_owned(),
        files,
    })
}

/// Whether `files` holds exactly the pinned files, each matching its hash.
#[uniffi::export]
pub fn ubo_matches_pin(files: Vec<UboFile>) -> bool {
    let Some(pin) = PIN.as_ref() else {
        return false;
    };
    files.len() == pin.files.len()
        && pin.files.iter().all(|pinned| {
            files.iter().any(|file| {
                file.path == pinned.path
                    && hex_digest(Sha256::digest(file.text.as_bytes())) == pinned.sha256
            })
        })
}

fn hex_digest(bytes: impl AsRef<[u8]>) -> String {
    bytes.as_ref().iter().map(|b| format!("{b:02x}")).collect()
}

/// A module path resolved against the module importing it.
fn resolve_module(from: &str, specifier: &str) -> String {
    let mut parts: Vec<&str> = from.split('/').collect();
    parts.pop();
    for part in specifier.split('/') {
        match part {
            ".." => {
                parts.pop();
            }
            "." => {}
            _ => parts.push(part),
        }
    }
    parts.join("/")
}

fn js_string(text: &str) -> String {
    serde_json::to_string(text).unwrap_or_default()
}

/// One ES module as a script that defines it as a function of its importer:
/// named imports become bindings from the imported module's exports, and
/// each declaration's `export` is dropped and its name returned. The
/// desktop's `moduleScript`, which is exact for the pinned files: they have
/// no import cycle and use only named imports and declaration exports, and
/// anything else is refused.
fn module_script(path: &str, text: &str, known: &HashSet<&str>) -> Result<String, ScriptletError> {
    let mut failure = None;
    let body = IMPORT_RE.replace_all(text, |caps: &regex::Captures| {
        let target = resolve_module(path, &caps[2]);
        if !known.contains(target.as_str()) {
            failure.get_or_insert(ScriptletError::OutsideImport);
            return String::new();
        }
        let call = format!("__import({})", js_string(&target));
        let Some(list) = caps.get(1) else {
            return format!("{call};");
        };
        let mut bindings = Vec::new();
        for name in list.as_str().split(',').map(str::trim).filter(|n| !n.is_empty()) {
            let Some(found) = IMPORT_NAME_RE.captures(name) else {
                failure.get_or_insert(ScriptletError::UnreadableImport);
                return String::new();
            };
            bindings.push(match found.get(2) {
                Some(local) => format!("{}: {}", &found[1], local.as_str()),
                None => found[1].to_owned(),
            });
        }
        format!("const {{ {} }} = {call};", bindings.join(", "))
    });
    if let Some(failure) = failure {
        return Err(failure);
    }
    let mut names = Vec::new();
    let body = EXPORT_RE.replace_all(&body, |caps: &regex::Captures| {
        names.push(caps[1].to_owned());
        EXPORT_START_RE.replace(&caps[0], "").into_owned()
    });
    if MODULE_FORM_RE.is_match(&body) {
        return Err(ScriptletError::UnreadableModule);
    }
    Ok(format!(
        "__modules[{}] = function (__import) {{\n\"use strict\";\n{body}\nreturn {{ {} }};\n}};\n",
        js_string(path),
        names.join(", ")
    ))
}

/// The script that evaluates the pinned modules and returns, as JSON text,
/// each registered scriptlet's name, aliases, dependencies, trust mark and
/// function source, as the desktop's `convertUbo` builds it. Files that
/// don't match the pin are refused, and so is anything `module_script`
/// refuses. The app evaluates it in a JavaScriptCore context of its own,
/// never in a page, and hands the result to `ubo_resources`.
#[uniffi::export]
pub fn ubo_conversion_script(files: Vec<UboFile>) -> Result<String, ScriptletError> {
    if !ubo_matches_pin(files.clone()) {
        return Err(ScriptletError::NotPinned);
    }
    let known: HashSet<&str> = files.iter().map(|file| file.path.as_str()).collect();
    let mut script = String::from(
        "const __modules = {};\nconst __done = {};\n\
         function __import(path) {\n\
         \x20 if (!(path in __done)) {\n\
         \x20   __done[path] = null;\n\
         \x20   __done[path] = __modules[path](__import);\n\
         \x20 }\n\
         \x20 return __done[path];\n}\n",
    );
    for file in &files {
        script += &module_script(&file.path, &file.text, &known)?;
    }
    script += &format!(
        "JSON.stringify(__import({})\
         .builtinScriptlets.map(s => ({{ name: s.name, aliases: s.aliases, \
         dependencies: s.dependencies, requiresTrust: s.requiresTrust, \
         source: s.fn.toString() }})));",
        js_string(UBO_ENTRY)
    );
    Ok(script)
}

/// The scriptlets `ubo_conversion_script` returned, as the JSON text of an
/// array of adblock-rust resources, as the desktop's `convertUbo` makes
/// them. Each scriptlet's content is its function's source; a `.fn` helper,
/// only ever a dependency, is `fn/javascript`. A scriptlet uBlock Origin
/// marks as needing trust, or names `trusted-`, takes the trusted bit.
#[uniffi::export]
pub fn ubo_resources(converted: String) -> Result<String, ScriptletError> {
    let Ok(Value::Array(scriptlets)) = serde_json::from_str::<Value>(&converted) else {
        return Err(ScriptletError::NotConverted);
    };
    let strings = |value: &Value| -> Vec<String> {
        value
            .as_array()
            .map(|items| {
                items
                    .iter()
                    .filter_map(|item| item.as_str().map(str::to_owned))
                    .collect()
            })
            .unwrap_or_default()
    };
    let resources: Vec<Value> = scriptlets
        .iter()
        .filter_map(|scriptlet| {
            let name = scriptlet.get("name")?.as_str()?;
            let source = scriptlet.get("source")?.as_str()?;
            let aliases = strings(&scriptlet["aliases"]);
            let mime = if name.ends_with(".fn") {
                "fn/javascript"
            } else {
                "application/javascript"
            };
            let mut resource = json!({
                "name": name,
                "aliases": aliases,
                "kind": { "mime": mime },
                "content": base64::engine::general_purpose::STANDARD.encode(source),
                "dependencies": strings(&scriptlet["dependencies"]),
            });
            if scriptlet["requiresTrust"] == Value::Bool(true)
                || std::iter::once(name)
                    .chain(aliases.iter().map(String::as_str))
                    .any(|name| name.starts_with(TRUSTED_NAME))
            {
                resource["permission"] = json!(TRUSTED_PERMISSION);
            }
            Some(resource)
        })
        .collect();
    if resources.is_empty() {
        return Err(ScriptletError::NotConverted);
    }
    Ok(Value::Array(resources).to_string())
}

/// What a scriptlet library is made from, for the app's key to its stored
/// conversion: this file, the pin and the crates it's built with. A changed
/// converter makes different resources from the same files, so a stored
/// conversion an earlier build made is made again.
#[uniffi::export]
pub fn scriptlet_converter_version() -> String {
    use std::hash::{DefaultHasher, Hash, Hasher};
    let mut hasher = DefaultHasher::new();
    include_str!("scriptlets.rs").hash(&mut hasher);
    DESKTOP_SCRIPTLETS.hash(&mut hasher);
    include_str!("../Cargo.lock").hash(&mut hasher);
    format!("{:016x}", hasher.finish())
}

/// A filter list for `Scriptlets`, and whether its rules may run the
/// scriptlets that need trust.
#[derive(uniffi::Record)]
pub struct ScriptletList {
    pub text: String,
    pub trusted: bool,
}

/// The scriptlets the lists run in each page, from adblock-rust's
/// `Engine::url_cosmetic_resources`, as the desktop's content classifier
/// answers a document's `injected_script`.
#[derive(uniffi::Object)]
pub struct Scriptlets {
    /// The level's lists and My filters, for a page whose site has
    /// protections on. None when no list runs.
    lists: Option<Engine>,
    /// My filters alone, for every other page. None when they hold no
    /// rule.
    own: Option<Engine>,
}

#[uniffi::export]
impl Scriptlets {
    /// The scriptlet rules of `lists` and `my_filters`, with `resources`, the
    /// JSON text `ubo_resources` made, as their library. My filters are never
    /// trusted on the iPhone: the desktop trusts them only once its user
    /// trusts their text on that device, which the iPhone has no way to do.
    #[uniffi::constructor]
    pub fn new(
        lists: Vec<ScriptletList>,
        my_filters: String,
        resources: String,
    ) -> Result<Self, ScriptletError> {
        let resources: Vec<Resource> =
            serde_json::from_str(&resources).map_err(|_| ScriptletError::Refused)?;
        // adblock-rust panics on a request without a resolver to name its
        // hosts' sites. Only the first one set counts, and every one is the
        // same.
        let _ = adblock::url_parser::set_domain_resolver(Box::new(crate::site::Resolver));
        let mine = ScriptletList {
            text: my_filters,
            trusted: false,
        };
        let has_mine = !lines_of(&mine.text).is_empty();
        let lists = (!lists.is_empty()).then(|| {
            engine(
                lists.iter().chain(std::iter::once(&mine)),
                resources.clone(),
            )
        });
        let own = has_mine.then(|| engine(std::iter::once(&mine), resources));
        Ok(Self { lists, own })
    }

    /// The script a document at `url` runs before its own, or an empty
    /// string when it runs none. `protected` is whether the site of the
    /// page's top document has protections on: the desktop decides by the
    /// top document's site for every frame, and a page whose site has them
    /// off runs My filters' alone.
    pub fn page_script(&self, url: String, protected: bool) -> String {
        let engine = match &self.lists {
            Some(lists) if protected => Some(lists),
            _ => self.own.as_ref(),
        };
        engine
            .map(|engine| engine.url_cosmetic_resources(&url).injected_script)
            .unwrap_or_default()
    }
}

/// An engine of `lists`' scriptlet rules with `resources` as its library.
fn engine<'a>(lists: impl Iterator<Item = &'a ScriptletList>, resources: Vec<Resource>) -> Engine {
    let mut set = FilterSet::new(false);
    for list in lists {
        let options = ParseOptions {
            rule_types: RuleTypes::CosmeticOnly,
            permissions: PermissionMask::from_bits(if list.trusted { TRUSTED_PERMISSION } else { 0 }),
            ..ParseOptions::default()
        };
        set.add_filter_list(lines_of(&list.text), options);
    }
    let mut engine = Engine::new_with_filter_set(set);
    engine.use_resources(resources);
    engine
}

/// The `+js(...)` rules and exceptions of `list`, its `!#if` blocks
/// resolved, each once: all `Scriptlets` reads of a list. The engine answers
/// only for scriptlets, so the lists' hiding rules, which the content rules
/// carry, are left out of its memory, and the app keeps these lines to make
/// the engine again at its next launch before any list is read.
#[uniffi::export]
pub fn scriptlet_lines(list: String) -> String {
    lines_of(&list)
}

fn lines_of(list: &str) -> String {
    let mut kept: BTreeSet<&str> = BTreeSet::new();
    let resolved = resolve_directives(list);
    let mut out = String::new();
    for line in resolved.lines() {
        let line = line.trim();
        if !line.starts_with('!') && line.contains("#+js(") && kept.insert(line) {
            out.push_str(line);
            out.push('\n');
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A library with uBlock Origin's `set-constant` and a trusted
    /// scriptlet, shaped as `ubo_resources` makes them.
    fn library() -> String {
        ubo_resources(
            json!([
                {
                    "name": "set-constant.js",
                    "aliases": ["set.js"],
                    "dependencies": ["safe-self.fn"],
                    "source": "function setConstant(a, b) { safeSelf(); }",
                },
                {
                    "name": "safe-self.fn",
                    "aliases": [],
                    "dependencies": [],
                    "source": "function safeSelf() {}",
                },
                {
                    "name": "trusted-set-cookie.js",
                    "aliases": [],
                    "dependencies": [],
                    "requiresTrust": true,
                    "source": "function trustedSetCookie(a, b) {}",
                },
            ])
            .to_string(),
        )
        .unwrap()
    }

    fn list(text: &str, trusted: bool) -> ScriptletList {
        ScriptletList {
            text: text.to_owned(),
            trusted,
        }
    }

    #[test]
    fn a_page_gets_the_scriptlets_its_site_names() {
        let scriptlets = Scriptlets::new(
            vec![list("example.com##+js(set, ads, false)\n##.banner\n", false)],
            String::new(),
            library(),
        )
        .unwrap();
        let script = scriptlets.page_script("https://www.example.com/a".into(), true);
        assert!(script.contains("function setConstant("), "{script}");
        assert!(script.contains("function safeSelf("), "{script}");
        assert!(script.contains("setConstant(\"ads\", \"false\")"), "{script}");
        assert_eq!(scriptlets.page_script("https://example.net/".into(), true), "");
    }

    #[test]
    fn a_trusted_scriptlet_runs_from_a_trusted_list_alone() {
        let rule = "example.com##+js(trusted-set-cookie, a, b)\n";
        let untrusted =
            Scriptlets::new(vec![list(rule, false)], String::new(), library()).unwrap();
        assert_eq!(untrusted.page_script("https://example.com/".into(), true), "");
        let trusted = Scriptlets::new(vec![list(rule, true)], String::new(), library()).unwrap();
        assert!(
            trusted
                .page_script("https://example.com/".into(), true)
                .contains("trustedSetCookie(")
        );
        // My filters are never trusted.
        let mine = Scriptlets::new(vec![], rule.into(), library()).unwrap();
        assert_eq!(mine.page_script("https://example.com/".into(), true), "");
    }

    #[test]
    fn an_exception_wins_over_the_rule_it_names() {
        let scriptlets = Scriptlets::new(
            vec![
                list("example.com##+js(set, ads, false)\n", false),
                list("example.com#@#+js(set, ads, false)\n", false),
            ],
            String::new(),
            library(),
        )
        .unwrap();
        assert_eq!(scriptlets.page_script("https://example.com/".into(), true), "");
        // An empty exception turns off every scriptlet on its site, and My
        // filters' exceptions reach the lists' rules.
        let off = Scriptlets::new(
            vec![list("example.com##+js(set, ads, false)\n", false)],
            "example.com#@#+js()\n".into(),
            library(),
        )
        .unwrap();
        assert_eq!(off.page_script("https://example.com/".into(), true), "");
    }

    #[test]
    fn a_page_without_protections_runs_my_filters_alone() {
        let scriptlets = Scriptlets::new(
            vec![list("example.com##+js(set, ads, false)\n", false)],
            "example.com##+js(set, mine, 1)\n".into(),
            library(),
        )
        .unwrap();
        let on = scriptlets.page_script("https://example.com/".into(), true);
        assert!(on.contains("\"ads\"") && on.contains("\"mine\""), "{on}");
        let off = scriptlets.page_script("https://example.com/".into(), false);
        assert!(!off.contains("\"ads\"") && off.contains("\"mine\""), "{off}");
        // With no list at the level, My filters' run on every page.
        let no_lists = Scriptlets::new(vec![], "example.com##+js(set, mine, 1)\n".into(), library())
            .unwrap();
        assert!(
            no_lists
                .page_script("https://example.com/".into(), true)
                .contains("\"mine\"")
        );
    }

    #[test]
    fn a_library_that_does_not_parse_is_refused() {
        assert!(Scriptlets::new(vec![], String::new(), "{".into()).is_err());
        assert_eq!(ubo_resources("[]".into()), Err(ScriptletError::NotConverted));
    }

    #[test]
    fn resources_follow_the_desktop_conversion() {
        let resources: Vec<Value> = serde_json::from_str(&library()).unwrap();
        assert_eq!(resources[0]["kind"]["mime"], "application/javascript");
        assert_eq!(resources[0]["aliases"], json!(["set.js"]));
        assert_eq!(
            resources[0]["content"],
            base64::engine::general_purpose::STANDARD.encode("function setConstant(a, b) { safeSelf(); }")
        );
        assert!(resources[0].get("permission").is_none());
        assert_eq!(resources[1]["kind"]["mime"], "fn/javascript");
        assert_eq!(resources[2]["permission"], json!(1));
    }

    #[test]
    fn the_desktop_pin_is_read() {
        let pin = ubo_pin().expect("UBO_PIN in SvalScriptlets.sys.mjs");
        assert_eq!(pin.base, "https://raw.githubusercontent.com/gorhill/uBlock/");
        assert!(pin.files.iter().any(|file| file.path == UBO_ENTRY));
        let paths: HashSet<&str> = pin.files.iter().map(|file| file.path.as_str()).collect();
        assert_eq!(paths.len(), pin.files.len());
    }

    #[test]
    fn files_off_the_pin_are_refused() {
        let pin = ubo_pin().unwrap();
        let files: Vec<UboFile> = pin
            .files
            .iter()
            .map(|file| UboFile {
                path: file.path.clone(),
                text: String::new(),
            })
            .collect();
        assert!(!ubo_matches_pin(files.clone()));
        assert_eq!(ubo_conversion_script(files), Err(ScriptletError::NotPinned));
    }

    #[test]
    fn a_module_becomes_a_function_of_its_importer() {
        let known: HashSet<&str> = ["src/a/b.js", "src/a/c.js", "src/d.js"].into();
        let script = module_script(
            "src/a/b.js",
            "import { x, y as z } from './c.js';\nimport '../d.js';\nexport function f() {}\nexport const k = 1;\n",
            &known,
        )
        .unwrap();
        assert_eq!(
            script,
            "__modules[\"src/a/b.js\"] = function (__import) {\n\"use strict\";\n\
             const { x, y: z } = __import(\"src/a/c.js\");\n__import(\"src/d.js\");\n\
             function f() {}\nconst k = 1;\n\nreturn { f, k };\n};\n"
        );
        assert_eq!(
            module_script("src/a/b.js", "import { x } from './e.js';\n", &known),
            Err(ScriptletError::OutsideImport)
        );
        assert_eq!(
            module_script("src/a/b.js", "import * as all from './c.js';\n", &known),
            Err(ScriptletError::UnreadableModule)
        );
        assert_eq!(
            module_script("src/a/b.js", "export default 1;\n", &known),
            Err(ScriptletError::UnreadableModule)
        );
    }
}
