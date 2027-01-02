# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } ha richiesto una passkey o una chiave di sicurezza
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } non può ancora usare Touch ID o le passkey salvate. Siamo in attesa dell’approvazione di Apple. Se hai una chiave di sicurezza USB, inseriscila e toccala. Altrimenti, annulla e scegli un altro metodo sul sito.
       *[other] { -brand-short-name } non può usare le passkey salvate. Se hai una chiave di sicurezza USB, inseriscila e toccala. Altrimenti, annulla e scegli un altro metodo sul sito.
    }
