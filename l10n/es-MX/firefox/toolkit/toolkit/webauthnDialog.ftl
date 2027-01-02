# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } pidió una clave de acceso o una clave de seguridad
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } todavía no puede usar Touch ID ni las claves de acceso guardadas. Estamos esperando la aprobación de Apple. Si tienes una clave de seguridad USB, conéctala y tócala. Si no, cancela y elige otra forma en el sitio.
       *[other] { -brand-short-name } no puede usar claves de acceso guardadas. Si tienes una clave de seguridad USB, conéctala y tócala. Si no, cancela y elige otra forma en el sitio.
    }
