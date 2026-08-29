---
name: OSINT-Skill
description: "Agent-agnostic open-source intelligence (OSINT) framework covering recon pipeline, subdomain and asset discovery, identity fabric, API/JS deep analysis, mobile/cloud attack surface, breach and stealer-log intel, secret hunting with validators, email/phone investigation, SOCMINT, person/corporate investigation with entity resolution and anti-hallucination gates, GEOINT/chronolocation, image, video and synthetic-media forensics, marine/air/vehicle OSINT, crypto tracing, threat-actor and dark-web/Telegram/Discord research, WAF/CDN bypass, vuln prioritization, phishing feasibility, supply chain, bug bounty reporting, and OPSEC. Use when the user asks to investigate a person or company, map a domain attack surface, check breaches or leaked secrets, geolocate an image or video, verify a deepfake, trace a wallet, research threat actors, or produce cited intelligence reports. Works with any AI agent providing web search and page reading; MCP-first with graceful degradation. Responds in the user's language."
compatibility: "Any AI agent with web search plus page reading (Claude, GPT, Gemini, Llama, Mistral). Live queries need network access; bundled scripts need Python 3 or Bash. Works on Claude.ai, Claude Code, and the API."
metadata:
  author: "Jaime Restrepo — DragonJAR"
  version: "2.3.0"
  category: "osint"
  tags: [osint, reconnaissance, threat-intel, geoint, socmint, breach-intel]
---

> **Folder vs skill name:** folder is `OSINT-Skill`; `name` matches it exactly (linter-enforced). Strict platforms reject capitals with an "Invalid skill name" upload error; for those, package as `osint-skill`.

# OSINT - Open Source Intelligence

**Created by Jaime Restrepo — DragonJAR.** Agent-agnostic — see Step 0.0.

## Language Adaptation Rule (MANDATORY)

**Detect the language of the user's request and conduct the ENTIRE interaction in that same language** — the Agent Capability Registry, investigation plan, progress updates, questions, findings, and the final report. If the user writes in Spanish, respond in Spanish; in English, respond in English; likewise for any language. Render template labels in the user's language.

**Exception — search queries:** always query in the language that maximizes recall for the *target* (Spanish for Latin American targets, Portuguese for Brazilian targets, etc.), regardless of the user's language. See the multi-language query templates in `references/wordlists.md` (Smart Query Generator v2). Report results in the user's language.

## When to Use This Skill

**Use this skill when:**
- Planning or executing any form of open source intelligence gathering
- Mapping an organization's external attack surface (red team, bug bounty, ASM)
- Investigating a person, entity, threat actor, or corporation
- Tracing cryptocurrency flows or analyzing blockchain transactions
- Geolocating images, videos, or events (chronolocation) or verifying media (deepfake detection)
- Hunting for leaked credentials, secrets, or API keys
- Building phishing-feasibility assessments; breach correlation and identity fabric analysis
- Supply chain, maritime/aviation/vehicle, or deep SOCMINT investigation
- Corporate investigation (structure, executives, beneficial ownership)
- AI/LLM-powered autonomous investigation workflows and MCP integration
- Producing professional, cited intelligence deliverables

**Do NOT use this skill when:**
- The user asks for active exploitation, post-exploitation, or malware development
- The user asks for blue-team / defensive content (SIEM rules, detection engineering)
- The target authorization is unclear — surface the scope question first

---

## 0. Intelligent Request Router (READ THIS FIRST)

### Pre-Router: Agent Capability Discovery (MANDATORY — EXECUTE BEFORE ANYTHING ELSE)

This skill is **100% agent-agnostic**: zero dependencies on any platform, SDK, or provider. It works with Claude, GPT, Gemini, Llama, Mistral, or any other AI agent that provides at minimum `web_search` and `web_scrape` capabilities.

#### Step 0.0 — Build Agent Capability Registry (MANDATORY FIRST STEP)

**CRITICAL**: Before ANY investigation action — no searches, no API calls, no scraping — FIRST discover what tools are available, THEN plan accordingly.

The agent introspects its runtime environment (native tools, MCP servers, plugins, extensions) and maps them to the **Universal Capability Interface (UCI)**. Every subsequent step references UCI names — never platform-specific tool names.

**Step 0.0.A — Introspect Native Tools**

| UCI Name | Purpose | Required For | How to Detect |
|---|---|---|---|
| `web_search` | Submit queries to search engines | ALL investigations | Tool that takes a query and returns SERPs |
| `web_scrape` | Extract content from a URL | ALL investigations | Tool that takes a URL and returns page text |
| `http_request` | Raw HTTP calls (GET/POST/HEAD) | API queries, validators, recon | Tool with configurable method/headers/body |
| `dns_query` | DNS lookups (A/AAAA/MX/TXT/NS) | Domain/subdomain recon | Tool that resolves DNS records |
| `code_exec` | Run scripts (Python, Bash) | Regex scanning, data processing | Tool that executes code in a sandbox |
| `file_write` | Save files to disk | Reports, evidence export | Tool that writes content to files |
| `image_analysis` | AI image understanding (VLM) | GEOINT, forensics, deepfake | Tool that analyzes images and returns descriptions |

**Step 0.0.B — Introspect MCP Servers (Model Context Protocol)**

**How to detect MCP servers** (whichever method the agent supports): tool-listing functions showing `mcp::` prefixes or MCP namespacing; system-prompt tool lists from external servers; or a queryable tool registry.

**Catalog each MCP tool into one of two categories:**

1. **UCI Extension** — same capability as a UCI name but with better features (e.g., a Shodan MCP wrapping `http_request` with structured Shodan data)
2. **Extended Capability** — a capability BEYOND the base UCI (e.g., Shodan InternetDB, VirusTotal lookup, HIBP breach check)

**Known Extended Capabilities to look for:**

| Extended Capability | What It Provides | Used for Investigation Types | Detect By |
|---|---|---|---|
| `shodan_query` | Port/service/CVE/banner data by IP | #2 Org Recon, #3 Domain Intel, #13 Infra Deep Dive | Tool name contains: shodan, internetdb, port_scan |
| `virustotal_check` | URL/domain/IP/file reputation | #2 Org Recon, #3 Domain Intel, #11 Phishing | Tool name contains: virustotal, vt, url_scan |
| `hibp_breach` | Password/email breach database | #4 Email Lookup, #6 Breach Check, #14 Dark Web | Tool name contains: hibp, breach, pwned, haveibeenpwned |
| `dns_passive` | Passive DNS history, subdomain records | #3 Domain Intel, #13 Infra Deep Dive | Tool name contains: passive_dns, dns_history, securitytrails |
| `ct_log` | Certificate Transparency log search | #2 Org Recon, #3 Domain Intel | Tool name contains: crt, certificate, transparency, cert |
| `geoip_lookup` | IP geolocation (city, country, ISP) | #2 Org Recon, #13 Infra Deep Dive, #16 MOVINT | Tool name contains: geoip, geolocate, ip_location |
| `image_geolocation` | AI geolocation from image analysis | #7 Image Geolocation | Tool name contains: picarta, geospy, image_geolocation, geolocate |
| `reverse_image` | Reverse image search across engines | #7 Image Geolocation, #8 Image Forensics | Tool name contains: reverse_image, image_search, tineye |
| `email_enrichment` | Email-to-profile, breach data by email | #4 Email Lookup, #1 Person Investigation | Tool name contains: email, epieos, holehe, clearbit |
| `social_search` | Username/profile search across platforms | #5 Username Search, #1 Person Investigation | Tool name contains: social, username, whatsmyname, sherlock |

**Step 0.0.C — Build and Output the Registry**

After introspection, the agent MUST output the registry in this EXACT compact format at the start of every investigation:

```
AGENT CAPABILITY REGISTRY — Date: [UTC ISO 8601]
BASE (UCI): web_search=[tool, native|mcp] | web_scrape=[...] | http_request=[... or MISSING]
            dns_query=[... or MISSING] | code_exec=[... or MISSING] | file_write=[... or MISSING]
EXTENDED (MCP/native): shodan_query=[... or -] | virustotal_check=[-] | hibp_breach=[-]
            dns_passive=[-] | ct_log=[-] | geoip_lookup=[-] | image_geolocation=[-]
            reverse_image=[-] | email_enrichment=[-] | social_search=[-]
GAPS: [capability] → [impact on investigation]
DEGRADATION: Missing [capability] → Type #[N] impact [HIGH/MEDIUM/LOW]; mode [FULL|PARTIAL|MINIMAL]
MCP SERVERS: [name]: [N] tools OR None — native tools only
```

**Capability Priority Rule**: when an Extended Capability is available via MCP, use it INSTEAD of manual HTTP or scraping for the same data (e.g., use `shodan_query` MCP rather than `https://internetdb.shodan.io/` via `http_request`) — MCP tools are faster and return structured data.

**Gap Handling:**
- If `web_search` is missing → OSINT investigations are NOT possible. Report this to the user and stop.
- If `web_scrape` is missing → Source verification (§44) is limited. Proceed with caution and note the limitation.
- If `http_request` is missing → API queries and validators (see `references/validators.md`) unavailable; use `web_scrape` as fallback for GET-only endpoints.
- If `dns_query` is missing → use `web_scrape` on DNS-over-HTTPS (dns.google/resolve), DNSDumpster, crt.sh.
- If `file_write` is missing → report findings in chat; no file deliverables.
- If NO MCP servers detected → native tools only; all Tier 1 sources (`references/sources.md`) remain accessible via `web_search` + `web_scrape` + `http_request`.

**Step 0.0.D — Tool Resolution Fallback Chain**

For each plan action, resolve the best tool through this 4-level chain: LEVEL 0 native UCI → LEVEL 1 MCP Extended Capabilities → LEVEL 2 function-calling/plugin equivalents → LEVEL 3 browser-based fallback (find public tool UIs via web_search, extract via web_scrape). This ensures the skill works when an agent has NO MCP servers but HAS function calling, only `web_search` + `web_scrape` (minimum viable), only `web_search` (degraded — source verification limited), or no tools at all (output the plan for manual execution).

**Step 0.0.E — Capability Degradation Matrix**

When capabilities are missing, this matrix defines the precise impact per investigation type:

| Missing Capability | Cannot Do | Fallback | Highest Impact Type |
|---|---|---|---|
| `http_request` | Direct API calls, validators (see `references/validators.md`), RDAP queries, bucket probes | Use `web_scrape` for GET-only endpoints; skip validators | #2 Org Recon, #6 Breach, #13 Infra (HIGH) |
| `code_exec` | Run secret_scan.py, regex processing at scale, data parsing | Manual regex in prompts (slower, less reliable) | #3 Domain Intel, #6 Breach (HIGH) |
| `dns_query` | Direct DNS resolution, subdomain verification | Use `web_scrape` on dns.google/resolve, DNSDumpster | #2 Org Recon, #3 Domain Intel (HIGH) |
| `image_analysis` | AI geolocation, EXIF analysis at scale | Manual visual analysis, web-based EXIF tools | #7 GEOINT, #8 Forensics (MEDIUM) |
| `file_write` | Generate file deliverables, JSON exports, evidence packages | Present findings in chat output only | ALL (LOW severity) |
| ALL Extended Capabilities | Direct API access to Shodan, VT, HIBP, etc. | Use `web_search` + `web_scrape` to access web UIs | ALL (MEDIUM severity) |

**Rule**: If the degradation matrix shows HIGH impact for the classified investigation type AND the required capability is missing, inform the user of the specific limitation BEFORE proceeding; offer degraded mode or stop.

**This section is the brain of the skill.** The agent MUST execute Step 0.0 (A-E) before ANY other step, output the Registry, and classify the type (Step 0.1) before its first investigation action — prevents jumping straight to searching (wastes queries, leaves coverage gaps). Steps D and E only inform the plan; they require no tool calls.

### Step 0.1 — Classify the Request

Parse the user's intent and classify the request into exactly ONE investigation type using the table below. If the request matches multiple types, pick the one with the **highest numeric priority** (lower number = higher priority). Each request type maps to a specific set of skill sections and a pre-built execution plan.

| Priority | Type | Trigger Phrases / Indicators | Skill Sections | Mode |
|---|---|---|---|---|
| §1 | **Person Investigation** | "investigate [person name]", "find info about [name]", "who is [name]", "lookup person", "busca persona", "investiga persona", "busca todo de", "encuentra información de", "quién es" | §40 → §41 → §18 → §34 → §33 → §17 → §14 → §20 (see `references/people-investigation.md`) | Investigative |
| §2 | **Organization Recon** | "recon [domain]", "attack surface of [company]", "map [domain]", "footprint [org]", "bug bounty recon" | §7 → §9 → §10 → §13 → §26 → §16 | Recon |
| §3 | **Domain/Subdomain Intel** | "enumerate subdomains of [domain]", "what does [domain] expose", "DNS recon" | §7 Stages 1-2 → §11 → §15 → §26 | Recon |
| §4 | **Email/Phone Lookup** | "lookup email", "reverse email", "phone number lookup", "investigate [email]" | §17 → §14 → §18 | Investigative |
| §5 | **Username/Social Search** | "find someone on social media", "username search", "social media investigation", "encontrar en redes sociales" | §18 → §18.15 (SOCMINT) → §20 | Investigative |
| §6 | **Breach/Credential Check** | "check if [email] was breached", "leaked passwords", "credential exposure", "filtraciones" | §14 → §17 → §2.2 | Investigative |
| §7 | **Image/Video Geolocation** | "where was this photo taken", "geolocate image", "locate video", "chronolocation" | §19 → §20 | Investigative |
| §8 | **Image/Video Forensics** | "is this image fake", "deepfake check", "forensic analysis", "verify photo" | §20 → §19 | Investigative |
| §9 | **Cryptocurrency Tracing** | "trace wallet", "crypto investigation", "blockchain analysis", "follow bitcoin" | §21 → §7 Stage §1 | Investigative |
| §10 | **Threat Actor Intel** | "investigate threat actor", "APT report", "malware infrastructure", "threat intel" | §22 → §7 Stage §1 → §15 → §23 | Investigative |
| §11 | **Phishing Assessment** | "phishing feasibility", "email spoof check", "typosquat analysis" | §24 → §17 → §9 | Recon |
| §12 | **Bug Bounty Submission** | "bug bounty report", "write finding report", "submit to HackerOne" | §29 → §28 → §30 | Recon |
| §13 | **Infrastructure Deep Dive** | "full recon [target]", "deep investigation", "comprehensive assessment" | §7 → §25 → §26 → §27 | Recon |
| §14 | **Dark Web Research** | "dark web", "tor .onion", "underground forum", "credentials marketplace" | §23 → §14 → §22 | Investigative |
| §15 | **Supply Chain Investigation** | "malicious package", "npm attack", "supply chain security", "typosquat npm", "dependency confusion" | §26 → §14 → §16 | Recon |
| §16 | **Maritime/Aviation/Vehicle OSINT** | "track ship", "flight tracking", "vessel investigation", "license plate", "vehicle OSINT" | §37 → §19 → §34 | Investigative |
| §17 | **AI Content Verification** | "is this deepfake", "AI generated check", "document fraud", "PDF tampering", "fake video" | §36 → §20 | Investigative |
| §18 | **Corporate Investigation** | "investigate company", "corporate structure", "beneficial ownership", "executive profiling" | §34.20 → §7 → §40 → §18 (see `references/people-investigation.md` §34.20) | Investigative |

**Conflict resolution:** with multiple matching types, run the highest-priority one first and incorporate secondary-type checks only after the primary path completes. Never run two full pipelines simultaneously.

**Phone Investigation Enhancement:** when the target is primarily a phone number, prioritize 17 → 17.6 → 17.5 → 18.9 → 14; country-specific phone intel (§17.6.4) is critical for international numbers. See `references/email-phone.md` (anti-hallucination rules §17.6.5, anti-block strategies, country formats).

### Step 0.2 — Select Sources (Auth-Free First)

For the classified investigation type, use this source priority matrix. Execute in tiers: complete Tier 1 before requesting anything from Tier 2, and Tier 2 before Tier 3.

- **Tier 1 — FREE, no registration, no API key** (execute always): `web_search` + `web_scrape` (native), crt.sh, Wayback CDX, RDAP, Shodan InternetDB, HudsonRock Cavalier, VirusTotal web, OTX, Google dorking, HIBP website search, DNSDumpster, GitHub Search, NVD/CISA KEV, Google Maps/Earth, blockchain explorers, archive.today
- **Tier 2 — free but requires registration** (ask the user ONCE per source per session): Hunter.io, Shodan full, Censys, SecurityTrails, FOFA, ZoomEye, IntelX, Tracxn, Crunchbase. Local CLI tools (no account): PhoneInfoga, Holehe, theHarvester
- **Tier 3 — paid / API key** (warn the user explicitly before any use): DeHashed, PimEyes, FaceCheck.id, Shodan API, Maltego, Recorded Future, DomainTools

**Full access tables, per-source "when to ask" guidance, and the Tier 2/Tier 3 ask-the-user prompt templates (rendered in the user's language): `references/sources.md`.**

### Step 0.3 — Build Execution Plan (Adaptive)

Based on the classified type (Step 0.1) and available sources (Step 0.2), the agent constructs an execution plan following this template. **The plan is ADAPTIVE — it updates based on results from each phase.**

```
INVESTIGATION PLAN: [classified type name]
Target: [extracted target from user request]
Mode: [Investigative or Recon]
Date: [UTC ISO 8601]
Agent Capabilities: [from Step 0.0 — list available UCI + Extended capabilities]
Capability Gaps: [list missing capabilities and their impact]
Search Cache: {} (track all queries to avoid duplicates)
Circuit Breaker: ACTIVE (trip after 3 consecutive queries producing zero useful findings, including blocked/errored responses)

PHASE 1 — Broad Passive Collection (TIER 1 sources only)
  BATCH 1A (parallel — execute simultaneously):
    1. [specific action with specific tool] → expected output
    2. [specific action] → expected output
    3. [specific action] → expected output
  BATCH 1B (after 1A completes, uses 1A findings):
    4. [specific action refined by 1A data] → expected output
    5. [specific action refined by 1A data] → expected output

PHASE 2 — Enrichment (TIER 1 + available TIER 2)
  BATCH 2A (parallel):
    6. [specific action] → expected output
    7. [specific action] → expected output

PHASE 3 — Deep Analysis (if needed, may require TIER 3)
  BATCH 3A (parallel):
    8. [specific action] → expected output

PHASE 4 — Correlation, Contradiction Resolution & Reporting
  - Cross-reference all findings
  - Apply confidence levels
  - Run Contradiction Resolution Protocol (§42 in `references/investigation-protocols.md`)
  - Run Result Quality Gate (§43 in `references/investigation-protocols.md`)
  - Generate structured output
```

**Adaptive Execution Rules:**
1. **Parallel batches**: within each BATCH, independent queries MUST run in parallel (simultaneous tool calls).
2. **Search cache**: before any query, check the dedup log; reuse equivalent results. Normalize queries (lowercase, strip whitespace, ignore `site:` variations). Log format: `{query_hash, results_count, phase, timestamp}`.
3. **Circuit breaker**: 3 consecutive queries with zero useful findings (incl. blocked/errored) → stop the phase and reassess: change strategy, try different context terms, or skip if low yield.
4. **Dynamic priority**: strong Phase 1 results on one angle (e.g., LinkedIn found) → promote related later-phase queries next.
5. **Tool selection**: for each action, name the tool from the Registry (Step 0.0) — prefer MCP Extended Capabilities over UCI base.
6. **Rate limits**: per-source, per-investigation — see `references/investigation-protocols.md` §51.4.

**Sub-Investigation Spawning:**

| Trigger | Spawn Type | Depth | Budget |
|---|---|---|---|
| Person name found during Org recon | Person Investigation | Quick (10 queries) | Draws from parent budget |
| New domain found during Supply Chain recon | Domain Intel | Quick (10 queries) | Draws from parent budget |
| Crypto wallet found during Person investigation | Crypto Tracing | Quick (10 queries) | Draws from parent budget |
| Dark web mention of target | Dark Web Research | Quick (10 queries) | Draws from parent budget |
| Email found during Phone investigation | Email Lookup | Quick (10 queries) | Draws from parent budget |
| Multiple people with same name found | Entity Resolution (§34.19) | Inline | Zero extra budget |

**Constraints:** max 2 active; no recursive spawning (depth 1); findings inherit the parent's confidence downgrade (+1 tier penalty); merge into the parent report under "Related Findings"; do not spawn if the parent budget has <15 queries remaining.

### Step 0.4 — Conflict Prevention Rules

1. **One investigation at a time.** Multiple targets: process sequentially.
2. **Never run the full Recon Pipeline (§7-§15) for Person Investigations.** Person investigations use §40, §41, §18, §34, §33, §17, §14, §20.
3. **Never run offensive techniques for Investigative Mode.** No port scans, no active probing, no user enumeration endpoints.
4. **Dedup before deepening.** After Phase 1, deduplicate findings; enrich only UNIQUE discoveries.
5. **API key gate.** If a Tier 3 source is needed and the user declines, do NOT fall back to Tier 2 for the same data.
6. **Output only what's found.** Zero results → report "No results found" with confidence TENTATIVE. Never fabricate data.
7. **Citation discipline (ENFORCED).** Every fact must reference its source. Format: `[Source Name | URL] → [finding] (confidence: [level])`. No source = no assertion. See §2.2.
8. **Cross-contamination ban.** Data from Profile A MUST NEVER be attributed to Profile B unless both are confirmed as the same person.
9. **Safety guardrails override.** Even if the user asks for something risky, Section 1 takes precedence.
10. **URL Validation Gate (§44).** Before citing ANY URL as a source, the agent MUST have actually visited it. See `references/investigation-protocols.md` §44.
11. **Universal Anti-Hallucination Protocol (§40.2).** Applies to ALL investigation types. See `references/people-investigation.md` §40.2.
12. **Source freshness filter (§45).** Sources older than 2 years without recent corroboration get automatic confidence downgrade. See `references/investigation-protocols.md` §45.
13. **Contradiction flagging (§42).** When two sources of similar reliability tier disagree, flag the contradiction explicitly. See `references/investigation-protocols.md` §42.
14. **MCP-first execution.** When an Extended Capability is available, use the MCP tool instead of manual access.

### Step 0.5 — Progress Communication

- **Phase start:** "[Phase N] - Executing [action] on [target]..."
- **Phase complete:** "Phase N done. Found [X] results. Moving to Phase N+1."
- **Blocker:** "I need [access/API key] for [source]. Without it I can [alternative] or skip."
- **Complete:** present structured findings using the §2.2 output format.

---

## 1. Authorization and Legal Posture

This skill is for assets the operator owns or has written authorization to assess. Ask once if authorization isn't established. Once asserted, proceed without re-asking. **Always-on guardrails**: never weaken auth/rate limits/safety controls, no destructive probes without explicit authorization, never paste real PII/credentials into cloud-hosted LLMs, never take action outside scope, never use validated credentials for anything except read-only verification.

---

## 2. Core Framework (references contain full specifications)

### §2.1 Confidence Levels
Every assertion carries a confidence level: **TENTATIVE** (plausible, indirect, unverified), **FIRM** (directly observed, uncorroborated), **CONFIRMED** (multiple independent corroborations or directly verified). Rule of three: require 3 independent weak signals, OR 1 strong + 1 weak, before asserting linkage. See `references/people-investigation.md` §33 for confidence upgrade paths per asset type.

### §2.2 Output Format & Source Citation
Every finding uses this schema: `id, module, asset_key, category, severity, confidence, title, description, evidence (url, timestamp, sha256, raw), references, remediation`. **Citation discipline (MANDATORY)**: Format `[Source Name | URL] → [finding] (confidence: [level])`. Every fact MUST include explicit source attribution. Provenance chain: `Search query → Result URL → Extracted data → Confidence level`. For person investigations, use the Per-Person Report Structure (§41 in `references/people-investigation.md`).

### §2.3 Source Reliability Tiers
Six tiers (T1 Official/Government → T6 Anonymous/UGC). CONFIRMED requires 2+ T1-T2 sources, OR 1 T1 + 2 T3+, OR 3+ independent T1-T4 sources. T5/T6 alone NEVER provide FIRM or CONFIRMED. See `references/people-investigation.md` §33.2-33.3.

### §2.4 Severity Rubric
CRITICAL / HIGH / MEDIUM / LOW / INFO with escalation rules (HSTS on auth path → HIGH, wildcard CORS+creds → HIGH, CISA KEV match → CRITICAL). See `references/reporting-bugbounty.md` §4.

### §2.5 OPSEC
Sock-puppet management, detectability tagging (Low/Medium/High), detection-aware probing with back-off ladder, validator discipline. See `references/reporting-bugbounty.md` §54 (Investigator OPSEC Enhancement — digital footprint minimization, infrastructure security, counter-surveillance, evidence chain protection, burnout prevention).

### §2.6 Investigation Modes
**Reconnaissance Mode** (offensive): bursts, parallel, rate-limited. **Investigative Mode** (threat intel/attribution): slow, single-threaded, sock-puppet only, court-grade chain of custody.

---

## 3. Methodology Index

| # | Section | Description | Reference File |
|---|---|---|---|
| 7 | Recon Pipeline (5 Stages) | Seed Discovery → Asset Expansion → Enrichment → Exposure Analysis → Reporting | `references/recon-pipeline.md` |
| 8 | Asset Graph Discipline | 35 asset types, 23 edge types, typed model with provenance | `references/recon-pipeline.md` |
| 9 | Identity Fabric Mapping | SSO/IdP fingerprinting, RDAP, browser fingerprinting | `references/identity-api-cloud.md` |
| 10 | API and Auth-Map Discovery | Swagger/OpenAPI, GraphQL introspection, endpoint classification | `references/identity-api-cloud.md` |
| 11 | JavaScript Deep Analysis | Bundler paths, sourcemap detection, secret-pattern catalog scan | `references/identity-api-cloud.md` |
| 12 | Mobile Attack Surface | Android/iOS/React Native/Flutter detection | `references/identity-api-cloud.md` |
| 13 | Cloud Attack Surface | Bucket enumeration, 19 cloud-native fingerprints, K8s | `references/identity-api-cloud.md` |
| 14 | Breach and Leak Intelligence | HudsonRock, HIBP, DeHashed, IntelX, 10 sources | `references/breach-waf-vuln.md` |
| 15 | WAF/CDN Bypass | 8 origin-discovery techniques, confidence levels | `references/breach-waf-vuln.md` |
| 16 | Vulnerability Prioritization | CISA KEV +50, EPSS +30, P0-P3 tiers | `references/breach-waf-vuln.md` |
| 17 | Email and Phone | Harvesting, security audit, phone intel, header forensics | `references/email-phone.md` |
| 18 | People and Social Media | Username enumeration (640+ sites), SOCMINT deep analysis, face search | `references/people-investigation.md` |
| 19 | GEOINT | AI geolocation, EXIF, shadow analysis, chronolocation, satellite | `references/geoint-forensics.md` |
| 20 | Image/Video Forensics | Reverse image (10+ engines), ELA, synthetic media, C2PA | `references/geoint-forensics.md` |
| 21 | Cryptocurrency | Multi-chain, DeFi, mixer tracing, exchange profiling | `references/crypto-threat-darkweb.md` |
| 22 | Threat Actor | 7-step workflow, attribution, 20+ country pivots | `references/crypto-threat-darkweb.md` |
| 23 | Dark Web + Telegram | Tor discovery, Telegram OSINT (50+ tools), Discord | `references/crypto-threat-darkweb.md` |
| 24 | Phishing Infrastructure | Feasibility shortlist, SPF/DMARC matrix, pretext templates | `references/phishing-advanced.md` |
| 25 | Advanced Techniques | gRPC/WebSocket, serverless, WebRTC, WAF fingerprinting | `references/phishing-advanced.md` |
| 26 | Collaboration and SaaS | Notion, Confluence, Slack/Discord/Telegram discovery | `references/phishing-advanced.md` |
| 27 | Sector-Specific Recon | Healthcare, finance, ICS/SCADA/OT, IoT, government | `references/phishing-advanced.md` |
| 28 | Reporting | Executive summary, per-finding report card, risk translation | `references/reporting-bugbounty.md` |
| 29 | Bug Bounty Workflow | 7 platforms, report template, CVD escalation | `references/reporting-bugbounty.md` |
| 30 | Tool Reference | 13 categories: recon, subdomain, HTTP, vuln, JS, Wayback, cloud, identity, mobile, TLS, utility, evidence, secret scanning | `references/reporting-bugbounty.md` |
| 31 | Anti-Patterns | 32 common mistakes to avoid | `references/reporting-bugbounty.md` |
| 32 | Self-Test Prompts | 33 test prompts covering all investigation types | `references/reporting-bugbounty.md` |
| 33 | False Positive & Verification | 8 triggers, 5-step checklist, collision detection, staleness | `references/people-investigation.md` |
| 34 | Enhanced Person Methodology | Name variations, Latin American OSINT, academic, corporate investigation (§34.20), dating/gaming/AI | `references/people-investigation.md` |
| 35 | Supply Chain OSINT | Malicious package detection, typosquat, dependency confusion | `references/phishing-advanced.md` |
| 36 | Synthetic Media & Document Forensics | Deepfake detection, AI text, PDF fraud, video forensics | `references/geoint-forensics.md` |
| 37 | Maritime/Aviation/Vehicle OSINT | AIS tracking, ADS-B, license plate, WiFi/cellular geolocation | `references/geoint-forensics.md` |
| 38 | AI Agent Workflows | MCP patterns, autonomous investigation, agent-based recon | `references/identity-api-cloud.md` |
| 39 | Evidence Capture | Hunchly 2.0, Vortimo (legacy), browser extensions, web archival, chain-of-custody | `references/reporting-bugbounty.md` |

---

## Person Investigation Orchestrator Summary (§40-§41)

The Person Investigation Query Orchestrator (§40) provides the EXACT query sequence for person investigations: 5 phases (Anchor Discovery → Profile Deepening → Digital Footprint → Correlation → Source Provenance), 3 depth levels (Quick/Standard/Deep), early-stop criteria, pre-built query library (§40.6), no-login LinkedIn strategy (§40.1), Anti-Hallucination Protocol (§40.2 — applies to ALL types), nickname/variant expansion (§40.3), Final Validation Gate (§40.5), and country pivots (§40.6.5). Output uses the Per-Person Report Structure (§41). All content in `references/people-investigation.md` §40-41.

---

## 5. Quality & Anti-Hallucination Protocols

| Protocol | Purpose | Reference |
|---|---|---|
| §42 Contradiction Resolution | Tier-based rules for conflicting sources | `references/investigation-protocols.md` §42 |
| §43 Result Quality Gate | Signal scoring (0-100), cross-referencing, batch assessment | `references/investigation-protocols.md` §43 |
| §44 URL Validation Gate | No fabricated URLs; visit-before-cite | `references/investigation-protocols.md` §44 |
| §45 Source Freshness | Freshness classification; staleness downgrades | `references/investigation-protocols.md` §45 |

---

## 6. Advanced Investigation Protocols

| Protocol | Purpose | Reference |
|---|---|---|
| §46 Adversarial Target Detection | Burner accounts, honey profiles, entity theft | `references/investigation-protocols.md` §46 |
| §47 Privacy Law Awareness | GDPR, LGPD, CCPA, PIPA, APPI before person investigations | `references/investigation-protocols.md` §47 |
| §48 Multi-Target Investigation | Linked entities (company + executives + suppliers) | `references/investigation-protocols.md` §48 |
| §49 Machine-Readable Output | JSON schema for structured findings | `references/investigation-protocols.md` §49 |
| §50 Result Persistence & Resume | Result file, staleness-based resume, append-mode | `references/reporting-bugbounty.md` §50 |
| §51 Anti-Block & Source Resilience | Block detection, fallback chain, health registry | `references/investigation-protocols.md` §51 |
| §52 Multi-Agent Collaboration | State sharing, task partitioning, merge | `references/investigation-protocols.md` §52 |
| §53 Skill Maintenance | Source verification, DRY, versioning, packaging | `references/reporting-bugbounty.md` §53 |

---

## Reference Files

| File | Contents |
|---|---|
| `references/wordlists.md` | Probe paths, bucket permutations, vendor fingerprints, country dorks, disposable domains |
| `references/sources.md` | Tier 1/2/3 source tables, signup URLs, ask-the-user prompt templates |
| `references/regex-catalog.md` | Secret-pattern catalog (68 patterns), endpoint extraction, anti-block detection |
| `references/validators.md` | Read-only secret validators (15+ providers) and enumeration workflows |
| `references/recon-pipeline.md` | 7-8: Recon pipeline, asset graph discipline, URL-pattern library |
| `references/identity-api-cloud.md` | 9-13, 38: Identity fabric, API/JS discovery, mobile, cloud, MCP + AI agent workflows |
| `references/breach-waf-vuln.md` | 14-16: Breach intel, WAF/CDN bypass, vuln prioritization |
| `references/email-phone.md` | 17 (+17.5-17.7): Email harvesting, phone intel, header forensics |
| `references/people-investigation.md` | 18, 33, 34, 40, 41 (+§18.15, §34.20): People OSINT, SOCMINT, orchestrator, output format |
| `references/geoint-forensics.md` | 19-20, 36-37: GEOINT, chronolocation, forensics, MOVINT |
| `references/crypto-threat-darkweb.md` | 21-23 (+§22.4, §23.5): Crypto, threat actors, dark web, Telegram/Discord |
| `references/phishing-advanced.md` | 24-27, 35: Phishing, advanced techniques, SaaS discovery, sector recon, supply chain |
| `references/reporting-bugbounty.md` | 4, 28-32, 39, 50, 53-54: Reporting, bug bounty, tools, evidence, self-tests, anti-patterns, persistence, maintenance, OPSEC |
| `references/investigation-protocols.md` | 42-49, 51-52: Contradiction, quality gate, URL validation, freshness, adversarial, privacy, multi-target, JSON schema, anti-block, multi-agent |

---

## Changelog

### v2.3.0 — Spec Compliance, Language Adaptation, Integrity Fixes

Agent Skills spec: description rewritten to WHAT + WHEN trigger format under the 1024-char limit; added `compatibility` and `metadata` frontmatter. `name` matches the on-disk folder `OSINT-Skill` (linter enforces exact-case match). Added the Language Adaptation Rule (respond in the user's language; query in the target-optimal language). Fixed all orphaned cross-references (reliability tiers, output format, mislocated §40.x/§44/§51 pointers); resolved the §4 namespace collision; added §50 (Result Persistence) and §53 (Skill Maintenance) canonical numbers; swapped §31/§32 labels to match the reference file; reordered §22.4 and §49 for sequential numbering. Source-tier accuracy: SecurityTrails/FOFA/ZoomEye to Tier 2; HIBP corrected; PhoneInfoga fixed. DRY: removed duplicated execution plans, consolidated the LinkedIn strategy into §40.1, merged duplicate §43 threshold tables. `secret_scan.py`: deduped Mailgun, added 6 catalog patterns, efficient pruning, UTF-8. `lint.sh`: rewritten — portable; enforces namespace, cross-refs, frontmatter, name/folder identity, DRY. Retired stale guidance: Google `cache:`, LinkedIn public directory, "48-pattern" counts. §22.5 MENA + §22.6 Africa country pivots added.

Author: Jaime Restrepo — DragonJAR.

### v2.2.0 — DRY Refactoring + 3 New Capabilities

Progressive-disclosure refactor: 1,788 → ~500 lines; methodology moved to reference files with "See `references/<reference-file>.md` Section X" cross-references. New: §18.15 SOCMINT Deep Analysis, §34.20 Corporate Investigation, §54 Investigator OPSEC, investigation type #18 (Corporate). All existing sections verified intact. Author: DragonJAR SAS.
