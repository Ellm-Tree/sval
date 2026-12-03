# 0082. Settings is Sval's own page

**Status:** Accepted on 2026-12-01. Specified in
2026-09-24-sval-browser-design.md, §10.8.

## Context

The panel holds tabs and a sync indicator (spec §10.8), so settings need a
home of their own. Two settings places confuse: Firefox's settings in one tab,
Sval's workspace, sync and pairing settings in another.

Firefox's `about:preferences` draws each setting from a config
(`SettingGroupManager`) through its `setting-group` and `setting-control`
elements, routes between its categories in `preferences.js`, and styles both
with its own sheets. Adding Sval's categories into that page is rejected: a
setting is then drawn three ways (Sval's markup, Sval's configs in Firefox's
elements, Firefox's groups), a section takes a heading from each page, each
of Sval's categories needs a router of its own for its pages, and Sval's
styles fight Firefox's.

## Decision

Settings is one page of Sval's own, at `about:preferences` and
`about:settings`: Sval's `jar.mn` serves it at the chrome address Firefox's
page had, which both addresses load. Its categories and their sections are
data, and one element draws every section whose settings come from a config,
Sval's or Firefox's, in Sval's controls. The Firefox settings Sval keeps come
from Firefox's own config modules and their `Setting`s, which the page imports
and gives the globals they read from their host. A category's pages, such as
a site's, are parts of its address, opened through one mechanism. Firefox's
own Settings commands open the page, and `gotoPref` stays its entry for code
outside it.

## Consequences

Settings are one place, drawn one way, with one heading per section and one
router. The page depends on the shape of Firefox's configs and `Setting`
(`toolkit/content/preferences`), and on the globals Firefox's config modules
read from their host; a rebase that changes those changes what the page
draws, and Sval's browser tests fail on it. A control a config names that
Sval's elements don't draw, such as a reorderable list, is drawn as
Firefox's own element. Firefox's own Search category's engine choice and
Sval's search engine choice both set the default engine.
