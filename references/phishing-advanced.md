# Phishing Infrastructure, Advanced Techniques, SaaS Discovery, and Sector-Specific Recon

## 24. Phishing Infrastructure

### 24.1 Feasibility Shortlist
- List A: Registered typosquats (findings)
- List B: Available for registration (phishing shortlist)
- List C: Certificate SAN impersonation patterns

### 24.2 Email Spoof Feasibility
**SPF/DMARC combination matrix (alignment is not a policy):**

| Observation | SPF result | SPF alignment to `From:` | DMARC result / applicable policy | Spoof-feasibility consequence |
|---|---|---|---|---|
| No SPF or only `+all` | `pass` for a broad set of senders; no-SPF produces `none`, not `pass` | `+all` is a valid qualifier, not automatic alignment; evaluate the envelope domain against `From:` | `fail` if neither SPF nor DKIM passes with alignment | Reject/quarantine policy can still stop spoofed `From:`; assess both authentication paths |
| SPF passes and relaxed `aspf` alignment succeeds | `pass` | Passes DMARC's SPF check | `pass`; the record's `p` is the policy if alignment fails | This path is aligned; inspect DKIM independently rather than assuming both pass |
| DKIM signature verifies under an aligned `d=` domain | DKIM `pass`; SPF may be absent or fail | Irrelevant when the DKIM path is aligned | `pass` via DKIM even if SPF fails | Strong evidence of domain authorization for this message, not proof of benign intent |
| DKIM verifies but its domain is not aligned, and SPF is not aligned | DKIM `pass`; SPF may be `fail`, `softfail`, `neutral` or `none` | Both alignment checks fail | `fail`; apply the published `p`/`sp` policy | A DKIM pass alone is not DMARC pass; policy outcome depends on alignment |
| `p=none` or subdomain `sp=none` applies | Any SPF result | Alignment may pass or fail | `none` is a monitoring policy, not an authentication result | No domain-requested rejection/quarantine on this path; receiver policy still applies |

**Composite spoofability priority tree (evaluate in order, first hit wins):**
1. DUPLICATE DMARC records (`_dmarc.<domain>` returns 2+ TXT) → spoofability depends on WHICH record a receiver honors — treat as misconfigured regardless of content.
2. SPF `+all` present → SPF can pass for arbitrary senders; it does not establish DMARC alignment or guaranteed delivery. Check relaxed `aspf`/`adkim` alignment and whether an independent aligned DKIM path passes before classifying spoofability.
3. DMARC `sp=` inheritance: subdomains inherit org policy only when no explicit `_dmarc.<sub>` exists — a subdomain with `sp=none` upstream is monitored without rejection/quarantine by the org policy even if the apex rejects.
4. DMARC `pct<100` → the percentage selects messages for the `p` action; unselected messages are not protected by that policy, though receivers may still filter them.
5. `p=none` → monitoring-only policy; deliverability of spoofed mail governed by receiver, not the domain.
6. Otherwise, combine SPF `-all` + DKIM alignment + `p=reject` + pct=100 → well-postured; pivot to lookalike domains (below) instead of spoofing surface. Do not equate `-all` with alignment: SPF authenticates the envelope sender, while DMARC checks its relationship to the header `From:` domain.

**RFC 7208 SPF evaluation budget (matters when crafting/analyzing):** the limit is 10 DNS-lookup-causing terms (`include`, `a`, `mx`, `ptr`, `exists` and `redirect`), with a separate limit of 2 void lookups. Exceeding a limit produces `permerror`, not `pass` or `fail`; do not describe that path as “failing open” — receiver handling varies and DMARC alignment still has to be evaluated. A dead include-hostname is a dangling-DNS or takeover lead, not automatic SPF-pass authority: takeover depends on the referenced provider's delegation and claimability. Verify expired NS and the include chain during the §9 analysis in `references/identity-api-cloud.md`, then test any authorized claim independently.

### 24.3 Subdomain Takeover
Confirm CNAME to unclaimed service -> register resource -> verify takeover signature.
CRITICAL: Stop and consult before going live.

### 24.4 Pretext Development
Sources: job titles, corporate events, vendor relationships, conferences, GitHub commits, office locations.
Per-role templates: end-users, executives, developers, HR/finance, IT/security.

---

## 25. Advanced Techniques (Beyond Source Repository)

### 25.1 DNS-over-HTTPS Enumeration
- Use DoH resolvers to bypass split-horizon DNS
- Query from multiple providers (Cloudflare, Google, Quad9)
- Compare results to detect DNS-level filtering

### 25.2 gRPC / WebSocket API Discovery
- gRPC reflection probe on common ports
- WebSocket endpoint enumeration
- Service mesh exposure (Istio/Envoy sidecar, Linkerd)

### 25.3 Serverless Function Enumeration
- AWS Lambda: function URL patterns, API Gateway integration
- GCP Cloud Functions: url mapping patterns
- Azure Functions: function app naming conventions
- Vercel/Netlify: deployment URL patterns

### 25.4 SBOM and Software Composition
- Generate SBOM from discovered source code (Syft, CycloneDX)
- Match against vulnerability databases (OSV.dev, NVD, Snyk)
- Dependency confusion risk assessment

### 25.5 WebRTC IP Leak Detection
- STUN/TURN server discovery
- Internal IP exposure via WebRTC
- Browser-based IP leak testing

### 25.6 IPv6 Neighbor Discovery
- AAAA record enumeration
- DNS Reverse/Nibble lookup
- Neighbor Discovery Protocol analysis
- BGP route observation (RouteViews, RIPE RIS)

### 25.7 WAF Fingerprinting
See Section 15 (WAF/CDN Bypass and Origin Discovery) for the complete 8-technique origin-discovery methodology. This section extends that with:
- WAF identification by behavioral response (Cloudflare, Akamai, Imperva, F5, AWS WAF, Sucuri)
- WAF-rule detection via specific probe payloads
- Encoding bypass techniques: URL encoding, double encoding, Unicode normalization
- **DRY Note:** For the complete 8-technique origin-discovery methodology, see `references/breach-waf-vuln.md` Section 15.

### 25.8 CORS Exploitation Methodology
- Origin reflection test
- Credential inclusion test
- Null origin test
- Subdomain trust exploitation

### 25.9 Content Security Policy Analysis
- CSP header parsing and weakness identification
- Script-src/img-src bypass techniques
- Report-uri/report-to endpoint discovery

---

## 25.10 App-Store Impersonation (counterfeit apps)

Brand-keyword sweep of Play Store/App Store listings: developer name vs brand owner, install-count vs review-quality mismatch, requested-permission set vs claimed function, certificate fingerprint vs vendor's published apps. Triage signals (benign → malicious): active login page + valid SSL + MX on the impersonator's domain + visual similarity + recent registration + hosting on cybercrime-associated ranges → treat as malicious cluster. Takedown path: app-store abuse form + registrar abuse + brand-protection service; the store form is usually faster than the registrar.

## 26. Collaboration and SaaS Discovery

### Platform-Specific Dorking
- Notion, Confluence, Trello, Asana, ReadTheDocs, GitBook, Slab, Coda, Miro, Figma, Linear, Monday.com, Wrike
- 10 dork templates per platform (see references/wordlists.md)

### Slack/Discord/Telegram/Mattermost Discovery
- **Slack:** Slofile, invite enumeration, workspace existence confirmation
- **Discord:** 3 directories, invite URL resolution, bot enumeration
- **Telegram:** TGStat, Telemetr, Combot, invite enumeration
- **Teams:** Federation status check
- **Mattermost/Rocket.Chat:** Open registration check, version disclosure

### Stack Exchange OSINT
8 sites: stackoverflow, serverfault, dba, devops, security, superuser, sharepoint, salesforce.
API: filter=withbody, pagesize=100, code block extraction.

### Package Registry Leak Hunting
- npm, PyPI, RubyGems, Cargo, Packagist, NuGet, Maven Central, Docker Hub/Quay/GHCR/ECR
- Per-registry: search, metadata extraction, download/scan
- Typosquat surveillance: candidate generation + checking

---

## 27. Sector-Specific Recon

### Healthcare
- DICOM (port 11112), HL7 v2 (2575), HL7 FHIR, PACS/RIS/EHR vendors
- HIPAA compliance indicators
- Medical device exposure (Vue.js admin panels on port 80)

### Finance
- SWIFT, FIX protocol (9876), Bloomberg terminals
- Trading platforms, banking middleware
- PCI-DSS indicators

### ICS/SCADA/OT
- Modbus (502), BACnet (47808), S7 (102), DNP3 (20000), EtherNet/IP (44818)
- 7 major vendors with known vulnerabilities
- Niagara Fox, Ignition, Wonderware

### IoT
- MQTT (1883/8883), CoAP (5683), UPnP (1900)
- Router admin patterns, DVRs/NVRs
- Smart home hubs, security cameras

### Government
- .gov/.mil domain discipline
- FedRAMP/FISMA/CMMC indicators
- Public records sources (SEC EDGAR, OpenCorporates, USASpending)

### QR Code Phishing (Quishing)
- **QR code generator investigation**: trace QR code creation tools and services
- **Dynamic QR codes**: some services provide analytics (scan count, location, device)
- **QR code scanning**: scan and decode QR codes to reveal target URLs before visiting
- **Detection**: analyze email attachments and images for embedded QR codes pointing to phishing URLs
- **Tools**: QR code readers, VirusTotal URL scanning for decoded URLs
- **QrazyBox** (github.com/Merricx/qrazybox) — web-based QR-code investigation (structure, mode, content extraction)
- **zbarimg** (`brew install zbar` / `apt install zbar-tools`) — CLI QR-code extraction from images
- **denso-wave** — QR code standard reference for understanding QR encoding variants

---

## 35. Supply Chain OSINT

### Malicious Package Detection
Investigate npm, PyPI, Docker Hub, and other registries for supply chain threats:
- **Socket.dev** (socket.dev) — npm/PyPI package security scanning, supply chain attack detection (freemium)
- **Phylum** (phylum.io) — package risk analysis, typosquatting detection, dependency risk scoring (freemium)
- **GuardDog** (github.com/DataDog/guarddog) — CLI tool for detecting malicious PyPI/npm packages (free OSS)
- **Sonatype Nexus** (sonatype.com) — software supply chain threat intelligence (paid)
- **safety** (safetycli.com, `pip install safety`) — npm/PyPI package vulnerability scanning

### Typosquat Surveillance
- Generate typosquat candidates (dnstwist, typosquatting techniques)

**Typosquat risk matrix (prioritize a candidate list; per-domain additive score):**

| Signal | Points |
|---|---|
| ssdeep web-similarity to victim site > 50% | +40 |
| Registered < 30 days | +30 |
| MX record present (mail-enabled) | +20 |
| Homoglyph/fuzzer hit (IDN tricks) | +25 |
| Resolves to non-legitimate IP (not victim CDN) | +10 |

Priority bands (not finding severity): ≥50 review first for possible takedown/enforcement, ≥25 monitor and consider pre-emptive registration, <25 log and re-check monthly. Add pHash screenshot comparison (perceptual-hash the rendered site vs victim's) to catch pixel-level clones that survive content changes. A fill-in takedown report: registrant/abuse contact (RDAP), registrar abuse form URL, evidence screenshot + WHOIS + DNS record set, requested action + deadline, victim-trademark reference.
- Check availability across npm/PyPI/Docker Hub/RubyGems/Cargo/Maven
- Analyze download counts vs legitimate package (anomaly detection)
- Check package metadata: publisher identity, publish date, dependency tree
- **Case study**: Sept 2025 NPM attack — chalk, eslint-config-prettier compromised; 2.6B weekly downloads affected

### Dependency Confusion
- Identify internal/private package names used by target org
- Check if same names exist on public registries with higher version numbers
- CI/CD pipeline exposure: if pipeline pulls latest version, attacker's public package wins
- Verify: check GitHub Actions/CI configs for package manager configurations

### Investigation Methodology
1. Identify target's open-source packages on npm/PyPI/Docker Hub
2. Generate typosquat candidates for each package
3. Analyze dependency tree for transitive risk
4. Check CI/CD pipeline configurations for supply chain exposure
5. Scan for leaked CI tokens (npm tokens, PyPI tokens) in repos
6. Verify package integrity via checksums and provenance data
