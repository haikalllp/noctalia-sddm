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

# 2. Sync avatar from noctalia settings
SETTINGS_JSON="$REAL_HOME/.config/noctalia/settings.json"
if [[ -f "$SETTINGS_JSON" ]] && command -v jq &>/dev/null; then
    AVATAR_PATH=$(jq -r '.general.avatarImage // empty' "$SETTINGS_JSON" 2>/dev/null) || AVATAR_PATH=""

    if [[ -n "$AVATAR_PATH" && -f "$AVATAR_PATH" ]]; then
        FILENAME=$(basename "$AVATAR_PATH")
        EXT="${FILENAME##*.}"
        TARGET="avatar.$EXT"

        rm -f "$THEME_DIR/assets/avatar."*

        cp -f "$AVATAR_PATH" "$THEME_DIR/assets/$TARGET"
        chmod 644 "$THEME_DIR/assets/$TARGET"
        echo "✓ Synced $TARGET"
    else
        rm -f "$THEME_DIR/assets/avatar."*
        echo "⚠ No avatar found in $SETTINGS_JSON"
    fi
elif [[ ! -f "$SETTINGS_JSON" ]]; then
    echo "⚠ $SETTINGS_JSON not found, skipping avatar sync"
else
    echo "⚠ jq not installed, skipping avatar sync"
fi

# 3. Sync Colors
if [ -f "$NOCTALIA_CACHE/sddm-theme.conf" ]; then
    cp -f "$NOCTALIA_CACHE/sddm-theme.conf" "$THEME_DIR/theme.conf"
    chmod 644 "$THEME_DIR/theme.conf"
    echo "✓ Synced colors to theme.conf"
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
