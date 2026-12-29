# jailbreakps5

Setup **automático** de jailbreak de PS5 (firmware **14.23**, chain **ElNino**) hospedado num **Raspberry Pi** (ou qualquer Linux/Windows) na rede local. A chain instala o **autoloader ElNino** (ícone na tela inicial) e os payloads sobem na ordem certa: **kstuff → ShadowMount+**.

> ⚠️ Uso legítimo: homebrew, emuladores e backups dos **seus próprios** jogos. Não cobre pirataria.

## 📥 Arquivos (binários)

Este repositório tem **só os scripts, configs, serviços e o guia** — **sem os binários** (`.elf`, `.exfat`, `.ffpfsc`, pastas de app, imagens).

**Baixe os arquivos aqui:** **https://gofile.io/d/aqTwDvcS**
Depois distribua: payloads → `PAYLOADS/` e `elnino/payloads/`, emuladores → `EMULADORES/`, lojas → `LOJAS/`.

> 🙏 Tutorial e ajuda com os links/arquivos: **HJVGames** — https://www.youtube.com/@hjvgames

## 📖 Guia completo

Passo a passo, portas, ordem de payloads e troubleshooting: **[`jailbreak-ps5-14.23.md`](jailbreak-ps5-14.23.md)**.

## 🔁 Caminho recomendado + aprendizados (dez/2026)

Depois de testar no hardware real, os pontos que mais importam:

- **Instale o autoloader primeiro.** A chain carrega o **`eymenhuda-elninoautoloader`**, que cacheia o exploit no console e cria um **ícone "ElNino" na tela inicial**. Depois de instalado + 1 reboot, o re-jailbreak é só **abrir o ícone** — offline, sem Guia do usuário, sem depender do Pi.
- **Evite o nexHEN.** Ele costuma dar **kernel panic** (reinícios aleatórios do console). Por isso a chain passou a instalar o **autoloader no lugar do nexHEN**.
- **No automático, só `kstuff` + `ShadowMount+`.** No `autoload.txt` deixe apenas esses dois (os importantes), pra não sobrecarregar; o resto (`ps5upload`, `web-file-mgr`…) carregue **na mão** quando precisar.
- **kstuff precisa de tempo:** espere **≥ 40 s** depois do kstuff **antes** de abrir o ShadowMount (ele demora a carregar; o ShadowMount só inicia os serviços quando o kstuff está `ready`).

Config pronta em **[`elnino/autoload.txt`](elnino/autoload.txt)**.

## 📂 Estrutura de pastas

```
jailbreakps5/
├── install.sh                      instalador (Linux/Pi) — faz tudo
├── windows/                        hospedar no Windows: start.bat + README-windows.md
├── README.md
├── jailbreak-ps5-14.23.md          guia completo
├── PAYLOADS/                        (binários via gofile)
├── EMULADORES/                      (binários via gofile)
├── LOJAS/                           (binários via gofile) → enviados ao /data do PS5
└── elnino/
    ├── index.html · styles.css · src/   página/chain do exploit (servida ao PS5)
    ├── autoload.txt                     ordem do autoloader (kstuff 40s → ShadowMount)
    ├── certs/localhost.pem              cert TLS (gerado pelo install; NÃO versionado)
    ├── payloads/                        .elf servidos ao PS5 (via gofile):
    │     eymenhuda-elninoautoloader.elf · kstuff-ng-fastrace.elf
    │     shadowmountplus.elf · ps5upload-14.0.2.elf · web-file-mgr-v1.18.elf
    ├── systemd/elnino.service           template do serviço
    └── tools/
        ├── elnino-all.sh                lançador (1 serviço = tudo)
        ├── host.js                      DNS + HTTPS
        ├── serve-payloads.js            HTTP :8080
        ├── send-payloads.sh             envio ordenado (:9021)
        ├── seed-stores.py               cópia FTP das lojas
        └── seed-stores-loop.sh
```

> Pastas de binários entram no git **vazias** (só metadados). Baixe o conteúdo pelo link do gofile.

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

### ⚡ Forma rápida (recomendada)
```bash
git clone https://github.com/brumarx/jailbreakps5.git
cd jailbreakps5
# baixe os binários do gofile e coloque em elnino/payloads/, PAYLOADS/, EMULADORES/, LOJAS/
./install.sh                 # auto-detecta IP/roteador, gera cert, instala o serviço
# ou: ./install.sh --ip 192.168.1.70 --upstream 192.168.1.1
```
Depois é só o passo **5** (DNS no PS5). Os passos abaixo são o equivalente manual.

### Manual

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

## 🪟 Rodar no Windows (sem Pi/Linux)

Dá pra hospedar tudo no próprio PC Windows — o núcleo é Node (multiplataforma) e o envio/seeder foram portados pra Node puro (`tools/elnino-all.js`, `sender.js`, `seeder.js`, sem dependências). Em vez de systemd, usa-se o `windows\start.bat` (rodado **como Administrador**).

Passo a passo completo: **[`windows/README-windows.md`](windows/README-windows.md)** — resumo: instale Node, gere o cert com openssl, baixe os binários (gofile), ajuste o IP no `start.bat` e rode como admin; no PS5 aponte o DNS pro IP do PC.

## Créditos

Chain **ElNino** por **BreadJS**, **Ascend** & **GK1899**; **nexHEN** por **ItsJokerZz**; **ShadowMount+** por **Drakmor** e comunidade. Veja `elnino/LICENSE`.

Agradecimento especial ao **HJVGames** (https://www.youtube.com/@hjvgames) pelo tutorial e ajuda com os arquivos/links.
