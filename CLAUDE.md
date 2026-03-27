# Granola Toolkit

Python script that backs up Granola meeting transcripts from local cache to markdown files.

## What This Is
- `backup_transcripts.py` -- main script, reads Granola cache, writes markdown
- `install.sh` -- sets up LaunchAgent for daily backups
- `run_backup.sh` -- shell wrapper for launchd execution
- `com.granola.backup.plist` -- LaunchAgent template (paths replaced by install.sh)

## Key Paths
- Granola cache: `~/Library/Application Support/Granola/cache-v*.json`
- Default output: `~/granola-meetings/YYYY/MM/`
- Config: `./config.yaml` (created on first run)
- Status: `~/.granola-backup-status.json` (written after each run)

## Running
```bash
python3 backup_transcripts.py           # Manual backup
python3 backup_transcripts.py --dry-run # Preview without writing
```

## Architecture
1. `_find_granola_cache()` -- finds the latest cache-v*.json file
2. `load_granola_cache()` -- parses the cache (handles v3 string-encoded and v4 dict formats)
3. `parse_meetings()` / `parse_transcripts()` / `parse_notes()` / `parse_chat_history()` -- extract data
4. `classify_meeting()` -- optional work/personal split by email domain
5. `save_*_to_file()` -- write markdown with frontmatter, idempotent (skips existing files)

## Configuration
- `config.yaml` for persistent settings
- `GRANOLA_OUTPUT_DIR` and `GRANOLA_TIMEZONE` env vars override config
- No external dependencies required (PyYAML optional)
