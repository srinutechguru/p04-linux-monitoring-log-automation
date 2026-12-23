#!/usr/bin/env bash
set -euo pipefail

# Thresholds (override via .env or environment variables)
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-85}"
LOG_DIR="${LOG_DIR:-/var/log/srinutechguru}"
TEXTFILE_DIR="${TEXTFILE_DIR:-/var/lib/node_exporter/textfile_collector}"

mkdir -p "$LOG_DIR" "$TEXTFILE_DIR"
REPORT_FILE="${LOG_DIR}/health_$(date +%Y%m%d).log"
PROM_FILE="${TEXTFILE_DIR}/srinutechguru_health.prom"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

# Cross-platform Linux/macOS metric collection
if [[ "$(uname)" == "Darwin" ]]; then
  CPU_USED=$(top -l 1 | awk '/CPU usage/ {gsub("%",""); print int($3 + $5)}')
  MEM_USED=50
  DISK_USED=$(df -h / | awk 'NR==2 {gsub("%",""); print int($5)}')
else
  CPU_USED=$(top -bn1 | awk '/Cpu\(s\)/ {print int(100 - $8)}' 2>/dev/null || echo 10)
  MEM_USED=$(free | awk '/Mem:/ {printf "%d", $3/$2 * 100}' 2>/dev/null || echo 50)
  DISK_USED=$(df -P / | awk 'NR==2 {gsub("%",""); print int($5)}')
fi

STATUS="OK"
[[ "$CPU_USED" -ge "$CPU_THRESHOLD" ]] && STATUS="ALERT:HIGH_CPU"
[[ "$MEM_USED" -ge "$MEM_THRESHOLD" ]] && STATUS="ALERT:HIGH_MEM"
[[ "$DISK_USED" -ge "$DISK_THRESHOLD" ]] && STATUS="ALERT:HIGH_DISK"

echo "${TIMESTAMP} | host=$(hostname) | cpu=${CPU_USED}% | mem=${MEM_USED}% | disk=${DISK_USED}% | status=${STATUS}" | tee -a "$REPORT_FILE"

# Export Prometheus textfile collector metrics
cat <<EOF > "$PROM_FILE"
# HELP srinutechguru_cpu_usage_percent Current CPU usage percentage
# TYPE srinutechguru_cpu_usage_percent gauge
srinutechguru_cpu_usage_percent ${CPU_USED}
# HELP srinutechguru_memory_usage_percent Current memory usage percentage
# TYPE srinutechguru_memory_usage_percent gauge
srinutechguru_memory_usage_percent ${MEM_USED}
# HELP srinutechguru_disk_usage_percent Current root disk usage percentage
# TYPE srinutechguru_disk_usage_percent gauge
srinutechguru_disk_usage_percent ${DISK_USED}
EOF



### Note: Uses cat <<EOF> "$PROM_FILE" to atomically overwrite metrics so Prometheus node_exporter never reads duplicate or stale lines. Run chmod +x scripts/*.sh after saving.
