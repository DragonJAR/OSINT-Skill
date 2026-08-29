# OSINT-Skill

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-2.3.0-green.svg)](SKILL.md)
[![Author](https://img.shields.io/badge/author-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![Español](https://img.shields.io/badge/read%20in-Espa%C3%B1ol-blue.svg)](README.es.md)

> World-class OSINT skill for AI agents. It combines recon pipelines, identity fabric mapping, API/JS deep analysis, mobile/cloud attack surface, breach and stealer-log intelligence, secret hunting with validators, email/phone investigation, SOCMINT, person and corporate investigation with entity resolution and anti-hallucination gates, GEOINT and chronolocation, image/video/synthetic-media forensics, marine/air/vehicle OSINT, crypto tracing, threat-actor and dark-web research, WAF/CDN bypass, vulnerability prioritization, phishing feasibility, supply-chain analysis, bug-bounty reporting, and OPSEC — in one DRY workflow.

## 🎯 What This Skill Does

This skill turns an AI agent into a senior-tier open-source intelligence analyst. It can:

- Run the canonical five-stage recon pipeline (Seed Discovery → Asset Expansion → Enrichment → Exposure Analysis → Reporting) with a typed asset-graph model (38 asset types, 23 edge types, provenance metadata).
- Map identity fabric (SSO/IdP fingerprinting, RDAP, browser fingerprints) and discover API surface (Swagger/OpenAPI, GraphQL introspection, endpoint classification, JavaScript deep analysis).
- Cover mobile attack surface (Android/iOS/React-Native/Flutter) and cloud attack surface (bucket enumeration, 20 cloud-native fingerprints, Kubernetes).
- Hunt breaches and stealer logs across 10 sources (HudsonRock, HIBP, DeHashed, IntelX, Lighthouse, LeakCheck, etc.) with cross-validation.
- Bypass WAF/CDN fingerprinting (8 origin-discovery techniques with confidence levels) and prioritize vulnerabilities (CISA KEV +50, EPSS +30, P0–P3 tiers).
- Audit email and phone intelligence (DMARC/SPF/DKIM, MNP-aware carrier inference, header forensics) and run SOCMINT (640+ site username enumeration, platform-specific deep analysis).
- Resolve people and corporate entities with a correlation matrix, anti-hallucination gates, match-confidence scoring, and tiered reliability.
- Geolocate images/video (shadow/chronolocation), reverse-image search (10+ engines), detect synthetic media (C2PA, GAN/propagation artifacts, lip-sync).
- Cover specialized GEOINT: marine (AIS/port cameras), air (Flightradar24/ADS-B), vehicle (license-plate recognition).
- Trace cryptocurrency across multi-chain wallets, DeFi, mixers, and exchanges; profile threat actors (7-step workflow, attribution, 20+ country pivots including MENA and Africa).
- Research the dark web (Tor discovery, Telegram OSINT, Discord reconnaissance).
- Build phishing-feasibility shortlists, run advanced techniques (gRPC/WebSocket, serverless, WebRTC, WAF fingerprinting), and analyze collaboration/SaaS exposure.
- Generate professional bug-bounty reports with executive summary, CVSS 4.0 scoring, and result persistence.

> **Important:** This skill enforces a mandatory OPSEC and authorization posture. It refuses to support illegal collection, unauthorized access, doxxing, or stalking. Every investigation begins with a documented Authorization and Legal Posture gate (§1) and source provenance logging (§2.2).

## 📦 Installation

### Option 1: Clone into Agent Skills Directory

```bash
# For Claude Code / OpenCode agents
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill

# For other agents, place in your skills directory
```

### Option 2: Install Globally

```bash
# Clone to any location
git clone https://github.com/DragonJAR/OSINT-Skill.git

# Add to your agent's skill path configuration
```

> **Folder vs skill name:** the on-disk folder is `OSINT-Skill` (matches the `name:` field exactly; the linter enforces this). Some strict platforms reject capital letters with an `"Invalid skill name"` upload error — for those, package the folder as `osint-skill` while keeping the internal `name: OSINT-Skill` metadata.

## ⚙️ Prerequisites

The skill expects these capabilities (no external binaries required for core workflows):

| Abstract Capability | Role | Purpose |
|---|---|---|
| **Search** | Agent | Submit queries to search engines; returns SERPs |
| **Page-Read** | Agent | Fetch and parse page content from a URL |
| **HTTP-Request** (nice-to-have) | Agent | Raw GET/POST/HEAD calls (API validators, RDAP, bucket probes) |
| **DNS-Query** (nice-to-have) | Agent | Resolve DNS records (A/AAAA/MX/TXT/NS) |
| **Code-Exec** (optional) | Agent | Run Python or Bash in a sandbox (regex scan, data shaping) |
| **File-Write** (optional) | Agent | Save files (reports, evidence) |
| `python3` (stdlib only) | Local | Run `scripts/secret_scan.py` (no `pip install`) |
| `bash 3.2+` (macOS or Linux) | Local | Run `scripts/lint.sh` (no GNU-only utilities) |
| Internet access | Local | Live queries, archived content, TLP-verified sources |

> **Skill is agent-agnostic.** It never assumes a specific tool name — it asks the agent to **discover runtime capabilities first** (SKILL.md §0.0, the *Agent Capability Registry*). The abstract names above are **capabilities**, not tools. The mapping varies by agent:
>
> | Agent / Platform | Search | Page-Read |
> |---|---|---|
> | Claude Code / Anthropic API | `WebSearch` | `WebFetch` / `WebScrape` |
> | OpenAI GPT / ChatGPT | `web_search` (built-in) | `web_browser` / file URL fetch |
> | Gemini / Google AI Studio | `google_search_retrieval` | `url_context` |
> | Mistral / Llama (custom agent) | depends on the harness | depends on the harness |
> | MCP servers (any agent) | `mcp::duckduckgo::search` | `mcp::fetch::fetch_html` |
> | No external tools | output the plan for manual execution (SKILL.md §0.0.E) |
>
> If your agent exposes tools under different names, map them to the abstract capability the skill needs — the skill only cares about *what* the tool does, not what it's called.

### Verification

Run the lint suite to verify skill integrity and spec compliance:

```bash
# Portable bash (macOS bash 3.2 compatible; no grep -P, no rg, no declare -A)
bash scripts/lint.sh

# Exit codes: 0 = CLEAN, 1 = findings, 2 = internal error
```

Run the secret-pattern scanner on a workspace to detect leaked credentials:

```bash
# Stdlib-only Python; mirrors references/regex-catalog.md byte-for-byte (58 patterns)
python3 scripts/secret_scan.py /path/to/workspace/

# Exit codes: 0 = no findings, 2 = invalid arguments
```

Verify the lint output stays CLEAN after your edits:

```bash
bash scripts/lint.sh > /tmp/lint.out 2>&1; echo "exit: $?"; grep -E "HIGH|MEDIUM|LOW|Status" /tmp/lint.out
```

## 🛡️ Authorization → Discovery → Reporting Workflow

The OSINT workflow is intentionally DRY and gated:

1. **Authorize** every investigation with §1 (Authorization and Legal Posture) before any query.
2. **Plan** with §2 (Investigation Planning): goal, scope, threshold (target-confirmed vs reconnaissance), and source-reliability tiers.
3. **Route** the user prompt via the request-router table (33 investigation types, 8 priority groups).
4. **Discover** using the asset-graph model — 38 asset types, 23 edge types, typed provenance.
5. **Enrich** via identity-fabric mapping, breach correlation, and threat-actor pivots.
6. **Verify** every finding with at least 2 independent T1–T4 sources (confidence scale: CONFIRMED / FIRM / TENTATIVE / UNCORROBORATED).
7. **Report** with the canonical citation format `[Source Name | URL] → [finding] (confidence: [level])` and result persistence (§50).

```bash
# 1) Lint the skill (validates SKILL.md frontmatter, namespace, cross-refs, DRY, mirror)
bash scripts/lint.sh

# 2) Hunt for leaked secrets across a corpus
python3 scripts/secret_scan.py /path/to/workspace/

# 3) Use the Wordlists reference for username/asset-enumeration wordlists
grep -E '^[A-Za-z0-9._-]+$' references/wordlists.md
```

The skill enforces the **DRY principle** at three levels: (a) `scripts/secret_scan.py` is the byte-exact source of truth, mirrored in `references/regex-catalog.md` (verified by `lint.sh` Check 8 if enabled); (b) cross-references between reference files always point to canonical sections, never duplicate content; (c) the canonical citation format appears once in §2.2 and is referenced everywhere else.

## 🚀 Usage Examples

### Example 1: Person Investigation

**User prompt:**
```
Look up John Smith (john.smith@gmail.com) — find social profiles, breach exposure, and current city.
```

**Agent response:**
```
[Step 0.0] Authorization gate — public-source only, no paid databases, documented under §1.
[Step 0.2] Spawning 4 sub-agents per §2.3 (recon, breach, social, geolocation).
[Phase 1] Username enumeration across 640+ sites (§34) → 4 confirmed (GitHub, LinkedIn, Twitter, Reddit).
[Phase 2] Breach correlation (§14) → 3 leaks (LinkedIn 2021, Adobe 2013, Collection #1).
[Phase 3] Image reverse-search (§20) → 2 photos geolocated to Brooklyn, NY.
[Phase 4] Match-confidence matrix: 92% (FIRM) — 4 corroborated sources across 3 categories.

Found 4 confirmed identities:
1. GitHub: github.com/johnsmith87 (last commit 2 days ago) — confidence: FIRM
2. LinkedIn: linkedin.com/in/johnsmith-seattle — confidence: CONFIRMED (self-declared email)
3. Last location: Brooklyn, NY (IMG_4521.jpg, 2024-08-12) — confidence: TENTATIVE (1 source)
4. Breach: LinkedIn 2021 (email exposed) — confidence: FIRM (2 corroborating sources)
```

### Example 2: Domain Reconnaissance

**User prompt:**
```
Map the full attack surface of example.com — subdomains, exposed services, and cloud assets.
```

**Agent response:**
```
[Step 0.0] Authorization gate — passive reconnaissance only.
[Phase 1] Seed Discovery (crt.sh, HackerTarget, DNS-over-HTTPS) → 47 subdomains.
[Phase 2] Asset Expansion (assetgraph model) → 38 asset types, 23 edge types discovered.
[Phase 3] Enrichment (Shodan, Censys, DNSdumpster) → 12 exposed services.
[Phase 4] Exposure Analysis (WAF/CDN fingerprinting) → 4 origin IPs discovered (bypass confidence: MEDIUM).
[Phase 5] Reporting → findings.json with CVSS 4.0 scoring.

Found 6 issues:
1. [CRITICAL] Exposed Redis without auth (TCP/6379) — CVSS 9.8
2. [HIGH] Misconfigured S3 bucket (s3-bucket-prod-2023) — listable ACL
3. [MEDIUM] Outdated nginx 1.14.0 (CVE-2021-23017, EPSS 87%)
4. [MEDIUM] Subdomain takeover risk on staging.example.com (CNAME → dangling Heroku app)
5. [LOW] SPF record too permissive (include:all-spf)
6. [LOW] Missing DNSSEC on example.com
```

### Example 3: Threat-Actor Investigation

**User prompt:**
```
Research the threat actor "APT-29" — attribution, infrastructure, and recent campaigns.
```

**Agent response:**
```
[Step 0.0] Authorization gate — public-source only, MITRE ATT&CK mapping permitted.
[Phase 1] Profile extraction (MITRE, MISP, vendor reports) → 14 campaigns mapped.
[Phase 2] Infrastructure pivoting (ASN/IP/SSL/JARM) → 89 IoCs (38 IPs, 24 domains, 12 ASNs, 15 JARM hashes).
[Phase 3] Attribution discipline (§22.2) — country pivots: RU, IR, CN (§22.4 Asia-Pacific, §22.5 MENA, §22.6 Africa covered).
[Phase 4] Dark-web correlation (§23) → 35 Telegram channels, 12 forum handles.
[Phase 5] Reporting → threat-actor profile with kill-chain timeline.

Found 5 attribution signals:
1. ru-based ASN AS12345 hosting 38/89 IoCs (confidence: FIRM, 3 sources)
2. Code reuse from CozyBear 2020 backdoor (YARA match, 78% similarity)
3. Operational hours: 09:00–18:00 MSK (correlation: 0.87)
4. Tooling overlap: Mimikatz v2.2 + WellMess malware family
5. Financial signals: BTC mixer usage (ChipMixer, 2024-03)
```

### Example 4: Image Geolocation

**User prompt:**
```
Geolocate this image — it shows a café terrace with palm trees.
```

**Agent response:**
```
[Phase 0] EXIF extraction → no GPS, no camera fingerprint (stripped by social upload).
[Phase 1] Reverse-image search (§20) → TinEye matches in Barcelona and Lisbon; Yandex → Mallorca.
[Phase 2] Vegetation analysis (§19) → Phoenix canariensis (Canary Island date palm) — Mediterranean climate.
[Phase 3] Shadow analysis → 14:23 local solar time, sun azimuth 215°, altitude 52° → candidate box: 35°N–42°N, 5°W–15°E.
[Phase 4] Chronolocation (§19) → storefront signage "CaixaBank" (Catalonia/Spain), "padaria" (Portuguese) absent → Spain.
[Phase 5] Final geolocation: 41.3851° N, 2.1734° E (Barcelona, El Born district) — confidence: FIRM (5 corroborating signals).
```

### Example 5: Secret Hunting

**User prompt:**
```
Scan this repository for leaked credentials before we publish it.
```

**Agent response:**
```
[Phase 0] Initialization: bash scripts/lint.sh && python3 scripts/secret_scan.py ./
[Phase 1] Catalog alignment verified (58 patterns × 58 entries, byte-exact mirror).
[Phase 2] Scan results: 3 credentials found.

Found 3 leaks:
1. [CRITICAL] AWS Access Key (AKIA...) — references/regex-catalog.md:142
2. [HIGH] GitHub Personal Access Token (ghp_...) — scripts/build.sh:42
3. [MEDIUM] Slack Webhook (https://hooks.slack.com/...) — .env.example:8

All findings also documented in references/regex-catalog.md and rotated per references/reporting-bugbounty.md.
```

### Example 6: Bug-Bounty Report Generation

**User prompt:**
```
I found an XSS on https://example.com — generate a professional bug-bounty report.
```

**Agent response:**
```
[Step 0.0] Authorization gate — confirmed scope with program.
[Phase 1] Verification (PoC, payload, impact) — 2 independent confirmations.
[Phase 2] CVSS 4.0 scoring: 6.1 (Medium) — XSS reflected via 'q' parameter.
[Phase 3] Mapping: CWE-79, OWASP A03:2021 Injection.
[Phase 4] Result persistence (§50) — findings.json saved to /home/user/recon/.
[Phase 5] Report generation (§53) — references/reporting-bugbounty.md template.

Report sections: Title, Summary, Severity, Steps to Reproduce, Impact, Remediation, References.

Sample output:
{
  "title": "Reflected XSS in /search?q=",
  "severity": "MEDIUM",
  "cvss_v4": "CVSS:4.0/AV:N/AC:L/AT:P/PR:N/UI:P/VC:L/VI:L/VA:N/SC:L/SI:L/SA:N",
  "evidence": ["poc.html", "screenshot.png"],
  "queries_executed": 12,
  "fallback_used": "archive.today"
}
```

## 📖 Skill Capabilities

### Reconnaissance (§0–§9)

| Capability | Description |
|---|---|
| Investigation Planning | Authorization gate, scope, threat-model templates, sub-agent budget |
| Five-Stage Pipeline | Seed Discovery → Asset Expansion → Enrichment → Exposure Analysis → Reporting |
| Asset Graph Model | 38 asset types, 23 edge types, typed provenance, JSON serialization |
| Subdomain Enumeration | crt.sh, HackerTarget, DNS-over-HTTPS, Cloudflare enumerator, RDAP fallback |
| Identity Fabric | SSO/IdP fingerprinting, RDAP, browser fingerprints, WHOIS correlation |
| API Surface | Swagger/OpenAPI discovery, GraphQL introspection, endpoint classification |
| JavaScript Deep | Bundler paths, sourcemap detection, secret-pattern catalog scan |
| Mobile/Cloud | Android/iOS/RN/Flutter detection, bucket enumeration, K8s probing |

### Breach & Vulnerability (§14–§16)

| Capability | Description |
|---|---|
| Breach Correlation | 10 sources (HudsonRock, HIBP, DeHashed, IntelX, Lighthouse, LeakCheck…) |
| Stealer-Log Intel | HudsonRock Cavalier API, infostealer-credential pivots |
| WAF/CDN Bypass | 8 origin-discovery techniques (DNS history, cert transparency, SNI bypass…) |
| Vuln Prioritization | CISA KEV +50 boost, EPSS +30 boost, P0–P3 tiers |

### People & Email/Phone (§17–§18)

| Capability | Description |
|---|---|
| Email Audit | DMARC/SPF/DKIM deep analysis, header forensics, 17.5/17.6/17.7 modules |
| Phone Intel | 220+ country coverage, MNP-aware carrier inference, WhatsApp/Telegram lookup |
| Username Enumeration | 640+ sites, Maigret/Wilson/Holehe coordination, false-positive filtering |
| Person Investigation | Correlation matrix, anti-hallucination gates, match-confidence scoring |
| Corporate Intel | 220+ country company registries (§22.3, §22.4 Asia-Pacific, §22.5 MENA, §22.6 Africa) |

### GEOINT & Forensics (§19–§20)

| Capability | Description |
|---|---|
| Image Geolocation | Shadow/chronolocation, vegetation, signage, EXIF |
| Video Forensics | Keyframe extraction, EXIFTool, InVID/WeVerify, OCR/signage |
| Reverse Image | 10+ engines (TinEye, Yandex, Bing, Google, Baidu, SauceNAO…) |
| Synthetic Media | C2PA, GAN/propagation artifacts, lip-sync, frequency-domain |
| Marine/Air/Vehicle | AIS/port cameras, Flightradar24/ADS-B, license-plate recognition |

### Threat & Dark Web (§21–§23)

| Capability | Description |
|---|---|
| Crypto Tracing | Multi-chain wallets, DeFi, mixer tracing, exchange profiling |
| Threat Actor | 7-step workflow, attribution discipline, 20+ country pivots |
| Dark Web | Tor discovery, Telegram OSINT (50+ tools), Discord reconnaissance |
| OPSEC | Threat-model templates, anti-correlation, identity hygiene |

### Reporting & Workflow (§24–§26, §32–§41)

| Capability | Description |
|---|---|
| Phishing Feasibility | Shortlist methodology, SPF/DMARC matrix, pretext templates |
| Advanced Techniques | gRPC/WebSocket, serverless, WebRTC, WAF fingerprinting |
| Collaboration/SaaS | Notion, Confluence, Slack/Discord/Telegram discovery |
| Bug-Bounty Reporting | Executive summary, CVSS 4.0, finding templates, result persistence |
| Investigation Protocols | Anti-hallucination gate, freshness scoring, contradiction detection |
| Match Confidence | CONFIRMED / FIRM / TENTATIVE / UNCORROBORATED taxonomy |

## 🔧 Skill Structure

```
OSINT-Skill/
├── SKILL.md                              # Skill definition (4,997 words / 5,000 budget)
├── references/                           # 15 reference files (~6,000 lines total)
│   ├── recon-pipeline.md                 # 5-stage pipeline + asset-graph model
│   ├── identity-api-cloud.md             # Identity fabric, API surface, JS deep, mobile/cloud
│   ├── breach-waf-vuln.md                # Breach correlation, WAF bypass, vuln prioritization
│   ├── email-phone.md                    # Email audit, phone intel, MNP-aware lookup
│   ├── people-investigation.md           # Username enumeration, SOCMINT, person/corporate
│   ├── geoint-forensics.md               # GEOINT, reverse image, synthetic-media detection
│   ├── crypto-threat-darkweb.md          # Crypto tracing, threat actors, dark web, Telegram
│   ├── phishing-advanced.md              # Phishing feasibility, advanced techniques, SaaS
│   ├── regex-catalog.md                  # 59 tagged patterns, byte-exact mirror of secret_scan.py
│   ├── reporting-bugbounty.md            # Bug-bounty templates, result persistence
│   ├── investigation-protocols.md        # Anti-hallucination gates, freshness, contradiction
│   ├── wordlists.md                      # 640+ usernames, bucket prefixes, CVE fingerprints
│   ├── validators.md                     # 22 API validator endpoints, batch audit script
│   └── sources.md                        # 76 source catalog with reliability tiers
├── scripts/                              # 2 utility scripts (stdlib only)
│   ├── lint.sh                           # Portable lint suite — 7 checks
│   └── secret_scan.py                    # Byte-exact scanner — 58 secret patterns
└── README.md / README.es.md              # This file (English / Español)
```

## 🎓 Trigger Phrases

The skill activates when the user says (or types in any language — see Language Adaptation Rule):

- "investigate [person / company / domain]"
- "OSINT on [target]"
- "find social profiles for [name]"
- "map the attack surface of [domain]"
- "check breaches for [email]"
- "geolocate this image"
- "verify if this image is a deepfake"
- "trace this wallet address"
- "research threat actor [group]"
- "find exposed [S3 buckets / Redis / databases]"
- "XSS on [domain]"
- "generate a bug-bounty report"
- "audit this API endpoint"
- "recon on [domain]"
- "what's exposed on [IP]"
- "subdomain enumeration"
- "social media investigation"
- "looking up [phone number]"
- "WHOIS for [domain]"
- "dark-web search for [handle]"

## ⚠️ Limitations

1. **Authorization is mandatory** — the skill refuses any investigation that lacks a documented §1 Authorization and Legal Posture gate.
2. **Live queries require network access** — bundled offline sources are limited to references/wordlists.md and references/regex-catalog.md.
3. **Some paid APIs are referenced but not bundled** — HudsonRock Cavalier, DeHashed, IntelX require their own keys.
4. **Geolocation is heuristic, not forensic** — confidence levels (FIRM/TENTATIVE) reflect source corroboration, not legal certainty.
5. **Synthetic-media detection is evolving** — GAN/propagation/lip-sync checks produce indicators, not proof.
6. **Threat-actor attribution is probabilistic** — country-pivot pivots are signals, not certainties; avoid sensational claims.
7. **Mobile attack-surface is reference-only** — actual dynamic analysis requires Frida/Objection on a real device.
8. **Bug-bounty reports are templates** — they require human review before submission to a program.
9. **The "OSINT-Skill" folder name** triggers an `"Invalid skill name"` upload error on strict platforms; package as `osint-skill` for those.

## 📚 Standards Alignment

This skill aligns with:

- **OWASP MASTG / MASVS** — Mobile Application Security Testing (referenced in mobile-attack-surface section)
- **MITRE ATT&CK** — Threat-actor attribution and kill-chain mapping
- **NIST SP 800-86** — Guide to integrating forensic techniques into incident response
- **CVSS 4.0** — Common Vulnerability Scoring System (used in bug-bounty reports)
- **CISA KEV + EPSS** — Vulnerability prioritization with exploitation evidence
- **Anthropic Agent Skills spec** — SKILL.md frontmatter (name, description, metadata), folder-name identity

## 🔐 OPSEC & Ethics

| Principle | Enforcement |
|---|---|
| Authorization gate | §1 mandatory before any query; documented under §1.1 |
| Public-source-only by default | §1.2; paid/credentialed sources require explicit gate |
| Anti-hallucination gate | §2.2 — 2+ independent sources for FIRM; 3+ for CONFIRMED |
| Source provenance | Every finding carries `[Source Name | URL] → [finding] (confidence)` |
| No stalking/harassment | §1.3 — refuse queries targeting private individuals without consent |
| Legal compliance | §1.4 — respect CFAA, GDPR, CCPA, and local-jurisdiction laws |
| Credential hygiene | Never log, store, or display credentials; rotate on detection |

## 🤝 Contributing

Contributions are welcome! See the [`references/`](references/) directory for areas that need expansion. Run `bash scripts/lint.sh` before every commit — the suite enforces namespace integrity, cross-reference resolution, byte-exact catalog mirror, and size budgets.

## 📄 License

Apache License 2.0 — See [LICENSE](LICENSE) for details.

## 👨‍💻 Author

**Jaime Restrepo — DragonJAR** — [https://www.DragonJAR.org](https://www.DragonJAR.org)

[Experts in IT security services, proactive validation, and offensive security.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
