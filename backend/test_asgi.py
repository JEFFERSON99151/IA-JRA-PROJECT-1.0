import os
import unittest
from fastapi.testclient import TestClient

from asgi import app


class AsyncApiTests(unittest.TestCase):
    def setUp(self):
        self.client = TestClient(app)
        for key in ("GROQ_API_KEY", "GROQ_MODEL", "OPENROUTER_API_KEY",
                    "OPENROUTER_MODEL", "GEMINI_API_KEY", "GEMINI_MODEL"):
            os.environ.pop(key, None)

    def test_health_does_not_disclose_credentials(self):
        response = self.client.get("/v2/health")
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["status"], "online")
        self.assertIn("uptime_seconds", body)
        self.assertEqual(body["configured_providers"], [])

    def test_chat_rejects_unconfigured_provider(self):
        response = self.client.post("/v2/chat", json={
            "messages": [{"role": "user", "content": "Olá"}],
            "provider": "groq",
        })
        self.assertEqual(response.status_code, 503)

    def test_chat_validates_provider(self):
        response = self.client.post("/v2/chat", json={
            "messages": [{"role": "user", "content": "Olá"}],
            "provider": "unsupported",
        })
        self.assertEqual(response.status_code, 422)

    def test_chat_rejects_empty_messages(self):
        response = self.client.post("/v2/chat", json={"messages": []})
        self.assertEqual(response.status_code, 422)


if __name__ == "__main__":
    unittest.main()
