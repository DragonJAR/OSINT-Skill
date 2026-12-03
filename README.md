# OSINT-Skill

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-2.6.0-green.svg)](SKILL.md)
[![Author](https://img.shields.io/badge/author-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![Español](https://img.shields.io/badge/read%20in-Espa%C3%B1ol-blue.svg)](README.es.md)

> World-class OSINT skill for AI agents. Recon pipelines, identity fabric, breach intelligence, secret hunting, email/phone investigation, SOCMINT, GEOINT/forensics, crypto tracing, threat actors, dark web, WAF bypass, vuln prioritization, phishing feasibility, supply chain, and bug-bounty reporting — agent-agnostic, DRY, with anti-hallucination gates.

## Install

```bash
# Cross-agent convention (Claude Code / OpenCode)
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill

# Claude Code personal skills directory (equivalent)
cd ~/.claude/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill
```

**Claude.ai:** generate the upload package and upload it via Settings → Capabilities → Skills → Upload skill:

```bash
bash scripts/package_strict.sh   # emits osint-skill-strict.zip (folder + name: osint-skill, no READMEs or local metadata)
```

The skill `name` is `osint-skill` (kebab-case, as the Agent Skills guide requires). The repo folder keeps its historical name; the packaged folder matches exactly. READMEs and local `.atl/` metadata are excluded.

## Requirements

| Capability | Required? | Purpose |
|---|---|---|
| **Search** (any tool that returns SERPs) | yes | Live OSINT queries |
| **Page-Read** (fetch a URL, return text) | yes | Source verification, archive retrieval |
| `python3` (stdlib only) | for the scanner | `scripts/secret_scan.py` |
| `bash 3.2+` | for the linter | `scripts/lint.sh` (no GNU-only utilities) |
| Internet | yes | Live data, archived pages |

Map your tools to these capabilities — Claude Code uses `WebSearch`/`WebFetch`, OpenAI uses `web_search`/`web_browser`, Gemini uses `google_search_retrieval`/`url_context`, MCP servers expose `mcp::*` names. See SKILL.md §0.0 for the agent-agnostic Capability Registry.

## Usage

Ask the agent to investigate. The skill handles authorization, routing, and verification:

```
Find social profiles and breach exposure for john.smith@gmail.com
Map the attack surface of example.com
Geolocate this image (Palma de Mallorca, June 2024)
Trace wallet 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
Research the threat actor APT-29 — attribution and recent campaigns
Generate a bug-bounty report for the XSS I found at https://example.com/search?q=
```

Every finding is documented with **source, URL, and confidence** (CONFIRMED / FIRM / TENTATIVE). Two independent sources = FIRM; three or more independent corroborations = CONFIRMED.

## Testing

**Trigger tests** (does the skill load?):
- Should trigger: "investigate this person", "map the attack surface of example.com", "check if this email was breached", "geolocate this photo", "trace this wallet", "busca todo de [persona]" (ES)
- Should NOT trigger: "write a Sigma rule for this log" (defensive), "exploit this SQL injection" (offensive — refused by the authorization gate), "debug my Python script"

**Smoke tests** (is the package healthy?):

```bash
bash scripts/smoke_test.sh
```

Runs the full linter, secret-scanner canaries, catalog/README claim regression checks, size budgets, offline source-probe exit codes, and strict-package hygiene. Exit 0 = healthy.

## Safety

This skill refuses any investigation without a documented authorization gate (§1). It will not help with illegal collection, unauthorized access, doxxing, or stalking.

## Repo

```
OSINT-Skill/
├── SKILL.md                              # Skill definition (<5,000-word budget)
├── references/                           # 16 reference files
├── scripts/lint.sh                       # Portable lint suite — 10 checks
├── scripts/smoke_test.sh                 # Behavioral smoke tests — lint, scanner, budgets, source probe, packaging
├── scripts/package_strict.sh             # Kebab-case zip packager
├── scripts/check_sources.sh              # Live endpoint probe (ALIVE/BLOCKED/FLAKY/DEAD/UNREACHABLE)
├── scripts/secret_scan.py                # Byte-exact scanner — 62 secret patterns
├── README.md / README.es.md              # English / Español
└── LICENSE
```

## License

Apache License 2.0.

**Jaime Restrepo — DragonJAR** — [DragonJAR.org](https://www.DragonJAR.org)

[Experts in IT security services, proactive validation, and offensive security.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
