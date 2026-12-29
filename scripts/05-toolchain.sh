#!/bin/bash
# Step 3b: builds the cross-toolchain (LFS 12.4, chapter 5) as the lfs user.
# Usage: sudo ./05-toolchain.sh     After a failure, run it again: finished packages are skipped.
set -euo pipefail
LFS=${LFS:-/mnt/lfs}
JOBS=${JOBS:-$(nproc)}
packages=(binutils gcc headers glibc libstdcxx)

if [ "$(id -u)" -eq 0 ]; then
    if [ ! -f "$LFS/sources/md5sums" ]; then echo "Run 04-prepare.sh first." >&2; exit 1; fi
    # Run again as lfs, from a place it can read, with an empty environment: nothing leaks from Ubuntu
    install -m 755 "$0" "$LFS/sources/05-toolchain.sh"
    cd "$LFS/sources"
    exec setpriv --reuid=lfs --regid=lfs --clear-groups \
        env -i HOME=/home/lfs TERM="${TERM:-dumb}" LFS="$LFS" JOBS="$JOBS" /bin/bash ./05-toolchain.sh
fi
if [ "$(id -un)" != lfs ]; then echo "Run with sudo." >&2; exit 1; fi

set +h      # do not remember where programs are: the new tools must be used at once
umask 022
LFS_TGT=$(uname -m)-lfs-linux-gnu
export LFS LFS_TGT LC_ALL=POSIX MAKEFLAGS=-j$JOBS
export PATH=$LFS/tools/bin:/usr/bin CONFIG_SITE=$LFS/usr/share/config.site

unpack() { # archive prefix: unpacks it in a clean folder and enters it
    local archive folder
    archive=$(find "$LFS/sources" -maxdepth 1 -name "$1-[0-9]*.tar.*" -print -quit)
    folder=$(basename "${archive%.tar.*}")
    rm -rf "${LFS:?}/sources/$folder"
    tar -xf "$archive" -C "$LFS/sources"
    cd "$LFS/sources/$folder"
}

build_binutils() {
    unpack binutils
    mkdir build
    cd build
    ../configure --prefix="$LFS/tools" --with-sysroot="$LFS" --target="$LFS_TGT" --disable-nls \
        --enable-gprofng=no --disable-werror --enable-new-dtags --enable-default-hash-style=gnu
    make
    make install
}

build_gcc() {
    local name
    unpack gcc
    for name in mpfr gmp mpc; do
        tar -xf ../$name-[0-9]*.tar.*
        mv $name-[0-9]* $name
    done
    if [ "$(uname -m)" = x86_64 ]; then sed -i '/m64=/s/lib64/lib/' gcc/config/i386/t-linux64; fi
    mkdir build
    cd build
    ../configure --target="$LFS_TGT" --prefix="$LFS/tools" --with-glibc-version=2.42 --with-sysroot="$LFS" \
        --with-newlib --without-headers --enable-default-pie --enable-default-ssp --disable-nls --disable-shared \
        --disable-multilib --disable-threads --disable-libatomic --disable-libgomp --disable-libquadmath \
        --disable-libssp --disable-libvtv --disable-libstdcxx --enable-languages=c,c++
    make
    make install
    cd ..
    cat gcc/limitx.h gcc/glimits.h gcc/limity.h \
        > "$(dirname "$("$LFS_TGT-gcc" -print-libgcc-file-name)")/include/limits.h"
}

build_headers() { # what the kernel offers to glibc
    unpack linux
    make mrproper
    make headers
    find usr/include -type f ! -name '*.h' -delete
    cp -r usr/include "$LFS/usr"
}

build_glibc() {
    unpack glibc
    if [ "$(uname -m)" = x86_64 ]; then
        ln -sf ../lib/ld-linux-x86-64.so.2 "$LFS/lib64"
        ln -sf ../lib/ld-linux-x86-64.so.2 "$LFS/lib64/ld-lsb-x86-64.so.3"
    fi
    patch -Np1 -i ../glibc-2.42-fhs-1.patch
    mkdir build
    cd build
    echo "rootsbindir=/usr/sbin" > configparms
    ../configure --prefix=/usr --host="$LFS_TGT" --build="$(../scripts/config.guess)" --disable-nscd \
        libc_cv_slibdir=/usr/lib --enable-kernel=5.4
    make || make -j1    # the book warns that a parallel build can fail
    make DESTDIR="$LFS" install
    sed '/RTLDLIST=/s@/usr@@g' -i "$LFS/usr/bin/ldd"
}

build_libstdcxx() {
    unpack gcc
    mkdir build
    cd build
    ../libstdc++-v3/configure --host="$LFS_TGT" --build="$(../config.guess)" --prefix=/usr --disable-multilib \
        --disable-nls --disable-libstdcxx-pch --with-gxx-include-dir="/tools/$LFS_TGT/include/c++/15.2.0"
    make
    make DESTDIR="$LFS" install
    rm -f "$LFS"/usr/lib/lib{stdc++{,exp,fs},supc++}.la
}

if [ "${1:-}" = --only ]; then
    "build_$2"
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

# The compiler must use the new system, not the one of Ubuntu
cd "$HOME"
echo '#include <iostream>
int main() { std::cout << "ok"; }' | "$LFS_TGT-g++" -x c++ - -o test -v -Wl,--verbose > test.log 2>&1
loader=$(readelf -l test | grep -o '/lib[^]]*/ld-[^]]*')
grep -q "attempt to open $LFS/usr/lib/libc.so.6 succeeded" test.log
grep -q "^ $LFS/usr/include" test.log
if grep -E '^ /usr/(local/)?include' test.log; then echo "WRONG   the compiler reads the headers of Ubuntu" >&2; exit 1; fi
echo "Toolchain ready: $("$LFS_TGT-gcc" -dumpfullversion), loader $loader"
rm -f test test.log
