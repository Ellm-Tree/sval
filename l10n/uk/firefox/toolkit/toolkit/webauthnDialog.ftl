# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } просить ключ доступу або ключ безпеки
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } ще не може використовувати Touch ID і збережені ключі доступу. Ми чекаємо на схвалення від Apple. Якщо у вас є USB-ключ безпеки, вставте ключ і торкніться його. Інакше скасуйте і виберіть на сайті інший спосіб.
       *[other] { -brand-short-name } не може використовувати збережені ключі доступу. Якщо у вас є USB-ключ безпеки, вставте ключ і торкніться його. Інакше скасуйте і виберіть на сайті інший спосіб.
    }
