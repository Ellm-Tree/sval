# Satellite Feeds: groups that fill themselves from a service

**Status:** Proposed.
**Date:** 2026-12-09
**Author:** John Postlethwait
**Builds on:** the browser spec §5.1 (fact groups), §5.7 (the `local`
mark), §6.6 (the system store), §10.1 (Workspace jars) and §10.4
(materialization); decisions 0078, 0083 and 2138.

A feed is a group in a Workspace that fills itself with a tab for each item
a service lists: the pull requests waiting for your review, the issues
assigned to you, the posts of a blog. An item that leaves the service's list
leaves the feed. The first release reads RSS and Atom, GitHub and Forgejo.

The feature is named **Satellite Feed** in the UI and the docs, capitalized
as Sval's other feature names are: New Satellite Feed, "this Satellite
Feed". This spec says "feed" for short.

Arc shipped this as Live Folders, for GitHub pull requests only, and Zen as
Live Folders for GitHub and RSS (`src/zen/live-folders/` in
`zen-browser/desktop`). Sval's differs in three ways: a feed's definition
syncs and its items never do, a service is read through its documented API,
and a feed says why it is empty.

## Rules

- **The feed syncs, its items stay on the device.** The definition (service,
  address, query, refresh interval) is synced with the group. Each device
  fetches its own items and files them as `local` nodes, so no poll writes to
  the shared folder and no two devices fight over an item.
- **Sign-in belongs to the device.** A device signs in to a feed's service
  once. A token or password is kept in the system store (decision 2138),
  never synced and never in Firefox's login store.
- **A service is read through its documented API.** A web page's HTML is
  never parsed for items: a site redesign would empty the feed.
- **A failed fetch changes nothing.** Only a fetch that succeeds adds,
  removes or reorders items.
- **The user's choice of host is theirs.** A feed contacts the host the user
  named. CONTRIBUTING.md rule 11 governs what Sval contacts on its own, and a
  feed is not that.

## 1. The model

### 1.1 The feed is a group

A feed is a group node with a fifth fact group, `source`:

```json
{ "kind": "group",
  "content":    { "name": "Review requests" },
  "source":     { "service": "github", "host": "github.com",
                  "query": "is:pr is:open review-requested:@me",
                  "every_minutes": 30, "limit": 50 },
  "source_at":  12, "source_by": "<deviceId>" }
```

- **`source` is a fact group of its own** for the reason `appearance` is
  (browser spec §5.1): editing a feed's query on one device must not lose a
  rename made on another. It merges by `source_at` like every group.
- **A build that predates `source` keeps it** in the node's own bucket and
  shows the feed as an ordinary group of no tabs.
- **A feed is a group in every other way.** It is named, coloured, moved,
  nested and folded as one, and deleting it deletes its item nodes.

| Service | `host` | `query` |
|---|---|---|
| `rss` | the feed's host | the feed's full URL |
| `github` | `github.com`, or a GitHub Enterprise Server host | GitHub search syntax |
| `forgejo` | the instance's host | Forgejo issue search parameters |

A secret in an RSS URL (a paid newsletter's, a private GitHub Atom feed's)
travels in `query`, through the encrypted shared folder, to the user's own
devices. That is what lets the feed work on each of them.

### 1.2 The items are local tab nodes

Each item is a tab node under the feed, marked `local` (browser spec §5.7).
A shared exchange sets local nodes aside, so no other device's file deletes
or replaces one, and none reaches the shared folder.

- **Item tabs are filed tabs.** They open, close, materialize unloaded and
  read to screen readers as any tab does, because they are tabs.
- **An item's identity** is the service's: a GitHub or Forgejo issue's
  global id, an RSS `guid`, an Atom `id`, or failing those its link. The
  host stores it beside the node's Sval id.
- **A fetch updates title, second line and order** from the service on every
  success. A tab never keeps a stale title.
- **An item whose link is not http or https gets no tab.**

### 1.3 What stays on the device

Held per device, outside the tree, keyed by feed id:

- **Dismissed items.** Closing an item's tab, or dragging it out of the
  feed, dismisses the item, and later fetches skip it. An id leaves the list
  once the service stops listing the item, so the list never outgrows the
  feed. A fetch that returns no items prunes nothing, since an expired
  sign-in can look like an empty list. This is the service's state, held to
  read it correctly: no item of Sval's is deleted and held back.
- **Opened items,** for the unread dot.
- **Status:** OK, signed out, can't connect, or service error, with the time
  of the last success.
- **Validators:** each feed's last `ETag` and `Last-Modified`.

Dragging an item out of its feed makes it an ordinary tab: the `local` mark
clears and the tab syncs. A tab can't be dropped into a feed: the service
decides what is in it.

## 2. Services

### 2.1 RSS and Atom

- **Formats:** RSS 2.0, RSS 1.0 (RDF) and Atom, parsed with `DOMParser` as
  `text/xml`. Gecko has no feed parser since Firefox 64. Item text is read as
  text and never rendered as markup.
- **Sign-in, any of:**
  1. None.
  2. A secret in the URL, which needs nothing more.
  3. The Workspace's cookies (§3).
  4. HTTP Basic. A 401 marks the feed signed out; Sign In asks for a user
     name and password and keeps them in the system store.
- **Options:** the URL, the refresh interval, and the most items shown.

### 2.2 GitHub

- **The query is GitHub search syntax**, read through the REST search API.
  Presets fill it: My Pull Requests (`is:pr is:open author:@me`), Review
  Requests (`is:pr is:open review-requested:@me`), Assigned to Me
  (`is:open assignee:@me`) and Mentions (`is:open mentions:@me`). `is:open`
  is what makes a merged or closed item leave the feed.
- **Sign-in is GitHub's OAuth device flow.** Sval shows a code and opens
  `github.com/login/device` in the feed's Workspace; the user approves, and
  the token goes to the system store. The flow sends Sval's OAuth app's
  client ID and no secret. Sval registers that app and enables the device
  flow on it.
- **A token the user pastes** is the other way in: for GitHub Enterprise
  Server, where Sval's app does not exist, and for a user who scopes a
  fine-grained token themselves.
- **A 401 or a revoked token** marks the feed signed out; Sign In runs the
  device flow again.
- **Second line:** `owner/repo #number`, then the author.

### 2.3 Forgejo

- **The query is `GET /api/v1/repos/issues/search`**, with `type`
  (`pulls` or `issues`), `state=open`, and `created`, `assigned`,
  `mentioned` or `review_requested` from the presets.
- **Sign-in is an access token.** Forgejo's API takes no session cookie
  (`buildAuthGroup` in `routers/api/shared/middleware.go`), its OAuth
  provider has no device flow, and every instance needs its own app
  registration. Sign In opens one dialog: the token field, a line saying
  which scopes it needs (`read:issue`, `read:repository`), and a button that
  opens `<host>/user/settings/applications` in the feed's Workspace.
- **Native sign-in is upstream work.** Forgejo's built-in OAuth apps
  (`BuiltinApplications` in `models/auth/oauth2.go`) are public clients with
  a `127.0.0.1` redirect. With Sval among them, Sval runs the
  authorization-code flow with PKCE and catches the redirect in its own tab.
  Only an instance on a release that carries it, with the default app list,
  offers it, so the token stays.
- **Second line:** `owner/repo #number`, then the author.

### 2.4 Not in the first release

**Jira.** Jira Cloud's OAuth 2.0 needs a client secret, and its API tokens
sign in with Basic auth; Data Center takes personal access tokens. It waits.

## 3. Fetching

- **Each device fetches its own feeds, only while Sval runs,** in every
  Workspace it holds, shown or not. Items in a Workspace not on screen are
  nodes, which cost nothing.
- **A feed fetches** at startup, every `every_minutes` (30 by default), when
  the computer wakes or the network returns, and on Refresh.
- **A request carries the cookies of the feed's Workspace:** its own jar if
  the Workspace is isolated (browser spec §10.1), else the default jar. A
  token or password, where the service needs one, goes in its header.
- **Requests are conditional** (`If-None-Match`, `If-Modified-Since`). A 304
  is a success that changes nothing.
- **A service that asks for a pause gets it:** `Retry-After`, or GitHub's
  rate-limit reset. The feed shows "Can't connect" until then.
- **A response over 5 MB is refused,** and at most `limit` items are kept,
  newest first by the service's update time.

## 4. The panel

- **A feed is made in New group**, the dialog a group and a Workspace
  share. Its first control is Group or Satellite Feed, the segmented `sval-choice`
  History uses for History and Archived Tabs. Group is chosen when the
  dialog opens. Satellite Feed changes the title to New Satellite Feed. Name
  and Emoji are the first row under the switch in both, and Color is the
  last section in both. A Satellite Feed puts its service (RSS, GitHub or
  Forgejo, on the same control) and the service's fields between them: an
  RSS URL; a GitHub preset or query with Sign in with GitHub; a Forgejo
  host, preset or query and token. Create waits until the feed can fetch.
- **The Color section gets shorter** in every dialog that has it. It sits in
  a well of its own, with no visible heading or colour name: the well is a
  group labelled Color for assistive technology, and each swatch keeps its
  name. The wheel,
  Gradient and Shade show only while the Custom swatch is chosen. A
  Workspace's Transparency becomes a row of its own under the swatches,
  always shown and drawn over a checkerboard, and applies to any colour: a
  preset stays chosen at any transparency. Where the window can't show what
  is behind it, the row stays, turned off.
- **The dialog opens on Satellite Feed** when the current page advertises a feed
  (`<link rel="alternate" type="application/rss+xml">` or Atom's), or is a
  GitHub or Forgejo page, with that service and address filled in.
- **The name fills itself** from the feed's title or the chosen preset,
  until the user types one.
- **Edit… on a feed** opens the same dialog, titled Edit Satellite Feed, with Satellite Feed
  and its service fixed, and adds Refresh every. A group of tabs never becomes a feed
  and a feed never becomes a group of tabs, so nothing decides what happens
  to tabs already in a group.
- **A feed's row** is a group row. With no emoji chosen, the service's icon
  takes the emoji's place. A chosen emoji shows as on any group.
- **A status icon** on the row says signed out, can't connect, or service
  error. Clicking it opens the feed, whose status line holds the one fix:
  Sign In, or Try Again.
- **An unread dot** marks an item tab not yet opened on this device.
- **The row menu adds** Refresh. Edit… and Delete group… are the group's
  own.

The dialog's Group and Satellite Feed switch and its feed form, and the row's new
states, are new surfaces and are drawn in the Feeds page of the design project. The menu
items follow the group row's.

## 5. Logging and privacy

Rule 10 holds: no log line carries a feed's URL, host, query, an item's
title or link, or any token. Feed ids, counts, HTTP status codes and error
names are enough.

## 6. Open questions

- **Battery Saver:** whether automatic refresh pauses while it is on.
- **The iPhone app:** whether it fetches feeds itself, under the same rules.
