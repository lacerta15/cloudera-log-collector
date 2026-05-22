# cloudera-log-collector
Collect, aggregate, and ship Cloudera cluster logs for analysis and troubleshooting.

## Scripts
| Script | Purpose |
|--------|---------|
| `scripts/collect_logs.sh` | Bundle all relevant Cloudera logs into a tarball |
| `scripts/cm_diagnostics.sh` | Trigger CM diagnostic bundle collection |
| `scripts/log_shipper.py` | Ship logs to remote syslog/ELK endpoint |
| `scripts/log_rotation.sh` | Rotate all Cloudera service logs |
