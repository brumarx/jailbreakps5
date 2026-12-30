#!/usr/bin/env bash
# elnino-all.sh — um único processo que sobe só o necessário para instalar
# o autoloader (1ª vez). NÃO empurra payloads nem semeia lojas: cada um
# instala manualmente pelos links do tutorial (ver jailbreak-ps5-14.23.md).
#   1) host.js        DNS (:53) + página do exploit em HTTPS (:443)
#   2) serve-payloads  servidor HTTP que serve só o autoloader .elf (:8080)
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
# NOTA: envio automático de payloads (send-payloads.sh) e seed de lojas
# (seed-stores-loop.sh) foram REMOVIDOS de propósito — bugavam o sistema e
# distribuíam conteúdo que não devemos. Instalação é manual, via links.

# Espera o primeiro componente terminar (falha) e então encerra tudo.
wait -n
echo "[elnino-all] um componente saiu — encerrando para o systemd reiniciar"
