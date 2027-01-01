# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Settings
# The name of the list of categories, said by a screen reader.
settings-page-nav = Settings
# The search field's name and the words in it while it is empty.
settings-page-search = Find in Settings
# The name of the button that opens the user's Sval Card.
settings-page-card = Your { -brand-short-name } Card
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = No settings match
settings-page-no-results-body = Check the spelling, or try another word.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Advanced

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Cancel
# Adds the item typed into a row that adds to a list.
settings-ui-add = Add
# Beside a line that says what just changed.
settings-ui-undo = Undo
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } of { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Back to { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = General
settings-pane-appearance = Appearance
settings-pane-tabs = Tabs
settings-pane-links = Links
settings-pane-search = Search and Launcher
settings-pane-downloads = Downloads
settings-pane-privacy = Privacy and protection
settings-pane-browsing-data = History and data
settings-pane-passwords = Passwords
settings-pane-sites = Sites
settings-pane-extensions = Extensions
settings-pane-agents = Agents
settings-pane-devices = Sync and devices
settings-pane-keyboard = Keyboard shortcuts
settings-pane-about = About { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = History

## Headings over a group of a category's sections

settings-heading-accessibility = Accessibility
settings-heading-blocking = Blocking and tracking
settings-heading-connections = Connections
settings-heading-warnings = Warnings

## General: Default browser

settings-default-is = { -brand-short-name } is your default browser.
settings-default-is-not = { -brand-short-name } isn't your default browser.
settings-default-keywords = default browser check
settings-default-check-label = Check when { -brand-short-name } starts
settings-default-check-description = If another browser has become the default, { -brand-short-name } asks whether to switch back.

## General: New tabs

settings-new-tabs-label = New tabs
settings-new-tabs-description = A Workspace with no tabs starts with a new tab too.
settings-new-tabs-keywords = home page homepage new tab new window blank address
settings-new-tabs-open-with = New tabs open with
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } Home
settings-new-tabs-blank = A blank page
settings-new-tabs-custom = A page you choose
settings-new-tabs-address = The page's address
settings-new-tabs-favorites = Show pins on { -brand-short-name } Home

## General: Confirmations

settings-confirmations-label = Confirmations
settings-confirmations-keywords = quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Ask before quitting with { $key }
settings-confirmations-many-tabs = Ask before opening many tabs at once

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name }'s language
settings-language-description = The language of { -brand-short-name }'s menus, messages, and notifications.
settings-language-preferred = Language
settings-language-keywords = language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } is downloading { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } couldn't download { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } couldn't load the other languages.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Try again
settings-website-language-label = Website language
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Websites that come in several languages use the first language on this list. To let websites fall back to the others, turn on Tell sites all your languages in Privacy and protection › Fingerprinting.
settings-website-language-keywords = language locale websites pages
settings-website-language-order = Languages, in order
settings-website-language-add = Add language
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Add a language
settings-website-language-add-placeholder = Search languages
settings-website-language-add-none = No languages match.
settings-spelling-label = Spelling
settings-spelling-keywords = spell check dictionary dictionaries
settings-spelling-installed = Installed dictionaries
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Comes with { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Remove { $name }
settings-spelling-more = Get more dictionaries

## General: Media

settings-media-pip-label = Show the Picture-in-Picture button on videos
settings-media-pip-description = Picture-in-Picture plays a video in a small window that stays on top of your other windows.
settings-media-pip-switching = Move a playing video to Picture-in-Picture when you switch tabs
settings-media-drm-label = Play copy-protected video (DRM)
settings-media-drm-description = Streaming services such as Netflix need DRM to play video. { -brand-short-name } downloads Google's Widevine software when you turn DRM on.
settings-media-keys-label = Control what's playing with media keys
settings-media-keys-description = The play, pause, and skip keys on your keyboard or headset work in { -brand-short-name }, even while you're in another app.

## Appearance: Theme

settings-theme-label = Theme
settings-theme-description = Choose light or dark for { -brand-short-name } and for websites that have a dark version.
settings-theme-follow-system = Follow system
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Use Omarchy's theme colors
settings-theme-omarchy-description = { -brand-short-name }'s windows start from your Omarchy theme's background and fade into each Workspace's color.
settings-theme-transparency-label = Show Workspace transparency
settings-theme-transparency-description = Turn this setting off to make { -brand-short-name }'s windows, menus, and dialogs solid on this device, so { -brand-short-name } uses less of the graphics chip.
settings-theme-manage = Manage themes

## Appearance: Accessibility

settings-text-size-label = Text size
settings-text-size-description = Choose how large the text is in { -brand-short-name }'s windows, menus, and dialogs. Websites stay the same size.
settings-text-size-keywords = bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = Websites open at this size.
settings-zoom-default = Default zoom
settings-fonts-label = Fonts
settings-fonts-description = Websites use this font and size when they don't choose their own.
settings-fonts-font = Font
settings-fonts-size = Size
settings-fonts-more = More font settings
settings-colors-label = Colors and links
settings-colors-description = For steadier contrast, { -brand-short-name } can show every website in colors you choose.
settings-colors-replace = Replace websites' colors with yours
settings-colors-replace-auto = Only when your system asks for more contrast
settings-colors-replace-never = Never
settings-colors-replace-always = Always
settings-colors-choose = Choose colors…
settings-scrolling-label = Scrolling
settings-scrolling-keywords = smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Use autoscrolling
settings-scrolling-autoscroll-description = Click the middle mouse button on a page, then move the pointer to scroll.
settings-keyboard-nav-label = Keyboard on web pages
settings-keyboard-nav-keywords = tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = Move through pages with a text cursor
settings-keyboard-nav-caret-description = The arrow keys move a cursor through a page's text, as they do in a document.
settings-keyboard-nav-find-typing = Find text on a page as soon as you start typing

## Search and Launcher

settings-search-before-label = Before you type
settings-search-before-description = Choose what the Launcher lists with your recent tabs before you type.
settings-search-before-keywords = address bar launcher empty frequent sites recent
settings-search-before-frequent = Frequent sites
settings-search-before-recent = Recent searches
settings-search-engines-label = Search engines
settings-search-engines-description = To search with another engine, type the engine's keyword in the Launcher, then your search.
settings-search-engines-keywords = default search engine shortcuts keywords
settings-search-engines-default = Default search engine

## Downloads

settings-downloads-folder-label = Saving downloads
settings-downloads-folder-description = { -brand-short-name } saves downloads in this folder.
settings-downloads-always-ask = Ask where to save each file
settings-file-types-label = Files and apps
settings-file-types-description = Choose what { -brand-short-name } does with each kind of file, and with links that open another app, such as email links.
settings-file-types-other = For every other kind of file
settings-file-types-other-save = Save the file
settings-file-types-other-ask = Ask whether to open or save the file

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Secure connections
settings-https-description = A secure connection keeps others on your network from reading or changing a page. Asking before a site loads without one is called HTTPS-Only Mode.
settings-https-ask = Ask before loading a site that has no secure connection
settings-https-ask-every-window = In every window
settings-https-ask-private = Only in private windows
settings-https-ask-never = Never
settings-https-ask-never-description = { -brand-short-name } still uses a secure connection for some sites.
settings-https-exceptions = Sites allowed to load without a secure connection
settings-dangerous-label = Dangerous sites and downloads
settings-dangerous-description = { -brand-short-name } checks sites and downloads against lists of known scams and harmful software.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = With any of these off, you have less protection from scams, harmful sites, and dangerous downloads.
settings-dangerous-sites = Block dangerous and deceptive sites
settings-dangerous-downloads = Block dangerous downloads
settings-dangerous-uncommon = Warn about unwanted and uncommon software

## History and data: History

settings-history-label = History
settings-history-description = Choose what { -brand-short-name } remembers after you close it.
settings-history-remember = Remember history
settings-history-custom = Remember only what you choose
settings-history-never = Never remember history
settings-history-never-description = { -brand-short-name } stops saving the pages you visit, your downloads, and what you type in search boxes and forms. History already saved stays until you clear it.
settings-history-choices-label = What { -brand-short-name } remembers
settings-history-choices-description = Choose whether { -brand-short-name } saves your browsing, download, search, and form history.

## Privacy and protection: Advanced

settings-certificates-label = Certificates
settings-certificates-description = A certificate proves that a secure connection reaches the real website.
settings-certificates-third-party-label = Trust the root certificates installed on this device
settings-certificates-third-party-description = Security software and workplaces install certificates of their own to check secure connections.
settings-proxy-label = Proxy
settings-proxy-description = A proxy stands between { -brand-short-name } and the internet, such as one your workplace runs.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Installing updates
settings-help-label = Help
settings-help-docs = { -brand-short-name }'s documentation
settings-help-privacy = Privacy policy
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval on Reddit
settings-help-bluesky = { -brand-short-name } on Bluesky
settings-import-export-label = Import and export
settings-import-export-description = Bring your tabs, Favorites, and history from another browser, or take them to another browser.

## General: Battery and performance

settings-battery-label = Battery and performance
settings-battery-keywords = battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = Turn on Battery Saver
settings-battery-saver-description = Battery Saver makes your battery last longer. While Battery Saver is on, { -brand-short-name } draws fewer frames on a fast screen, slows tabs in the background, and puts a Workspace to sleep 30 minutes after you leave it.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = When this device is on battery
settings-battery-saver-always = Always
settings-battery-saver-never = Never
settings-battery-acceleration-label = Use hardware acceleration
settings-battery-acceleration-description = { -brand-short-name } draws pages and video with this device's graphics chip. If pages look wrong or video stutters, turn hardware acceleration off and restart { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Battery Saver is on
settings-battery-notice-body = { -brand-short-name } draws fewer frames on a fast screen, slows tabs in the background, and puts a Workspace to sleep 30 minutes after you leave it.
settings-battery-notice-settings = Battery Saver settings
settings-battery-notice-off = Turn Off for Now

## Appearance: Workspace panel

settings-panel-label = Workspace panel
settings-panel-description = The Workspace panel is where your tabs and groups are kept.
settings-panel-keywords = panel side left right edge pins rows lines
settings-panel-side-label = Side of the window
settings-panel-side-left = Left
settings-panel-side-right = Right
settings-panel-side-failed = Couldn't move the Workspace panel.
settings-panel-reveal-label = Show the hidden Workspace panel at the window's edge
settings-panel-reveal-description = Hold the pointer at the edge of the window to bring the Workspace panel back.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Holding the pointer at the edge is also how you reach the toolbar with the mouse while the Workspace panel is hidden.
settings-panel-pins-rows = Rows of pins to show

## Appearance: Workspace switcher

settings-switcher-label = Workspace switcher
settings-switcher-description = The switcher sits at the top of the Workspace panel and takes you from one Workspace to another.
settings-switcher-keywords = switcher strip menu names scroll workspaces
settings-switcher-show-as = Show your Workspaces as
settings-switcher-menu = Menu
settings-switcher-menu-description = A button that names the Workspace you're in and opens the list of your Workspaces.
settings-switcher-strip = Strip
settings-switcher-strip-description = A row of all your Workspaces.
settings-switcher-names-label = Workspace names in the strip
settings-switcher-names-all = Every Workspace
settings-switcher-names-current = Only the current Workspace
settings-switcher-names-none = None
settings-switcher-names-none-description = Point at a Workspace's icon to see the Workspace's name.
settings-switcher-name-place-label = Where a Workspace's name sits
settings-switcher-name-place-below = Under the icon
settings-switcher-name-place-beside = Next to the icon
settings-switcher-wheel-label = Scrolling over the strip with a mouse or trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Slides the strip
settings-switcher-wheel-switch = Switches Workspaces

## Appearance: Address bar and toolbar

settings-toolbar-label = Address bar and toolbar
settings-toolbar-keywords = address toolbar zero-g floating full screen
settings-toolbar-place-label = Where the address bar and toolbar sit
settings-toolbar-place-above = At the top of the window
settings-toolbar-place-above-description = The address bar and the toolbar buttons sit in a row across the top of the window.
settings-toolbar-place-panel = In the Workspace panel
settings-toolbar-place-panel-description = The address bar and the toolbar buttons sit at the top of the Workspace panel, and the page runs the full height of the window.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = The Workspace panel hides, and the address bar and the site controls float in a glass bar over the top of the page.
settings-toolbar-fullscreen-autohide = Hide the toolbar in full screen

## Appearance: Addresses in the address bar

settings-address-display-label = Addresses in the address bar
settings-address-display-keywords = address url domain path full search terms
settings-address-display-how-much = How much of a page's address to show
settings-address-display-domain = Site name
settings-address-display-path = Site and path
settings-address-display-full = Full address
settings-address-display-search-terms = On a search results page, show your search words in place of the address

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Address bar buttons
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Choose the buttons that sit in the address bar on every site. You can also pin a button from the Site settings menu.
settings-address-pins-keywords = pin toolbar buttons javascript snip remove markup colorshift clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Turns JavaScript on or off for the site you're on, then reloads the tab.
settings-address-pin-remove = Remove from this site
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Removes part of a site every time you visit, as a rule in My filters.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Removes part of the open page until you reload.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Add to-dos, comments, and highlights to the page and share them.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Changes how the site you're on looks for you.
settings-address-pin-clean-address = Copy Clean Address
settings-address-pin-clean-address-description = Copies the page's address without the tracking codes sites add to links.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = The Reduce transparency setting in macOS is on.
settings-transparency-system-windows = The Transparency effects setting in Windows is off.
settings-transparency-system-linux = Your desktop's high contrast setting is on.
settings-transparency-unsupported-windows = Transparency needs Windows 11 version 22H2 or later.
settings-transparency-unsupported-linux = Transparency doesn't work on your Linux desktop.
# settings-theme-transparency-label is off.
settings-transparency-off = Transparency is turned off on this device.

## Tabs: Idle tabs

settings-archive-label = Idle tabs
# "Archived Tabs" is a part of the History window.
settings-archive-description = Tabs you haven't used on any device leave their Workspace. You'll find the tabs in History, under Archived Tabs.
settings-archive-keywords = archive idle tabs auto close unused groups splits never
settings-archive-tabs = Archive idle tabs in Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = A tab is idle after
settings-archive-tabs-after-12h = 12 hours
settings-archive-tabs-after-24h = 24 hours
settings-archive-tabs-after-7d = 7 days
settings-archive-tabs-after-30d = 30 days
settings-archive-groups-label = Also archive tabs in groups and Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = A tab you set to Never Archive stays in its Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Keep archived tabs for
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } day
       *[other] { $days } days
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archive idle Peeks
# A menu of the four times below follows this label.
settings-archive-peeks-after = A Peek is idle after
settings-archive-peeks-after-hour = 1 hour
settings-archive-peeks-after-six-hours = 6 hours
settings-archive-peeks-after-day = 1 day
settings-archive-peeks-after-week = 1 week

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feeds
settings-feeds-keywords = satellite feeds rss atom read hide posts
settings-feeds-hide-read = Hide RSS posts after you read them

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Switching tabs and Workspaces
settings-tab-switching-keywords = tab preview hover ctrl tab recent swipe workspaces
settings-tab-switching-preview-label = Show a preview when you point at a tab
settings-tab-switching-preview-description = The preview also shows when you move to a tab with the keyboard.
settings-tab-switching-recent-label = { $keys } switches to recently used tabs
settings-tab-switching-recent-description = Keep holding the first key and press Tab again to go further back. When this is off, { $keys } goes to the next tab in the Workspace.
settings-tab-switching-swipe-label = Swipe sideways over the Workspace panel to switch Workspaces
settings-tab-switching-swipe-description = Swipe left or right with two fingers or scroll sideways with your mouse, and each swipe moves the window by one Workspace. To use the mouse's main wheel, hold Shift as you scroll.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Command
settings-keyboard-column-shortcut = Shortcut
settings-keyboard-column-actions = Actions
# The buttons beside a shortcut.
settings-keyboard-change = Change
settings-keyboard-cancel = Cancel
settings-keyboard-clear = Clear
settings-keyboard-reset = Reset
# In a shortcut's place for a command that has none.
settings-keyboard-none = None
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Off
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = New shortcut for { $command }
settings-keyboard-new-shortcut-placeholder = Press the new key
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = New click for { $command }
settings-keyboard-new-click-placeholder = Hold the keys and click here
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Not a shortcut key

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Middle-click opens a new tab
settings-keyboard-click-menu = { $click } opens the context menu
settings-keyboard-click-tab = { $click } opens a new tab
settings-keyboard-click-peek = { $click } opens a Peek
settings-keyboard-click-other = { $click } can’t open a Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Move { $shortcut } to { $command }?
settings-keyboard-conflict-body = { $shortcut } is the shortcut for { $other }, which will have no shortcut.
settings-keyboard-conflict-ok = Move shortcut

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Reset every shortcut?
settings-keyboard-reset-all-body = Every shortcut you changed goes back to { -brand-short-name }'s default.
settings-keyboard-reset-all-ok = Reset all
# The button that asks the question.
settings-keyboard-reset-all = Reset all shortcuts
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Your extensions add these shortcuts.

## Links: Links from other apps

settings-links-apps-label = Links from other apps
settings-links-apps-keywords = peek external links warn reload isolated archive idle
settings-links-peek-label = Open links from other apps in a Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = A Peek opens in a small window over the app and isn't part of any Workspace. To keep the page, open the page in a Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Links from other apps open as a new tab in the frontmost window.
settings-links-peek-warn-label = Warn before a Peek's page reloads
settings-links-peek-warn-description = A Peek's page has to reload to open in a Workspace with different sign-ins, such as an Isolated Workspace. The page loses what you typed, and you may need to sign in again.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Links in pages
settings-links-pages-keywords = quick peek pins new tab background focus
settings-links-quick-peek-label = Open a link in a Quick Peek with { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = The link opens over the current tab, with the tab's sign-ins. To change the click, go to Settings › Keyboard shortcuts.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = When this switch is off, { $click } works the way it does without { -brand-short-name }.
settings-links-pins-quick-peek = Open a pin's links in a Quick Peek when a link leads to another site or opens a new tab
settings-links-switch-to-new-tabs = When a link opens in a new tab, switch to the new tab

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = A rule sends a site's links from other apps to the Workspace you choose. A matching link opens in a Peek with the Workspace's sign-ins, and the Peek's button moves the page into the Workspace. When Peeks are off or the rule has Skip the Peek on, the link opens as a new tab in the Workspace. { -brand-short-name } uses the first rule that matches.
settings-links-rules-keywords = rules routing dock workspace
settings-links-rules-empty-title = No rules yet
settings-links-rules-empty-body = Add a rule to dock a site's links from other apps in a Workspace.
# The name of the list of rules.
settings-links-rules-list = Rules, in order
settings-links-rules-add = Add rule

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Site
settings-links-rule-kind-contains = Address contains
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Move rule { $number }, { $value }
settings-links-rule-edit = Edit rule { $number }
settings-links-rule-edit-tooltip = Edit rule
settings-links-rule-delete = Delete rule { $number }
settings-links-rule-delete-tooltip = Delete rule
settings-links-rule-deleted = Rule { $number }, { $rule }, deleted.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = This rule never applies.
settings-links-rule-never-applies-why = Rule { $number }, { $rule }, always matches first.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Opens as a tab
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isolated: sites here can't see sign-ins from other Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = No Workspace
settings-links-rule-no-workspace-peek = This rule's Workspace was deleted. Choose another Workspace, or links open in a Peek.
settings-links-rule-no-workspace-tab = This rule's Workspace was deleted. Choose another Workspace, or links open as a new tab in the frontmost window.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Site or part of an address
settings-links-form-add-name = Add a rule
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Match by
settings-links-form-open-in = Open in
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Choose a Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isolated)
settings-links-rule-skip-peek = Skip the Peek
settings-links-form-save = Save
settings-links-form-hint-site = Type a site, like notion.so, or paste an address.
settings-links-form-hint-contains = Type part of an address, like github.com/acme.
settings-links-form-invalid-site = Enter a site like notion.so, or paste an address.
settings-links-form-invalid-contains = Use at least 3 characters, with no spaces.
settings-links-form-duplicate = Rule { $number } is already for { $rule }.
settings-links-form-needs-workspace = Choose a Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = When another app opens a link to { $value } or a subdomain of { $value }, { -brand-short-name } opens the page in a Peek signed in as { $workspace }.
settings-links-form-preview-site-tab = When another app opens a link to { $value } or a subdomain of { $value }, { -brand-short-name } opens the page as a new tab in { $workspace }.
settings-links-form-preview-site-skip = When another app opens a link to { $value } or a subdomain of { $value }, { -brand-short-name } opens the page as a new tab in { $workspace }, bypassing the usual Peek window.
settings-links-form-preview-contains-peek = When another app opens a link with "{ $value }" in the address, { -brand-short-name } opens the page in a Peek signed in as { $workspace }.
settings-links-form-preview-contains-tab = When another app opens a link with "{ $value }" in the address, { -brand-short-name } opens the page as a new tab in { $workspace }.
settings-links-form-preview-contains-skip = When another app opens a link with "{ $value }" in the address, { -brand-short-name } opens the page as a new tab in { $workspace }, bypassing the usual Peek window.
settings-links-form-isolated = { $workspace } is isolated.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Rule { $number }, { $rule }, always matches first, so this rule would never apply. You can still save this rule, then drag it above rule { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Rule { $numbers } would never apply after this.
       *[other] Rules { $numbers } would never apply after this.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } and { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Added rule { $number }.
settings-links-form-saved = Rule { $number } saved.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Saved.
settings-kagi-link-not-set = Not set.
settings-kagi-link-refused = That's not a Kagi Session Link. Copy the link again from Kagi.
settings-kagi-signed-in = Signed in to Kagi.
settings-kagi-sign-in-opened = Sign in to Kagi in the window that opened.
settings-kagi-sign-in = Sign in to Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Check again
settings-kagi-link-lead = If your Kagi plan has no Privacy Pass, paste your Session Link to search in private windows.
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = Save
settings-kagi-link-clear = Clear

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Private windows: signed in with Privacy Pass. { $count } search left.
       *[other] Private windows: signed in with Privacy Pass. { $count } searches left.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Private windows: you've used this month's Privacy Pass searches. They reset on { $date }.
settings-kagi-private-unsupported-link = Your Kagi plan doesn't include Privacy Pass, so private windows use your Session Link.
settings-kagi-private-unsupported = Your Kagi plan doesn't include Privacy Pass, so private windows are signed out.
settings-kagi-private-link = Private windows use your Session Link.
settings-kagi-private-waiting = Private windows sign in once Kagi sends Privacy Pass searches.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Private windows sign in to Kagi with Privacy Pass, and Kagi allows a set number each month. They reset on { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi searches used
settings-kagi-tokens-heading = This month's private Kagi searches are used
settings-kagi-tokens-allowance = Private windows sign in to Kagi with Privacy Pass, and Kagi allows a set number each month.
settings-kagi-tokens-normal = Normal windows still search Kagi as usual.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Ad and tracker blocking
settings-blocking-description = { -brand-short-name } blocks ads and the trackers that follow you from site to site. Changes apply the next time a page loads.
settings-blocking-keywords = ads adblock trackers filter lists ublock allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = No Blocking
settings-blocking-level-off-description = { -brand-short-name }'s ad and tracker blocking is off.
settings-blocking-level-balanced = Balanced Blocking
settings-blocking-level-balanced-description = Blocks ads and trackers, and rarely breaks a site.
settings-blocking-level-strict = Strict Blocking
settings-blocking-level-strict-description = Blocks more, such as social media buttons and scam sites. Some sites may break.
settings-blocking-level-custom = Custom
settings-blocking-level-custom-description = You choose which lists of ads and trackers { -brand-short-name } blocks, and can add your own.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Blocking level
settings-blocking-level-option-off = Off
settings-blocking-level-option-balanced = Balanced
settings-blocking-level-option-strict = Strict
settings-blocking-level-option-custom = Custom

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Now Custom, starting from { $level }'s lists.
settings-blocking-now-custom-added = Now Custom, starting from { $level }'s lists. Added { $host }.
settings-blocking-list-added = Added { $host }.
settings-blocking-change-failed = Couldn't change blocking.
settings-blocking-switched = Switched to { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Switch to { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] { $level }'s lists replace your custom set.
        [one] { $level }'s lists replace your custom set. The list you added is removed.
       *[other] { $level }'s lists replace your custom set. The { $added } lists you added are removed.
    }
settings-blocking-leave-custom-ok = Use { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Filter lists
settings-blocking-lists-add = Add list
settings-blocking-lists-empty-title = No lists yet
settings-blocking-lists-empty-body = Nothing is blocked until you add a list by its address.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Added by you
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Couldn't load this list today. { -brand-short-name } is using the copy from { $days } day ago.
       *[other] Couldn't load this list today. { -brand-short-name } is using the copy from { $days } days ago.
    }
settings-blocking-list-never-loaded = Couldn't load this list. Nothing from this list is blocked yet.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = You added this list on another device. { -brand-short-name } downloads the list here once you allow it.
settings-blocking-list-allow = Allow on this device
settings-blocking-list-trusted-elsewhere = You trusted this list on another device. Trust the list here too to let it run trusted scriptlets on this device.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Trust this list
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Trust this list: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Remove { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } removed.

## Adding a list by its address

settings-blocking-add-list-label = List address
settings-blocking-add-list-name = Add a filter list
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = What the list blocks
settings-blocking-add-list-empty = Paste the address of a filter list.
settings-blocking-add-list-not-https = Enter a list address starting with https://.
settings-blocking-add-list-known = { -brand-short-name } already knows this list. Switch the list on below.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } fetches the list from this address, names it from its title, and keeps it updated. The list goes under { $category }.
settings-blocking-add-list-failed = That address isn't a list { -brand-short-name } can add.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Trust { $name }?
settings-blocking-trust-warning = The list's publisher could then set cookies, click buttons, and rewrite responses on any site.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = My filters could then set cookies, click buttons, and rewrite responses on any site.
settings-blocking-trust-ok-filters = Trust filters
settings-blocking-trust-ok-list = Trust list
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = My filters changed on another device while you were asked. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Allow and trust { $name }?
settings-blocking-allow-body = This list is trusted on another device. { settings-blocking-trust-warning } If you allow the list untrusted, the list loses trust on every device.
settings-blocking-allow-ok = Allow and trust
settings-blocking-allow-untrusted = Allow untrusted

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Allowed domains
settings-blocking-allowed-add = Add domain
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } lets through everything from the domains on this list, whichever site you're on. To turn blocking off for one site, go to Settings › Sites and open the site.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Blocking is off, so allowed domains have no effect now. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = No allowed domains yet
settings-blocking-allowed-empty-body = Add a domain when blocking breaks something a site needs.
settings-blocking-allowed-remove = Remove { $domain }
settings-blocking-allowed-removed = { $domain } removed. Lists can block { $domain } again.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Just added
settings-blocking-allowed-add-label = Domain
settings-blocking-allowed-add-name = Add an allowed domain
settings-blocking-allowed-add-preview = { -brand-short-name } never blocks requests to this domain or any address under the domain.
settings-blocking-allowed-add-empty = Type a domain, or paste an address.
settings-blocking-allowed-add-invalid = Enter a domain like cdn.example.com.
settings-blocking-allowed-already = { $domain } is already allowed.
settings-blocking-allowed-added = Allowed { $domain }.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = My filters
settings-blocking-my-filters-trusted = Let My filters use trusted scriptlets
settings-blocking-my-filters-note = Write your own rules here, one per line, in uBlock Origin's syntax. { -brand-short-name } uses your rules with the lists.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Blocking is off, so My filters have no effect now. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Your rules changed on another device, so trust My filters here again to let your rules run trusted scriptlets.
settings-blocking-my-filters-note-off-changed = Blocking is off, so My filters have no effect now. { settings-blocking-my-filters-note } Your rules changed on another device, so trust My filters here again to let your rules run trusted scriptlets.
settings-blocking-my-filters-too-long = These filters are too long to save.
settings-blocking-my-filters-not-text = Filters can only hold plain text.
settings-blocking-my-filters-saved = Saved.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = My filters
    .placeholder = One rule per line, like ||ads.example.com^ or example.com##.banner
settings-blocking-my-filters-save = Save

## The section's Advanced switches

settings-blocking-page-rules = Hide page elements and apply site fixes from the lists
settings-blocking-trusted-scriptlets = Use trusted scriptlets from uBlock Origin's lists and the lists you trust

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Ads
settings-blocking-category-trackers = Trackers
settings-blocking-category-annoyances = Annoyances
settings-blocking-category-malware = Scams and malware
settings-blocking-category-fixes = Site fixes
settings-blocking-category-other = Other

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Fingerprinting is how a site recognizes your device without cookies, from details such as screen size, fonts, and graphics. { -brand-short-name }'s protection makes your device look like other people's, and rarely breaks a site.
settings-fingerprinting-keywords = fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = Fingerprinting protection
settings-fingerprinting-windows-all = In every window
settings-fingerprinting-windows-private = Only in private windows
settings-fingerprinting-windows-off = Off
settings-fingerprinting-strict-label = Strict fingerprinting protection
settings-fingerprinting-restore = Restore { -brand-short-name }'s defaults
settings-fingerprinting-restored = Restored { -brand-short-name }'s defaults.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Some settings differ from { -brand-short-name }'s defaults
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = This switch differs from { -brand-short-name }'s default. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Turns on all { $total } strict settings, which protect you more and can break more sites.
settings-fingerprinting-strict-all = All { $total } strict settings are on, and some sites can break.
settings-fingerprinting-strict-some = { $on } of { $total } strict settings are on. Turn the switch on to use every strict setting.
settings-fingerprinting-strict-some-off-one = { $on } of { $total } strict settings are on. { $name } is off. Turn the switch on to use every strict setting.
settings-fingerprinting-strict-some-off-two = { $on } of { $total } strict settings are on. { $first } and { $second } are off. Turn the switch on to use every strict setting.
settings-fingerprinting-strict-some-on-one = { $on } of { $total } strict settings is on. Only { $name } is on. Turn the switch on to use every strict setting.
settings-fingerprinting-strict-some-on-two = { $on } of { $total } strict settings are on. Only { $first } and { $second } are on. Turn the switch on to use every strict setting.

## Privacy and protection: Tracking

settings-tracking-label = Tracking
settings-tracking-keywords = gpc global privacy control do not track dnt tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Strip tracking parameters from the addresses you open
settings-tracking-bounce = Block redirect tracking
settings-tracking-referrer-trim = Never send a page's full address to the next site you go to

## Privacy and protection: Data breach warnings

settings-breaches-label = Data breach warnings
settings-breaches-keywords = breach pwned leak
settings-breaches-warn-label = Warn about sites with a data breach in the last year
settings-breaches-warn-description = { -brand-short-name } checks sites against Have I Been Pwned's list of breaches, which { -brand-short-name } downloads from Mozilla only while this warning is on.

## History and data: Private windows

settings-private-label = Private windows
settings-private-keywords = private notifications downloads always private browsing mode
settings-private-always-label = Open every new window as a private window
settings-private-always-description = Private windows have your Favorites and leave out your Workspaces and pins. Windows that are already open don't change.
settings-private-notifications-label = Let websites send notifications from private windows
settings-private-notifications-description = Your system shows each notification outside the private window, and keeps the notification after the window closes.
settings-private-delete-downloads = Delete files downloaded in a private window when the window closes

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favorites
settings-bookmarklets-run = Run bookmarklets from Favorites

## Privacy and protection: Secure DNS

settings-dns-label = Secure DNS
settings-dns-description = Choose how { -brand-short-name } looks up the address of every site you visit.
settings-dns-keywords = dns doh trr dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Internal names
settings-dns-exceptions-description = These domains always use your network's DNS, like names on a home or work network.

# The three ways to look sites up, each with the line under it.
settings-dns-network = Your network's DNS
settings-dns-network-description = Works with internal names, VPNs and router filters. Your network can see the sites you look up.
settings-dns-fallback = Encrypted, with fallback
settings-dns-fallback-description = Looks sites up through the resolver below, and through your network's DNS when that fails.
settings-dns-strict = Encrypted only
settings-dns-strict-description = Looks sites up only through the resolver below. If the resolver can't be reached, sites don't load.

## History and data: Cookies and site data

settings-cookies-label = Cookies and site data
settings-cookies-keywords = cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Allow every cookie
settings-cookies-partition = Keep each site's cookies to that site
settings-cookies-block-trackers = Block cookies from trackers
settings-cookies-block-unvisited = Block cookies from sites you haven't visited
settings-cookies-block-other-sites = Block cookies from other sites
settings-cookies-block-all = Block every cookie

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = None of these
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Add extension
settings-passwords-save = Save
settings-passwords-adding = Adding the password manager's extension…
settings-passwords-install-failed = Couldn't install the extension. { -brand-short-name } tries again the next time it starts.
settings-passwords-saved = Saved.
settings-passwords-failed = Couldn't change the password manager.
settings-passwords-heading = Password manager
settings-passwords-lead = { -brand-short-name } doesn't keep passwords. Choose your password manager, and { -brand-short-name } adds the password manager's extension.

## Passwords: Security keys

settings-security-keys-heading = Security keys
settings-security-keys-lead = Set a hardware security key's PIN, see and remove the passkeys it holds, and add fingerprints.
settings-security-keys-open = Manage security keys

## About: Release candidates

settings-release-candidates-label = Release candidates
settings-release-candidates-keywords = release candidate beta updates
settings-release-candidates-receive-label = Receive release candidate updates
settings-release-candidates-receive-description = Try each release before the release ships. Regular releases still arrive either way.

## About: Advanced

settings-log-level-label = Diagnostics log level
settings-log-level-keywords = log console debug diagnostics
settings-log-level-choose = Choose how much { -brand-short-name } writes to the Browser Console
settings-log-level-off = Off
settings-log-level-error = Errors
settings-log-level-warn = Warnings
settings-log-level-info = Info
settings-log-level-debug = Debug
settings-log-level-all = Everything
settings-about-config-label = Advanced preferences
settings-about-config-description = A wrong value in about:config can break { -brand-short-name }.
settings-about-config-keywords = about:config preferences
settings-about-config-open = Open about:config
settings-troubleshooting-label = Troubleshooting information
settings-troubleshooting-description = See details about { -brand-short-name } and this device to share when you report a problem.
settings-troubleshooting-keywords = about:support troubleshooting support diagnostics
settings-troubleshooting-open = Open about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Page
settings-console-page-tooltip = Messages from the page's own scripts
settings-console-extensions = Extensions
settings-console-extensions-tooltip = Messages from extensions
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Messages from { -brand-short-name } itself
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Show messages from one extension
settings-console-all-extensions = All extensions
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extension { $id }
