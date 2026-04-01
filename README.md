# Granola Toolkit

Automatically back up your [Granola](https://granola.ai) meeting transcripts to local markdown files. No OAuth, no API tokens, no re-authentication headaches.

## How It Works

Granola stores meeting data in a local cache on your Mac. This toolkit reads that cache and writes clean markdown files -- one per meeting -- organized by year and month.

```
Granola app records meeting -> local cache updated -> backup script reads cache -> markdown files
```

## What You Get

Each meeting produces up to three markdown files:

- **Transcript** -- full meeting transcript with speaker attribution
- **Notes** -- AI-generated meeting notes (from Granola's note panels or inline markdown)
- **Chat** -- AI chat conversations you had during the meeting

All files include:
- YAML frontmatter (date, time, participants, tags, granola_id, private flag)
- Cross-links between transcript, notes, and chat for the same meeting
- Organized in `YYYY/MM/` subdirectories

## Quick Start

```bash
git clone https://github.com/roseandgrit/granola-toolkit.git
cd granola-toolkit
./install.sh
```

This will:
1. Create `~/granola-meetings/` (or your custom path)
2. Install a daily backup schedule (runs at 5:30 PM)
3. Run the first backup immediately

## Manual Backup

```bash
python3 backup_transcripts.py
```

Preview what would be saved without writing files:

```bash
python3 backup_transcripts.py --dry-run
```

## Configuration

Copy `config.yaml.example` to `config.yaml` and edit, or let the script create a default on first run:

```yaml
output_dir: ~/granola-meetings          # Where to save meeting files
personal_dir: null                       # Separate folder for personal meetings (optional)
timezone: null                           # Auto-detected if blank
```

Environment variables override config values:
- `GRANOLA_OUTPUT_DIR` -- output directory
- `GRANOLA_TIMEZONE` -- timezone override

No external dependencies required. If you have PyYAML installed, it will use it for config parsing; otherwise it falls back to simple line parsing.

### Work/Personal Classification

You can classify meetings as work or personal using any combination of these methods (all optional):

**Title patterns** -- regex patterns matched against meeting titles (case-insensitive):
```yaml
personal_title_patterns:
  - "therapy"
  - "doctor"
  - "dentist"
  - "family meeting"
```

**Work participants** -- if any participant name matches, the meeting is work:
```yaml
work_participants:
  - "alice"
  - "bob"
```

**Work domains** -- classify by participant email domain:
```yaml
work_domains:
  - "acme.com"
  - "bigcorp.io"
```

**Personal contacts** -- if ALL participants are from this list, it's personal:
```yaml
personal_contacts:
  - "jane doe"
  - "partner name"
```

**Classification precedence:**
1. Title matches `personal_title_patterns` → personal
2. Any participant in `work_participants` → work
3. Any participant email matches `work_domains` → work
4. All participants in `personal_contacts` → personal
5. Default → work

If `personal_dir` is set, personal meetings go there. Otherwise everything goes to `output_dir` regardless of classification. If no classification lists are configured, all meetings default to work.

**Work tag** -- optionally tag all work meetings with your company name:
```yaml
work_tag: "acme"  # adds "acme" tag to work meetings
```

### Granola Cache Versions

The script auto-detects the Granola cache version (v3, v4, etc.) by globbing for `cache-v*.json`. Both the older v3 format (string-encoded JSON with `documentPanels`) and the newer v4 format (dict-based `people`, inline `notes_markdown`, `google_calendar_event` fallback) are supported.

## Status Tracking

After each run, the script writes a status file to `~/.granola-backup-status.json`:

```json
{
  "last_run": "2025-01-15T22:30:00+00:00",
  "success": true,
  "saved_count": 3,
  "last_saved": "2025-01-15T22:30:00+00:00"
}
```

This is useful for integrating with other tools (e.g. checking backup health from a session hook, monitoring script, or status bar widget).

## Output Structure

```
~/granola-meetings/
  2025/
    01/
      2025-01-15_1400_Weekly_Team_Sync.md          # transcript
      2025-01-15-weekly-team-sync-notes.md          # notes
      2025-01-15-weekly-team-sync-chat.md           # chat
    02/
      ...
```

Each file includes cross-links in a `## Related` section at the bottom:

```markdown
---

## Related

- [[2025-01-15_1400_Weekly_Team_Sync|Transcript]]
- [[2025-01-15-weekly-team-sync-chat|Chat]]
```

## Recommended: Obsidian Integration

These markdown files work great as an [Obsidian](https://obsidian.md) vault. Point Obsidian at your output directory and you get:
- Full-text search across all meetings
- Backlinks between meetings mentioning the same topics
- Calendar view of meetings
- Dataview queries for meeting analytics
- Participant backlinks via `[[Name]]` syntax in frontmatter

## Requirements

- macOS (reads Granola's local cache at `~/Library/Application Support/Granola/`)
- Python 3.10+
- Granola desktop app installed and running

No additional Python packages are required. The script uses only the standard library. PyYAML is optional (improves config parsing for lists/arrays).

## Claude Code Integration

If you use [Claude Code](https://docs.anthropic.com/en/docs/claude-code), you can auto-backup on session start by adding a hook to `.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "type": "command",
        "command": "python3 /path/to/granola-toolkit/backup_transcripts.py"
      }
    ]
  }
}
```

## How the LaunchAgent Works

The installer creates a macOS LaunchAgent that runs the backup daily at 5:30 PM. The plist lives at `~/Library/LaunchAgents/com.granola.backup.plist`.

To change the schedule, edit the `StartCalendarInterval` in the plist and reload:

```bash
launchctl unload ~/Library/LaunchAgents/com.granola.backup.plist
launchctl load ~/Library/LaunchAgents/com.granola.backup.plist
```

**Important:** `/bin/bash` needs Full Disk Access in System Settings > Privacy & Security for the LaunchAgent to read the Granola cache.

## Troubleshooting

**"Cache file not found"**
- Make sure Granola is installed and has been used for at least one meeting
- The cache lives at `~/Library/Application Support/Granola/cache-v*.json`

**LaunchAgent not running**
- Check: `launchctl list | grep granola`
- Ensure `/bin/bash` has Full Disk Access

**No new files after backup**
- Files are only created for meetings not already backed up (idempotent)
- Run with `--dry-run` to see what would be saved
- The script checks both flat (legacy) and `YYYY/MM/` subdirectory locations

**Notes or chat files missing**
- Not all meetings have AI notes or chat history
- Notes require Granola to have generated them during/after the meeting
- Chat is only saved if you used Granola's AI chat during the meeting

## License

MIT
