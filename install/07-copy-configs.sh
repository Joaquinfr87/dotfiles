#!/usr/bin/env bash
# ==============================================================================
# install/07-copy-configs.sh — Deploy dotfiles, Git identity and optional secrets
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/00-helpers.sh"

PROFILE="${1:-${DOTFILES_PROFILE:-desktop}}"

log_step "Deploying configuration files for profile: $PROFILE"

# 1. Use the repository's own dotfiles synchronizer
"$DOTFILES_DIR/bin/dot-sync" deploy "$PROFILE"

# 2. Personal Git identity from .env / environment -> ~/.gitconfig.local
mkdir -p "$HOME"
touch "$HOME/.gitconfig.local"
chmod 600 "$HOME/.gitconfig.local"
if [[ -n "${GIT_USER_NAME:-}" ]] && has_cmd git; then
  git config --file "$HOME/.gitconfig.local" user.name "$GIT_USER_NAME"
  log_ok "Git user.name configured in ~/.gitconfig.local."
fi
if [[ -n "${GIT_USER_EMAIL:-}" ]] && has_cmd git; then
  git config --file "$HOME/.gitconfig.local" user.email "$GIT_USER_EMAIL"
  log_ok "Git user.email configured in ~/.gitconfig.local."
fi

# 3. Optional API tokens -> ~/.config/dotfiles/secrets.env (chmod 600, never in repo)
escape_env_value() {
  local value=$1
  value=${value//\\/\\\\}
  value=${value//\"/\\\"}
  printf '%s' "$value"
}

SECRET_KEYS=(
  OPENAI_API_KEY
  ANTHROPIC_API_KEY
  OPENCODE_API_KEY
  GROQ_API_KEY
  GEMINI_API_KEY
  OPENROUTER_API_KEY
  GITHUB_TOKEN
  CONTEXT7_API_KEY
)
SECRETS_FILE="$HOME/.config/dotfiles/secrets.env"

declare -A provided_secrets=()
for key in "${SECRET_KEYS[@]}"; do
  if [[ -n "${!key:-}" ]]; then
    provided_secrets["$key"]=1
  fi
done

if (( ${#provided_secrets[@]} > 0 )); then
  mkdir -p "$HOME/.config/dotfiles"
  tmp_file="$(umask 077 && mktemp "$HOME/.config/dotfiles/.secrets.env.XXXXXX")"
  trap 'rm -f "$tmp_file"' EXIT

  {
    echo "# Generated from .env by the dotfiles installer. Do not commit."
    # Preserve existing secrets that are not being overridden by .env/environment.
    if [[ -f "$SECRETS_FILE" ]]; then
      while IFS= read -r line || [[ -n "$line" ]]; do
        trimmed="${line#"${line%%[![:space:]]*}"}"
        [[ -z "$trimmed" || "$trimmed" == \#* ]] && continue
        existing_key="${trimmed#export }"
        if [[ "$existing_key" == *=* ]]; then
          existing_key="${existing_key%%=*}"
          existing_key="${existing_key%"${existing_key##*[![:space:]]}"}"
          if [[ "$existing_key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
            if [[ -n "${provided_secrets[$existing_key]+x}" ]]; then
              continue
            fi
          fi
        fi
        printf '%s\n' "$line"
      done < "$SECRETS_FILE"
    fi
    for key in "${SECRET_KEYS[@]}"; do
      if [[ -n "${!key:-}" ]]; then
        printf 'export %s="%s"\n' "$key" "$(escape_env_value "${!key}")"
      fi
    done
  } > "$tmp_file"

  chmod 600 "$tmp_file"
  mv "$tmp_file" "$SECRETS_FILE"
  trap - EXIT
  log_ok "Optional API tokens saved to $SECRETS_FILE (mode 600)."
fi

log_ok "All configuration files copied successfully (previous versions were backed up)."
