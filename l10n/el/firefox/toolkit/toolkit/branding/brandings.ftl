# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

## Sval's names for these features, which Mozilla's names carry "Firefox" in.

-firefox-home-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] αρχικής Sval
               *[upper] Αρχικής Sval
            }
       *[nom]
            { $capitalization ->
                [lower] αρχική Sval
               *[upper] Αρχική Sval
            }
    }
-firefox-suggest-brand-name =
    { $case ->
        [gen] Προτάσεων
       *[nom] Προτάσεις
    }
-focus-brand-name = Focus
-monitor-brand-name = Mozilla Monitor
-profiler-brand-name = Profiler
-relay-brand-name = Relay
-screenshots-brand-name = Screenshots
-send-brand-name = Send
-translations-brand-name = Translations
