#!/usr/bin/env bash
# ==============================================================================
# install.sh — Guided 100% CLI dotfiles installer for Debian 13 (trixie)
# ==============================================================================
# Flow:
#   1. Environment: full desktop or server (terminal only)
#   2. Shell: Starship (native Zsh) or Oh My Zsh + Powerlevel10k
#   3. Multiplexer: herdr or tmux
#   4. Extra tools filtered by profile (desktop-only tools hidden on server)
#   5. Summary + confirmation (skipped with --yes)
#
# Configuration can be provided through .env (see .env.example) and/or flags.
# ==============================================================================
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$DOTFILES_DIR/install"

# Make sure every script is executable
chmod +x "$INSTALL_DIR"/*.sh "$DOTFILES_DIR"/bin/* 2>/dev/null || true

# shellcheck disable=SC1091
source "$INSTALL_DIR/00-helpers.sh"

ASSUME_YES=false
SHELL_CHOICE="${DOTFILES_SHELL:-}"
MUX_CHOICE="${DOTFILES_MULTIPLEXER:-}"
EXTRAS_ENV="${DOTFILES_EXTRAS:-}"
ACTION=""
RESET_ARGS=()

case "$SHELL_CHOICE" in
  starship|omz) ;;
  "")
    ;;
  *)
    log_warn "Ignoring invalid DOTFILES_SHELL='$SHELL_CHOICE' (expected starship or omz)."
    SHELL_CHOICE=""
    ;;
esac
case "$MUX_CHOICE" in
  herdr|tmux) ;;
  "")
    ;;
  *)
    log_warn "Ignoring invalid DOTFILES_MULTIPLEXER='$MUX_CHOICE' (expected herdr or tmux)."
    MUX_CHOICE=""
    ;;
esac

SAVED_SHELL="$(cat "$HOME/.dotfiles_shell" 2>/dev/null || true)"
SAVED_MUX="$(cat "$HOME/.dotfiles_multiplexer" 2>/dev/null || true)"

# ------------------------------------------------------------------------------
# Parse command-line flags
# ------------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
  arg="$1"
  case "$arg" in
    --desktop|-d)        ACTION="desktop" ;;
    --server|--cli|-s)   ACTION="server" ;;
    --sync)              ACTION="sync" ;;
    --extras|--dev-tools) ACTION="extras" ;;
    --grub)              ACTION="grub" ;;
    --network|--nm)      ACTION="network" ;;
    --reset|--uninstall) ACTION="reset"; shift; RESET_ARGS=("$@"); break ;;
    --help|-h)           ACTION="help" ;;
    --yes|-y)            ASSUME_YES=true ;;
    --herdr)             MUX_CHOICE="herdr" ;;
    --tmux)              MUX_CHOICE="tmux" ;;
    --starship)          SHELL_CHOICE="starship" ;;
    --omz)               SHELL_CHOICE="omz" ;;
    --shell=*)           SHELL_CHOICE="${arg#*=}" ;;
    --shell)
      shift
      SHELL_CHOICE="${1:-}"
      ;;
    --profile=*)         export DOTFILES_PROFILE="${arg#*=}" ;;
    --profile|-p)
      shift
      export DOTFILES_PROFILE="${1:-}"
      ;;
    *)
      log_err "Unrecognized option: $arg. Use './install.sh --help'."
      exit 1
      ;;
  esac
  shift
done

# ==============================================================================
# EXTENSIBLE EXTRA TOOLS REGISTRY
# Format: "ID:Human readable name:Initial state (1=yes, 0=no):Scope (all|desktop)"
# ==============================================================================
EXTRA_TOOLS_REGISTRY=(
  "node:Node.js LTS (JavaScript runtime via NVM):1:all"
  "pnpm:pnpm (fast package manager):1:all"
  "docker:Docker Engine + Docker Compose + Lazydocker:1:all"
  "opencode:OpenCode CLI:1:all"
  "freebuff:Freebuff CLI (AI agent for projects):1:all"
  "codex:Codex CLI (interactive AI agent):1:all"
  "agy:Antigravity CLI (agy):1:all"
  "concord:Discord client (Concord TUI):1:desktop"
  "rmpc:rmpc + MPD (desktop: Noctalia, server: ALSA):1:all"
  "monkeyterm:Monkeyterm typing test (personal fork):1:all"
)

show_banner() {
  echo -e "${CYAN}"
  echo "  ██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗"
  echo "  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝"
  echo "  ██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗"
  echo "  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║"
  echo "  ██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║"
  echo "  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝"
  echo -e "${NC}"
  echo -e "${BOLD}Modular 100% CLI installer for Debian 13 (trixie)${NC}"
  echo -e "Repository: ${BLUE}$DOTFILES_DIR${NC}"
  [[ -f "$DOTFILES_DIR/.env" ]] && echo -e "Config    : ${GREEN}.env${NC} (loaded)"
  echo ""
}

detect_profile() {
  dotfiles_profile
}

# ==============================================================================
# Shell / prompt selection
# ==============================================================================
prompt_shell_choice() {
  if [[ "$SHELL_CHOICE" == "starship" || "$SHELL_CHOICE" == "omz" ]]; then
    log_ok "Shell preselected: $SHELL_CHOICE"
    return
  fi

  echo -e "${CYAN}====================================================================${NC}"
  echo -e "${BOLD}${CYAN}>> STEP 2: Shell and prompt selection${NC}"
  echo -e "${CYAN}====================================================================${NC}"
  echo "Choose your shell environment:"
  echo -e "  1) ${BOLD}Starship${NC} (Recommended — Rust, < 20ms startup, Gruvbox theme)"
  echo -e "  2) ${BOLD}Oh My Zsh + Powerlevel10k${NC} (classic environment with OMZ plugins)"
  echo ""
  local choice default_choice=1
  [[ "$SAVED_SHELL" == "omz" ]] && default_choice=2
  while true; do
    read -r -p "Option [1-2, default $default_choice]: " choice
    case "${choice:-$default_choice}" in
      1)
        SHELL_CHOICE="starship"
        log_ok "Selected: Starship prompt (native Zsh)"
        break
        ;;
      2)
        SHELL_CHOICE="omz"
        log_ok "Selected: Oh My Zsh + Powerlevel10k"
        break
        ;;
      *)
        log_err "Invalid option. Enter 1 or 2."
        ;;
    esac
  done
}

# ==============================================================================
# Terminal multiplexer selection
# ==============================================================================
prompt_multiplexer_choice() {
  if [[ "$MUX_CHOICE" == "herdr" || "$MUX_CHOICE" == "tmux" ]]; then
    log_ok "Multiplexer preselected: $MUX_CHOICE"
    return
  fi

  echo -e "\n${CYAN}====================================================================${NC}"
  echo -e "${BOLD}${CYAN}>> STEP 3: Terminal multiplexer selection${NC}"
  echo -e "${CYAN}====================================================================${NC}"
  echo "Choose your terminal multiplexer (only one will be installed):"
  echo -e "  1) ${BOLD}herdr${NC} (Recommended — agent-native, persistent server, workspaces/tabs)"
  echo -e "  2) ${BOLD}tmux${NC} (classic sessions/windows with resurrect + continuum)"
  if [[ -n "$SAVED_MUX" ]]; then
    echo -e "  Saved choice: ${BOLD}$SAVED_MUX${NC}"
  fi
  echo ""
  local choice default_choice=1
  [[ "$SAVED_MUX" == "tmux" ]] && default_choice=2
  while true; do
    read -r -p "Option [1-2, default $default_choice]: " choice
    case "${choice:-$default_choice}" in
      1)
        MUX_CHOICE="herdr"
        log_ok "Selected: herdr"
        break
        ;;
      2)
        MUX_CHOICE="tmux"
        log_ok "Selected: tmux"
        break
        ;;
      *)
        log_err "Invalid option. Enter 1 or 2."
        ;;
    esac
  done
}

# ==============================================================================
# Extra tools menu, filtered by profile
# ==============================================================================
prompt_extras_selection() {
  local profile="${1:-$(detect_profile)}"
  local tool_ids=()
  local tool_labels=()
  local tool_selected=()
  local entry id label state scope i

  for entry in "${EXTRA_TOOLS_REGISTRY[@]}"; do
    IFS=':' read -r id label state scope <<< "$entry"
    if [[ "$scope" == "desktop" && "$profile" != "desktop" ]]; then
      continue
    fi
    tool_ids+=("$id")
    tool_labels+=("$label")
    if [[ -n "$EXTRAS_ENV" ]]; then
      if [[ " ${EXTRAS_ENV} " == *" $id "* ]]; then
        tool_selected+=(1)
      else
        tool_selected+=(0)
      fi
    else
      tool_selected+=("$state")
    fi
  done

  while [[ "$ASSUME_YES" != "true" && ${#tool_ids[@]} -gt 0 ]]; do
    echo -e "\n${CYAN}====================================================================${NC}"
    echo -e "${BOLD}${CYAN}>> STEP 4: Extra tools for profile: $profile${NC}"
    echo -e "${CYAN}====================================================================${NC}"
    echo -e "Toggle a tool by typing its number [1-${#tool_ids[@]}]:\n"

    for i in "${!tool_ids[@]}"; do
      local num=$((i + 1))
      local mark
      if [[ "${tool_selected[$i]}" -eq 1 ]]; then
        mark="${GREEN}[X]${NC}"
      else
        mark="${RED}[ ]${NC}"
      fi
      echo -e "  [${BOLD}$num${NC}] $mark ${tool_labels[$i]}"
    done

    echo ""
    echo -e "  ${BOLD}[A]${NC} Select all   ${BOLD}[N]${NC} Deselect all"
    echo -e "  ${BOLD}[C]${NC} Continue (or press Enter)   ${BOLD}[S]${NC} Skip extras"
    if [[ "$profile" == "server" ]]; then
      echo -e "  Desktop-only tools (e.g. Concord) are hidden for the server profile."
    fi
    echo ""
    read -r -p "Toggle an option or continue [1-${#tool_ids[@]}, A, N, C, S]: " opt_input

    case "${opt_input,,}" in
      c|"")
        break
        ;;
      s)
        for i in "${!tool_selected[@]}"; do tool_selected[$i]=0; done
        break
        ;;
      a)
        for i in "${!tool_selected[@]}"; do tool_selected[$i]=1; done
        ;;
      n)
        for i in "${!tool_selected[@]}"; do tool_selected[$i]=0; done
        ;;
      *)
        if [[ "$opt_input" =~ ^[0-9]+$ ]] && (( opt_input >= 1 && opt_input <= ${#tool_ids[@]} )); then
          local idx=$((opt_input - 1))
          if [[ "${tool_selected[$idx]}" -eq 1 ]]; then
            tool_selected[$idx]=0
          else
            tool_selected[$idx]=1
          fi
        else
          log_err "Unrecognized option: $opt_input"
          sleep 1
        fi
        ;;
    esac
  done

  SELECTED_TOOLS=()
  for i in "${!tool_ids[@]}"; do
    if [[ "${tool_selected[$i]}" -eq 1 ]]; then
      SELECTED_TOOLS+=("${tool_ids[$i]}")
    fi
  done

  if [[ ${#SELECTED_TOOLS[@]} -gt 0 ]]; then
    log_ok "Tools selected for installation: ${SELECTED_TOOLS[*]}"
  else
    log_info "No extra tools selected."
  fi
}

# ==============================================================================
# Summary and confirmation
# ==============================================================================
confirm_installation() {
  local profile=$1 shell_mode=$2 mux=$3
  shift 3
  local tools=("$@")

  echo -e "\n${CYAN}====================================================================${NC}"
  echo -e "${BOLD}${CYAN}>> Installation summary${NC}"
  echo -e "${CYAN}====================================================================${NC}"
  echo -e "  Profile      : ${BOLD}$profile${NC}"
  echo -e "  Shell        : ${BOLD}$shell_mode${NC}"
  echo -e "  Multiplexer  : ${BOLD}$mux${NC}"
  echo -e "  Extras       : ${BOLD}${tools[*]:-none}${NC}"
  if [[ "$profile" == "desktop" ]]; then
    echo -e "  Desktop      : Sway + Noctalia + Greeter + fonts/wallpapers"
  else
    echo -e "  Desktop      : skipped (terminal-only/server)"
  fi
  echo ""

  if [[ "$ASSUME_YES" == "true" ]]; then
    log_ok "Confirmation skipped (--yes)."
    return 0
  fi
  local answer
  read -r -p "Start the installation with these options? [Y/n]: " answer
  case "${answer,,}" in
    ""|y|yes) return 0 ;;
    *) log_info "Installation cancelled."; return 1 ;;
  esac
}

# ==============================================================================
# Installation flow
# ==============================================================================
execute_installation() {
  local profile=$1 shell_mode=$2 mux=$3
  shift 3
  local tools=("$@")
  local network_status="NetworkManager"
  local network_rc=0

  export DOTFILES_PROFILE="$profile"
  export DOTFILES_SHELL="$shell_mode"
  export DOTFILES_MULTIPLEXER="$mux"
  echo "$profile" > "$HOME/.dotfiles_profile"
  echo "$shell_mode" > "$HOME/.dotfiles_shell"
  echo "$mux" > "$HOME/.dotfiles_multiplexer"
  if [[ ${#tools[@]} -gt 0 ]]; then
    printf '%s\n' "${tools[*]}" > "$HOME/.dotfiles_extras"
  else
    : > "$HOME/.dotfiles_extras"
  fi

  log_step "Starting the system installation (profile: $profile, shell: $shell_mode, multiplexer: $mux)"

  # 1. Base system and CLI tools
  "$INSTALL_DIR/01-base-packages.sh"
  "$INSTALL_DIR/02-cli-tools.sh"

  # 2. Shell configuration
  if [[ "$shell_mode" == "omz" ]]; then
    "$INSTALL_DIR/03-shell.sh" --omz
  else
    "$INSTALL_DIR/03-shell.sh" --starship
  fi

  # 3. Graphical components (desktop only)
  if [[ "$profile" == "desktop" ]]; then
    "$INSTALL_DIR/04-desktop-packages.sh"
    "$INSTALL_DIR/05-noctalia.sh"
    "$INSTALL_DIR/06-fonts-wallpapers.sh"
  fi

  # 4. Deploy configurations, Git identity and optional secrets
  "$INSTALL_DIR/07-copy-configs.sh" "$profile"

  # 5. Selected extra tools (already filtered by profile)
  if [[ ${#tools[@]} -gt 0 ]]; then
    "$INSTALL_DIR/08-dev-ai-tools.sh" "${tools[@]}"
  fi

  # 6. Neovim plugins, parsers and LSP servers
  "$INSTALL_DIR/09-nvim.sh"

  # 7. Desktop-only optional steps
  if [[ "$profile" == "desktop" ]]; then
    local boot_theme="${DOTFILES_INSTALL_BOOT_THEME:-ask}"
    if [[ "$boot_theme" == "true" || "$boot_theme" == "yes" ]]; then
      "$INSTALL_DIR/10-grub.sh" --yes || log_warn "Optional GRUB/Plymouth setup failed."
    elif [[ "$boot_theme" == "false" || "$boot_theme" == "no" || "$ASSUME_YES" == "true" ]]; then
      log_info "Skipping optional GRUB/Plymouth theme (not enabled in .env/--yes)."
    else
      "$INSTALL_DIR/10-grub.sh" || log_warn "Optional GRUB/Plymouth setup was skipped or failed."
    fi

    local nm_mode="${DOTFILES_SWITCH_NETWORK_MANAGER:-ask}"
    if [[ "$nm_mode" == "false" || "$nm_mode" == "no" ]]; then
      network_status="ifupdown (NetworkManager switch disabled in config)"
      log_info "Skipping NetworkManager switch (disabled in config)."
    elif [[ "$nm_mode" == "true" || "$nm_mode" == "yes" ]]; then
      "$INSTALL_DIR/11-network-manager.sh" --yes || network_rc=$?
    elif [[ "$ASSUME_YES" == "true" && -n "${SSH_CONNECTION:-}" ]]; then
      network_status="ifupdown (NetworkManager switch skipped over SSH)"
      log_warn "Skipping NetworkManager switch over SSH."
    elif [[ "$ASSUME_YES" == "true" ]]; then
      "$INSTALL_DIR/11-network-manager.sh" --yes || network_rc=$?
    else
      "$INSTALL_DIR/11-network-manager.sh" || network_rc=$?
    fi
    if [[ "$nm_mode" != "false" && "$nm_mode" != "no" ]]; then
      if [[ "$network_rc" -eq 2 ]]; then
        network_status="ifupdown (NetworkManager switch skipped)"
        log_warn "NetworkManager switch skipped; ifupdown remains the network backend."
      elif [[ "$network_rc" -eq 1 ]]; then
        network_status="ifupdown (NetworkManager setup failed)"
        log_warn "NetworkManager setup failed; ifupdown remains the network backend."
      fi
    fi
  fi

  log_step "Installation completed successfully!"
  echo -e "Summary:"
  echo -e "  - Profile      : ${BOLD}$profile${NC}"
  echo -e "  - Shell        : ${BOLD}$shell_mode${NC}"
  echo -e "  - Multiplexer  : ${BOLD}$mux${NC}"
  if [[ "$profile" == "desktop" ]]; then
    echo -e "  - Network      : ${BOLD}$network_status${NC} (Noctalia integration)"
  fi
  echo -e "  - Extras       : ${tools[*]:-none}"
  echo -e "  - Sync         : Use ${BOLD}dot-sync${NC} to manage dotfiles changes."
  echo -e "\n${YELLOW}Note:${NC} To apply the shell changes, run: ${BOLD}exec zsh${NC}"
}

# Install extras only (deploys required configs first)
run_extras_only() {
  require_debian_13
  show_banner
  local prof
  prof="$(detect_profile)"
  export DOTFILES_PROFILE="$prof"
  prompt_extras_selection "$prof"
  if [[ ${#SELECTED_TOOLS[@]} -eq 0 ]]; then
    return 0
  fi
  echo "$prof" > "$HOME/.dotfiles_profile"
  printf '%s\n' "${SELECTED_TOOLS[*]}" > "$HOME/.dotfiles_extras"
  "$INSTALL_DIR/07-copy-configs.sh" "$prof"
  "$INSTALL_DIR/08-dev-ai-tools.sh" "${SELECTED_TOOLS[@]}"
}

# ==============================================================================
# Main menu
# ==============================================================================
show_main_menu() {
  while true; do
    show_banner
    echo -e "${CYAN}====================================================================${NC}"
    echo -e "${BOLD}${CYAN}>> STEP 1: Environment selection${NC}"
    echo -e "${CYAN}====================================================================${NC}"
    echo "  1) Full desktop environment (Sway + Noctalia + Greeter + Terminal)"
    echo "  2) Server environment (terminal only for SSH, no graphical interface)"
    echo "  3) Synchronize configurations (with automatic backup)"
    echo "  4) Extra tools menu (filtered by profile)"
    echo "  5) Reset the system (uninstall and clean the environment)"
    echo "  6) Exit"
    echo ""
    read -r -p "Choose an option [1-6]: " MAIN_OPT
    case "$MAIN_OPT" in
      1)
        require_debian_13
        show_banner
        prompt_shell_choice
        prompt_multiplexer_choice
        prompt_extras_selection "desktop"
        confirm_installation "desktop" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}" || exit 0
        execute_installation "desktop" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}"
        break
        ;;
      2)
        require_debian_13
        show_banner
        prompt_shell_choice
        prompt_multiplexer_choice
        prompt_extras_selection "server"
        confirm_installation "server" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}" || exit 0
        execute_installation "server" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}"
        break
        ;;
      3)
        local prof
        prof="$(detect_profile)"
        log_info "Synchronizing configurations for detected profile: $prof"
        "$INSTALL_DIR/07-copy-configs.sh" "$prof"
        break
        ;;
      4)
        run_extras_only
        break
        ;;
      5)
        "$DOTFILES_DIR/uninstall.sh"
        break
        ;;
      6)
        echo "Operation cancelled."
        exit 0
        ;;
      *)
        log_err "Invalid option."
        sleep 1
        ;;
    esac
  done
}

# ==============================================================================
# Direct command-line actions
# ==============================================================================
case "$ACTION" in
  desktop|server)
    require_debian_13
    show_banner
    if [[ "$ASSUME_YES" == "true" ]]; then
      if [[ -z "$SHELL_CHOICE" ]]; then
        case "$SAVED_SHELL" in starship|omz) SHELL_CHOICE="$SAVED_SHELL" ;; *) SHELL_CHOICE="starship" ;; esac
      fi
      if [[ -z "$MUX_CHOICE" ]]; then
        case "$SAVED_MUX" in herdr|tmux) MUX_CHOICE="$SAVED_MUX" ;; *) MUX_CHOICE="herdr" ;; esac
      fi
    fi
    prompt_shell_choice
    prompt_multiplexer_choice
    prompt_extras_selection "$ACTION"
    confirm_installation "$ACTION" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}" || exit 0
    execute_installation "$ACTION" "$SHELL_CHOICE" "$MUX_CHOICE" "${SELECTED_TOOLS[@]}"
    ;;
  sync)
    show_banner
    prof="$(detect_profile)"
    "$INSTALL_DIR/07-copy-configs.sh" "$prof"
    ;;
  extras)
    run_extras_only
    ;;
  grub)
    require_debian_13
    show_banner
    "$INSTALL_DIR/10-grub.sh"
    ;;
  network)
    require_debian_13
    show_banner
    "$INSTALL_DIR/11-network-manager.sh"
    ;;
  reset)
    exec "$DOTFILES_DIR/uninstall.sh" "${RESET_ARGS[@]}"
    ;;
  help)
    show_banner
    echo "Usage: ./install.sh [OPTIONS]"
    echo ""
    echo "Installation actions:"
    echo "  --desktop, -d        Install the full desktop environment (Sway, Noctalia, Greeter)"
    echo "  --server,  -s        Install the server environment (terminal only)"
    echo "  --extras             Open the extra tools menu (filtered by profile)"
    echo "  --sync               Deploy configurations without reinstalling packages"
    echo "  --grub               Install the optional Gruvbox GRUB theme + Plymouth splash"
    echo "  --network            Switch the desktop network backend to NetworkManager"
    echo "  --reset              Uninstall packages and clean configs"
    echo ""
    echo "Non-interactive options:"
    echo "  -y, --yes            Skip confirmations (uses .env / saved choices / defaults)"
    echo "  --profile <name>     Preselect profile: desktop or server"
    echo "  --shell <mode>       Preselect shell: starship or omz"
    echo "  --starship | --omz   Preselect the shell prompt environment"
    echo "  --herdr | --tmux     Preselect the terminal multiplexer"
    echo ""
    echo "Configuration: copy .env.example to .env (ignored by git) to set profile,"
    echo "shell, multiplexer, extras, Git identity, tokens and personal project URLs."
    echo ""
    echo "Examples:"
    echo "  ./install.sh --desktop --herdr"
    echo "  ./install.sh --server --tmux --starship --yes"
    echo "  ./install.sh --extras"
    echo ""
    echo "Supported platform: Debian 13 (trixie) only."
    exit 0
    ;;
  "")
    require_debian_13
    show_main_menu
    ;;
esac
