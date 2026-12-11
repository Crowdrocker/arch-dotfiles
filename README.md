# Arch Dotfiles (`arch-dotfiles`)

Declarative Arch Linux desktop configuration, package lists, and automated bootstrapper for **WehttamSnaps** — built for **AMD Ryzen 5 9600X + Radeon RX 7600**, **Hyprland**, **PipeWire**, **OBS Studio**, and **Steam/Proton** gaming.

---

## Fresh Install Bootstrap

After completing a minimal Arch Linux (`archinstall`) or CachyOS installation and mounting `/mnt/LINUXDRIVE`, restore the entire environment in one command:

```bash
sudo pacman -Sy --needed git && git clone https://github.com /mnt/LINUXDRIVE/github/arch-dotfiles && /mnt/LINUXDRIVE/github/arch-dotfiles/install.sh
```

*(If `/mnt/LINUXDRIVE/github/arch-dotfiles` is already present on your secondary drive, simply run `/mnt/LINUXDRIVE/github/arch-dotfiles/install.sh`.)*

---

## Repository Structure

```text
arch-dotfiles/
├── install.sh              # Idempotent bootstrap script (packages, AUR, Flatpaks, Stow, systemd)
├── pkglist.txt             # Official Arch repository packages (auto-updated via pacman hook)
├── aurlist.txt             # AUR packages installed via paru (auto-updated via pacman hook)
├── flatpak.txt             # Flathub applications (OBS Studio, Flatseal, ProtonUp-Qt, Heroic)
├── system/
│   └── etc/pacman.d/hooks/
│       └── pkglist.hook    # PostTransaction pacman hook keeping pkglist.txt & aurlist.txt synced
└── stow/                   # GNU Stow packages symlinked into \$HOME
    ├── fish/               # Fish shell configuration
    ├── ghostty/            # Ghostty terminal configuration
    ├── hypr/               # Hyprland Lua config, workspace rules, & helper scripts
    ├── kitty/              # Kitty terminal configuration
    └── scripts/            # Custom utilities (~/.local/bin/ws-screenshot)
```

---

## How Declarative Tracking Works

1. **Automatic Package Sync (`pkglist.hook`):** Every `pacman` or `paru` install/remove triggers `/etc/pacman.d/hooks/pkglist.hook`, automatically updating `pkglist.txt` (`pacman -Qqen`) and `aurlist.txt` (`pacman -Qqem`) inside `/mnt/LINUXDRIVE/github/arch-dotfiles`.
2. **Modular Dotfiles (`GNU Stow`):** Running `install.sh` symlinks all folders inside `stow/` cleanly into `$HOME`.
3. **Re-Sync Anytime:** `install.sh` is completely idempotent — re-run it anytime to install newly added packages or re-link configs.

---

## Core Keybindings (`SUPER` = Mod)

| Shortcut | Action |
| :--- | :--- |
| `SUPER + Return` | Open Ghostty terminal (with `sound-system` audio hook) |
| `SUPER + Shift + Return` | Open Kitty terminal |
| `SUPER + Alt + B` | Launch Firefox |
| `SUPER + E` | Open Yazi file manager in Kitty |
| `SUPER + Shift + E` | Open Luciole file manager |
| `SUPER + O` | Launch OBS Studio (Wayland native on Workspace 4) |
| `SUPER + Alt + S` | Launch Steam |
| `SUPER + Alt + G` | Launch QuickShell Game Launcher (`ws-games`) |
| `SUPER + 1..3` | Focus Workspaces 1–3 (`DP-1`) with audio feedback |
| `SUPER + Alt + H / L` | Focus left / right monitor (`DP-1` / `DP-2`) |
| `SUPER + Alt + M` | Toggle MangoHUD overlay |
| `Print` | Instant fullscreen screenshot (`ws-screenshot fullscreen`) |
| `Shift + Print` | Instant focused-monitor screenshot (`ws-screenshot monitor`) |
| `Alt + Print` | Instant active-window screenshot (`ws-screenshot window`) |
| `Ctrl + Print` | Region screenshot with Satty annotation (`ws-screenshot annotate`) |
| `SUPER + Shift + S` | Instant region screenshot (`ws-screenshot region`) |

---

## Monitor & Workspace Layout

* **Primary Display (`DP-1`):** Workspaces `1` (Browsers), `2` (Terminals & Editors), `3` (Fullscreen Games), `5` (Photography & Graphics), `6` (Media & Video Editing)
* **Secondary Display (`DP-2`):** Workspaces `4` (OBS Studio & Streaming), `7` (Comms & Webapps), `8` (Music & Audio), `9` (Files), `10` (Steam Dialogs & Modding Tools)

---

## Documentation & Recovery

* **[Storage Layout, UUIDs & Fresh Install Recovery](docs/STORAGE_AND_RECOVERY.md)** — Drive UUID map (`LINUXDRIVE`, `GAMEDRIVE`, `EXTRA1TB`, `WettamSnapsMain`), `/var/lib/flatpak` and `~/Documents` bind-mount layout, and step-by-step Arch/Ryoku recovery instructions.
