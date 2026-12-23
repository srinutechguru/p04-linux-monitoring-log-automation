#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="${LOG_DIR:-/var/log/srinutechguru}"
ARCHIVE_DIR="${LOG_DIR}/archive"
COMPRESS_DAYS="${COMPRESS_DAYS:-7}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"

mkdir -p "$LOG_DIR" "$ARCHIVE_DIR"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting SrinuTechGuru log cleanup in ${LOG_DIR}"

# Compress logs older than COMPRESS_DAYS and move to archive/
find "$LOG_DIR" -maxdepth 1 -type f -name "*.log" -mtime +"$COMPRESS_DAYS" \
  -exec gzip -f {} \; \
  -exec mv {}.gz "$ARCHIVE_DIR/" \;

# Remove compressed archives older than RETENTION_DAYS
find "$ARCHIVE_DIR" -type f -name "*.gz" -mtime +"$RETENTION_DAYS" -delete

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Log cleanup complete."


### Note: -maxdepth 1 ensures find only touches active .log files in $LOG_DIR and doesn't re-process the archive/ subdirectory.
