# People Investigation, Verification Framework, and Enhanced Methodology

## 18. People and Social Media Investigation

### Username Enumeration
Tools: WhatsMyName (v2 — 640+ sites at whatsmyname.pro), Sherlock, Maigret, NameCheckup, Naminter (async, 730+ sites), social-analyzer (1000+ platforms, per-hit 0–100 confidence `rate`, `--filter good/maybe`, `--mode slow` for final confirmation passes).

**Cross-tool independence caveat:** a hit in three different tools is often ONE WhatsMyName rule firing three times, not three independent confirmations — the underlying check is the same HTTP probe. Treat N tools agreeing as ONE source; require platform-native confirmation (profile renders, distinct content) for each claimed account (§56.6 independence test).

**Distinctiveness-graded confidence:** a rare handle (`vex_morrowgate`) approaching machine-unique is a strong selector; `john123` proves nothing. Scale linkage confidence by handle entropy before counting a cross-platform match as evidence (§18.15.2 matrix).

**Tool-selection logic:** prefer Maigret over Sherlock for evidence work — Maigret returns *fields* (display name, numeric ID, creation date) not booleans, which feeds §18.15.4 lifecycle analysis directly. Generate variants from the subject's own naming habit (observed separator, capitalization, leet substitutions), not only the given string.

**Known tool traps:**
- Holehe's output begins with the developer's own signature credits (Twitter/GitHub/BTC lines) — a naive parser attributes them to the target. Strip header lines before parsing.
- Sherlock false-positive domains: boardgamegeek.com, clubhouse.com, linktr.ee, `en.wikipedia.org/wiki/Special:CentralAuth`, dailykos.com, mastodon.cloud, codesnippets.fandom.com — exclude or manually verify.
- Telegram returns HTTP 200 "Contact @user" pages for NON-EXISTENT usernames; TikTok returns 200 with "Couldn't find this account" — status-code-only checks lie on these platforms.
- Never infer a username from an email — only run enumeration on explicitly provided usernames (the email-local-part ≠ handle assumption fails constantly).

**GHunt (Google-account enrichment, absent from earlier revisions):** `ghunt email <address>@gmail.com` yields profile photo, name, last-edit timestamp, and — critically — JSON sidecars (`*_calendar.json`, `*_reviews.json`) enabling location intelligence: review-location clusters → home-base hypothesis, calendar timezones → travel pattern. Google-account scopes and tool maintenance vary; verify the current feature set before promising output. Feed findings into §18.15.2 as one platform row.

**X/Twitter identifier persistence:** the numeric user ID is permanent — resolve via `x.com/i/user/<id>`; it survives every rename. Archived t.co redirects preserve the handle at posting time: the same tweet ID resolving under two different handles = confirmed rename (username archaeology). memory.lol indexes username→account history. Numeric suffixes in handles are often postal codes, birth years, or area codes — cross-reference gazetteers before treating as noise.

**Strava / fitness OSINT:** public activity heat-maps reveal training locations; privacy-zone shape analysis (visible "hole" radius around a home) localizes residence within ~250–500 m even without exact pins; segment leaderboards leak names of users who liked/kudoed; club membership gives employer/school corroboration. Ethical gate: §47 applies — pattern-of-life inference from fitness platforms for private individuals requires proportionality review (stalking-adjacent).

**Payment-handle profiles (keyless, platform-native):** `https://cash.app/$<cashtag>` → 200 = live profile (display name, cashtag), 404 = free or nonexistent; `https://venmo.com/<handle>` → public profile page (the JSON API v5 public endpoint is retired — page view only); Zelle exposes no public profile surface (bank rail only). Handle existence ≠ identity — run §33 verification before linking it to the subject.
- **FootprintIQ** — scans 500+ platforms for username enumeration and profile verification
- **NameCheckr** — checks 56 sites simultaneously as secondary verification
- **osint-namecheckers-list** (GitHub) — curated master list of 50+ username checking tools
- **OSINTly** (osint.ly) — all-in-one platform for usernames, emails, domains, digital footprint
Technique: Cross-reference username across 600+ platforms simultaneously.

### Profile Picture and Face Search
Tools: PimEyes, FaceCheck.id, Exposing.ai, Azure Face API, Yandex Images, Google Images/Lens, TinEye, Copyseeker.

### Social Graph Analysis
Tools: Maltego, SpiderFoot, OSINT Industries.
- **OSINT Industries** (osint.industries) — real-time lookup: email, phone, username, crypto wallet → linked accounts (freemium, rising fast)
- **Lampyre** (lampyre.io) — desktop OSINT tool with graph visualization, timeline filtering, offline/online (paid)
- **Paliscope** (paliscope.com) — digital evidence analysis + AI visual pattern matching in images/videos (paid, LE-grade)
- **1 TRACE** (1trace.io) — OSINT investigations platform (paid)
Technique: Map relationships between accounts, identify clusters, find mutual connections.

### Email-Based People Search
Tools: Epieos, Holehe (check breached accounts), Clearbit, TruePeopleSearch.
Technique: Reverse email lookup to find associated accounts and profiles.

### LinkedIn Investigation
- Search techniques (free LI, Google dorking, Sales Navigator)
- Role priority tiers: P0 (CEO/CFO/CTO/CISO), P1 (VP/Director), P2 (Senior), P3 (Mid), P4 (Junior), P5 (IC)
- Sock puppet rules: <20 views/day throttle, separate browser profile
- Email-pattern derivation + breach cross-reference

### Social Media Platform-Specific
- Instagram: profile analysis, follower mapping, tagged locations
- X/Twitter: advanced search operators, timeline analysis, connected accounts
- Facebook: graph search, photo metadata, check-in history
- TikTok: video metadata, sound identification, creator analysis; tools: NicheProwler Profile Analyzer, TikSpyder, HackYourMom guide (Cerberus, MaigretBOT, Snoop bots)
- Reddit: post history, subreddit activity, account age analysis
- Bluesky: AT Protocol DID resolution, Lexicon API, firehose analysis; guide: OSINT Combine Bluesky Guide
- Threads: Meta ecosystem cross-referencing, account linking; guide: OSINT Combine "Pulling Threads"
- Mastodon/Fediverse: instance jurisdiction, WebFinger, FediSearch; tools: OSoMe (osome.iu.edu), instances.social directory
- Nostr: NIP-05 identity `<localpart>@<domain>` resolves keyless via `https://<domain>/.well-known/nostr.json?name=<localpart>` → pubkey + relay list (spec: nips.nostr.com/50; relay search per NIP-50). A non-resolving NIP-05 name means a DNS/hosting change, not necessarily a deleted account.
- **OSINT Combine** (osintcombine.com) — comprehensive social media investigation guides for all major platforms
- **ShadowDragon SocialNet** — enterprise platform capturing data from 200+ social networks
- **Social Links SL Professional** — deep analysis across social media, blockchains, messengers, dark web
- **HARPA AI** (harpa.ai) — browser agent combining automation + AI (GPT, Claude, Gemini, DeepSeek) for social media investigation
- **UserSearch 2.0** (usersearch.com) — next-gen OSINT platform with AI-powered investigations and enhanced data sources (paid)

### 18.6 Name Collision Scoring
When multiple search results share the same name, estimate the probability they refer to different people using this scoring algorithm:

| Factor | Weight | Collision Indicators |
|---|---|---|
| Name frequency in target country | +30 | Top-100 name in country's census = +30; top-1000 = +15; rare = +0 |
| Geographic mismatch | +25 | Different city/region from expected location |
| Age/birth year mismatch | +20 | >5 year difference from known/approximate age |
| Professional field mismatch | +15 | Different industry, role category, or skill set |
| Education mismatch | +10 | Different university, degree field, or graduation year |
| Social circle non-overlap | +15 | No shared connections, colleagues, or affiliations |

**Interpretation:** Score 0-15 = likely same person; 16-40 = ambiguous (require verification); 41+ = likely different person. When score is ambiguous, apply the "Rule of 3 for Person Attribution" from Section 2: require 3 independent weak signals or 1 strong + 1 weak before asserting linkage.

### 18.7 Systematic Web Search for Persons
Multi-query strategy to maximize coverage and minimize false positives:

1. **Exact name queries** (with and without quotes):
   - `"FirstName LastName"` and `"LastName, FirstName"`
   - Include known middle name/initial variants
2. **Context-bound queries** (add 1-2 known context terms):
   - `"FirstName LastName" "Company Name"`, `"FirstName LastName" "City"`
   - `"FirstName LastName" "University"`, `"FirstName LastName" "profession"`
3. **Date-range bounded** (when temporal context known):
   - `"FirstName LastName" after:2020-01-01 before:2024-12-31`
4. **Site-restricted** (for known affiliations):
   - `site:linkedin.com "FirstName LastName"`, `site:github.com "username"`
5. **File-type discovery** (documents that mention the person):
   - `"FirstName LastName" filetype:pdf filetype:doc filetype:xlsx`
6. **Iterative refinement**: Start broad with exact name, narrow by adding context terms as verified data emerges. Each confirmed fact becomes a filter for subsequent queries.
7. **Negation queries** (exclude known false positives):
   - `"FirstName LastName" -"other person same name" -"unrelated company"`

> **DRY Note:** The systematic search strategies above are the foundation for Section 40 (Person Investigation Query Orchestrator). For agent-driven investigations using any runtime environment, Section 40's phased approach takes precedence and incorporates these strategies into a structured pipeline with early-stop criteria. Use Section 18.7 as the reference methodology, Section 40 as the execution plan.

### 18.8 Email Inference for Person Investigation
When a target's email is unknown, derive candidate addresses and verify:

1. **Generate candidates** using 8 patterns from Section 17 (Email-Pattern Inference)
2. **Determine domain**: company website domain, university domain, personal email providers
3. **Verify candidates** (in order of reliability):
   - Check LinkedIn profile contact info (if publicly listed)
   - Use Holehe to check if email appears in breach data
   - Search GitHub commits for email patterns (git log format) — full recipe: §59
   - Search Google for the email string directly
   - Check RDAP/WHOIS records for domains the person owns
   - Use Epieos for cross-platform account discovery
4. **Domain-specific patterns** (for companies with known email format):
   - Use Hunter.io (Tier 2) to discover the corporate email pattern
   - Apply the pattern to derive the target's email
5. **Confidence**: Email confirmed in breach data = FIRM; email pattern inferred from company = TENTATIVE; email verified on 2+ platforms = FIRM; 3+ independent platform/breach confirmations = CONFIRMED

### 18.9 Phone Number Investigation Enhanced
Beyond basic carrier identification (Section 17):

- **International format handling**: Normalize to E.164 format before any lookup (+CC NDC SN)
- **VoIP detection**: Identify Google Voice, Skype, TextNow, other VoIP numbers (indicate lower confidence for identity linkage)
- **Area code mapping**: Cross-reference with target's known geographic locations; mismatch raises collision score
- **Carrier identification**: FreeCarrierLookup, NumlookupAPI (from Section 17); carrier country must match claimed nationality
- **Social media linkage via phone**: Many platforms allow account discovery by phone number (WhatsApp, Telegram, TrueCaller, Facebook). Use responsibly in investigative mode only.
- **Number portability check**: A number's area code may not reflect current location if ported; always verify with carrier data
- **Reverse lookup**: TrueCaller, ThatsThem, SpyDialer, Infobel — cross-reference 2+ sources before asserting ownership

> **DRY Note:** For the complete phone investigation methodology (international normalization, number classification, carrier portability, country-specific intelligence, spam/fraud scoring, phone-to-social-media correlation, and anti-hallucination rules), see `references/email-phone.md` Sections 17.5-17.7.

### 18.10 Background Verification Workflow
Systematic approach to verify claims made on resumes, profiles, or applications:

1. **Education verification**:
   - Cross-reference university name, degree, graduation year
   - Search LinkedIn alumni lists, university directories
   - Check Google Scholar for publications with institutional affiliation
   - Verify with institutional repositories or graduation databases where available

2. **Employment verification**:
   - Confirm employer, title, dates on LinkedIn + company website + press releases
   - Check SEC filings (for public companies), Crunchbase, Glassdoor
   - Verify via conference speaking history, published bylines with company affiliation
   - Cross-reference with GitHub commits using corporate email domain

3. **Certification verification**:
   - CompTIA: `https://www.comptia.org/certifications/verify`
   - Cisco: `https://www.cisco.com/web/learning/wwtraining/certifications/verify.html`
   - AWS: `https://aws.amazon.com/verification/`
   - Check vendor-specific verification portals for claimed credentials
   - Google dork: `"FirstName LastName" certification site:vendor.com`

4. **Location verification**:
   - Cross-reference stated city/region with social media check-ins, EXIF data, LinkedIn location
   - Timeline consistency: person should have plausible geographic progression
   - Check property records and business registries for address matches

5. **Confidence scoring for verified claims**: Each verified item follows Section 2 confidence levels. Single-source = TENTATIVE at best. Two independent sources = FIRM. Three+ = CONFIRMED.

---

## 33. False Positive Identification & Data Verification Framework

### 33.0 Pivot-Priority Ladder (identity linkage, highest signal first)

> **Confidence upgrade discipline (canonical reference: SKILL.md §2.1 + §2.3):** single source = TENTATIVE; two independent sources, OR 1 directly observed primary with verified provenance, = FIRM; three+ independent corroborations (with tier-quality rules in §2.3) = CONFIRMED. Any T5/T6-only claim stays TENTATIVE — see §33.2 downgrade rules.

When an identity pivot could go many ways, spend budget in this order:

1. **Numeric platform ID** (survives renames)
2. **Email in breach + registration records** (two-source confirmation)
3. **Phone with MNP-aware carrier inference** (§17)
4. **Unique username across platforms** (machine-unique selector)
5. **Distinctive username variant** (leet/separator habit)
6. **Display name + profile-photo hash** (visual continuity)
7. **Post-content fingerprint** (unique phrases, quotations, named entities)
8. **Temporal co-occurrence** (posts from the same city at the same time)
9. **Writing-style match** (stylometry — weak alone, strong with 3+ others)
10. **Generic username** (`john123` class — never sufficient alone)

**FP clustering traps (6):** kit-level similarity ≠ operator-level similarity (same phishing kit ≠ same phisher); shared hosting = shared tenant, not shared owner; recycled forum handles pass between operators; screenshot-watermark tools strip differently; automated translation inserts consistent style artifacts; paid "dossier" services resell the same stale profile to many buyers.

This section provides systematic methods to detect when OSINT results are incorrect, outdated, or refer to the wrong entity.

### 33.1 False Positive Triggers
Common indicators that a result may be a false positive:

| Trigger | Description | Action |
|---|---|---|
| Wrong age | Birth year or age range does not match known/approximate target age | Cross-verify with 2+ sources; apply name collision scoring (Section 18.6) |
| Wrong location | Person is in a city/region inconsistent with known locations | Check all geographic data points; minor relocation possible |
| Wrong profession | Career field, industry, or role does not match target | Likely different person if no overlap; investigate further |
| Name coincidence | Common name returns many results (e.g., "John Smith", "Carlos García") | Apply collision scoring; require 3+ corroborating signals |
| Common name collision | Multiple distinct people with identical name found | Flag all as TENTATIVE until disambiguated |
| Similar but different person | Names are very similar but not identical (e.g., different middle name) | Verify exact name match before asserting linkage |
| Deceased vs alive | Records indicate death but target is known to be alive (or vice versa) | Cross-reference obituary records, cemetery databases (Section 34) |
| Cached/outdated data | Information is from archived or indexed old pages | Verify with current sources; apply staleness check (Section 33.5) |

### 33.2 Verification Checklist (5-Step Process)
Apply this systematic checklist to every person-linked data point before reporting it as FIRM or CONFIRMED:

**Step 1: Cross-Reference Minimum 3 Independent Sources**
- Source independence: two pages from the same website = 1 source; same database scraped by different tools = 1 source
- Ideal: 1 social profile + 1 professional directory + 1 independent third-party record
- If only 1-2 sources available, cap confidence at TENTATIVE

**Step 2: Verify Temporal Consistency**
- Dates must form a logical timeline: education → employment → career progression
- No future dates, no employment before graduation (without explanation), no gaps contradicting known history
- Check that all sources reference the same time period

**Step 3: Verify Geographic Consistency**
- Listed locations (city, country, region) must be compatible with the target's known geography
- A person cannot be in Bogotá and Buenos Aires on the same day (unless documented travel)
- Cross-reference check-ins, EXIF locations, business registry addresses

**Step 4: Verify Relational Data**
- Connections, employers, education institutions should overlap across multiple sources
- Known associates should appear in the same context on 2+ platforms
- If a person claims to work at Company X, at least one other Company X employee should reference them

**Step 5: Apply "Rule of 3 for Person Attribution"**
- Require **3 independent weak signals** OR **1 strong + 1 weak** signal before asserting person linkage
- Strong signals: photo match, email confirmed on platform, government ID-linked record
- Weak signals: name match, same employer, same city, similar username
- See Section 2 (Confidence Levels) for the full rubric

### 33.3 Confidence Downgrade Rules
Specific rules for when to reduce confidence of an assertion:

| Trigger | Downgrade Action |
|---|---|
| Only 1 source supports the claim | CONFIRMED → FIRM, FIRM → TENTATIVE |
| Source is >2 years old with no recent corroboration | CONFIRMED → FIRM |
| Geographic data contradicts other verified facts | Any → TENTATIVE (flag for manual review) |
| New information contradicts previously confirmed data | CONFIRMED → FIRM; log the contradiction |
| Target's social media was deleted/became private | CONFIRMED → FIRM (if no cached verification) |
| Multiple people with same name found and not disambiguated | Any → TENTATIVE until collision resolved |
| Source URL returns 404 or significantly changed content | CONFIRMED → FIRM (if not re-verifiable) |

**Always annotate the downgrade reason** in the finding's evidence section.

### 33.4 Name Collision Detection
When search results return multiple people with the same name, systematically detect collisions:

1. **Check birth year**: If known, eliminate results with >3 year difference
2. **Check location**: Eliminate results from regions with no plausible connection
3. **Check profession**: Eliminate results in completely different fields (medical vs engineering)
4. **Check education**: Different university + different degree = likely different person
5. **Check associates**: No shared connections across social platforms = likely different person
6. **Check digital footprint size**: A prominent person has a large footprint; a private person has a small one
7. **Use Section 18.6 scoring**: Apply the name collision scoring algorithm systematically

### 33.5 Data Staleness Indicators
Detect when information may be outdated:

| Indicator | Detection Method | Risk Level |
|---|---|---|
| Broken links | URL returns 404/410; use Wayback to check when it was last live | High |
| Old dates | Publication date >3 years ago, no recent updates | Medium |
| Platform account deletion | Social media profile no longer exists or returns "not found" | High |
| Employer change | Person listed at Company A but LinkedIn shows Company B | Medium |
| Old email domain | Email uses a domain that was acquired/redirected | High |
| Cached-only results | Results only exist in web archives, not live pages | High |
| No recent activity | Last social media post >2 years ago, no recent mentions | Low-Medium |

**Handling stale data**: Always note the last-known-valid date. If data is stale, downgrade confidence and attempt to verify with current sources.

### 33.6 Verification Workflow for Person Investigation
Step-by-step process for each data point discovered during person investigation:

```
FOR EACH data point (name, email, phone, employer, location, etc.):

1. RECORD: Source URL, timestamp, raw content (hash it)
2. CLASSIFY: Is this a strong signal or weak signal?
3. CROSS-REF: Find 2+ independent sources that confirm
4. TIMELINE-CHECK: Does this data fit the known chronological timeline?
5. GEO-CHECK: Does this data fit known geographic context?
6. RELATION-CHECK: Does this data align with known associations?
7. COLLISION-CHECK: Could this be about a different person with same name?
8. STALENESS-CHECK: Is this source current and accessible?
9. CONFIDENCE: Assign TENTATIVE / FIRM / CONFIRMED
10. DOCUMENT: Record all checks in finding evidence
```

**Output**: Each finding includes verification status, confidence level, and a link to each corroborating source.

---

## 34. Person Investigation - Enhanced Methodology

This section expands on Section 18 with specialized resources, deep-dive techniques, and region-specific tools for thorough person investigation.

### 34.1 Name Variation Systematic Approach
Handle name variations methodically to maximize search coverage:

**Accent normalization** (for Latin names): Search both accented and non-accented forms:
- á→a, é→e, í→i, ó→o, ú→u, ü→u, ñ→n
- Example: "José González" also search "Jose Gonzalez"
- Example: "Muñoz" also search "Munoz"
- Example: "Pérez" also search "Perez"

**Alternate spellings**: Search common transliterations and spelling variants
- Common: Stevens/Stephens, Schmidt/Schmitt, Catherine/Katherine
- Cross-lingual: Jorge/George, Mohammed/Muhammad/Mohamed, Wojciech/Adalbert
- Hyphenated: "García-López" also search "Garcia Lopez", "Garcia-Lopez"

**Married names**: Search both maiden and married names, including hyphenated combinations
- Check wedding announcements, social media name changes, professional directory updates

**Abbreviations and nicknames**:
- William → Will, Bill, Liam; Elizabeth → Beth, Liz, Eliza
- Check multiple platforms for different name forms

**Common name collision scoring**: Use the Section 18.6 algorithm. For Latin American names specifically, surnames like Hernández, García, López, Martínez, González, Rodríguez are extremely common — always apply collision scoring.

### 34.2 Latin American OSINT Resources

> **DRY Note:** Comprehensive country-specific OSINT resources (government, corporate, identity, directories, media, academic) for Colombia, Mexico, Argentina, Chile, Peru, Panama, Spain, Brazil, and other countries are consolidated in `references/crypto-threat-darkweb.md` §22.3 (Country-Specific Pivots, including §22.4 Asia-Pacific, §22.5 MENA, §22.6 Africa) and in §40.6.5 (Country-Specific Source Pivots table) in this file. This section references those canonical sources and adds person-investigation-specific resources not covered there. To add a new country, copy the template format from any existing entry and fill in the sources.

**Person-Investigation-Specific Resources (by Country):**

**Colombia** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- CvLAC: `https://scienti.minciencias.gov.co` — academic publications, researcher profiles, institutional affiliations (person-investigation-specific)
- LinkedIn Colombia dorks: `site:co.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Mexico** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- LinkedIn Mexico dorks: `site:mx.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Argentina** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- LinkedIn Argentina dorks: `site:ar.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Chile** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- LinkedIn Chile dorks: `site:cl.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Peru** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- LinkedIn Peru dorks: `site:pe.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Spain (EU - GDPR considerations)** (see `references/crypto-threat-darkweb.md` §22.3 for government, professional, and general directories):
- LinkedIn Spain dorks: `site:es.linkedin.com "FirstName LastName"` — country-specific LinkedIn search

**Brazil** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- Lattes Platform: `https://lattes.cnpq.br` — academic CV platform, researcher profiles (person-investigation-specific)
- LinkedIn Brazil dorks: `site:br.linkedin.com/in/ "FirstName LastName"` — country-specific LinkedIn search

**Panama** (see `references/crypto-threat-darkweb.md` §22.3 for government, corporate, and general directories):
- LinkedIn Panama dorks: `site:pa.linkedin.com/in/ "FirstName LastName"` — country-specific LinkedIn search

### 34.3 Academic & Research Search
Discover academic footprint to verify credentials and find additional identifiers:

| Source | URL/Access | Best For |
|---|---|---|
| Google Scholar | `scholar.google.com` | Publications, citations, co-authors, institutional affiliation |
| ORCID | `orcid.org` | Author identifier, publication list, employment, education |
| ResearchGate | `researchgate.net` | Publications, research interests, institutional connections |
| Academia.edu | `academia.edu` | Papers, research interests, academic network |
| Semantic Scholar | `semanticscholar.org` | AI-powered paper search, citation graph |
| Scopus | `scopus.com` (paid/academic) | Author profiles, citation metrics, h-index |
| Web of Science | `webofscience.com` (paid/academic) | Author profiles, journal impact |
| Dialnet | `dialnet.unirioja.es` | Spanish/Latin American academic publications |
| Redalyc | `redalyc.org` | Latin American open-access journals |
| SciELO | `scielo.org` | Latin American and Ibero-American scientific literature |
| Institutional repositories | University-specific | Theses, dissertations, technical reports |

**Technique:**
1. Search Google Scholar for `"FirstName LastName"` + known institution
2. Find ORCID ID from publication metadata → verified identity profile
3. Cross-reference co-authors as potential associates
4. Check institutional repositories for theses (often include CV with personal details)
5. Verify claimed degrees against university graduation records

### 34.4 Professional & Employment Deep Dive
Verify employment history and professional credentials:

- **Glassdoor/Indeed**: Employee reviews, salary data, company timeline verification
- **LinkedIn endorsements & skills**: Endorsement patterns reveal true expertise vs. padded profiles
- **Professional association directories**: Bar associations, medical boards, engineering councils
- **Certification verification** (see Section 18.10 for URLs): CompTIA, Cisco, AWS, Microsoft, Google Cloud, PMP, CISSP, CISM
- **Continuing education records**: Webinars, conference attendance, CPE credits
- **Conference speaking history**: Sessionize, conference archives, YouTube conference channels
- **Published bylines**: Articles in industry publications with company affiliation

### 34.5 Government & Public Records
Access official records for verification:

- **Court records**: PACER (US), BOE (Spain), individual country judicial systems — search by name for civil/criminal cases
- **Property/real estate records**: County recorder (US), Catastro (Spain), cadastro.gov.br (Brazil), land registry offices
- **Business registry cross-referencing**: Confirm business ownership, board memberships, registered agents
- **FOIA/public info requests**: INFOMEX (Mexico), US FOIA, EU access to documents, transparency portals

**Public-records acquisition loop (when the record isn't published, force it into existence):**
1. Check active-transparency first (already-public portals: US data.gov/APIs, Brazil Portal da Transparência/PNCP, EU open-data portals) — a filed request for public data signals ignorance and burns goodwill.
2. Search prior responses before filing: MuckRock's request archive, Achados e Pedidos (Brazil), agency FOIA logs — prior responses teach the agency's internal vocabulary, which makes YOUR request precise.
3. File via the official channel (FOIA.gov / Fala.BR / e-SIC / INFOMEX / agency portal). Keep scope narrow, name date ranges and record types.
4. Leverage kit: fee-waiver justification (news-media/public-interest category), expedited-processing grounds (urgency to inform the public), know the appeal deadline per jurisdiction (US federal 90 days; states vary — NJ OPRA 45d, NY FOIL 30d).
5. Denial→action tree: generic denial → refile narrower; "analysis required" → appeal (agencies cannot lawfully refuse for requiring analysis); personal-data redaction → appeal with proposed redaction scope; silence → administrative reclamação/complaint; Brazil CGU/CMRI 4-level appeal chain.
6. Redaction challenges: know the 9 US FOIA exemptions and their misuse patterns; Brazil LAI Art. 31–33 equivalents.
7. Brazil LAI stack specifics: Fala.BR is the filing portal; DataJud (CNJ API) for court cases; e-SAJ/PJe for state dockets; CruzaGrafos for network analysis over 89M+ public records; Querido Diário for municipal official gazettes; Câmara/Senado open APIs for legislative records; Lista Suja (slave-labor employers) and IBAMA/CAR/MapBiomas for environmental records; Hemeroteca Digital for OCR'd historical newspapers.
- **Campaign contributions/political donations**: FEC (US), electoral commission records by country
- **Voting records**: Where publicly available (jurisdiction-dependent)

### 34.6 Digital Content & Online Presence
Map a person's digital footprint across content platforms:

- **Blog analysis**: Medium, Substack, WordPress, Blogger, Ghost — search by name and username
- **Podcast appearances**: Listen Notes, Spotify podcast search, Apple Podcasts, YouTube podcast appearances
- **YouTube channel/video analysis**: Channel ownership, video content, comments, playlist subscriptions
- **Forum participation**: Reddit post history, Stack Overflow (Stack Exchange network), Quora answers, specialized forums
- **Online review presence**: Amazon reviewer profile, Google Reviews, Yelp, Trustpilot, TripAdvisor
- **Crowdfunding campaigns**: GoFundMe, Kickstarter, Indiegogo — campaign creation or donations
- **Domain ownership**: RDAP/WHOIS records for domains registered to target's name or email

### 34.7 Genealogy & Family Connections
Discover family relationships and historical records:

| Source | Best For |
|---|---|
| FamilySearch | `familysearch.org` — free family tree, census records, vital records |
| Geneanet | `geneanet.org` — European-focused genealogy, family trees |
| Geni.com | Collaborative family tree, notable family connections |
| WikiTree | `wikitree.com` — single collaborative family tree |
| Find a Grave | `findagrave.com` — cemetery records, obituaries, family links |
| Obituary archives | Legacy.com, newspaper archives, funeral home websites |
| Wedding announcements | Newspaper archives, The Knot, local newspaper society pages |
| Census records | Ancestry.com, FamilySearch, national archives (varies by country) |

**Caution**: Genealogy records can introduce false positives. Always cross-reference with other verified data before asserting family relationships.

### 34.8 Temporal Analysis
Reconstruct timelines to verify consistency and identify gaps:

- **Timeline reconstruction**: Build a chronological list of all events (education, employment, location changes, publications, social media milestones)
- **Social media post frequency analysis**: Sudden stops may indicate life changes; sudden starts may indicate account takeover or new user
- **Career timeline verification**: LinkedIn vs. press releases vs. SEC filings vs. conference records — dates must align
- **Location timeline**: Cross-reference check-ins, EXIF data, and stated locations to build a geographic timeline
- **Digital timeline**: Domain registration dates, first social media post, earliest GitHub commit, first publication

### 34.8.1 Geographic-Professional Triangulation (MANDATORY for international targets)

When investigating persons in Latin American countries, name collisions are extremely common due to shared surname patterns (González, García, Rodríguez, Martínez, Hernández, López) and limited digital footprints. Apply this triangulation BEFORE merging data from multiple sources:

**The "3-Circle" Test:**
1. **Geographic Circle**: Do all sources place the person in the same geographic area? (city, province, country)
   - City A + Province B = CONSISTENT
   - City A (Country X) + Country Y = INCONSISTENT → investigate further

2. **Professional Circle**: Do all sources describe compatible professional activities? (industry, role level, expertise)
   - "Abogado" + "Ingeniero Electrónico" + "Perito Informático" = CONSISTENT (dual career)
   - "Doctor" + "Ingeniero" + no overlap = INCONSISTENT → likely different people

3. **Temporal Circle**: Do dates form a logical progression?
   - University 2015-2020 → Job at Company 2020-2023 → Current role 2023-present = CONSISTENT
   - Graduated 2020 → Employed since 2015 = IMPOSSIBLE → different person

**Full Legal Name Discovery:**
Latin American business registries (Registro Público, Junta Comercial, Superintendencia) often store full legal names including ALL middle names that are abbreviated or omitted on social media:
- Registry: "FirstName MiddleName LastName" (full legal name)
- LinkedIn: "FirstName LastName" (middle name omitted)
- This is EXPECTED behavior, NOT a collision indicator
- Apply Entity Resolution Graph (Section 34.19) to confirm linkage

**Registry Name Disambiguation Protocol:**
When a registry reveals a longer legal name than the social media name:
1. Check if profession, city, and date-of-birth range are compatible
2. Search social media for the FULL legal name — if found, CONFIRMED same person
3. If not found on social media under full name, use ERG (Section 34.19) with evidence_score >= 30 (FIRM)
4. In the report (rendered in the user's language), note: "Full legal name per registry: [full name]. Social media uses the shortened version: [short name]. Confidence: [level]"

### 34.9 Location & Geographic Tracking
Aggregate location data from multiple sources:

- **Geotagged posts**: Instagram, Twitter/X, Flickr — extract and plot on timeline
- **Check-in history**: Facebook Places, Swarm/Foursquare, Google Maps reviews
- **IP geolocation from metadata**: Email headers, forum posts, blog comments — approximate but useful for country/city level
- **Known addresses**: Property records, business registries, RDAP/WHOIS contacts, LinkedIn listed location
- **Utility records**: Where publicly available (varies by jurisdiction)
- **Travel patterns**: Social media posts across different locations over time; visa/travel records (where accessible)

### 34.10 Dating App Investigation
Techniques for identifying and verifying identities on dating platforms:
- **Tinder/Bumble/Hinge/OkCupid**: Phone number registration search to identify associated profiles
- **Match Group cross-platform analysis**: detect repeat offenders across Tinder, Hinge, POF via OSINT Industries UnHinged methodology
- **Social Catfish** — purpose-built for verifying dating app identities (name, email, phone, username, image)
- **OSINT Team "It's a Match!" guide** — profile analysis techniques, sock puppet detection, information extraction from dating profiles
- **Caution**: Many platforms restrict search; use only passive observation and public profile data

### 34.11 Gaming Platform OSINT
Turn gamertags and gaming profiles into intelligence:
- **Steam**: profile activity, game library, friends list, trade history, linked accounts; investigation guide via Saad Sarraj method
- **PlayStation/Xbox**: profile discovery, linked accounts, activity history; Digital Footprint Check investigation techniques
- **Roblox**: platform artifacts, chat logs, session data, account linking (MDPI academic research)
- **IACPCyberCenter**: training resource for uncovering subject identification and digital footprint tracing on gaming platforms
- **Discord gaming links**: gaming profiles frequently link to Discord servers — cross-reference gamertag with Discord presence

### 34.12 E-Commerce & Review OSINT
- **Amazon**: seller profiles, review history, shipment origins, wishlists, linked accounts (Jake Creps guide)
- **Epieos**: finds related Google Reviews for a target — reveals physical locations, business associations, activity patterns
- **Fakespot**: analyzes Amazon/eBay/Walmart reviews for authenticity — fake review detection, reviewer profiling
- **ReviewMeta**: Amazon review auditor filtering suspicious reviews — identify reviewer identities and patterns
- **MercadoLibre**: profile analysis, review patterns, purchase history indicators
- **Vinted**: seller listings, ratings, item history and location traces via public API — `github.com/EchterAlsFake/Vinted_OSINT` (pip installable; verified 2026-12-02)
- **Wallapop**: public seller pages — bot-walled (HTTP 403 to curl); browser view only, confirm the profile renders natively before citing

### 34.13 Academic Verification (Enhanced)
Beyond the sources in Section 34.3, additional verification tools:
- **OpenAlex** (openalex.org) — fully open academic knowledge graph: author profiles, institutions, concepts, free alternative to commercial DBs
- **DBLP** (dblp.org) — computer science bibliography: comprehensive publication profile, co-author graph
- **CrossRef** (crossref.org) — DOI resolution: trace author identities, find corresponding author emails, map institutional affiliations
- **GPTZero** (gptzero.me) — detect AI-generated text in academic papers or publications to verify authenticity
- **Scopus Author ID** — Elsevier's author identification with citation metrics and h-index
- **ResearcherID (Web of Science)** — Clarivate author identification with cross-database profiles (Reuters sold the franchise in 2016)

### 34.14 AI-Powered Investigation Techniques
Framework for leveraging AI in OSINT investigations:
- **Molfar OSINT AI Guide** (molfar.com) — automated data searching, NLP-based analysis, AI-driven entity extraction
- **PacketLabs LLM OSINT Framework** — practical methodology for ChatGPT/LLM-assisted data gathering and pattern recognition
- **The-Osint-Toolbox/AI-Resources** (GitHub) — curated AI tools for OSINT: web scraping + summarization, prompt libraries
- **GPTZero** — detect AI-generated text in OSINT-collected content (social media posts, reviews, communications)
- **Talkwalker + Hootsuite AI** — AI-powered social media monitoring with trend detection, sentiment analysis, influencer mapping
- **Caution**: AI tools may hallucinate — always verify AI-generated leads with primary sources before reporting

**AI Investigation Platforms:**
- **SL Crimewall** (Social Links, sociallinks.io) — Frost & Sullivan 2025 market leader for full-cycle OSINT automation
- **Innsight** (innefu.com) — AI-powered OSINT platform for threat detection
- **ShadowDragon** (shadowdragon.io) — social media intelligence + dark web monitoring
- **MCP-based investigation**: Use Model Context Protocol servers to connect LLMs directly to OSINT tools (Shodan, VirusTotal, HIBP) for autonomous agent-driven investigations (see Section 38)

### 34.15 Digital Footprint Aggregation
Consolidate findings across platforms:
- **IntelTechniques Search Tool** (inteltechniques.com/tools) — Michael Bazzell's free toolset: search by name, email, phone, username, address across hundreds of sources
- **OSINT Navigator** (indicator.media) — search 7,500+ OSINT tools to find the right one for any investigation
- **jivoi/awesome-osint** (GitHub) — continuously updated master list of OSINT tools by category
- **OSINT Framework** (osintframework.com) — categorized collection of tools and resources by investigation type
- **SkipTracer** (GitHub) — discover public info from email/phone/name via search engines, social media, breach DBs

### 34.16 Investigation Platforms Summary
| Platform | Type | Cost | Best For |
|---|---|---|---|
| OSINT Industries | Web | Freemium | Real-time email/phone/username lookup |
| Lampyre | Desktop | Paid | Graph viz, timeline analysis, offline work |
| Paliscope | Desktop | Paid | Visual pattern matching, LE investigations |
| 1 TRACE | Web | Paid | Comprehensive OSINT investigations |
| Social Links | Enterprise | Paid | Full-cycle OSINT automation |
| ShadowDragon | Enterprise | Paid | Social media + dark web monitoring |
| UserSearch 2.0 | Web | Paid | AI-powered enhanced data sources |
| Trace Labs | Nonprofit | Free | OSINT for missing persons (tracelabs.org) |
| Nixintel | Blog | Free | Open-source OSINT methodology (nixintel.info) |

### 34.17 Browser Investigation Extensions
Essential browser extensions for OSINT person investigations. For the complete toolkit with chain-of-custody capabilities, see Section 39 in `references/reporting-bugbounty.md`.

Person-investigation-specific highlights:
- **Hunchly 2.0** (hunch.ly) — auto-captures every page visited with URLs, timestamps, hashes (paid $99+)
- **Vortimo** (vortimo.com) — auto-extracts info from names/phone/email on visited pages
- **RevEye** — reverse image search across multiple engines simultaneously (free)
- **Exif Viewer** — view EXIF metadata of images directly in browser (free)
- **Forensic OSINT Extension** (forensicosint.com) — court-ready evidence capture (paid)

> **DRY Note:** The canonical no-login LinkedIn execution strategy is §40.1 (LinkedIn Without Login Strategy) in this file. Do not duplicate the workflow here.

### 34.18 LinkedIn Investigation Without Authentication
When authenticated LinkedIn access is unavailable (the most common scenario for AI agents), use §40.1.

**Critical Rule**: NEVER report data that requires login to verify. If a snippet shows only partial info (e.g., "Experience: Company A + 2 more"), report ONLY what is visible and explicitly note the limitation. See Anti-Patterns #26 (inferring hidden LinkedIn data) and #27 (profile conflation) in `references/reporting-bugbounty.md` §31.

---

### 34.19 Entity Resolution Graph

When multiple profiles, accounts, or records are found during a person investigation, the Entity Resolution Graph (ERG) systematically determines whether they refer to the same person or different individuals. This goes beyond the name collision scoring in Section 18.6 by creating an explicit graph of connections and evidence. For notable people and organizations, resolve canonical identifiers and sameAs links first with the Wikidata SPARQL pivots in §34.21.

#### Edge Provenance & Temporal Discipline (graph hygiene)

- Provenance lives on the EDGE: every edge carries source + timestamp + Admiralty grade + confidence — the claim is the relationship, not the node.
- Temporal validity on every edge: two directors five years apart are NOT connected during each other's tenure; an untimed graph silently asserts they are. Date-stamp edges; expired edges move to an `inactive` set (kept for history, excluded from inference).
- **Confirmed-only view test:** if your conclusion collapses when dotted edges are hidden, it was an artefact of your weakest links — report the confirmed-only conclusion.
- Degree vs betweenness: the frontman/figurehead sits at high degree; the real principal at moderate degree + HIGH betweenness (the bridge). A betweenness centrality pass on the confirmed-only graph is often the fastest principal-hunt.
- Person ≠ account: model `Person —operates→ Account` explicitly; merging them makes de-anonymization claims unfalsifiable.

#### Construction Process

> **Important — Score direction note:** The ERG similarity score (this section) operates in the **opposite direction** from the §18.6 Name Collision Scoring algorithm. In §18.6, a *higher* score means *more likely different person* (collision score). In the ERG, a *higher* score means *more likely same person* (similarity score). When using both, convert appropriately: ERG score 60+ = same person ≈ §18.6 score <16.

**Step 1: Node Creation**
Create a node for each distinct profile/record found:
```
Node: P1
  Type: LinkedIn Profile
  URL: https://linkedin.com/in/username
  Data: Name, Title, Company, Location, Photo_hash
  Sources: [Google SERP snippet]

Node: P2
  Type: GitHub Profile
  URL: https://github.com/username
  Data: Name, Email, Location, Bio, Repositories
  Sources: [GitHub page scrape]

Node: P3
  Type: Academic Record
  URL: https://scholar.google.com/citations?user=ID
  Data: Name, Institution, Field, Publications
  Sources: [Google Scholar page]
```

**Step 2: Edge Creation (Evidence Linking)**
For each pair of nodes, check for linking evidence:

| Evidence Type | Strength | Examples |
|---|---|---|
| **STRONG: Same unique identifier** | CONFIRMING | Same email, same phone, same photo hash, same ORCID, same government ID |
| **STRONG: Mutual exclusive data** | CONFIRMING | Same rare name + same niche expertise + same small city |
| **MEDIUM: Corroborating identifiers** | SUPPORTING | Same first+last name, same city, same industry, similar username |
| **MEDIUM: Temporal correlation** | SUPPORTING | Account creation dates consistent with biographical timeline |
| **WEAK: Single matching attribute** | INSUFFICIENT | Same first name only, same city only, same employer only |
| **CONFLICT: Contradictory data** | SEPARATING | Different birth years, different countries, impossible timeline |

**Step 3: Graph Resolution Algorithm**

```
FOR EACH pair of nodes (A, B):
  evidence_score = 0

  // Strong evidence (each +40)
  IF A.email == B.email: evidence_score += 40
  IF A.phone == B.phone: evidence_score += 40
  IF A.photo_hash == B.photo_hash: evidence_score += 40
  IF A.username == B.username (on different platforms): evidence_score += 30

  // Medium evidence (each +20)
  IF A.name == B.name: evidence_score += 20
  IF A.city == B.city: evidence_score += 15
  IF A.employer == B.employer: evidence_score += 20
  IF A.university == B.university: evidence_score += 15
  IF A.industry == B.industry: evidence_score += 10

  // Weak evidence (each +5)
  IF A.age_range overlaps B.age_range: evidence_score += 5

  // Conflict detection (each -50, requires BOTH profiles to have known data)
  IF A.birth_year conflicts B.birth_year (>5yr diff) AND both known: evidence_score -= 50
  IF A.location_conflicts B.location (impossible overlap) AND both known: evidence_score -= 50
  IF A.gender != B.gender AND both known AND neither is "unknown": evidence_score -= 50

  // Resolution
  IF evidence_score >= 60: SAME_PERSON (CONFIRMED)
  IF evidence_score >= 30: LIKELY_SAME (FIRM) — requires manual review
  IF evidence_score >= 10: POSSIBLE_SAME (TENTATIVE) — insufficient, keep separate
  IF evidence_score < 10: DIFFERENT_PERSON — high confidence separation
  IF 2+ conflicts triggered: DIFFERENT_PERSON regardless of positive score (single uncertain conflict does NOT override strong positive evidence)
```

**Step 4: Confidence Assignment**

| Resolution | Confidence | Required For |
|---|---|---|
| SAME_PERSON (>=60 score) | CONFIRMED | Can merge data from both nodes |
| LIKELY_SAME (30-59 score) | FIRM | Report as probable same person, flag for manual verification |
| POSSIBLE_SAME (10-29 score) | TENTATIVE | Report as "possible match, unverified" — do NOT merge data |
| DIFFERENT_PERSON (<10 or conflict) | CONFIRMED SEPARATE | Explicitly discard as false positive |

**Step 5: Output Format**

```
ENTITY RESOLUTION REPORT:
  Nodes analyzed: [count]
  Resolved clusters:
    Cluster 1 (SAME_PERSON, CONFIRMED):
      - P1 (LinkedIn) <---> P2 (GitHub) <---> P3 (Scholar)
      Linking evidence: same email, same name, same institution
    Cluster 2 (POSSIBLE_SAME, TENTATIVE):
      - P4 (Twitter) <?> P5 (Facebook)
      Linking evidence: same name, same city — insufficient for merge
    Discarded (DIFFERENT_PERSON):
      - P6 (Instagram): different age, different country
```

### ERG Anti-Hallucination Rules

1. **NEVER merge nodes without evidence.** Even if two profiles share a name, do NOT combine their data unless the ERG score meets the threshold.
2. **Photo matching is NOT face recognition.** If the agent cannot perform actual face comparison (no VLM/image_analysis tool), photo similarity cannot be used as STRONG evidence. Report "photo comparison: requires manual verification."
3. **Username matching has false positive risk.** Same username on different platforms is SUPPORTING evidence (not CONFIRMING) — many people share usernames without being the same person.
4. **Email is the strongest digital identifier.** A verified email on two different platforms is the strongest digital linking evidence available without biometrics.
5. **Report resolution confidence separately from finding confidence.** "These two profiles are CONFIRMED the same person" (entity resolution confidence) is independent from "this person works at Company X" (finding confidence).

---

## Temporal Intelligence (Expanded)

### Anomaly Detection

Beyond the timeline reconstruction in Section 34.8, these specific patterns indicate data quality issues:

| Anomaly Type | Pattern | Possible Causes | Action |
|---|---|---|---|
| **Simultaneous employment** | Person listed at Company A and Company B during same period (no part-time/consulting context) | Profile conflation, outdated data, LinkedIn error | Do NOT merge; flag as contradiction (Section 42) |
| **Education-employment overlap** | Degree completion date AFTER employment start at a company requiring that degree | Resume inflation, data entry error | Downgrade education confidence to TENTATIVE |
| **Platform anachronism** | Account on a platform created BEFORE the platform existed (e.g., Instagram account from 2008, launched 2010) | Fake profile, data corruption | Mark as high-risk false positive |
| **Impossible geography** | Person in City A and City B on same day with no travel context | Profile conflation, VPN usage, data error | Apply collision scoring (Section 18.6) |
| **Age-date mismatch** | Graduated university at age 12, or employed at age 8 | Name collision (junior/senior), data error | Apply collision scoring |
| **Career regression** | CTO to Junior Developer to CTO (without context like career change) | Profile conflation, multiple people | Check for name collision |
| **Social media velocity anomaly** | 10,000 posts in first month then silence | Bot account, purchased account, data error | Flag as suspicious |
| **Email breach timeline gap** | Email appears in 2015 breach, then no activity until 2023 breach | Account abandoned and re-registered, or different person | Cannot confirm same owner across gap |

### Timeline Consistency Rules

1. **Education before employment** (in the same field): Expected. If reversed without explanation, flag.
2. **Employment gaps <3 months**: Normal (job search). Gaps >12 months: noteworthy but not suspicious.
3. **Career progression**: Generally should move sideways or upward. Sudden downward move without explanation: note but do not flag.
4. **Age-graduated constraints**:
   - Bachelor's degree: typically age 21-25 (varies by country)
   - Master's degree: typically 23-28
   - PhD: typically 26-33
   - 10+ years experience at age 25: impossible: profile conflation
5. **Account age vs. claimed age**: Social media account created after the person's claimed birth year is normal. Account created BEFORE birth year: impossible.

---

## Native-Only Playbooks for Person Investigation

### Quick Playbook (§40 Quick depth budget: 10 queries — max 7 web_search + 3 web_scrape)

When the agent has ONLY `web_search` + `web_scrape` (no http_request, no MCP, no code_exec):

```
QUICK PERSON INVESTIGATION (native-only)

STEP 1 — Anchor Discovery (5 web_search calls):
  Query 1: "FirstName LastName" (exact match, with quotes)
  Query 2: "FirstName LastName" "City" OR "Country"
  Query 3: site:linkedin.com/in/ "FirstName LastName"
  Query 4: site:github.com "FirstName LastName" OR site:x.com "FirstName LastName"
  Query 5: "FirstName LastName" "Company" OR "University" (if known)

STEP 2 — SERP Snippet Extraction (zero web_scrape needed):
  From search results, extract:
  - LinkedIn headline (name + title + company)
  - GitHub username and repo topics
  - Social media profile URLs from result snippets
  - Any news/article mentions with context

STEP 3 — Profile Deepening (3 web_scrape calls):
  Scrape 1: Best LinkedIn result URL from Step 1 (extract headline, location, experience visible)
  Scrape 2: Best GitHub/profile result URL (extract bio, location, repos)
  Scrape 3: Most relevant article/news result URL (extract context about person)

STEP 4 — Cross-Reference (2 web_search calls):
  Query 6: Discovered username from Step 2 across platforms
  Query 7: "FirstName LastName" -"known false positive" (negation)

OUTPUT: Quick report with CONFIRMED/TENTATIVE data, blocked sources, next steps
```

### Standard Playbook (§40 Standard depth budget: 25 queries — max 18 web_search + 7 web_scrape)

```
STANDARD PERSON INVESTIGATION (native-only)

STEP 1 — Broad Discovery (6 web_search calls):
  Query 1-3: Exact name + accent variants + nickname variant (Section 40.3)
  Query 4: site:linkedin.com/in/ "FirstName LastName"
  Query 5: "FirstName LastName" "City" "Country" (context-bound)
  Query 6: site:github.com OR site:scholar.google.com "FirstName LastName"

STEP 2 — SERP Analysis + Source Selection:
  From all results, identify:
  - Top 3 most relevant profiles (LinkedIn, GitHub, academic)
  - Any news/article mentions
  - Social media profiles
  Rank by Section 43.2 quality score

STEP 3 — Profile Extraction (5 web_scrape calls):
  Scrape best 5 URLs from Step 2 results
  Extract: name, title, employer, location, bio, links, dates

STEP 4 — Context Expansion (6 web_search calls):
  Query 7-8: Username (from Step 3) across other platforms
  Query 9-10: Email (if discovered) for breach/correlation
  Query 11: "FirstName LastName" filetype:pdf (documents)
  Query 12: "FirstName LastName" site:youtube.com (videos/talks)

STEP 5 — Verification (2 web_scrape calls):
  Scrape 2 corroborating sources for key claims (employer, education)

STEP 6 — Cross-Reference + Anti-Hallucination (remaining budget):
  Run Section 40.5 Final Validation Gate
  Check Section 33.2 Verification Checklist

OUTPUT: Full report with Entity Resolution Graph, confidence levels, sources
```

### Deep Playbook (35 web_search + 15 web_scrape budget)

Extends Standard with additional passes for:
- Extended social media sweep (TikTok, Reddit, Instagram, Facebook)
- Academic deep dive (Google Scholar, ORCID, ResearchGate, Scopus)
- Government/public records search (country-specific from Section 34.2)
- Conference speaking history
- Publication/bylines search
- Dating app/gaming platform search (if relevant)
- Genealogy/public records
- Full temporal analysis with anomaly detection

### Native-Only Limitations to Report

Always include these notes in the investigation output:
- "This investigation was conducted using web_search + web_scrape only (no API access, no MCP tools)"
- "The following data requires authenticated access and could not be verified: [list]"
- "Sources blocked by anti-bot protection: [list with block type]"
- "For deeper results, consider Tier 2 tools: [specific recommendations]"

### Context Window Budget Estimation

When the agent detects limited context window capacity:

| Estimated Context | Investigation Depth | Reasoning |
|---|---|---|
| <8K tokens | MINIMAL: output plan only | Cannot store enough findings |
| 8-32K tokens | Quick (10 queries) | Limited finding storage |
| 32-128K tokens | Standard (25 queries) | Good balance of depth and storage |
| 128-200K tokens | Standard-Deep (35 queries) | Can store extensive findings |
| 200K+ tokens | Deep (50 queries) | Maximum investigation depth |

**Context compression rules:**
- When context is >80% used, stop launching new queries and begin report generation
- Compress intermediate findings: keep only key data points, drop raw content
- Use the Result Persistence JSON schema (see reporting-bugbounty.md) to save state
- If investigation cannot complete within budget, generate checkpoint and recommend continuation

---

## §18.15 SOCMINT Deep Analysis (Social Media Intelligence)

**Investigator attribution surface (before ANY logged-in platform view):** the default failure is not a leaked IP — it's being logged into a REAL account while viewing the target. Check platform viewer-notification behavior (LinkedIn "who viewed your profile", others) BEFORE visiting. Your ASN identifies your employer; TLS/browser fingerprints link your sessions across IPs (IP rotation alone is not anonymization); link-preview fetchers (Slack/Discord/Telegram unfurls) notify the subject's server — send URLs to unfurl-safe services or paste-as-text. Check the archive BEFORE visiting live. Platform research access (2026 currency): Meta Content Library (application-gated, replaced CrowdTangle), X API pay-per-use, TikTok Research API (DSA Art. 40), Reddit via Arctic Shift (Pushshift successor, maintained API) or PullPush, Bluesky Jetstream firehose + AppView (no auth), Mastodon cross-instance via search.noc.social, Telegram via t.me/s/<channel> public previews + Telegago/Telepathy search. Bellingcat coordination tooling: Coordiscope, CooRTweet, Hoaxy2. Botometer-X is archival-only.

**Proportionate-posture tiers (match OPSEC to threat, not to paranoia):**

| Target profile | Posture |
|---|---|
| Public registries, archives, news | Normal browser, no persona |
| Logged-in platform views | Persona account, warmed up (§18 sock-puppet rules) |
| Monitored infrastructure (actor-run sites) | VM isolation + non-datacenter egress |
| Organized crime / state-adjacent | Compartmented hardware + a colleague who knows the case exists |

Impersonation of real persons or officials is a hard legal stop — no investigation value justifies it.

**Psychoprofile feed:** once raw content accumulates (posts, transcripts, timestamps), route to `references/psychoprofile.md` for personality inference with per-dimension confidence. The §18.15.1–§18.15.5 analyses below are its input stages.

Deep social media intelligence methodology for advanced person investigation. This section extends Section 18 with behavioral, cross-platform, temporal, and linguistic analysis techniques.

### §18.15.1 Behavioral Pattern Analysis

Systematic analysis of social media behavior to establish identity consistency, detect anomalies, and infer personal characteristics.

**Posting Frequency Analysis:**
- **Baseline establishment**: Calculate average posts per week across all platforms. Significant deviation (>2σ) may indicate account compromise, bot activity, or life event.
- **Temporal posting patterns**: Map posting times to time zones — posts clustered at 3 AM UTC with claimed residence in London (UTC+0) suggests VPN usage or fake location.
- **Content rhythm analysis**: Consistent long-form content → likely authentic. Sudden shift from professional to personal content → possible account takeover or deliberate rebranding.
- **Engagement-to-follower ratio**: <1% engagement on accounts with 10K+ followers → suspicious (purchased followers). 3-10% → healthy. >15% → highly engaged community or bot network.

**Content Theme Analysis:**
- **Topic consistency**: Do content themes align with claimed profession/interests? A cybersecurity researcher posting only about cooking → investigate further.
- **Sentiment drift**: Gradual shift in sentiment (positive → negative) may indicate personal crisis, organizational change, or sock-puppet aging.
- **Hashtag analysis**: Consistent use of niche hashtags → genuine interest. Generic popular hashtags → content farming. Mix of both → normal user.
- **Media type distribution**: Profile posting only images (no text) → possibly a bot or identity theft. Rich text + media → likely authentic.

**Interaction Pattern Analysis:**
- **Reply-to ratio**: Replies to followers vs. tweets → engagement depth. High reply-to-tweet ratio → community-oriented.
- **Mutual interaction clusters**: Does the target consistently interact with the same accounts? Map these clusters for social graph.
- **Cross-platform interaction sync**: If person A replies to person B on Twitter AND Instagram AND LinkedIn → strong social connection indicator.
- **Temporal interaction gaps**: If interactions suddenly stop for months → possible deactivation, reassignment, or compromise.

### §18.15.2 Cross-Platform Identity Correlation Matrix

Systematic methodology to determine whether accounts across multiple platforms belong to the same person.

**Shared Attribute Scoring:**

| Attribute | Confidence Weight | Verification Method |
|---|---|---|
| Same profile photo (hash match) | STRONG (+40) | Reverse image search + perceptual hash comparison |
| Same unique username (on 3+ platforms) | STRONG (+35) | WhatsMyName/Naminter cross-reference |
| Same real name + same city | MEDIUM (+20) | Profile cross-reference |
| Same bio text (verbatim) | STRONG (+35) | Bio comparison across platforms |
| Same email visible | CONFIRMING (+45) | Email discovery via Epieos/Holehe |
| Same phone visible | CONFIRMING (+45) | Phone discovery via TrueCaller |
| Same employer mentioned | MEDIUM (+15) | LinkedIn + other professional platform |
| Same writing style (NLP) | MEDIUM (+20) | Vocabulary, sentence structure, emoji usage |
| Same social connections (mutual contacts) | MEDIUM (+25) | Overlapping friend/follower lists |
| Account creation date within 30 days | WEAK (+5) | Platform API or estimation |
| Same content posted on multiple platforms | MEDIUM (+15) | Cross-posting detection |

**Correlation Thresholds:**
- **Score ≥ 80**: Same person (CONFIRMED) — safe to merge data
- **Score 50-79**: Likely same person (FIRM) — merge with caution, note any inconsistencies
- **Score 25-49**: Possibly same person (TENTATIVE) — do NOT merge data, flag for manual review
- **Score < 25**: Insufficient evidence — treat as separate entities

**Systematic Workflow:**
1. **Collect**: Gather profile URLs from WhatsMyName (640+ sites), Naminter (730+ sites), Sherlock
2. **Extract**: For each discovered profile, extract: username, display name, bio, photo, links, creation date, follower count
3. **Score**: Apply the Shared Attribute Scoring matrix to each pair of profiles
4. **Cluster**: Group profiles by correlation score into same-person clusters
5. **Verify**: For clusters scoring 50-79, perform additional verification (email discovery, photo reverse search)
6. **Report**: Output per-cluster summary with confidence and linking evidence

### §18.15.3 Social Graph Deep Analysis

Beyond basic social graph mapping (Section 18), this section provides quantitative methods for analyzing social connections.

**Connection Strength Scoring:**

| Signal | Weight | Indicators |
|---|---|---|
| Bidirectional follow | +25 | Both accounts follow each other |
| Direct interaction (comment/like) | +20 | Regular exchanges, not just following |
| Co-occurrence in group/hashtag | +15 | Same Telegram group, same event hashtag |
| Shared mutual connections | +10 | 5+ mutual friends between accounts |
| Temporal co-activity | +10 | Active during same time windows |
| Cross-platform connection | +30 | Connected on 2+ platforms |
| Physical co-presence | +20 | Tagged at same location/event |

**Community Detection:**
- **K-core analysis**: Identify tightly connected subgroups within a person's network
- **Bridge nodes**: Find accounts that connect otherwise separate communities — these are key intelligence targets
- **Information flow analysis**: Map how information propagates through a target's network — identify influence paths
- **Betweenness centrality**: Find accounts that mediate between the target and specific communities

**Social Graph Intelligence Indicators:**
- **Sudden network growth**: 500+ new followers in a week → purchased followers or viral event
- **Network homogeneity**: All connections from same country/company → real network. Mixed international connections → may indicate fake inflated network
- **Inactive connections**: >80% of followers never engage → follower purchasing or dead network
- **Hidden network indicators**: "N mutual friends" visible on Facebook/LinkedIn but friend list is private → estimate network size

### §18.15.4 Account Lifecycle Analysis

Analyze account creation and activity patterns to detect anomalies, fake accounts, and timeline inconsistencies.

**Creation Date Verification:**
- **Twitter/X**: Account creation date visible in profile. API: `created_at` field.
- **Instagram**: Not directly visible. Estimate via earliest post date or third-party tools.
- **GitHub**: Account creation date visible. API: `created_at`.
- **Facebook**: Not directly visible. Estimate via first post, first friendship, or third-party.
- **LinkedIn**: Not visible. Estimate via "joined X years ago" or earliest activity.
- **TikTok**: Not visible. Estimate via earliest video date.

**Activity Burst Detection:**
- **Batch creation pattern**: Multiple accounts created within hours of each other with similar naming → sock puppet network
- **Dormancy-to-activity shift**: Account dormant for 12+ months suddenly active → possible account sale, takeover, or reactivation
- **Activity intensity anomaly**: Normal user: 1-10 posts/day. Bot: 50+ posts/day. Investigator sock puppet: <5 posts/day.
- **Content burst**: Sudden spike in posting volume → event-driven (conference, crisis, campaign launch)

**Account Dormancy Patterns:**
| Pattern | Interpretation | Action |
|---|---|---|
| Gradual decline over months | Natural life change (job, relocation) | Note in timeline, no further action |
| Abrupt stop with no explanation | Possible deactivation or platform ban | Check if account still accessible |
| Stop + profile modification | Likely account sale or deliberate rebranding | Flag as possible identity shift |
| Stop on one platform, active on another | Platform migration | Map to new platform |
| Stop during investigation | Target may have detected investigation | Note timing, do not escalate |

### §18.15.5 Linguistic & Content Fingerprinting

Analyze writing style and content patterns to establish identity consistency across platforms and detect impersonation.

**Writing Style Analysis:**
- **Vocabulary richness**: Type-Token Ratio (TTR) — unique words / total words. Consistent TTR across platforms → same author.
- **Sentence structure**: Average sentence length, clause complexity, use of passive/active voice.
- **Punctuation patterns**: Overuse of commas, ellipsis, em-dashes → distinctive fingerprint.
- **Emoji usage**: Which emojis are used, frequency, placement (end of sentence vs. inline).
- **Capitalization patterns**: ALL CAPS emphasis, camelCase, lowercase-only profiles.
- **Error patterns**: Consistent typos → fingerprint. Perfect grammar on one platform but not another → possible ghostwriter.

**Platform-Specific Behavior Fingerprinting:**
- **Twitter/X**: Thread usage, quote-tweet vs. reply habits, retweet timing
- **Instagram**: Caption length pattern, hashtag count, story frequency
- **Reddit**: Subreddit distribution, comment length distribution, karma-per-subreddit ratio
- **LinkedIn**: Article frequency, endorsement giving pattern, connection acceptance timing
- **Email**: Writing style in breach data email fields (if available) vs. public communications

**AI-Generated Content Detection:**
- Apply GPTZero or similar tools to profile posts to detect AI-generated content
- AI-generated bios/profiles often use generic phrases: "passionate about", "dedicated to", "thriving in"
- Mix of human and AI content may indicate a managed sock puppet or authentic user using AI tools
- Note in investigation: "Profile shows X% AI-generated content (detected via [tool])"

---

## §34.20 Corporate Investigation Methodology

Dedicated methodology for investigating companies, corporate structures, executives, and business relationships. Extends the org recon (Section 7) with a person-investigation perspective.

### §34.20.1 Corporate Structure Mapping

**Registry Research Workflow:**
1. **Primary registry**: Search the company's country of incorporation registry
   - US: SEC EDGAR (public companies), state Secretary of State (all companies)
   - UK: Companies House (`find-and-update.company-information.service.gov.uk`)
   - Colombia: RUES (`rues.org.co`), Cámara de Comercio
   - Mexico: SAT (RFC lookup), IMPI
   - Panama: Registro Público (`registropublico.gob.pa`)
   - Brazil: Receita Federal (CNPJ), Junta Comercial
2. **Subsidiary identification**: Search for companies with same registered agent, same address, or same directors
3. **Cross-jurisdiction search**: Many companies register subsidiaries in multiple countries — check at least 3 jurisdictions
4. **OpenCorporates** (`opencorporates.com`): Aggregates company registries from 140+ jurisdictions

**Beneficial Ownership Tracing:**
- **Direct ownership**: Registry data shows shareholder names and percentages
- **Nominee detection**: If directors are from a different country than operations → possible nominee arrangement
- **Ultimate Beneficial Owner (UBO)**: Trace through shell companies using: registry data, SEC filings (Form 4, Schedule 13D), leaked documents (Panama Papers via ICIJ Offshore Leaks Database), investigative journalism
- **UBO red flags**: Complex multi-layer structure, jurisdictions with opacity (BVI, Cayman, Seychelles), bearer shares

**Corporate Network Graph Construction:**
```
FOR EACH discovered entity (company, subsidiary, branch):
  Node: Company
    Attributes: name, registration_number, jurisdiction, date_incorporated, status, address, directors

FOR EACH relationship:
  Edge: OWNS (company A → company B, share_percentage)
  Edge: DIRECTED_BY (person → company, role, date_appointed)
  Edge: SHARES_ADDRESS_WITH (company A ↔ company B)
  Edge: SHARES_DIRECTOR_WITH (company A ↔ company B)
  Edge: SUPPLIES_TO (company A → company B)
```

### §34.20.2 Executive Profiling Pipeline

**C-Suite Identification:**
1. **Primary sources**: Company website "Leadership" page, LinkedIn company page, SEC filings (proxy statements Form DEF 14A)
2. **Professional directories**: BoardEx (paid), Bloomberg profiles, LinkedIn advanced search
3. **Google dorking**: `site:linkedin.com/in/ "[Company]" "CEO" OR "CTO" OR "CFO"`, `"[Company]" "executive team" site:company.com`

**Board Member Research:**
- **LinkedIn**: Cross-reference all board members for shared connections, previous co-boards
- **SEC EDGAR**: Form DEF 14A lists all directors with compensation, tenure, other board seats
- **OpenCorporates**: Search each director's name for other directorships
- **Conference speaking**: Board members often speak at industry events — search YouTube, SlideShare, Sessionize

**Proxy Director Detection:**
- A "proxy director" is a person who sits on many boards, often in unrelated industries — they may not exercise real oversight
- **Red flag**: Individual sitting on 5+ boards of companies with complex ownership structures
- **Investigation**: Cross-reference the proxy director's other board seats using OpenCorporates and LinkedIn
- **Shell company indicator**: Company with only 1-2 directors, both of whom are proxy directors → likely shell company

### §34.20.3 Financial Footprint Analysis

**Public Filings:**
- **SEC EDGAR** (US public companies): 10-K annual reports, 10-Q quarterly, 8-K current events, proxy statements, insider trading (Form 4)
- **Companies House** (UK): Annual accounts, confirmation statements, PSC (Persons with Significant Control) register
- **Superintendencia de Sociedades** (Colombia): Financial statements for large companies
- **Banco Central** (Brazil): Financial data for regulated entities

**Procurement Records:**
- **US SAM.gov**: Federal contract awards, subcontracts
- **Colombia SECOP**: Government procurement contracts (`secop.colombiacompra.gov.co`)
- **Mexico CompraNet**: Government procurement (`compranet.hacienda.gob.mx`)
- **EU TED**: Public procurement notices across EU (`ted.europa.eu`)

**Investment Pattern Analysis:**
- **Crunchbase**: Funding rounds, investors, valuations
- **PitchBook** (paid): Detailed investment data
- **OpenCorporates**: Corporate structure, registered charges/mortgages
- **Patent/trademark filings**: USPTO, EUIPO, WIPO — indicate R&D direction and strategic priorities

### §34.20.4 Corporate Network Mapping

**Shared Director Analysis:**
- Search for companies sharing 2+ directors with the target — these are the closest corporate relationships
- Tool: OpenCorporates advanced search by director name + country
- Pattern: "interlocking directorates" where directors sit on competing companies' boards — potential antitrust concern

**Supply Chain Mapping:**
- **Supplier identification**: SEC filings (significant customers/suppliers in 10-K), press releases, LinkedIn connections
- **Customer identification**: Same sources. Look for recurring mentions in 10-K risk factors (concentration risk)
- **Financial dependency**: If >30% of revenue from one customer → significant financial dependency

**Partnership & Alliance Detection:**
- **Joint ventures**: Registry search for JVs with the target as partner
- **Technology partnerships**: Patent co-assignments, GitHub org collaborations, API integrations mentioned on websites
- **Press releases**: "Partners with", "strategic alliance", "integrated with" → searchable via Google News

### §34.20.5 Corporate Fraud Indicators

**Shell Company Patterns:**
- Registered in opacity jurisdiction (BVI, Cayman, Seychelles, Panama, Delaware)
- No physical address or PO Box only
- No employees listed or <3 employees for a company with significant assets
- Recent registration (<2 years) with high capitalization
- Nominee directors from unrelated country
- No website, no social media, no public presence

**Obfuscation-signal table (deliberate concealment, not sloppiness):**

| Signal | Threshold | Reading |
|---|---|---|
| Nominee director with 50+ directorships | any registry | professional nominee service — ownership deliberately hidden |
| Circular ownership loop | A→B→C→A | ownership deliberately obfuscated; map the loop, don't resolve it |
| Jurisdiction shopping | 3+ incorporations in 12 months | re-domiciling ahead of scrutiny |
| Identical registered addresses | ≥10 entities sharing one suite | shell farm; enumerate co-registrants — they're the REAL map |
| Over-complete digital persona | perfect LinkedIn + stock headshots + zero organic social | likely fabricated identity for the human, not the company |

**Shell likelihood score (additive):** opacity jurisdiction +3; mass-registered address +2; nominee director +2; circular ownership +3; <2yr + significant capital +1; no organic web presence +2. 0–2 low / 3–5 moderate / 6+ high — report the score WITH its components, never the bare number.

**Data-broker epistemics (§33 cross-ref):** a broker record is a LEAD, never a fact. Brokers buy from each other, so "cross-checking five brokers" often yields five copies of one error wearing five hats — if you cannot identify the primary source behind a broker field, do not use that field. Known corruption modes: append-only address history (old addresses never removed), household merging (fuses same-name relatives), "relatives" = address co-occurrence, corrections that do not propagate. FCRA gate: broker data in employment/tenancy/credit/insurance decisions is a compliance violation regardless of how public the data feels — §47 proportionality applies with extra force. Free-tier bait pattern: name-only results free, the confirming field behind a paywall — treat unconfirmed broker hints as unverified.

**Regulatory Red Flags:**
- Sanctions list match: OFAC SDN, EU sanctions, UN sanctions — check via OpenSanctions (`opensanctions.org`)
- Debarment: US SAM.gov debarment list, EU exclusion database
- Enforcement actions: SEC enforcement, FCA (UK), local financial regulator
- Litigation: PACER (US), court records in operating jurisdictions
- Negative news: Google News search for "[Company] fraud OR scandal OR investigation OR indictment"

**Financial Anomaly Indicators:**
- Revenue growth inconsistent with industry benchmarks (>3x industry average without clear explanation)
- Related-party transactions not at arm's length
- Frequent changes in auditors, directors, or registered address
- Complex multi-layer holding structure with no clear business rationale
- Cash flow negative while reporting profit (or vice versa)

---

### 34.21 Structured Entity Pivots (Wikidata SPARQL)

Wikidata is the cheapest structured pivot in the stack: keyless, deterministic JSON, and every entity carries cross-identifier links that survive renames (X/Instagram handles, official websites, VIAF/ISNI, corporate trees). Coverage is biased toward notable entities — a missing QID proves nothing.

Two endpoints (keyless, verified 2026-12-02):
- Entity search (name → QID): `https://www.wikidata.org/w/api.php?action=wbsearchentities&search=<name>&language=en&format=json`
- Query (SPARQL → JSON): `https://query.wikidata.org/sparql?format=json&query=<URL-encoded SPARQL>` — send a descriptive `User-Agent` (WDQS policy); 60s server timeout; always bound queries with LIMIT.

Canonical queries (both tested returning bindings, 2026-12-02):

```
# 1. Person by X/Twitter handle (P2002) — survives account renames
SELECT ?item ?itemLabel WHERE {
  ?item wdt:P2002 "BarackObama".
  SERVICE wikibase:label { bd:serviceParam wikibase:language "en". }
}

# 2. Corporate tree: subsidiaries (P355) of an entity — pair with §34.20.1
SELECT ?sub ?subLabel WHERE {
  ?sub wdt:P355 wd:Q95.
  SERVICE wikibase:label { bd:serviceParam wikibase:language "en". }
} LIMIT 50
```

High-value properties: P569/P570 birth/death dates, P108 employer, P69 education, P734/P735 family/given name, P2002 X handle, P2003 Instagram, P856 website, P127/P749 owned-by/parent org, P159 HQ, P452 industry, P131 located-in.

Discipline: crowd-edited like Wikipedia — treat every statement as a LEAD; run the §33.2 checklist before linking to a subject; identifiers still need platform-native confirmation; never cite Wikidata alone as identity confirmation (§40.2 applies).

## §40. Person Investigation Query Orchestrator

When investigating a person, follow this EXACT query sequence. Each step builds on previous findings. Execute in order, stop when you have enough data. This section is agent-agnostic — use whichever tool satisfies the UCI capability name (see Step 0.0).

### Phase 1: Anchor Discovery (find the correct person)
Execute queries in order. **Stop as soon as anchor is confirmed** (see early-stop criteria below).

**Investigation Depth Levels:**
| Level | Trigger | Query Budget | Max web_search calls | Max web_scrape calls |
|---|---|---|---|---|
| **Quick** | User asks "busca info rápida" or time-limited | 10 | 8 | 3 |
| **Standard** | Default for person investigation | 25 | 18 | 7 |
| **Deep** | User requests "investigación profunda" or "find everything" | 50 | 35 | 15 |

**Early-Stop Criteria** (applies at ANY phase — stop immediately when met):
1. Anchor confirmed (correct LinkedIn/profile found with 2+ corroborating signals) AND user's specific question answered
2. Query budget exhausted for current depth level
3. 3 consecutive queries produce zero useful findings (no new data, including blocked/errored responses)
4. All remaining phases would only add T4-T6 tier sources without higher-tier corroboration available

1. **Full name exact match** (with quotes):
   `"FirstName MiddleName LastName"` AND `FirstName MiddleName LastName`
   Include accent variants: `á→a, é→e, í→i, ó→o, ú→u, ñ→n`

2. **Name + context terms** (add 1 known context):
   `"FirstName LastName" "Country"` OR `"FirstName LastName" "City"` OR `"FirstName LastName" "Company"` OR `"FirstName LastName" "University"`

3. **LinkedIn-specific** (highest priority for professionals):
   `site:linkedin.com/in/ "FirstName LastName"`
   `site:co.linkedin.com/in/ "FirstName" "LastName"` (for Colombia)
   Then try: `site:linkedin.com "FirstName" "LastName" "Company"`
   
4. **Nickname/alias expansion** (see Section 40.3 for common nickname mappings):
   `"Nickname LastName" "Context"` — try all known nicknames

5. **Academic/institutional**:
   `site:scienti.minciencias.gov.co "FirstName LastName"` (Colombia CvLAC)
   `site:scholar.google.com "FirstName LastName" "Institution"`
   `"FirstName LastName" site:rredsi.com.co` (Colombia academic events)

### Phase 2: Profile Deepening
Once a LinkedIn profile or anchor is confirmed:

6. **Username extraction + cross-search**: If LinkedIn URL is `linkedin.com/in/{username}`, search `{username}` across:
   - GitHub, Twitter/X, Instagram, Facebook, TikTok
   - Format: `site:github.com "{username}"`, `site:x.com "{username}"`, etc.

7. **Employment verification**: For each claimed employer:
   `"FirstName LastName" "Employer" site:linkedin.com`
   `"FirstName LastName" "Employer" -site:linkedin.com` (corroborate outside LinkedIn)
   Check company website team page, press releases, conference speaker lists

8. **Certification verification**:
   `"FirstName LastName" certification "CertName" site:vendor.com`
   Check: CompTIA, Cisco, AWS, Microsoft, eJPT (INE), ISO certifications

### Phase 3: Digital Footprint Expansion
9. **Social media sweep**: 
   `"FirstName LastName" site:instagram.com` OR `site:twitter.com` OR `site:x.com` OR `site:facebook.com` OR `site:tiktok.com`

10. **Content/mention search**:
    `"FirstName LastName" filetype:pdf` (documents, presentations, papers)
    `"FirstName LastName" site:youtube.com` (videos, talks)
    `"FirstName LastName" site:github.com` (code contributions)

### Phase 4: Correlation & Verification
11. **Cross-reference matrix**: For every claimed fact (employer, education, location), search for at least 2 independent sources.
12. **Temporal check**: Verify dates form logical timeline (education → employment progression)
13. **Negative search**: `"FirstName LastName" -"known false positive"` to exclude wrong matches

### Phase 5: Source Provenance Finalization
14. For EVERY finding, document using this EXACT format (render labels in the user's language per the Language Adaptation Rule in SKILL.md):
    ```
    Data: [value]
    Direct source: [exact URL]
    Method: [web_search query / web_scrape URL]
    Query: [exact query used]
    Extraction date: [UTC ISO 8601]
    Confidence: [TENTATIVE | FIRM | CONFIRMED]
    ```

15. **Anti-hallucination final check**: Count facts vs sources. If fact_count > source_count, remove unsourced facts. Every fact MUST have a corresponding source URL.

### §40.1 LinkedIn Without Login Strategy
Since AI agents typically cannot authenticate to LinkedIn:

1. **Google SERP snippets** are your primary LinkedIn data source. They contain: headline, company, location, connection count
2. **LinkedIn public directory** (`linkedin.com/pub/dir/FirstName/LastName/`) — browse all publicly listed profiles with the same name; useful for name-collision detection and disambiguation. Filter by country by appending a segment such as `/co-0-Colombia/`. NOTE: frequently login-walled in practice — treat as best-effort, verify availability at engagement time, and fall back to name+site:linkedin.com SERP queries
3. **Archive.today** — search `https://archive.ph/search?query=linkedin.com/in/username` for cached LinkedIn profiles
4. **Third-party aggregators**:
   - RocketReach (rocketreach.co) — shows some LinkedIn data in search results
   - ContactOut (contactout.com) — aggregates public LinkedIn data
   - Proxycurl — **shut down** (service defunct). Alternatives to evaluate per engagement: B2B-data enrichment APIs (Edges, Apollo) and Apify LinkedIn actors (paid, volatile). State the attribution chain of whatever replacement you use.
   - Lusha (lusha.com) — limited free data from search results
5. **Constraint**: LinkedIn snippets show "Experience: Company A, Company B, +N more" but the "+N more" is NOT accessible without login. NEVER infer what the hidden experience entries are. Report them as "additional experience entries (not visible without authentication)". (Google's `cache:` operator was retired in 2024 — do not rely on cached pages from it.)

### §40.2 Anti-Hallucination Protocol (UNIVERSAL — applies to ALL investigation types)

AI agents are prone to hallucinating OSINT data. These rules are MANDATORY for EVERY investigation type — persons, organizations, infrastructure, threat actors, crypto, geolocation, and all others:

1. **NEVER infer from context.** If a LinkedIn snippet says "Experience: Company A + 3 more", you do NOT know what those 3 are. Report ONLY what is explicitly visible. Same for partial page loads, truncated results, and login-walled content.
2. **NEVER generate plausible-sounding URLs.** If you did not visit a URL and extract data from it, do NOT include it as a source. Fabricating URLs is the most common AI hallucination in OSINT. See URL Validation Gate (§44 in `references/investigation-protocols.md`).
3. **NEVER transfer data between profiles or entities.** Data found on Profile A does NOT apply to Profile B, even if they share a name. Data found on Domain A does NOT automatically apply to Domain B, even if owned by the same company. Requires explicit evidence.
4. **Confidence ceiling from source tier.** A finding's maximum confidence is capped by its highest-tier source. T4 social media alone = TENTATIVE max. See Source Reliability Tiers (§2.3 in SKILL.md).
5. **"I don't know" rule.** If a search returns zero results, report "No results found" — do NOT substitute data from general knowledge, training data, or similar-sounding names/entities.
6. **Pre-investigation declaration.** Before starting ANY investigation, state: "I have no prior knowledge about [target]. All findings below come exclusively from the sources cited."
7. **Post-investigation audit.** After completing ANY investigation, re-read every finding and verify: (a) the source URL was actually visited and contains the claimed data, (b) the confidence level matches the source tier, (c) no data was transferred between profiles/entities.
8. **Infrastructure hallucination guard.** For recon/infrastructure investigations: NEVER claim a subdomain exists unless DNS resolved, a CT-log entry was found, or HTTP responded. NEVER claim a port is open unless Shodan/InternetDB or a probe confirmed it.
9. **Breach data hallucination guard.** NEVER claim an email/password was breached unless the API response explicitly contains it. NEVER inflate breach counts.
10. **Geolocation hallucination guard.** NEVER claim a specific location for an image/video unless an AI geolocation tool returned coordinates, OR multiple visual landmarks were identified and cross-referenced.

### §40.3 Spanish Nickname/Alias Expansion
When investigating Spanish-speaking targets, always search these common nickname mappings:

| Formal Name | Common Nicknames | Also search (incl. common misspellings) |
|---|---|---|
| Sebastian | Sebas, Sebasian | Sebatian |
| Jhoan/Juan | Juancho, Juanchito, Juanca | Johan, Jon |
| Alejandro | Álex, Alex, Jano | Alexandro |
| José | Pepe, Chepe, Joselito | Jose |
| Fernando | Fer, Nando, Fercho | Fernand |
| Francisco | Paco, Panchito, Fran | Fransisco |
| Gabriela | Gaby, Gabi | Gabriela |
| María | Mary, Maritza, Mafe | Mari |
| Nicolás | Nico, Nicol | Nicolas |
| Diego | Diego, Yago | Dieguito |
| Eduardo | Edu, Lalo | Edoardo |
| Ricardo | Richi, Ricky, Ricard | Ricardo |
| Camila | Cami, Mila | Kamila |
| Valentina | Vale, Valen | Valentina |
| Andrés | Andy, Dre | Andres |
| Santiago | Santi, Santiaguito | Thiago |
| Daniel | Dani, Dan | Danyiel |
| Felipe | Pipe, Felipin | Philip |
| Luis | Lucho, Luisito | Lous |
| Carlos | Carlitos, Charly | Karlos |
| Jonathan | Jona, Jon | Yonatan |
| David | Davi, Davidcito | Davo |

**Rule**: For EVERY name, generate at least the formal form + 1 nickname variant for queries. The "Also search" column deliberately includes frequent misspellings — real profiles and mentions often carry them.

### §40.3.1 Automated Name Variant Generator

Before executing ANY person investigation query, the agent MUST generate ALL name variants using this algorithm:

```
INPUT: [First, Middle, Last] + [Known Context: country, language]
OUTPUT: Set of search-ready name variants

STEP 1 — Accent normalization (ALWAYS generate both):
  original:  "[First LastName]" (with accents as provided)
  stripped:  "[First LastName]" (accents removed)

STEP 2 — Name order permutations:
  - "FirstName MiddleName LastName" (standard)
  - "LastName FirstName" (reverse)
  - "LastName, FirstName" (comma format)

STEP 3 — Middle name handling:
  IF middle name exists:
    - "FirstName M. LastName" (abbreviated)
    - "FirstName LastName" (without middle)
  IF middle name unknown:
    - Check country-specific business registries (Section 40.6.5 table) for full legal name
    - Legal name often contains a previously unknown middle name

STEP 4 — Nickname expansion (from Section 40.3 table):
  FOR each known nickname of the first name:
    - "Nickname LastName" + context terms

STEP 5 — Hyphenation variants:
  "García-López" → "Garcia Lopez" + "Garcia-Lopez"

STEP 6 — Compound surname decomposition:
  "LastName1 LastName2" → ALSO search "LastName1" alone AND "LastName2" alone
  (family names may be indexed separately in some databases)

STEP 7 — Language-specific suffix/prefix:
  Spanish: "Juan de la Cruz" → also "Juan Cruz"
  Portuguese: "José da Silva" → also "Jose Silva"
  Generate 2-3 variants for common prepositions

STEP 8 — Deduplicate and rank:
  Remove exact duplicates. Rank by: (1) exact match in quotes, (2) partial match, (3) loose match
  Max 12 variants to stay within query budget
```

**Example output for a generic target:**
1. `"FirstName LastName"`
2. `"FirstName LastName"` (accents stripped)
3. `"FirstName MiddleName LastName"` (if middle name discovered)
4. `"LastName FirstName"` (reversed)
5. `"FirstName LastName2"` (compound surname decomposed)
6. `"LastName FirstName"` (accents stripped, reversed)
7. `"Nickname LastName"` (nickname from Section 40.3)
8. `"FirstName M. LastName"` (middle initial)

### §40.4 Query Refinement Strategy
When initial queries return too many or too few results:

**Too many results (name collision)**:
- Add geographic filters: `"Name" "City" "Country"`
- Add professional context: `"Name" "Company" OR "University"`
- Add negation: `"Name" -"Other person same name" -"Unrelated company"`
- Use site restriction to specific domains

**Too few results**:
- Remove quotes for broader matching: `FirstName LastName` instead of `"FirstName LastName"`
- Try alternative spellings/accents
- Search for nickname variants (Section 40.3)
- Add middle name initial: `"FirstName M LastName"`
- Search in local language: `"Nombre" "Apellido"` (Spanish)
- Search for reverse order: `"LastName FirstName"`

**Zero results**:
- Check for typos in query
- Try broader search: just last name + context
- Search for email/username if known
- Try different search engine (results vary)
- Check if target has common name that drowns results

### §40.5 Final Validation Gate (MANDATORY — execute before every report)

Before delivering ANY investigation result (person, org, infrastructure, or any other type), execute this checklist. Every item must pass:

1. **Source Count Integrity**: Count all facts in the output. Count all source citations. `fact_count <= source_count`. If any fact lacks a source, remove it.
2. **Cross-Contamination Check**: For each finding, verify the source URL points to the SAME entity (person, domain, organization), not a different entity with the same name. Apply collision scoring (§18.6) to ambiguous matches.
3. **Source Tier Audit**: Review all sources. Flag any finding supported only by T5/T6 sources. Downgrade confidence if no higher-tier corroboration exists.
4. **Staleness Check**: For each source URL, note the date. If >2 years old with no recent corroboration, apply confidence downgrade per Source Freshness Automation (§45 in `references/investigation-protocols.md`) and §33.3 (Confidence Downgrade Rules).
5. **Contradiction Scan**: Check if any findings contradict each other (e.g., two different employers for the same time period). Flag contradictions — do not silently resolve them. See §42 (Contradiction Resolution Protocol) in `references/investigation-protocols.md`.
6. **Hidden Data Audit**: Verify no data was inferred from login-walled pages (e.g., LinkedIn "+N more" entries). See Anti-Pattern #26.
7. **URL Verification Audit**: For every URL cited as a source, verify it was actually visited (exists in web_scrape/web_search/http_request history). If a URL was never visited, remove the finding it supports. See §44 (URL Validation Gate) in `references/investigation-protocols.md`.
8. **Hallucination Sniff Test**: For each finding, ask: "Could an AI have fabricated this from context clues rather than directly observing it?" If yes, and there's no explicit source visit recorded, downgrade to TENTATIVE or remove.

**Output**: If all checks pass, proceed to the appropriate output format (§41 for persons, §2.2 in SKILL.md for all other types). If any check fails, fix the issue before reporting. Document any unresolved issues in the report's notes section.

### §40.6 Pre-Built Query Template Library

For each investigation type, this section provides ready-to-execute query batches. The agent MUST use these templates as the starting point and adapt them based on target-specific context discovered during investigation.

#### §40.6.1 Person Investigation — Quick (10 queries, ~3 min)

```queryplan
BATCH 1A — Anchor Discovery (parallel, 4 queries):
  Q1: web_search("FirstName LastName" "Country" OR "City")
  Q2: web_search("FirstName LastName" site:linkedin.com/in/)
  Q3: web_search("FirstName LastName" filetype:pdf)
  Q4: web_search("FirstName LastName" site:youtube.com OR site:instagram.com)

BATCH 1B — Refinement (sequential, uses 1A findings, 4 queries):
  Q5: web_search("FirstName LastName" "Company" -site:linkedin.com)
  Q6: web_search("FirstName LastName" "University")
  Q7: web_scrape([best URL from Q1-Q4])
  Q8: web_search("FirstName LastName" site:x.com OR site:github.com)

BATCH 1C — Verification (2 queries):
  Q9: web_search("FirstName LastName" site:news.google.com OR site:medium.com)
  Q10: web_scrape([corroborating URL])
```

#### §40.6.2 Person Investigation — Standard (25 queries, ~8 min)

> **Budget cap reminder:** Standard = 25 queries (~8 min), Deep = 50 queries (~15 min) — selected by context window per §40. Sub-investigations draw from the parent budget (SKILL.md spawn table). Replan only if the circuit breaker (§0.5) trips; abort per the SKILL.md ABORT block if the target moves out-of-scope.

```queryplan
BATCH 1A — Broad Discovery (parallel, 6 queries):
  Q1:  web_search("FirstName LastName" "Country" OR "City")
  Q2:  web_search("FirstName LastName" site:linkedin.com/in/)
  Q3:  web_search("FirstName M. LastName")  # middle initial variant
  Q4:  web_search("LastName FirstName")  # reversed
  Q5:  web_search("Nickname LastName" "Country")  # from 40.3
  Q6:  web_search("FirstName LastName" filetype:pdf)

BATCH 1B — LinkedIn Deep (parallel, 4 queries):
  Q7:  web_search(site:linkedin.com/pub/dir/FirstName/LastName/)  # public directory
  Q8:  web_search("FirstName LastName" site:linkedin.com "Company")
  Q9:  web_search("FirstName LastName" site:news.google.com)
  Q10: web_search("FirstName LastName" site:youtube.com)

BATCH 2A — Profile Deepening (parallel, 5 queries):
  Q11: web_search("FirstName LastName" site:github.com)
  Q12: web_search("FirstName LastName" site:x.com OR site:twitter.com)
  Q13: web_search("FirstName LastName" site:instagram.com)
  Q14: web_search("FirstName LastName" site:scholar.google.com OR site:researchgate.net)
  Q15: web_search("FirstName LastName" site:facebook.com)

BATCH 2B — Source Extraction (parallel, 5 web_scrape calls):
  Q16: web_scrape([best LinkedIn/profile URL found])
  Q17: web_scrape([best academic/institutional URL])
  Q18: web_scrape([best professional/company URL])
  Q19: web_scrape([best news/article URL])
  Q20: web_scrape([country-specific registry URL if found])

BATCH 3A — Employment/Education Verification (parallel, 5 queries):
  Q21: web_search("FirstName LastName" "Employer" site:linkedin.com)
  Q22: web_search("FirstName LastName" "Employer" -site:linkedin.com)
  Q23: web_search("FirstName LastName" "University" -site:linkedin.com)
  Q24: web_search("FirstName LastName" conference OR charla OR talk)
  Q25: web_search("FirstName LastName" certification OR certificado)
```

#### §40.6.3 Person Investigation — Deep (50 queries, ~15 min)

Extend Standard template with additional phases:

```queryplan
BATCH 4A — Corporate/Registry (parallel, 6 queries):
  Q26: web_search("FirstName LastName" site:opencorporates.com OR site:[COUNTRY_REGISTRY from §40.6.5])
  Q27: web_search("FirstName LastName" site:[COUNTRY_LEGAL from §40.6.5] OR site:[COUNTRY_REGISTRY_2])
  Q28: web_search("FirstName LastName" empresa OR director OR gerente OR presidente)
  Q29: web_search("FirstName LastName" site:crunchbase.com OR site:opencorporates.com)
  Q30: web_search("FirstName LastName" judiciales OR tribunal OR demanda OR caso)
  Q31: web_search("FirstName LastName" propiedad OR inmueble OR registro)

BATCH 4B — Extended Social & Content (parallel, 6 queries):
  Q32: web_search("FirstName LastName" site:tiktok.com OR site:reddit.com)
  Q33: web_search("FirstName LastName" site:pinterest.com OR site:medium.com)
  Q34: web_search("FirstName LastName" site:amazon.com OR libro OR autor)
  Q35: web_search("FirstName LastName" podcast OR entrevista)
  Q36: web_search("FirstName LastName" site:orcid.org OR site:scopus.com)
  Q37: web_search("FirstName LastName" patente OR trademark OR marca registrada)

BATCH 5A — Cross-Reference Verification (parallel, 7 queries):
  Q38: web_search("FirstName LastName" "Country" -"other person same name")
  Q39: web_search("FirstName LastName" "Employer1" OR "Employer2" OR "Employer3")
  Q40: web_search("FirstName LastName" "University" graduation OR titulo)
  Q41: web_search("FirstName LastName" award OR reconocimiento OR premio)
  Q42: web_search("FirstName LastName" association OR miembro OR socio)
  Q43: web_search("FirstName LastName" scandal OR controversia OR fraude)
  Q44: web_search("FirstName LastName" obituario OR fallecimiento -(fallecido))

BATCH 5B — Final Extraction (4 web_scrape calls):
  Q45: web_scrape([registry/corporate profile URL])
  Q46: web_scrape([conference/event page URL])
  Q47: web_scrape([court/legal record URL if found])
  Q48: web_scrape([additional corroboration URL])
```

#### §40.6.4 Content Extraction Strategy (MANDATORY for web_scrape calls)

When using `web_scrape` on a page, DO NOT read the entire HTML. Follow this strategy to minimize token usage and maximize relevant data extraction:

```
BEFORE scraping:
  1. Read the search snippet from web_search results — it often contains the key data
  2. If the snippet contains enough info, SKIP the scrape (save tokens)
  3. If snippet is truncated, proceed to scrape

DURING scraping:
  4. Use Grep/search within the scraped content for relevant keywords instead of reading full HTML:
     - For person names: grep for "FirstName", "LastName"
     - For job titles: grep for "CEO", "CTO", "gerente", "director"
     - For education: grep for "universidad", "University", "Master", "PhD"
     - For dates: grep for years "20[0-9][0-9]"
     - For contact: grep for "@", "email", "phone"
  5. Extract ONLY the paragraph/section containing the keyword match (±200 chars)
  6. Discard navigation, footer, CSS, and JavaScript sections
  7. If the page is >50KB of HTML, search for the main content area first

TOKEN BUDGET per web_scrape call:
  - Target: <2000 tokens of relevant text per scrape
  - Max: 5000 tokens (if the page is very large, truncate)
  - If extraction exceeds budget, stop and note: "[truncated — use direct URL for full content]"
```

#### §40.6.5 Country-Specific Source Pivots

When a country is identified for the target person, add country-specific queries to Batch 2A/4A:

| Country | Registry Sources | Professional | Academic | Legal | Social | Government |
|---|---|---|---|---|---|---|
| **Panama** | panadata.net, datocapital.com.pa, registropublico.gob.pa, microjuris.com | LinkedIn PA, AmCham Panama | UTP (utp.ac.pa), USMA, ULACIT | organojudicial.gob.pa (Registro Judicial) | Instagram, Facebook | MINSALUD, SAT, CNP |
| **Colombia** | RUES, camara.org.co, datosabiertos.gov.co, SNIES | LinkedIn CO, Computrabajo | CvLAC, Scienti, Redalyc, Scielo | RAMA, rama judicial | Instagram, Facebook, TikTok | Contraloría, Procuraduría |
| **Mexico** | sat.gob.mx (RFC), IMPI, INDAUTOR | LinkedIn MX, OCCMundial | CONACYT Researchers (transitioning to SECIHTI — verify current agency), Redalyc | Poder Judicial, INE | Instagram, Facebook, TikTok | Secretaría Anticorrupción y Buen Gobierno (absorbed INAI Mar 2025), SAT |
| **Argentina** | AFIP (CUIT), INADI, INPI | LinkedIn AR, Bumeran | CONICET, Redalyc, Scielo | CIJ (Centro de Información Judicial), infojus | Instagram, Facebook | RENAPER, AAIP |
| **Chile** | SII (RUT), Registro Civil | LinkedIn CL, Laborum | ANID, Redalyc, Scielo | Poder Judicial, CIPER | Instagram, Facebook | SERNAC, INAPI |
| **Peru** | SUNAT (RUC), SUNARP (property/company registry), INDECOPI | LinkedIn PE, Computrabajo | CONCYTEC, Redalyc, Scielo | Poder Judicial, PN | Instagram, Facebook | RENIEC, SUNAT |
| **Spain** | registro-mercantil, BOE, CENDOJ | LinkedIn ES, InfoJobs | CSIC, Dialnet | CENDOJ | Instagram, Facebook, X | DNI-e, AEPD |
| **Brazil** | Receita Federal, Junta Comercial, INPI | LinkedIn BR, LinkedIn | Lattes (CNPq), Scielo, BVSalud | TJSP, JusBrasil (formerly Jusbr) | Instagram, Facebook | ReceitaWS, TSE |
| **USA** | SEC EDGAR, state SOS, OpenCorporates | LinkedIn US, Glassdoor | Google Scholar, ORCID, PubMed | PACER, court records | Instagram, Facebook, X | FOIA, state courts |

> **DRY Note:** Additional country-specific corporate, identity, and threat-intelligence resources are consolidated in `references/crypto-threat-darkweb.md` Sections 22.3 (LatAm/Russia/China/Iran), 22.4 (Asia-Pacific), 22.5 (MENA), and 22.6 (Africa). The table above provides person-investigation-specific pivots not covered in those sections. When adding a new country, copy the template row and fill in the sources.

#### §40.6.6 Geographic-Professional Triangulation Checkpoint (MANDATORY)

**When to trigger:** After Phase 2 of ANY person investigation, when 3+ data sources have been found.

**Purpose:** Verify that all discovered data points belong to the SAME person by triangulating geographic, professional, and temporal signals.

```
CHECKLIST — Execute after Phase 2:
  1. LOCATION CONSISTENCY:
     - Do ALL sources agree on the same city/country?
     - If LinkedIn says "City A" but a court record says "Country B" → FLAG as possible collision
     - Minor relocations (e.g., studying abroad) are acceptable IF temporally consistent

  2. PROFESSIONAL CONSISTENCY:
     - Do employment/education history form a logical timeline?
     - "Engineer at Company A (2018) → Student at University B (2020)" = PLAUSIBLE
     - "CEO of Corp X (2015) → Intern at Startup Y (2023)" = IMPLAUSIBLE → FLAG

  3. TEMPORAL CONSISTENCY:
     - Dates across sources must form a non-contradictory timeline
     - Publication date, graduation date, employment start → must be chronologically possible
     - If source A says "graduated 2015" and source B says "enrolled 2018" → FLAG

  4. RELATIONAL OVERLAP:
     - Do 2+ sources mention the same connections (colleagues, co-authors, associates)?
     - If LinkedIn mentions OWASP and a conference page mentions OWASP + same name → STRONG signal

  5. FULL LEGAL NAME CROSS-CHECK:
     - Business registries often contain full legal names (including middle names)
     - If web search reveals "FirstName MiddleName LastName" but social media shows "FirstName LastName"
     → These MAY be the same person (middle name omitted in social media)
     → Check if additional data (company, city, profession) overlaps
     → Apply Entity Resolution Graph (Section 34.19) with the additional node

  6. DECISION:
     IF ALL 5 checks pass → CONFIRMED: same person across sources
     IF 1-2 checks flag → FIRM: likely same person, document discrepancies
     IF 3+ checks flag → TENTATIVE: possibly different people, apply ERG
```

---

## §41. Person Investigation Output Format

### Per-Person Report Structure
When investigating a person, use this output format instead of the general output format (§2.2 in SKILL.md). Render all labels in the user's language (e.g., "CONFIRMED PROFILE" -> "PERFIL CONFIRMADO" for Spanish-speaking users), per the Language Adaptation Rule in SKILL.md:

```
PERSON INVESTIGATION
Target: [Full Name]
Date: [UTC ISO 8601]
Source Methodology: Agent's web_search + web_scrape capabilities (no authenticated access)

CONFIRMED PROFILE:
  Name: [full name]
  LinkedIn: [URL or "Not found"]
  Location: [city, country]
  Occupation: [role/title]

DATA WITH VERIFIABLE SOURCES:
  1. [Data point]
     Source: [exact URL]
     Method: [web_search query / web_scrape URL / http_request API]
     Confidence: [LEVEL]

  2. [Data point]
     Source: [exact URL]
     Method: [web_search query / web_scrape URL / http_request API]
     Confidence: [LEVEL]

   ... (one entry per verified fact)

UNVERIFIABLE DATA:
   - [data point]: No verifiable public source found

DISCARDED PROFILES (false positives):
   - [Profile URL/Name]: Reason for discard [wrong company, wrong location, etc.]

ADDITIONAL FINDINGS:
   - [any relevant finding: social accounts, publications, etc.]

INVESTIGATION NOTES:
   - [limitations found, data that requires authenticated access, etc.]
```

### Profile Match Confidence Matrix
| Signals Matched | Confidence | Label |
|---|---|---|
| Name only (1 source) | TENTATIVE | CANDIDATE |
| Name + 1 context signal (2 sources) | FIRM | PROBABLE |
| Name + 2+ context signals (3+ sources) | CONFIRMED | CONFIRMED |
| Name + photo + context (multiple sources) | CONFIRMED | VERIFIED |

(Localize labels into the user's language — e.g., CANDIDATE -> CANDIDATO, VERIFIED -> VERIFICADO — per the Language Adaptation Rule.)

## 59. Git History Identity Archaeology

Repository history keeps identity evidence that web profiles clean up: the mailbox a commit was authored from, the numeric account id inside a `noreply` address, the authors who never appear on the organisation roster. This section turns that material into graded findings for the §18 and §34 workflows, and it extends the secret-hunting workflow in `references/regex-catalog.md` with an identity lens.

### 59.1 The commit-email trail
- Clone with `--mirror` (all refs, not only the default branch) and read authors with `git log --format='%an|%ae|%ad' --all`. The profile shows a display name; the history shows the machine identity behind it.
- Read the same data without cloning: `api.github.com/repos/<owner>/<repo>/commits` exposes `author.email`, and `github.com/<owner>/<repo>/commit/<sha>.patch` renders the diff with its `From:` header.
- Deletions are edits with memory: `git log --diff-filter=D` names files the author removed, and those names are often the better pivot than what survived.

### 59.2 The numeric noreply pivot
- A privacy-mode commit address embeds the internal user id: `12345678+login@users.noreply.github.com`. Renames, rebrandings and deleted accounts leave the id behind, and `api.github.com/user/<id>` resolves it to the current login.
- A noreply id bridging an old alias to a present account is a linkage, not an identity: grade it with the §33 rules and look for a second confirmation before naming a person.
- Commits made before the "keep my email private" toggle often carry a plain mailbox with a timestamp. Report it as a historical data point, not as a present preference.

### 59.3 The organisation as a social graph
- Compare the published roster (`api.github.com/orgs/<org>/public_members`) with the real committers of the repositories. Accounts that ship code without appearing on the roster are a finding on their own.
- Stars, watches, forks and gists are hard-to-fake actions; they describe what someone works on better than a self-written bio does.
- Commit cadence, commit-time distribution and time-zone clustering approximate collaboration structure and, sometimes, the working hours of a contributor's day.

### 59.4 Searching history without cloning everything
- Web code search covers the default branch of indexed repositories only. It is a discovery instrument, not a completeness claim; say so in the report.
- Pickaxe over a mirror clone finds where a string entered or left the tree: `git log -S'<token>' --all --oneline`. Pair it with the regex catalog in `references/regex-catalog.md` for secret-shaped strings, and run `trufflehog` or `gitleaks` over the same mirror for the systematic pass.
- Deleted work survives: a commit stays reachable through any fork that retained the sha, and unlisted secret gists remain readable by URL while the link stays unshared.

### 59.5 Grading and ethics
- Never authenticate with a recovered credential — not even once, not even read-only. Validate the shape with `references/validators.md` and handle the rest under the disclosure rules in `references/reporting-bugbounty.md`.
- Report the three layers separately: the commit-mailbox claim, the noreply-id linkage and each corroboration. Self-asserted profile text is the weakest layer; a commit sha, a stable id and a matching organisation roster are stronger.
- Attach the commit sha as the evidence pointer for every claim, so the reader can re-check the exact line that supports it.
