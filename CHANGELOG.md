# Changelog

Each release of `runreal` has a section here, newest first. Releases and
their binaries are at
[github.com/runreal/cli/releases](https://github.com/runreal/cli/releases).

## 2.0.0

The RUNREAL platform CLI, rewritten. It replaces the 1.x CLI, which stays on
the [`1.x` branch](https://github.com/runreal/cli/tree/1.x). `runreal.json`
replaces the 1.x `runreal.config.json`.

### Install

- A single binary for macOS (Apple silicon), Linux (x64, arm64) and Windows
  (x64), installed by `install.sh` or `install.ps1`. The installers check
  each download against the release's `SHA256SUMS`.
- The npm package `@runreal/cli` for Node.js 22.12 or newer, which also runs
  with `npx @runreal/cli`.

### Commands

- `auth`: device sign-in in the browser, email and password, a stored API
  token, `RUNREAL_API_TOKEN` for CI, and sign-in that a coding agent starts
  for a person (`--login-hint`). Tokens are kept in the OS keychain.
- `setup`: guided onboarding for Universal UBA, RUNREAL Sandboxes and Horde.
- `horde`: hosted Horde deployments, any Horde server's REST API, robot
  profiles for tools and CI (`horde auth login --robot`), and `horde mcp`, an
  MCP server for one Horde server.
- `uba`: Universal UBA, and `uba configure` for this machine.
- `builds`: build distribution metadata, and `push`, `pull`, `verify` and
  `archive` through `runreal-builds`.
- `sandbox`: start and drive RUNREAL Sandboxes, with an MCP bridge to the
  editor (`sandbox mcp-config`).
- `project`, `engine`, `task` and `config`: local Unreal projects and engines,
  and tasks from `runreal.json`.
- `org`, `tokens`, `robots`, `billing` and `api`: the organization, API
  tokens, robots, credits and raw access to each API procedure.
- For coding agents: JSON output by default under an agent or in CI, stable
  exit codes, and `commands`, `schema` and `search` describe every command.
