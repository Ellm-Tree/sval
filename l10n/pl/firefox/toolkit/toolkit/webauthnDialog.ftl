# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = Witryna { $hostname } prosi o klucz dostępu lub klucz zabezpieczający
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } nie może jeszcze używać Touch ID ani zachowanych kluczy dostępu. Czekamy na zgodę Apple. Jeśli masz klucz zabezpieczający USB, podłącz go i dotknij. W przeciwnym razie anuluj i wybierz inny sposób na witrynie.
       *[other] { -brand-short-name } nie może używać zachowanych kluczy dostępu. Jeśli masz klucz zabezpieczający USB, podłącz go i dotknij. W przeciwnym razie anuluj i wybierz inny sposób na witrynie.
    }
