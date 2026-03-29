#!/bin/bash
# generate-review.sh — Generate REVIEW.md summary for an atomcast session
# Usage: generate-review.sh <session-dir>

set -euo pipefail

SESSION_DIR="$1"

# Count frames
FRAME_COUNT=$(ls "$SESSION_DIR/frames/"*.png 2>/dev/null | wc -l | tr -d ' ')

# Read session metadata
DURATION="unknown"
START="unknown"
if [ -f "$SESSION_DIR/session-meta.json" ]; then
    DURATION=$(python3 -c "import json; d=json.load(open('$SESSION_DIR/session-meta.json')); print(d.get('duration','?'))")
    START=$(python3 -c "import json; d=json.load(open('$SESSION_DIR/session-meta.json')); print(d.get('start','?'))")
fi

# Get transcript preview (first 500 chars)
TRANSCRIPT_PREVIEW=""
if [ -f "$SESSION_DIR/transcript.txt" ]; then
    TRANSCRIPT_PREVIEW=$(head -c 500 "$SESSION_DIR/transcript.txt")
fi

# Check if annotated frames exist
HAS_ANNOTATED="No"
if [ -d "$SESSION_DIR/annotated" ] && [ "$(ls "$SESSION_DIR/annotated/"*.png 2>/dev/null | wc -l)" -gt 0 ]; then
    HAS_ANNOTATED="Yes"
fi

cat > "$SESSION_DIR/REVIEW.md" << EOF
# Atomcast Session Review

**Started:** $START
**Duration:** ${DURATION}s
**Frames captured:** $FRAME_COUNT (every 2 seconds)
**Cursor overlay:** $HAS_ANNOTATED
**Session path:** $SESSION_DIR

## Transcript Preview

\`\`\`
$TRANSCRIPT_PREVIEW
\`\`\`

## Files

- \`frames/\` — Raw screenshots with native cursor
- \`annotated/\` — Screenshots with red cursor dot overlay
- \`transcript.txt\` — Plain text voice transcript
- \`transcript.jsonl\` — Timestamped JSON transcript
- \`cursor.jsonl\` — Cursor x,y position per frame
- \`session-meta.json\` — Session metadata

## How to Review

Run \`/atomcast:review\` to have Claude analyze this session:
- Read the transcript to understand what you said
- Look at annotated frames to see what you pointed at
- Correlate timestamps to understand "when you said X, you were looking at Y"
- Cross-reference against source files to suggest fixes
EOF

echo "REVIEW.md generated at $SESSION_DIR/REVIEW.md"
