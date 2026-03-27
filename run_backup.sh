#!/bin/bash
# Wrapper script for Granola backup — allows launchd to run with proper permissions.
# /bin/bash needs Full Disk Access in System Settings > Privacy & Security.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"
/usr/bin/python3 backup_transcripts.py
