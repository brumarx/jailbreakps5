# jailbreakps5

Setup **automático** de jailbreak de PS5 (firmware **14.23**, chain **ElNino** + **nexHEN**) hospedado num **Raspberry Pi** na rede local. Liga o PS5, abre o Guia do usuário, e o resto acontece sozinho: exploit → nexHEN → payloads na ordem certa → lojas/emuladores.

> ⚠️ Uso legítimo: homebrew, emuladores e backups dos **seus próprios** jogos. Não cobre pirataria.

## 📥 Arquivos (binários)

Este repositório tem **só os scripts, configs, serviços e o guia** — **sem os binários** (`.elf`, `.exfat`, `.ffpfsc`, pastas de app, imagens).

**Baixe os arquivos aqui:** **https://gofile.io/d/aqTwDvcS**
Depois distribua: payloads → `PAYLOADS/` e `elnino/payloads/`, emuladores → `EMULADORES/`, lojas → `LOJAS/`.

> 🙏 Tutorial e ajuda com os links/arquivos: **HJVGames** — https://www.youtube.com/@hjvgames

## 📖 Guia completo

Passo a passo, portas, ordem de payloads e troubleshooting: **[`jailbreak-ps5-14.23.md`](jailbreak-ps5-14.23.md)**.

## ⚙️ Como funciona (Raspberry Pi)

**Um** serviço systemd (`elnino.service`) — o lançador `tools/elnino-all.sh` sobe 4 componentes juntos; se um cair, o systemd reinicia tudo:

| Componente | Função |
|---|---|
| `tools/host.js` | DNS (sequestra `manuals.playstation` → host, bloqueia Sony/PSN) + página do exploit em HTTPS (:443) |
| `tools/serve-payloads.js` | Servidor HTTP dos payloads na :8080 |
| `tools/send-payloads.sh` | Envia os payloads na ordem segura, com delays anti-kernel-panic (loader :9021) |
| `tools/seed-stores-loop.sh` | Copia lojas/imagens pro `/data` do PS5 via FTP (:2121), uma vez por boot |

## 🚀 Setup do zero (para quem clona)

Precisa de um host Linux na mesma rede do PS5 (ex.: Raspberry Pi) com **Node.js** e **openssl**.

**1. Clonar e baixar os binários**
```bash
git clone https://github.com/brumarx/jailbreakps5.git
cd jailbreakps5
```
Baixe os binários em **https://gofile.io/d/aqTwDvcS** e coloque:
`elnino/payloads/*.elf`, e também `PAYLOADS/`, `EMULADORES/`, `LOJAS/`.

**2. Gerar o certificado TLS** (não vem no repo):
```bash
mkdir -p elnino/certs
openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
  -keyout /tmp/k.pem -out /tmp/c.pem -subj "/CN=manuals.playstation.net"
cat /tmp/k.pem /tmp/c.pem > elnino/certs/localhost.pem && rm /tmp/k.pem /tmp/c.pem
```

**3. Ajustar o IP** no `elnino/systemd/elnino.service`:
- `Environment=ELNINO_IP=` → IP do seu host na LAN · `ELNINO_UPSTREAM=` → IP do roteador.
- A sub-rede e a pasta das lojas são derivadas do IP/caminho automaticamente — não precisa editar os scripts. Caminho de clone diferente de `/home/brmx/ps5`? Ajuste o `WorkingDirectory` e o `ExecStart`.

**4. Instalar e subir o serviço** (um só):
```bash
sudo cp elnino/systemd/elnino.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now elnino
systemctl is-active elnino        # "active"
journalctl -u elnino -f           # acompanhar tudo num log só
```

**5. No PS5**: `Configurações → Rede → Configurar conexão → Avançado → DNS Manual → Primário = IP do host` (secundário vazio). Depois abra **`Configurações → Guia do usuário`** e espere — a chain roda sozinha. Se falhar, reabra o Guia (o ElNino é instável, 2–5 tentativas é normal).

> ⚠️ Não atualize o firmware. O jailbreak é soft: cai a cada desligamento/rest mode — basta reabrir o Guia do usuário para refazer. Os serviços do host sobem sozinhos no boot.

## Créditos

Chain **ElNino** por **BreadJS**, **Ascend** & **GK1899**; **nexHEN** por **ItsJokerZz**; **ShadowMount+** por **Drakmor** e comunidade. Veja `elnino/LICENSE`.

Agradecimento especial ao **HJVGames** (https://www.youtube.com/@hjvgames) pelo tutorial e ajuda com os arquivos/links.
