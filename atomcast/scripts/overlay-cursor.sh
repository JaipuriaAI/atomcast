#!/bin/bash
# overlay-cursor.sh — Draw red cursor dot on screenshots
# Usage: overlay-cursor.sh <frames-dir> <annotated-dir> <cursor.jsonl>
# Uses ImageMagick if available, otherwise copies frames unmodified

set -euo pipefail

FRAMES_DIR="$1"
OUT_DIR="$2"
CURSOR_FILE="$3"
mkdir -p "$OUT_DIR"

HAS_MAGICK=false
if command -v magick &>/dev/null; then
    HAS_MAGICK=true
fi

COUNT=0
while IFS= read -r line; do
    FRAME=$(echo "$line" | python3 -c "import json,sys; print(json.load(sys.stdin)['frame'])")
    CURSOR=$(echo "$line" | python3 -c "import json,sys; print(json.load(sys.stdin)['cursor'])")
    FNAME=$(printf "%04d.png" "$FRAME")
    SRC="$FRAMES_DIR/$FNAME"

    if [ ! -f "$SRC" ]; then
        continue
    fi

    X=${CURSOR%,*}
    Y=${CURSOR#*,}

    if $HAS_MAGICK; then
        # Draw red circle at cursor position
        magick "$SRC" \
            -fill "rgba(255,0,0,0.3)" -stroke red -strokewidth 3 \
            -draw "circle $X,$Y $((X+18)),$Y" \
            "$OUT_DIR/$FNAME"
    else
        # No ImageMagick — just copy the raw frame
        cp "$SRC" "$OUT_DIR/$FNAME"
    fi

    COUNT=$((COUNT + 1))
done < "$CURSOR_FILE"

echo "Annotated $COUNT frames (ImageMagick: $HAS_MAGICK)"
