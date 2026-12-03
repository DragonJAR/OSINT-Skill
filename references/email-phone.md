# Email and Phone Investigation

## 17. Email and Phone Investigation

### Email Harvesting
6 parallel sources: IntelX phonebook, Hunter.io, crt.sh (X.509 SANs), DuckDuckGo SERP, Bing SERP, Wayback CDX.
- **FullContact** (fullcontact.com) — identity resolution: enrich emails with social profiles, demographics, company data, linked phone numbers
- **L2T** (l2t.eu) — specialized investigative platform with email-based people search and deep web email lookup
- **OSINT Combine Email Guide** — practical free techniques: Gravatar, HIBP integration, email header analysis
- **SkipTracer** (GitHub) — discover public info from email/phone/name via search engines and breach DBs
- **OSINT Industries** (osint.industries) — real-time lookup: email → linked accounts, social profiles, breach data (freemium)
- **SimpleLogin/AnonAddy detection** — alias-service identification (see §17.7.1 for the full domain table)

### Email Security Audit
- SPF (include mechanism -> tenant mapping for 13 SaaS)
- DMARC parsing (p, sp, aspf, adkim, pct, rua/ruf)
- DKIM selector brute-force (18 common selectors)
- BIMI, MTA-STS, TLS-RPT, DNSSEC validation
- MX -> IdP inference (10 patterns)
- DMARC reporting vendor inference (8 vendors)

### Email-Pattern Inference
8 candidate formats: {first}.{last}@, {first}{last}@, {first}@, {first[0]}{last}@, {first}.{last[0]}@, {last}@, {first}_{last}@, {first}-{last}@

### Phone Investigation
Tools: TrueCaller, ThatsThem, Infobel, FreeCarrierLookup, NumlookupAPI, CallerID test, PhoneInfoga.
Techniques: carrier identification, area code geolocation, VoIP detection, number portability check.
- **NumLookup** (numlookup.com) — free reverse phone lookup with carrier and line type detection (VoIP/mobile/landline)
- **Sync.me** (sync.me) — aggregates caller ID from social media profiles and user-contributed contacts
- **SpyDialer** (spydialer.com) — free reverse phone, voice mailbox lookup, address lookup (US numbers)
- **Whitepages** (whitepages.com) — reverse phone with carrier data, associated people, address history, spam scoring
- **OSINT Industries Phone Guide** — techniques for linking phone numbers to Telegram/social media via cross-platform correlation

### Email-to-Platform Correlation
When investigating an email, automatically check these platforms for associated accounts:
- **Holehe** (pip install holehe) — checks account registration across 120+ sites using the email
- **Epieos** — reverse email lookup across multiple platforms and breach databases
- **OSINT Industries** — email → username/phone/crypto wallet correlation
- **Clearbit** — DISCONTINUED (free APIs sunset after the HubSpot acquisition, Dec 2024; use Epieos/OSINT Industries instead)
- **FullContact** — email → social profiles, demographics, phone numbers

### Phone-to-Platform Correlation
- **OSINT Industries Phone Guide** — techniques for linking phone numbers to Telegram/social media
- **TrueCaller** — reverse phone lookup, carrier info, spam scoring
- **WhatsApp/Telegram discovery**: Many platforms allow account discovery by phone number (use responsibly in investigative mode only)
- **International format**: Always normalize to E.164 (+CC NDC SN) before any lookup

### 17.5 Email Header Forensic Analysis

Structured methodology for analyzing email headers to trace origin, detect spoofing, and assess deliverability.

### Standard Analysis Workflow
1. Extract full headers (View Source / Show Original / All Headers in email client)
2. Parse hop-by-hop path: `Received:` headers (top = most recent hop, bottom = original sender)
3. Extract and evaluate key fields

### Critical Fields to Extract

| Field | Purpose | Spoofing Risk |
|---|---|---|
| `From:` | Display name + email address | HIGH — easily forged |
| `Reply-To:` | Reply address (may differ from From) | MEDIUM — relay/alias indicator |
| `To/Cc/Bcc` | All recipients (Bcc not visible to others) | LOW |
| `Date:` | Send timestamp (UTC) | MEDIUM — can be manipulated |
| `Message-ID:` | Unique identifier, format reveals sending MTA | MEDIUM — can be forged |
| `Received:` | Hop chain (chronological, bottom-up) | LOW — added by each MTA |
| `X-Originating-IP:` | Sender's IP address | LOW — if present, usually reliable |
| `Authentication-Results:` | SPF/DKIM/DMARC results | LOW — parse each result and its authenticating MTA; a header can be forged |
| `X-Spam-Status:` | Spam score and rules triggered | LOW — receiver-side assessment |
| `X-Mailer` / `User-Agent:` | Client software used to send | MEDIUM — can be spoofed |
| `List-Unsubscribe:` | Mailing list presence | LOW — indicates bulk sender |

### IP Geolocation from Headers
1. Extract from `X-Originating-IP`, `X-Sender-IP`, or the last `Received: from [IP]` before the first known MTA
2. Geolocate the extracted IP via geoip_lookup (MCP) or web_scrape on ipinfo.io / ip-api.com
3. Cross-reference sender timezone (from Date header) with IP geolocation timezone
4. **Mismatch detection**: If sender claims to be in Tokyo but IP geolocates to Lagos → VPN/proxy/spoof indicator

### Authentication Analysis (SPF/DKIM/DMARC)
- **SPF (Sender Policy Framework)**: `pass` = the envelope-sending server is authorized by the checked domain; `fail` = explicitly unauthorized; `softfail`/`neutral`/`none` are distinct weaker results and are not `pass`. SPF result alone is not DMARC pass: record the envelope domain and its alignment to the header `From:` domain.
- **DKIM (DomainKeys Identified Mail)**: `pass` = the signature verifies under the signing domain (`d=`); `fail` = a present signature failed verification; `none` = no valid signature result was available, including a missing signature; other results such as `policy` and `neutral` are not `fail`.
- **DMARC (Domain-based Message Authentication)**: `pass` = at least one SPF or DKIM result passes **and** aligns with the header `From:` domain under the record's `aspf`/`adkim`; `fail` = neither aligned authentication path passes; `none` is the published monitoring **policy** (`p=none`), not an authentication result. Keep result, policy and `pct` action selection separate.
- **ARC (Authenticated Received Chain)**: `pass` attests the integrity of the ARC chain and its copied authentication results at each hop, typically preserving intermediate authentication through forwarding. It does not authenticate the original message by itself, prove the initial `From:` was authorized, or restore a failed original signature; an intermediary's ARC identity and forwarding policy still matter.

**Interpretation gate:** an `Authentication-Results:` header is evidence supplied by the receiving MTA, not self-authenticating text. A pass can authenticate a lookalike or a compromised legitimate sender, so combine these results with the §24.2 alignment/policy analysis in `references/phishing-advanced.md`, the §33 identity-verification framework in `references/people-investigation.md`, and content analysis.

### Anti-Spoofing Checks
1. Does the `From:` domain match the `Received:` origin domain?
2. Is the `Message-ID` domain consistent with the `From:` domain? (e.g., `<msgid@example.com>` from `From: user@example.com`)
3. Are the `Reply-To` and `From` addresses from the same organization?
4. Google dork the `Message-ID` to find other emails from the same thread/server
5. Check if the `From:` display name is impersonating a real brand (e.g., `"Apple Support" <no-reply@apple-verify.xyz>`)
6. **Hyperlink display-text vs href mismatch (message body):** regex-extract every anchor (`<a href="URL">text</a>`); compare the visible text URL with the real href. A mismatch (`paypal.com` → `paypal-security.xyz`) is a direct phishing indicator. Legitimate mailers still do this for tracking — treat as evidence, not proof.
7. **Authentication-pass ≠ benign gate:** SPF/DKIM/DMARC all passing proves only that the sending infrastructure is authorized for its domain — a phish riding a legitimate ESP (SendGrid, Mailchimp, compromised newsletter account) passes everything. Authentication results alone NEVER clear a message; combine with content analysis, sender-intent assessment, and the §33 identity-verification framework in `references/people-investigation.md`.

### Email-to-Google-Account Enrichment
For a Gmail address, GHunt's `ghunt email <addr>` (open-source, mxrch/GHunt) returns the Google-account profile photo, name, and last public-activity timestamp, plus JSON sidecars (`*_calendar.json`, `*_reviews.json`) exposing review-location clusters and calendar timezones — a location-intelligence channel absent from header analysis. Feature set varies with Google scopes; verify output before promising it. Cross-reference with the username-enum workflow (§18 in `references/people-investigation.md`) — do NOT infer a username from the email local part.

### Deliverability Intelligence
- **MTA path analysis**: Which providers handled the email (Google, Microsoft, SendGrid, Mailchimp)?
- **Spam score interpretation**: `X-Spam-Status` scores are unbounded; SpamAssassin default threshold: ≥5.0 = spam
- **Bulk indicators**: `Precedence: bulk`, `List-Unsubscribe` header, `X-Mailer` matching known ESPs
- **Greylisting**: `X-Greylist` headers indicate the email was delayed by receiver's greylisting

### Tools
- **Google Admin Toolbox Messageheader**: toolbox.googleapps.com/apps/messageheader — visual hop tracer
- **MXToolbox Email Header Analyzer**: mxtoolbox.com/EmailHeaders.aspx — automated header analysis
- **Mailheader.org**: mailheader.org — automated analysis with timeline visualization
- **SpamAssassin Rules**: spamassassin.apache.org/rules — reference for spam rule interpretation
- **Multi-RBL Valli**: multirbl.valli.org — blacklist check for originating IP

### 17.6 Phone Intelligence Deep Dive

### 17.6.1 International Number Analysis

Before any lookup, normalize and classify the number:

**Normalization (mandatory first step):**
1. Strip all non-digit characters except leading +
2. If starts with 00, replace with +
3. If no country code, infer from context or skip
4. Validate length against ITU E.164 per-country plans
5. Output: `+[CC][NDC][SN]` format

**Number Classification Matrix:**

| Type | Indicators | Investigation Implications |
|---|---|---|
| Geographic/Fixed | Country code + area code + subscriber number (varies by country) | Tied to physical address, higher identity confidence |
| Mobile | Country code + mobile prefix + subscriber number | Can be ported, may indicate current region |
| VoIP | Google Voice, Skype/Skype-In, TextNow, Vonage, VoIP.ms numbers | Classify the service, then assess identity linkage only through binding and provenance under `references/people-investigation.md` §33; service type alone does not lower identity confidence |
| Toll-Free | 800/888/877/866 (US), 0800 (BR/UK/AU), etc. | Business/organization number |
| Premium Rate | 900 (US), 0900 (UK/BR), etc. | Service numbers, rarely personal |
| Virtual/MVNO | Lebara, Lyca, Mint, Cricket, Google Fi | May indicate prepaid/anonymous |
| UAN | Universal Access Numbers, corporate hunt groups | Organization endpoint |

**Carrier Portability Analysis:**

Number portability means the current carrier may differ from the original carrier inferred by the number prefix. Portability rules by country:

| Country | Portability Since | Portability Type | Verification |
|---|---|---|---|
| Brazil | MNP since 2008 (ANATEL) | Full (mobile + fixed) | Check ANATEL or carrier lookup APIs |
| Colombia | MNP since 2021 (CRC Res. 5706) | Mobile only | Check CRC or MinTIC databases |
| Mexico | MNP since 2022 (IFT) | Full | Check IFT number portability database |
| Argentina | MNP since 2012 | Full | Check ENACOM |
| Chile | MNP since 2012 | Full | Check SUBTEL |
| Peru | MNP since 2010 | Mobile only | Check OSIPTEL |
| Spain | MNP since 2000 | Full | Check CNMC or carrier lookup |
| USA | MNP since 2003 (FCC) | Full | Check NPAC or carrier lookup APIs |
| UK | MNP since 1998 | Full | Check Ofcom |
| EU | MNP since 2003 (Directive 2002/22/EC; varies) | Full | Check national regulator |
| India | MNP since 2011 | Full | Check TRAI |

**Rule**: Always verify current carrier through a lookup API. Never assume carrier from number prefix alone — note the inferred carrier as "original carrier" and the verified carrier as "current carrier" if different.

### 17.6.2 Spam & Fraud Scoring

Aggregate spam reputation from multiple sources to assess number trustworthiness:

| Source | URL | Access Method | Data Points |
|---|---|---|---|
| TrueCaller | truecaller.com | web_scrape (may be blocked by CF) | Spam score, caller name, location |
| NumLookup | numlookup.com | web_scrape (may be blocked by CF) | Carrier, line type, spam reports |
| Tellows | tellows.net | web_scrape (may be blocked by CF) | User ratings, spam score, comments |
| Sync.me | sync.me | web_scrape | Aggregated caller ID from social media |
| SpyDialer | spydialer.com | web_scrape (US only) | Voicemail check, owner name (US) |
| CallerID test | calleridtest.com | web_scrape | CNAM lookup, carrier verification |
| ShouldIAnswer | shouldianswer.net | web_scrape | Community spam ratings |
| GetContact | getcontact.com | web_scrape | Crowdsourced contact names |

**Spam Score Aggregation:**
- Collect spam score/rating from each accessible source
- If 3+ independent sources report spam and meet `SKILL.md` §2.1/§2.3, record verdict `SPAM REPORTED` with the resulting fact confidence; independence and provenance still apply.
- If 1-2 sources report as spam → TENTATIVE, note which sources
- If 0 sources report as spam → Not flagged as spam (not the same as "safe")

**Anti-Block Strategy for Phone Lookup Sites (see §51 in `references/investigation-protocols.md`):**
- Phone lookup sites are HEAVILY protected by Cloudflare and anti-bot systems
- If web_scrape returns 403/CAPTCHA, immediately rotate to:
  1. Google dork: `"PHONE_NUMBER" site:truecaller.com OR site:numlookup.com OR site:tellows.net` — record snippet content only as unverified leads under §44; verify through an authorized source read before asserting caller data
  2. Google dork: `"+CCNDCSN" spam OR scam OR fraud` — find forum/social media complaints
  3. Archived copies: archive.today and Wayback Machine for previously scraped results (§51.6)
  4. Alternative: use `web_search` with `"PHONE_NUMBER"` in quotes — search engines index caller ID data
  5. Country-specific forums: search for number in local complaint/scam reporting sites

### 17.6.3 Phone-to-Social-Media Correlation

When a phone number is known, attempt to discover associated social media accounts (investigative mode only — never for harassment):

**WhatsApp Discovery:**
- Format: `https://wa.me/+CCSN` — a registered number shows a chat invite; unregistered shows an error (passive check, no message sent)
- Note: This is passive verification only — do NOT send messages
- Privacy note: WhatsApp has moved to hide profile photos from non-contacts in some regions

**Telegram Discovery:**
- Add number to phone contacts → search in Telegram contacts
- AI agents cannot perform this directly — note as "requires manual verification"
- Alternative: search Telegram public channels/groups for the phone number string

**TrueCaller Cross-Reference:**
- TrueCaller aggregates caller ID from phone contacts of its users
- Name associated = likely the name the phone owner uses socially
- Cross-reference discovered name with social media profiles
- Reliability tier: T5 (aggregator) — always corroborate with higher-tier source

**Facebook Discovery:**
- Facebook allows account discovery by phone number (if privacy settings allow)
- Search: `"PHONE_NUMBER" site:facebook.com` or `site:m.facebook.com`
- Extract any profile links from search results

**OSINT Industries:**
- `osint.industries` — phone number lookup with linked social accounts
- Freemium tier available; may provide Telegram, Instagram, VK associations

### 17.6.4 Country-Specific Phone Intelligence

**Brazil (ANATEL):**
- Number format: +55 (11) 9XXXX-XXXX (mobile) or +55 (51) 3XXX-XXXX (fixed)
- DDD codes: 11=São Paulo, 21=Rio de Janeiro, 31=BH, 51=Porto Alegre, 61=Brasília, 71=Salvador, etc.
- Mobile identification: 9th digit = 9 for mobile (rollout began 2012, completed 2016)
- VoIP detection: Numbers with non-geographic prefixes or hosted by VoIP providers
- Sources: telefonecompleto.com.br (may be blocked), ANATEL numbering plan
- Carrier inference by prefix: Oi (31, 31xx), Claro (21, 21xx), TIM (41), Vivo (15, 15xx), etc.

**WARNING:** Since MNP (Mobile Number Portability) has been active since 2008 in Brazil, carrier inference from DDD prefix is UNRELIABLE. Use the DDD-to-region mapping only for geographic inference, NOT for carrier identification. Always verify carrier through a lookup API (Section 17.6.1 normalization → carrier lookup).

- Reverse lookup alternatives when BR sites are blocked: Google dorks in Portuguese, TrueCaller, NumLookup

**Colombia (CRC/MinTIC):**
- Number format: +57 (60X) XXX XXXX (fixed) or +57 3XX XXX XXXX (mobile)
- Prefixes are geographic, NOT carrier indicators (do not use prefix→carrier maps; MNP makes them wrong)
- MNP active since 2021 — carrier from prefix is NOT reliable
- Sources: pagesblancas.com.co

**Mexico (IFT):**
- Number format: +52 + 10 digits for all numbers (the '1' mobile prefix was eliminated in 2019)
- LADA codes: 55=CDMX, 33=Guadalajara, 81=Monterrey, etc.
- Mobile: 10 digits total
- Sources: guia.com.mx, paginasamarillas.com.mx

**Argentina (ENACOM):**
- Number format: +54 (XX) XXXX-XXXX (fixed) or +54 9 11 XXXX-XXXX (mobile)
- Mobile: National format includes 9 prefix before area code
- Sources: paginasamarillas.com.ar

**Spain (CNMC):**
- Number format: +34 XXX XXX XXX (9 digits, no area code separation)
- Mobile prefixes: 6XX, 7XX (historically 6XX=mobile, 7XX=recent allocations)
- Fixed prefixes: 9XX (geographic)
- Sources: paginasblancas.es

### 17.6.5 Phone Investigation Anti-Hallucination Rules

These rules supplement Section 40.2 (Anti-Hallucination Protocol) specifically for phone investigations:

1. **NEVER fabricate a carrier name.** If the carrier lookup site is blocked and no data is available, report "carrier: unknown" — do NOT infer carrier from number prefix and present it as verified.
2. **NEVER claim owner identity from blocked sites.** If TrueCaller/Tellows are blocked by Cloudflare, do NOT report any name associated with the number. Report "owner name: no accessible sources" instead.
3. **Region ≠ current location.** Area code/region indicates ORIGINAL assignment, not where the person currently lives. Always report as "number region" not "owner location."
4. **VoIP numbers ≠ anonymity confirmation.** A VoIP number is a signal that the owner may be privacy-conscious, but does not confirm anonymity or malicious intent.
5. **Zero results is a valid finding.** If ALL phone lookup sources are blocked and no data is found via search engines, report "No accessible data found for this number" with a list of sources attempted.

### 17.6.6 Number Recycling & Port-Out Integrity

Phone numbers are LOANED, not owned. Carriers recycle dormant numbers (typically 30–90 days after deactivation) — a number that belonged to the target last year may identify a stranger today.

**False-positive rule (MANDATORY):** a phone number alone NEVER establishes person-identity at FIRM or above. Require at least one of:
- **Registration-age signal**: the number is provably tied to the person's platform account created BEFORE the last suspected recycle window (e.g., WhatsApp profile with years-old photo/bio matching the target, still active).
- **Billing-grade signal**: current-carrier HLR/MNP lookup matches the carrier the person is documented to use, with no recent port event.
- **Two-channel convergence**: number + an independent identifier (email or platform) confirmed on the SAME account.

**Detection signals for recycling / port-out:**
- Prepaid vs postpaid flags and line status (active/suspended) via carrier lookup APIs.
- Port history: number currently on carrier B but originally allocated to carrier A without a documented MNP event by the person → recycle or port-out red flag.
- Behavioral: sudden break in the person's platform activity tied to the number (SIM-swap victims lose SMS-2FA accounts) — treat a swap as a compromise indicator for accounts secured by that number, not as a change of owner.

**OPSEC corollary (investigator accounts):** numbers used for investigator accounts follow the same identity-integrity rules — a recycled number inherits a stranger's identity graph (past breach entries, service registrations). Use only platform-compliant, separately authorized access; never claim a deceptive identity. Prefer providers that guarantee fresh allocation, and rotate before dormancy-triggered recycling.

### 17.7 Email Intelligence Deep Dive

### 17.7.1 Alias & Disposable Email Detection

Before investigating an email, check if it uses an alias/disposable service:

| Service | Pattern | Implication |
|---|---|---|
| SimpleLogin | `user@{slug}.simplelogin.com` (.io/.fr also), aleeas.com, 8shield.net, silomails.com, or custom domain | ProtonMail-owned alias service; real email hidden |
| AnonAddy | `user@anonaddy.me`, `user@anonaddy.com`, `user@addymail.com`, or custom domain | Alias service (now addy.io); real email hidden |
| DuckDuckGo Email | `user@duck.com` | Privacy email; may forward to real address |
| ProtonMail | `user@protonmail.com` or `user@pm.me` | Encrypted email; logging and disclosure depend on the service tier, account settings and applicable legal process — do not infer “no IP logs” from the product name |
| Tutanota | `user@tuta.io` or `user@tutanota.com` | Encrypted email; do not claim IP addresses are never logged — current retention and disclosure policy are account/plan/jurisdiction dependent |
| Guerrilla Mail | `*@sharklasers.com` or `@guerrillamail.*` | Temporary/disposable; may be legitimate for privacy, testing or one-time contact |
| Temp Mail | Various disposable domains (10minutemail, tempmail, etc.) | Disposable; context-dependent weak signal, not proof of fraud |
| HideMyEmail (Apple) | `random_string@icloud.com` | Apple privacy relay; real email hidden |
| Firefox Relay | `random_string@mozmail.com` | Mozilla relay; real email hidden |
| Outlook Aliases | `user@outlook.com` (same inbox, different address) | Legitimate multi-identity usage |

**Detection workflow:**
1. Extract domain from email address
2. Check against known alias/disposable service list (maintain a running list in `references/wordlists.md`)
3. If alias detected → report "email uses alias service [name]" and attempt to discover the real email through:
   - Search the alias string itself in web_search (sometimes people share their aliases publicly)
   - Check if the alias appears in breach data (Holehe, Epieos, HudsonRock)
4. If disposable email detected → record it as a context-dependent weak signal and seek independent evidence. Alias or disposable service use alone never proves fraud and never automatically downgrades identity confidence; apply the canonical identity gate in `references/people-investigation.md` §33.

### 17.7.2 Email-to-Platform Account Discovery

Systematic platform checking for accounts associated with an email address:

**Phase 1: Automated breach/account check (no login required)**
| Platform/Tool | Method | What It Reveals |
|---|---|---|
| Holehe | `pip install holehe` CLI | Accounts linked to email across 30+ services |
| Epieos | epieos.com web_scrape | Reverse email lookup: social media, breach data |
| OSINT Industries | osint.industries web_scrape | Email → linked accounts, social profiles |
| HudsonRock Cavalier | API: `cavalier.hudsonrock.com` | Infostealer logs containing email |
| HIBP | `haveibeenpwned.com` API | Breach list where email appeared |

**Phase 2: Manual platform verification (via web_scrape on public pages)**

| Platform | Check Method | What To Look For |
|---|---|---|
| GitHub | `site:github.com "email@example.com"` | Commits, profile, gists |
| GitLab | `site:gitlab.com "email@example.com"` | Commits, profile |
| LinkedIn | `site:linkedin.com/in/ "email@example.com"` | Public profile contact info |
| Twitter/X | `site:x.com "email@example.com"` | Tweets, profile mentions |
| Facebook | `site:facebook.com "email@example.com"` | Public posts, profile |
| Reddit | `site:reddit.com "email@example.com"` | Posts, comments |
| Stack Overflow | `site:stackoverflow.com/users "email@example.com"` | User profile |
| Instagram | `site:instagram.com "email@example.com"` | Mentions in posts/comments |
| Gravatar | `gravatar.com/{md5(email)}` | Profile photo, linked services |
| About.me | `site:about.me "email@example.com"` | Personal page |
| WordPress | `site:wordpress.com "email@example.com"` | Blog, comments |
| Keybase | `keybase.io/{username}` (usernames only) | Encrypted identity proofs |

**Phase 3: Workspace/enterprise discovery**
| Platform | Check Method | What To Look For |
|---|---|---|
| Slack | `site:slack.com "email@example.com"` | Workspace membership |
| Discord | Google search for email string | Server memberships, messages |
| Zoom | `site:zoom.us "email@example.com"` | Webinar registrations, public recordings |
| Microsoft 365 | OIDC metadata discovery (Section 9) | Tenant association |

### 17.7.3 Email Breach Timeline Reconstruction

When an email appears in breach data, reconstruct a timeline:

1. **Collect all breach entries** from HIBP, HudsonRock, DeHashed (if available)
2. **Sort by breach date** (not report date)
3. **For each breach, extract:**
   - Breach name and date
   - Data types exposed (email, password, IP, address, phone, etc.)
   - Breach domain/website
   - Password hash type (if passwords exposed)
4. **Timeline analysis:**
   - First breach appearance → approximate account creation date (earliest known use)
   - Service type progression → infer user behavior patterns (gaming → professional → social)
   - Geographic indicators → cross-reference with known locations
   - Password reuse patterns → security posture assessment
5. **Confidence notes:**
   - Breach data confirms the email was REGISTERED at a service — it does not confirm the email is currently active
   - Some breaches include outdated or changed passwords
   - Breach data from T6 sources (anonymous/UGC paste sites) requires independent corroboration

### 17.7.4 Email Header Forensic Dorks

When analyzing email headers (see Section 17.5), use these specific dorks to trace origin:

| Dork | Purpose |
|---|---|
| `"Message-ID: <*@DOMAIN>"` | Find other emails from same mail server |
| `"X-Originating-IP: IP_ADDRESS"` | Check if IP appears in other contexts |
| `"Received: from MAILSERVER"` | Identify mail server reputation and other users |
| `site:virustotal.com "DOMAIN"` | Domain reputation from email headers |
| `site:mxtoolbox.com DOMAIN` | MX record and mail server analysis |
| `"Return-Path: *@DOMAIN"` | Identify bounce/forged return paths |
| `inurl:"/mail" "DOMAIN" intitle:"login"` | Find webmail interface for domain |

### 17.7.5 Email Anti-Hallucination Rules

Supplementing Section 40.2 for email investigations:

1. **NEVER fabricate a breach.** Only report breaches confirmed by API response or verified scrape data. "Email might be in breaches" is not a valid finding.
2. **Email found ≠ person confirmed.** An email appearing in a breach or on a profile does not confirm the owner's identity unless corroborated.
3. **Disposable email is a context-dependent weak signal.** Record the service explicitly, but never treat it as proof of fraud or as an automatic identity-confidence downgrade. Seek independent evidence and apply the canonical identity gate in `references/people-investigation.md` §33.
4. **Gravatar ≠ identity.** A Gravatar profile linked to an email confirms someone created a profile, not who they are. Treat as T3/T4 source.
5. **Breach password = historical, not current.** Never present a breach password as the user's current password. Always note: "password found in [breach name] breach dated [date] — may no longer be in use."
