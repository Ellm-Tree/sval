# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = { $hostname } a demandé une clé d’accès ou une clé de sécurité
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] { -brand-short-name } ne peut pas encore utiliser Touch ID ni les clés d’accès enregistrées. Nous attendons l’approbation d’Apple. Si vous avez une clé de sécurité USB, branchez la clé et touchez-la. Sinon, annulez et choisissez une autre méthode sur le site.
       *[other] { -brand-short-name } ne peut pas utiliser les clés d’accès enregistrées. Si vous avez une clé de sécurité USB, branchez la clé et touchez-la. Sinon, annulez et choisissez une autre méthode sur le site.
    }
