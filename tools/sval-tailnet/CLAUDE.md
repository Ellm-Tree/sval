# sval-tailnet: rules for contributors

`tools/sval-tailnet` builds `sval-tailnet`, a standalone Go program on
Tailscale's `tsnet`: Sval's own node on the owner's tailnet, which serves MCP
over HTTPS and relays each session to an `sval-mcp` started with `--tailnet`
(`docs/superpowers/specs/2026-12-03-tailnet-agents-design.md`). Sval talks to
it only through files in `<profile>/sval-agents/tailnet/`
(`SvalTailnet.sys.mjs`).

**Every build carries `-tags ts_omit_logtail`:** builds, tests, vet and the
license notices alike. Without the tag `tsnet` links its log upload, which
contacts `log.tailscale.com` (CONTRIBUTING.md hard rule 4).
`scripts/check-package.sh` fails a package whose helper carries the
uploader's "log upload of" message. The host name itself stays in Linux and
Windows builds, in a `tlsdial` check that dials nothing.

    cd tools/sval-tailnet
    go test -tags ts_omit_logtail ./...
    go vet -tags ts_omit_logtail ./...
    gofmt -l .

`go.mod` states the Go it needs. A Go on PATH older than that fetches the
stated toolchain itself, through Go's default `GOTOOLCHAIN`.
`scripts/fetch-go.py <dir>` puts the pinned Go in `<dir>/go` and prints its
`bin` directory, checked against go.dev's SHA-256. CI's image, its macOS and
Windows jobs and GitLab's license check take Go from it, and it fetches and
checks the archive on every run. Three pins state one Go and move together,
by hand: `go.mod`'s `go` line, `fetch-go.py`'s `VERSION` and `SHA256`, and
the `golang:` image of `.gitlab-ci.yml`'s `sval-tailnet` job.
`renovate.json` leaves all three alone, since Renovate can't write the
checksums.

Every package carries the helper beside the browser binary, where Sval and
the login item start it: `scripts/stage-sval-tailnet.sh` runs
`scripts/stage-program.py`, which builds it with `CGO_ENABLED=0`, the tag,
`-trimpath` and the browser's build id (`main.build`, which the helper logs
as it starts), for the GOOS and GOARCH of the tree's Rust target, and puts
it where `patches/package-sval-tailnet.patch` names it.
`scripts/build.sh` stages it after every build. Locally, run
`stage-sval-tailnet.sh` after a fast build, before a test that starts the
helper.

CI tests it in the `sval-tailnet` job on Linux, and its Windows lock in
`windows-test`. **After a module change, run
`scripts/generate-app-license.py`:** about:license carries the notices of
every module the helper compiles in, and CI fails until the block is
regenerated.

Never run the helper against a real profile or a real tailnet on a
developer's machine to test a change: it enrolls a node and contacts
Tailscale. The Go tests use no network. The one exception is the capture
below, run by hand on the owner's own tailnet.

## Recorded fixtures

`testdata/tailnet/<scenario>.json` holds what a real tailnet said, cut to
a small sample: the messages the helper's watch acts on, the statuses and
WhoIs answers it reads, and for the relay each HTTP exchange. The replay
tests (`replay_real_test.go`) play them back through `nodeClient` and
`WhoIsFunc`. `TestFixtures` fails on a record that no longer fits
tailscale.com's types, and on any login, name, address or browsed URL
outside the stand-ins. **Re-record when a tailscale.com bump fails it with
"re-record"**, or when a release changes how sign-in, status, WhoIs or
sign-out behaves, which the types can't show. Any other bump keeps the
fixtures.

Only the owner records, by hand, on their own tailnet. The tools build
only with the `capture` tag, which CI never sets, and raw captures stay in
`.scratch/`. Run the scenarios in this order, each with `-state
../../.scratch/capture/state` after the first:

    cd tools/sval-tailnet
    go test -count=1 -timeout 0 -tags 'ts_omit_logtail capture' -run '^TestCapture$' -v . \
      -args -out ../../.scratch/capture -scenario signin-fresh   # then restart, peers, relay, logout

For `relay`, point the agent at the URL the capture prints and tell it to
"call the echo tool with 'hello'", then press Ctrl-C. Its sessions reach
the echo shim, so no Sval is involved. After `logout`, remove
`sval-capture` in the admin console. Then scrub and trim into testdata:

    go test -count=1 -tags 'ts_omit_logtail capture' -run '^TestScrub$' -v . \
      -args -in ../../.scratch/capture -out testdata/tailnet
