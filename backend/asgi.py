import json
import os
import time
from collections.abc import AsyncIterator
from datetime import datetime, timezone
from typing import Literal

import httpx
from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field

app = FastAPI(
    title="IA JRA API",
    version="2.0.0",
    docs_url="/v2/docs" if os.getenv("JRA_ENABLE_API_DOCS") == "1" else None,
    redoc_url=None,
)
STARTED_AT = time.monotonic()
MAX_MESSAGES = 24
MAX_MESSAGE_CHARS = 8000

PROVIDERS = {
    "groq": {
        "base": "https://api.groq.com/openai/v1",
        "key_env": "GROQ_API_KEY",
        "model_env": "GROQ_MODEL",
    },
    "openrouter": {
        "base": "https://openrouter.ai/api/v1",
        "key_env": "OPENROUTER_API_KEY",
        "model_env": "OPENROUTER_MODEL",
    },
    "gemini": {
        "base": "https://generativelanguage.googleapis.com/v1beta/openai",
        "key_env": "GEMINI_API_KEY",
        "model_env": "GEMINI_MODEL",
    },
}

SYSTEM_PROMPT = (
    "Você é a JRA, assistente do IA JRA PROJECT. Responda em português "
    "brasileiro por padrão. Seja clara, natural, objetiva e honesta. Não "
    "invente fatos nem afirme que executou ações externas sem tê-las realizado."
)


class Message(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=MAX_MESSAGE_CHARS)


class ChatRequest(BaseModel):
    messages: list[Message] = Field(min_length=1, max_length=MAX_MESSAGES)
    provider: Literal["groq", "openrouter", "gemini"] | None = None
    model: str | None = Field(default=None, max_length=160)
    temperature: float = Field(default=0.7, ge=0, le=1.5)
    max_tokens: int = Field(default=1200, ge=1, le=4096)


def provider_config(name: str | None, model_override: str | None):
    selected = (name or os.getenv("JRA_DEFAULT_PROVIDER", "groq")).lower()
    config = PROVIDERS.get(selected)
    if config is None:
        raise HTTPException(status_code=400, detail="Provedor não suportado.")
    key = os.getenv(config["key_env"], "").strip()
    model = (model_override or os.getenv(config["model_env"], "")).strip()
    if not key or not model:
        raise HTTPException(
            status_code=503,
            detail=f"Provedor {selected} sem chave ou modelo configurado no servidor.",
        )
    return selected, config["base"], key, model


def build_payload(request: ChatRequest, model: str):
    messages = [{"role": "system", "content": SYSTEM_PROMPT}]
    messages.extend(
        {"role": item.role, "content": item.content.strip()[:MAX_MESSAGE_CHARS]}
        for item in request.messages
    )
    return {
        "model": model,
        "messages": messages,
        "temperature": request.temperature,
        "max_tokens": request.max_tokens,
    }


@app.get("/v2/health")
async def health():
    configured = []
    for name, config in PROVIDERS.items():
        if os.getenv(config["key_env"], "").strip() and os.getenv(config["model_env"], "").strip():
            configured.append(name)
    return {
        "status": "online",
        "service": "IA JRA",
        "version": app.version,
        "uptime_seconds": round(time.monotonic() - STARTED_AT, 3),
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "configured_providers": configured,
    }


async def stream_provider(
    base: str,
    key: str,
    payload: dict,
) -> AsyncIterator[str]:
    headers = {
        "Authorization": f"Bearer {key}",
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    }
    timeout = httpx.Timeout(connect=10.0, read=70.0, write=15.0, pool=10.0)
    try:
        async with httpx.AsyncClient(timeout=timeout) as client:
            async with client.stream(
                "POST",
                base.rstrip("/") + "/chat/completions",
                headers=headers,
                json={**payload, "stream": True},
            ) as response:
                if response.status_code in (401, 403):
                    raise HTTPException(status_code=502, detail="Autenticação do provedor falhou.")
                if response.status_code == 429:
                    raise HTTPException(status_code=429, detail="Limite do provedor atingido.")
                if response.status_code >= 400:
                    raise HTTPException(status_code=502, detail="Provedor de IA indisponível.")
                async for line in response.aiter_lines():
                    if not line.startswith("data:"):
                        continue
                    raw = line[5:].strip()
                    if raw == "[DONE]":
                        break
                    try:
                        event = json.loads(raw)
                        delta = event.get("choices", [{}])[0].get("delta", {})
                        content = delta.get("content", "")
                        if isinstance(content, str) and content:
                            yield "data: " + json.dumps(
                                {"delta": content}, ensure_ascii=False
                            ) + "\n\n"
                    except (ValueError, IndexError, AttributeError, TypeError):
                        continue
        yield "data: [DONE]\n\n"
    except httpx.TimeoutException:
        yield "event: error\ndata: " + json.dumps(
            {"error": "Tempo limite do provedor excedido."}, ensure_ascii=False
        ) + "\n\n"
    except httpx.RequestError:
        yield "event: error\ndata: " + json.dumps(
            {"error": "Não foi possível conectar ao provedor de IA."}, ensure_ascii=False
        ) + "\n\n"


@app.post("/v2/chat")
async def chat(request: ChatRequest):
    provider, base, key, model = provider_config(request.provider, request.model)
    payload = build_payload(request, model)
    headers = {"Authorization": f"Bearer {key}", "Content-Type": "application/json"}
    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(65.0, connect=10.0)) as client:
            response = await client.post(base.rstrip("/") + "/chat/completions", headers=headers, json=payload)
        if response.status_code in (401, 403):
            raise HTTPException(status_code=502, detail="Autenticação do provedor falhou.")
        if response.status_code == 429:
            raise HTTPException(status_code=429, detail="Limite do provedor atingido.")
        response.raise_for_status()
        data = response.json()
        answer = data["choices"][0]["message"]["content"]
        if isinstance(answer, list):
            answer = "\n".join(part.get("text", "") for part in answer if isinstance(part, dict))
        if not isinstance(answer, str) or not answer.strip():
            raise HTTPException(status_code=502, detail="O modelo não retornou texto.")
        return {"reply": answer.strip(), "provider": provider, "model": model}
    except HTTPException:
        raise
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Tempo limite do provedor excedido.")
    except (httpx.RequestError, ValueError, KeyError, IndexError, TypeError):
        raise HTTPException(status_code=502, detail="Falha ao consultar o provedor de IA.")


@app.post("/v2/chat/stream")
async def chat_stream(request: ChatRequest):
    provider, base, key, model = provider_config(request.provider, request.model)
    payload = build_payload(request, model)
    return StreamingResponse(
        stream_provider(base, key, payload),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache, no-transform",
            "X-Accel-Buffering": "no",
            "X-JRA-Provider": provider,
            "X-JRA-Model": model,
        },
    )
