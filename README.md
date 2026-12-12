# My NixOS config

A NixOS config built with flakes and home-manager. It sets up the niri
desktop, an NVIDIA driver, zsh, and a set of apps, all from text files.

If you're new to NixOS, here's the core idea: **you don't install things by
hand.** You list what you want in `.nix` files, then run one command, and
NixOS builds the system to match. If something breaks, pick the previous
version from the boot menu.

---

## Table of contents

1. [How this repo is organized](#1-how-this-repo-is-organized)
2. [Everyday use](#2-everyday-use)
3. [Fresh install](#3-fresh-install)
4. [Wiping a disk / partitions](#4-wiping-a-disk--partitions)
5. [Troubleshooting](#5-troubleshooting)

---

## 1. How this repo is organized

```
/etc/nixos
├── flake.nix                 ← entry point: lists inputs and machines
├── flake.lock                ← exact versions of every input (auto-generated)
│
├── hosts/                    ← one folder per machine
│   ├── workmachine/
│   │   ├── default.nix       ← system settings for this PC only
│   │   ├── nvidia.nix        ← GPU driver + suspend fix
│   │   ├── home.nix          ← apps for user "copa" on this PC
│   │   └── hardware-configuration.nix  ← disks (auto-generated, don't edit)
│   └── laptop/
│       ├── default.nix
│       └── home.nix
│
└── modules/                  ← settings shared by every machine
    ├── nixos/                ← system level (needs root)
    │   ├── default.nix       ← imports everything below + nix settings
    │   ├── user.nix          ← user account, home-manager
    │   ├── boot.nix          ← GRUB bootloader + theme
    │   ├── desktop.nix       ← niri, sound, keyboard layout
    │   ├── fonts.nix
    │   ├── login.nix         ← login screen choice
    │   ├── dev.nix           ← docker, nix-ld
    │   └── fast-install.nix  ← "skip docs" switch for the lite install
    └── home/                 ← your home folder (~), via home-manager
        ├── default.nix       ← imports + nh + heavyApps switch
        ├── terminal.nix      ← zsh, aliases, prompt
        ├── git.nix           ← git + GitHub SSH key
        ├── vim.nix
        ├── gtk-theme.nix
        ├── gtk-extensions.nix
        └── spicetify.nix     ← themed Spotify
```

**System vs home:**

| You want to…                             | Edit                            |
| ---------------------------------------- | ------------------------------- |
| Add an app for yourself                  | `hosts/<machine>/home.nix`      |
| Add a system service (docker, ssh, …)    | a file in `modules/nixos/`      |
| Change something on one machine only     | `hosts/<machine>/default.nix`   |
| Change shell aliases                     | `modules/home/terminal.nix`     |
| Change the login screen                  | `custom.login.manager` (below)  |

### Machines (flake outputs)

| Name               | What it is                                                        |
| ------------------ | ----------------------------------------------------------------- |
| `workmachine`      | Desktop PC, NVIDIA GTX 1070 Ti. The full config.                  |
| `workmachine-lite` | Same PC with no heavy apps, no docs, and Ly login. For first installs. |
| `laptop`           | Laptop. Needs its own `hardware-configuration.nix` first (see §3.4). |

### Custom switches

These are options defined in this repo (they all start with `custom.`):

```nix
# Login screen — in hosts/<machine>/default.nix
custom.login.manager     = "qylock";        # "ly" | "gdm" | "qylock" (default)
custom.login.qylockTheme = "nier-automata"; # theme list in modules/nixos/login.nix

# Skip big apps (vscode, browsers, discord, spotify, …) — in home.nix
custom.heavyApps.enable = false;            # default: true

# Skip building documentation
custom.fastInstall.enable = true;           # default: false
```

---

## 2. Everyday use

### Apply your changes

```bash
nix-update          # alias for: nh os switch   (builds the machine matching your hostname)
```

Without the alias:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#workmachine
```

> **Important:** flakes only see files that git tracks. After you **create a
> new file**, run `git add <file>` or the build will say it doesn't exist.

### Add an app

1. Look up the name at <https://search.nixos.org/packages>.
2. Add it to `home.packages` in `hosts/workmachine/home.nix`.
3. Run `nix-update`.

### Update everything

```bash
refresh-flake-lock  # alias for: nix flake update --flake /etc/nixos
nix-update
```

### Undo a bad update

- **Still boots:** `sudo nixos-rebuild switch --rollback`
- **Doesn't boot:** pick an older "NixOS - Configuration N" entry in the GRUB menu.

### Free disk space

Old versions are removed every week automatically (older than 14 days). To clean now:

```bash
nh clean all --keep 3
```

---

## 3. Fresh install

You install in two steps: first the quick `workmachine-lite`, then the full
`workmachine` after you've booted into it. That way, if a big app fails to
download, you still end up with a working system.

### 3.0 Before you start

- Write the NixOS ISO (minimal or graphical) to a USB stick and boot it in
  **UEFI** mode. Turn off Secure Boot in the BIOS.
- Make sure your latest changes are pushed to GitHub.
- **Back up anything you need.** The next steps erase the disk.

### 3.1 Root shell, network, flakes

```bash
sudo -i     # become root for the whole install (no more sudo needed)
```

Connect to the internet (skip this if you're on a cable):

```bash
# graphical ISO:
nmcli device wifi connect "<SSID>" password "<password>"

# minimal ISO:
systemctl start wpa_supplicant
wpa_cli
#   > add_network
#   > set_network 0 ssid "<SSID>"
#   > set_network 0 psk "<password>"
#   > enable_network 0
#   > quit
```

Test it with `ping -c 3 nixos.org`, then enable flakes for this session:

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
```

### 3.2 Partition, format, mount

First find your disk's name:

```bash
lsblk -o NAME,SIZE,TYPE,MODEL
```

You'll see something like `nvme0n1` (NVMe SSD) or `sda` (SATA SSD/HDD).
The examples below use **`/dev/nvme0n1`**, so replace it with yours.

> NVMe partitions are named `nvme0n1p1`, `nvme0n1p2`, …
> SATA partitions are named `sda1`, `sda2`, … (no `p`).

If the disk has old partitions on it, wipe it first (see
[§4](#4-wiping-a-disk--partitions)). Then create the partitions:

```bash
cfdisk /dev/nvme0n1
```

In `cfdisk`: pick label type **gpt**, then create:

| # | Size              | Type               | Used for     |
| - | ----------------- | ------------------ | ------------ |
| 1 | 1G                | EFI System         | `/boot`      |
| 2 | 16G (≈ your RAM)  | Linux swap         | swap         |
| 3 | rest of the disk  | Linux filesystem   | `/` (system) |

Choose **Write**, type `yes`, then **Quit**.

Format the partitions:

```bash
mkfs.fat -F 32 -n BOOT /dev/nvme0n1p1
mkswap -L swap         /dev/nvme0n1p2
mkfs.ext4 -L nixos     /dev/nvme0n1p3
```

Mount them:

```bash
mount /dev/nvme0n1p3 /mnt
mount --mkdir -o umask=077 /dev/nvme0n1p1 /mnt/boot
swapon /dev/nvme0n1p2
```

Check the result with `lsblk`. You should see `/mnt`, `/mnt/boot`, and `[SWAP]`.

### 3.3 Get the config

```bash
nix-shell -p git
git clone https://github.com/sora-yuka/nixos /mnt/etc/nixos
cd /mnt/etc/nixos
```

### 3.4 Generate the hardware config

The committed `hardware-configuration.nix` contains the disk IDs (UUIDs) of
the **old** install. A new disk has new IDs, so generate the file again:

```bash
nixos-generate-config --root /mnt --show-hardware-config \
  > hosts/workmachine/hardware-configuration.nix
git add -A    # flakes only see tracked files
```

(For the laptop, write it to `hosts/laptop/hardware-configuration.nix` instead.)

### 3.5 Install the lite variant

```bash
mkdir -p /mnt/tmp && export TMPDIR=/mnt/tmp   # build on disk, not in the USB's RAM

nixos-install --flake /mnt/etc/nixos#workmachine-lite \
  --no-root-passwd \
  --option accept-flake-config true
```

The lite variant skips the heavy and unfree apps (vscode, postman, browsers,
discord, ffmpeg-full, spotify) and the docs. The NVIDIA driver is still installed.

### 3.6 Set your password

`copa` has no password yet:

```bash
nixos-enter --root /mnt -c 'passwd copa'
```

Then `reboot` and remove the USB stick.

### 3.7 Switch to the full config

Log in (the lite variant uses the Ly login screen), then run:

```bash
cd /etc/nixos
sudo nixos-rebuild switch --flake .#workmachine
```

This step downloads the heavy apps. If it fails or stalls, just run it again,
because it resumes where it stopped.

Optional: give root a password with `sudo passwd root`.

### 3.8 Connect GitHub

The first switch created an SSH key for you. Add it to GitHub:

```bash
cat ~/.ssh/id_ed25519_github.pub
# copy it → github.com → Settings → SSH and GPG keys → New SSH key
ssh -T git@github.com          # should greet you by username
```

---

## 4. Wiping a disk / partitions

> ⚠️ **Everything below destroys data permanently.** Run `lsblk` first and
> check the disk name **twice**. Wiping the wrong disk (for example the USB
> stick you booted from, or another drive with your files) can't be undone.

### 4.1 Identify the disk

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS,MODEL
```

Recognize the disk by its **size** and **model**. The USB stick is usually
small and has a `MOUNTPOINTS` like `/iso`.

### 4.2 Unmount it first

You can't wipe a disk while it's in use:

```bash
swapoff -a                         # stop all swap
umount -R /mnt 2>/dev/null         # unmount a previous install attempt
umount /dev/nvme0n1p* 2>/dev/null  # unmount any partition of this disk
```

### 4.3 Quick wipe (removes the partition table) — use this normally

This erases the partition table and all filesystem signatures, so the disk
looks brand new and empty. It takes a second. The old data is still
physically there, but it's unreachable without recovery tools.

```bash
wipefs -a /dev/nvme0n1p*   # remove signatures from each partition (ok if it says "no match")
wipefs -a /dev/nvme0n1     # remove the partition table itself
```

Alternative with `sgdisk` (also clears the backup GPT at the end of the disk):

```bash
nix-shell -p gptfdisk
sgdisk --zap-all /dev/nvme0n1
```

Check that it worked: `lsblk /dev/nvme0n1` should show the disk with **no
partitions** under it. Then go back to [§3.2](#32-partition-format-mount).

### 4.4 Wipe a single partition (keep the others)

Example: reuse partition 3 but keep the others (such as a Windows partition).

```bash
wipefs -a /dev/nvme0n1p3            # erase just that partition's filesystem
# or delete it completely:
cfdisk /dev/nvme0n1                 # select it → Delete → Write → yes → Quit
```

### 4.5 Secure erase (when giving the disk away or selling it)

Only do this if old data must be **unrecoverable**. A quick wipe is enough
for reinstalling.

**NVMe SSD** (fast, done by the drive itself):

```bash
nix-shell -p nvme-cli
nvme format /dev/nvme0n1 --ses=1   # 1 = erase user data; try --ses=2 (crypto erase) if supported
```

**SATA SSD:** use `blkdiscard` (tells the SSD all blocks are empty):

```bash
blkdiscard -f /dev/sda
```

**HDD (spinning disk):** overwrite it with zeros. This takes hours on big disks:

```bash
dd if=/dev/zero of=/dev/sda bs=4M status=progress oflag=direct
```

> If `nvme format` says the operation isn't supported, use the drive
> maker's own tool (Samsung Magician, WD Dashboard, …) or the BIOS's
> "secure erase" option, if the BIOS has one.

---

## 5. Troubleshooting

### Suspend fails (`error -5`) / black screen or glitches after resume

NVIDIA cards lose their video memory during sleep. The driver has to save it
to a file first, and if it can't, suspend fails with `error -5`
(Input/output error). Before the fix, resume came back with corrupted
graphics (`NVRM: Xid 13` in the logs).

The fix is in `hosts/workmachine/nvidia.nix`:

```nix
hardware.nvidia.powerManagement.enable = true;                    # save VRAM before sleep
hardware.nvidia.moduleParams.nvidia.NVreg_TemporaryFilePath = "/var/tmp"; # ...into this folder
```

After `nix-update`, **reboot** (the driver option only loads at boot), then check:

```bash
grep -E 'Preserve|TemporaryFilePath' /proc/driver/nvidia/params
# expect: PreserveVideoMemoryAllocations: 1
#         TemporaryFilePath: "/var/tmp"

systemctl suspend
```

If it still fails, find out which device refused to sleep:

```bash
journalctl -b -k | grep -iE 'returns -5|failed to suspend|NVRM'
journalctl -b -u nvidia-suspend -u systemd-suspend
```

If the PC never wakes up and you have to hard-reset it, look at the
**previous** boot instead with `journalctl -b -1 …`.

### "path … does not exist" / "file not found" while building

You created a new file but didn't `git add` it. Flakes ignore untracked files.

### Builds compile for hours instead of downloading

Don't run `nix flake update` right before installing. A brand-new
`nixos-unstable` commit may not be built on the cache yet, so Nix
compiles everything itself. To see what would compile:

```bash
nix build .#nixosConfigurations.workmachine-lite.config.system.build.toplevel --dry-run
```

### Out of memory during install

Keep `TMPDIR=/mnt/tmp` and make sure swap is on (`swapon --show`).

### Change the login screen

Set `custom.login.manager` in `hosts/workmachine/default.nix` and run `nix-update`.
