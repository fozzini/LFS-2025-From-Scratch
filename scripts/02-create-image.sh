#!/bin/bash
# Step 2: creates a virtual disk for LFS in a FILE. No real disk is touched.
# Usage: ./02-create-image.sh [file] [size]     default: lfs.img 30G
set -euo pipefail
image=${1:-lfs.img}
size=${2:-30G}

if [ -e "$image" ]; then
    echo "Refused: $image already exists." >&2
    exit 1
fi

truncate -s "$size" "$image"
# GPT: 1 MB for GRUB, 512 MB for /boot, the rest for the root
sfdisk --quiet "$image" <<'TABLE'
label: gpt
size=1MiB,   type=21686148-6449-6E6F-744E-656564454649, name=grub
size=512MiB, type=linux, name=boot
type=linux, name=lfs-root
TABLE
sfdisk --list "$image"
echo "Next: sudo ./scripts/03-mount.sh $image"
