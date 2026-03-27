# Granola Toolkit

Automatically back up your [Granola](https://granola.ai) meeting transcripts to local markdown files. No OAuth, no API tokens, no re-authentication headaches.

## How It Works

Granola stores meeting data in a local cache on your Mac. This toolkit reads that cache and writes clean markdown files -- one per meeting -- organized by year and month.

```
Granola app records meeting -> local cache updated -> backup script reads cache -> markdown files
```

## What You Get

Each meeting becomes a markdown file with:
- YAML frontmatter (title, date, participants, duration, tags)
- Full transcript
- AI-generated notes (if available)
- AI chat history (if available)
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

Edit `config.yaml` (created on first run):

```yaml
output_dir: ~/granola-meetings          # Where to save meeting files
work_domains: []                         # Email domains for work classification (optional)
personal_dir: null                       # Separate folder for personal meetings (optional)
timezone: America/New_York              # Your timezone
```

### Work/Personal Classification

If you set `work_domains`, meetings with participants from those email domains go to `output_dir`, and everything else goes to `personal_dir` (if set) or `output_dir`.

```yaml
work_domains: ["acme.com", "bigcorp.io"]
personal_dir: ~/granola-meetings/personal
```

If you don't set `work_domains`, all meetings go to one folder. Most people don't need classification.

## Recommended: Obsidian Integration

These markdown files work great as an [Obsidian](https://obsidian.md) vault. Point Obsidian at your output directory and you get:
- Full-text search across all meetings
- Backlinks between meetings mentioning the same topics
- Calendar view of meetings
- Dataview queries for meeting analytics

## Requirements

- macOS (reads Granola's local cache at `~/Library/Application Support/Granola/`)
- Python 3.10+
- Granola desktop app installed and running

No additional Python packages are required. The script uses only the standard library. If you have PyYAML installed, it will use it for config parsing; otherwise it falls back to simple line parsing.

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
- Check logs: `cat /path/to/granola-toolkit/backup.log`
- Ensure `/bin/bash` has Full Disk Access

**No new files after backup**
- Files are only created for meetings not already backed up (idempotent)
- Run with `--dry-run` to see what would be saved

## License

MIT
