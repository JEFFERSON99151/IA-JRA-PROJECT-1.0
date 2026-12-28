import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen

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


def provider_protocol(base_url):
    """Choose Anthropic Messages or OpenAI Chat Completions protocol."""
    configured = os.environ.get("JRA_AI_PROTOCOL", "auto").strip().lower()
    if configured in ("anthropic", "openai"):
        return configured
    path = urlsplit(base_url).path.rstrip("/")
    host = urlsplit(base_url).netloc.lower()
    if path.endswith("/messages") or "anthropic" in host:
        return "anthropic"
    return "openai"


def build_provider_request(base_url, api_key, model, messages):
    protocol = provider_protocol(base_url)
    parsed = urlsplit(base_url)
    path = parsed.path.rstrip("/")
    if protocol == "anthropic":
        if path.endswith("/messages"):
            endpoint = base_url
        elif path.endswith("/v1"):
            endpoint = base_url + "/messages"
        else:
            endpoint = base_url + "/v1/messages"
        system = next(
            (item["content"] for item in messages if item["role"] == "system"),
            SYSTEM_INSTRUCTION,
        )
        conversation = [item for item in messages if item["role"] != "system"]
        payload = {
            "model": model,
            "system": system,
            "messages": conversation,
            "max_tokens": 1200,
            "temperature": 0.7,
        }
        headers = {
            "Content-Type": "application/json",
            "x-api-key": api_key,
            "anthropic-version": "2023-06-01",
        }
    else:
        endpoint = (
            base_url
            if path.endswith("/chat/completions")
            else base_url + "/chat/completions"
        )
        payload = {
            "model": model,
            "messages": messages,
            "temperature": 0.7,
            "max_tokens": 1200,
        }
        headers = {
            "Content-Type": "application/json",
            "Authorization": "Bearer " + api_key,
        }

    request = Request(
        endpoint,
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers=headers,
        method="POST",
    )
    return request, protocol


def extract_provider_reply(result, protocol):
    if protocol == "anthropic":
        content = result.get("content") or []
        answer = "\n".join(
            part.get("text", "")
            for part in content
            if isinstance(part, dict)
            and part.get("type") == "text"
            and isinstance(part.get("text"), str)
        )
    else:
        choices = result.get("choices") or []
        answer = (
            (choices[0].get("message") or {}).get("content", "")
            if choices
            else ""
        )
        if isinstance(answer, list):
            answer = "\n".join(
                part.get("text", "")
                for part in answer
                if isinstance(part, dict) and isinstance(part.get("text"), str)
            )
    return answer.strip() if isinstance(answer, str) else ""


class JRAHandler(BaseHTTPRequestHandler):
    server_version = "JRA-API/1.2"

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))

    def normalized_path(self):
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
            "provider": provider_protocol(base_url) if ready else None,
        })

    def do_POST(self):
        if self.normalized_path() != "/chat":
            return self.send_json(404, {"error": "Rota não encontrada"})
        base_url, api_key, model = self.provider_config()
        if not (base_url and api_key and model):
            return self.send_json(503, {
                "error": "O servidor está online, mas o provedor de IA ainda não foi configurado."
            })
        try:
            raw_length = self.headers.get("Content-Length", "0")
            try:
                length = int(raw_length)
            except (TypeError, ValueError):
                return self.send_json(400, {"error": "Cabeçalho Content-Length inválido."})
            if length <= 0:
                return self.send_json(400, {"error": "Envie um corpo JSON válido."})
            if length > MAX_BODY:
                return self.send_json(413, {"error": "Tamanho de solicitação inválido."})

            data = json.loads(self.rfile.read(length))
            if not isinstance(data, dict):
                return self.send_json(400, {"error": "Envie uma conversa válida."})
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

            request, protocol = build_provider_request(
                base_url, api_key, model, messages
            )
            with urlopen(request, timeout=65) as response:
                result = json.loads(response.read())
            answer = extract_provider_reply(result, protocol)
            if not answer:
                return self.send_json(502, {"error": "O modelo não retornou texto. Tente novamente."})
            self.send_json(200, {"reply": answer, "model": model})
        except json.JSONDecodeError:
            self.send_json(400, {"error": "Formato JSON inválido."})
        except HTTPError as error:
            if error.code in (401, 403):
                self.send_json(502, {"error": "A autenticação do provedor de IA falhou. Verifique a chave no servidor."})
            elif error.code == 429:
                self.send_json(429, {"error": "O limite temporário do serviço de IA foi atingido. Aguarde um pouco e tente novamente."})
            else:
                self.send_json(502, {"error": "O serviço de IA está indisponível no momento."})
        except (TimeoutError, URLError):
            self.send_json(504, {"error": "O serviço de IA demorou para responder. Tente novamente."})
        except (BrokenPipeError, ConnectionResetError):
            return
        except Exception:
            self.send_json(500, {"error": "O servidor encontrou um erro inesperado."})


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8000"))
    print("IA JRA API iniciando na porta", port)
    ThreadingHTTPServer(("0.0.0.0", port), JRAHandler).serve_forever()
