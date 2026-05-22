#!/usr/bin/env python3
"""Ship log lines to remote syslog or HTTP (ELK/Loki) endpoint.
Usage: python3 log_shipper.py --source /var/log/cloudera-scm-server/cloudera-scm-server.log
"""
import argparse, socket, time, os, re, json, urllib.request
from datetime import datetime

def ship_syslog(host, port, message, facility=1, severity=6):
    priority = facility * 8 + severity
    msg = f"<{priority}>1 {datetime.utcnow().isoformat()}Z {socket.gethostname()} cloudera - - - {message}"
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.sendto(msg.encode()[:1024], (host, port))

def ship_http(url, lines):
    payload = json.dumps({"streams":[{"stream":{"job":"cloudera"},"values":
              [[str(int(time.time()*1e9)), l] for l in lines]}]}).encode()
    req = urllib.request.Request(url, data=payload, headers={"Content-Type":"application/json"})
    urllib.request.urlopen(req, timeout=5)

def tail_file(path, callback, batch=50):
    with open(path, 'r', errors='replace') as f:
        f.seek(0, 2)  # seek to end
        batch_buf = []
        while True:
            line = f.readline()
            if line:
                batch_buf.append(line.rstrip())
                if len(batch_buf) >= batch:
                    callback(batch_buf); batch_buf = []
            else:
                if batch_buf: callback(batch_buf); batch_buf = []
                time.sleep(1)

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--source', required=True)
    p.add_argument('--syslog-host', default='')
    p.add_argument('--syslog-port', type=int, default=514)
    p.add_argument('--loki-url', default='')
    args = p.parse_args()

    def handler(lines):
        if args.syslog_host:
            for l in lines: ship_syslog(args.syslog_host, args.syslog_port, l)
        if args.loki_url:
            try: ship_http(args.loki_url, lines)
            except Exception as e: print(f"[WARN] Loki: {e}")

    print(f"Shipping {args.source} ...")
    tail_file(args.source, handler)

if __name__ == '__main__': main()
