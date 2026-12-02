"""Web UI for dropping documents and saving brief text files."""

import json
import os
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

import extract

HERE = Path(__file__).resolve().parent
INDEX = HERE / "index.html"
DOCUMENT_FLOW_IMAGE = HERE / "assets" / "document-flow.png"
BATCH_LOCK = threading.Lock()
HOST = os.environ.get("BIND_HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8080"))


def settings_from_form(form):
    return {
        "mode": extract.normalize_mode(form.getfirst("mode")),
        "task": extract.normalize_task(form.getfirst("task")),
        "summarize": form.getfirst("summarize") in ("true", "on", "1"),
        "title": form.getfirst("title") or "",
        "language": extract.normalize_language(form.getfirst("language")),
    }


def target_choice(form):
    choice = (form.getfirst("target") or "internet").strip().lower()
    if choice in ("lan", "internet"):
        return choice
    return "internet"


def target_url(form):
    choice = target_choice(form)
    if choice == "lan":
        return os.environ.get("BRIEF_LAN_URL", extract.LAN_URL)
    return os.environ.get("BRIEF_URL", extract.INTERNET_URL)


def files_from_form(form):
    if "files" not in form:
        return []
    field = form["files"]
    parts = field if isinstance(field, list) else [field]
    items = []
    for part in parts:
        filename = getattr(part, "filename", None)
        if not filename:
            continue
        data = part.file.read() if part.file is not None else b""
        items.append({"filename": filename, "data": data})
    return items


def make_caller(url, target):
    token = os.environ.get("BRIEF_TOKEN", "")

    def caller(body):
        return extract.call_brief(url, token, body, target=target)

    return caller


class Handler(BaseHTTPRequestHandler):
    server_version = "pizote-extract"

    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/healthz":
            self._send(200, b'{"ok":true}', "application/json")
            return
        if path in ("/", "/index.html"):
            self._send(200, INDEX.read_bytes(), "text/html; charset=utf-8")
            return
        if path == "/assets/document-flow.png":
            self._send(200, DOCUMENT_FLOW_IMAGE.read_bytes(), "image/png")
            return
        self._send(404, b"not found", "text/plain; charset=utf-8")

    def do_POST(self):
        path = urlparse(self.path).path
        if path != "/api/batch":
            self._send(404, b"not found", "text/plain; charset=utf-8")
            return
        import cgi

        environ = {
            "REQUEST_METHOD": "POST",
            "CONTENT_TYPE": self.headers.get("Content-Type", ""),
            "CONTENT_LENGTH": self.headers.get("Content-Length", "0"),
        }
        form = cgi.FieldStorage(fp=self.rfile, headers=self.headers, environ=environ)
        items = files_from_form(form)
        if not items:
            self._json(400, {"ok": False, "error": "choose at least one document"})
            return
        output_dir = os.environ.get("OUTPUT_DIR", "/data/out")
        target = target_choice(form)
        url = target_url(form)
        try:
            settings = settings_from_form(form)
        except extract.ExtractError as exc:
            self._json(400, {"ok": False, "error": str(exc)})
            return
        with BATCH_LOCK:
            results = extract.run_batch(
                items, settings, output_dir, make_caller(url, target)
            )
        failed = [row for row in results if not row["ok"]]
        self._json(
            200,
            {
                "ok": not failed,
                "target": url,
                "connection": target,
                "results": results,
            },
        )

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))

    def _send(self, status, body, content_type):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _json(self, status, payload):
        body = json.dumps(payload).encode("utf-8")
        self._send(status, body, "application/json")


def main():
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"pizote.extract listening on {HOST}:{PORT}")
    server.serve_forever()


if __name__ == "__main__":
    main()
