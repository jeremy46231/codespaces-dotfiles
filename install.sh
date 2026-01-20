#!/bin/bash
set -euo pipefail

# Find VS Code CLI - may not be in PATH depending on how the script is run
# The wrapper at /usr/local/bin/code may exist but fail if remote-cli isn't in PATH
CODE_CMD=""
if command -v code &> /dev/null && code --version &> /dev/null; then
  CODE_CMD="code"
else
  # Find the code binary directly in /vscode
  CODE_CMD=$(find /vscode/bin -name "code" -path "*/remote-cli/*" -type f 2>/dev/null | head -1)
fi
if [ -z "$CODE_CMD" ]; then
  echo "Warning: VS Code CLI not found, skipping extension installs" >&2
fi

ensure_bun() {
  if command -v bun &> /dev/null; then
    return
  fi

  npm i -g bun
}

# EXTENSION_LIST=""

install_extension() {
  local extension="$1"

  if [ -z "$CODE_CMD" ]; then
    echo "Skipping $extension install; CODE_CMD not found" >&2
    return 0
  fi

  # if [ -z "$EXTENSION_LIST" ]; then
  #   EXTENSION_LIST="$($CODE_CMD --list-extensions)"
  # fi

  # if printf '%s\n' "$EXTENSION_LIST" | grep -Fxq "$extension"; then
  #   return 0
  # fi

  "$CODE_CMD" --install-extension "$extension"
  # EXTENSION_LIST="$EXTENSION_LIST
# $extension"
}

install_amp_cli() {
  if ! command -v amp &> /dev/null; then
    curl -fsSL https://ampcode.com/install.sh | bash
  fi
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

copy_dotfiles() {
  if [ -d "$SCRIPT_DIR/dotfiles" ]; then
    cp -r "$SCRIPT_DIR/dotfiles/." "$HOME/"
    echo "Dotfiles copied to $HOME"
  fi
}

ensure_bun

# Amp
# $AMP_API_KEY is set in Codespaces env vars
install_extension "sourcegraph.amp"
install_amp_cli

# Copy dotfiles to home directory
copy_dotfiles

# Merge vscode.jsonc into VS Code machine settings
bun "$SCRIPT_DIR/merge-vscode-settings.ts"

# Hackatime
if [ -n "${HACKATIME_API_KEY:-}" ]; then # in Codespaces env vars
  # Install and enable wakatime extension
  install_extension "wakatime.vscode-wakatime"
  cat > ~/.wakatime.cfg << EOL
[settings]
api_url = https://hackatime.hackclub.com/api/hackatime/v1
api_key = ${HACKATIME_API_KEY}
heartbeat_rate_limit_seconds = 30
EOL
else
  cat > ~/.wakatime.cfg << EOL
[settings]
disabled = true
EOL
fi
