#!/usr/bin/env bash
set -euo pipefail

# Get the real user and home directory
if [ -n "$SUDO_USER" ]; then
    REAL_USER="$SUDO_USER"
else
    echo "ERROR: Cannot determine target user. Try running with sudo." >&2
    exit 1
fi
REAL_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
NOCTALIA_CACHE="$REAL_HOME/.cache/noctalia"
THEME_DIR="/usr/share/sddm/themes/noctalia"

# 2. Sync avatar files into theme assets so sddm can safely access them without permission issues.
if [ -f "$REAL_HOME/.face.icon" ]; then
    cp -f "$REAL_HOME/.face.icon" "$THEME_DIR/assets/avatar.face.icon"
    chmod 644 "$THEME_DIR/assets/avatar.face.icon"
    echo "✓ Synced avatar.face.icon"
else
    rm -f "$THEME_DIR/assets/avatar.face.icon"
fi

if [ -f "$REAL_HOME/.face" ]; then
    cp -f "$REAL_HOME/.face" "$THEME_DIR/assets/avatar.face"
    chmod 644 "$THEME_DIR/assets/avatar.face"
    echo "✓ Synced avatar.face"
else
    rm -f "$THEME_DIR/assets/avatar.face"
fi

# 3. Sync Colors
if [ -f "$NOCTALIA_CACHE/sddm-theme.conf" ]; then
    cp -f "$NOCTALIA_CACHE/sddm-theme.conf" "$THEME_DIR/theme.conf"
    chmod 644 "$THEME_DIR/theme.conf"
fi

# 4. Sync Wallpaper LAST
WALLPAPERS_JSON="$NOCTALIA_CACHE/wallpapers.json"
if [[ -f "$WALLPAPERS_JSON" ]] && command -v jq &>/dev/null; then
    WALLPAPER_PATH=$(jq -r '.wallpapers | to_entries[0].value.dark // empty' "$WALLPAPERS_JSON" 2>/dev/null) || WALLPAPER_PATH=""

    if [[ -n "$WALLPAPER_PATH" && -f "$WALLPAPER_PATH" ]]; then
        FILENAME=$(basename "$WALLPAPER_PATH")
        EXT="${FILENAME##*.}"
        TARGET="background.$EXT"

        rm -f "$THEME_DIR/assets/background."*

        cp -f "$WALLPAPER_PATH" "$THEME_DIR/assets/$TARGET"
        chmod 644 "$THEME_DIR/assets/$TARGET"
        echo "✓ Synced $TARGET"
    else
        echo "⚠ No wallpaper found in $WALLPAPERS_JSON"
    fi
elif [[ ! -f "$WALLPAPERS_JSON" ]]; then
    echo "⚠ $WALLPAPERS_JSON not found, skipping wallpaper sync"
else
    echo "⚠ jq not installed, skipping wallpaper sync"
fi
