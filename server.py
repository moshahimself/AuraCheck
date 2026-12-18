from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import os
import subprocess

root = Path(__file__).resolve().parent
binary = root / ("aura.exe" if os.name == "nt" else "aura")

class Handler(BaseHTTPRequestHandler):
    def reply(self, status, data, mime="text/plain"):
        self.send_response(status)
        self.send_header("Content-Type", mime + "; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/":
            self.reply(200, (root / "index.html").read_bytes(), "text/html")
        else:
            self.reply(404, b"Unknown page")

    def do_POST(self):
        if self.path != "/score":
            return self.reply(404, b"Unknown page")
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 1 <= size <= 23:
                raise ValueError
            args = self.rfile.read(size).decode("ascii").split(",")
            if len(args) != 6 or not all(a.isdigit() for a in args):
                raise ValueError
            result = subprocess.run([str(binary), *args], capture_output=True, timeout=3)
            if result.returncode:
                raise ValueError
        except ValueError:
            return self.reply(400, b"Enter six counts from 0 to 100.")
        self.reply(200, result.stdout, "application/json")

if __name__ == "__main__":
    ThreadingHTTPServer((os.getenv("HOST","127.0.0.1"),8080), Handler).serve_forever()
