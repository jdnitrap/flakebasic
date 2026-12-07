#!/usr/bin/env python3
"""Design B sidecar: serve named secrets to fleet hosts over the mesh.

Auth: Authorization: Bearer <token> matched to /var/lib/fleet-secrets/tokens/<hostname>
Secrets: secrets/common/<name> plus secrets/hosts/<hostname>/<name>
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse


def load_tokens(tokens_dir: Path) -> dict[str, str]:
    out: dict[str, str] = {}
    if not tokens_dir.is_dir():
        return out
    for path in tokens_dir.iterdir():
        if not path.is_file() or path.name.startswith("."):
            continue
        token = path.read_text(encoding="utf-8").strip()
        if token:
            out[token] = path.name
    return out


def collect_secrets(store: Path, hostname: str) -> dict[str, str]:
    secrets: dict[str, str] = {}
    common = store / "secrets" / "common"
    host = store / "secrets" / "hosts" / hostname
    for directory in (common, host):
        if not directory.is_dir():
            continue
        for path in directory.iterdir():
            if not path.is_file() or path.name.startswith("."):
                continue
            secrets[path.name] = path.read_text(encoding="utf-8")
    return secrets


class Handler(BaseHTTPRequestHandler):
    store: Path
    tokens_dir: Path

    def log_message(self, fmt: str, *args) -> None:
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))

    def _json(self, code: int, body: dict) -> None:
        data = json.dumps(body).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _auth_host(self) -> str | None:
        header = self.headers.get("Authorization", "")
        if not header.startswith("Bearer "):
            return None
        token = header[len("Bearer ") :].strip()
        if not token:
            return None
        return load_tokens(self.tokens_dir).get(token)

    def do_GET(self) -> None:  # noqa: N802
        path = urlparse(self.path).path.rstrip("/") or "/"
        if path == "/health":
            self._json(200, {"ok": True})
            return

        host = self._auth_host()
        if host is None:
            self._json(401, {"error": "unauthorized"})
            return

        if path == "/v1/secrets":
            secrets = collect_secrets(self.store, host)
            # Values included — machine is authenticated on the mesh.
            self._json(200, {"host": host, "secrets": secrets})
            return

        if path.startswith("/v1/secrets/"):
            name = path[len("/v1/secrets/") :]
            if not name or "/" in name or name.startswith("."):
                self._json(400, {"error": "bad secret name"})
                return
            secrets = collect_secrets(self.store, host)
            if name not in secrets:
                self._json(404, {"error": "not found", "name": name})
                return
            self._json(200, {"host": host, "name": name, "value": secrets[name]})
            return

        self._json(404, {"error": "not found"})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--store", default="/var/lib/fleet-secrets")
    parser.add_argument("--listen", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8081)
    args = parser.parse_args()

    store = Path(args.store)
    tokens_dir = store / "tokens"
    store.mkdir(parents=True, exist_ok=True)
    tokens_dir.mkdir(parents=True, exist_ok=True)
    (store / "secrets" / "common").mkdir(parents=True, exist_ok=True)
    (store / "secrets" / "hosts").mkdir(parents=True, exist_ok=True)

    Handler.store = store
    Handler.tokens_dir = tokens_dir
    server = ThreadingHTTPServer((args.listen, args.port), Handler)
    print(f"fleet-secrets-sidecar listening on {args.listen}:{args.port} store={store}", flush=True)
    server.serve_forever()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
