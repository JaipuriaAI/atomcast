#!/bin/bash
# atomcast-session.sh — Coordinator script for screen + voice + cursor capture
# Usage: atomcast-session.sh <session-dir>
# Captures: screencapture loop (2s) + yap dictate (real-time) + cursor position
# Stop: send SIGTERM to this script's process group

set -euo pipefail

SESSION_DIR="$1"
FRAMES_DIR="$SESSION_DIR/frames"
mkdir -p "$FRAMES_DIR"

# Write PID file for clean shutdown
echo $$ > "$SESSION_DIR/session.pid"

# Trap SIGTERM to clean up child processes
cleanup() {
    echo "Stopping atomcast session..."
    kill $YAP_PID 2>/dev/null || true
    wait $YAP_PID 2>/dev/null || true
    rm -f "$SESSION_DIR/session.pid"
    echo "Session stopped. Frames: $((FRAME - 1)), Duration: $(($(date +%s) - START_TIME))s"
    exit 0
}
trap cleanup SIGTERM SIGINT

START_TIME=$(date +%s)

# Start yap dictate with JSON timestamps in background
yap dictate --json --word-timestamps > "$SESSION_DIR/transcript.jsonl" 2>/dev/null &
YAP_PID=$!

# Also capture plain text version via a second yap instance
yap dictate > "$SESSION_DIR/transcript.txt" 2>/dev/null &
YAP_TXT_PID=$!

# Update cleanup to kill both yap processes
cleanup() {
    echo "Stopping atomcast session..."
    kill $YAP_PID $YAP_TXT_PID 2>/dev/null || true
    wait $YAP_PID $YAP_TXT_PID 2>/dev/null || true
    rm -f "$SESSION_DIR/session.pid"
    DURATION=$(($(date +%s) - START_TIME))
    echo "{\"frames\":$((FRAME - 1)),\"duration\":$DURATION,\"start\":\"$(date -r $START_TIME -u +%Y-%m-%dT%H:%M:%SZ)\"}" > "$SESSION_DIR/session-meta.json"
    exit 0
}
trap cleanup SIGTERM SIGINT

# Frame counter
FRAME=1

echo "Atomcast recording started. Press Ctrl+C or send SIGTERM to stop."

# Capture loop
while true; do
    FNAME=$(printf "%04d" $FRAME)
    TS=$(date -u +%H:%M:%S)

    # Capture full screen with cursor, silently
    screencapture -C -x "$FRAMES_DIR/${FNAME}.png" 2>/dev/null

    # Record cursor position via cliclick
    CURSOR=$(cliclick p 2>/dev/null | tail -1 || echo "0,0")

    # Write cursor data as JSONL
    echo "{\"frame\":$FRAME,\"cursor\":\"$CURSOR\",\"ts\":\"$TS\"}" >> "$SESSION_DIR/cursor.jsonl"

    FRAME=$((FRAME + 1))
    sleep 2
done
