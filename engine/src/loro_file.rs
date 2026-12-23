// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! The sealed `<device>.loro` file a device that has moved to Loro writes
//! (Loro sync spec, "Files, and the two stores").
//!
//! The file is sealed in format 2 ([`crate::crypto::seal_loro`]) to its own
//! path, as a `.json` file is. The sealed body is one JSON object with the
//! keys `snapshot` (the Loro export as standard base64 text), `local` (a list
//! of `[node id, node]` pairs), `vv` (the Loro version the export holds, as
//! an object from each peer id in decimal to its operation count), in the
//! profile copy `seen` (what this device last saw of each peer's file), and,
//! while a migration is unfinished, `old_view`. A body with a key this build does not know is refused as a
//! JSON error, so a build never rewrites a file and drops what a newer one
//! put in it.

use std::collections::{BTreeMap, BTreeSet};

use loro::VersionVector;
use serde::{Deserialize, Serialize};

use crate::crypto::{self, Format, Key};
use crate::store::DeviceId;
use crate::types::{Error, Node, NodeId, Timestamp};

/// What a device keeps in its `.loro` file.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct LoroFile {
    /// What `LoroDoc::export` made: a shallow snapshot at the trim version and
    /// everything since.
    #[serde(with = "base64_bytes")]
    pub snapshot: Vec<u8>,
    /// The device's nodes that never leave it (`Content::local`). They stay out
    /// of the Loro document, and so out of the copy in the shared folder,
    /// where this list is empty.
    pub local: Vec<(NodeId, Node)>,
    /// The Loro version `snapshot` holds, which peers trim against
    /// (Loro sync spec, "Trimming, and \"deleted is gone\"").
    #[serde(with = "version_vector")]
    pub vv: VersionVector,
    /// What this device last saw of each peer's file, which holds its trim
    /// back across sessions. Only the profile copy carries it: it is this
    /// device's own record, and never syncs.
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub seen: BTreeMap<DeviceId, SeenPeer>,
    /// What the device's old-format file showed when it moved, kept until it
    /// has exchanged with the shared folder (spec, "Moving one device to
    /// Loro", step 4).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub old_view: Option<OldView>,
}

/// What a device last saw of one peer's `.loro` file.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct SeenPeer {
    /// The version the file last showed it holds.
    #[serde(with = "version_vector")]
    pub vv: VersionVector,
    /// The timer time at which this device saw that version
    /// change, or `None` while it had no timer time then.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub changed_at: Option<Timestamp>,
}

/// The old-format document's view of the world, as the migration needs it.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct OldView {
    /// The document's watermarks: what each device's writes it had seen.
    pub seen: BTreeMap<DeviceId, Timestamp>,
    /// Every node id the document held.
    pub ids: BTreeSet<NodeId>,
}

/// Bytes as standard base64 text, so the body is JSON and holds any byte.
mod base64_bytes {
    use base64::Engine as _;
    use base64::engine::general_purpose::STANDARD;
    use serde::{Deserialize, Deserializer, Serializer};

    pub fn serialize<S: Serializer>(bytes: &[u8], serializer: S) -> Result<S::Ok, S::Error> {
        serializer.serialize_str(&STANDARD.encode(bytes))
    }

    pub fn deserialize<'de, D: Deserializer<'de>>(deserializer: D) -> Result<Vec<u8>, D::Error> {
        let text = <std::borrow::Cow<'de, str>>::deserialize(deserializer)?;
        STANDARD
            .decode(text.as_bytes())
            .map_err(serde::de::Error::custom)
    }
}

/// A version vector as an object from each peer id, in decimal text, to its
/// operation count, keys in numeric order. Decimal text, because a host's
/// JSON reader keeps integers exact only to 2^53.
pub(crate) mod version_vector {
    use std::collections::BTreeMap;

    use loro::VersionVector;
    use serde::{Deserialize, Deserializer, Serialize, Serializer};

    pub fn serialize<S: Serializer>(vv: &VersionVector, serializer: S) -> Result<S::Ok, S::Error> {
        let sorted: BTreeMap<u64, i32> = vv.iter().map(|(peer, end)| (*peer, *end)).collect();
        sorted.serialize(serializer)
    }

    pub fn deserialize<'de, D: Deserializer<'de>>(
        deserializer: D,
    ) -> Result<VersionVector, D::Error> {
        let sorted = BTreeMap::<u64, i32>::deserialize(deserializer)?;
        let mut vv = VersionVector::new();
        for (peer, end) in sorted {
            vv.insert(peer, end);
        }
        Ok(vv)
    }
}

/// Seals `file` for `path`, the `.loro` path it is written to.
pub fn seal(key: &Key, path: &str, file: &LoroFile) -> Result<Vec<u8>, Error> {
    let body = serde_json::to_vec(file)?;
    crypto::seal_loro(key, path.as_bytes(), &body)
}

/// Opens bytes [`seal`] made for `path`. A file sealed for another path, or
/// with another key, fails as [`Error::DecryptionFailed`]. So does one in
/// format 1, which a `.loro` path never holds. A body that is not a
/// [`LoroFile`], a stub's empty one included, is [`Error::Json`].
pub fn open(key: &Key, path: &str, sealed: &[u8]) -> Result<LoroFile, Error> {
    match crypto::open_format(key, path.as_bytes(), sealed)? {
        (Format::Loro, body) => Ok(serde_json::from_slice(&body)?),
        (Format::Document, _) => Err(Error::DecryptionFailed),
    }
}

/// What a sealed file at `path` holds, as text a search for a string can see
/// into: a `.json` file's JSON, a stub's empty body as empty text, and a
/// `.loro` file's body with `snapshot` replaced by the document the export
/// holds. Loro compresses part of an export, so its bytes do not show every
/// string the document holds. Fails as [`crypto::open_format`] does, and as
/// [`Error::Json`] or [`Error::Loro`] on a body that does not parse.
pub fn readable(key: &Key, path: &str, sealed: &[u8]) -> Result<String, Error> {
    let body = match crypto::open_format(key, path.as_bytes(), sealed)? {
        (Format::Loro, body) if body.is_empty() => return Ok(String::new()),
        (Format::Loro, body) => body,
        (Format::Document, body) => {
            return Ok(serde_json::from_slice::<serde_json::Value>(&body)?.to_string());
        }
    };
    let file: LoroFile = serde_json::from_slice(&body)?;
    let loro = loro::LoroDoc::new();
    loro.import(&file.snapshot)?;
    let mut out = serde_json::to_value(&file)?;
    out["snapshot"] = loro::ToJson::to_json_value(&loro.get_deep_value());
    Ok(out.to_string())
}

#[cfg(test)]
mod tests {
    use loro::{ExportMode, LoroDoc};

    use super::*;
    use crate::loro_doc::{seed, to_document};
    use crate::types::test_support::{base_doc, dev_a, dev_b, test_key, uid, ws_of};

    const PATH: &str = "sval/ws/abc/0001.loro";

    fn snapshot() -> (crate::types::Document, Vec<u8>) {
        let mut doc = base_doc();
        let ws = ws_of(&doc);
        doc.add_tab(ws, "one", "https://one.example/", uid(10), dev_a(), 5);
        let loro = LoroDoc::new();
        seed(&loro, &doc).unwrap();
        (doc, loro.export(ExportMode::Snapshot).unwrap())
    }

    fn file() -> LoroFile {
        let (mut doc, snapshot) = snapshot();
        let ws = ws_of(&doc);
        let local = doc.add_tab(ws, "mine", "https://mine.example/", uid(11), dev_a(), 6);
        LoroFile {
            snapshot,
            local: vec![(local, doc.node(local).unwrap().clone())],
            vv: VersionVector::from_iter([(1, 4), (u64::MAX, 2)]),
            seen: BTreeMap::from([(
                dev_b(),
                SeenPeer {
                    vv: VersionVector::from_iter([(1, 2)]),
                    changed_at: Some(1_800_000_000_000),
                },
            )]),
            old_view: Some(OldView {
                seen: BTreeMap::from([(dev_a(), 40), (dev_b(), 41)]),
                ids: BTreeSet::from([uid(10), uid(11)]),
            }),
        }
    }

    #[test]
    fn a_loro_file_round_trips() {
        let key = test_key();
        for file in [
            file(),
            LoroFile {
                old_view: None,
                ..file()
            },
            LoroFile {
                snapshot: (0..=255).collect(),
                local: Vec::new(),
                vv: VersionVector::new(),
                seen: BTreeMap::new(),
                old_view: None,
            },
        ] {
            let sealed = seal(&key, PATH, &file).unwrap();
            assert_eq!(&sealed[..4], b"svl\x02");
            assert_eq!(open(&key, PATH, &sealed).unwrap(), file);
        }
    }

    #[test]
    fn the_snapshot_a_file_carries_opens_as_the_document_it_held() {
        let key = test_key();
        let (doc, bytes) = snapshot();
        let file = LoroFile {
            snapshot: bytes,
            local: Vec::new(),
            vv: VersionVector::new(),
            seen: BTreeMap::new(),
            old_view: None,
        };

        let opened = open(&key, PATH, &seal(&key, PATH, &file).unwrap()).unwrap();
        let loro = LoroDoc::new();
        loro.import(&opened.snapshot).unwrap();

        assert_eq!(
            to_document(&loro).unwrap().nodes.keys().collect::<Vec<_>>(),
            doc.nodes.keys().collect::<Vec<_>>()
        );
    }

    #[test]
    fn readable_shows_every_string_a_compressed_export_holds() {
        let key = test_key();
        let mut doc = base_doc();
        let ws = ws_of(&doc);
        for i in 0..200 {
            let url = format!("https://example.com/page-{i}-mark{i}");
            doc.add_tab(ws, "tab", &url, uid(100 + i), dev_a(), 5);
        }
        let loro = LoroDoc::new();
        seed(&loro, &doc).unwrap();
        let snapshot = loro.export(ExportMode::Snapshot).unwrap();
        let raw = |mark: &str| snapshot.windows(mark.len()).any(|w| w == mark.as_bytes());
        // The case this function exists for: a mark the export's bytes hide.
        assert!((0..200).any(|i| !raw(&format!("-mark{i}"))));
        let sealed = seal(&key, PATH, &LoroFile { snapshot, ..file() }).unwrap();

        let text = readable(&key, PATH, &sealed).unwrap();

        for i in 0..200 {
            assert!(text.contains(&format!("-mark{i}")), "mark {i} is missing");
        }
        assert!(text.contains("https://mine.example/"));
    }

    #[test]
    fn readable_shows_a_stub_as_empty_and_a_json_file_as_its_json() {
        let key = test_key();
        assert_eq!(
            readable(
                &key,
                "sval/ws/abc/0001.json",
                &crypto::stub(&key, "sval/ws/abc/0001.json").unwrap()
            )
            .unwrap(),
            ""
        );
        let json = crypto::seal(&key, b"sval/ws/abc/0001.json", br#"{"a":"mark"}"#).unwrap();
        assert_eq!(
            readable(&key, "sval/ws/abc/0001.json", &json).unwrap(),
            r#"{"a":"mark"}"#
        );
        assert!(matches!(
            readable(&key, "sval/ws/abc/0002.json", &json),
            Err(Error::DecryptionFailed)
        ));
    }

    #[test]
    fn a_loro_file_opened_under_another_path_fails() {
        let key = test_key();
        let sealed = seal(&key, PATH, &file()).unwrap();
        assert!(matches!(
            open(&key, "sval/ws/abc/0002.loro", &sealed),
            Err(Error::DecryptionFailed)
        ));
        assert!(matches!(
            open(&Key::generate(), PATH, &sealed),
            Err(Error::DecryptionFailed)
        ));
    }

    #[test]
    fn a_json_document_is_not_a_loro_file() {
        let key = test_key();
        let sealed = crypto::seal(&key, PATH.as_bytes(), b"{}").unwrap();
        assert!(matches!(
            open(&key, PATH, &sealed),
            Err(Error::DecryptionFailed)
        ));
    }

    #[test]
    fn a_stub_is_not_a_loro_file() {
        let key = test_key();
        let sealed = crypto::stub(&key, PATH).unwrap();
        assert!(matches!(open(&key, PATH, &sealed), Err(Error::Json(_))));
    }

    #[test]
    fn a_file_from_a_newer_format_is_too_new() {
        let key = test_key();
        let mut sealed = seal(&key, PATH, &file()).unwrap();
        sealed[3] = 3;
        assert!(matches!(
            open(&key, PATH, &sealed),
            Err(Error::SchemaTooNew {
                major: 3,
                supported: 2
            })
        ));
    }

    /// The body is part of the file format, so a change to it shows here.
    #[test]
    fn the_body_is_json_with_the_snapshot_in_base64() {
        let file = LoroFile {
            snapshot: vec![1, 2, 3, 255],
            local: Vec::new(),
            vv: VersionVector::from_iter([(u64::MAX, 2), (7, 4)]),
            seen: BTreeMap::new(),
            old_view: None,
        };
        assert_eq!(
            serde_json::to_string(&file).unwrap(),
            r#"{"snapshot":"AQID/w==","local":[],"vv":{"7":4,"18446744073709551615":2}}"#
        );
        let with_view = LoroFile {
            old_view: Some(OldView {
                seen: BTreeMap::from([(DeviceId::from_bytes([1; 16]), 7)]),
                ids: BTreeSet::from([uid(1)]),
            }),
            ..file
        };
        assert_eq!(
            serde_json::to_string(&with_view).unwrap(),
            format!(
                r#"{{"snapshot":"AQID/w==","local":[],"vv":{{"7":4,"18446744073709551615":2}},"old_view":{{"seen":{{"{}":7}},"ids":["{}"]}}}}"#,
                "01".repeat(16),
                uid(1)
            )
        );
    }

    #[test]
    fn a_body_with_an_unknown_key_or_bad_snapshot_is_refused() {
        let key = test_key();
        for body in [
            r#"{"snapshot":"AQID","local":[],"vv":{},"later":1}"#,
            r#"{"snapshot":"AQID","local":[],"vv":{},"old_view":{"seen":{},"ids":[],"later":1}}"#,
            r#"{"snapshot":"not base64!","local":[],"vv":{}}"#,
            r#"{"snapshot":"AQID","local":[],"vv":{"x":1}}"#,
            r#"{"snapshot":"AQID","local":[],"vv":[1]}"#,
            r#"{"snapshot":"AQID","local":[],"vv":{},"seen":{"x":{"vv":{}}}}"#,
            r#"{"local":[]}"#,
            "",
        ] {
            let sealed = crypto::seal_loro(&key, PATH.as_bytes(), body.as_bytes()).unwrap();
            assert!(
                matches!(open(&key, PATH, &sealed), Err(Error::Json(_))),
                "{body}"
            );
        }
    }
}
