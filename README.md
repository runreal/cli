# @runreal/cli

![RUNREAL CLI](https://raw.githubusercontent.com/runreal/cli/main/assets/hero.png)

`runreal` is the RUNREAL platform CLI for Managed Horde, Universal UBA,
RUNREAL Sandboxes, build distribution, and local Unreal Engine projects. It is
built for both people and coding agents, with automatic JSON output when piped
or running under an agent, stable exit codes, and built-in command discovery.

[Website](https://runreal.dev) · [Releases](https://github.com/runreal/cli/releases) · [Changelog](CHANGELOG.md) · [Issues](https://github.com/runreal/cli/issues)

## Installation

macOS (Apple silicon) and Linux (x64, arm64):

```sh
curl -fsSL https://raw.githubusercontent.com/runreal/cli/main/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/runreal/cli/main/install.ps1 | iex
```

npm (Node.js 22.12 or newer):

```sh
npm install -g @runreal/cli
# or run without installing
npx @runreal/cli <command>
```

The standalone installers download a single binary, verify it against the
release `SHA256SUMS`, and install it to `~/.runreal/bin`. Pass a version to pin
a release (`sh -s -- 2.0.0`, or `$v = "2.0.0"` before running `install.ps1`),
set `RUNREAL_INSTALL` to change the install directory, or use npm on Intel Macs
and Alpine Linux. On slim Linux containers without `libatomic`, install
`libatomic1` (Debian/Ubuntu) or `libatomic` (Fedora/RHEL).

The legacy 1.x CLI (`runreal.config.json`) remains on the
[`1.x` branch](https://github.com/runreal/cli/tree/1.x).

## Quick Start

Sign in and run guided setup for a product:

```sh
runreal auth login
runreal setup --tool uba
```

For CI and coding agents, export an API token from the dashboard (the CLI stores
nothing on disk):

```sh
export RUNREAL_API_TOKEN=hrd_...
runreal auth whoami
```

Common workflows:

```sh
# Configure Universal UBA for UnrealBuildTool on this machine
runreal uba configure

# Start a cloud Unreal Editor sandbox and connect an MCP client
runreal sandbox create demo --role editor --wait
runreal sandbox mcp-config demo > .mcp.json
runreal sandbox desktop demo
runreal sandbox delete demo --yes

# Connect to any Horde server and inspect jobs or launch Horde MCP
runreal horde auth login https://horde.studio.com --name studio
runreal horde jobs list --stream-id ue5-main --limit 10
runreal horde mcp-config studio > .mcp.json

# Build or cook a local Unreal project
runreal project build
runreal project cook

# Manage build distribution metadata and transfers
runreal builds list --project game --channel main
runreal builds pull game/main ./client

# Machine-readable discovery for coding agents
runreal commands --json
runreal agent skill
```

## Commands

| Command    | Description                                                                   |
| ---------- | ----------------------------------------------------------------------------- |
| `auth`     | Sign in (`login`), sign out (`logout`), inspect credentials (`whoami`), profiles |
| `setup`    | Guided onboarding for Universal UBA, RUNREAL Sandboxes, and Managed Horde     |
| `horde`    | Managed Horde deployments, any Horde server's REST API, robots, and Horde MCP |
| `uba`      | Universal UBA status, settings, tokens, usage, workers, and `uba configure`   |
| `sandbox`  | Create, drive, stream desktop, share links, and attach MCP to RUNREAL Sandboxes |
| `builds`   | Build distribution projects, channels, pins, retention, shares, and transfers |
| `project`  | Local Unreal project build, clean, cook, package, run, plugins, and profiles  |
| `engine`   | Resolve, install, update, register, and run Unreal Engine tools (UBT / UAT)   |
| `task`     | List and run project tasks defined in `runreal.json`                          |
| `org`      | Organization members, invitations, and role permissions                       |
| `tokens`   | List, create, and revoke organization API tokens                              |
| `robots`   | Manage non-human Horde robot identities and credentials                       |
| `billing`  | Billing status, credits, and invoices                                         |
| `api`      | List, inspect JSON Schema, and call API procedures directly                   |
| `agent`    | Print a `SKILL.md` guide for coding agents (`runreal agent skill`)            |
| `config`   | View and update user CLI settings                                             |
| `commands` | Full machine-readable command, flag, and exit code manifest                   |
| `schema`   | Flags and input/output JSON Schema for a command or procedure                 |
| `search`   | Search commands by keyword                                                    |
| `health`   | Check API reachability without signing in                                     |
| `version`  | Print the CLI version and check `PATH` for colliding `runreal` binaries       |

Run `runreal <command> --help` for full usage and flags, or add `--json` to get
the command schema. Output defaults to JSON when stdout is not a terminal, in
CI, or under a coding agent; pass `--no-json` to force human output.

Key environment variables:

- `RUNREAL_API_TOKEN` — API token (`hrd_...`), overrides stored logins
- `RUNREAL_API_URL` — API origin (default `https://api.runreal.dev`)
- `RUNREAL_PROFILE` — stored login profile (default `default`)
- `RUNREAL_OUTPUT` — set to `json` to always print JSON
- `RUNREAL_HORDE_SERVER` — Horde profile or URL for `horde` commands
- `RUNREAL_ROBOT_ID`, `RUNREAL_ROBOT_TOKEN` — robot credentials for CI
- `RUNREAL_PROJECT`, `RUNREAL_ENGINE` — local Unreal project and engine paths
- `RUNREAL_BUILDS_BIN` — path to `runreal-builds` for `builds push|pull|verify|archive`
- `RUNREAL_DEBUG` — print stack traces on unexpected errors
- `RUNREAL_PATH_CHECK` — `0` disables checking `PATH` for another `runreal`

## Development

This repository publishes prebuilt binaries, installers, and release notes for
`@runreal/cli`. Report bugs or request features in
[GitHub Issues](https://github.com/runreal/cli/issues).

Helpful commands when integrating with or debugging the CLI:

```sh
# Inspect every command, flag, environment variable, and exit code
runreal commands --json

# Check connectivity against a custom or local API server
RUNREAL_API_URL=http://127.0.0.1:8080 runreal health

# Print full stack traces on unexpected errors
RUNREAL_DEBUG=1 runreal <command>

# Check which `runreal` binary comes first on PATH
runreal version --json
```

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## License

MIT — see [LICENSE](LICENSE).
