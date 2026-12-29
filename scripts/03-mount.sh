#!/bin/bash
# Step 2: formats the image on first use, then mounts it on $LFS.
# Usage: sudo ./03-mount.sh lfs.img      To unmount: sudo ./03-mount.sh --umount
set -euo pipefail
LFS=${LFS:-/mnt/lfs}

if [ "$(id -u)" -ne 0 ]; then
    echo "Run with sudo." >&2
    exit 1
fi

if [ "${1:-}" = "--umount" ]; then
    root=$(findmnt -no SOURCE "$LFS")
    umount -R "$LFS"
    losetup -d "${root%p3}"
    exit 0
fi

image=${1:?Usage: sudo $0 lfs.img}
# Only regular files: a real disk such as /dev/sda is refused
if [ ! -f "$image" ]; then
    echo "Refused: $image is not an image file." >&2
    exit 1
fi
if mountpoint -q "$LFS"; then
    echo "$LFS is already mounted." >&2
    exit 1
fi

loop=$(losetup --find --show --partscan "$image")
trap 'losetup -d "$loop"' ERR
if command -v udevadm >/dev/null; then udevadm settle; fi
for part in 2:lfs-boot 3:lfs-root; do
    dev=${loop}p${part%%:*}
    # Empty partition: blkid knows its GPT name but finds no file system type
    if [ -z "$(blkid -p -s TYPE -o value "$dev" || true)" ]; then
        mkfs.ext4 -q -L "${part#*:}" "$dev"
    fi
done
mkdir -p "$LFS"
mount "${loop}p3" "$LFS"
mkdir -p "$LFS/boot"
mount "${loop}p2" "$LFS/boot"
trap - ERR
findmnt -R "$LFS"
