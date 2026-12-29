# Hospedar no Windows (sem Raspberry Pi / sem Linux)

Dá pra rodar tudo no próprio PC Windows. O "cérebro" é Node, então o `.bat` abaixo sobe DNS + página do exploit + servidor de payloads + envio automático + lojas — igual ao Pi.

## 1. Node.js
Instale o Node LTS: https://nodejs.org (next-next-finish). Confirme no Prompt:
```
node -v
```

## 2. Baixar o projeto + binários
- Baixe este repositório (botão **Code → Download ZIP**) e extraia, ou `git clone`.
- Baixe os binários em **https://gofile.io/d/aqTwDvcS** e coloque:
  - os `.elf` em `elnino\payloads\`
  - o resto em `PAYLOADS\`, `EMULADORES\`, `LOJAS\`

## 3. Certificado TLS
Precisa do `openssl` (vem no **Git for Windows** — https://git-scm.com — ou `winget install ShiningLight.OpenSSL`). No Prompt, dentro da pasta do projeto:
```
openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -keyout key.pem -out crt.pem -subj "/CN=manuals.playstation.net"
copy /b key.pem+crt.pem elnino\certs\localhost.pem
del key.pem crt.pem
```

## 4. Descobrir o IP do PC
No Prompt: `ipconfig` → anote o **Endereço IPv4** (ex.: `192.168.1.70`) e o **Gateway Padrão** (seu roteador).

## 5. Ajustar e rodar
- Abra `windows\start.bat` no Bloco de Notas e ponha o **IP do PC** em `ELNINO_IP` e o **roteador** em `ELNINO_UPSTREAM`.
- **Clique com o botão direito em `start.bat` → Executar como administrador** (as portas 53/443 exigem admin).
- Na 1ª vez o **Firewall do Windows** vai perguntar — clique **Permitir acesso** (redes privadas).

## 6. No PS5
`Configurações → Rede → Configurar conexão → Avançado → DNS Manual → Primário = IP do PC` (secundário vazio). Depois abra `Configurações → Guia do usuário` e aguarde. Se falhar, reabra o Guia (o ElNino é instável; 2–5 tentativas é normal).

## 7. (Opcional) subir no boot do Windows
Agendador de Tarefas → Criar Tarefa → "Executar com privilégios mais altos" → Disparador "Ao fazer logon" → Ação: iniciar `windows\start.bat`.

## Observações
- Mantenha a janela do `start.bat` **aberta** enquanto usa (ela reinicia sozinha se cair).
- Deixe o PC e o PS5 na **mesma rede**. Não atualize o firmware do PS5.
- É o mesmo comportamento do Pi; só muda que no Windows não há systemd — quem orquestra é o `node tools\elnino-all.js` (chamado pelo `.bat`).
