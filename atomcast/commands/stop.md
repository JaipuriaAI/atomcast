---
name: stop
description: Stop the active atomcast session and generate review artifacts
allowed-tools: Bash(atomcast:*)
---

# /atomcast:stop

Stop the active atomcast recording session and generate review artifacts.

## Steps

### Step 1: Find the active session

Look for the most recent session with a `session.pid` file:

```bash
SESSION_DIR=$(ls -td .atomcast-sessions/*/ 2>/dev/null | head -1)
```

If no session directory exists or no `session.pid` file is found, tell the user there's no active session.

### Step 2: Stop the recording

Read the PID and send SIGTERM:

```bash
PID=$(cat "$SESSION_DIR/session.pid" 2>/dev/null)
if [ -n "$PID" ]; then
    kill -TERM "$PID" 2>/dev/null || true
    sleep 2
    # Force kill if still running
    kill -9 "$PID" 2>/dev/null || true
    rm -f "$SESSION_DIR/session.pid"
fi
```

Also kill any remaining yap dictate processes from this session:

```bash
pkill -f "yap dictate" 2>/dev/null || true
```

### Step 3: Run post-processing

Run the cursor overlay script:

```bash
PLUGIN_DIR=".claude/plugins/atomcast"
bash "$PLUGIN_DIR/scripts/overlay-cursor.sh" "$SESSION_DIR/frames" "$SESSION_DIR/annotated" "$SESSION_DIR/cursor.jsonl"
```

### Step 4: Generate REVIEW.md

```bash
bash "$PLUGIN_DIR/scripts/generate-review.sh" "$SESSION_DIR"
```

### Step 5: Report to user

Tell the user:
- Session stopped
- How many frames were captured
- Session duration
- Path to the session directory
- Run `/atomcast:review` to have Claude analyze the feedback

Show a preview of the transcript (first few lines of `transcript.txt`).
