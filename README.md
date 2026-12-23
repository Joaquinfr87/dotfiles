<p align="center">
  <img src="Pictures/banner.png" alt="Dotfiles Banner" width="100%">
</p>

# Dotfiles — Sway + Noctalia v5 & SSH Servers

Modular, polished and professional work environment for **Debian 13 (trixie)** with the **Gruvbox Material Dark** palette.

The project includes a **guided 100% CLI installer** where you can customize your environment (Desktop or Server), pick your favorite prompt (**Starship** or **Oh My Zsh + p10k**), choose your terminal multiplexer (**herdr** or **tmux**), and toggle `[X]` / `[ ]` checkboxes for the extra tools you want (**Node.js, pnpm, Docker, OpenCode, Freebuff, Codex, AGY, Discord (Concord), rmpc + MPD, Monkeyterm**).

> **No external dependencies such as GNU Stow:** synchronization is done with clean copies (`cp`) managed by [`bin/dot-sync`](bin/dot-sync) with **automatic backups** in `~/.dotfiles_backup/`.

> **Debian 13 only:** the installer deliberately supports only Debian 13 (trixie). Other distributions are rejected by a version guard instead of being partially supported.

---

## 🚀 Step-by-Step Installation

### Step 0: Prerequisites on a Clean Machine

#### Minimal Debian (netinst)
If you just installed Debian from the minimal image, `sudo` may not be configured. Run this once as `root`:

```bash
su -c "apt update && apt install -y sudo git curl && usermod -aG sudo $USER"
```
*(Log out and back in so the `sudo` group takes effect.)*

#### Machines that already have `sudo`
Just make sure `git` and `curl` are available:

```bash
sudo apt update && sudo apt install -y git curl
```

---

### Step 1: Clone the Repository

Clone over **HTTPS** (no SSH keys or extra configuration required):

```bash
mkdir -p ~/repos && cd ~/repos
git clone https://github.com/Joaquinfr87/dotfiles.git
cd dotfiles
```

---

### Step 2: Start the Guided CLI Installer

Run the main orchestrator:

```bash
./install.sh
```

The installer walks you through the following steps:

#### 1. Environment Selection
```text
>> STEP 1: Environment selection
  1) Full desktop environment (Sway + Noctalia + Greeter + Terminal)
  2) Server environment (terminal only for SSH, no graphical interface)
  3) Synchronize configurations (with automatic backup)
  4) Extra tools menu (filtered by profile)
  5) Reset the system (uninstall and clean the environment)
  6) Exit
```
* **Full Desktop:** installs Sway, Noctalia v5, Noctalia Greeter (`greetd` login), PipeWire audio, the `bluetuith` Bluetooth TUI, Iosevka fonts (IosevkaTerm Nerd Font for the terminal, vanilla Iosevka for the GUI), Kitty and Zen Browser. Monitors are configured manually with the `displays` command (`fzf` picker for external, laptop, extend and mirror layouts). At the end it switches the network backend to **NetworkManager** (disabling `ifupdown`) so Noctalia's network widget and Control Center work out of the box.
* **SSH Server:** installs only CLI tools, Neovim (own config with `vim.pack`), the selected multiplexer (herdr or tmux with persistence) and Git (no graphical packages).

#### Optional `.env` configuration

Copy `.env.example` to `.env` before running the installer to preconfigure names, Git identity, shell, multiplexer, extras and optional API tokens:

```bash
cp .env.example .env
```

`.env` is ignored by Git. Priority is: CLI flags > environment/`.env` > saved choice > interactive prompt. For a non-interactive install:

```bash
./install.sh --desktop --yes          # uses .env or sensible defaults
./install.sh --server --tmux --yes
./install.sh --help
```

Git identity (`GIT_USER_NAME`, `GIT_USER_EMAIL`) is written to `~/.gitconfig.local`. Optional tokens (`OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `OPENCODE_API_KEY`, `GROQ_API_KEY`, `GEMINI_API_KEY`, `OPENROUTER_API_KEY`, `GITHUB_TOKEN`, `CONTEXT7_API_KEY`) are written to `~/.config/dotfiles/secrets.env` with mode `600` and loaded by `.zshrc`; `GROQ_API_KEY` / `GEMINI_API_KEY` power the `ai-ask` popup. They are never copied into the repository. Existing keys in `secrets.env` that are not present in `.env` are preserved. `MONKEYTERM_REPO_URL` overrides the Monkeyterm fork URL.

#### 2. Shell and Prompt Selection
```text
>> STEP 2: Shell and prompt selection
  1) Starship (Recommended — Rust, < 20ms startup, Gruvbox theme)
  2) Oh My Zsh + Powerlevel10k (classic environment with OMZ plugins)
```

#### 3. Terminal Multiplexer Selection
```text
>> STEP 3: Terminal multiplexer selection
  1) herdr (Recommended — agent-native, persistent server, workspaces/tabs)
  2) tmux (classic sessions/windows with resurrect + continuum)
```
* Only the chosen multiplexer is installed and deployed. Choosing **herdr** skips tmux and its plugins; choosing **tmux** skips herdr.
* The choice is saved in `~/.dotfiles_multiplexer`, which the shell, `dot-sync` and Sway read to stay consistent.
* You can preselect it with `./install.sh --herdr` or `./install.sh --tmux`, including combined with `--desktop` / `--server`.

#### 4. Extra Tools Selector (filtered by profile)
```text
>> STEP 4: Extra tools for profile: desktop
  [1] [X] Node.js LTS (JavaScript runtime via NVM)
  [2] [X] pnpm (fast package manager)
  [3] [X] Docker Engine + Docker Compose + Lazydocker
  [4] [X] OpenCode CLI
  [5] [X] Freebuff CLI (AI agent for projects)
  [6] [X] Codex CLI (interactive AI agent)
  [7] [X] Antigravity CLI (agy)
  [8] [X] Discord client (Concord TUI)              # desktop only
  [9] [X] rmpc + MPD (desktop: Noctalia, server: ALSA)
  [10] [X] Monkeyterm typing test (personal fork)
```
* Desktop-only tools (Concord) are hidden on the server profile.
* Tools shared by both profiles adapt automatically: rmpc + MPD uses PipeWire + mpDris2/Noctalia on desktop and ALSA + plain MPD on server.
* The selected extras are saved in `~/.dotfiles_extras`; `dot-sync` deploys only the configs for the selected profile/tools.
* Before installing, a summary is shown and you confirm with `Y/n`. Use `--yes` to skip prompts and run non-interactively.

#### 5. Optional Boot Theme (opt-in)

After the desktop install, the installer asks whether to apply the boot theme. It is optional and can also be run later:

```bash
./install.sh --grub
```

This step installs:

* A **static Gruvbox GRUB theme** (`grub/themes/gruvbox`) using `Pictures/wallpaper3.png`, a plain high-contrast text menu (no opaque menu panel), Iosevka-based fonts when available, an orange highlighted selection and a timeout bar.
* A **Plymouth animated splash** using Plymouth's built-in spinner and Gruvbox colors. GRUB itself has no native animation engine; the animation starts after GRUB hands off to the kernel.
* The `splash` kernel option, `GRUB_GFXMODE=1920x1080,auto`, `GRUB_TERMINAL_OUTPUT=gfxterm` and `GRUB_TIMEOUT_STYLE=menu`.

The original `/etc/default/grub` is saved to `/etc/default/grub.dotfiles-backup` before any change. A reboot is required. To undo it:

```bash
sudo ./install/10-grub.sh --remove
```

> [!NOTE]
> GRUB 2 does not support animated GIF/video themes. Only the timeout progress bar moves inside GRUB; the looping animation is Plymouth.

---

### Step 3: Configure an SSH Key for GitHub (Optional)

After the installation, if you want to `git push` to your repositories without passwords:

```bash
# 1. Generate a modern Ed25519 key
ssh-keygen -t ed25519 -C "you@email.com"

# 2. Start the agent and add the key
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# 3. Copy the public key:
# On Desktop (Wayland):
cat ~/.ssh/id_ed25519.pub | wl-copy

# On an SSH server (print it on screen to copy it):
cat ~/.ssh/id_ed25519.pub

# 4. Switch this repository's remote to SSH:
git remote set-url origin git@github.com:Joaquinfr87/dotfiles.git
```
*(Paste the key into: GitHub ➔ Settings ➔ SSH and GPG keys).*

---

## 🔄 Daily Management with `dot-sync` (No GNU Stow)

The [`bin/dot-sync`](bin/dot-sync) command (also available through the `dots` alias) keeps your system and the repository synchronized in both directions, safely:

| Command | Purpose |
| --- | --- |
| `dot-sync status` (or `dots status`) | Show which files are in sync, modified or missing. |
| `dot-sync diff` (or `dots diff`) | Show the exact code differences between your system and the repo. |
| `dot-sync deploy` (or `dots deploy`) | **Repo ➔ System:** deploy configs after creating a **backup** in `~/.dotfiles_backup/`. |
| `dot-sync save` (or `dots save`) | **System ➔ Repo:** copy changes made in `~/.config` back into the repository. |

### Typical workflow:
1. Make a change in your editor (for example in `~/.config/sway/config.d/04-bindings`).
2. Check what changed: `dot-sync diff`
3. Bring the changes into the repository: `dot-sync save`
4. Commit in Git: `git add . && git commit -m "feat: new keybind" && git push`

---

## 🧭 Terminal Multiplexer: herdr or tmux

Both options are supported, but the installer treats them as **mutually exclusive**: only the selected binary, config and plugins are installed.

| | **herdr** (recommended) | **tmux** |
| --- | --- | --- |
| Model | Persistent server + workspaces, tabs and panes | Sessions, windows and panes |
| Prefix | `Ctrl+Space` | `Ctrl+Space` |
| Persistence | Built in (`session list/attach/stop`) | resurrect + continuum |
| Agent-friendly | Yes, designed for AI-agent workflows | Via panes and plugins |
| Config in repo | `herdr/config.toml` | `tmux/tmux.conf` |

The selection is stored in `~/.dotfiles_multiplexer` and consumed by `.zshrc`, `dot-sync` and the Sway dispatcher `bin/sessionizer`. Sway binds `$mod+Shift+Return` to `sessionizer`, which launches herdr or `tmux-sessionizer` accordingly.

Useful herdr commands:

```bash
herdr                      # launch or attach the default session
herdr session list         # list sessions
herdr session attach work  # attach to a named session
herdr update               # update the binary
```

To switch multiplexer later, rerun `./install.sh` and choose the other option. Previous configs are backed up in `~/.dotfiles_backup/`.

> [!NOTE]
> The committed herdr config includes optional **Annotate** plugin bindings (`prefix+a`, `prefix+m`, `prefix+d`, `prefix+Shift+o`). Install the plugin with `herdr plugin install plannotator/herdr-annotate`; without it those bindings are simply inactive. See [`herdr/README.md`](herdr/README.md).

---

## 📁 Repository Layout

```text
dotfiles/
├── bin/                          # Helper commands in your $PATH
│   ├── ai-ask                    # Lightweight streaming AI client (Groq + Gemini fallback)
│   ├── ai-popup                  # Floating Kitty launcher for ai-ask (Sway, $mod+Shift+i)
│   ├── displays                  # Sway output manager (external/laptop/extend via fzf)
│   ├── dot-sync                  # Bidirectional synchronizer with automatic backups
│   ├── opencode-harness          # Scaffolds the per-project OpenCode agent harness
│   ├── sessionizer               # Launches the selected multiplexer (herdr or tmux)
│   └── tmux-sessionizer          # fzf project/session picker for Tmux
├── git/                          # Global Git configuration
│   ├── config                    # .gitconfig with aliases, delta and rebase
│   └── ignore                    # Global .gitignore (.DS_Store, *.local, etc.)
├── herdr/                        # Herdr configuration (selected multiplexer)
│   ├── README.md                 # Setup, keybindings and Annotate plugin notes
│   └── config.toml               # Gruvbox theme, Ctrl+Space prefix, workspaces/tabs
├── install/                      # Modular, idempotent installer scripts (Debian 13)
│   ├── 00-helpers.sh             # Logging, colors and Debian 13 checks
│   ├── 01-base-packages.sh       # Essential packages (git, curl, fzf, ripgrep, direnv, build-essential)
│   ├── 02-cli-tools.sh           # Neovim (bob/tarball), zoxide, eza, bat, lazygit, herdr/tmux
│   ├── 03-shell.sh               # Chosen shell mode only (Starship native Zsh or OMZ + p10k)
│   ├── 04-desktop-packages.sh    # Sway, Wayland, PipeWire, bluetuith, portals
│   ├── 05-noctalia.sh            # Noctalia v5 and Noctalia Greeter (greetd display manager)
│   ├── 06-fonts-wallpapers.sh    # IosevkaTerm (terminal), Iosevka (GUI) and Zen Browser
│   ├── 07-copy-configs.sh        # Deploy configs, Git identity and optional secrets from .env
│   ├── 08-dev-ai-tools.sh        # Profile-aware extras: Node, Docker, AI agents, Concord, rmpc, Monkeyterm
│   ├── 09-nvim.sh                # Bootstrap Neovim plugins, parsers and LSP servers
│   ├── 10-grub.sh                # Optional Gruvbox GRUB theme + Plymouth splash (desktop)
│   └── 11-network-manager.sh     # NetworkManager backend for Noctalia (desktop, disables ifupdown)
├── concord/                      # Discord TUI client (Concord) configuration
│   └── config.toml               # Display, notifications and media settings (no token)
├── grub/                         # Opt-in boot theme (static GRUB + animated Plymouth)
│   ├── themes/gruvbox/           # GRUB theme: wallpaper3 background and theme.txt
│   └── plymouth/                 # Plymouth theme definition (reuses plymouth-themes spinner)
├── kitty/                        # Kitty terminal (Gruvbox Dark theme and CSI-u keys)
│   ├── current-theme.conf
│   └── kitty.conf
├── noctalia/                     # Noctalia v5 configuration
│   ├── config.toml               # Look and feel, colors, shortcuts and launcher
│   └── settings.toml             # Bar, scaling and status plugin configuration
├── noctalia-greeter/             # greetd login manager configuration
│   └── greeter.toml
├── mpd/                          # User-level MPD configuration (Unix socket only)
│   ├── mpd.conf                  # Desktop: PipeWire output
│   └── mpd.server.conf           # Server: ALSA output (terminal only)
├── mpdris2/                      # MPD → MPRIS2 bridge for Noctalia's media widget
│   └── mpDris2.conf              # Connects to the MPD Unix socket and exports cover art
├── nvim/                         # Neovim propio (vim.pack, LSP nativo, fzf-lua, Oil, notas, OpenCode, Gruvbox)
├── opencode/                     # OpenCode: harness por proyecto y configuración global
│   ├── README.md                 # Uso, permisos, comandos y cómo ampliar el harness
│   ├── template/                 # AGENTS.md + .opencode/ (agentes, comandos, contexto, permisos)
│   └── global/opencode.json      # Config global (plugins y proveedor); dot-sync la despliega
├── Pictures/                     # Gruvbox wallpapers and banner
├── rmpc/                         # rmpc terminal music client
│   ├── config.ron                # Connects to the user MPD Unix socket, Gruvbox theme, keybinds
│   └── themes/gruvbox-dark.ron   # Gruvbox Dark theme
├── starship/                     # Starship prompt configuration (Gruvbox Material Dark)
│   └── starship.toml
├── sway/                         # Sway tiling window manager (modular config.d/)
│   ├── config                    # Main file that includes config.d/
│   └── config.d/                 # 00-variables, 01-outputs, 02-input, 03-theme, 04-bindings, 05-floating, 06-autostart
├── tmux/                         # Tmux (used only when selected as multiplexer)
│   ├── README.md                 # Quick start
│   ├── GUIDE.md                  # Extensive tmux guide
│   └── tmux.conf                 # Prefix, copy-mode, resurrect/continuum
├── systemd/                      # User service drop-ins deployed by dot-sync
│   └── user/mpd.service.d/       # Creates the user runtime directory for the MPD socket
├── agents.md                     # AI agent integration guide (OpenCode and Freebuff)
├── .env.example                  # Installer configuration template (profile, shell, extras, Git, tokens)
├── .gitignore                    # Git exclusions (.deb binaries, backups, .env, .freebuff)
├── .zprofile                     # Login environment (runs sway only on tty1 and if present)
├── .zshrc                        # Ultra-fast interactive shell (native Zsh + Starship + direnv)
└── install.sh                    # Main 100% CLI installation orchestrator
```

---

## ⌨️ Key Keybinds (Sway + Wayland)

| Keybind | Action |
| --- | --- |
| `$mod+Return` | Open terminal (**Kitty**) |
| `$mod+Shift+Return` | Open the selected multiplexer (**herdr** or **tmux-sessionizer**) |
| `$mod+Shift+i` | Open the quick AI popup (`ai-popup` / `ai-ask`) |
| `$mod+Shift+b` | Open browser (**Zen Browser**) |
| `$mod+d` | Open the application launcher (Noctalia) |
| `$mod+i` | Open the Control Center (Noctalia) |
| `$mod+comma` | Noctalia settings |
| `$mod+t` | Lock the screen |
| `Ctrl+Alt+Delete` | Session menu (Shutdown / Reboot / Suspend) |
| `Print` / `$mod+Print` | Screenshot region / full screen |
| `$mod+Shift+q` | Close the active window |
| `$mod+f` | Fullscreen |
| `$mod+Shift+space` | Toggle floating / tiling |
| `$mod+1…0` | Switch workspace |
| `$mod+Shift+1…0` | Move window to workspace |
| `$mod+Shift+c` | Reload the Sway configuration |

---

## 🤖 Quick AI Popup (`ai-ask`)

A lightweight terminal client for quick questions (concepts, Spanish↔English translations, Linux commands) that streams answers directly from the provider — no OpenCode agent, tools or sessions involved.

* **Sway / desktop:** press `$mod+Shift+i` to open a small floating Kitty window (`app_id=ai-popup`) centered on the current output. `Esc` closes it, `Ctrl+L` clears the screen, and the arrow keys browse question history. Pressing the shortcut again focuses the existing window instead of opening a duplicate.
* **Terminal / server:** the same client is available as `ai-ask`, both interactively (`ai-ask`) and one-shot (`ai-ask "qué es sha"`), so it also works over SSH in the terminal-only profile.
* **Providers:** **Groq** is the primary provider (`openai/gpt-oss-120b` with low reasoning effort for fast first tokens) and **Gemini** (`gemini-3.5-flash-lite`) is the automatic fallback when `GEMINI_API_KEY` is configured. If Groq fails (rate limit, invalid key, timeout), the request is retried with Gemini.
* **Tokens:** add `GROQ_API_KEY` and optionally `GEMINI_API_KEY` to `.env` and run `./install/07-copy-configs.sh desktop` (or the installer); they are merged into `~/.config/dotfiles/secrets.env` (mode `600`). `ai-ask` reads that file directly, so the popup works from Sway even when the key was not exported in the shell session.

```bash
ai-ask "qué es sha"                       # one-shot question
ai-ask                                    # interactive mode in the terminal
echo "desinterés" | ai-ask                # question from stdin
```

Optional environment variables: `AI_ASK_PROVIDERS` (`groq,gemini`), `AI_ASK_GROQ_MODEL`, `AI_ASK_GEMINI_MODEL`, `AI_ASK_MAX_TOKENS` (default `350`), `AI_ASK_REASONING_EFFORT` (default `low` for `gpt-oss` models) and `AI_ASK_TIMEOUT`.

---

## 🧩 OpenCode Harness (por proyecto)

Minimalist multi-agent harness based on OpenCode V2, kept per project so each repository can define its own workflow, context and permissions. The template lives in `opencode/template/` and the helper `opencode-harness` is deployed to `~/.local/bin` by `dot-sync`:

```bash
opencode-harness init /path/to/project   # add AGENTS.md and .opencode/ without overwriting files
opencode-harness init                    # use the current directory
```

* **Agents:** built-in `build` (single writer/orchestrator), `plan` (read-only planning via `/feature`), `explore` (read-only search subagent) plus `reviewer` (read-only diff review) and `verifier` (runs tests/lint/checks without editing).
* **Commands:** `/feature` (plan with approval), `/check` (verify and fix), `/review` (review current changes) and `/learn` (consolidate rules into `AGENTS.md` and `.opencode/context/`).
* **Model:** nothing is hardcoded; agents inherit the active `opencode-go` model, and any agent can override it with `model: provider/model` in its frontmatter.
* **Context:** concise `AGENTS.md` plus `.opencode/context/` loaded on demand; no mandatory context chains or extra orchestration layer.
* **Global config & plugins:** `opencode/global/opencode.json` is tracked by `dot-sync` (currently the DCP plugin `@tarquinen/opencode-dcp@latest` and the `opencode-go` provider). Install or remove plugins with the OpenCode CLI and save the change back to the repo:
  ```bash
  opencode plugin list
  opencode plugin add <package>
  dot-sync save && git diff opencode/global/opencode.json
  dot-sync deploy                         # on other machines
  ```

See [`opencode/README.md`](opencode/README.md) for permissions, extending agents/commands/skills and plugin notes.

---

## 🖥️ Display Management (`displays`)

Sway outputs are managed manually with the `displays` command (no daemon required). It detects connected outputs and lets you choose a layout interactively with `fzf`:

```bash
displays                  # interactive menu (external / laptop / extend / mirror)
displays status           # show current outputs and their configuration
displays external         # external monitor only (resolution picker)
displays external 1920x1080@60Hz
displays laptop           # enable only the integrated display
displays extend           # all outputs side by side (resolution picker)
displays extend 1920x1080@60Hz
displays mirror           # mirror laptop and external displays
```

Use `displays ls` / `displays status` to inspect the current outputs and their state. The command lives in `bin/displays` and is deployed to `~/.local/bin/displays` by `dot-sync`; it also works from a terminal-only session when Sway is active.

---

## 🎵 Music: rmpc + MPD + Noctalia

The optional **rmpc + MPD** extra sets up a complete terminal music stack that works on both the desktop and server profiles:

* **User-level MPD** (`~/.config/mpd/mpd.conf`): listens only on the user Unix socket `/run/user/<uid>/mpd/socket`, so it never collides with the system MPD or TCP port 6600. Playlists, database and state live in `~/.local/share/mpd/`.
  * **Desktop:** `mpd/mpd.conf` uses PipeWire, and the `systemd/user/mpd.service.d/runtime.conf` drop-in creates the runtime socket directory automatically.
  * **Server:** `mpd/mpd.server.conf` uses ALSA directly; no PipeWire, Noctalia or mpDris2 packages/services are installed or enabled.
* **rmpc** (`~/.config/rmpc/config.ron` + Gruvbox theme): connects to that same Unix socket. `cache_dir` points to `/var/lib/mpd/music/ytdl`, the shared YouTube cache under the MPD library, so downloads are visible to both MPD instances.
* **Noctalia media integration (desktop only)** (`~/.config/mpDris2/mpDris2.conf`): rmpc has no built-in MPRIS support, so **mpDris2** exports the user MPD instance as `org.mpris.MediaPlayer2.mpd`. Noctalia's media widget shows the current title/artist/cover and can play, pause, skip and seek using its normal media controls. Media keys and duplicate notifications are disabled in `mpDris2.conf` because Noctalia handles them.
* The installer enables the user units for the active profile (`mpd.service`, plus `mpDris2.service` on desktop); `dot-sync` rewrites `/home/<user>` and `/run/user/<uid>` while deploying the configs.

```bash
rmpc                 # open the terminal music player
rmpc status          # current track and playback state
systemctl --user status mpd          # desktop + server
systemctl --user status mpDris2      # desktop only
busctl --user status org.mpris.MediaPlayer2.mpd
noctalia msg media toggle            # desktop only
```

---

## 💬 Discord (Concord TUI)

The optional **Discord (Concord)** extra installs [`chojs23/concord`](https://github.com/chojs23/concord), a Rust terminal Discord client, on the **desktop profile** (it is hidden and skipped on servers):

* Installs the runtime libraries required by the official Linux release (`libasound2t64`, `libegl1`, `libpipewire-0.3-0t64`, `libva-drm2`, `libva2`, `xdg-desktop-portal`) plus `mpv` for stream/voice playback.
* Downloads the latest `concord-x86_64-unknown-linux-gnu` release into `~/.local/bin/concord` when the binary is not already available (for example installed via Cargo).
* Deploys `concord/config.toml` to `~/.config/concord/config.toml` with desktop notifications, rich presence and the Gruvbox-compatible UI settings. **No token or credentials are stored in the repository**; the first run authenticates and stores the session locally.

```bash
concord              # launch the Discord TUI
concord --version
```

---

## ⌨️ Monkeyterm (personal fork)

The optional **Monkeyterm** extra installs your personal fork [`Joaquinfr87/monkeyterm`](https://github.com/Joaquinfr87/monkeyterm) on both desktop and server profiles:

* Clones the fork into `~/repos/monkeyterm` if it is not already present. If the checkout already exists, it updates clean checkouts with `git pull --ff-only`; if there are local changes, it builds the current working tree without overwriting them.
* Installs the Rust toolchain (`rustup`, minimal profile) and `build-essential` if they are missing, then builds the release binary with Cargo.
* Installs the binary as `~/.local/bin/monkeyterm`, so `monkeyterm` is available from any terminal (Kitty, tmux, herdr or SSH).

```bash
monkeyterm           # open the typing test
```

The clone URL can be overridden with `MONKEYTERM_REPO_URL` in `.env`.

---

## 🎧 Bluetooth & Terminal Utilities

* **Bluetooth TUI (`bluetuith`)**: run `bluetuith` in any Kitty terminal to scan, pair and connect Bluetooth headphones or peripherals with a lightweight interactive interface.
* **Fast Noctalia startup:** Noctalia registers a Bluetooth agent on startup. If `org.bluez` is not on the bus (because the `bluetooth` kernel module is not loaded), it waits 25 s and delays the whole bar. The installer loads the module, persists it in `/etc/modules-load.d/bluetooth.conf`, enables `bluetooth.service` and hooks it into `multi-user.target`. Verify with:
  ```bash
  systemctl status bluetooth
  cat ~/.cache/noctalia/noctalia.log | grep "startup phase"
  ```
  The `initServices` phase should take milliseconds, not ~25,000 ms.
* **Automatic environments (`direnv`)**: natively integrated into `.zshrc`. It detects `.envrc` files and loads variables or Python/Node virtual environments automatically when you enter your working directories.

---

## 🌐 Network Backend (NetworkManager + Noctalia)

The desktop profile switches Debian's classic `ifupdown` stack to **NetworkManager** in the final installation step (`install/11-network-manager.sh`). Noctalia's network widget and Control Center communicate with NetworkManager through `nmcli` and D-Bus, so this is what makes Wi-Fi, Ethernet, VPN and connection switching work inside the shell.

The installer:

* Installs `network-manager`, `wpasupplicant` and `wireless-regdb`.
* Adds your user to the `netdev` group, so Noctalia can modify system connections without a password prompt.
* Backs up `/etc/network/interfaces`, `/etc/network/interfaces.d` and `wpa_supplicant.conf` under `/var/backups/dotfiles-network-<timestamp>/`.
* Replaces `/etc/network/interfaces` with a loopback-only file and disables `networking.service` (`ifupdown`).
* Enables and starts `NetworkManager`.

> [!IMPORTANT]
> Existing Wi-Fi credentials from `ifupdown` are **not imported automatically**. After the switch, connect to Wi-Fi from Noctalia's Control Center (click the network widget) or run `nmtui`. Wired DHCP connections normally reconnect by themselves.

Run only this step at any time with:

```bash
./install.sh --network
```

Roll back to `ifupdown` at any time with:

```bash
sudo ./install/11-network-manager.sh --restore
```

`uninstall.sh` also performs this rollback automatically when it detects that the installer changed the network backend. It leaves the `network-manager` package installed but disabled, so the machine keeps working through `ifupdown`.

---

## 🔒 Local Variables and Customizations

To keep tokens, API keys or private paths out of the public repository:
* **Installer config:** copy `.env.example` to `.env`. `.env` is ignored by Git and can set `DOTFILES_PROFILE`, `DOTFILES_SHELL`, `DOTFILES_MULTIPLEXER`, `DOTFILES_EXTRAS`, `GIT_USER_NAME`, `GIT_USER_EMAIL`, `MONKEYTERM_REPO_URL` and optional API tokens.
* **Git identity:** `GIT_USER_NAME` / `GIT_USER_EMAIL` from `.env` are written to `~/.gitconfig.local` (ignored by Git), or you can edit it manually:
  ```ini
  [user]
      name = Your Name
      email = you@email.com
  ```
* **API tokens:** tokens from `.env` are merged into `~/.config/dotfiles/secrets.env` with mode `600` and loaded by `.zshrc`; keys already present only in `secrets.env` are preserved. They are never copied to the repository or `dot-sync`.
* **Shell:** create `~/.zshrc.local` for machine-specific shell overrides (read automatically by `.zshrc` and ignored by Git).

---

## 🧹 Reset the System (Uninstaller)

If you want to test the installation again or clean the system without reinstalling the operating system:

```bash
./uninstall.sh
```
Or directly from the installer:
```bash
./install.sh --reset
```

> [!TIP]
> **What does `uninstall.sh` do?**
> - Stops and disables `greetd`, `noctalia-greeter` and PipeWire audio services.
> - Purges installed packages (`sway`, `noctalia`, `kitty`, etc.) and removes the Noctalia APT repositories.
> - Removes downloaded applications and binaries (`zen-browser`, `starship`, `herdr`, IosevkaTerm/Iosevka fonts, etc.).
> - Stops the herdr server and removes `~/.config/herdr` plus `~/.dotfiles_multiplexer`.
> - Cleans `~/.config` configurations and restores the previous `~/.dotfiles_backup/` backup when `--restore-backup` is passed.
> - Adapts to the saved profile: server uninstall skips graphical steps/packages, and `--remove-secrets` also deletes `~/.config/dotfiles/secrets.env`.
> - Reverts the optional GRUB theme and Plymouth splash and restores the saved `/etc/default/grub`.
> - Restores the original `ifupdown` backend and re-enables `networking.service` when the installer had switched to NetworkManager.
> - Restores the default login shell to `/bin/bash`.
> - Supports `./uninstall.sh -y` for unattended mode or `./uninstall.sh --keep-extras` to keep Node.js and AI agents.
