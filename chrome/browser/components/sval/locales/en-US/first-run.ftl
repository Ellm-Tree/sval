# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Welcome to { -brand-short-name }
first-run-back = Back
first-run-later = Skip setup
first-run-quit = Quit { -brand-short-name }
first-run-continue = Continue
first-run-start-browsing = Start browsing
first-run-try-again = Try again
first-run-cancel = Cancel
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Setup progress
# "Continue" is the label of first-run-continue.
first-run-step-failed = Something went wrong. Click Continue to try again.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Language
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Download progress
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } couldn't download { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Welcome to { -brand-short-name }
first-run-intro-welcome-body = Here's a quick look at how { -brand-short-name } works.
first-run-intro-workspaces-heading = Your tabs live in Workspaces
first-run-intro-workspaces-body = A Workspace holds the tabs and groups for whatever you're working on. Use the switcher above your tabs to move between Workspaces. Show tabs side-by-side with Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Press { $keys } to open the Launcher
first-run-intro-launcher-body = Type to search the web, jump to any open tab on any Workspace, or to run a command. Use the @ shortcuts to search specific sites.
first-run-intro-data-heading = Your data stays yours
first-run-intro-data-body = { -brand-short-name } blocks the ways companies track you. Your tabs sync through storage you control, and { -brand-short-name } collects no personal data. An AI assistant on this device can use { -brand-short-name } only if you want it to, otherwise AI can be off entirely.
first-run-intro-next = Next
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Get started
first-run-intro-skip = Skip

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = New tab
first-run-scene-work-name = Work
first-run-scene-work-tab-roadmap = Q3 roadmap
first-run-scene-work-tab-inbox = Inbox
# Two tabs shown side by side.
first-run-scene-work-split-review = Design review
first-run-scene-work-split-spec = Spec draft
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Launch
first-run-scene-work-group-tab-press = Press kit
first-run-scene-work-group-tab-status = Status page
first-run-scene-home-name = Home
first-run-scene-home-tab-groceries = Groceries
first-run-scene-home-tab-bill = Electric bill
first-run-scene-home-tab-recipes = Weeknight recipes
first-run-scene-home-group-name = Garden
first-run-scene-home-group-tab-seeds = Seed order
first-run-scene-home-group-tab-tomato = Tomato care
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Trip to Lisbon
first-run-scene-trip-tab-flights = Flights
first-run-scene-trip-tab-apartment = Alfama apartment
first-run-scene-trip-tab-tram = Tram 28 times
first-run-scene-trip-group-name = Food
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisbon
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lisbon apartment in Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tram 28 · Lisbon trams
first-run-scene-launcher-suggestion-weather = lisbon weather in may
first-run-scene-launcher-suggestion-train = lisbon to porto train
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Is this your first time using { -brand-short-name }?
first-run-question-new = I'm new to { -brand-short-name }
first-run-question-new-detail = Set up { -brand-short-name } on this device.
first-run-question-join = I use { -brand-short-name } on another device
first-run-question-join-detail = Bring your Workspaces to this device.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Choose the folder your other device syncs to
first-run-join-folder-body = { -brand-short-name } looks for your Workspaces in that folder.
first-run-choose-folder = Choose folder…
first-run-connect-smb = Connect to SMB server…
first-run-connect-webdav = Connect to WebDAV server…
first-run-connect-cloud = Connect to { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Setting up sync through { $where }…
first-run-connecting = Connecting to { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Connected to { $where }
first-run-folder-chosen = Folder chosen
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Change
first-run-choose-another = Choose another folder
first-run-send-report = Send report…
first-run-start-new-instead = Start new instead
first-run-start-syncing-here = Start syncing here
first-run-folder-empty = No other devices are syncing to this folder.
first-run-folder-empty-icloud = No other devices are syncing to this folder. If you just set up iCloud Drive on this device, your files may still be downloading.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Connect to a WebDAV server
first-run-nextcloud-heading = Connect to Nextcloud
first-run-smb-heading = Connect to an SMB server
first-run-smb-host = Server address
# The name of a shared folder on the server.
first-run-smb-share = Share
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = Username
first-run-smb-password = Password
first-run-smb-connect = Connect
first-run-smb-choose = Choose a folder on { $host }
first-run-smb-not-kept = { -brand-short-name } couldn't save the password, so { -brand-short-name } didn't use the folder.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Choose a { $name } folder
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Back
first-run-cloud-new-folder = New folder…
first-run-cloud-folder-name = Folder name
first-run-cloud-create = Create
first-run-cloud-use = Use this folder
first-run-cloud-loading = Loading…
first-run-cloud-creating = Creating “{ $name }”…
first-run-cloud-setting-up = Setting up your { $name }…
first-run-cloud-empty = No folders
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = No folders yet. { -brand-short-name } can only see the folders it makes in your Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } couldn't sign in to { $name }.
first-run-cloud-not-kept = { -brand-short-name } couldn't save the { $name } sign-in, so { -brand-short-name } didn't use the folder.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Type the code from your other device
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = On your other device, go to Settings › Sync and devices › Your devices and choose Add a device… to show a code.
first-run-code-label = Code
first-run-code-wrong = That code didn't work. Check the code on your other device and type it again.
first-run-waiting-for-service = Waiting for { $service } to sync from your other device…
first-run-waiting = Waiting for your other device…
first-run-waiting-note-service = This can take a few minutes. Your other device must also save to { $folder }.
first-run-waiting-note = Your other device must also save to { $folder }.
first-run-use-backup = Restore from a backup
first-run-join-backup-heading = Type your backup key
first-run-join-backup-body = { -brand-short-name } showed you this key when you set up sync. Look for the key in your password manager or in the file or printout you saved.
first-run-backup-label = Backup key
first-run-adopting = Opening your tabs and settings…
first-run-joined = Your tabs and settings are here.

## What is wrong with the folder, when joining fails

first-run-problem-gone = The folder isn't there anymore. If the folder is on a network drive or USB drive, reconnect the drive.
first-run-problem-denied = { -brand-short-name } doesn't have permission to change files in the folder.
first-run-problem-offline = { -brand-short-name } can't read the folder. If the folder is on a network drive, check that you're connected to the network.
first-run-problem-too-large = { -brand-short-name } can't open a file in the folder because the file is too large.
first-run-problem-bug = { -brand-short-name } can't open your tabs and settings. This is a problem in { -brand-short-name }. Send a report so the problem can be fixed.

## Importing from another browser

first-run-import-heading = Bring your info from another browser
first-run-import-body = Your open tabs arrive in Workspaces. Each profile or Space becomes a { -brand-short-name } Workspace. Your bookmarks go into the { -brand-short-name } Favorites menu.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Your Arc card comes too, along with your years in Arc. You can see the card when setup finishes.

## The first Workspace

first-run-workspace-heading = Name your first Workspace
first-run-workspace-body = A Workspace holds the tabs and groups for whatever you're working on.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Default Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Choose a search engine
first-run-search-join-body = Your other device uses { $engine }, so { -brand-short-name } defaulted to it here.
first-run-search-detail-ddg = Doesn't track you. Ads match only what you search for.
first-run-search-detail-startpage = Google's results, without Google tracking you.
first-run-search-detail-brave = Brave's own results. Doesn't build a profile of you.
first-run-search-detail-kagi = Paid, with no ads. You can rank sites higher or lower.
first-run-search-detail-google = The most results. Tracks you to show ads.
first-run-search-detail-bing = Microsoft's search. Tracks you to show ads.
first-run-search-detail-ecosia = Uses its profits to plant trees.
first-run-search-detail-qwant = Based in Europe. Doesn't keep your search history.
first-run-search-detail-perplexity = AI answers, with links to sources.
first-run-search-detail-wikipedia = Searches Wikipedia only.
first-run-search-kagi = Kagi needs an account.
first-run-search-kagi-sign-in = Sign in to Kagi
first-run-search-kagi-open = A new window opened. Sign in to Kagi there.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Open Again
first-run-search-kagi-signed-in = Signed in to Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Sign in or sign up to Kagi. This window closes by itself when you're done.

## How much to block

first-run-privacy-heading = How much should { -brand-short-name } block?
first-run-privacy-off = No Blocking
first-run-privacy-off-detail = Sites load every ad and tracker they ask for.
first-run-privacy-balanced = Balanced Blocking
first-run-privacy-balanced-detail = Blocks ads and trackers. Most sites work as usual.
first-run-privacy-strict = Strict Blocking
first-run-privacy-strict-detail = Also blocks cookie pop-ups, social media buttons, and trackers in links. Some sites may break.
first-run-privacy-always-on = Whichever you choose, { -brand-short-name } will still warn you about scam and malware sites.

## The password manager

first-run-password-manager-heading = Which password manager do you use?
first-run-password-manager-body = { -brand-short-name } doesn't keep your passwords. Choose your password manager, and { -brand-short-name } will install the extension for it.
# The last choice, after the password managers' names.
first-run-password-manager-none = None of these
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = No password extensions installed. You can choose one later in Settings › Passwords › Password manager.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = A few more things
first-run-more-body = You can change these choices later in Settings.
first-run-more-on = On
first-run-more-off = Off
first-run-more-panel-side-title = Workspace panel
first-run-more-panel-side-text = Choose the side of the window the Workspace panel goes on.
first-run-more-panel-side-left = Left
first-run-more-panel-side-right = Right
first-run-more-toolbar-title = Address bar
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Choose where the address bar goes. Zero-G floats the address bar over the page and hides the Workspace panel.
# The address bar goes above the page.
first-run-more-toolbar-above = Top
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI assistants
first-run-more-agents-text = Let AI assistants on this device use { -brand-short-name }. You still approve each assistant first.
# A checkbox under the AI assistants setting.
first-run-more-tools = Let websites offer tools to AI assistants
first-run-more-tools-detail = A website can offer agents tools, like searching a store or comparing products. You approve each website first.
first-run-more-default-browser-title = Default browser
first-run-more-default-browser-text = Make { -brand-short-name } your default web browser.
first-run-more-default-browser-yes = Yes
first-run-more-default-browser-no = No
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sync your Workspaces directly with your other devices, so changes arrive within a few seconds on the same network or a private network like Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Welcome, { $title }.
first-run-welcome-card = Welcome to { -brand-short-name }! This is your { -brand-short-name } Card, a fun memento for joining { -brand-short-name }. We hope you enjoy your { -brand-short-name } Card. Please give us feedback if you have any.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Welcome to { -brand-short-name }! This is your { -brand-short-name } Card, a fun memento for joining { -brand-short-name }. As a previous user of Arc, we carried your Arc Card details over. We hope you enjoy your { -brand-short-name } Card. Please give us feedback if you have any.
first-run-welcome-sync-new = Your tabs are only stored on this device for now.
first-run-welcome-sync-join = Your Workspaces sync with your other device through the folder you chose.
first-run-welcome-sync-here = Your Workspaces sync through the folder you chose.
first-run-welcome-set-up-sync = Set up sync
first-run-welcome-importing = { -brand-short-name } is bringing your information from { $browser }.
first-run-welcome-imported = { -brand-short-name } brought in your information from { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Choose the folder your devices share

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } card
first-run-card-saved = Saved to your downloads folder as { $file }.
first-run-card-save-failed = Couldn't save the image.
# The dialog's title.
first-run-card-dialog-title = Your { -brand-short-name } Card
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = On Arc since
first-run-card-fact-sval = On { -brand-short-name } since
first-run-card-fact-next = Next star
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Open tabs
first-run-card-stat-favorites = Favorites
first-run-card-stat-pins = Pins
first-run-card-stat-devices = Devices that have synced
first-run-card-stat-rules = Rules in My filters
first-run-card-stat-blocked = Trackers and ads blocked on this device
# The button that saves the card's picture.
first-run-card-save = Save image
first-run-card-done = Done

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } didn't accept the username and password you entered.
first-run-remote-cloud-sign-in = { $name } didn't accept { -brand-short-name }'s sign-in.
first-run-remote-smb-denied-folder = { $host } accepted the username and password, but the account doesn't have access to the folder you chose.
first-run-remote-smb-denied-share = { $host } accepted the username and password, but the account doesn't have access to the share you entered.
first-run-remote-cloud-denied = Your { $name } doesn't let { -brand-short-name } open the folder you chose.
first-run-remote-smb-gone-folder = { -brand-short-name } can't find the folder you chose on { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } can't find the share you entered on { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } can't find the folder you chose in your { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } can't find any storage in your { $name }. Open { $name } in a browser tab to set up your storage, then try again.
first-run-remote-cloud-refused = { -brand-short-name } couldn't open your { $name } because { $name } sent back an error: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } couldn't open your { $name } because { -brand-short-name } couldn't read what { $name } sent back.
first-run-remote-cloud-setting-up = { $name } is still setting up your storage. Try again in a few minutes.
first-run-remote-smb-unreachable = { -brand-short-name } can't reach { $host }. Check the server address and make sure this device is on the same network as the server.
first-run-remote-cloud-unreachable = { -brand-short-name } can't reach { $name }. Check your internet connection.
first-run-remote-webdav-sign-in = { $host } didn't accept the username and password you entered.
first-run-remote-webdav-denied = { $name } doesn't let { -brand-short-name } open the folder.
first-run-remote-webdav-gone = { -brand-short-name } can't find a WebDAV folder at { $host }. Check the server address.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } can't find the folder “{ $folder }” on { $name }.
first-run-remote-webdav-not-webdav = { $host } doesn't offer WebDAV at the address you entered. Check the server address.
first-run-remote-webdav-certificate = This device doesn't trust the certificate that { $host } uses.
first-run-remote-webdav-refused = { -brand-short-name } couldn't open the folder because { $name } sent back an error: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } can't reach { $host } over HTTPS. Check the server address and your network connection.
first-run-remote-nextcloud-gone = { -brand-short-name } can't find your files on { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } couldn't open the folder on Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } can't find a Nextcloud at { $host }. Check the server address.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } couldn't sign in to Nextcloud.
first-run-remote-make-refused = { -brand-short-name } couldn't make the folder because { $name } sent back an error: { $code }.
first-run-remote-make-not-made = { $name } couldn't make a folder with that name. Try a different name.
first-run-remote-make-denied = { $name } doesn't let { -brand-short-name } make the folder.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = If macOS asks whether { -brand-short-name } can use “{ $label }”, choose Always Allow.
