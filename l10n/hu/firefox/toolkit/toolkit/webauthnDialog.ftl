# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

webauthn-user-presence-prompt = A(z) { $hostname } jelkulcsot vagy biztonsági kulcsot kért
webauthn-user-presence-prompt-hint =
    { PLATFORM() ->
        [macos] A { -brand-short-name } még nem tudja használni a Touch ID-t és a mentett jelkulcsokat. Az Apple jóváhagyására várunk. Ha van USB-s biztonsági kulcsa, csatlakoztassa, és érintse meg. Ellenkező esetben kattintson a Mégse gombra, és válasszon más módot a webhelyen.
       *[other] A { -brand-short-name } nem tudja használni a mentett jelkulcsokat. Ha van USB-s biztonsági kulcsa, csatlakoztassa, és érintse meg. Ellenkező esetben kattintson a Mégse gombra, és válasszon más módot a webhelyen.
    }
