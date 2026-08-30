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

- **AI-powered geolocation:** GeoSpy AI (geospy.ai) — identifies photo location from visual analysis alone, up to meter-level accuracy; Picarta AI (picarta.ai) — predicts GPS location from image analysis, free tier available; Bellingcat Shadow-Finder — open-source shadow-based rapid geolocation tool
- Multi-engine reverse image search (Google Lens, Yandex, Bing, TinEye, Copyseeker, Lenso.ai, ImgOps aggregator)
- **Face search engines:** Lenso.ai (AI face recognition), ProFaceFinder, FaceCheck.id, Social Catfish reverse image
- **ImgOps** — meta-search tool sending images to Google, TinEye, Yandex, Bing simultaneously
- EXIF metadata extraction (ExifTool)
- Forensics: Error Level Analysis, clone detection, noise analysis (FotoForensics, Forensically)
- Workflow: foreground analysis, background clues, map markings, trial-and-error
- Tools: SunCalc, ShadeMap, PeakVisor, Overpass Turbo, Google/Bing/Yandex OCR
- **Bellingcat OSM Search** (osm-search.bellingcat.com) — query OpenStreetMap POIs/landmarks for geolocation
- **Mapillary** + **KartaView** — crowd-sourced street-level imagery (alternative to Google Street View)

### Video Analysis
- Frame extraction (FFmpeg, VLC)
- Context extraction: signs, architecture, road markings, license plates
- Metadata (YouTube Data Viewer, ExifTool)
- Audio clues: language/dialect, background noise, spectrograms (Audacity, Sonic Visualiser)
- Music recognition: Shazam, SoundHound
- Platform-specific: TikTok/Instagram metadata, Bluesky AT Protocol

### Chronolocation
- Shadow analysis: sun position, direction, length (SunCalc, Bellingcat Shadow-Finder)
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
- Comparison workflow: historical vs current, seasonal changes, construction progress
- 3D terrain matching: Google Earth Pro terrain profiles
- **Mapillary** (mapillary.com) — Meta's crowd-sourced street-level imagery, global coverage beyond Google
- **KartaView** (kartaview.org) — free open street-level imagery with map integration
- **Bellingcat Online Investigations Toolkit** (bellingcat.com/resources) — curated tool directory organized by task
- **The-Osint-Toolbox/Geolocation-OSINT** (GitHub) — curated repo of geolocation tools and sun calculators
- **GeoConfirmed** (geoconfirmed.org) — verified visual media geolocation for conflict zones

### WiFi & Cellular Geolocation
> **DRY Note:** The full WiFi/cellular methodology (WiGLE, GeoWiFi, OpenCellID, techniques) lives in §37 of this file.

---

## 20. Image/Video Forensics

### Reverse Image Search (10+ engines)
Google Images/Lens, Yandex Images, Bing Image Match, TinEye, Copyseeker, Perplexity Pro, PimEyes.
- **Lenso.ai** (lenso.ai) — AI-powered with specialized models: People (face), Places (landmarks), Duplicates, Related
- **ProFaceFinder** (profacefinder.com) — face search engine effective when Yandex degrades
- **FaceCheck.id** — face-based search across social media and public web
- **ImgOps** (imgops.com) — multi-engine aggregator sending to Google, TinEye, Yandex, Bing at once
- **Social Catfish** — tuned for dating scam and catfish detection

### Image Forensics Techniques
- ELA (Error Level Analysis)
- Clone detection
- Noise analysis
- Metadata analysis (ExifTool, Jeffrey's Image Metadata Viewer)
- C2PA/Content Credentials verification (Adobe Content Credentials, c2patool)

### Synthetic Media Detection

**Provenance beats detection — verify before detecting.** Check C2PA content credentials first (`contentcredentials.org/verify`, Adobe Content Authenticity): a signed manifest lists capture device, edit chain, and assertions. Hard binding (SHA-256 hash inside the signed manifest) invalidates on ANY pixel change; soft binding (perceptual watermark) can survive re-encoding. Camera-side signing exists on Leica/Sony/Canon bodies and Pixel devices — provenance present ≠ content true (it attests the chain, not the scene), but provenance absent is a weak negative.

**Detector discipline:** run ≥2 independent detectors (Reality Defender free tier, DeepFake-o-Meter, Hive, Sensity); detector disagreement = escalate to manual forensic analysis; a detector verdict alone proves nothing. Detectors decay against new generators — a negative verdict on a 2026 generator from a 2023-trained detector is worthless.

Techniques:
- GAN artifact detection (facial inconsistencies, background blending, teeth/ear asymmetry)
- Deepfake video: blinking patterns, mouth movement sync, lighting inconsistencies, frame-rate jitter at face boundaries
- AI-generated text: statistical patterns, perplexity scoring (weak evidence alone — see §36)
- **Voice clone / deepfake audio indicators (quantified):** spectral-contrast drop in the 4–8 kHz band (vocoders compress high-frequency detail); abnormally stable spectral centroid; reduced zero-crossing-rate variance; missing formant transitions between phonemes; pitch jitter far below human baseline (~0.8 Hz vs ~2.4 Hz typical); energy ceiling above ~7.8 kHz; visible 50 ms banding in mel-spectrograms. Tools: librosa (feature extraction), Praat (formant/jitter analysis), Resemblyzer (speaker-embedding comparison), SpeechBrain. **Admissibility caveats (§57.4 in investigation-protocols.md):** phone codecs (G.711/AMR) mask artifacts; clips <3 s are unreliable; genuine VoIP speech mimics these artifacts — codec provenance + duration are preconditions for any verdict.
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

**Platform strip matrix — which tests remain valid after a platform re-encode:**

| Platform | EXIF/GPS | XMP/IPTC | C2PA |
|---|---|---|---|
| Instagram / X / Facebook / TikTok / Reddit (uploaded copy) | Stripped | Stripped | Stripped |
| iMessage direct send | Preserved | Preserved | Preserved |
| WhatsApp/Telegram **as document** (not photo) | Preserved incl. GPS | Preserved | Preserved |
| WhatsApp/Telegram **as photo** | Stripped | Stripped | Stripped |
| Flickr / SmugMug | Preserved | Preserved + displayed | Partial |

Consequences: EXIF-based geolocation is invalid on social-media re-downloads (report "not testable", not "no GPS data"); the "send as document" path is a real metadata leak vector for the ORIGINAL sender. Exiftool layer precedence: read XMP → IIM → EXIF; IIM is undefined in HEIC/AVIF/WebP/PNG. For safe sharing: `exiftool -xmp:GPS*= -all:all= file` strips GPS XMP + all metadata.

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

Route by what is actually claimed: "unmodified photo" → signal forensics on the best copy; "photo shows event X" → provenance first (recontextualization leaves NO pixel trace — real footage, false caption); "genuine screenshot" → layout/font/interface-version forensics (fabricated screenshots are made in browsers, not image editors). Write down what the image WOULD show if the claim were true, then test for that — anomaly-hunting without the pre-registered expectation fails (§56.5). Detector base-rate honesty: detectors report "consistent with generated", never "is generated" — defamation gate applies before naming any fabrication subject.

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

### Vehicle OSINT
- **Vehicle OSINT Collection** (github.com/TheBurnsy/Vehicle-OSINT-Collection) — comprehensive list of vehicle investigation tools
- **ESPY Vehicle Tools** (espysys.com) — license plate tools, VIN lookup, image-based vehicle ID
- **Investigation chain:** License plate → VIN → owner → registration history → insurance records
- **Dashcam footage analysis** for vehicle identification via make/model/features

### WiFi & Cellular Geolocation
- **WiGLE** (wigle.net) — global crowdsourced wireless mapping: 802.11, Bluetooth, cell towers
- **GeoWiFi** (github.com/GONZOsint/geowifi) — automated WiFi geolocation via WiGLE API
- **OpenCellID** (opencellid.org) — open cell tower location database
- **Techniques:** BSSID/SSID search → coordinates; cell tower triangulation; BLE beacon mapping; ALPR sensor network awareness
