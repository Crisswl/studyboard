#!/usr/bin/env python3
"""Minimal self-hosted sync server for StudyBoard.

Protocol (matching lib/features/sync/data/sync_remote.dart):
  GET  <any-path>  -> 200 with the stored snapshot JSON, or 404 if none exists.
  PUT  <any-path>  -> stores the request body (a StudyBoard snapshot JSON).
  GET  /health     -> {"status": "ok"} for connectivity checks.

Each path is an independent namespace, so you can run one server for several
people or terms by giving each one a different URL path. If --token is set,
requests must include `Authorization: Bearer <token>`.

Standard library only: no pip install needed.
"""

from __future__ import annotations

import argparse
import hashlib
import hmac
import json
import os
import sys
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

MAX_BODY_BYTES = 128 * 1024 * 1024
LOCK = threading.Lock()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="StudyBoard self-hosted sync server (GET/PUT snapshots).",
    )
    parser.add_argument("--host", default="127.0.0.1", help="bind address (default: 127.0.0.1)")
    parser.add_argument("--port", type=int, default=8787, help="port (default: 8787)")
    parser.add_argument(
        "--data-dir",
        default=os.environ.get("STUDYBOARD_SYNC_DATA", "./studyboard-sync-data"),
        help="directory where snapshots are stored (default: ./studyboard-sync-data)",
    )
    parser.add_argument(
        "--token",
        default=os.environ.get("STUDYBOARD_SYNC_TOKEN", ""),
        help="optional bearer token required from clients (env: STUDYBOARD_SYNC_TOKEN)",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    data_dir = Path(args.data_dir).expanduser().resolve()
    data_dir.mkdir(parents=True, exist_ok=True)
    token = args.token.strip()

    class Handler(BaseHTTPRequestHandler):
        server_version = "StudyBoardSync/1.0"

        def log_message(self, fmt: str, *values: object) -> None:
            sys.stderr.write("studyboard-sync: " + (fmt % values) + "\n")

        def _cors(self) -> None:
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, PUT, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "Authorization, Content-Type")
            self.send_header("Access-Control-Max-Age", "86400")

        def _no_store_headers(self) -> None:
            self.send_header("Cache-Control", "no-store")
            self.send_header("X-Content-Type-Options", "nosniff")
            self.send_header("Referrer-Policy", "no-referrer")

        def _json(self, status: int, payload: dict) -> None:
            body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self._cors()
            self._no_store_headers()
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def _authorized(self) -> bool:
            if not token:
                return True
            header = self.headers.get("Authorization", "").strip()
            expected = f"Bearer {token}"
            # Constant-time comparison avoids leaking the token through timing.
            return hmac.compare_digest(
                header.encode("utf-8", "surrogateescape"),
                expected.encode("utf-8"),
            )

        def _namespace_file(self) -> Path:
            path = urlsplit(self.path).path or "/"
            digest = hashlib.sha256(path.encode("utf-8")).hexdigest()[:24]
            return data_dir / f"{digest}.json"

        def do_OPTIONS(self) -> None:  # noqa: N802
            self.send_response(204)
            self._cors()
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self) -> None:  # noqa: N802
            path = urlsplit(self.path).path
            if path == "/health":
                self._json(200, {"status": "ok", "service": "studyboard-sync"})
                return
            if not self._authorized():
                self._json(401, {"error": "unauthorized"})
                return
            target = self._namespace_file()
            with LOCK:
                if not target.exists():
                    self._json(404, {"error": "not_found"})
                    return
                body = target.read_bytes()
            self.send_response(200)
            self._cors()
            self._no_store_headers()
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_PUT(self) -> None:  # noqa: N802
            if not self._authorized():
                self._json(401, {"error": "unauthorized"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
            except ValueError:
                length = 0
            if length <= 0:
                self._json(400, {"error": "empty_body"})
                return
            if length > MAX_BODY_BYTES:
                self._json(413, {"error": "too_large"})
                return
            body = self.rfile.read(length)
            try:
                parsed = json.loads(body)
            except json.JSONDecodeError:
                self._json(400, {"error": "invalid_json"})
                return
            if (
                not isinstance(parsed, dict)
                or parsed.get("format") != "studyboard-sync"
                or not isinstance(parsed.get("tables"), dict)
            ):
                self._json(400, {"error": "invalid_snapshot"})
                return
            target = self._namespace_file()
            target.parent.mkdir(parents=True, exist_ok=True)
            with LOCK:
                fd, tmp_name = tempfile.mkstemp(dir=target.parent, prefix=".tmp-", suffix=".json")
                try:
                    with os.fdopen(fd, "wb") as handle:
                        handle.write(body)
                        handle.flush()
                        os.fsync(handle.fileno())
                    os.replace(tmp_name, target)
                except BaseException:
                    try:
                        os.unlink(tmp_name)
                    except FileNotFoundError:
                        pass
                    raise
            self._json(200, {"status": "ok", "bytes": len(body)})

    server = ThreadingHTTPServer((args.host, args.port), Handler)
    auth = "token required" if token else "no token"
    print(
        f"StudyBoard sync server listening on http://{args.host}:{args.port} "
        f"(data: {data_dir}, {auth})",
        flush=True,
    )
    loopback_hosts = {"127.0.0.1", "::1", "localhost"}
    if not token and args.host not in loopback_hosts:
        print(
            "WARNING: no --token set while listening beyond localhost; anyone who "
            "can reach this address can read and overwrite snapshots. Set "
            "--token (or STUDYBOARD_SYNC_TOKEN) and put the server behind HTTPS.",
            file=sys.stderr,
            flush=True,
        )
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopping…", flush=True)
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
