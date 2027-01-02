# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } bad om en lösenordsnyckel eller säkerhetsnyckel
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } kan inte använda Touch ID eller sparade lösenordsnycklar än. Vi väntar på Apples godkännande. Om du har en USB-säkerhetsnyckel ansluter du nyckeln och rör vid den. Annars avbryter du och väljer ett annat sätt på webbplatsen.
       *[other] { -brand-short-name } kan inte använda sparade lösenordsnycklar. Om du har en USB-säkerhetsnyckel ansluter du nyckeln och rör vid den. Annars avbryter du och väljer ett annat sätt på webbplatsen.
    }
