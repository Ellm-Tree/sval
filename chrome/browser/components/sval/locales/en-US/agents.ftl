# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Allow
agents-ask-deny = Deny
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Remember for
agents-ask-site = Agent “{ $agent }” wants to open { $site }.
agents-ask-site-computer = Agent “{ $agent }” wants to open { $site }, a service on this device.
agents-ask-site-network = Agent “{ $agent }” wants to open { $site }, a device on your local network.
agents-ask-allow-all-sites = Allow all sites
agents-ask-downloads = Agent “{ $agent }” wants to download files from { $site }.
agents-ask-downloads-always-allow = Always allow downloads
agents-ask-downloads-always-deny = Always deny downloads
agents-ask-downloads-always-allow-site = Always allow downloads from { $site }
agents-ask-downloads-always-deny-site = Always deny downloads from { $site }
agents-ask-uploads = Agent “{ $agent }” wants to upload files from this device to { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Allow sends these files only. Always allow also lets { $agent } send { $site } files from { $folders } without asking again, as chosen below. Hidden files still ask. Now { $agent } asks to send:
agents-ask-uploads-always-allow = Always allow uploads
agents-ask-uploads-always-deny = Always deny uploads
agents-ask-uploads-always-allow-site = Always allow uploads to { $site }
agents-ask-uploads-always-deny-site = Always deny uploads to { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Always allow covers
agents-ask-uploads-folder-only = This folder only
agents-ask-uploads-subfolders = This folder and the folders inside it
agents-ask-devtools = Agent “{ $agent }” wants to use developer tools on { $site }.
agents-ask-devtools-detail = { $agent } can read the console messages and network traffic of { $site }'s pages, and run scripts on those pages. Console messages, network traffic, and scripts can all reach account details, sign-in codes, or what you type. { -brand-short-name } remembers your answer. You can change your answer in Settings › Agents.
agents-ask-devtools-detail-site = { $agent } can read the console messages and network traffic of { $site }'s pages, and run scripts on those pages. Console messages, network traffic, and scripts can all reach account details, sign-in codes, or what you type. { -brand-short-name } remembers your answer for { $site }. You can change your answer in Settings › Agents.
agents-ask-markup = Agent “{ $agent }” wants to read and add Markup Notes on { $site }.
agents-ask-remove-notes = Agent “{ $agent }” wants to remove Markup Notes it didn't add.
agents-ask-remembered = { -brand-short-name } remembers your answer. You can change your answer in Settings › Agents.
agents-ask-remembered-site = { -brand-short-name } remembers your answer for { $site }. You can change your answer in Settings › Agents.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } blocked a replaced file
       *[other] { -brand-short-name } blocked replaced files
    }
agents-files-replaced =
    { $count ->
        [one] Agent “{ $agent }” asked to upload { $files } to { $site }. Another file replaced { $files } after { -brand-short-name } checked the upload, so { -brand-short-name } blocked the replacement.
       *[other] Agent “{ $agent }” asked to upload { $files } to { $site }. Other files replaced { $files } after { -brand-short-name } checked the upload, so { -brand-short-name } blocked the replacements.
    }
agents-files-replaced-settings = Agent settings
agents-files-replaced-dismiss = Dismiss

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agent “{ $agent }” wants to open an app from { $site }.
agents-ask-app-detail-named = { $site } asks to open a { $scheme } link with { $app }. Allow opens this link only:
agents-ask-app-detail = { $site } asks to open a { $scheme } link in another app. Allow opens this link only:
agents-ask-app-always-allow = Always allow { $scheme } links
agents-ask-app-always-deny = Always deny { $scheme } links
agents-ask-app-always-allow-site = Always allow { $scheme } links from { $site }
agents-ask-app-always-deny-site = Always deny { $scheme } links from { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] { $site } offers { $count } tool to agent “{ $agent }”: { $tools }. Let { $agent } see and use the tool?
       *[other] { $site } offers { $count } tools to agent “{ $agent }”: { $tools }. Let { $agent } see and use the tools?
    }
agents-ask-tools-more = { $site } offers { $count } tools to agent “{ $agent }”: { $tools } and { $more } more. Let { $agent } see and use the tools?
agents-ask-tools-detail = { $site } wrote these tools and their descriptions. { -brand-short-name } still asks before a tool sends anything your settings for { $site } ask about.
agents-ask-tool-call = Agent “{ $agent }” wants to use { $site }'s tool “{ $tool }”.
agents-ask-tool-call-detail = { $site }'s own code runs this tool, and the tool can do anything your account on { $site } can do. { $site } describes the tool as: { $description }
agents-ask-tool-call-detail-undescribed = { $site }'s own code runs this tool, and the tool can do anything your account on { $site } can do. { $site } describes the tool as: (no description)
agents-ask-tool-call-sends = The tool would send: { $sent }
agents-ask-tool-always-allow = Always allow “{ $tool }”
agents-ask-tool-always-allow-site = Always allow “{ $tool }” on { $site }
agents-ask-tools-always-deny = Always deny this site's tools
agents-ask-tools-always-deny-site = Always deny { $site }'s tools

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agent “{ $agent }” is about to send:
agents-ask-writes-detail = Clicking or typing in the page sent these requests. Allow them?
agents-ask-writes-detail-late = A page the agent clicked or typed in sent these requests after the agent was done. Allow them?
# The last line of the list of requests.
agents-ask-writes-more = and { $count } more
agents-ask-writes-always-allow = Always allow writes
agents-ask-writes-always-deny = Always deny writes
agents-ask-writes-always-allow-sites = Always allow writes on { $sites }
agents-ask-writes-always-deny-sites = Always deny writes on { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Pair agent “{ $agent }” with { -brand-short-name }?
agents-pair-detail = The agent gets a separate window and Workspace, and can browse in the Workspace while you watch.
agents-pair-again = “{ $agent }” was paired before. Workspaces and permissions are kept from previous sessions.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isolated
agents-pair-asked-isolated = { $agent } asked for an isolated Workspace. The agent starts signed out of every site.
agents-pair-asked-shared = { $agent } asked for a shared Workspace. The agent can use your sign-ins on every site.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Let the agent use my sign-ins instead
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isolate the Workspace instead, so the agent starts signed out
agents-pair-deny = Deny
agents-pair-allow = Pair

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Task: { $task }
agents-pair-fact-client = Client: { $client }
agents-pair-fact-dir = Launched in: { $dir }
agents-pair-fact-started = Started: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } is controlling this Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } is controlling this Workspace.
agents-overlay-stopped = You stopped { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = You stopped { $agent }. The agent can't act until you press Resume.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } is waiting for you: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = This page wants you to confirm you're human. Take control to do it.
agents-overlay-take = Take control
agents-overlay-take-tooltip = Pause the agent and use this Workspace yourself. Give the Workspace back to the agent when you're done.
agents-overlay-stop = Stop agent
agents-overlay-stop-label = Stop { $agent }
agents-overlay-stop-tooltip = Stop the agent and end what it's doing. The agent can't act again until you press Resume.
agents-overlay-resume = Resume
agents-overlay-resume-label = Resume { $agent }
agents-overlay-resume-tooltip = Let the agent act in this Workspace again.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Be polite: at most { $rate } action a second on each site
       *[other] Be polite: at most { $rate } actions a second on each site
    }
agents-bar-you-control = You control this Workspace.
agents-bar-give-back = Give Workspace back to { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = You control this Workspace. Give Workspace back to { $agent } is above the page.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Clicking
agents-did-click = Clicked
agents-doing-type = Typing
agents-did-type = Typed
agents-doing-fill-form = Filling in a form
agents-did-fill-form = Filled in a form
agents-doing-select-option = Choosing an option
agents-did-select-option = Chose an option
agents-doing-press-keys = Pressing keys
agents-did-press-keys = Pressed keys
agents-doing-scroll = Scrolling
agents-did-scroll = Scrolled
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Answering the page
agents-did-answer-dialog = Answered a dialog
agents-doing-upload = Uploading a file
agents-did-upload = Uploaded a file
agents-doing-read-notes = Reading Markup Notes
agents-did-read-notes = Finished reading Markup Notes
agents-doing-add-note = Adding a Markup Note
agents-did-add-note = Added a Markup Note
agents-doing-reply-note = Replying to a Markup Note
agents-did-reply-note = Replied to a Markup Note
agents-doing-remove-note = Removing a Markup Note
agents-did-remove-note = Removed a Markup Note
agents-doing-list-requests = Reading network requests
agents-did-list-requests = Finished reading network requests
agents-doing-read-request = Reading a network request
agents-did-read-request = Finished reading a network request
agents-doing-read-page = Reading the page
agents-did-read-page = Finished reading the page
# The agent takes a screenshot.
agents-doing-screenshot = Looking at the page
agents-did-screenshot = Looked at the page
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Reading a page
agents-did-read-new-page = Read a page
agents-doing-wait = Waiting for the page
agents-did-wait = Waited for the page
agents-doing-read-console = Reading the console
agents-did-read-console = Finished reading the console
agents-doing-run-script = Running a script
agents-did-run-script = Ran a script
agents-doing-read-styles = Reading styles
agents-did-read-styles = Finished reading styles
agents-doing-open-tab = Opening a tab
agents-did-open-tab = Opened a tab
agents-doing-navigate = Going to a page
agents-did-navigate = Went to a page
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Agent access
agents-access-switch = Let AI agents use { -brand-short-name }
agents-status-off = No AI agent can connect to { -brand-short-name }.
agents-status-on = On.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] On. { $count } agent paired.
       *[other] On. { $count } agents paired.
    }
agents-status-on-none = On. No agents paired yet.
agents-problem = Agent access couldn't start.
agents-problem-file = Agent access couldn't start: { -brand-short-name } can't read its list of paired agents.
agents-problem-directory = Agent access couldn't start: { -brand-short-name } can't make its agents folder private.
agents-page-tools-switch = Let sites offer tools to agents
agents-page-tools-description = A site can offer AI agents actions such as search or add to cart.
agents-page-tools-description-off = A site can offer AI agents actions such as search or add to cart. Turn on agent access to change this setting.
agents-tailnet-switch = Let AI agents on your tailnet use { -brand-short-name }
agents-tailnet-switch-off = Turn on agent access to change this setting.
agents-tailnet-switch-off-kept = { -brand-short-name } keeps your Tailscale sign-in and settings. Turn on agent access to change this setting.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limits for every agent
agents-polite-rate-label = Speed limit for polite agents
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = While Be polite is checked on an agent's overlay, the agent takes at most this many actions per second on one site.
agents-polite-rate-error = Enter a whole number from 1 to 100.
agents-wait-label = How long agents wait for your answer
agents-wait-description = When an agent asks to do something, { -brand-short-name } shows a prompt and the agent waits this long for your answer.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minute
       *[other] { $count } minutes
    }
agents-wait-hours =
    { $count ->
        [one] { $count } hour
       *[other] { $count } hours
    }
agents-retention-label = Delete unused agent Workspaces
agents-retention-description = When no session has used an agent's Workspace for this long, { -brand-short-name } deletes the Workspace and the tabs in the Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] After { $count } day
       *[other] After { $count } days
    }
agents-retention-never = Never
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Let WebDriver use your Workspaces' cookies
agents-webdriver-cookies-description = { -brand-short-name } gives the tabs WebDriver opens a separate Workspace with separate cookies. With this setting on, WebDriver scripts get your sign-ins.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Not connected.
agents-client-connected = Connected.
agents-client-changed = This app has a { -brand-short-name } entry you changed. Connect replaces the entry.
agents-client-moved = This app points to a { -brand-short-name } that has moved. Connect updates the app's entry.
agents-client-broken = This app points to a { -brand-short-name } that isn't on this device. Fix points the app to this { -brand-short-name }.
agents-client-missing = Not found on this device.
agents-client-unreadable = { -brand-short-name } can't read this app's settings, so it leaves them as they are.
agents-client-connect = Connect
agents-client-connect-label = Connect { $app }
agents-client-disconnect = Disconnect
agents-client-disconnect-label = Disconnect { $app }
agents-client-fix = Fix
agents-client-fix-label = Fix { $app }
agents-client-not-changed = { -brand-short-name } couldn't change { $app }'s settings. Use the path or JSON below to add { -brand-short-name } by hand.
agents-client-claude-code-connected = Claude Code is connected. Start a new Claude Code session to use { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code is disconnected. Start a new Claude Code session to stop it from using { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop is connected. Quit and reopen Claude Desktop to use { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop is disconnected. Quit and reopen Claude Desktop to stop it from using { -brand-short-name }.
agents-client-chatgpt-connected = The ChatGPT desktop app and Codex are connected. Restart the ChatGPT app or Codex to use { -brand-short-name }.
agents-client-chatgpt-disconnected = The ChatGPT desktop app and Codex are disconnected. Restart the ChatGPT app and Codex to stop both from using { -brand-short-name }.
agents-client-cursor-connected = Cursor is connected. Restart Cursor to use { -brand-short-name }.
agents-client-cursor-disconnected = Cursor is disconnected. Restart Cursor to stop it from using { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe is connected. Start a new Vibe session to use { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe is disconnected. Start a new Vibe session to stop it from using { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME brings every new window to the front, so when an AI app starts { -brand-short-name }, { -brand-short-name } opens over the window you're in. To keep { -brand-short-name } behind the window you're in, run { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Copied
agents-copy-failed = Couldn't copy. The text is selected.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = No agents paired yet
agents-list-empty-body = Agents you pair show in this list.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] This agent has no site rules.
        [one] This agent has { $count } site rule.
       *[other] This agent has { $count } site rules.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    On other sites, Open pages is { $open ->
        [allow] Allow
        [deny] Deny
       *[ask] Ask
    } and Make changes is { $changes ->
        [allow] Allow
        [deny] Deny
       *[ask] Ask
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    On other sites, Open pages is { $open ->
        [allow] Allow
        [deny] Deny
       *[ask] Ask
    }, Make changes is { $changes ->
        [allow] Allow
        [deny] Deny
       *[ask] Ask
    }, and Site tools is { $tools ->
        [off] Off
        [on] On
       *[ask] Ask
    }.
# A link to the agent's page.
agents-row-permissions = Permissions
agents-row-permissions-label = Permissions for { $agent }
agents-row-unpair = Unpair
agents-row-unpair-label = Unpair { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agents
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Settings
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Permissions
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Unpair
agents-page-unpair-note = Unpairing disconnects the agent and deletes its permissions.
agents-page-unpair = Unpair { $agent }
agents-unpair-title = Unpair { $agent }?
agents-unpair-body = { $agent } disconnects now, and { -brand-short-name } deletes the agent's permissions. To use { -brand-short-name } again, the agent has to pair again.
agents-unpair-ok = Unpair
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Also delete this agent's Workspace and the Workspace's tabs
       *[other] Also delete this agent's { $count } Workspaces and the Workspaces' tabs
    }
agents-unpaired = Unpaired { $agent }. The agent's connection is closed.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Untitled Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Ask
agents-setting-allow = Allow
agents-setting-deny = Deny
agents-every-site = Every site
agents-every-site-note = A site with its own rule below follows that rule for each setting the rule changes.
agents-open-name = Open pages
agents-open-every-label = Open pages on every site
agents-open-every-ask = { -brand-short-name } asks you the first time the agent opens a site, and your answer becomes that site's own rule.
agents-open-every-allow = The agent opens and reads a site's pages without asking, except a service on this device or another device on your local network.
agents-open-every-deny = The agent can't open a site that has no rule of its own.
agents-changes-name = Make changes
agents-changes-every-label = Make changes on every site
agents-changes-every-ask = { -brand-short-name } asks you before the agent submits a form or makes another change on a site.
agents-changes-every-allow = The agent submits forms and makes other changes on a site without asking.
agents-changes-every-deny = The agent can't submit forms or make other changes on a site.
agents-tools-heading = Site tools
agents-tools-label = Site tools for this agent
agents-tools-off = Off
agents-tools-ask = Ask
agents-tools-on = On
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Off: This agent never sees any site's tools. { -brand-short-name } keeps this agent's per-site settings and remembered tools.
agents-tools-ask-note = Ask: { -brand-short-name } asks you before every tool call this agent makes. A site's own rule below can allow or block that site's tools.
agents-tools-on-note = On: Tool calls follow the site's access level. Remembered tools run without asking. A site's own rule below can allow or block that site's tools.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Turn on “Let sites offer tools to agents” so this agent can use the tools that sites offer.
agents-tools-hint-go = Go to Settings › Agents
agents-notes-heading = Markup Notes
agents-notes-remove-label = Remove notes the agent didn't add
agents-notes-remove-what = Whether the agent can remove notes that you, other people, or other agents added.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Sites with their own rules
agents-rules-add = Add site
agents-rules-empty-title = No site rules yet
agents-rules-empty-body = Your answers to { -brand-short-name }'s prompts appear here as rules.
agents-rules-search = Find a site rule
# The name of the choice of which rules the list shows.
agents-rules-filter = Show
agents-rules-filter-all = All rules
agents-rules-filter-open-allowed = Open pages allowed
agents-rules-filter-open-denied = Open pages denied
agents-rules-filter-changes-allowed = Make changes allowed
agents-rules-filter-changes-denied = Make changes denied
agents-rules-filter-files = With a file, developer tools, or app rule
agents-rules-filter-tools = Site tools allowed
#   $query (String) - What the user typed in the search.
agents-rules-no-match = No rules match “{ $query }”.
agents-rules-none-of-kind = No rules of this kind.
agents-rules-clear = Clear
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Show { $count } more
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Just added
# Opens a rule's settings.
agents-rule-change = Change rule
agents-rule-label = Rule for { $site }
agents-rule-remove = Remove rule
agents-rule-remove-label = Remove rule for { $site }
agents-rule-removed = Removed the rule for { $site }. The default applies there now.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Removed the rule for { $site }. The rule for { $parent } applies there now.
agents-not-saved = { -brand-short-name } couldn't save that change.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = The agent can { $can }.
agents-rule-summary-cannot = The agent can't { $cannot }.
agents-rule-summary-both = The agent can { $can }, and can't { $cannot }.
agents-rule-can-open = open the site's pages
agents-rule-cannot-open = open the site's pages
agents-rule-can-changes = make changes
agents-rule-cannot-changes = make changes
agents-rule-can-download = download files
agents-rule-cannot-download = download files
agents-rule-can-upload =
    { $count ->
        [one] upload from { $count } folder
       *[other] upload from { $count } folders
    }
agents-rule-cannot-upload = upload files
agents-rule-can-devtools = use developer tools
agents-rule-cannot-devtools = use developer tools
agents-rule-can-markup = use Markup Notes
agents-rule-cannot-markup = use Markup Notes
agents-rule-can-apps =
    { $count ->
        [one] open { $count } other app
       *[other] open { $count } other apps
    }
agents-rule-cannot-apps =
    { $count ->
        [one] open { $count } other app
       *[other] open { $count } other apps
    }
agents-rule-cannot-any-app = open other apps
agents-rule-can-tools = use the site's tools
agents-rule-cannot-tools = use the site's tools
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } remembers { $count } of the site's tools.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Same as every site ({ $answer ->
        [allow] Allow
        [deny] Deny
       *[ask] Ask
    })
agents-rule-open-what = Whether the agent can open and read the site's pages.
agents-rule-open-label = Open pages on { $site }
agents-rule-changes-what = Whether the agent can submit forms and make other changes on the site.
agents-rule-changes-label = Make changes on { $site }
agents-rule-downloads-name = Downloads
agents-rule-downloads-what = Whether the agent can save files from the site to this device.
agents-rule-downloads-label = Downloads on { $site }
agents-rule-uploads-name = Uploads
agents-rule-uploads-what = Whether the agent can send files from this device to the site.
agents-rule-uploads-label = Uploads on { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Allow from { $count } folder
       *[other] Allow from { $count } folders
    }
agents-rule-devtools-name = Developer tools
agents-rule-devtools-what = Whether the agent can read the console messages and network traffic of the site's pages, and run scripts on those pages.
agents-rule-devtools-label = Developer tools on { $site }
agents-rule-markup-name = Markup Notes
agents-rule-markup-what = Whether the agent can read the notes on the site's pages, add notes and replies, check off to-dos, and remove the agent's own notes.
agents-rule-markup-label = Markup Notes on { $site }
agents-rule-apps-name = Apps
agents-rule-apps-what = Whether the agent can open links from the site in another app, such as Zoom.
agents-rule-apps-label = Apps on { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } app
       *[other] { $count } apps
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $scheme } links from { $site }
agents-rule-tools-name = Site tools
agents-rule-tools-what = Whether the agent can use the tools the site offers to agents.
agents-rule-tools-label = Site tools on { $site }
agents-rule-tools-allowed = Allowed
agents-rule-tools-blocked = Blocked
agents-rule-tools-cannot-open = The agent can't open { $site }, so { $site } can't offer the agent tools.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Blocked tools on { $site }. Forgot { $count } remembered tool.
       *[other] Blocked tools on { $site }. Forgot { $count } remembered tools.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Forgot { $count } remembered tool on { $site }.
       *[other] Forgot { $count } remembered tools on { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Remembered tools
agents-remembered-label = Remembered tools on { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = None yet. { -brand-short-name } remembers a tool when you choose Always allow in its prompt. The prompt appears while this agent's Site tools setting is On.
agents-remembered-only-on = { -brand-short-name } uses remembered tools only while this agent's Site tools setting is On.
agents-remembered-remove-label = Remove { $tool } from { $site }
agents-remembered-forgot = Forgot { $tool } on { $site }. { -brand-short-name } asks next time.
agents-upload-folders-title = Upload folders
agents-upload-folders-label = Upload folders on { $site }
agents-upload-folder-remove-label = Remove { $path } from { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = and folders inside
agents-upload-folder-only = this folder only
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = This folder only
agents-upload-folder-narrow-label = Allow only files directly in { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Site or address
agents-add-name = Add a site rule
agents-add-error = Enter a site like ebay.co.uk, or paste an address.
agents-add-open-label = Open pages on the new site
agents-add-open-allow = Open pages: Allow
agents-add-open-deny = Open pages: Deny
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Applies to
agents-add-scope-site = Whole site
agents-add-empty = Type a site, or paste an address from the agent's tab.
agents-add-exists = { $name } already has a rule.
agents-add-show-rule = Show the rule
agents-add-covers-host = The rule covers { $name } and every address under it.
agents-add-covers-suffix = The rule covers only { $site }. Each site under { $site }, like example.{ $site }, has its own rules.
agents-add-covers-site = The rule covers { $site } and every address under it.
agents-add-covers-site-example = The rule covers { $site } and every address under it, like www.{ $site }.
agents-add-covers-site-unless = The rule covers { $site } and every address under it, unless an address has its own rule.
agents-add-covers-site-example-unless = The rule covers { $site } and every address under it, like www.{ $site }, unless an address has its own rule.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } is part of { $site }.
agents-added = Added { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = On. Connected to { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = On. Connected to { $tailnet } as { $login }.
agents-tailnet-connecting = Connecting to your tailnet…
agents-tailnet-failed = { -brand-short-name }'s Tailscale helper couldn't connect to your tailnet.
agents-tailnet-sign-in = Sign In to Tailscale
agents-tailnet-sign-in-key = Sign In with an Auth Key File…
agents-tailnet-sign-in-failed = { -brand-short-name } couldn't get a sign-in link from Tailscale. Try again.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Choose a Tailscale auth key file
agents-tailnet-key-failed = { -brand-short-name } couldn't sign in with the auth key. Try again.
agents-tailnet-turn-on-failed = Agent access through Tailscale couldn't turn on. Check that this device lets { -brand-short-name }'s Tailscale helper start when you log in, then try again.
agents-tailnet-turn-off-failed = { -brand-short-name } couldn't turn off agent access through Tailscale completely. Try again.
agents-tailnet-off-title = Turn off agent access through Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } leaves your tailnet and erases the sign-in and every setting in Tailscale details: who can connect, what agents can do on sites, the sites in Advanced, and the apps that have connected.
agents-tailnet-off-ok = Turn Off and Erase
agents-tailnet-helper-note = { -brand-short-name }'s Tailscale helper keeps agent access through Tailscale on after you quit { -brand-short-name } and starts again when you log in to this device.
agents-tailnet-save-failed = { -brand-short-name } couldn't save the change. Try again.
agents-tailnet-list-not-sent = { -brand-short-name } saved the change, but { -brand-short-name }'s Tailscale helper didn't get the new list of who can connect. Try again.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agents on your tailnet can reach { -brand-short-name } at this address:
agents-tailnet-address-label = { -brand-short-name }'s tailnet address
agents-tailnet-address-copy-label = Copy { -brand-short-name }'s tailnet address
agents-tailnet-copy = Copy
agents-tailnet-apps-setup = Setup instructions for AI apps
agents-tailnet-app-claude-code-note = Run this command in a terminal.
agents-tailnet-app-cursor-note = Add this to Cursor's mcp.json file.
agents-tailnet-app-codex-note = Add this to Codex's config.toml file.
# Stands where an app's name would.
agents-tailnet-app-other = Other apps
agents-tailnet-app-other-note = In an app that runs only local MCP servers, add a server that runs this command.
agents-tailnet-config-label = Configuration for { $app }
agents-tailnet-config-copy-label = Copy Configuration for { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Who can connect
agents-tailnet-who-people = Devices of these people
agents-tailnet-who-devices = Plus these devices
agents-tailnet-who-select-all = Select All
agents-tailnet-who-select-none = None
agents-tailnet-who-you = You
agents-tailnet-who-you-login = You ({ $login })
agents-tailnet-who-tag = Devices tagged { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Devices tagged { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = None
agents-tailnet-picked-none-added = None added
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } person
       *[other] { $count } people
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
       *[other] { $count } tags
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } device
       *[other] { $count } devices
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } and { $second }
agents-tailnet-picked-three = { $first }, { $second }, and { $third }
agents-tailnet-tag-warning = Any device with this tag can connect, including devices added later.
agents-tailnet-user-warning = This person's devices get the same access as your devices.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = What agents can do on sites
agents-tailnet-access-full = Read and act
agents-tailnet-access-full-description = Agents can open any site you haven't blocked, and click, type, and send forms.
agents-tailnet-access-read-only = Only read
agents-tailnet-access-read-only-description = Agents can open any site you haven't blocked and read the site's pages, but never click, type, or send forms.
agents-tailnet-downloads-switch = Agents can download files
agents-tailnet-uploads-switch = Agents can upload files from a selected folder
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Choose the folder agents can upload files from
agents-tailnet-uploads-folder = Agents can upload files from { $folder }.
agents-tailnet-devtools-switch = Agents can use developer tools
agents-tailnet-isolated-switch = Agents work in an Isolated Workspace
agents-tailnet-isolated-note = An Isolated Workspace has its own sign-ins and cookies, so agents can't use yours.
agents-tailnet-combination-warning = Agents act on sites with your sign-ins, so any page an agent reads could trick the agent into doing things in your accounts while nobody is watching.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Sites agents can use
agents-tailnet-sites-use-empty = Agents follow the settings above on every site. Add a site to give the site settings of its own.
agents-tailnet-sites-local-note = To let agents reach a device on your local network, add the device's address, such as 192.168.1.7.
agents-tailnet-sites-blocked-heading = Sites agents can't open
agents-tailnet-sites-blocked-empty = No site is blocked.
agents-tailnet-sites-add = Add Site…
agents-tailnet-sites-edit = Edit…
agents-tailnet-sites-edit-label = Edit { $site }
agents-tailnet-sites-remove = Remove
agents-tailnet-sites-remove-label = Remove { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agents can { $allowed }.
agents-tailnet-site-summary-none = { $level }. No downloads, uploads, or developer tools.
agents-tailnet-site-can-download = download files
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = upload files from { $folder }
agents-tailnet-site-can-devtools = use developer tools on the site
agents-tailnet-dialog-use-title = Sites agents can use
agents-tailnet-dialog-blocked-title = Sites agents can't open
agents-tailnet-dialog-site = Site
agents-tailnet-dialog-site-error = Enter a site, such as example.com, or an address, such as 192.168.1.7.
agents-tailnet-dialog-access = Access
agents-tailnet-dialog-downloads = Downloads
agents-tailnet-dialog-uploads = Uploads
agents-tailnet-dialog-devtools = Developer tools
agents-tailnet-dialog-allow = Allow
agents-tailnet-dialog-deny = Deny
agents-tailnet-dialog-add = Add
agents-tailnet-dialog-save = Save
agents-tailnet-dialog-cancel = Cancel

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Apps that have connected
agents-tailnet-entries-empty = No app has connected yet.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } on { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Stop
agents-tailnet-entry-stop-label = Stop { $name }
agents-tailnet-entry-resume = Resume
agents-tailnet-entry-resume-label = Resume { $name }
agents-tailnet-entry-delete = Delete Workspaces
agents-tailnet-entry-delete-label = Delete the Workspaces of { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Delete the Workspace of { $name }?
       *[other] Delete the { $count } Workspaces of { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } deletes every tab in the Workspace too.
       *[other] { -brand-short-name } deletes every tab in the Workspaces too.
    }
agents-tailnet-delete-ok = Delete

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Connect an AI app
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Setup instructions for AI apps
# Connect is the button beside each app in the list.
agents-clients-note = Connect adds { -brand-short-name } to an app's settings, so the app can use { -brand-short-name } while agent access is on.
agents-clients-other-heading = Other apps
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = In another app that runs local MCP servers, add a server named sval that runs this file, or paste this JSON into the app's configuration.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp's path
agents-clients-copy-path = Copy
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = MCP configuration for { -brand-short-name }
agents-clients-copy-json = Copy JSON
agents-paired-heading = Paired agents
agents-paired-off = Agent access is off. Turn agent access on to see and change your paired agents. { -brand-short-name } keeps the agents' pairings and permissions.
agents-paired-loading = Loading agents…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale details
