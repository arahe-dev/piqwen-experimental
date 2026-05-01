from __future__ import annotations

import argparse
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib import error, request


class GrammarProxy(BaseHTTPRequestHandler):
    # Experimental local-only proxy. It is intentionally narrow and not production-grade.
    upstream = "http://127.0.0.1:8080"
    grammar_text = ""

    def log_message(self, fmt: str, *args: object) -> None:
        print("[gbnf-proxy] " + fmt % args)

    def _send(self, status: int, body: bytes, content_type: str = "application/json") -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _forward(self, method: str, path: str, body: bytes | None = None) -> None:
        url = self.upstream.rstrip("/") + path
        headers = {"Content-Type": "application/json"}
        req = request.Request(url, data=body, headers=headers, method=method)
        try:
            with request.urlopen(req, timeout=600) as resp:
                content = resp.read()
                content_type = resp.headers.get("Content-Type", "application/json")
                self._send(resp.status, content, content_type)
        except error.HTTPError as exc:
            content = exc.read()
            print(f"[gbnf-proxy] upstream rejected request: HTTP {exc.code}")
            print(f"[gbnf-proxy] upstream error body snippet: {content[:500].decode('utf-8', errors='replace')}")
            self._send(exc.code, content, exc.headers.get("Content-Type", "application/json"))
        except Exception as exc:
            payload = json.dumps({"error": f"proxy upstream failure: {exc}"}).encode("utf-8")
            self._send(502, payload)

    def do_GET(self) -> None:
        if self.path == "/v1/models":
            self._forward("GET", self.path)
            return
        self._send(404, b'{"error":"gbnf proxy only supports GET /v1/models"}')

    def do_POST(self) -> None:
        if self.path != "/v1/chat/completions":
            self._send(404, b'{"error":"gbnf proxy only supports POST /v1/chat/completions"}')
            return

        try:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length)
            body = json.loads(raw.decode("utf-8"))
            if "grammar" not in body:
                body["grammar"] = self.grammar_text
                print("[gbnf-proxy] injected grammar into /v1/chat/completions request")
            else:
                print("[gbnf-proxy] request already had grammar; leaving it unchanged")
            # Pi streaming through a tiny stdlib proxy is not worth the failure surface.
            body["stream"] = False
            forwarded = json.dumps(body).encode("utf-8")
        except Exception as exc:
            payload = json.dumps({"error": f"invalid request body: {exc}"}).encode("utf-8")
            self._send(400, payload)
            return

        self._forward("POST", "/v1/chat/completions", forwarded)


def main() -> int:
    parser = argparse.ArgumentParser(description="Local-only GBNF injector proxy for llama-server.")
    parser.add_argument("--listen-port", type=int, default=8081)
    parser.add_argument("--upstream", default="http://127.0.0.1:8080")
    parser.add_argument("--grammar", required=True)
    args = parser.parse_args()

    grammar_path = Path(args.grammar)
    grammar = grammar_path.read_text(encoding="utf-8")

    GrammarProxy.upstream = args.upstream
    GrammarProxy.grammar_text = grammar

    server = ThreadingHTTPServer(("127.0.0.1", args.listen_port), GrammarProxy)
    print(f"[gbnf-proxy] listening on http://127.0.0.1:{args.listen_port}")
    print(f"[gbnf-proxy] upstream {args.upstream}")
    print(f"[gbnf-proxy] grammar {grammar_path}")
    print("[gbnf-proxy] streaming is disabled/unsupported; requests are forced to stream=false")
    server.serve_forever()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
