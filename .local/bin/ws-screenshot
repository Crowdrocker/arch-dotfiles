#!/usr/bin/env bash
# Unified Hyprland Screenshot Script for WehttamSnaps (NixOS)
set -euo pipefail

# Fail early with a clear message if a dependency is missing from PATH
# (common when launched from a keybind/service with a minimal environment).
need() {
    command -v "$1" >/dev/null 2>&1 || {
        notify-send -u critical "ws-screenshot" "Missing dependency: $1" 2>/dev/null || true
        echo "ws-screenshot: missing dependency: $1" >&2
        exit 127
    }
}
for c in grim slurp wl-copy notify-send jq hyprctl; do need "$c"; done

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
time=$(date "+%Y-%m-%d_%H-%M-%S")
file="$dir/Screenshot_${time}.png"

play_sound() {
    if command -v sound-system >/dev/null 2>&1; then
        sound-system screenshot >/dev/null 2>&1 &
    fi
}

notify_and_sound() {
    local target="$1"
    local label="${2:-Screenshot Saved}"
    local resp=""
    [[ -s "$target" ]] || return 0

    wl-copy < "$target"
    play_sound

    resp=$(timeout 5 notify-send -t 5000 \
        -A action1="Open" -A action2="Delete" \
        -h string:x-canonical-private-synchronous:shot-notify \
        "$label" "$(basename "$target")" 2>/dev/null || true)

    case "$resp" in
        action1) xdg-open "$target" >/dev/null 2>&1 & ;;
        action2) rm -f "$target" ;;
    esac
}

countdown() {
    local sec
    for sec in $(seq "$1" -1 1); do
        notify-send -h string:x-canonical-private-synchronous:shot-notify -t 900 \
            "Taking screenshot" "in ${sec}s..."
        sleep 1
    done
    # Give the last countdown popup time to disappear so it isn't in the shot
    sleep 0.3
}

case "${1:-fullscreen}" in
    fullscreen)
        grim "$file"
        notify_and_sound "$file" "Fullscreen Saved"
        ;;
    monitor)
        # Focused monitor (more reliable than going through the active workspace)
        mon=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name' | head -n1)
        [[ -z "$mon" ]] && exit 0
        file="$dir/Screenshot_${mon}_${time}.png"
        grim -o "$mon" "$file"
        notify_and_sound "$file" "Monitor ($mon) Saved"
        ;;
    region)
        geom=$(slurp -d || true)
        [[ -z "$geom" ]] && exit 0
        grim -g "$geom" "$file"
        notify_and_sound "$file" "Region Saved"
        ;;
    window)
        win_json=$(hyprctl -j activewindow)
        # With no focused window hyprctl returns {} -> jq must yield nothing,
        # otherwise grim gets "null,null nullxnull" and fails.
        geom=$(printf '%s' "$win_json" | jq -r \
            'if (.at and .size and .size[0] > 0) then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else empty end')
        [[ -z "$geom" ]] && exit 0
        win_class=$(printf '%s' "$win_json" | jq -r '.class // "window"')
        win_class="${win_class//[^A-Za-z0-9._-]/_}"   # safe for filenames
        [[ -z "$win_class" ]] && win_class="window"
        file="$dir/Screenshot_${time}_${win_class}.png"
        grim -g "$geom" "$file"
        notify_and_sound "$file" "Window ($win_class) Saved"
        ;;
    annotate)
        need satty
        geom=$(slurp -d || true)
        [[ -z "$geom" ]] && exit 0
        grim -g "$geom" - | satty -f - --copy-command wl-copy --save-after-copy -o "$file"
        play_sound
        ;;
    in5)
        countdown 5
        grim "$file"
        notify_and_sound "$file" "Fullscreen Saved"
        ;;
    in10)
        countdown 10
        grim "$file"
        notify_and_sound "$file" "Fullscreen Saved"
        ;;
    *)
        echo "Usage: ws-screenshot [fullscreen|monitor|region|window|annotate|in5|in10]" >&2
        exit 1
        ;;
esac
