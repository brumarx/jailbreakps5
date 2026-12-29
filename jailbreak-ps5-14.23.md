# Jailbreak PS5 — Guia (firmware 14.23)

> **Seu console:** firmware **14.23** → **explicitamente suportado** pela chain **ElNino** (o repo lista 14.00/14.10/14.20/14.22/**14.23**/14.40/14.42).
> O homebrew enabler certo pro 14.x é o **nexHEN** (v1.50 cobre 14.00–14.42), **não** o etaHEN — ver abaixo.
> Faixa **recente e instável**: ElNino pode exigir **várias tentativas**, e as fontes são comunidade/notícia (não Sony). **Confirme nos repositórios oficiais antes de rodar.**

---

## 📥 Download dos arquivos

Este repositório traz apenas os **scripts, configs, serviços e este guia** — **sem os binários** (`.elf`, `.exfat`, `.ffpfsc`, pastas de app), que são pesados.

**Baixe os arquivos (payloads, emuladores e lojas) aqui:** **https://gofile.io/d/aqTwDvcS**

> 🙏 **Crédito:** tutorial e ajuda com os links/arquivos por **HJVGames** — https://www.youtube.com/@hjvgames

Depois de baixar, coloque cada coisa na sua pasta:
- payloads `.elf` → `PAYLOADS/` e `elnino/payloads/`
- emuladores → `EMULADORES/`
- lojas/imagens → `LOJAS/`

---

## ⚠️ Antes de tudo — leia isto

| Ponto | Por quê importa |
|---|---|
| **NÃO atualize o firmware** | Não existe downgrade. Se passar de 14.42, perde o jailbreak até sair chain nova. |
| **Jailbreak é "soft" (não persistente)** | Some ao desligar/reiniciar. Você reroda o exploit toda vez que liga. |
| **Desconecte da PSN** | Reduz risco de ban da conta. Use conta descartável / modo offline. |
| **Não ajuda com pirataria** | Homebrew, backups dos **seus** jogos, emuladores e Linux: tranquilo. Pirataria: não. |

### Desativar updates automáticos
`Configurações → Sistema → Software do sistema → Atualização do software do sistema`
→ desative **Baixar automaticamente** e **Instalar automaticamente**.

---

## Como o jailbreak funciona (a visão geral)

São 3 blocos. É importante entender que **o exploit sozinho não faz nada útil** — ele só "destrava a porta". Quem faz o trabalho é o payload.

1. **WebKit exploit** — entra pelo navegador do PS5 (via "Guia do usuário" (ou "Manual do usuário") / página web). Dá a primeira brecha de código.
2. **Kernel exploit** — eleva privilégios e libera o sistema (jailbreak de fato).
   - Para **14.00–14.42** (seu caso): chain **ElNino** (WebKit → kernel).
   - (Faixas antigas usam outras chains: Relapse 7.00–13.60, umtx ≤5.50, etc. — não é o seu caso.)
3. **Payload** — você **envia** um programa compilado que roda com a permissão que o kernel liberou. No 14.x o enabler principal é o **nexHEN** (ver nota sobre etaHEN abaixo).

---

## 🔑 Entendendo "payload" (explicado pra leigo)

Pensa num **videogame travado de fábrica**:

- O **jailbreak (ElNino)** é como **destrancar a porta** do console. Mas atrás da porta destrancada ainda não tem nada.
- O **payload** é o **programa que você entrega pro console rodar** depois que a porta abriu. É tipo instalar um app — só que, em vez de pegar da loja, você **manda pela rede** do seu PC/celular.
- O **nexHEN** é o payload mais importante: quando entra, vira o **"menu de apps caseiros"** do PS5. Depois dele, os outros payloads você escolhe numa listinha na própria tela.

**Resumo de uma linha:** jailbreak **abre a porta**; payload é o **programa que você joga pra dentro**.

Tecnicamente: payload = um arquivo **`.elf`** que você envia pro PS5 pela rede. Sem enviar nenhum, você destravou a porta e… nada acontece ainda.

### Como o payload chega no console
Pela **rede local** (PC e PS5 no mesmo Wi-Fi/roteador). Três possibilidades, da mais fácil pra mais manual:

1. **Botão na própria página do exploit** — muitos hosts (e o **ElNino autoloader**) já têm "Send payload" / enviam o enabler automaticamente após o kernel. Clica e pronto. ← mais fácil.
2. **Ferramenta no PC** — um "payload sender" (GUI) ou linha de comando. Você digita o **IP do PS5** e a **porta** e envia o `.elf`.
3. **FTP / app loader** — depois que o HEN (nexHEN/etaHEN) está rodando, ele mesmo abre FTP e um app loader, e os *próximos* homebrews vão por ali.

### ⚠️ As portas (ponto que confunde): 9020 vs 9021
- **9020** → é a porta onde o **loader inicial do exploit** escuta. O **primeiro** payload depois do kernel costuma ir aqui.
- **9021** → é o **elfldr residente** que fica escutando **depois** que o HEN já está no ar. É pra onde você manda os payloads seguintes, sem refazer o exploit.
- Outras portas de serviço (quando o HEN está rodando): **FTP 1337**, **klog 9081**, **Discord RPC 8000**.

```bash
# 1º envio, logo após o kernel (loader do exploit), porta 9020:
nc -w 3 <IP_DO_PS5> 9020 < nexHEN.elf

# envios seguintes, com o HEN já rodando (elfldr residente), porta 9021:
nc -w 3 <IP_DO_PS5> 9021 < algum_payload.elf
```
> O oficial do etaHEN traz um `send_payload.ps1` (PowerShell) com `-Payload -IP -Port`. O `elfldr` recente também aceita **URL** na 9021.
> Se a 9021 travar e recusar conexão ("locked"), **espere alguns segundos** antes de reenviar.

### Qual enabler usar no 14.23: **nexHEN** (não etaHEN)
Esta é a correção importante da pesquisa:

- **nexHEN v1.50** (lançado 25/dez/2026) → **suporte completo a 14.00–14.42**. **É o indicado pro seu 14.23.** Ainda tem pendências conhecidas (Rest mode e DLC).
- **etaHEN** → o oficial **não** cobre 14.x. Só há uma build **experimental** da comunidade que aceita **14.00/14.10 apenas** (não o 14.23) e, nela, o **kstuff não funciona em 14.x** → **sem PS4 FPKG** e vários recursos dependentes de kstuff ficam indisponíveis.

Depois de enviado, o enabler **fica residente** e vira a central: **app loader** (abre outros homebrews sem reenviar `.elf`), **FTP**, toolbox, klog etc. Ou seja: você manda **um** payload (o nexHEN), e ele cuida do resto.

---

## Passo a passo

### 1. Confirme o firmware
`Configurações → Sistema → Software do sistema → Informações do console do software do sistema` → deve dizer **14.23**.

### 2. Coloque PS5 e PC/host na MESMA rede
Tudo acontece na LAN. PS5 e o host (PC ou o Raspberry Pi) precisam estar no **mesmo roteador/Wi-Fi**.

**Descubra o IP do PS5** (você vai precisar dele pra enviar o payload):
`Configurações → Rede → Status da conexão → Ver status da conexão` → anote o **Endereço IP** (ex.: `192.168.0.42`).

### 3. Monte o host do exploit
Você precisa servir a página do exploit. Duas opções:

- **Host local (recomendado)** — roda na sua rede, sem depender de internet nem PSN.
  - Dá pra usar o próprio **Raspberry Pi** deste projeto (`/home/brmx/ps5`) como servidor na LAN.
  - Basta servir os arquivos estáticos da chain (ex.: `python3 -m http.server 8080` ou um servidor Node simples na pasta do exploit).
- **Host online** — página pública da comunidade (GitHub Pages). Mais simples, menos confiável.

### 4. Aponte o PS5 para o host — NAS TELAS DO PS5
O PS5 **não tem navegador** visível. O truque é enganar o **"Guia do usuário"** (ou "Manual do usuário" — muda conforme a região; que por dentro é um navegador escondido) pra abrir a página do exploit, usando o **DNS**.

**Tela A — mudar o DNS:**
`Configurações (⚙️ canto superior direito) → Rede → Configurações → Configurar conexão com a Internet` → na sua rede (Wi-Fi ou cabo) aperte **Opções/Configurações avançadas** → **DNS: Manual** →
- **DNS primário:** o IP do seu host (o **Raspberry Pi**, se for offline — ex.: `192.168.0.x`; ou um DNS público da cena).
- **DNS secundário:** `0.0.0.0` (ou deixe vazio).

**Tela B — abrir o exploit:**
`Configurações → Guia do usuário, saúde e segurança → Guia do usuário` (em alguns PS5 aparece como "Manual do usuário").
→ Com o DNS certo, em vez do manual da Sony **abre a página do ElNino**.
> ⚠️ Se abrir o manual **normal** da Sony, o DNS não pegou. Confira o IP e/ou limpe o cache e tente de novo.

### 5. Rode a chain (exploit)
A página do ElNino **roda sozinha** — aparece um painel de **Logs** na tela, que faz o WebKit e depois o kernel.
- No fim, o console está **destravado**, mas ainda **vazio** (falta o payload).
> ⚠️ **ElNino é instável**: é comum falhar e precisar **repetir 2–5 vezes** (reabrir o Guia do usuário) até pegar.

### 6. Envie o payload (nexHEN) — 2 jeitos
O ElNino normalmente **já carrega sozinho um "Payload Manager" (pldmgr) na tela do PS5**. É o jeito fácil:

- **Jeito fácil (na própria TV):** no **Payload Manager** que apareceu, escolha o `nexHEN-PS5.elf` na lista (ou cole a URL/IP do host) e mande rodar. Sem comando nenhum.
- **Jeito manual (do PC/Raspberry):** envie pela rede, na **porta 9020** (loader do exploit, primeiro envio):
  ```bash
  nc -w 3 <IP_DO_PS5> 9020 < nexHEN-PS5.elf
  ```
  (no Windows dá pra usar um "PS5 Payload Sender" / `send_payload.ps1` — só preenche IP + porta e escolhe o `.elf`).

O PS5 mostra o **nexHEN carregando**. A partir daí o homebrew está ativo.

### 7. Use o enabler (app loader + FTP)
Com o nexHEN rodando, abra os outros homebrews pelo **app loader** e gerencie arquivos pelo **FTP** (porta **1337**) — sem reenviar `.elf` a cada app. Novos payloads avulsos vão agora pra **porta 9021** (elfldr residente).

### 8. Repita a cada reboot
Como é não-persistente, toda vez que **ligar/reiniciar** o console você refaz do passo 4 ao 6 (exploit → enviar nexHEN). O host pode continuar de pé o tempo todo.

---

## 📦 Seus payloads (o que tem na pasta `PAYLOADS/`)

Estes são os `.elf` que você já baixou. Eles se dividem em 3 grupos: **base**, **montar/instalar jogos** e **arquivos**.

### Base (é por aqui que começa)
| Arquivo | O que é | Papel |
|---|---|---|
| `eymenhuda-elninoautoloader.elf` | Autoloader do **ElNino** | O **jailbreak em si** (chain WebKit→kernel) p/ 14.00–14.42, que cacheia e carrega **offline** (mais confiável). É o **ponto de entrada**. |
| `nexHEN-PS5.elf` | Homebrew **enabler** (HEN) | A **central**: ativa homebrew e abre **app loader**, **FTP (1337)** e o **elfldr (9021)**. **Primeiro payload** depois do jailbreak. |
| `kstuff-ng-fastrace.elf` | Patch de kernel (fork do kstuff-ng) | Habilita **instalar/rodar FPKG** no 14.x (o kstuff oficial só vai até 13.60). "fastrace" = instalação mais rápida (~51s → ~20s). **Só se for usar FPKG.** |

### Montar / instalar jogos
| Arquivo | O que é | Papel |
|---|---|---|
| `shadowmountplus.elf` | Auto-mounter | Detecta e **monta backups** (imagens `.ffpkg`/UFS, exFAT, PFS) do armazenamento interno/externo e deixa prontos na home. Aviso "ShadowMount+" + UI web. |

### Transferir / gerenciar arquivos
| Arquivo | O que é | Papel |
|---|---|---|
| `ps5upload-14.0.2.elf` | Uploader rápido | Manda **jogos/apps/homebrew do PC, celular ou navegador**, com **retomada** se a transferência cair. Conexão cifrada na **porta 9120**. |
| `web-file-mgr-v1.18.elf` | Gerenciador de arquivos web | UI no navegador (**porta 8888**): navegar, enviar, baixar, **extrair ZIP/RAR**, instalar `.pkg`, lançar outros `.elf`. |

---

## 🔧 Ordem de instalação (fluxo completo)

```
1. ElNino autoloader   → faz o JAILBREAK (via navegador do PS5 / host na rede)
2. nexHEN-PS5.elf      → envie na PORTA 9020 (loader inicial do exploit)
                         → a partir daqui o elfldr residente escuta na PORTA 9021
3. kstuff-ng-fastrace  → envie na 9021   (só se for usar FPKG)
4. shadowmountplus     → envie na 9021   (se for montar backups)
5. ps5upload           → envie na 9021   (ferramenta de upload)
6. web-file-mgr        → envie na 9021   (gerenciador de arquivos)
```

### Como enviar cada `.elf` (do PC / Raspberry Pi)
```bash
# 1º payload, logo após o jailbreak (loader do exploit, porta 9020):
nc -w 3 <IP_DO_PS5> 9020 < nexHEN-PS5.elf

# os demais, com o nexHEN já rodando (elfldr residente, porta 9021):
nc -w 3 <IP_DO_PS5> 9021 < kstuff-ng-fastrace.elf
nc -w 3 <IP_DO_PS5> 9021 < shadowmountplus.elf
nc -w 3 <IP_DO_PS5> 9021 < ps5upload-14.0.2.elf
nc -w 3 <IP_DO_PS5> 9021 < web-file-mgr-v1.18.elf
```
> Depois que o **web-file-mgr** estiver rodando, abra `http://<IP_DO_PS5>:8888` no navegador e dá pra enviar/instalar o resto por ali, sem `nc`.
> Se a **9021** travar ("locked" / recusar conexão), **espere alguns segundos** e reenvie.

### Só o que você precisa
- **Só homebrew/emuladores?** Basta `elninoautoloader` + `nexHEN`. Pode pular kstuff/shadowmount/uploader.
- **Rodar jogos (backups seus)?** Aí sim: `nexHEN` → `kstuff-ng-fastrace` → `shadowmountplus` (+ uploader/file-mgr pra transferir).

---

## ⚠️ ⚠️ Precisa refazer tudo após reiniciar? SIM.

O jailbreak é **não-persistente**. **Toda vez que o PS5 desliga, reinicia ou entra em Rest mode**, perde tudo: volta ao estado de fábrica na memória.

**O que refazer a cada boot:**
1. Rodar o **ElNino de novo** (passos 4–5 do passo a passo) — o jailbreak em si.
2. Reenviar o **nexHEN** (porta 9020).
3. Reenviar os payloads que for usar (kstuff/shadowmount/etc.) na porta 9021.

**O que NÃO precisa refazer / baixar de novo:**
- Os arquivos `.elf` ficam no seu PC/Raspberry — você só **reenvia**, não rebaixa.
- Jogos já instalados/transferidos pro SSD do PS5 continuam lá; você só precisa **remontar** (reenviar shadowmount) e reativar o jailbreak pra eles abrirem.
- O host do exploit pode ficar **sempre de pé** na rede.

> 💡 Dica: **desative o Rest mode** (Configurações → Sistema → Economia de energia) pra não cair o jailbreak sem querer. E lembre: **não atualizar firmware**, nunca.

> 💡 Automatize: um script no host que faz o jailbreak + dispara os `nc` na ordem deixa o "re-jailbreak" num clique. (Posso montar isso no seu Raspberry Pi.)

---

## 🎮 Emuladores (homebrew) — o que são e como instalar

São **apps caseiros** do PS5 pra rodar seus próprios jogos antigos. Pré-requisito: PS5 já com **jailbreak + nexHEN** (e o **kstuff-ng-fastrace** carregado, que vários exigem).

### O que você tem na pasta `EMULADORES/`
| Pasta | O que é | Observação |
|---|---|---|
| `PS ONE/PPSA98510` | **SwanStationPS5** — emulador de **PlayStation 1** | Maduro e funcional. Roda seus dumps de PS1 (BIN/CUE etc.). |
| `PS3/PPSA99303` + `PS3UPDAT.PUP` | Emulador de **PS3** (precisa do firmware oficial do PS3 = `PS3UPDAT.PUP`) | PS3 no PS5 é **muito experimental e pesado** — compatibilidade baixa. |
| `PSP/PS5SXPInstaller.elf` | Instalador do **PS5SXP** (jogos de **PSP**, base PPSSPP) | É um `.elf` **instalador**: você envia como payload e ele instala o emulador. |
| `SWITCH 2/PPSA99021` | Diz ser emulador de **"Switch 2"** | ⚠️ **Desconfie muito.** Emulador de Switch 2 em PS5 **não existe** de forma real — forte candidato a fake. Não instale sem confirmar a fonte. |

### Dois formatos → dois jeitos de instalar
Repare: emulador vem como **pasta de app** (`PPSA…`, com `eboot.bin`/`sce_sys`) **ou** como **instalador `.elf`**. O jeito muda conforme o formato.

#### Caso A — pasta de app (SwanStation `PPSA98510`, PS3 `PPSA99303`)
1. Com o **nexHEN** rodando, ligue o **FTP** dele (ou use `web-file-mgr` / `ps5upload`).
   > A porta do FTP depende do HEN (etaHEN usa **2121**; confirme a do nexHEN na notificação que ele mostra). Dá pra conectar com FileZilla no PC.
2. Copie a **pasta inteira** (ex.: `PPSA98510/`) para **`/data/homebrew/`** no PS5.
3. Dê permissão **777** na pasta (alguns apps exigem — dá pra fazer pelo próprio `web-file-mgr`).
4. O **ShadowMountPlus** detecta e o app aparece na **tela inicial** do PS5. Abra por lá.
5. Coloque seus jogos (dumps **seus**) na subpasta que o app usa (ex.: PSP em `PSP/GAME`; PS1 conforme o SwanStation pedir).

#### Caso B — instalador `.elf` (PSP `PS5SXPInstaller.elf`)
1. Com o **nexHEN** rodando, **envie o `.elf` na porta 9021** (ou escolha no **Payload Manager** da tela):
   ```bash
   nc -w 3 <IP_DO_PS5> 9021 < PS5SXPInstaller.elf
   ```
2. Ele instala o emulador sozinho; depois aparece na **tela inicial**.

#### Caso C — PS3 (`PPSA99303` + `PS3UPDAT.PUP`)
1. Instale a pasta como no **Caso A**.
2. Dentro do emulador, aponte/instale o **`PS3UPDAT.PUP`** (firmware oficial do PS3) — é **obrigatório** pra funcionar.

> ⚠️ **Lembre do ciclo:** os apps instalados em `/data/` ficam no SSD, mas pra **abrir** eles o console precisa estar **jailbroken na sessão atual**. Depois de cada reboot: refaça o jailbreak + nexHEN (+ shadowmount) e os emuladores voltam a abrir.

---

## O que dá pra fazer depois

- Homebrew e apps da comunidade (via app loader do nexHEN).
- Emuladores (retro).
- Backups dos jogos **que você possui**.
- Servidor FTP para gerenciar arquivos.
- Linux / experimentos (dependendo do estado da chain).

### ⚠️ Limitações reais no 14.x (importante)
- **kstuff ainda não funciona em 14.x.** Isso afeta sobretudo rodar **PS4 FPKG** e outros recursos que dependem dele — podem estar indisponíveis mesmo com o jailbreak funcionando.
- **nexHEN v1.50** tem pendências conhecidas em **Rest mode** e **DLC**.
- O jailbreak em si é instável no 14.x (várias tentativas). Nada de atualizar "pra ver se melhora" — você perde a janela.

---

## Onde achar os arquivos e guias atualizados

A cena muda rápido — confie na **fonte viva**, não neste md:

**A chain do seu firmware (ElNino, 14.00–14.42):**
- [eymenhuda/elnino — PS5 Jailbreak 14.00…14.23…14.42 (GitHub)](https://github.com/eymenhuda/elnino) · host: https://eymenhuda.github.io/elnino/
- [amrly02/elnino-autoloader — cacheia e roda ElNino offline em 14.00–14.42 (GitHub)](https://github.com/amrly02/elnino-autoloader)

**Enabler e loader de payloads:**
- [nexHEN v1.50 chega ao 14.42 — Notebookcheck (notícia)](https://www.notebookcheck.net/PS5-jailbreak-reaches-Sony-s-latest-14-42-firmware-as-nexHEN-v1-50-adds-full-support.1490365.0.html)
- [ps5-payload-dev/elfldr — ELF loader, aceita payloads na porta 9021 (GitHub)](https://github.com/ps5-payload-dev/elfldr)
- [etaHEN — AIO HEN payload (GitHub)](https://github.com/etaHEN/etaHEN) · [etaHEN 2.5B experimental 14.00/14.10 (GitHub)](https://github.com/GronedWaffel/etahen-11.00-13.60/releases/tag/v2.5B-14x-experimental.1)
- [etaHEN — setup, serviços e portas (PS5 Wiki / glitchmod)](https://glitchmod.com/wiki/page/ps5-etahen)
- [Fix: PS5 payload injection crashes & kernel panic (gaminglikeaboss)](https://gaminglikeaboss.com/guides/ps5-payload-injection-fix-kernel-panic/)

**Panorama / status geral:**
- [PS5 Jailbreak and Custom Firmware — Wololo.net](https://wololo.net/ps5-jailbreak-and-custom-firmware/)
- [PS5 Jailbreak Status até 14.42 — bettergamingyt](https://bettergamingyt.com/ps5-jailbreak-status)
- [PS5 jailbreak e homebrew, o que ainda funciona em 2026 (pasqualepillitteri)](https://pasqualepillitteri.it/en/news/29284/ps5-jailbreak-homebrew-guide-2026)
- [PS5 Exploit Guide — GBAtemp](https://gbatemp.net/threads/ps5-exploit-guide.613891/)
- Comunidade: subreddit **r/ps5homebrew**

---

## Fontes conflitantes — fique atento

- O **14.23 está listado explicitamente** no repo do ElNino — esse ponto é sólido. O que ainda é "fresco" (dez/2026) é a maturidade: ElNino pode exigir várias tentativas.
- **Enabler:** use **nexHEN** (14.00–14.42). O **etaHEN** oficial não cobre 14.x; a build experimental dele só aceita 14.00/14.10 e **sem kstuff** (sem PS4 FPKG).
- Sony lançou o **14.42 em 15/dez/2026** (só correções de segurança) — e ele também já caiu, então não há pressa pra atualizar: **não atualize**.
- Fontes são majoritariamente **comunidade/notícia**, não Sony. Antes de executar, **leia os READMEs do ElNino e do nexHEN** pra pegar os arquivos e a ordem exata.

---

*Gerado/revisado em 2026-12-29 com pesquisa. O estado da cena muda em dias — confirme nos repositórios antes de rodar.*
