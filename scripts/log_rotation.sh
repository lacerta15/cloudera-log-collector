#!/usr/bin/env bash
# Rotate all Cloudera service logs
KEEP_DAYS="${KEEP_DAYS:-7}"
DIRS=(/var/log/cloudera-scm-server /var/log/cloudera-scm-agent
      /var/log/hadoop-hdfs /var/log/hadoop-yarn /var/log/hive /var/log/impala)
for dir in "${DIRS[@]}"; do
    [ -d "$dir" ] || continue
    find "$dir" -name "*.log.*" ! -name "*.gz" -mtime +1 -exec gzip -f {} \;
    find "$dir" -name "*.gz" -mtime "+${KEEP_DAYS}" -delete
    SIZE=$(du -sh "$dir" | cut -f1)
    echo "[OK] $dir — ${SIZE} after rotation"
done
