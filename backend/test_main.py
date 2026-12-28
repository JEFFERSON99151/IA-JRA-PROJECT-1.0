import json
import os
import sys
import threading
import unittest
from http.server import ThreadingHTTPServer
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(__file__))
import main


class FakeResponse:
    def __init__(self, payload):
        self.payload = json.dumps(payload).encode("utf-8")

    def __enter__(self):
        return self

    def __exit__(self, *_):
        return False

    def read(self):
        return self.payload


class BackendApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), main.JRAHandler)
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
        cls.base = "http://127.0.0.1:%s" % cls.server.server_address[1]

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join(timeout=2)

    def post_chat(self, messages):
        from urllib.error import HTTPError
        from urllib.request import Request, urlopen

        request = Request(
            self.base + "/chat",
            data=json.dumps({"messages": messages}).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urlopen(request, timeout=3) as response:
                return response.status, json.loads(response.read())
        except HTTPError as error:
            try:
                return error.code, json.loads(error.read())
            finally:
                error.close()

    def test_health_does_not_disclose_credentials(self):
        from urllib.request import urlopen

        with patch.dict(os.environ, {
            "JRA_AI_BASE_URL": "https://example.invalid/v1",
            "JRA_AI_API_KEY": "do-not-return-this",
            "JRA_AI_MODEL": "test-model",
        }, clear=False):
            with urlopen(self.base + "/health", timeout=3) as response:
                data = json.loads(response.read())
        self.assertEqual(data["status"], "online")
        self.assertTrue(data["ai_ready"])
        self.assertNotIn("do-not-return-this", json.dumps(data))

    def test_chat_requires_provider_configuration(self):
        with patch.dict(os.environ, {}, clear=True):
            status, data = self.post_chat([{"role": "user", "content": "Oi"}])
        self.assertEqual(status, 503)
        self.assertIn("provedor", data["error"])

    def test_anthropic_messages_protocol_for_qronos_endpoint(self):
        captured = {}

        def fake_urlopen(request, timeout):
            captured["url"] = request.full_url
            captured["headers"] = {key.lower(): value for key, value in request.header_items()}
            captured["payload"] = json.loads(request.data.decode("utf-8"))
            captured["timeout"] = timeout
            return FakeResponse({"content": [{"type": "text", "text": "Olá da JRA"}]})

        env = {
            "JRA_AI_BASE_URL": "https://api.qronos.me/v1/messages",
            "JRA_AI_API_KEY": "test-secret",
            "JRA_AI_MODEL": "claude-opus-5.5",
            "JRA_AI_PROTOCOL": "auto",
        }
        with patch.dict(os.environ, env, clear=False):
            with patch.object(main, "urlopen", side_effect=fake_urlopen):
                status, data = self.post_chat([{"role": "user", "content": "Oi"}])

        self.assertEqual(status, 200)
        self.assertEqual(data["reply"], "Olá da JRA")
        self.assertEqual(captured["url"], "https://api.qronos.me/v1/messages")
        self.assertEqual(captured["headers"]["x-api-key"], "test-secret")
        self.assertEqual(captured["headers"]["anthropic-version"], "2023-06-01")
        self.assertEqual(captured["payload"]["model"], "claude-opus-5.5")
        self.assertEqual(captured["payload"]["messages"][-1]["role"], "user")
        self.assertIn("system", captured["payload"])

    def test_openai_compatible_protocol_remains_supported(self):
        captured = {}

        def fake_urlopen(request, timeout):
            captured["url"] = request.full_url
            captured["headers"] = {key.lower(): value for key, value in request.header_items()}
            captured["payload"] = json.loads(request.data.decode("utf-8"))
            return FakeResponse({
                "choices": [{"message": {"content": "Resposta compatível"}}]
            })

        env = {
            "JRA_AI_BASE_URL": "https://provider.example/v1",
            "JRA_AI_API_KEY": "test-secret",
            "JRA_AI_MODEL": "test-model",
            "JRA_AI_PROTOCOL": "auto",
        }
        with patch.dict(os.environ, env, clear=False):
            with patch.object(main, "urlopen", side_effect=fake_urlopen):
                status, data = self.post_chat([{"role": "user", "content": "Oi"}])

        self.assertEqual(status, 200)
        self.assertEqual(data["reply"], "Resposta compatível")
        self.assertEqual(captured["url"], "https://provider.example/v1/chat/completions")
        self.assertEqual(captured["headers"]["authorization"], "Bearer test-secret")

    def test_invalid_payload_is_rejected(self):
        env = {
            "JRA_AI_BASE_URL": "https://provider.example/v1",
            "JRA_AI_API_KEY": "test-secret",
            "JRA_AI_MODEL": "test-model",
        }
        with patch.dict(os.environ, env, clear=False):
            status, data = self.post_chat([])
        self.assertEqual(status, 400)
        self.assertIn("conversa", data["error"])


if __name__ == "__main__":
    unittest.main()
