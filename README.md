<div align="center">

# Noctalia SDDM Theme

![Last Updated](https://img.shields.io/github/last-commit/haikalllp/noctalia-sddm?style=for-the-badge&label=last%20updated)
[![Noctalia Shell](https://img.shields.io/badge/Noctalia-Shell-111827?style=for-the-badge)](https://github.com/anomalyco/noctalia-shell)

</div>

<p align="center">A dynamic, adaptive login interface for <strong>Noctalia Shell</strong>. Built with QML, this theme focuses on wallpaper-driven colors via Matugen, synchronized visuals, and seamless integration with the Noctalia desktop ecosystem.</p>

<table>
  <tr>
    <td>
      <video src="https://github.com/user-attachments/assets/2fac31f1-0007-4d1d-8966-5ba34ccf7222" width="400" controls autoplay loop muted></video>
    </td>
    <td>
      <video src="https://github.com/user-attachments/assets/6e58f631-56e0-4750-b088-9aeb6d54fa01" width="400" controls autoplay loop muted></video>
    </td>
  </tr>
</table>

## Installation

The provided installer handles all dependencies, system configurations, and permissions automatically.

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/ItsABigIgloo/noctalia-sddm.git
    cd noctalia-sddm
    ```

2.  **Run the installer:**
    ```bash
    chmod +x scripts/install.sh
    ./scripts/install.sh
    ```

3.  **Select a theme:**
    The installer will prompt you to choose from available themes:
    ```
    Available themes:

      1) locklike
      2) minimalist
      3) minimalistV2

    Select theme to install [1-3]:
    ```

> **Note:** Re-running the installer will automatically clean up the previous installation before installing a new theme.
> To switch themes, simply re-run the install script and choose your desired theme.

## Sync Setup

The theme syncs your current wallpaper, avatar, and colors to the SDDM login screen.

**Manual Sync:**
Manually apply changes immediately without rebooting:
```bash
sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh
```

**Automatic Posthook:**
For fully automated sync on every wallpaper/color change, see **[POSTHOOK.md](POSTHOOK.md)**.

## Configuration

To customize the theme config, modify it only through the Noctalia/matugen template:

1. Edit `~/.config/noctalia/templates/sddm-theme.conf`
2. Apply sync:
   ```bash
   sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh
   ```

Do not edit `/usr/share/sddm/themes/noctalia/theme.conf` directly, since it will be overwritten by the Noctalia templating system.

> **For a deeper explanation of templating and sync flow, see [TEMPLATING.md](TEMPLATING.md).**

## Testing

Preview the theme without logging out:
```bash
QML_XHR_ALLOW_FILE_READ=1 sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/noctalia
```

> **Note:** The `QML_XHR_ALLOW_FILE_READ` environment variable is required for quotes to display in test mode.

## Troubleshooting

**SDDM theme looks broken or colors are missing**

Make sure Noctalia's color generation has been triggered first, then sync:
```bash
# Trigger color generation through Noctalia, then:
sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh
```

**Noctalia dots, states and config files being owned by root**

```bash
./scripts/fix-permissions.sh
```

## Requirements

> **Note:** This theme was made for Noctalia Shell. You can still use it on other setups but dynamic colors and wallpapers won't work.

List of requirements:
* **SDDM**
* **qt6-declarative**
* **qt6-5compat**
* **qt6-multimedia**
* **qt6-svg**
* **qt6-virtualkeyboard**
* **ffmpeg**
* **jq**
* **Material Symbols Outlined** (required for power/reboot icons)
* **Rubik Font** (default text)
