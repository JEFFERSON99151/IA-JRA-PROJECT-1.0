import json
import os
import threading
import unittest
from http.server import ThreadingHTTPServer
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from main import JRAHandler


class BackendRouteTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.previous = {
            key: os.environ.pop(key, None)
            for key in ("JRA_AI_BASE_URL", "JRA_AI_API_KEY", "JRA_AI_MODEL")
        }
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), JRAHandler)
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
        cls.base = "http://127.0.0.1:%s" % cls.server.server_port

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()
        cls.thread.join(timeout=2)
        for key, value in cls.previous.items():
            if value is not None:
                os.environ[key] = value

    def test_ping_returns_telemetry_without_secrets(self):
        with urlopen(self.base + "/ping?probe=1", timeout=3) as response:
            body = json.loads(response.read())
        self.assertEqual(body["status"], "online")
        self.assertEqual(body["service"], "IA JRA")
        self.assertIn("timestamp", body)
        self.assertGreaterEqual(body["uptime_seconds"], 0)
        self.assertFalse(body["ai_ready"])
        self.assertNotIn("api_key", body)

    def test_health_is_compatible_with_existing_app(self):
        with urlopen(self.base + "/health", timeout=3) as response:
            body = json.loads(response.read())
        self.assertEqual(body["status"], "online")
        self.assertIn("ai_ready", body)

    def test_unknown_route_returns_404(self):
        with self.assertRaises(HTTPError) as error:
            urlopen(self.base + "/not-a-route", timeout=3)
        self.assertEqual(error.exception.code, 404)

    def test_chat_reports_missing_provider_as_503(self):
        payload = json.dumps({"messages": [{"role": "user", "content": "oi"}]}).encode()
        request = Request(self.base + "/chat", data=payload, headers={
            "Content-Type": "application/json"
        })
        with self.assertRaises(HTTPError) as error:
            urlopen(request, timeout=3)
        self.assertEqual(error.exception.code, 503)


if __name__ == "__main__":
    unittest.main()
