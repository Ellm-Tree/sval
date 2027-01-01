# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Defaults for every site
settings-sites-defaults-description = A site follows these defaults until you make a choice for the site.
settings-sites-defaults-javascript = Run JavaScript on every site
settings-sites-defaults-javascript-description = The JavaScript button next to the address bar turns JavaScript on or off for one site.
settings-sites-defaults-media = Video and audio that starts on its own
settings-sites-defaults-permissions = Permissions

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } keeps this private window's choices for each site until you close the window.
# The accessible name of the list.
settings-sites-list-label = Your sites
# The heading over the list of sites.
settings-sites-heading = Your sites
settings-sites-search = Find a site
settings-sites-add = Add site
settings-sites-empty-title = No sites yet
settings-sites-empty-body = A site is listed once you make a choice for the site, or once { -brand-short-name } keeps the site's zoom level, spelling language, upload folder, cookies, or other data on this device.
settings-sites-empty-body-private = A site is listed once you make a choice for the site in this window.
settings-sites-no-match-title = No sites match "{ $typed }"
settings-sites-no-match-body = Check the spelling, or try another word.
settings-sites-no-kind-title = No sites of this kind
settings-sites-no-kind-body = Choose another kind of site to show.
settings-sites-show-all = Show all sites
settings-sites-show-more = Show { $count } more
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Show
settings-sites-filter-all = All sites
settings-sites-filter-off = All protections off
settings-sites-filter-fingerprinting = Fingerprinting protection off
settings-sites-filter-exceptions = Fingerprinting exceptions
settings-sites-filter-hidden = Removed elements
settings-sites-filter-js-allow = JavaScript allowed
settings-sites-filter-js-block = JavaScript blocked
settings-sites-filter-permissions = With permissions
settings-sites-filter-extensions = With extension switches
settings-sites-filter-media =
    { $choice ->
        [allow] Video and audio: Always allow
        [ask] Video and audio: Ask first
       *[block] Video and audio: Always deny
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = All protections on
settings-sites-protections-full = All protections on, without Mozilla's fix
settings-sites-protections-fingerprinting = Fingerprinting protection off
settings-sites-protections-off = All protections off

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Site or address
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Add a site
settings-sites-add-empty = Type a site, or paste an address.
settings-sites-add-invalid = Enter a site like ebay.co.uk, or paste an address.
settings-sites-add-covers = Settings for { $site } cover every address on { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Fingerprinting exceptions: { $list }
settings-sites-differs-insecure = Opens without a warning when the site isn't secure
settings-sites-differs-media =
    { $choice ->
        [allow] Video and audio: always allow
        [ask] Video and audio: ask first
       *[block] Video and audio: always deny
    }
settings-sites-differs-js-allow = JavaScript allowed
settings-sites-differs-js-block = JavaScript blocked
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } removed element
       *[other] { $count } removed elements
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } on
       *[off] { $name } off
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } element shown again
       *[other] { $count } elements shown again
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Settings only for addresses on this site
settings-sites-remove = Remove
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Remove choices for { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Puts { $site } back to the defaults. Cookies and logins stay.
settings-sites-remove-title-host = Removes the choices for { $host }. Everything comes from { $site } again.
settings-sites-remove-title-with-hosts = Puts { $site } back to the defaults. Addresses on { $site } keep their choices. Cookies and logins stay.
# The status line once a site's choices are removed.
settings-sites-removed = Removed { $site }.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Remove choices for { $site }?
settings-sites-reset-body =
    { $count ->
        [one] { $site }'s choices go back to the defaults, and { -brand-short-name } deletes { $site }'s removed-element rule from My filters.
       *[other] { $site }'s choices go back to the defaults, and { -brand-short-name } deletes { $site }'s { $count } removed-element rules from My filters.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] { $site }'s choices and fingerprinting exceptions go back to the defaults, and { -brand-short-name } deletes { $site }'s removed-element rule from My filters.
       *[other] { $site }'s choices and fingerprinting exceptions go back to the defaults, and { -brand-short-name } deletes { $site }'s { $count } removed-element rules from My filters.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Remove and delete { $count } rule
       *[other] Remove and delete { $count } rules
    }
settings-sites-reset-keeps = Cookies, logins and site data stay. You stay signed in.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Stops a download
settings-sites-hidden-show = Show again
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Show { $rule } again
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Open in My filters

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } and { $count } more choice
       *[other] { $first } and { $count } more choices
    }
settings-sites-page-stored-zoom-first = Zoomed to { $percent }%
settings-sites-page-stored-zoom-later = zoomed to { $percent }%
settings-sites-page-stored-spellcheck-first = Spellchecked in { $language }
settings-sites-page-stored-spellcheck-later = spellchecked in { $language }
settings-sites-page-stored-upload-first = Upload folder remembered
settings-sites-page-stored-upload-later = upload folder remembered
settings-sites-page-stored-data-first = { $size } of site data
settings-sites-page-stored-data-later = with { $size } of site data
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = with cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Sites
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Settings
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = More
# The accessible name of that button.
settings-sites-page-more-label = More for this site
# The menu's item.
settings-sites-page-add-address-item = Add an address…
settings-sites-page-private-note = Changes to this site last until you close this private window
settings-sites-page-nothing-saved = Nothing is saved for { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Applies to
settings-sites-page-scope-whole = Whole site
# The last choice in that menu.
settings-sites-page-scope-add-address = Add an address…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Address on { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Add an address
settings-sites-page-add-address-covers-host = Permissions are saved for { $address } alone. Other settings cover { $host }.
settings-sites-page-add-address-covers-site = Permissions are saved for { $address } alone. Other settings cover the whole site.
settings-sites-page-add-address-empty = Type an address on { $site }.
settings-sites-page-add-address-invalid = Enter an address on { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Whole site
settings-sites-page-whole-note = These settings cover every address on { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = For { $host }
settings-sites-page-host-note = Anything not set for { $host } follows the whole site.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Default
settings-sites-page-protections = Protections
settings-sites-page-protections-description = Protections block trackers and ads, and resist fingerprinting.
settings-sites-page-media = Video and audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Default for all sites: Always allow
        [ask] Default for all sites: Ask first
       *[block] Default for all sites: Always deny
    }
settings-sites-page-exceptions = Fingerprinting exceptions
settings-sites-page-exceptions-description = Scripts on this list can read details of your device.
settings-sites-page-exceptions-protection-off = Fingerprinting protection is off for this site, so it may read every value.
settings-sites-page-exceptions-private = Private windows can't keep fingerprinting exceptions.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Allowed
settings-sites-page-javascript-blocked = Blocked
settings-sites-page-javascript-default-allowed = Default for all sites: allowed
settings-sites-page-javascript-default-blocked = Default for all sites: blocked
settings-sites-page-keep-links = Keep links in this tab
settings-sites-page-keep-links-description = Links between { $site } pages can't open a new tab or window.
settings-sites-page-identify-as-chrome = Identify as Chrome
settings-sites-page-identify-as-chrome-description = Tells this site you're using Chrome. Some sites block other browsers or don't work properly in them. Changing this reloads the site's open tabs.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Extensions

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Permissions
settings-sites-page-permissions-description = These apply in every Workspace.
settings-sites-page-permissions-none = No permissions are saved for { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } on { $scheme } pages
settings-sites-page-permission-name-address = { $label } for { $address }
settings-sites-page-permission-name-scheme-address = { $label } on { $scheme } pages for { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Default ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Allow
settings-sites-page-cookie-block = Block
settings-sites-page-permission-granted-by-default = { -brand-short-name } grants this by default
settings-sites-page-permission-cookie-exception = An exception to your cookie setting

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Removed elements
settings-sites-page-hidden-every-port = Removed elements stay removed on every port of { $host }.
settings-sites-page-hidden-empty-title = Nothing removed yet
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Parts of this site you remove with Remove from this site appear here.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } also follows { $count } rule for the whole site.
       *[other] { $host } also follows { $count } rules for the whole site.
    }
settings-sites-page-markup = Markup Notes
settings-sites-page-markup-empty-title = No Markup Notes
settings-sites-page-markup-empty-body = Notes you make on this site's pages with Markup appear here.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } note
       *[other] { $count } notes
    }
settings-sites-page-markup-open = Open
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Open { $page }
settings-sites-page-markup-clear = Clear Markup Notes
settings-sites-page-markup-clear-title = Clear Markup Notes on { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } note and the note's replies will be deleted from every device.
       *[other] { $count } notes and their replies will be deleted from every device.
    }
settings-sites-page-markup-clear-confirm = Clear
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Remove
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Removed
settings-sites-page-style-undo = Undo
settings-sites-page-style-inherited-site = { $style }. This Colorshift is saved for the whole site.
settings-sites-page-style-inherited-host = { $style }. This Colorshift is saved for { $host }.
settings-sites-page-style-empty-title = No Colorshift yet
settings-sites-page-style-empty-body = The colors, theme, and font you choose with Colorshift appear here.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Site data
settings-sites-page-data-reading = Still reading stored data. Workspaces and sizes appear here when it's done.
settings-sites-page-data-reading-slow = Stored data is taking a while to read.
settings-sites-page-data-empty-title = No cookies or site data
settings-sites-page-data-empty-body = What this site stores on this device appears here.
settings-sites-page-data-shared = Shared cookie jar
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isolated
# A Workspace with no name.
settings-sites-page-data-untitled = Untitled Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Removed Workspace
settings-sites-page-data-removed-description = The Workspace was deleted
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Cookies only
settings-sites-page-data-clear = Clear
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Clear: { $name }
settings-sites-page-data-not-cleared = Not cleared. { -brand-short-name } couldn't write to the disk.
settings-sites-page-data-clear-again = Try again
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Try clearing again: { $name }
settings-sites-page-data-clear-everywhere = Clear everywhere
settings-sites-page-clear-everywhere-title = Clear { $site } everywhere?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Clearing signs you out of { $site } in every Workspace.
settings-sites-page-clear-everywhere-body = Clearing signs you out of { $site } in every Workspace and deletes the site's cookies and site data.
settings-sites-page-clear-everywhere-body-size = Clearing signs you out of { $site } in every Workspace and deletes { $size } of cookies and site data.
settings-sites-page-clear-everywhere-body-places = Clearing signs you out of { $site } in every Workspace and deletes the site's cookies and site data from { $places }.
settings-sites-page-clear-everywhere-body-size-places = Clearing signs you out of { $site } in every Workspace and deletes { $size } of cookies and site data from { $places }.
settings-sites-page-clear-everywhere-confirm = Clear and sign out
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = the shared cookie jar
settings-sites-page-data-place-removed = a removed Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Forget this site
settings-sites-page-forget-description = Clears everything { -brand-short-name } keeps for { $site }, in every Workspace.
settings-sites-page-forget-nothing = Nothing to forget.
settings-sites-page-forget-button = Forget…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } forgotten
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Try again
