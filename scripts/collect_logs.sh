#!/usr/bin/env bash
# Bundle Cloudera logs for support or analysis
OUTPUT_DIR="${OUTPUT_DIR:-/tmp/cloudera-logs-$(date +%Y%m%d)}"
mkdir -p "$OUTPUT_DIR"

LOG_PATHS=(
    "/var/log/cloudera-scm-server"
    "/var/log/cloudera-scm-agent"
    "/var/log/hadoop-hdfs"
    "/var/log/hadoop-yarn"
    "/var/log/hive"
    "/var/log/impala"
    "/var/log/zookeeper"
    "/var/log/hbase"
)

echo "[$(date)] Collecting Cloudera logs to $OUTPUT_DIR"
for path in "${LOG_PATHS[@]}"; do
    [ -d "$path" ] || continue
    dest="${OUTPUT_DIR}/$(basename $path)"
    echo "  Copying $path..."
    cp -r "$path" "$dest" 2>/dev/null || true
done

# System info
echo "=== system info ===" > "$OUTPUT_DIR/system_info.txt"
hostname >> "$OUTPUT_DIR/system_info.txt"
uname -a >> "$OUTPUT_DIR/system_info.txt"
free -h  >> "$OUTPUT_DIR/system_info.txt"
df -h    >> "$OUTPUT_DIR/system_info.txt"

BUNDLE="${OUTPUT_DIR}.tar.gz"
tar -czf "$BUNDLE" -C "$(dirname $OUTPUT_DIR)" "$(basename $OUTPUT_DIR)" &&     echo "[OK] Bundle: $BUNDLE ($(du -sh "$BUNDLE" | cut -f1))"
rm -rf "$OUTPUT_DIR"
