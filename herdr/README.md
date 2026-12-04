# Herdr

[Herdr](https://herdr.dev) is a persistent terminal multiplexer built for
human + AI-agent workflows. A background server keeps sessions alive, and each
session can hold workspaces, tabs and panes running local shells or coding
agents.

This repository ships a proven configuration. The installer deploys it to
`~/.config/herdr/config.toml` when you choose **herdr** as your multiplexer.

## Installation

```bash
curl -fsSL https://herdr.dev/install.sh | sh
```

The official script verifies the SHA-256 checksum and installs the binary to
`~/.local/bin/herdr`. Update it later with:

```bash
herdr update
```

## Configuration

| Repo path               | System path                     |
| ----------------------- | ------------------------------- |
| `herdr/config.toml`     | `~/.config/herdr/config.toml`   |

The deployed config uses:

- **Theme:** Gruvbox
- **Prefix:** `Ctrl+Space`
- **Shell:** `/usr/bin/zsh` in login mode
- **Sidebar toggle:** `prefix+b`
- **Pane navigation:** `prefix+h/j/k/l`
- **Splits:** `prefix+v` (vertical), `prefix+-` (horizontal)
- **Tabs:** `prefix+c`, `prefix+1..9`, `prefix+n` / `prefix+p`
- **Workspaces:** `prefix+w` picker, `prefix+Shift+n` new, `prefix+Shift+d` close
- **Detach:** `prefix+q`, **reload config:** `prefix+Shift+r`, **help:** `prefix+?`

Runtime state (`session.json`, `session-history.json`, `session-snapshots/`,
logs, installed plugins) stays under `~/.config/herdr/` and is intentionally
**not** versioned.

## Optional: Annotate plugin

The committed config contains `[[keys.command]]` bindings that invoke the
[Annotate](https://github.com/plannotator/herdr-annotate) plugin for reviewing
code changes (`prefix+a`, `prefix+m`, `prefix+d`, `prefix+Shift+o`). Install it
after herdr is available:

```bash
herdr plugin install plannotator/herdr-annotate
```

Without the plugin, those four bindings do nothing; the rest of the config
works normally. Manage plugins with `herdr plugin list`, `herdr plugin update`
and `herdr plugin uninstall annotate`.

## Sessions

```bash
herdr                        # Launch or attach the default session
herdr --session work         # Launch or attach a named session
herdr session list           # List sessions (name, status, socket)
herdr session attach work    # Attach to a session
herdr session stop work      # Stop a session, keeping its state
herdr session delete work    # Delete a session
```

The server starts on demand. `herdr` is therefore enough for both a fresh SSH
connection and returning to a detached session.

## Integration in this repo

- **Installer:** `install/02-cli-tools.sh` installs herdr only when the
  multiplexer choice is `herdr`.
- **Sway:** `$mod+Shift+Return` runs `bin/sessionizer`, which launches herdr.
  Sway autostart calls `sessionizer --daemon`, a no-op for herdr because the
  server starts with the first client.
- **Shell:** `.zshrc` defines `h`, `hls`, `ha`, `hstop` and `ts` when herdr is
  the selected multiplexer.
- **Selection file:** `~/.dotfiles_multiplexer` stores `herdr` or `tmux` so the
  shell, `dot-sync` and Sway all agree without extra configuration.

## tmux compatibility

Both multiplexers are supported, but only one is installed and deployed at a
time. To switch, rerun `./install.sh` and choose the other option; the previous
config is backed up in `~/.dotfiles_backup/`.
