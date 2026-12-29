#!/usr/bin/env bash
# Waits for the PS5's nexHEN FTP (port 2121) to appear, then seeds the stores/
# images to /data/homebrew/backports once (idempotent — files already present
# are skipped). Re-arms only after the console goes offline, so it runs once
# per boot. ShadowMount+ (install_all=on, depth=2) then registers them.
set -u

SUBNET="${ELNINO_SUBNET:-192.168.1}"
FTP_PORT="${ELNINO_FTP_PORT:-2121}"
LOCAL="${ELNINO_STORES_DIR:-/home/brmx/ps5/LOJAS}"
REMOTE="${ELNINO_STORES_REMOTE:-/data/homebrew/backports}"
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SETTLE=8
OFFLINE_CONFIRM=30

log() { echo "[$(date '+%F %T')] $*"; }
port_open() { timeout 1 bash -c "exec 3<>/dev/tcp/$1/$FTP_PORT" 2>/dev/null; }

find_ps5() {
  local hits i
  hits="$(mktemp)"
  for i in $(seq 2 254); do
    ( port_open "$SUBNET.$i" && echo "$SUBNET.$i" >>"$hits" ) &
  done
  wait
  head -n1 "$hits" 2>/dev/null
  rm -f "$hits"
}

log "stores seeder up. local=$LOCAL remote=$REMOTE ftp=:$FTP_PORT"
while true; do
  log "waiting for PS5 FTP on :$FTP_PORT ..."
  ip=""
  while [ -z "$ip" ]; do ip="$(find_ps5)"; [ -z "$ip" ] && sleep 4; done
  log "PS5 FTP found at $ip — settling ${SETTLE}s"
  sleep "$SETTLE"

  python3 -I "$HERE/seed-stores.py" --host "$ip" --port "$FTP_PORT" \
      --local "$LOCAL" --remote "$REMOTE" || log "seeder returned error"
  log "seed pass complete for $ip"

  log "re-arm guard: console must stay offline ${OFFLINE_CONFIRM}s"
  down=0
  while [ "$down" -lt "$OFFLINE_CONFIRM" ]; do
    if port_open "$ip"; then down=0; else down=$((down + 5)); fi
    sleep 5
  done
  log "console offline confirmed — re-arming for next boot"
done
