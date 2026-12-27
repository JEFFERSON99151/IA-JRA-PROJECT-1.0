import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

SYSTEM_INSTRUCTION = (
    "Você é a JRA, assistente de inteligência do aplicativo IA JRA PROJECT. "
    "Responda em português brasileiro por padrão, com clareza, naturalidade e "
    "raciocínio útil. Adapte o nível de detalhe ao pedido. Não invente fatos; "
    "quando não souber ou não puder verificar algo, diga isso. Preserve o "
    "contexto enviado na conversa. Não afirme ter executado ações externas "
    "que não realizou. Seja respeitosa, segura e objetiva."
)

MAX_BODY = 64 * 1024
MAX_MESSAGES = 24
MAX_MESSAGE_CHARS = 12000
MODEL_DEFAULT = "gemini-2.5-flash"


class JRAHandler(BaseHTTPRequestHandler):
    server_version = "JRA-API/1.0"

    def log_message(self, fmt, *args):
        # Avoid logging user message bodies or credentials.
        print("%s - %s" % (self.address_string(), fmt % args))

    def send_json(self, status, data):
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path not in ("/health", "/"):
            return self.send_json(404, {"error": "Rota não encontrada"})
        configured = bool(os.environ.get("GEMINI_API_KEY"))
        self.send_json(200, {
            "status": "online",
            "service": "IA JRA",
            "ai_ready": configured,
            "provider": "Gemini" if configured else None
        })

    def do_POST(self):
        if self.path != "/chat":
            return self.send_json(404, {"error": "Rota não encontrada"})

        api_key = os.environ.get("GEMINI_API_KEY", "").strip()
        if not api_key:
            return self.send_json(503, {
                "error": "O servidor está online, mas a IA ainda não foi configurada."
            })

        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0 or length > MAX_BODY:
                return self.send_json(413, {"error": "Tamanho de solicitação inválido."})

            data = json.loads(self.rfile.read(length))
            incoming = data.get("messages")
            if not isinstance(incoming, list) or not incoming:
                return self.send_json(400, {"error": "Envie uma conversa válida."})

            contents = []
            for item in incoming[-MAX_MESSAGES:]:
                if not isinstance(item, dict):
                    continue
                role = item.get("role")
                content = item.get("content")
                if role not in ("user", "assistant", "model") or not isinstance(content, str):
                    continue
                content = content.strip()[:MAX_MESSAGE_CHARS]
                if not content:
                    continue
                mapped_role = "user" if role == "user" else "model"
                # Gemini expects turns to alternate. Skip consecutive same-role entries.
                if contents and contents[-1]["role"] == mapped_role:
                    contents[-1]["parts"][0]["text"] += "\n\n" + content
                else:
                    contents.append({"role": mapped_role, "parts": [{"text": content}]})

            if not contents or contents[-1]["role"] != "user":
                return self.send_json(400, {"error": "A última mensagem precisa ser do usuário."})

            payload = json.dumps({
                "systemInstruction": {"parts": [{"text": SYSTEM_INSTRUCTION}]},
                "contents": contents,
                "generationConfig": {
                    "temperature": 0.7,
                    "topP": 0.9,
                    "maxOutputTokens": 1200
                }
            }).encode("utf-8")

            model = os.environ.get("GEMINI_MODEL", MODEL_DEFAULT).strip()
            endpoint = (
                "https://generativelanguage.googleapis.com/v1beta/models/"
                + model + ":generateContent"
            )
            request = Request(
                endpoint,
                data=payload,
                headers={
                    "Content-Type": "application/json",
                    "x-goog-api-key": api_key
                },
                method="POST"
            )

            with urlopen(request, timeout=65) as response:
                result = json.loads(response.read())

            candidates = result.get("candidates") or []
            parts = candidates[0].get("content", {}).get("parts", []) if candidates else []
            answer = "\n".join(
                part.get("text", "") for part in parts
                if isinstance(part, dict) and isinstance(part.get("text"), str)
            ).strip()

            if not answer:
                return self.send_json(502, {"error": "O modelo não retornou texto. Tente novamente."})
            self.send_json(200, {"reply": answer, "model": model})

        except json.JSONDecodeError:
            self.send_json(400, {"error": "Formato JSON inválido."})
        except HTTPError as error:
            # Keep provider details and request metadata private; never return API keys.
            if error.code in (401, 403):
                self.send_json(502, {"error": "A autenticação do provedor de IA falhou. Verifique a chave no servidor."})
            elif error.code == 429:
                self.send_json(429, {"error": "O limite temporário do serviço de IA foi atingido. Aguarde um pouco e tente novamente."})
            else:
                self.send_json(502, {"error": "O serviço de IA está indisponível no momento."})
        except (TimeoutError, URLError):
            self.send_json(504, {"error": "O serviço de IA demorou para responder. Tente novamente."})
        except Exception:
            self.send_json(500, {"error": "O servidor encontrou um erro inesperado."})


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8000"))
    print("IA JRA API iniciando na porta", port)
    ThreadingHTTPServer(("0.0.0.0", port), JRAHandler).serve_forever()
