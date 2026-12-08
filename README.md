# Life OS base 0.1 — HP ProBook 635 Aero G8

**Status: ISO builds in CI (first green build 7 Dec 2026); not yet boot- or install-tested.** NixOS 26.11 (x86_64) pinned to release commit 3fa8acbc070dd90e4fca0ddf94ed5d7a891c889b. Designed for Ryzen 7 5800U, 8–64 GB RAM, NVMe, AMD integrated graphics. No model-specific hardware test yet.

## What is included
- Plasma 6 graphical desktop and fallback, Hyprland + Dux (formerly DankMaterialShell), Quickshell, starter bindings. Plasma is the default login; choose Hyprland at login to try the experimental shell. The live ISO runs Plasma only and contains no Calamares; `lifeos-install` is its only installer.
- Linux redistributable firmware, AMD microcode and Mesa; NetworkManager, PipeWire, Bluetooth, power profiles, zram, firewall, UK English, Vietnam time zone. Wi-Fi should support common Intel/Realtek/MediaTek variants with in-kernel drivers but the exact card is unknown. USB tethering is a fallback if supported by phone and kernel.
- Firefox, Dolphin, Konsole, VS Code, Git, Python, Node, terminal tools. No credentials or AI API keys bundled. User `life` sets their own password during install. Root login locked; sudo requires the user's password. No SSH server enabled.
- Encrypted Btrfs root (LUKS2) and separate 2 GiB+ EFI partition; systemd-boot. No automatic disk-wide wipe. No hibernation; zram only. Suspend, graphics, battery, keyboard and fingerprint support must be checked on real hardware.

## Build using GitHub from a phone
1. The source is maintained in this repository. Keep personal credentials and API keys out of the repository.
2. Open Actions → Build Life OS ISO → Run workflow. Actions must be enabled. The workflow resolves the pinned source, evaluates both system and ISO and builds the latter. It uses an unfree exception for VS Code only. A runner with sufficient disk space and internet access is required. A multi-GB artifact may exceed account storage or runner limits; use a local Linux machine or larger runner if so. There is no tested build duration or size yet.
3. If green, download the LifeOS-ProBook-26.11 artifact before it expires (seven days). Extract it and verify the ISO with `sha256sum -c SHA256SUMS` (Linux) or `Get-FileHash -Algorithm SHA256` (PowerShell). Compare the latter with SHA256SUMS. flake.lock is committed to the repository, so every build uses the same locked source; CI copies it into the artifact as well.

Local alternative (Nix installed on x86_64 Linux): `nix build .#iso --print-build-logs`. ISO at `result/iso/`.

## Install safely
**Do not wipe the existing Windows installation from the same SSD that contains the live ISO.** For the first attempt we strongly recommend borrowing an 8–16 GB USB stick (capacity depends on actual ISO size) or asking the seller to make a recovery/installation USB. Keep the BitLocker recovery key and backups. Disable Secure Boot only if needed; this unsigned installer does not configure Secure Boot. Do not change firmware settings until you have the recovery key.

Without USB: Grub2Win loopback or netboot may boot an ISO from the SSD, but exact configuration and release-specific boot parameters must be tested. Keep Windows, the ISO partition, and the existing Windows EFI partition intact; allocate unused disk space from Windows Disk Management first. Do not assume copy-to-RAM releases every disk dependency. This archive does not contain a tested Grub2Win boot entry. If the only drive is occupied, do not proceed without recovery media. Use the actual ISO's GRUB config as reference.

1. Boot the custom ISO in UEFI mode; confirm the live Plasma desktop, Wi-Fi, browser, sound, touchpad, and storage. Check `lspci -nnk`, `lsblk`, and `nmcli device`. If hardware fails, stop and diagnose before installation.
2. In GParted create two **new unformatted** GPT partitions in unallocated space: >= 2 GiB EFI (set partition type ESP; do NOT format it) and >= 40 GiB Linux filesystem type for root. GParted may not let you set ESP on an unformatted partition; if needed use a partition editor that supports the GPT type without formatting (e.g. `gdisk` type EF00 for the new ESP and 8300 for root). Do not edit existing partition types. Do not use the original Windows EFI or any partition containing the ISO. The installer refuses existing filesystem signatures, active mounts and ambiguous labels. If the checks fail, stop rather than bypass them. One exception: a partition you *just created* in unallocated space can still carry an old signature from data that used to be there, and the installer will refuse it. Only if you are certain the path is the new, empty partition (check size and number in `lsblk -o NAME,PATH,SIZE,FSTYPE,PARTTYPE,MOUNTPOINTS` and in GParted), run `sudo wipefs -a /dev/<that-partition>` — never on a whole disk such as `/dev/nvme0n1`, and never on Windows, recovery or the ISO partition — then run the installer again.
3. Launch **Install Life OS (custom)** from the desktop, the app menu or terminal `sudo lifeos-install`. The script lists disks and requires the exact paths and a typed confirmation before formatting only the two selected unused partitions. Choose a strong encryption passphrase (required on boot) and login password. Do not interrupt installation. If an error occurs, keep the live session and review logs. This script has not been executed against a real disk yet.
4. Reboot only after successful installation and password setup. Use HP F9 to select the Life OS/Linux boot entry if necessary. Log in as `life`; choose Plasma or Hyprland in the session menu. `Super+Enter` terminal, `Super+Space` launcher, `Super+E` file manager. Set Wi-Fi password normally.
5. Confirm the laptop can cold boot, resume, charge and connect to Wi-Fi before relying on it for work. Keep existing Windows until everything is verified.

## Design and rebuild
The ISO carries `config.system.build.toplevel` of the actual installed system and copies the project to `/etc/nixos`. The custom installer uses `nixos-install --system` rather than building the default configuration, intended to allow installation with no internet after booting. This is not a fully air-gapped rebuild cache: later rebuilds may need internet. Offline installation must be validated in a VM with networking disabled before physical use. `nixos-rebuild switch --flake /etc/nixos#probook` rebuilds installed configuration. Keep a previous generation for rollback; the project uses a pinned Nixpkgs commit, so explicitly update it and rebuild for security fixes. Do not copy the example layout to another disk if labels would conflict. Custom installer uses fixed labels to prebuild the system; do not rename them.

## Validation checklist before production use
- CI eval/build green; check artifact SHA256.
- Boot UEFI VM, exercise network-disabled install on blank virtual disk (>= 64 GiB), reboot, verify login, no passwordless sudo and encrypted boot. Test both sessions, app launches, no network dependency during installation; check `journalctl -b -p warning`.
- Test on HP live ISO: Wi-Fi/Bluetooth, speaker/mic, brightness, camera, sleep/wake, USB-C charging, external display and Memtest86+ from separate media. Confirm actual RAM arrangement and SSD.
- Test the internal SSD boot route only after recovery media and backups exist.

## References
- https://nixos.org/blog/announcements/2026/nixos-2611/
- https://nixos.org/manual/nixos/stable/
- https://github.com/NixOS/nixpkgs/blob/nixos-26.11/nixos/modules/programs/wayland/dux-shell.nix
- https://duxlabs.dev/docs/dms/compositors
