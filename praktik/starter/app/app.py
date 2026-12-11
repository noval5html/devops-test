import os
import http.server
import socketserver


DATA_FILE = os.environ.get("DATA_FILE", "/data/counter.txt")
HOST = os.environ.get("HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8000"))


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"ok")
            return

        count = 0
        if os.path.exists(DATA_FILE):
            try:
                count = int((open(DATA_FILE).read().strip() or "0"))
            except ValueError:
                count = 0
        count += 1

        folder = os.path.dirname(DATA_FILE)
        if folder:
            os.makedirs(folder, exist_ok=True)
        with open(DATA_FILE, "w") as fh:
            fh.write(str(count))

        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(str(count).encode())

    def log_message(self, format, *args):
        pass


socketserver.TCPServer.allow_reuse_address = True
with socketserver.TCPServer((HOST, PORT), Handler) as server:
    server.serve_forever()
