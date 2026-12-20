#!/usr/bin/env bash

WALL_DIR="$HOME/Pictures/Wallpapers"
THUMB_DIR="$HOME/.cache/hyprpaper-thumbs"
HYPRPAPER_CONF="$HOME/.config/hypr/hyprpaper.conf"
ROFI_THEME="$HOME/.config/rofi/hyprpaper-picker.rasi"
MONITOR=""

mkdir -p "$THUMB_DIR"

mapfile -t IMAGES < <(
    find "$WALL_DIR" -maxdepth 3 -type f \( \
        -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \
    \) | sort
)

[ "${#IMAGES[@]}" -eq 0 ] && exit 1

get_thumb() {
    local img="$1"
    local sum thumb
    sum=$(printf "%s" "$img" | sha256sum | awk '{print $1}')
    thumb="$THUMB_DIR/${sum}.png"

    if [ ! -f "$thumb" ]; then
        if command -v magick >/dev/null 2>&1; then
            magick "$img" -thumbnail 360x216^ -gravity center -extent 360x216 "$thumb" 2>/dev/null
        elif command -v convert >/dev/null 2>&1; then
            convert "$img" -thumbnail 360x216^ -gravity center -extent 360x216 "$thumb" 2>/dev/null
        elif command -v ffmpeg >/dev/null 2>&1; then
            ffmpeg -y -i "$img" -vf "scale=360:216:force_original_aspect_ratio=increase,crop=360:216" "$thumb" >/dev/null 2>&1
        fi
    fi

    [ -f "$thumb" ] && printf "%s" "$thumb" || printf "%s" "$img"
}

gen_entries() {
    for img in "${IMAGES[@]}"; do
        label="${img#"$WALL_DIR"/}"
        thumb=$(get_thumb "$img")
        printf "%s\x00icon\x1f%s\n" "$label" "$thumb"
    done
}

CHOSEN=$(gen_entries | rofi -dmenu -i -p "Wallpaper" -theme "$ROFI_THEME")
[ -z "$CHOSEN" ] && exit 0

SELECTED_WALL="$WALL_DIR/$CHOSEN"
[ ! -f "$SELECTED_WALL" ] && exit 1

python3 - "$HYPRPAPER_CONF" "$SELECTED_WALL" "$MONITOR" << 'PY'
import pathlib, re, sys

conf_path = pathlib.Path(sys.argv[1])
wall_path = sys.argv[2]
monitor = sys.argv[3]

if conf_path.exists():
    text = conf_path.read_text()
    new_text, count = re.subn(r'^(\s*path\s*=\s*).*$', rf'\g<1>{wall_path}', text, count=1, flags=re.M)
    if count == 0:
        new_text = text.rstrip() + f"\n\nwallpaper {{\n    monitor = {monitor}\n    path = {wall_path}\n    fit_mode = cover\n}}\n"
else:
    new_text = f"wallpaper {{\n    monitor = {monitor}\n    path = {wall_path}\n    fit_mode = cover\n}}\n\nsplash = false\n"

conf_path.parent.mkdir(parents=True, exist_ok=True)
conf_path.write_text(new_text)
PY

pkill -x hyprpaper 2>/dev/null
sleep 0.3
setsid -f hyprpaper >/dev/null 2>&1
