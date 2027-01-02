# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } meminta kunci sandi atau kunci keamanan
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } belum dapat menggunakan Touch ID atau kunci sandi tersimpan. Kami sedang menunggu persetujuan Apple. Jika Anda memiliki kunci keamanan USB, colokkan dan sentuh kunci itu. Jika tidak, batalkan dan pilih cara lain di situs.
       *[other] { -brand-short-name } tidak dapat menggunakan kunci sandi tersimpan. Jika Anda memiliki kunci keamanan USB, colokkan dan sentuh kunci itu. Jika tidak, batalkan dan pilih cara lain di situs.
    }
