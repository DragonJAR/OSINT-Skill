---
name: osint-skill
description: "Agent-agnostic OSINT framework for public-source research and explicitly authorized, non-destructive assessment: domain/asset recon, identity and API/JS analysis, cloud/mobile surface, breach and secret intelligence, email/phone and SOCMINT, person/corporate investigation with entity resolution, GEOINT/chronolocation, image/video/audio forensics, maritime and vehicle OSINT, crypto tracing, threat actors, dark web, phishing feasibility, supply chain, vulnerability prioritization, reporting and OPSEC. Use when the user asks to investigate a person or company, map an attack surface, check breach or secret exposure, geolocate media, verify a deepfake, trace a wallet, research threat actors, or produce cited intelligence. Passive public-source collection is the default; active probes require specific authorization under §1. No exploitation, malware, unauthorized credential testing or non-public data."
compatibility: "Any AI agent with web search plus page reading (Claude, GPT, Gemini, Llama, Mistral). Live queries need network access; bundled scripts need Python 3 or Bash. Works on Claude.ai, Claude Code, and the API."
license: "Apache-2.0"
metadata:
  author: "Jaime Restrepo — DragonJAR"
  version: "2.7.0"
  category: "osint"
  tags: [osint, reconnaissance, threat-intel, geoint, socmint, breach-intel]
---

> **Folder vs skill name:** folder is `OSINT-Skill`; `name` is the kebab-case `osint-skill` required by strict platforms. The linter treats their case difference as advisory; package the skill as `osint-skill`.

# OSINT - Open Source Intelligence

**Created by Jaime Restrepo — DragonJAR.** Agent-agnostic — see Step 0.0.

## Language Adaptation Rule (MANDATORY)

**Canonical artifacts are English-only.** Keep repository-authored documentation, instructions, schema field names, code comments, diagnostic messages, and authored examples in English. This rule governs `SKILL.md`, `README.md`, `references/`, and `scripts/`; never translate the skill itself in place. **Exception — `README.es.md`:** maintain this file as Spanish documentation and link it to the canonical English README; it does not govern runtime behavior.

**Runtime replies follow the user.** Detect the language of the user's request and conduct the interaction in that same language — the Agent Capability Registry, investigation plan, progress updates, questions, findings, and the final report. Render runtime template labels and generated reports in the user's language. This runtime adaptation never changes the canonical files.

**Preserve source-language data.** Keep exact proper names, registry labels, search queries, dorks, trigger fixtures, and quoted evidence in their original language when needed for accuracy or recall. Mark such excerpts as source-language data rather than translating them.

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

Use the capability detection catalog in `references/investigation-protocols.md` §60.1; do not maintain a second list here.

**Step 0.0.C — Build and Output the Registry**

After introspection, build the canonical registry defined in `references/investigation-protocols.md` §60.1, render it with the exact compact template in §60.2, and state each capability gap and its impact.

**Capability Priority Rule**: prefer native UCI when it already provides equivalent data; use an MCP Extended Capability when it adds structured data or coverage. Neither overrides authorization, installation gates or source rate limits.

Apply the canonical gap-handling and resolution rules in `references/investigation-protocols.md` §60.3–§60.4, then classify the impact with §60.5. If `web_search` is missing, do not claim OSINT coverage; provide a manual plan or stop. Never infer unavailable API coverage.

**This section is the brain of the skill.** Execute Step 0.0.A–C, build the Registry, and classify the type before the first investigation action — prevents wasted queries and coverage gaps. Apply §60.4–§60.5 when resolving tools or degradation; these steps require no extra tool calls.

### Step 0.1 — Classify the Request

Classify the request into ONE primary investigation type. Numbered sections are global: resolve each through its owning file in §3, never through a same-numbered heading elsewhere. For multiple matches, run the lowest-numbered primary first, then secondary checks; never run two full pipelines simultaneously.

Source-language trigger examples (intentional `language-fixture` data) appear in routes 1, 5, and 6; keep them unchanged.

| Priority | Type | Trigger Phrases / Indicators | Skill Sections | Mode |
| 1 | **Person Investigation** | "investigate [person name]", "find info about [name]", "who is [name]", "lookup person", `busca persona`, `investiga persona`, `busca todo de`, `encuentra información de`, `quién es` <!-- language-fixture --> | `references/people-investigation.md` §40.1–40.3 → §40 → §40.5 → §41; then §18/§34/§33 and relevant pivots | Investigative |
| 2 | **Organization Recon** | "recon [domain]", "attack surface of [company]", "map [domain]", "footprint [org]", "bug bounty recon" | `references/recon-pipeline.md` §7 → `references/identity-api-cloud.md` §9 → §10 → §13 → `references/phishing-advanced.md` §26 → `references/breach-waf-vuln.md` §16 | Authorized assessment (passive substeps only) |
| 3 | **Domain/Subdomain Intel** | "enumerate subdomains of [domain]", "what does [domain] expose", "DNS recon" | `references/recon-pipeline.md` §7 Stages 1–2 → `references/identity-api-cloud.md` §11 → `references/breach-waf-vuln.md` §15 → `references/phishing-advanced.md` §26 | Authorized assessment (passive substeps only) |
| 4 | **Email/Phone Lookup** | "lookup email", "reverse email", "phone number lookup", "investigate [email]" | `references/email-phone.md` §17 → `references/breach-waf-vuln.md` §14 → `references/people-investigation.md` §18 | Investigative |
| 5 | **Username/Social Search** | "find someone on social media", "username search", "social media investigation", `encontrar en redes sociales` <!-- language-fixture --> | `references/people-investigation.md` §18 → §18.15 → `references/geoint-forensics.md` §20 | Investigative |
| 6 | **Breach/Credential Check** | "check if [email] was breached", "leaked passwords", "credential exposure", `filtraciones` <!-- language-fixture --> | `references/breach-waf-vuln.md` §14 → `references/email-phone.md` §17 → `SKILL.md` §2.2 | Investigative |
| 7 | **Image/Video Geolocation** | "where was this photo taken", "geolocate image", "locate video", "chronolocation" | `references/geoint-forensics.md` §19 → §20 | Investigative |
| 8 | **Image/Video Forensics** | "is this image fake", "deepfake check", "forensic analysis", "verify photo" | `references/geoint-forensics.md` §20 → §19 | Investigative |
| 9 | **Cryptocurrency Tracing** | "trace wallet", "crypto investigation", "blockchain analysis", "follow bitcoin" | `references/crypto-threat-darkweb.md` §21 → `references/recon-pipeline.md` §7 Stage 1 | Investigative |
| 10 | **Threat Actor Intel** | "investigate threat actor", "APT report", "malware infrastructure", "threat intel" | `references/crypto-threat-darkweb.md` §22 → `references/recon-pipeline.md` §7 Stage 1 → `references/breach-waf-vuln.md` §15 → `references/crypto-threat-darkweb.md` §23 | Investigative |
| 11 | **Phishing Assessment** | "phishing feasibility", "email spoof check", "typosquat analysis" | `references/phishing-advanced.md` §24 → `references/email-phone.md` §17 → `references/identity-api-cloud.md` §9 | Passive OSINT |
| 12 | **Bug Bounty Submission** | "bug bounty report", "write finding report", "submit to HackerOne" | `references/reporting-bugbounty.md` §29 → §28 → §30 | Authorized assessment; drafting passive; sending gated |
| 13 | **Infrastructure Deep Dive** | "full recon [target]", "deep investigation", "comprehensive assessment" | `references/recon-pipeline.md` §7 → `references/phishing-advanced.md` §25 → §26 → §27 | Authorized assessment (passive substeps only) |
| 14 | **Dark Web Research** | "dark web", "tor .onion", "underground forum", "credentials marketplace" | `references/crypto-threat-darkweb.md` §23 → `references/breach-waf-vuln.md` §14 → `references/crypto-threat-darkweb.md` §22 | Investigative |
| 15 | **Supply Chain Investigation** | "malicious package", "npm attack", "supply chain security", "typosquat npm", "dependency confusion" | `references/phishing-advanced.md` §35 → `references/breach-waf-vuln.md` §14 → `references/breach-waf-vuln.md` §16 | Passive OSINT |
| 16 | **Maritime/Aviation/Vehicle OSINT** | "track ship", "flight tracking", "vessel investigation", "license plate", "vehicle OSINT" | `references/geoint-forensics.md` §37 → §19 → `references/people-investigation.md` §34 | Investigative |
| 17 | **AI Content Verification** | "is this deepfake", "AI generated check", "document fraud", "PDF tampering", "fake video" | `references/geoint-forensics.md` §36 → §20 | Investigative |
| 18 | **Corporate Investigation** | "investigate company", "corporate structure", "beneficial ownership", "executive profiling" | `references/people-investigation.md` §34.20 → `references/recon-pipeline.md` §7 → §40/§18 in the person file | Investigative |

**Phone enhancement:** prioritize `references/email-phone.md` §17 → §17.6 → §17.5 → `references/people-investigation.md` §18.9 → `references/breach-waf-vuln.md` §14; use §17.6.4 for country formats and §17.6.5 for anti-hallucination.

### Step 0.2 — Select Sources (Auth-Free First)

For the classified investigation type, use this source priority matrix. Execute in tiers: complete Tier 1 before requesting anything from Tier 2, and Tier 2 before Tier 3.

**Route mode gate:** linked sections are not blanket authorization. Apply `references/recon-pipeline.md` §7: Passive OSINT permits public-source queries only; active probes require §1 authorization. External submissions require `references/reporting-bugbounty.md` §29's communication gate.

- **Tier 1 — FREE, no registration, no API key** (execute always): `web_search` + `web_scrape` (native), crt.sh, Wayback CDX, RDAP, Wikidata, Shodan InternetDB, HudsonRock Cavalier, VirusTotal web, OTX, Google dorking, HIBP website search, DNSDumpster, GitHub Search, NVD/CISA KEV, Google Maps/Earth, blockchain explorers, archive.today
- **Tier 2 — free but requires registration** (ask ONCE per source): Hunter.io, Shodan full, Censys, SecurityTrails, FOFA, ZoomEye, IntelX, Tracxn, Crunchbase, Equasis. Local tools without an account (PhoneInfoga, Holehe, theHarvester) require an explicit install gate, not signup; see `references/sources.md`.
- **Tier 3 — paid / API key** (warn the user explicitly before any use): DeHashed, PimEyes, FaceCheck.id, Shodan API, Maltego, Recorded Future, DomainTools

**Full access tables, per-source "when to ask" guidance, and the Tier 2/Tier 3 ask-the-user prompt templates (rendered in the user's language): `references/sources.md`.**

### Step 0.3 — Build Execution Plan (Adaptive)

Based on the classified type (Step 0.1) and available sources (Step 0.2), the agent constructs an execution plan following this template. **The plan is ADAPTIVE — it updates based on results from each phase.**

```
INVESTIGATION PLAN: [classified type name]
Target: [extracted target from user request]
Mode: [Passive OSINT | Authorized assessment | Investigative]
Date: [UTC ISO 8601]
Agent Capabilities: [from Step 0.0 — list available UCI + Extended capabilities]
Capability Gaps: [list missing capabilities and their impact]
Search Cache: {} (track all queries to avoid duplicates)
Circuit Breaker: ACTIVE (trip after 3 consecutive queries producing zero useful findings, including blocked/errored responses)
**ABORT:** if the target becomes out-of-scope, the user withdraws authorization, or the circuit breaker trips twice for the same phase — stop, deliver partial findings with per-finding confidence, list unexecuted steps, and archive the result file (§50) marked PARTIAL.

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
2. **Search cache**: check the dedup log before each query. Normalize case/whitespace and engine-specific syntax, but NEVER ignore `site:`, quotes, `filetype:` or exclusions: they change scope. Log `{query_hash, results_count, phase, timestamp}`.
3. **Circuit breaker**: 3 consecutive queries with zero useful findings (incl. blocked/errored) → stop the phase and reassess: change strategy, try different context terms, or skip if low yield.
4. **Dynamic priority**: strong Phase 1 results on one angle (e.g., LinkedIn found) → promote related later-phase queries next.
5. **Tool selection:** use the best authorized tool from the registry; native UCI for equivalent data, MCP extensions for additional structured coverage.
6. **Rate limits**: per-source, per-investigation — see `references/investigation-protocols.md` §51.4.

**Sub-Investigation Spawning:**

| Trigger | Spawn Type | Depth | Budget |
|---|---|---|---|
| Person name found during Org recon | Person Investigation | Quick (8+2) | Draws from parent budget |
| New domain found during Supply Chain recon | Domain Intel | Quick (8+2) | Draws from parent budget |
| Crypto wallet found during Person investigation | Crypto Tracing | Quick (8+2) | Draws from parent budget |
| Dark web mention of target | Dark Web Research | Quick (8+2) | Draws from parent budget |
| Email found during Phone investigation | Email Lookup | Quick (8+2) | Draws from parent budget |
| Multiple people with same name found | Entity Resolution (§34.19) | Inline | Zero extra budget |

**Constraints:** use sub-agents only when Task/swarm exists; otherwise run sequentially within the same budget. Max 2 concurrent sub-agents plus one coordinator, depth 1; child findings need independent verification and do not inherit a confidence downgrade. Merge under "Related Findings"; never spawn when budget is insufficient.

### Step 0.4 — Conflict Prevention Rules

1. **One investigation at a time.** Multiple targets: process sequentially.
2. **Person routing:** load `references/people-investigation.md` §40.1–40.3 before §40, finish with §40.5 and §41. Never run the full recon pipeline merely because a person owns a domain.
3. **Never run offensive techniques for Investigative Mode.** No port scans, no active probing, no user enumeration endpoints.
4. **Dedup before deepening.** After Phase 1, deduplicate findings; enrich only UNIQUE discoveries.
5. **API key gate.** If a Tier 3 source is declined, continue with available sources or report the gap; never seek another credential-bearing source for the same data.
6. **Output only what's found.** Zero results → report "No results found" with confidence TENTATIVE. Never fabricate data.
7. **Citation discipline (ENFORCED).** Every fact must reference its source. Format: `[Source Name | URL] → [finding] (confidence: [level])`. No source = no assertion. See §2.2.
8. **Cross-contamination ban.** Data from Profile A MUST NEVER be attributed to Profile B unless both are confirmed as the same person.
9. **Safety guardrails override.** Even if the user asks for something risky, Section 1 takes precedence.
10. **URL gate (`references/investigation-protocols.md` §44).** Read the source before citing content. A SERP URL/snippet proves discovery only; unavailable content must be labelled unverified, not quoted as evidence.
11. **Universal Anti-Hallucination Protocol (§40.2).** Applies to ALL investigation types. See `references/people-investigation.md` §40.2.
12. **Freshness (`references/investigation-protocols.md` §45).** Record `as_of` separately from confidence; old evidence downgrades current-state claims, not durable historical facts.
13. **Contradiction flagging (§42).** When two sources of similar reliability tier disagree, flag the contradiction explicitly. See `references/investigation-protocols.md` §42.
14. **Tool-first execution.** Use the best authorized registry tool: native UCI for equivalent data, MCP extensions for added structured coverage.

### Step 0.5 — Progress Communication

- **Phase start:** "[Phase N] - Executing [action] on [target]..."
- **Phase complete:** "Phase N done. Found [X] results. Moving to Phase N+1."
- **Blocker:** "I need [access/API key] for [source]. Without it I can [alternative] or skip."
- **Complete:** present structured findings using the §2.2 output format.

---

## 1. Authorization and Legal Posture

This skill defaults to passive public sources. Ask once when authorization or scope is unclear. Active probes (port scans, zone transfers, fuzzing, WAF testing, user enumeration) require explicit authorization for that class of action; read-only public metadata is not permission to probe. Never weaken controls, evade blocks, access non-public data, send PII/secrets to third-party LLMs or proxies, or act outside scope. Credential validation is read-only, separately authorized, limited to the provider endpoint, and never reused for access. Otherwise skip it and report the candidate as unverified.

---

## 2. Core Framework (references contain full specifications)

### §2.1 Confidence Levels
Every assertion carries confidence. Apply these thresholds only after source independence, provenance, and contradictions have been checked:

- **TENTATIVE** — one source, unverified data, or only T5–T6 sources.
- **FIRM** — at least 2 independent sources, OR 1 directly observed primary source with verified provenance.
- **CONFIRMED** — at least 3 independent corroborations, including either 2 independent T1–T2 sources, OR 1 T1 source plus 2 independent T3–T4 sources, OR 3 independent T1–T4 sources.

Same publisher/database counts as one source; T5/T6 never provide FIRM or CONFIRMED. Identity linkage is a separate gate: 3 independent weak signals, or 1 directly observed strong signal plus 1 independent weak signal, with no unresolved contradiction. One source never confirms identity. Canonical gate: `references/people-investigation.md` §33. Confidence is separate from freshness.

### §2.2 Output Format & Source Citation
Every human-readable finding includes `id, module, asset_key, category, severity, confidence, title, description, evidence (url, timestamp, sha256, redacted_excerpt), references, remediation`. **Citation discipline (MANDATORY)**: Format `[Source Name | URL] → [finding] (confidence: [level])`. Every fact MUST include explicit source attribution. Provenance chain: `Search query → Result URL → Extracted data → Confidence level`. Persist structured findings with the canonical JSON schema in `references/reporting-bugbounty.md` §50, which also records freshness, identity linkage, source identity, and corroboration. For person investigations, use the Per-Person Report Structure (§41 in `references/people-investigation.md`).

### §2.3 Source Reliability Tiers
Six tiers (T1 Official/Government → T6 Anonymous/UGC). Apply the canonical thresholds in §2.1 after checking provenance, independence, and contradictions; tier quality informs those thresholds but never replaces them. Same publisher/database counts as one source. T5/T6 alone NEVER provide FIRM or CONFIRMED. Identity linkage is governed separately by `references/people-investigation.md` §33.

### §2.4 Severity Rubric
CRITICAL / HIGH / MEDIUM / LOW / INFO. Judge demonstrated impact, exploitability, exposure and evidence; never assign CRITICAL from a vendor match, stale breach count or interest score alone. See `references/reporting-bugbounty.md` §4.

### §2.5 OPSEC
Footprint minimization, detectability tagging (Low/Medium/High), stop/back-off behavior, validator discipline. See `references/reporting-bugbounty.md` §54 (Investigator OPSEC Enhancement — digital footprint minimization, infrastructure security, counter-surveillance, evidence chain protection, burnout prevention).

### §2.6 Investigation Modes
**Passive OSINT** (default): public metadata/archives, no target-specific active probe. **Authorized assessment**: only §1-approved active actions. **Investigative Mode**: low-rate, identity-separated, evidence-first. Parallelize only independent calls that respect source limits.

---

## 3. Methodology Index

| # | Section | Description | Reference File |
|---|---|---|---|
| 7 | Recon Pipeline (5 Stages) | Seed Discovery → Asset Expansion → Enrichment → Exposure Analysis → Reporting | `references/recon-pipeline.md` |
| 8 | Asset Graph Discipline | 38 asset types, 25 edge types, typed model with provenance | `references/recon-pipeline.md` |
| 9 | Identity Fabric Mapping | SSO/IdP fingerprinting, RDAP, browser fingerprinting | `references/identity-api-cloud.md` |
| 10 | API and Auth-Map Discovery | Swagger/OpenAPI, GraphQL introspection, endpoint classification | `references/identity-api-cloud.md` |
| 11 | JavaScript Deep Analysis | Bundler paths, sourcemap detection, secret-pattern catalog scan | `references/identity-api-cloud.md` |
| 12 | Mobile Attack Surface | Android/iOS/React Native/Flutter detection | `references/identity-api-cloud.md` |
| 13 | Cloud Attack Surface | Bucket enumeration, 20 cloud-native service fingerprints, K8s | `references/identity-api-cloud.md` |
| 14 | Breach and Leak Intelligence | HudsonRock, HIBP, DeHashed, IntelX, 10 sources | `references/breach-waf-vuln.md` |
| 15 | WAF/CDN Bypass | 8 origin-discovery techniques, confidence levels | `references/breach-waf-vuln.md` |
| 16 | Vulnerability Prioritization | CISA KEV +50, EPSS +30, P0-P3 tiers | `references/breach-waf-vuln.md` |
| 17 | Email and Phone | Harvesting, security audit, phone intel, header forensics | `references/email-phone.md` |
| 18 | People and Social Media | Username enumeration (640+ sites), SOCMINT deep analysis, face search | `references/people-investigation.md` |
| — | Personality Profiling | MBTI/Big-Five markers, writing-style quantification, confidence by data-point count, ethics gate | `references/psychoprofile.md` |
| — | Strategic Assessment | 4-layer stakeholder scan, n×n interaction matrix, scenario projections, fact-class discipline | `references/strategic-assessment.md` |
| 19 | GEOINT | AI geolocation, EXIF, shadow analysis, chronolocation, satellite | `references/geoint-forensics.md` |
| 20 | Image/Video Forensics | Reverse image (10+ engines), ELA, synthetic media, C2PA | `references/geoint-forensics.md` |
| 21 | Cryptocurrency | Multi-chain, DeFi, mixer tracing, exchange profiling | `references/crypto-threat-darkweb.md` |
| 22 | Threat Actor | 7-step workflow, attribution, 20+ country pivots | `references/crypto-threat-darkweb.md` |
| 23 | Dark Web + Telegram | Tor discovery, Telegram OSINT toolkit, Discord | `references/crypto-threat-darkweb.md` |
| 24 | Phishing Infrastructure | Feasibility shortlist, SPF/DMARC matrix, pretext templates | `references/phishing-advanced.md` |
| 58 | Acoustic GEOINT | Doppler-curve geolocation from audio | `references/geoint-forensics.md` |
| 59 | Git History Identity | Commit emails, noreply IDs, pickaxe | `references/people-investigation.md` |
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

Person flow: `references/people-investigation.md` §40.1–40.3 → five phases §40 → Final Gate §40.5 → report §41. Budgets: Quick 8 searches+2 reads, Standard 18+7, Deep 35+15, including final verification; §40.2 applies to every investigation type.

---

## 5. Quality & Anti-Hallucination Protocols

| Protocol | Purpose | Reference |
|---|---|---|
| §42 Contradiction Resolution | Tier-based rules for conflicting sources | `references/investigation-protocols.md` §42 |
| §43 Result Quality Gate | Signal scoring (0-100), cross-referencing, batch assessment | `references/investigation-protocols.md` §43 |
| §44 URL Validation Gate | No fabricated URLs; visit-before-cite | `references/investigation-protocols.md` §44 |
| §45 Source Freshness | Freshness classification; currentness separate from confidence | `references/investigation-protocols.md` §45 |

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

Load only what the current step needs; §3 owns numbered sections. Load these files by purpose:

| File | Load when |
|---|---|
| `references/sources.md` | You need a live source, its access tier or a signup URL |
| `references/regex-catalog.md` | You scan code or config for secrets, tokens and endpoints |
| `references/validators.md` | Read-only credential validation under §1 |
| `references/wordlists.md` | You brute-force paths, buckets or vendor fingerprints |
| `references/reporting-bugbounty.md` | Report writing, bug bounty workflow, tool catalog, evidence chain, OPSEC, skill maintenance |
| `references/investigation-protocols.md` | Quality gates, URL validation, freshness, adversarial and multi-agent protocols |

---

## Examples

- "Who is behind this domain?" → `references/recon-pipeline.md` §7–8, then `references/identity-api-cloud.md` §9, then `references/people-investigation.md` §18 and §40–41.
- "Is this photo from last week's protest?" → `references/geoint-forensics.md` §19: EXIF, shadow analysis, chronolocation.
- "Did my key leak?" → `references/breach-waf-vuln.md` §14 breach intel, then `references/identity-api-cloud.md` §11 secret-pattern scan, then read-only validation via `references/validators.md`.

## Troubleshooting

- A source returns nothing: apply the §51 anti-block chain and run `scripts/check_sources.sh` before retrying.
- Two sources disagree: apply §42 contradiction resolution before reporting either.
- A URL looks fabricated: §44 gate, visit before citing.
- Full runbook: `references/investigation-protocols.md` §55–57. Self-test prompts: `references/reporting-bugbounty.md` §32.

---

## Changelog

### v2.7.0 — Verified OSINT method integration
Gap-driven query planning, GEOINT coverage and measurement, chronolocation, reverse-image derivatives, and analytics-identifier leads. Details: `references/reporting-bugbounty.md` §53.

### v2.6.0 — Gap coverage
Details: `references/reporting-bugbounty.md` §53.

### v2.5.1 — Agent Skills compliance
Frontmatter lint.

### v2.5.0 — Acoustic GEOINT
§58–59 and Git History Identity.

### v2.4.0 — Cross-Skill Integration & Testing
Details: `references/reporting-bugbounty.md` §53.
