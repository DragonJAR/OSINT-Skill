# Secret Pattern Catalog (63 tagged secret patterns — 62 mirrored in scripts/secret_scan.py, 1 catalog-only — plus 10 extraction/identifier helpers; 73 entries total)

## Usage
Scan any text (JavaScript, HTML, config files, source code, emails, documents) for these patterns. Each pattern includes severity based on potential impact.

**Executable mirror:** `scripts/secret_scan.py` implements this catalog for `code_exec`-capable agents. Patterns marked *"(with ... context)"* require surrounding context and are catalog-only (too noisy without it); the scanner mirrors the high-signal, context-free subset plus typed contextual variants.

## Cloud Providers

### AWS Access Key (CRITICAL)
```
\b(AKIA|ASIA)[0-9A-Z]{16}\b
```

### AWS Secret Key - Typed (CRITICAL)
```
(?i)aws[_\-]?secret[_\-]?access[_\-]?key['\"\s:=]+([A-Za-z0-9/+=]{40})
```

### AWS Secret Key - Loose (HIGH)
```
(?i)aws(.{0,20})?(secret|sk)[\"'=: ]+([0-9a-z/+=]{40})
```

### GCP Service Account JSON (CRITICAL)
```
"type"\s*:\s*"service_account"
```

### Google API Key (HIGH)
```
\bAIza[0-9A-Za-z_\-]{35}\b
```

## Code Hosting

### GitHub Classic PAT (CRITICAL)
```
\bghp_[A-Za-z0-9]{36}\b
```

### GitHub Fine-grained PAT (CRITICAL)
```
\bgithub_pat_[A-Za-z0-9_]{82}\b
```

### GitHub OAuth Token (HIGH)
```
\bgho_[A-Za-z0-9]{36}\b
```

### GitHub Server-to-Server Token (HIGH)
```
\bgh[usr]_[A-Za-z0-9]{36,}\b
```

## Payment

### Stripe Live Key (CRITICAL)
```
\bsk_live_[0-9A-Za-z]{24,}\b
```

### Stripe Test Key (LOW)
```
\bsk_test_[0-9A-Za-z]{24,}\b
```

## Communication

### Slack Token (HIGH)
```
\bxox[abpors]-[0-9A-Za-z\-]{10,48}\b
```

### Slack Webhook (MEDIUM)
```
https://hooks\.slack\.com/services/T[A-Z0-9]+/B[A-Z0-9]+/[A-Za-z0-9]+
```

### SendGrid Key (HIGH)
```
\bSG\.[A-Za-z0-9_\-]{22}\.[A-Za-z0-9_\-]{43}\b
```

### Mailgun Private Key (HIGH)
```
\bkey-[0-9a-f]{32}\b
```
(Mailgun private keys are `key-` + 32 hex characters. The former broader `[0-9a-zA-Z]{32}` variant was removed as a duplicate superset that only added false positives.)

### Twilio API Key (HIGH)
```
\bSK[0-9a-fA-F]{32}\b
```

### Twilio Account SID (MEDIUM)
```
\bAC[a-f0-9]{32}\b
```

### Twilio Auth Token (HIGH)
```
(?i)twilio(.{0,20})?(auth|token)[\"'=: ]+([a-f0-9]{32})
```

## PaaS

### Heroku API Key (MEDIUM)
```
(?i)heroku(.{0,20})?api[_\-]?key[\"'=: ]+([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})
```

## Firebase

### Firebase URL (LOW)
```
\bhttps?://[a-z0-9\-]+\.firebaseio\.com\b
```

## Authentication

### JWT (MEDIUM)
```
\beyJ[A-Za-z0-9_\-]{10,}\.eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\b
```

### Bearer Token (MEDIUM)
```
(?i)authorization[\"'=: ]+bearer\s+[A-Za-z0-9._\-]{20,}
```

### Basic Auth in URL (MEDIUM)
```
https?://[^/\s:@]+:[^/\s:@]+@[^/\s]+
```

## Private Keys (CRITICAL)

### RSA Private Key (CRITICAL)
```
-----BEGIN RSA PRIVATE KEY-----
```

### EC Private Key (CRITICAL)
```
-----BEGIN EC PRIVATE KEY-----
```

### OpenSSH Private Key (CRITICAL)
```
-----BEGIN OPENSSH PRIVATE KEY-----
```

### Generic Private Key (CRITICAL)
```
-----BEGIN (?:[A-Z]+ )?PRIVATE KEY-----
```
Matches DSA, PGP, or unspecified PEM private-key headers; specific algorithms are detected by the dedicated RSA/EC/OpenSSH entries above.

## Generic

### Generic API Key (MEDIUM)
```
(?i)(?:api[_\-]?key|api[_\-]?secret|access_token|secret[_\-]?key|secret[_\-]?token)['\"\s:=]+[\"']([A-Za-z0-9+/=_\-]{24,})[\"']
```
In regex semantics `\"` and `"` are identical (an escaped quote matches a literal quote); this block mirrors the exact string used in `scripts/secret_scan.py` so the two stay textually in sync.

## AI APIs (Modern)

### Anthropic API Key (CRITICAL)
```
\bsk-ant-(?:api03|admin01)-[A-Za-z0-9_\-]{93,}\b
```

### OpenAI API Key Legacy (CRITICAL)
```
\bsk-[A-Za-z0-9]{20}T3BlbkFJ[A-Za-z0-9]{20}\b
```

### OpenAI Project Key (CRITICAL)
```
\bsk-proj-[A-Za-z0-9_\-]{40,}T3BlbkFJ[A-Za-z0-9_\-]{40,}\b
```

### OpenAI User Session (HIGH)
```
\bsess-[A-Za-z0-9]{40}\b
```

### HuggingFace Token (HIGH)
```
\bhf_[A-Za-z0-9]{30,}\b
```

## Cloud Infrastructure

### Cloudflare API Token (CRITICAL)
```
(?i)(?:cf|cloudflare)[_\-]?api[_\-]?token['\"\s:=]+[A-Za-z0-9_\-]{40}\b
```

### Cloudflare Global API Key (CRITICAL)
```
(?i)cf[_\-]?api[_\-]?key['\"\s:=]+([a-f0-9]{37})
```

### DigitalOcean Token (HIGH)
```
\bdop_v1_[a-f0-9]{64}\b
```

## Package Registries

### npm Token (HIGH)
```
\bnpm_[A-Za-z0-9]{36}\b
```

### PyPI Token (HIGH)
```
\bpypi-AgE[A-Za-z0-9_\-]{20,}\b
```

### Docker Hub PAT (HIGH)
```
\bdckr_pat_[A-Za-z0-9_\-]{27,}\b
```

## SaaS

### Atlassian API Token (HIGH)
```
\bATATT3xFfGF0[A-Za-z0-9_\-]{180,}\b
```

### Linear API Key (MEDIUM)
```
\blin_api_[A-Za-z0-9]{40}\b
```

## Observability

### New Relic License Key (MEDIUM)
```
\b(?:NRA[AKL]|NRBR)-[A-Fa-f0-9]{27,68}\b
```
Covers `NRAA`/`NRAK`/`NRBR` prefixes and the newer 64-char `NRAL` ingest-license format; mixed case allowed (real keys frequently contain lowercase hex).

### DataDog API Key (HIGH)
```
(?i)dd[_\-]?api[_\-]?key['\"\s:=]+([a-f0-9]{32})
```

### Sentry DSN (LOW)
```
https://[a-f0-9]+@o[0-9]+\.ingest\.sentry\.io/[0-9]+
```

## Tunneling

### ngrok Auth Token (MEDIUM)
```
\b[12][A-Za-z0-9]{26}_[A-Za-z0-9]{32,}\b
```

## Bot Tokens

### Discord Bot Token (HIGH)
```
(?a)\b[MN][A-Za-z\d]{23}\.[\w\-]{6}\.[\w\-]{27}\b
```

### Telegram Bot Token (HIGH)
```
\b\d{8,10}:[A-Za-z0-9_\-]{35}\b
```

## Supply Chain & Package Registry (additional registries)

### Maven Central Token (MEDIUM)
```
(?i)maven['\"\s:=]+[A-Za-z0-9_\-]{20,}
```

### RubyGems API Key (MEDIUM)
```
(?i)rubygems['\"\s:=]+[a-f0-9]{40}
```

### Cargo Registry Token (Rust) (MEDIUM)
```
(?i)cargo['\"\s:=]+[A-Za-z0-9_\-]{20,}
```

### NuGet API Key (MEDIUM)
```
(?i)nuget['\"\s:=]+[A-Za-z0-9_\-]{20,}
```

## Cloud Services (Additional)

### Azure Storage Account Key (CRITICAL)
```
(?i)(?:account[_\-]?key|azure[_\-]?storage[_\-]?key)['\"\s:=]+[A-Za-z0-9+/]{86}==
```

### Google Service Account Token (HIGH)
```
\bya29\.[A-Za-z0-9_\-]{20,}\b
```

### Vercel Token (MEDIUM)
```
\bvercel_[A-Za-z0-9]{24,}\b
```

### Netlify Token (MEDIUM)
```
\bnfp_[A-Za-z0-9]{24,}\b
```

## Additional Identifiers

### Discord Webhook URL (MEDIUM)
```
https://discord(?:app)?\.com/api/webhooks/[0-9]{15,21}/[A-Za-z0-9_\-]{60,}
```
Matches only the executable webhook endpoint (`/api/webhooks/{id}/{token}`), which is the actual secret. Channel URLs (`discord.com/channels/...`) are public navigation links, not credentials, and are intentionally not flagged.

**Slack Workspace Webhook:** see the regex in the Communication section above.

### Telegram Chat Invite Link (LOW)
```
https://t\.me/[+a-zA-Z0-9_]{5,}
```

## Endpoint Extraction Regexes (3 tiers)

### Tier 1 - Broad Path Capture
```
['"\`](/[A-Za-z0-9_\-./{}\[\]?=&%:]+)['"\`]
```

### Tier 2 - API-Biased Filter
```
['"\`](/[A-Za-z0-9_\-./]*(?:api|graphql|gql|v\d+|swagger|admin|auth|login|user|internal|private|debug|test|staging|dev)[A-Za-z0-9_\-./]*)['"\`]
```

### Tier 3 - Full URL Capture
```
\bhttps?://[A-Za-z0-9.\-]+\.[A-Za-z]{2,}(?::\d+)?[/A-Za-z0-9_\-./{}\[\]?=&%:#]*
```

## Internal Host Leakage Patterns

### RFC1918 Private IPs
```
\b(?:(?:10\.(?:\d{1,3}\.){2}\d{1,3})|(?:172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})|(?:192\.168\.\d{1,3}\.\d{1,3}))\b
```

### Internal DNS Suffixes
```
\b[A-Za-z0-9\-]+\.(?:internal|corp|lan|intranet|local|prod|staging|dev|qa|test)\b
```

### Kubernetes Service DNS
```
\b[A-Za-z0-9\-]+\.[A-Za-z0-9\-]+\.svc(?:\.cluster\.local)?\b
```

## Email Regex
```
\b[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}\b
```

## AWS Account ID / ARN Patterns
```
\barn:aws:[a-z0-9\-]+:[a-z0-9\-]*:([0-9]{12}):\b
```
```
(?i)["']?account[_\-]?id["']?\s*[:=]\s*["']([0-9]{12})["']
```

### Microsoft Tenant GUID (LOW)
```
\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b
```

### Google OAuth Client ID (LOW)
```
\b\d{8,}-[a-z0-9]{10,40}\.apps\.googleusercontent\.com\b
```
Identifies the GCP project's OAuth client — pivots to project enumeration via the numeric prefix; not a secret by itself.

## GitHub Code-Search Dorks (13 templates)
```
filename:.env "{domain}"
filename:.env.example "{domain}"
filename:config "{domain}" password
"AWS_ACCESS_KEY_ID" "{domain}"
"AWS_SECRET_ACCESS_KEY" "{domain}"
password "{domain}" filetype:py
api_key "{domain}"
secret "{domain}"
"Bearer" "{domain}"
"id_rsa" "{domain}"
".git-credentials" "{domain}"
"wp-config.php" "{domain}"
@{domain} password
```

## Google Dork Categories (80+ templates)
See `references/wordlists.md` (Smart Query Generator v2 — Organization Recon Multi-Language Dorks) and the inline templates above for the full dork corpus organized by category: files, admin/login, secrets, cloud/CI, docs, vuln indicators, internal tools, backups, sector-specific, and result classification.

## Supply Chain Dork Templates
```
# npm package typosquat
site:npmjs.com "{legitimate-package-name}" -author:{official-author}

# PyPI package typosquat
site:pypi.org "{legitimate-package-name}"

# Docker Hub unofficial images
site:hub.docker.com "{organization-name}/" -verified

# GitHub Actions secrets exposure
site:github.com "{organization}" "AWS_SECRET_ACCESS_KEY" OR "stripe_secret" path:.github/workflows

# CI/CD pipeline tokens
site:github.com "{organization}" "NPM_TOKEN" OR "PYPI_API_TOKEN" OR "DOCKER_HUB_TOKEN"

# Dependency confusion detection
site:registry.npmjs.org "{internal-package-name}"
site:pypi.org "{internal-package-name}"
```

## Anti-Bot / CAPTCHA / Block Detection Patterns

### HTTP Response Block Detection

These patterns detect when a web_scrape or http_request is blocked by anti-bot systems:

```regex
# Cloudflare challenge page
cf[-_]ray|cloudflare|cf[-_]browser[-_]verification|challenge[-_]platform|cf[-_]turnstile|just[-_]a[-_]moment|checking[-_]your[-_]browser

# CAPTCHA indicators
captcha|recaptcha|hcaptcha|grecaptcha|challenge[-_]form|verify[-_]you[-_]are[-_]human|are[-_]you[-_]a[-_]robot|human[-_]verification|captcha[-_]bypass

# Generic WAF/block pages
access[-_]denied|forbidden|request[-_]blocked|security[-_]service|waf|firewall|blocked[-_]by|not[-_]allowed|suspicious[-_]activity|automated[-_]access|bot[-_]detected|anti[-_]bot

# Rate limiting indicators
rate[-_]limit|too[-_]many[-_]requests|429|throttl|retry[-_]after|temporarily[-_]unavailable|service[-_]unavailable|503

# JavaScript challenge pages
javascript[-_]required|enable[-_]javascript|js[-_]challenge|browser[-_]check|please[-_]wait|checking|redirecting

# Honey pot indicators (rare)
honeypot|trap|decoy

# Specific anti-bot headers
cf[-_]connecting[-_]ip|cf[-_]ipcountry|cf[-_]visitor[-_]scheme|cf[-_]worker|x[-_]frame[-_]options|content[-_]security[-_]policy
```

### Block Response Classification

| Pattern Category | HTTP Status | Response Headers | Body Indicators | Action |
|---|---|---|---|---|
| Cloudflare Challenge | 403, 503 | `cf-ray`, `cf-cache-status` | "Checking your browser", "Just a moment" | Rotate to Google cache (Section 51) |
| hCaptcha/reCAPTCHA | 200 | None | CAPTCHA iframe, "Verify you are human" | Use alternative source |
| Generic WAF | 403 | `x-waf-event`, `server: cloudflare` | "Access Denied", "Request Blocked" | Back off, try alternative source |
| Rate Limit | 429, 503 | `retry-after` | "Too many requests" | Respect wait time, then retry once |
| JS Challenge | 200, 403 | None | "Enable JavaScript", "Please wait" | Try cached version or alternative |
| IP Ban | 403 | None | Empty body or generic block | Mark source BLOCKED for this phase |

### Source-Specific Block Detection

| Source | Common Block Method | Detection Pattern | Recommended Fallback |
|---|---|---|---|
| TrueCaller | Cloudflare + JS challenge | `cf-ray` header + "Just a moment" body | Google dork snippets, alternative caller ID sites |
| NumLookup | Cloudflare | `cf-ray` header + CAPTCHA iframe | Google dork, Sync.me, SpyDialer |
| Tellows | Cloudflare | `cf-ray` header | Google dork, ShouldIAnswer |
| crt.sh | Database overload (502/503) | `502 Bad Gateway` | Google dork `site:crt.sh`, web_scrape on cached Google |
| Wayback CDX | Rate limit | `429 Too Many Requests` | Bing cache, Google cache |
| rdap.org | Rate limit | `429` or slow response | web_scrape on whois.com, registrar WHOIS |
| Shodan InternetDB | Rate limit | `429` | FOFA, ZoomEye, BinaryEdge |
| VirusTotal | Rate limit + CAPTCHA | `429` + CAPTCHA | OTX, URLhaus, MalwareBazaar |
| dnsdumpster.com | CAPTCHA | CAPTCHA iframe | RDAP, SecurityTrails |
| LinkedIn | Login wall + Cloudflare | `checkpoint` URL, `cf-ray` | Google SERP snippets, public directory |

### User-Agent Rotation Patterns

When a source blocks based on User-Agent, rotate through these patterns:

```
Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36
Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36
Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:126.0) Gecko/20100101 Firefox/126.0
Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.15
Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36
```

**Rule**: Do NOT rotate User-Agent for sources that block based on IP/TLS fingerprint. Only rotate for simple UA-based blocking. See Section 51 for the full anti-block protocol.

### Bitcoin Address - P2PKH (LOW)
```
\b1[1-9A-HJ-NP-Za-km-z]{25,34}\b
```

### Bitcoin Address - P2SH (LOW)
```
\b3[1-9A-HJ-NP-Za-km-z]{25,34}\b
```

### Bitcoin Address - Bech32 (LOW)
```
\bbc1[a-z0-9]{39,59}\b
```

### Monero Address (LOW)
```
\b[48][0-9AB][1-9A-HJ-NP-Za-km-z]{93}\b
```
