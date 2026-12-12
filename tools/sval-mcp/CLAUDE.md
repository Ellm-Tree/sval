# sval-mcp: rules for contributors

`tools/sval-mcp` builds `sval-mcp`, a standalone Rust program: a stdio MCP
server that an agent runs to drive Sval. It finds Sval through
`<profile>/sval-agents/port.json` and proves both ends hold the port file's
token before anything else is sent.

    cd tools/sval-mcp && cargo build --release
    tools/sval-mcp/target/release/sval-mcp --profile <sval profile directory>

Without `--profile`, the shim uses Sval's data directory, the one every
install starts on (`src/install.rs`). A shim staged into a macOS dev build
uses that worktree's `build/dev-profile`, the profile `run.sh` starts it on,
and starts it with `run.sh`'s data directories. A tool call that finds Sval
closed starts the Sval the shim came with in the background and waits for its
port (`src/launch.rs`); one that finds Sval holding the profile with no port
file answers `access_off`. A session with a secret starts Sval silently,
with none of the user's windows, and one that must pair starts it with them,
where the pairing question shows. A tool list never starts Sval, except a
first one in `--tailnet` mode: tailnet sessions save the last list Sval gave
in the helper's directory and answer from it while Sval is closed.

An MCP client runs that command itself. CI tests it in the `sval-mcp` job,
and `browser_sval_mcp_end_to_end.js` runs the shim against a real Sval on
every platform, through the listener, the handshake and the pairing alert.
Each test job stages the shim first; locally, run `stage-sval-mcp.sh` before
that file.

On macOS, AI apps run Sval's copy of the shim in its application data
directory, which Sval writes on every start with `sval-mcp.install` beside
it naming the bundle to start (decision 2052, `src/install.rs`). It starts a
packaged Sval only once `codesign` verifies the bundle, and answers
`sval_installing` when it never does (`src/launch.rs`).

Every package carries it beside the browser binary: `scripts/check-package.sh`
(`mach package`, then a check that Sval's files are in the package) runs
`scripts/stage-sval-mcp.sh`, which builds it for the tree's target with the
browser's build id (`sval-mcp --version` prints it) and puts it in `dist/bin`,
where the package manifest names it.

Only the shim speaks MCP's versions (`src/mcp.rs`). It answers `initialize`,
`server/discover` and `ping` itself, sends Sval tool lists and tool calls
alone, each with who the agent's client is, and gives Sval's bare result the
shape the agent's version wants. `scripts/check-agent-wire.py` checks that
the two sides state the handshake version, the port file and the frame limit
alike.

The handshake's `hello` is the wire protocol's version; Sval accepts its own
and the one before, and refuses an older shim as `outdated`. Bump it only for
a change an older shim cannot speak, on both sides at once.

`--tailnet` is the mode `sval-tailnet` starts the shim in, one shim per MCP
session over Tailscale (`tools/sval-tailnet/CLAUDE.md`). The caller comes in
the `SVAL_MCP_CALLER` variable, kept off the command line other local users
can read: JSON naming the caller's `login`, `node`, `device`, `tags` and
`client`, all five, and
the handshake carries it as `caller`, so Sval applies its tailnet rules to
that caller. A tailnet session connects as the one Tailscale access pairing,
whose secret Sval writes when the owner turns Tailscale access on, and never
pairs: a missing or refused secret ends the connection and leaves the file
alone (`src/bridge.rs`).

On macOS and Linux a shim whose own file an update replaces with another
build executes that build in its place between requests, handing it the
agent's session (`src/update.rs`); on Windows it runs until the agent
restarts it.
