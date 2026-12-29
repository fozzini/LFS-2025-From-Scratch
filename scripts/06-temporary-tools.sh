#!/bin/bash
# Step 4: builds the temporary tools (LFS 12.4, chapter 6) as the lfs user, then tries them in the new system.
# Usage: sudo ./06-temporary-tools.sh     After a failure, run it again: finished packages are skipped.
set -euo pipefail
LFS=${LFS:-/mnt/lfs}
JOBS=${JOBS:-$(nproc)}
packages=(m4 ncurses bash coreutils diffutils file findutils gawk grep gzip make patch sed tar xz
    binutils_pass2 gcc_pass2)

if [ "$(id -u)" -eq 0 ]; then
    if [ ! -x "$LFS/tools/bin/$(uname -m)-lfs-linux-gnu-g++" ]; then echo "Run 05-toolchain.sh first." >&2; exit 1; fi
    if ! grep -q ' m4-' "$LFS/sources/md5sums"; then echo "Sources missing: run 04-prepare.sh again." >&2; exit 1; fi
    # Run again as lfs, from a place it can read, with an empty environment: nothing leaks from Ubuntu
    install -m 755 "$0" "$LFS/sources/06-temporary-tools.sh"
    cd "$LFS/sources"
    setpriv --reuid=lfs --regid=lfs --clear-groups \
        env -i HOME=/home/lfs TERM="${TERM:-dumb}" LFS="$LFS" JOBS="$JOBS" /bin/bash ./06-temporary-tools.sh

    # The tools must run without Ubuntu: chroot hides it. Still as lfs, and without /dev/null in there.
    echo "CHECK   tools inside $LFS"
    chroot --userspec="$(id -u lfs):$(id -g lfs)" "$LFS" \
        /usr/bin/env -i PATH=/usr/bin TMPDIR=/sources/check /bin/bash -eu <<'CHECK'
rm -rf /sources/check
mkdir /sources/check
cd /sources/check
for tool in m4 bash ls diff file find gawk grep gzip make patch sed tar xz ld gcc; do
    "$tool" --version > version.txt || { echo "WRONG   $tool does not run"; exit 1; }
done
infocmp xterm > terminal.txt    # ncurses
printf '#include <iostream>\nint main() { std::cout << "ok"; }\n' > test.cc
printf 'test: test.cc\n\tg++ -o test test.cc\n' > Makefile
make > make.txt
[ "$(./test)" = ok ]
echo "Temporary tools ready: GCC $(gcc -dumpfullversion) compiles and runs a program in the new system"
cd /
rm -rf /sources/check
CHECK
    exit 0
fi
if [ "$(id -un)" != lfs ]; then echo "Run with sudo." >&2; exit 1; fi

set +h      # do not remember where programs are: the new tools must be used at once
umask 022
LFS_TGT=$(uname -m)-lfs-linux-gnu
export LFS LFS_TGT LC_ALL=POSIX MAKEFLAGS=-j$JOBS
export PATH=$LFS/tools/bin:/usr/bin CONFIG_SITE=$LFS/usr/share/config.site

unpack() { # archive prefix: unpacks it in a clean folder and enters it
    local archive
    archive=$(find "$LFS/sources" -maxdepth 1 -name "$1-[0-9]*.t[ag]*" -print -quit)    # .tar.* or .tgz
    folder=$(basename "${archive%.t[ag]*}")
    rm -rf "${LFS:?}/sources/$folder"
    tar -xf "$archive" -C "$LFS/sources"
    cd "$LFS/sources/$folder"
}

cross() { # configure options: builds for the new system and installs in it
    ./configure --prefix=/usr --host="$LFS_TGT" "$@"
    make
    make DESTDIR="$LFS" install
}

build_simple() { # m4, grep, make, patch, sed and tar need nothing special
    unpack "$1"
    cross --build="$(build-aux/config.guess)"
}

build_ncurses() {
    unpack ncurses
    mkdir build
    (   # tic runs on Ubuntu, to create the terminal database
        cd build
        ../configure --prefix="$LFS/tools" AWK=gawk
        make -C include
        make -C progs tic
        install progs/tic "$LFS/tools/bin"
    )
    cross --build="$(./config.guess)" --mandir=/usr/share/man --with-manpage-format=normal --with-shared \
        --without-normal --with-cxx-shared --without-debug --without-ada --disable-stripping AWK=gawk
    ln -sf libncursesw.so "$LFS/usr/lib/libncurses.so"
    sed -e 's/^#if.*XOPEN.*$/#if 1/' -i "$LFS/usr/include/curses.h"
}

build_bash() {
    unpack bash
    cross --build="$(sh support/config.guess)" --without-bash-malloc
    ln -sf bash "$LFS/bin/sh"
}

build_coreutils() {
    unpack coreutils
    cross --build="$(build-aux/config.guess)" --enable-install-program=hostname \
        --enable-no-install-program=kill,uptime
    mv "$LFS/usr/bin/chroot" "$LFS/usr/sbin"
    mkdir -p "$LFS/usr/share/man/man8"
    mv "$LFS/usr/share/man/man1/chroot.1" "$LFS/usr/share/man/man8/chroot.8"
    sed -i 's/"1"/"8"/' "$LFS/usr/share/man/man8/chroot.8"
}

build_diffutils() {
    unpack diffutils
    cross --build="$(build-aux/config.guess)" gl_cv_func_strcasecmp_works=y
}

build_file() {
    unpack file
    mkdir build
    (   # the same version must run on Ubuntu, to create the signature file
        cd build
        ../configure --disable-bzlib --disable-libseccomp --disable-xzlib --disable-zlib
        make
    )
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(./config.guess)"
    make FILE_COMPILE="$PWD/build/src/file"
    make DESTDIR="$LFS" install
    rm -f "$LFS/usr/lib/libmagic.la"
}

build_findutils() {
    unpack findutils
    cross --build="$(build-aux/config.guess)" --localstatedir=/var/lib/locate
}

build_gawk() {
    unpack gawk
    sed -i 's/extras//' Makefile.in
    cross --build="$(build-aux/config.guess)"
}

build_gzip() {
    unpack gzip
    cross
}

build_xz() {
    unpack xz
    cross --build="$(build-aux/config.guess)" --disable-static --docdir=/usr/share/doc/xz-5.8.1
    rm -f "$LFS/usr/lib/liblzma.la"
}

build_binutils_pass2() {
    unpack binutils
    # shellcheck disable=SC2016  # $add_dir is text in ltmain.sh: without it, Ubuntu's libraries could be linked
    sed '6031s/$add_dir//' -i ltmain.sh
    mkdir build
    cd build
    ../configure --prefix=/usr --build="$(../config.guess)" --host="$LFS_TGT" --disable-nls --enable-shared \
        --enable-gprofng=no --disable-werror --enable-64-bit-bfd --enable-new-dtags \
        --enable-default-hash-style=gnu
    make
    make DESTDIR="$LFS" install
    rm -f "$LFS"/usr/lib/lib{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
}

build_gcc_pass2() {
    local name
    unpack gcc
    for name in mpfr gmp mpc; do
        tar -xf ../$name-[0-9]*.tar.*
        mv $name-[0-9]* $name
    done
    if [ "$(uname -m)" = x86_64 ]; then sed -i '/m64=/s/lib64/lib/' gcc/config/i386/t-linux64; fi
    sed '/thread_header =/s/@.*@/gthr-posix.h/' -i libgcc/Makefile.in libstdc++-v3/include/Makefile.in
    mkdir build
    cd build
    ../configure --build="$(../config.guess)" --host="$LFS_TGT" --target="$LFS_TGT" --prefix=/usr \
        --with-build-sysroot="$LFS" --enable-default-pie --enable-default-ssp --disable-nls --disable-multilib \
        --disable-libatomic --disable-libgomp --disable-libquadmath --disable-libsanitizer --disable-libssp \
        --disable-libvtv --enable-languages=c,c++ LDFLAGS_FOR_TARGET="-L$PWD/$LFS_TGT/libgcc"
    make
    make DESTDIR="$LFS" install
    ln -sf gcc "$LFS/usr/bin/cc"
}

if [ "${1:-}" = --only ]; then
    if declare -F "build_$2"; then "build_$2"; else build_simple "$2"; fi
    cd "$LFS/sources"
    rm -rf "${LFS:?}/sources/$folder"    # GCC alone takes several GB
    exit 0
fi

mkdir -p "$HOME/logs"
for name in "${packages[@]}"; do
    log=$HOME/logs/$name.log
    if [ -f "$HOME/logs/$name.done" ]; then echo "SKIP    $name"; continue; fi
    echo "BUILD   $name"
    start=$SECONDS
    # A separate process, so that the build stops at its first error
    if ! /bin/bash "$0" --only "$name" > "$log" 2>&1; then
        tail -n 30 "$log" >&2
        echo "FAILED  $name, complete log in $log" >&2
        exit 1
    fi
    touch "$HOME/logs/$name.done"
    echo "OK      $name, $(((SECONDS - start + 59) / 60)) min"
done
