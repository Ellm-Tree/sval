# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } bir geçiş anahtarı veya güvenlik anahtarı istedi
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } henüz Touch ID’yi veya kayıtlı geçiş anahtarlarını kullanamıyor. Apple’ın onayını bekliyoruz. USB güvenlik anahtarınız varsa anahtarı takıp anahtara dokunun. Yoksa vazgeçip sitede başka bir yol seçin.
       *[other] { -brand-short-name } kayıtlı geçiş anahtarlarını kullanamıyor. USB güvenlik anahtarınız varsa anahtarı takıp anahtara dokunun. Yoksa vazgeçip sitede başka bir yol seçin.
    }
