# Breach Intelligence, WAF/CDN Bypass, and Vulnerability Prioritization

## 14. Breach and Leak Intelligence

### Source Stack (priority order)
1. **HudsonRock Cavalier** (FREE) - infostealer log search, 3 API endpoints
2. **HIBP** (free+paid) - password breach API
3. **DeHashed** (paid) - comprehensive breach DB
4. **IntelX** (free+paid) - dark web + breach + phonebook
5. **Snusbase** (paid) - breach DB with email/IP/username/hash/password search
6. **OSINTLeak** (free+paid) - stealer log search + data leak monitoring + credential exposure tracking
7. **Leak-Lookup** (free) - credential search across thousands of data breaches
8. **BreachSense** (paid) - real-time breach intelligence: infostealer logs, ransomware leak sites, dark web marketplaces
9. **OpenSanctions** (free) - 320+ official sources: sanctions, PEPs, adverse media
10. **Local corpus** - operator-supplied breach data

### Breach-Claim Authentication (combolist vs real breach)

Reporting a combolist as a "new breach" is a factual error in a deliverable — and it gets found. Distinguish:

| Real breach dump | Combolist |
|---|---|
| Service-specific schema (consistent column order, era-plausible hash scheme, service-specific fields) | 2 columns (email:password) only |
| Organic record counts with deletion gaps | Suspiciously round record counts |
| Single dominant hash format per era | Mixed hash formats across rows |
| Low cross-service credential overlap | High overlap (recycled across dumps) |

Canary technique: plant unique canary addresses (`probe+<vendor>@yourdomain`) during vendor evaluations — the canary appearing in a leak both confirms collection and DATES the vendor's collection start. Breach-record *metadata* (service list, registration dates, signup IP, password-creation pattern as linkage evidence) often outvalues the credentials — which you must never touch (§1 in `SKILL.md`).

### HudsonRock Cavalier — Direct API Recipe (FREE)
```bash
# By domain (canonical first call)
curl -sk -m 30 "https://cavalier.hudsonrock.com/api/json/v2/osint-tools/search-by-domain?domain=target.com" | jq .

# By email (single-account check)
curl -sk -m 30 "https://cavalier.hudsonrock.com/api/json/v2/osint-tools/search-by-email?email=user@target.com" | jq .

# By URL (when target's app is the breach victim)
curl -sk -m 30 "https://cavalier.hudsonrock.com/api/json/v2/osint-tools/search-by-url?url=https://app.target.com" | jq .
```
Key fields: `employees` (corp accounts), `users` (customer accounts), `third_parties`, `data.employees_urls[]` (subdomain gold), `data.stealer_families[]`, `data.dates_compromised[]`. Free tier: counts + sample URLs only, subdomain hostnames redacted past first few. Rate limit: ~1 req/sec/IP.

### Domain-Level Severity
Apply the Severity Rubric in `SKILL.md` and see §4 in `references/reporting-bugbounty.md` for severity definitions. Do not promote severity from employee/customer counts or domain-level exposure alone: assess demonstrated impact, exploitability, exposure and evidence. Employee/customer counts and affected account types may guide review priority, but they are heuristics, not severity thresholds.

### Operational Handling
- Encrypt stealer logs at rest, SHA-256 all artifacts
- Never paste passwords into cloud LLMs
- Redact in client reports (last 4 chars only)
- Offer separate encrypted credential bundle

### Stealer Log Intelligence (Emerging Primary Source)
Infostealer malware (RedLine, Raccoon, LummaC2, Vidar, StealC) generates massive credential databases that have eclipsed traditional breach data as the primary OSINT credential intelligence source. Key developments:
- **HIBP Stealer Logs** (Jan 2025): 71M email addresses from stealer logs added to HIBP's free tier
- **HudsonRock Cavalier**: Primary free source — see API recipe above. Returns employees, subdomains, stealer families, compromise dates
- **OSINTLeak**: Stealer log search + breach intelligence platform
- **SOCRadar**: Stealer log statistics and monitoring platform
- **Methodology**: Stealer logs → browser cookies/saved passwords/autofill → corporate SSO sessions → tenant identification
- **Confidence**: Grade stealer-log evidence under `SKILL.md` §2.1/§2.3 after checking provenance and independence. A record supports that credentials were stolen at the event time; it does NOT prove current account activity or credential validity. Any validation requires the separate gate in `references/validators.md`.
- **Caution**: Stealer log data may be illegally obtained. Use only for defensive purposes and breach notification. Never use credentials found in stealer logs for authentication unless every credential-specific authorization and read-only condition in `references/validators.md` is satisfied.

---

## 15. WAF/CDN Bypass and Origin Discovery

8 origin-discovery techniques:
1. **DNS history** (SecurityTrails, Validin; RiskIQ retired — absorbed into Microsoft Defender Threat Intelligence)
2. **Certificate SAN pivot** (crt.sh, Censys)
3. **Favicon mmh3 hash** (Shodan)
4. **JARM hash** (pyjarm + Shodan)
5. **Host-header probe** (curl with custom Host header)
6. **Auxiliary subdomain sweep** (21 prefixes: mail, ftp, cpanel, dev, staging, etc.)
7. **Email-header bounce** (send to non-existent address, check Received headers)
8. **CDN error page leakage** (oversized request, malformed Host header)

Confidence: DNS history and Host-header/certificate/favicon matches are **TENTATIVE** leads. They are consistent with a shared origin but do not independently prove one: certificates can be shared or stale, favicons reused, and Host-header behavior shaped by CDN routing. `CONFIRMED` requires target-specific and independent evidence that ties the candidate origin to the scoped service — for example, a unique content/body match corroborated by a separate control, target-specific configuration evidence, or an authorized observation of the same application instance. Record the evidence and alternatives; never upgrade on Host-header + cert + favicon alone.

---

## 16. Vulnerability Prioritization

### Scoring Rubric
- CISA KEV listed: +50
- EPSS >= 0.7: +30
- EPSS 0.3-0.69: +15
- Metasploit module: +25
- Public POC: +15
- Vendor advisory: +10
- Auth required: +0 vs unauth: +20
- Network vector: +15 vs adjacent: +5 vs local: +0
- CVSS >= 9.0: +15

### Priority Tiers
- P0 >= 100: immediate action
- P1 70-99: this engagement
- P2 40-69: report only
- P3 < 40: appendix

### Data Sources
NVD, EPSS, CISA KEV, ExploitDB, Metasploit, InTheWild.io, OpenCVE, Trickest CVE-to-POC, GitHub Security Advisories, MITRE ATT&CK, OSV.dev.

### Internet Asset Search Engines (beyond Shodan/Censys)
- **FOFA** (en.fofa.info) - cyberspace search engine with custom query syntax for tech fingerprinting
- **ZoomEye** (zoomeye.org) - discovers internet-connected devices and web applications with advanced filters
- **Criminal IP** (criminalip.io) - risk-focused search: IPs with vulnerabilities, expired SSLs, malicious indicators
- **Netlas.io** - cybersecurity search with response inspection and banner grabbing
- **LeakIX** (leakix.net) - focused on exposed data, leaked files, directories, and open services

### Supply Chain OSINT
Use the canonical methodology in `references/phishing-advanced.md` §35 for malicious-package detection, typosquat surveillance, dependency confusion and CI/CD token exposure; keep the workflow there rather than duplicating it here.

### JA4+ TLS Fingerprinting (Replaces JA3)
JA3 is obsolete. JA4+ is the 2025 TLS fingerprinting standard. For the full reference (format, tools, migration guide), see `wordlists.md` (JA4+ Fingerprint Reference).
