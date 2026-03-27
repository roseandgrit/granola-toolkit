#!/bin/bash
set -e

# Granola Toolkit Installer
# Sets up daily automatic backups of your Granola meeting transcripts.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLIST_NAME="com.granola.backup"
PLIST_SRC="$SCRIPT_DIR/$PLIST_NAME.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/$PLIST_NAME.plist"
DEFAULT_OUTPUT="$HOME/granola-meetings"

echo ""
echo "=== Granola Toolkit Installer ==="
echo ""

# 1. Create output directory
if [ -f "$SCRIPT_DIR/config.yaml" ]; then
    # Try to read output_dir from config
    OUTPUT_DIR=$(grep "^output_dir:" "$SCRIPT_DIR/config.yaml" 2>/dev/null | sed 's/output_dir: *//' | sed 's/ *#.*//' | sed "s|~|$HOME|")
fi
OUTPUT_DIR="${OUTPUT_DIR:-$DEFAULT_OUTPUT}"

if [ ! -d "$OUTPUT_DIR" ]; then
    echo "Creating output directory: $OUTPUT_DIR"
    mkdir -p "$OUTPUT_DIR"
else
    echo "Output directory exists: $OUTPUT_DIR"
fi

# 2. Create default config if needed
if [ ! -f "$SCRIPT_DIR/config.yaml" ]; then
    echo "Creating default config.yaml..."
    /usr/bin/python3 "$SCRIPT_DIR/backup_transcripts.py" --dry-run > /dev/null 2>&1 || true
fi

# 3. Install LaunchAgent
echo ""
echo "Installing LaunchAgent..."

# Unload existing plist if present
if launchctl list | grep -q "$PLIST_NAME" 2>/dev/null; then
    echo "  Unloading existing LaunchAgent..."
    launchctl unload "$PLIST_DEST" 2>/dev/null || true
fi

# Copy and configure plist with actual paths
sed "s|__INSTALL_DIR__|$SCRIPT_DIR|g" "$PLIST_SRC" > "$PLIST_DEST"
echo "  Installed to: $PLIST_DEST"

# Load the plist
launchctl load "$PLIST_DEST"
echo "  LaunchAgent loaded (daily backup at 5:30 PM)"

# 4. Make scripts executable
chmod +x "$SCRIPT_DIR/run_backup.sh"
chmod +x "$SCRIPT_DIR/backup_transcripts.py"

# 5. Run first backup
echo ""
echo "Running first backup..."
echo ""
/usr/bin/python3 "$SCRIPT_DIR/backup_transcripts.py"

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Your meetings will be backed up daily at 5:30 PM."
echo "Output directory: $OUTPUT_DIR"
echo ""
echo "To run manually:  python3 $SCRIPT_DIR/backup_transcripts.py"
echo "To preview:        python3 $SCRIPT_DIR/backup_transcripts.py --dry-run"
echo ""
echo "NOTE: For the daily schedule to work, /bin/bash needs"
echo "Full Disk Access in System Settings > Privacy & Security."
echo ""
