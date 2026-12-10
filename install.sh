#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUR_HELPER="paru"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

echo "==> 1. Enabling multilib & updating system..."
sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf
sudo pacman -Syu --needed --noconfirm base-devel git stow

echo "==> 2. Installing official packages from pkglist.txt..."
if [[ -s "$REPO_DIR/pkglist.txt" ]]; then
    grep -vE '^\s*(#|$)' "$REPO_DIR/pkglist.txt" | sudo pacman -S --needed --noconfirm -
fi

echo "==> 3. Bootstrapping AUR helper ($AUR_HELPER)..."
if ! command -v "$AUR_HELPER" >/dev/null 2>&1; then
    tmpdir=$(mktemp -d)
    git clone "https://archlinux.org{AUR_HELPER}-bin.git" "$tmpdir/$AUR_HELPER"
    (cd "$tmpdir/$AUR_HELPER" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
fi

echo "==> 4. Installing AUR packages from aurlist.txt..."
if [[ -s "$REPO_DIR/aurlist.txt" ]]; then
    grep -vE '^\s*(#|$)' "$REPO_DIR/aurlist.txt" | "$AUR_HELPER" -S --needed --noconfirm -
fi

echo "==> 5. Installing Flatpaks from flatpak.txt..."
if [[ -s "$REPO_DIR/flatpak.txt" ]] && command -v flatpak >/dev/null 2>&1; then
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org
    grep -vE '^\s*(#|$)' "$REPO_DIR/flatpak.txt" | xargs -r flatpak install -y flathub
fi

echo "==> 6. Backing up conflicting files & stowing dotfiles into $HOME..."
mkdir -p "$HOME/.config" "$HOME/.local/bin"
if [[ -d "$REPO_DIR/stow" ]]; then
    cd "$REPO_DIR/stow"
    for pkg in */; do
        pkg="${pkg%/}"
        [[ -d "$pkg" ]] || continue

        # Move any existing real files (e.g. Ryoku defaults) that would block stow symlinks
        while IFS= read -r -d '' src_file; do
            rel_path="${src_file#"$pkg"/}"
            dest_file="$HOME/$rel_path"
            if [[ -e "$dest_file" && ! -L "$dest_file" ]]; then
                mkdir -p "$BACKUP_DIR/$(dirname "$rel_path")"
                mv "$dest_file" "$BACKUP_DIR/$rel_path"
                echo "    Backed up $dest_file -> $BACKUP_DIR/$rel_path"
            fi
        done < <(find "$pkg" -type f -print0)

        stow -v -R -t "$HOME" "$pkg"
    done
fi

echo "==> 7. Installing system configs (/etc)..."
if [[ -d "$REPO_DIR/system/etc" ]]; then
    sudo cp -rn "$REPO_DIR/system/etc/." /etc/
fi

echo "==> 8. Enabling essential systemd services..."
SERVICES=(
    NetworkManager.service
    bluetooth.service
    pipewire.socket
    wireplumber.service
)
for svc in "${SERVICES[@]}"; do
    sudo systemctl enable --now "$svc" 2>/dev/null || systemctl --user enable --now "$svc" 2>/dev/null || true
done

echo "==> Done! Reboot or start your Wayland session."
