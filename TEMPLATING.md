# How Noctalia Templating Works

This file explains how Noctalia generates colors for the SDDM theme via Matugen.

## 1) Template source

Noctalia reads user templates from:

- `~/.config/noctalia/templates/`

For this theme, the template file is:

- `~/.config/noctalia/templates/sddm-theme.conf`

## 2) Template format

The template uses Matugen placeholders, for example:

```ini
mPrimary=#{{ colors.primary.default.hex }}
mOnPrimary=#{{ colors.on_primary.default.hex }}
```

These follow Matugen's naming convention: `colors.<color_name>.default.hex`.

## 3) Generated output

Noctalia (via Matugen) reads the template, renders the placeholders into real color values, and writes them to:

- `~/.cache/noctalia/sddm-theme.conf`

Example generated values:

```ini
mPrimary=#b0d18b
mOnPrimary=#1d3702
```

## 4) What the scripts do

- `scripts/install.sh` installs the template to `~/.config/noctalia/templates/sddm-theme.conf` and registers it in `~/.config/noctalia/user-templates.toml`.
- `scripts/sync.sh` copies the generated values from `~/.cache/noctalia/sddm-theme.conf` to `/usr/share/sddm/themes/noctalia/theme.conf`, and syncs the wallpaper from `~/.cache/noctalia/wallpapers.json`.

## 5) Which file should you edit?

Edit this file for your custom values:

- `~/.config/noctalia/templates/sddm-theme.conf`

Do not edit `/usr/share/sddm/themes/noctalia/theme.conf` directly, because sync will overwrite it.
