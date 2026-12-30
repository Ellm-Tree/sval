# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Downloads
downloads-clear-list = Clear list
# The name of the switch between the two views below.
downloads-views-label = Show downloads from
downloads-view-this-workspace = This Workspace
downloads-view-all-workspaces = All Workspaces

## The panel with no downloads to list

downloads-empty-title = No downloads yet
downloads-empty-title-this-workspace = No downloads in this Workspace
downloads-empty-body-any-workspace = Files you download in any Workspace show up in this list.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Files you download in this window show up in this list.
downloads-empty-body-elsewhere = Your other Workspaces have downloads.
downloads-empty-show-all = Show all Workspaces

## The button beside a download, and the row's menu

downloads-action-show = Show in Folder
downloads-action-cancel = Cancel Download
downloads-action-retry = Try Again
downloads-action-review = Review Download
downloads-remove-from-list = Remove from list
downloads-menu-pause = Pause
downloads-menu-resume = Resume
downloads-menu-open = Open
downloads-menu-go-to-page = Go to Download Page
downloads-menu-copy-link = Copy Download Link
downloads-menu-delete-file = Delete File

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Starting
downloads-status-transfer-rate = { $transfer } at { $rate }
downloads-status-left = { $time } left
downloads-status-left-rate = { $time } left at { $rate }
# Less than five seconds are left.
downloads-status-left-soon = A few seconds left
downloads-status-left-soon-rate = A few seconds left at { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Opens in { $time }
downloads-status-opens-soon = Opens in a few seconds
downloads-status-opens-when-done = Opens when done
downloads-status-paused = Paused at { $transfer }
downloads-status-done = Done
downloads-status-done-size-site = { $size } from { $site }
downloads-status-done-site = From { $site }
downloads-status-missing = File moved or missing
downloads-status-deleted = File deleted
downloads-status-failed = Download failed
downloads-status-canceled = Canceled

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } sec
downloads-duration-minutes = { $minutes } min
downloads-duration-hours = { $hours } hr
downloads-duration-hours-minutes = { $hours } hr { $minutes } min

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = From { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = From { $name } (agent Workspace)
downloads-from-deleted-workspace = From a Workspace that was deleted
downloads-from-unknown-tab = From a tab { -brand-short-name } could not find
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Unknown Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } is attempting to download multiple files.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } is set to Never Allow downloads.
downloads-stopped-status = { -brand-short-name } stopped the download.
downloads-stopped-allow-once = Allow Once
downloads-stopped-always-allow = Always Allow
downloads-stopped-dont-allow = Don't Allow
downloads-stopped-never-allow = Never Allow
downloads-stopped-site-settings = Site Settings

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Back
downloads-review-learn-more = Learn more
downloads-review-delete = Delete File
downloads-review-open = Open File
downloads-review-allow = Allow Download
downloads-blocked-parental-status = Blocked by parental controls
downloads-blocked-parental-title = Blocked by parental controls
downloads-blocked-parental-body = Parental controls on this computer don't allow this file.
downloads-blocked-organization-status = Blocked by your organization
downloads-blocked-organization-title = Your organization blocked this file
downloads-blocked-organization-body = Your organization's security software doesn't allow this file on this computer.
downloads-flagged-organization-status = Flagged by your organization
downloads-flagged-organization-title = Your organization flagged this file
downloads-flagged-organization-body = Your organization's security software warns about this file. Allow the download only if you trust the site the file came from.
downloads-uncommon-status = Not commonly downloaded
downloads-uncommon-title = This file isn't commonly downloaded
downloads-uncommon-body = Few people download this file, so { -brand-short-name } can't tell whether the file is safe. Allow the download only if you trust the site the file came from.
downloads-unwanted-status = May be unwanted software
downloads-unwanted-title = This file may be unwanted software
downloads-unwanted-body = Unwanted software can change your computer or your settings in ways you didn't ask for.
downloads-insecure-status = Downloaded without encryption
downloads-insecure-title = This file came over a connection without encryption
downloads-insecure-body = Someone on your network could have changed the file on the way to you. If the site offers the file at an https address, download the file from that address.
downloads-harmful-status = Known to be harmful
downloads-harmful-title = This file can harm your computer
downloads-harmful-body = This file is known to be harmful.
