#!/usr/bin/env bash
# Trigger Cloudera Manager diagnostic bundle via API
CM_HOST="${CM_HOST:-localhost}"; CM_PORT="${CM_PORT:-7180}"
CM_USER="${CM_USER:-admin}"; CM_PASS="${CM_PASS:-admin}"
BASE="http://${CM_HOST}:${CM_PORT}/api/v41"
AUTH=$(echo -n "${CM_USER}:${CM_PASS}" | base64)
echo "Requesting CM diagnostics bundle..."
CMD_ID=$(curl -s -X POST     -H "Authorization: Basic $AUTH"     -H "Content-Type: application/json"     "${BASE}/cm/commands/collectDiagnosticData"     -d '{"startTime":"","endTime":"","includeInfoLog":false,"ticketNumber":"","comments":"auto-collected"}' |     python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('id',''))")
echo "Command ID: $CMD_ID"
echo "Monitor at: http://${CM_HOST}:${CM_PORT}/cmf/command/$CMD_ID/details"
