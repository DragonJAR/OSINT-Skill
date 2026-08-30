#!/usr/bin/env python3
"""Stdlib-only secret scanner.

Mirrors the secret-pattern catalog in `references/regex-catalog.md`
byte-for-byte: the catalog documents 63 tagged pattern entries and this
script implements all 62 secret patterns among them. The one remaining
entry (Microsoft Tenant GUID, LOW) is an identifier deliberately left
catalog-only: a bare-GUID regex would fire on every UUID.

Usage:
  echo "AKIAIOSFODNN7EXAMPLE" | python3 secret_scan.py
  python3 secret_scan.py file1.txt file2.js dir/

Output: one JSON object per line:
  {pattern, severity, category, match, source, line}

Exit codes:
  0 — completed (regardless of whether secrets found)
  2 — invalid arguments
"""
import json
import os
import re
import sys

SEV_CRITICAL = "critical"
SEV_HIGH = "high"
SEV_MEDIUM = "medium"
SEV_LOW = "low"

# Ordering is cosmetic (every pattern runs on every line); most-specific first just reads better.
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


def scan_text(text, source="<stdin>"):
    """Scan a text blob; yield one dict per match."""
    for line_no, line in enumerate(text.splitlines(), start=1):
        for name, sev, cat, rx in COMPILED:
            for m in rx.finditer(line):
                yield {
                    "pattern": name,
                    "severity": sev,
                    "category": cat,
                    "match": m.group(0)[:80],   # truncate to avoid huge dumps
                    "source": source,
                    "line": line_no,
                }


def scan_path(path):
    """Recursively scan a file or directory, pruning noisy directories."""
    if os.path.isdir(path):
        for root, dirs, files in os.walk(path):
            # Prune in-place so os.walk does not descend into noisy dirs.
            dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
            for f in sorted(files):
                yield from scan_path(os.path.join(root, f))
        return
    try:
        if os.path.getsize(path) > MAX_FILE_BYTES:
            _warn(f"skipped (>10 MB): {path}")
            return
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            yield from scan_text(fh.read(), source=path)
    except OSError as e:
        _warn(f"skipped (unreadable): {path}: {e}")


def _warn(msg):
    print(f"warning: {msg}", file=sys.stderr)


def main():
    if len(sys.argv) > 1:
        if sys.argv[1] in ("-h", "--help"):
            print(__doc__)
            sys.exit(0)
        bad = [a for a in sys.argv[1:] if not os.path.exists(a)]
        if bad:
            for a in bad:
                _warn(f"path does not exist: {a}")
            sys.exit(2)
        for arg in sys.argv[1:]:
            if os.path.isfile(arg) and not os.access(arg, os.R_OK):
                _warn(f"unreadable (skipped): {arg}")
                continue
            for hit in scan_path(arg):
                print(json.dumps(hit))
    else:
        # Read from stdin
        try:
            data = sys.stdin.read()
        except KeyboardInterrupt:
            _warn("interrupted (SIGINT)")
            sys.exit(130)
        for hit in scan_text(data):
            print(json.dumps(hit))


if __name__ == "__main__":
    main()
