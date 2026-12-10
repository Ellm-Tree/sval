# 2138. A feed syncs its definition, and each device fetches its own items and signs in itself

**Status:** Accepted on 2026-12-09. Specified in
`docs/superpowers/specs/2026-12-09-feeds-design.md`, §1.

## Context

A feed is a group that fills itself with a tab for each item a service
lists: RSS and Atom, GitHub, Forgejo. Every device that shows the feed must
read the service, and the service answers with the user's own sign-in on
that device. If items were synced nodes, every refresh on every device
would write to the shared folder, and two devices polling a minute apart
would delete and recreate each other's tabs.

Some services need a secret: GitHub's OAuth token, a Forgejo access token,
an RSS feed's HTTP Basic password. Decision 0078 turns Firefox's login store
off, and decision 0083 keeps Sval's own secrets in the system store.

## Decision

- **The feed's definition syncs** as a fact group of its own, `source`, on
  the group node: service, host, query, refresh interval and item limit. A
  rename and a query edit made on two devices both survive.
- **Items are `local` tab nodes,** fetched by each device for itself. They
  never reach the shared folder.
- **Sign-in is per device.** A token or password for a feed lives in the
  system store, beside Sval's keys (decision 0083). It never syncs and never
  enters Firefox's login store.
- **A service is read through its documented API.** A web page's HTML is
  never scraped for items.
- **Each device keeps a list of the items the user dismissed,** and drops an
  id once the service stops listing it. The list mirrors the service's
  state so a closed item stays closed while the service still lists it. It
  holds back nothing of Sval's own, so the rule that a deleted item is gone
  is untouched.
- **A feed contacts the host the user named.** It is browsing the user
  asked for, and CONTRIBUTING.md rule 11 does not list it.

Scraping github.com's pages with the Workspace's cookies, as Zen does, is
rejected: the page format is not an interface, and a redesign empties the
feed with no error to show.

## Consequences

- A device signs in to each service once, as with an isolated Workspace's
  jar.
- A device with no sign-in shows the feed's status as signed out, with
  Sign In beside it.
- A feed is empty on a device until that device's first fetch succeeds.
- Forgejo signs in with a pasted access token until Forgejo ships Sval among
  its built-in OAuth apps.
