# Recon Pipeline and Asset Graph Discipline

## 7. Recon Pipeline (5 Stages)

### Stage 1 - Seed Discovery
Establish ground truth of who/what the target is.
- **RDAP** (replaced WHOIS for gTLDs, Jan 2025): structured JSON domain registration via rdap.org; WHOIS sunsetted by ICANN — use RDAP (RFC 9082/9083) as primary, WHOIS only for ccTLDs still supporting it
- ASN enumeration (Hurricane Electric BGP Toolkit, RIPEstat, BGPView)
- DNS records (A/AAAA/MX/TXT/NS/SOA/CAA)
- Certificate Transparency history (crt.sh, Censys)
- Hints: 40 TXT verification token patterns mapping to SaaS products (see references/wordlists.md)
- **DomainDetails.com** — historical WHOIS showing past ownership and registrar changes (where RDAP lacks history)

### Stage 2 - Asset Expansion
Discover everything belonging to the target.
- Subdomain enumeration (passive: crt.sh, VirusTotal, OTX, Shodan; then permutations/bruteforce)
- **Subdomain tools (extended)**: Chaos (ProjectDiscovery research dataset), OneForAll, Amass (OWASP), Assetfinder
- Cloud bucket permutations (6 prefixes x 15 suffixes per provider - see references/wordlists.md)
- Typosquat generation (dnstwist variants, resolve, RDAP)
- Wayback CDX archive endpoints
- **archive.today** (archive.today) — independent web archiving, capture pages that Wayback misses, advanced URL pattern search
- Mobile app discovery (Android: google-play-scraper; iOS: iTunes Search API)
- DNS deep walking (NSEC, AXFR opportunism)
- LinkedIn employee enumeration, email-pattern derivation

### Stage 3 - Enrichment
Add depth to discovered assets.
- Port + service detection (Shodan InternetDB free, naabu/masscan if authorized; also FOFA, ZoomEye, Criminal IP, Netlas.io for broader coverage)
- TLS handshakes (cert chain, JARM, favicon mmh3 hash)
- JA4+ TLS fingerprinting (see `wordlists.md` JA4+ reference)
- Web tech detection (httpx with ~600 signatures; WhatWeb for CMS/framework/plugin identification; LeakIX for exposed data/files)
- WAF/CDN inference, origin discovery (see Section 15)
- Security header audit
- Bulk screenshots for visual triage
- Email harvesting (6 parallel sources) + email security audit (SPF/DMARC/DKIM/BIMI/MTA-STS)
- GitHub code-search dorking (13 dork templates + the secret-pattern catalog - see references/regex-catalog.md)
- JavaScript deep analysis (sourcemaps, secrets, endpoints, internal hosts)
- SSO/IdP fingerprinting (see Section 9)
- API discovery (Swagger, GraphQL, Postman - see Section 10)
- Secrets beyond GitHub (Postman workspaces, Stack Exchange, Trello/Notion/Atlassian)
- Vendor product fingerprinting (22 vendors - see references/wordlists.md)
- Container/CI-CD/cloud-native exposure check
- Job posting harvest for tech-stack inference
- Supply chain exposure check (npm/PyPI packages, typosquat detection, dependency confusion — see Section 35)

### Stage 4 - Exposure Analysis
Convert assets into findings.
- Nuclei (15 always-on checks + optional binary)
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

### Pipeline Priority (highest signal density first)
1. Breaches (HudsonRock Cavalier + HIBP + DeHashed)
2. GitHub recon (code-search dorks)
3. Nuclei misconfig sweep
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
14. Typosquat
15. Security headers
16. Supply chain (package registries, typosquat)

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

### Asset Types (expanded to 35)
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
RESOLVES_TO, HOSTED_ON, IN_NETBLOCK, BELONGS_TO_ASN, LISTED_IN_CERT, OWNED_BY, ALIAS_OF, BREACHED_FROM, EMPLOYED_BY, HOSTS_REPO, TYPOSQUAT_OF, EXPOSES, REQUIRES_AUTH, LEAKS_SCHEMA, CONTAINS_SECRET, TALKS_TO_HOST, HAS_SOCIAL_ACCOUNT, LOCATED_AT, REGISTERED_TO, COMMUNICATES_VIA, USES_SERVICE, DEPLOYED_ON, VISUAL_LINK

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
- **PageStash** (pagestash.io) — modern web archival tool for OSINT investigations
- **Wayback CDX API advanced**: wildcard search (`*`), date range filtering, MIME type filtering, status code filtering, collapse deduplication
- **EBU Spotlight Archival Guide** (spotlight.ebu.ch) — advanced Wayback Machine techniques for journalists/investigators
- **Technique**: When investigating a target, archive ALL discovered pages immediately using both archive.today and Wayback — services disappear frequently

### JA4+ TLS Fingerprinting
JA3 has been superseded by JA4+ as the 2025 TLS fingerprinting standard. For the full reference (format, tools, migration guide), see `wordlists.md` (JA4+ Fingerprint Reference).

### Supply Chain Reconnaissance
Identify target's published packages and check for supply chain threats. For the complete methodology, see `phishing-advanced.md` Section 35.

---

### 8.1 web_scrape-as-API Pattern Library

When `http_request` is NOT available (native-only mode), `web_scrape` can substitute for many API calls. This section catalogs patterns for accessing structured data through web scraping instead of direct HTTP requests.

### Pattern 1: JSON API via web_scrape

Many free APIs return JSON. Use `web_scrape` to hit the endpoint and parse the response:

| API | URL Pattern | Returns | web_scrape Notes |
|---|---|---|---|
| Shodan InternetDB | `https://internetdb.shodan.io/{IP}` | JSON: ports, vulns, banners | Parse JSON from page content |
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

Note: Instagram profiles may require login to view full content. Extract what's visible from search snippets instead.

### Pattern Limitations

| Limitation | Impact | Mitigation |
|---|---|---|
| JavaScript-rendered pages | web_scrape may only get initial HTML without JS execution | Use search engine cache or alternative source |
| Authentication required | web_scrape cannot provide credentials | Use Google dork to find indexed public data |
| POST requests | web_scrape typically only supports GET | Fall back to web_search for POST-based tools |
| Pagination | Only first page of results visible | Use search operators to get deeper results |
| Rate limiting | Same as direct HTTP access | Follow per-source rate limits (§51.4 in `references/investigation-protocols.md`) |
| CAPTCHA | Blocks access to data | See Section 51 Anti-Block Protocol |
