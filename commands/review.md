---
name: review
description: Review a completed atomcast session — reads frames + transcript, correlates feedback, suggests fixes
allowed-tools: Read, Bash(ls:*), Bash(cat:*), Bash(python3:*)
---

# /atomcast:review

Analyze a completed atomcast session. Read the user's voice transcript, look at their annotated screenshots, and correlate what they said with what they were looking at.

## Input

The user may provide a session path, or default to the most recent session:
- Explicit: `/atomcast:review .atomcast-sessions/2026-03-29_14-30-00_review/`
- Default: use the most recent directory in `.atomcast-sessions/`

## Steps

### Step 1: Find the session

```bash
SESSION_DIR="${1:-$(ls -td .atomcast-sessions/*/ 2>/dev/null | head -1)}"
```

Verify the session exists and has the expected files (frames/, transcript.txt or transcript.jsonl, cursor.jsonl).

### Step 2: Read the REVIEW.md

Read `$SESSION_DIR/REVIEW.md` for session metadata (duration, frame count).

### Step 3: Read the full transcript

Read `$SESSION_DIR/transcript.txt` for the complete voice transcript. This is what the user said while reviewing.

### Step 4: Read cursor data

Read `$SESSION_DIR/cursor.jsonl` to understand where the cursor was at each frame.

### Step 5: Sample and read key frames

Do NOT read every frame — that would be too many images. Instead:

1. Read the transcript and identify moments where the user makes a comment (mentions something specific)
2. Find the frame(s) closest to those timestamps using `cursor.jsonl` timestamps
3. Read those specific annotated frames from `$SESSION_DIR/annotated/` (or `$SESSION_DIR/frames/` if annotated don't exist)
4. Limit to ~10-15 frames maximum

If the session is short (< 20 frames), read every 3rd frame.

### Step 6: Correlate and analyze

For each comment the user made:
1. What did they say? (transcript)
2. What were they looking at? (frame screenshot)
3. Where was their cursor pointing? (cursor dot on annotated frame)

Build a structured list of findings:
- Issue description (from voice)
- Visual evidence (from frame)
- Location on screen (from cursor position)

### Step 7: Cross-reference source files (if applicable)

If the user was reviewing a Rehearsal course:
1. Try to identify the course slug from the transcript or visible screen titles
2. Find the corresponding JSON in `courses/JSONS/`
3. Compare what's rendered on screen against what the JSON says
4. Note any discrepancies

### Step 8: Present findings

Present a structured audit report:

```
## Atomcast Review: [session description]

### Finding 1: [issue summary]
- **What you said:** "[transcript excerpt]"
- **What I see:** [description of the frame at that moment]
- **Where you pointed:** [cursor position context]
- **Source:** [relevant JSON/MD file if identified]
- **Suggested fix:** [specific fix or next step]

### Finding 2: ...
```

After presenting, ask the user if they want you to fix any of the identified issues.
