// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

use super::*;
use crate::RemoteError;
use std::collections::BTreeMap;
use std::sync::{Arc, Mutex, MutexGuard};

/// A provider's folder two devices share: files by path, with the write each
/// was last changed in.
#[derive(Default)]
struct Folder {
    files: BTreeMap<String, (Vec<u8>, u64)>,
    writes: u64,
    calls: usize,
    offline: bool,
}

/// One device's store over it.
struct Fake {
    folder: Arc<Mutex<Folder>>,
    seen: Option<u64>,
}

impl Fake {
    fn new(folder: &Arc<Mutex<Folder>>) -> Self {
        Fake {
            folder: Arc::clone(folder),
            seen: None,
        }
    }

    fn call(&self) -> Result<MutexGuard<'_, Folder>> {
        let mut folder = self.folder.lock().unwrap();
        folder.calls += 1;
        if folder.offline {
            return Err(RemoteError::Unreachable);
        }
        Ok(folder)
    }
}

impl Store for Fake {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        let folder = self.call()?;
        let under = format!("{path}/");
        Ok(if folder.files.contains_key(path) {
            Some(Kind::File)
        } else if path.is_empty() || folder.files.keys().any(|file| file.starts_with(&under)) {
            Some(Kind::Dir)
        } else {
            None
        })
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        let under = format!("{dir}/");
        Ok(self
            .call()?
            .files
            .iter()
            .filter_map(|(path, (bytes, version))| {
                Some(Child {
                    name: path.strip_prefix(&under)?.to_owned(),
                    kind: Kind::File,
                    size: bytes.len() as u64,
                    version: version.to_string(),
                    modified_ms: 0,
                })
            })
            .collect())
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        paths
            .iter()
            .map(|(path, _)| {
                let folder = self.call()?;
                let (bytes, _) = folder.files.get(*path).ok_or(RemoteError::NotFound)?;
                Ok(bytes.clone())
            })
            .collect()
    }

    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        let mut folder = self.call()?;
        folder.writes += 1;
        let version = folder.writes;
        folder
            .files
            .insert(path.to_owned(), (bytes.to_vec(), version));
        Ok(())
    }

    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        let mut folder = self.call()?;
        if folder.files.contains_key(to) {
            return Err(RemoteError::Exists);
        }
        folder.writes += 1;
        let file = folder.files.remove(from).ok_or(RemoteError::NotFound)?;
        folder.files.insert(to.to_owned(), file);
        Ok(())
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        let mut folder = self.call()?;
        folder.writes += 1;
        folder.files.remove(path);
        Ok(())
    }

    fn remove_dir(&mut self, _: &str) -> Result<()> {
        Ok(())
    }

    fn make_dirs(&mut self, _: &str) -> Result<()> {
        Ok(())
    }

    fn changed(&mut self) -> Result<bool> {
        let writes = self.call()?.writes;
        Ok(self.seen.replace(writes) != Some(writes))
    }
}

/// A small generator, so the histories are the same on every run.
struct Dice(u64);

impl Dice {
    fn roll(&mut self, sides: u64) -> u64 {
        self.0 = self
            .0
            .wrapping_mul(6_364_136_223_846_793_005)
            .wrapping_add(1_442_695_040_888_963_407);
        (self.0 >> 33) % sides
    }
}

#[test]
fn every_answer_is_the_one_a_fresh_listing_gives() {
    for seed in 0..200 {
        let folder = Arc::new(Mutex::new(Folder::default()));
        let mut held = Cached::new(Fake::new(&folder));
        let mut fresh = Fake::new(&folder);
        let mut other = Fake::new(&folder);
        let mut dice = Dice(seed);
        for _ in 0..60 {
            // The other device's change lands between this one's steps.
            let path = format!("{}/{}", dice.roll(3), dice.roll(4));
            match dice.roll(6) {
                0 => other.write(&path, &[dice.roll(9) as u8]).unwrap(),
                1 => other.remove_file(&path).unwrap(),
                _ => {}
            }
            held.begin_step();
            for _ in 0..dice.roll(6) {
                let path = format!("{}/{}", dice.roll(3), dice.roll(4));
                let to = format!("{}/{}", dice.roll(3), dice.roll(4));
                let dir = dice.roll(3).to_string();
                match dice.roll(8) {
                    0 => held.write(&path, b"mine").unwrap(),
                    1 => held.remove_file(&path).unwrap(),
                    2 => drop(held.rename_new(&path, &to)),
                    3 => assert_eq!(held.kind(&path), fresh.kind(&path), "seed {seed}"),
                    4 => assert_eq!(
                        held.kinds(&[&path, &dir, &path]),
                        fresh.kinds(&[&path, &dir, &path]),
                        "seed {seed}"
                    ),
                    _ => assert_eq!(held.list(&dir), fresh.list(&dir), "seed {seed}"),
                }
            }
        }
    }
}

#[test]
fn a_step_with_nothing_changed_makes_one_call() {
    let folder = Arc::new(Mutex::new(Folder::default()));
    Fake::new(&folder).write("a/1", b"x").unwrap();
    let mut held = Cached::new(Fake::new(&folder));
    let mut step = || {
        let before = folder.lock().unwrap().calls;
        held.begin_step();
        held.kind("").unwrap();
        held.list("a").unwrap();
        held.list("b").unwrap();
        let after = folder.lock().unwrap().calls;
        after - before
    };
    assert_eq!(step(), 4);
    assert_eq!(step(), 1);
}

#[test]
fn a_failure_drops_what_is_held() {
    let folder = Arc::new(Mutex::new(Folder::default()));
    Fake::new(&folder).write("a/1", b"x").unwrap();
    let mut held = Cached::new(Fake::new(&folder));
    held.begin_step();
    held.list("a").unwrap();
    folder.lock().unwrap().offline = true;
    held.begin_step();
    assert_eq!(held.list("a"), Err(RemoteError::Unreachable));
}

#[test]
fn a_watch_that_hears_of_a_change_lists_it() {
    let folder = Arc::default();
    let mut watched = Cached::new(Fake::new(&folder));
    assert_eq!(watched.changed(), Ok(true));
    assert_eq!(watched.list("ws").unwrap().len(), 0);
    Fake::new(&folder).write("ws/1", b"one").unwrap();
    assert_eq!(watched.changed(), Ok(true));
    assert_eq!(watched.list("ws").unwrap().len(), 1);
}
