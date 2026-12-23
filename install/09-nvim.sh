#!/usr/bin/env bash
# ==============================================================================
# install/09-nvim.sh — Bootstrap Neovim plugins, Tree-sitter parsers and LSPs
# ==============================================================================
# Works for both desktop and server profiles: it does not require Wayland.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/00-helpers.sh"

log_step "Bootstrapping Neovim configuration (plugins, parsers, LSP servers)"

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if ! has_cmd nvim; then
  log_err "Neovim is not installed. Run 02-cli-tools.sh first."
  exit 1
fi

if [[ ! -f "$HOME/.config/nvim/init.lua" ]]; then
  log_err "Neovim configuration is not deployed at ~/.config/nvim. Run 07-copy-configs.sh first."
  exit 1
fi

mason_bin="$HOME/.local/share/nvim/mason/bin"
mason_missing=()
[[ -x "$mason_bin/lua-language-server" ]] || mason_missing+=(lua-language-server)
[[ -x "$mason_bin/vtsls" ]] || mason_missing+=(vtsls)
[[ -x "$mason_bin/vscode-json-language-server" ]] || mason_missing+=(json-lsp)

nvim_args=(
  --headless -i NONE
  -c 'lua local want={"lua","markdown","markdown_inline","typescript","javascript","rust","php"}; local ok=vim.wait(300000,function() local have={}; for _,p in ipairs(require("nvim-treesitter").get_installed()) do have[p]=true end; for _,w in ipairs(want) do if not have[w] then return false end end; return true end,500); if not ok then error("Tree-sitter parser installation timed out") end'
)
if (( ${#mason_missing[@]} > 0 )); then
  log_info "Installing NeoVim plugins and Mason LSP servers: ${mason_missing[*]}..."
  nvim_args+=(-c "MasonInstall ${mason_missing[*]}")
else
  log_ok "Neovim plugins and Mason LSP servers are already installed."
fi
nvim_args+=(-c 'qa!')

log_info "Verifying vim.pack plugins and Tree-sitter parsers..."
if nvim "${nvim_args[@]}"; then
  log_ok "Neovim plugins, parsers and LSP servers are ready."
else
  log_warn "Neovim bootstrap reported errors. Open Neovim and run :checkhealth to inspect."
fi
