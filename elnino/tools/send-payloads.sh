#!/usr/bin/env bash
# send-payloads.sh — after ElNino + nexHEN are up, push the remaining homebrew
# payloads to nexHEN's resident ELF loader on the PS5 (LAN port 9021), in a
# safe order with delays so the loader restart (caused by kstuff) never eats a
# payload. Runs forever: waits for the console, sends once per boot, then
# re-arms only after the console has been offline for a while (so it never
# double-sends kstuff in the same session — two kstuff = kernel panic).
set -u

SUBNET="${ELNINO_SUBNET:-192.168.1}"   # /24 to scan for the PS5
PORT="${ELNINO_PORT:-9021}"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../payloads" && pwd)"

# Ordered sequence: "file:delay_after_ms".
#  - nexHEN itself is loaded by the ElNino page (not here).
#  - kstuff-ng-fastrace FIRST, com espera longa: demora a carregar, e o
#    shadowmount so inicia os servicos quando o kstuff esta "ready".
#  - shadowmountplus depois do kstuff.
#  - utilitarios por ultimo, sem preocupacao de ordem.
#  - exactly ONE kstuff, ever (dois = kernel panic).
SEQ=(
  "kstuff-ng-fastrace.elf:15000"
  "shadowmountplus.elf:3000"
  "ps5upload-14.0.2.elf:2000"
  "web-file-mgr-v1.18.elf:0"
)

SETTLE_AFTER_NEXHEN=5   # seconds to let nexHEN settle before first send
SEND_RETRIES=8          # retries if the loader is momentarily "locked"
SEND_RETRY_WAIT=3       # seconds between retries
POST_SEQ_SETTLE=60      # seconds to wait after the sequence (kstuff restart)
OFFLINE_CONFIRM=30      # console must be down this long (s) before re-arming

log() { echo "[$(date '+%F %T')] $*"; }

port_open() { # port_open <ip>
  timeout 1 bash -c "exec 3<>/dev/tcp/$1/$PORT" 2>/dev/null
}

find_ps5() { # prints the first LAN host with $PORT open, or nothing
  local hits i
  hits="$(mktemp)"
  for i in $(seq 2 254); do
    ( port_open "$SUBNET.$i" && echo "$SUBNET.$i" >>"$hits" ) &
  done
  wait
  head -n1 "$hits" 2>/dev/null
  rm -f "$hits"
}

send_one() { # send_one <ip> <file>
  local ip="$1" f="$2" n=0
  if [ ! -f "$DIR/$f" ]; then
    log "MISSING $f — skipping"
    return 1
  fi
  while [ "$n" -lt "$SEND_RETRIES" ]; do
    if cat "$DIR/$f" >"/dev/tcp/$ip/$PORT" 2>/dev/null; then
      log "sent $f ($(stat -c%s "$DIR/$f") bytes)"
      return 0
    fi
    n=$((n + 1))
    log "loader busy for $f, retry $n/$SEND_RETRIES"
    sleep "$SEND_RETRY_WAIT"
  done
  log "FAILED $f after $SEND_RETRIES tries"
  return 1
}

log "sender up. dir=$DIR subnet=$SUBNET.0/24 port=$PORT"
while true; do
  log "waiting for a PS5 ELF loader on :$PORT ..."
  ip=""
  while [ -z "$ip" ]; do
    ip="$(find_ps5)"
    [ -z "$ip" ] && sleep 4
  done
  log "PS5 loader found at $ip — settling ${SETTLE_AFTER_NEXHEN}s"
  sleep "$SETTLE_AFTER_NEXHEN"

  if [ -f "$DIR/../.send-disabled" ]; then
    log "ENVIO DESLIGADO (.send-disabled existe): deixando só o nexHEN (teste de estabilidade)"
  else
    for item in "${SEQ[@]}"; do
      f="${item%%:*}"
      d="${item##*:}"
      send_one "$ip" "$f"
      if [ "$d" -gt 0 ] 2>/dev/null; then
        sleep "$(awk "BEGIN{printf \"%.1f\", $d/1000}")"
      fi
    done
    log "sequence complete for $ip"
  fi

  log "post-sequence settle ${POST_SEQ_SETTLE}s (loader restart window)"
  sleep "$POST_SEQ_SETTLE"

  log "re-arm guard: console must stay offline ${OFFLINE_CONFIRM}s"
  down=0
  while [ "$down" -lt "$OFFLINE_CONFIRM" ]; do
    if port_open "$ip"; then
      down=0
    else
      down=$((down + 5))
    fi
    sleep 5
  done
  log "console offline confirmed — re-arming for next boot"
done
