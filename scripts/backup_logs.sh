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

STAGING_FILE="$LOG_DIR/host_vitals_${TIMESTAMP}.log"
mv "$LOG_FILE" "$STAGING_FILE"

tar -czf "$ARCHIVE_DIR/host_vitals_${TIMESTAMP}.tar.gz" -C "$LOG_DIR" "$(basename  "$STAGING_FILE")"
rm -f "$STAGING_FILE"

find "$ARCHIVE_DIR" -type f -name "host_vitals_*.tar.gz" -mtime +7 -delete

