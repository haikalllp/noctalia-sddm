#!/usr/bin/env bash
set -euo pipefail

# Prevent running with sudo - the script uses sudo internally for some commands
if [ "$(id -u)" -eq 0 ]; then
    echo "ERROR: Do not run this script with sudo. Run it normally." >&2
    exit 1
fi

# Dynamically find the project root regardless of where this script is called from
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
THEMES_DIR="$PROJECT_ROOT/themes"

THEME_NAME="noctalia"
INSTALL_DIR="/usr/share/sddm/themes/$THEME_NAME"

# --- Sudo check ---
echo "noctalia SDDM Theme Installer"
echo "This script requires sudo privileges to install the theme."
echo ""
if ! sudo -v; then
    echo "✗ Sudo authentication failed. Exiting."
    exit 1
fi
echo "✓ Sudo authenticated"
# -----------------

# --- Check for existing installation ---
if [[ -d "$INSTALL_DIR" ]]; then
    echo ""
    echo "============================================================"
    echo "                    CLEAN UP / UPDATE"
    echo "============================================================"
    echo "Previous installation exists, cleaning and updating..."
    chmod +x "$SCRIPT_DIR/uninstall.sh"
    "$SCRIPT_DIR/uninstall.sh"
fi
# ------------------------

# --- Dependency Check ---
echo ""
echo "============================================================"
echo "                       INSTALL THEME"
echo "============================================================"

DEPENDENCIES=(
    "sddm"
    "qt6-declarative"
    "qt6-5compat"
    "qt6-svg"
    "qt6-virtualkeyboard"
    "ffmpeg"
    "jq"
)

echo "Checking dependencies..."
MISSING_PKGS=()

for pkg in "${DEPENDENCIES[@]}"; do
    if ! pacman -Qs "$pkg" > /dev/null; then
        MISSING_PKGS+=("$pkg")
    fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
    echo "📦 Missing packages found: ${MISSING_PKGS[*]}"
    echo "Installing missing dependencies..."
    sudo pacman -S --noconfirm "${MISSING_PKGS[@]}"
else
    echo "✓ All dependencies met."
fi
# ------------------------

# --- Theme Selection ---
echo ""
echo "Available themes:"
echo ""

# Get list of available themes
THEMES=()
THEME_NUM=1
for theme_path in "$THEMES_DIR"/*/; do
    if [ -d "$theme_path" ]; then
        theme_name=$(basename "$theme_path")
        THEMES+=("$theme_name")
        echo "  $THEME_NUM) $theme_name"
        ((THEME_NUM++))
    fi
done

if [ ${#THEMES[@]} -eq 0 ]; then
    echo "✗ Error: No themes found in $THEMES_DIR"
    exit 1
fi

echo ""
read -p "Select theme to install [1-${#THEMES[@]}]: " selection

# Validate selection
if ! [[ "$selection" =~ ^[0-9]+$ ]] || [ "$selection" -lt 1 ] || [ "$selection" -gt ${#THEMES[@]} ]; then
    echo "✗ Invalid selection"
    exit 1
fi

SELECTED_THEME="${THEMES[$((selection-1))]}"
THEME_SOURCE="$THEMES_DIR/$SELECTED_THEME"

echo ""
echo "Installing noctalia SDDM Theme ($SELECTED_THEME)..."

# 1. Create theme directory and copy selected theme files
sudo mkdir -p "$INSTALL_DIR"

# Copy all files from selected theme
sudo cp -r "$THEME_SOURCE"/* "$INSTALL_DIR/"

# Copy universal sync script
sudo mkdir -p "$INSTALL_DIR/scripts"
sudo cp "$PROJECT_ROOT/scripts/sync.sh" "$INSTALL_DIR/scripts/"

echo "✓ Copied theme '$SELECTED_THEME' to $INSTALL_DIR"

# 2. Create template configuration in user's home directory
echo "Creating color template configuration..."
mkdir -p "$HOME/.config/noctalia/templates"
if [ -f "$THEME_SOURCE/theme.conf.template" ]; then
    cp "$THEME_SOURCE/theme.conf.template" "$HOME/.config/noctalia/templates/sddm-theme.conf"
    echo "✓ Template created at ~/.config/noctalia/templates/sddm-theme.conf"
else
    echo "No theme.conf.template found, skipping template creation"
fi

# 2b. Register template in Noctalia's user-templates.toml
TEMPLATES_TOML="$HOME/.config/noctalia/user-templates.toml"
echo "Registering SDDM template in Noctalia..."
if [ -f "$TEMPLATES_TOML" ]; then
    if grep -q '\[templates\.sddm\]' "$TEMPLATES_TOML"; then
        echo "✓ [templates.sddm] already registered in user-templates.toml"
    else
        echo "" >> "$TEMPLATES_TOML"
        cat >> "$TEMPLATES_TOML" <<'TOML'
[templates.sddm]
input_path="~/.config/noctalia/templates/sddm-theme.conf"
output_path="~/.cache/noctalia/sddm-theme.conf"
post_hook="sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh"
TOML
        echo "✓ Added [templates.sddm] to user-templates.toml"
    fi
else
    mkdir -p "$(dirname "$TEMPLATES_TOML")"
    cat > "$TEMPLATES_TOML" <<'TOML'
[config]

[templates]

TOML
    cat >> "$TEMPLATES_TOML" <<'TOML'
[templates.sddm]
input_path="~/.config/noctalia/templates/sddm-theme.conf"
output_path="~/.cache/noctalia/sddm-theme.conf"
post_hook="sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh"
TOML
    echo "✓ Created user-templates.toml with [templates.sddm]"
fi

# 3. Fix permissions so sync.sh have proper root access
sudo chown -R root:root "$INSTALL_DIR"
sudo chmod -R 755 "$INSTALL_DIR"
if [ -d "$INSTALL_DIR/assets" ]; then
    sudo find "$INSTALL_DIR/assets" -type d -exec chmod 755 {} \;
    sudo find "$INSTALL_DIR/assets" -type f -exec chmod 644 {} \;
fi
sudo chmod 644 "$INSTALL_DIR/theme.conf"
sudo chmod +x "$INSTALL_DIR/scripts/sync.sh"

#4. Set the Current theme via drop-in only
sudo mkdir -p /etc/sddm.conf.d
cat <<'DROPIN' | sudo tee /etc/sddm.conf.d/noctalia.conf > /dev/null
[General]
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

[Theme]
Current=noctalia
DROPIN
echo "✓ Created /etc/sddm.conf.d/noctalia.conf"

# 5. Run sync script
echo "Running initial sync..."
sudo "$INSTALL_DIR/scripts/sync.sh"
echo "✓ Initial sync complete"

echo ""
echo "✅ Installation Complete!"
echo "Set: Current=$THEME_NAME"
cat <<"EOF"
    _   __           __        ___      
   / | / /___  _____/ /_____ _/ (_)___ _
  /  |/ / __ \/ ___/ __/ __ `/ / / __ `/
 / /|  / /_/ / /__/ /_/ /_/ / / / /_/ / 
/_/ |_/\____/\___/\__/\__,_/_/_/\__,_/  
EOF

echo "------------------------------------------------"

# Ask to run post-install checks
read -p "Run post-install checks? [Y/n]: " run_check
if [[ -z "$run_check" ]] || [[ "$run_check" =~ ^[Yy]$ ]]; then
    echo ""
    echo "============================================================"
    echo "                    POST-INSTALL CHECKS"
    echo "============================================================"
    chmod +x "$SCRIPT_DIR/check.sh"
    "$SCRIPT_DIR/check.sh"
fi
