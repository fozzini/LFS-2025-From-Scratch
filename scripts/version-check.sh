#!/bin/bash
# Checks the host tools against the minimum versions of the LFS book.
# Returns 1 if a tool is missing or too old.
export LC_ALL=C
errors=0

check() { # name, minimum version, command
    local name=$1 min=$2 found
    shift 2
    if ! command -v "$1" >/dev/null; then
        printf 'MISSING  %-10s (>= %s)\n' "$name" "$min"
        errors=$((errors + 1))
        return
    fi
    found=$("$@" 2>&1 | grep -oE '[0-9]+\.[0-9.]*[0-9]+[a-z]*' | head -n1)
    if [ -n "$found" ] && printf '%s\n%s\n' "$min" "$found" | sort -V -C; then
        printf 'OK       %-10s %s\n' "$name" "$found"
    else
        printf 'TOO OLD  %-10s %s (>= %s)\n' "$name" "${found:-unknown}" "$min"
        errors=$((errors + 1))
    fi
}

check_link() { # command, expected program
    if "$1" --version 2>&1 | grep -qi "$2"; then
        printf 'OK       %-10s -> %s\n' "$1" "$2"
    else
        printf 'WRONG    %-10s should run %s\n' "$1" "$2"
        errors=$((errors + 1))
    fi
}

check Bash      3.2     bash --version
check Binutils  2.13.1  ld --version
check Bison     2.7     bison --version
check Coreutils 8.1     sort --version
check Diffutils 2.8.1   diff --version
check Findutils 4.2.31  find --version
check Gawk      4.0.1   gawk --version
check GCC       5.4     gcc --version
check G++       5.4     g++ --version
check Grep      2.5.1a  grep --version
check Gzip      1.3.12  gzip --version
check M4        1.4.10  m4 --version
check Make      4.0     make --version
check Patch     2.5.4   patch --version
check Perl      5.8.8   perl -V:version
check Python    3.4     python3 --version
check Sed       4.1.5   sed --version
check Tar       1.22    tar --version
check Texinfo   5.0     texi2any --version
check Xz        5.0.0   xz --version
check Kernel    5.4     uname -r

check_link sh   bash
check_link awk  "GNU Awk"
check_link yacc bison

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if echo 'int main(){}' | g++ -x c++ - -o "$tmp/a.out" 2>/dev/null; then
    echo 'OK       g++ compiles'
else
    echo 'FAILED   g++ does not compile'
    errors=$((errors + 1))
fi

echo "CPU cores: $(nproc)"
echo "Errors: $errors"
[ "$errors" -eq 0 ]
