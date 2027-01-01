# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Not secure
site-protection-label-dangerous = Dangerous site

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Protections on
site-protection-name-off = Protections off for this site
site-protection-name-trackers =
    Protections: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } blocked
site-protection-name-ads =
    Protections: { $ads ->
        [one] { $ads } ad
       *[other] { $ads } ads
    } blocked
site-protection-name-trackers-ads =
    Protections: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } and { $ads ->
        [one] { $ads } ad
       *[other] { $ads } ads
    } blocked
site-protection-name-fingerprinters =
    Protections: { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } foiled
site-protection-name-trackers-fingerprinters =
    Protections: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } blocked, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } foiled
site-protection-name-ads-fingerprinters =
    Protections: { $ads ->
        [one] { $ads } ad
       *[other] { $ads } ads
    } blocked, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } foiled
site-protection-name-trackers-ads-fingerprinters =
    Protections: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } and { $ads ->
        [one] { $ads } ad
       *[other] { $ads } ads
    } blocked, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } foiled
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Connection not secure. { $protections }
site-protection-name-mixed = Parts of this page aren't secure. { $protections }
site-protection-name-exception = You trust this site's certificate. { -brand-short-name } couldn't verify the certificate. { $protections }
site-protection-name-dangerous = Dangerous site. { -brand-short-name } blocked this site.
site-protection-name-cert-error = Certificate error. { -brand-short-name } didn't load the page.
site-protection-name-https-only-error = Connection not secure. { -brand-short-name } didn't load the page.
site-protection-name-net-error = Page not loaded.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Data breach in { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Protections apply only to websites.
site-protection-internal-extension-name = { $extension }, an extension's page. Protections apply only to websites.
site-protection-internal-file-name = Local file. Protections apply only to websites.
site-protection-internal-sval-name = { -brand-short-name } page. Protections apply only to websites.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Not a website
site-protection-internal-extension-status = An extension's page
site-protection-internal-extension-line = From an extension
site-protection-internal-file-title = Local file
site-protection-internal-file-status = On this device
site-protection-internal-file-line = A file on this device
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name }'s own page
site-protection-internal-sval-line = Built into { -brand-short-name }
site-protection-internal-well = Blocking and site controls don't apply to { -brand-short-name }'s own pages, local files or extensions. Nothing on this page reaches the network unless you ask it to.
site-protection-internal-well-other = This page has no web address, so blocking and site controls don't apply to it.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Protections
# The line under the site's name.
site-protection-status-on = Protections on
site-protection-status-off = Protections off for this site
site-protection-status-not-loaded = Page not loaded
# The button that goes back from a list or from the connection's details.
site-protection-back = Back
site-protection-footer-sync = Your choices sync to all your devices.
site-protection-footer-private = Choices made in private windows last until you close them, and never sync.
# A link to Settings' list of sites.
site-protection-manage-sites = Manage sites

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = On this page
# The heading while protections are off for the site.
site-protection-rows-allowed = Allowed on this page
site-protection-list-trackers = Trackers blocked
site-protection-list-trackers-on = Trackers blocked on { $site }
site-protection-list-ads = Ads blocked
site-protection-list-ads-on = Ads blocked on { $site }
site-protection-list-fingerprinting = Fingerprinting foiled
site-protection-list-fingerprinting-on = Fingerprinting foiled on { $site }
site-protection-list-allowed = Trackers loaded
site-protection-list-allowed-on = Trackers loaded on { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas gave false answers
site-protection-false-fonts = Fonts gave false answers
site-protection-false-canvas-fonts = Canvas and fonts gave false answers
site-protection-list-empty = Nothing on this page now.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Other
# The button that copies a listed site's addresses.
site-protection-list-copy = Copy

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Choices
site-protection-switches-site = This site
site-protection-switches-note = Changes reload the tab
site-protection-main = Protections
site-protection-main-site = Protections for this site
site-protection-main-sub = Blocks trackers and ads and resists fingerprinting.
site-protection-fp = Fingerprinting protection
site-protection-fp-sub = Turn off to let the site read your real device values.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Turn on to keep full protection on this site.
site-protection-fp-private-fix = Private windows always use Mozilla's fix on this site, so you can't turn full protection on here.
site-protection-fp-private = A private window can't turn fingerprinting protection off on its own. Turn off all protections for this site instead.
site-protection-compat = Mozilla's fix weakens protection on this site, so the site can recognize your device more easily.

## The connection's line in the protection panel

site-connection-line-secure = Connection secure
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Your security software or IT team can see this site
site-connection-line-blocked-parts = { -brand-short-name } blocked unsafe parts of this page
site-connection-line-associated = Opened from another page
site-connection-line-http = Connection not secure
site-connection-line-mixed = Parts of this page aren't secure
site-connection-line-exception = Certificate exception
site-connection-line-cert-error = Certificate error
site-connection-line-https-only-error = Connection not secure
site-connection-line-dangerous = Dangerous site
site-connection-line-net-error = Not connected
site-connection-line-local = No connection to show
site-connection-note-custom-root = Antivirus software and workplaces often check websites this way.
site-connection-note-blocked-parts = This page tried to load some parts in a way others could tamper with, so { -brand-short-name } blocked those parts. If something on the page doesn't work, that's probably why.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = This connection isn't private
site-connection-card-http-body = Anything you type here, like passwords or card numbers, can be read or changed by others on the network.
site-connection-card-mixed-title = Parts of this page aren't private
site-connection-card-mixed-body = Some images or media on this page load without encryption, so others on the network can see or change them.
site-connection-card-exception-title = You chose to trust this certificate
site-connection-card-exception-body = { -brand-short-name } couldn't verify who runs this site.
site-connection-card-cert-error-title = { -brand-short-name } didn't load this page
site-connection-card-cert-error-body = { -brand-short-name } couldn't verify this site's certificate. Someone may be pretending to be the site.
site-connection-card-https-only-error-title = { -brand-short-name } didn't load this page
site-connection-card-https-only-error-body = This site doesn't offer a secure connection, and HTTPS-Only Mode is on.
site-connection-card-dangerous-title = { -brand-short-name } blocked this site
site-connection-card-dangerous-body = This site is reported to steal information or install harmful software.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Connection secure
site-connection-view-secure-sub = This is { $site }, and what you send is encrypted.
site-connection-view-mixed-title = Parts of this page aren't secure
site-connection-view-mixed-sub = The page is encrypted, but some of its images or media are not.
site-connection-view-exception-title = You trust this certificate
site-connection-view-exception-sub = { -brand-short-name } couldn't verify the certificate. You added an exception for this site.
site-connection-view-http-title = Connection not secure
site-connection-view-http-sub = { $site } doesn't use HTTPS. Anything you send can be read on the network.
site-connection-view-cert-error-title = Certificate error
site-connection-view-cert-error-sub = { -brand-short-name } couldn't verify this site's certificate, so it didn't load the page.
site-connection-view-https-only-error-title = Connection not secure
site-connection-view-https-only-error-sub = { $site } has no secure version, so { -brand-short-name } didn't open the site.
site-connection-view-dangerous-title = Dangerous site
site-connection-view-dangerous-sub = This site is reported as harmful, so { -brand-short-name } didn't load it.
# Opens the page's details in a window of their own.
site-connection-more = More information
# Under "More information": the name of the window that opens.
site-connection-more-sub = Page Info

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verified as
site-cert-not-verified = Not verified
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (verified in the EU)
site-cert-issued-by = Issued by
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (self-signed)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (installed on this device)
# The dates the certificate is good for.
site-cert-valid = Valid
site-cert-encryption = Encryption
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = None
site-cert-remove-exception = Remove certificate exception
site-cert-remove-exception-hint = { -brand-short-name } will warn you again and stop loading this site.

## HTTPS-Only Mode in the connection's details

site-https-only-label = HTTPS-Only on this site
site-https-only-note = Off because you made an exception. Turn on to try HTTPS first. Reloads the tab.
site-https-only-note-private = Off because you made an exception for this site. A private window can't remove the exception.
site-https-only-note-saved = Off for this site on every device. Turn on to see the warning again. Reloads the tab.
site-https-only-open = Open the site
site-https-only-always-devices = Always open on all your devices
site-https-only-always = Always open this site without a warning

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = This site had a data breach
site-breach-meta-accounts = { $month } · { $accounts } accounts
site-breach-body = If you have an account here, change its password.
site-breach-body-exposed = { $classes } were exposed. If you have an account here, change its password.
site-breach-source = Data from { $source }
site-breach-dismiss = Dismiss

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Site settings
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Site settings. This site has a Colorshift.
site-controls-remove-name = Remove from this site
site-controls-remove-count =
    { $count ->
        [one] Remove from this site ({ $count } rule removing elements here)
       *[other] Remove from this site ({ $count } rules removing elements here)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Remove from this site: on. Click to leave.
site-controls-remove-off-private = Remove from this site (off in private windows)
site-controls-remove-off-no-site = Remove from this site (only on websites)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } snipped until you reload)
site-controls-snip-on = Snip: on. Click to leave.
site-controls-snip-off-no-site = Snip (only on websites)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (not on this page)
site-controls-markup-on = Markup: on. Click to leave.
site-controls-colorshift-name = Colorshift this site
site-controls-colorshift-off-private = Colorshift this site (off in private windows)
site-controls-colorshift-off-no-site = Colorshift this site (only on websites)
site-controls-clean-address-name = Copy Clean Address

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video and audio
site-controls-media-sharing-screen = Video and audio: playing. You can't stop video and audio while this page shares your screen.
site-controls-media-using-device = Video and audio: playing. You can't stop video and audio while this page uses your camera or microphone.
site-controls-media-allowed-visit = Video and audio: allowed for this visit. Click to stop.
site-controls-media-allowed-always = Video and audio: always allowed on this site. Click to stop.
site-controls-media-allowed = Video and audio: allowed. Click to stop.
site-controls-media-asked =
    { $what ->
        [video] Video and audio: this page tried to play a video. Click to allow for this visit.
        [audio] Video and audio: this page tried to play audio. Click to allow for this visit.
       *[media] Video and audio: this page tried to play media. Click to allow for this visit.
    }
site-controls-media-stopped-visit = Video and audio: stopped for this visit. Click to allow for this visit.
site-controls-media-blocked-always = Video and audio: never allowed on this site. Click to allow for this visit.
site-controls-media-blocked = Video and audio: blocked. Click to allow for this visit.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } wants to play a video.
        [audio] { $host } wants to play audio.
       *[media] { $host } wants to play media.
    }
site-media-ask-allow-visit = Allow for this visit
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = Don't allow for this visit
site-media-ask-block-visit-accesskey = D
site-media-ask-allow-always = Always allow
site-media-ask-allow-always-accesskey = L

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Camera
site-kind-microphone = Microphone
site-kind-screen = Screen
site-kind-geo = Location
site-kind-xr = VR headset
site-kind-serial = Serial device
site-kind-desktop-notification = Notifications
site-kind-persistent-storage = Storage
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Permission

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Camera: in use. Click to mute.
site-controls-live-camera-muted = Camera: muted. Click to unmute.
site-controls-live-microphone = Microphone: in use. Click to mute.
site-controls-live-microphone-muted = Microphone: muted. Click to unmute.
site-controls-live-screen = Sharing your screen. Click to stop or change.
site-controls-live-xr = VR headset: in use. Click for site settings.
site-controls-live-serial = Serial device: in use. Click for site settings.
site-controls-location-asking = Location: this site is asking. The prompt is open.
site-controls-location-waiting = Location: this site is asking. Click to answer.
site-controls-location-live = Location: in use. Click to block location on this site and reload the page.
site-controls-location-blocked = Location: blocked. This page tried to use your location. Click to allow location on this site and reload the page.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: this site is asking. The prompt is open.
site-controls-ask-waiting = { $name }: this site is asking. Click to answer.
site-controls-ask-blocked = { $name }: blocked on this site. This page tried to use it. Click for site settings.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Site settings
# Under the site's name at the top of the menu.
site-menu-status = Site settings
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Reloads the tab
# A button on a row that puts the row's button beside the address.
site-menu-pin = Pin to the address bar
site-menu-unpin = Unpin from the address bar
# Under a setting that a private window shows and can't change.
site-menu-private-setting = A private window can't change this setting.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = In use now
site-menu-sharing-screen = Sharing a screen
site-menu-sharing-window = Sharing a window
site-menu-sharing-tab = Sharing a tab
site-menu-stop = Stop
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Stop sharing
site-menu-mute = Mute
site-menu-unmute = Unmute
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Mute camera
site-menu-unmute-camera = Unmute camera
site-menu-mute-microphone = Mute microphone
site-menu-unmute-microphone = Unmute microphone

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Change this site's colors, theme, and font
site-menu-colorshift-off-private = Off in private windows, because Colorshift saves your changes.
site-menu-address-heading = Address
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Without the tracking parameters
site-menu-clean-address-untracked = No tracking parameters { -brand-short-name } knows of
site-menu-markup-heading = Markup
site-menu-markup-create = Create Markup
site-menu-markup-exit = Exit Markup
site-menu-markup-sub = Highlights, to-dos, and comments on this page
site-menu-markup-off = You can't mark up this page

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elements
site-menu-remove-label = Remove from this site…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Remove an element…
site-menu-remove-sub = Every time you visit
site-menu-remove-off-private = Off in private windows, because removing an element saves a rule.
site-menu-snip-label = Snip…
site-menu-snip-sub = Until you reload

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Removal rules for this site
site-rules-label-scope = Removal rules for { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = See all { $count } in Settings
site-rules-manage = Manage in Settings
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Not currently removing anything on this page
        [one] Removes { $count } element on this page
       *[other] Removes { $count } elements on this page
    }
site-rule-stops-download = Stops a download on this site
site-rule-turned-off-on = Turned off on { $host }
site-rule-set-for-site = Set for the whole site
site-rule-set-for-scope = Set for { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Delete this rule
site-rule-delete-named = Delete this rule: { $rule }
site-rule-delete-or-turn-on = Delete this rule or turn it back on
site-rule-delete-or-turn-on-named = Delete this rule or turn it back on: { $rule }
site-rule-delete-or-turn-off = Delete or turn off this rule
site-rule-delete-or-turn-off-named = Delete or turn off this rule: { $rule }
site-rule-delete-for-site = Delete the rule for the whole site
site-rule-delete-for-scope = Delete the rule for { $scope }
site-rule-turn-on-for = Turn the rule back on for { $host }
site-rule-turn-off-on = Turn off the rule on { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video and audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video and audio on this site
site-menu-media-label-scope = Video and audio on { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript on this site
site-menu-javascript-label-scope = JavaScript on { $scope }
site-menu-javascript-on = JavaScript is on
site-menu-javascript-off = JavaScript is off
site-menu-javascript-note = Turning JavaScript off breaks some sites.
site-menu-javascript-private = A private window can't change this setting.
site-menu-links-heading = Links
site-menu-keep-links = Keep links in this tab
site-menu-keep-links-note = Links between { $scope } pages can't open a new tab or window.
site-menu-compatibility-heading = Compatibility
site-menu-identify-as-chrome = Identify as Chrome
site-menu-identify-as-chrome-note = Tells this site you're using Chrome. Some sites block other browsers or don't work properly in them.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Reset
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Permissions
site-menu-permissions-scope = These permissions are for { $host } only.
site-menu-storage-grants-heading = Embedded sites that can keep you signed in on this site
# The permission to open one kind of link in another app.
site-permission-open-links = Open { $type } links
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Clear { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = In use
site-permission-allowed-visit = Allowed for this visit
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } blocked on this page

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Clear cookies and site data
site-menu-clear-data-title = Clear cookies and site data for { $site }?
site-menu-clear-data-body = You'll be signed out of this site and the tab will reload.
site-menu-clear-data-cancel = Cancel
site-menu-clear-data-go = Clear and reload

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = This address only
site-scope-wide-sub = Whole site

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Anything not set for { $name } follows the whole site.
site-scope-follows-host = Anything not set for port { $port } follows { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Settings for { $name } cover every address under { $name }. Anything not set for { $name } follows the whole site.
site-scope-covers-port = Settings for { $name } cover port { $port } alone. Anything not set for port { $port } follows { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } keeps its own { $list } choice.
       *[other] { $host } keeps its own { $list } choices.
    }
site-scope-kind-style = style
site-scope-kind-fingerprinting = fingerprinting
site-scope-kind-protections = protections
site-scope-kind-javascript = JavaScript
site-scope-kind-links = links
site-scope-kind-identify-as-chrome = Identify as Chrome
site-scope-kind-media = video and audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Allow
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Allow for the session
site-permission-block = Block
site-permission-ask = Ask
# The permission that lets a site offer to install an extension.
site-permission-install = Install extensions

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Can install extensions
site-permission-install-blocked = Can't install extensions
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: allowed
        [session] { $label }: allowed for session
        [ask] { $label }: always ask
       *[blocked] { $label }: blocked
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } on { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (default)

## Whether a site may play video and audio by itself

site-media-allow = Always allow
site-media-ask = Ask first
site-media-block = Always deny

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift This Site…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Allows you to change the site's look and feel. Changes sync to all your devices.
site-style-close = Close
site-style-reset = Reset
site-style-cancel = Cancel
site-style-save = Save
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = This site has a Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Color
site-style-wheel-line = Drag the big dot to tint the page. The farther the dot is from the middle, the stronger the tint.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Light colors
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Dark colors
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Red, strength { $strength } percent
        [orange] Orange, strength { $strength } percent
        [yellow] Yellow, strength { $strength } percent
        [green] Green, strength { $strength } percent
        [teal] Teal, strength { $strength } percent
        [blue] Blue, strength { $strength } percent
        [purple] Purple, strength { $strength } percent
       *[pink] Pink, strength { $strength } percent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Red
        [orange] Orange
        [yellow] Yellow
        [green] Green
        [teal] Teal
        [blue] Blue
        [purple] Purple
       *[pink] Pink
    }
site-style-tint-none = No tint
site-style-contrast = Contrast
site-style-brightness = Brightness
site-style-saturation = Saturation
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = No change
site-style-adjustment-more = { $percent } percent more
site-style-adjustment-less = { $percent } percent less

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Theme
site-style-theme-auto = Automatic
site-style-theme-light = Light
site-style-theme-dark = Dark
site-style-font = Font
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Font: { $font }
# The page's own font.
site-style-font-original = Original
site-style-font-system = System
site-style-font-serif = Serif
site-style-font-mono = Monospace
# A font that is easy to read.
site-style-font-readable = Readable

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Red tint
        [orange] Orange tint
        [yellow] Yellow tint
        [green] Green tint
        [teal] Teal tint
        [blue] Blue tint
        [purple] Purple tint
       *[pink] Pink tint
    }
site-style-summary-contrast-first = Contrast { $value }
site-style-summary-contrast = contrast { $value }
site-style-summary-brightness-first = Brightness { $value }
site-style-summary-brightness = brightness { $value }
site-style-summary-saturation-first = Saturation { $value }
site-style-summary-saturation = saturation { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Light theme
       *[dark] Dark theme
    }
site-style-summary-theme =
    { $theme ->
        [light] light theme
       *[dark] dark theme
    }
site-style-summary-font-first =
    { $font ->
        [system] System font
        [serif] Serif font
        [mono] Monospace font
       *[readable] Readable font
    }
site-style-summary-font =
    { $font ->
        [system] system font
        [serif] serif font
        [mono] monospace font
       *[readable] readable font
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Click what you want to remove
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Choose
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Remove { $element }
site-picker-snip-title = Click what you want to snip
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Snip
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Snip { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Image
site-picker-element-link = Link
site-picker-element-frame = Frame
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Sidebar
site-picker-element-navigation = Navigation
site-picker-element-header = Header
site-picker-element-footer = Footer
site-picker-element-section = Section
site-picker-element-button = Button
site-picker-element-dialog = Dialog
# Any other element.
site-picker-element-box = Box

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Remove from this site
# The card's title, and the button that saves the rule.
site-picker-remove-from = Remove from { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Remove from
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = How much to remove
site-picker-count =
    { $count ->
        [one] Removes { $count } element on this page
       *[other] Removes { $count } elements on this page
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Stop the download too
site-picker-download-sub-image = The image won't load at all on this site.
site-picker-download-sub-frame = The frame won't load at all on this site.
site-picker-download-sub-video = The video won't load at all on this site.
site-picker-download-sub-audio = The audio won't load at all on this site.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Saved to My filters. Syncs to your devices.
site-picker-cancel = Cancel
site-picker-remove = Remove

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Removed from { $site }
site-picker-snipped = Snipped. Reload brings the element back.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Remove from this site is off here.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Forget { $site }?
# The list of parts follows.
site-forget-body = In every Workspace, this clears:
# The button that forgets the site.
site-forget-ok = Forget { $site }
site-forget-cancel = Cancel
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = On every device
# The heading over the parts kept on this device alone.
site-forget-on-this-device = On this device
site-forget-foot = { -brand-short-name } removes the synced parts from your other devices too. You can't undo forgetting { $site }.
site-forget-foot-unsynced = { -brand-short-name } removes the synced parts from your other devices too. You can't undo forgetting { $site }. Some of { $site }'s history can stay on your other devices.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Settings for this site
site-forget-part-exceptions = Fingerprinting exceptions
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Removed-element rules
site-forget-part-favorites = Favorites and pins
site-forget-part-archive = Archived tabs
site-forget-part-history = History
site-forget-part-downloads = Downloads
site-forget-part-data = Cookies and site data
site-forget-part-caches = Caches
site-forget-part-permissions = Permissions
site-forget-part-cert-exceptions = Certificate exceptions
# The settings saved for single addresses of the site.
site-forget-part-hosts = Settings for addresses on { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } visit
       *[other] { $count } visits
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } host
       *[other] { $count } hosts
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Cookies only
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Counting…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] One part of { $site } wasn't forgotten
        [2] Two parts of { $site } weren't forgotten
        [3] Three parts of { $site } weren't forgotten
        [4] Four parts of { $site } weren't forgotten
        [5] Five parts of { $site } weren't forgotten
        [6] Six parts of { $site } weren't forgotten
        [7] Seven parts of { $site } weren't forgotten
        [8] Eight parts of { $site } weren't forgotten
        [9] Nine parts of { $site } weren't forgotten
        [10] Ten parts of { $site } weren't forgotten
       *[other] { $count } parts of { $site } weren't forgotten
    }
site-forget-failed-reason = { -brand-short-name } couldn't write to the disk.
site-forget-try-again = Try again

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Graphics
site-fp-canvas-noise-label = Canvas noise
site-fp-canvas-noise-note = Adds faint noise to images sites read back from a canvas. Image editors may show tiny color shifts.
site-fp-webgl-bucket-label = WebGL vendor bucketing
site-fp-webgl-bucket-note = Reports your graphics card as a common family. Some games may pick lower quality.
site-fp-webgpu-flag-label = WebGPU fallback flag hidden
site-fp-webgpu-flag-note = Hides whether WebGPU runs in software. Sites may try graphics your device can't run fast.
site-fp-webgpu-timestamps-label = WebGPU timestamp queries hidden
site-fp-webgpu-timestamps-note = Hides precise GPU timing. GPU profiling tools lose exact timings.
site-fp-canvas-3p-label = Third-party canvas reads blocked
site-fp-canvas-3p-note = Embedded frames can't read canvas images. Embedded maps, captchas, or editors may fail.
site-fp-webgl-fixed-label = Fixed WebGL strings
site-fp-webgl-fixed-note = Every { -brand-short-name } reports the same graphics strings. 3D sites may pick wrong shaders or refuse to run.
site-fp-gl-limits-label = Clamped WebGL and WebGPU limits
site-fp-gl-limits-note = Reports common graphics limits. Demanding 3D sites may lower detail or fail.
site-fp-gl-noise-label = WebGL readback noise
site-fp-gl-noise-note = Adds noise to pixels read back from WebGL. Screenshots from 3D tools may look grainy.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Fonts and text
site-fp-lang-fonts-label = Language-pack fonts only
site-fp-lang-fonts-note = Sites see only fonts that come with your system languages. Fonts you installed don't show.
site-fp-math-label = Standard Math results
site-fp-math-note = Math functions give the same results on every device. Scientific tools may differ in the last digit.
site-fp-emoji-label = Bundled emoji font
site-fp-emoji-note = Emoji use { -brand-short-name }'s own font, the same on every device. Emoji look different from your system's, and the newest ones may show in your system's style.
site-fp-generics-label = Restricted font generics
site-fp-generics-note = Serif, sans-serif, and monospace map to fixed fonts. Pages may look plainer than intended.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Appearance
site-fp-accent-label = OS accent color hidden
site-fp-accent-note = Sites get a standard accent color. Form controls won't match your system color.
site-fp-a11y-hidden-label = Reduced transparency and inverted colors hidden
site-fp-a11y-hidden-note = Sites can't tell these system settings are on, so sites won't adapt to the settings.
site-fp-srgb-label = sRGB and standard range
site-fp-srgb-note = Reports a standard display. HDR and wide-color images show in standard color.
site-fp-sys-colours-label = Stand-in system colors
site-fp-sys-colours-note = Sites get standard system colors. Some controls may look off-theme.
site-fp-motion-label = Reduced motion and contrast hidden
site-fp-motion-note = Sites can't see that you asked for reduced motion or more contrast. If you rely on reduced motion or more contrast, leave this off, because sites won't honor either setting.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Screen and window
site-fp-size-label = Screen size bucketed
site-fp-size-note = Reports your screen as a common size at or above the real one. Pop-ups may open slightly out of place.
site-fp-avail-label = Available screen
site-fp-avail-note = Reports the available screen as the whole screen. Pop-ups may open slightly out of place.
site-fp-outer-label = Outer window size
site-fp-outer-note = Reports the window as the page plus a standard toolbar. Pop-ups sized to the window may be slightly off.
site-fp-pos-label = Window position 0,0
site-fp-pos-note = Sites see the window at the top left. Pop-ups placed next to the window may land elsewhere.
site-fp-depth-label = Color depth
site-fp-depth-note = Reports the color depth most screens on your system report. No known breakage.
site-fp-size-tight-label = Tighter screen buckets
site-fp-size-tight-note = Reports your screen as one of a few very common sizes at or above the real one. Pop-ups may open further out of place.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Adds margins so the page is a common size. You'll see bars around pages.
site-fp-dpr-label = Device pixel ratio fixed
site-fp-dpr-note = Reports a display scale of 2 at normal zoom. Text and images may look slightly soft.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, video, and media
site-fp-audio-noise-label = Audio noise
site-fp-audio-noise-note = Adds an inaudible change to the audio sites analyze or render offline. Audio tools may measure levels a hair low.
site-fp-voices-label = OS default voices only
site-fp-voices-note = Read-aloud uses your system's own voices for your language. Voices you added, or for other languages, aren't offered.
site-fp-vstats-label = Video frame stats
site-fp-vstats-note = Hides dropped-frame counts. Streaming sites may pick quality less well.
site-fp-merr-label = Media error text
site-fp-merr-note = Media errors give generic messages. Players may show less helpful errors.
site-fp-captions-label = Caption loading
site-fp-captions-note = Caption files load like other page content. Some players' captions may not appear.
site-fp-devices-label = Constant device list before permission
site-fp-devices-note = Sites see one camera and one microphone until you allow that kind of device. Device pickers show a kind's full list only after you allow it.
site-fp-hwdec-label = Normalized hardware decoding and DRM
site-fp-hwdec-note = Reports standard video decoding and hides hardware DRM. Streaming services may pick lower quality or resolution.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Language and region
site-fp-all-languages-label = Tell sites all your languages
site-fp-all-languages-note = Lets sites offer your other languages, and makes you easier to track. While off, sites see only your first language.
site-fp-tz-label = Spoofed timezone
site-fp-tz-note = Reports your timezone as UTC. Calendars and booking sites may show wrong times.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware and devices
site-fp-real-cores-label = Report the real CPU core count
site-fp-real-cores-note = Heavy web apps may run faster, and you're easier to track. While off, each site sees a different count, between half your cores and all your cores.
site-fp-touch-label = Touch points collapsed
site-fp-touch-note = Reports touch support as yes or no. No known breakage.
site-fp-radius-label = Touch radius and force zeroed
site-fp-radius-note = Hides finger size and pressure. Drawing apps lose touch pressure.
site-fp-pdf-label = PDF viewer flag
site-fp-pdf-note = Sites always see a built-in PDF viewer. No known breakage.
site-fp-gp-id-label = Generic gamepad ids
site-fp-gp-id-note = Standard gamepads report a generic name. A game may not show your controller's name.
site-fp-perm-states-label = Permission states
site-fp-perm-states-note = Permissions you block for every site read as not yet asked. A site may ask for a permission you block everywhere.
site-fp-gp-block-label = Gamepads blocked
site-fp-gp-block-note = Sites can't use gamepads. Browser games won't see your controller.
site-fp-pen-label = Pen pressure and tilt normalized
site-fp-pen-note = Pens report fixed pressure and tilt. Drawing apps lose pen pressure.
site-fp-kb-label = Spoofed keyboard layout
site-fp-kb-note = Reports a standard keyboard layout. Games and shortcuts may show the wrong keys.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Timing
site-fp-timers-label = Coarser timers
site-fp-timers-note = Rounds timers more coarsely. Animations, games, and benchmarks may stutter.
site-fp-fps-label = 60 Hz frame cap
site-fp-fps-note = Caps animation at 60 frames a second. High-refresh screens look less smooth.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Network
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (calls in the browser)
site-fp-webrtc-on-label = Allow calls
site-fp-webrtc-on-note = Calls and video chat work. Sites don't see your local network address.
site-fp-webrtc-proxy-label = Only through your proxy
site-fp-webrtc-proxy-note = Calls connect only through your proxy, and only when the service offers a relay reachable through it. With no proxy, calls won't connect.
site-fp-webrtc-off-label = Block
site-fp-webrtc-off-note = Sites can't use WebRTC. Calls and video chat in the browser won't work.
site-fp-rtc-proxy-label = WebRTC never bypasses a proxy
site-fp-rtc-proxy-note = Calls go through your proxy too. Calls may connect more slowly behind a proxy.
site-fp-partition-label = Proxied connections partitioned
site-fp-partition-note = Each site gets its own proxied connections. Pages may load slightly slower.
site-fp-prefetch-label = Prefetch off
site-fp-prefetch-note = { -brand-short-name } doesn't load links before you click them. Pages may open a moment later.
site-fp-encrypted-dns-label = Encrypted DNS
site-fp-encrypted-dns-note = { -brand-short-name } looks sites up through an encrypted resolver. Router filters stop working, and so does a name on your home or work network until you add the name to Secure DNS › Internal names.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Privacy signals
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Tells sites not to sell or share your data. In some places the law requires sites to honor the request.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Asks sites not to track you. Nothing requires sites to honor the request, and few do.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibility
site-fp-moz-compat-label = Mozilla's compatibility fixes
site-fp-moz-compat-note = Weakens protection on Google's and Bing's sites, following a list Mozilla publishes. This may improve functionality on those sites, but they can also recognize your device more easily.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = The site reads canvas and WebGL images without noise.
site-fp-exception-fonts-label = Installed fonts
site-fp-exception-fonts-note = The site sees fonts you installed.
site-fp-exception-voices-label = All speech voices
site-fp-exception-voices-note = The site can read aloud with every voice on your system.
site-fp-exception-languages-label = All your languages
site-fp-exception-languages-note = The site sees every language you set.
site-fp-exception-gpu-timing-label = WebGPU timestamp queries
site-fp-exception-gpu-timing-note = The site can time GPU work precisely.
site-fp-exception-audio-label = Standard audio hardware
site-fp-exception-audio-note = The site sees a standard sample rate, output latency, and channel count.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Fingerprinting exceptions work only for named sites, not for an address like this one.
