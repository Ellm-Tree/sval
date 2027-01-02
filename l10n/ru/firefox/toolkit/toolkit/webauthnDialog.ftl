# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } запрашивает ключ доступа или ключ безопасности
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } пока не может использовать Touch ID и сохранённые ключи доступа. Мы ждём одобрения Apple. Если у вас есть USB-ключ безопасности, вставьте ключ и коснитесь его. Иначе нажмите «Отмена» и выберите на сайте другой способ.
       *[other] { -brand-short-name } не может использовать сохранённые ключи доступа. Если у вас есть USB-ключ безопасности, вставьте ключ и коснитесь его. Иначе нажмите «Отмена» и выберите на сайте другой способ.
    }
