#!/usr/bin/env bash
# elnino-all.sh — um único processo que sobe TUDO:
#   1) host.js        DNS (:53) + página do exploit em HTTPS (:443)
#   2) serve-payloads  servidor HTTP dos payloads (:8080)
#   3) send-payloads   envia os payloads na ordem segura (loader :9021)
#   4) seed-stores     copia lojas/imagens pro /data do PS5 (FTP :2121)
# Se qualquer um morrer, o script encerra todos e sai; o systemd (Restart=always)
# reinicia o conjunto.
set -u

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"              # pasta elnino/
REPO="$(dirname "$ROOT")"             # raiz do projeto

IP="${ELNINO_IP:-192.168.1.70}"        # IP deste host na LAN
UPSTREAM="${ELNINO_UPSTREAM:-192.168.1.1}"  # roteador (DNS upstream)
NODE="$(command -v node)"

# Deriva a sub-rede e a pasta das lojas do IP/caminho, para funcionar em
# qualquer rede/clone sem editar os scripts.
export ELNINO_SUBNET="${ELNINO_SUBNET:-${IP%.*}}"
export ELNINO_STORES_DIR="${ELNINO_STORES_DIR:-$REPO/LOJAS}"

pids=()
cleanup() { trap - TERM INT EXIT; kill "${pids[@]}" 2>/dev/null; wait 2>/dev/null; }
trap cleanup TERM INT EXIT

cd "$ROOT"
echo "[elnino-all] ip=$IP upstream=$UPSTREAM subnet=$ELNINO_SUBNET.0/24 lojas=$ELNINO_STORES_DIR"

"$NODE" "$HERE/host.js" --ip "$IP" --upstream "$UPSTREAM" --log "$ROOT/host.log" &  pids+=($!)
"$NODE" "$HERE/serve-payloads.js" --ip "$IP" --port 8080 --root "$ROOT/payloads" & pids+=($!)
bash "$HERE/send-payloads.sh" &  pids+=($!)
bash "$HERE/seed-stores-loop.sh" & pids+=($!)

# Espera o primeiro componente terminar (falha) e então encerra tudo.
wait -n
echo "[elnino-all] um componente saiu — encerrando para o systemd reiniciar"
