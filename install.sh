#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUR_HELPER="paru"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

LINUXDRIVE_UUID="2be94340-fe0c-464c-9afc-fde6ddc300cc"
GAMEDRIVE_UUID="3f996c97-b699-4208-b9fc-1a64bc65b478"

add_fstab_entry() {
    local match="$1"
    local line="$2"
    if ! grep -qF "$match" /etc/fstab; then
        echo "$line" | sudo tee -a /etc/fstab >/dev/null
    fi
}

echo "==> 1. Configuring secondary drives & storage bind-mounts..."
sudo mkdir -p /mnt/LINUXDRIVE /mnt/GAMEDRIVE /var/lib/flatpak
mkdir -p "$HOME/Documents"

add_fstab_entry "UUID=$LINUXDRIVE_UUID" "UUID=$LINUXDRIVE_UUID  /mnt/LINUXDRIVE  ext4  defaults,nofail  0  2"
add_fstab_entry "UUID=$GAMEDRIVE_UUID"  "UUID=$GAMEDRIVE_UUID   /mnt/GAMEDRIVE   ext4  defaults,nofail  0  2"

sudo systemctl daemon-reload
sudo mount -a

if findmnt -M /mnt/GAMEDRIVE >/dev/null 2>&1; then
    sudo mkdir -p /mnt/GAMEDRIVE/storage/flatpak /mnt/GAMEDRIVE/storage/docs
    sudo chown -R "$USER":"$(id -gn)" /mnt/GAMEDRIVE/storage/docs

    # Move any existing local ~/Documents files onto GAMEDRIVE before bind-mounting
    if ! findmnt -M "$HOME/Documents" >/dev/null 2>&1 && [[ -d "$HOME/Documents" && ! -L "$HOME/Documents" ]]; then
        cp -rn "$HOME/Documents/." /mnt/GAMEDRIVE/storage/docs/ 2>/dev/null || true
        find "$HOME/Documents" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
    fi

    add_fstab_entry "/mnt/GAMEDRIVE/storage/flatpak" "/mnt/GAMEDRIVE/storage/flatpak  /var/lib/flatpak   none  bind,nofail,x-systemd.requires-mounts-for=/mnt/GAMEDRIVE  0  0"
    add_fstab_entry "/mnt/GAMEDRIVE/storage/docs"    "/mnt/GAMEDRIVE/storage/docs     $HOME/Documents    none  bind,nofail,x-systemd.requires-mounts-for=/mnt/GAMEDRIVE  0  0"

    sudo systemctl daemon-reload
    sudo mount -a
else
    echo "    Warning: /mnt/GAMEDRIVE not mounted; skipping storage bind-mounts."
fi

echo "==> 2. Enabling multilib & updating system..."
sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf
sudo pacman -Syu --needed --noconfirm base-devel git stow ethtool

echo "==> 3. Installing official packages from pkglist.txt..."
if [[ -s "$REPO_DIR/pkglist.txt" ]]; then
    grep -vE '^\s*(#|$)' "$REPO_DIR/pkglist.txt" | sudo pacman -S --needed --noconfirm -
fi

echo "==> 4. Bootstrapping AUR helper ($AUR_HELPER)..."
if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
    tmpdir=$(mktemp -d)
    git clone "https://archlinux.org{AUR_HELPER}-bin.git" "$tmpdir/$AUR_HELPER"
    (cd "$tmpdir/$AUR_HELPER" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
fi

echo "==> 5. Installing AUR packages from aurlist.txt..."
if [[ -s "$REPO_DIR/aurlist.txt" ]]; then
    grep -vE '^\s*(#|$)' "$REPO_DIR/aurlist.txt" | "$AUR_HELPER" -S --needed --noconfirm -
fi

echo "==> 6. Installing Flatpaks from flatpak.txt (stored on GAMEDRIVE)..."
if [[ -s "$REPO_DIR/flatpak.txt" ]] && command -v flatpak >/dev/null 2>&1; then
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org
    grep -vE '^\s*(#|$)' "$REPO_DIR/flatpak.txt" | xargs -r flatpak install -y flathub
fi

echo "==> 7. Backing up conflicting files & stowing dotfiles into $HOME..."
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.config/systemd/user"
if [[ -d "$REPO_DIR/stow" ]]; then
    cd "$REPO_DIR/stow"
    for pkg in */; do
        pkg="${pkg%/}"
        [[ -d "$pkg" ]] || continue

        while IFS= read -r -d '' src_file; do
            rel_path="${src_file#"$pkg"/}"
            dest_file="$HOME/$rel_path"
            if [[ -e "$dest_file" && ! -L "$dest_file" ]]; then
                mkdir -p "$BACKUP_DIR/$(dirname "$rel_path")"
                mv "$dest_file" "$BACKUP_DIR/$rel_path"
                echo "    Backed up $dest_file -> $BACKUP_DIR/$rel_path"
            fi
        done < <(find "$pkg" ! -type d -print0)

        stow -v -R -t "$HOME" "$pkg"
    done
fi

echo "==> 8. Installing system configs (/etc) & sounds..."
if [[ -d "$REPO_DIR/system/etc" ]]; then
    sudo cp -rn "$REPO_DIR/system/etc/." /etc/
    sudo udevadm control --reload-rules 2>/dev/null || true
fi
if [[ -d "$REPO_DIR/usr/share/wehttamsnaps/sounds" ]]; then
    sudo mkdir -p /usr/share/wehttamsnaps/sounds
    sudo cp -ru "$REPO_DIR/usr/share/wehttamsnaps/sounds/." /usr/share/wehttamsnaps/sounds/
fi

echo "==> 9. Enabling essential systemd services..."
SYS_SERVICES=(
    NetworkManager.service
    bluetooth.service
    ollama.service
)
for svc in "${SYS_SERVICES[@]}"; do
    sudo systemctl enable --now "$svc" 2>/dev/null || true
done

USER_SERVICES=(
    pipewire.socket
    wireplumber.service
    jarvis-voice.service
)
for svc in "${USER_SERVICES[@]}"; do
    systemctl --user enable --now "$svc" 2>/dev/null || true
done

echo "==> Done! Reboot or start your Wayland session."
