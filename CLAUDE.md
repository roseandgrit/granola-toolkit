# Granola Toolkit

Python script that backs up Granola meeting transcripts from local cache to markdown files.

## What This Is
- `backup_transcripts.py` -- main script, reads Granola cache, writes markdown
- `config.yaml.example` -- full config template with all options documented
- `install.sh` -- sets up LaunchAgent for daily backups
- `run_backup.sh` -- shell wrapper for launchd execution
- `com.granola.backup.plist` -- LaunchAgent template (paths replaced by install.sh)

## Key Paths
- Granola cache: `~/Library/Application Support/Granola/cache-v*.json` (auto-detected)
- Default output: `~/granola-meetings/YYYY/MM/`
- Config: `./config.yaml` (created on first run if missing)
- Status: `~/.granola-backup-status.json` (written after each run)

## Running
```bash
python3 backup_transcripts.py           # Manual backup
python3 backup_transcripts.py --dry-run # Preview without writing
```

## Architecture
1. `_find_granola_cache()` -- finds the latest cache-v*.json file via glob
2. `load_granola_cache()` -- parses the cache (handles v3 string-encoded and v4 dict formats)
3. `parse_meetings()` -- extracts metadata, handles v3 list and v4 dict `people`, google_calendar_event fallback
4. `parse_transcripts()` -- extracts transcript text and speakers
5. `parse_notes()` -- extracts v3 documentPanels + v4 notes_markdown
6. `parse_chat_history()` -- extracts AI chat from meetingChatHistory
7. `classify_meeting()` -- work/personal split by title patterns, participant names, email domains, contacts
8. `generate_tags()` -- keyword-based tags with classification-aware work_tag support
9. `save_*_to_file()` -- write markdown with frontmatter + cross-links, idempotent (skips existing files)
10. `write_status()` / `_read_status()` -- JSON status tracking for external tools

## Configuration
- `config.yaml` for persistent settings (see `config.yaml.example` for all options)
- `GRANOLA_OUTPUT_DIR` and `GRANOLA_TIMEZONE` env vars override config
- Classification: `personal_title_patterns`, `personal_contacts`, `work_participants`, `work_domains`
- No external dependencies required (PyYAML optional)
