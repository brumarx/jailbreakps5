#!/usr/bin/env node
// elnino-all.js — orquestrador cross-platform (Windows/macOS/Linux). Sobe só o
// necessário para instalar o autoloader (1ª vez): host (DNS+página) e o
// servidor HTTP que serve o autoloader .elf. NÃO empurra payloads nem semeia
// lojas (bugava e distribuía conteúdo indevido) — instalação é manual, via
// links do tutorial. Se um componente cair, encerra todos e sai (code 1).
const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');

const HERE = __dirname;
const ROOT = path.join(HERE, '..');        // elnino/
const REPO = path.join(ROOT, '..');        // raiz do projeto

const IP = process.env.ELNINO_IP || '192.168.1.70';
const UPSTREAM = process.env.ELNINO_UPSTREAM || '192.168.1.1';
const SUBNET = process.env.ELNINO_SUBNET || IP.split('.').slice(0, 3).join('.');
const STORES = process.env.ELNINO_STORES_DIR || path.join(REPO, 'LOJAS');

const env = { ...process.env, ELNINO_IP: IP, ELNINO_UPSTREAM: UPSTREAM, ELNINO_SUBNET: SUBNET, ELNINO_STORES_DIR: STORES };

const cert = path.join(ROOT, 'certs', 'localhost.pem');
if (!fs.existsSync(cert)) {
  console.error(`
[elnino-all] ERRO: certificado nao encontrado em ${cert}
Gere-o (precisa de openssl):
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -keyout key.pem -out crt.pem -subj "/CN=manuals.playstation.net"
  Windows:      copy /b key.pem+crt.pem elnino\\certs\\localhost.pem
  Linux/macOS:  cat key.pem crt.pem > elnino/certs/localhost.pem
`);
  process.exit(1);
}

const node = process.execPath;
const specs = [
  ['host', [path.join(HERE, 'host.js'), '--ip', IP, '--upstream', UPSTREAM, '--log', path.join(ROOT, 'host.log')]],
  ['payloads', [path.join(HERE, 'serve-payloads.js'), '--ip', IP, '--port', '8080', '--root', path.join(ROOT, 'payloads')]],
  // sender (push de payloads) e seeder (seed de lojas) removidos de propósito —
  // bugavam e distribuíam conteúdo indevido. Instalação é manual, via links.
];

const kids = [];
let down = false;
function shutdown(code) {
  if (down) return;
  down = true;
  for (const k of kids) { try { k.kill(); } catch (e) {} }
  process.exit(code);
}

console.log(`[elnino-all] ip=${IP} upstream=${UPSTREAM} subnet=${SUBNET}.0/24 lojas=${STORES}`);
for (const [name, args] of specs) {
  const p = spawn(node, args, { cwd: ROOT, env, stdio: 'inherit' });
  kids.push(p);
  p.on('exit', (c) => { console.error(`[elnino-all] ${name} saiu (code ${c}) — encerrando tudo`); shutdown(1); });
  p.on('error', (e) => { console.error(`[elnino-all] ${name} erro: ${e.message}`); shutdown(1); });
}
process.on('SIGINT', () => shutdown(0));
process.on('SIGTERM', () => shutdown(0));
