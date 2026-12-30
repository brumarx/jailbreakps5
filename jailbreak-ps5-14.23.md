# Jailbreak PS5 — Guia (firmware 14.23)

> **Seu console:** firmware **14.23** → **explicitamente suportado** pela chain **ElNino** (o repo lista 14.00/14.10/14.20/14.22/**14.23**/14.40/14.42).
> **Caminho recomendado (testado aqui):** instale o **ElNino autoloader** (vira um ícone na home, cacheia o exploit offline). A cada boot, você toca no ícone e ele refaz o jailbreak e sobe os payloads sozinho. No carregamento automático deixe **só `kstuff-ng-fastrace` (espere ≥40000 ms) → `shadowmountplus`**; o resto envie **na mão**.
> ⚠️ **Evite o nexHEN.** Na prática ele **causa kernel panic com frequência** (reinícios / luz branca). Não é necessário pro fluxo acima.
> Faixa **recente e instável**: ElNino pode exigir **várias tentativas**, e as fontes são comunidade/notícia (não Sony). **Confirme nos repositórios oficiais antes de rodar.**

---

## 📥 Download dos arquivos

Este repositório traz apenas os **scripts, configs, serviços e este guia** — **sem os binários** (`.elf`, `.exfat`, `.ffpfsc`, pastas de app), que são pesados.

**Baixe os arquivos (payloads, emuladores e lojas) aqui:** **https://gofile.io/d/aqTwDvcS**

> 🙏 **Crédito:** parte do passo a passo e dos arquivos vem de tutoriais da comunidade, com destaque pro canal **[HJVGames](https://www.youtube.com/@hjvgames)**. Este guia reúne e cruza várias fontes.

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

### 🔒 Preparar o PS5: bloquear updates/downloads (pra NÃO perder o jailbreak)
O maior risco é o PS5 **atualizar o firmware** sozinho — isso mata o jailbreak. Então, **antes de qualquer coisa**, trave os downloads. Ligue o console **sem conectar à internet** e faça:

**1. Desativar updates em dois lugares:**
- **Firmware:** `Configurações → Sistema → Software do sistema → Atualização e configurações do software do sistema` → desmarque **Baixar automaticamente** e **Instalar automaticamente**.
- **Jogos:** `Configurações → Dados salvos e configurações de jogos/apps → Atualizações automáticas` → desmarque as duas opções (evita que os jogos baixem/instalem updates sozinhos).

**2. Decidir o acesso à internet** — duas abordagens, escolha uma:

- **A) Totalmente offline (mais seguro, como no vídeo-base):** não conecte a nenhuma Wi-Fi, ou conecte **só com o DNS do jailbreak**. Com o DNS alterado pro host do exploit, o PS5 **não navega de verdade** (ao conectar, ele diz que "não conseguiu se conectar à internet" — isso é **normal** e esperado). Resultado: zero acesso a downloads/PSN.
- **B) Online, mas com a Sony bloqueada (o nosso Pi):** o DNS do Raspberry Pi **encaminha a internet normal** (Netflix, YouTube) **mas bloqueia** os domínios da Sony/PSN/updates. Fica online e útil, sem risco de update. É o padrão deste projeto.

> 💡 Faça o passo 1 **antes** de conectar à internet, pra não arriscar um update automático logo de cara. E lembre: **nunca** aceite atualizar o firmware, nem "pra ver se melhora".

---

## Como o jailbreak funciona (a visão geral)

São 3 blocos. É importante entender que **o exploit sozinho não faz nada útil** — ele só "destrava a porta". Quem faz o trabalho é o payload.

1. **WebKit exploit** — entra pelo navegador do PS5 (via "Guia do usuário" (ou "Manual do usuário") / página web). Dá a primeira brecha de código.
2. **Kernel exploit** — eleva privilégios e libera o sistema (jailbreak de fato).
   - Para **14.00–14.42** (seu caso): chain **ElNino** (WebKit → kernel).
   - (Faixas antigas usam outras chains: Relapse 7.00–13.60, umtx ≤5.50, etc. — não é o seu caso.)
3. **Payload** — você **envia** um programa compilado que roda com a permissão que o kernel liberou. No fluxo recomendado, o **ElNino autoloader** faz o jailbreak e já dispara os payloads (kstuff → shadowmount) sozinho a partir do seu `autoload.txt`.

---

## 🔑 Entendendo "payload" (explicado pra leigo)

Pensa num **videogame travado de fábrica**:

- O **jailbreak (ElNino)** é como **destrancar a porta** do console. Mas atrás da porta destrancada ainda não tem nada.
- O **payload** é o **programa que você entrega pro console rodar** depois que a porta abriu. É tipo instalar um app — só que, em vez de pegar da loja, você **manda pela rede** (ou o próprio autoloader sobe por você).
- O **ElNino autoloader** é a peça-chave: instalado **uma vez**, ele vira um **ícone na home**, cacheia o exploit **offline** e, a cada toque, refaz o jailbreak e sobe os payloads da sua lista `autoload.txt` (deixe só **kstuff → shadowmount**).

**Resumo de uma linha:** jailbreak **abre a porta**; payload é o **programa que você joga pra dentro**; o autoloader faz os dois com **um toque**.

Tecnicamente: payload = um arquivo **`.elf`** que você envia pro PS5 pela rede. Sem enviar nenhum, você destravou a porta e… nada acontece ainda.

### Como o payload chega no console
Pela **rede local** (PC e PS5 no mesmo Wi-Fi/roteador). Três possibilidades, da mais fácil pra mais manual:

1. **O autoloader / a página do exploit** — o **ElNino autoloader** já carrega os payloads que você configurou (do cache, no `9021` local). ← é o caminho recomendado.
2. **USB + Payload Manager** — você põe os `.elf` na raiz de um pendrive exFAT e o Payload Manager da tela instala (ver passo 6). Não depende de rede.
3. **`web-file-mgr` / `ps5upload`** — depois de carregados (na mão), eles abrem uma UI na rede (`:8888` / `:9120`) pra você enviar arquivos e instalar `.pkg` do PC/celular.

### ⚠️ A porta do elfldr: 9021 (e por que não se usa `nc` da rede)
- Depois que o kernel abre, a chain deixa rodando um **elfldr** escutando em **127.0.0.1:9021** — **só localhost**, dentro do próprio PS5. Quem carrega os payloads é a **página do exploit / o autoloader**, que roda no navegador do PS5 e faz `fetch` de cada `.elf` (do cache ou do host) para esse `9021` local. **Você não empurra com `nc` da rede.**
- Para expor o `9021` na **LAN** (e aí sim mandar `.elf` do PC/Pi) seria preciso o **nexHEN** — que **evitamos, porque dá kernel panic**. Por isso o caminho recomendado carrega tudo **localmente**.
- Outras portas de serviço que aparecem conforme os payloads: **klog 9081**, UI do **ShadowMount+ 10101**.

### 🧭 Dois modos de fazer (escolha um)

**Modo fácil — autoloader (offline, recomendado)**
Instala-se o **ElNino autoloader** **uma vez** (pelo modo servidor abaixo, na 1ª vez). Ele vira um **ícone na home** e cacheia o exploit. A partir daí:
- A cada boot: **abra o ícone ElNino** → ele refaz o jailbreak e sobe os payloads da lista `autoload.txt`.
- Na lista de **carregamento automático** deixe **só**: `kstuff-ng-fastrace` (espere **≥40000 ms**) → `shadowmountplus`.
- Os demais (`ps5upload`, `web-file-mgr`, instaladores de emulador) rode **na mão**, pelo Payload Manager da tela, quando precisar.
- **Não precisa de Pi, DNS nem Guia do Usuário** depois de instalado. Tudo local.

**Modo servidor — Raspberry Pi / host na rede**
O host (o Raspberry Pi deste projeto) faz dois papéis:
1. **Serve a página do exploit** por **DNS** (engana o "Guia do Usuário" do PS5) + HTTPS.
2. **Serve os payloads** por HTTP na **porta 8080**, pra página buscar e carregar no `127.0.0.1:9021` do PS5.
- É assim que você **instala o autoloader na 1ª vez** (a página serve o `eymenhuda-elninoautoloader.elf`).
- Também serve pra quem **prefere não deixar ícone**: a cada boot abre o Guia do Usuário (DNS apontando pro Pi), o exploit roda e a página carrega o que você configurou.
- Continua **sem nexHEN**: quem carrega os `.elf` é a página no navegador do PS5, no `9021` local.

> **Resumindo:** use o **modo servidor uma vez** pra instalar o autoloader; depois viva no **modo fácil** (um toque no ícone). Os dois evitam o nexHEN.

### Sobre enablers (nexHEN / etaHEN) — e por que o fluxo acima não usa nenhum
- **nexHEN v1.50** cobre 14.00–14.42, mas na prática **dá kernel panic com frequência** (reinícios / luz branca). **Evite.** O fluxo autoloader + kstuff + shadowmount **não precisa dele**.
- **etaHEN** oficial **não** cobre 14.x; a build experimental só aceita 14.00/14.10 (não o 14.23).
- O que você realmente precisa pra rodar FPKG/backups é o **`kstuff-ng-fastrace`** (fork que **funciona** no 14.x) + **`shadowmountplus`** — ambos carregados localmente pelo autoloader, sem enabler residente.

---

## Passo a passo

> ### 🧩 Antes: entender *rodar* um payload × *instalar* um app (pra leigo)
> Nem tudo se "instala" — depende do tipo de arquivo:
> - **Payload = arquivo `.elf`** → você **roda** (ele carrega na memória e some ao desligar). É o caso de **kstuff, shadowmount, web-file-mgr e os save managers**. Você **roda toda vez** que liga o PS5 — não ocupa espaço "instalado".
> - **App = pasta `PPSA#####`** (com `eboot.bin`/`sce_sys`) → você **instala** uma vez e vira um **ícone fixo** na tela inicial. É o caso de **emuladores, lojas e jogos**.
>
> **Como saber:** olhe o que você baixou — se for **`.elf`**, é de *rodar*; se for **pasta**, é de *instalar*.
> **Rodar um `.elf` (jeito fácil):** USB exFAT → raiz → Payload Manager → Gerenciar payloads → Copiar p/ memória interna → clicar no Painel (ver passo 6).
> **Instalar um app (pasta):** copiar pra `/data/homebrew/` pelo `web-file-mgr` → o shadowmount mostra o ícone (ver seções de emuladores/lojas).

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
- **DNS público da cena (atalho, por sua conta e risco)** — servidores públicos da comunidade que já servem o exploit; você só coloca o IP como **DNS primário** no PS5, sem montar nada. Dois que circulam (comunidade, dez/2026):
  - **`45.56.67.85`** → bem testado **até 14.23** (seu caso). Tente este primeiro.
  - **`151.80.59.238`** → use se estiver em **14.40/14.42** ou se o primeiro não pegar.
  - *(A ideia é que ambos funcionem em todas as versões, mas sem garantia.)*
  > ⚠️ **Entenda o risco:** apontar o DNS do seu PS5 pra um servidor de terceiros dá a **ele** o controle do que o console resolve — ele decide qual página/payload o PS5 recebe. Pode sair do ar, mudar de dono ou servir algo diferente a qualquer momento. **Use só se souber o que está fazendo.** O ideal é **sempre montar o seu próprio servidor de DNS** (o Raspberry Pi deste projeto), que fica sob seu controle e ainda bloqueia a PSN/updates.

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

### 6. Instale o autoloader (1ª vez) e carregue os payloads
Com o kernel aberto, o ElNino já mostra um **Payload Manager** na tela. Faça **uma vez**:

1. **Instale o `eymenhuda-elninoautoloader.elf`** (no modo servidor a própria página já o serve/carrega). Ele cria o **ícone ElNino na home** e cacheia o exploit offline. **Isso só precisa ser feito uma vez.**
2. Carregue o resto **nesta ordem** (o autoloader faz isso pela lista `autoload.txt`):
   - `kstuff-ng-fastrace.elf` → **espere ≥40000 ms** (ele demora a ficar pronto).
   - `shadowmountplus.elf` → só **depois** que o kstuff estiver pronto.
   - `ps5upload` / `web-file-mgr` / instaladores → **na mão**, quando precisar.

> ⚠️ **Não carregue o nexHEN.** É ele que costuma causar **kernel panic**. O fluxo acima não precisa dele.
> ⚠️ Carregue **um** `kstuff` só (dois = panic) e respeite os **40 s** antes do shadowmount.

#### 💾 Jeito prático de levar os payloads pro PS5: **USB + Payload Manager** (recomendado pra 1ª vez)
Não precisa do servidor empurrar nada. O método mais usado:
1. No PC, copie os `.elf` (autoloader, kstuff, shadowmount, ps5upload, web-file-mgr) para a **raiz** de um **pendrive/HD/SSD externo** (formatado em **exFAT**). Tem que ser na **raiz** — é lá que o Payload Manager procura.
2. Espete o USB no PS5 já jailbroken. O **Payload Manager** abre junto com a chain.
3. No Payload Manager: **Ajustes → "Verificar payload no dispositivo USB"** = ligado.
4. **Gerenciar payloads** → em cada um, **"Mover para memória interna"** → escolha **Copiar** (preferível a Mover).
5. Pronto: agora eles aparecem no **Painel** e você roda daí. (Pra tirar o ícone duplicado do USB, desligue de novo "verificar payload no USB" e feche/reabra.)

> Assim os payloads ficam no console; o `eymenhuda-elninoautoloader` você instala uma vez por aqui e ele vira o ícone na home.

### 7. Use os homebrews
Com `shadowmountplus` rodando, os apps/emuladores instalados em `/data/homebrew/` são **montados e aparecem na home**. Payloads avulsos você roda pelo **Payload Manager** da tela (eles carregam localmente no `9021`).

#### 🌐 Acessar os homebrew pela **rede local** (do PC/celular)
Depois de rodar um payload, **vários deles sobem um serviço/UI** que você abre no **navegador do PC ou celular** (mesma Wi-Fi/roteador), digitando o **IP do PS5** + a porta. Não precisa mexer na TV pra tudo.

| Payload (rodando no PS5) | Como acessar do PC/celular | Pra quê |
|---|---|---|
| `web-file-mgr` | `http://<IP_DO_PS5>:8888` (navegador) | Navegar/enviar/baixar arquivos, extrair ZIP/RAR, instalar `.pkg`, lançar `.elf` |
| `ps5upload` | conexão na **:9120** (app/navegador do próprio uploader) | Enviar jogos/apps/PKG do PC/celular (com retomada), backup de save, jogar remoto |
| `shadowmountplus` | `http://<IP_DO_PS5>:10101` | UI/API do montador (ver/gerenciar o que está montado) |
| `klog` (se rodar) | porta **9081** | Ler o log do kernel (debug) |

Como descobrir o IP do PS5: `Configurações → Rede → Status da conexão → Ver status da conexão` → **Endereço IP** (ex.: `192.168.1.61`).

> ⚠️ **Segurança:** essas portas ficam abertas na **rede local** enquanto o payload roda. Numa Wi-Fi compartilhada, qualquer um na mesma rede pode alcançá-las — veja a **nota de segurança** mais abaixo. Elas **caem** quando o jailbreak cai (desligar/reiniciar); é preciso rodar o payload de novo.

### 8. A cada reboot — **modo fácil**
Como é não-persistente, o jailbreak cai ao desligar/reiniciar. Mas, com o autoloader já instalado, **não precisa repetir os passos 4–6**:

1. Ligue o PS5 e **abra o ícone ElNino** (ele aparece na aba **Mídia** da tela inicial).
2. Ele reabre o Payload Manager e você sobe **kstuff (≥40 s) → shadowmount** (automático ou na mão).
3. Pronto. **Sem Pi, sem DNS, sem Guia do Usuário.**

---

## 📦 Seus payloads (o que tem na pasta `PAYLOADS/`)

Estes são os `.elf` que você já baixou. Eles se dividem em 3 grupos: **base**, **montar/instalar jogos** e **arquivos**.

### Base (é por aqui que começa)
| Arquivo | O que é | Papel |
|---|---|---|
| `eymenhuda-elninoautoloader.elf` | Autoloader do **ElNino** | Faz o jailbreak e vira um **ícone na home**, cacheando o exploit **offline**. É o **ponto de entrada** — instale **uma vez**. |
| `kstuff-ng-fastrace.elf` | Patch de kernel (fork do kstuff-ng) | Habilita **instalar/rodar FPKG** no 14.x (o kstuff oficial só vai até 13.60). "fastrace" = instalação mais rápida (~51s → ~20s). **Espere ≥40000 ms** até ficar pronto. **Só se for usar FPKG.** As versões recentes do **kstuff-ng** reconhecem vários formatos (PKG, pasta, FFPSC, exFAT, LZ4, ZSTD, FFPKG) e há variantes ainda mais rápidas (ex.: "p2k", ~4 s) — confira a mais atual. |
| ~~`nexHEN-PS5.elf`~~ | ~~Homebrew enabler~~ | ⚠️ **NÃO USE.** Costuma causar **kernel panic** (reinícios/luz branca). Desnecessário no fluxo autoloader + kstuff + shadowmount. |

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
PRIMEIRO (uma vez só):
1. eymenhuda-elninoautoloader  → instala o ícone ElNino na home (não repetir)

AUTOMÁTICO (na lista autoload.txt do autoloader, a cada toque no ícone):
2. kstuff-ng-fastrace          → ESPERE ≥40000 ms (demora a ficar pronto)
3. shadowmountplus             → só DEPOIS do kstuff pronto

MANUAL (quando precisar, pelo Payload Manager da tela — sem ordem fixa):
   ps5upload                   → ferramenta de upload
   web-file-mgr                → gerenciador de arquivos
   instaladores de emulador    → ex.: PS5SXPInstaller.elf

NUNCA:
   nexHEN                      → causa kernel panic. Não carregue.
```

> **Por que só `nc` não serve aqui:** sem nexHEN, o `elfldr` escuta só em `127.0.0.1:9021` (localhost do PS5). Quem carrega os `.elf` é a **página/autoloader** rodando no navegador do PS5, buscando cada arquivo (do cache ou do host `:8080`). Você não empurra da rede com `nc`.

### Carregamento automático: `autoload.txt` **ou** o menu do Payload Manager
Duas formas de automatizar os payloads a cada jailbreak:

**a) Pela lista `autoload.txt`** — uma linha por payload; `!NNNN` = pausa em ms; `#` = comentário. Deixe **enxuto**:
```
# só o essencial — o resto na mão
kstuff-ng-fastrace.elf
!40000
shadowmountplus.elf
```

**b) Pelo menu do Payload Manager** — `Carregamento automático → Ativar automação` → escolha os payloads (só **kstuff** + **shadowmount**), defina a **ordem** e **Adicionar atraso = 40000 ms** no kstuff (margem de segurança; ele leva ~30 s).

> ⚠️ **Mas atenção:** a automação **hora funciona, hora não** — em testes da cena ela **chegou a causar um KP** mesmo com os 40 s de atraso. Se der problema, **desative a automação** (remove a sequência) e faça **na mão**: o Payload Manager sempre abre, então é só dar um toque no **kstuff**, esperar, e um no **shadowmount**. Dois cliques e você evita o risco. O essencial é a **ordem** (kstuff → espera → shadowmount), automático ou manual.

### Só o que você precisa
- **Só homebrew/emuladores (sem FPKG)?** Basta instalar o **autoloader**. Pode pular kstuff/shadowmount.
- **Rodar jogos (backups seus / FPKG)?** Autoloader → `kstuff-ng-fastrace` (≥40 s) → `shadowmountplus`. Uploader/file-mgr só pra transferir, na mão.

---

## ⚠️ ⚠️ Precisa refazer tudo após reiniciar? SIM.

O jailbreak é **não-persistente**. **Toda vez que o PS5 desliga, reinicia ou entra em Rest mode**, perde tudo: volta ao estado de fábrica na memória.

**O que refazer a cada boot (modo fácil, com o autoloader já instalado):**
1. Ligue o PS5 e **abra o ícone ElNino** na home.
2. Ele refaz o jailbreak e sobe **kstuff (≥40 s) → shadowmount** sozinho, pela `autoload.txt`.
3. Só isso. **Não precisa de Pi, DNS, Guia do Usuário nem nexHEN.**

**O que NÃO precisa refazer / baixar de novo:**
- O **autoloader** fica instalado (ícone na home) — você só **toca** nele.
- Os apps/emuladores em `/data/homebrew/` continuam no SSD; o `shadowmountplus` só **remonta** a cada boot.
- Jogos já transferidos pro SSD continuam lá.

> 💡 Dica: **desative o Rest mode** (Configurações → Sistema → Economia de energia) pra não cair o jailbreak sem querer. E lembre: **não atualizar firmware**, nunca.

> ⚠️ **Não tente automatizar com o servidor empurrando os payloads pela rede.** Sem nexHEN (que dá panic) isso não funciona direito e **buga o sistema**. O "automático" certo é a lista `autoload.txt` **dentro do autoloader**, rodando no próprio PS5.

---

## 🎮 Emuladores (homebrew) — o que são e como instalar

São **apps caseiros** do PS5 pra rodar seus próprios jogos antigos. Pré-requisito: PS5 já com **jailbreak (autoloader) + `shadowmountplus`** carregado (e o **`kstuff-ng-fastrace`**, que vários exigem).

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
1. Rode **manualmente** o `web-file-mgr-v1.18.elf` pelo **Payload Manager** da tela (ele abre uma UI web no PS5, porta **8888**).
   > Alternativa: `ps5upload` (também carregado na mão) pra enviar do PC/celular/navegador.
2. Pela UI, copie a **pasta inteira** (ex.: `PPSA98510/`) para **`/data/homebrew/`** no PS5.
3. Dê permissão **777** na pasta, se o app pedir (dá pra fazer no próprio `web-file-mgr`).
4. Com o **`shadowmountplus`** carregado, o app é detectado e aparece na **tela inicial**. Abra por lá.
5. Coloque seus jogos (dumps **seus**) na subpasta que o app usa (ex.: PSP em `PSP/GAME`; PS1 conforme o SwanStation pedir).

#### Caso B — instalador `.elf` (PSP `PS5SXPInstaller.elf`)
1. Rode o `PS5SXPInstaller.elf` **na mão**, pelo **Payload Manager** da tela (ele carrega localmente, no `127.0.0.1:9021`).
2. Ele instala o emulador sozinho; depois aparece na **tela inicial**.

#### Caso C — PS3 (`PPSA99303` + `PS3UPDAT.PUP`)
1. Instale a pasta como no **Caso A**.
2. Dentro do emulador, aponte/instale o **`PS3UPDAT.PUP`** (firmware oficial do PS3) — é **obrigatório** pra funcionar.

> ⚠️ **Lembre do ciclo:** os apps instalados em `/data/` ficam no SSD, mas pra **abrir** eles o console precisa estar **jailbroken na sessão atual**. Depois de cada reboot: toque no **ícone ElNino** (que sobe kstuff + shadowmount) e os emuladores voltam a abrir.

---

## 🏬 Lojas — instalação **manual** (método genérico)

> **Importante:** este projeto **não distribui lojas** e o servidor **não semeia nada** no seu PS5. Você baixa a loja que quiser **do projeto dela** e instala na mão. Prefira **homebrew/emuladores** e **backups dos jogos que você possui**.

Uma "loja" no PS5 normalmente vem como uma **pasta de app** (`PPSA…`, com `eboot.bin`/`sce_sys`). O jeito de instalar é o mesmo pra qualquer uma:

1. Com o PS5 jailbroken (ícone **ElNino**) e o **`shadowmountplus`** carregado, rode **na mão** o `web-file-mgr` (ou `ps5upload`) pelo **Payload Manager** da tela.
2. Pela UI dele, copie a **pasta da loja** (ex.: `PPSA#####/`) para **`/data/homebrew/`** no PS5.
3. Dê permissão **777** na pasta, se o app pedir.
4. O `shadowmountplus` detecta e a loja aparece na **tela inicial**. Abra por lá.
5. A cada reboot: toque no ícone **ElNino** (sobe kstuff + shadowmount) e a loja volta a aparecer.

> 💡 Onde pegar a loja: na **página oficial do projeto** (GitHub do autor) ou na comunidade **r/ps5homebrew**. Confira a fonte antes de instalar.

> 🗑️ **Posso apagar os arquivos depois de instalar?** Depende do que é:
> - **A pasta `PPSA…` dentro de `/data/homebrew/` → NÃO apague.** Ela *é* o app/loja instalado (o `shadowmountplus` lê ela a cada boot). Apagar = **desinstalar** (o ícone some).
> - **O arquivo instalador** (`.pkg`/`.zip`/`.7z` que você baixou pra instalar) → **o instalador normalmente NÃO é apagado sozinho.** A maioria dos instaladores do PS5 grava o jogo/app no lugar dele e **deixa o instalador intacto** ocupando espaço. Algumas lojas têm a opção **"apagar após instalar"** ou **perguntam** — se perguntou e você disse sim, tudo bem (o jogo já está instalado em outro lugar). Caso contrário: confirme que o app **abre** e depois **apague o instalador na mão** pelo `web-file-mgr`.
> - **`.pkg` de jogo (FPKG)** → ver a seção de `.pkg`: o `.pkg` "infla" na instalação e instala o jogo pra outro lugar; depois de instalado o `.pkg` **pode apagar** (é só o instalador).
>
> ⚠️ **Não ponha o instalador dentro da pasta do app** (`/data/homebrew/PPSA…/`). Se fizer, ao limpar apague **só o arquivo instalador** que você colocou — **nunca** os outros arquivos da pasta (`eboot.bin`, `sce_sys/`…), que são o app/loja em si. Melhor guardar instaladores **fora** de `/data/homebrew/` (num USB ou numa pasta tipo `/data/pkg/`).

### Lojas de **homebrew** legítimas (exemplos)
Estas são catálogos de **apps caseiros / emuladores** — não de jogos piratas:

- **ProsperoStore** (`PPSA99000`) — loja nativa de homebrew pro PS5, de código aberto (GPL-3.0), com catálogo assinado em `prosperostore.net`. Projeto: [github.com/darkxex/ProsperoStore](https://github.com/darkxex/ProsperoStore). Instala pelo método genérico acima (precisa de `shadowmountplus` + elfldr na `9021`, que você já tem).
- **RecompStore** (`PPSA92000`) — loja grátis de homebrew (GPL-3.0) que instala **ports recompilados**, emuladores, apps e ferramentas direto do console. Modelo **"bring your own disc"**: o port é só o "motor" — **você fornece a imagem do jogo que possui legalmente**. Site `recompstore.com`, projeto [github.com/elripalda/RecompStore](https://github.com/elripalda/RecompStore).
- **Solanum** — catálogo de homebrew/emuladores. Pegue na página oficial do projeto / r/ps5homebrew.

> ⚠️ **Segurança:** essas lojas avisam que o app pode ter **acesso total ao console** (ler/gravar fora da própria pasta). **Instale só se confiar no autor.**
> ⚖️ **Nota legal (recomps):** um port recompilado de um jogo comercial é **zona cinzenta** e varia por projeto/país. Use só com **jogos que você possui** (o próprio disco/imagem) — nenhuma loja te autoriza a baixar jogo pirata.

---

## 🎮 Jogos grátis (homebrew / open-source) — instalar pela rede

Dá pra jogar **de graça e legal**, sem pirataria. Exemplos **100% livres** (não precisam de nenhum arquivo de jogo comercial):

- **SuperTuxKart** (kart, tipo Mario Kart; ótimo pra criança) — [github.com/Marice/stk-ps5/releases](https://github.com/Marice/stk-ps5/releases) → baixe **`PPSA69421.zip`**.
- **Freedoom** (um DOOM completo e livre) — [github.com/lowbit/ps5-doom/releases](https://github.com/lowbit/ps5-doom/releases) (confira o **SHA-256** do release).
- Mais homebrew/open-source nas lojas **ProsperoStore/RecompStore** (SuperTuxKart, OpenRCT2 etc.).

> Portes "traga seu jogo" (DevilutionX/Diablo, EDuke32/Duke 3D, CrispyDoom…): o motor é livre, mas você fornece **os arquivos do jogo que possui**.

### Passo a passo: baixar no PC e instalar no PS5 (exemplo: SuperTuxKart)
A ideia é mandar o jogo **do seu PC pela rede** — a TV só é usada **uma vez** pra deixar o jailbreak rodando.

**No PC — baixar:**
1. Baixe **`PPSA69421.zip`** da página de releases.
2. **Descompacte** → sobra a pasta **`PPSA69421/`** (com `eboot.bin`, `sce_sys`…).

**No PS5 (na TV, uma vez):**
3. Aba **Mídia** → abra o **ícone ElNino** → sobe **kstuff** (espera ~40s) → **shadowmount**.
4. No **Payload Manager**, rode também o **`web-file-mgr`**.
5. Anote o **IP do PS5**: `Configurações → Rede → Status da conexão → Ver status` → **Endereço IP**.

**No PC — transferir (sem mexer na TV):**
6. Abra no navegador **`http://<IP_DO_PS5>:8888`** (UI do web-file-mgr).
7. Vá até **`/data/homebrew/`** e **envie a pasta `PPSA69421/` inteira** pra lá.
8. Dê **777** na pasta, se pedir.

**Jogar:**
9. O `shadowmount` detecta e o jogo **aparece na tela inicial** — é só abrir. 🎮
10. A cada boot: toque no **ícone ElNino** (sobe kstuff→shadowmount) e o jogo reaparece. O arquivo fica no SSD — **não precisa baixar de novo**.

> 💡 Sem rede boa? Use **USB exFAT**: copie `PPSA69421/` pro pendrive → espete no PS5 → mova pra `/data/homebrew/` pelo web-file-mgr ou Payload Manager.
> 💡 Se o jogo vier como **`.pkg`** (em vez de pasta), instale pelo **`ps5upload`** (`:9120`) ou pelo próprio web-file-mgr.

---

## 📥 Instalar `.pkg` (jogos FPKG, updates e DLC) + traduções

Muito conteúdo no PS5 vem como arquivo **`.pkg`**: o **jogo base**, os **updates** (correções) e os **DLC** (conteúdo extra — fases, personagens, roupas, expansões). O DLC **não é um jogo sozinho** — ele "cola" por cima do jogo base (mesmo *title ID*).

### Pré-requisito
O **`kstuff`** precisa estar carregado — é ele que faz o PS5 **aceitar `.pkg`** não-oficial. Sem kstuff, não instala. (ElNino → kstuff ≥40s → shadowmount, como sempre.)

### Instalar um `.pkg` pela rede (do PC)
1. Deixe o `.pkg` no PC (seu backup / conteúdo seu).
2. Rode **`web-file-mgr`** (ou `ps5upload`) e abra no navegador do PC: `http://<IP_DO_PS5>:8888`.
3. **Envie o `.pkg`** pro PS5 e clique em **Instalar**.
4. **Ordem:** **jogo base** → **update** (se houver) → **DLC** por último. O DLC só funciona com o jogo base (mesmo title ID) já instalado.

> Pelo `ps5upload` (`:9120`) é igual: do PC/celular você aponta o `.pkg` e ele instala remoto, com retomada se cair.

### Traduções (fan translation)
Alguns jogos não têm português (ou nem inglês); a comunidade faz **patches de tradução**. Dois formatos:

- **Como `.pkg`** (patch/update) → instala **igual a um DLC**, por cima do jogo base.
- **Como arquivos soltos** (mod) → você **copia os arquivos pra dentro da pasta do jogo** (pelo web-file-mgr), seguindo o README do projeto.

**Onde pegar tradução (legítimo):**
- **Jogos de emulador (retrô):** [romhacking.net](https://www.romhacking.net/?page=translations) / romhack.ing — eles dão o **patch** (`.ips`/`.xdelta`); você aplica no **seu ROM** com **Floating IPS (Flips)** ou **xdelta** no PC, e põe o ROM traduzido na pasta do emulador.
- **Jogos de PS4/PS5:** na **página/Discord do projeto** da tradução específica.

> ⚖️ **Regra de ouro:** patch/DLC/tradução só no **que é seu** (DLC que você comprou, jogo que você possui). Este guia **não** indica baixar jogo inteiro já pirata/traduzido.
> 💡 **Combine a versão:** tradução e update são feitos pra uma **versão específica** do jogo — se não bater, pode travar. E **faça backup** dos arquivos originais antes de substituir, pra poder desfazer.

---

## 💽 Espaço / rodar do HD externo em exFAT (sem encher o interno)

Se o **SSD interno está cheio**, o truque é **não instalar** os jogos — e sim **montá-los do HD externo**. O `shadowmountplus` roda o backup **direto do externo**, sem copiar nada pro interno.

### Por que "infla quase 2×" ao instalar `.pkg`
O `.pkg` é **comprimido**; instalar **descomprime** pro tamanho cheio. Se o `.pkg` e a instalação ficam **no mesmo disco**, você precisa de quase **2× o tamanho do jogo** de espaço livre. Solução: deixe o `.pkg` **no externo** — ou melhor, **monte em vez de instalar**.

> 🗑️ **Depois de instalar, o `.pkg` pode apagar** — ele é só o instalador; o jogo já ficou gravado. Isso recupera o espaço do pico de 2×. *(Diferente de uma pasta de app `PPSA…` em `/data/homebrew/`, que **é** o app e não se apaga.)*

### Formatar o HD externo em exFAT
**Por que exFAT?** O FAT32 não aceita arquivo maior que **4 GB** (jogo passa disso); o exFAT não tem esse limite.
- **Windows:** botão direito no drive → **Formatar** → sistema de arquivos **exFAT** → unidade de alocação **padrão**. *(apaga tudo)*
- **Mac:** Utilitário de Disco → **Apagar** → formato **ExFAT**.
- **Linux:** `sudo mkfs.exfat /dev/sdX1` (ou GParted).

### Pôr o jogo e montar (rodar do externo)
1. Na **raiz** do HD (pelo PC), crie a pasta **`etaHEN/games/`** (no PS5 vira `/mnt/usb0/etaHEN/games/`).
2. Coloque o backup lá, em um destes formatos:
   - **dump em pasta** (`CUSA#####/` com os arquivos) — mais simples;
   - **`.ffpkg`** (imagem única, formato preferido);
   - **`.exfat`** (imagem no container exFAT).
   - Caminho fora do padrão? Liste em **`/data/shadowmount/manual.lst`**.
3. Espete o HD no PS5 com **kstuff + shadowmount** carregados → ele **detecta, monta e o jogo aparece na tela inicial**, rodando **do externo**. Nada vai pro SSD interno.

> 💡 Jogos de **PS4** também rodam do externo (o "PS4 mount"), e **ROMs de emulador** também podem ficar no HD externo.
> 👉 Regra pro SSD cheio: **não instale `.pkg` no interno** — guarde os jogos como backup no **externo exFAT** e deixe o **shadowmount montar**.

---

## 💾 Guardar (backup) os saves dos seus jogos

Seus **saves** (progresso) são preciosos — e no PS5 **de fábrica você não consegue copiar save de jogo de PS5 pro pendrive** (só nuvem do PS Plus). Com o jailbreak, dá pra **exportar os saves pro USB/PC** usando homebrew. **Faça backup antes** de aplicar update/tradução/patch (que podem corromper o save).

> ✅ **Vale pra jogos originais também** — o save é **seu**. Pode fazer backup do progresso de **qualquer** jogo que você tenha (original em disco/digital ou backup). No modo normal online, o **PS Plus** também guarda na nuvem; no jailbreak (offline), use o save manager pro **USB/PC**.

### Ferramentas (homebrew de save)
Rode **na mão** (pelo Payload Manager), com o jailbreak ativo:
- **Garlic SaveManager** (+ *Garlic Save Companion*) — lista seus jogos/saves, troca de conta, exporta **encriptado** ou **descriptografado** pro USB e restaura.
- **PhX Save Tool** — faz backup dos saves escolhidos pro USB (vai pra `USB:/PhXSaveTool/backups/`) e restaura, inclusive entre contas/consoles.
- **PS5Save** — utilitário de backup pro USB, dá pra tirar "fotos" (snapshots) periódicas.

### Passo a passo (geral)
1. Ligue o PS5 → **ícone ElNino** (jailbreak + kstuff/shadowmount).
2. Rode o save manager (ex.: Garlic SaveManager) pelo **Payload Manager**.
3. Ele **lista seus jogos e saves** → escolha e **Exportar pro USB** (pendrive **exFAT**).
   - Ou puxe a pasta de backup pro PC pela **rede** (`web-file-mgr` em `:8888`).
4. **Restaurar:** no mesmo app, **Importar** do USB pro console.

### Encriptado × descriptografado
- **Encriptado** (imagem "crua") → preso à **sua conta**; ideal pra **restaurar no mesmo console/conta**. Mais simples e seguro.
- **Descriptografado** (arquivos abertos) → dá pra ler/editar/mover; pra usar em **outra conta** precisa ser **re-assinado**.

> ⚠️ **Ordem importa:** restaurar save **depois** do jailbreak pode, em alguns casos, **reiniciar o console e derrubar o jailbreak**. Faça o backup/restore **logo que ligar** (jailbreak fresco), antes de carregar um monte de coisa.
> 💡 Guarde os backups em lugar seguro (o próprio HD externo exFAT, ou copie pro PC). Assim, se precisar reinstalar um jogo, seu progresso volta.

---

## 🎛️ Cheats e patches de jogo (`.mc4`)

Arquivos **`.mc4`** são **cheats/patches** — não são jogo nem payload. É o formato de cheat da cena (GoldHEN/etaHEN): por dentro é criptografado, e contém **edições de memória** (cada cheat tem "ligado/desligado"). Servem, por exemplo, pra **destravar FPS** ou alternar **modo qualidade/desempenho**.

### Lendo o nome do arquivo
`PPSA38500_01.003.001_modo_qualidade_v2.mc4`:
- **`PPSA38500`** = title ID do **jogo** · **`01.003.001`** = **versão do jogo** · **`modo_qualidade`/`modo_desempenho`** = o que faz · **`v2`** = versão do patch.

### Como usar (geral)
1. Jogo instalado/montado + jailbreak ativo.
2. Rode **na mão** um **payload de cheats** (ex.: **CheatRunner** / **Prospero Manager**, ou o menu de cheats do HEN).
3. Copie o `.mc4` pra **pasta de cheats** desse tool (pela rede, via `web-file-mgr`) — veja o caminho no README do tool.
4. Abra o jogo, chame o **menu de cheats** e **ative** o patch (qualidade ou desempenho).

> ⚠️ **A versão tem que bater:** o patch é feito pra uma **versão exata** do jogo (`01.003.001` aqui). Se o jogo estiver em outra versão, os offsets mudam e **não funciona / pode travar**.
> ⚠️ É modificação na **sua** cópia do jogo — use só no que é seu. Cada `.mc4` só serve pro **jogo (title ID) específico** dele.

---

## 🚀 Melhorar o FPS — FGNG (frame generation)

O **FGNG** ("FrameGen NextGeneration") gera **quadros extras** pra deixar o jogo mais fluido (30→60, 60→120). É **por jogo** (existe um build do FGNG pra cada jogo). Tem **duas engines**:

- **FSR3** — vem junto, **não precisa de arquivo nenhum**. É o jeito fácil de testar.
- **MOTION (LSFG 4.0)** — a melhor, mas usa a tecnologia do **Lossless Scaling** (app **pago**). Precisa de um arquivo **`lsfg4.ngp`** que **você gera da sua própria cópia** do Lossless Scaling.

### Gerar o `lsfg4.ngp` (no PC) — resumo
Precisa do **Lossless Scaling** (Steam) com a `Lossless.dll` na versão certa + **WSL/Linux**. Você baixa o "kit" do projeto FGNG e roda o `make-pack.sh`, que lê a sua `Lossless.dll` e gera o `lsfg4.ngp`. (Siga o `docs/LSFG4.md` do projeto.)

> ⚖️ **Não compartilhe o `lsfg4.ngp`** — ele contém partes do Lossless Scaling (pago). Cada um gera o seu. Por isso ele **não** está neste repositório (está no `.gitignore`).

### Instalar o `lsfg4.ngp` no PS5
1. **Com o jogo fechado**, copie o seu `lsfg4.ngp` para **`/data/ps5-fg-ng/lsfg4.ngp`** (pelo `web-file-mgr`, ou por FTP na `:2121`).
2. Carregue o payload do FGNG do jogo (ex.: `ps5-fg-ng-1.0.0-lsfg4.elf`) **na mão**, pelo Payload Manager.
3. **Só então abra o jogo** — o arquivo é verificado **uma vez**, na inicialização, então tem que estar no lugar antes.
4. No jogo: **Settings → FGNG Settings → Generator = MOTION** (o `FSR3` é a outra engine; dá pra alternar).

### Conferir / limitações
- Conferir: leia **`/data/ps5-fg-ng/status.txt`** → deve dizer **`lsfg4=state 3 (on…)`** e `pack 3840x2160`.
- **Limitações:** só **4K** e só **SDR** (sem HDR); HUD/minimapa entram na "mexida". Desempenho varia (PS5 Pro aguenta melhor).
- **Reverter:** Generator = FSR3, ou apague `/data/ps5-fg-ng/lsfg4.ngp` e reinicie o jogo.

> 💡 Só quer testar frame generation sem complicação? Use o **FSR3** — não precisa do `lsfg4.ngp` nem do Lossless Scaling.

---

## O que dá pra fazer depois

- Homebrew e apps da comunidade (abertos pelo `shadowmountplus`, na home; ou por uma loja de homebrew como a ProsperoStore).
- Emuladores (retro).
- Backups dos jogos **que você possui** (incl. rodar backups de **PS4** a partir de HD externo).
- **Frame generation** (ex.: FGNG) — "suaviza" o jogo gerando quadros (30→60/120); por jogo.
- **Controle de temperatura / ventoinha** — há homebrew (ex.: gerenciadores "Prospero"/fan) pra monitorar temp e FPS. *(Não é cura garantida pra reinícios — a causa mais comum de KP aqui é o nexHEN.)*
- Backup de saves e ativação de conta (homebrew próprios).
- Gerenciar arquivos (via `web-file-mgr` / `ps5upload`, carregados na mão).
- Linux / experimentos (dependendo do estado da chain).

> 🔒 **Nota de segurança:** com o PS5 jailbroken **e online**, serviços de homebrew (FTP, loader na `9021`, UIs web) ficam acessíveis na **rede local**. Num Wi-Fi compartilhado, há homebrew de **DNS/firewall** (ex.: "NanoDNS") pra proteger o console de acessos externos. O nosso DNS já bloqueia a PSN; se a rede não for só sua, vale reforçar isso.

### ⚠️ Limitações reais no 14.x (importante)
- O **kstuff oficial** não vai além do 13.60 — por isso usamos o **`kstuff-ng-fastrace`** (fork que **funciona** no 14.x) pra PS4 FPKG. É ele, e **não** o nexHEN, que destrava isso.
- **nexHEN** é instável aqui (**kernel panic**) — fora do fluxo.
- O jailbreak em si é instável no 14.x (várias tentativas). Nada de atualizar "pra ver se melhora" — você perde a janela.

---

## Onde achar os arquivos e guias atualizados

A cena muda rápido — confie na **fonte viva**, não neste md:

**A chain do seu firmware (ElNino, 14.00–14.42):**
- [eymenhuda/elnino — PS5 Jailbreak 14.00…14.23…14.42 (GitHub)](https://github.com/eymenhuda/elnino) · host: https://eymenhuda.github.io/elnino/
- [amrly02/elnino-autoloader — cacheia e roda ElNino offline em 14.00–14.42 (GitHub)](https://github.com/amrly02/elnino-autoloader)

**Loader de payloads (e nota sobre enablers):**
- [ps5-payload-dev/elfldr — ELF loader, carrega payloads no `127.0.0.1:9021` (GitHub)](https://github.com/ps5-payload-dev/elfldr)
- ⚠️ **nexHEN:** existe (v1.50 cobre 14.00–14.42), mas aqui **dá kernel panic com frequência** — **fora do fluxo**. O caminho recomendado é **autoloader + kstuff-ng-fastrace + shadowmountplus**, sem enabler residente.
- [etaHEN — AIO HEN payload (GitHub)](https://github.com/etaHEN/etaHEN) — oficial **não** cobre 14.x; build experimental só 14.00/14.10.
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
- **Enabler:** **evite o nexHEN** (dá kernel panic). O fluxo testado aqui é **autoloader → kstuff-ng-fastrace (≥40 s) → shadowmountplus**, sem enabler residente. O **etaHEN** oficial não cobre 14.x.
- Sony lançou o **14.42 em 15/dez/2026** (só correções de segurança) — e ele também já caiu, então não há pressa pra atualizar: **não atualize**.
- Fontes são majoritariamente **comunidade/notícia**, não Sony. Antes de executar, **leia os READMEs do ElNino e do autoloader** pra pegar os arquivos e a ordem exata.

---

*Gerado/revisado em 2026-12-30 com pesquisa. O estado da cena muda em dias — confirme nos repositórios antes de rodar.*
