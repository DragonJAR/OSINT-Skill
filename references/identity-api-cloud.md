# Identity, API, JavaScript, Mobile, and Cloud Investigation

## 9. Identity Fabric Mapping

The identity fabric is a high-value target: compromise it and you don't need to break into individual apps.

### 9.1 Subdomain Prefix Enumeration
Probe against target root domain:
```
auth, login, sso, idp, iam, identity, accounts, oauth
```
Plus generic OIDC on every alive subdomain: `/.well-known/openid-configuration`

### 9.2 Provider-Specific Techniques

**Microsoft Entra (Azure AD):**
- OIDC metadata + tenant GUID extraction from issuer field
- getuserrealm.srf (Managed/Federated/Unknown detection)
- Autodiscover v2 for tenant membership
- GetCredentialType user-enum (deep mode, cap 20/tenant)
- Teams federation status, SharePoint triple-probe, OneDrive enumeration
- M365 OAuth client discovery, device-code phishing posture, Power Platform

**Okta:**
- Org slug derivation from subdomains
- OIDC fingerprint + /api/v1/authn user-enum (deep mode, cap 20)

**ADFS:**
- Passive fingerprint (idpinitiatedsignon.aspx)
- Active mex endpoint (deep mode)

**Google Workspace:**
- OIDC discovery endpoint
- MX record pattern (googlemail.com / aspmx.l.google.com)

**Extended IdP probes:**
- Microsoft Seamless SSO: `autologon.microsoftazuread-sso.com/<tenant>/winauth/trust/2005/usernamemixed` — Negotiate handshake errors distinguish valid vs invalid realm/user states
- Microsoft Defender for Identity sensor API exposure: `sensorapi.<domain>` — check for unauthenticated sensor endpoints
- Okta OAuth app probing: `/-/oauth2/<client-id>/.well-known/openid-configuration` — a 404 vs 400 response distinguishes existing vs forged client IDs (E0000004 class errors leak client existence)

**Generic OIDC (Keycloak, Auth0, Ping, OneLogin, Duo):**
- Probe every alive subdomain for OIDC config
- Issuer/authorization_endpoint fingerprints the product

**SAML:**
- 5 metadata probe paths, parse EntityID/signing certs/SSO URL

### 9.3 AWS Account-ID Extraction
- S3 bucket region header correlation
- ARN regex in JSON/HTML
- OAuth client_id leaks (Google/MSAL patterns)

### 9.3.1 Bucket Existence-vs-Listing Gate (ownership attribution discipline)

A bucket that EXISTS is not evidence of ownership by the target — bucket namespaces are global and collisions are common (acme.s3.amazonaws.com can be anyone's). Attribution requires ownership proof: (a) the target's own pages link to the bucket (HTML/JS references), (b) an `AWS:SourceVpce`/`SourceArn`-bearing policy or an ARN containing the target's known Account-ID, (c) the bucket name matches a documented internal codename from OTHER primary sources. Without one of these, the finding is TENTATIVE — and listing-enumeration "exposed data" claims require READ permission actually confirmed (anonymous ListObjectsV2 succeeds), not merely a 200 on existence. An ownership-gated "no finding" beats a FP flood every time.

### 9.4 RDAP-First Registration Lookup
RDAP (RFC 9082/9083) is the preferred structured source; WHOIS remains available depending on the registry and TLD. Availability and redaction vary, so record the source and correlate both when needed rather than assuming a global cutover date:
- **RDAP endpoint discovery**: `https://rdap.org/domain/{domain}` — auto-routes to correct registry
- **Structured JSON output**: registrant, dates, nameservers, status codes (unlike free-text WHOIS)
- **Bootstrap registry**: `https://data.iana.org/rdap/dns.json` — maps TLDs to RDAP servers
- **Registry/TLD variation:** use RDAP where available; query WHOIS when the registry/TLD provides it and correlate both. WHOIS is not a ccTLD-only fallback.
- **Whoisology** (whoisology.com): historical registration archives when RDAP lacks history
- **CaptainDNS RDAP Guide**: complete reference for the WHOIS-to-RDAP transition

### 9.5 Browser Fingerprinting & Privacy Investigation
- **BrowserLeaks** (browserleaks.com) — comprehensive fingerprint testing: Canvas, WebGL, Audio, Font, Battery, Bluetooth, WebRTC
- **Cover Your Tracks** (EFF) — test browser fingerprint and trackability
- **CreepJS** — detects canvas spoofing, browser inconsistencies, fingerprint manipulation
- **amIUnique** (amiunique.org) — academic research project for fingerprint taxonomy analysis
- **FingerprintJS** (GitHub, open-source) — browser fingerprinting library for understanding techniques
- **Authentic8 Silo** — isolated browser environment preventing investigator fingerprint detection

### 9.6 MCP and AI Agent Integration

> **DRY Note:** MCP integration and AI-agent workflow content moved to its canonical location: §38 (AI Agent Workflows and MCP Integration) at the end of this file. Use §38 for agent/MCP methodology; this subsection remains only as a pointer for readers of the identity-fabric pipeline.

---

## 10. API and Auth-Map Discovery

### 10.1 Swagger/OpenAPI
- 28-path wordlist (see references/wordlists.md)
- Check for: swagger.json, openapi.json, /docs, /api-docs, etc.

### 10.2 GraphQL
- 13-path wordlist (see references/wordlists.md)
- Introspection query to dump full schema
- Field-suggestion enumeration when introspection disabled
- Alias batching, query-depth bypass, subscription enumeration via WebSocket

### 10.3 Postman Public Workspace Search
- Search endpoint: `https://www.postman.com/_api/ws/proxy`
- DevTools fallback recipe
- Per-workspace metadata/collections/environments walk

### 10.4 Endpoint Classification
For each discovered endpoint, document: url, method, source[], auth_required, auth_type, rate_limited, cors_policy, sensitive_path_keywords, schema_leaks, verb_tampering_possible, interest_score (0-100).

**Interest Score Rubric (review-priority heuristic only):**
- Unauthenticated write: +40
- Open GraphQL: +35
- Verb tampering possible: +30
- Reflected CORS with credentials: +25
- Sensitive keyword in path: +20
- Schema leakage: +20
- API key in URL: +15
- Wildcard CORS: +10
- Missing rate-limit: +10

Priority bands derived from `interest_score`: >=90 review first, 70-89 high review priority, 50-69 medium review priority, 25-49 low review priority, <25 informational. These bands do not assign finding severity; severity requires demonstrated impact, exploitability, exposure and evidence. Apply the Severity Rubric in `SKILL.md` and §4 in `references/reporting-bugbounty.md`.

---

## 11. JavaScript Deep Analysis

- **Script discovery:** HTML parsing + guess-path probing for bundlers (13 paths in references/wordlists.md)
- **Sourcemap detection:** inline reference + sibling .js.map fetch; parse sources[] and sourcesContent[]
- **Secret scanning:** the full secret-pattern catalog is in `references/regex-catalog.md`; `scripts/secret_scan.py` mirrors every tagged regex and severity except the documented Microsoft Tenant GUID. The scanner accepts paths or stdin and emits JSONL fields `pattern`, `severity`, `category`, `source`, `line`, `match_redacted`, and `match_sha256`; it never emits the raw match.
- **Secret-scan CLI boundary:** the script currently has **no `--deep` or `--exclude` options** (and no positional-argument filtering beyond existing paths). Do not invent them. Scope inputs by passing selected files/directories and keep agent budgets separate from the scanner's fixed pruning/10 MB file cap. Exit `0` means complete coverage of the non-pruned inputs, `2` invalid usage, and `3` incomplete coverage (including pruned directories, symlinks, oversized or unreadable files).
- **Endpoint extraction:** 3-tier regex (see references/regex-catalog.md)
- **Internal-host leakage:** RFC1918, internal DNS suffixes, K8s service DNS patterns
- **Next.js specific:** _buildManifest.js, _ssgManifest.js route enumeration
- **Budget:** 40 webapps / 40 JS files default, 120/80 for an expanded agent-managed pass, 2 MiB cap per file, 10s timeout. These are investigation budgets, not `secret_scan.py` flags.

---

## 12. Mobile Attack Surface

### Android
- App discovery (google-play-scraper)
- Ownership confidence (0-100, threshold >=70): package reverse-DNS +40, developer email +25, website +20, brand keyword +10
- APK acquisition (APKPure) + static analysis (androguard)
- Secret scanning across manifest, resources, assets, dex strings
- Backend hostname extraction
- Manifest misconfig: debuggable, allowBackup, cleartextTraffic, exported components without permissions
- Firebase canonical probe (Realtime DB, Firestore, Storage, Remote Config)

### iOS
- App discovery (iTunes Search API)
- Privacy nutrition labels analysis
- Note: IPA analysis limited by DMCA/DRM; focus on discovery + metadata

### React Native / Flutter
- React Native: Look for index.android.bundle / main.jsbundle (iOS), __fbBatchedBridge
- Flutter: libapp.so analysis, Dart snapshot parsing, pubspec.yaml exposure

---

## 13. Cloud Attack Surface

### Bucket Enumeration
- 6 prefixes x 15 suffixes per provider (see references/wordlists.md)
- URL templates: S3 (3 patterns), GCS (2), Azure Blob (1)
- Probe: only after the active-mode authorization gate, send one HEAD request when supported. A response is specific to the URL, region, method and credentials: `200`/`301` means reachable, not public or listable; `403` is ambiguous; `404` is negative only for that request. Follow the canonical technique in `references/wordlists.md` and corroborate ownership/exposure independently.
- Exposure facts: existence, listability and readability are separate observations; assign severity only under `SKILL.md` §2.4 after ownership, data sensitivity, exposure and exploitability are evidenced. These probes require the §1 active-mode gate; passive search-engine data is the default.

### Cloud-Native Service Fingerprints
20 providers: AWS Lambda/AppRunner/APIGW/CloudFront/Amplify ({id}.amplifyapp.com), GCP Cloud Run/Functions/AppEngine, Azure Functions/ContainerApps/Static Web Apps ({name}.azurestaticapps.net), Vercel, Netlify, Cloudflare Workers/Pages, Heroku, Render, Fly.io, Railway, DigitalOcean App Platform.

### Container & Kubernetes
- 10 targets: Docker API (2375/2376), K8s API (6443), Dashboard, kubelet (10250), etcd (2379), kube-proxy (10256), kube-controller (10257), kube-scheduler (10259), cAdvisor (4194), Helm Tiller (44134)
- 6 public registries: Docker Hub, Quay, GHCR, Amazon ECR Public, Azure ACR, Google GCR

### CI/CD Platforms
12 platforms: Jenkins, GitLab, GitHub Actions, CircleCI, TeamCity, Bamboo, Drone CI, Travis CI, Argo CD, Tekton, Spinnaker, Buildkite.

### Container/K8s Expansion (Advanced)
- **nDPI** (ntop.org) — next-gen network traffic fingerprinting beyond JA3/JA4 for container network analysis
- **Huginn-Net** (GitHub) — passive network fingerprinting in Rust (p0f + JA4), PCAP support for container traffic analysis

---

## 38. AI Agent Workflows and MCP Integration

### 38.1 MCP (Model Context Protocol) Integration for OSINT

MCP is the standard protocol for connecting AI agents to external tools and data sources. When MCP servers are connected, the agent gains Extended Capabilities beyond the base UCI (see Step 0.0 in SKILL.md).

**Integration pattern:**
- Any REST API can be wrapped as an MCP server for seamless agent access
- MCP tools are discovered automatically via Step 0.0.B and mapped to the Agent Capability Registry
- When an MCP tool provides the same data as a native UCI, prefer the native tool unless the MCP adds material structure, coverage or reliability; this matches the Capability Priority Rule in `SKILL.md` Step 0.0.C.
- Common OSINT MCP integrations: Shodan, VirusTotal, HIBP, DNS resolvers, CT log search, geo-IP lookup, email enrichment, social media search
- **Pattern**: Create MCP server wrappers for commonly used OSINT APIs to enable autonomous agent-driven investigation pipelines

**Note**: For the complete MCP discovery and registry protocol, see Step 0.0 in SKILL.md. This section describes the integration concept; Step 0.0 defines the mandatory execution protocol.

### 38.2 AI Agent Investigation Workflows

- **Autonomous investigation agents**: AI agents that plan, search, and synthesize findings autonomously
- **Prompt chain design**: Multi-step investigation workflows using LLM reasoning chains
- **AI-powered pattern matching**: Paliscope visual pattern matching in images/videos for automated evidence analysis
- **LLM-powered data correlation**: Using LLMs to automatically connect dots across disparate data sources
- **7WaySecurity AI OSINT** (github.com/7WaySecurity/ai_osint) — curated resources for discovering exposed AI infrastructure, LLM/ML pipeline reconnaissance
- **Caution**: AI tools may hallucinate — always verify AI-generated leads with primary sources before reporting
- **DRY Note:** For the comprehensive anti-hallucination rules that apply to ALL investigation types, see §40.2 in `references/people-investigation.md`. AI-specific hallucination risks (fabricated leads, training data mixing) are covered there.
