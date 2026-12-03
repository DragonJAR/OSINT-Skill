# Cryptocurrency, Threat Actor, and Dark Web Investigation

## 21. Cryptocurrency Investigation

### Transaction Analysis
- Multi-chain coverage: Bitcoin, Ethereum, BSC, Solana, Tron, Polygon, Avalanche, etc.
- Wallet flow tracking, address clustering, large transfer monitoring
- Tools: Cielo, TRM, Arkham, MetaSleuth, Chainalysis Horizon, Elliptic Lens
- **Nansen** (nansen.ai) — multi-chain analytics, Solana analysis, wallet labeling, smart money tracking (paid)
- **Dune Analytics** (dune.com) — SQL-based blockchain data queries across chains, custom dashboards (freemium)
- **Solscan** (solscan.io) — Solana blockchain explorer, transaction analysis, token tracking (free)
- **Intelligence on Chain** (osint.intelligenceonchain.com) — blockchain OSINT toolkit

### 21.9 Free Wallet-Clustering Stack (no API key)

| Source | Endpoint / use | Returns |
|---|---|---|
| OXT.me | transaction-graph visualization | cluster expansion, peel-chain rendering, counterparty labeling |
| Blockstream.info | `blockstream.info/api/address/<addr>` and `/rawaddr/<addr>` | keyless JSON: balance, txs, confirmed/utxo — automation-friendly |
| blockchain.info | `blockchain.info/rawaddr/<addr>` | keyless raw address data (rate-limited) |
| mempool.space | `mempool.space/api/address/<addr>` | keyless; fee-rate + mempool context; good for peel-chain following |

**Clustering heuristics (candidate links, not proof of a single entity):**

1. **Common-input-ownership:** a transaction spending several inputs is consistent with common control, so analysts often join those addresses into a candidate cluster. It is a heuristic, not identity proof: collaborative transactions, custodial/batch services and privacy protocols can combine inputs from different owners. Record the assumption and seek independent ownership evidence.
2. **Consolidation candidates:** several payments converging into one address can indicate coordinated consolidation, but the recipient may be an exchange, custodian or payout service. Input count does **not** establish N victims or a lower bound; deduplicate addresses and corroborate victim count with case-specific records.
3. **Peel-chain candidates:** a sequence spending to fresh addresses with a likely change output can suggest a peel chain. Change is not always the smaller output — fees, wallet coin selection and payment sizes vary — so reconstruct prior change ownership and transaction semantics instead of mechanically following the largest output. Round amounts are compatible with structured payments, not proof of deliberate peeling.
4. **Named destinations:** exchange hot wallets and CoinJoin services are useful pivots, but a deposit address does not by itself identify the account holder, and CoinJoin participation does not prove laundering intent. Wasabi/Samourai participation, ChipMixer history and exchange deposits are behavioral signals requiring separate attribution and intent evidence.

**Signals versus intent:** transaction structure, clustering and service usage describe observable behavior. Do not promote them to an intent claim such as “deliberate laundering” without independent communications, case records or other evidence of purpose; state the inference and its alternatives explicitly.

**Address-format quick decode (syntax hint only, not validation):** prefix/length recognition does not verify Base58Check, Bech32/Bech32m or a network-specific address checksum. Use a chain-aware validator and, for spendability, an explorer/node; a correctly shaped string can still be invalid.

| Prefix/format | Asset | Note |
|---|---|---|
| `1…` (base58) | Bitcoin P2PKH | legacy |
| `3…` (base58) | Bitcoin P2SH | script/multisig — exchange withdrawals common |
| `bc1…` (bech32) | Bitcoin SegWit | modern |
| `0x` + 40 hex | EVM (ETH/BSC/Polygon…) | account model, no UTXO |
| `4…`/`8…`, 95 chars | Monero | near-untraceable by design — do not promise tracing |

**Sanctions gate:** before reporting any wallet attribution, screen the traced addresses against the OFAC SDN digital-currency-entities list (sanctionssearch.ofac.treas.gov). Reporting an attribution that implicates a sanctioned entity without screening is a legal-exposure error; a false match is a defamation error. Screen, then qualify.

### 21.10 Fiat Payment Rails (IBAN as first-class selector)

Bank-transfer OSINT when no crypto is involved:

- **IBAN mod-97 checksum** (ISO 13616) is computable offline: an IBAN failing mod-97 is fabricated — a strong, free disproof for scam-payment claims.
- **Jurisdiction mismatch:** payer country (IBAN country code) ≠ claimed business jurisdiction = mule-account pattern or shell flow; combine with §22.3 country registries to check company existence on both ends.
- **EMI bank codes:** the bank code segment identifies Electronic Money Institutions (Wise, Revolut, Paysera class) — non-bank rails with lighter KYC; a business demanding EMI-only payment is a risk signal.
- **Non-IBAN rails:** Vietnam (account number + bank code required), much of Southeast Asia (local rails) — request the bank SWIFT/BIC as the durable pivot there.
- BIC/SWIFT lookup via official ISO 9362 registries or bank swift-code directories cross-checks the institution before you name it in a report.

### Layer 2 / Rollup Analysis
- Coverage: zkSync Era, Polygon zkEVM, Arbitrum, Optimism, StarkNet, Base, Blast, Scroll
- Privacy protocols: Aztec, Railgun, Privacy Pools
- L1 bridge events -> L2 explorers -> timing + clustering analysis

### DeFi Protocol Analysis
- DEX aggregator routing tracing (Uniswap, 1inch, Curve)
- Flash loan pattern identification
- Liquidity pool analysis
- Stablecoin flow tracking (USDT, USDC, DAI)

### Mixer/Tumbler Tracing
- Timing analysis between input and output transactions
- Cluster-based de-anonymization
- Cross-chain bridge analysis (LayerZero, Wormhole, Stargate)

### NFT Analysis
- Ownership history, metadata verification
- Wash-trading detection (repeated sales between linked wallets)
- Connected wallet mapping

### Exchange Profiling
- KYC/AML compliance indicators
- Hot wallet <-> cold wallet patterns
- Withdrawal/deposit flow patterns

### Cautions
- Bridge mint/burn semantics (not 1:1)
- MEV/aggregator false trails
- L2 finality (7-day optimistic challenge period)
- Cross-label sanity: TRM, Chainalysis, Arkham can disagree
- **Solana-specific**: Program-derived addresses (PDAs) complicate wallet tracking; use Solscan + Nansen for Solana investigations
- **TRON-specific**: TRON wallet drainer-as-a-service (DaaS) patterns — investigate drainer infrastructure via transaction clustering

---

## 22. Threat Actor Investigation

### 22.1 Workflow
1. **Scoping** - Define investigation boundaries and questions
2. **Indicator harvesting** - Collect IOCs (domains, IPs, hashes, JA4+, user-agents)
3. **Infrastructure mapping** - IP->ASN, CT logs, URLScan, passive DNS over time
4. **Artifact profiling** - PE/ELF metadata (PDB paths, compile timestamps, Rich headers, code-signing), SSDEEP/TLSH clustering, YARA matching
5. **Social/procurement pivots** - Developer handles, code snippets, academic theses, job posts, procurement records
6. **TTP mapping** - Map to MITRE ATT&CK with source citations
7. **Falsification + reporting** - Assess confidence, document gaps, produce narrative

### 22.2 Attribution Discipline
- Separate capability from intent and sponsorship
- Rule of three for linkage
- Prefer durable pivots (registrar accounts, code-signing certs, build path idioms)
- Mark uncertainty levels explicitly

**Vendor alias crosswalk (for reading third-party reporting):** each vendor names actors by threat-nature suffixes — BEAR → Russia (APT28 = Fancy Bear), PANDA → China (APT41 = Double Dragon/Wicked Panda), KITTEN → Iran, CHOLLIMA/SPIDER → DPRK/financial crime. Cross-vendor reconciliation is error-prone: shared malware or shared hosting does NOT prove shared operator; alias conflation is one of the most common errors in secondary reporting. Attribution is probabilistic — always carry a confidence qualifier (Low/Med/High), never present vendor codenames as ground truth, and prefer vendor-neutral tracking ids in your own records. Re-check IOC-centric profiles before reuse: actor infrastructure rotates; a profile built on IPs is stale on arrival.

### 22.3 Country-Specific Pivots

**Russia:**
- Corporate: EGRUL/EGRIP, Rusprofile, Kontur.Focus, zakupki.gov.ru, hh.ru
- Infrastructure: RU WHOIS (whois.tcinet.ru), Telegram channels
- Media: VKontakte, Odnoklassniki, Rutube; Russian + transliteration search

**China:**
- Corporate: gsxt.gov.cn, Tianyancha, Qichacha, ICP filings (beian.miit.gov.cn) -> USCC linkage
- Infrastructure: CNNIC WHOIS, domestic clouds (Aliyun, Tencent, Huawei)
- Media: Weibo, WeChat (weixin.sogou.com), Zhihu, Bilibili, Douyin; Chinese + Pinyin

**Iran:**
- Domain registration: nic.ir WHOIS
- Infrastructure: Iranian ASNs, domestic hosting providers
- Social: Telegram channels, Instagram (widely used despite blocking)
- Language: Persian (Farsi) search queries

**DPRK:**
- Infrastructure: Known DPRK ASNs, Chinese-hosted front companies
- Indicators: Lazarus Group patterns, cryptocurrency laundering chains
- Attribution: Code-signing cert reuse, build environment artifacts, time-zone analysis

**Brazil:**
- Corporate: ReceitaWS, CNPJ lookup, Junta Comercial
- Domain: Registro.br WHOIS
- Social: Instagram, WhatsApp (linked numbers), Facebook groups, LinkedIn Brazil
- Language: Portuguese search queries
- Government: Portal da Transparência, Receita Federal

**India:**
- Corporate: MCA (Ministry of Corporate Affairs), GST lookup
- Domain: INRegistry WHOIS
- Infrastructure: Indian ASNs, domestic cloud providers
- Social: LinkedIn, Twitter/X, Telegram channels

**Colombia:**
- Corporate: RUES (registro único empresarial), Cámara de Comercio, DIAN (tax authority)
- Identity: Registraduría Nacional (civil registry), Procuraduría, Contraloría
- Government: datos.gov.co, CongresoyLey, RAMB (registro mercantil)
- Media: `El Tiempo` archives, Portafolio archives, Semana, RCN/Caracol archives <!-- language-fixture -->
- Social: LinkedIn Colombia dorks (`site:co.linkedin.com`), Facebook groups, Instagram
- Directories: Pagesblancas, Páginas Amarillas
- Language: Spanish search queries; common name collisions require extra verification (see Section 18.6)

**Mexico:**
- Corporate: Registro Público de Comercio (RPC), SAT (tax authority)
- Identity: INE (Instituto Nacional Electoral), REPUVE (vehicle registry)
- Government: INFOMEX (transparencia/FOIA requests), datos.gob.mx
- Directories: guia.com.mx, Páginas Amarillas
- Social: LinkedIn Mexico, Facebook groups, X/Twitter
- Language: Spanish; account for common surnames (Hernández, García, López, Martínez)

**Argentina:**
- Corporate: AFIP (tax authority), IGJ (Inspección General de Justicia)
- Identity: RENAPER (national registry of persons), INADI
- Government: Buenos Aires Ciudad Data, IGJ (Inspección General de Justicia) / Registro Nacional de Sociedades
- Directories: Páginas Amarillas Argentina
- Social: LinkedIn Argentina, Facebook, Instagram, Twitter/X
- Language: Spanish; note DNI-based lookups where available

**Chile:**
- Corporate: SII (Servicio de Impuestos Internos)
- Identity: Registro Civil, SUNAT/RUC (tax/business registry)
- Government: Mercado Público (government procurement), datos.gob.cl
- Social: LinkedIn Chile, Facebook groups
- Language: Spanish; RUT-based lookups where applicable

**Peru:**
- Corporate: SUNAT/RUC (tax authority), SUNARP (public registry)
- Identity: RENIEC (national registry)
- Government: datosabiertos.gob.pe, portal de transparencia
- Social: LinkedIn Peru, Facebook groups
- Language: Spanish; DNI-based lookups where available

**Panama:**
- Corporate: Registro Público de Panamá (registropublico.gob.pa), Microjuris, Superintendencia de Bancos
- Identity: Tribunal Electoral (cedula lookup), Registro Civil
- Government: datosabiertos.gob.pa, MINSALUD, SAT (tax authority), CNP (contratación pública)
- Directories: Dato Capital (datocapital.com.pa), Panadata (panadata.net), Cybo Panama, Kompass Panama
- Media: `La Prensa`, TVN, Telemetro, `La Estrella` <!-- language-fixture -->
- Social: LinkedIn Panama dorks (`site:pa.linkedin.com`), Facebook groups, Instagram
- Language: Spanish; common name collisions require extra verification (see Section 18.6)

**Spain (EU):**
- Corporate: INE (National Statistics Institute), BOE (Official State Gazette), Registro Civil- Professional: Índice de Economistas, Colegios Profesionales (engineers, lawyers, doctors, architects)
- Identity: Páginas Blancas, Listín Telefónico
- Government: datos.gob.es, BOE search, AEAT (tax authority)
- Social: LinkedIn Spain dorks, X/Twitter, Instagram
- Language: Spanish; DNI-based lookups; GDPR limits on personal data publication

**General LATAM Resources:**
- Population data: CELADE (CEPAL), ECLAC databases
- Cross-border: OAS records, LANIC (Latin American Network Information Center)
- Archives: Latin American Digital Archives, Biblioteca Digital Hispánica
- Academic: Redalyc, SciELO, Dialnet (see Section 34 for academic search)
- Dorking tip: Combine Spanish/Portuguese terms with English for broader coverage

---

### 22.4 Asia-Pacific Country Pivots

Extending the country-specific pivot methodology for OSINT in the Asia-Pacific region.

### Japan
- **Corporate**: Houjin-Bangou (houjin-bangou.nta.go.jp — corporate number lookup), Tokyo Shoko Research (tsr-net.co.jp), Teikoku Databank (tdb.co.jp)
- **Domain**: JPRS WHOIS (whois.jprs.jp), .jp RDAP (rdap.jprs.jp)
- **Infrastructure**: JP ASNs (AS2516 KDDI, AS4713 NTT Communications, AS2907 SINET, AS7680 SOFTBANK), domestic cloud (Fujitsu Cloud, NTT Cloud, IIJ, Sakura Internet (IIJ))
- **Social**: X/Twitter (highest penetration in Japan — 45M+ users), LINE (line.me), note.com (blog platform), Wantedly (wantedly.com — job platform with profiles), Qiita (qiita.com — developer community), Zenn (zenn.dev — developer articles)
- **Search**: Japanese + Romaji queries; character set: Kanji, Hiragana, Katakana, alphanumeric
- **Academic**: CiNii (cinii.ac.jp — academic articles), J-STAGE (jstage.jst.go.jp — scientific publications), J-GLOBAL (jglobal.jst.go.jp), KAKEN (kaken.nii.ac.jp — research projects)

### South Korea
- **Corporate**: Hometax (hometax.go.kr — tax verification), DART (dart.fss.or.kr — financial disclosures), CRE (crossre.net — corporate registry)
- **Domain**: KRNIC WHOIS (whois.kr), .kr RDAP
- **Infrastructure**: KR ASNs (AS3786 LG DACOM, AS4766 Korea Telecom, AS9318 SK Broadband), domestic cloud (Naver Cloud, Kakao iCloud, NHN Cloud)
- **Social**: Naver (naver.com — #1 portal + blog + cafe), KakaoTalk (messaging, 47M users), Daum Cafe (cafe.daum.net), JobKorea (jobkorea.co.kr), Blind (teamblind.com — anonymous workplace reviews)
- **Search**: Korean Hangul queries; Naver > Google for Korean-language content
- **Academic**: DBpia (dbpia.co.kr), RISS (riss.kr), KISTI (kisti.re.kr), NTIS (ntis.go.kr — national R&D projects)

### Australia
- **Corporate**: ASIC (asic.gov.au — company registration), ABN Lookup (abr.business.gov.au), ACNC (acnc.gov.au — charity register), ASX announcements (asx.com.au)
- **Domain**: auDA WHOIS (whois.auda.org.au), .au RDAP
- **Infrastructure**: AU ASNs (AS1221 Telstra, AS1336 Telstra, AS7474 Singtel Optus, AS4826 Vocus)
- **Social**: LinkedIn Australia, X/Twitter, Facebook, Gumtree (classifieds — linked to phone numbers)
- **Government**: data.gov.au (open data), AusTender (tenders.gov.au — procurement), AFP news (afp.gov.au)
- **Academic**: Trove (trove.nla.gov.au — National Library), ResearchGate, Google Scholar

### Southeast Asia (Regional)
| Country | Company Registry | Domain WHOIS | Social Platforms | Notes |
|---|---|---|---|---|
| Indonesia | AHU (ahu.go.id — company registration), NPWP (tax) | PANDI WHOIS (pandi.or.id) | Tokopedia links, Bukalapak, Gojek profiles | 275M+ population, mobile-first |
| Philippines | SEC Philippines (sec.gov.ph), BIR (tax) | PH WHOIS (dotph) | Facebook groups (dominant platform), GCash | 115M+ population |
| Vietnam | National Business Registration (dangkykinhdoanh.gov.vn) | VNNIC WHOIS (vnnic.vn) | Zalo (messaging), Shopee links, TikTok | 100M+ population |
| Thailand | DBD (datawarehouse.dbd.go.th — company data) | THNIC WHOIS (thnic.co.th) | LINE (dominant), Pantip (forum) | 72M+ population |
| Singapore | ACRA BizFile+ (bizfile.gov.sg), UEN lookup | SGNIC WHOIS (sgnic.sg) | LinkedIn SG, Facebook, Carousell | Financial hub — strong corporate data |
| Malaysia | SSM (ssm.com.my — Companies Commission) | MYNIC WHOIS (mynic.my) | Facebook, LinkedIn MY, Mudah.my | Strong property/business registries |

**Regional OSINT tips:**
- LinkedIn country-specific dorks: `site:sg.linkedin.com`, `site:ph.linkedin.com`, `site:vn.linkedin.com`
- Facebook Marketplace is dominant for person/phone linkage in Southeast Asia
- Zalo (Vietnam) and LINE (Thailand) are critical for person investigation — account discovery by phone number
- Indonesian e-commerce profiles (Tokopedia, Shopee) often link to real phone numbers and addresses
### 22.5 MENA (Middle East & North Africa) Country Pivots

Extending the country-specific pivot methodology for OSINT across the MENA region. Many MENA corporate registries require Arabic queries; pair `site:` dorks; for Arabic-only recall use Yandex `lang:ar` (Google uses `lr=lang_ar` in Advanced Search, no `language:` operator).

### Gulf States (GCC)
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| Saudi Arabia | MC (mc.gov.sa — Ministry of Commerce), SAGIA (sagia.gov.sa) | SaudiNIC WHOIS (nic.net.sa) — Arabic WHOIS pages, CR lookup by CR number | X/Twitter (@Saudi_Users), Snapchat (dominant for personal), LinkedIn; Absher (absher.sa) for ID/phone linkage (auth-walled) | KYC is strict; public business records are rich |
| UAE | Department of Economic Development per emirate (Dubai: dedc.ae; Abu Dhabi: addcd.gov.ae) | AE Domain Registry (aeda.ae) | LinkedIn UAE, Instagram, TikTok | Strong corporate transparency |
| Qatar | Qatar Chamber of Commerce (qcci.org), Commercial Registration at MOJ | Qatar Domain Registry (registry.qa) | LinkedIn, Twitter | Smaller population, high data availability |
| Kuwait | Ministry of Commerce (moci.gov.kw), PACI (paci.gov.kw — civil IDs) | Kuwait CITRA | LinkedIn, Instagram; PACI for civil-id lookups | Civil-ID system is widely used |
| Bahrain | MOICT (moict.gov.bh) | BH Domain Registry (batelco.com.bh) | LinkedIn, Twitter | Financial hub; corporate data open |
| Oman | Ministry of Commerce (business.gov.om) | Oman TRA | LinkedIn, Twitter | Smaller market |

### Levant & Mashreq
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| Egypt | GAFI (gafi.gov.eg — Investment Free Zones Authority), Tax ID at ETA | EGYPTianNIC (nic.eg) | Facebook (dominant), X, YouTube, TikTok | Arabic + English; large population |
| Jordan | Ministry of Industry & Trade (mit.gov.jo), Companies Control Department | NIC-JO (nic.jo) | LinkedIn, Facebook, Twitter | Open corporate registry |
| Lebanon | MOET (economy.gov.lb), Commercial Register at MOJ | Lebanese Domain Registry (lbdr.org.lb) | LinkedIn, Facebook, WhatsApp (call discovery) | Banking secrecy historically; sanctions-relevant |
| Iraq | Ministry of Trade (mot.gov.iq), Iraqi Companies Registry | IQ Domain Registry (iq-domain.net) | Facebook, Telegram | Arabic; security-sensitive |
| Syria | MOET Syria (sanctions-affected); OFAC-listed entities only | Syrian domains rare; mostly under `.sy` sanctions | Facebook, WhatsApp | Most data inaccessible due to sanctions |
| Palestine / West Bank / Gaza | Limited public registries; rely on UN OCHA, B'Tselem | `.ps` registry (pnic.ps) | Facebook, X | Conflict-zone OSINT requires extra ethics review |

### Maghreb
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| Morocco | OMPIC (directinfo.ma — companies), Patent Office | ANRT (.ma registry) | Facebook, LinkedIn | French + Arabic content |
| Tunisia | Ministry of Industry, API (apinationale.tn) | Domain registry | Facebook, LinkedIn | Smaller market |
| Algeria | CNRC (cnrc.dz), Ministry of Commerce | NIC.DZ / CERIST (.dz registry) | Facebook, TikTok | Arabic + French; limited corporate data |
| Libya | Limited public registry (post-2011 disruption) | LTT (.ly registry, ltt.ly) | Facebook | Data sparse; verify with multiple sources |

### MENA Regional OSINT Tips
- Arabic dorks: use `"اسم الشركة" site:linkedin.com` AND `"Company Name" site:linkedin.com` for bilingual recall
- ID systems: Saudi Absher, Kuwait PACI, UAE ICP — all auth-walled but useful for cross-referencing
- Sanctions: many MENA jurisdictions overlap with OFAC/UN/EU sanctions lists — `OpenSanctions` (free) is the canonical starting point for PEPs and SDN matches
- Phone-number portability: most GCC countries use E.164 (`+CC NDC SN`); TrueCaller + WhatsApp/Telegram discovery are highly effective
- Religious/ethnic naming: dual-script names (Latin + Arabic) — search both scripts for entity resolution

---

### 22.6 Africa (Sub-Saharan) Country Pivots

Extending the country-specific pivot methodology for OSINT across Sub-Saharan Africa. Mobile-money platforms (M-Pesa, MTN Mobile Money, Airtel Money, Orange Money) frequently link phone numbers to real identities and are underused pivots.

### West Africa
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| Nigeria | CAC (cac.gov.ng — Corporate Affairs Commission), TIN via FIRS (firs.gov.ng) | NIRA (nira.org.ng — .ng registry) | Twitter (very active), LinkedIn, Instagram, Nairaland (forum), WhatsApp | Largest African economy; CAC is the richest corporate registry |
| Ghana | Registrar-General's Department (rgd.gov.gh), GRA (gra.gov.gh — tax IDs) | Ghana NIA (nia.gov.gh) | Facebook, LinkedIn, WhatsApp | Open corporate data |
| Senegal | API (apix.sn), Tribunal de Commerce | NIC Sénégal (nic.sn) | Facebook, Twitter | Francophone; French queries |
| Cote d'Ivoire | CEPICI (cepici.ci — business formalization), Tribunal de Commerce | CGI (.ci registry) | Facebook, WhatsApp | Francophone |
| Cameroon | Tribunal de Commerce, CamCC | ANTIC (.cm registry) | Facebook, WhatsApp | Bilingual FR/EN |
| Sierra Leone | OARG (Office of the Administrator & Registrar General) | SL Domain Registry | Facebook, WhatsApp | Post-conflict; data sparse |
| Liberia | Liberia Business Registry (lbr.gov.lr) | LNIC (.lr registry) | Facebook, WhatsApp | Limited data |
| Benin, Togo, Guinea, Mali, Burkina Faso, Niger, Mauritania | Various Francophone registries; generally weaker corporate transparency | Regional AFRINIC WHOIS | Facebook, WhatsApp, Telegram | Use French dorks |

### East Africa
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| Kenya | BRS (brs.go.ke — Business Registration Service), KRA PIN (kra.go.ke — tax) | KENIC (kenic.or.ke — .ke registry) | Twitter, LinkedIn, WhatsApp, Facebook | M-Pesa phone-to-identity linkage is very effective |
| Tanzania | BRELA (brela.go.tz — Business Registration), TRA (tax) | TzNIC (tznic.or.tz) | WhatsApp, Facebook, Twitter | Swahili + English |
| Uganda | URSB (ursb.go.ug), URA (tax) | UGANDA Online (.ug registry) | WhatsApp, Facebook, Twitter | Mobile-money driven |
| Rwanda | RDB (rdb.rw — Rwanda Development Board), RRA (tax) | RICTA (registry.ricta.org.rw) | Twitter, Facebook, WhatsApp | Strong digital infrastructure; smaller market |
| Ethiopia | Ministry of Trade (mot.gov.et), EIC (Ethiopian Investment Commission) | Ethio telecom (.et registry) | Facebook, X, Telegram | Telecom-controlled domain space; data sparse |
| South Sudan | Limited registry | Registry sparse | Facebook, WhatsApp | Data very sparse |

### Southern Africa
| Country | Company Registry | Domain / Identity | Social / Local Platforms | Notes |
|---|---|---|---|---|
| South Africa | CIPC (cipc.co.za — Companies & Intellectual Property Commission), SARS tax (sars.gov.za) | ZADNA (zadna.org.za — .za registry), AFRINIC | LinkedIn (very strong), Twitter, Facebook, WhatsApp | Richest corporate data on the continent |
| Namibia | BIPA (bipa.na), NA Domain Registry (info.na) | AFRINIC | LinkedIn, Facebook | |
| Botswana | CIPA (cipa.co.bw), BURS (tax) | BW Domain Registry | Facebook, LinkedIn, WhatsApp | |
| Zimbabwe | ZIMRA (zimra.co.zw), Deeds Office | ZISPA (.zw registry) | Facebook, WhatsApp, X | Sanctions-context; verify corporate status |
| Zambia | PACRA (pacra.org.zm), ZRA (tax) | ZISPA (.zm registry) | Facebook, WhatsApp, LinkedIn | |
| Malawi | MRA (mra.mw), Registry | Malawi ccTLD (.mw) | Facebook, WhatsApp | Smaller market |
| Mozambique | Ministry of Justice (commercial registry) | MocTLD / Reguladora .mz (registry.mz) | Facebook, WhatsApp | Portuguese queries |
| Angola | Ministry of Finance (MINFIN), commercial registry | ANGT (.ao registry) | Facebook, WhatsApp | Portuguese queries |
| Madagascar | Tribunal de Commerce, EDBM (edbm.mg) | NIC-MG (.mg registry) | Facebook, WhatsApp | French + Malagasy |

### Africa Regional OSINT Tips
- AFRINIC whois: `whois.afrinic.net` is the canonical registry for African IPs; query with `http_request` if available
- Mobile money: M-Pesa (Kenya, Tanzania, Uganda), MTN MoMo (West Africa), Orange Money (Francophone Africa), Airtel Money — phone-to-name linkages are high-signal pivots
- Language coverage: use English, French, Portuguese, Swahili dorks depending on country; many Anglophone and Lusophone African countries also have French-speaking minorities
- Forum OSINT: Nairaland (Nigeria), MyBroadband (South Africa), camer.be (Cameroon) — high-signal local forums
- Sanctions: many African jurisdictions overlap with OFAC/UN sanctions (Zimbabwe, DRC, CAR, Sudan, South Sudan) — pair with `OpenSanctions`
- Subdomain/infra: AFRINIC delegated stats (`https://ftp.afrinic.net/pub/stats/afrinic/delegated-afrinic-extended-latest`) is a useful bulk source for IP-range mapping



---

## 23. Dark Web Investigation

### Ransomware Leak-Site Intelligence (no Tor required)

Free structured feeds of ransomware-victim posts — every group, every victim, dates included, zero .onion exposure:

| Feed | URL | Format |
|---|---|---|
| Ransomwatch | `raw.githubusercontent.com/joshhighet/ransomwatch/main/posts.json` + `groups.json` | JSON: group, victim title, `discovered` date |
| RansomLook | ransomlook.io | API + UI, group/victim tracking |
| DarkFeed | darkfeed.io | leak-site monitoring (registration) |

**Trend pivots:** a group's `first_seen` = earliest victim post; average victims/month over a 90-day lookback detects acceleration; sector/country risk = victim-share percentage with bands (critical >15%, high >8%, medium >3%). Cross-correlate victim lists with your target's sector before claiming targeting.

### Stealer-Log Attribution (family fingerprinting)

Stealer families have distinguishable log structures — identify the family before attributing:

| Family | Log structure markers |
|---|---|
| StealC | flat file layout, no per-app folders |
| Vidar | per-app subfolders + `information.txt` + screenshots |
| RedLine | `Logins`, `Autofill`, `Cookies` trio, system-info block |
| Lumma | `.txt` exports grouped by browser, C2-tagged filenames |

**Actor's-own-machine angle:** stealer logs frequently contain credentials of the CRIMINAL's own machine (they get stolen too) — a leak-set may include the operator's accounts, not just victims'. Distinguish victim vs operator artifacts before reporting "X's credentials leaked" (the §57.4 fabricated-claim gate in `references/investigation-protocols.md` applies). Never open stealer binaries; analyze exported text logs only.

### Tor Hidden Services
- .onion service discovery: Ahmia, DuckDuckGo .onion, The Hidden Wiki, Torch
- Onion service metadata: descriptor parsing, introduction points, rendezvous points
- Market monitoring (for threat intel only): AlphaBay successors, darknet forums

### Dark Web Forums and Marketplaces
- Forum monitoring: Dread, Exploit.in, XSS.is, BreachForums successors
- Credential marketplace tracking: price monitoring, vendor analysis
- Malware/C2 marketplace: sample tracking, variant analysis

### Techniques
- Always use Tor for access (never clearnet)
- Maintain separate Tor circuit for each investigation
- Archive content immediately (services disappear frequently)
- Cross-reference with clearnet data for attribution
- Monitor for mentions of target organization

**Keyword-variant watchlist (obfuscation-proof monitoring):** monitor all three common written forms of the target — `company.com`, `@company.com`, `company[dot]com` — plus internal codenames/product names. Search public GitHub/Gist dorks (§7 in `references/recon-pipeline.md`) and authorized stealer-log vendors for clearnet corroboration.

**Leak-claim verification gate:** ransomware groups and forum posters fabricate breach claims for extortion or reputation. A claim is a LEAD until verified: does the claimed data match known reality (employee counts, client names, schema plausibility)? Do sample records check out against independent verification? Claim frequency in a group's feed is marketing pressure, not evidence. Severity-triage verified leaks: P1 named executives/credentials live now, P2 corporate data, P3 stale/low-value. Timestamped evidence first — dark-web content vanishes; archive before analysis.

### Telegram/Dark Web Crossover
- Public channel analytics (TGStat, Telemetr, Combot)
- Telegram export via Desktop with metadata preservation
- Message ID/timestamp/media hash preservation for evidence
- WeChat: Sogou Weixin search, __biz ID tracking, article archiving

### Telegram Advanced OSINT (Beyond Basic Channel Search)
- **Telepathy** (Bellingcat Toolkit) — versatile Telegram toolkit: chat archiving, memberlist gathering, user location lookup, top poster analysis, message search, media extraction
- **The-Osint-Toolbox/Telegram-OSINT** (GitHub) — in-depth repo of Telegram OSINT tools, techniques, tradecraft
- **UserSearch Telegram Guide** — member lookup, message search, historic pictures, graphing, AI summaries
- **OSINT Industries Telegram Guide** — techniques for finding phone numbers, emails, user details linked to Telegram
- **Telegram OSINT Bots**: automated search, profiling, and channel analysis (see the Telegram OSINT index at intel471.com and the bellingcat.com toolkit for current bot lists)
- **AI-powered Telegram surveillance**: real-time keyword monitoring, sentiment analysis, threat detection (IJETRM research)

### Telegram OSINT Toolkit (6 Featured; see linked resources for community-maintained lists)
- **TeleTracker** (GitHub) — Python scripts for investigating Telegram channels
- **Telethon** (github.com/LonamiWebs/Telethon) — Python library for Telegram API: automate monitoring, scraping, channel analysis
- **TG Collector** (GitHub) — Telegram data collection tool for mass channel monitoring
- **Sherlock Bot** — username search across platforms via Telegram
- **Leak OSINT Bot** — leak intelligence via Telegram bot interface
- **God's Eye** — threat actor tracking via Telegram bot

### Telegram Investigation Methodology
1. **Channel discovery**: Search by name, username, phone number via OSINT Industries
2. **Member enumeration**: Telepathy chat archiving + memberlist gathering
3. **Message analysis**: Search historic messages, media extraction, top poster analysis
4. **Cross-platform correlation**: Link Telegram accounts to other social media via phone/username
5. **AI-powered monitoring**: Real-time keyword monitoring, sentiment analysis, threat detection
6. **Evidence preservation**: Telegram Desktop export with metadata, message ID/timestamp/media hash preservation

---

## 23.5 Discord Deep OSINT

Discord is the #1 communication platform for gaming, crypto, developer communities, and threat actors. Investigation methodology on par with Telegram OSINT (Section 23).

### Discovery Methods
- **Discord User ID resolution** → user profile lookup via discord.id or discords.com (current path varies)
- **DiscordMe directory**: discord.me — public server/user listings with categories
- **Discord.bio**: discord.bio — user profiles with connected accounts and bio
- **Top.gg**: top.gg/servers — server discovery with analytics, bot listings, reviews
- **Disboard**: disboard.org — server listing with tags, reviews, and bump analytics
- **FatesList**: fateslist.xyz — Discord server directory with analytics (verify current domain)
- **Google dork**: `site:discord.com "[username]"` OR `site:discord.gg "[server name]"`

### Server Intelligence
- **Open invite analysis**: Open invite URLs reveal member count, online count, channel names, server description, and boost level
- **Bot enumeration**: MEE6, Carl-bot, Dyno, Moderation bots → indicates server activity level and moderation features
- **Channel structure**: #general, #announcements, #rules, #memes → organizational patterns and community focus
- **Nitro status**: Server has Level 2-3 boosts → indicates financial investment and active community
- **Partnered/Voice Connected**: Discord Partner badge or verified developer badge → signals legitimacy

### User Investigation
- **Snowflake ID → creation date**: Discord IDs are timestamps; extract creation date with standard snowflake decode (discord_id / 4194304 + 1420070400000)
- **Connected accounts**: Spotify, GitHub, Steam, Xbox, PlayStation, Reddit, Twitter/X, TikTok, YouTube — visible on profile
- **Nitro status**: Indicates payment info and account investment level
- **Avatar/decoration analysis**: Profile pictures, banner images, avatar decorations (collectible items)
- **Activity status**: Playing [game], listening to [Spotify], custom status → behavioral patterns
- **About me / notes**: Bio text may contain links to other social profiles, personal websites
- **Discriminator analysis**: Legacy #0001-#9999 discriminators (now system-generated) — useful for distinguishing users with same name

### Evidence Preservation
- **Chat export**: Discord has no native export; use DiscordChatExporter (bot-account driven, github.com/Tyrrrz/DiscordChatExporter) → JSON/CSV/HTML
- **Message metadata**: Message ID + timestamp (snowflake) + author ID + channel ID + attachments
- **Screenshot with metadata**: Enable Developer Mode (Settings → Advanced) → right-click → Copy ID for all elements
- **Audit log**: Server Settings → Audit Log → filter by user/action type (requires authorized access)
- **Bot API**: discord.com/developers/docs/resources/channel — read-only message history via bot token

### Cross-Platform Correlation
- Discord username → search across GitHub, Twitter, Reddit, Steam, YouTube
- Connected accounts visible on profile → direct identity linkage
- Discord webhook URLs found in code repos → organizational ownership
- Discord invite links in GitHub READMEs, config files, documentation → associated projects
- Game activity → Steam/PSN/Xbox account linkage

---
