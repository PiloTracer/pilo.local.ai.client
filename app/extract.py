"""Send documents to the brief API and store the returned text."""

import base64
import json
import ssl
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

DEFAULT_MODE = "slow"
MODES = ("slow", "stir", "force")
TASKS = ("text", "table", "figure")
LANGUAGES = ("en", "es")
TIMEOUT_SECONDS = 2 * 60 * 60
USER_AGENT = "pizote-extract"
INTERNET_URL = "https://server.aiepic.app"
LAN_URL = "https://192.168.100.5:31281"
LAN_HOSTS = {"192.168.100.5", "127.0.0.1", "localhost", "brief"}


class ExtractError(Exception):
    def __init__(self, message, status=None):
        super().__init__(message)
        self.status = status


def normalize_mode(mode):
    if mode is None or str(mode).strip() == "":
        return DEFAULT_MODE
    value = str(mode).strip().lower()
    if value not in MODES:
        raise ExtractError("mode must be slow, stir, or force")
    return value


def normalize_task(task):
    value = (task or "text").strip().lower()
    if value not in TASKS:
        raise ExtractError("task must be text, table, or figure")
    return value


def normalize_language(language):
    value = (language or "en").strip().lower()
    if value not in LANGUAGES:
        raise ExtractError("language must be en or es")
    return value


def safe_stem(filename):
    stem = Path(str(filename)).name
    stem = Path(stem).stem
    cleaned = "".join(ch if ch.isalnum() or ch in "._- " else "_" for ch in stem).strip()
    return cleaned or "document"


def output_path(directory, filename):
    directory = Path(directory)
    stem = safe_stem(filename)
    candidate = directory / f"{stem}.txt"
    number = 2
    while candidate.exists():
        candidate = directory / f"{stem}-{number}.txt"
        number += 1
    return candidate


def build_body(filename, data, mode, task="text", summarize=False, title="", language="en"):
    name = Path(str(filename)).name
    if not name or name in (".", ".."):
        raise ExtractError("filename is required")
    if not isinstance(data, (bytes, bytearray)):
        raise ExtractError("file bytes are required")
    body = {
        "filename": name,
        "file": base64.b64encode(bytes(data)).decode("ascii"),
        "mode": normalize_mode(mode),
        "task": normalize_task(task),
    }
    if summarize:
        body["summarize"] = True
        if title:
            body["title"] = str(title)
        body["language"] = normalize_language(language)
    return body


def render_text(payload):
    if not isinstance(payload, dict) or not isinstance(payload.get("text"), str):
        raise ExtractError("response has no text")
    text = payload["text"]
    summaries = payload.get("summaries")
    if summaries in (None, "", [], {}):
        return text
    if isinstance(summaries, str):
        extra = summaries
    else:
        extra = json.dumps(summaries, ensure_ascii=False, indent=2)
    return text + "\n\n" + extra


def append_failure(directory, filename, reason):
    directory = Path(directory)
    directory.mkdir(parents=True, exist_ok=True)
    log = directory / "failures.log"
    line = json.dumps(
        {"file": Path(str(filename)).name, "error": str(reason)},
        ensure_ascii=False,
    )
    with log.open("a", encoding="utf-8") as handle:
        handle.write(line + "\n")


def is_lan_url(url):
    host = (urllib.parse.urlparse(url).hostname or "").lower()
    return host in LAN_HOSTS


def ssl_context_for(url, target=None):
    """Internet uses the system trust store. LAN does not verify TLS.

    Local operation talks to a self-signed endpoint on the LAN. No client
    certificate is required; verification is skipped (same role as curl -k).
    """
    lan = (target or "").strip().lower() == "lan" or is_lan_url(url)
    if not lan:
        return ssl.create_default_context()
    context = ssl._create_unverified_context()
    context.check_hostname = False
    context.verify_mode = ssl.CERT_NONE
    return context


def call_brief(
    url,
    token,
    body,
    target=None,
    timeout=TIMEOUT_SECONDS,
    opener=None,
):
    if not token:
        raise ExtractError("BRIEF_TOKEN is not set", status=500)
    payload = json.dumps(body).encode("utf-8")
    request = urllib.request.Request(
        url.rstrip("/") + "/v1/documents",
        data=payload,
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
            "User-Agent": USER_AGENT,
        },
        method="POST",
    )
    context = ssl_context_for(url, target=target)
    try:
        if opener is not None:
            response = opener(request, timeout=timeout, context=context)
        else:
            response = urllib.request.urlopen(request, timeout=timeout, context=context)
        with response:
            raw = response.read()
    except ExtractError:
        raise
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:500]
        raise ExtractError(f"HTTP {exc.code}: {detail}", status=exc.code) from exc
    except urllib.error.URLError as exc:
        raise ExtractError(f"brief API unreachable: {exc.reason}") from exc
    try:
        return json.loads(raw.decode("utf-8"))
    except json.JSONDecodeError as exc:
        raise ExtractError("brief API did not return JSON") from exc


def run_batch(items, settings, output_dir, caller):
    """Process each file. One failure does not stop the rest."""
    directory = Path(output_dir)
    directory.mkdir(parents=True, exist_ok=True)
    results = []
    for item in items:
        filename = item.get("filename") or "document"
        try:
            body = build_body(
                filename,
                item.get("data", b""),
                settings.get("mode"),
                task=settings.get("task"),
                summarize=bool(settings.get("summarize")),
                title=settings.get("title") or "",
                language=settings.get("language") or "en",
            )
            payload = caller(body)
            text = render_text(payload)
            path = output_path(directory, filename)
            path.write_text(text, encoding="utf-8")
            results.append(
                {"file": Path(str(filename)).name, "ok": True, "saved": path.name}
            )
        except Exception as exc:
            append_failure(directory, filename, exc)
            results.append(
                {"file": Path(str(filename)).name, "ok": False, "error": str(exc)}
            )
    return results
