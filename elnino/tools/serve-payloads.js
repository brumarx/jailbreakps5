#!/usr/bin/env node
// Minimal plain-HTTP static server for the PS5 payloads directory.
// Plain HTTP (no TLS, no gzip) so the PS5's ELF loader can fetch .elf files
// with a correct Content-Length and no content-encoding surprises.
const http = require('http');
const fs = require('fs');
const path = require('path');
const { parseArgs } = require('util');

const { values: a } = parseArgs({
  options: {
    ip: { type: 'string' },
    port: { type: 'string', default: '8080' },
    root: { type: 'string', default: '.' },
  },
});

const root = path.resolve(a.root);
const bind = a.ip || '0.0.0.0';
const port = Number(a.port);

const MIME = {
  '.elf': 'application/octet-stream',
  '.bin': 'application/octet-stream',
  '.self': 'application/octet-stream',
  '.json': 'application/json; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
};

http
  .createServer((req, res) => {
    let pathname;
    try {
      pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    } catch (e) {
      res.writeHead(400);
      res.end('bad request');
      return;
    }
    const file = path.resolve(path.join(root, pathname));
    if (file !== root && !file.startsWith(root + path.sep)) {
      res.writeHead(403);
      res.end('forbidden');
      return;
    }
    fs.stat(file, (err, stat) => {
      if (err || !stat.isFile()) {
        res.writeHead(404, { 'Content-Type': 'text/plain' });
        res.end('not found');
        return;
      }
      console.log(`[${new Date().toISOString()}] ${req.method} ${pathname} ${stat.size}`);
      res.writeHead(200, {
        'Content-Length': stat.size,
        'Content-Type': MIME[path.extname(file).toLowerCase()] || 'application/octet-stream',
        'Cache-Control': 'no-store',
      });
      if (req.method === 'HEAD') {
        res.end();
        return;
      }
      fs.createReadStream(file).pipe(res);
    });
  })
  .listen(port, bind, () => {
    console.log(`payloads http ${bind}:${port} root=${root}`);
  });
