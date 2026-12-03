# Geospatial Intelligence and Image/Video Forensics

## 19. Geospatial Intelligence (GEOINT)

### Image Geolocation

**Tiered clue elimination cascade** — inventory every clue (including negatives: no snow, no palms, no overhead wires) BEFORE searching; a single tier-1 clue outweighs twenty tier-6 clues:

| Tier | Clue class | Examples |
|---|---|---|
| 1 | Readable proper nouns | Business names on signage, street signs, phone numbers on billboards |
| 2 | Language & orthography | Script, diacritics, sign layout conventions |
| 3 | Regulation artifacts | License-plate format/color, road-marking style, electrical-pole fittings |
| 4 | Biome & vegetation | Tree species, crop type, soil color |
| 5 | Infrastructure | Transit vehicles, road furniture, utility boxes |
| 6 | Terrain & sky | Topography, star/sun geometry (chronolocation) |

**Falsification before caption:** write down what the image WOULD show if the working claim were true, then test for that. Anomaly-hunting without a pre-registered expectation fails; reading the caption first seeds confirmation bias. Corroborate with imagery dated near the event: Esri Wayback (historical satellite), Copernicus Sentinel-2 (change dating), NASA FIRMS (thermal anomalies date events), national orthophoto portals.

**Overpass geometry pinning:** use `around` proximity queries to collapse candidates — e.g. "water tower within 200 m of a soccer pitch" — via Overpass Turbo; combine with Bellingcat OSM Search. Country-sign shortcuts (verify against local standards): white X crossing markers → Canada; yellow diamond warning signs → USA/Canada; bollards with red reflectors → Netherlands; Mercosul plate format → Brazil/Argentina/Uruguay/Paraguay (pre-2023 Brazil format still common). When reverse image search fails entirely, Google Maps crowd-sourced photos of candidate spots are the final visual confirmation step.

**Stable search-grid coverage ledger:** partition the candidate area into fixed, labelled map cells; record each cell's boundary, source/date checked, result, and remaining gap so resumed work searches only uncovered cells and does not confuse an unchecked area with a negative result. Cell size follows feature density and source resolution, not a universal distance. This map-search ledger is distinct from the §20 video frame grid-composite, which samples video time rather than geography. Source: [Bellingcat, Kumbo/Kumfutu geolocation case study](https://www.bellingcat.com/news/2018/11/21/geolocation-infrastructure-destruction-cameroon-case-study-kumbo-kumfutu/) (methodical candidate-area verification).

**Same-image-plane measurement:** scale an object only against a reference of independently established size in the same image plane — similar camera distance and viewing angle. A reference at a different depth introduces perspective error; report an estimate and corroborate the reference dimension. Source: [Bellingcat, Measuring Up](https://www.bellingcat.com/resources/2023/09/07/measuring-up-how-to-calculate-the-size-of-objects-in-open-source-material/).

- **AI-powered geolocation:** GeoSpy AI (geospy.ai) and Picarta AI (picarta.ai) generate location hypotheses from visual similarity; do not promise metre-level accuracy or treat a plausible map pin as a fix. Bellingcat Shadow-Finder derives hypotheses from observed shadows. Apply the §57.4 machine-proposal gate in `references/investigation-protocols.md` and corroborate with independent landmarks, terrain or source imagery before any upgrade above TENTATIVE
- Multi-engine reverse image search (Google Lens, Yandex, Bing, TinEye, Copyseeker, Lenso.ai, ImgOps aggregator)
- **Face search engines:** Lenso.ai (AI face recognition), ProFaceFinder, FaceCheck.id, Social Catfish reverse image
- **ImgOps** — meta-search tool sending images to Google, TinEye, Yandex, Bing simultaneously
- EXIF metadata extraction (ExifTool)
- Forensics: Error Level Analysis, clone detection, noise analysis (FotoForensics, Forensically)
- Workflow: foreground analysis, background clues, map markings, trial-and-error
- Tools: SunCalc, ShadeMap, PeakVisor, Overpass Turbo, Google/Bing/Yandex OCR
- **Bellingcat OSM Search** (osm-search.bellingcat.com) — query OpenStreetMap POIs/landmarks for geolocation
- **Street-level imagery:** Mapillary and KartaView — canonical endpoints and usage are in §19

### Video Analysis
- Frame extraction (FFmpeg, VLC)
- Context extraction: signs, architecture, road markings, license plates
- Metadata (YouTube Data Viewer, ExifTool)
- Audio clues: language/dialect, background noise, spectrograms (Audacity, Sonic Visualiser)
- Music recognition: Shazam, SoundHound
- Platform-specific: TikTok/Instagram metadata, Bluesky AT Protocol

### Chronolocation
- Shadow analysis: sun position, direction, length (SunCalc, Bellingcat Shadow-Finder)
- **Shadow-ring inversion and time intervals:** with a known date, an object's height-to-shadow-length ratio constrains solar elevation, producing a ring of possible locations rather than a point; intersect rings from independent frames and apply terrain/coastline clues. With known coordinates, the same ratio yields possible times — normally a morning/afternoon pair, so use shadow azimuth to disambiguate. Measurement error, timezone, atmospheric refraction, and clock error widen the interval. Source: [Bellingcat, Chasing Shadows](https://www.bellingcat.com/resources/2024/08/22/shadow-geolocate-geolocation-locate-image-tool-open-source-bellingcat-measure/) and [Measuring Shadows for Time](https://www.bellingcat.com/resources/2021/05/18/unsure-when-a-video-or-photo-was-taken-how-to-tell-by-measuring-the-length-of-shadows/).
- **Changing-scene time bounds:** establish a latest date from first publication/upload only after checking for earlier appearances; establish an earliest date from a scene element's documented appearance (construction, opening, mural, banner, street-view capture). Capture dates bound when reference imagery existed, not when the source was captured; overlapping independent bounds narrow the interval without inventing a precise date. Source: [Bellingcat, Chronolocation with Street View and Tiny Details](https://www.bellingcat.com/resources/2023/05/08/chronolocation-determining-when-a-photo-was-taken-using-facebook-google-street-view-and-assorted-tiny-details/).
- Astronomical calculations: star/planet/moon positions (Stellarium, SkyMap)
- Satellite imagery time comparison (Google Earth Pro, Sentinel Hub)
- Weather history correlation (Open-Meteo, Weather Underground)
- Lighting analysis: street light patterns, building schedules
- Record coordinates in WKT format

### Specialized Geolocation
- **Fire identification:** NASA FIRMS, Sentinel Hub, EFFIS, Copernicus
- **Aircraft tracking:** FlightRadar24, ADS-B Exchange, Apollo Hunter → *see §37 MOVINT*
- **Maritime tracking:** MarineTraffic, VesselFinder, Global Fishing Watch → *see §37 MOVINT*
- **Vehicle OSINT:** License plate recognition, VIN decoding → *see §37 MOVINT*

### Satellite Imagery
- 15 sources: Google Earth Pro, Sentinel Hub EO Browser, Maxar, Planet Labs, Airbus, NASA Worldview, Zoom Earth, Sentinel-2, Landsat, Copernicus, Bing Maps Aerial, Mapbox Satellite, Esri World Imagery, OpenAerialMap, USGS EarthExplorer
- **Commercial SAR open data (free, keyless):** Capella Open Data (www.capellaspace.com/open-data; S3 bucket listing capella-open-data.s3.us-west-2.amazonaws.com) and Umbra Open Data (umbra.space/open-data) — X-band products that see through cloud and darkness; damage/change assessment where optical fails. Verified 2026-12-02; supplement to the Sentinel cascade, not replacement.
- Comparison workflow: historical vs current, seasonal changes, construction progress
- **Terrain/panorama candidate elimination:** compare PeakVisor 3D panoramas and contour-derived slope/elevation with the source skyline, foreground slope, and sightlines; reject cells whose terrain is visibly too steep, flat, high, low, or geometrically inconsistent before visiting them. Rendered terrain is a screening aid, not capture proof. Source: [Bellingcat, More than Mountaineering](https://www.bellingcat.com/resources/2023/07/13/more-than-mountaineering-using-peakvisor-for-geolocation/).
- 3D terrain matching: Google Earth Pro terrain profiles
- **Street-level imagery (canonical sources here):** Mapillary (mapillary.com) and KartaView (kartaview.org) provide crowd-sourced imagery; §37 is the canonical WiFi/cellular methodology
- **Bellingcat Online Investigations Toolkit** (bellingcat.com/resources) — curated tool directory organized by task
- **The-Osint-Toolbox/Geolocation-OSINT** (GitHub) — curated repo of geolocation tools and sun calculators
- **GeoConfirmed** (geoconfirmed.org) — verified visual media geolocation for conflict zones

### WiFi & Cellular Geolocation
> **DRY Note:** The full WiFi/cellular methodology (WiGLE, GeoWiFi, OpenCellID, techniques) lives in §37 of this file. Keep source endpoints and tool usage there; §19 covers Mapillary/KartaView street-level imagery.

---

## 20. Image/Video Forensics

### Reverse Image Search (10+ engines)
Google Images/Lens, Yandex Images, Bing Image Match, TinEye, Copyseeker, Perplexity Pro, PimEyes.
- **Lenso.ai** (lenso.ai) — AI-powered with specialized models: People (face), Places (landmarks), Duplicates, Related
- **ProFaceFinder** (profacefinder.com) — face search engine effective when Yandex degrades
- **FaceCheck.id** — face-based search across social media and public web
- **ImgOps** (imgops.com) — multi-engine aggregator sending to Google, TinEye, Yandex, Bing at once
- **Social Catfish** — tuned for dating scam and catfish detection
- **Cropped/foreground-suppressed discovery derivatives:** crop around a landmark, object, or background clue and submit that separately; suppress or pixelate an obstructive face/person only on a named derivative to redirect engine attention. Preserve the original unchanged and record each transform alongside its results. A visually similar hit is a discovery lead, not proof of authenticity, provenance, or identity. Source: [Bellingcat, Guide to Reverse Image Search](https://www.bellingcat.com/resources/how-tos/2019/12/26/guide-to-using-reverse-image-search-for-investigations/).

### Image Forensics Techniques
- ELA (Error Level Analysis)
- Clone detection
- Noise analysis
- Metadata analysis (ExifTool, Jeffrey's Image Metadata Viewer)
- C2PA/Content Credentials verification (Adobe Content Credentials, c2patool)

### 20.1 Source-Camera Attribution (DQT + PRNU)

**JPEG quantization tables (DQT)** — encoder fingerprint: every JPEG carries quality-scaled quantization tables (marker `0xFFDB`); camera/phone encoders, editors and each platform's re-encoder produce distinct tables. ExifTool does NOT expose them — carve directly (tested: quality 87 vs 92 vs a re-encode of the same source yield three different digests, 2026-12-02):

```python
import sys, hashlib
def dqt_fingerprint(path):
    b = open(path, 'rb').read()
    i, tables = 2, []
    while i + 3 < len(b):
        if b[i] != 0xFF: break
        marker, length = b[i+1], int.from_bytes(b[i+2:i+4], 'big')
        if marker == 0xDB: tables.append(b[i+4:i+2+length])
        elif marker == 0xD9: break
        elif marker in (0xD8, 0x01) or 0xD0 <= marker <= 0xD7: i += 2; continue
        i += 2 + length
    return hashlib.sha256(b''.join(tables)).hexdigest()[:16] if tables else None
print(dqt_fingerprint(sys.argv[1]))
```

Identical digests are consistent with the same DQT set and encoder settings, not proof of a single camera or capture device; a claimed original matching a known platform re-encode is evidence of re-download and needs corroboration. Re-encoding may preserve tables when quantization is unchanged, or rewrite them when quality/settings change. The digest describes the encoded tables, never the camera model by itself; cap at FIRM and report encoder-chain similarity rather than device identity.

**PRNU (photo-response non-uniformity)** — sensor fingerprint for same-device attribution: average residual noise over a reference set of photos known to come from the suspect device, then correlate the questioned image's residual. Toolchain: `pip install prnu` — `prnu.AverageNoise` (build fingerprint), `prnu.Compare(...).correlate()` (score; README guideline ≥0.008 suggests same camera). Epistemics: probabilistic method — a strong correlation is FIRM evidence only when the reference-set size is stated; weaker scores are INCONCLUSIVE and never an exclusion (re-compression destroys PRNU). Method overview: afip.org/research/metadata-forensics (Hany Farid).

### Synthetic Media Detection

**Provenance beats detection — verify before detecting.** Check C2PA content credentials first (`contentcredentials.org/verify`, Adobe Content Authenticity): a signed manifest lists capture device, edit chain, and assertions. Hard binding (SHA-256 hash inside the signed manifest) invalidates on ANY pixel change; soft binding (perceptual watermark) can survive re-encoding. Camera-side signing exists on Leica/Sony/Canon bodies and Pixel devices — provenance present ≠ content true (it attests the chain, not the scene), but provenance absent is a weak negative.

**Detector discipline:** run ≥2 independent detectors (Reality Defender free tier, DeepFake-o-Meter, Hive, Sensity); detector disagreement = escalate to manual forensic analysis; a detector verdict alone proves nothing. Detectors decay against new generators — a negative verdict on a 2026 generator from a 2023-trained detector is worthless.

Techniques:
- GAN artifact detection (facial inconsistencies, background blending, teeth/ear asymmetry)
- Deepfake video: blinking patterns, mouth movement sync, lighting inconsistencies, frame-rate jitter at face boundaries
- AI-generated text: statistical patterns, perplexity scoring (weak evidence alone — see §36)
- **Voice clone / deepfake audio indicators (quantified):** spectral-contrast drop in the 4–8 kHz band (vocoders compress high-frequency detail); abnormally stable spectral centroid; reduced zero-crossing-rate variance; missing formant transitions between phonemes; pitch jitter far below human baseline (~0.8 Hz vs ~2.4 Hz typical); energy ceiling above ~7.8 kHz; visible 50 ms banding in mel-spectrograms. Tools: librosa (feature extraction), Praat (formant/jitter analysis), Resemblyzer (speaker-embedding comparison), SpeechBrain. **Admissibility caveats (§57.4 in `references/investigation-protocols.md`):** phone codecs (G.711/AMR) mask artifacts; clips <3 s are unreliable; genuine VoIP speech mimics these artifacts — codec provenance + duration are preconditions for any verdict.
- (moved to §19) — Car model identification for geolocation aid

### Video Deep Analysis
- Panorama stitching from video frames (Hugin — real panorama stitcher)
- Footage stabilization (FFmpeg vidstab filter)
- Frame-by-frame analysis for temporal changes
- Cross-platform snippet search for viral video sourcing
- **Grid-composite tradecraft (vision-model efficient):** extract frames at fixed intervals with ffmpeg (`ffmpeg -i vid.mp4 -vf fps=1/10 frames/frame_%03d.jpg`), composite 3×3 grids (9 frames per image: `montage frames/frame_*.jpg -tile 3x3 -geometry +2+2 grid_%02d.jpg`) — 9× fewer vision-model reads while temporal transitions stay visible; sample first/middle/last grid per video as the minimum; emit structured per-video JSON (on-screen text, setting, visual elements, frame-number provenance)
- **Evidentiary ordering:** metadata before analysis (analysis destroys metadata), provenance before geolocation (the original's caption often IS the location), authenticity before commitment (geolocating a composite answers the wrong question confidently). Hash the original, work read-only, name derivatives by their transform (`evidence_flipped.jpg`, `evidence_crop2.jpg`). Decide the coordinate-precision you will publish BEFORE knowing the answer (publication floor) — precision chosen after the fact bends to the answer.
- **Chronolocation independence check:** sun position computed from EXIF datetime must agree with observed shadows — the two fail independently, so agreement is real corroboration; GPSImgDirection, if present, reproduces the camera bearing against the scene.

### Document OSINT (Metadata Extraction)

**Metadata behavior is client- and path-dependent.** The matrix is a starting hypothesis for common app/browser behavior, not a guarantee; platforms change pipelines and versions. Re-check the actual file and client when metadata is material. Treat EXIF-based geolocation as unavailable after stripping/re-encoding, and report “not testable” rather than “no GPS existed”. Sending as document can preserve source metadata from the original sender, unlike photo upload. For safe sharing: `exiftool -xmp:GPS*= -all:all= file` strips GPS XMP + all metadata.

| Client / delivery path | EXIF/GPS | XMP/IPTC | C2PA |
|---|---|---|---|
| Social-network/app photo upload (Instagram, Facebook, TikTok, Reddit, WhatsApp/Telegram photo) | Usually stripped | Usually stripped | Usually stripped; verify current pipeline |
| WhatsApp/Telegram **as document** (not photo) | Can be preserved, including GPS | Can be preserved | May be preserved |
| iMessage direct send | Often preserved | Often preserved | May be preserved |
| Flickr / SmugMug | Often preserved | Often preserved/displayed | Varies |

**Motion-photo containers:** Google/Samsung motion photos embed the pre/post-capture seconds INSIDE the JPEG (appended MP4; XMP `GCamera:MotionPhoto` / legacy `MicroVideo` tags — exiftool exposes these tags; locally observed 2026-12-02, a transport/tooling observation rather than validation of every file); iPhone Live Photos pair HEIC+MOV as separate files. Detect: `exiftool -a -u -G1 file.jpg | grep -iE 'motion|microvideo'`; extract the appended video by splitting after the JPEG EOI marker (`FF D9`) or at the XMP-stated offset. Those extra seconds often carry audio and true capture geometry — pair with §58 Doppler and the §19 chronolocation cascade.

- **Metagoofil** — extracts metadata (author names, software, network paths, printer names) from PDF/DOC/XLS/PPT found via Google on target domains
- **FOCA** (ElevenPaths) — analyzes document metadata to map network infrastructure, users, software, hidden paths
- **oletools** (Python) — analyzes OLE files (DOC/XLS/PPT) for macros, embedded objects, hidden data
- **qpdf/pdfinfo/pdftotext** — deep PDF analysis: structural inspection, embedded files, page metadata, hidden text
- **Mat2** — metadata verification tool (strips metadata, useful for verifying what IS present before sanitizing)
- **Outwit Docs** — browser extension for harvesting documents from target websites


---

## 36. Synthetic Media & Document Forensics

### Deepfake Detection
- **Hive AI** (hive.ai) — API for AI-generated content detection across images and videos
- **deepidv** (deepidv.com) — real-time multi-modal deepfake detection 
- **Sensity AI** (sensity.ai) — deepfake detection and media forensics platform
- **InVID/WeVerify** (weverify.eu, invid-project.eu) — video verification, keyframe extraction, metadata analysis
- **CloudSEK** (cloudsek.com) — real-time deepfake monitoring + threat intelligence
- **WITNESS Media Lab** (lab.witness.org) — media forensics + deepfake detection research hub

### AI-Generated Text Detection
- **GPTZero** (gptzero.me) — industry standard for detecting AI-generated text (freemium)
- **FactFlow AI** (Newtral, newtral.es/factflow-ai) — AI-powered fact checking

### Document Fraud & PDF Forensics
- **PDFiD + peepdf** (Didier Stevens, peepdf on GitHub) — static PDF analysis: embedded JS, shellcode, object streams; **RealityNet PDF Analyser** — PDF metadata and anomaly inspection
- **Klippa DocHorizon** (klippa.com) — AI PDF fraud detection, tampering detection, fake AI-generated PDF spotting

### Claim-Type Triage (verify the right thing)

Route by what is actually claimed: "unmodified photo" → signal forensics on the best copy; "photo shows event X" → provenance first (recontextualization leaves NO pixel trace — real footage, false caption); "genuine screenshot" → layout/font/interface-version forensics (fabricated screenshots are made in browsers, not image editors). Write down what the image WOULD show if the claim were true, then test for that — anomaly-hunting without the pre-registered expectation fails (§56.5 in `references/investigation-protocols.md`). Detector base-rate honesty: detectors report "consistent with generated", never "is generated" — defamation gate applies before naming any fabrication subject.

### Fact-Checking
- **Google Fact Check Tools** (toolbox.google.com/factcheck) — fact-checking across multiple sources
- **OSoMeNet** (osome.iu.edu) — Observatory on Social Media for disinformation analysis

### Video Forensics Pipeline
1. Keyframe extraction (FFmpeg, VLC)
2. Metadata analysis (ExifTool, YouTube Data Viewer)
3. Audio analysis: language/dialect, spectrograms (Audacity, Sonic Visualiser)
4. Visual analysis: ELA, clone detection, GAN artifacts
5. Geolocation: cross-reference landmarks, vegetation, architecture
6. Deepfake detection: blinking patterns, mouth sync, lighting inconsistencies
7. Corroboration: cross-reference with known events, weather data, timestamps

---

## 37. Maritime, Aviation & Vehicle OSINT (MOVINT)

**Durable-identifier doctrine:** resolve to identifiers that survive re-registration before tracking anything volatile. Tail numbers, callsigns, vessel names, and MMSI change; these don't:

| Mode | Durable identifier | survives |
|---|---|---|
| Aircraft | ICAO 24-bit hex address | operator changes, callsign swaps, re-registration |
| Ship | IMO number | reflagging, renaming, ownership changes |
| Company | LEI (GLEIF) | rebranding |

**Coverage reality:** ADS-B/AIS coverage maps "where hobbyists live, not where aircraft/ships actually go" — absence of a track is NOT evidence of absence. FAA LADD (privacy aircraft) and temporary alternate ICAO addresses are documented, legitimate evasion: a hex that "disappeared" may simply have rotated.

### Ship Tracking (AIS)
- **MarineTraffic** (marinetraffic.com) — real-time vessel positions, routes, port calls, vessel details, historical data
- **VesselFinder** (vesselfinder.com) — alternative AIS with real-time positions and voyage history
- **Global Fishing Watch** — fishing vessel monitoring, historical tracks
- **Windward** (windward.ai) — OSINT-powered maritime anomaly detection and investigation (paid)
- **Techniques:** IMO number lookup, vessel flag/owner verification, route reconstruction, AIS historical data for timeline analysis, LRIT satellite-based tracking

**Dark-fleet verification gates:** (1) a "went dark" claim requires coverage PROOF for that exact time/area (check nearby vessel tracks as witnesses); (2) AIS draught change entered by crew without a port call = probable ship-to-ship transfer — corroborate with satellite imagery of that location/date; (3) Equasis gives port-state-control detention history + ownership free of charge; (4) sanctions screening is by IMO number and carries strict liability — a single false match on a name variant is a reportable error, never a hedge.

### Flight Tracking (ADS-B)
- **Flightradar24** (flightradar24.com) — real-time flight tracking via ADS-B, aircraft details, route history
- **ADS-B Exchange** (adsbexchange.com) — uncensored unfiltered ADS-B data (no filtering)
- **OpenSky Network** (opensky-network.org) — live flight tracking + historical states API
- **Audio-derived aircraft position**: §58 turns a Doppler curve into a receiver location.

**ACARS / datalink message archives:** airframes.io — searchable air-ground datalink messages (callsigns, squawk changes, route/discrete texts) that correlate a hex/tail with traffic patterns where ADS-B coverage is thin. Web app keyless but JS-heavy (app.airframes.io/messages/historical); REST API needs a FREE feeder key (docs.airframes.io) — Tier 2 ask-once. **Turnstone** (Bellingcat, self-hosted from github.com/bellingcat/adsb-history): historical ADS-B pattern analysis across regions/types/headings/altitudes — the tool behind the 2025-26 tanker-surge and deportation-flight findings. Its LLM-assigned "military" labels misclassify obscure types — filter by type code, never by label. Transport availability for both was observed on 2026-12-02; this was not semantic verification of their content or analytical claims.

### Vehicle OSINT
- **Vehicle OSINT Collection** (github.com/TheBurnsy/Vehicle-OSINT-Collection) — comprehensive list of vehicle investigation tools
- **ESPY Vehicle Tools** (espysys.com) — license plate tools, VIN lookup, image-based vehicle ID
- **Investigation chain:** License plate → VIN → owner → registration history → insurance records
- **Dashcam footage analysis** for vehicle identification via make/model/features

### WiFi & Cellular Geolocation
Canonical source endpoints and technique notes for WiFi/cellular mapping:
- **WiGLE** (wigle.net) — global crowdsourced wireless mapping: 802.11, Bluetooth, cell towers
- **GeoWiFi** (github.com/GONZOsint/geowifi) — automated WiFi geolocation via WiGLE API
- **OpenCellID** (opencellid.org) — open cell tower location database
- **Techniques:** BSSID/SSID search → coordinates; cell tower triangulation; BLE beacon mapping; ALPR sensor network awareness

## 58. Acoustic GEOINT (Aircraft Doppler Geolocation)

Locate the recording point of an audio or video track from the Doppler curve of an aircraft that passed the microphone. No other part of this skill uses sound as a position source; this section pairs with §37 (ADS-B archives) and §19 (image geolocation).

**Ethics gate (hard limit):** use this for public or newsworthy media, for auditing your own recordings, and for teaching or research. Never use it to locate a private individual's home, movements or daily routine from their audio. If the request is personal tracking, decline it and offer the self-audit path in §58.5 instead.

### 58.1 Physics in one paragraph
A source moving past a stationary microphone is heard at a **higher** frequency while approaching, near its emitted frequency at closest approach, and at a **lower** frequency while receding. With `v_radial` defined as positive away from the microphone, `f_obs(t) = f0·c / (c + v_radial(t))`: approaching has `v_radial < 0`, so `f_obs > f0`; receding has `v_radial > 0`, so `f_obs < f0`. Here `f0` is the emitted engine/propeller tone, `c` is the speed of sound and `v_radial(t)` is the source's line-of-sight velocity. The slope constrains radial speed and the approach/recede transition constrains closest-approach time; under an ideal straight, constant-speed pass the curve has temporal symmetry, but real maneuvers and geometry can break it. One curve narrows candidates; a unique receiver position exists only when track coverage, geometry and timing make the solution identifiable.

- Propeller aircraft: strongest energy often roughly 40–400 Hz, with harmonics; these are orientation bands, not fixed limits.
- Helicopters: main-rotor blade-pass energy commonly in the tens of Hz and tail-rotor energy often higher; both vary with rotor speed, blade count and recording geometry.
- Turbojets: continuous turbine whine without a propeller-style harmonic ladder — usable but harder to score.
- Wind, traffic and music can overlap the approximate 20–600 Hz analysis band; a visible ridge is not automatically an aircraft tone.

### 58.2 Feasibility triage (before any compute)
| Condition | What it buys you | If missing |
|---|---|---|
| A clear approach/recede narrow-band curve | The whole method | No curve, no acoustic fix — fall back to EXIF, shadows or the thunder envelope |
| Date known or bounded to a few days | The ADS-B archive stays manageable | Ask for the date; do not search open-ended |
| Region known at least to country level | Bounds the candidate tracks | One event over a whole country returns too many candidates |
| Recorder clock known ±2 s | Constrains timing; a point only if geometry is identifiable | Loose timing or symmetric geometry can leave a corridor or mirror pair |
| Aircraft transmits ADS-B | A track to fit against | Confirm coverage; never fit against a guessed flight |
| Clean or lightly compressed audio | Curves survive | Heavy noise reduction erases the curve or merges two passes |

Triage outcomes:
- **Two or more curves in one continuous recording → two-event mode.** Relative timing between passes can constrain position more strongly than absolute clock time, provided the events correspond to the same known track geometry.
- **One curve with the clock known ±2 s → single-event mode.** Restrict the area; a point is supportable only when the track geometry, clock and candidate separation make the fit identifiable. In dense airspace several aircraft can fit equally well.
- **One curve with the clock only ±30 s, or a near-symmetric pass → corridor or mirror pair.** Report the uncertainty and ambiguity; do not turn an underdetermined fit into a point.
- **Thunder instead of an aircraft → envelope method.** Match the thunder envelope against lightning data; distance, timing and atmospheric assumptions typically support kilometre-scale estimates, not metre-level localization.

### 58.3 Data sources (transport availability observed 2026-12-02)
| Source | Use |
|---|---|
| `github.com/adsblol/globe_history_2026` | Daily full-history ADS-B releases for the globe — the primary archive for track fitting |
| `samples.adsbexchange.com/traces/2026/11/01/` | Public sample traces (first day of each month) for format validation and tests |
| `github.com/wiedehopf/readsb` (README-json) | Trace file format and field semantics |
| `github.com/wiedehopf/tar1090-db` | Aircraft database: type, registration, engine and rotor configuration |
| `opensky-network.org` | Live and historical states as a secondary archive |
| `copernicus-dem-30m.s3.amazonaws.com` | Copernicus GLO-30 elevation tiles — the only ground-elevation source the fit needs |
| `icao.int` (Doc 8643) | Aircraft type to rotor and engine configuration, to predict the expected tone pattern |
| `ecfr.gov` (14 CFR 91.225) | US ADS-B Out exemptions: below 10,000 ft outside Class B/C many aircraft transmit nothing |
| `birdnet.cornell.edu` | Bioacoustic identification of birds or frogs in the recording — independent regional corroboration |

Keyless unless an account is stated. Confirm each endpoint with `scripts/check_sources.sh` before a long run, and read the PNGs the tools produce instead of trusting the numbers alone.

### 58.4 Workflow
1. **Spectrogram.** Render a whitened narrow-band view (approximately 20–600 Hz) and inspect it for an aircraft-like approach/recede ridge. A rising segment can be the post-closest-approach half of the same pass; classify the whole event, not “rising = decoy” or “falling = confirmed aircraft”.
2. **Detection.** Extract candidate events with their time windows and verify their temporal topology; a ridge with both a dip and a rise can be one pass, while separate down/up sequences can indicate distinct passes. Noise and repeated tones can mimic either.
3. **Track matching.** Pull candidate flight windows from the ADS-B archive and compare predicted tone/harmonic patterns, accounting for source type, distance and propagation. Keep alternative aircraft when the acoustic evidence cannot discriminate them.
4. **Fit.** Grid-search receiver position and clock offset, scoring predicted against measured curves. The DEM is a line-of-sight aid, not proof of a unique solution; report the parameter covariance or uncertainty region.
5. **Verification.** Re-render overlays on independent sections; compare candidate scores and residual structure. An ideal straight constant-speed pass can admit mirror solutions, while non-constant speed or changing geometry can break that symmetry. Require independent terrain/visual evidence or asymmetric track geometry to choose between them.
6. **Grading.** Publish only what the fit supports: an uncertainty region, a corridor, or mirror candidates side by side. A precise point or metre-level radius requires strong identifiability, calibrated timing and a demonstrated uncertainty model; a visually tight optimizer result is not enough.

### 58.5 Countermeasures and self-audit
- Risk grows near general-aviation airfields, flight schools and helicopter routes; several equally good candidates is itself a signal.
- Before publishing, check the audio for descending tones (inaudible to the ear still shows in the spectrogram), then cut or replace the fly-over passage and check again.
- Strip location metadata from the container: EXIF GPS, QuickTime `©xyz` and the creation timestamp.
- Mains hum (ENF) is a parallel time-forensics channel when the clock is in doubt.
- Reference solver (optional dependency, MIT): `github.com/AlanBacker/audio-flyover-geolocation` — numpy, scipy and matplotlib, DEM input through rasterio, ffmpeg for non-WAV input. The method above does not require it; the script is a convenience, not a dependency of this skill.
