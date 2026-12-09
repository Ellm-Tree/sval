# 2137. A tab can have a cookie jar of its own, and a container is an isolated Workspace

**Status:** Accepted on 2026-12-07. Specified in
`docs/superpowers/specs/2026-12-07-isolated-tabs-design.md`.

## Context

An isolated Workspace gives its tabs a cookie jar of their own (isolated
workspaces spec). People also want two accounts on one site side by side,
such as a work and a personal Gmail, or a throwaway sign-in, without making
a Workspace for each. Firefox's answer is containers: named, coloured jars
that tabs share across windows. Extensions such as Multi-Account Containers
and Temporary Containers are built on the `contextualIdentities` API.

## Decision

- **One tab can be isolated:** it has a jar of its own, with no name and no
  colour. The tree records the flag, which syncs. The jar is each device's
  own, and the tab's cookies and site data never sync.
- **An isolated tab's jar is an island.** Only what a page in it opens with
  a live opener stays in its jar: its popup windows, a featureless
  `window.open` opening as a popup window, and its Quick Peeks. Every other
  tab, Peek and window opened from it takes its window's jar.
- **Closing or archiving an isolated tab deletes its jar's data.** A restore
  brings it back isolated and signed out.
- **A pin can be isolated** the same way, and unpinning or deleting it
  deletes its data.
- **A container is an isolated Workspace.** `contextualIdentities` makes,
  lists, changes and deletes the user's isolated Workspaces, and
  `cookieStoreId` names a Workspace's jar. An isolated tab is never a
  container.
- **Firefox's containers stay removed:** `privacy.userContext.enabled` stays
  locked off, and the word "container" appears nowhere in Sval's UI.

## Consequences

- Main spec §10.1 and the isolated workspaces spec allow per-tab isolation.
- Naming a jar groups tabs, and Sval's group is a Workspace, so isolated tabs
  carry no names. Per-tab named jars are rejected: they would rebuild
  containers beside Workspaces, a second record of which jar a tab is in.
- A sign-in popup from an isolated tab reports back to it, and a tab the
  user opens from it is signed in as the user's Workspace is.
- An extension that makes a container per tab makes a Workspace per tab.
- Firefox forgets a jar's closed tabs as its data goes, so Undo Close Tab
  rarely finds a closed isolated tab.
