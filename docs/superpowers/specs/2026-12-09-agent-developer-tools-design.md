# Sval — Developer Tools for Agents

**Status:** Approved, being built.
**Date:** 2026-12-09
**Author:** John Postlethwait
**Extends:** `2026-10-06-agent-control-design.md` (agent control). Its rules
hold here except where this spec says otherwise.

---

## 1. What this is

An agent building a website with the user needs what a developer opens
DevTools for. It needs to see the requests a page makes and what came back,
reload past a stale cache, run a line of JavaScript, ask why an element looks
the way it does, and try the page at a phone's width, in Dark Mode, or on a
slow connection. Sval gives agents those tools over sval-mcp, in the agent's
own tabs, behind one permission per site.

**Success looks like:** an agent edits a stylesheet on a local development
server, switches its tab's cache off, reloads, sees its change, reads the
failing API call's response body, and checks the layout at 390 pixels wide.
The user answers one question for `localhost:5173`, once.

## 2. Decisions and the reasons for them

| Decision | Reason |
|---|---|
| **One per-site permission, Developer tools, covers the console, the network and running scripts.** It replaces the console permission. | All three hand the agent what a site keeps from the page's reader: tokens, account details, what the user typed. One question per site covers what a developer opens DevTools for. Asking about each tool would ask three times about the same trust. |
| **Styles, the cache and emulation need no permission.** | Styles read what `get_page_source` already shows. The cache and emulation change how the agent's own tab loads and draws, and read nothing of the site's. |
| **Agents can run JavaScript in a page,** which agent-control §2.1 rejects and §4.4 leaves out. A script runs as an agent action, inside an action window (agent-control §5.3). | The rejection's reason is that a script's `fetch()` would bypass the write gate. Run through `gate.act`, the gate judges what a script sends, as it judges what a click sends. A site at Read only refuses the script's writes, and one at Ask before writes asks. Page tools already run the page's code this way (site tools spec). The limit that remains is the gate's own: a script that waits past the action window before sending escapes it, as a page's delayed write does. |
| **In a shared Workspace, the values of `Cookie`, `Set-Cookie`, `Authorization` and `Proxy-Authorization` come back blank.** An isolated Workspace shows them. | The shared jar holds the user's own sign-ins. The agent acts through them in the browser and never holds them to use elsewhere. A script can't read an `HttpOnly` cookie either, so the network tools keep the same line. An isolated Workspace's jar holds only what the agent signed in to. |
| **Gecko's own pieces do the work:** DevTools' `NetworkObserver` and throttling, the `BrowsingContext` fields DevTools and WebDriver BiDi set, `InspectorUtils`, and `Debugger` for evaluation. Sval builds no DevTools of its own. | Each is what Firefox's DevTools and its WebDriver BiDi server use, maintained upstream and tested there (main spec principle: use what exists). |
| **Every change a tool makes to a tab ends when the user takes control, the tab leaves the agent's Workspace, or the tab closes.** The agent can also end it. | The user who takes a tab over gets the page as it is, never offline or at a phone's width for a reason they can't see. |
| **The tools see the tab's top-level page and the requests of its frames and workers.** | Requests are matched by the tab (`browserId`), which covers its frames and dedicated workers. Scripts and styles act on the top-level document, as `get_snapshot` does. |

### 2.1 Rejected approaches

- **Exposing Gecko's WebDriver BiDi server.** It fails for the reasons
  agent-control §2.1 gives. Its pieces are used here one by one:
  `NetworkCacheManager`'s load flags, `forceOffline`, the viewport resize.
- **Hosting BiDi's modules in-process behind Sval's gate.** Each module runs
  inside a `RootMessageHandler` and its frame actors, and its events reach
  their consumer through a WebDriver session. Its data collector, which holds
  response bodies, is a private field of BiDi's network module. Hosting them
  means faking a session for a protocol built to drive every tab.
- **A hard reload in place of switching the cache off.** A hard reload
  bypasses the cache for one load, and the page's next navigation, a module
  it imports late, or a script it fetches on a click reads the stale copy
  again. A developer leaves Disable Cache on while working.
- **A permission per tool.** See §2: three questions about one trust.

## 3. The tools

| Tool | Does | Asks |
|---|---|---|
| `list_network_requests(tab, cursor?, max_requests?)` | The requests the tab's current page made, oldest first (§4) | Developer tools, if the site is undecided |
| `get_network_request(tab, request)` | One request's headers, timings and text bodies (§4) | Developer tools, if the site is undecided |
| `get_console_messages(tab, cursor?, max_messages?)` | As agent-control §4.5 | Developer tools, if the site is undecided |
| `evaluate_script(tab, expression)` | Runs JavaScript in the page and returns its value (§5) | Developer tools, if the site is undecided; write alert, if it sends writes |
| `get_css_styles(tab, ref, properties?)` | An element's matched CSS rules and computed values (§6) | |
| `set_cache(tab, enabled)` | Switches the tab's HTTP cache off or back on (§7) | |
| `emulate(tab, viewport?, color_scheme?, network?)` | Sets the tab's viewport, color scheme or network speed (§8) | |

**What leaves.** Nothing here is logged or kept outside memory (main spec
rule 10). What a tool reads goes to the agent's tool result and nowhere
else. Requests and bodies are kept in the parent process for as long as the
tab keeps its page, and go with the tab.

**Left out:** heap snapshots, the performance profiler, service workers'
own fetches, WebSocket frames, extension tools and the PWA tools. A performance trace is out of scope.

## 4. The network

**Recording.** One `NetworkObserver`, from
`devtools/shared/network-observer/`, records for every agent tab. Its
`ignoreChannelFunction` keeps a channel only when
`loadInfo.browsingContext.browserId` is an agent tab's, as DevTools'
`NetworkUtils.matchRequest` does for a tab, so no request of the user's own
tabs is read. It records a tab while the agent holds it
(`agentForLoad`), as the console's watch does, so the requests a page makes
while loading are kept for the agent to read after the load. It records
HTTP alone: the observer reads a file or data channel whole, with no limit,
and such a channel carries nothing a server sent. Whether a request's
cookie and sign-in headers are blanked is decided as it is recorded, so a
blanked value is never stored. A tab's requests go when the tab closes or
leaves the agent's Workspace, for the user's or another agent's.

**What a tab keeps.** The requests of its current top-level page, and the
navigation that loaded the page with its redirects, known by the redirect
chain each hop's load carries. A new top-level document starts a new list.
So does a page the tab shows again from the back-forward cache, or one the
user loaded while holding the tab, at the first request it makes once the
agent holds the tab, since no new document announces either. A tab keeps at most 1,000 requests, the oldest going
first. Sval keeps each text body decoded, up to 1 MiB a body and 20 MiB a
tab, and drops the oldest bodies first. A text body has a type of `text/*`,
JSON, JavaScript, XML, SVG or a form. A body over the limit is kept cut, and says so.
A binary body is described by its type and size.

**`list_network_requests`** answers, for each request: its `id`, `method`,
`url`, resource type, `status`, MIME type, size, start time, duration,
whether the cache answered, and the error that ended a failed one. Its
cursor works as the console's (agent-control §4.5): it names the page and
the last request answered, and `dropped` counts the requests after the
cursor that the tab has since dropped. A request still in flight is listed without a
status, and listed again once it ends: the cursor counts changes, so
a request that takes long never holds back the ones after it.

**`get_network_request`** adds the request's and the response's headers,
the timings Gecko gives (blocked, DNS, connect, TLS, send, wait, receive),
the request body and the response body. A body comes back in chunks of
100,000 characters, which `request_offset` and `response_offset` page
through, since a 1 MiB body would fill a whole reply frame. A request the
tab no longer keeps fails with `request_gone`.

**The header values Sval blanks** are those of §2, when the tab's
Workspace is shared as the request goes out, as the tree says
(`SvalWorkspaceJar.isIsolated`). The rule follows the Workspace, as §2
states it: an isolated tab in a shared Workspace has a jar of its own and
is still blanked. The header stays listed, with its value `""`, so the
agent knows it was sent.

**Secret fields' values are blanked too.** A snapshot never shows a
password field's value, or any other secret field's (agent-control §4.2),
and a login's post, a form's address or a page's fetch can carry one, as
can a Referer after it. An actor of its own runs in every document of an
agent's tab, frames included, in any process, whoever holds the tab. It
reports each secret field's value, in shadow roots open or closed too, as
the document starts, as the field loses focus or takes Enter, before every
form submission (`DOMFormBeforeSubmit`, which Gecko sends chrome alone, a
script's `submit()` included), as the page goes, and when the user takes
or gives back the tab. It listens on the tab's chrome event handler, which
hears composed events from shadow roots before the page does. The tab
keeps its latest 32 values in memory, with its requests. A 33rd drops the
oldest value and every request the tab keeps, counted in `dropped`, so a
request is never answered with a value Sval no longer blanks. Both tools
replace each one, as typed, URL-encoded, form-encoded and JSON-escaped,
with the mask a snapshot shows, in addresses, headers and bodies, as they
answer: a login usually leaves its page, so the value is caught before the
page goes and blanked after. A value under 4 characters is left alone,
since it would blank common text.

**Permission.** A third-party request's data is the top-level page's to
give: the Developer tools answer for the page's site covers every request
the page makes, as the write gate judges a third party's write by the
page's site (agent-control §5.2). A frame is the exception: what a frame
sends, its own load included, is left out of both tools while the agent
may not read the frame's site, as a screenshot leaves such a frame blank
(agent-control §4.1). Each request keeps its frame's site, and the tools
ask the same question a screenshot asks (`ToolCall.mayRead`) as they
answer, so a site allowed later shows what its frame sent. Each hop of a
navigation is judged by its own site the same way, so a redirect through a
site the agent may not read is left out of the page it led to.

## 5. Running a script

`evaluate_script(tab, expression)` runs `expression` in the top-level
page's global, where the page's own variables and libraries are, as the
DevTools console's input does. Evaluation goes through `Debugger`'s
`executeInGlobal`, as WebDriver BiDi's `script.evaluate` does
(`remote/shared/Realm.sys.mjs`).

- **The result** is the completion value. A promise is awaited, up to the
  action window's limit. The value comes back as JSON, read through Xrays
  as the console's arguments are, at most 256 KiB. A value JSON can't hold
  (a function, a cycle, a map) comes back described, and a node comes back
  described with its snapshot ref. A thrown exception comes back as `exception`, with its
  message and stack.
- **It is an action.** The call runs through `gate.act`, so its writes meet
  the gate (agent-control §5.3). A script that navigates meets site policy. A write the gate holds ends
  the call at once, as a page tool's does, and the result says
  `unfinished: true` with no value: the script may be awaiting the very
  request the user is deciding on.
  A script that waits past the action window before sending escapes the
  gate, as a page's delayed write does. Agent-control §5.3 lists that gap.
- **It needs the Developer tools answer for the page's site.** A script
  reads everything the console and network tools read, and also the page's
  storage, its state, and every cookie that isn't `HttpOnly`.

## 6. Styles

`get_css_styles(tab, ref, properties?)` takes an element by its snapshot
ref, from the agent's latest `get_snapshot`, and answers:

- **The rules that match it**, most specific last, from
  `InspectorUtils.getMatchingCSSRules`: each rule's selector, the selector
  that matched (`CSSStyleRule.selectorMatchesElement`), its stylesheet's
  address with the line and column (`InspectorUtils.getRuleLine`,
  `getRuleColumn`), and its declarations, one longhand each, as the CSSOM
  lists them. The element's `style` attribute
  comes last, as a rule of its own.
- **The computed values** of the properties those rules set, from
  `getComputedStyle`, or of `properties` when the agent names them.

## 7. The cache

`set_cache(tab, false)` sets the tab's top browsing context's
`defaultLoadFlags` to `LOAD_BYPASS_CACHE`, as DevTools' Disable Cache and
WebDriver BiDi's `setCacheBehavior` do
(`remote/shared/NetworkCacheManager.sys.mjs`). Every load in the tab, frames
included, then goes to the network. `set_cache(tab, true)` puts the flags
back. The cache stays off until the agent switches it back on, or one of
the events in §2 ends the change.

## 8. Emulation

`emulate` sets the tab's viewport, color scheme or network speed, and
`null` for any of them puts back the tab's own value:

- **`viewport: {width, height, device_scale_factor?}`** resizes the tab's
  `<browser>` to that size, as BiDi's `browsingContext.setViewport` does
  (`_updateNavigableViewport`), and sets `overrideDPPX` for the scale.
- **`color_scheme: "light" | "dark"`** sets the tab's
  `prefersColorSchemeOverride`. A site style's theme sets the same field,
  so one owner in `SvalSiteStyles` keeps both asks for each context and
  applies the agent's scheme while it is set, then the site style's theme,
  then the context's own value.
- **`network: "offline" | "2g" | "3g" | "4g"`.** Offline sets the tab's
  `forceOffline`, and cancels any keep-alive request the tab still sends,
  as BiDi does. Each speed applies one of DevTools' throttling profiles
  (Good 2G, Good 3G, Regular 4G / LTE) through a `NetworkObserver` for
  that tab alone, because `setThrottleData` throttles every channel an
  observer keeps. That observer throttles and records nothing: the shared
  observer of §4 still records the tab's requests.

Each lasts as §2 says, across navigations and the new top context a move
to another site makes: Gecko carries the cache flag and `forceOffline` to
that context, and Sval sets the color scheme and the scale on it again
(`browsing-context-did-set-embedder`). A page coming back from the
back-forward cache brings its own context back, which only the tab's
`<browser>` hears of (`XULFrameLoaderCreated`), so Sval puts the scheme
and the scale on it then, keeps every top context the tab shows while a
change lasts, and takes the scheme and the scale off each of them when it
ends. The cache flag is one bit of
`defaultLoadFlags`, which also carries the tab's DNS-over-HTTPS mode, so
Sval sets and clears that bit alone. A dedicated worker's `navigator.onLine`
stays true while its tab is offline, since a worker reads it from its
process, and its requests fail as the page's do. The result names what the
tab now emulates.

## 9. The permission

The policy's per-site `devtools` entry takes the values and rules the
`console` entry had (agent-control §5.2).

| Asked | Allow | Deny |
|---|---|---|
| The first time a console, network or script tool reads a page whose site has no `devtools` entry: "Agent “Claude Code” wants to use developer tools on shop.example." The detail: "Claude Code can read the console messages and network traffic of shop.example's pages, and run scripts on those pages. Console messages, network traffic, and scripts can all reach account details, sign-in codes, or what you type. Sval remembers your answer for shop.example. You can change it in Settings › Agents." With the scope menu shown, the last two sentences are "Sval remembers your answer. You can change it in Settings › Agents." | The agent uses the console, network, and script tools on every page of the site without asking. | Those calls on that site fail with `devtools_denied` without asking. |

An agent told no, or asked to wait, gets: "The user has not allowed this
agent to use developer tools on shop.example." and "Sval is asking the user
whether this agent may use developer tools on shop.example. Ask them to
answer in Sval, then call again."

Settings › Agents names the row Developer tools: "Whether the agent can read
the console messages and network traffic of the site's pages, and run
scripts on those pages." Its summary reads "use developer tools", and the
filter reads "With a file, developer tools, or app rule". Tailscale access's
every-site switch and each site's own answer (tailnet spec §5) cover
developer tools where they covered the console, and stay off by default.
The switch reads "Agents can use developer tools", and the rule list "No
downloads, uploads, or developer tools."

The docs pages change with the tools: `explanation/agents.md` says agents
can't run scripts in a page, and `reference/agents.mdx` lists the
developer console.

## 10. To verify

- That one `NetworkObserver` with response bodies on, across several agent
  tabs, adds no measurable time to page loads in the user's own tabs
  (`scripts/perf.sh`), since their channels stop at `ignoreChannelFunction`.

## 11. Testing

A browser-chrome test for each tool on a local test server: a request and
its body listed and read, a blanked header in a shared Workspace and a shown
one in an isolated one, a script's value, exception and held write, a
stylesheet's rule with its line, the cache off across a navigation, each
emulation and its end on Take control. The permission's ask, allow and deny
reuse the console's tests. `test_sval_log.js` covers the new modules.
