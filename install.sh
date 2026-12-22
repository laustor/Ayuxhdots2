#!/usr/bin/env bash
set -euo pipefail

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backup-$(date +'%Y%m%d-%H%M%S')"
BIN_DIR="$HOME/.local/bin"

log()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[ERR]${NC} $1"; exit 1; }

UPDATE_MODE=false
if [[ "${1:-}" == "--update" ]]; then
    UPDATE_MODE=true
fi

# 1. Prevent running as root (keeps ~/.config owned by the normal user)
if [[ "$EUID" -eq 0 ]]; then
    err "Do NOT run this script with sudo. Run './install.sh' normally — it will ask for sudo only when installing packages."
fi

# 2. Check Arch / pacman
if ! command -v pacman >/dev/null 2>&1; then
    err "This script is designed for Arch Linux (pacman not found)."
fi

# 3. Packages (minimal & Wayland-native)
PACKAGES=(
    # Hyprland core
    hyprland
    hyprpaper
    hyprlock
    xdg-desktop-portal-hyprland

    # Terminal, bar, launchers & notifications
    kitty
    waybar
    rofi
    fuzzel
    mako
    wlsunset
    libnotify

    # Screenshots & clipboard
    grim
    slurp
    wl-clipboard

    # Audio, brightness & system utils
    pipewire
    wireplumber
    pavucontrol
    brightnessctl
    playerctl
    network-manager-applet
    bluez
    bluez-utils
    fastfetch
    jq

    # Fonts
    ttf-jetbrains-mono-nerd
    noto-fonts
    noto-fonts-emoji
)

if [[ "$UPDATE_MODE" == false ]]; then
    log "Installing Hyprion dependencies..."
else
    log "Update mode: verifying dependencies..."
fi
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
ok "Packages ready."

# 4. Create standard directories
log "Creating required directories..."
mkdir -p \
    "$CONFIG_DIR" \
    "$HOME/Pictures/Screenshot" \
    "$HOME/Pictures/Slurp" \
    "$HOME/Pictures/Wallpapers" \
    "$BIN_DIR"
ok "Directories ready."

# 5. Helper to safely backup and deploy config directories
deploy_dir() {
    local name="$1"
    local src="$DOTS_DIR/$name"
    local dst="$CONFIG_DIR/$name"

    if [[ ! -d "$src" ]]; then
        warn "Skipping $name (not found in repo)"
        return
    fi

    if [[ -e "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dst" "$BACKUP_DIR/$name"
        log "Backed up ~/.config/$name -> $BACKUP_DIR/$name"
    fi

    cp -r "$src" "$dst"
    ok "Deployed ~/.config/$name"
}

# 6. Deploy config folders
CONFIG_DIRS=(
    hypr
    waybar
    rofi
    fuzzel
    kitty
    mako
    fastfetch
)

for dir in "${CONFIG_DIRS[@]}"; do
    deploy_dir "$dir"
done

# 7. Ensure hyprpaper.conf & hyprlock.conf are in ~/.config/hypr/
mkdir -p "$CONFIG_DIR/hypr"
if [[ -f "$DOTS_DIR/hypr/hyprpaper.conf" ]]; then
    cp "$DOTS_DIR/hypr/hyprpaper.conf" "$CONFIG_DIR/hypr/hyprpaper.conf"
    ok "Ensured ~/.config/hypr/hyprpaper.conf"
elif [[ -f "$DOTS_DIR/hyprpaper/hyprpaper.conf" ]]; then
    cp "$DOTS_DIR/hyprpaper/hyprpaper.conf" "$CONFIG_DIR/hypr/hyprpaper.conf"
    ok "Ensured ~/.config/hypr/hyprpaper.conf (from hyprpaper/)"
fi

if [[ -f "$DOTS_DIR/hypr/hyprlock.conf" ]]; then
    cp "$DOTS_DIR/hypr/hyprlock.conf" "$CONFIG_DIR/hypr/hyprlock.conf"
    ok "Ensured ~/.config/hypr/hyprlock.conf"
fi

# 8. Deploy standalone scripts & fix executable permissions
if [[ -d "$DOTS_DIR/scripts" ]]; then
    cp -f "$DOTS_DIR/scripts/"*.sh "$BIN_DIR/" 2>/dev/null || true
    ok "Deployed scripts to ~/.local/bin/"
fi

# 9. Install hyprion-update CLI
if [[ -f "$DOTS_DIR/bin/hyprion-update" ]]; then
    cp -f "$DOTS_DIR/bin/hyprion-update" "$BIN_DIR/hyprion-update"
    ok "Installed hyprion-update to ~/.local/bin/"
fi

# Ensure permissions on all scripts
chmod +x "$BIN_DIR/"*.sh "$BIN_DIR/hyprion-update" 2>/dev/null || true
chmod +x "$CONFIG_DIR/hypr/scripts/"*.sh 2>/dev/null || true
chmod +x "$CONFIG_DIR/fastfetch/"*.sh 2>/dev/null || true
ok "Executable permissions applied."

# 10. Warn if ~/.local/bin is not in PATH
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    warn "~/.local/bin is not in your PATH. Add this line to ~/.bashrc or ~/.zshrc:"
    echo '    export PATH="$HOME/.local/bin:$PATH"'
fi

# 11. Reload Hyprland if running
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 && ok "Hyprland reloaded." || warn "Could not reload Hyprland automatically."
fi

echo ""
ok "Hyprion setup complete!"
[[ -d "$BACKUP_DIR" ]] && log "Previous configs backed up at: $BACKUP_DIR"
