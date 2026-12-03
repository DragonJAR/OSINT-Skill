# Source Access Tiers

> **Part of:** OSINT Skill v2.6.0 by Jaime Restrepo — DragonJAR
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
| **GitHub Search** | `github.com/search?q=org:target+"KEY"` | Code secrets, leaked tokens, internal refs | 7, 11, 26 |
| **PublicWWW** | `publicwww.com` | Source-code search: locate strings, IDs and domains inside page HTML/JS (export needs an account) | 7, 11, 26 |
| **Web-Check** | `web-check.as93.net` (self-host: `github.com/lissy93/web-check`) | One pass for DNS, TLS, tech stack, headers and exposed ports — no keys | 7, 9 |
| **NVD / CISA KEV** | `https://nvd.nist.gov/` + `https://www.cisa.gov/known-exploited-vulnerabilities/` | CVE details, known exploited vulns | 16 |
| **Open-Meteo** | `https://api.open-meteo.com/` | Weather history for chronolocation | 19 |
| **YouTube Metadata** | `mattw.io/youtube-metadata/` | Video metadata, upload date, thumbnail extraction | 19, 20 |
| **Google Maps/Earth** | `maps.google.com` | Geolocation, satellite imagery | 19 |
| **Sentinel Hub EO Browser** | apps.sentinel-hub.com/sentinel-playground | Free Sentinel-2 (10m), Landsat (30m), Sentinel-1 SAR browse + time-series; EU/global archive | 19 |
| **Zoom Earth** | zoom.earth | Daily near-real-time mosaic (MODIS/GOES); fires, smoke, night-lights as quick context | 19 |
| **Wayback World (Esri Living Atlas)** | livingatlas.arcgis.com/wayback | Historical World Imagery slider with timestamps | 19 |

| **Blockchain Explorers** | `etherscan.io`, `mempool.space`, `solscan.io`, etc. | On-chain transaction data (FREE) | 21 |
| **archive.today** | `archive.today` | Independent web archiving, capture pages that Wayback misses | ALL |
| **Picarta AI** | `picarta.ai` (free tier) | AI image geolocation (GPS from visual analysis) | 19 |
| **WiGLE** | `wigle.net` | WiFi/Bluetooth/cell tower geolocation (web search without login; API needs free account) | 19 |
| **OpenInfraMap** | `openinframap.org` | OSM-derived power lines, substations, telecom, pipelines, railways — infrastructure context for imagery and dark-fleet claims | 19, 37 |
| **Global Fishing Watch** | `globalfishingwatch.org/map` | Vessel tracks, encounters and port visits from AIS (IUU fishing, dark-fleet corroboration) | 37 |

| **Ransomwatch** | `raw.githubusercontent.com/joshhighet/ransomwatch/main/posts.json` + `groups.json` | Every ransomware-victim post (group, victim, date) + group registry — no Tor | 23 |
| **Blockstream API** | `blockstream.info/api/address/<addr>` | Keyless BTC address data (txs, balances) — automation-friendly | 21 |
| **mempool.space API** | `mempool.space/api/address/<addr>` | Keyless BTC txs + fee context — peel-chain following | 21 |
| **OpenCorporates** | api.opencorporates.com | Open company-registry API across 190+ jurisdictions; reconcile directors/officers to a person (keyless basic queries) | 34.20 |
| **ICIJ Offshore Leaks** | offshoreleaks.icij.org | Searchable Panama/Pandora/Paradise/Appleby leaks; original source — complement Aleph's cross-resolution | 34.20 |
| **OpenOwnership** | register.openownership.org | Global beneficial-ownership (UBO) register with structured data + bulk download | 34.20 |
| **VIES (EU VAT)** | ec.europa.eu/taxation_customs/vies/ | Confirms VAT-registered entities in EU member states (no key needed for lookup) | 34.20 |
| **Sedecatastro** | sedecatastro.gob.es | Spain: parcel/cadastral data, surface, ownership; owner ↔ parcel backreference | 34.20 |
| **DGT Sede Electrónica** | sede.dgt.gob.es | Spain: vehicle registration ↔ titular; consulta de datos requires signed user consent (limited per request) | 34.20 |
| **USPTO Patents / Google Patents** | patents.google.com | Inventor, assignee, residence; pivot an inventor → employer/affiliations; free search + bulk | 34.20 |
| **BillionGraves / FamilySearch** | billiongraves.com, familysearch.org | Cemetery records (BillionGraves: GPS-pinned grave photos) + civil-registration index (FamilySearch: births/marriages/deaths) — confirm death, disambiguate common names | 18, 34.20 |
| **OFAC Sanctions Search** | sanctionssearch.ofac.treas.gov | SDN per-name lookup; complements OpenSanctions for one-off queries | 34.20 |
| **Aleph (OCCRP)** | aleph.occrp.org | Cross-references leaked & public datasets (offshore leaks, PEP/sanctions, registries) with entity resolution — pivot a name/person once across dozens of leak corpora | 34, 42 |
| **OpenSanctions** | opensanctions.org | Consolidated sanctions/PEP/watchlist screening with API + bulk data; complements OFAC SDN with EU/UN/UK lists | 34, 42 |
| **memory.lol** | memory.lol | X/Twitter username history (account ↔ handle over time) | 18 |
| **People-search brokers** | `fastpeoplesearch.com`, `spokeo.com`, `truecaller.com` | US-centric address, phone and relatives pivots — corroborate with the §33 checks, never sole-source | 18 |
| **GHunt** | mxrch/GHunt (CLI) | Google-account enrichment: photo, activity timestamp, calendar/review JSON sidecars | 17, 18 |
| **api.data.gov** | api.data.gov (single umbrella key) | 450+ US-agency APIs (OpenFEC, EPA, Congress) across 25+ agencies | 34 |
| **GDELT 2.0** | gdeltproject.org (no key) | 15-minute global news knowledge graph — cross-border monitoring | 34 |
| **MuckRock** | muckrock.com | FOIA request filing + prior-response search engine (agency response times) | 34 |
| **RCFP Open Government Guide** | rcfp.org | State-by-state public-records statutes + sample letters | 34 |
| **Equasis** | equasis.org (free, registration) | Vessel ownership + port-state-control detention history | 37 |
| **GLEIF** | search.gleif.org | LEI: direct + ultimate corporate parent most registries lack | 34.20 |
| **Arctic Shift** | github.com/ArthurHeitmann/arctic_shift | Reddit archive API (Pushshift successor) | 18 |
| **Bluesky AppView/Jetstream** | `public.api.bsky.app` (AppView API, keyless) + `jetstream.fly.dev` (firehose; flaky from some networks) | Profile/actor search + firehose, no auth | 18 |
| **Hacker News (Algolia)** | `hn.algolia.com/api/v1/search?query=<q>` | Keyless full-text search over stories, comments and users | 18, 23 |
| **F5Bot** | `f5bot.com` (email alerts) | Keyword monitoring across Reddit, Hacker News and Facebook comments | 18, 23 |
| **WhoPostedWhat** | `whopostedwhat.com` | Facebook keyword search by date range | 18 |
| **US rescue mirrors** | LIL Data.gov archive, Data Rescue Project, EOT Web Archive, RestoredCDC | Rescued federal datasets removed from data.gov | 34 |
| **CourtListener/RECAP** | courtlistener.com | Free PACER alternative + RECAP Search Alerts (federal dockets) | 34 |
| **Taiwan registries** | MOEA company registry, MOPS, 監察院 asset declarations, LIMS, 司法院 judgments, 實價登錄 | Corporate + political + court + real-transaction records | 22.4, 34 |
| **China registries** | 天眼查/企查查/啟信寶, 裁判文书网, 失信被執行人 | Corporate intel, court decisions, debtor lists (Chinese-language) | 22.4, 34 |
| **Japan registries** | 国税庁法人番号, EDINET, J-PlatPat, 官報 | Corporate numbers, securities filings, patents, gazette | 22.4, 34 |
| **Brazil registries** | Portal da Transparência, TSE DivulgaCandContas, PNCP (+API), CruzaGrafos, Brasil.IO, Querido Diário, Achados e Pedidos, DataJud/e-SAJ/PJe | Sanctions lists, campaign finance, procurement, network analysis over 89M records, municipal gazettes, FOIA-response archive, court dockets | 22.3, 34 |
| **Fala.BR / e-SIC** | falabr.cgu.gov.br | Brazil LAI (Lei 12.527) FOIA-equivalent filing portal | 34 |
| **Wikidata SPARQL** | `query.wikidata.org/sparql?format=json` (descriptive User-Agent; wbsearchentities for name→QID) | Structured entity graph: identifiers, handles, corporate trees — crowd-edited, leads only | 18, 34, 34.20 |
| **RIPEstat** | `stat.ripe.net/data/<dataset>/data.json` | Keyless ASN/prefix/whois JSON (as-overview, announced-prefixes, prefix-overview) | 7, 8 |
| **PeeringDB API** | `www.peeringdb.com/api/netixlan?asn=<ASN>` | Keyless IXP/facility footprint by ASN | 7, 8 |
| **Capella Open Data** | `www.capellaspace.com/open-data` (S3 listing: capella-open-data.s3.us-west-2.amazonaws.com) | Free commercial X-band SAR — imagery through cloud/night | 19 |
| **Umbra Open Data** | `umbra.space/open-data` | Free commercial SAR spotlight collections (disaster/conflict) | 19 |
| **ICIJ Datashare** | `datashare.icij.org` | Search/annotation across ICIJ leak corpora; pairs with Offshore Leaks | 14, 34.20 |
| **airframes.io** | `app.airframes.io` (web keyless; REST API needs free feeder key) | ACARS/datalink message archive — aviation OSINT | 37, 58 |
| **Payment profiles** | `cash.app/$<cashtag>` (200 live / 404 free), `venmo.com/<handle>` | Payment-handle existence checks; Venmo v5 JSON API retired | 18 |
| **Marketplace sellers** | `github.com/EchterAlsFake/Vinted_OSINT` (Vinted API), `es.wallapop.com` (403 wall, browser only) | Seller listings, ratings, location traces | 34.12 |

## Tier 2 — FREE but Requires Registration (ask user ONCE)

| Source | Signup URL / Install | What It Provides | When to Ask |
|---|---|---|---|
| **Hunter.io** | `https://hunter.io/` | Email patterns, employee list | Person/Org investigation, email harvest |
| **Shodan** (full) | `https://account.shodan.io/register` | Full port/service scan, exploit DB | Infrastructure deep dive |
| **Censys** | `https://search.censys.io/register` | Certificate + host data; free registration required, academic grants available | Cert analysis, host mapping. *Verify availability per engagement (interface/API changes have occurred)* |
| **SecurityTrails** | `https://securitytrails.com/` (account; API `api.securitytrails.com/v1/`) | DNS history, historical records, cert search | Domain deep dive, origin discovery |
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
