---
name: start
description: Start an atomcast feedback session — captures screen + voice + cursor position
allowed-tools: Bash(atomcast:*)
---

# /atomcast:start

Start a visual + voice feedback recording session.

## Prerequisites

Check that dependencies are available:
```bash
which yap && which cliclick && which screencapture
```

If any are missing:
- `yap`: `brew install yap` (requires macOS Tahoe 26+)
- `cliclick`: `brew install cliclick`
- `screencapture`: built-in (macOS)

## Steps

### Step 1: Create session directory

Generate a session slug from the current timestamp and optional description.

```bash
DESCRIPTION="${1:-review}"
SLUG=$(date +%Y-%m-%d_%H-%M-%S)_${DESCRIPTION// /-}
SESSION_DIR=".atomcast-sessions/$SLUG"
mkdir -p "$SESSION_DIR"
```

### Step 2: Add .atomcast-sessions to .gitignore

Check if `.atomcast-sessions/` is already in `.gitignore`. If not, add it.

### Step 3: Launch the coordinator script

Run the session script in the background:

```bash
PLUGIN_DIR=".claude/plugins/atomcast"
nohup bash "$PLUGIN_DIR/scripts/atomcast-session.sh" "$SESSION_DIR" > "$SESSION_DIR/session.log" 2>&1 &
echo $! > "$SESSION_DIR/session.pid"
```

### Step 4: Confirm to user

Tell the user:
- Session is recording
- They should browse, point with cursor, and talk naturally
- When done, run `/atomcast:stop`
- The session directory path

**Important:** The user needs to grant microphone permission to their terminal app (Terminal/iTerm/Warp) in System Settings > Privacy & Security > Microphone if yap hasn't been used before.

Also remind them to grant Screen Recording permission to their terminal app if screencapture fails.
