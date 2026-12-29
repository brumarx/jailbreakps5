#!/usr/bin/env node
// seeder.js — porta cross-platform do seed-stores (Node puro, sem deps, com um
// cliente FTP mínimo embutido). Espera o FTP do nexHEN (:2121), copia a pasta
// LOJAS/ para /data/homebrew/backports do PS5 (idempotente: pula o que já tem o
// mesmo tamanho) e rearma só quando o console sai do ar.
const net = require('net');
const fs = require('fs');
const path = require('path');

const FTP_PORT = Number(process.env.ELNINO_FTP_PORT || 2121);
const IP = process.env.ELNINO_IP || '192.168.1.70';
const SUBNET = process.env.ELNINO_SUBNET || IP.split('.').slice(0, 3).join('.');
const LOCAL = process.env.ELNINO_STORES_DIR || path.join(__dirname, '..', '..', 'LOJAS');
const REMOTE = process.env.ELNINO_STORES_REMOTE || '/data/homebrew/backports';
const SETTLE = 8000, OFFLINE_CONFIRM = 30000;

const log = (m) => console.log(`[${new Date().toISOString()}] seeder: ${m}`);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ---------- cliente FTP mínimo ----------
class FTP {
  connect(host, port) {
    this.host = host;
    this.buf = '';
    this.waiters = [];
    return new Promise((resolve, reject) => {
      this.c = net.connect({ host, port });
      this.c.setEncoding('utf8');
      this.c.on('data', (d) => this._onData(d));
      this.c.once('error', reject);
      this._reply().then((r) => (r.code < 400 ? resolve() : reject(new Error(r.text))));
    });
  }
  _onData(d) {
    this.buf += d;
    let m;
    // resposta completa: linha "NNN texto" (espaço após o código)
    while ((m = this.buf.match(/(^|\n)(\d{3}) [^\n]*\n/))) {
      const end = this.buf.indexOf('\n', this.buf.indexOf(m[2] + ' ')) + 1;
      const chunk = this.buf.slice(0, end);
      this.buf = this.buf.slice(end);
      const w = this.waiters.shift();
      if (w) w({ code: Number(m[2]), text: chunk.trim() });
    }
  }
  _reply() { return new Promise((res) => this.waiters.push(res)); }
  async cmd(line) { this.c.write(line + '\r\n'); return this._reply(); }
  async login() { await this.cmd('USER anonymous'); await this.cmd('PASS anonymous@'); await this.cmd('TYPE I'); }
  async mkd(p) { try { await this.cmd('MKD ' + p); } catch (e) {} }
  async ensureDirs(p) {
    const parts = p.split('/').filter(Boolean);
    let cur = '';
    for (const part of parts) { cur += '/' + part; await this.mkd(cur); }
  }
  async size(p) { const r = await this.cmd('SIZE ' + p); return r.code === 213 ? Number(r.text.split(' ')[1]) : -1; }
  async stor(localFile, remotePath) {
    const pasv = await this.cmd('PASV');
    const m = pasv.text.match(/\((\d+),(\d+),(\d+),(\d+),(\d+),(\d+)\)/);
    if (!m) throw new Error('PASV falhou: ' + pasv.text);
    const dport = Number(m[5]) * 256 + Number(m[6]);
    const data = net.connect({ host: this.host, port: dport });
    await new Promise((res, rej) => { data.once('connect', res); data.once('error', rej); });
    const storReply = this._reply(); // 150
    this.c.write('STOR ' + remotePath + '\r\n');
    await storReply;
    await new Promise((res, rej) => {
      fs.createReadStream(localFile).pipe(data);
      data.once('close', res);
      data.once('error', rej);
    });
    await this._reply(); // 226
  }
  quit() { try { this.c.write('QUIT\r\n'); this.c.end(); } catch (e) {} }
}

// ---------- scan / seed ----------
function portOpen(ip, port, timeout = 1000) {
  return new Promise((resolve) => {
    const s = net.connect({ host: ip, port });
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
    checks.push(portOpen(ip, FTP_PORT).then((ok) => (ok ? ip : null)));
  }
  return (await Promise.all(checks)).filter(Boolean)[0] || null;
}

async function putTree(ftp, localDir, remoteDir) {
  await ftp.ensureDirs(remoteDir);
  let sent = 0;
  for (const name of fs.readdirSync(localDir).sort()) {
    const lp = path.join(localDir, name);
    const rp = remoteDir + '/' + name;
    const st = fs.statSync(lp);
    if (st.isDirectory()) sent += await putTree(ftp, lp, rp);
    else if (st.isFile()) {
      if ((await ftp.size(rp)) === st.size) { continue; }
      await ftp.stor(lp, rp);
      log(`enviado ${rp} (${st.size} bytes)`);
      sent++;
    }
  }
  return sent;
}

async function seed(ip) {
  const ftp = new FTP();
  await ftp.connect(ip, FTP_PORT);
  await ftp.login();
  log(`copiando ${LOCAL} -> ${ip}:${FTP_PORT}${REMOTE}`);
  const n = await putTree(ftp, LOCAL, REMOTE);
  ftp.quit();
  log(`seed completo: ${n} arquivo(s) enviados (resto já presente)`);
}

async function probe() {
  const ip = await findPs5();
  if (!ip) { log('probe: nenhum FTP encontrado'); return; }
  const ftp = new FTP();
  await ftp.connect(ip, FTP_PORT);
  await ftp.login();
  const sz = await ftp.size(REMOTE + '/BlackBox-2.1.8.exfat');
  log(`probe OK: ${ip} login ok, SIZE ${REMOTE}/BlackBox-2.1.8.exfat = ${sz}`);
  ftp.quit();
}

async function main() {
  if (process.argv.includes('--probe')) { try { await probe(); } catch (e) { log('probe erro: ' + (e && e.message)); } return; }
  if (!fs.existsSync(LOCAL)) { log(`pasta local não existe: ${LOCAL} — nada a fazer`); return; }
  log(`up. local=${LOCAL} remote=${REMOTE} ftp=:${FTP_PORT} subnet=${SUBNET}.0/24`);
  for (;;) {
    log(`procurando FTP em :${FTP_PORT} ...`);
    let ip = null;
    while (!ip) { ip = await findPs5(); if (!ip) await sleep(4000); }
    log(`PS5 FTP em ${ip} — settle ${SETTLE / 1000}s`);
    await sleep(SETTLE);
    try { await seed(ip); } catch (e) { log('erro no seed: ' + (e && e.message)); }

    let down = 0;
    while (down < OFFLINE_CONFIRM) {
      down = (await portOpen(ip, FTP_PORT)) ? 0 : down + 5000;
      await sleep(5000);
    }
    log('console offline — rearmando');
  }
}
main();
