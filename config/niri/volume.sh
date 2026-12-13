#!/bin/sh
# 调整默认输出音量并弹出 OSD 通知。
# 用法: volume.sh up|down|mute

sink=@DEFAULT_AUDIO_SINK@

case "$1" in
    up)   wpctl set-volume -l 1.0 "$sink" 2%+ ;;
    down) wpctl set-volume "$sink" 2%- ;;
    mute) wpctl set-mute "$sink" toggle ;;
    *)
        echo "usage: $0 up|down|mute" >&2
        exit 1
        ;;
esac

info=$(wpctl get-volume "$sink")
vol=$(printf '%s\n' "$info" | awk '{printf "%d", $2 * 100}')

# 拿不到音量（没有可用输出设备）时不发通知。
[ -n "$vol" ] || exit 0

if printf '%s\n' "$info" | grep -q MUTED; then
    icon=audio-volume-muted
    body="已静音（${vol}%）"
elif [ "$vol" -eq 0 ]; then
    icon=audio-volume-muted
    body="${vol}%"
elif [ "$vol" -lt 33 ]; then
    icon=audio-volume-low
    body="${vol}%"
elif [ "$vol" -lt 67 ]; then
    icon=audio-volume-medium
    body="${vol}%"
else
    icon=audio-volume-high
    body="${vol}%"
fi

notify-send -a osd-volume -i "$icon" -t 1200 \
    -h int:value:"$vol" \
    -h string:x-canonical-private-synchronous:osd-volume \
    "音量" "$body"
