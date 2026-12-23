#!/usr/bin/env bash
# ==============================================================================
# install/00-helpers.sh — Helpers, colors and Debian 13 environment checks
# ==============================================================================
set -euo pipefail

# Make sure ~/.local/bin and ~/.cargo/bin are available during the installation
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Avoid interactive APT/debconf prompts blocking the terminal
export DEBIAN_FRONTEND=noninteractive

# Repository root (works from install/*.sh and bin/* helpers)
DOTFILES_ROOT="${DOTFILES_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# Load optional local installer configuration (.env, ignored by git).
# Existing environment variables take precedence over values from .env.
load_dotfiles_env() {
  [[ -f "$DOTFILES_ROOT/.env" ]] || return 0
  local line key val
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue
    line="${line#export }"
    [[ "$line" == *=* ]] || continue
    key="${line%%=*}"
    val="${line#*=}"
    key="${key%"${key##*[![:space:]]}"}"
    [[ "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    if [[ "$val" == \"*\" && "$val" == *\" && ${#val} -ge 2 ]]; then
      val="${val:1:${#val}-2}"
    elif [[ "$val" == \'*\' && "$val" == *\' && ${#val} -ge 2 ]]; then
      val="${val:1:${#val}-2}"
    fi
    if [[ -z "${!key+x}" ]]; then
      export "$key=$val"
    fi
  done < "$DOTFILES_ROOT/.env"
}
load_dotfiles_env

# Detect the installation profile: explicit env > saved marker > graphical hint
dotfiles_profile() {
  if [[ -n "${DOTFILES_PROFILE:-}" ]]; then
    echo "$DOTFILES_PROFILE"
  elif [[ -f "$HOME/.dotfiles_profile" ]]; then
    tr -d '[:space:]' < "$HOME/.dotfiles_profile"
  elif command -v sway >/dev/null 2>&1 || [[ -d "$HOME/.config/sway" ]]; then
    echo "desktop"
  else
    echo "server"
  fi
}

# ANSI colors
BOLD='\033[1m'
GREEN='\033[38;5;142m'
BLUE='\033[38;5;109m'
YELLOW='\033[38;5;214m'
RED='\033[38;5;167m'
CYAN='\033[38;5;108m'
NC='\033[0m'

log_step() {
  echo -e "\n${CYAN}====================================================================${NC}"
  echo -e "${BOLD}${CYAN}>> $1${NC}"
  echo -e "${CYAN}====================================================================${NC}"
}

log_info() { echo -e "${BLUE}==>${NC} ${BOLD}$*${NC}"; }
log_ok() { echo -e "${GREEN}[OK]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_err() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# ------------------------------------------------------------------------------
# Supported platform: Debian 13 (trixie) only
# ------------------------------------------------------------------------------
require_debian_13() {
  local id="" version=""
  if [[ -r /etc/os-release ]]; then
    id="$(sed -n 's/^ID=//p' /etc/os-release | tr -d '"')"
    version="$(sed -n 's/^VERSION_ID=//p' /etc/os-release | tr -d '"')"
  fi

  if [[ "$id" != "debian" || "$version" != "13" ]]; then
    log_err "Unsupported system: ID=${id:-unknown} VERSION_ID=${version:-unknown}."
    log_err "This installer only supports Debian 13 (trixie)."
    log_err "Other distributions are intentionally not supported."
    exit 1
  fi
}

# Run a command with sudo when needed
run_sudo() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif has_cmd sudo; then
    sudo "$@"
  else
    log_err "Administrator privileges (sudo/root) are required for: $*"
    exit 1
  fi
}

# ------------------------------------------------------------------------------
# APT helpers (Debian only)
# ------------------------------------------------------------------------------
pkg_update() {
  log_info "Updating APT repositories..."
  run_sudo apt-get update -y
}

pkg_install() {
  if ! run_sudo apt-get install -y "$@"; then
    log_warn "Batch install failed. Retrying packages individually..."
    for p in "$@"; do
      run_sudo apt-get install -y "$p" 2>/dev/null || log_warn "Package not available in the configured repositories: $p"
    done
  fi
}
