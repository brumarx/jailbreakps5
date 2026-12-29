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

Quatro serviços systemd (em `elnino/systemd/`):

| Serviço | Função |
|---|---|
| `elnino-host` | DNS (sequestra `manuals.playstation` → Pi, bloqueia Sony/PSN) + página do exploit em HTTPS (`tools/host.js`) |
| `elnino-payloads` | Servidor HTTP dos payloads na :8080 (`tools/serve-payloads.js`) |
| `elnino-sender` | Envia os payloads na ordem segura, com delays anti-kernel-panic (`tools/send-payloads.sh`) |
| `elnino-stores` | Copia lojas/imagens pro `/data` do PS5 via FTP, uma vez (`tools/seed-stores*`) |

### Instalação dos serviços

Ajuste o IP do Pi/roteador nos `.service` se precisar, então:

```bash
sudo cp elnino/systemd/*.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now elnino-host elnino-payloads elnino-sender elnino-stores
```

No PS5: `Configurações → Rede → Configurar conexão → Avançado → DNS Manual → Primário = IP do Pi`, depois abra o **Guia do usuário**.

> O cert TLS (`elnino/certs/`) e os binários não estão versionados. Gere o seu cert e baixe os binários pelo link acima.

## Créditos

Chain **ElNino** por **BreadJS**, **Ascend** & **GK1899**; **nexHEN** por **ItsJokerZz**; **ShadowMount+** por **Drakmor** e comunidade. Veja `elnino/LICENSE`.

Agradecimento especial ao **HJVGames** (https://www.youtube.com/@hjvgames) pelo tutorial e ajuda com os arquivos/links.
