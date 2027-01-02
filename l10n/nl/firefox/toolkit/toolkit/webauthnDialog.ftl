# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } heeft om een wachtwoordsleutel of beveiligingssleutel gevraagd
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } kan Touch ID en opgeslagen wachtwoordsleutels nog niet gebruiken. We wachten op goedkeuring van Apple. Als u een USB-beveiligingssleutel hebt, sluit de sleutel dan aan en raak de sleutel aan. Annuleer anders en kies een andere manier op de website.
       *[other] { -brand-short-name } kan geen opgeslagen wachtwoordsleutels gebruiken. Als u een USB-beveiligingssleutel hebt, sluit de sleutel dan aan en raak de sleutel aan. Annuleer anders en kies een andere manier op de website.
    }
