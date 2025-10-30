#!/bin/bash
set -e
echo "Checking tool versions..."
bash --version | head -n1
gcc --version | head -n1
g++ --version | head -n1
ld --version | head -n1
make --version | head -n1
tar --version | head -n1
bison --version | head -n1
gawk --version | head -n1
texinfo --version | head -n1
xz --version | head -n1
