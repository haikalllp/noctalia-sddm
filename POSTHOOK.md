# Posthook Setup

Use this if you want `sync.sh` to run automatically right after wallpaper/color changes (DOESN'T REQUIRE REBOOT).

## 1) Configure the posthook

The installer automatically registers the SDDM template in `~/.config/noctalia/user-templates.toml`:

```toml
[templates.sddm]
input_path="~/.config/noctalia/templates/sddm-theme.conf"
output_path="~/.cache/noctalia/sddm-theme.conf"
post_hook="sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh"
```

No manual configuration is needed — the installer handles this for you.

## 2) Allow passwordless sudo for this one command

Without this, the posthook will fail because it waits for sudo input.

Create a sudoers drop-in:

```bash
export EDITOR=nano && sudo -E visudo -f /etc/sudoers.d/noctalia-sddm-sync
```

Add this line (replace `your_username`):

```sudoers
your_username ALL=(root) NOPASSWD: /usr/share/sddm/themes/noctalia/scripts/sync.sh
```

This grants passwordless sudo only for the sync script.

## 3) Verify

Run:

```bash
sudo /usr/share/sddm/themes/noctalia/scripts/sync.sh
```

It should finish without prompting for a password.

## Notes

- The posthook is triggered by Noctalia's template system whenever colors are regenerated (e.g. wallpaper change).
- Make sure `jq` is installed — it's required for parsing `wallpapers.json` during sync.
