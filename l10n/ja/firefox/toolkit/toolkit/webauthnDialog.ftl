# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } がパスキーまたはセキュリティキーを要求しています
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } は、Touch ID と保存されたパスキーをまだ使用できません。Apple の承認を待っているところです。USB セキュリティキーをお持ちの場合は、キーを差し込んでタッチしてください。お持ちでない場合は、キャンセルしてサイトで別の方法を選択してください。
       *[other] { -brand-short-name } は保存されたパスキーを使用できません。USB セキュリティキーをお持ちの場合は、キーを差し込んでタッチしてください。お持ちでない場合は、キャンセルしてサイトで別の方法を選択してください。
    }
