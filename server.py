"""Apartment Grader — tiny static + JSON API server (stdlib only).

GET  /api/apartments  -> returns apartments.json
PUT  /api/apartments  -> replaces apartments.json (validated as JSON array)
GET  /api/config      -> returns config.json (categories, groups, presets)
PUT  /api/config      -> replaces config.json (validated as JSON object)
everything else       -> static files from this folder
"""
import json
import os
import threading
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler

ROOT = os.path.dirname(os.path.abspath(__file__))
DATA_FILE = os.path.join(ROOT, "apartments.json")
CONFIG_FILE = os.path.join(ROOT, "config.json")
PORT = 8787
_lock = threading.Lock()

# path -> (file on disk, expected top-level JSON type)
API = {
    "/api/apartments": (DATA_FILE, list),
    "/api/config": (CONFIG_FILE, dict),
}


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def _send_json(self, code, body: bytes):
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in API:
            fname, _ = API[path]
            if not os.path.exists(fname):
                self._send_json(404, b'{"error":"not found"}')
                return
            with _lock:
                with open(fname, "rb") as f:
                    body = f.read()
            self._send_json(200, body)
        else:
            super().do_GET()

    def do_PUT(self):
        path = self.path.split("?")[0]
        if path not in API:
            self.send_response(404)
            self.end_headers()
            return
        fname, expected = API[path]
        length = int(self.headers.get("Content-Length", 0))
        if length > 2_000_000:
            self.send_response(413)
            self.end_headers()
            return
        body = self.rfile.read(length)
        try:
            data = json.loads(body)
            assert isinstance(data, expected)
        except Exception:
            self._send_json(400, b'{"error":"invalid body"}')
            return
        with _lock:
            tmp = fname + ".tmp"
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(data, f, indent=2)
            os.replace(tmp, fname)
        self._send_json(200, b'{"ok":true}')

    def end_headers(self):
        # no-store on the HTML too, so edits by others show up on refresh
        if self.path.split("?")[0] in ("/", "/index.html"):
            self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, fmt, *args):
        pass  # keep the console quiet


if __name__ == "__main__":
    print(f"Apartment Grader serving on http://localhost:{PORT}")
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
