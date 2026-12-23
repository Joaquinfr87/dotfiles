#!/usr/bin/env bash
# ==============================================================================
# install/01-base-packages.sh — Base packages and CLI utilities (Debian 13)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/00-helpers.sh"

log_step "Installing essential system packages and CLI tools"

require_debian_13
pkg_update

# tmux is only installed when it is the selected multiplexer. herdr comes from
# its own release installer in 02-cli-tools.sh.
BASE_PACKAGES=(
  git
  curl
  wget
  unzip
  tar
  xz-utils
  build-essential
  zsh
  fzf
  ripgrep
  fd-find
  tree
  lsof
  procps
  nodejs
  npm
  htop
  fastfetch
  ca-certificates
  direnv
  git-delta
)
if [[ "${DOTFILES_MULTIPLEXER:-tmux}" == "tmux" ]]; then
  BASE_PACKAGES+=(tmux)
fi
pkg_install "${BASE_PACKAGES[@]}"

# Debian ships fd as "fdfind"; expose it as "fd"
if has_cmd fdfind && ! has_cmd fd; then
  mkdir -p "$HOME/.local/bin"
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
  log_ok "Linked 'fdfind' as 'fd' in ~/.local/bin/fd"
fi

# Debian ships delta as "git-delta"; expose it as "delta"
if has_cmd git-delta && ! has_cmd delta; then
  mkdir -p "$HOME/.local/bin"
  ln -sf "$(command -v git-delta)" "$HOME/.local/bin/delta"
  log_ok "Linked 'git-delta' as 'delta' in ~/.local/bin/delta"
fi

log_ok "Base packages installed successfully."
