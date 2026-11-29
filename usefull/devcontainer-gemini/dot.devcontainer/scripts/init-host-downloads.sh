#!/usr/bin/env sh
set -eu

mkdir -p "$HOME"
DL="$HOME/Downloads"

CMD_BIN=""
if command -v cmd.exe >/dev/null 2>&1; then
    CMD_BIN="cmd.exe"
elif [ -x /mnt/c/Windows/System32/cmd.exe ]; then
    CMD_BIN="/mnt/c/Windows/System32/cmd.exe"
fi

if command -v wslpath >/dev/null 2>&1 && [ -n "$CMD_BIN" ]; then
    WIN_UP="$("$CMD_BIN" /c set USERPROFILE 2>/dev/null | sed -n 's/^USERPROFILE=//p' | tr -d '\r\n')"
    if [ -n "$WIN_UP" ]; then
        WIN_DL="$(wslpath -u "$WIN_UP" 2>/dev/null || true)/Downloads"
        if [ -d "$WIN_DL" ]; then
            DL="$WIN_DL"
        fi
    fi
fi

mkdir -p "$DL" 2>/dev/null || true
ln -sfn "$DL" "$HOME/.agy-host-downloads"
