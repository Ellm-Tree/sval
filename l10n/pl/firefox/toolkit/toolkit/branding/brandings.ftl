# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

## Sval's names for these features, which Mozilla's names carry "Firefox" in.

-firefox-home-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] strony startowej Svala
               *[upper] Strony startowej Svala
            }
        [dat]
            { $capitalization ->
                [lower] stronie startowej Svala
               *[upper] Stronie startowej Svala
            }
        [acc]
            { $capitalization ->
                [lower] stronę startową Svala
               *[upper] Stronę startową Svala
            }
        [ins]
            { $capitalization ->
                [lower] stroną startową Svala
               *[upper] Stroną startową Svala
            }
        [loc]
            { $capitalization ->
                [lower] stronie startowej Svala
               *[upper] Stronie startowej Svala
            }
       *[nom]
            { $capitalization ->
                [lower] strona startowa Svala
               *[upper] Strona startowa Svala
            }
    }
-firefox-suggest-brand-name =
    { $case ->
        [gen]
            { $capitalization ->
                [lower] podpowiedzi
               *[upper] Podpowiedzi
            }
        [dat]
            { $capitalization ->
                [lower] podpowiedziom
               *[upper] Podpowiedziom
            }
        [acc]
            { $capitalization ->
                [lower] podpowiedzi
               *[upper] Podpowiedzi
            }
        [ins]
            { $capitalization ->
                [lower] podpowiedziami
               *[upper] Podpowiedziami
            }
        [loc]
            { $capitalization ->
                [lower] podpowiedziach
               *[upper] Podpowiedziach
            }
       *[nom]
            { $capitalization ->
                [lower] podpowiedzi
               *[upper] Podpowiedzi
            }
    }
-focus-brand-name = Focus
-monitor-brand-name = Mozilla Monitor
-profiler-brand-name = Profiler
-relay-brand-name = Relay
-screenshots-brand-name = Screenshots
-send-brand-name = Send
-translations-brand-name = Translations
