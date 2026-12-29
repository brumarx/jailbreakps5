#!/usr/bin/env node
// sender.js — porta cross-platform do send-payloads.sh (Node puro, sem deps).
// Espera o loader do nexHEN aparecer na LAN (:9021), envia os payloads na ordem
// segura com delays (kstuff por ÚLTIMO) e só rearma quando o console sai do ar
// (nunca manda kstuff 2x na mesma sessão).
const net = require('net');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.ELNINO_PORT || 9021);
const IP = process.env.ELNINO_IP || '192.168.1.70';
const SUBNET = process.env.ELNINO_SUBNET || IP.split('.').slice(0, 3).join('.');
const DIR = process.env.ELNINO_PAYLOADS_DIR || path.join(__dirname, '..', 'payloads');
const DRY = process.argv.includes('--dry-run');

// SO kstuff + shadowmount no automatico (pra nao sobrecarregar); resto na mao.
// kstuff primeiro, espera >= 40s (demora a carregar); depois shadowmount.
// nexHEN NAO entra (costuma dar kernel panic). ESTE sender e so fallback: no fluxo
// normal os payloads sobem pelo autoload.txt do autoloader, no proprio console.
const SEQ = [
  ['kstuff-ng-fastrace.elf', 40000],
  ['shadowmountplus.elf', 0],
];
const SETTLE = 5000, RETRIES = 8, RETRY_WAIT = 3000, POST_SETTLE = 60000, OFFLINE_CONFIRM = 30000;

const log = (m) => console.log(`[${new Date().toISOString()}] sender: ${m}`);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function portOpen(ip, timeout = 1000) {
  return new Promise((resolve) => {
    const s = net.connect({ host: ip, port: PORT });
    let done = false;
    const finish = (v) => { if (!done) { done = true; s.destroy(); resolve(v); } };
    s.setTimeout(timeout);
    s.once('connect', () => finish(true));
    s.once('timeout', () => finish(false));
    s.once('error', () => finish(false));
  });
}

async function findPs5() {
  const checks = [];
  for (let i = 2; i <= 254; i++) {
    const ip = `${SUBNET}.${i}`;
    checks.push(portOpen(ip).then((ok) => (ok ? ip : null)));
  }
  const hits = (await Promise.all(checks)).filter(Boolean);
  return hits[0] || null;
}

function sendFile(ip, file) {
  return new Promise((resolve) => {
    const full = path.join(DIR, file);
    if (!fs.existsSync(full)) { log(`MISSING ${file} — pulando`); return resolve(false); }
    const s = net.connect({ host: ip, port: PORT });
    let done = false;
    const finish = (v) => { if (!done) { done = true; resolve(v); } };
    s.once('connect', () => fs.createReadStream(full).pipe(s));
    s.once('close', () => finish(true));
    s.once('error', () => { s.destroy(); finish(false); });
  });
}

async function sendOne(ip, file) {
  for (let n = 1; n <= RETRIES; n++) {
    if (DRY) { log(`[dry-run] mandaria ${file}`); return true; }
    if (await sendFile(ip, file)) { log(`enviado ${file}`); return true; }
    log(`loader ocupado p/ ${file}, tentativa ${n}/${RETRIES}`);
    await sleep(RETRY_WAIT);
  }
  log(`FALHOU ${file}`);
  return false;
}

async function main() {
  log(`up. dir=${DIR} subnet=${SUBNET}.0/24 port=${PORT}${DRY ? ' (DRY-RUN)' : ''}`);
  for (;;) {
    log(`procurando loader em :${PORT} ...`);
    let ip = null;
    while (!ip) { ip = await findPs5(); if (!ip) await sleep(4000); }
    log(`PS5 em ${ip} — settle ${SETTLE / 1000}s`);
    await sleep(SETTLE);

    if (fs.existsSync(path.join(DIR, '..', '.send-disabled'))) {
      log('ENVIO DESLIGADO (.send-disabled existe): só nexHEN (teste de estabilidade)');
    } else {
      for (const [file, delay] of SEQ) {
        await sendOne(ip, file);
        if (delay > 0) await sleep(delay);
      }
      log(`sequência completa para ${ip}`);
    }
    if (DRY) return;

    await sleep(POST_SETTLE);
    log(`rearme: console precisa ficar offline ${OFFLINE_CONFIRM / 1000}s`);
    let down = 0;
    while (down < OFFLINE_CONFIRM) {
      down = (await portOpen(ip)) ? 0 : down + 5000;
      await sleep(5000);
    }
    log('console offline confirmado — rearmando');
  }
}
main();
