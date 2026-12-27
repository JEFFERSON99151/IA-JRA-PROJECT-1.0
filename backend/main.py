import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen
from urllib.parse import urlparse

SYSTEM_INSTRUCTION = (
    "Você é a JRA, assistente de inteligência do aplicativo IA JRA PROJECT. "
    "Responda em português brasileiro por padrão, com clareza, naturalidade e "
    "raciocínio útil. Adapte o nível de detalhe ao pedido. Não invente fatos; "
    "quando não souber ou não puder verificar algo, diga isso. Preserve o "
    "contexto enviado na conversa. Não afirme ter executado ações externas "
    "que não realizou. Seja respeitosa, segura e objetiva."
)
MAX_BODY = 256 * 1024
MAX_MESSAGES = 24
MAX_MESSAGE_CHARS = 8000


class JRAHandler(BaseHTTPRequestHandler):
    server_version = "JRA-API/1.1"

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))

    def normalized_path(self):
        # Ignora barra final e query string para aceitar /health e /health/
        return self.path.split("?", 1)[0].rstrip("/") or "/"

    def send_json(self, status, data):
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def provider_config(self):
        base_url = os.environ.get("JRA_AI_BASE_URL", "").strip().rstrip("/")
        api_key = os.environ.get("JRA_AI_API_KEY", "").strip()
        model = os.environ.get("JRA_AI_MODEL", "").strip()
        return base_url, api_key, model

    def do_GET(self):
        path = self.normalized_path()
        if path not in ("/health", "/"):
            return self.send_json(404, {"error": "Rota não encontrada"})
        base_url, api_key, model = self.provider_config()
        ready = bool(base_url and api_key and model)
        self.send_json(200, {
            "status": "online",
            "service": "IA JRA",
            "ai_ready": ready,
            "provider": "configured" if ready else None
        })

    def do_POST(self):
        if self.normalized_path() != "/chat":
            return self.send_json(404, {"error": "Rota não encontrada"})
        base_url, api_key, model = self.provider_config()
        print(f"JRA chat received; provider_host={urlparse(base_url).netloc or 'missing'}; model={model or 'missing'}; key_present={bool(api_key)}; key_length={len(api_key)}")
        if not (base_url and api_key and model):
            return self.send_json(503, {
                "error": "O servidor está online, mas o provedor de IA ainda não foi configurado."
            })
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length <= 0 or length > MAX_BODY:
                return self.send_json(413, {"error": "Tamanho de solicitação inválido."})
            data = json.loads(self.rfile.read(length))
            incoming = data.get("messages")
            if not isinstance(incoming, list) or not incoming:
                return self.send_json(400, {"error": "Envie uma conversa válida."})
            messages = [{"role": "system", "content": SYSTEM_INSTRUCTION}]
            for item in incoming[-MAX_MESSAGES:]:
                if not isinstance(item, dict):
                    continue
                role, content = item.get("role"), item.get("content")
                if role not in ("user", "assistant") or not isinstance(content, str):
                    continue
                content = content.strip()[:MAX_MESSAGE_CHARS]
                if content:
                    messages.append({"role": role, "content": content})
            if len(messages) < 2 or messages[-1]["role"] != "user":
                return self.send_json(400, {"error": "A última mensagem precisa ser do usuário."})
            # Keep the request minimal for compatibility with reasoning models
            # and model-specific parameter restrictions in OpenAI-compatible gateways.
            payload = json.dumps({
                "model": model,
                "messages": messages
            }).encode("utf-8")
            endpoint = base_url if base_url.endswith("/chat/completions") else base_url + "/chat/completions"
            request = Request(endpoint, data=payload, headers={
                "Content-Type": "application/json",
                "Authorization": "Bearer " + api_key
            }, method="POST")
            with urlopen(request, timeout=65) as response:
                result = json.loads(response.read())
            choices = result.get("choices") or []
            answer = (choices[0].get("message") or {}).get("content", "") if choices else ""
            if isinstance(answer, list):
                answer = "\n".join(
                    part.get("text", "") for part in answer
                    if isinstance(part, dict) and isinstance(part.get("text"), str)
                )
            answer = answer.strip() if isinstance(answer, str) else ""
            if not answer:
                return self.send_json(502, {"error": "O modelo não retornou texto. Tente novamente."})
            self.send_json(200, {"reply": answer, "model": model})
        except json.JSONDecodeError:
            self.send_json(400, {"error": "Formato JSON inválido."})
        except HTTPError as error:
            request_id = error.headers.get("X-Request-Id", "") if error.headers else ""
            try:
                provider_error = error.read().decode("utf-8", errors="replace")[:600]
            except Exception:
                provider_error = "unavailable"
            print(f"Kafox HTTP error: status={error.code}; request_id={request_id or 'unavailable'}; body={provider_error}")
            if error.code in (401, 403):
                self.send_json(502, {"error": "A autenticação do provedor de IA falhou. Verifique a chave no servidor."})
            elif error.code == 402:
                self.send_json(502, {"error": "A conta do provedor está sem saldo para este modelo. Verifique os créditos ou selecione um modelo gratuito."})
            elif error.code == 404:
                self.send_json(502, {"error": "O modelo configurado não foi encontrado. Confira o identificador exato em GET /models."})
            elif error.code == 429:
                self.send_json(429, {"error": "O limite temporário do serviço de IA foi atingido. Aguarde um pouco e tente novamente."})
            elif error.code == 400:
                self.send_json(502, {"error": "O provedor recusou os parâmetros da solicitação. Verifique o modelo configurado."})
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
