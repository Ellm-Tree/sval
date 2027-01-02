# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

## Sval's names for these features, which Mozilla's names carry "Firefox" in.

-firefox-home-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] domovské stránky aplikace Sval
               *[upper] Domovské stránky aplikace Sval
            }
        [dat]
            { $capitalization ->
                [lower] domovské stránce aplikace Sval
               *[upper] Domovské stránce aplikace Sval
            }
        [acc]
            { $capitalization ->
                [lower] domovskou stránku aplikace Sval
               *[upper] Domovskou stránku aplikace Sval
            }
        [voc]
            { $capitalization ->
                [lower] domovská stránko aplikace Sval
               *[upper] Domovská stránko aplikace Sval
            }
        [loc]
            { $capitalization ->
                [lower] domovské stránce aplikace Sval
               *[upper] Domovské stránce aplikace Sval
            }
        [ins]
            { $capitalization ->
                [lower] domovskou stránkou aplikace Sval
               *[upper] Domovskou stránkou aplikace Sval
            }
       *[nom]
            { $capitalization ->
                [lower] domovská stránka aplikace Sval
               *[upper] Domovská stránka aplikace Sval
            }
    }
-firefox-suggest-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] návrhů
               *[upper] Návrhů
            }
        [dat]
            { $capitalization ->
                [lower] návrhům
               *[upper] Návrhům
            }
        [acc]
            { $capitalization ->
                [lower] návrhy
               *[upper] Návrhy
            }
        [voc]
            { $capitalization ->
                [lower] návrhy
               *[upper] Návrhy
            }
        [loc]
            { $capitalization ->
                [lower] návrzích
               *[upper] Návrzích
            }
        [ins]
            { $capitalization ->
                [lower] návrhy
               *[upper] Návrhy
            }
       *[nom]
            { $capitalization ->
                [lower] návrhy
               *[upper] Návrhy
            }
    }
-focus-brand-name =
    { $case ->
        [gen] Focusu
        [dat] Focusu
        [acc] Focus
        [voc] Focusi
        [loc] Focusu
        [ins] Focusem
       *[nom] Focus
    }
    .gender = masculine
-monitor-brand-name =
    { $case ->
        [gen] Mozilla Monitoru
        [dat] Mozilla Monitoru
        [acc] Mozilla Monitor
        [voc] Mozilla Monitore
        [loc] Mozilla Monitoru
        [ins] Mozilla Monitorem
       *[nom] Mozilla Monitor
    }
    .gender = masculine
-profiler-brand-name =
    { $case ->
        [gen] Profileru
        [dat] Profileru
        [acc] Profiler
        [voc] Profilere
        [loc] Profileru
        [ins] Profilerem
       *[nom] Profiler
    }
    .gender = masculine
-relay-brand-name = Relay
    .gender = masculine
-screenshots-brand-name = Screenshots
-send-brand-name = Send
    .gender = masculine
-translations-brand-name = Translations
