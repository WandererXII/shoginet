#!/bin/sh

set -e

# The source build passes its extracted eval directory as an absolute path.
SOURCE=${1:-}
cd "$(dirname "$0")/.."

# Check the expected sizes so an old or partial net does not count as installed.
has_nagisa_eval() {
    [ -f "$1/nn.bin" ] && [ -f "$1/progress.bin" ] && [ -s "$1/eval_options.txt" ] &&
        [ "$(wc -c < "$1/nn.bin")" -eq 180556853 ] &&
        [ "$(wc -c < "$1/progress.bin")" -eq 1003104 ]
}

if [ -z "$SOURCE" ] && has_nagisa_eval eval; then
    echo "- NAGISA V4 evaluation files already present, skipping."
    exit 0
fi

mkdir -p eval
WORK=$(mktemp -d eval/.nagisa-eval.XXXXXX)
trap 'rm -rf "$WORK"' 0
trap 'exit 1' HUP INT TERM

if [ -n "$SOURCE" ]; then
    cp "$SOURCE/nn.bin" "$SOURCE/progress.bin" "$SOURCE/eval_options.txt" "$WORK"
    SOURCE="$WORK"
else
    echo "- Getting NAGISA V4 evaluation files..."
    URL="https://github.com/keinoda/YaneuraOu/releases/download/nagisa-v4/NAGISA_V4-Linux-AVX2.tar.gz"
    DIR="NAGISA_V4-Linux-AVX2/eval"
    curl -fL -o "$WORK/eval.tar.gz" "$URL"
    tar -xzf "$WORK/eval.tar.gz" -C "$WORK" \
      "$DIR/nn.bin" "$DIR/progress.bin" "$DIR/eval_options.txt"
    SOURCE="$WORK/$DIR"
fi

if ! has_nagisa_eval "$SOURCE"; then
    echo "- Missing or unexpected NAGISA V4 evaluation files in $SOURCE." >&2
    exit 1
fi

echo "- Installing NAGISA V4 evaluation files..."
for FILE in nn.bin progress.bin eval_options.txt; do
    if [ -d "eval/$FILE" ]; then
        echo "- eval/$FILE is a directory; move it aside before installing." >&2
        exit 1
    fi
done

for FILE in nn.bin progress.bin eval_options.txt; do
    mv -f "$SOURCE/$FILE" "eval/$FILE"
done

echo "- Done!"
