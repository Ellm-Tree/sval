# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } 请求使用通行密钥或安全密钥
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } 目前还不能使用 Touch ID 或已保存的通行密钥。我们正在等待 Apple 的批准。如果您有 USB 安全密钥，请插入并触摸密钥。否则，请取消，然后在网站上选择其他方式。
       *[other] { -brand-short-name } 不能使用已保存的通行密钥。如果您有 USB 安全密钥，请插入并触摸密钥。否则，请取消，然后在网站上选择其他方式。
    }
