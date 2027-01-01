#!/usr/bin/env bash
# Downloads Magic Lantern at the exact base commit, applies the patch and builds the card files.
# Debian/Ubuntu: sudo apt install git make zip gcc gcc-arm-none-eabi libnewlib-arm-none-eabi python3 python3-docutils
set -euo pipefail
VERSION=${1:-4.3}   # 4.1, 4.2 or 4.3
cd "$(dirname "$0")"
COMMIT=142472e95054d73640f50789ac0fd66325499d82
DIR=magiclantern_simplified
if [ -e "$DIR" ]; then echo "$DIR already exists: delete it first" >&2; exit 1; fi
git init -q "$DIR"
git -C "$DIR" remote add origin https://github.com/reticulatedpines/magiclantern_simplified.git
git -C "$DIR" fetch -q --depth 1 origin "$COMMIT"
git -C "$DIR" -c advice.detachedHead=false checkout -q FETCH_HEAD
git -C "$DIR" config core.abbrev 9   # the commit id is stored inside autoexec.bin
git -C "$DIR" apply --whitespace=nowarn "../patches/magiclantern-2000D-1.2.1-long-recording-v$VERSION.patch"
# CONFIG_QEMU=n always: an emulator build must never run on a real camera
make -C "$DIR/platform/2000D.121" CONFIG_QEMU=n -j"$(nproc)"
echo "Result: $DIR/platform/2000D.121/build/magiclantern.zip"
