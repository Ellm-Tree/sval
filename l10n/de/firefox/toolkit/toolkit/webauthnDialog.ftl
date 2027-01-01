# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } hat einen Passkey oder Sicherheitsschlüssel angefordert
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } kann Touch ID und gespeicherte Passkeys noch nicht verwenden. Wir warten auf die Freigabe durch Apple. Wenn Sie einen USB-Sicherheitsschlüssel haben, stecken Sie den Schlüssel ein und berühren Sie den Schlüssel. Andernfalls brechen Sie ab und wählen Sie auf der Website einen anderen Weg.
       *[other] { -brand-short-name } kann gespeicherte Passkeys nicht verwenden. Wenn Sie einen USB-Sicherheitsschlüssel haben, stecken Sie den Schlüssel ein und berühren Sie den Schlüssel. Andernfalls brechen Sie ab und wählen Sie auf der Website einen anderen Weg.
    }
