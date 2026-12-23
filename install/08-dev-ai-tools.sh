#!/usr/bin/env bash
# ==============================================================================
# install/08-dev-ai-tools.sh — Node.js, pnpm, Docker and AI agents (Debian 13)
# ==============================================================================
# Supports individual tools or a list:
#   ./install/08-dev-ai-tools.sh node pnpm docker opencode freebuff codex agy concord rmpc monkeyterm
# Concord is desktop-only; rmpc/MPD adapts to the detected profile.
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/00-helpers.sh"

log_step "Installing selected development tools and AI agents"

require_debian_13

mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.opencode/bin:$PATH"

# Load NVM if it is already available
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  set +u
  # shellcheck disable=SC1091
  \. "$NVM_DIR/nvm.sh"
  set -u
fi

# ------------------------------------------------------------------------------
# 1. Node.js LTS
# ------------------------------------------------------------------------------
install_node() {
  log_info "Setting up Node.js LTS..."
  export NVM_DIR="$HOME/.nvm"
  if [[ ! -d "$NVM_DIR" ]]; then
    log_info "Installing NVM (Node Version Manager)..."
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  fi

  # Load NVM while temporarily allowing unset variables inside nvm.sh
  set +u
  # shellcheck disable=SC1091
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  if [[ ! -d "$NVM_DIR/versions/node" ]] || ! find "$NVM_DIR/versions/node" -maxdepth 3 -type f -name node -print -quit | grep -q .; then
    log_info "Downloading the latest Node LTS release..."
    nvm install --lts
    nvm use --lts
    nvm alias default 'lts/*'
  else
    nvm use --lts >/dev/null 2>&1 || nvm use default >/dev/null 2>&1 || true
  fi
  set -u

  # Link node, npm and npx into ~/.local/bin so every shell sees them immediately
  if has_cmd node; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v node)" "$HOME/.local/bin/node" 2>/dev/null || true
    ln -sf "$(command -v npm)" "$HOME/.local/bin/npm" 2>/dev/null || true
    ln -sf "$(command -v npx)" "$HOME/.local/bin/npx" 2>/dev/null || true
  fi
  log_ok "Node.js $(node --version 2>/dev/null || echo '') installed."
}

# ------------------------------------------------------------------------------
# 2. pnpm (fast Node package manager)
# ------------------------------------------------------------------------------
install_pnpm() {
  log_info "Setting up pnpm..."
  set +u
  [[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
  set -u
  if ! has_cmd pnpm; then
    if has_cmd npm; then
      log_info "Installing pnpm via npm..."
      npm install -g pnpm || true
    else
      log_info "Installing pnpm via the official script..."
      curl -fsSL https://get.pnpm.io/install.sh | sh - || true
    fi
  fi

  if has_cmd pnpm; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v pnpm)" "$HOME/.local/bin/pnpm" 2>/dev/null || true
    log_ok "pnpm available: $(pnpm --version)"
  fi
}

# ------------------------------------------------------------------------------
# 3. Docker & Docker Compose
# ------------------------------------------------------------------------------
install_docker() {
  log_info "Setting up Docker Engine and Docker Compose..."
  if ! has_cmd docker; then
    log_info "Downloading and installing Docker via the official script..."
    curl -fsSL https://get.docker.com | run_sudo sh
    log_ok "Docker Engine installed."
  else
    log_ok "Docker is already installed: $(docker --version)"
  fi

  # Allow the user to run docker without sudo
  if ! groups "$USER" | grep -q "\bdocker\b"; then
    log_info "Adding user '$USER' to the docker group..."
    run_sudo usermod -aG docker "$USER"
    log_ok "User added to the docker group (log out and back in to apply)."
  fi

  # Enable the systemd service
  if has_cmd systemctl; then
    run_sudo systemctl enable --now docker || true
  fi

  # Check the docker compose plugin
  if docker compose version >/dev/null 2>&1; then
    log_ok "Docker Compose is ready: $(docker compose version)"
  elif has_cmd docker-compose; then
    log_ok "Standalone docker-compose is available: $(docker-compose --version)"
  else
    log_info "Installing docker-compose-plugin via APT..."
    pkg_install docker-compose-plugin || true
  fi

  # Lazydocker
  if ! has_cmd lazydocker; then
    log_info "Installing Lazydocker..."
    curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash || true
    log_ok "Lazydocker installed in ~/.local/bin/lazydocker"
  fi
}

# ------------------------------------------------------------------------------
# 4. OpenCode CLI
# ------------------------------------------------------------------------------
install_opencode() {
  log_info "Setting up OpenCode CLI..."

  if has_cmd opencode; then
    log_ok "OpenCode is already installed: $(opencode --version 2>/dev/null || echo 'installed')"
    return
  fi

  mkdir -p "$HOME/.local/bin" "$HOME/.opencode/bin"

  # --no-modify-path: PATH is already managed by .zshrc and
  # environment.d/10-path.conf, so the installer must not add duplicate lines.
  log_info "Installing OpenCode from the official installer..."
  if curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path; then
    log_ok "OpenCode installer finished."
  else
    log_warn "The OpenCode installer returned an error; looking for the binary anyway."
  fi

  # Link the binary into ~/.local/bin so any shell can find it
  local candidate
  for candidate in "$HOME/.opencode/bin/opencode" "$HOME/.local/bin/opencode"; do
    if [[ -x "$candidate" ]]; then
      ln -sf "$candidate" "$HOME/.local/bin/opencode"
      break
    fi
  done

  export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
  if has_cmd opencode; then
    log_ok "OpenCode installed: $(opencode --version 2>/dev/null || echo 'OK')"
  else
    log_err "The OpenCode binary was not found after installation."
    log_warn "Check the output above or run it manually:"
    log_warn "  curl -fsSL https://opencode.ai/v2/install | bash"
  fi
}

# ------------------------------------------------------------------------------
# 5. Freebuff CLI
# ------------------------------------------------------------------------------
install_freebuff() {
  log_info "Setting up Freebuff CLI..."
  set +u
  [[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
  set -u
  if ! has_cmd freebuff; then
    if has_cmd npm; then
      log_info "Installing freebuff via npm..."
      npm install -g freebuff || true
    else
      log_warn "Node/npm is required to install Freebuff. Install Node first."
    fi
  fi

  if has_cmd freebuff; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v freebuff)" "$HOME/.local/bin/freebuff" 2>/dev/null || true
    log_ok "Freebuff available: $(freebuff --version 2>/dev/null || echo 'installed')"
  fi
}

# ------------------------------------------------------------------------------
# 6. Codex CLI
# ------------------------------------------------------------------------------
install_codex() {
  log_info "Setting up Codex CLI..."
  set +u
  [[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
  set -u

  if has_cmd codex; then
    log_ok "Codex CLI is already available: $(codex --version 2>/dev/null || echo 'installed')"
    return
  fi

  if has_cmd npm; then
    log_info "Installing Codex CLI via npm..."
    npm install -g @openai/codex || true
  else
    log_warn "Node/npm is required to install Codex CLI. Install Node first."
  fi

  if has_cmd codex; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v codex)" "$HOME/.local/bin/codex" 2>/dev/null || true
    log_ok "Codex CLI available: $(codex --version 2>/dev/null || echo 'installed')"
  fi
}

# ------------------------------------------------------------------------------
# 7. Antigravity CLI (agy)
# ------------------------------------------------------------------------------
install_agy() {
  log_info "Setting up Antigravity CLI (agy)..."

  if has_cmd agy; then
    log_ok "Antigravity CLI (agy) is already installed: $(agy --version 2>/dev/null || echo 'installed')"
    return
  fi

  mkdir -p "$HOME/.local/bin"

  # Official Google installer (binary in ~/.local/bin/agy)
  log_info "Installing Antigravity CLI from Google's official installer..."
  if curl -fsSL https://antigravity.google/cli/install.sh | bash; then
    log_ok "Antigravity CLI installer finished."
  else
    log_warn "The Antigravity CLI installer returned an error."
  fi

  # The installer appends an "export PATH=~/.local/bin" block to shell profiles.
  # Our dotfiles already include ~/.local/bin, so drop the duplicate block to
  # keep `dot-sync diff` clean.
  local profile tmp
  for profile in "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.bashrc" "$HOME/.profile"; do
    [[ -f "$profile" ]] || continue
    if grep -q "# Added by Antigravity CLI installer" "$profile"; then
      tmp="$(mktemp)"
      awk '
        /# Added by Antigravity CLI installer/ { skip = 1; next }
        skip > 0 { skip--; next }
        { print }
      ' "$profile" > "$tmp" && mv "$tmp" "$profile"
    fi
  done

  export PATH="$HOME/.local/bin:$PATH"
  if has_cmd agy; then
    log_ok "Antigravity CLI (agy) installed: $(agy --version 2>/dev/null || echo 'OK')"
  else
    log_err "'agy' was not found after installation."
    log_warn "Install it manually with:"
    log_warn "  curl -fsSL https://antigravity.google/cli/install.sh | bash"
    log_warn "And make sure ~/.local/bin is in your PATH."
  fi
}

# ------------------------------------------------------------------------------
# 8. Discord (Concord TUI client)
# ------------------------------------------------------------------------------
install_concord() {
  local profile
  profile="$(dotfiles_profile)"
  if [[ "$profile" == "server" ]]; then
    log_warn "Concord is desktop-only; skipping it on the server profile."
    return 0
  fi

  log_info "Setting up Discord (Concord TUI)..."

  # Runtime libraries required by the official Linux release, plus mpv for
  # voice/stream playback and xdg-desktop-portal for screen sharing.
  pkg_install \
    mpv \
    libasound2t64 \
    libegl1 \
    libpipewire-0.3-0t64 \
    libva-drm2 \
    libva2 \
    xdg-desktop-portal

  if has_cmd concord; then
    # Keep a stable link in ~/.local/bin when the binary lives in ~/.cargo/bin.
    if [[ "$(command -v concord)" != "$HOME/.local/bin/concord" && ! -e "$HOME/.local/bin/concord" ]]; then
      ln -sf "$(command -v concord)" "$HOME/.local/bin/concord"
    fi
    log_ok "Concord is already installed: $(concord --version 2>/dev/null | tail -n 1 || echo 'installed')"
    return
  fi

  log_info "Installing Concord from the latest GitHub release..."
  local url tmpdir concord_bin
  url="$(curl -fsSL https://api.github.com/repos/chojs23/concord/releases/latest 2>/dev/null \
    | grep -o 'https://[^"]*concord-x86_64-unknown-linux-gnu\.tar\.xz' | head -n 1 || true)"

  if [[ -z "$url" ]]; then
    url="https://github.com/chojs23/concord/releases/latest/download/concord-x86_64-unknown-linux-gnu.tar.xz"
  fi

  tmpdir="$(mktemp -d)"
  if curl -fsSL -o "$tmpdir/concord.tar.xz" "$url"; then
    tar -xJf "$tmpdir/concord.tar.xz" -C "$tmpdir"
    concord_bin="$(find "$tmpdir" -maxdepth 3 -type f -name concord | head -n 1 || true)"
    if [[ -n "$concord_bin" ]]; then
      install -Dm755 "$concord_bin" "$HOME/.local/bin/concord"
      log_ok "Concord installed in ~/.local/bin/concord"
    else
      log_warn "The Concord binary was not found inside the downloaded archive."
    fi
  else
    log_warn "Could not download Concord. Check your connection or install it from https://github.com/chojs23/concord/releases"
  fi
  rm -rf "$tmpdir"

  if has_cmd concord; then
    log_ok "Concord available: $(concord --version 2>/dev/null | tail -n 1 || echo 'OK')"
  else
    log_warn "Concord is not available on PATH yet."
  fi
}

# ------------------------------------------------------------------------------
# 9. rmpc + MPD + MPRIS bridge for Noctalia
# ------------------------------------------------------------------------------
install_rmpc() {
  local profile
  profile="$(dotfiles_profile)"
  if [[ "$profile" == "desktop" ]]; then
    log_info "Setting up rmpc (MPD terminal client) and Noctalia MPRIS bridge..."
    # mpd: user-level daemon; mpdris2: MPRIS2 bridge for Noctalia's media widget;
    # python3-mutagen: cover art; ffmpeg/yt-dlp: rmpc YouTube playback.
    pkg_install mpd mpdris2 python3-mutagen ffmpeg yt-dlp
  else
    log_info "Setting up rmpc (MPD terminal client) for the server profile (ALSA, no MPRIS)..."
    # Terminal-only install: ALSA output and no graphical/Noctalia dependencies.
    pkg_install mpd python3-mutagen ffmpeg yt-dlp
  fi

  if has_cmd rmpc; then
    log_ok "rmpc is already installed: $(rmpc --version 2>/dev/null | head -n 1 || echo 'installed')"
  else
    log_info "Installing rmpc from the latest GitHub release..."
    local url tmpdir rmpc_bin
    url="$(curl -fsSL https://api.github.com/repos/mierak/rmpc/releases/latest 2>/dev/null \
      | grep -o 'https://[^"]*rmpc-v[^"]*-x86_64-unknown-linux-gnu\.tar\.gz' | head -n 1 || true)"

    if [[ -n "$url" ]]; then
      tmpdir="$(mktemp -d)"
      if curl -fsSL -o "$tmpdir/rmpc.tar.gz" "$url"; then
        tar -xzf "$tmpdir/rmpc.tar.gz" -C "$tmpdir"
        rmpc_bin="$(find "$tmpdir" -maxdepth 2 -type f -name rmpc | head -n 1 || true)"
        if [[ -n "$rmpc_bin" ]]; then
          install -Dm755 "$rmpc_bin" "$HOME/.local/bin/rmpc"
          log_ok "rmpc installed in ~/.local/bin/rmpc"
        else
          log_warn "The rmpc binary was not found inside the downloaded archive."
        fi
      else
        log_warn "Could not download the rmpc release archive."
      fi
      rm -rf "$tmpdir"
    else
      log_warn "Could not find the rmpc release URL on GitHub."
    fi
  fi

  # MPD state/playlists live in the user's data dir; downloaded YouTube audio
  # is cached under the shared MPD music library so both system and user MPD see it.
  mkdir -p "$HOME/.local/share/mpd/playlists"
  run_sudo install -d -o "$USER" -g audio -m 2775 /var/lib/mpd/music/ytdl 2>/dev/null \
    || log_warn "Could not prepare /var/lib/mpd/music/ytdl (rmpc YouTube cache may be unavailable)."

  # The user-level MPD listens on a Unix socket under the runtime dir (no TCP
  # port 6600 collision). Desktop adds mpDris2 for Noctalia; server stays ALSA.
  local mpd_conf="$HOME/.config/mpd/mpd.conf"
  local mpris_conf="$HOME/.config/mpDris2/mpDris2.conf"
  local configs_ready=false
  if [[ "$profile" == "desktop" ]]; then
    [[ -f "$mpd_conf" && -f "$mpris_conf" ]] && configs_ready=true
  else
    [[ -f "$mpd_conf" ]] && configs_ready=true
  fi

  if [[ "$configs_ready" == "true" ]]; then
    if has_cmd systemctl && systemctl --user show-environment >/dev/null 2>&1; then
      systemctl --user daemon-reload >/dev/null 2>&1 || true
      if systemctl --user enable mpd.service >/dev/null 2>&1 \
        && systemctl --user restart mpd.service >/dev/null 2>&1; then
        log_ok "User MPD service enabled and running (Unix socket only)."
      else
        log_warn "Could not start mpd.service. Run: systemctl --user enable --now mpd.service"
      fi
      if [[ "$profile" == "desktop" ]]; then
        if has_cmd mpDris2 \
          && systemctl --user enable mpDris2.service >/dev/null 2>&1 \
          && systemctl --user restart mpDris2.service >/dev/null 2>&1; then
          log_ok "mpDris2 MPRIS bridge enabled for Noctalia's media widget."
        else
          log_warn "Could not start mpDris2.service. Run: systemctl --user enable --now mpDris2.service"
        fi
      fi
    else
      if [[ "$profile" == "desktop" ]]; then
        log_warn "No user systemd session available; enable services later with: systemctl --user enable --now mpd mpDris2"
      else
        log_warn "No user systemd session available; enable mpd later with: systemctl --user enable --now mpd"
      fi
    fi
  else
    if [[ "$profile" == "desktop" ]]; then
      log_warn "MPD/mpDris2 configs are not deployed yet; run 'dot-sync deploy' and then 'systemctl --user enable --now mpd mpDris2'."
    else
      log_warn "MPD config is not deployed yet; run 'dot-sync deploy' and then 'systemctl --user enable --now mpd'."
    fi
  fi

  if [[ "$profile" == "desktop" ]]; then
    log_ok "rmpc + MPD setup complete (Noctalia media integration via mpDris2)."
  else
    log_ok "rmpc + MPD setup complete (ALSA audio, terminal only)."
  fi
}

# ------------------------------------------------------------------------------
# 10. Monkeyterm (personal fork)
# ------------------------------------------------------------------------------
install_monkeyterm() {
  log_info "Setting up monkeyterm (personal fork)..."

  local repo_url="${MONKEYTERM_REPO_URL:-https://github.com/Joaquinfr87/monkeyterm.git}"
  local repo_dir="$HOME/repos/monkeyterm"

  # Rust toolchain (needed when running this extra without 02-cli-tools.sh)
  if ! has_cmd cargo && [[ -x "$HOME/.cargo/bin/cargo" ]]; then
    export PATH="$HOME/.cargo/bin:$PATH"
  fi
  if ! has_cmd cargo; then
    log_info "Installing Rust toolchain via rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --no-modify-path \
      || log_warn "rustup installation failed."
    export PATH="$HOME/.cargo/bin:$PATH"
  fi
  if ! has_cmd cargo; then
    log_warn "Cargo is unavailable; cannot build monkeyterm."
    return 0
  fi

  # C compiler for Rust dependencies (already installed by 01-base-packages.sh)
  if ! has_cmd cc && ! has_cmd gcc; then
    pkg_install build-essential
  fi

  # Clone the personal fork into ~/repos/monkeyterm or reuse the existing checkout.
  if [[ ! -d "$repo_dir/.git" ]]; then
    mkdir -p "$HOME/repos"
    log_info "Cloning $repo_url into $repo_dir..."
    if ! git clone "$repo_url" "$repo_dir"; then
      log_warn "Could not clone monkeyterm into $repo_dir."
      return 0
    fi
  else
    log_ok "monkeyterm repository already exists at $repo_dir"
    if git -C "$repo_dir" diff --quiet && git -C "$repo_dir" diff --cached --quiet; then
      log_info "Updating monkeyterm with git pull --ff-only..."
      git -C "$repo_dir" pull --ff-only >/dev/null 2>&1 \
        || log_warn "Could not update monkeyterm; building the current checkout."
    else
      log_warn "Local changes detected in $repo_dir; building the current working tree without updating."
    fi
  fi

  # Build the release binary and install it in ~/.local/bin (works on desktop and server).
  if cargo build --release --manifest-path "$repo_dir/Cargo.toml"; then
    install -Dm755 "$repo_dir/target/release/monkeyterm" "$HOME/.local/bin/monkeyterm"
    log_ok "monkeyterm installed in ~/.local/bin/monkeyterm (source: $repo_dir)"
  else
    log_warn "monkeyterm build failed. Check the Cargo output above."
  fi
}

# ------------------------------------------------------------------------------
# Dispatcher
# ------------------------------------------------------------------------------
if [[ $# -eq 0 ]]; then
  echo "Usage: $0 [node|pnpm|docker|opencode|freebuff|codex|agy|concord|rmpc|monkeyterm|all] ..."
  exit 0
fi

for tool in "$@"; do
  case "$tool" in
    all)
      install_node
      install_pnpm
      install_docker
      install_opencode
      install_freebuff
      install_codex
      install_agy
      install_concord
      install_rmpc
      install_monkeyterm
      ;;
    node) install_node ;;
    pnpm) install_pnpm ;;
    docker) install_docker ;;
    opencode) install_opencode ;;
    freebuff) install_freebuff ;;
    codex) install_codex ;;
    agy) install_agy ;;
    concord) install_concord ;;
    rmpc) install_rmpc ;;
    monkeyterm) install_monkeyterm ;;
    *)
      log_warn "Unknown tool: $tool"
      ;;
  esac
done

log_ok "Selected tools installed."
