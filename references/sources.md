# Source Access Tiers

> **Part of:** OSINT Skill v2.3.0 by Jaime Restrepo — DragonJAR
> **Canonical location:** `references/sources.md`
> **Referenced by:** SKILL.md Step 0.2 (Select Sources — Auth-Free First)

Execute in tiers: complete Tier 1 before requesting anything from Tier 2, and Tier 2 before Tier 3. Sources marked with UCI capability names indicate which agent capability is needed to access them.

## Tier 1 — FREE, No Registration, No API Key (execute always)

| Source | Access Method | What It Provides | Relevant Sections |
|---|---|---|---|
| **Web Search** (`web_search`) | Use agent's `web_search` UCI capability | SERP results, news, public mentions, dorks | ALL |
| **Page Reader** (`web_scrape`) | Use agent's `web_scrape` UCI capability | Full page content extraction | ALL |
| **crt.sh** | `https://crt.sh/?q=%25.{domain}` | Certificate Transparency logs, subdomains, SANs | 7, 9, 16 |
| **Wayback CDX** | `https://web.archive.org/cdx/search/cdx?url=` | Historical URLs, archived content, deleted pages | 7, 10, 11 |
| **RDAP** | `https://rdap.org/domain/` | Domain registration, registrant, dates, NS (RDAP is primary since WHOIS sunsetted Jan 2025; WHOIS only for ccTLDs) | 7, 9 |
| **Shodan InternetDB** | `https://internetdb.shodan.io/` | Open ports, CVEs, banners by IP (FREE) | 7 |
| **HudsonRock Cavalier** | `https://cavalier.hudsonrock.com/api/json/v2/osint-tools/search-by-domain?domain=` (FREE) | Infostealer logs, credentials, domain intel | 14 |
| **VirusTotal** | `https://www.virustotal.com/gui/` (web) | Domain/IP/URL reputation, related samples | 7 |
| **OTX by AlienVault** | `https://otx.alienvault.com/` | Pulses, passive DNS, URL scans | 7 |
| **Google Dorking** | `site:{domain} filetype:pdf intitle:"index of"` | Exposed docs, directories, errors | 7, 10, 11 |
| **HIBP** | `https://haveibeenpwned.com/` website search (free, rate-limited per IP; API requires a key) | Breach check by email/domain | 14 |
| **DNSDumpster** | `https://dnsdumpster.com/` | DNS records, subdomain history | 7 |
| **BinaryEdge** (free) | `https://app.binaryedge.io/` (free tier) | DNS history, exposed services | 7 |
| **GitHub Search** | `github.com/search?q=org:target+"KEY"` | Code secrets, leaked tokens, internal refs | 7, 11, 26 |
| **NVD / CISA KEV** | `https://nvd.nist.gov/` + `https://www.cisa.gov/known-exploited-vulnerabilities/` | CVE details, known exploited vulns | 16 |
| **Open-Meteo** | `https://api.open-meteo.com/` | Weather history for chronolocation | 19 |
| **YouTube Metadata** | `mattw.io/youtube-metadata/` | Video metadata, upload date, thumbnail extraction | 19, 20 |
| **Google Maps/Earth** | `maps.google.com` | Geolocation, satellite imagery | 19 |
| **Blockchain Explorers** | `etherscan.io`, `mempool.space`, `solscan.io`, etc. | On-chain transaction data (FREE) | 21 |
| **archive.today** | `archive.today` | Independent web archiving, capture pages that Wayback misses | ALL |
| **Picarta AI** | `picarta.ai` (free tier) | AI image geolocation (GPS from visual analysis) | 19 |
| **WiGLE** | `wigle.net` | WiFi/Bluetooth/cell tower geolocation (web search without login; API needs free account) | 19 |

## Tier 2 — FREE but Requires Registration (ask user ONCE)

| Source | Signup URL / Install | What It Provides | When to Ask |
|---|---|---|---|
| **Hunter.io** | `https://hunter.io/` | Email patterns, employee list | Person/Org investigation, email harvest |
| **Shodan** (full) | `https://account.shodan.io/register` | Full port/service scan, exploit DB | Infrastructure deep dive |
| **Censys** | `https://search.censys.io/register` | Certificate search, host data | Cert analysis, host mapping |
| **SecurityTrails** | `https://app.securitytrails.com/register` | DNS history, historical records, cert search | Domain deep dive, origin discovery |
| **FOFA** | `https://en.fofa.info` (free tier) | Cyberspace search engine, tech fingerprinting | Infrastructure deep dive |
| **ZoomEye** | `https://www.zoomeye.org` (free tier) | Internet-connected device discovery, advanced filters | Infrastructure deep dive |
| **IntelX** (free tier) | `https://intelx.io/` | Dark web, phonebook, breach data | Breach, people search, dark web |
| **Tracxn** | `https://tracxn.com/` | Company profiles, investments | Investor research, company intel |
| **Crunchbase** | `https://www.crunchbase.com/` | Startup funding, investors, org chart | Startup ecosystem mapping |
| **PhoneInfoga** | `go install github.com/sundowndev/phoneinfoga/v2/cmd/phoneinfoga@latest` (or `brew install phoneinfoga`), then CLI — no account needed | Phone number intelligence | Phone investigation |
| **Holehe** | `pip install holehe` then CLI — no account needed | Breached accounts by email | Credential exposure check |
| **theHarvester** | `pip install theharvester` then CLI — no account needed | Emails, subdomains, social links | Multi-source aggregation |

**Prompt template for Tier 2 sources (render it in the user's language):**
> "For better results I need access to [SOURCE]. It is free but requires registration.
> Sign up at: [URL]
> Steps: [brief steps]
> Once you have access, give me the [credentials/token] and I will integrate it into the investigation."

**Only ask ONCE per source per session.** Do not re-ask if the user already said they have or don't want an account.

## Tier 3 — Paid / API Key Required (warn user explicitly)

| Source | Access URL | Cost Model | What It Provides | When Needed |
|---|---|---|---|---|
| **DeHashed** | `https://dehashed.com/` | Subscription $10+/mo | Full breach DB with raw data | Deep breach analysis |
| **PimEyes** | `https://pimeyes.com/` | Subscription | Face recognition across web | Person investigation with photos |
| **FaceCheck.id** | `https://facecheck.id/` | Credits/subscription | Face search by photo | Photo-based person search |
| **Shodan API** | `https://developer.shodan.io/` | API key | Programmatic recon | Automated pipeline |
| **Maltego** | `https://www.maltego.com/` | License (CE) | Visual link analysis | Social graph, infrastructure map |
| **Recorded Future** | `https://www.recordedfuture.com/` | Enterprise | Threat intelligence feeds | Threat actor research |
| **DomainTools** | `https://www.domaintools.com/` | Subscription | RDAP/WHOIS history, domain intel | Domain deep investigation |

**Prompt template for Tier 3 sources (render it in the user's language):**
> "[SOURCE] requires [subscription/API key/payment] ($COST). It would provide [specific data value].
> Without access I can continue with free sources. Do you want to set up [SOURCE], or shall I continue without it?
> If you decide to sign up: [URL]"
