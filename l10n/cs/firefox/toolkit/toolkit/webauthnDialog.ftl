# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } žádá o přístupový klíč nebo bezpečnostní klíč
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } zatím neumí používat Touch ID ani uložené přístupové klíče. Čekáme na schválení od Applu. Pokud máte bezpečnostní klíč USB, připojte ho a dotkněte se ho. Jinak akci zrušte a na webu zvolte jiný způsob.
       *[other] { -brand-short-name } neumí používat uložené přístupové klíče. Pokud máte bezpečnostní klíč USB, připojte ho a dotkněte se ho. Jinak akci zrušte a na webu zvolte jiný způsob.
    }
