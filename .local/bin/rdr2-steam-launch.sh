#!/usr/bin/env bash
set -euo pipefail

TOGGLE="/home/wehttamsnaps/.local/bin/rdr2-mod-toggle.sh"
CURRENT="$("$TOGGLE" status)"

if command -v rofi >/dev/null 2>&1; then
    CHOICE=$(printf "Story Mode (Modded)\nRed Dead Online (Clean)\n" | \
        rofi -dmenu -i \
             -p "RDR2 [$CURRENT]" \
             -mesg "Select launch profile (ESC to cancel)" \
             -lines 2 || true)
else
    # Fallback if rofi isn't in PATH
    WINEDLLOVERRIDES="dinput8,version=n,b" exec "$@"
fi

case "$CHOICE" in
    "Story Mode (Modded)")
        "$TOGGLE" on
        ;;
    "Red Dead Online (Clean)")
        "$TOGGLE" off
        ;;
    *)
        # User pressed ESC or closed rofi — abort game launch cleanly
        exit 0
        ;;
esac

WINEDLLOVERRIDES="dinput8,version=n,b" exec "$@"
