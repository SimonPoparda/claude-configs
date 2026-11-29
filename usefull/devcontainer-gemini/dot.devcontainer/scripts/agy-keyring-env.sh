#!/usr/bin/env bash
# Ensures a single shared D-Bus session and unlocked GNOME Keyring exist for the
# current user in headless containers so `agy` can store and read OAuth tokens.

_agy_keyring_env_file="/tmp/agy-dbus-${UID}.env"

_agy_dbus_alive() {
    [ -f "$_agy_keyring_env_file" ] || return 1
    # shellcheck disable=SC1090
    . "$_agy_keyring_env_file"
    [ -n "${DBUS_SESSION_BUS_PID:-}" ] && kill -0 "$DBUS_SESSION_BUS_PID" 2>/dev/null
}

if ! _agy_dbus_alive; then
    mkdir -p "$HOME/.local/share/keyrings" "$HOME/.cache"
    chmod 700 "$HOME/.local/share/keyrings" 2>/dev/null || true

    _dbus_out="$(dbus-daemon --session --fork --print-address=1 --print-pid=1)"
    _dbus_addr="$(printf '%s\n' "$_dbus_out" | sed -n '1p')"
    _dbus_pid="$(printf '%s\n' "$_dbus_out" | sed -n '2p')"

    {
        printf "export DBUS_SESSION_BUS_ADDRESS='%s'\n" "$_dbus_addr"
        printf "export DBUS_SESSION_BUS_PID='%s'\n" "$_dbus_pid"
    } > "$_agy_keyring_env_file"
    chmod 600 "$_agy_keyring_env_file"

    export DBUS_SESSION_BUS_ADDRESS="$_dbus_addr"
    export DBUS_SESSION_BUS_PID="$_dbus_pid"

    # Unlock (or initialize on first run) the default login keyring with empty password
    printf '\n' | gnome-keyring-daemon --unlock >/dev/null 2>&1 || true
    _keyring_vars="$(printf '\n' | gnome-keyring-daemon --start --components=secrets 2>/dev/null || true)"
    if [ -n "$_keyring_vars" ]; then
        while IFS= read -r _line; do
            case "$_line" in
                *=*)
                    printf 'export %s\n' "$_line" >> "$_agy_keyring_env_file"
                    export "${_line?}"
                    ;;
            esac
        done <<< "$_keyring_vars"
    fi
fi

unset _agy_keyring_env_file _dbus_out _dbus_addr _dbus_pid _keyring_vars _line
unset -f _agy_dbus_alive 2>/dev/null || true
