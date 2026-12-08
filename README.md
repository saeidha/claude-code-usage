<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
    <img alt="claude-usage" src="docs/logo-light.svg" width="420">
  </picture>
</p>

# claude-code-usage

![Version 1.0.0](https://img.shields.io/badge/version-1.0.0-D97757.svg)
[![License: MIT](https://img.shields.io/badge/License-MIT-D97757.svg)](LICENSE)
![Shell: bash](https://img.shields.io/badge/shell-bash-4EAA25.svg)
![Platform: macOS | Linux](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey.svg)
![For Claude Code](https://img.shields.io/badge/for-Claude%20Code-D97757.svg)

A single-file terminal dashboard for Claude Code token usage.

- Browse usage by **project → session → model**, with colors and share bars.
- See your **5-hour and 7-day account windows**: percent used, reset time, and per-model usage inside each window.
- **Delete sessions** from the TUI: move to a backup folder (recoverable) or delete permanently.
- Plain-text `report` and `limits` commands, plus CSV export.

Everything is one Bash script (`claude-usage`) that embeds its Python helper. No install of packages is needed.

## Quick install

```sh
curl -fsSL https://raw.githubusercontent.com/saeidha/claude-code-usage/main/install.sh | bash
```

## Screenshots

### Projects

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/projects-dark.png">
  <img alt="Projects view" src="docs/screenshots/projects-light.png" width="860">
</picture>

### Sessions in a project

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/sessions-dark.png">
  <img alt="Sessions view" src="docs/screenshots/sessions-light.png" width="860">
</picture>

### Models in a session

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/detail-dark.png">
  <img alt="Session detail view" src="docs/screenshots/detail-light.png" width="860">
</picture>

### All models

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/all-models-dark.png">
  <img alt="All models view" src="docs/screenshots/all-models-light.png" width="860">
</picture>

### Account limits (5-hour and 7-day)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/limits-dark.png">
  <img alt="Account limits view" src="docs/screenshots/limits-light.png" width="860">
</picture>

### Startup

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/splash-dark.png">
  <img alt="Startup splash screen" src="docs/screenshots/splash-light.png" width="860">
</picture>

## Requirements

- macOS or Linux with **bash**, **python3**, **awk**, **tput** (all standard on macOS).
- **jq** only for the status line hook (`brew install jq`).

## Install

One command. It downloads the script to `~/.local/bin/claude-usage`, shows the version, and shows a progress bar while it downloads:

```sh
curl -fsSL https://raw.githubusercontent.com/saeidha/claude-code-usage/main/install.sh | bash
```

Run the same command again to update. The installer prints `Updating claude-usage <old> -> <new>` when a previous version exists.

Options (environment variables for the installer):

- `CLAUDE_USAGE_BIN=/some/dir` installs to another directory (default `~/.local/bin`).

The installer only copies the file. It does not change any shell config. Open a new terminal (or run `exec $SHELL`), then check:

```sh
command -v claude-usage              # should print /Users/<you>/.local/bin/claude-usage
claude-usage doctor                  # checks dependencies, data location and the status line hook
```

### If `claude-usage` is not found

The command is only found when `~/.local/bin` is in your `PATH`. Check with:

```sh
echo "$PATH" | tr ':' '\n' | grep -x "$HOME/.local/bin"
```

If nothing is printed, add this line once to your shell's startup file and open a new terminal:

- zsh (default on macOS): `~/.zshrc`
- bash: `~/.bashrc` on Linux, `~/.bash_profile` on macOS

```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc    # or ~/.bashrc / ~/.bash_profile
```

Each shell reads only its own file, so a line in `~/.bashrc` does not apply in zsh, and the reverse is also true. If you use both, add the line to both.

Prefer to inspect the script first? Download `claude-usage` from the repo and run `./claude-usage install` from the folder you saved it in. You can also run it in place without installing: `./claude-usage`.

## Quick start

```sh
claude-usage                  # interactive TUI
claude-usage report           # plain-text report of everything
claude-usage limits           # 5h / 7d windows
claude-usage doctor           # check setup
```

## Commands

| Command | What it does |
| --- | --- |
| `claude-usage` / `claude-usage tui` | Interactive TUI (needs a terminal). |
| `claude-usage report [--project NAME] [--since YYYY-MM-DD] [--csv FILE]` | Totals by model, by project, and top sessions. `--csv` writes one row per API message. |
| `claude-usage limits` | 5-hour and 7-day window usage, reset times, per-model and per-session usage with EST.COST inside each window. Needs the snapshot (see below). |
| `claude-usage install-snapshot` | Adds a small block to your status line script that saves rate-limit data. Idempotent; makes a backup first. |
| `claude-usage doctor` | Checks dependencies, data location, and the status line hook. |
| `claude-usage install [DIR]` | Copies the script to `DIR` (default `~/.local/bin`). |
| `claude-usage help` / `version` | Help and version. |

The TUI refreshes itself every 3 seconds (see `CLAUDE_USAGE_TICK`), so the current session and the account windows update while you work. The header shows the last refresh time.

## TUI keys

| Key | Action |
| --- | --- |
| `↑` / `↓` or `j` / `k` | Move selection |
| `PgUp` / `PgDn` | Page up / down |
| `Enter` | Open project → session → models |
| `Esc` or `b` | Go back one level |
| `p` | Projects (home) |
| `g` | All models, summed |
| `a` | Account limits (5h / 7d) |
| `i` | In the account limits view: open Claude Code in this terminal (returns to the dashboard when claude exits) |
| `r` | Reload all data |
| `d` | Move selected session to backup (asks `[y/N]`) |
| `D` | Delete selected session forever (you type the first 8 characters of its id) |
| `q` | Quit |

Session titles come from Claude Code: the name you set with `/rename`, else the auto title, else the last prompt.

## Account limits (5-hour and 7-day windows)

Claude Code does not store the account's rate-limit state in its transcripts. It only passes it to the **status line** script on each refresh. So the dashboard needs a small snapshot:

1. Run `claude-usage install-snapshot`. It writes a block into `~/.claude/statusline-command.sh` (backup is kept as `statusline-command.sh.claude-usage.bak`).
2. Send any message in Claude Code. The status line runs and writes `~/.claude-usage/rate-limits.json`.
3. Run `claude-usage limits` or press `a` in the TUI.

Notes:

- The snapshot only updates when the status line runs (after Claude activity). If it is old, the dashboard warns you.
- Window start is estimated as `reset time − window length`, so per-window totals are approximate.
- Rate-limit data is only present for accounts whose status line receives `rate_limits` (subscription plans).

## Deleting sessions

A session consists of:

- `~/.claude/projects/<project>/<id>.jsonl`
- `~/.claude/projects/<project>/<id>/` (sub-agent files, if any)
- `~/.claude/file-history/<id>`
- `~/.claude/session-env/<id>`

`d` moves these to `~/.claude-usage/deleted-sessions/<timestamp>-<id>/`. Move them back to restore the session. `D` removes them permanently. Deleted sessions can no longer be resumed with `/resume`. Global history (`~/.claude/history.jsonl`) and `stats-cache.json` are not touched.

If a session is still running in another terminal, do not delete it.

## Configuration

| Variable | Default | Meaning |
| --- | --- | --- |
| `CLAUDE_HOME` | `~/.claude` | Claude Code config directory |
| `CLAUDE_PROJECTS` | `$CLAUDE_HOME/projects` | Transcript root |
| `CLAUDE_USAGE_DIR` | `~/.claude-usage` | Data directory (snapshot, deleted sessions) |
| `CLAUDE_RATE_LIMITS` | `$CLAUDE_USAGE_DIR/rate-limits.json` | Snapshot file |
| `CLAUDE_USAGE_TICK` | `3` | TUI live-refresh interval in seconds. The TUI re-reads data only when a transcript or the snapshot changed. |
| `CLAUDE_USAGE_PRICES` | `$CLAUDE_USAGE_DIR/prices.tsv` | Price table (USD per million tokens), created on first run and editable |
| `NO_COLOR` | unset | Disable colors (also automatic when output is not a terminal) |

## Uninstall

The uninstaller is not automatic. Run these steps:

1. Remove the status line hook (only if you ran `install-snapshot`). This deletes the managed block from your status line script:

   ```sh
   sed -i '' '/^# >>> claude-usage snapshot/,/^# <<< claude-usage snapshot/d' ~/.claude/statusline-command.sh
   ```

   On Linux, drop the `''` after `-i`. To restore the exact original file instead, copy `~/.claude/statusline-command.sh.claude-usage.bak` back over it.

2. Remove the script:

   ```sh
   rm -f ~/.local/bin/claude-usage
   ```

3. Remove the data folder (snapshot, price table, and sessions moved to backup by `d`). Skip this step if you want to keep the backed-up sessions:

   ```sh
   rm -rf ~/.claude-usage
   ```

4. Optional: remove the backup of the status line script and the `PATH` line you added to `~/.zshrc` (or `~/.bashrc` / `~/.bash_profile`).

Your Claude Code transcripts in `~/.claude/projects` are not touched.

## How it works

- Reads every `*.jsonl` under the projects root, takes `message.usage` for each assistant message, and de-duplicates by message id (Claude Code writes one line per content block, each repeating the usage).
- Totals: input, output, cache read, cache write, per model / project / session, plus an estimated cost (EST.COST).
- Nothing is sent anywhere. Everything is computed from local files.

## Limitations

- EST.COST is an estimate from list prices in `prices.tsv` (5m/1h cache writes and cache reads priced separately; Haiku 5.5 prompt-size tier applied). Batch, fast-mode and data-residency multipliers are not applied. Models missing from `prices.tsv` count as $0 and are reported.
- Usage that happened on other machines is not visible unless its transcripts are local.
- The TUI needs a real terminal; use `report` in scripts.

## License

MIT. See [LICENSE](LICENSE).
