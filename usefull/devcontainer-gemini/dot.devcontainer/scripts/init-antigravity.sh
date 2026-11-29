#!/usr/bin/env bash
set -euo pipefail

# Ensure persistent volumes and host-mount symlink have usable permissions
for dir in "$HOME/.gemini" "$HOME/.gemini/antigravity-cli" "$HOME/.local/share/keyrings" "$HOME/.config/google-chrome"; do
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir" 2>/dev/null || sudo mkdir -p "$dir"
    fi
    if [ ! -w "$dir" ]; then
        sudo chown -R "$(id -u):$(id -g)" "$dir"
    fi
done

# Convenience symlink ~/Downloads -> mounted host Downloads folder
if [ -d "$HOME/host-downloads" ] && [ ! -e "$HOME/Downloads" ]; then
    ln -sfn "$HOME/host-downloads" "$HOME/Downloads"
fi

# Seed default Antigravity CLI settings on first run (preserve existing user settings)
SETTINGS_FILE="$HOME/.gemini/antigravity-cli/settings.json"
if [ ! -f "$SETTINGS_FILE" ]; then
    cat > "$SETTINGS_FILE" <<'EOF'
{
  "allowNonWorkspaceAccess": true,
  "enableTerminalSandbox": false,
  "toolPermission": "always-proceed",
  "trustedWorkspaces": [
    "/workspace"
  ]
}
EOF
elif command -v jq >/dev/null 2>&1; then
    # Ensure /workspace is trusted without overwriting user's model/other preferences
    tmp_file="$(mktemp)"
    jq '
      .allowNonWorkspaceAccess = (.allowNonWorkspaceAccess // true) |
      .enableTerminalSandbox = false |
      .trustedWorkspaces = (((.trustedWorkspaces // []) + ["/workspace"]) | unique)
    ' "$SETTINGS_FILE" > "$tmp_file" && mv "$tmp_file" "$SETTINGS_FILE"
fi

# Warm up D-Bus + GNOME Keyring session
if [ -r /usr/local/bin/agy-keyring-env.sh ]; then
    # shellcheck disable=SC1091
    . /usr/local/bin/agy-keyring-env.sh
fi

echo "Antigravity devcontainer initialized. Run 'agyd' for 'agy --dangerously-skip-permissions'."
