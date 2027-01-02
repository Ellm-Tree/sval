# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } 要求使用密碼金鑰或安全金鑰
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } 還無法使用 Touch ID 或已儲存的密碼金鑰。我們正在等待 Apple 核准。如果您有 USB 安全金鑰，請插入並觸碰金鑰。否則請取消，並在網站上選擇其他方式。
       *[other] { -brand-short-name } 無法使用已儲存的密碼金鑰。如果您有 USB 安全金鑰，請插入並觸碰金鑰。否則請取消，並在網站上選擇其他方式。
    }
