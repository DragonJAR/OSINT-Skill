# Investigation Protocols Reference

> **Part of:** OSINT Skill v2.6.0 by Jaime Restrepo — DragonJAR
> **Canonical location:** `references/investigation-protocols.md`

---

## §42. Contradiction Resolution Protocol

When two or more sources of similar reliability provide conflicting information, follow this protocol instead of silently choosing one:

### §42.1 Detection
A contradiction exists when:
- Source A claims X and Source B claims NOT-X (or a different value for the same attribute)
- Both sources are from the same reliability tier (T1-T2, T3, T4), OR the lower-tier source is more recent
- The contradiction cannot be resolved by entity disambiguation (e.g., different people with the same name)

### §42.2 Resolution Rules
| Scenario | Resolution |
|---|---|
| T1 vs T2+ conflict | T1 wins, unless T1 source is >3 years older. Flag the T2+ data as "unconfirmed alternative" |
| Same-tier, different dates | Most recent source wins. Flag older data as "superseded by newer source" |
| Same-tier, same date | Report BOTH with a "CONTRADICCIÓN" flag. Let the human investigator decide |
| T3 vs T4 conflict | T3 wins by default. If T4 has specific counterevidence, flag for manual review |
| Quantitative vs qualitative | Quantitative data (numbers, dates, URLs) takes precedence over qualitative descriptions |

### §42.3 Reporting Format
When a contradiction is found, include in the report:
```
⚠️ CONTRADICTION DETECTED (render in the user's language)
  Attribute: [conflicting field, e.g., "current employer"]
  Source A: [value] → [URL] (Tier: [X], date: [date])
  Source B: [value] → [URL] (Tier: [Y], date: [date])
  Resolution: [what was chosen and why]
  Confidence: DOWNGRADED to [level] due to contradiction
```

### §42.4 Common Contradiction Patterns
1. **Employer mismatch**: LinkedIn says Company A, GitHub says Company B, personal website says Company C → Check dates. Each may be valid for a different time period.
2. **Location mismatch**: Profile says City A, IP geolocation says City B → Person may have relocated, or VPN/proxy detected.
3. **Name spelling**: Different sources spell the name differently → Use the spelling from the most official source (T1 > T2 > T3).
4. **Domain ownership**: RDAP says Owner A, website says Owner B → Domain may have been transferred. Check RDAP dates vs website content dates.

---

## §43. Result Quality Gate

Before incorporating any search result into findings, evaluate its quality using the Signal Quality Scoring system. Low-quality results waste downstream processing and can introduce false positives.

### §43.0 Signal Quality Scoring

Every search result receives a quality score (0-100) BEFORE being incorporated into findings. Results scoring below 40 are DISCARDED. Results scoring 40-59 require corroboration. Results scoring 60+ are processed normally.

| Criterion | Points | Scoring Guide |
|---|---|---|
| **Relevance** (0-25) | 25=directly addresses target, 15=tangentially related, 5=loosely related, 0=unrelated | Does the result contain data about the specific target? |
| **Specificity** (0-25) | 25=exact data (URL, name, number), 15=partial data, 5=vague description, 0=no usable data | Can concrete findings be extracted? |
| **Freshness** (0-20) | 20=<1 year, 15=1-2 years, 10=2-3 years, 5=>3 years, 0=unknown date | When was the data published/captured? |
| **Accessibility** (0-15) | 15=URL reachable with full content, 10=reachable but partial, 5=requires login, 0=404/403 | Can the data actually be extracted? |
| **Authority** (0-15) | 15=official/government source, 10=recognized platform, 5=aggregator/blog, 0=unknown source | How trustworthy is the source? |

**Score thresholds:** see §43.2 (canonical table — do not duplicate here).

**Cross-Referencing Engine (automatic):** When a finding scores 60+, automatically search for 2 corroborating sources before reporting. Use the finding's key data (name, email, phone, domain) as query terms across different engines. If corroboration found → upgrade confidence. If not found → maintain current confidence and note 'single-source finding'.

### §43.1 Quality Criteria (per search result)
| Criterion | Pass | Fail |
|---|---|---|
| **Relevance** | Result directly addresses the query target | Result is tangentially related or about a different entity |
| **Specificity** | Contains concrete data (names, URLs, dates, numbers) | Contains only vague descriptions or summaries |
| **Freshness** | Date known, classified FRESH / CURRENT / STALE per §45.1 (≤5 y), OR historical record with clear timestamp | Date unknown, OR > 5 years without timestamp |
| **Accessibility** | URL is reachable and contains the claimed content | URL returns 404/403 or content differs from search snippet |
| **Authority** | Source is from an official or recognized platform | Source is from an unknown blog, UGC, or unverified aggregator |

### §43.2 Scoring Thresholds & Actions

| Score Range | Classification | Required Action |
|---|---|---|
| 80-100 | HIGH SIGNAL | Process immediately, prioritize for enrichment |
| 60-79 | GOOD SIGNAL | Normal processing |
| 40-59 | LOW SIGNAL | Process only if corroborated by another result scoring 60+ |
| 0-39 | NOISE | Discard immediately, do not cite |

### §43.3 Batch Quality Assessment
After each query batch completes:
1. Count results by quality score range
2. If > 50% of results scored < 40 → STOP and refine query strategy (wrong context terms, ambiguous target, etc.)
3. If 0 results scored > 39 → Circuit breaker triggers, reassess investigation direction

---

## §44. URL Validation Gate

The most dangerous AI hallucination in OSINT is fabricating URLs that were never visited. This gate prevents it.

### §44.1 Mandatory Rule
**A URL may be cited as a source ONLY IF it appears in one of these logs:**
1. `web_scrape` call history (URL was passed to the agent's page scraper and content was returned)
2. `web_search` result list (URL appeared as a search result with snippet)
3. Direct API response (URL was returned by an API call via `http_request`, e.g., crt.sh, RDAP)
4. Extended capability response (URL returned by MCP tool, e.g., Shodan, VirusTotal)

### §44.2 URL Citation Audit Trail
For every URL cited in a report, maintain:
```
URL: [exact URL cited]
First seen: [web_search result / web_scrape call / API response]
Visit timestamp: [UTC ISO 8601]
Content extracted: [first 100 chars of relevant content from the page]
Hash of extraction: [for reproducibility]
```

### §44.3 Prohibited URL Patterns
NEVER cite these types of URLs unless explicitly visited:
- URLs constructed from patterns (e.g., `linkedin.com/in/{username}` where {username} was guessed but the URL was never loaded)
- URLs from training data memory (e.g., `github.com/someorg/somerepo` that the AI "remembers" but did not visit)
- URLs that appear plausible but were never verified (e.g., `company.com/team` that was assumed to exist)
- Redirected URLs where the final destination was not verified

### §44.4 Stale URL Handling
If a URL that was previously valid now returns 404/403:
1. Try `archive.today` and Wayback Machine for cached version
2. If cached version found, cite the archive URL instead with note: "original URL now returns [status]; archived version accessed on [date]"
3. If no cache exists, flag the finding as STALE and consider downgrading confidence

### §44.5 Source Content Verification

The URL Validation Gate (§44.1) ensures URLs were visited. This extension ensures the VISITED URL actually contains the CLAIMED DATA.

**Rule**: For every finding, the agent must verify that:
1. The source URL was visited (§44.1)
2. The source URL contains the SPECIFIC data claimed
3. The data is in the EXACT context claimed

**Verification method**: After `web_scrape` returns content, the agent must:
- Search the returned content for the specific data point (name, number, URL, etc.)
- If the data point is NOT in the returned content → finding is INVALID, discard it
- If the data point IS in the content but in different context → flag as CONTEXT MISMATCH, downgrade confidence

**Common hallucination patterns to catch:**
- Source says "John Smith, CTO" but agent reports "John Smith, CEO"
- Source shows "10 employees" but agent reports "100 employees"
- Source shows company A but agent attributes to company B
- Google SERP snippet shows partial data and agent "fills in" the rest from training data

---

## §45. Source Freshness Automation

Automated handling of source age to prevent reporting outdated intelligence as current.

### §45.1 Freshness Classification
| Age | Classification | Default Action |
|---|---|---|
| < 6 months | FRESH | No action needed; full confidence allowed |
| 6 months - 2 years | CURRENT | Note date in finding; no automatic downgrade |
| 2 - 5 years | STALE | Apply -1 confidence level (CONFIRMED → FIRM, FIRM → TENTATIVE); note "source is [age] old" |
| > 5 years | HISTORICAL | Cap at TENTATIVE; note "source is historical, current status may differ" |
| Date unknown | UNKNOWN | Cap at TENTATIVE; attempt to determine date from content clues |

### §45.2 Corroboration Override
A STALE or HISTORICAL source can retain its original confidence IF:
- A more recent source (< 2 years) independently corroborates the finding
- The finding is a durable fact unlikely to change (e.g., university graduation, historical employment)
- The source is from T1 tier (official/government records)

### §45.3 Freshness in Automated Workflows
When the AI agent processes search results:
1. Extract publication/capture date from each result
2. Classify freshness per the table above
3. Apply confidence adjustments automatically
4. Prioritize FRESH and CURRENT sources for deepening
5. Flag STALE and HISTORICAL sources for human review if they are the only source for a finding

### §45.4 Temporal Context Preservation
When reporting findings, always include temporal context (render labels in the user's language, per the Language Adaptation Rule in SKILL.md):
```
Data: [value] | Source: [URL] (published: [date]) | Freshness: [FRESH/CURRENT/STALE/HISTORICAL/UNKNOWN] | Note: [explanation if STALE]
```

### §45.5 Temporal Hallucination Guard

AI agents frequently hallucinate temporal relationships — presenting historical data as current. This is the second most dangerous hallucination vector after URL fabrication.

**Mandatory temporal annotation rules:**
1. Every finding MUST include a temporal qualifier: `[as of YYYY-MM-DD]`, `[confirmed current]`, or `[historical — status may differ]`
2. When presenting findings, use past-tense for historical data:
   - WRONG: "The company uses AWS" (source from 2022)
   - RIGHT: "The company used AWS as of 2022 (source: [URL], not verified since)"
3. Dynamic data (employees, revenue, tech stack, IP addresses, phone carrier) MUST be flagged:
   - "NOTE: Source is from [date]. Current status may differ."
4. When combining sources of different ages, ALWAYS use the most recent source as authoritative (exception: older T1 sources may override newer T4 sources for factual claims)
5. Profile data from social media has implicit expiry: employment status >2 years old without recent update = TENTATIVE

---

## §46. Adversarial Target Detection Protocol

### §46.1 Adversarial Signals

| Signal | Description | Severity |
|---|---|---|
| Inconsistent digital presence | Claims X on LinkedIn, Y on Twitter, Z on GitHub with no common thread | HIGH |
| Burner accounts | Created <6 months, minimal activity, generic content | HIGH |
| Coordinated network | Multiple profiles referencing each other with no external corroboration | HIGH |
| Honey profile | Too-clean data, no social trail, no historical records | MEDIUM |
| Forged metadata | EXIF stripped/manipulated; timestamps don't match claimed locations | MEDIUM |
| Planted leads | Fake commit histories; backdated blog posts | HIGH |
| Entity theft | Real person's identity (photos, credentials) on fake profiles | CRITICAL |
| Domain manipulation | Rapidly changing RDAP; newly registered impersonation domains | MEDIUM |

### 46.2 Investigation Adjustments (2+ adversarial signals detected)

- Upgrade confidence requirements: 3+ independent sources minimum for FIRM
- Activate temporal analysis: plot ALL events on timeline, check for impossible sequences
- Cross-validate photos: reverse image search ALL profile pictures
- Verify account ages: check creation dates on Twitter, GitHub, LinkedIn
- FLAG: "ADVERSARIAL INDICATORS DETECTED — findings may be unreliable"

### 46.3 Anti-Deception Techniques

- Reverse image ALL profile photos (PimEyes, FaceCheck.id, Yandex Images)
- Check account creation dates vs claimed history
- Verify domain registration dates against claimed company founding
- Plot commit/activity timelines — look for batch-creation patterns
- Cross-check breach data: a pre-2020 breach appearance supports authenticity; absence is inconclusive (many real people have no breach exposure)
- Verify academic credentials against university databases (not just LinkedIn)

---

## §47. Privacy Law Awareness Framework

NOT legal advice — awareness only. Assess target jurisdiction before person investigations.

### §47.1 Jurisdiction Quick Reference

| Region | Key Law | Key Restriction | OSINT Impact |
|---|---|---|---|
| EU/EEA | GDPR | Processing personal data requires legal basis | Public data OK; automated profiling restricted |
| Brazil | LGPD | Similar to GDPR | Public data OK; breach data restricted |
| California | CCPA/CPRA | Consumer data rights | Business data OK; personal data limited |
| UK | UK GDPR | Post-Brexit GDPR | Same as EU GDPR |
| Argentina | PDPA | Data protection | Similar to GDPR |
| Japan | APPI | Personal information protection | Public data OK; cross-border transfer restricted |
| South Korea | PIPA | Strong consent requirements | Stricter than GDPR for identifiers |
| Australia | Privacy Act 1988 | APPs | Public data generally OK |

### 47.2 Agent Rules

1. NEVER store/process sensitive PII (SSN, passport, health records) in findings
2. NEVER recommend actions violating local privacy laws
3. FLAG GDPR/LGPD jurisdiction targets — note in report
4. USE publicly available data only — no private/restricted profile scraping
5. REDACT credentials to last 4 chars in all reports
6. DOCUMENT legal basis for data collection
7. OFFER privacy assessment before person investigations in regulated jurisdictions

---

## §48. Multi-Target Investigation Protocol

### 48.1 When to Use

- "Company X and its leadership team"
- Threat group investigation (multiple actors, shared infra)
- Supply chain (multiple related companies)
- M&A due diligence (target + subsidiaries + key personnel)

### 48.2 Protocol

1. **Entity Extraction** — Parse request → extract all named entities
2. **Entity Graph** — Create initial graph with known relationships
3. **Priority Ordering** — Corporate first → key persons → infrastructure
4. **Parallel Candidate Phase** — Broad Passive Collection for ALL entities simultaneously
5. **Correlation Phase** — Cross-link: shared domains, phones, email patterns, temporal proximity
6. **Recursive Deepening** — New entities → add to graph. Max depth: 2. Circuit breaker: stop at 10 entities or yield drop
7. **Merge** — ONE consolidated report with per-entity sections + "Relationship Map". Cross-contamination ban (§0.4 rule 8) applies rigorously.

---

## §49. Machine-Readable Output (JSON Schema)

> **DRY Note:** For the complete investigation result schema with staleness tracking, blocked sources, and the investigation resume protocol, see §50 (Result Persistence Layer) in `references/reporting-bugbounty.md`.

When structured data is requested or for integration with downstream tools:

```json
{
  "investigation": {
    "id": "uuid-v4",
    "type": "person_investigation|org_recon|domain_intel|email_phone|...",
    "target": "string",
    "mode": "investigative|recon",
    "started_at": "ISO8601",
    "completed_at": "ISO8601",
    "agent_capabilities": {"web_search": true, "web_scrape": true, "...": "..."},
    "query_budget": {"used": 25, "total": 25}
  },
  "findings": [
    {
      "id": "finding-uuid",
      "asset_key": "sub:api.example.com|person:John+Doe|phone:+1234...",
      "category": "SECRET_LEAK|SOCIAL_ACCOUNT|CREDENTIAL|...",
      "confidence": "tentative|firm|confirmed",
      "severity": "info|low|medium|high|critical",
      "source_tier": "T1|T2|T3|T4|T5|T6",
      "data": {"key": "value"},
      "evidence": {"url": "https://...", "visited": true, "timestamp": "ISO8601"},
      "source_provenance": ["query → result URL → extracted data"],
      "cross_references": ["finding-id-2"],
      "stale": false,
      "staleness_notes": null
    }
  ],
  "false_positives_discarded": [{"description": "string", "url": "source URL", "reason": "name_collision|wrong_location|outdated|irrelevant|blocked"}],
  "blocked_sources": [{"domain": "example.com", "block_type": "CLOUDFLARE|403|429|503|JS_CHALLENGE", "attempts": 2, "fallback_used": "Google cache dork"}],
  "investigation_notes": [],
  "next_steps": []
}
```

---

## §51. Anti-Block & Source Resilience Protocol

### 51.1 Block Detection

Check on every `web_scrape`/`http_request` response. See `references/regex-catalog.md` (Anti-Bot Patterns section).

| Check | Block Indicator |
|---|---|
| HTTP status | 403, 429, 503, 504 |
| Cloudflare | `cf-ray` header, "Just a moment", "Checking your browser" |
| CAPTCHA | "Verify you are human", reCAPTCHA, hCaptcha |
| WAF | "Access Denied", "Request Blocked" |
| JS Challenge | "Enable JavaScript", "Browser check" |
| Rate limit | `retry-after`, `x-ratelimit-remaining` |
| Empty response | Body <100 bytes with error status |

### 51.2 Fallback Chain

```
BLOCK DETECTED on [SOURCE]
STEP 1 — Retry once (wait min_interval from rate table)
STEP 2 — Google Cache / SERP extraction: site:[domain] "[data]"
STEP 3 — Alternative source rotation (see matrix below)
STEP 4 — Archive: archive.today or Wayback Machine
STEP 5 — Mark BLOCKED, continue with remaining plan
```

### 51.3 Source Fallback Matrix

**Source-removed fallback (federal data 2025–26 removals):** dataset gone from its origin → rescue mirrors first (LIL Data.gov archive, Data Rescue Project, End of Term Web Archive, RestoredCDC) → Wayback → re-derive from an upstream aggregator. Check that a dataset still EXISTS before citing it — a dead link in a deliverable is the same class of error as a wrong number.

| Primary | Fallback 1 | Fallback 2 | Fallback 3 |
|---|---|---|---|
| TrueCaller | Google dork snippets | NumLookup | Sync.me |
| crt.sh | Google dork `site:crt.sh` | Google cache | SecurityTrails cert |
| Shodan InternetDB | FOFA | ZoomEye | CriminalIP |
| RDAP | whois.com via web_scrape | iana.org | Registrar WHOIS |
| HudsonRock | web_scrape on page | Google dork | Skip |
| VirusTotal | OTX | URLhaus | MalwareBazaar |
| DNSDumpster | RDAP | SecurityTrails DNS | Google dork |
| LinkedIn | Google SERP snippets | Public directory | Third-party aggregators |
| HIBP API | web_scrape on page | web_search dork | Skip |

### 51.4 Per-Source Rate Limit Budget

| Source | Max Requests | Min Interval | On 429/503 | On CAPTCHA/403 |
|---|---|---|---|---|
| Google/Bing Search | 15/batch | 3s | Back off 2s→4s→8s→skip | Switch dork strategy |
| crt.sh | 5/investigation | 10s | Wait 30s, retry once | Google cached dork |
| Shodan InternetDB | 20 IPs | 1s | Exponential backoff | FOFA/ZoomEye |
| RDAP | 10 domains | 2s | Wait 10s, retry | whois.com scrape |
| HudsonRock | 3/sec | 0.4s | Wait 5s, retry | Skip |
| HIBP | 1.5/sec | 0.7s | Wait 10s, retry | Skip |
| GitHub Search | 10 queries | 5s | Wait 60s | `site:github.com` dork |
| archive.today | 3 captures | 30s | Wait 60s | Wayback Machine |
| web_scrape (any) | 5 concurrent | 2s/domain | Exponential backoff | Mark domain BLOCKED |
| Wayback CDX | 10 queries | 1s | Wait 30s | Google cache |
| VirusTotal | 4/min | 15s | Wait 60s | Skip |

**Universal rules:** First request: observe response time; if >3s add 2s delay. Per-domain max 10 requests/60s. 3 consecutive zero-results to any source → BLOCKED. Never retry blocked source more than once per phase.

### 51.5 Source Health Registry

Track during investigation: response time, success rate, block type. 3 failures across investigation → BLOCKED for remainder. 3+ consecutive slow responses (>5s) → DEGRADED. Include in investigation report notes.

### 51.6 Cache & Archive Aggressive Strategy

Before declaring "no data found": archive.today → Wayback Machine → SERP intermediaries (`"[target] site:[blocked-domain]"`, Bing results). Google `cache:` and Bing cache links were retired (2024) — see §51.2. Apply Source Freshness rules (§45) to archived data.

---

## §52. Multi-Agent Collaboration Protocol

### 52.1 When to Use

Multiple AI agents on same investigation. Advanced — most investigations use single agent.

**Triggers:** >50 queries across multiple types, real-time monitoring + analysis, cross-validation.

### 52.2 State Sharing

1. **Shared format:** Result Persistence JSON schema (§50 in `references/reporting-bugbounty.md`)
2. **Partitioning:** Each agent owns specific types/phases — no overlap
3. **Merge:** Use Entity Resolution Graph (see `references/people-investigation.md`)
4. **Conflict:** Apply Contradiction Resolution (§42)
5. **Dedup:** Asset_key matching before merge

### 52.3 Task Partitioning

| Type | Agent 1 | Agent 2 |
|---|---|---|
| Full Org Recon | Domain/subdomain infra (§3, §7) | People/social (§1, §5) |
| Deep Person + Org | Person investigation (§1, §40) | Organization recon (§2) |
| Threat Actor | Infrastructure mapping (§7, §13) | Social/media (§5, §18) |
| Supply Chain | Package analysis (§35) | Domain + breach (§3, §14) |

### 52.4 Constraints

- Max 3 agents per investigation
- Each agent runs Steps 0.1–0.5 independently
- Merge only at Phase 4 (Reporting) — no intermediate sharing
- Disagreement → downgrade by one level + flag for human review

---

### §52.5 Execution Plans by Investigation Type

> **DRY Note:** Ready-to-execute query plans are NOT duplicated here. Use the canonical templates:
> - **Person investigations:** §40.6 (Pre-Built Query Template Library: Quick/Standard/Deep) and the Native-Only Playbooks in `references/people-investigation.md`
> - **All other investigation types:** the adaptive plan template and parallel-batch rules in SKILL.md Step 0.3
> - **Country-specific pivots:** §40.6.5 (person-specific) and §22.3/§22.4 in `references/crypto-threat-darkweb.md` (corporate/general)
> - **Sub-investigation spawning triggers, budgets, and constraints:** SKILL.md Step 0.3 (canonical table)
> - **Per-source rate limits:** §51.4 below

---

## §55. Skill Troubleshooting

Problem-first reference for failed or degraded investigations. Diagnose by symptom, not by tool.

### "No results found" for a target that clearly has a footprint
- **Cause:** queries too narrow, wrong language for the target, or the search cache is suppressing near-duplicates too aggressively.
- **Solution:** (1) Re-run with target-language templates (`references/wordlists.md`, Smart Query Generator). (2) Check the cache log for premature normalization — `site:` variants must NOT collapse distinct engines. (3) Broaden Phase 1 before deepening: one anchor at a time (name OR domain OR email — never all three ANDed).

### Registry reports MISSING web_search
- **Cause:** the runtime exposes browsing only as a browser tool, not a callable search.
- **Solution:** declare the gap, then fall back to LEVEL 3 (Step 0.0.D): locate public search UIs, extract via web_scrape. If web_scrape is also missing, stop — per the Gap Handling rules, OSINT is not possible; tell the user exactly what to enable.

### Sources return 403 / CAPTCHA / consent walls
- **Cause:** anti-bot or regional blocking (see §51).
- **Solution:** run the block-detection patterns (`references/regex-catalog.md`, Anti-Bot section) on the scraped page; switch to the source's fallback in `references/sources.md`; rotate to Tier 1 equivalents; never hammer a blocked source (rate limits, §51.4). Treat 401/403/429/CAPTCHA/login-walls as a **stop signal**, not a challenge — the documented escalation order is: slow down + identify → official API/RSS/export → documented authorization → stop. Stealth plugins, fingerprint spoofing, proxy rotation, and CAPTCHA solvers are prohibited.

### Agent skipped Step 0.0 and started searching immediately
- **Cause:** the user's message looked like a single simple lookup, so the router was treated as optional.
- **Solution:** re-issue with an explicit instruction: "Follow OSINT-Skill Step 0 exactly — output the Agent Capability Registry first." If it recurs, phrase the user prompt as "Use the OSINT-Skill to investigate X" (explicit skill naming raises trigger reliability).

### Findings contradict each other / confidence looks inflated
- **Cause:** single-source assertions, T5/T6-only support, or circular reporting.
- **Solution:** apply §42 (contradiction resolution) and §33.2 downgrade rules; any T5/T6-only claim stays TENTATIVE; re-derive provenance chains (§2.2). Run the circular-reporting check: order the publication dates of every corroborating source; if one predates the rest and the others share phrasing (or a copied typo), you have ONE source wearing N hats.

### secret_scan.py returns nothing on a file full of secrets
- **Cause:** encoding not UTF-8, file >10 MB (skipped), or secrets only match context-conditional catalog patterns that are catalog-only by design.
- **Solution:** check stderr for `skipped` warnings; re-run per file; consult the catalog for the contextual variants the scanner intentionally omits.

### Skill loads but output ignores the §2.2 citation format
- **Cause:** instructions buried — the model read the router but not the framework.
- **Solution:** re-prompt citing the section numbers explicitly ("Apply Step 0.4 rule 7 and §2.2"). Persistent cases: file a bug report with the transcript excerpt.

---

## §56. Analytic Standards (ICD-203 Discipline)

Standards for converting collected facts into assessments without inflating certainty. Apply whenever the investigation produces conclusions, not just data.

### §56.1 Likelihood Bands (estimative language)

Every analytic judgment carries a likelihood from a fixed ladder — never invented percentages:

| Band | Phrase | Probability |
|---|---|---|
| Almost no chance | remote | ~5% |
| Very unlikely | highly unlikely | ~10% |
| Unlikely | unlikely (probably not) | ~20% |
| Roughly even chance | even odds | ~45–55% |
| Likely | likely, probably | ~70% |
| Very likely | highly likely, almost certain | ~85% |
| Almost certain(ly) | near certainty | ~95% |

Rules: (1) never express 0% or 100% certainty from open sources; (2) probability (what happened) is graded separately from confidence (why we think so); (3) the word "possible" is banned from conclusions — everything is possible; the ladder exists to force discrimination.

### §56.2 Claim Taxonomy in Reporting

Tag every claim in the deliverable:
- **Observation** — what a source lists/shows: "the domain was registered 2024-03-01."
- **Inference** — what it indicates: "the registration timing suggests a campaign launch."
- **Assessment** — our analytic judgment: "we assess the actor is testing infrastructure."
"A appears to be X" is inference masquerading as observation — tag it honestly.

### §56.3 Analysis of Competing Hypotheses (ACH)

1. List all plausible hypotheses, including **deception** ("the evidence was planted to mislead").
2. Build a matrix: evidence rows × hypothesis columns; mark consistent/inconsistent.
3. The winner is the hypothesis with the FEWEST inconsistencies — not the most confirmations.
4. Evidence consistent with every hypothesis has zero diagnostic value; discard it from the decision.
5. Report the runner-up and what evidence would resurrect it.

### §56.4 Deliverability Gate (5W1H)

Before delivering: Who / What / When / Where / Why / How — each answered or explicitly marked not-found. Why and How are the most-missing; an investigation that answers only Who/What/When is a data dump, not intelligence.

### §56.5 Counter-Evidence Protocol

For each key finding: formulate the opposing hypothesis, search for evidence that supports it, and document the search. If nothing credible is found, confidence may be upgraded — the upgrade is justified by the failed disconfirmation, not by repetition of the original sources.

### §56.6 Independence Test

Before counting a second source as corroboration: **would source B still exist if source A were deleted?** If both trace to one press release, one wire feed, one broker file, or one WhatsMyName rule firing in two tools, they are ONE source. The rule-of-three requires three sources that pass this test, not three URLs.

**Identity-linkage strength ladder (per evidence class):**

| Evidence | Linkage strength |
|---|---|
| Exact username match across platforms (distinctive handle) | High |
| Same email in breach data + platform registration | High |
| Similar username + shared metadata (bio fragments, linked photos) | Medium |
| Co-occurring infrastructure (same IP/host at same time) | Medium |
| Temporal correlation of account creation | Low–Medium |
| Generic username (`admin`, `test`, `john123`) | Excluded from linkage entirely |

Any linkage above FIRM requires ≥2 independent sources from different classes in this table; manually spot-check 10–20% of bulk correlations before trusting an automated merge.

### §56.7 Anti-Patterns

- **Source laundering:** "multiple sources say X" when all cite one origin. Trace citations to the primary; cite only the primary plus independent confirmations.
- **Currency confusion:** treating old data as current. Every source gets an access date at citation time; §45's decay table governs when it expires.
- **Pivot drift:** a chain of five 90%-confident pivots compounds to ~59% — worse than a coin flip. Re-anchor from a primary source after any chain longer than three hops.

### §56.8 Per-Datatype Decay Table

| Claim type | Usable window |
|---|---|
| Stock price / short-lived market data | 1 month |
| EPS estimates, quarterly financials | 3 months |
| Tech stack / roadmap | 6 months |
| Ownership, corporate structure | 12 months |
| Legal status, litigation | 12 months |
| Biographical facts | Rarely expires (re-verify on use) |

Inline tag at recording time: `(src: primary|secondary, n: N, conf: high|med|low, date: YYYY-QN)`.

### §56.9 Investigation Framing (pre-collection)

Rewrite "investigate X" into: subject + decision the user will make + settling condition. Write the negative ("what result would mean NO") before searching — a question with no possible negative answer is unfalsifiable and must be reframed. Grade every source on the Admiralty two-axis model (reliability A–F of the source *you touched*, credibility 1–5 of the specific information), recorded as e.g. `B2`.

---

### §56.10 Base-Rate Discipline (match uniqueness)

Before elevating ANY identity match, estimate the expected number of false matches: `expected_matches ≈ population × P(all stated attributes)`. A match is evidence only if the expected-miss rate is low:

- "John Smith, Miami, fitness coach" on a 2B-user platform → thousands of expected matches → the match alone is TENTATIVE, regardless of profile quality.
- Every added discriminating attribute (exact DOB, rare surname, unique username, employer + tenure overlap) multiplies down the base rate.
- Escalation rule: if expected matches > 1, the finding CANNOT exceed TENTATIVE without a second, independent discriminator — apply §56.6 (independence test) and the §33 linkage gate.
- State the estimate in the report when identity rests on attribute combinations: "expected collusions at this specificity: ~N; discriminator added: X".

This is the quantitative complement to the §33 False-Positive framework: base-rate reasoning BEFORE collection prioritizes rare attributes; §33 verifies the match AFTER.

## §57. Advanced Collaboration Patterns

### §57.1 Swarm Recipe (bounded parallel fan-out)

For large person/domain investigations with paid-actor budgets:

1. Coordinator plans only — never scrapes. Partition by platform, not by technique: (a) content/transcript platforms, (b) Facebook-deep, (c) social platforms, (d) regional/TikTok, (e) deep research.
2. Each sub-agent is pre-loaded with ALL known data (anchors, prior findings, dedup keys) and writes results to a per-task file (`task_<n>.jsonl`).
3. Budget caps: per-agent cost cap (e.g. $0.15) and total cap (e.g. $0.50) declared in the plan; agents abort at cap and report partials.
4. Stagger parallel launches (5–10 s) to avoid rate-limit stacking on shared egress IPs.
5. Merge step deduplicates cross-engine URLs grouped by platform before Phase 4 reporting.

### §57.2 Insight Rounds (analysis delegation)

When collection saturates, run cold-start analysis agents in rounds:
- **Round 1 — pattern discovery:** contradiction scan, structural anomalies, missing entities, hypothesis stress-test.
- **Round 2 — contradiction resolution:** produces second-order insights (why the contradiction exists).
- **Round 3 — strategic synthesis:** game-theoretic or structural reading.
Each insight carries: Observation → Pattern → Inference → Confidence → "what would change this". Rounds must escalate abstraction (event → mechanism → structure); three rounds at the same level is a failure. A Level-Up Check blocks reporting if the declared analysis depth was not reached.

### §57.3 Dossier Depth Score (completeness gate)

Weighted score for person-dossier deliverables:

| Dimension | Weight |
|---|---|
| Career / professional history | 0.20 |
| Identity verification | 0.15 |
| Psychoprofile (see `references/psychoprofile.md`) | 0.15 |
| Digital footprint | 0.15 |
| Network / associations | 0.10 |
| Contact surface | 0.10 |
| Legal / regulatory | 0.08 |
| Physical / location | 0.07 |

Gate: score ≥8/10 AND all mandatory coverage checks pass AND source diversity ≥3 independent source classes. Stopping criteria: hard cap of 3 completeness cycles; plateau detection (score delta <0.5 between cycles → stop). Diagnosis matrix: deep-but-narrow → widen entities; wide-but-shallow → deepen the top-3 dimensions; both-failed → re-plan Phase 1 anchors.

### §57.4 Evidence Gates for Special Content

- **Fabricated leak/breach claims:** ransomware groups and forum posters fabricate breaches for extortion. A claim is a LEAD until the data itself is verified against known records and timestamps. Never upgrade confidence on claim-frequency alone.
- **Audio deepfake verdicts:** require codec provenance (G.711/AMR mask artifacts) and minimum duration (>3 s); genuine VoIP speech can mimic deepfake artifacts — never report a verdict without both.
- **Screenshot evidence:** fabricated screenshots are built in browsers, not image editors — check layout, font rendering, and interface-version anachronisms (buttons that didn't exist on the claimed date).
- **Reverse-image negatives:** "no reverse-image hits" ≠ unique/original — the image may simply be uncatalogued. State coverage limits of each engine used.
- **Machine-proposed geolocation / identification (LLM vision, GeoSpy/Picarta-class):** AI output is a HYPOTHESIS — a plausible location with no evidence trail. Upgrade above TENTATIVE only after independent, human-verifiable corroboration (≥2 tier-1/2 clues matched through the §19 cascade or dated map imagery), and report tool+model+prompt version next to the claim. Bellingcat's Oct-2026 evaluation: large LLM gains, humans remain key (bellingcat.com/resources/2026/10/22/can-llms-supercharge-geolocations-our-tests-show-big-improvements-but-humans-remain-key/).
