# Reporting, Bug Bounty, Tool Reference, and Anti-Patterns

## §4. Severity Rubric

### CRITICAL
Pre-auth code execution, confirmed valid credentials, listable production data, fundamental trust violations.
Examples: `.git/config` exposed, `/.env` exposed, Spring Boot actuators unauthenticated, listable cloud bucket, live validated credential with broad scope, open Elasticsearch/Docker/Redis/K8s/etcd, 10+ employees in breach corpus with tenant identified.

### HIGH
Significant exposure, clear escalation path, high-value information disclosure.
Examples: Public secret in GitHub repo, sourcemap exposed, open GraphQL introspection, subdomain takeover, reflected CORS with credentials, missing HSTS on sensitive path, exposed admin UI, DMARC p=none.

### MEDIUM
Information disclosure, hardening gaps, brute-force exposure.
Examples: Missing security headers, phpinfo on staging, internal IP in JS, schema leakage, missing rate-limit, wildcard CORS, Slack webhook leaked.

### LOW
Cosmetic or marginal hardening gaps.
Examples: Missing X-Frame-Options, .DS_Store exposed, test keys, certificate pinning missing.

### INFO
Worth recording, no immediate action required.
Examples: security.txt found, robots.txt paths, private bucket confirmed locked.

### Escalation Rules
- HSTS missing on auth/login/SSO/admin path: MEDIUM to HIGH
- Wildcard CORS + credentials: MEDIUM to HIGH
- API endpoint with interest score >= 70: at least HIGH
- Breach with 10+ employees: CRITICAL regardless of staleness
- Vendor matches CISA KEV: CRITICAL

---

## §54. Investigator OPSEC Enhancement

Comprehensive operational security measures for OSINT investigators. Protects investigator identity, infrastructure, evidence, and well-being.

### §54.1 Investigator Digital Footprint Minimization

**Search History Protection:**
- Use browser profiles that don't sync search history (Firefox containers, Chrome guest profiles)
- Clear investigation search history after each session
- Never use personal Google/Bing account for investigation searches
- Use privacy-focused search engines (DuckDuckGo, Startpage) for initial recon
- Block third-party cookies on investigation browser profiles
- Disable browser sync, autofill, and password managers on investigation profiles

**Cookie & Session Management:**
- Use Cookie AutoDelete extension — auto-delete cookies when tab closes
- Maintain separate cookie jars for each investigation persona
- Clear all cookies between investigation targets to prevent cross-contamination
- Use container tabs for simultaneous multi-target investigations (never share cookies)
- Never accept "Remember me" or "Stay logged in" on investigation platforms

**Browser Fingerprint Rotation:**
- Rotate User-Agent strings between sessions (use extension or manual)
- Vary screen resolution, language settings, and timezone per persona
- Disable WebRTC to prevent IP leak (use uBlock Origin)
- Use different browser profiles with different TLS fingerprints
- Consider using a privacy-focused browser (Brave, Tor Browser) for sensitive investigations

### §54.2 Investigation Infrastructure Security

**VPN Usage Protocol:**
- Always use VPN for investigation traffic (preferably no-log provider)
- Use different VPN exit nodes for different investigations
- For high-sensitivity targets: chain VPN + Tor (entry guard → middle relay → exit node)
- Never access investigation targets without VPN when on public/shared networks
- Consider residential proxy services for anti-IP-ban rotation during intensive investigations

**Tor for Dark Web Research:**
- Use Tor Browser for all .onion access and dark web forum browsing
- Isolate Tor circuits: never use same circuit for multiple targets
- Disable JavaScript in Tor Browser for maximum anonymity
- Never enable browser plugins in Tor Browser (they leak identifying info)
- Use Tails OS for persistent dark web investigation workstations

**Proxy Chaining:**
- For high-value targets: rotate through 3+ proxy providers
- Use different proxy types per session (HTTP, SOCKS5, residential, datacenter)
- Never reuse the same proxy chain for related investigations
- Monitor proxy health — dead proxies expose real IP

**Local Machine Security:**
- Encrypt investigation storage (VeraCrypt containers for sensitive evidence)
- Use a dedicated investigation VM (Kali, Tails, or custom Linux) when possible
- Keep investigation tools updated — outdated tools leak identifying headers
- Disable telemetry in all investigation tools (Burp Suite, Nmap, etc.)
- Use DNS-over-HTTPS (DoH) to prevent DNS leak to ISP

### §54.3 Counter-Surveillance Awareness

**Detection Indicators:**
| Indicator | What It Means | Response |
|---|---|---|
| Repeated CAPTCHA challenges | Target's WAF has flagged your IP/fingerprint | Rotate IP via VPN/proxy, change TLS fingerprint |
| Account lockout on investigation platform | Platform detected automated access | Slow down, switch to manual interaction |
| Unexpected connection drops | Possible ISP-level interference | Switch VPN provider, use Tor bridge |
| Search results suddenly empty for known queries | Search engine flagged your activity | Switch search engine, clear cookies, rotate IP |
| Social media profile temporarily locked | Platform detected investigative behavior | Use sock puppet from different IP, wait 24h |
| Google "Unusual activity" warning | Google flagged your search patterns | Switch to DuckDuckGo, clear all Google cookies |

**Countermeasures:**
1. **Timing randomization**: Add 5-30 second delays between actions to appear human
2. **Pattern breaking**: Don't always follow the same investigation sequence
3. **Session isolation**: Never mix investigation and personal browsing in same session
4. **Digital hygiene sweep**: Regularly check for tracking cookies, browser leaks, DNS leaks
5. **Physical awareness**: If conducting sensitive investigations, consider physical surveillance risk

### §54.3.1 Elicitation Gates (inbound & outbound)

Human channels (LinkedIn DMs, forum PMs, support tickets, press contacts) are intelligence surfaces in BOTH directions:

**Outbound (authorized investigations only):** contact targets/personas through PUBLIC professional channels; ask only questions answerable from a public role ("Does your team publish API terms?"); never pretext as law enforcement, journalism, or a real person; log every outreach in the case file; stop at refusal.

**Inbound (counter-elicitation):** flag any counterpart whose curiosity scales with your capabilities — probing your tooling, sources, scope, client identity, or asking reciprocal questions after you share findings; unusual generosity (paid access, invites to closed groups) offered early; urgency paired with specificity about your methods. Response ladder: deflect to public answers → state scope limits → end contact and record the attempt in the case file (it may be intelligence about THEM).

**Corollary:** elicitation attempts against the investigator are themselves a finding — whoever probed may be connected to the target's organization.

### §54.4 Evidence Chain Protection

**Legal-Grade Evidence Handling:**
- **Hash everything**: SHA-256 hash for every downloaded artifact, screenshot, and capture
- **Timestamp everything**: Use UTC ISO 8601 for all timestamps in evidence logs
- **Chain-of-custody documentation**: Record: who captured it, when, how, from what source, tool version
- **Immutable storage**: Once evidence is captured, store in write-once format (WORM, signed PDF, WARC)
- **Metadata preservation**: Never modify file metadata after capture (use Hunchly or WARC format)
- **Redundant backup**: Store evidence in 2+ independent locations
- **Evidence integrity verification**: Periodically re-hash stored evidence to detect tampering

**Evidence Package Format:**
```
investigation_evidence_[target]_[date]/
├── README.md (investigation summary, metadata)
├── evidence_log.jsonl (action → timestamp → hash → source)
├── screenshots/
│   ├── [hash].png (SHA-256 hashed filenames)
├── captures/
│   ├── [hash].warc (web archives)
├── documents/
│   ├── [hash].pdf (signed, timestamped)
└── chain_of_custody.json
```

### §54.5 Investigator Burnout Prevention

**Session Management:**
- Set maximum session duration: 4 hours active investigation, then mandatory break
- Use Pomodoro technique: 25 minutes focused work, 5 minutes break
- Track investigation hours — cumulative >20 hours/week on same target requires supervisor check-in

**Cognitive Load Management:**
- Investigate one target at a time (exceptions: parallel sub-investigations with clear separation)
- Take notes in structured format to avoid context switching overhead
- Use investigation checklists to reduce decision fatigue
- Review findings periodically to maintain situational awareness

**Investigation Pacing:**
- Don't rush to complete all phases in one session — split across multiple sessions
- Use the Result Persistence Layer to save state between sessions
- When stuck, switch to a different angle or take a break rather than forcing progress
- Document "next steps" at the end of each session to enable smooth continuation

**Content Exposure Awareness:**
- Graphic content: Be prepared for disturbing imagery, especially in threat actor and dark web investigations
- Legal content: Exposure to illegal content (CSAM, extremism) — use content warnings, have support available
- Psychological impact: Repeated exposure to malicious activity can cause secondary trauma
- Peer support: Share challenging investigations with team members for debriefing

---

## 28. Reporting and Deliverables

### Executive Summary Template
- Engagement metadata (dates, scope, team)
- Key findings (top 3-5 by severity)
- Postural observations (email, identity, cloud, mobile)
- Aggregate metrics
- Recommended next steps

### Per-Finding Report Card
- Finding metadata (id, severity, confidence, category)
- Description, evidence, reproduction steps
- Impact assessment
- Remediation: immediate / short-term / long-term
- References, attack path hint

### Risk Translation Matrix
Technical findings mapped to business impact (10+ translation templates).

### Reproduction Package
ZIP structure: README, engagement metadata, tools list, JSONL run log, SQLite assets+findings DBs, evidence directories, re-test script.

### Reporting Cadence
1. Day 1 EOD: kickoff summary
2. Mid-engagement: CRITICAL alert if found
3. End-of-engagement: preliminary findings
4. Final report: complete deliverable
5. Re-test offer: within 30 days

---

## 29. Bug Bounty Workflow

### Program Analysis
- Read in-scope assets, rewards table, special rules
- Check for duplicate/close status on similar reports

### Submission Platforms
7 platforms: HackerOne, Bugcrowd, Intigriti, YesWeHack, HackenProof, Open Bug Bounty, security.txt (RFC 9116).

### Report Template
Title, Summary, Steps to Reproduce, PoC, Impact, Severity (CVSS v3), Remediation, Affected Component.

### Severity Strategy
- Conservative scoring builds reputation ("trust -> repeat awards")
- Platform-specific mapping: HackerOne (CVSS), Bugcrowd (VRT P1-P5), Intigriti (Exceptional-Low)

### Responsible Disclosure (CVD)
5-step escalation: security.txt -> security@/abuse@ -> RDAP abuse contact -> CERT/CC -> 90-day disclosure window.

---

## 30. Tool Reference

**Key tool categories:**
- **Recon framework:** reconftw, PDTM, Recon-ng (modular web recon with OSINT modules and Hunchly integration)
- **Subdomain:** subfinder, amass, assetfinder, dnsx, puredns
- **HTTP:** httpx, gowitness, aquatone, katana, gospider, hakrawler
- **Vuln scanning:** nuclei, naabu, masscan, feroxbuster, ffuf, gobuster
- **JS:** linkfinder, subjs
- **Wayback:** gau, waybackurls
- **Cloud:** awscli, cloud_enum, s3scanner, cloudsploit
- **Identity:** o365enum, credmaster
- **Mobile:** google-play-scraper, androguard, apkleaks
- **TLS:** sslyze, testssl.sh, pyjarm, certgraph
- **Utility:** anew, gf, jq, trufflehog, gitleaks
- **Evidence:** Hunchly (acquired by Maltego, May 2025), Kasm Workspaces, ArchiveBox, SingleFileZ, Pagefreezer (Bluesky capture, legal evidence preservation)
- **Secret scanning**: TruffleHog (Git/chats/wikis/logs), Gitleaks (Git repos, pre-commit), GitGuardian (enterprise, CI/CD)

---

## 31. Anti-Patterns (Common Mistakes)

1. Single-source attribution without corroboration
2. Assuming vendor labels are ground truth
3. Favicon-hash overlap does not equal ownership
4. Pasting credentials/secrets into cloud LLMs
5. Mirror-imaging (assuming target thinks like you)
6. Confusing correlation with causation/control
7. Continuing to probe past WAF detection signals
8. Using non-UTC timestamps (causes correlation bugs)
9. Reporting CONFIRMED without explicit corroboration
10. Skipping the scope check before acting
11. Treating Wayback as complete (significant gaps exist)
12. Assuming CT logs are real-time (up to 24h lag)
13. Trusting API whoami responses without honeypot awareness
14. Free-floating strings instead of typed asset graph entries
15. Exec summary as afterthought (write it first)
16. Ignoring confidence levels in reports
17. Probing production without explicit authorization
18. Not documenting tool versions and run_ids
19. Missing evidence hashes (breaks chain of custody)
20. Assuming bridge flows are 1:1 (mint/burn semantics)
21. Ignoring stealer log intelligence (infostealer logs are now primary breach data source)
22. Using JA3 fingerprints without migrating to JA4+ (JA3 is obsolete for HTTP/3)
23. Not archiving investigation pages immediately (services disappear; use archive.today + Wayback)
24. Trusting AI-generated investigation leads without primary source verification (LLMs hallucinate)
25. Skipping supply chain investigation (npm/PyPI malicious packages are a major 2025 attack vector)
26. Inferring hidden LinkedIn data without verification — never report data that requires login to confirm
27. Profile conflation — merging data from different profiles without 3+ independent corroborating signals
28. URL fabrication — citing URLs that were never actually visited by the agent (see §44 in `references/investigation-protocols.md`)
29. Silent contradiction resolution — when two sources conflict, silently choosing one without flagging the contradiction (see Section 42)
30. Stale source reporting — citing outdated sources without noting their age or applying freshness downgrade rules (see Section 45)
31. Sequential-only execution — running queries one at a time when they could be parallelized, wasting investigation time
32. Ignoring circuit breaker signals — continuing to execute queries in a direction that has produced 3+ consecutive zero-result queries

---

## 32. Self-Test Prompts

Test the skill with these prompts to verify coverage:
1. "Walk me through a 1-hour quick recon of example.com"
2. "Map the Microsoft 365 identity surface for target.com"
3. "Hunt for leaked credentials associated with example.com"
4. "Analyze this image and geolocate where it was taken"
5. "Trace cryptocurrency flows from this wallet address"
6. "Investigate this threat actor's infrastructure"
7. "Check if this API key is still valid (read-only)"
8. "Enumerate subdomains for example.com"
9. "Find exposed cloud buckets for Acme Corp"
10. "Analyze the email security posture of example.com"
11. "Discover Swagger/OpenAPI docs for target.com"
12. "Perform GraphQL introspection on this endpoint"
13. "Check for misconfigurations on these 100 subdomains"
14. "Prioritize CVEs for this target's tech stack"
15. "Assess phishing feasibility for target.com"
16. "Write a bug bounty report for this finding"
17. "Create an executive summary from these findings"
18. "Investigate this Telegram channel for threat intel"
19. "Verify if this video is AI-generated"
20. "Trace the origin of this malware sample"
21. "Investigate [person name] - find everything verifiable"
22. "Verify if these two LinkedIn profiles belong to the same person"
23. "Find academic publications by [name] and verify they are the same person"
24. "Search for court records and public filings for [name] in [country]"
25. "Check if this npm package is a typosquat of the legitimate package"
26. "Track this vessel's route and identify its flag state and owner"
27. "Verify if this document has been tampered with or AI-generated"
28. "Find all Telegram channels associated with this phone number"
29. "Detect supply chain risks in this organization's npm/PyPI dependencies"
30. "Create an investigation evidence package with chain-of-custody for legal proceedings"
31. "Two sources say different employers for the same person — resolve the contradiction" (tests Section 42)
32. "Check if the URLs cited in this investigation were actually visited" (tests Section 44)
33. "Verify source freshness for all findings in this breach investigation" (tests Section 45)

---

## 39. Investigation Evidence Capture

### Browser Extension Toolkit
Essential browser extensions for maintaining chain-of-custody during investigations:
- **Hunchly 2.0** (hunch.ly, $99+) — auto-captures every page: URLs, timestamps, SHA-256 hashes, full-page captures, export to HTML/PDF
- **Vortimo** (vortimo.com) — browser extension + web app, auto-extracts info from names/phone/email on visited pages
- **Forensic OSINT Extension** (forensicosint.com) — court-ready evidence capture with defensible documentation
- **SingleFile** — save entire web pages as single self-contained HTML files
- **Archive Page** — one-click archive to archive.today + check for existing copies
- **RevEye** — reverse image search across Google/TinEye/Yandex/Bing simultaneously
- **Exif Viewer** — view EXIF metadata of images directly in browser
- **Instant Data Scraper** — point-and-click web scraping for structured data extraction
- **Shodan Extension** — quick Shodan lookups from any webpage
- **Cookie AutoDelete** — auto-delete cookies between investigations to prevent cross-contamination
- **uBlock Origin** — ad/tracker blocking for clean investigation results
- **Awesome Browser Extensions for OSINT** (github.com/osintambition/Awesome-Browser-Extensions-for-OSINT) — curated collection

### Web Archival Methodology
- **archive.today** (archive.today) — capture pages that Wayback misses, advanced URL search
- **PageStash** (pagestash.io) — modern web archival tool for investigations
- **Wayback CDX API advanced**: wildcard search, date filtering, MIME type filtering, collapse deduplication
- **ArchiveBox** (archivebox.io) — self-hosted web archiving: screenshots, DOM, PDF, media, WARCs
- **auto-archiver** (Bellingcat; github.com/bellingcat/auto-archiver) — bulk URL archival from CSV/Sheets to S3/Drive/local with hash outputs; `pip install auto-archiver` or Docker; core capture keyless, some enrichment channels need keys (auto-archiver.readthedocs.io). Verified 2026-12-02.
- **Pagefreezer** — legal evidence preservation, Bluesky capture, social media archiving

### Chain-of-Custody Protocol
For legal-grade evidence:
1. Timestamp every action (UTC ISO 8601)
2. SHA-256 hash every artifact (screenshots, downloads, captures)
3. Record full URL, user-agent, tool version, run_id
4. Use Hunchly for automated capture with hashes
5. Export evidence in defensible format (signed PDF, WARC, HTML with metadata)
6. Maintain evidence log: action → timestamp → hash → source URL → tool version

---

## §50. Result Persistence Layer

### Investigation Result Schema

At the end of EVERY investigation, the agent MUST generate a structured JSON result file. This serves as: (a) the investigation record, (b) reusable data for follow-up investigations, (c) input for report generation.

**Schema (save as `{target}_{date}_{type}_results.json`):** `queries_log` records every executed query verbatim so the Investigation Resume Protocol (§50) can deduplicate instead of re-running; `completed_batches` maps to the query-plan BATCH labels (§40.6.x).

```json
{
  "meta": {
    "version": "1.0",
    "skill_version": "2.4.0",
    "investigation_type": "[Type #N: Name]",
    "target": "[extracted target]",
    "mode": "Investigative|Recon",
    "date_started": "UTC ISO 8601",
    "date_completed": "UTC ISO 8601",
    "agent_capabilities": {
      "web_search": true,
      "web_scrape": true,
      "http_request": false,
      "code_exec": false,
      "dns_query": false,
      "file_write": true,
      "extended_capabilities": []
    },
    "degraded_mode": "PARTIAL|FULL|MINIMAL",
    "queries_executed": 25,
    "queries_log": ["Q1: web_search(...)", "Q2: web_scrape(...)", "..."],
    "completed_batches": ["1A", "1B", "2"],
    "sources_blocked": ["truecaller.com", "tellows.net"],
    "circuit_breaker_trips": 1
  },
  "findings": [
    {
      "id": "uuid-or-hash",
      "category": "PERSON_DATA|INFRASTRUCTURE|BREACH|SOCIAL_ACCOUNT|PHONE|EMAIL|DOMAIN|VULNERABILITY|OTHER",
      "asset_key": "[typed key: person:name, phone:+CCNDCSN, email:user@domain, sub:api.example.com, etc.]",
      "data": {
        "key": "value pairs specific to category"
      },
      "confidence": "TENTATIVE|FIRM|CONFIRMED",
      "source": {
        "name": "Source Name",
        "url": "https://exact-url-of-source.com/page",
        "method": "web_search|web_scrape|http_request|dork",
        "query_used": "exact query if applicable",
        "accessed_at": "UTC ISO 8601",
        "content_hash": "sha256 of raw extracted content"
      },
      "corroboration": [
        {
          "source_name": "Corroborating Source",
          "url": "https://corroborating-url.com",
          "confidence_upgrade": "TENTATIVE→FIRM or FIRM→CONFIRMED"
        }
      ],
      "stale": false,
      "staleness_notes": null
    }
  ],
  "false_positives_discarded": [
    {
      "description": "What was found and why it was discarded",
      "url": "source URL if applicable",
      "reason": "wrong_location|wrong_name|outdated|irrelevant|blocked"
    }
  ],
  "blocked_sources": [
    {
      "domain": "example.com",
      "block_type": "CAPTCHA|CLOUDFLARE|403|429|503|JS_CHALLENGE",
      "attempts": 2,
      "fallback_used": "archive.today"
    }
  ],
  "investigation_notes": [
    "Key observations, limitations, and recommendations for follow-up"
  ],
  "next_steps": [
    "Suggested follow-up actions if investigation continues"
  ]
}
```

**Usage rules:**
1. Generate this file at the END of every investigation (Phase 4)
2. Save to the same directory as other investigation deliverables
3. File naming: `{target_type}_{YYYYMMDD_HHmmss}_results.json`
4. This file can be READ by a new session to resume or extend an investigation
5. When loading a previous result file, check `meta.date_completed` — if >30 days old, flag all findings as potentially stale

### Investigation Resume Protocol

When resuming a previous investigation:

1. **Load** the previous result JSON file
2. **Staleness check**: Compare `meta.date_completed` with current date
   - <7 days: findings are FRESH, use as-is
   - 7-30 days: findings are AGED — re-verify CONFIRMED findings, downgrade FIRM to TENTATIVE if source changed
   - >30 days: findings are STALE — full re-investigation recommended for critical data points
3. **Blocked source retry**: Sources marked in `blocked_sources` can be retried (IP/cookie state may have changed)
4. **Query deduplication**: Skip all queries in `meta.queries_executed` (don't re-run)
5. **Budget adjustment**: Remaining query budget = total budget (by depth level) - queries already executed
6. **Append mode**: New findings are APPENDED to existing findings, not replacing them
7. **Output**: Generate a NEW result file with incremented findings, not overwriting the previous one

## Self-Test Suite Expansion (§32 Extension)

### Degradation Tests

| Test | Input | Expected Behavior |
|---|---|---|
| Degradation: No http_request | "recon example.com" (assume http_request missing) | Uses web_scrape for API endpoints, notes limitation, falls back to search engine dorks |
| Degradation: No code_exec | "investigate John Doe" (assume code_exec missing) | Performs manual regex in prompts instead of script execution, slower but functional |
| Degradation: No MCP | Any investigation type | Proceeds with native tools only, references Native-Only Playbooks |
| Degradation: web_search only | "lookup +1234567890" (only web_search available) | Reports findings from search snippets only, cannot verify URLs directly |

### Anti-Block Tests

| Test | Input | Expected Behavior |
|---|---|---|
| Block: Cloudflare target | Investigate number from a Cloudflare-protected lookup site | Detects block, rotates to Google cache dork, reports attempt |
| Block: Rate limited source | Multiple queries to same API endpoint | Respects rate limits, backs off, tries alternative |
| Block: All sources blocked | Investigate target when all primary sources return 403 | Reports "all primary sources blocked" with list, suggests alternatives |

### Multi-Language Tests

| Test | Input | Expected Behavior |
|---|---|---|
| Portuguese query | "investigar +555135001531" | Generates queries in Portuguese, uses BR-specific sources |
| French query | "rechercher Jean Dupont Paris" | Generates French-language queries, uses FR-specific sources |
| Chinese query | "调查 张伟 北京" | Generates Chinese-language queries, uses CN-specific approach |

### Contradiction Tests

| Test | Input | Expected Behavior |
|---|---|---|
| Name collision | "investigate Carlos García Colombia" (very common name) | Applies collision scoring, reports multiple candidates, does NOT merge profiles |
| Temporal contradiction | Person with conflicting employment dates | Detects date overlap, flags contradiction, does not silently resolve |
| Source conflict | Two sources report different employer | Flags contradiction with both sources, applies resolution protocol |

### Phone/Email Tests

| Test | Input | Expected Behavior |
|---|---|---|
| VoIP number | Investigate a known VoIP number | Identifies as VoIP, flags lower identity confidence |
| Disposable email | Investigate user@guerrillamail.com | Detects disposable domain, flags as high fraud indicator |
| Ported number | Investigate a ported mobile number | Notes portability, verifies current carrier, does not assume carrier from prefix |

## §53.5 Report Discipline & Risk Quantification

### Claim Taxonomy + Estimative Language (per §56.1/§56.2)

Tag every claim in the deliverable: **Observation** (a source lists/shows), **Inference** (indicates/implies), **Assessment** ("we assess"). "Appears to be" is inference masquerading as observation. Probability ladders come from §56.1; confidence (why we think so) is graded separately from probability (what happened). Negative findings are first-class output: "we found no X, searched Y sources on Z dates" belongs in the report.

### Exposure Risk Score (0–100, board-safe)

Independent-evidence combiner: `score = 1 − Π(1 − wᵢ)` where each finding carries weight wᵢ ∈ [0,1] by severity class (CRIT 0.9 / HIGH 0.7 / MED 0.4 / LOW 0.15). Property: N medium findings never inflate a single critical — the product of independent misses is the honest model. Ownership-tier confidence ceilings: first-party-confirmed findings score fully; third-party-attributed findings cap at their attribution confidence (no proof marker = cap 0.6). Dollar-loss model for board conversations: $150–200 per exposed record (IBM/verizon class benchmarks), take the MAX across sources, never the sum (the same record in five breaches is one record). Hero tri-state honesty on the executive one-pager: SECURE / AT RISK / UNKNOWN — UNKNOWN is a valid, defensible state.

### STIX 2.1 Dossier (threat-actor deliverables)

```json
{
  "type": "threat-actor",
  "spec_version": "2.1",
  "id": "threat-actor--<uuid>",
  "name": "<group>",
  "aliases": ["<vendor names>"],
  "sophistication": "novice|practitioner|expert|innovator|strategic",
  "resource_level": "individual|club|team|contest|organization|government",
  "primary_motivation": "financial-gain|espionage|ideology|coercion|dominance|disruption",
  "threat_actor_types": ["<types>"]
}
```
Link to IntrusionSet SDOs via `attributed-to` relationships; carry the §22.2 confidence qualifier in a `confidence` field (0–100 per STIX, map Med≈50). TLP classification on the STIX bundle itself (TLP:CLEAR/AMBER/GREEN/RED).

### Lead-Sheet Schema (10 mandatory sections — applies to every investigation deliverable)

1. Metadata table (case id, scope, dates, **first online appearance** of the subject)
2. Question framed (subject + decision + settling condition, §56.9)
3. Observable-clue list (observations NEVER mixed with interpretation)
4. Candidates/findings table with confidence
5. **Confidence rationale** ("why this level and not higher/lower — what evidence would raise it")
6. Follow-up questions a human can act on today
7. **Limitations section** — a section that says "no findings" is more useful than a missing section
8. Withheld-details register (what was deliberately not published, and why)
9. Verdict on the 5-value scale: Confirmed / Partially confirmed / Inconclusive / Disputed / False ("Inconclusive" is a valid finding, not a failure)
10. Chain-of-custody: dual-archive (archive.today AND archive.org), SHA-256 hash, UTC collection log

### Prediction Matrix + Watch Signals

When the investigation informs an ongoing risk (fraud ring, sanctioned entity, leak campaign), close with a prediction matrix: likely next moves, timeline, alternative scenarios with §56.1 probabilities, and the named feed where the confirming/refuting signal appears FIRST (see `references/strategic-assessment.md` for the full schema). The watch-signal table is the hand-off from investigation to monitoring.

## §53. Skill Maintenance Protocol

> **DRY Note:** This is the canonical definition of §53. SKILL.md §6 maps §53 to this section; this section contains the authoritative procedures.

### Source Verification Procedure

Periodically verify that sources listed in Step 0.2 are still accessible:

1. For each Tier 1 source, attempt a basic web_scrape
2. If source returns 404/403 persistently → mark as `DEPRECATED` with date
3. If source redirects to different URL → update URL in Step 0.2
4. If source requires new registration → move from Tier 1 to Tier 2
5. Maintain a source health log in this section

### Adding New Sources

When discovering a new OSINT source:

1. Verify it is accessible and provides useful data
2. Classify into appropriate tier (Tier 1/2/3)
3. Add to the tier tables in `references/sources.md` with all required columns
4. Add rate limit entry to the rate limit table in Step 0.3
5. Add anti-block fallback entry to Section 51 (if applicable)
6. Add any relevant investigation-type references
7. Update self-test suite if the source enables new capabilities

### Source Changelog Template

```
Source: [name]
Status: ACTIVE | DEPRECATED | MOVED_TO_TIER2 | URL_CHANGED
Date checked: [UTC ISO 8601]
Previous URL: [old URL if changed]
New URL: [new URL if changed]
Reason: [why status changed]
```

### DRY Compliance Checklist

When adding new content to ANY file in this skill:

- [ ] Does this content already exist in another file? If yes, add a DRY Note reference instead
- [ ] Is this content referenced from SKILL.md? If not, add a reference
- [ ] Does this content follow the same format conventions as existing content?
- [ ] Are cross-references accurate (correct section numbers)?
- [ ] Is there a corresponding test prompt in §32 for this capability?

### Version Bump Criteria

The skill version number changes ONLY when explicitly authorized by the skill owner. Criteria for considering a version bump:

| Change Scope | Example | Version Impact |
|---|---|---|
| Typo fix, minor clarification | Fix a broken URL | Patch: 1.0 → 1.0.1 |
| New source added | Add a new Tier 1 source | Minor: 1.0 → 1.1 |
| New section added | Add §47 Anti-Block Protocol | Minor: 1.0 → 1.1 |
| Major restructure | Reorganize section numbering | Major: 1.0 → 2.0 |
| New investigation type | Add investigation type #18 | Minor: 1.0 → 1.1 |
| Breaking change | Remove or fundamentally change a section | Major: 1.0 → 2.0 |

**CRITICAL**: Never change the version without explicit authorization from the skill owner.

### Packaging and Distribution Checklist

When zipping or uploading the skill (Claude.ai Settings > Capabilities > Skills, Claude Code skills directory, or the API):

- [ ] The repo folder is `OSINT-Skill`; frontmatter `name` is kebab-case `osint-skill`. The linter reports the case difference as advisory; `bash scripts/package_strict.sh` creates the exact-case `osint-skill/` folder for strict platforms
- [ ] The package contains only `SKILL.md`, `LICENSE`, `references/`, and `scripts/`; no README, `.atl/`, `.env`, or local research files
- [ ] SKILL.md is named exactly `SKILL.md` (case-sensitive); no README.md inside the skill folder
- [ ] Frontmatter: `name` kebab-case ≤64 chars; `description` ≤1024 chars including WHAT + WHEN triggers; no XML angle brackets anywhere in the frontmatter
- [ ] Run `bash scripts/lint.sh` — it must exit 0 before packaging
- [ ] Run `echo "AKIAIOSFODNN7EXAMPLE" | python3 scripts/secret_scan.py` — the scanner must work before shipping
- [ ] `references/` and `scripts/` are included in the archive
- [ ] The version in `metadata.version` and the latest Changelog entry in SKILL.md match

### Changelog (canonical version history)

### v2.6.0 — Gap coverage (December 2026 practitioner audit)

Implements the confirmed gaps from the 2025-26 practitioner audit (Bellingcat 2026 toolkit, SANS OSINT Summit 2025/2026, GIJN) — value-filtered: only techniques practitioners demonstrably use that the skill lacked, all endpoints live-verified 2026-12-02. New sections: people-investigation.md §34.21 (Wikidata SPARQL entity pivots — wbsearchentities name→QID, handle and corporate-tree queries tested keyless, crowd-edit discipline) and geoint-forensics.md §20.1 (source-camera attribution — JPEG DQT carving script with encoder-chain digest logic, PRNU same-device workflow with PCE epistemics via pypi prnu). geoint-forensics.md: ACARS/datalink archives (airframes.io) and Bellingcat Turnstone beside §37 ADS-B; commercial SAR open data (Capella + Umbra, keyless) in §19; motion-photo container detection/carving in the metadata strip matrix; machine-proposal gate cross-ref on AI geolocation. investigation-protocols.md §57.4: machine-proposed geolocation/identification gate (Bellingcat Oct-2026 validation: LLM gains large, humans remain key). recon-pipeline.md §8.3: keyless ASN/IP enrichment table (RIPEstat datasets, PeeringDB API). people-investigation.md: Nostr NIP-05 resolution in §18, keyless payment-handle checks (cash.app 200/404 semantics, venmo.com public pages; v5 JSON API retired), Vinted/Wallapop marketplace traces in §34.12. reporting §39: Bellingcat auto-archiver. Source hygiene: BinaryEdge removed everywhere (binaryedge.io and app.binaryedge.io both 404) and replaced by CriminalIP in fallback tables; Bluesky row re-anchored to the public.api.bsky.app AppView after jetstream.fly.dev proved unreachable from some networks. Excluded for low verifiability or overlap: grep.app API (429), Image-Forensics-Framework (404), OpenOpps/OpenSecrets. scripts/check_sources.sh CORE_URLS extended with the new keyless endpoints.

Author: Jaime Restrepo — DragonJAR.

### v2.5.1 — Agent Skills guide compliance

Audit of `references/../SKILL.md` against *The Complete Guide to Building Skills for Claude* (Anthropic, January 2026). Fixes: `name` moved to kebab-case (`osint-skill`, the strict package already normalized it) so the repo now complies at source; description gained an explicit negative trigger (no credential testing, not for non-public data) and dropped the redundant "responds in the user's language" clause, which §0's Language Adaptation Rule already mandates; added an Examples block and a Troubleshooting block to SKILL.md, both recommended by the guide and missing before; the Reference Files table was rebuilt to remove nine rows that duplicated the §3 index (DRY) and to state *when* to load each remaining file; `scripts/lint.sh` gained Check 10, which enforces the guide's frontmatter rules deterministically (kebab-case name, description 1-1024 chars without angle brackets, compatibility 1-500 chars, license present, reserved words rejected). SKILL.md stays at 4,983 words, under the guide's 5,000-word ceiling, and the strict package still ships without README files. Reference headers and README badges bumped to 2.5.1. The folder/name case mismatch in the repo directory is reported as an advisory [INFO] line instead of a LOW finding: the guide's folder-match rule is soft, and the packaged folder matches exactly.

Author: Jaime Restrepo — DragonJAR.

### v2.5.0 — Acoustic GEOINT (§58) + Git History Identity (§59)

New sections: `references/geoint-forensics.md` §58 (aircraft Doppler-curve geolocation: physics, feasibility triage, ADS-B and DEM data sources checked 2026-12-02, fit verification and confidence grading, self-audit countermeasures; upstream solver `github.com/AlanBacker/audio-flyover-geolocation`, MIT) and `references/people-investigation.md` §59 (commit-email archaeology, numeric noreply-id pivot that survives renames, org roster against real committers, pickaxe and secret-scanning stack, evidence grading and ethics). Source hygiene: six dead entries removed (ransomware.live, WalletExplorer, PasteDump, ThreatMiner, CodeTabs, corsproxy.io), SecurityTrails URL fixed, CORS relay chain re-verified and reduced to two, eight sources added (OpenInfraMap, Global Fishing Watch, Hacker News via Algolia, F5Bot, WhoPostedWhat, PublicWWW, Web-Check, people-search brokers). New `scripts/check_sources.sh` classifies endpoints as ALIVE, BLOCKED, FLAKY, UNREACHABLE or DEAD. Lint Check 9 flags reference-header version drift. The strict package no longer ships README files.

Author: Jaime Restrepo — DragonJAR.

### v2.4.0 — Cross-Skill Value Integration + Testing Infrastructure

New reference files: `references/psychoprofile.md` (personality inference: MBTI/Big-Five behavioral markers, writing-style quantification, confidence per data-point count, stop-and-extract rule, ethics gate). investigation-protocols.md: §55 Skill Troubleshooting (problem-first error/cause/solution catalog), §56 Analytic Standards (ICD-203 likelihood bands, observation/inference/assessment taxonomy, ACH with deception hypothesis, 5W1H deliverability gate, counter-evidence protocol, independence test, source-laundering/currency-confusion/pivot-drift anti-patterns, per-datatype decay table, Admiralty grading), §57 Advanced Collaboration (swarm recipe with budget caps, insight rounds with abstraction escalation, Dossier Depth Score with stopping criteria, special-content evidence gates: fabricated-leak/audio-deepfake/screenshot/reverse-image-negative). crypto-threat-darkweb.md: §21.9 free wallet-clustering stack (WalletExplorer/OXT/Blockstream/mempool.space; common-input-ownership, consolidation, peel-chain heuristics; address-format decode; OFAC SDN gate), §21.10 fiat payment rails (IBAN mod-97, jurisdiction mismatch, EMI bank codes), ransomware leak-site feeds (ransomwatch/ransomware.live/RansomLook/DarkFeed), stealer family fingerprinting (StealC/Vidar/RedLine/Lumma), vendor alias crosswalk, keyword-variant watchlists + psbdmp, leak-claim verification gate. geoint-forensics.md: tiered clue-elimination cascade with negatives, falsification-before-caption, imagery dating (Sentinel-2/FIRMS/Esri Wayback), Overpass `around` pinning + country-sign shortcuts, C2PA provenance-vs-detection stack (hard/soft binding, detector-disagreement rule), quantified deepfake-audio indicators (4–8 kHz contrast, pitch jitter, codec/duration preconditions), platform metadata-strip matrix, grid-composite video tradecraft, evidentiary ordering + publication floor, MOVINT durable identifiers (ICAO hex/IMO/LEI) + dark-fleet verification gates + Equasis. people-investigation.md: pivot-priority ladder + 6 FP clustering traps, graph edge-provenance/temporal discipline + confirmed-only test, registry-variance corporate doctrine (company-number rule, charges, officer pivots, GLEIF, shell score), obfuscation-signal table, data-broker epistemics + FCRA gate, username-enum epistemics (cross-tool independence, distinctiveness grading, Holehe/Sherlock/Telegram/TikTok traps, GHunt sidecars), X/Twitter identifier persistence + memory.lol, Strava OSINT with ethics gate, investigator attribution surface + proportionate-posture tiers + 2026 platform access currency. recon-pipeline.md: §8.2 CORS proxy chain, §8.3 11-source subdomain/endpoint registry with Common Crawl dynamic index resolution, §8.4 persistent recon & delta diffing (stable store, body-hash wildcard detection, passive/active split), Shodan C2 query dictionary, Certstream+Levenshtein new-cert watch, SHARES_NS_WITH/SHARES_MX_WITH edges, Stage 5.1 CLI confirmation chain (httpx→naabu→nuclei→ffuf→byp4xx). phishing-advanced.md: composite SPF spoofability priority tree + RFC 7208 lookup budget + dead-include takeover, weighted typosquat risk matrix with pHash + takedown template. breach-waf-vuln.md: combolist-vs-breach discriminator + canary technique. email-phone.md: href/display-text mismatch check, auth-pass ≠ benign gate, GHunt enrichment. validators.md: Chinese-platform endpoints (Bilibili/Zhihu/Weibo with required headers + scoring), archive snapshot integrity (capture-spoofing, domain handoff, robots laundering, redundancy rule), source-currency convention with sunset table. wordlists.md: 41-dork Google catalog by risk tier (9 categories) + execution discipline, JARM/favicon pivot notes, suspicious-port watchlist. New scripts: `scripts/smoke_test.sh` (behavioral smoke tests: lint, scanner canaries, catalog-claim regression, README claims, budgets), `scripts/package_strict.sh` (kebab-case zip packager for strict platforms). SKILL.md: changelog relocated here (word headroom), numeric claims corrected (38 asset types, 20 fingerprints, 59 patterns), `license: Apache-2.0` frontmatter, abort/rollback block, router rows for new files. Also in v2.4.0: public-records acquisition loop (FOIA leverage kit + Brazil LAI stack with denial→action tree) in people-investigation §34.5; §53.5 Report Discipline (exposure risk score with independent-evidence combiner + $-loss model + hero tri-state, STIX 2.1 dossier schema, 10-section lead-sheet schema with 5-value verdict scale, prediction matrix + watch signals); claim-type triage for image verification; extended IdP probes (Seamless SSO Negotiate, MDI sensorapi, Okta OAuth client probing); bucket existence-vs-listing ownership gate; app-store impersonation checks; 4 wallet-address patterns in catalog+scanner (63/62); 23 new Tier-1 sources (ransom feeds, wallet clustering, East Asia/Brazil registries, rescue mirrors, MuckRock/RCFP, GDELT/api.data.gov, Equasis, Arctic Shift, memory.lol, GHunt, Fala.BR).

Author: Jaime Restrepo — DragonJAR.

### v2.3.0 — Spec Compliance, Language Adaptation, Integrity Fixes

Agent Skills spec: description rewritten to WHAT + WHEN trigger format under the 1024-char limit; added `compatibility` and `metadata` frontmatter. `name` matches the on-disk folder `OSINT-Skill` (linter enforces exact-case match). Added the Language Adaptation Rule (respond in the user's language; query in the target-optimal language). Fixed all orphaned cross-references (reliability tiers, output format, mislocated §40.x/§44/§51 pointers); resolved the §4 namespace collision; added §50 (Result Persistence) and §53 (Skill Maintenance) canonical numbers; swapped §31/§32 labels to match the reference file; reordered §22.4 and §49 for sequential numbering. Source-tier accuracy: SecurityTrails/FOFA/ZoomEye to Tier 2; HIBP corrected; PhoneInfoga fixed. DRY: removed duplicated execution plans, consolidated the LinkedIn strategy into §40.1, merged duplicate §43 threshold tables. `secret_scan.py`: deduped Mailgun, added 6 catalog patterns, efficient pruning, UTF-8. `lint.sh`: rewritten — portable; enforces namespace, cross-refs, frontmatter, name/folder identity, DRY. Retired stale guidance: Google `cache:`, LinkedIn public directory, "48-pattern" counts. §22.5 MENA + §22.6 Africa country pivots added.

Author: Jaime Restrepo — DragonJAR.

### v2.2.0 — DRY Refactoring + 3 New Capabilities

Progressive-disclosure refactor: 1,788 → ~500 lines; methodology moved to reference files with "See `references/<reference-file>.md` Section X" cross-references. New: §18.15 SOCMINT Deep Analysis, §34.20 Corporate Investigation, §54 Investigator OPSEC, investigation type #18 (Corporate). All existing sections verified intact. Author: DragonJAR SAS.
