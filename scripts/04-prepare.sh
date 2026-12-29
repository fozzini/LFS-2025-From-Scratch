#!/bin/bash
# Step 3a: downloads and checks the sources, creates the folders and the lfs user.
# Usage: sudo ./04-prepare.sh            all the sources of the book
#        sudo ./04-prepare.sh --toolchain  only what step 3 needs
#        sudo ./04-prepare.sh --tools      only what steps 3 and 4 need
set -euo pipefail
LFS=${LFS:-/mnt/lfs}
BOOK=https://www.linuxfromscratch.org/lfs/downloads/12.4

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo." >&2; exit 1; fi
if ! mountpoint -q "$LFS"; then echo "Refused: $LFS is not mounted. Run 03-mount.sh first." >&2; exit 1; fi

# Sources
mkdir -p "$LFS/sources"
chmod a+wt "$LFS/sources"
cd "$LFS/sources"
wget -q -O wget-list "$BOOK/wget-list-sysv"
wget -q -O md5sums "$BOOK/md5sums"
names='binutils|gcc|mpfr|gmp|mpc|linux|glibc'
if [ "${1:-}" = "--tools" ]; then
    names+='|m4|ncurses|bash|coreutils|diffutils|file|findutils|gawk|grep|gzip|make|patch|sed|tar|xz'
fi
if [ "${1:-}" = "--toolchain" ] || [ "${1:-}" = "--tools" ]; then
    names="($names)-[0-9]"
    grep -E "/$names" wget-list > wget-list.new && mv wget-list.new wget-list
    grep -E " $names" md5sums > md5sums.new && mv md5sums.new md5sums
fi
wget -nv --continue --tries=3 --input-file=wget-list
md5sum --check --quiet md5sums
echo "$(wc -l < md5sums) sources downloaded and checked."

# Folders
mkdir -p "$LFS"/{etc,var,tools} "$LFS"/usr/{bin,lib,sbin}
for name in bin lib sbin; do ln -sfn "usr/$name" "$LFS/$name"; done
if [ "$(uname -m)" = x86_64 ]; then mkdir -p "$LFS/lib64"; fi

# User without rights on the host: a mistake in the build cannot damage Ubuntu
if ! id lfs >/dev/null 2>&1; then
    groupadd lfs
    useradd -s /bin/bash -g lfs -m -k /dev/null lfs
fi
chown -h lfs "$LFS"/{usr,usr/*,lib,var,etc,bin,sbin,tools}
if [ -d "$LFS/lib64" ]; then chown lfs "$LFS/lib64"; fi
echo "Next: sudo ./scripts/05-toolchain.sh"
