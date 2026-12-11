#!/usr/bin/env bash
set -euo pipefail

GAME_DIR="/mnt/LINUXDRIVE/SteamLibrary/steamapps/common/Red Dead Redemption 2"
BACKUP_DIR="/mnt/LINUXDRIVE/SteamLibrary/steamapps/common/RDR2_Mods_Backup"

# Exact vanilla baseline from your clean install
VANILLA_ITEMS=(
    "12on7"
    "Redistributables"
    "x64"
    "amd_ags_x64.dll"
    "anim_0.rpf"
    "appdata0_update.rpf"
    "bink2w64.dll"
    "common_0.rpf"
    "data_0.rpf"
    "dxilconv7.dll"
    "ffx_fsr2_api_dx12_x64.dll"
    "ffx_fsr2_api_vk_x64.dll"
    "ffx_fsr2_api_x64.dll"
    "hd_0.rpf"
    "installscript.vdf"
    "installscript_sdk.vdf"
    "levels_0.rpf"
    "levels_1.rpf"
    "levels_2.rpf"
    "levels_3.rpf"
    "levels_4.rpf"
    "levels_5.rpf"
    "levels_6.rpf"
    "levels_7.rpf"
    "movies_0.rpf"
    "NvLowLatencyVk.dll"
    "nvngx_dlss.dll"
    "oo2core_5_win64.dll"
    "packs_0.rpf"
    "packs_1.rpf"
    "PlayRDR2.exe"
    "RDR2.exe"
    "rowpack_0.rpf"
    "shaders_x64.rpf"
    "steam_api64.dll"
    "textures_0.rpf"
    "textures_1.rpf"
    "title.rgl"
    "update_1.rpf"
    "update_2.rpf"
    "update_3.rpf"
    "update_4.rpf"
    "vkd3d-proton.cache.write"
    "vkd3d-proton.cache"
)

if [[ ! -d "$GAME_DIR" ]]; then
    echo "Error: Game directory not found at $GAME_DIR" >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

is_vanilla() {
    local target="$1"
    for v in "${VANILLA_ITEMS[@]}"; do
        [[ "$target" == "$v" ]] && return 0
    done
    return 1
}

get_active_mods() {
    shopt -s nullglob dotglob
    for path in "$GAME_DIR"/*; do
        local name
        name="$(basename "$path")"
        if ! is_vanilla "$name"; then
            echo "$name"
        fi
    done
    shopt -u nullglob dotglob
}

is_modded() {
    [[ -n "$(get_active_mods)" ]]
}

enable_mods() {
    shopt -s nullglob dotglob
    local backup_files=("$BACKUP_DIR"/*)
    shopt -u nullglob dotglob

    if [[ ${#backup_files[@]} -gt 0 ]]; then
        mv "${backup_files[@]}" "$GAME_DIR/"
        echo "Enabled mods (Modded Story Mode)."
    else
        echo "No backed-up mods found in $BACKUP_DIR."
    fi
}

disable_mods() {
    local moved=0
    while IFS= read -r mod_name; do
        [[ -z "$mod_name" ]] && continue
        mv "$GAME_DIR/$mod_name" "$BACKUP_DIR/"
        moved=$((moved + 1))
    done <<< "$(get_active_mods)"

    if [[ $moved -gt 0 ]]; then
        echo "Disabled $moved mod item(s) (Clean / Red Dead Online mode)."
    else
        echo "Folder is already clean."
    fi
}

case "${1:-toggle}" in
    on|enable|story)
        enable_mods
        ;;
    off|disable|online)
        disable_mods
        ;;
    status)
        if is_modded; then echo "modded"; else echo "clean"; fi
        ;;
    toggle)
        if is_modded; then disable_mods; else enable_mods; fi
        ;;
    *)
        echo "Usage: $0 [toggle|on|off|status]" >&2
        exit 1
        ;;
esac
