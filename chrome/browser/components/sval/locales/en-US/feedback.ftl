# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Send Feedback
# The name of the field the message is typed in.
feedback-message-label = Message
feedback-message-placeholder = A problem, an idea, anything. If something went wrong, what were you doing?
feedback-email = Email (optional)
feedback-reply-title = Add your email if you want help
feedback-reply-body = Without your email address, we can't reply or help you troubleshoot. We reply to everyone who adds an email address.
feedback-privacy-note = { -brand-short-name } sends only what's listed here. Nothing in the report identifies you unless you add your email, and { -brand-short-name }'s server doesn't keep your IP address.
feedback-cancel = Cancel
feedback-send = Send
feedback-sending = Sending…
# The Send button after a send has failed.
feedback-send-again = Send Again
feedback-close = Close
feedback-thanks = Thanks, your feedback was sent.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Reference: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Send Report…
feedback-report-sent = Report Sent

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Sent with your feedback
feedback-list-meta =
    { $count ->
        [one] { $count } item · { $size }
       *[other] { $count } items · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Always sent
# A mark on a crash that was sent before.
feedback-tag-sent = Sent
feedback-too-large = Too large to send
# Opens an item to show exactly what would be sent.
feedback-view = View

## An item opened with View

feedback-back = Back
feedback-view-meta = { $size } · exactly as sent
feedback-view-meta-too-large = { $size } · too large to send
feedback-crash-explanation = A crash snapshot is binary, so this shows what's in the snapshot. If the snapshot is sent, it's sent exactly as it is on disk.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Size
feedback-crash-time = Time
# The kind of process that crashed.
feedback-crash-process = Process
feedback-crash-id = Crash id
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Libraries the process had loaded
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Libraries the process had loaded · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = The crash's annotations, sent with the snapshot as extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Couldn't reach { -brand-short-name }'s feedback server
feedback-unreachable-body = { -brand-short-name } couldn't connect to feedback.sval.app. Check your internet connection and any proxy or firewall settings, then send again.
feedback-offline-title = You're offline
feedback-offline-body = Connect to the internet, then send again. Your message and choices are kept.
feedback-server-title = { -brand-short-name }'s feedback server had a problem
feedback-server-body = feedback.sval.app answered with error { $status }. This is on { -brand-short-name }'s side. Try again in a few minutes.
feedback-server-body-no-status = feedback.sval.app didn't answer. This is on { -brand-short-name }'s side. Try again in a few minutes.
feedback-rejected-title = { -brand-short-name }'s feedback server didn't accept the report
# Under feedback-rejected-title.
feedback-rejected-body = The feedback server answered with error { $status }.
feedback-rejected-body-no-status = The feedback server didn't accept the report.
feedback-collect-title = Couldn't gather the report
feedback-collect-body = { -brand-short-name } couldn't put together what's sent with your feedback.
feedback-try-again = Try Again

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } version and your system
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, build { $build }, { $channel } channel · { $rosetta ->
        [true] { $os } on { $arch }, under Rosetta
       *[false] { $os } on { $arch }
    } · { $troubleshoot ->
        [true] in Troubleshoot Mode
       *[false] not in Troubleshoot Mode
    } · { $locale }
feedback-part-log = { -brand-short-name }'s error log
feedback-part-log-description = Recent warnings and errors written by { -brand-short-name } and by the browser's own code. No addresses, file paths or names.
feedback-part-state = { -brand-short-name }'s state
feedback-part-state-description = Whether sync and Crosslink Sync are working, your protection settings, your last update, and how long { -brand-short-name } has been running. Counts of your devices, windows, Workspaces, groups, Splits, tabs, pins, Favorites, and paired agents. No names, titles, or addresses.
feedback-part-system = Memory, disk, and desktop
feedback-part-system-description = This device's rounded memory and free disk space, and the number and memory use of { -brand-short-name }'s processes. On Linux, your desktop environment, Wayland or X11, and { -brand-short-name }'s package.
feedback-part-prefs = Browser settings you've changed
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = The name and value of each setting that's no longer at its default, like browser.startup.page = 3. A setting that holds text, such as your home page, shows only as "(changed)".
feedback-part-extensions = Installed extensions · { $count }
feedback-part-extensions-description = Name, ID, version, whether each is on, and whether it works with { -brand-short-name }. Not the extensions' files or their settings.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Name, ID, version, whether each is on, and whether it works with { -brand-short-name }. Not the extensions' files or their settings.
feedback-part-extensions-description-more = { $names }, and { $more } more. Name, ID, version, whether each is on, and whether it works with { -brand-short-name }. Not the extensions' files or their settings.
feedback-part-graphics = Graphics card and driver
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } with { $compositor }, and its driver version. Which hardware acceleration features are off or failing, and the size, refresh rate, scaling, and HDR status of each display.
feedback-part-graphics-description-no-gpu = Your graphics card with { $compositor }, and its driver version. Which hardware acceleration features are off or failing, and the size, refresh rate, scaling, and HDR status of each display.
feedback-part-graphics-description-no-compositor = { $gpu } with its compositor, and its driver version. Which hardware acceleration features are off or failing, and the size, refresh rate, scaling, and HDR status of each display.
feedback-part-graphics-description-unknown = Your graphics card with its compositor, and its driver version. Which hardware acceleration features are off or failing, and the size, refresh rate, scaling, and HDR status of each display.
feedback-part-crashes = Crash list · { $count }
feedback-part-crashes-description = The id and time of each recent crash. Not the snapshots themselves.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Browser crash snapshot · { $time }
feedback-crash-title-content = Tab crash snapshot · { $time }
feedback-crash-title-other = { $process } process crash snapshot · { $time }
feedback-crash-description-main = A copy of { -brand-short-name }'s main process memory, and the libraries it had loaded.
feedback-crash-description-content = A copy of the crashed tab's memory, and the libraries it had loaded.
feedback-crash-description-other = A copy of the crashed { $process } process's memory, and the libraries it had loaded.
# A warning under a crash snapshot's description.
feedback-crash-warning = May include parts of pages you had open.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Crash · { $time }
feedback-crash-sent-description = Already sent from the crash dialog that appeared after this crash.
