# This file is embedded in a writeShellApplication (bash with errexit/nounset/pipefail).
# STILL. OS installer: finds the internal SSD and its largest free space, creates
# a 2 GiB EFI partition and an encrypted Btrfs root there, and installs the
# prebuilt system. It only asks for one confirmation and two passwords.
# It never deletes, resizes or reformats existing partitions.
set -euo pipefail

ESP_MIB=2048
ROOT_MIN_MIB=40960
TOTAL_STEPS=7

# ---------- pinned header (STILL. logo + live status) ----------
LOGO_L=(
  '       ╱╲     '
  '      ╱  ╲    '
  '     │    │   '
  '      ╲__╱    '
  '    ·  ─────  · '
  '  ─ ───────── ─ '
)
LOGO_R=(
  '    ╭─────╮   ───┬───   ╷   ╷         ╷'
  '    │            │      │   │         │'
  '    ╰─────╮      │      │   │         │'
  '          │      │      │   │         │'
  '  ╰─────╯      ╵      ╵   ╰──────   ╰────── '
  '  '
)
BLUE=$'\033[38;5;117m'; RIPPLE=$'\033[38;5;67m'; AMBER=$'\033[38;5;222m'
GREY=$'\033[38;5;245m'; RED=$'\033[38;5;210m'; GREEN=$'\033[38;5;114m'
BOLD=$'\033[1m'; RESET=$'\033[0m'
SAVE=$'\0337'; RESTORE=$'\0338'
# Brand wordmark: STILL with the dot in the accent colour.
B="STILL${AMBER}.${RESET}"

FANCY=0; HEADER_H=0; STATUS_ROW=0; STEP=0; STEP_TEXT=''
if [[ -t 1 ]]; then
  read -r ROWS COLS < <(stty size 2>/dev/null || echo '24 80')
  if (( COLS >= 64 && ROWS >= 22 )); then FANCY=1; fi
fi

progress_bar() {
  local i bar='['
  for (( i = 1; i <= TOTAL_STEPS; i++ )); do
    if (( i <= STEP )); then bar+='■'; else bar+='□'; fi
  done
  printf '%s]' "$bar"
}

draw_status() {
  (( FANCY )) || return 0
  local left
  left=$(printf '  ▸ step %d/%d  %s' "$STEP" "$TOTAL_STEPS" "$STEP_TEXT")
  printf '%s\033[%d;1H\033[2K%s%-48s%s%s%s%s' \
    "$SAVE" "$STATUS_ROW" "$BOLD" "$left" "$RESET$AMBER" "$(progress_bar)" "$RESET" "$RESTORE"
}

draw_header() {
  local i rule
  printf '\033[2J\033[H\n'
  for i in 0 1 2 3; do
    printf '%s%s%s%s\n' "$BLUE" "${LOGO_L[$i]}" "$RESET" "${LOGO_R[$i]}"
  done
  printf '%s%s%s%s%s●%s\n' "$RIPPLE" "${LOGO_L[4]}" "$RESET" "${LOGO_R[4]}" "$AMBER" "$RESET"
  printf '%s%s%s  %sq u i e t%s   %se n e r g y%s\n' "$RIPPLE" "${LOGO_L[5]}" "$RESET" "$GREY" "$RESET" "$AMBER" "$RESET"
  printf '\n  %s%s OS installer · Lenovo ThinkPad X395 · NixOS 26.11%s\n' "$B" "$GREY" "$RESET"
  STATUS_ROW=10
  printf '\n'
  rule=$(printf '%*s' 62 '' | sed 's/ /─/g')
  printf '%s%s%s\n' "$GREY" "$rule" "$RESET"
  HEADER_H=11
  # Everything below the header scrolls; the header stays put.
  printf '\033[%d;%dr\033[%d;1H' "$((HEADER_H + 1))" "$ROWS" "$((HEADER_H + 1))"
  draw_status
}

restore_terminal() {
  if (( FANCY )); then printf '\033[r\033[%d;1H\n' "$ROWS"; fi
}
trap restore_terminal EXIT

step() {
  STEP=$1; STEP_TEXT=$2
  if (( FANCY )); then draw_status; else printf '\n== step %d/%d: %s ==\n' "$STEP" "$TOTAL_STEPS" "$STEP_TEXT"; fi
}
say()  { printf '%s\n' "$*"; }
fail() { printf '\n%sStopped:%s %s\nNothing has been changed unless stated above.\n' "$RED" "$RESET" "$*"; exit 1; }

if (( FANCY )); then draw_header; else printf 'STILL. OS installer · quiet energy\n'; fi

# ---------- 1. basic checks ----------
step 1 'Checking this computer'
[[ $EUID -eq 0 ]] || fail 'Run it as: sudo still-install'
[[ -d /sys/firmware/efi/efivars ]] || fail 'This USB was not booted in UEFI mode. Reboot and pick the UEFI entry (F12 on ThinkPad).'
[[ ! -e /dev/mapper/still ]] || fail "An encrypted $B OS volume is already open. Reboot the live USB and try again."
if mountpoint -q /mnt || findmnt -rn -o TARGET | grep -q '^/mnt/'; then fail '/mnt is already in use.'; fi
for label in STILL_LUKS STILL_EFI; do
  [[ ! -e /dev/disk/by-label/$label ]] || fail "A disk labelled $label already exists. $B OS seems to be installed already."
done
system=$(cat /etc/still/target-system)
[[ -x "$system/bin/switch-to-configuration" ]] || fail "The prebuilt $B OS system is missing from this USB."
say 'UEFI mode, prebuilt system present.'

# ---------- 2. find the disk and the free space ----------
step 2 'Finding the internal SSD and free space'
boot_disk=''
if src=$(findmnt -no SOURCE /iso 2>/dev/null); then
  boot_disk=$(lsblk -no PKNAME "$src" 2>/dev/null | head -n1 || true)
  if [[ -n $boot_disk ]]; then boot_disk=/dev/$boot_disk; else boot_disk=$src; fi
fi

disks=()
while read -r name type rm transport; do
  [[ $type == disk && $rm == 0 && $transport != usb && $name != "$boot_disk" ]] || continue
  [[ $name == /dev/zram* || $name == /dev/loop* ]] && continue
  disks+=("$name")
done < <(lsblk -dnpo NAME,TYPE,RM,TRAN)

(( ${#disks[@]} > 0 )) || fail 'No internal disk found (the USB stick it booted from is ignored).'
if (( ${#disks[@]} == 1 )); then
  disk=${disks[0]}
else
  say 'More than one internal disk was found:'
  for i in "${!disks[@]}"; do
    printf '  %d) %s  %s  %s\n' "$((i + 1))" "${disks[$i]}" "$(lsblk -dno SIZE "${disks[$i]}")" "$(lsblk -dno MODEL "${disks[$i]}")"
  done
  read -rp 'Install to which number? ' choice
  if ! [[ $choice =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#disks[@]} )); then fail 'Not a valid choice.'; fi
  disk=${disks[$((choice - 1))]}
fi

table=$(parted -ms "$disk" unit MiB print 2>/dev/null | sed -n '2p' | cut -d: -f6)
[[ $table == gpt ]] || fail "$disk does not use a GPT partition table, so it is not the expected Windows/UEFI layout."
if lsblk -nrpo PARTLABEL "$disk" | grep -qx 'STILL_EFI\|STILL_ROOT'; then
  fail "$disk already has $B OS partitions from an earlier attempt. Delete those two in GParted, then try again."
fi

best_start=0; best_end=0; best_size=0
while IFS=: read -r _ start end _ kind; do
  [[ ${kind%;} == free ]] || continue
  start=${start%MiB}; end=${end%MiB}
  s=$(( ${start%%.*} + 1 )); e=$(( ${end%%.*} - 1 ))
  if (( e - s > best_size )); then best_start=$s; best_end=$e; best_size=$((e - s)); fi
done < <(parted -ms "$disk" unit MiB print free 2>/dev/null | tail -n +3)

need=$((ESP_MIB + ROOT_MIN_MIB))
if (( best_size < need )); then
  fail "Not enough free space on $disk (largest gap is $((best_size / 1024)) GiB, need $((need / 1024 + 1)) GiB).
In Windows: Disk Management → right-click C: → Shrink Volume, free about 150 GB, then try again."
fi
esp_end=$((best_start + ESP_MIB))
root_gib=$(( (best_end - esp_end) / 1024 ))
say "Disk: $disk  $(lsblk -dno SIZE,MODEL "$disk")"
say "Free space found: $((best_size / 1024)) GiB unallocated."

# ---------- 3. confirm the plan ----------
step 3 'Waiting for your OK'
printf '\n%sPlan%s\n' "$BOLD" "$RESET"
say "  • Create a 2 GiB EFI partition and a ${root_gib} GiB encrypted Linux partition"
say "    in the free space on $disk."
say '  • Existing partitions (Windows, recovery, its EFI) are not touched.'
say "  • $B OS becomes the first boot option; Windows stays in the F12 boot menu."
say '  • Have your BitLocker recovery key saved in case Windows asks for it.'
say '  • You will get a disk recovery key at the end: have pen and paper or your phone ready.'
printf '\n'
lsblk -o NAME,SIZE,FSTYPE,LABEL "$disk"
printf '\n'
read -rp 'Go ahead? [y/N] ' ok
[[ $ok == y || $ok == Y ]] || fail 'Cancelled.'

# ---------- 4. passwords (asked up front so you can walk away) ----------
step 4 'Choosing passwords'
ask_secret() {
  local prompt=$1 min=$2 a b
  while true; do
    read -rsp "$prompt: " a; printf '\n'
    if (( ${#a} < min )); then say "Use at least $min characters."; continue; fi
    read -rsp 'Type it again: ' b; printf '\n'
    if [[ $a == "$b" ]]; then SECRET=$a; return 0; fi
    say "They didn't match, try again."
  done
}
say 'Disk passphrase: typed at every boot to unlock the SSD. If you lose it, the data is gone.'
ask_secret 'Disk passphrase' 8; luks_pass=$SECRET
say 'Login password for user "ash" (also used for sudo).'
ask_secret 'Login password' 6; user_pass=$SECRET
SECRET=''
say "That's everything. The rest runs by itself."

# ---------- 5. partition, encrypt, format ----------
step 5 'Partitioning and encrypting'
# A relative size avoids sharing an inclusive end sector with root.
sgdisk -n "0:${best_start}M:+${ESP_MIB}M" -t 0:EF00 -c 0:STILL_EFI \
       -n "0:${esp_end}M:${best_end}M"   -t 0:8300 -c 0:STILL_ROOT "$disk" >/dev/null
partprobe "$disk" 2>/dev/null || true
udevadm settle

esp=''; root=''
while read -r name label; do
  [[ $label == STILL_EFI ]] && esp=$name
  [[ $label == STILL_ROOT ]] && root=$name
done < <(lsblk -nrpo NAME,PARTLABEL "$disk")
[[ -b $esp && -b $root ]] || fail "Partitions were created on $disk but could not be found. Reboot the live USB, delete STILL_EFI and STILL_ROOT in GParted, and try again."
say "Created $esp (EFI) and $root (Linux)."

# Brand-new partitions can still hold old signatures from data that used to be
# in that space; clear them on these two new partitions only.
wipefs -aq "$esp" "$root"

printf '%s' "$luks_pass" | cryptsetup luksFormat --batch-mode --type luks2 --label STILL_LUKS --key-file=- "$root"
printf '%s' "$luks_pass" | cryptsetup open --key-file=- "$root" still
# Second key slot: a random recovery key, shown at the end, that also
# unlocks the disk if the passphrase is ever forgotten.
recovery_key=$(od -An -tx1 -N15 /dev/urandom | tr -d ' \n' | tr '[:lower:]' '[:upper:]' | sed -E 's/(.{5})/\1-/g; s/-$//')
cryptsetup luksAddKey --batch-mode --key-file=<(printf '%s' "$luks_pass") "$root" <(printf '%s' "$recovery_key")
luks_pass=''
mkfs.btrfs -q -L STILL_ROOT /dev/mapper/still
mkfs.fat -F 32 -n STILL_EFI "$esp" >/dev/null

# Subvolumes: @ (system), @home (+ .snapshots for hourly snapshots),
# @nix (packages) and @swap (hibernation swapfile, no compression/CoW).
mount /dev/mapper/still /mnt
btrfs -q subvolume create /mnt/@ /mnt/@home /mnt/@nix /mnt/@swap
btrfs -q subvolume create /mnt/@home/.snapshots
umount /mnt
say 'Encrypted, formatted, subvolumes created.'

# ---------- 6. install ----------
step 6 "Installing $B OS"
opts=compress=zstd:3,noatime
mount -o "subvol=@,$opts" /dev/mapper/still /mnt
mkdir -p /mnt/home /mnt/nix /mnt/swap /mnt/boot /mnt/etc/nixos
mount -o "subvol=@home,$opts" /dev/mapper/still /mnt/home
mount -o "subvol=@nix,$opts" /dev/mapper/still /mnt/nix
mount -o subvol=@swap,noatime /dev/mapper/still /mnt/swap
mount -o umask=0077 "$esp" /mnt/boot

# Swapfile for hibernation: RAM-sized, capped at a quarter of the partition.
ram_gib=$(( ($(sed -n 's/^MemTotal: *\([0-9]*\) kB/\1/p' /proc/meminfo) + 1048575) / 1048576 ))
swap_gib=$(( ram_gib < root_gib / 4 ? ram_gib : root_gib / 4 ))
(( swap_gib >= 4 )) || swap_gib=4
btrfs filesystem mkswapfile --size "${swap_gib}g" /mnt/swap/swapfile >/dev/null
say "Swapfile: ${swap_gib} GiB (RAM ${ram_gib} GiB) for hibernation."
cp -rL /etc/still/source/. /mnt/etc/nixos/
chmod -R u+w /mnt/etc/nixos
nixos-install --root /mnt --system "$system" --no-root-passwd
printf 'ash:%s\n' "$user_pass" | nixos-enter --root /mnt -c 'chpasswd' >/dev/null
user_pass=''
sync

# ---------- 7. done ----------
step 7 'Done'
printf '\n%s%s OS is installed.%s\n' "$B" "$GREEN" "$RESET"
printf '\n%sDisk recovery key%s (unlocks the SSD if you forget your passphrase):\n\n' "$BOLD" "$RESET"
printf '    %s%s%s\n\n' "$AMBER$BOLD" "$recovery_key" "$RESET"
say 'Write it down or photograph it now and keep it away from the laptop.'
say 'It is not saved anywhere else. Type it at the passphrase prompt if ever needed.'
read -rp 'Press Enter once it is safely recorded… ' _
recovery_key=''
say 'Remove the USB stick and reboot. Type your disk passphrase, then log in as "ash".'
say "If Windows starts instead, press F12 at power-on and pick $B OS / Linux Boot Manager."
