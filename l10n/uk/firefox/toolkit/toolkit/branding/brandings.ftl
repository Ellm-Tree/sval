# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

## Sval's names for these features, which Mozilla's names carry "Firefox" in.

-firefox-home-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] домівки Sval
               *[upper] Домівки Sval
            }
        [dat]
            { $capitalization ->
                [lower] домівці Sval
               *[upper] Домівці Sval
            }
        [acc]
            { $capitalization ->
                [lower] домівку Sval
               *[upper] Домівку Sval
            }
        [abl]
            { $capitalization ->
                [lower] домівкою Sval
               *[upper] Домівкою Sval
            }
        [loc]
            { $capitalization ->
                [lower] домівці Sval
               *[upper] Домівці Sval
            }
       *[nom]
            { $capitalization ->
                [lower] домівка Sval
               *[upper] Домівка Sval
            }
    }
-firefox-suggest-brand-name = Пропозиції
-focus-brand-name = Focus
-monitor-brand-name = Mozilla Monitor
-profiler-brand-name = Profiler
-relay-brand-name = Relay
-screenshots-brand-name = Screenshots
-send-brand-name = Send
-translations-brand-name = Translations
