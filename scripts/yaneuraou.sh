#!/bin/sh

# Build from the NAGISA V4 release source: the upstream generator does not
# reproduce the progress-bucket layout used by this evaluation network.

set -e

cd "$(dirname "$0")/.."

TARGET="engines/NAGISA_V4"
URL="https://github.com/keinoda/YaneuraOu/releases/download/nagisa-v4/NAGISA_V4-source-20261030-tournament.tar.gz"

if [ -d "$TARGET" ]; then
    echo "- $TARGET is a directory; move it aside before building." >&2
    exit 1
fi

mkdir -p engines
WORK=$(mktemp -d engines/.nagisa-build.XXXXXX)
trap 'rm -rf "$WORK"' 0
trap 'exit 1' HUP INT TERM

echo "- Getting NAGISA V4 source..."
curl -fL -o "$WORK/source.tar.gz" "$URL"
tar -xzf "$WORK/source.tar.gz" -C "$WORK"
rm "$WORK/source.tar.gz"

echo "- Determining CPU architecture..."

ARCH=SSE42
COMP=g++

if grep -q avx2 /proc/cpuinfo 2>/dev/null || \
   (sysctl -a 2>/dev/null | grep machdep.cpu.leaf7_features | grep -q AVX2); then
  ARCH=AVX2
fi

echo "- Building NAGISA V4 $ARCH ... (patience advised)"

(
    cd "$WORK/NAGISA_V4/source"
    make -j"$(nproc || echo 4)" tournament \
      TARGET_CPU="$ARCH" \
      YANEURAOU_EDITION=YANEURAOU_ENGINE_SFNN_halfkahm2_2304_15_64_progress8 \
      COMPILER="$COMP" \
      PYTHON=python3 \
      ENGINE_NAME=NAGISA_V4 \
      TARGET=../NAGISA_V4 \
      EXTRA_CPPFLAGS="-DHASH_KEY_BITS=128 -DTT_CLUSTER_SIZE=4 -DUSE_LAZY_EVALUATE -DUSE_FINNY_TABLES -DUSE_FINNY_RESET" \
      > /dev/null
)

BIN="$WORK/NAGISA_V4/NAGISA_V4"
if [ ! -x "$BIN" ]; then
    echo "- NAGISA V4 build did not produce an executable." >&2
    exit 1
fi

sh scripts/eval.sh "$PWD/$WORK/NAGISA_V4/eval"
mv -f "$BIN" "$TARGET"

echo "- Done!"
