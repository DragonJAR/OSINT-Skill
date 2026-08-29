# OSINT-Skill

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-2.3.0-green.svg)](SKILL.md)
[![Author](https://img.shields.io/badge/author-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![Español](https://img.shields.io/badge/read%20in-Espa%C3%B1ol-blue.svg)](README.es.md)

> World-class OSINT skill for AI agents. Recon pipelines, identity fabric, breach intelligence, secret hunting, email/phone investigation, SOCMINT, GEOINT/forensics, crypto tracing, threat actors, dark web, WAF bypass, vuln prioritization, phishing feasibility, supply chain, and bug-bounty reporting — agent-agnostic, DRY, with anti-hallucination gates.

## Install

```bash
# Claude Code / OpenCode
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill
```

Folder name is `OSINT-Skill` to match the `name:` field. Strict platforms reject capitals with `"Invalid skill name"` — package as `osint-skill` for those.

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

Every finding is documented with **source, URL, and confidence** (CONFIRMED / FIRM / TENTATIVE / UNCORROBORATED). Two independent T1–T4 sources are required for FIRM.

## Safety

This skill refuses any investigation without a documented authorization gate (§1). It will not help with illegal collection, unauthorized access, doxxing, or stalking.

## Repo

```
OSINT-Skill/
├── SKILL.md                              # Skill definition (4,997 words / 5,000 budget)
├── references/                           # 15 reference files
├── scripts/lint.sh                       # Portable lint suite — 7 checks
├── scripts/secret_scan.py                # Byte-exact scanner — 58 secret patterns
├── README.md / README.es.md              # English / Español
└── LICENSE
```

## License

Apache License 2.0.

**Jaime Restrepo — DragonJAR** — [DragonJAR.org](https://www.DragonJAR.org)

[Experts in IT security services, proactive validation, and offensive security.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
