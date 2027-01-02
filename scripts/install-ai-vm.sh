#!/usr/bin/env bash
# Run only in the NixOS live ISO on the new Gen 2 guest.
set -euo pipefail
cd "$(dirname "$0")/.."
disk=/dev/sda
fail() { echo "$*" >&2; exit 1; }
[[ $EUID == 0 && -d /sys/firmware/efi && -d /iso ]] || fail 'Boot the NixOS UEFI installer first.'
[[ $(systemd-detect-virt --vm) == microsoft ]] || fail 'Expected Hyper-V.'
[[ -b $disk && ! -L $disk ]] || fail 'Expected /dev/sda.'
disks=$(lsblk -dnpo NAME,TYPE | awk '$2 == "disk" {print $1}')
[[ $disks == "$disk" ]] || fail 'Expected a single disk.'
[[ $(lsblk -nrpo NAME "$disk") == "$disk" ]] || fail 'Disk has partitions or holders.'
signatures=$(wipefs --noheadings --output TYPE "$disk")
[[ -z $signatures ]] || fail 'Disk already contains data.'
if mountpoint -q /mnt; then fail '/mnt already mounted.'; fi
[[ -f flake.lock && -f hosts/ai-vm/default.nix ]] || fail 'Missing flake files.'
key=${1:?Pass the path to the agent public key}
if [[ $(awk 'END {print NR}' "$key") != 1 ]] || ! grep -q '^ssh-ed25519 ' "$key"; then
  fail 'Expected one Ed25519 public key.'
fi
ssh-keygen -lf "$key"
lsblk -o NAME,MODEL,SIZE,TYPE "$disk"
read -r -p 'Type INSTALL /dev/sda to partition this new empty VM disk: ' answer
[[ $answer == 'INSTALL /dev/sda' ]] || fail 'Cancelled.'
sfdisk "$disk" <<'TABLE'
label: gpt
size=1GiB, type=U
type=L
TABLE
udevadm settle
mkfs.fat -F 32 -n ESP /dev/sda1
mkfs.ext4 -L nixos /dev/sda2
mount /dev/sda2 /mnt
mount --mkdir /dev/sda1 /mnt/boot
install -Dm644 "$key" /mnt/etc/ai-vm/agent.pub
install -d -m 700 /mnt/etc/nixos
cp -R . /mnt/etc/nixos/
chown -R root:root /mnt/etc/nixos
nixos-install --flake /mnt/etc/nixos#ai-vm
