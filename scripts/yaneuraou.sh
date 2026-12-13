#!/bin/sh

# NAGISA V4 (YaneuraOu 9.80 based) — the strongest free shogi engine at the time of writing.
# https://github.com/keinoda/YaneuraOu/releases/tag/nagisa-v4
#
# The release ships a source archive that corresponds to the published binaries, and the
# engine has to be built from it: the net uses a progress-bucket arrangement that the
# upstream architecture generator does not reproduce.

set -e

echo "- Getting NAGISA V4 source..."

cd engines

SRC_ARCHIVE="nagisa_v4_source.tar.gz"
SRC_URL="https://github.com/keinoda/YaneuraOu/releases/download/nagisa-v4/NAGISA_V4-source-20261030-tournament.tar.gz"

if [ -d NAGISA_V4/source ]; then
    cd NAGISA_V4/source
    make clean > /dev/null
else
    curl -L -o "$SRC_ARCHIVE" "$SRC_URL"
    tar xzf "$SRC_ARCHIVE"
    rm -f "$SRC_ARCHIVE"
    cd NAGISA_V4/source
fi

echo "- Determining CPU architecture..."

ARCH=SSE42
COMP=g++

if grep -q avx2 /proc/cpuinfo 2>/dev/null || \
   (sysctl -a 2>/dev/null | grep machdep.cpu.leaf7_features | grep -q AVX2); then
  ARCH=AVX2
fi

echo "- Building NAGISA V4 $ARCH ... (patience advised)"

make -j$(nproc || echo 4) tournament \
  TARGET_CPU=$ARCH \
  YANEURAOU_EDITION=YANEURAOU_ENGINE_SFNN_halfkahm2_2304_15_64_progress8 \
  COMPILER=$COMP \
  PYTHON=python3 \
  ENGINE_NAME=NAGISA_V4 \
  TARGET=../../NAGISA_V4 \
  EXTRA_CPPFLAGS="-DHASH_KEY_BITS=128 -DTT_CLUSTER_SIZE=4 -DUSE_LAZY_EVALUATE -DUSE_FINNY_TABLES -DUSE_FINNY_RESET" \
  > /dev/null

echo "- Done!"
