# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Open tabs
launcher-section-favorites =
    .label = Pins and Favorites
launcher-section-history =
    .label = History
launcher-section-suggestions =
    .label = Search suggestions

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Recent tabs

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Frequent sites

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Recent searches

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Calculator
launcher-section-convert =
    .label = Convert
launcher-section-date =
    .label = Date
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Search
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Recent calculations

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, in { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } Commands

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Go to { $name }
launcher-command-go-to-workspace-synonyms = workspace, switch
launcher-command-go-to-workspace-description = Show the Workspace’s tabs in this window
launcher-command-next-workspace = Next Workspace
launcher-command-next-workspace-synonyms = switch workspace, forward, space
launcher-command-next-workspace-description = Show the next Workspace in your list in this window
launcher-command-previous-workspace = Previous Workspace
launcher-command-previous-workspace-synonyms = switch workspace, back, space
launcher-command-previous-workspace-description = Show the previous Workspace in your list in this window
launcher-command-new-workspace = New Workspace
launcher-command-new-workspace-synonyms = add workspace, create workspace, space
launcher-command-new-workspace-description = Start an empty Workspace for a new set of tabs
launcher-command-rename-workspace = Rename Workspace
launcher-command-rename-workspace-synonyms = edit workspace, name, colour, color, emoji
launcher-command-rename-workspace-description = Change this Workspace’s name, color, and emoji
launcher-command-move-tab = Move this tab to…
launcher-command-move-tab-synonyms = send tab, workspace
launcher-command-move-tab-description = Send the tab you’re on to another Workspace
launcher-command-rename-tab = Rename this tab
launcher-command-rename-tab-synonyms = name, title, label
launcher-command-rename-tab-description = Give the tab a name of your own
launcher-command-remove-tab-name = Remove this tab’s name
launcher-command-remove-tab-name-synonyms = clear name, reset name, undo rename, page title, use title
launcher-command-remove-tab-name-description = Show the page’s title on the tab again
launcher-command-pin = Pin this tab
launcher-command-pin-synonyms = keep, stick
launcher-command-pin-description = Make the tab a pin above your tabs in every Workspace
launcher-command-pin-here = Pin this tab to this Workspace
launcher-command-pin-here-synonyms = keep, stick, only here, this workspace
launcher-command-pin-here-description = Make the tab a pin above your tabs in this Workspace only
launcher-command-unpin = Move this pin to Favorites
launcher-command-unpin-synonyms = unpin, remove pin, favorite
launcher-command-unpin-description = Take the pin away and keep the page in Favorites
launcher-command-add-favorite = Add to Favorites
launcher-command-add-favorite-synonyms = bookmark, star, favourite, save page
launcher-command-add-favorite-description = Save the page to your Favorites
launcher-command-manage-favorites = Manage Favorites
launcher-command-manage-favorites-synonyms = bookmarks, organize, edit favorites, library
launcher-command-manage-favorites-description = Move, rename, and delete many Favorites at once
launcher-command-copy-address = Copy address
launcher-command-copy-address-synonyms = url, link, copy link
launcher-command-copy-address-description = Put the page’s address on the clipboard
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Address copied
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Addresses copied
launcher-command-copy-clean-address = Copy clean address
launcher-command-copy-clean-address-synonyms = url, link, copy link, clean link, strip, tracking, utm
launcher-command-copy-clean-address-description = Copy the page’s address without tracking parameters
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Clean address copied
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Clean addresses copied
launcher-command-copy-markdown-link = Copy Markdown link
launcher-command-copy-markdown-link-synonyms = md, link, copy link, title
launcher-command-copy-markdown-link-description = Copy the page’s title and address as a Markdown link
launcher-command-unload-tab = Put this tab to sleep
launcher-command-unload-tab-synonyms = unload, memory, free up, suspend, discard
launcher-command-unload-tab-description = Free the tab’s memory until you go back to the tab
launcher-command-keep-tab-loaded = Keep this tab awake
launcher-command-keep-tab-loaded-synonyms = keep loaded, never sleep, stay loaded, memory, background
launcher-command-keep-tab-loaded-description = Stop { -brand-short-name } from putting the tab to sleep
launcher-command-let-tab-unload = Let this tab sleep
launcher-command-let-tab-unload-synonyms = keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = Let { -brand-short-name } put the tab to sleep to save memory
launcher-command-duplicate = Duplicate tab
launcher-command-duplicate-synonyms = copy tab, clone, tab
launcher-command-duplicate-description = Open a second copy of the page in a new tab
launcher-command-archive = Archive this tab
launcher-command-archive-synonyms = put away, idle, later
launcher-command-archive-description = Move the tab to History › Archived Tabs
launcher-command-reopen-tab = Reopen closed tab
launcher-command-reopen-tab-synonyms = undo close, restore tab, closed tab
launcher-command-reopen-tab-description = Bring back the tab you closed last
launcher-command-mute = Mute tab
launcher-command-mute-synonyms = sound, audio, silence, quiet
launcher-command-mute-description = Turn off the sound from the tab
launcher-command-unmute = Unmute tab
launcher-command-unmute-synonyms = sound, audio
launcher-command-unmute-description = Turn the tab’s sound back on
launcher-command-reader-view = Reader view
launcher-command-reader-view-synonyms = reading, article, read
launcher-command-reader-view-description = Show the article without the rest of the site around it
launcher-command-split-with = Split with…
launcher-command-split-with-synonyms = tile, side by side, pane, split view
launcher-command-split-with-description = Show the tab next to another tab in a Split
launcher-command-close-split = Close Split
launcher-command-close-split-synonyms = separate, unsplit, end split
launcher-command-close-split-description = Separate the Split into single tabs
launcher-command-swap-panes = Swap panes
launcher-command-swap-panes-synonyms = reverse, flip, split
launcher-command-swap-panes-description = Switch the sides the Split’s two tabs are on
launcher-command-toggle-panel = Show or hide the Workspace panel
launcher-command-toggle-panel-synonyms = sidebar, panel, workspace panel, tabs
launcher-command-toggle-panel-description = Show or hide the list of your tabs at the side of the window
launcher-command-enter-full-screen = Enter full screen
launcher-command-enter-full-screen-synonyms = fullscreen, presentation
launcher-command-enter-full-screen-description = Fill the whole screen with the window
launcher-command-exit-full-screen = Exit full screen
launcher-command-exit-full-screen-synonyms = fullscreen, leave, restore
launcher-command-exit-full-screen-description = Shrink the window back from filling the screen
launcher-command-create-markup = Create Markup
launcher-command-create-markup-synonyms = markup, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = Highlight text and pin to-dos and comments to this page
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Link copied with Markup Notes
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = This page has too many notes or replies to share
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } can share up to { $notes } notes and { $replies } replies from one page.
launcher-command-exit-markup = Exit Markup
launcher-command-exit-markup-synonyms = markup, annotate, mark up, done, leave
launcher-command-exit-markup-description = Stop marking up this page
launcher-command-enter-zero-g = Enter Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Hide the Workspace panel and float the address bar over the page
launcher-command-exit-zero-g = Exit Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = Put the toolbar and the Workspace panel back as you had them before Zero-G
launcher-command-site-privacy = Privacy and Security
launcher-command-site-privacy-synonyms = site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = See what { -brand-short-name } blocks on the site and change the site’s protections
launcher-command-site-settings = Site settings
launcher-command-site-settings-synonyms = permissions, camera, microphone, location, notifications, media, autoplay, javascript
launcher-command-site-settings-description = Choose what the site can use, like the camera and your location
launcher-command-style-site = Colorshift this site
launcher-command-style-site-synonyms = colorshift, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = Change the site’s colors and fonts
launcher-command-clear-site-data = Clear site data
launcher-command-clear-site-data-synonyms = cookies, sign out, forget site
launcher-command-clear-site-data-description = Delete the site’s cookies and stored data
launcher-command-block-javascript = Block JavaScript
launcher-command-block-javascript-description = Stop scripts from running on the site
launcher-command-allow-javascript = Allow JavaScript
launcher-command-allow-javascript-description = Let scripts run on the site again
launcher-command-javascript-synonyms = js, scripts, javascript
launcher-command-give-back = Give Workspace back
launcher-command-give-back-synonyms = agent, return control
launcher-command-give-back-description = Hand the Workspace back to the agent you took control from
launcher-command-agent-settings = Agent access settings
launcher-command-agent-settings-synonyms = agents, mcp, pairing
launcher-command-agent-settings-description = Turn agent access on, connect AI apps, and choose what each paired agent can do
launcher-command-settings-general = General settings
launcher-command-settings-general-description = Set { -brand-short-name } as your default browser, and change the home page, languages, and performance
launcher-command-settings-appearance = Appearance settings
launcher-command-settings-appearance-description = Change the theme, the window layout, the address bar, zoom, fonts, and contrast
launcher-command-settings-tabs = Tabs settings
launcher-command-settings-tabs-description = Change when idle tabs are archived and how you switch between tabs
launcher-command-settings-links = Links settings
launcher-command-settings-links-description = Choose where links from other apps and in pages open
launcher-command-settings-search = Search and Launcher settings
launcher-command-settings-search-description = Choose your search engine and what the Launcher suggests
launcher-command-settings-downloads = Downloads settings
launcher-command-settings-downloads-description = Choose where files are saved and what opens each kind of file
launcher-command-settings-privacy = Privacy and protection settings
launcher-command-settings-privacy-description = Change ad and tracker blocking, fingerprinting protection, and secure connections
launcher-command-settings-history = History and data settings
launcher-command-settings-history-description = Choose what { -brand-short-name } remembers, and clear cookies and site data
launcher-command-settings-passwords = Passwords settings
launcher-command-settings-passwords-description = Choose your password manager and manage security keys
launcher-command-settings-sites = Sites settings
launcher-command-settings-sites-description = See and change what each site can use
launcher-command-settings-sync = Sync and devices settings
launcher-command-settings-sync-description = Sync your Workspaces and see your devices
launcher-command-settings-keyboard = Keyboard shortcuts settings
launcher-command-settings-keyboard-description = See and change { -brand-short-name }’s keyboard shortcuts
launcher-command-settings-synonyms = preferences, options
launcher-command-downloads = Downloads
launcher-command-downloads-synonyms = files, downloaded
launcher-command-downloads-description = See the files you’ve downloaded
launcher-command-extensions = Extensions
launcher-command-extensions-synonyms = add-ons, addons, plugins
launcher-command-extensions-description = Add, remove, and set up your extensions
launcher-command-new-peek = New Peek Window
launcher-command-new-peek-synonyms = Peek, throwaway, temporary
launcher-command-new-peek-description = Open an empty Peek for a page you won’t keep in a Workspace
launcher-command-private-window = New private window
launcher-command-private-window-synonyms = incognito, private browsing
launcher-command-private-window-description = Browse without keeping history or cookies once you close the window
launcher-command-print = Print
launcher-command-print-synonyms = printer
launcher-command-print-description = Send the page to a printer
launcher-command-save-pdf = Save as PDF
launcher-command-save-pdf-synonyms = pdf, export
launcher-command-save-pdf-description = Open the print preview, set to save the page as a PDF
launcher-command-screenshot = Take a screenshot
launcher-command-screenshot-synonyms = capture, screen shot
launcher-command-screenshot-description = Capture all or part of the page as an image
launcher-command-translate = Translate text
launcher-command-translate-synonyms = language, translation
launcher-command-translate-description = Open a tab that translates text you type or paste
launcher-command-clear-history = Clear history
launcher-command-clear-history-synonyms = delete history, forget, cache, cookies
launcher-command-clear-history-description = Choose which history, cookies, and cache to delete
launcher-command-restart = Restart { -brand-short-name }
launcher-command-restart-synonyms = reboot, relaunch
launcher-command-restart-description = Close and reopen { -brand-short-name } with your tabs
launcher-command-inspect = Inspect page
launcher-command-inspect-synonyms = devtools, developer tools, inspector
launcher-command-inspect-description = Open the developer tools on the page
launcher-command-view-source = View page source
launcher-command-view-source-synonyms = source, html
launcher-command-view-source-description = Show the page’s HTML
launcher-command-color-picker = Color picker
launcher-command-color-picker-synonyms = colour, eyedropper
launcher-command-color-picker-description = Pick a color from anywhere on the page
launcher-command-history = History
launcher-command-history-synonyms = visited, past pages, archive
launcher-command-history-description = Search the pages you’ve visited

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Choose a Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Choose a tab
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Tabs
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Current
launcher-choice-new-workspace = New Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = New Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Back
    .title = Back

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Open
launcher-hint-search = Search
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Open in new tab
launcher-hint-search-new-tab = Search in new tab
launcher-hint-switch-tab = Switch to tab
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Switch to { $workspace }
launcher-hint-pin = Go to pin
launcher-hint-favorite = Go to Favorite
launcher-hint-run = Run
launcher-hint-choose = Choose
launcher-hint-move-here = Move here
launcher-hint-split = Split
launcher-hint-create = Create
# On the answer card, which Enter copies.
launcher-hint-copy = Copy
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Use

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Choose
launcher-foot-open = Open
launcher-foot-new-tab = New tab
launcher-foot-new-peek = New Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Open Workspace in new window
launcher-foot-split = Split
launcher-foot-split-with-tab = Split with this tab
launcher-foot-remove = Remove
launcher-foot-runs-anywhere = Runs this command from anywhere
launcher-foot-no-shortcut = No shortcut
launcher-foot-opens-list = Opens a list
launcher-foot-back = Back
launcher-foot-close = Close
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Other forms
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Recent calculations

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Copy
    .aria-label = Copy answer
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Copied
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Finish the sum to update the answer

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binary
launcher-answer-form-fraction = Fraction
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Rounded
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Sci
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Weeks
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Workdays

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Length
launcher-answer-kind-mass = Weight
launcher-answer-kind-speed = Speed
launcher-answer-kind-angle = Angle
launcher-answer-kind-force = Force
launcher-answer-kind-temperature = Temperature
launcher-answer-kind-timezone = Time zone
launcher-answer-kind-data = Data size

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] day
       *[other] days
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } week
       *[other] { $weeks } weeks
    }, { $days ->
        [one] { $days } day
       *[other] { $days } days
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, in { $agent }’s Workspace
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Search, go to a tab, or run a command

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Open the Launcher
launcher-keys-new-tab = Open in a new tab
launcher-keys-new-peek = Open in a Peek
launcher-keys-split = Open next to this tab in a Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tip: Press <kbd>{ $key }</kbd> to search, switch tabs, or run a command.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Choose what the Launcher lists as you type, and how many rows of each. Drag a row to change the order.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Rows of { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } sends what you type to your default search engine.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Things { -brand-short-name } can do, such as New Workspace or Copy clean address.
# The switch under Search suggestions.
launcher-settings-private = Show search suggestions in private windows too
