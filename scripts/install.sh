# This file is embedded in a writeShellApplication (bash with errexit/nounset).
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo 'Run sudo lifeos-install'; exit 1; }
[[ -d /sys/firmware/efi/efivars ]] || { echo 'UEFI boot required.'; exit 1; }
[[ ! -e /dev/mapper/lifeos ]] || { echo 'Existing lifeos mapping; aborting.'; exit 1; }
if mountpoint -q /mnt || findmnt -rn -o TARGET | grep -q '^/mnt/'; then
  echo '/mnt already in use; aborting.'; exit 1
fi
for label in LIFEOS_LUKS LIFEOS_EFI; do
  [[ ! -e /dev/disk/by-label/$label ]] || { echo "Existing $label; aborting."; exit 1; }
done
cat <<'NOTICE'
Life OS installer — encrypted root + dedicated EFI partition.
FIRST create TWO UNUSED partitions in GParted: one >= 2 GiB with EFI System
Partition type/esp flag, one >= 40 GiB for Linux. Do not reuse Windows EFI,
Windows data, recovery, or the partition storing this ISO.
This installer FORMATS BOTH selected partitions. No entire disk is erased.
Make a backup and have independent recovery media available first.
NOTICE
lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,PARTTYPE,MOUNTPOINTS,MODEL
read -rp 'New Linux root partition (e.g. /dev/nvme0n1p6): ' root
read -rp 'New dedicated EFI partition (e.g. /dev/nvme0n1p5): ' esp
root=$(realpath -e "$root"); esp=$(realpath -e "$esp")
[[ "$root" != "$esp" ]] || exit 1
for p in "$root" "$esp"; do
  [[ -b "$p" && $(lsblk -dnro TYPE "$p") == part ]] || { echo 'Not a partition'; exit 1; }
  if lsblk -nrpo MOUNTPOINTS "$p" | grep -q '[^[:space:]]'; then
    echo "Mounted/in use: $p"; exit 1
  fi
  [[ $(lsblk -nrpo NAME "$p" | wc -l) -eq 1 ]] || { echo "Has active children: $p"; exit 1; }
  if [[ -n $(wipefs -n --noheadings -o TYPE "$p") ]]; then
    echo "Existing filesystem signature on $p. Refusing to format."; exit 1
  fi
done
[[ $(lsblk -dnro PARTTYPE "$esp" | tr '[:upper:]' '[:lower:]') == c12a7328-f81f-11d2-ba4b-00a0c93ec93b ]] || { echo 'EFI partition must have GPT EFI System Partition type.'; exit 1; }
[[ $(blockdev --getsize64 "$esp") -ge 2147483648 && $(blockdev --getsize64 "$root") -ge 42949672960 ]] || { echo 'Partitions too small.'; exit 1; }
[[ $(lsblk -dnro PARTTYPE "$root" | tr '[:upper:]' '[:lower:]') == 0fc63daf-8483-4772-8e79-3d69d8477de4 ]] || { echo 'Root partition must have GPT Linux filesystem type.'; exit 1; }
system=$(cat /etc/lifeos/target-system)
[[ -x "$system/bin/switch-to-configuration" ]] || { echo 'Target closure missing'; exit 1; }
read -rp "Type FORMAT $root $esp to proceed: " answer
[[ "$answer" == "FORMAT $root $esp" ]] || { echo 'Cancelled'; exit 1; }
cryptsetup luksFormat --type luks2 --label LIFEOS_LUKS "$root"
cryptsetup open "$root" lifeos
mkfs.btrfs -L LIFEOS_ROOT /dev/mapper/lifeos
mkfs.fat -F 32 -n LIFEOS_EFI "$esp"
mount -o compress=zstd:3,noatime /dev/mapper/lifeos /mnt
mkdir -p /mnt/boot /mnt/etc/nixos
mount -o umask=0077 "$esp" /mnt/boot
cp -rL /etc/lifeos/source/. /mnt/etc/nixos/
chmod -R u+w /mnt/etc/nixos
nixos-install --root /mnt --system "$system" --no-root-passwd
printf '\nChoose the login password for user life. This is separate from disk encryption.\n'
nixos-enter --root /mnt -c 'passwd life'
nixos-enter --root /mnt -c 'install -d -o life -g users /home/life/.config/hypr && install -o life -g users -m 0644 /etc/lifeos/hyprland.conf /home/life/.config/hypr/hyprland.conf'
sync
printf '\nInstallation finished. Keep the live environment available until you verify boot.\n'
