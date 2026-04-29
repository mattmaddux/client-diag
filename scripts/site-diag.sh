#!/bin/bash
# Site connectivity diagnostic for macOS.
# Usage: bash site-diag.sh <hostname>
#   e.g. bash site-diag.sh na-link.com

if [ -z "$1" ]; then
  echo "Usage: bash site-diag.sh <hostname>"
  echo "Example: bash site-diag.sh na-link.com"
  exit 1
fi

HOST="$1"
SAFE_HOST=$(echo "$HOST" | tr -c 'A-Za-z0-9.-' '_')
REPORT="$HOME/Desktop/${SAFE_HOST}-report.txt"

# Pure-bash timeout: runs "$@" and kills it after $1 seconds.
run_with_timeout() {
  local secs=$1; shift
  "$@" &
  local pid=$!
  ( sleep "$secs" && kill -9 "$pid" 2>/dev/null ) &
  local watcher=$!
  wait "$pid" 2>/dev/null
  local rc=$?
  kill -9 "$watcher" 2>/dev/null
  wait "$watcher" 2>/dev/null
  return $rc
}

echo "Running checks against $HOST..."
echo "This will take about 30-60 seconds. Please wait."
echo

{
  echo "=========================================="
  echo "Connectivity report for: $HOST"
  echo "Generated: $(date)"
  echo "=========================================="
  echo

  echo "--- System ---"
  sw_vers 2>&1
  echo "System clock: $(date -u) UTC"
  echo

  echo "--- Network interface ---"
  echo "Default route:"
  route -n get default 2>&1 | grep -E "interface|gateway"
  echo
  echo "Active DNS servers (system):"
  scutil --dns 2>&1 | grep "nameserver\[" | sort -u
  echo

  echo "--- DNS resolution ---"
  echo "[system resolver]"
  dig "$HOST" +short +time=3 +tries=1 2>&1
  echo
  echo "[Cloudflare 1.1.1.1]"
  dig @1.1.1.1 "$HOST" +short +time=3 +tries=1 2>&1
  echo
  echo "[Google 8.8.8.8]"
  dig @8.8.8.8 "$HOST" +short +time=3 +tries=1 2>&1
  echo
  echo "[Quad9 9.9.9.9]"
  dig @9.9.9.9 "$HOST" +short +time=3 +tries=1 2>&1
  echo

  echo "--- Ping (4 packets) ---"
  ping -c 4 -W 2000 "$HOST" 2>&1
  echo

  echo "--- Traceroute (max 15 hops, 2s timeout) ---"
  traceroute -w 2 -m 15 -q 1 "$HOST" 2>&1
  echo

  echo "--- HTTPS connection (curl -v) ---"
  curl -v --max-time 20 "https://$HOST" -o /dev/null 2>&1
  echo

  echo "--- HTTP connection (curl -v) ---"
  curl -v --max-time 20 "http://$HOST" -o /dev/null 2>&1
  echo

  echo "--- TLS certificate detail ---"
  TLS_TMP=$(mktemp)
  ( echo | run_with_timeout 10 openssl s_client -connect "$HOST:443" -servername "$HOST" ) > "$TLS_TMP" 2>&1
  openssl x509 -noout -subject -issuer -dates < "$TLS_TMP" 2>&1
  rm -f "$TLS_TMP"
  echo

  echo "=========================================="
  echo "End of report"
  echo "=========================================="
} > "$REPORT" 2>&1

echo "Done."
echo "Report saved to: $REPORT"
echo
echo "Please email or send that file back."
