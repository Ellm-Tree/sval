# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = Το { $hostname } ζήτησε κλειδί πρόσβασης ή κλειδί ασφαλείας
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] Το { -brand-short-name } δεν μπορεί ακόμη να χρησιμοποιήσει το Touch ID ή αποθηκευμένα κλειδιά πρόσβασης. Περιμένουμε την έγκριση της Apple. Αν έχετε κλειδί ασφαλείας USB, συνδέστε το κλειδί και αγγίξτε το. Διαφορετικά, ακυρώστε και επιλέξτε άλλον τρόπο στον ιστότοπο.
       *[other] Το { -brand-short-name } δεν μπορεί να χρησιμοποιήσει αποθηκευμένα κλειδιά πρόσβασης. Αν έχετε κλειδί ασφαλείας USB, συνδέστε το κλειδί και αγγίξτε το. Διαφορετικά, ακυρώστε και επιλέξτε άλλον τρόπο στον ιστότοπο.
    }
