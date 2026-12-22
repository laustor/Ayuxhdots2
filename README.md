# Hyprion

A lightweight, Wayland-native **Arch Linux + Hyprland** setup engineered to stay quiet at idle, launch tools instantly, and stay easy to read, maintain, and customize — with zero background bloat.

## Previews

| | | |
| :---: | :---: | :---: |
| ![Preview 1](screenshots/ss1.png) | ![Preview 2](screenshots/ss2.png) | ![Preview 3](screenshots/ss3.png) |
| ![Preview 4](screenshots/ss4.png) | ![Preview 5](screenshots/ss5.png) | ![Preview 6](screenshots/ss6.png) |

## What's Inside

- `hypr/` — `hyprland.lua` compositor configuration, `hyprpaper.conf`, and `hyprlock.conf`
- `waybar/` — clean, minimal status bar focused on essentials
- `rofi/` & `fuzzel/` — fast keyboard-driven launchers and pickers
- `kitty/` — lightweight GPU-accelerated terminal config
- `mako/` — minimal Wayland notification daemon
- `fastfetch/` — compact system summary output
- `scripts/` — daily utility scripts deployed to `~/.local/bin`
- `bin/hyprion-update` — one-command updater that pulls latest commits and reapplies configs
- `install.sh` — automated installer with backups, dependency checks, and permission setup

## Prerequisites

- **OS:** Arch Linux (Wayland session)
- **Tools:** `git` and `sudo` access (for installing packages via `pacman`)

## Quick Install

Run as a normal user (do **not** run `install.sh` with `sudo`; it prompts for `sudo` only during package installation):

```bash
git clone [https://github.com/laustor/Hyprion.git](https://github.com/laustor/Hyprion.git) ~/.local/share/hyprion
cd ~/.local/share/hyprion
chmod +x install.sh
./install.sh

What install.sh Does

    Installs core and supporting Wayland packages via pacman --needed (hyprland, hyprpaper, hyprlock, waybar, rofi, fuzzel, kitty, mako, fastfetch, and utilities).

    Backs up any existing configs in ~/.config/ to ~/.config-backup-YYYYMMDD-HHMMSS.

    Deploys all dotfiles into ~/.config/.

    Copies helper scripts and hyprion-update to ~/.local/bin/ with executable permissions.

After installation finishes, reload Hyprland or log out and back in.
Updating

Pull latest commits from GitHub and reapply changes without re-cloning:
Bash

hyprion-update

Manual Install

If you only want specific components instead of running the installer:
Bash

# Config directories
cp -r mako waybar fastfetch fuzzel rofi kitty ~/.config/

# Hyprland configs
mkdir -p ~/.config/hypr
cp hypr/hyprland.lua hypr/hyprpaper.conf ~/.config/hypr/

# Scripts & updater
mkdir -p ~/.local/bin
cp -r scripts/* bin/hyprion-update ~/.local/bin/
chmod +x ~/.local/bin/*

Notes & Customization

    Display & Input: Monitor mode defaults to preferred in hypr/hyprland.lua; adjust scaling, refresh rate, or input rules there.

    Wallpapers: Update ~/.config/hypr/hyprpaper.conf with your preferred wallpaper paths before reloading.

    PATH: Ensure ~/.local/bin is in your PATH so hyprion-update and helper scripts work from anywhere.

Credits

    Waybar configuration adapted from Hancore-linux.

Made by Ayush (laustor)
