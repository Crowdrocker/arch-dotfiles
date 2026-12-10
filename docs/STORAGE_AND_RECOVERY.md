# Storage Layout, UUIDs & Fresh Install Recovery (`Snapspc`)

Reference guide for secondary drives, bind-mounts, and full environment restoration on **WehttamSnaps (`Snapspc`)**.

---

## 1. Secondary Drive Map & UUIDs

| Device | Label | Filesystem | UUID | Mount Point | Purpose |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `/dev/sdb1` | `LINUXDRIVE` | `ext4` | `2be94340-fe0c-464c-9afc-fde6ddc300cc` | `/mnt/LINUXDRIVE` | GitHub repos (`/mnt/LINUXDRIVE/github/arch-dotfiles`), shared Linux configs & scripts |
| `/dev/sdc1` | `GAMEDRIVE` | `ext4` | `3f996c97-b699-4208-b9fc-1a64bc65b478` | `/mnt/GAMEDRIVE` | Steam/Proton libraries & bind-mounted storage (`/mnt/GAMEDRIVE/storage/{flatpak,docs}`) |
| `/dev/sdd1` | `EXTRA1TB` | `ext4` | `d3283959-c9d3-494a-b832-72f961ea9a92` | `/mnt/EXTRA1TB` | Extra Linux media, recordings, and overflow storage |
| `/dev/sde1` | `WettamSnapsMain` | `ntfs` | `2C66D88566D850E6` | `/mnt/WettamSnapsMain` | Shared Windows/NTFS storage (mount read-only or with `ntfs-3g,uid=1000,gid=1000,nofail`) |

---

## 2. Bind-Mount Architecture (Keeping Root/Home Clean)

To prevent Flatpak runtimes and personal documents from filling up the OS root partition, `install.sh` configures two persistent bind-mounts in `/etc/fstab` backed by `GAMEDRIVE`:

```text
/mnt/GAMEDRIVE/storage/flatpak  ──▶  /var/lib/flatpak
/mnt/GAMEDRIVE/storage/docs     ──▶  /home/wehttamsnaps/Documents
```

### Reference `/etc/fstab` Entries

```fstab
# Secondary Linux Drives
UUID=2be94340-fe0c-464c-9afc-fde6ddc300cc  /mnt/LINUXDRIVE  ext4  defaults,nofail  0  2
UUID=3f996c97-b699-4208-b9fc-1a64bc65b478  /mnt/GAMEDRIVE   ext4  defaults,nofail  0  2
UUID=d3283959-c9d3-494a-b832-72f961ea9a92  /mnt/EXTRA1TB    ext4  defaults,nofail  0  2

# Storage Bind-Mounts (ordered after /mnt/GAMEDRIVE)
/mnt/GAMEDRIVE/storage/flatpak  /var/lib/flatpak             none  bind,nofail,x-systemd.requires-mounts-for=/mnt/GAMEDRIVE  0  0
/mnt/GAMEDRIVE/storage/docs     /home/wehttamsnaps/Documents none  bind,nofail,x-systemd.requires-mounts-for=/mnt/GAMEDRIVE  0  0
```

> **Important:** Target directories (`/var/lib/flatpak` and `~/Documents`) must exist as real empty directories—not symlinks—before systemd activates a bind-mount.

---

## 3. Fresh Arch / CachyOS Install & Recovery Procedure

### Step 1: Minimal Base Install
1. Boot the Arch (`archinstall`) or CachyOS live ISO.
2. Partition the target OS drive (recommended: `systemd-boot` EFI + Btrfs/ext4 root) without formatting `/dev/sdb1`, `/dev/sdc1`, `/dev/sdd1`, or `/dev/sde1`.
3. Select a minimal profile (or no desktop environment) with `NetworkManager`, `git`, `curl`, and `sudo` enabled for user `wehttamsnaps`.

### Step 2: Mount `LINUXDRIVE` & Install Ryoku Shell
Reboot into the fresh system, log in as `wehttamsnaps`, and mount `LINUXDRIVE`:

```bash
sudo mkdir -p /mnt/LINUXDRIVE
sudo mount UUID=2be94340-fe0c-464c-9afc-fde6ddc300cc /mnt/LINUXDRIVE
```

Install the base Ryoku Shell & Hyprland environment first:

```bash
curl -fsSL https://shell.ryoku.dev/install.sh | bash
```

### Step 3: Run `arch-dotfiles/install.sh`
Layer your drive mounts, packages, AUR apps, Flatpaks, `pkglist.hook`, and stowed dotfiles over Ryoku:

```bash
/mnt/LINUXDRIVE/github/arch-dotfiles/install.sh
```
*(Any Ryoku default configs that conflict with `stow/` are automatically backed up to `~/.dotfiles-backup/<timestamp>/`.)*

---

## 4. Quick Troubleshooting & Verification

* **Verify all mounts & bind-mounts:**
  ```bash
  findmnt /mnt/LINUXDRIVE /mnt/GAMEDRIVE /var/lib/flatpak ~/Documents
  ```
* **Verify `pacman` auto-tracking hook:**
  ```bash
  cat /etc/pacman.d/hooks/pkglist.hook
  ```
* **Re-sync dotfiles or newly added packages anytime:**
  ```bash
  cd /mnt/LINUXDRIVE/github/arch-dotfiles && git pull && ./install.sh
  ```
