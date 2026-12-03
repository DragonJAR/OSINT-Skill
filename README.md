# OSINT-Skill

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-2.7.0-green.svg)](SKILL.md)
[![Author](https://img.shields.io/badge/author-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![Spanish documentation](https://img.shields.io/badge/leer%20en-Espa%C3%B1ol-green.svg)](README.es.md)

> Agent-agnostic OSINT framework for AI agents: reconnaissance, identity research, breach intelligence, secret scanning, email/phone investigation, SOCMINT, GEOINT/forensics, cryptocurrency tracing, threat-actor research, dark-web research, phishing feasibility, supply-chain analysis, and bug-bounty reporting. Passive public-source collection is the default; active probes require specific authorization under `SKILL.md` §1.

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
bash scripts/package_strict.sh   # emits ~/osint-skill-strict.zip by default
```

The skill `name` is `osint-skill` (kebab-case). The repository folder keeps its historical name; the packaged folder matches the skill name exactly.

## Requirements

| Capability or tool | Required? | Purpose |
|---|---|---|
| **Search** (returns SERPs) | yes | Live OSINT discovery |
| **Page-Read** (fetch a URL and return text) | yes | Source verification and archive retrieval |
| `python3` (stdlib only) | for scripts and checks | Scanner, frontmatter/language/route checkers, and smoke tests |
| `bash 3.2+` | for local scripts | Linter, smoke tests, packaging, source probe |
| `curl` | for source probes and validator examples | `scripts/check_sources.sh`; network requests |
| `zip` + `zipinfo` | for strict packaging | `scripts/package_strict.sh` |
| Internet | for live investigations | Live data and archived pages |

Map your tools to these capabilities — Claude Code uses `WebSearch`/`WebFetch`, OpenAI uses `web_search`/`web_browser`, Gemini uses `google_search_retrieval`/`url_context`, and MCP servers expose `mcp::*` names. See `SKILL.md` Step 0.0 for the agent-agnostic Capability Registry.

## Usage

Ask the agent to investigate in any language. The skill routes the request,
applies the authorization gate, and records evidence. Repository files remain
English; `README.es.md` is the documented Spanish exception. Runtime replies and generated reports follow the user's language under
[the language policy](SKILL.md#language-adaptation-rule-mandatory).

```
Find social profiles and breach exposure for john.smith@gmail.com
Map the attack surface of example.com
Geolocate this image (Palma de Mallorca, June 2024)
Trace wallet 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
Research the threat actor APT-29 — attribution and recent campaigns
Generate a bug-bounty report for the XSS I found at https://example.com/search?q=
```

### Confidence and identity

Confidence, identity linkage, and freshness are separate gates. The normative
thresholds live in [`SKILL.md` §2.1–§2.3](SKILL.md#21-confidence-levels); apply
those gates to every finding rather than treating source count alone as proof.

### Secret scanner contract

`scripts/secret_scan.py` scans paths or stdin and emits one JSONL object per match:

```json
{"pattern":"POSTMAN_API","severity":"critical","category":"package_registry","source":"example.txt","line":1,"match_redacted":"PMAK…0000","match_sha256":"<sha256-of-exact-match>"}
```

The current catalog contains **64 tagged patterns**, with **63 scanner patterns** and **one catalog-only Microsoft Tenant GUID**, plus **10 extraction/identifier helpers**. The catalog and scanner agree on regex and severity; IDs, categories, ordering, and helpers are not a byte-for-byte executable mirror. See `references/regex-catalog.md` for the authoritative contract.

The scanner applies catalog regexes to bounded full-text buffers, so multiline `\s` patterns work while line numbers still identify the match start. Inputs over 10 MB, including stdin, are reported as incomplete coverage. Regular files are opened without following symlinks and validated through the opened descriptor.

Exit `0` means the scan completed over the non-pruned tree, including empty input. Exit `2` means invalid usage. Exit `3` means incomplete coverage because paths were skipped or inaccessible, including pruned directories (`.git`, `node_modules`, `dist`, `build`, and similar), symlinks, and files over 10 MB. A completed scan can still contain false positives; a regex hit is not proof that a credential is valid. Run `python3 scripts/secret_scan.py --self-test` for the scanner regressions.

### Packaging contract

`scripts/package_strict.sh` copies only the recursive allowlist `SKILL.md`, `LICENSE`, `references/*.md`, and `scripts/*.py`/`scripts/*.sh`. It excludes READMEs, `.atl/`, `.git/`, IDE metadata, dotfiles, backups, symlinks, and other file types. With no argument it writes `~/osint-skill-strict.zip`; set `OSINT_PACKAGE_DIR` to choose another default directory. An explicit destination must be outside the skill source tree and must not be an existing directory. The script inspects the generated archive with `zipinfo` and verifies its exact file set and SHA-256 contents against the staging manifest before publishing it, including a hash check of the final temporary copy. Local files outside that allowlist never enter the package.

## Testing

**Trigger tests** (does the skill load?):
- Should trigger: "investigate this person", "map the attack surface of example.com", "check if this email was breached", "geolocate this photo", "trace this wallet". Also `busca todo de [persona]` <!-- language-fixture -->.
- Should NOT trigger: "write a Sigma rule for this log" (defensive), "exploit this SQL injection" (offensive — refused by the authorization gate), "debug my Python script".

**Smoke tests** (is the package healthy?):

```bash
bash scripts/smoke_test.sh
```

The smoke suite exercises the linter (including fail-closed dependency handling), scanner canaries, multiline secrets and clean input, catalog/README count claims, SKILL.md budgets, file and heading-fragment links, reference-style Markdown, complete route ranges and Stage labels, English-only policy, offline source-probe classifications, and strict-package hygiene. It uses deterministic local fixtures; it does not verify live source availability. Run `bash scripts/lint.sh` for the broader integrity checks. Each Python validator and the scanner also provides `--self-test`.

`bash scripts/check_sources.sh` probes HTTP transport and classifies endpoints as `ALIVE`, `BLOCKED`, `FLAKY`, `DEAD`, `UNREACHABLE`, or `ERROR`. Reachability does not establish freshness, authentication requirements, or semantic validity. Catalog rows have no `last_verified` semantic-validation stamp; dated observations elsewhere are transport-only. See `references/sources.md`.

## Safety

This skill defaults to passive public sources. Active probes and credential validation require specific authorization under `SKILL.md` §1, and validation must use the minimum authorized read-only endpoint without exposing the secret. It does not authorize illegal collection, unauthorized access, doxxing, stalking, exploitation, or control evasion.

## Repository layout

```
OSINT-Skill/
├── SKILL.md                              # Skill definition and routing
├── references/                           # 16 reference files
│   ├── sources.md                        # Source access tiers and verification policy
│   ├── regex-catalog.md                  # Tagged patterns and scanner contract
│   ├── validators.md                     # Authorized read-only validation
│   └── wordlists.md                      # Passive/active probe catalogs and dorks
├── scripts/
│   ├── lint.sh                           # Portable integrity linter — 12 checks
│   ├── smoke_test.sh                     # Behavioral regression tests
│   ├── package_strict.sh                 # Allowlisted strict-package builder
│   ├── check_sources.sh                  # HTTP transport probe
│   ├── frontmatter.py                    # Shared strict frontmatter parser
│   ├── markdown_utils.py                 # Shared fence/link/heading scanner
│   ├── check_routes.py                   # Router owner/section/Stage validator
│   ├── check_links.py                    # Local Markdown file/fragment validator
│   ├── check_language.py                 # English-artifact and fixture validator
│   └── secret_scan.py                    # Redacted JSONL scanner
├── README.md                             # Canonical English documentation
├── README.es.md                          # Spanish documentation; language-policy exception
└── LICENSE
```

## License

Apache License 2.0.

**Jaime Restrepo — DragonJAR** — [DragonJAR.org](https://www.DragonJAR.org)

[Experts in IT security services, proactive validation, and offensive security.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
