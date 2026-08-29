# Geospatial Intelligence and Image/Video Forensics

## 19. Geospatial Intelligence (GEOINT)

### Image Geolocation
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
Tools: Sensity AI, Hive Moderation, Reality Defender, Adobe C2PA Verify.
Techniques:
- GAN artifact detection (facial inconsistencies, background blending)
- Deepfake video: blinking patterns, mouth movement sync, lighting inconsistencies
- AI-generated text: statistical patterns, perplexity scoring
- Voice clone detection: spectral analysis, prosody patterns
- (moved to §19) — Car model identification for geolocation aid

### Video Deep Analysis
- Panorama stitching from video frames (Hugin — real panorama stitcher)
- Footage stabilization (FFmpeg vidstab filter)
- Frame-by-frame analysis for temporal changes
- Cross-platform snippet search for viral video sourcing

### Document OSINT (Metadata Extraction)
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

### Ship Tracking (AIS)
- **MarineTraffic** (marinetraffic.com) — real-time vessel positions, routes, port calls, vessel details, historical data
- **VesselFinder** (vesselfinder.com) — alternative AIS with real-time positions and voyage history
- **Global Fishing Watch** — fishing vessel monitoring, historical tracks
- **Windward** (windward.ai) — OSINT-powered maritime anomaly detection and investigation (paid)
- **Techniques:** IMO number lookup, vessel flag/owner verification, route reconstruction, AIS historical data for timeline analysis, LRIT satellite-based tracking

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
