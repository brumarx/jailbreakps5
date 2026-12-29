#!/usr/bin/env python3
"""Idempotently seed PS5 homebrew "stores"/images onto the console's /data via
nexHEN's FTP (default port 2121). Files already present with the same size are
skipped, so this is safe to run every boot: the first jailbroken boot copies
them, later boots are no-ops (the content persists on /data).

Targets ShadowMount+'s documented fallback scan root (/data/homebrew/backports):
drop images or app folders there and ShadowMount mounts/registers them.

Usage:
  seed-stores.py --host 192.168.1.61 --port 2121 \
                 --local /home/brmx/ps5/LOJAS \
                 --remote /data/homebrew/backports
"""
import argparse, ftplib, os, sys


def ensure_dirs(ftp, remote):
    parts = [p for p in remote.strip("/").split("/") if p]
    cur = ""
    for p in parts:
        cur += "/" + p
        try:
            ftp.mkd(cur)
        except ftplib.error_perm:
            pass  # already exists


def remote_size(ftp, path):
    try:
        return ftp.size(path)
    except Exception:
        return None


def put_file(ftp, local, remote):
    lsize = os.path.getsize(local)
    rsize = remote_size(ftp, remote)
    if rsize == lsize:
        print(f"  skip (same size) {remote}")
        return 0
    with open(local, "rb") as fh:
        ftp.storbinary("STOR " + remote, fh, blocksize=1 << 20)
    print(f"  sent {remote} ({lsize} bytes)")
    return 1


def put_tree(ftp, local_dir, remote_dir):
    ensure_dirs(ftp, remote_dir)
    sent = 0
    for name in sorted(os.listdir(local_dir)):
        lp = os.path.join(local_dir, name)
        rp = remote_dir + "/" + name
        if os.path.isdir(lp):
            sent += put_tree(ftp, lp, rp)
        elif os.path.isfile(lp):
            sent += put_file(ftp, lp, rp)
    return sent


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", required=True)
    ap.add_argument("--port", type=int, default=2121)
    ap.add_argument("--local", required=True, help="local dir whose contents to seed")
    ap.add_argument("--remote", default="/data/homebrew/backports")
    ap.add_argument("--timeout", type=int, default=15)
    a = ap.parse_args()

    if not os.path.isdir(a.local):
        print(f"local dir not found: {a.local}", file=sys.stderr)
        return 2

    try:
        ftp = ftplib.FTP()
        ftp.connect(a.host, a.port, timeout=a.timeout)
        ftp.login()
    except Exception as e:
        print(f"FTP connect failed {a.host}:{a.port}: {e!r}", file=sys.stderr)
        return 1

    print(f"seeding {a.local} -> {a.host}:{a.port}{a.remote}")
    try:
        sent = put_tree(ftp, a.local, a.remote)
    finally:
        try:
            ftp.quit()
        except Exception:
            pass
    print(f"done: {sent} file(s) uploaded (others already present)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
