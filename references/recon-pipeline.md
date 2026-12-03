# Recon Pipeline and Asset Graph Discipline

## 7. Recon Pipeline (5 Stages)

**Mode gate (applies to every stage):** default to **passive mode** — third-party DNS/CT/archive/asset databases, public repositories and already-published data. **Active mode** is a separate, explicitly authorized operation: direct target traffic or probing (AXFR/zone transfer, DNS brute force, `naabu`, `masscan`, `nuclei`, `ffuf`, `httpx` against the target, vulnerability probes and 403/WAF bypass). Confirm that the target, paths, methods, ports and rate are in scope under §1 in `SKILL.md` **before** each active command; stop when authorization is absent or withdrawn. Prefer a passive source when it answers the same question. Investigative Mode remains passive-only.

### Stage 1 - Seed Discovery
Establish ground truth of who/what the target is.
- **RDAP first**: structured JSON domain registration via rdap.org (RFC 9082/9083); availability and redaction vary by registry and TLD. Use WHOIS where the registry still provides it, and correlate both rather than assuming a global cutover date.
- ASN enumeration (Hurricane Electric BGP Toolkit, RIPEstat, BGPView)
- DNS records (A/AAAA/MX/TXT/NS/SOA/CAA)
- Certificate Transparency history (crt.sh, Censys)
- Hints: 40 TXT verification token patterns mapping to SaaS products (see references/wordlists.md)
- **DomainTools** — historical WHOIS showing past ownership and registrar changes (where RDAP lacks history)

### Stage 2 - Asset Expansion
Discover everything belonging to the target.
- Subdomain enumeration (passive: crt.sh, VirusTotal, OTX, Shodan; add permutations/bruteforce only after the §1 active-mode gate in `SKILL.md`)
- **Subdomain tools (extended)**: Chaos (ProjectDiscovery research dataset, dataset use only); OneForAll, Amass (OWASP), and Assetfinder only in passive collection modes — any target DNS brute force, resolution, or direct request requires the §1 active-mode gate
- Cloud bucket permutations (6 prefixes x 15 suffixes per provider - see references/wordlists.md)
- Typosquat generation (dnstwist variants, resolve, RDAP)
- Wayback CDX archive endpoints
- Mobile app discovery (Android: google-play-scraper; iOS: iTunes Search API)
- DNS deep walking (NSEC; AXFR only with explicit active-mode authorization under §1 in `SKILL.md`)
- LinkedIn employee enumeration, email-pattern derivation

### Stage 3 - Enrichment
Add depth to discovered assets.
- Port + service detection (passive: Shodan InternetDB, FOFA, ZoomEye, Criminal IP, Netlas.io; direct `naabu`/`masscan` only after the §1 active-mode gate in `SKILL.md`)
- TLS handshakes (cert chain, JARM, favicon mmh3 hash)
- Web tech detection (httpx with ~600 signatures; WhatWeb for CMS/framework/plugin identification; LeakIX for exposed data/files)
- WAF/CDN inference, origin discovery (see Section 15)
- Security header audit
- Bulk screenshots for visual triage
- Email harvesting (6 parallel sources) + email security audit (SPF/DMARC/DKIM/BIMI/MTA-STS)
- GitHub code-search dorking (13 dork templates + the secret-pattern catalog - see references/regex-catalog.md)
- JavaScript deep analysis (sourcemaps, secrets, endpoints, internal hosts)
- SSO/IdP fingerprinting (see Section 9)

**Shodan C2-framework query dictionary (attribute infrastructure without touching it):**

| Framework | Shodan query |
|---|---|
| Cobalt Strike | `product:"Cobalt Strike Beacon"` |
| Covenant | `http.html:"Covenant" http.title:"Covenant"` |
| Sliver | `ssl.cert.subject.cn:"multiplayer" ssl.cert.issuer.cn:"operators"` |
| Havoc | `http.html_hash:-1472705893` |
| Generic redirector | `asn:AS<NNNNN> http.title:"Redirector"` |
| Cert-CN pivot | `ssl.cert.subject.CN:"<cn>"` |
| Host-key fingerprint pivot (origin behind CDN/Tor) | `ssh.fingerprint:"..."` / `ssl.cert.fingerprint:"..."` |

Cross-reference hits with VirusTotal/hashes (`references/identity-api-cloud.md` §12) and the C2 chatter feeds (`references/crypto-threat-darkweb.md` §23). Censys equivalents use `services.tls.certificates.leaf_data.subject` / `services.ssh.server_host_key` syntax.

**New-certificate watch (lookalike pre-detection):** Certstream (`wss://certstream.calidog.io/`) streams every CT-log issuance in real time; filter by Levenshtein similarity ratio ≥0.75–0.8 against watched domains + brand keywords to flag lookalike certificates at issuance — the earliest possible phishing warning. crt.sh niceties: `exclude=expired` param; tldextract-based exclusion of legitimate same-brand certs reduces false positives (§35 in phishing-advanced for the response playbook).
- API discovery (Swagger, GraphQL, Postman - see Section 10)
- Secrets beyond GitHub (Postman workspaces, Stack Exchange, Trello/Notion/Atlassian)
- Vendor product fingerprinting (22 vendors - see references/wordlists.md)
- Container/CI-CD/cloud-native exposure check
- Job posting harvest for tech-stack inference

### Stage 4 - Exposure Analysis
Convert assets into findings.
- Nuclei (active-mode only under §1 in `SKILL.md`; prefer passive CVE/banner correlation for an initial exposure hypothesis)
- TLS deep audit (sslyze, testssl.sh)
- Breach x identity correlation (HudsonRock Cavalier + HIBP + DeHashed + IntelX)
- Misconfiguration probes (.git/config, .env, phpinfo, actuators, _cat/indices)
- Vulnerability prioritization (CVE x EPSS x CISA KEV - see Section 16)

### Stage 5 - Reporting
Make the work usable.
- Risk scoring (CVSS + program-specific weights)
- Asset graph export (D3-friendly, GraphML, JSON)
- Client report (exec summary + technical detail + remediation)
- Reproduction package (run_id, tool versions, raw evidence, JSONL log)
- Bug bounty submission (if applicable)

### Stage 5.1 — Post-Recon Confirmation Chain (CLI)

Once a Stage-2/3 sweep surfaces candidate findings, hand off to the appropriate CLI tool with the canonical command line. **Always verify with the lowest-noise tool first** (httpx), then escalate. The commands below are **active-mode examples**, not passive substitutes: apply the §1 gate in `SKILL.md` to the confirmed target/scope and respect its rate limit before running them.

| Step | Tool | What it filters | Canonical command |
|---|---|---|---|
| 1. Live hosts | `httpx` | Discovered subdomains/URLs → live hosts with status code, title, tech-detect | `cat subs.txt \| httpx -sc -title -tech-detect -o live.txt` |
| 2. Open ports | `naabu` | Live hosts → open TCP ports (top-100 by default; expand with `-top-ports 1000`) | `naabu -list live.txt -top-ports 1000 -o ports.txt` |
| 3. Known-CVE match | `nuclei` | Live URLs or live hosts → CVE banner matches (templates per `references/wordlists.md`) | `nuclei -l live.txt -t cves/ -o findings_cves.txt` |
| 4. Web content fuzz | `ffuf` | One root URL → directories/files (use `~/SecLists/Discovery/Web-Content/common.txt`) | `ffuf -w ~/SecLists/Discovery/Web-Content/common.txt -u https://<DOMAIN>/FUZZ -mc 200,301,302,403` |
| 5. 403 bypass | `byp4xx` | One URL → header-tricks that may flip 403 → 200 | `byp4xx -u https://<DOMAIN>/admin` |
| 6. Endpoint verification | `httpx` | URLs from Google-dork output → confirm still live before reporting | `echo "https://example.com/found-url" \| httpx -sc -title -mc 200,301,302,403` |

**Sequencing discipline:** §1 in `SKILL.md` gates `naabu`, `masscan`, `nuclei`, `ffuf`, `byp4xx` and every direct target request in this chain; `httpx` from stdin (`-u` is the single-target alternative) also sends active traffic. Re-check dynamic claims with the narrowest authorized method. A dead live URL requires alternate or archived content verification before the claim is reported as current; transport failure alone neither confirms the claim nor invalidates preserved evidence. Keep the final client output scoped to verified findings and redact credentials/PII before export.

**Remediation template (one line per fix):** once the findings file is closed, write `remediation_<DOMAIN>.txt` with one bullet per actionable item — e.g. "Rotate all keys found in exposed `.env` files"; "Add `X-Robots-Tag: noindex, nofollow` to `/private/`"; "Move `.git` outside the webroot". The remediation file is the contract that closes the engagement.

### Pipeline Priority (highest signal density first)
1. Breaches (HudsonRock Cavalier + HIBP + DeHashed + IntelX)
2. GitHub recon (code-search dorks)
3. Nuclei misconfiguration sweep (authorized assessment only; §1 active-mode gate)
4. Cloud buckets
5. Ports (Shodan InternetDB)
6. Email OSINT
7. Web tech / WAF / screenshots
8. Wayback archived content
9. DNS deep + email security
10. Certificates (CT-log timeline)
11. ASN + reverse DNS
12. RDAP/WHOIS
13. archive.today captures
14. Security headers
15. Supply chain (package registries, typosquat)

### Time Budgeting

| Stage | Small (<100 emp) | Medium (100-1K) | Large (1K+) |
|---|---|---|---|
| 1. Seed | 30 min | 30 min | 30 min |
| 2. Expansion | 1-2 h | 2-4 h | 4-8 h |
| 3. Enrichment | ~1 h/100 webapps | ~1 h/100 webapps | ~1 h/100 webapps |
| 4. Exposure | 1-3 h | 3-6 h | 6-12 h |
| 5. Reporting | 2-4 h | 4-8 h | 1-2 days |

**Engagement profiles:**
- **1h rapid recon** - Stage 1 (15 min) + passive subdomain (10 min) + Shodan InternetDB (5 min) + email harvest (10 min) + breach lookup (10 min) + exec summary (10 min)
- **4h focused recon** - adds: full email harvest, LinkedIn enum, SPF/DMARC, typosquat, SSO fingerprinting
- **1d standard recon** - full Stages 1-4, per-asset findings + asset graph + exec summary
- **1w deep recon** - all standard + deep user enum, JS analysis, mobile surface, cloud-native, vendor products, package registries, vuln prioritization

---

## 8. Asset Graph Discipline

### Asset Types (38)
| Category | Types |
|---|---|
| DNS/Network | domain, subdomain, ip, netblock, asn, ipv6_subnet |
| Service | port, service, certificate |
| Identity | email, person, credential, phone_number |
| Code/Config | repo, secret |
| Cloud/Storage | bucket, firebase_project, serverless_function, container_registry |
| Web | webapp, wayback_endpoint, api_endpoint, api_spec, graphql_schema |
| Mobile | mobile_app, deep_link, exported_component |
| Social | social_account, messaging_channel |
| Phishing/Adversarial | typosquat_domain, phishing_infrastructure |
| Collaboration/SaaS | postman_collection, postman_workspace, saas_public_surface |
| Physical | location, vehicle, vessel, aircraft |

### Edge Types (expanded)
RESOLVES_TO, HOSTED_ON, IN_NETBLOCK, BELONGS_TO_ASN, LISTED_IN_CERT, OWNED_BY, ALIAS_OF, BREACHED_FROM, EMPLOYED_BY, HOSTS_REPO, TYPOSQUAT_OF, EXPOSES, REQUIRES_AUTH, LEAKS_SCHEMA, CONTAINS_SECRET, TALKS_TO_HOST, HAS_SOCIAL_ACCOUNT, LOCATED_AT, REGISTERED_TO, COMMUNICATES_VIA, USES_SERVICE, DEPLOYED_ON, VISUAL_LINK, SHARES_NS_WITH, SHARES_MX_WITH

Pivot rule for the shared-infrastructure edges: domains sharing name servers or mail servers are a **clustering hypothesis**, not proof of one operator, even on niche providers or when WHOIS is redacted. CDN and hosting providers, managed DNS/mail services, and shared tenant infrastructure produce false positives. Enumerate domains on the same NS/MX pair via passive-DNS sources (§8.3) as candidate leads, then require target-specific ownership evidence under `references/identity-api-cloud.md` §9.3.1 before assigning `OWNED_BY`.

**Analytics-identifier pivot (lead only):** extract legacy `UA-<account>-<property>` and current `G-<measurement-id>` / `GTM-<container-id>` values from live pages and existing archived captures, then group domains by the exact identifier. Preserve the observed live/archive dates; shared agency templates, reused containers, or later ownership changes can explain a match. Treat each cluster as an `ALIAS_OF`/`VISUAL_LINK` candidate lead, never ownership proof. Reuse the §8 archival workflow rather than creating a separate capture process. Source: [Bellingcat, Using the Wayback Machine and Google Analytics to Uncover Disinformation Networks](https://www.bellingcat.com/resources/2024/01/09/using-the-wayback-machine-and-google-analytics-to-uncover-disinformation-networks/).

### Discipline Rules
- Every discovery is a typed asset, never a free-floating string
- Dedup by key, not by value (sub:api.example.com and webapp:https://api.example.com/ are different assets)
- Provenance is non-negotiable - sources[] must list every confirming source
- Confidence is per-source, then aggregated
- Late binding via sidecar JSON files between modules

### Asset Triage Priority
1. **Auth hosts** (auth., login., sso., idp., accounts., oauth.)
2. **Admin paths** (/admin, /dashboard, /console, /manager)
3. **Dev/staging** (dev., staging., test., sandbox., qa.)
4. **API hosts** (api., services., gateway., graph.)
5. **Customer-facing** (portal., app., my., account.)
6. **Marketing** (www., blog., news., careers.)

### Web Archival (Advanced Techniques)
- **archive.today** (archive.today) — independent archiving service, captures pages Wayback misses, URL pattern search
- **PageStash** (pagestash.app) — modern web archival tool for OSINT investigations
- **Wayback CDX API advanced**: wildcard search (`*`), date range filtering, MIME type filtering, status code filtering, collapse deduplication
- **EBU Spotlight Archival Guide** (spotlight.ebu.ch) — advanced Wayback Machine techniques for journalists/investigators
- **Technique**: select relevant pages and archive a minimal evidence set (claim-bearing pages, referenced assets and timestamps), using archive.today or Wayback where publication would expose sensitive URLs or personal data. Avoid blanket submission of personal, credentialed or out-of-scope pages to third-party archives; record what was intentionally not archived.

### JA4+ TLS Fingerprinting
JA3 has been superseded by JA4+ as the 2025 TLS fingerprinting standard. For the full reference (format, tools, migration guide), see `wordlists.md` (JA4+ Fingerprint Reference).

### Supply Chain Reconnaissance
Identify target's published packages and check for supply chain threats. The canonical methodology is §35 in `references/phishing-advanced.md`; do not duplicate the workflow here.

---

### 8.1 web_scrape-as-API Pattern Library

When `http_request` is NOT available (native-only mode), `web_scrape` can substitute for many API calls. This section catalogs patterns for accessing structured data through web scraping instead of direct HTTP requests.

### 8.2 CORS Proxy Chain (Browser-Side Fallback)

When the agent runs in a browser shell (or `web_scrape` only) and the target API rejects cross-origin requests, prefer the agent's own HTTP capability or a **self-hosted relay**. Public CORS bridges are a last-resort, two-relay rotation with **timeout-aware fallback**, not an anonymity or authorization mechanism: use them only when the engagement authorizes sending the URL to a third party, and never put PII, credentials, tokens, non-public paths or investigation-sensitive query parameters in the request. A relay operator can observe the target URL and response; if any such data is present, use a self-hosted relay or report the gap.

| Relay | URL pattern |
|---|---|
| cors.eu.org | `https://cors.eu.org/<encoded>` |
| AllOrigins (raw) | `https://api.allorigins.win/raw?url=<encoded>` (origin flaky; probe first) |

Pseudocode (drop-in for any `web_scrape`-only agent):
```text
PROXY_LIST = [cors_eu_org, allorigins_raw]
for make in PROXY_LIST:
    try:
        r = fetch(make(target_url), timeout=13000)
        if r.ok: return r
    except Timeout: continue
return None   # caller decides fallback (DNS-over-HTTPS, archive.today, Wayback)
```

**Quotas & etiquette:** `cors.eu.org` enforces per-IP rate limits; do not rotate relays to evade a quota. Use the lowest request volume that answers the question, and never chain the same relay twice for the same target. Detect quota-exceeded markers in responses (`"API count exceeded"`, `"API Key Required"`, `"Increase Quota"`) and skip the rest of the chain for that target.

**Relay volatility:** public bridges rot quickly. On the 2026-12-02 check `corsproxy.io` answered 401 (key now required) and the CodeTabs bridge 522, so both were dropped from the chain; `allorigins.win` flapped between 522 and 200 the same day. Probe the live chain with `scripts/check_sources.sh --relays` before relying on it, and prefer the agent's own HTTP tool or a self-hosted relay when one is available.

### 8.3 Subdomain & Endpoint Source Registry

Ten real-time API sources that aggregate passive-DNS, certificate-transparency, archive, and threat-intel pivots. All return JSON or text that `web_scrape` can parse. For agents with `http_request`, hit them directly; for browser-only agents, use the §8.2 proxy chain.

**Subdomain sources** (return subdomains + sometimes IPs):

| Source | Endpoint | Mode | Notes |
|---|---|---|---|
| crt.sh | `https://crt.sh/?q=%.<DOMAIN>&output=json` | JSON | CT logs; coverage varies by domain/log inclusion and is not a completeness guarantee; works with direct `fetch()` (no CORS issue) |
| HackerTarget | `https://api.hackertarget.com/hostsearch/?q=<DOMAIN>` | text CSV | Returns `subdomain,ip` lines; quota-string detection built in |
| URLScan.io | `https://urlscan.io/api/v1/search/?q=page.domain:<DOMAIN>&size=100` | JSON | Use page.domain field; size 100 max per request |
| JLDC / Anubis | `https://anubisdb.com/anubis/subdomains/<DOMAIN>` | JSON array | Cross-source passive-DNS aggregator |
| CertSpotter | `https://api.certspotter.com/v1/issuances?domain=<DOMAIN>&include_subdomains=true&expand=dns_names` | JSON | Direct fetch works; expand=dns_names required |
| RapidDNS | `https://rapiddns.io/subdomain/<DOMAIN>?full=1` | HTML scrape | Regex `([a-z0-9][a-z0-9\-\.]*\.<DOMAIN>)` |
| DNSRepo | `https://dnsrepo.noc.org/?domain=<DOMAIN>` | HTML scrape | Regex same as RapidDNS |
| AlienVault OTX | `https://otx.alienvault.com/api/v1/indicators/domain/<DOMAIN>/passive_dns?limit=500&page=<N>` | JSON, paginated | Direct fetch works; paginate up to 5 pages |
| Wayback CDX | `https://web.archive.org/cdx/search/cdx?url=*.<DOMAIN>/*&output=text&fl=original&collapse=urlkey&limit=50000` | text stream | Stream-paginate with 50k cap; mixed-content-safe via https |

**Endpoint sources** (return URLs + sometimes HTTP status):

| Source | Endpoint | Mode | Notes |
|---|---|---|---|
| Wayback CDX | `https://web.archive.org/cdx/search/cdx?url=*.<DOMAIN>/*&output=json&fl=original,statuscode&collapse=urlkey&limit=50000` | JSON | High-recall; collapse by urlkey deduplicates |
| Common Crawl | `https://index.commoncrawl.org/<ID>-index?url=<DOMAIN>&matchType=domain&output=json&limit=15000` | JSON stream | **Resolve `<ID>` dynamically** from `https://index.commoncrawl.org/collinfo.json` (pick the newest `CC-MAIN-YYYY-WW`); fallback to a recent hardcoded ID when offline |
| OTX URL list | `https://otx.alienvault.com/api/v1/indicators/domain/<DOMAIN>/url_list?limit=500&page=<N>` | JSON, paginated | Paginate up to 10 pages; HTTP code in `result.urlworker.http_code` |
| URLScan.io | `https://urlscan.io/api/v1/search/?q=page.domain:<DOMAIN>&size=100` | JSON | Same endpoint as subdomain use; reuse result |
| HackerTarget | `https://api.hackertarget.com/pagelinks/?q=https://<DOMAIN>` | text | One URL per line; skip static assets (`.png .ico .woff …`) |

**ASN/IP & network enrichment (keyless JSON; transport responses observed 2026-12-02, not a semantic verification of field accuracy or current availability):**

| Source | Endpoint | Mode | Notes |
|---|---|---|---|
| RIPEstat as-overview | `https://stat.ripe.net/data/as-overview/data.json?resource=AS<NNNNN>` | JSON | ASN → holder + country; first call of the ASN chain |
| RIPEstat announced-prefixes | `https://stat.ripe.net/data/announced-prefixes/data.json?resource=AS<NNNNN>` | JSON | ASN → live announced prefixes |
| RIPEstat prefix-overview | `https://stat.ripe.net/data/prefix-overview/data.json?resource=<IP_or_prefix>` | JSON | IP/prefix → ASN + holder + covering prefix |
| PeeringDB netixlan | `https://www.peeringdb.com/api/netixlan?asn=<ASN>` | JSON | ASN → IXP ports; exchange/facility footprint |
| PeeringDB net | `https://www.peeringdb.com/api/net?limit=1&name__startswith=<NAME>` | JSON | Org name → ASN resolution |

**Pagination rule:** when a source returns `next != null` or results >= the requested limit, paginate up to `maxPages` (subdomains: 5; endpoints: 10). When `maxPages` is reached, move on — exhaustive pagination rarely yields new subdomains beyond page 3.

**Common-Crawl index resolver** (paste into your agent; runs once per session):
```text
INDEX = fetch("https://index.commoncrawl.org/collinfo.json").json()
       .map(e => e.id.match(/CC-MAIN-\d{4}-\d+/)?.[0])
       .filter(Boolean)
       .sort()[last]   # newest
# fallback when collinfo.json is offline:
FALLBACK = "CC-MAIN-2025-43"
```

**Wayback CDX header note:** the stream mode (`output=text&fl=original`) returns one URL per line and is much faster than JSON for large domains. Use text-stream with a 50 000-record cap and reject lines starting with `error`, `<html`, or empty.

### 8.4 Persistent Recon & Delta Diffing

One-shot recon measures a moment; a stable store measures change:

- Write every run's results to a per-target store at a STABLE (non-timestamped) path: `recon/<domain>.db` (SQLite or JSONL).
- On re-run, diff against the store and emit ONLY what is new (new subdomains, new open ports, new cert issuances, changed page bodies) — turning repeated recon into continuous attack-surface monitoring.
- Wildcard/parking detection: hash page bodies (SHA-256) and group hosts by `body_hash` — hosts serving identical content are wildcard-DNS or parked pages, and the shared-hash group lets you discount whole clusters at once.
- Passive/active split for authorization (§1 in `SKILL.md`): passive modules (CT logs, code repos, asset DBs, §8.3 registry) are invisible to the target and run on any authorized engagement; active modules (zone transfers, vhost probing, spiders, fuzzing) are detectable — authorized targets only.
- Record the exact command (`--cmd` convention) with each result set so a report can reproduce its own input.
- Deferred-pivot pattern: when a pivot exceeds the current budget, record it as a resumable queued item in the result file (Result Persistence Layer, §50 in `references/reporting-bugbounty.md`) instead of losing it.

### Pattern 1: JSON API via web_scrape

Many free APIs return JSON. Use `web_scrape` to hit the endpoint and parse the response:

| API | URL Pattern | Returns | web_scrape Notes |
|---|---|---|---|
| Shodan InternetDB | `https://internetdb.shodan.io/{IP}` | JSON: ports, hostnames, CPEs, vulns (NO banners) | Parse JSON from page content |
| ip-api.com | `http://ip-api.com/json/{IP}?fields=status,message,country,regionName,city,zip,lat,lon,timezone,isp,org,as` | JSON: geolocation | Free tier, 45 req/min |
| RDAP | `https://rdap.org/domain/{DOMAIN}` | JSON: registration data | Parse JSON response |
| RDAP IP | `https://rdap.org/ip/{IP}` | JSON: IP registration | Parse JSON response |
| ipinfo.io | `https://ipinfo.io/{IP}/json` | JSON: IP info | 50K requests/month free |
| Open-Meteo | `https://api.open-meteo.com/v1/forecast?latitude={LAT}&longitude={LON}&hourly=temperature_2m` | JSON: weather | Free, no key |
| GitHub API | `https://api.github.com/search/code?q={QUERY}` | JSON: code results | Unauthenticated: 10 req/min |

**Usage pattern:**
1. Use `web_scrape` on the full API URL
2. The page content IS the JSON response
3. Extract structured data from the JSON
4. If the endpoint requires POST or custom headers, web_scrape may not work → fall back to web_search to find alternative access

### Pattern 2: HTML Table Extraction

Many tools present data in HTML tables. Use `web_scrape` to extract table rows:

| Target | URL | Data | Extraction |
|---|---|---|---|
| crt.sh | `https://crt.sh/?q=%25.{DOMAIN}` | Certificate logs | Extract `<tr>` rows from results table |
| SecurityTrails | `https://securitytrails.com/domain/{DOMAIN}/dns` | DNS records | Extract from page tables |
| FOFA | `https://en.fofa.info/result?qbase64={BASE64_QUERY}` | Cyber assets | Extract result entries |
| DNSDumpster | `https://dnsdumpster.com/` | DNS records | Requires form submission — use web_search dork instead |

### Pattern 3: Search Engine as Data Source

When direct API access is blocked, use search engines to discover cached/indexed data:

**Finding cached API responses:**
- `site:internetdb.shodan.io "{IP}"` — Google may cache Shodan data
- `site:crt.sh "{DOMAIN}"` — cached certificate logs
- `site:web.archive.org "{URL}"` or direct Wayback CDX query — historical captures of the URL
- `"{DOMAIN}" "port" "open" "vulnerability"` — find sites that mention target's infrastructure

> **Note:** Google's `cache:` operator was retired in 2024 — do not use it. Use archive.today and the Wayback Machine for cached content instead (see §51.6 in `references/investigation-protocols.md`).

**Finding alternative data sources:**
- `"{PHONE}" "carrier" OR "line type" OR "owner"` — discover caller ID sites
- `"{DOMAIN}" "dns records" OR "subdomains" OR "ip address"` — find recon aggregators
- `"{EMAIL}" "breach" OR "leaked" OR "pwned"` — find breach mentions

### Pattern 4: Page Content Parsing

When a tool website presents data in free-text HTML:

1. `web_scrape` the full page
2. Look for structured data patterns: key-value pairs, labeled sections, tables, lists
3. Extract relevant data points
4. Cross-reference with other sources before reporting

**Example:** Scraping a phone lookup page that returns:
```html
<div class="result">
  <span class="label">Carrier:</span> <span class="value">Oi S.A.</span>
  <span class="label">Line Type:</span> <span class="value">Fixed Line</span>
  <span class="label">Region:</span> <span class="value">Rio Grande do Sul</span>
</div>
```
→ Extract: carrier=Oi S.A., line_type=Fixed Line, region=Rio Grande do Sul

### Pattern 5: URL Construction for Data Access

Some services expose data through predictable URL patterns:

| Service | URL Pattern | Data |
|---|---|---|
| Gravatar | `https://www.gravatar.com/{MD5(email)}` | Profile photo |
| GitHub Avatar | `https://github.com/{username}.png` | Profile picture |
| YouTube Channel | `https://www.youtube.com/@{username}` | Channel data |
| Reddit User | `https://www.reddit.com/user/{username}` | Profile |
| Instagram | `https://www.instagram.com/{username}/` | Profile |
| TikTok | `https://www.tiktok.com/@{username}` | Profile |
| Twitch | `https://www.twitch.tv/{username}` | Channel |
| Medium | `https://medium.com/@{username}` | Articles |
| Dev.to | `https://dev.to/{username}` | Posts |
| Keybase | `https://keybase.io/{username}` | Identity proofs |

Note: Instagram profiles may require login to view full content. Treat visible search snippets as unverified leads under `references/investigation-protocols.md` §44; verify claims through an authorized source read before reporting them.

### Pattern Limitations

| Limitation | Impact | Mitigation |
|---|---|---|
| JavaScript-rendered pages | web_scrape may only get initial HTML without JS execution | Use an authorized browser/render or an existing archive.today/Wayback snapshot; otherwise choose an alternative source. Google/Bing caches are retired |
| Authentication required | web_scrape cannot provide credentials | Use Google dork to find indexed public data |
| POST requests | web_scrape typically only supports GET | Fall back to web_search for POST-based tools |
| Pagination | Only first page of results visible | Use search operators to get deeper results |
| Rate limiting | Same as direct HTTP access | Follow per-source rate limits (§51.4 in `references/investigation-protocols.md`) |
| CAPTCHA | Blocks access to data | See Section 51 Anti-Block Protocol |
