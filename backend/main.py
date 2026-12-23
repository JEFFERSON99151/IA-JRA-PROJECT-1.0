import os
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.request import Request, urlopen
from urllib.error import HTTPError, URLError

class JRAHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {"status": "online", "service": "IA JRA"})
        else:
            self.send_json(404, {"error": "Not found"})

    def do_POST(self):
        if self.path != "/chat":
            return self.send_json(404, {"error": "Not found"})

        key = os.environ.get("QRONOS_API_KEY")
        if not key:
            return self.send_json(500, {"error": "API key nao configurada"})

        try:
            size = int(self.headers.get("Content-Length", 0))
            data = json.loads(self.rfile.read(size))
            messages = data.get("messages", [])

            if not isinstance(messages, list) or not messages:
                return self.send_json(400, {"error": "Mensagens invalidas"})

            payload = json.dumps({
                "model": "claude-opus-5.5",
                "max_tokens": 1024,
                "messages": messages
            }).encode()

            req = Request(
                "https://api.qronos.me/v1/messages",
                data=payload,
                headers={
                    "x-api-key": key,
                    "anthropic-version": "2023-06-01",
                    "content-type": "application/json"
                },
                method="POST"
            )

            with urlopen(req, timeout=90) as response:
                result = json.loads(response.read())

            answer = "\n".join(
                item.get("text", "")
                for item in result.get("content", [])
                if item.get("type") == "text"
            )
            self.send_json(200, {"reply": answer})

        except HTTPError as e:
            self.send_json(e.code, {"error": e.read().decode(errors="replace")[:2000]})
        except Exception as e:
            self.send_json(500, {"error": str(e)})

    def send_json(self, status, data):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

print("IA JRA BACKEND iniciando...")
HTTPServer(("127.0.0.1", 8000), JRAHandler).serve_forever()
