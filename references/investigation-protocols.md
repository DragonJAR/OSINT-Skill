# Investigation Protocols Reference

## §42. Contradiction Resolution Protocol

When two or more sources of similar reliability provide conflicting information, follow this protocol instead of silently choosing one:

### §42.1 Detection
A contradiction exists when:
- Source A claims X and Source B claims NOT-X (or a different value for the same attribute)
- Both sources are from the same reliability tier (T1-T2, T3, T4), OR the lower-tier source is more recent
- The contradiction cannot be resolved by entity disambiguation (e.g., different people with the same name)

### §42.2 Resolution Rules
A source's tier or date informs review priority; neither automatically wins. Preserve both claims and their temporal context until direct evidence resolves the conflict.

| Scenario | Handling |
|---|---|
| T1 vs T2+ conflict | Record both; prefer neither automatically. Verify provenance, scope, and as-of dates; mark UNRESOLVED unless direct evidence settles it. |
| Same-tier, different dates | Determine whether the values describe different time periods. If yes, report a dated transition; if not, mark UNRESOLVED. |
| Same-tier, same date | Report both with an UNRESOLVED contradiction; identify what evidence would settle it. |
| T3 vs T4 conflict | Tier does not settle the claim. Inspect provenance/counterevidence and mark UNRESOLVED if the conflict remains. |
| Quantitative vs qualitative | Prefer neither automatically. Check whether they measure the same thing in the same period; numbers can be wrong or descriptions incomplete. |

**Resolved** requires a directly observed primary update, an authoritative correction, or evidence showing the claims concern different entities/time periods. Record the settling source and rationale. Never write "T1 wins" or "newest wins" without that evidence.

### §42.3 Reporting Format
When a contradiction is found, include in the report:
```
⚠️ CONTRADICTION DETECTED (render in the user's language)
  Attribute: [conflicting field, e.g., "current employer"]
  Source A: [value] → [URL] (Tier: [X], date: [date])
  Source B: [value] → [URL] (Tier: [Y], date: [date])
  Status: [UNRESOLVED | RESOLVED]
  Resolution evidence: [settling source/rationale, or "none yet"]
  Confidence: [level under §2.1/§2.3; do not force a winner]
  Settling evidence needed: [specific observation that would resolve it]
```

### §42.4 Common Contradiction Patterns
1. **Employer mismatch**: LinkedIn says Company A, GitHub says Company B, personal website says Company C → Check dates. Each may be valid for a different time period.
2. **Location mismatch**: Profile says City A, IP geolocation says City B → Person may have relocated, or VPN/proxy detected.
3. **Name spelling**: Different sources spell the name differently → record variants and provenance. Prefer a spelling only when a directly observed primary record for the same entity establishes it; otherwise preserve both.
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

**Cross-Referencing Engine (automatic):** when a material finding needs corroboration, search across independent publishers and evaluate the new evidence under `SKILL.md` §2.1/§2.3. A corroboration search never upgrades confidence by itself; record failed or blocked searches as coverage gaps.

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
**Discovery and verification are separate.** A URL found in a SERP is a lead; only a real scrape/read, authorized direct API response, or preserved source content from an authorized archive/third-party capture returning the claim in context verifies it. Any direct target request must first satisfy the active-mode gate in `SKILL.md` §1; archived or third-party evidence does not authorize new target traffic.

**A URL may support a verified finding ONLY IF one of these logs contains the returned content:**
1. `web_scrape`/page-read history authorized under §1 (the page returned content containing the claim in context)
2. Direct API response authorized under §1 when it contacts the target (`http_request`, e.g., a third-party CT/RDAP service)
3. Extended-capability response that includes preserved source content (e.g., an authorized MCP lookup or archive capture)

`web_search` results and SERP snippets are discovery only, even when a snippet repeats the claim. Cite a SERP observation as an unverified search result; do not present the underlying URL as content-verified until it is read.

### §44.2 URL Citation Audit Trail
For every URL cited in a report, maintain:
```
URL: [exact URL cited]
First seen: [web_search result — discovery only / web_scrape call / API response]
Content verification: [real read returned claimed content in context / not verified]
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

### §44.4 Unavailable URL Handling
If a URL that was previously valid now returns 404/403:
1. Try `archive.today` and Wayback Machine for a cached version.
2. If a cached version is found, cite the archive URL with the original status and archive access date.
3. Record the live URL as unavailable. Transport failure does not establish staleness or reduce confidence; keep the claim's prior confidence and classify currentness separately under §45. For dynamic claims, seek independent current verification before describing them as current. If none exists, report the last observed value with its as-of date and the access failure.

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

Automated handling of source age to prevent reporting outdated intelligence as current. **Freshness is not confidence:** an old source can support a durable fact, and a fresh source can be wrong.

### §45.1 Freshness Classification
| Age | Classification | Default Action |
|---|---|---|
| < 6 months | FRESH | Record date; no automatic confidence change |
| 6 months - 2 years | CURRENT | Note date; no automatic confidence change |
| 2 - 5 years | STALE | Re-verify before presenting a dynamic claim as current; durable facts keep their confidence |
| > 5 years | HISTORICAL | Report with as-of date; do not downgrade a durable fact solely for age |
| Date unknown | UNKNOWN | Record date unknown and attempt to establish it; do not downgrade solely for missing date |

### §45.2 Confidence Versus Currentness
- Grade each fact under SKILL.md §2.1/§2.3 using source count, independence, direct observation, provenance, and tier quality.
- Record freshness separately as FRESH/CURRENT/STALE/HISTORICAL/UNKNOWN.
- Durable facts (e.g., graduation, a dated historical role, a past registration) may retain CONFIRMED confidence even when historical.
- Dynamic facts (current employer, active service, current ownership, live infrastructure) require recent verification before being described as current. If not reverified, report the historical value and its as-of date, not a fabricated current status.
- A contradiction is handled under §42 as UNRESOLVED; source age or tier does not automatically resolve it.

### §45.3 Freshness in Automated Workflows
When the AI agent processes search results:
1. Extract publication/capture date and the date the claim describes.
2. Classify freshness per the table above.
3. Grade fact confidence separately under §2.1/§2.3.
4. Prioritize FRESH and CURRENT sources for dynamic claims and deepening.
5. Flag STALE/HISTORICAL/UNKNOWN dynamic claims for re-verification, not automatic confidence downgrade.

### §45.4 Temporal Context Preservation
When reporting findings, always include temporal context (render labels in the user's language, per the Language Adaptation Rule in SKILL.md):
```
Data: [value] | Source: [URL] (published: [date]) | As of: [date/period] | Freshness: [FRESH/CURRENT/STALE/HISTORICAL/UNKNOWN] | Confidence: [level per §2.1/§2.3] | Note: [currentness limitation]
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
4. When combining sources of different ages, preserve each claim's as-of date. Do not automatically prefer the newest or highest-tier source; determine whether they describe different periods and apply §42 to any unresolved conflict.
5. Social-media employment data more than 2 years old may describe a historical role. Re-verify before calling it current; age alone does not downgrade a durable biographical fact.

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

- When 2+ adversarial signals are detected, keep the canonical thresholds in `SKILL.md` §2.1/§2.3 and add an independence/provenance review. Do not claim an identity merge or upgrade confidence without that review; contradictory evidence remains unresolved under §42.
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
4. **Candidate Phase** — Broad passive collection within the concurrency, query-budget, and per-source rate limits in `SKILL.md` Step 0.3; never exceed the two-sub-agent cap
5. **Correlation Phase** — Cross-link: shared domains, phones, email patterns, temporal proximity
6. **Recursive Deepening** — New entities → add to graph. Max depth: 2. Circuit breaker: stop at 10 entities or yield drop
7. **Merge** — ONE consolidated report with per-entity sections + "Relationship Map". The cross-contamination ban (Step 0.4 rule 8 in `SKILL.md`) applies rigorously.

---

## §49. Machine-Readable Output (JSON Schema)

> **DRY Note:** §50 in `references/reporting-bugbounty.md` is the sole canonical JSON schema. Do not persist a second finding schema here.

When structured data is requested or for integration with downstream tools, emit the §50 schema unchanged:

- `meta` carries investigation type, target, mode, timestamps, capabilities, degraded mode, query log, completed batches, blocked sources, and circuit-breaker state.
- Each `findings[]` record carries the §50 confidence, freshness, `as_of`, identity-linkage, source provenance, independence, root-cause, and corroboration fields.
- `false_positives_discarded`, `blocked_sources`, `investigation_notes`, and `next_steps` retain their §50 shapes.

This section is a routing contract, not an alternative schema. Validate generated JSON against §50 before delivery.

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
STEP 2 — SERP discovery: `site:[domain] "[data]"` (record snippet as unverified lead only)
STEP 3 — Alternative authorized source (see matrix below)
STEP 4 — Archive: archive.today or Wayback Machine
STEP 5 — Mark BLOCKED and continue with the remaining plan; stop if no authorized alternative exists
```

### 51.3 Source Fallback Matrix

**Source-removed fallback (federal data 2025–26 removals):** dataset gone from its origin → rescue mirrors first (LIL Data.gov archive, Data Rescue Project, End of Term Web Archive, RestoredCDC) → Wayback → re-derive from an upstream aggregator. Check that a dataset still EXISTS before citing it — a dead link in a deliverable is the same class of error as a wrong number.

| Primary | Fallback 1 | Fallback 2 | Fallback 3 |
|---|---|---|---|
| TrueCaller | Google dork snippets | NumLookup | Sync.me |
| crt.sh | Google/Bing SERP `site:crt.sh` | Wayback/CDX | Another certificate-transparency source |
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
| Google/Bing Search | 15/batch | 3s | Back off 2s→4s→8s→skip | Use an authorized alternative source or stop; no CAPTCHA bypass |
| crt.sh | 5/investigation | 10s | Wait 30s, retry once | Wayback/CDX or authorized CT alternative |
| Shodan InternetDB | 20 IPs | 1s | Exponential backoff | FOFA/ZoomEye |
| RDAP | 10 domains | 2s | Wait 10s, retry | whois.com scrape |
| HudsonRock | 3/sec | 0.4s | Wait 5s, retry | Skip |
| HIBP | 1.5/sec | 0.7s | Wait 10s, retry | Skip |
| GitHub Search | 10 queries | 5s | Wait 60s | `site:github.com` dork |
| archive.today | 3 captures | 30s | Wait 60s | Wayback Machine |
| web_scrape (any) | 5 concurrent | 2s/domain | Exponential backoff | Mark domain BLOCKED |
| Wayback CDX | 10 queries | 1s | Wait 30s | archive.today |
| VirusTotal | 4/min | 15s | Wait 60s | Skip |

**Universal rules:** First request: observe response time; if >3s add 2s delay. Per-domain max 10 requests/60s. 3 consecutive zero-results to any source → BLOCKED. Never retry blocked source more than once per phase.

### 51.5 Source Health Registry

Track during investigation: response time, success rate, block type. 3 failures across investigation → BLOCKED for remainder. 3+ consecutive slow responses (>5s) → DEGRADED. Include in investigation report notes.

### 51.6 Cache & Archive Strategy

Before declaring "no data found", check archive.today → Wayback Machine → SERP intermediaries (`"[target] site:[blocked-domain]"`, Bing/Google results). Google `cache:` and Bing cache links were retired in 2024; do not list them as fallbacks. SERP snippets are discovery only and do not verify archived or live content (§44). Apply Source Freshness rules (§45) to archived data and preserve capture dates.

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
| Full Org Recon | Domain/subdomain infrastructure (`recon` §7) | People/social (`people` §18, §33, §34, §40–41); add `identity` §9–16 only as needed |
| Deep Person + Org | Person investigation (`people` §18, §33, §34, §40–41) | Organization recon (`recon` §7), then `identity` §9–16 only as needed |
| Threat Actor | Infrastructure mapping (`recon` §7) | Social/media (`people` §18); add `phishing` §25–27 + `breach` §15–16 for infrastructure |
| Supply Chain | Package analysis (`phishing` §35) | Domain + breach (`breach` §14/§16) |

Resolve every section number through the global namespace in `SKILL.md` §0/§3; the owner files above are authoritative.

### 52.4 Constraints

- Max 2 concurrent sub-agents plus one coordinator; depth 1. The coordinator does not count as a sub-agent.
- The coordinator owns the shared plan, budget, state handoffs, and merge under `SKILL.md` Step 0.3; each sub-agent owns only its assigned work unit and writes a separate result file.
- Merge at the coordinator's checkpoints; share only task-scoped context and validated findings through the coordinator, never duplicate the full investigation state in every agent.
- Apply §42 to disagreements and flag them for review; never downgrade automatically. Lower only claims whose evidence is directly contradicted or whose provenance/independence fails the canonical confidence gates.

---

### §52.5 Execution Plans by Investigation Type

> **DRY Note:** Ready-to-execute query plans are NOT duplicated here. Use the canonical templates:
> - **Person investigations:** §40.6 (Pre-Built Query Template Library: Quick/Standard/Deep) and the Native-Only Capability Substitutions in `references/people-investigation.md`
> - **All other investigation types:** the adaptive plan template and parallel-batch rules in SKILL.md Step 0.3
> - **Country-specific pivots:** `references/people-investigation.md` §40.6.5 (person-specific) and §22.3/§22.4 in `references/crypto-threat-darkweb.md` (corporate/general)
> - **Sub-investigation spawning triggers, budgets, and constraints:** SKILL.md Step 0.3 (canonical table)
> - **Per-source rate limits:** §51.4 above

---

## §55. Skill Troubleshooting

Problem-first reference for failed or degraded investigations. Diagnose by symptom, not by tool.

### "No results found" for a target that clearly has a footprint
- **Cause:** queries too narrow, wrong language for the target, or the search cache is suppressing near-duplicates too aggressively.
- **Solution:** (1) Re-run with target-language templates (`references/wordlists.md`, Smart Query Generator). (2) Check the cache log for premature normalization — `site:` variants must NOT collapse distinct engines. (3) Broaden Phase 1 before deepening: one anchor at a time (name OR domain OR email — never all three ANDed).

### Registry reports MISSING web_search
- **Cause:** the runtime exposes browsing only as a browser tool, not a callable search.
- **Solution:** declare the gap, then fall back to LEVEL 3 (§60.4): locate public search UIs, extract via web_scrape. If web_scrape is also missing, stop — per the Gap Handling rules (§60.3), OSINT is not possible; tell the user exactly what to enable.

### Sources return 403 / CAPTCHA / consent walls
- **Cause:** anti-bot or regional blocking (see §51).
- **Solution:** run the block-detection patterns (`references/regex-catalog.md`, Anti-Bot section) on the scraped page; switch to the source's fallback matrix in §51.3 and use `references/sources.md` for access tiers; rotate to Tier 1 equivalents; never hammer a blocked source (rate limits, §51.4). Treat 401/403/429/CAPTCHA/login-walls as a **stop signal**, not a challenge — the documented escalation order is: slow down + identify → official API/RSS/export → documented authorization → stop. Stealth plugins, fingerprint spoofing, proxy rotation, and CAPTCHA solvers are prohibited.

### Agent skipped Step 0.0 and started searching immediately
- **Cause:** the user's message looked like a single simple lookup, so the router was treated as optional.
- **Solution:** re-issue with an explicit instruction: "Follow OSINT-Skill Step 0 exactly — output the Agent Capability Registry first." If it recurs, phrase the user prompt as "Use the OSINT-Skill to investigate X" (explicit skill naming raises trigger reliability).

### Findings contradict each other / confidence looks inflated
- **Cause:** single-source assertions, T5/T6-only support, or circular reporting.
- **Solution:** apply §42 (contradiction resolution) and §33.2 downgrade rules; any T5/T6-only claim stays TENTATIVE; re-derive provenance chains (§2.2). Run the circular-reporting check: order the publication dates of every corroborating source; if one predates the rest and the others share phrasing (or a copied typo), you have ONE source wearing N hats.

### secret_scan.py returns nothing on a file full of secrets
- **Cause:** file >10 MB, a pruned directory (`.git`, `node_modules`, `dist`, `build`, etc.), invalid UTF-8 replaced during decoding, or secrets matching context-conditional catalog patterns that are catalog-only by design. Invalid encoding alone is not a coverage skip, but replacement characters can affect a match.
- **Solution:** check stderr for `skipped`/`coverage incomplete` warnings; pruned directories and skipped files produce exit `3`, not a clean scan. Re-run against explicitly selected in-scope files; consult the catalog for contextual variants the scanner intentionally omits.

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

Rules: (1) never express 0% or 100% certainty from open sources; (2) probability (what happened) is graded separately from confidence (why we think so); (3) do not use vague qualifiers such as "possible" in conclusion prose — use the fixed ladder to force discrimination. Controlled candidate/identity status fields may retain explicit `POSSIBLE` as a non-conclusion label.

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

For each key finding: formulate the opposing hypothesis, search for evidence that supports it, and document the search. A failed disconfirmation can inform the assessment but does not create a new source or automatically upgrade confidence; upgrades still require the §2.1/§2.3 source/quality threshold.

### §56.6 Independence Test

Before counting a second source as corroboration: **would source B still exist if source A were deleted?** If both trace to one press release, one wire feed, one broker file, or one WhatsMyName rule firing in two tools, they are ONE source. The rule-of-three requires three sources that pass this test, not three URLs.

**Identity-linkage strength ladder (per evidence class):**

| Evidence | Linkage strength |
|---|---|
| Stable identifier directly observed and bound to the subject (e.g., verified platform ID or government-ID-linked record) | Strong candidate; still requires the canonical gate |
| Exact username match across platforms | Weak-to-medium; distinctiveness and binding matter |
| Same email in breach data + platform registration | Weak until directly bound; shared/recycled risk |
| Similar username + shared metadata (bio fragments, linked photos) | Weak-to-medium; shared/template risk |
| Co-occurring infrastructure (same IP/host at same time) | Weak-to-medium; shared networks are non-unique |
| Temporal correlation of account creation | Weak |
| Generic username (`admin`, `test`, `john123`) | Excluded from linkage entirely |

Before any merge, apply the identity gate in `references/people-investigation.md` §33; record source IDs/independence groups and keep fact confidence under `SKILL.md` §2.1/§2.3 separate from identity. Manually spot-check 10–20% of bulk correlations before trusting an automated candidate merge.

### §56.7 Anti-Patterns

- **Source laundering:** "multiple sources say X" when all cite one origin. Trace citations to the primary; cite only the primary plus independent confirmations.
- **Currency confusion:** treating old data as current. Every source gets an access date at citation time; §56.8's re-verification windows and §45's freshness classification determine whether a claim can be described as current. Age alone does not downgrade a durable fact.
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

### §56.9.1 Gap-driven query planning

After each collection batch, write down the decision-critical gaps, choose the cheapest query that could close the most valuable gap, and predict its outcome before running it. Record the query, the expected evidence, the observed result, and the remaining gap; retire a dead-end branch instead of repeating it with cosmetic wording changes. Negative results narrow coverage but do not establish absence. This adapts the hypothesis-testing approach in [Bellingcat, Can LLMs Supercharge Geolocations?](https://www.bellingcat.com/resources/2026/10/22/can-llms-supercharge-geolocations-our-tests-show-big-improvements-but-humans-remain-key/) for general query planning.

---

### §56.10 Base-Rate Discipline (match uniqueness)

Before elevating ANY identity match, estimate the expected number of false matches: `expected_matches ≈ population × P(all stated attributes)`. A match is evidence only if the expected-miss rate is low:

- "John Smith, Miami, fitness coach" on a 2B-user platform → thousands of expected matches → the match alone is TENTATIVE, regardless of profile quality.
- Every added discriminating attribute (exact DOB, rare surname, unique username, employer + tenure overlap) multiplies down the base rate.
- Escalation rule: if expected matches > 1, the finding CANNOT exceed TENTATIVE without a second, independent discriminator — apply §56.6 (independence test) and the §33 linkage gate.
- State the estimate in the report when identity rests on attribute combinations: "expected collusions at this specificity: ~N; discriminator added: X".

This is the quantitative complement to the §33 False-Positive framework: base-rate reasoning BEFORE collection prioritizes rare attributes; §33 verifies the match AFTER.

---

## §57. Advanced Collaboration Patterns

### §57.1 Swarm Recipe (bounded parallel fan-out)

For large person/domain investigations with paid-actor budgets:

1. Coordinator plans only — never scrapes. Partition by platform, not by technique: (a) content/transcript platforms, (b) Facebook-deep, (c) social platforms, (d) regional/TikTok, (e) deep research. These are logical work units, not five concurrent agents: run them in waves of at most 2 active sub-agents plus the coordinator, matching `SKILL.md` Step 0.3.
2. Each sub-agent receives only its task-scoped anchors, prior findings, and dedup keys from the coordinator and writes results to a separate `task_<n>.jsonl` file; the coordinator owns state handoffs and merging.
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

Weighted completeness score for person-dossier deliverables. Mark a dimension `N/A` when the deliverable's purpose does not require it; re-normalize the remaining weights so `N/A` does not penalize the score. Psychoprofile is `N/A` for vulnerability reports and any deliverable without a justified profiling need.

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

Gate: score ≥8/10 on applicable, re-normalized dimensions AND all mandatory coverage checks for the deliverable pass AND source diversity ≥3 independent source classes when the claim type requires corroboration. Stopping criteria: hard cap of 3 completeness cycles; plateau detection (score delta <0.5 between cycles → stop). Diagnosis matrix: deep-but-narrow → widen entities; wide-but-shallow → deepen the top-3 dimensions; both-failed → re-plan Phase 1 anchors.

### §57.4 Evidence Gates for Special Content

- **Fabricated leak/breach claims:** ransomware groups and forum posters fabricate breaches for extortion. A claim is a LEAD until the data itself is verified against known records and timestamps. Never upgrade confidence on claim-frequency alone.
- **Audio deepfake verdicts:** require codec provenance (G.711/AMR mask artifacts) and minimum duration (>3 s); genuine VoIP speech can mimic deepfake artifacts — never report a verdict without both.
- **Screenshot evidence:** fabricated screenshots are built in browsers, not image editors — check layout, font rendering, and interface-version anachronisms (buttons that didn't exist on the claimed date).
- **Reverse-image negatives:** "no reverse-image hits" ≠ unique/original — the image may simply be uncatalogued. State coverage limits of each engine used.
- **Machine-proposed geolocation / identification (LLM vision, GeoSpy/Picarta-class):** AI output is a HYPOTHESIS — a plausible location with no evidence trail. Upgrade above TENTATIVE only after independent, human-verifiable corroboration (≥2 tier-1/2 clues matched through the §19 cascade or dated map imagery), and report tool+model+prompt version next to the claim. Bellingcat's Oct-2026 evaluation: large LLM gains, humans remain key (bellingcat.com/resources/2026/10/22/can-llms-supercharge-geolocations-our-tests-show-big-improvements-but-humans-remain-key/).

---

## §60. Agent Capability Registry and Degradation Contract

> **Part of:** OSINT Skill v2.7.0 by Jaime Restrepo — DragonJAR
> **Canonical location:** `references/investigation-protocols.md` §60
> **Referenced by:** SKILL.md Step 0.0 (Agent Capability Registry)

### §60.1 Capability Detection Catalog

For every available tool, record its concrete name, interface, coverage, and constraints. Detect extended capabilities by both explicit tool metadata and these tool-name heuristics; a heuristic is only a candidate until the interface is verified.

| Capability | Coverage | Investigation Types | Detection Heuristic |
|---|---|---|---|
| `shodan_query` | Port/service/CVE/banner data by IP | #2 Org Recon, #3 Domain Intel, #13 Infra Deep Dive | Tool name contains: shodan, internetdb, port_scan |
| `virustotal_check` | URL/domain/IP/file reputation | #2 Org Recon, #3 Domain Intel, #11 Phishing | Tool name contains: virustotal, vt, url_scan |
| `hibp_breach` | Password/email breach database | #4 Email Lookup, #6 Breach Check, #14 Dark Web | Tool name contains: hibp, breach, pwned, haveibeenpwned |
| `dns_passive` | Passive DNS history, subdomain records | #3 Domain Intel, #13 Infra Deep Dive | Tool name contains: passive_dns, dns_history, securitytrails |
| `ct_log` | Certificate Transparency log search | #2 Org Recon, #3 Domain Intel | Tool name contains: crt, certificate, transparency, cert |
| `geoip_lookup` | IP geolocation (city, country, ISP) | #2 Org Recon, #3 Domain Intel, #13 Infra Deep Dive, #16 MOVINT | Tool name contains: geoip, geolocate, ip_location |
| `image_geolocation` | AI geolocation hypotheses from images | #7 Image Geolocation | Tool name contains: picarta, geospy, image_geolocation, geolocate |
| `reverse_image` | Reverse image search across engines | #7 Image Geolocation, #8 Image Forensics | Tool name contains: reverse_image, image_search, tineye |
| `email_enrichment` | Email-to-profile and breach data | #4 Email Lookup, #1 Person Investigation | Tool name contains: email, epieos, holehe, clearbit |
| `social_search` | Username/profile search across platforms | #5 Username Search, #1 Person Investigation | Tool name contains: social, username, whatsmyname, sherlock |

### §60.2 Required Registry Output

Render this compact registry at the start of every investigation; translate field labels at runtime under the Language Adaptation Rule while preserving the field names:

```text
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

### §60.3 Gap Handling

- Missing `web_search`: do not claim OSINT coverage; provide a manual research plan or stop.
- Missing `web_scrape`: source-content verification (§44) is limited; label affected claims unverified.
- Missing `http_request`: use authorized GET-only `web_scrape` fallbacks; skip unavailable API validators.
- Missing `dns_query`: use an authorized DNS-over-HTTPS reader for resolution/history; record its provenance.
- Missing `code_exec`: process small samples manually; disclose reduced scale, accuracy, and reproducibility.
- Missing `image_analysis`: use manual visual analysis or an authorized web reader; keep machine hypotheses TENTATIVE.
- Missing `file_write`: report in chat only and state that persistence/evidence packaging is unavailable.
- No MCP servers: continue with verified native capabilities; do not assume API coverage that those tools lack.

### §60.4 Tool Resolution Hierarchy

Resolve each planned action in order: LEVEL 0 native UCI → LEVEL 1 verified MCP Extended Capability → LEVEL 2 function-calling/plugin equivalent → LEVEL 3 browser-based fallback. Find public tool UIs through available search, then use an authorized reader. Browser access is not search unless the interface actually searches; never invent a missing capability. If no tool path exists, output a manual plan and mark execution blocked.

### §60.5 Capability Degradation Matrix

| Missing Capability | Cannot Do Reliably | Fallback | Highest Impact Type |
|---|---|---|---|
| `http_request` | Direct API calls, validators, RDAP automation, bucket probes | Authorized GET-only `web_scrape`; skip validators | #2 Org Recon, #6 Breach, #13 Infra (HIGH) |
| `code_exec` | `secret_scan.py`, regex processing at scale, structured data parsing | Manual small-sample processing with explicit limitations | #3 Domain Intel, #6 Breach (HIGH) |
| `dns_query` | Direct DNS resolution and subdomain verification | Authorized DNS-over-HTTPS reader | #2 Org Recon, #3 Domain Intel (HIGH) |
| `image_analysis` | Machine-assisted geolocation and EXIF analysis at scale | Manual visual analysis or authorized web tools | #7 GEOINT, #8 Forensics (MEDIUM) |
| `file_write` | File deliverables, JSON exports, evidence packages | Chat output only; persistence unavailable | ALL (LOW) |
| ALL Extended Capabilities | Direct Shodan/VT/HIBP/MCP API coverage | Verified native search/read interfaces | ALL (MEDIUM) |

**Rule:** if the classified type has a HIGH-impact missing capability, disclose the limitation before proceeding and offer degraded mode or stop. Degradation never upgrades confidence, waives authorization, or converts a hypothesis into verified evidence.

---
