#!/bin/sh

# NAGISA V4 evaluation files: nn.bin (172 MB) + progress.bin + eval_options.txt.
#
# They are not committed to this repository because nn.bin exceeds GitHub's 100 MB
# per-file limit, so they are downloaded once into eval/ instead. The engine reads
# them from EvalDir (see src/engine.ts), so all three just have to sit together.

set -e

cd "$(dirname "$0")/.."

if [ -f eval/nn.bin ] && [ -f eval/progress.bin ]; then
    echo "- NAGISA V4 evaluation files already present, skipping."
    exit 0
fi

echo "- Getting NAGISA V4 evaluation files..."

ARCHIVE="nagisa_v4.tar.gz"
URL="https://github.com/keinoda/YaneuraOu/releases/download/nagisa-v4/NAGISA_V4-Linux-AVX2.tar.gz"
DIR="NAGISA_V4-Linux-AVX2"

curl -L -o "$ARCHIVE" "$URL"
tar xzf "$ARCHIVE"

mkdir -p eval
cp "$DIR/eval/nn.bin" eval/nn.bin
cp "$DIR/eval/progress.bin" eval/progress.bin
cp "$DIR/eval/eval_options.txt" eval/eval_options.txt

rm -rf "$ARCHIVE" "$DIR"

echo "- Done!"
