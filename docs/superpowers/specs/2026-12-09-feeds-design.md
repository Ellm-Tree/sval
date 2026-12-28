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
leaves the feed. The first release reads RSS and Atom, GitHub, Forgejo and
GitLab.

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
  never synced and never in Firefox's login store. It is kept with the
  server it was entered for and sent nowhere else: a source edited on
  another device to name another server reads as signed out until the
  user signs in again, and a request that carries a token follows no
  redirect.
- **A service is read through its documented API.** A web page's HTML is
  never parsed for items: a site redesign would empty the feed.
- **A failed fetch changes nothing.** Only a fetch that succeeds adds,
  removes or reorders items.
- **The user's choice of host is theirs.** A feed contacts the host the user
  named, and the website that feed names as its own, for its icon (§4).
  CONTRIBUTING.md rule 11 governs what Sval contacts on its own, and a feed
  is not that.

## 1. The model

### 1.1 The feed is a group

A feed is a group node with a fifth fact group, `source`:

```json
{ "kind": "group",
  "content":    { "name": "Review requests" },
  "source":     { "at": 1765400000000, "by": "<deviceId>",
                  "service": "github", "host": "github.com",
                  "query": "is:pr is:open review-requested:@me",
                  "every_minutes": 30 } }
```

- **`source` is a fact group of its own** for the reason `appearance` is
  (browser spec §5.1): editing a feed's query on one device must not lose a
  rename made on another. Its stamp `at` and writer `by` sit inside it.
- **A build that predates `source` keeps it** in the node's own bucket and
  shows the feed as an ordinary group of no tabs. Such a build merges an
  unknown key whole, keeping the greater canonical bytes. `at` is the first
  key, so those bytes put the later write first, and this build merges the
  group by the same bytes: both keep the same definition. Kept as separate
  keys, the stamp and the definition would be picked apart.
- **A feed is a group in every other way.** It is named, coloured, moved,
  nested and folded as one, and deleting it deletes its item nodes.

| Service | `host` | `query` |
|---|---|---|
| `rss` | the feed's host | the feed's full URL |
| `github` | `github.com`, or a GitHub Enterprise Server host | GitHub search syntax |
| `forgejo` | the instance's host | Forgejo issue search parameters |
| `gitlab` | `gitlab.com`, or the instance's host | `type` (`issues` or `merge_requests`) and GitLab list parameters |

A secret in an RSS URL (a paid newsletter's, a private GitHub Atom feed's)
travels in `query`, through the encrypted shared folder, to the user's own
devices. That is what lets the feed work on each of them.

### 1.2 The items are local tab nodes

Each item is a tab node under the feed, marked `local` (browser spec §5.7).
A shared exchange sets local nodes aside, so no other device's file deletes
or replaces one, and none reaches the shared folder.

- **Item tabs are filed tabs.** They open, close, materialize unloaded and
  read to screen readers as any tab does, because they are tabs.
- **An item's identity** is the service's: a GitHub, Forgejo or GitLab
  issue's global id, an RSS `guid`, an Atom `id`, or failing those its
  link. The host stores it beside the node's Sval id.
- **A fetch updates title, second line and order** from the service on every
  success. A tab never keeps a stale title.
- **An item whose link is not http or https gets no tab.**

### 1.3 What stays on the device

Held per device, outside the tree, keyed by feed id:

- **Dismissed items.** Closing an item's tab dismisses the item, and later
  fetches skip it. An id leaves the list
  once the service stops listing the item, so the list never outgrows the
  feed. A fetch that returns no items prunes nothing, since an expired
  sign-in can look like an empty list. This is the service's state, held to
  read it correctly: no item of Sval's is deleted and held back.
- **Opened items,** for the unread dot. Mark as Unread, on an item's menu,
  takes an item off the list and brings back a hidden one.
- **Read items, on an RSS feed that hides them.** An item is opened once
  its tab has shown for 3 seconds, and read once the window then leaves it
  for another tab. So a post never goes while it is being read, and a post
  Firefox shows on its own, after the shown tab closes, counts as read only
  if it stays shown. A read item is dismissed as a closed one is. Whether a feed
  hides what is read is `source.hide_read`, synced with the feed and
  offered for RSS alone: a GitHub, Forgejo or GitLab item is work waiting
  on the user, which leaves the feed when the work is done. New Satellite Feed's
  toggle starts at the synced pref `browser.sval.feeds.hideRead`, off by
  default, in Settings › Tabs as "Hide RSS posts after you read them".
  Turning the toggle off hides nothing more and brings back nothing it
  hid: those come back through Show Hidden Items or Mark as Unread.
- **Show Hidden Items,** this device's choice per feed: the feed shows the
  items it dismissed while the service still lists them.
- **The feed's site:** an RSS feed's own `<link>`, which Open Website opens
  to find an item the feed no longer shows. GitHub's opens its search for
  the feed's query, Forgejo's the server's list of issues or pull
  requests, and GitLab's the server's dashboard of issues or merge
  requests.
- **Status:** OK, signed out, can't connect, or service error, with the time
  of the last success.
- **Validators:** each feed's last `ETag` and `Last-Modified`.

Open in New Tab, on an item's context menu, opens an ordinary tab at the
item's address, after the feed. Dragging an item out of the feed opens one
where it is dropped. Either way the item stays in the feed, and the new tab
syncs as any tab does. ⌘-click (Ctrl-click on Windows and Linux) selects an
item's row, as it does any row. When the user or a site takes an item's tab
to another page, the user brings the tab back to the item's page as a pin
goes back to its saved page: with a pin's refresh button, shown on the
item's row while the row is selected, or with Go to Original Page in the
item's context menu. Sval takes the tab back by itself only when the tab
unloads, as it does an unloaded pin: the tab's node takes the item's address
again, so the tab opens on the item the next time the tab loads. A tab or a
group can't be dropped into a feed, and a tab or group added while an item
is selected goes beside the feed: the service decides what is in it. A build
without Satellite Feeds shows a feed as an empty group, and a tab or group
the user puts in it there moves out to just after the feed at the feed's
next refresh, never removed: every item is a `local` tab, so anything else
in a feed is the user's.

## 2. Services

### 2.1 RSS and Atom

- **Formats:** RSS 2.0, RSS 1.0 (RDF) and Atom, parsed with `DOMParser` as
  `text/xml`. Gecko has no feed parser since Firefox 64. Item text is read as
  text and never rendered as markup.
- **Sign-in, any of:**
  1. None.
  2. A secret in the URL, which needs nothing more.
  3. The Workspace's cookies (§3).
  4. HTTP Basic. The form's optional User name and Password fields take
     it, in New Satellite Feed and in Edit, in a section at the bottom of
     the form, "User name and password", closed since most feeds ask for
     none. Edit opens it while a sign-in is saved. A 401 marks the feed signed
     out, and Sign In opens Edit on those fields. The credential stays in
     the system store, bound to the feed's origin as a token is. It is
     sent to an https feed alone, since Basic carries the password itself;
     for an http address the two fields stay turned off. While one is
     saved, Edit shows Delete saved sign-in under the fields, and Save
     deletes it.
- **Options:** the URL and the refresh interval.

### 2.2 GitHub

- **The query is GitHub search syntax**, read through the REST search API.
  Presets fill it: My Pull Requests (`is:pr is:open author:@me`), Review
  Requests (`is:pr is:open review-requested:@me`), Assigned to Me
  (`is:open assignee:@me`) and Mentions (`is:open mentions:@me`). `is:open`
  is what makes a merged or closed item leave the feed. Custom Search
  shows the Search field, blank, with a line of examples under it. It
  starts blank whenever Show or the service changes, and typing in it
  never changes Show.
- **Sign-in is a token the user pastes**, a fine-grained personal access
  token with Issues and Pull requests read-only, which goes to the system
  store. A sign-in through GitHub's device flow would need an app Sval
  registers on GitHub, and is left for later.
- **A 401 or a revoked token** marks the feed signed out; Sign In opens Edit
  Satellite Feed on its token.
- **Second line:** `owner/repo #number`, then the author.

### 2.3 Forgejo

- **The query is `GET /api/v1/repos/issues/search`**, with `state=open`
  and a preset's filters: `type=pulls` with `created` (My Pull Requests)
  or `review_requested` (Review Requests), and `assigned` (Assigned to Me)
  or `mentioned` (Mentions) with no `type`, so those two find issues and
  pull requests both, as GitHub's do. Custom Search asks for a Type, Pull
  Requests or Issues, above the words to search for, and sends them as
  `type` and `q`. Type starts on Pull Requests in a new dialog and keeps
  the user's last choice while Show or the service changes; the words
  start blank, as on GitHub.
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

### 2.4 GitLab

- **The query is `GET /api/v4/merge_requests` or `GET /api/v4/issues`**,
  chosen by the query's `type`, with `state=opened`, newest update first,
  and a `scope` from the presets: `created_by_me` (My merge requests),
  `reviews_for_me` (Review requests) or `assigned_to_me` (Assigned to me,
  issues). A scope filters by the token's own user, so no request looks the
  user up. GitLab has no filter for mentions, so it has no Mentions preset.
  Custom Search asks for a Type, Merge Requests or Issues, above the words,
  as Forgejo's does, and sends the words as `search` with `scope=all`,
  since without a scope GitLab lists only what the user made.
- **The labels say "merge requests"**, as GitLab's own UI does.
- **Sign-in is a personal access token** with the `read_api` scope, sent as
  `Authorization: Bearer`. Sign In opens the token field, a line naming the
  scope, and a button that opens
  `<host>/-/user_settings/personal_access_tokens` with the scope and name
  filled in.
- **The server** starts at `gitlab.com`. A self-managed instance is named
  there as Forgejo's is.
- **Second line:** the item's full reference (`group/project!5` for a merge
  request, `#5` for an issue), then the author.

### 2.5 Not in the first release

**Jira.** Jira Cloud's OAuth 2.0 needs a client secret, and its API tokens
sign in with Basic auth; Data Center takes personal access tokens. It waits.

## 3. Fetching

- **Each device fetches its own feeds, the iPhone app included, only while
  Sval runs,** in every Workspace it holds, shown or not. Items in a
  Workspace not on screen are nodes, which cost nothing.
- **A feed fetches** at startup, every `every_minutes` (30 by default), when
  the computer wakes or the network returns, and on Refresh. Battery Saver
  leaves this schedule alone: a refresh is one conditional request.
- **A request carries the cookies of the feed's Workspace:** its own jar if
  the Workspace is isolated (browser spec §10.1), else the default jar. A
  token or password, where the service needs one, goes in its header.
- **Requests are conditional** (`If-None-Match`, `If-Modified-Since`). A 304
  is a success that changes nothing.
- **A service that asks for a pause gets it:** `Retry-After`, or GitHub's
  rate-limit reset. The feed shows "Can't connect" until then.
- **A request has 30 seconds to finish.** One that takes longer is cancelled,
  the feed shows "Can't connect" and the schedule goes on. Refresh and Try
  Again cancel a request still running and send a new one.
- **A response over 5 MB is refused,** and at most 25 items are kept,
  newest first by the service's update time.

## 4. The panel

- **A feed is made in New group**, the dialog a group and a Workspace
  share. Its first control is Group or Satellite Feed, the segmented `sval-choice`
  History uses for History and Archived Tabs. Group is chosen when the
  dialog opens. Satellite Feed changes the title to New Satellite Feed. Name
  and Emoji are the first row under the switch for a group. A Satellite
  Feed has Name alone, since its row shows the service's glyph. Color is
  the last section in both. A Satellite Feed puts its service (RSS, GitHub,
  Forgejo or GitLab, on the same control) and the service's fields between
  them: an RSS URL; a GitHub preset or query with Sign in with GitHub; a
  Forgejo or GitLab host, preset or query and token. Create waits until
  the feed can fetch.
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
  (`<link rel="alternate" type="application/rss+xml">` or Atom's), with RSS
  chosen and the first feed's address filled in. A GitHub or Forgejo page
  opens nothing of its own: an address alone does not say a page is a
  repository.
- **The name fills itself** from the RSS address's host or the chosen
  preset's name, until the user types one. Switching back to Group keeps
  it.
- **Edit… on a feed** opens the same dialog, titled Edit Satellite Feed, with Satellite Feed
  and its service fixed, and adds Refresh every. A group of tabs never becomes a feed
  and a feed never becomes a group of tabs, so nothing decides what happens
  to tabs already in a group.
- **A feed's row** is a group row, with the service's glyph where a group
  shows its emoji. A feed has no emoji. Pointed at or focused, the glyph
  turns into Refresh, and clicking it refreshes the feed.
- **A status icon** on the row says signed out, can't connect, or service
  error. Clicking it opens the feed, whose status line says when the feed
  last updated and holds the one fix: Sign In, or Try Again. It never
  names the host, which the user already knows.
- **An item page turned away.** A GitHub, Forgejo or GitLab feed reads its
  items with a token, which the browser's session does not share. When an
  item's page answers as its service answers a browser that is not signed
  in (404 from GitHub and Forgejo, which hide a private item's existence;
  a redirect to `/users/sign_in` from GitLab), the feed's row says "Sign in
  to this website to open its items." with Sign In, which opens the
  service's sign-in page in a small window of its own, as Kagi's sign-in
  opens, in the feed's Workspace's jar, since an item's tab shows its item
  alone. The page brings the browser back to the turned-away item, as the
  service's own Sign in link does: `/login?return_to=<item address>` on
  GitHub, `/user/login?redirect_to=<item path>` on Forgejo, and on GitLab
  the item's page itself, since GitLab returns a signed-out browser to
  where it was going. The item's page loading there is the sign-in done:
  the window closes and the item's tab loads its item again. One window
  opens for each feed. The line stays on this device until an item of the
  feed opens normally. Sval reads the
  page's own response and makes no request of its own.
- **A feed with no items** says so in one muted line: "No posts" for RSS,
  "All clear" for GitHub, Forgejo and GitLab.
- **An unread dot** on the corner of an item's favicon marks an item tab not
  yet opened on this device, and the feed's row counts them in a pill where
  a group shows its tab count. An item's favicon keeps its colour while its
  tab is unloaded, since the dot alone says whether it was opened. The dot
  takes its group's colour, or the text's where no group around it has one.
- **An item with no icon of its own,** as a post nobody has opened, shows
  the icon of the feed's website, and never another item's, since a feed's
  items can each link to a different site. Each device fetches the icon
  after the feed's own fetch succeeds, and again once it is a week old: the
  website's page, then the icon it names or its `/favicon.ico`. These
  requests carry no cookies and no token. The icon stays on this device,
  with the feed's record, and goes with the feed. Until there is one, the
  item shows the page outline.
- **The row menu adds** Refresh, Show Hidden Items and Open Website. Edit…
  and Delete group… are the group's own. An item's menu adds Open in New
  Tab and Mark as Unread.
- **An RSS feed's form ends with** "Hide posts after you read them", in
  New Satellite Feed and Edit Satellite Feed.

The dialog's Group and Satellite Feed switch and its feed form, and the row's new
states, are new surfaces and are drawn in the Feeds page of the design project. The menu
items follow the group row's.

## 5. Logging and privacy

Rule 10 holds: no log line carries a feed's URL, host, query, an item's
title or link, or any token. Feed ids, counts, HTTP status codes and error
names are enough.

## 6. The iPhone app

- **The iPhone reads feeds and makes none.** It fetches and shows the
  Satellite Feeds its desktops define, with the rules above: the same
  requests, items, filing, statuses and empty lines. It offers no way to
  make a feed, and no way to change one beyond what it allows any group: the
  service, server, search and refresh interval are the desktop's to set.
- **A feed's row** shows its service's glyph in the emoji's place, its
  unread count where a group counts its tabs, and under its name the status
  with Sign In or Try Again, or "No posts" or "All clear". An item shows the
  service's second line and a dot until the item's tab has been on screen
  for 3 seconds.
- **Sign In is the one feed setting the iPhone changes:** the sign-in the
  iPhone uses itself. Its sheet holds the Access token field with the
  desktop's note and "Open the token page" for GitHub, Forgejo and GitLab,
  or User name and Password for RSS. The secret is kept in the iPhone's
  Keychain for the server it was entered for, and never syncs. A GitHub,
  Forgejo or GitLab feed with no token on the phone reads as signed out
  without a request.
- **Open the token page** opens the page as a new tab in the feed's
  Workspace and closes the sheets, as Settings' links do, so the user signs
  in to the service there, makes the token, and comes back to Sign In.
- **Reading, menus and moves follow the desktop (§1.3).** An item counts as
  opened after 3 seconds on screen, and on an RSS feed that hides read
  posts, a post opened there leaves the feed once another tab is in front. A
  feed's menu holds Refresh, Show Hidden Items and Open Website, with Move
  to… and the order items any group has, and no Edit Group or Delete Group.
  An item's menu holds Go to Original Page while its tab shows another page,
  and an item's page let go there, for memory or its media, loads the item's
  own page the next time it shows. The menu also holds Open in New Tab, Mark
  as Unread, Add to Favorites and Close Tab. Nothing is dropped or moved
  into a feed, an item is never renamed, pinned, moved or split, and
  dragging an item out opens an ordinary tab at its address there. In the
  grid, a feed's header and an item's card show what its row shows in the
  list.
- **The iPhone doesn't look for signed-out item pages.** A service's own
  page makes plain on a phone that it wants a sign-in, so the desktop's
  "Sign in to this website to open its items." line has no iPhone
  counterpart.
