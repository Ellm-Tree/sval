# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } pediu uma chave de acesso ou chave de segurança
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] O { -brand-short-name } ainda não pode usar o Touch ID nem chaves de acesso salvas. Estamos aguardando a aprovação da Apple. Se você tem uma chave de segurança USB, conecte a chave e toque nela. Caso contrário, cancele e escolha outro meio no site.
       *[other] O { -brand-short-name } não pode usar chaves de acesso salvas. Se você tem uma chave de segurança USB, conecte a chave e toque nela. Caso contrário, cancele e escolha outro meio no site.
    }
