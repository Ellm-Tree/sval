# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } 사이트가 패스키 또는 보안 키를 요청했습니다
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name }은 아직 Touch ID나 저장된 패스키를 사용할 수 없습니다. Apple의 승인을 기다리고 있습니다. USB 보안 키가 있다면 키를 꽂고 터치하세요. 없다면 취소하고 사이트에서 다른 방법을 선택하세요.
       *[other] { -brand-short-name }은 저장된 패스키를 사용할 수 없습니다. USB 보안 키가 있다면 키를 꽂고 터치하세요. 없다면 취소하고 사이트에서 다른 방법을 선택하세요.
    }
