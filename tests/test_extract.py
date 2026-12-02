import tempfile
import unittest
from pathlib import Path

from extract import (
    DEFAULT_MODE,
    TIMEOUT_SECONDS,
    USER_AGENT,
    ExtractError,
    append_failure,
    build_body,
    call_brief,
    is_lan_url,
    normalize_mode,
    render_text,
    run_batch,
    safe_stem,
    ssl_context_for,
)


class ExtractTests(unittest.TestCase):
    def test_default_mode_is_slow(self):
        self.assertEqual(normalize_mode(None), "slow")
        self.assertEqual(normalize_mode(""), "slow")
        self.assertEqual(DEFAULT_MODE, "slow")

    def test_build_body_sends_slow_when_mode_omitted(self):
        body = build_body("notes.pdf", b"abc", None)
        self.assertEqual(body["mode"], "slow")
        self.assertEqual(body["filename"], "notes.pdf")
        self.assertTrue(body["file"])

    def test_rejects_unknown_mode(self):
        with self.assertRaises(ExtractError):
            normalize_mode("fast")

    def test_timeout_is_two_hours(self):
        self.assertEqual(TIMEOUT_SECONDS, 7200)

    def test_user_agent_is_not_the_python_default(self):
        self.assertNotIn("Python-urllib", USER_AGENT)
        self.assertEqual(USER_AGENT, "pizote-extract")

    def test_no_client_size_limit(self):
        body = build_body("big.bin", b"x" * 1024, "slow")
        self.assertEqual(body["mode"], "slow")

    def test_filename_cannot_escape_the_output_directory(self):
        self.assertEqual(safe_stem("../../etc/passwd"), "passwd")

    def test_batch_continues_after_a_failure(self):
        def caller(body):
            if body["filename"] == "bad.pdf":
                raise ExtractError("HTTP 503: down", status=503)
            return {"text": "hello " + body["filename"]}

        with tempfile.TemporaryDirectory() as directory:
            results = run_batch(
                [
                    {"filename": "bad.pdf", "data": b"a"},
                    {"filename": "good.pdf", "data": b"b"},
                ],
                {"mode": "slow"},
                directory,
                caller,
            )
            self.assertFalse(results[0]["ok"])
            self.assertTrue(results[1]["ok"])
            self.assertEqual((Path(directory) / "good.txt").read_text(encoding="utf-8"), "hello good.pdf")
            log = (Path(directory) / "failures.log").read_text(encoding="utf-8")
            self.assertIn("bad.pdf", log)
            self.assertIn("503", log)

    def test_summaries_are_appended(self):
        text = render_text({"text": "body", "summaries": {"en": "short"}})
        self.assertIn("body", text)
        self.assertIn("short", text)

    def test_call_uses_bearer_and_two_hour_timeout(self):
        seen = {}

        def opener(request, timeout, context=None):
            seen["timeout"] = timeout
            seen["auth"] = request.get_header("Authorization")
            seen["agent"] = request.get_header("User-agent")
            seen["url"] = request.full_url
            seen["context"] = context

            class Response:
                def read(self):
                    return b'{"text":"ok"}'

                def __enter__(self):
                    return self

                def __exit__(self, *args):
                    return False

            return Response()

        payload = call_brief(
            "https://server.aiepic.app",
            "secret-token",
            {"filename": "a.txt", "file": "YQ==", "mode": "slow"},
            opener=opener,
            target="internet",
        )
        self.assertEqual(payload["text"], "ok")
        self.assertEqual(seen["timeout"], 7200)
        self.assertEqual(seen["auth"], "Bearer secret-token")
        self.assertEqual(seen["agent"], "pizote-extract")
        self.assertEqual(seen["url"], "https://server.aiepic.app/v1/documents")
        self.assertIsNotNone(seen["context"])
        self.assertTrue(seen["context"].check_hostname)

    def test_lan_url_detection(self):
        self.assertTrue(is_lan_url("https://192.168.100.5:31281"))
        self.assertFalse(is_lan_url("https://server.aiepic.app"))

    def test_lan_skips_tls_verification(self):
        import ssl as ssl_mod

        context = ssl_context_for(
            "https://192.168.100.5:31281",
            target="lan",
        )
        self.assertFalse(context.check_hostname)
        self.assertEqual(context.verify_mode, ssl_mod.CERT_NONE)

    def test_failure_log_is_one_json_line(self):
        with tempfile.TemporaryDirectory() as directory:
            append_failure(directory, "scan.tiff", "HTTP 429: busy")
            line = (Path(directory) / "failures.log").read_text(encoding="utf-8").strip()
            self.assertIn("scan.tiff", line)
            self.assertNotIn("\n", line)


if __name__ == "__main__":
    unittest.main()
