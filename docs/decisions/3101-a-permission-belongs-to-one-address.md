# 3101. A permission belongs to one address, port included

**Status:** Accepted on 2026-12-08.
Specified in `docs/superpowers/specs/2026-10-22-site-page-design.md`, §4.

## Context

Gecko keeps a permission per origin: a scheme, a host and a port. A site as
Sval cuts one (`siteOf`) holds many origins. `http://127.0.0.1:8799` and
`http://127.0.0.1:8533` are two servers on one machine, and
`mail.example.com` and `docs.example.com` are two apps on one domain. A
person who blocks downloads on one of them means that one.

A page that shows a site's permissions as one list has to pick an origin
for the rows nobody has set. Any pick is wrong for a site that is reached
on another address, where the page then shows a row at its default beside
the row the person did set.

## Decision

- **A permission belongs to an address**: a host, with its port where the
  port is other than the scheme's own. Two ports of one host are two
  addresses, and so are two hosts of one site.
- **The http and https origins of one host and port are one address.** A
  choice made in Settings is written to both, as Firefox's exception lists
  write both for a host typed without a scheme. Where the two hold different
  answers, each shows as its own row.
- **Settings shows the permissions of one address at a time.** The site
  page's "Applies to" lists every address of the site, and the Permissions
  card at an address has a row for every permission of that address and no
  other.
- **For the whole site, the page lists only what its addresses hold**, each
  permission under the address that holds it. No address stands for the
  site, so no row there can be unset.
- **A surface opened from a page opens Settings at that page's address.**
- **An address is not always a scope.** A host under its site and a port
  hold choices of their own (decision 1980), so at one of them the page's
  other cards are that address's too. The site's own name and `www.` of it
  hold permissions alone, and there the page shows the other cards under a
  heading that names what they cover.

One permission per site, read by a patched `PermissionManager`, is
rejected: an Allow for the camera on a site would reach every host under
it, hosts that serve other people's pages among them, and two ports of one
host could never differ.

## Consequences

- `addressForURI` names a page's address, and the site page's `&scope=`
  takes an address.
- A prompt or the site menu still writes the page's own origin alone, so an
  address can hold one answer for http and another for https.
