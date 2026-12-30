#!/usr/bin/env bash
# install.sh — instalador do host ElNino (Linux/Raspberry Pi).
# Auto-detecta IP e roteador, gera o certificado, cria as pastas e instala o
# serviço systemd único (elnino). Rode da raiz do repositório:
#   ./install.sh                 # auto-detecta tudo
#   ./install.sh --ip 192.168.1.70 --upstream 192.168.1.1
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ELN="$REPO/elnino"
IP=""; UPSTREAM=""
while [ $# -gt 0 ]; do
  case "$1" in
    --ip) IP="${2:-}"; shift 2;;
    --upstream) UPSTREAM="${2:-}"; shift 2;;
    -h|--help) echo "uso: $0 [--ip <host>] [--upstream <roteador>]"; exit 0;;
    *) echo "argumento desconhecido: $1"; exit 1;;
  esac
done

[ -z "$IP" ] && IP="$(ip route get 1.1.1.1 2>/dev/null | sed -n 's/.*src \([0-9.]*\).*/\1/p' | head -1)"
[ -z "$UPSTREAM" ] && UPSTREAM="$(ip route 2>/dev/null | awk '/^default/{print $3; exit}')"
[ -z "$IP" ] && { echo "ERRO: não detectei o IP do host; passe --ip"; exit 1; }
[ -z "$UPSTREAM" ] && { echo "ERRO: não detectei o roteador; passe --upstream"; exit 1; }
echo ">> host IP = $IP | roteador = $UPSTREAM | repo = $REPO"

command -v node    >/dev/null || { echo "ERRO: Node.js ausente (sudo apt install -y nodejs)"; exit 1; }
command -v openssl >/dev/null || { echo "ERRO: openssl ausente (sudo apt install -y openssl)"; exit 1; }
command -v python3 >/dev/null || echo "!! AVISO: python3 ausente — o seeder de lojas precisa dele."

# Certificado TLS (não versionado)
if [ ! -f "$ELN/certs/localhost.pem" ]; then
  mkdir -p "$ELN/certs"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -keyout /tmp/elnk.$$ -out /tmp/elnc.$$ -subj "/CN=manuals.playstation.net" >/dev/null 2>&1
  cat /tmp/elnk.$$ /tmp/elnc.$$ > "$ELN/certs/localhost.pem"
  rm -f /tmp/elnk.$$ /tmp/elnc.$$
  echo ">> cert gerado: elnino/certs/localhost.pem"
else
  echo ">> cert já existe (mantido)"
fi

mkdir -p "$ELN/payloads" "$REPO/PAYLOADS" "$REPO/EMULADORES" "$REPO/LOJAS"

# Aviso de binários faltando
missing=""
for f in nexHEN-PS5.elf shadowmountplus.elf ps5upload-14.0.2.elf web-file-mgr-v1.18.elf kstuff-ng-fastrace.elf; do
  [ -f "$ELN/payloads/$f" ] || missing="$missing $f"
done
[ -n "$missing" ] && echo "!! AVISO: faltam payloads em elnino/payloads/:$missing
   baixe em https://gofile.io/d/aqTwDvcS e coloque lá."

# Serviço systemd (gerado com o caminho e IP reais)
UNIT=/etc/systemd/system/elnino.service
echo ">> instalando $UNIT (precisa de sudo)…"
sudo tee "$UNIT" >/dev/null <<EOF
[Unit]
Description=ElNino PS5 — host do exploit (DNS bloqueia PSN/mantém online + HTTPS + serve o autoloader)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$ELN
Environment=ELNINO_IP=$IP
Environment=ELNINO_UPSTREAM=$UPSTREAM
ExecStart=/usr/bin/env bash $ELN/tools/elnino-all.sh
Restart=always
RestartSec=3
KillMode=mixed

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now elnino
sleep 2
echo ">> serviço: $(systemctl is-active elnino)"
echo
echo "================================================================"
echo " Pronto! No PS5: Configurações > Rede > Configurar conexão >"
echo " Avançado > DNS Manual > Primário = $IP (secundário vazio)."
echo " Depois abra  Configurações > Guia do usuário  e aguarde."
echo " Logs:   journalctl -u elnino -f"
echo "================================================================"
