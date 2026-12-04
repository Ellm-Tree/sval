#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Write the VMP signature Widevine checks a host binary against, with castLabs'
# EVS signing service, and verify it. The Widevine CDM reads each signature
# when it loads, through Gecko's VerifyCdmHost_0 call (GMPChild's
# MakeCDMHostVerificationPaths names the files), and without valid ones
# license servers report the browser as tampered with and streaming services
# refuse it.
#
# The password comes from the environment, so it never appears in a process
# list. EVS caches its login tokens in EVS_CONFIG_FILE and its signatures in
# EVS_CACHE_FILE; both must name a directory the caller deletes, so neither
# outlives the job. Signatures are streaming-only: a persistent-license
# signature is never requested.
#
# Usage: vmp-sign.py [--intermediate] BINARY SIGNATURE
#   EVS_ACCOUNT_NAME  the EVS account granted signing rights
#   EVS_PASSWORD      its password
#   EVS_CONFIG_FILE, EVS_CACHE_FILE
#                     where EVS keeps its tokens and its cache
import argparse
import os
import sys


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--intermediate",
        action="store_true",
        help="sign a binary the CDM's host process loads, not the host itself",
    )
    parser.add_argument("binary")
    parser.add_argument("signature")
    args = parser.parse_args()

    for name in ("EVS_ACCOUNT_NAME", "EVS_PASSWORD", "EVS_CONFIG_FILE", "EVS_CACHE_FILE"):
        if not os.environ.get(name):
            sys.exit(f"error: vmp-sign.py needs {name}")
    os.environ["EVS_NO_ASK"] = "1"

    from castlabs_evs.vmp import STREAMING_SIGNATURE, VMP

    vmp = VMP(no_ask=True)
    vmp.sign(
        args.binary,
        args.signature,
        kind=STREAMING_SIGNATURE,
        intermediate=args.intermediate,
        force=True,
        account_name=os.environ["EVS_ACCOUNT_NAME"],
        passwd=os.environ["EVS_PASSWORD"],
    )
    vmp.verify(
        args.binary,
        args.signature,
        kind=STREAMING_SIGNATURE,
        intermediate=args.intermediate,
    )


if __name__ == "__main__":
    main()
