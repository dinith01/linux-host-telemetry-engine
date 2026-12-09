#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/../logs"
LOG_FILE="$LOG_DIR/host_vitals.log"
ARCHIVE_DIR="$LOG_DIR/archive"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"


mkdir -p "$ARCHIVE_DIR"

if [[ ! -s "$LOG_FILE" ]] ; then
    echo "No log data to archive."
    exit 0
fi

tar -cvzf "$ARCHIVE_DIR/host_vitals_$TIMESTAMP.tar.gz" -C "$LOG_DIR" host_vitals.log  
: > "$LOG_FILE"

find "$ARCHIVE_DIR" -type f -name "*.tar.gz" -mtime +7 -delete

