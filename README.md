# Ayuxhdots2

My personal Arch Linux + Hyprland dotfiles, built to be fast, minimal, and free of background bloat.

I daily-drive this on modest hardware, so everything here is tuned to idle light, launch instantly, and stay easy to read and modify.

## Previews

| | | |
| :---: | :---: | :---: |
| ![Preview 1](screenshots/ss1.png) | ![Preview 2](screenshots/ss2.png) | ![Preview 3](screenshots/ss3.png) |
| ![Preview 4](screenshots/ss4.png) | ![Preview 5](screenshots/ss5.png) | ![Preview 6](screenshots/ss6.png) |

## What's Inside

- `hypr/` — `hyprland.lua` window manager config and `hyprpaper.conf` for lightweight wallpaper handling
- `waybar/` — clean, minimal status bar with just the essentials
- `fuzzel/` — fast, keyboard-first application launcher
- `mako/` — lightweight Wayland notification daemon
- `fastfetch/` — minimal system info output
- `scripts/` — small daily utility scripts (installed to `~/.local/bin`)
- `install.sh` — automated installer that handles packages, backups, and config placement

## Prerequisites

- **Arch Linux** (Wayland)
- `git` and `sudo` access (for installing packages via `pacman`)

## Quick Install (Recommended)

Clone the repo and run the install script:

    git clone https://github.com/laustor/Ayuxhdots2.git
    cd Ayuxhdots2
    chmod +x install.sh
    ./install.sh

What `install.sh` does:
1. Installs core packages via `pacman --needed` (`hyprland`, `hyprpaper`, `waybar`, `fuzzel`, `mako`, `fastfetch`).
2. Backs up any existing configs in `~/.config/` to a timestamped folder (`~/.config-backup-YYYYMMDD-HHMMSS`).
3. Copies all dotfiles into `~/.config/`.
4. Copies helper scripts into `~/.local/bin/` and marks them executable.

After it finishes, reload Hyprland or log out and back in to apply everything.

## Manual Install

If you only want specific configs instead of running the script:

    # Copy main configs
    cp -r mako waybar fastfetch fuzzel ~/.config/

    # Copy Hyprland configs
    mkdir -p ~/.config/hypr
    cp hypr/hyprland.lua hypr/hyprpaper.conf ~/.config/hypr/

    # Copy scripts (optional)
    mkdir -p ~/.local/bin
    cp -r scripts/* ~/.local/bin/
    chmod +x ~/.local/bin/*

## Notes & Customization

- **Display & Input:** Monitor mode is set to `preferred` in `hypr/hyprland.lua` so it adapts automatically, and you can tweak scaling or input settings there.
- **Wallpapers:** Point `~/.config/hypr/hyprpaper.conf` to your own wallpaper path before reloading.
- **Scripts:** Make sure `~/.local/bin` is in your `PATH` if you want to run the helper scripts from anywhere.

## Credits

- The **Waybar** configuration is copied/adapted from **Hancore-linux**.

---

Made by [Ayush (laustor)](https://github.com/laustor)
