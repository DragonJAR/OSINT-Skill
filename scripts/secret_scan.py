#!/usr/bin/env python3
"""Stdlib-only secret scanner with redacted JSONL output.

Mirrors the secret-pattern catalog in `references/regex-catalog.md`.
The catalog's Microsoft Tenant GUID (LOW) is deliberately catalog-only:
a bare-GUID regex would fire on every UUID. All other tagged secret patterns
must match this scanner (enforced by scripts/lint.sh).

Usage:
  echo "AKIAIOSFODNN7EXAMPLE" | python3 secret_scan.py
  python3 secret_scan.py file1.txt file2.js dir/

Output: one JSON object per line:
  {pattern, severity, category, source, line, match_redacted, match_sha256}
`match_sha256` is the lowercase SHA-256 hex digest of the exact match.
`match_redacted` is a best-effort redaction such as `AKIA…MPLE`; it never contains
the full secret. Findings are emitted for each regex match, so one line may
produce multiple objects.

Coverage: a directory is complete only when no directory was excluded, no file
was skipped for size or access errors, and no path disappeared during the walk. Skipped paths are
reported on stderr with their reason. Exit codes:
  0 — scan completed, regardless of findings (including an empty directory)
  2 — invalid arguments (unknown option, missing path, extra stdin operand)
  3 — incomplete coverage because one or more paths were skipped/inaccessible
"""
import errno
import hashlib
import io
import json
import os
import re
import stat
import sys
import tempfile
import unittest
from contextlib import redirect_stderr
from unittest import mock
from bisect import bisect_right

SEV_CRITICAL = "critical"
SEV_HIGH = "high"
SEV_MEDIUM = "medium"
SEV_LOW = "low"

# Ordering is cosmetic; most-specific first just reads better.
PATTERNS = [
    # AWS
    ("AWS_ACCESS_KEY",       SEV_CRITICAL, "aws",         r"\b(AKIA|ASIA)[0-9A-Z]{16}\b"),
    ("AWS_SECRET_TYPED",     SEV_CRITICAL, "aws",         r"(?i)aws[_\-]?secret[_\-]?access[_\-]?key['\"\s:=]+([A-Za-z0-9/+=]{40})"),
    ("AWS_SECRET_LOOSE",     SEV_HIGH,     "aws",         r"(?i)aws(.{0,20})?(secret|sk)[\"'=: ]+([0-9a-z/+=]{40})"),

    # Google Cloud Platform
    ("GCP_SERVICE_ACCOUNT",  SEV_CRITICAL, "gcp",         r'"type"\s*:\s*"service_account"'),
    ("GOOGLE_API_KEY",       SEV_HIGH,     "gcp",         r"\bAIza[0-9A-Za-z_\-]{35}\b"),
    ("GOOGLE_OAUTH_CLIENT",  SEV_LOW,   "gcp",         r"\b\d{8,}-[a-z0-9]{10,40}\.apps\.googleusercontent\.com\b"),
    ("GOOGLE_SA_TOKEN",      SEV_HIGH,     "gcp",         r"\bya29\.[A-Za-z0-9_\-]{20,}\b"),

    # GitHub
    ("GH_PAT_CLASSIC",       SEV_CRITICAL, "github",      r"\bghp_[A-Za-z0-9]{36}\b"),
    ("GH_PAT_FINEGRAINED",   SEV_CRITICAL, "github",      r"\bgithub_pat_[A-Za-z0-9_]{82}\b"),
    ("GH_OAUTH",             SEV_HIGH,     "github",      r"\bgho_[A-Za-z0-9]{36}\b"),
    ("GH_S2S",               SEV_HIGH,     "github",      r"\bgh[usr]_[A-Za-z0-9]{36,}\b"),

    # Stripe
    ("STRIPE_LIVE",          SEV_CRITICAL, "stripe",      r"\bsk_live_[0-9A-Za-z]{24,}\b"),
    ("STRIPE_TEST",          SEV_LOW,      "stripe",      r"\bsk_test_[0-9A-Za-z]{24,}\b"),

    # Slack
    ("SLACK_TOKEN",          SEV_HIGH,     "slack",       r"\bxox[abpors]-[0-9A-Za-z\-]{10,48}\b"),
    ("SLACK_WEBHOOK",        SEV_MEDIUM,   "slack",       r"https://hooks\.slack\.com/services/T[A-Z0-9]+/B[A-Z0-9]+/[A-Za-z0-9]+"),

    # Email service providers
    ("SENDGRID",             SEV_HIGH,     "email_svc",   r"\bSG\.[A-Za-z0-9_\-]{22}\.[A-Za-z0-9_\-]{43}\b"),
    ("MAILGUN_KEY",          SEV_HIGH,     "email_svc",   r"\bkey-[0-9a-f]{32}\b"),

    # Twilio
    ("TWILIO_API",           SEV_HIGH,     "twilio",      r"\bSK[0-9a-fA-F]{32}\b"),
    ("TWILIO_SID",           SEV_MEDIUM,   "twilio",      r"\bAC[a-f0-9]{32}\b"),
    ("TWILIO_AUTH",          SEV_HIGH,     "twilio",      r"(?i)twilio(.{0,20})?(auth|token)[\"'=: ]+([a-f0-9]{32})"),

    # PaaS
    ("HEROKU_API",           SEV_MEDIUM,   "paas",        r"(?i)heroku(.{0,20})?api[_\-]?key[\"'=: ]+([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})"),

    # Firebase
    ("FIREBASE_URL",         SEV_LOW,      "firebase",    r"\bhttps?://[a-z0-9\-]+\.firebaseio\.com\b"),

    # Tokens / auth headers
    ("JWT",                  SEV_MEDIUM,   "jwt",         r"\beyJ[A-Za-z0-9_\-]{10,}\.eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\b"),
    ("BEARER_AUTH",          SEV_MEDIUM,   "bearer",      r"(?i)authorization[\"'=: ]+bearer\s+[A-Za-z0-9._\-]{20,}"),
    ("BASIC_AUTH_URL",       SEV_MEDIUM,   "basic_auth",  r"https?://[^/\s:@]+:[^/\s:@]+@[^/\s]+"),

    # Private keys
    ("RSA_PRIVKEY",          SEV_CRITICAL, "private_key", r"-----BEGIN RSA PRIVATE KEY-----"),
    ("EC_PRIVKEY",           SEV_CRITICAL, "private_key", r"-----BEGIN EC PRIVATE KEY-----"),
    ("OPENSSH_PRIVKEY",      SEV_CRITICAL, "private_key", r"-----BEGIN OPENSSH PRIVATE KEY-----"),
    ("GENERIC_PRIVKEY",      SEV_CRITICAL, "private_key", r"-----BEGIN (?:[A-Z]+ )?PRIVATE KEY-----"),

    # Generic
    ("GENERIC_API_KEY",      SEV_MEDIUM,   "generic",     r"(?i)(?:api[_\-]?key|api[_\-]?secret|access_token|secret[_\-]?key|secret[_\-]?token)['\"\s:=]+[\"']([A-Za-z0-9+/=_\-]{24,})[\"']"),

    # Modern AI APIs
    ("ANTHROPIC_API",        SEV_CRITICAL, "ai_api",      r"\bsk-ant-(?:api03|admin01)-[A-Za-z0-9_\-]{93,}\b"),
    ("OPENAI_LEGACY",        SEV_CRITICAL, "ai_api",      r"\bsk-[A-Za-z0-9]{20}T3BlbkFJ[A-Za-z0-9]{20}\b"),
    ("OPENAI_PROJECT",       SEV_CRITICAL, "ai_api",      r"\bsk-proj-[A-Za-z0-9_\-]{40,}T3BlbkFJ[A-Za-z0-9_\-]{40,}\b"),
    ("OPENAI_SESSION",       SEV_HIGH,     "ai_api",      r"\bsess-[A-Za-z0-9]{40}\b"),
    ("HUGGINGFACE",          SEV_HIGH,     "ai_api",      r"\bhf_[A-Za-z0-9]{30,}\b"),

    # Cloud infra
    ("CLOUDFLARE_GLOBAL_KEY", SEV_CRITICAL, "infra_api",  r"(?i)cf[_\-]?api[_\-]?key['\"\s:=]+([a-f0-9]{37})"),
    ("CLOUDFLARE_API_TOKEN", SEV_CRITICAL, "infra_api",   r"(?i)(?:cf|cloudflare)[_\-]?api[_\-]?token['\"\s:=]+[A-Za-z0-9_\-]{40}\b"),
    ("DIGITALOCEAN",         SEV_HIGH,     "infra_api",   r"\bdop_v1_[a-f0-9]{64}\b"),
    ("AZURE_STORAGE_KEY",    SEV_CRITICAL, "cloud",       r"(?i)(?:account[_\-]?key|azure[_\-]?storage[_\-]?key)['\"\s:=]+[A-Za-z0-9+/]{86}=="),
    ("VERCEL_TOKEN",         SEV_MEDIUM,   "infra_api",   r"\bvercel_[A-Za-z0-9]{24,}\b"),
    ("NETLIFY_TOKEN",        SEV_MEDIUM,   "infra_api",   r"\bnfp_[A-Za-z0-9]{24,}\b"),

    # Package registries
    ("POSTMAN_API",         SEV_CRITICAL, "package_registry", r"\bPMAK-[a-f0-9]{24}-[a-f0-9]{34}\b"),
    ("NPM_TOKEN",            SEV_HIGH,     "package_registry", r"\bnpm_[A-Za-z0-9]{36}\b"),
    ("PYPI_TOKEN",           SEV_HIGH,     "package_registry", r"\bpypi-AgE[A-Za-z0-9_\-]{20,}\b"),
    ("DOCKER_HUB_PAT",       SEV_HIGH,     "package_registry", r"\bdckr_pat_[A-Za-z0-9_\-]{27,}\b"),
    ("MAVEN_TOKEN",          SEV_MEDIUM,   "package_registry", r"(?i)maven['\"\s:=]+[A-Za-z0-9_\-]{20,}"),
    ("RUBYGEMS_KEY",         SEV_MEDIUM,   "package_registry", r"(?i)rubygems['\"\s:=]+[a-f0-9]{40}"),
    ("NUGET_KEY",            SEV_MEDIUM,   "package_registry", r"(?i)nuget['\"\s:=]+[A-Za-z0-9_\-]{20,}"),
    ("CARGO_TOKEN",          SEV_MEDIUM,   "package_registry", r"(?i)cargo['\"\s:=]+[A-Za-z0-9_\-]{20,}"),

    # SaaS
    ("ATLASSIAN_TOKEN",      SEV_HIGH,     "saas_api",    r"\bATATT3xFfGF0[A-Za-z0-9_\-]{180,}\b"),
    ("LINEAR_API",           SEV_MEDIUM,   "saas_api",    r"\blin_api_[A-Za-z0-9]{40}\b"),

    # Observability
    ("NEWRELIC_LICENSE",     SEV_MEDIUM,   "observability", r"\b(?:NRA[AKL]|NRBR)-[A-Fa-f0-9]{27,68}\b"),
    ("DATADOG_API",          SEV_HIGH,     "observability", r"(?i)dd[_\-]?api[_\-]?key['\"\s:=]+([a-f0-9]{32})"),
    ("SENTRY_DSN",           SEV_LOW,      "observability", r"https://[a-f0-9]+@o[0-9]+\.ingest\.sentry\.io/[0-9]+"),

    # Tunneling
    ("NGROK_AUTH",           SEV_MEDIUM,   "tunneling",   r"\b[12][A-Za-z0-9]{26}_[A-Za-z0-9]{32,}\b"),

    # Bot tokens
    ("DISCORD_BOT",          SEV_HIGH,     "bot_token",   r"(?a)\b[MN][A-Za-z\d]{23}\.[\w\-]{6}\.[\w\-]{27}\b"),

    # Messaging links (identifier leakage)
    ("DISCORD_WEBHOOK_URL",  SEV_MEDIUM,   "bot_token",   r"https://discord(?:app)?\.com/api/webhooks/[0-9]{15,21}/[A-Za-z0-9_\-]{60,}"),
    ("TELEGRAM_BOT",         SEV_HIGH,     "bot_token",   r"\b\d{8,10}:[A-Za-z0-9_\-]{35}\b"),
    ("TELEGRAM_INVITE",      SEV_LOW,      "bot_token",   r"https://t\.me/[+a-zA-Z0-9_]{5,}"),

    # Crypto wallet addresses (identifier class — LOW severity, tracing pivots)
    ("BTC_P2PKH",            SEV_LOW,      "crypto",      r"\b1[1-9A-HJ-NP-Za-km-z]{25,34}\b"),
    ("BTC_P2SH",             SEV_LOW,      "crypto",      r"\b3[1-9A-HJ-NP-Za-km-z]{25,34}\b"),
    ("BTC_BECH32",           SEV_LOW,      "crypto",      r"\bbc1[a-z0-9]{39,59}\b"),
    ("XMR_ADDRESS",          SEV_LOW,      "crypto",      r"\b[48][0-9AB][1-9A-HJ-NP-Za-km-z]{93}\b"),
]

COMPILED = [(n, s, c, re.compile(p)) for (n, s, c, p) in PATTERNS]

# Directories never worth scanning (matched against each path component exactly)
SKIP_DIRS = {
    ".git", "node_modules", "__pycache__", ".venv", "venv",
    "dist", "build", ".cache", ".tox", ".mypy_cache", ".idea",
}

MAX_FILE_BYTES = 10 * 1024 * 1024  # skip files larger than 10 MB


def _open_flags():
    """Reject links at open time; fail closed if O_NOFOLLOW is unavailable."""
    flags = os.O_RDONLY | getattr(os, "O_NONBLOCK", 0)
    nofollow = getattr(os, "O_NOFOLLOW", None)
    if nofollow is None:
        raise RuntimeError("O_NOFOLLOW is required for safe scanning")
    return flags | nofollow


def _scan_fd(path, fd, coverage):
    try:
        info = os.fstat(fd)
        if not stat.S_ISREG(info.st_mode):
            coverage.add(path)
            _warn(f"skipped (not a regular file): {path}")
            return
        if info.st_size > MAX_FILE_BYTES:
            coverage.add(path)
            _warn(f"skipped (>10 MB): {path}")
            return
        with os.fdopen(fd, "rb") as fh:
            fd = None
            data = fh.read(MAX_FILE_BYTES + 1)
            after = os.fstat(fh.fileno())
        if (after.st_size, after.st_mtime_ns, after.st_ctime_ns) != (info.st_size, info.st_mtime_ns, info.st_ctime_ns):
            coverage.add(path)
            _warn(f"skipped (changed during scan): {path}")
            return
        if len(data) != info.st_size:
            coverage.add(path)
            _warn(f"skipped (>10 MB): {path}")
            return
        yield from scan_text(data.decode("utf-8", errors="surrogateescape"), source=path)
    finally:
        if fd is not None:
            os.close(fd)


def redact_match(value):
    """Return a bounded preview that never contains the complete match."""
    if len(value) <= 4:
        return "…"
    keep = min(4, len(value) // 4)
    return value[:keep] + "…" + value[-keep:]


def _newline_lines(text):
    """Yield line starts using only LF, preserving str.splitlines() line numbers."""
    yield 0
    index = text.find("\n")
    while index != -1:
        index += 1
        yield index
        index = text.find("\n", index)


def scan_text(text, source="<stdin>"):
    """Scan all bounded text so multiline patterns work without DOTALL."""
    line_starts = list(_newline_lines(text))
    seen = set()
    for name, sev, cat, rx in COMPILED:
        for match in rx.finditer(text):
            start, end = match.span()
            line_no = bisect_right(line_starts, start)
            key = (name, start, end)
            if key in seen:
                continue
            seen.add(key)
            value = match.group(0)
            yield {
                "pattern": name,
                "severity": sev,
                "category": cat,
                "source": source,
                "line": line_no,
                "match_sha256": hashlib.sha256(value.encode("utf-8", errors="surrogateescape")).hexdigest(),
                "match_redacted": redact_match(value),
            }


def scan_path(path, coverage=None):
    """Recursively scan a file or directory, pruning noisy directories.

    `coverage` is a mutable set of skipped/inaccessible path strings. Any
    entry makes the final scan incomplete (exit 3). Directory symlinks are
    never followed; file symlinks are not scanned because their targets may
    escape the requested roots.
    """
    if coverage is None:
        coverage = set()
    try:
        info = os.lstat(path)
    except FileNotFoundError:
        coverage.add(path)
        _warn(f"skipped (missing path): {path}")
        return
    except OSError as error:
        coverage.add(path)
        _warn(f"skipped (inaccessible): {path}: {error}")
        return
    if stat.S_ISLNK(info.st_mode):
        coverage.add(path)
        _warn(f"skipped (symbolic link): {path}")
        return
    if stat.S_ISDIR(info.st_mode):
        if os.path.basename(os.path.normpath(path)) in SKIP_DIRS:
            coverage.add(path)
            _warn(f"skipped (excluded directory, coverage incomplete): {path}")
            return

        def onerror(error):
            failed = error.filename or path
            coverage.add(failed)
            _warn(f"skipped (unreadable directory): {failed}: {error.strerror}")

        for root, dirs, files in os.walk(path, onerror=onerror, followlinks=False):
            retained = []
            for dirname in sorted(dirs):
                skipped = os.path.join(root, dirname)
                if dirname in SKIP_DIRS:
                    coverage.add(skipped)
                    _warn(f"skipped (excluded directory, coverage incomplete): {skipped}")
                    continue
                if os.path.islink(skipped):
                    coverage.add(os.path.join(root, dirname))
                    _warn(f"skipped (symbolic-link directory): {os.path.join(root, dirname)}")
                else:
                    retained.append(dirname)
            dirs[:] = retained
            for filename in sorted(files):
                yield from scan_path(os.path.join(root, filename), coverage)
        return
    if not stat.S_ISREG(info.st_mode):
        coverage.add(path)
        _warn(f"skipped (not a regular file): {path}")
        return
    fd = None
    try:
        fd = os.open(path, _open_flags())
        yield from _scan_fd(path, fd, coverage)
        fd = None
    except FileNotFoundError:
        coverage.add(path)
        _warn(f"skipped (missing path): {path}")
    except OSError as error:
        coverage.add(path)
        if error.errno == errno.ELOOP:
            _warn(f"skipped (symbolic link): {path}")
        else:
            _warn(f"skipped (unreadable): {path}: {error}")
    finally:
        if fd is not None:
            os.close(fd)


def _warn(msg):
    print(f"warning: {msg}", file=sys.stderr)


def _scan_stdin():
    """Read at most MAX_FILE_BYTES + 1 bytes; None means incomplete coverage."""
    data = sys.stdin.buffer.read(MAX_FILE_BYTES + 1) if hasattr(sys.stdin, "buffer") else sys.stdin.read(MAX_FILE_BYTES + 1)
    if len(data) > MAX_FILE_BYTES:
        return None
    if isinstance(data, bytes):
        data = data.decode("utf-8", errors="surrogateescape")
    return data


def _main(args):
    if args and args[0] in ("-h", "--help"):
        if len(args) > 1:
            _warn("--help does not accept operands")
            return 2
        print(__doc__)
        return 0
    if args == ["--self-test"]:
        suite = unittest.defaultTestLoader.loadTestsFromTestCase(ScannerSelfTest)
        result = unittest.TextTestRunner(stream=sys.stderr, verbosity=1).run(suite)
        return 0 if result.wasSuccessful() else 1
    bad_options = [arg for arg in args if arg.startswith("-")]
    if bad_options:
        for arg in bad_options:
            _warn(f"unknown option: {arg}")
        return 2
    missing = [arg for arg in args if not os.path.lexists(arg)]
    if missing:
        for arg in missing:
            _warn(f"path does not exist: {arg}")
        return 2
    if not args:
        try:
            data = _scan_stdin()
        except KeyboardInterrupt:
            _warn("interrupted (SIGINT)")
            return 130
        except OSError as error:
            _warn(f"could not read stdin: {error}")
            return 3
        if data is None:
            _warn("coverage incomplete: stdin exceeds 10 MB")
            return 3
        for hit in scan_text(data):
            print(json.dumps(hit))
        return 0

    coverage = set()
    for arg in args:
        for hit in scan_path(arg, coverage):
            print(json.dumps(hit))
    if coverage:
        _warn(f"coverage incomplete: {len(coverage)} path(s) skipped or inaccessible")
        return 3
    return 0


def main(argv=None):
    args = sys.argv[1:] if argv is None else argv
    try:
        return _main(args)
    except RuntimeError as error:
        _warn(f"cannot scan safely: {error}")
        return 3


class ScannerSelfTest(unittest.TestCase):
    AWS = "AKIA" + "IOSFODNN7EXAMPLE"

    def test_multiline_aws_typed_and_line(self):
        secret = "A" * 40
        hits = list(scan_text(f"prefix\naws_secret_access_key =\n{secret}\n", source="fixture"))
        aws = [hit for hit in hits if hit["pattern"] == "AWS_SECRET_TYPED"]
        self.assertEqual(len(aws), 1)
        self.assertEqual(aws[0]["line"], 2)
        self.assertEqual(aws[0]["match_sha256"], hashlib.sha256((f"aws_secret_access_key =\n{secret}").encode()).hexdigest())

    def test_wrapped_bearer_and_line(self):
        token = "B" * 24
        hits = list(scan_text(f"Authorization: Bearer\n{token}\n", source="fixture"))
        bearer = [hit for hit in hits if hit["pattern"] == "BEARER_AUTH"]
        self.assertEqual(len(bearer), 1)
        self.assertEqual(bearer[0]["line"], 1)

    def test_dot_stays_line_local(self):
        hits = list(scan_text("aws\nsecret\n" + "C" * 40, source="fixture"))
        self.assertFalse(any(hit["pattern"].startswith("AWS_SECRET") for hit in hits))

    def test_redaction(self):
        self.assertNotIn(self.AWS, redact_match(self.AWS))
        self.assertEqual(redact_match("abc"), "…")

    def test_regular_file_and_line(self):
        if not hasattr(os, "O_NOFOLLOW"):
            self.skipTest("O_NOFOLLOW unavailable")
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "secret.txt")
            with open(path, "w") as fh:
                fh.write("clean\n" + self.AWS + "\n")
            coverage = set()
            hits = list(scan_path(path, coverage))
            self.assertEqual(coverage, set())
            self.assertEqual(len(hits), 1)
            self.assertEqual(hits[0]["pattern"], "AWS_ACCESS_KEY")
            self.assertEqual(hits[0]["line"], 2)

    def test_symlink_skipped(self):
        if not hasattr(os, "O_NOFOLLOW"):
            self.skipTest("O_NOFOLLOW unavailable")
        with tempfile.TemporaryDirectory() as tmp:
            target = os.path.join(tmp, "target")
            link = os.path.join(tmp, "link")
            with open(target, "w") as fh:
                fh.write(self.AWS)
            os.symlink(target, link)
            coverage = set()
            self.assertEqual(list(scan_path(link, coverage)), [])
            self.assertIn(link, coverage)

    def test_changed_during_scan_is_incomplete(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "changing.txt")
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(self.AWS)
            fd = os.open(path, _open_flags())
            try:
                before = os.fstat(fd)
                changed = mock.Mock(
                    st_size=before.st_size + 1,
                    st_mtime_ns=before.st_mtime_ns + 1,
                    st_ctime_ns=before.st_ctime_ns + 1,
                )
                coverage = set()
                diagnostics = io.StringIO()
                with mock.patch("secret_scan.os.fstat", side_effect=[before, changed]), redirect_stderr(diagnostics):
                    hits = list(_scan_fd(path, fd, coverage))
                fd = None
                self.assertEqual(hits, [])
                self.assertEqual(coverage, {path})
                self.assertIn("changed during scan", diagnostics.getvalue())
            finally:
                if fd is not None:
                    os.close(fd)

    def test_hash_preserves_non_utf8_bytes(self):
        raw_file = b"aws\xff secret = " + b"a" * 40
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "non-utf8.txt")
            with open(path, "wb") as fh:
                fh.write(raw_file)
            coverage = set()
            hits = list(scan_path(path, coverage))
            loose = [hit for hit in hits if hit["pattern"] == "AWS_SECRET_LOOSE"]
            self.assertEqual(coverage, set())
            self.assertEqual(len(loose), 1)
            self.assertEqual(loose[0]["match_sha256"], hashlib.sha256(raw_file).hexdigest())

    def test_stdin_cap(self):
        original = sys.stdin
        try:
            sys.stdin = io.BytesIO(b"x" * (MAX_FILE_BYTES + 1))
            self.assertIsNone(_scan_stdin())
        finally:
            sys.stdin = original

    def test_main_stdin_cap_returns_three(self):
        original = sys.stdin
        try:
            sys.stdin = io.BytesIO(b"x" * (MAX_FILE_BYTES + 1))
            self.assertEqual(_main([]), 3)
        finally:
            sys.stdin = original


if __name__ == "__main__":
    sys.exit(main())
