cat <<'EOF' > ~/Ayuxhdots2/scripts/wlsunset-menu.sh
#!/usr/bin/env bash

if ! command -v fuzzel >/dev/null 2>&1; then
    command -v notify-send >/dev/null 2>&1 && notify-send -t 2000 "Night Light" "fuzzel not found"
    exit 1
fi

ACTIVE_CMD=$(pgrep -af "^wlsunset " || true)
LBL_NORMAL="normal"
LBL_WARM="warm"
LBL_EXTRA="extra warm"

if [ -z "$ACTIVE_CMD" ]; then
    LBL_NORMAL="normal [ON]"
elif echo "$ACTIVE_CMD" | grep -q -- "-t 4200"; then
    LBL_WARM="warm [ON]"
elif echo "$ACTIVE_CMD" | grep -q -- "-t 3400"; then
    LBL_EXTRA="extra warm [ON]"
fi

CHOICE=$(printf "%s\n%s\n%s\n" "$LBL_NORMAL" "$LBL_WARM" "$LBL_EXTRA" | fuzzel --dmenu -p "Night Light: ")
[ -z "$CHOICE" ] && exit 0

pkill -x wlsunset 2>/dev/null
sleep 0.1

case "$CHOICE" in
    normal*)
        command -v notify-send >/dev/null 2>&1 && notify-send -t 1500 "Night Light" "Normal (OFF)"
        ;;
    "extra warm"*)
        setsid -f wlsunset -t 3400 -T 3401 -S 00:00 -s 23:59 >/dev/null 2>&1
        command -v notify-send >/dev/null 2>&1 && notify-send -t 1500 "Night Light" "Extra Warm (3400K)"
        ;;
    warm*)
        setsid -f wlsunset -t 4200 -T 4201 -S 00:00 -s 23:59 >/dev/null 2>&1
        command -v notify-send >/dev/null 2>&1 && notify-send -t 1500 "Night Light" "Warm (4200K)"
        ;;
esac
EOF

chmod +x ~/Ayuxhdots2/scripts/wlsunset-menu.sh
