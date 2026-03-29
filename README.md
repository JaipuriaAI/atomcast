# Atomcast

**Give visual + voice feedback to Claude Code.** Browse a website, point with your cursor, talk about what's wrong — Claude sees the screen, hears your words, and fixes the issues.

Atomcast is a Claude Code plugin that captures your screen, voice, and cursor position simultaneously, creating a multimodal feedback session that Claude can analyze to understand exactly what you're pointing at and talking about.

## How it works

1. **Start** a session — Atomcast begins recording your screen (every 2s), your voice (real-time transcription), and your cursor position
2. **Browse and talk** — navigate a website or app, point at issues, describe what's wrong in natural language
3. **Stop** the session — Atomcast generates annotated screenshots with cursor overlays
4. **Review** — Claude reads the transcript, looks at your screenshots, correlates "what you said" with "what you pointed at", and suggests fixes

## Requirements

- **macOS Tahoe 26+** (uses `screencapture` and Apple Speech framework)
- **[yap](https://github.com/tsonglew/yap)** — local real-time speech-to-text CLI (`brew install yap`)
- **[cliclick](https://github.com/BlueM/cliclick)** — cursor position tracking (`brew install cliclick`)
- **ImageMagick** (optional) — for cursor dot overlay on screenshots (`brew install imagemagick`)

```bash
brew install yap cliclick imagemagick
```

## Installation

### 1. Add the marketplace to Claude Code settings

Open your Claude Code settings file:

```bash
# macOS / Linux
code ~/.claude/settings.json
# or edit directly
nano ~/.claude/settings.json
```

Add the `atomcast` marketplace URL to `extraKnownMarketplaces`:

```json
{
  "extraKnownMarketplaces": [
    "https://github.com/JaipuriaAI/atomcast"
  ]
}
```

If you already have other marketplaces listed, just append this URL to the array.

### 2. Install the plugin

Open Claude Code and run:

```
/install-plugin atomcast
```

Or install via the CLI:

```bash
claude install-plugin atomcast
```

### 3. Restart Claude Code

Start a new Claude Code session. The `/atomcast:start`, `/atomcast:stop`, and `/atomcast:review` commands should now be available.

### 4. Grant permissions (first time only)

On first use, macOS will ask for:
- **Microphone access** for your terminal app (Terminal / iTerm / Warp) — needed for voice capture via `yap`
- **Screen Recording access** for your terminal app — needed for `screencapture`

Go to **System Settings > Privacy & Security** to grant these if prompted.

## Commands

| Command | Description |
|---------|-------------|
| `/atomcast:start` | Start a feedback session — captures screen + voice + cursor |
| `/atomcast:stop` | Stop the active session and generate review artifacts |
| `/atomcast:review` | Analyze a completed session — correlate transcript with screenshots |

## Session output

Each session creates a directory under `.atomcast-sessions/` with:

```
.atomcast-sessions/2026-03-29_14-30-00_review/
  frames/         # Raw screenshots (one every 2 seconds)
  annotated/      # Screenshots with red cursor dot overlay
  transcript.txt  # Plain text voice transcript
  transcript.jsonl # Timestamped JSON transcript
  cursor.jsonl    # Cursor x,y position per frame
  session-meta.json # Duration, frame count, start time
  REVIEW.md       # Session summary
```

`.atomcast-sessions/` is automatically added to `.gitignore`.

## Example workflow

```
You:    /atomcast:start
Claude: Recording started. Browse your site, point at issues, and talk naturally.
        Run /atomcast:stop when done.

        [You browse rehearsal.app, hover over a broken card, say
         "This card title is cut off and the image is missing"]

You:    /atomcast:stop
Claude: Session stopped. 45 frames captured over 90 seconds.

You:    /atomcast:review
Claude: ## Finding 1: Card title truncation
        - **What you said:** "This card title is cut off"
        - **What I see:** The card at 640,380 shows "Introduction to Str..." truncated
        - **Suggested fix:** Increase max-width on .card-title or add text-wrap

        ## Finding 2: Missing hero image
        - **What you said:** "the image is missing"
        - **What I see:** Empty space where visual-3.png should render
        - **Source:** courses/JSONS/strategy-sprint.json, screen 4
        - **Suggested fix:** Check media.src path — file may not exist at expected path
```

## Plugin structure

```
atomcast/                          # Marketplace root
  .claude-plugin/
    marketplace.json               # Marketplace metadata
  atomcast/                        # Plugin directory
    .claude-plugin/
      plugin.json                  # Plugin metadata + command definitions
    commands/
      start.md                     # /atomcast:start command
      stop.md                      # /atomcast:stop command
      review.md                    # /atomcast:review command
    scripts/
      atomcast-session.sh          # Background coordinator (screen + voice + cursor)
      overlay-cursor.sh            # Red dot cursor overlay via ImageMagick
      generate-review.sh           # REVIEW.md summary generator
```

## License

MIT
