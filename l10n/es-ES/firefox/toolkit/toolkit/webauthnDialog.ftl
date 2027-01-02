# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } ha pedido una clave de acceso o una clave de seguridad
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } aún no puede usar Touch ID ni las claves de acceso guardadas. Estamos esperando la aprobación de Apple. Si tiene una clave de seguridad USB, conecte la clave y tóquela. Si no, cancele y elija otra forma en el sitio.
       *[other] { -brand-short-name } no puede usar las claves de acceso guardadas. Si tiene una clave de seguridad USB, conecte la clave y tóquela. Si no, cancele y elija otra forma en el sitio.
    }
