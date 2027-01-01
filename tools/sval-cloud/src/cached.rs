// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

//! A store that asks its provider what changed before it lists anything
//! (cloud connectors spec §2.3). A sync step lists every document's
//! directory twice a minute, and a provider that limits all of an app's
//! users together can't take that. The step runs the same either way: when
//! nothing changed, its listings come from the ones held here.

use crate::{Child, Kind, Result, Store};
use std::collections::HashMap;

pub struct Cached<S> {
    store: S,
    lists: HashMap<String, Vec<Child>>,
    kinds: HashMap<String, Option<Kind>>,
}

impl<S: Store> Cached<S> {
    pub fn new(store: S) -> Self {
        Cached {
            store,
            lists: HashMap::new(),
            kinds: HashMap::new(),
        }
    }

    fn drop_all(&mut self) {
        self.lists.clear();
        self.kinds.clear();
    }

    /// `answer`, with everything held dropped if it is a failure: what is
    /// held may be what led to it.
    fn checked<T>(&mut self, answer: Result<T>) -> Result<T> {
        if answer.is_err() {
            self.drop_all();
        }
        answer
    }
}

impl<S: Store> Store for Cached<S> {
    fn kind(&mut self, path: &str) -> Result<Option<Kind>> {
        if let Some(kind) = self.kinds.get(path) {
            return Ok(*kind);
        }
        let answer = self.store.kind(path);
        let kind = self.checked(answer)?;
        self.kinds.insert(path.to_owned(), kind);
        Ok(kind)
    }

    fn list(&mut self, dir: &str) -> Result<Vec<Child>> {
        if let Some(listed) = self.lists.get(dir) {
            return Ok(listed.clone());
        }
        let answer = self.store.list(dir);
        let listed = self.checked(answer)?;
        self.lists.insert(dir.to_owned(), listed.clone());
        Ok(listed)
    }

    fn read_all(&mut self, paths: &[(&str, u64)]) -> Vec<Result<Vec<u8>>> {
        let read = self.store.read_all(paths);
        if read.iter().any(Result::is_err) {
            self.drop_all();
        }
        read
    }

    fn kinds(&mut self, paths: &[&str]) -> Vec<Result<Option<Kind>>> {
        let wanted: Vec<&str> = paths
            .iter()
            .copied()
            .filter(|path| !self.kinds.contains_key(*path))
            .collect();
        let mut looked = self.store.kinds(&wanted).into_iter();
        let mut failed = false;
        let answers = paths
            .iter()
            .map(|path| {
                if let Some(kind) = self.kinds.get(*path) {
                    return Ok(*kind);
                }
                looked.next().unwrap_or(Err(crate::RemoteError::Other))
            })
            .collect::<Vec<_>>();
        for (path, answer) in paths.iter().zip(&answers) {
            match answer {
                Ok(kind) => {
                    self.kinds.insert((*path).to_owned(), *kind);
                }
                Err(_) => failed = true,
            }
        }
        if failed {
            self.drop_all();
        }
        answers
    }

    /// A listing that fails here is asked for again by `list`, which says
    /// so.
    fn warm(&mut self, dirs: &[&str]) {
        let wanted: Vec<&str> = dirs
            .iter()
            .copied()
            .filter(|dir| !self.lists.contains_key(*dir))
            .collect();
        for (dir, listed) in wanted.iter().zip(self.store.lists(&wanted)) {
            if let Ok(listed) = listed {
                self.lists.insert((*dir).to_owned(), listed);
            }
        }
    }

    fn write(&mut self, path: &str, bytes: &[u8]) -> Result<()> {
        self.drop_all();
        self.store.write(path, bytes)
    }

    fn write_all(&mut self, files: &[(&str, &[u8])]) -> Result<()> {
        self.drop_all();
        self.store.write_all(files)
    }

    fn rename_new(&mut self, from: &str, to: &str) -> Result<()> {
        self.drop_all();
        self.store.rename_new(from, to)
    }

    fn remove_file(&mut self, path: &str) -> Result<()> {
        self.drop_all();
        self.store.remove_file(path)
    }

    fn remove_dir(&mut self, path: &str) -> Result<()> {
        self.drop_all();
        self.store.remove_dir(path)
    }

    fn make_dirs(&mut self, path: &str) -> Result<()> {
        self.drop_all();
        self.store.make_dirs(path)
    }

    /// The store tells of each change once, so what is held goes with it.
    fn changed(&mut self) -> Result<bool> {
        let changed = self.store.changed();
        if changed != Ok(false) {
            self.drop_all();
        }
        changed
    }

    /// One that can't say what changed has dropped everything, and the
    /// step's own calls meet the failure.
    fn begin_step(&mut self) {
        let _ = self.changed();
    }

    fn take_renewed_sign_in(&mut self) -> Option<String> {
        self.store.take_renewed_sign_in()
    }

    fn take_failures(&mut self) -> Option<String> {
        self.store.take_failures()
    }
}

#[cfg(test)]
mod tests;
