#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> Setting up Ayuxhdots2..."

# 1. Install core packages (Arch Linux)
if command -v pacman &>/dev/null; then
    echo "==> Checking/installing packages..."
    sudo pacman -S --needed --noconfirm \
        hyprland hyprpaper waybar fuzzel mako fastfetch
else
    echo "Warning: pacman not found. Skipping package install."
fi

# 2. Backup existing configs
mkdir -p "$BACKUP_DIR"
for dir in mako waybar fastfetch fuzzel hypr; do
    if [ -d "$CONFIG_DIR/$dir" ]; then
        echo "==> Backing up $CONFIG_DIR/$dir -> $BACKUP_DIR/$dir"
        cp -r "$CONFIG_DIR/$dir" "$BACKUP_DIR/"
    fi
done

# 3. Copy dotfiles
echo "==> Copying configs..."
mkdir -p "$CONFIG_DIR"/{mako,waybar,fastfetch,fuzzel,hypr}

cp -r "$REPO_DIR/mako/"* "$CONFIG_DIR/mako/" 2>/dev/null || true
cp -r "$REPO_DIR/waybar/"* "$CONFIG_DIR/waybar/" 2>/dev/null || true
cp -r "$REPO_DIR/fastfetch/"* "$CONFIG_DIR/fastfetch/" 2>/dev/null || true
cp -r "$REPO_DIR/fuzzel/"* "$CONFIG_DIR/fuzzel/" 2>/dev/null || true
cp "$REPO_DIR/hypr/hyprland.lua" "$CONFIG_DIR/hypr/" 2>/dev/null || true
cp "$REPO_DIR/hypr/hyprpaper.conf" "$CONFIG_DIR/hypr/" 2>/dev/null || true

# 4. Copy scripts & make executable
if [ -d "$REPO_DIR/scripts" ] && [ "$(ls -A "$REPO_DIR/scripts")" ]; then
    echo "==> Installing scripts to ~/.local/bin..."
    mkdir -p "$HOME/.local/bin"
    cp -r "$REPO_DIR/scripts/"* "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/"*
fi

echo "==> Done! Old configs (if any) are backed up at: $BACKUP_DIR"
echo "    Reload Hyprland or log out/in to apply changes."
