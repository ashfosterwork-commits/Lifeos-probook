# STILL. OS

**A complete life, productivity and success manager. Quiet energy.**

This repository is STILL. OS base 0.1 for the HP ProBook 635 Aero G8: the NixOS foundation the STILL. agent, dashboard and linked Android launcher will be built on.

**Status: ISO builds in CI (first green build 7 Dec 2026); not yet boot- or install-tested.** NixOS 26.11 (x86_64) pinned to release commit 3fa8acbc070dd90e4fca0ddf94ed5d7a891c889b. Designed for Ryzen 7 5800U, 8–64 GB RAM, NVMe, AMD integrated graphics. No model-specific hardware test yet.

## What is included
- Plasma 6 graphical desktop and fallback, Hyprland + Dux (formerly DankMaterialShell), Quickshell, starter bindings. Plasma is the default login; choose Hyprland at login to try the experimental shell. The live ISO runs Plasma only and contains no Calamares; `still-install` is its only installer.
- Linux redistributable firmware, AMD microcode and Mesa; NetworkManager, PipeWire, Bluetooth, power profiles, zram, firewall, UK English, automatic time zone (follows your location). Travel networking: captive-portal detection for hotel/cafe Wi-Fi, randomised Wi-Fi MAC, phone USB tethering, Tailscale (run `sudo tailscale up` once). Power-saver profile on battery, balanced on charger. Weekly Nix garbage collection. Wi-Fi should support common Intel/Realtek/MediaTek variants with in-kernel drivers but the exact card is unknown. USB tethering is a fallback if supported by phone and kernel.
- Firefox, Dolphin, Konsole, VS Code, Claude Code, Git, Python, Node, terminal tools; `~/still/services` reserved for STILL. OS agent services. No credentials or AI API keys bundled. User `ash` sets their own password during install. Root login locked; sudo requires the user's password. No SSH server enabled.
- Encrypted Btrfs (LUKS2, with a random recovery key shown once at the end of install) on subvolumes `@`, `@home`, `@nix`, `@swap`; separate 2 GiB EFI partition; systemd-boot (15 generations) with systemd in the initrd (26.11 default). Hourly snapper snapshots of /home (12 hourly, 7 daily, 4 weekly), monthly scrub. RAM-sized swapfile (capped at a quarter of the partition): lid closed on battery suspends, then hibernates after 90 minutes. Hyprland locks after 5 minutes idle and before sleep (`Super+L` locks now). No automatic disk-wide wipe. Suspend, hibernate, graphics, battery, keyboard and fingerprint support must be checked on real hardware. The HP firmware does not expose a battery charge limit to Linux, so none is set.

## Build using GitHub from a phone
1. The source is maintained in this repository. Keep personal credentials and API keys out of the repository.
2. Open Actions → Build STILL. OS ISO → Run workflow. Actions must be enabled. The workflow resolves the pinned source, evaluates both system and ISO and builds the latter. It uses an unfree exception for VS Code only. A runner with sufficient disk space and internet access is required. A multi-GB artifact may exceed account storage or runner limits; use a local Linux machine or larger runner if so. There is no tested build duration or size yet.
3. If green, download the STILL-OS-ProBook-26.11 artifact before it expires (seven days). Extract it and verify the ISO with `sha256sum -c SHA256SUMS` (Linux) or `Get-FileHash -Algorithm SHA256` (PowerShell). Compare the latter with SHA256SUMS. flake.lock is committed to the repository, so every build uses the same locked source; CI copies it into the artifact as well.

Local alternative (Nix installed on x86_64 Linux): `nix build .#iso --print-build-logs`. ISO at `result/iso/`.

## Install safely
**Do not wipe the existing Windows installation from the same SSD that contains the live ISO.** For the first attempt we strongly recommend borrowing an 8–16 GB USB stick (capacity depends on actual ISO size) or asking the seller to make a recovery/installation USB. Keep the BitLocker recovery key and backups. Disable Secure Boot only if needed; this unsigned installer does not configure Secure Boot. Do not change firmware settings until you have the recovery key.

Without USB: Grub2Win loopback or netboot may boot an ISO from the SSD, but exact configuration and release-specific boot parameters must be tested. Keep Windows, the ISO partition, and the existing Windows EFI partition intact; allocate unused disk space from Windows Disk Management first. Do not assume copy-to-RAM releases every disk dependency. This archive does not contain a tested Grub2Win boot entry. If the only drive is occupied, do not proceed without recovery media. Use the actual ISO's GRUB config as reference.

1. Boot the custom ISO in UEFI mode; confirm the live Plasma desktop, Wi-Fi, browser, sound, touchpad, and storage. Check `lspci -nnk`, `lsblk`, and `nmcli device`. If hardware fails, stop and diagnose before installation.
2. **In Windows first** (before booting the USB): Disk Management → right-click C: → Shrink Volume and free about 150 GB, leaving it as unallocated space. Resizing Windows from Linux is the riskiest step, so the installer leaves it to Windows' own tool. Save your BitLocker recovery key.
3. Launch **Install STILL. OS** from the desktop, the app menu or terminal `sudo still-install`. It runs under a fixed STILL. banner with a live step counter and does the rest itself: it ignores the USB it booted from, finds the internal SSD (asks only if there is more than one), picks the largest unallocated gap, and shows a plan. You answer one **y/N**, then set the **disk passphrase** (typed at every boot) and the **login password** for `ash`, each typed twice. Both are asked up front, so you can walk away while it creates a 2 GiB EFI and an encrypted Btrfs partition in that gap, clears stale signatures on those two new partitions only, and installs. It never deletes, resizes or reformats existing partitions, and stops with a plain explanation if the disk is not GPT, there is under ~42 GiB free, or STILL. OS partitions already exist from an earlier attempt. Do not interrupt it. This script has not been executed against a real disk yet.
4. Reboot only after successful installation and password setup. Use HP F9 to select the STILL. OS/Linux boot entry if necessary. Log in as `ash`; choose Plasma or Hyprland in the session menu. `Super+Enter` terminal, `Super+Space` launcher, `Super+E` file manager, `Super+L` lock. Set Wi-Fi password normally.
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
