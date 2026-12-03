# Wordlists and Probe Paths

> **Use gate:** prefer passive sources first. Any target-specific request, DNS/port scan, path or bucket enumeration, fingerprint probe, or credential-related interaction requires explicit authorization for that action under `SKILL.md` §1. This file is a catalog, not permission to probe. Respect source terms and rate limits, send a truthful User-Agent, honor `Retry-After`, reduce concurrency before retrying, and stop when blocked. Do not evade CAPTCHAs, WAFs, authentication, or access controls.

The counts below describe catalog entries, not a guarantee that every path exists, is safe to request, or is currently exposed. A missing path, denied response, or empty result is not evidence that a system is absent or secure.

## Swagger/OpenAPI Discovery (28 paths)
```
/swagger.json
/swagger.yaml
/openapi.json
/openapi.yaml
/api-docs
/api/docs
/api/swagger
/api/openapi
/docs/api
/docs/api-docs
/v1/api-docs
/v2/api-docs
/v3/api-docs
/swagger-ui
/swagger/
/api-docs/
/api/v1/
/api/v2/
/api/v3/
/rest/api-docs
/graphql/schema
/.well-known/openapi
/api/spec
/api/v1/spec
/api/v2/spec
/portal/api-docs
/internal/api-docs
/swagger/v1/swagger.json
```

## GraphQL Discovery (13 paths)
```
/graphql
/graphql/v1
/api/graphql
/graphiql
/api/graphiql
/playground
/api/playground
/graphql/console
/graphql/explorer
/.well-known/graphql
/graphql/v2
/api/graphql/v1
/api/v2/graphql
```

**Introspection query:**
```json
{"query":"{__schema{queryType{name}mutationType{name}subscriptionType{name}types{name fields{name type{name kind ofType{name kind}}args{name type{name kind ofType{name kind}}}}}}"}
```

## SSO Subdomain Prefixes (8 prefixes)
```
auth, login, sso, idp, iam, identity, accounts, oauth
```
Plus `/.well-known/openid-configuration` on every alive subdomain.

## SAML Metadata Paths (5 paths)
```
/saml/metadata
/saml/metadata.xml
/SAML/Metadata
/saml/sso/metadata
/saml/idp/metadata
```

## Suspicious-Port Watchlist (host-triage heuristic)

When triaging already-collected Shodan/InternetDB data, these ports merit review because they are commonly used for remote control, proxies, or development services: `4444 5555 6666 8888 9090 1234 31337 6667 6697 8080 8443 3128 1080`. An open port is not proof of malicious activity. Treat vendor vulnerability counts and tags as leads, verify them against the observed banner and an authoritative advisory, and investigate unusually broad exposure as a possible scanner artifact or misconfiguration rather than a conclusion.

## High-Risk Ports (35 services)

Triage signals for already-collected data, not severity assignments. An open port alone proves neither exposure nor exploitability; validate the banner, authentication, reachability, data sensitivity and demonstrated impact under `SKILL.md` §2.4.

| Port | Service | Triage | Why |
|---|---|---|---|
| 21 | FTP | Review | Credential brute-force, anonymous login |
| 22 | SSH | Review | Credential brute-force, key auth bypass |
| 23 | Telnet | Review first | Unencrypted, credential brute-force |
| 25 | SMTP | Review | User enumeration, open relay |
| 53 | DNS | Review | Zone transfer, cache poisoning |
| 80 | HTTP | Context | Expected, check content |
| 110 | POP3 | Review | Credential brute-force |
| 143 | IMAP | Review | Credential brute-force |
| 389 | LDAP | Review | Directory enumeration |
| 443 | HTTPS | Context | Expected, check content |
| 445 | SMB | Review first | EternalBlue, credential reuse |
| 993 | IMAPS | Review | Credential brute-force |
| 995 | POP3S | Review | Credential brute-force |
| 1433 | MS SQL | Review first | Database exposure |
| 1521 | Oracle DB | Review first | Database exposure |
| 2049 | NFS | Review | Mount exposure |
| 3306 | MySQL | Review first | Database exposure |
| 3389 | RDP | Review first | BlueKeep, credential brute-force |
| 5432 | PostgreSQL | Review first | Database exposure |
| 5900 | VNC | Review | Brute-force, no encryption |
| 6379 | Redis | Review first | No auth, write authorized_keys |
| 8080 | HTTP Alt | Review | Admin panels, dev services |
| 8443 | HTTPS Alt | Review | Admin panels |
| 8888 | HTTP Alt | Review | Dev services, Jupyter |
| 9090 | Prometheus | Review | Metrics exposure |
| 9200 | Elasticsearch | Review first | Data exposure, no auth |
| 9300 | Elasticsearch | Review first | Data exposure |
| 27017 | MongoDB | Review first | No auth by default |
| 11211 | Memcached | Review | Amplification, data exposure |
| 50070 | Hadoop NN | Review | Data exposure |
| 10250 | Kubelet | Review first | Pod exec without auth |
| 2375 | Docker API | Review first | Container takeover |
| 2379 | etcd | Review first | Cluster state and secrets |
| 6443 | Kubernetes API | Review | Cluster management |
| 4194 | cAdvisor | Review | Container metrics |

## Always-On HTTP Checks (15 paths)

These paths guide validation; the match alone is not a severity. Confirm ownership, content, sensitivity, exposure and exploitability before assigning severity.

| Path | Finding | Triage | Match Logic |
|---|---|---|---|
| /.git/config | Git config exposed | Review first | Contains [core] |
| /.git/HEAD | Git repo exposed | Review first | Contains ref: |
| /.env | Env file exposed | Review first | KEY=VALUE pairs |
| /robots.txt | Robots file | Context | Disallow/SAllow entries |
| /security.txt | Security contact | Context | Contact/Encryption/Policy |
| /.well-known/security.txt | Security contact | Context | Standard path |
| /sitemap.xml | Sitemap | Context | URL entries |
| /wp-admin/install.php | WordPress install | Review | Setup page |
| /phpinfo.php | PHP info | Review | phpinfo() output |
| /info.php | PHP info | Review | phpinfo() output |
| /actuator/env | Spring Boot env | Review first | Property sources |
| /actuator/heapdump | Spring Boot heap | Review first | Binary download |
| /_cat/indices | Elasticsearch indices | Review first | Index listing |
| /console | Rails console | Review first | Debug interface |
| /manager/html | Tomcat Manager | Review first | Admin interface |

## Cloud Bucket Permutation Arsenal

### Bucket Name Prefixes (6)
```
"" (bare), backup-, assets-, static-, dev-, prod-
```

### Bucket Name Suffixes (15)
```
"", -backup, -data, -files, -media, -assets, -static, -public,
-downloads, -uploads, -logs, -config, -internal, -dev, -prod
```

### URL Templates
**S3 (3 patterns):**
```
https://{stem}.s3.amazonaws.com
https://{stem}-{suffix}.s3.amazonaws.com
https://s3.amazonaws.com/{stem}
```

**GCS (2 patterns):**
```
https://{stem}.storage.googleapis.com
https://storage.googleapis.com/{stem}
```

**Azure Blob (1 pattern):**
```
https://{stem}.blob.core.windows.net
```

### Probe Technique
Use only after the active-mode authorization gate. A response is specific to the requested URL, region, method, and credentials; do not infer ownership or exposure from status alone.

1. Send a single HEAD request first when the provider supports it.
2. `200`/`301` indicates a reachable endpoint, not necessarily a public bucket or listable objects.
3. `403` is ambiguous (private, missing authorization, wrong region, or provider policy); do not claim the bucket exists or is private without corroboration.
4. `404` is a negative result for that request, not proof that every related name or region is absent.
5. GET only the exact object or listing already authorized; stop when access is denied.

## JS Guess Paths (13 paths)
```
/assets/*.js
/static/*.js
/dist/*.js
/build/*.js
/bundle.js
/app.js
/main.js
/vendor.js
/chunk-vendors.js
/_next/static/chunks/*.js
/webpack-runtime.js
/runtime.*.js
/static/js/*.js
```

## Subdomain-Takeover Fingerprints (27 providers)
| Provider | CNAME Pattern | Takeover Signature |
|---|---|---|
| GitHub Pages | {name}.github.io | 404 "There isn't a GitHub Pages site here" |
| Heroku | {name}.herokuapp.com | "No such app" |
| S3 | {name}.s3.amazonaws.com | "NoSuchBucket" |
| CloudFront | {name}.cloudfront.net | "Bad Request" / NxDomain |
| Azure | {name}.azurewebsites.net | "404 Web Site not found" |
| Shopify | {name}.myshopify.com | "Sorry, this shop is currently unavailable" |
| Squarespace | {name}.squarespace.com | "Page Not Found" / "No such site" |
| Tumblr | {name}.tumblr.com | "Whatever you were looking for doesn't exist" |
| WordPress | {name}.wordpress.com | "This site can't be reached" |
| Fastly | {name}.global.ssl.fastly.net | "Fastly error: unknown domain" |
| Pantheon | {name}.pantheon.io | "404 error unknown site" |
| Surge.sh | {name}.surge.sh | "project not found" |
| Bitbucket | {name}.bitbucket.io | "Repository not found" |
| Tilda | {name}.tilda.ws | "404 Not Found" |
| Strikingly | {name}.strikingly.com | "Page not found" |
| Smartling | {name}.smartling.com | "Domain not configured" |
| Ngrok | {name}.ngrok.io | "Tunnel not found" |
| Webflow | {name}.webflow.io | "404 Page Not Found" |
| Zendesk | {name}.zendesk.com | "Help Center Closed" |
| Cargo | {name}.cargo.site | "cargo.site 404" |
| Statuspage | {name}.statuspage.io | "Page Not Found" |
| Intercom | {name}.intercom.com | "This page doesn't exist" |
| Helpjuice | {name}.helpjuice.com | "404 page" |
| Helpscout | {name}.helpscout.com | "404" |
| Tictail | {name}.tictail.com | "Store not found" |
| Brightcove | {name}.brightcove.com | "Not Found" |
| Smugmug | {name}.smugmug.com | "404" |

## Common-Prefix Subdomain Sweep (122 prefixes)
Candidate prefixes for passive CT/DNS correlation or explicitly authorized active resolution:
```
www, mail, webmail, smtp, owa, autodiscover, ftp, sftp, vpn, sslvpn,
gateway, gp, globalprotect, citrix, fortinet, anyconnect, api, app, apps,
mobile, m, portal, login, sso, idp, iam, identity, accounts, oauth, auth,
adfs, admin, manage, console, dashboard, cp, cpanel, intranet, internal,
hr, payroll, finance, sap, erp, crm, helpdesk, servicedesk, support, help,
kb, status, monitoring, grafana, kibana, prometheus, docs, wiki, confluence,
jira, bitbucket, gitlab, jenkins, sonar, nexus, git, svn, repo, code,
dev, test, staging, stg, qa, uat, sandbox, preprod, preview, demo,
careers, jobs, vacancies, recruit, shop, store, ecommerce, checkout,
payments, pay, billing, old, legacy, archive, backup, beta, v1, v2,
classic, cdn, static, assets, media, img, files, downloads, public,
ns, ns1, ns2, dns, mx, mx1, mx2, zoom, teams, slack, lync, sip, voice,
meet, procurement, vendor, suppliers
```

## Email Security: DKIM Selectors (18 common)
```
selector1, selector2, google, s1, s2, k1, k2, dkim, default, email,
mail, smtp, send, mandrill, sendgrid, amazonses, salesforce, zoho
```

## Vendor Product Fingerprints (22 vendors)
| Vendor | Fingerprint Path | Key KEV CVEs |
|---|---|---|
| Citrix Netscaler | /vpn/index.html | CVE-2019-19781, CVE-2023-4966 |
| F5 BIG-IP | /tmui/login.jsp | CVE-2020-5902, CVE-2022-1388 |
| Cisco ASA | /+CSCOE+/logon.html | CVE-2018-0296, CVE-2020-3452 |
| Pulse Secure | /dana-na/auth/url_default/welcome.cgi | CVE-2019-11510, CVE-2021-22893 |
| FortiGate | /remote/logincheck | CVE-2018-13379, CVE-2021-22123 |
| PaloAlto GlobalProtect | /global-protect/login.esp | CVE-2017-15944, CVE-2019-1579 |
| VMware Horizon | /portal/webclient/index.html | CVE-2021-21978, CVE-2023-20867 |
| VMware vCenter | /ui/ | CVE-2021-21972, CVE-2021-21985 |
| MS Exchange OWA | /owa/auth/logon.aspx | CVE-2021-26855, ProxyShell |
| WatchGuard | N/A (multi-path; use CVE-based intel) | CVE-2021-35072, CVE-2022-26318 |
| SonicWall | N/A (multi-path; SSL-VPN /cgi-bin often probed) | CVE-2021-20016, CVE-2021-20021 |
| Sophos XG | /userportalwebui/ | CVE-2020-15504, CVE-2020-15505, CVE-2022-1040 |
| Check Point | N/A (multi-path; management IP + client VPN) | CVE-2019-8267, CVE-2021-3030 |
| Zoho ManageEngine | N/A (product-specific: /adfs/... or /servlet/) | CVE-2020-10189, CVE-2022-47966 |
| Atlassian Confluence | /rest/api/ | CVE-2019-3396, CVE-2022-26134 |
| Atlassian Jira | /rest/api/2/ | CVE-2019-11581, CVE-2023-22527 |
| GitLab | /explore | CVE-2021-22205, CVE-2023-2825 |
| Telerik UI | /Telerik.Web.UI.WebResource.axd | CVE-2017-11317, CVE-2019-18935 |
| ConnectWise ScreenConnect | /Login | CVE-2024-1709, CVE-2024-1708 |
| SolarWinds Orion | /Orion/Login.aspx | CVE-2020-10148, SUNBURST |
| Kaseya VSA | /Login1.aspx | CVE-2021-30116, REvil |
| MS IIS | | Various service-side CVEs |

## Cloud-Native Service Fingerprints (19 providers)
```
AWS Lambda:     {id}.lambda-url.{region}.on.aws
AWS APIGW:      {id}.execute-api.{region}.amazonaws.com
AWS CloudFront: {id}.cloudfront.net
AWS App Runner: {id}.apprunner.{region}.aws.amazon.com
AWS Amplify:    {id}.amplifyapp.com
GCP Cloud Run:  {id}-{hash}-{region}.a.run.app
GCP Functions:  {region}-{project}.cloudfunctions.net
GCP App Engine: {id}.appspot.com
Azure Functions: {id}.azurewebsites.net
Azure Static:   {id}.staticwebapps.azure.com
Azure Container Apps: {id}.azurecontainerapps.io
Vercel:         {id}.vercel.app / {id}.vercel.com
Netlify:        {id}.netlify.app
CF Workers:     {id}.workers.dev
CF Pages:       {id}.pages.dev
Heroku:         {id}.herokuapp.com
Render:         {id}.onrender.com
Fly.io:         {id}.fly.dev
Railway:        {id}.up.railway.app
DigitalOcean:   {id}.ondigitalocean.app
```

## TXT Verification Token Patterns (39 SaaS mappings)
```
google-site-verification=          -> Google Search Console
v=spf1 include:_spf.google.com    -> Google Workspace
MS=msXXXXXXXXXX                    -> Microsoft 365
atlassian-domain-verification=     -> Atlassian
facebook-domain-verification=      -> Facebook
adobe-idp-site-verification=       -> Adobe
docusign=                          -> DocuSign
domain-verification=               -> Dropbox
domain_verification=               -> Box
verification=                      -> Webex
_zoom-domain-verification.         -> Zoom
notion-domain-verification=        -> Notion
slack-domain-verification=         -> Slack
asana-domain-verification=         -> Asana
mongodb-realm=                     -> MongoDB Atlas
acme-challenge=                    -> Let's Encrypt / ACME
pinterest-domain-verification=     -> Pinterest
zscaler-domain-verification=       -> Zscaler
cloudflare-domain-verification=    -> Cloudflare
_msdcsubdomains=                   -> Microsoft (subdomains)
yandex-verification:               -> Yandex
mailru-domain:                     -> Mail.ru
globalsign-domain-verification=    -> GlobalSign
_mses=                             -> Microsoft (Exchange)
amazon-chime-verification=         -> Amazon Chime
salesforce-domain-verification=    -> Salesforce
workday-verification=              -> Workday
shopify-verification=              -> Shopify
klaviyo-site-verification=         -> Klaviyo
mailchimp-site-verification=       -> Mailchimp
hubspot-domain-verification=       -> HubSpot
zendesk-verification=              -> Zendesk
freshworks-domain-verification=    -> Freshworks
intercom-domain-verification=      -> Intercom
loom-domain-verification=          -> Loom
miro-verification=                 -> Miro
gitlab-domain-verification=        -> GitLab
domain-verification-designee=      -> Generic
v=dmarc1;                          -> DMARC (implicit)
```

## Documentation/Wiki Leak Dork Templates (10 platforms)
```
# Notion
site:notion.so "{domain}" OR site:notion.site "{domain}"

# Confluence
site:atlassian.net "{domain}" OR inurl:"/wiki/spaces/" "{domain}"

# Trello
site:trello.com "{domain}" OR site:trello.com "{company_name}"

# Asana
site:app.asana.com "{domain}"

# ReadTheDocs
site:readthedocs.io "{domain}" OR site:readthedocs.org "{domain}"

# GitBook
site:gitbook.io "{domain}" OR site:gitbook.com "{domain}"

# Miro
site:miro.com "{domain}"

# Figma
site:figma.com "{domain}"

# Linear
site:linear.app "{domain}"

# Slab
site:slab.com "{domain}"
```

## Supply Chain Investigation Paths

### Package Registry API Endpoints
```
# npm
https://registry.npmjs.org/{package}
https://registry.npmjs.org/-/package/{package}/collaborators
https://registry.npmjs.org/-/org/{org}

# PyPI
https://pypi.org/pypi/{package}/json

# Docker Hub
https://hub.docker.com/v2/repositories/{org}/
https://hub.docker.com/v2/repositories/{image}/tags

# RubyGems
https://rubygems.org/api/v1/gems/{gem}.json

# Cargo (Rust)
https://crates.io/api/v1/crates/{crate}

# Maven Central
https://search.maven.org/solrsearch/select?q=g:{group}+AND+a:{artifact}

# NuGet
https://api.nuget.org/v3/registration5-gz-semver2/{package}/index.json
```

### Typosquat Generation Patterns
```
# Character omission
{pkg-nam}, {packag-name}

# Character insertion
{package-namee}, {package-nam}

# Adjacent keyboard keys
{oackage-name}, {packafe-name}

# Homoglyph substitution
{pаckage-nаme} (a→а Cyrillic), {package-rnane} (m→n in some fonts)

# Prefix/suffix addition
{package-name-cli}, {package-name-utils}, @scope/{package-name}

# Double character
{packaage-name}, {packagee-name}

# Transposition
{pacakge-name}, {packgae-name}
```

### CI/CD Secret Exposure Paths
```
# GitHub Actions secrets
.github/workflows/*.yml
.github/workflows/*.yaml

# GitLab CI
.gitlab-ci.yml
.gitlab-ci/

# Jenkins
Jenkinsfile
jenkins/

# Docker secrets
docker-compose.yml
Dockerfile

# Kubernetes secrets
k8s/*.yaml
deployment*.yaml

# General CI
.travis.yml
.circleci/config.yml
azure-pipelines.yml
bitbucket-pipelines.yml
```

### JA4+ Fingerprint Reference
JA4+ replaces JA3 as the 2025 standard for TLS fingerprinting:
- Format: `{protocol}-{cipher_suites}-{extensions}-{alpn}-{draft}`
- Supports HTTP/3 (QUIC) fingerprinting
- More granular than JA3 (includes cipher ordering, extension details)
- Tools: FoxIO `ja4`/`ja4tscan`, Huginn-Net (Rust, p0f+JA4), Zeek JA4 plugin, nDPI (JARM — a different, server-side fingerprint — uses `pyjarm`)
- **Server-pivot fingerprints (clustering/attribution hypotheses across IP rotations):** JARM (active TLS probe, 62-char hash), JA3S (passive server-side TLS), favicon mmh3 hash (Shodan `http.favicon.hash:<n>` query), custom header/banner patterns (e.g. `http.html_hash:-1472705893` for Havoc). Shared JARM and favicon hashes support a same-service hypothesis, not proof: CDNs, hosting providers and reused templates can share TLS stacks, while favicons are commonly reused. Confirm ownership and common operation through the ownership gate in `references/identity-api-cloud.md` §9.3.1 and target-specific independent evidence before attributing hosts to one operator.

## Smart Query Generator v2

### Query Templates by Investigation Type

**Phone Number Investigation Queries:**

| Query Template | Purpose | Engine |
|---|---|---|
| `"+CCNDCSN" (with quotes)` | Exact number match, find owner mentions | Google/Bing |
| `"+CCNDCSN" spam OR scam OR fraud` | Spam/fraud reports | Google |
| `"+CCNDCSN" site:truecaller.com OR site:numlookup.com OR site:tellows.net` | Caller ID lookup via SERP snippets | Google |
| `"+CCNDCSN" site:facebook.com OR site:x.com OR site:instagram.com` | Social media mentions | Google |
| `"+CCNDCSN" filetype:pdf OR filetype:doc OR filetype:xls` | Number appearing in documents | Google |
| `"+CCNDCSN" who called me` | User complaint forums | Google |
| `"(XX) XXXX-XXXX" site:reclameaqui.com.br` | BR complaint sites (use local format) | Google |
| `"+CCNDCSN" ubicacion OR dueño OR propietario` | Spanish-language owner search | Google |
| `"+CCNDCSN" proprietario OR dono OR telefone` | Portuguese-language owner search | Google |
| `"+CCNDCSN" owner OR caller OR lookup` | English-language search | Google/Bing |

**Email Investigation Queries:**

| Query Template | Purpose | Engine |
|---|---|---|
| `"email@example.com" (with quotes)` | Exact email match | Google/Bing |
| `"email@example.com" -site:example.com` | Email mentions outside own domain | Google |
| `"email@example.com" breach OR leak OR pwned` | Breach appearance | Google |
| `"email@example.com" site:linkedin.com OR site:github.com` | Professional platforms | Google |
| `"email@example.com" site:x.com OR site:reddit.com` | Social media mentions | Google |
| `"user" "@domain.com"` | Alternative format — separates user from domain | Google |
| `"email@example.com" site:pastebin.com OR site:gist.github.com` | Paste sites and gists | Google |
| `"email@example.com" site:gravatar.com` | Profile photo lookup | Google |

**Person Investigation — Multi-Language Query Templates:**

| Language | Template | Purpose |
|---|---|---|
| English | `"FirstName LastName" "Company" OR "University" OR "City"` | Context-bound search |
| English | `site:linkedin.com/in/ "FirstName LastName"` | LinkedIn specific |
| Spanish | `"Nombre Apellido" "Empresa" OR "Universidad" OR "Ciudad"` | Context-bound Spanish |
| Spanish | `"Nombre Apellido" cv OR curriculum OR hoja de vida` | CV/resume search |
| Spanish | `"Nombre Apellido" site:co.linkedin.com/in/` | LinkedIn Colombia |
| Spanish | `"Nombre Apellido" site:linkedin.com/in/` | LinkedIn general |
| Portuguese | `"Nome Sobrenome" "Empresa" OR "Universidade" OR "Cidade"` | Context-bound Portuguese |
| Portuguese | `"Nome Sobrenome" curriculo OR lattes OR currículo` | Brazilian CV search (Lattes) |
| Portuguese | `"Nome Sobrenome" site:br.linkedin.com/in/` | LinkedIn Brazil |
| French | `"Prénom Nom" "Entreprise" OR "Université" OR "Ville"` | Context-bound French |
| German | `"Vorname Nachname" "Firma" OR "Universität" OR "Stadt"` | Context-bound German |
| Arabic | `"الاسم الأول الأخير" "الشركة" OR "الجامعة"` | Context-bound Arabic |
| Russian | `"Имя Фамилия" "Компания" OR "Университет"` | Context-bound Russian |
| Chinese | `"名字 姓" "公司" OR "大学"` | Context-bound Chinese |
| Japanese | `"姓 名" "会社" OR "大学"` | Context-bound Japanese |
| Hindi | `"पहला-नाम अंतिम-नाम" "कंपनी" OR "विश्वविद्यालय"` | Context-bound Hindi |

**Organization Recon — Multi-Language Dorks:**

| Language | Dork Template | Purpose |
|---|---|---|
| English | `site:target.com filetype:pdf intitle:"internal" OR "confidential"` | Exposed documents |
| Spanish | `site:objetivo.com filetype:pdf intitle:"interno" OR "confidencial" OR "privado"` | Exposed documents ES |
| Portuguese | `site:alvo.com.br filetype:pdf intitle:"interno" OR "confidencial"` | Exposed documents PT |
| French | `site:cible.fr filetype:pdf intitle:"interne" OR "confidentiel"` | Exposed documents FR |
| English | `site:target.com inurl:admin OR inurl:login OR inurl:dashboard` | Admin panels |
| English | `site:target.com "password" OR "secret" OR "api_key" filetype:env OR filetype:yml` | Secret leaks |
| English | `site:target.com inurl:swagger OR inurl:api-docs OR inurl:graphql` | API discovery |

**Search Engine Selection Guide:**

| Engine | Strengths | Best For | Weaknesses |
|---|---|---|---|
| Google | Broad index and dorking support | General OSINT and dork discovery | Aggressive anti-bot and CAPTCHA on rapid queries; Google/Bing cache links are retired |
| Bing | Different index from Google | Finding pages Google misses | Smaller index, weaker dork support; cache links are retired |
| DuckDuckGo | Privacy-focused, less tracking | General search | Smaller index and no cached-page viewer |
| Yandex | Russian/indexed content, reverse image search | Eastern European OSINT, reverse image | Different relevance algorithm; may miss Western content |
| Baidu | Chinese content index | Chinese websites and Chinese-language OSINT | Censors some content; limited English results |
| Google Scholar | Academic publications and citations | Academic investigation and research verification | Limited to scholarly content |

**Archived content:** use the Wayback Machine, archive.today, Common Crawl, or another authorized archive when a live page is unavailable. Archive snapshots can be incomplete, altered, or captured before/after a domain handoff; verify the snapshot URL, timestamp, and provenance. A SERP snippet proves discovery only, not the content of the target page.

### Nickname & Name Variant Maps — Extended (Multi-Language)

> **DRY Note:** Spanish nickname mappings are defined in §40.3 (Spanish Nickname/Alias Expansion) in `references/people-investigation.md`, as part of the Person Investigation Query Orchestrator. This section contains additional language maps (Portuguese, French) not covered there.

**Portuguese (Brazil) Nicknames:**
| Formal Name | Nicknames | Also Search |
|---|---|---|
| João | Joãozinho, Jão, Janjão | Juan, Jhon |
| José | Zé, Zezinho, Zezé | Jose |
| Ana | Aninha, Anita | Anna |
| Carlos | Carlinhos, Carlão | Karlos |
| Pedro | Pedrinho, Pedrão | Pero |
| Lucas | Luquinha, Luka | Lukas |
| Paulo | Paulinho, Paulão | Paul |
| Marcos | Marquinhos, Marcao | Marcos |
| Rafael | Rafa, Rafinha | Raphael |
| Luis | Luizinho, Lulu | — |
| Fernanda | Fernandinha, Nanda | Fernanda |
| Patricia | Pati, Paty | — |
| Roberto | Beto, Robertinho | — |
| Gustavo | Guga, Gustavinho | — |
| Ricardo | Rick, Rico | — |
| Eduardo | Dudu, Edu | Edoardo |

**French Nicknames:**
| Formal Name | Nicknames | Also Search |
|---|---|---|
| Jean-Pierre | JP, Pierrot | Jeanpierre |
| Nicolas | Nico, Colas | Nicolás |
| Alexandre | Alex, Sacha | Alexandro |
| François | Fanfan, Francette | Francisco (ES variant) |
| Philippe | Phil, Philou | Felipe |
| Michel | Michou, Mimi | Miguel |
| Christophe | Chris, Toph | Cristobal |
| Stéphane | Steph, Stephane | Esteban |
| Nathalie | Nath, Nathy | Natalia |
| Laurent | Lau, Lolo | Lorenzo |

### Disposable & Alias Email Domain List

This is a small, non-exhaustive heuristic list, not a live-maintained registry. Disposable domains can be legitimate for privacy, testing, or one-time contact; they are **weak signals**, never proof of fraud or a reason to downgrade identity confidence on their own. Alias services deliberately provide privacy-preserving forwarding and must not be labeled fraudulent. Main-stream mail providers listed below also serve ordinary, non-alias users; a provider name alone establishes neither alias use nor abuse. Confirm behavior through the service's current documentation and independent evidence.

```
# Disposable email domains (weak, context-dependent signal; not a fraud verdict)
guerrillamail.com
sharklasers.com
guerrillamailblock.com
grr.la
dispostable.com
mailinator.com
yopmail.com
tempail.com
throwaway.email
trashmail.com
tempmail.com
10minutemail.com
maildrop.cc
mohmal.com
crazymailing.com
fakeinbox.com
mailnesia.com
tempinbox.com
safetymail.info
filzmail.com
incognitomail.org

# Privacy/alias services (legitimate design; not evidence of fraud)
simplelogin.com
anonaddy.com
duck.com (DuckDuckGo)
mozmail.com (Firefox Relay)
fastmail.com (alias features)
proton.me (ProtonMail aliases)
icloud.com (Hide My Email)

# Temporary phone number services (investigation context)
textnow.com
voice.google.com (Google Voice)
skype.com
pinger.com
textfree.us
burnerapp.com
```

### Country-Specific Search Dorks

**Brazil:**
- `site:gov.br "[TARGET]"` — Government sites
- `site:reclameaqui.com.br "[PHONE]"` — Consumer complaints
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:lattes.cnpq.br "[NAME]"` — Academic Lattes platform
- `site:jusbrasil.com.br "[NAME]"` — Legal records
- `"[NAME]" site:diariooficial.sp.gov.br OR site:in.gov.br` — Official gazettes

**Colombia:**
- `site:gov.co "[TARGET]"` — Government sites
- `site:rues.org.co "[NAME]"` — Business registry
- `site:scienti.minciencias.gov.co "[NAME]"` — CvLAC academic
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:elcolombiano.com OR site:eltiempo.com "[NAME]"` — News archives

**Mexico:**
- `site:gob.mx "[TARGET]"` — Government sites
- `site:sat.gob.mx "[RFC/TAX_ID]"` — Tax records
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:elsoldemexico.com OR site:milenio.com "[NAME]"` — News archives
- `site:sepomex.gob.mx` — Postal service data

**Argentina:**
- `site:gob.ar "[TARGET]"` — Government sites
- `site:afip.gob.ar "[CUIT]"` — Tax ID lookup
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:lanacion.com OR site:clarin.com "[NAME]"` — News archives

**Spain:**
- `site:gob.es "[TARGET]"` — Government sites
- `site:boe.es "[NAME]"` — Official state gazette
- `site:indeed.es OR site:infojobs.net "[NAME]"` — Employment sites
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles

**India:**
- `site:gov.in "[TARGET]"` — Government sites
- `site:mca.gov.in "[COMPANY]"` — Corporate registry
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:justdial.com "[PHONE]"` — Business directory

**France:**
- `site:gouv.fr "[TARGET]"` — Government sites
- `site:societe.com "[SIRET]"` — Company registry
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:presse.fr OR site:lemonde.fr "[NAME]"` — News archives

**Chile:**
- `site:gob.cl "[TARGET]"` — Government sites
- `site:sii.cl "[RUT/TAX_ID]"` — Tax records
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:mercurio.cl OR site:t13.cl "[NAME]"` — News archives

**Peru:**
- `site:gob.pe "[TARGET]"` — Government sites
- `site:sunat.gob.pe "[RUC]"` — Tax ID lookup
- `site:linkedin.com/in/ "[NAME]"` — Professional profiles
- `site:elperuano.pe OR site:larepublica.pe "[NAME]"` — News archives

## Google Dorks (Domain Footprint) — by Risk Tier

Curated Google dorks grouped by category and risk. All `<DOMAIN>` placeholders must be replaced with the literal target. `intitle:`, `inurl:`, `filetype:`, `intext:`, and `site:` are standard Google operators — do **not** expect them on Yandex/Bing/DuckDuckGo without per-engine translation.

**Risk tiers (use to prioritize manual review):** `CRIT` = direct leak path (secrets, configs, backups); `HIGH` = sensitive panel, error, or credential surface; `MED` = disclosure that aids recon; `LOW` = informational.

### Enumeration

| ID | Dork | Risk |
|---|---|---|
| `enum-sub` | `site:*.<DOMAIN> -www` | MED |
| `enum-ext` | `"<DOMAIN>" -site:<DOMAIN>` | MED |
| `enum-stage` | `site:<DOMAIN> (inurl:test \| inurl:staging \| inurl:dev \| inurl:qa \| inurl:uat \| intitle:pruebas)` | HIGH |
| `enum-path` | `site:<DOMAIN> ("intranet" \| "interno" \| "localhost" \| "10.0." \| "192.168.")` | MED |

### Authentication Surfaces

| ID | Dork | Risk |
|---|---|---|
| `auth-login` | `site:<DOMAIN> (inurl:login \| inurl:signin \| inurl:ingresar \| inurl:acceso \| intitle:"iniciar sesión")` | HIGH |
| `auth-admin` | `site:<DOMAIN> (inurl:admin \| inurl:administrator \| inurl:panel \| inurl:dashboard \| inurl:backoffice)` | HIGH |
| `auth-cms` | `site:<DOMAIN> (inurl:wp-admin \| inurl:wp-login \| inurl:cpanel \| inurl:phpmyadmin \| inurl:adminer)` | CRIT |
| `auth-vpn` | `site:<DOMAIN> (intitle:vpn \| intitle:fortinet \| intitle:"pulse secure" \| intitle:citrix \| inurl:/remote/login)` | HIGH |

### Service Consoles

| ID | Dork | Risk |
|---|---|---|
| `srv-jenkins` | `site:<DOMAIN> (intitle:"Dashboard [Jenkins]" \| inurl:/jenkins/)` | HIGH |
| `srv-grafana` | `site:<DOMAIN> intitle:grafana` | HIGH |
| `srv-kibana` | `site:<DOMAIN> (intitle:kibana \| inurl:/app/kibana)` | HIGH |
| `srv-sonar` | `site:<DOMAIN> (intitle:sonarqube \| intitle:sonar)` | HIGH |
| `srv-misc` | `site:<DOMAIN> (intitle:"apache tomcat" \| intitle:weblogic \| intitle:portainer \| inurl:actuator \| "Spring Boot" inurl:env)` | CRIT |

### Configuration & Secrets (CRITICAL — investigate immediately)

| ID | Dork | Risk |
|---|---|---|
| `cfg-env` | `site:<DOMAIN> (filetype:env \| intitle:"index of" .env)` | CRIT |
| `cfg-git` | `site:<DOMAIN> intitle:"index of" .git` | CRIT |
| `cfg-files` | `site:<DOMAIN> (filetype:config \| filetype:ini \| filetype:conf \| filetype:cfg \| filetype:yml \| filetype:yaml)` | CRIT |
| `cfg-json` | `site:<DOMAIN> filetype:json ("api_key" \| "apikey" \| "secret" \| "token" \| "contraseña")` | CRIT |
| `cfg-postman` | `site:<DOMAIN> ("postman_collection" \| "postman_environment" \| inurl:postman)` | CRIT |
| `cfg-har` | `site:<DOMAIN> filetype:har` | CRIT |
| `cre-live` | `site:<DOMAIN> ("sk_live" \| "pk_live" \| "AKIA" \| "hooks.slack.com" \| "xoxb-" \| "client_secret" \| "AIza")` | CRIT |
| `cre-keys` | `site:<DOMAIN> intitle:"index of" ("id_rsa" \| "id_dsa" \| ".ssh" \| ".bash_history" \| ".aws")` | CRIT |
| `cre-pass` | `site:<DOMAIN> (intext:contraseña \| intext:password) (filetype:txt \| filetype:log \| filetype:xls \| filetype:doc \| filetype:pdf)` | CRIT |

### Backups & Data Dumps

| ID | Dork | Risk |
|---|---|---|
| `bak-files` | `site:<DOMAIN> (filetype:bak \| filetype:old \| filetype:backup \| inurl:backup \| inurl:respaldo)` | CRIT |
| `bak-sql` | `site:<DOMAIN> (filetype:sql \| filetype:dump \| filetype:sqlite \| intitle:"index of" sql)` | CRIT |
| `bak-zip` | `site:<DOMAIN> (filetype:zip \| filetype:tar \| filetype:rar \| filetype:7z) (backup \| respaldo \| copia \| sitio)` | HIGH |
| `bak-mail` | `site:<DOMAIN> intitle:"index of" (maildir \| mbox \| mailbox)` | CRIT |

### People & PII

| ID | Dork | Risk |
|---|---|---|
| `peo-mail` | `site:<DOMAIN> intext:"@<DOMAIN>"` | MED |
| `peo-vcf` | `site:<DOMAIN> (filetype:vcf \| filetype:vcard)` | MED |
| `peo-cv` | `site:<DOMAIN> (filetype:pdf \| filetype:doc \| filetype:docx) (curriculum \| "hoja de vida" \| cv)` | MED |
| `peo-pii` | `site:<DOMAIN> (filetype:pdf \| filetype:xls \| filetype:xlsx) ("cédula" \| "DNI" \| "NIE" \| "RFC" \| "CURP" \| "nómina")` | CRIT |

### Cloud Footprint (Bucket Hunting)

| ID | Dork | Risk |
|---|---|---|
| `cld-s3` | `site:amazonaws.com "<DOMAIN>"` | HIGH |
| `cld-azure` | `site:blob.core.windows.net "<DOMAIN>"` | HIGH |
| `cld-gcp` | `site:storage.googleapis.com "<DOMAIN>"` | HIGH |

### Third-Party Leak Surfaces

| ID | Dork | Risk |
|---|---|---|
| `ext-pastebin` | `site:pastebin.com "<DOMAIN>"` | HIGH |
| `ext-github` | `site:github.com "<DOMAIN>" (password \| contraseña \| secret \| token \| api_key)` | CRIT |
| `ext-gitlab` | `site:gitlab.com "<DOMAIN>" (password \| secret \| token)` | CRIT |
| `ext-stack` | `site:stackoverflow.com "<DOMAIN>"` | MED |
| `ext-trello` | `site:trello.com "<DOMAIN>"` | HIGH |

### Error & Debug Leaks

| ID | Dork | Risk |
|---|---|---|
| `tec-err` | `site:<DOMAIN> ("fatal error" \| "warning:" \| "mysql_fetch" \| "stack trace" \| "exception")` | HIGH |
| `tec-404` | `site:<DOMAIN> ("error 404" \| "página no encontrada" \| "not found") inurl:` | MED |
| `tec-phpinfo` | `site:<DOMAIN> (intitle:phpinfo \| "phpinfo()")` | CRIT |
| `tec-logs` | `site:<DOMAIN> (filetype:log \| intitle:"index of" logs \| inurl:access.log \| inurl:error.log)` | HIGH |
| `tec-redir` | `site:<DOMAIN> (inurl:redir \| inurl:redirect \| inurl:next \| inurl:goto \| inurl:url= \| inurl:return \| inurl:destino \| inurl:continuar)` | MED |

**Operator extras:** Google Images `&tbs=itp:face` (face-only filter — combine with `site:` to strip logos/screenshots and enumerate personnel photos); Google Docs/Sheets public-export endpoints (`/export?format=csv`, `/gviz/tq?tqx=out:csv`, `/htmlview`) read linked documents without auth when sharing is misconfigured; `.DS_Store` carving exposes hidden directory listings on misconfigured hosts.

**Execution discipline:** always open dorks in a **private/incognito** session (Google personalizes and skews SERPs); log the Google result count per dork (gives an early "nothing here" signal); never submit findings to a third party without corroboration — false positives are common.

**Multi-language note:** the PII (`peo-pii`), document (`peo-cv`), and `cre-pass` dorks carry Spanish-language keywords because the operators were selected to find Latin-American targets. For other regions, swap the keywords per the country-pivot tables in `references/crypto-threat-darkweb.md` §22.3–§22.6 (e.g., `"aadhaar"` for India, `"pesel"` for Poland).
