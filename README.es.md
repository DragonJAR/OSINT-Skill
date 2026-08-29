# OSINT-Skill

[![Licencia](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Versión](https://img.shields.io/badge/versi%C3%B3n-2.3.0-green.svg)](SKILL.md)
[![Autor](https://img.shields.io/badge/autor-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![English](https://img.shields.io/badge/read%20in-English-blue.svg)](README.md)

> Skill de OSINT de clase mundial para agentes de IA. Combina pipelines de reconocimiento, mapeo de identidad, análisis profundo de APIs/JS, superficie de ataque móvil/nube, inteligencia de brechas y stealer-logs, caza de secretos con validadores, investigación de email/teléfono, SOCMINT, investigación de personas y empresas con resolución de entidades y compuertas anti-alucinación, GEOINT y cronolocalización, forensia de imagen/video/medios sintéticos, OSINT marítimo/aéreo/vehicular, trazabilidad cripto, investigación de actores de amenaza y dark-web, evasión de WAF/CDN, priorización de vulnerabilidades, factibilidad de phishing, supply-chain, reportes de bug-bounty y OPSEC — todo en un flujo DRY.

## 🎯 ¿Qué hace esta skill?

Convierte a un agente de IA en un analista senior de inteligencia de fuentes abiertas. Puede:

- Ejecutar el pipeline canónico de reconocimiento en cinco etapas (Descubrimiento de semilla → Expansión de activos → Enriquecimiento → Análisis de exposición → Reporte) con un modelo de grafo de activos tipado (38 tipos de activo, 23 tipos de aristas, metadatos de procedencia).
- Mapear el tejido de identidad (fingerprinting de SSO/IdP, RDAP, fingerprints de navegador) y descubrir la superficie de APIs (Swagger/OpenAPI, introspección de GraphQL, clasificación de endpoints, análisis profundo de JavaScript).
- Cubrir superficie de ataque móvil (Android/iOS/React-Native/Flutter) y nube (enumeración de buckets, 20 fingerprints cloud-native, Kubernetes).
- Cazar brechas y stealer-logs en 10 fuentes (HudsonRock, HIBP, DeHashed, IntelX, Lighthouse, LeakCheck, etc.) con validación cruzada.
- Evadir WAF/CDN (8 técnicas de descubrimiento del origen con niveles de confianza) y priorizar vulnerabilidades (CISA KEV +50, EPSS +30, tiers P0–P3).
- Auditar email y teléfono (DMARC/SPF/DKIM, inferencia de operador consciente de portabilidad MNP, forensia de cabeceras) y ejecutar SOCMINT (enumeración de usernames en 640+ sitios, análisis profundo por plataforma).
- Resolver entidades de personas y empresas con matriz de correlación, compuertas anti-alucinación, scoring de confianza de coincidencia y niveles de fiabilidad.
- Geolocalizar imágenes/video (sombras/cronolocalización), búsqueda inversa de imágenes (10+ motores), detectar medios sintéticos (C2PA, artefactos GAN/propagación, lip-sync).
- Cubrir GEOINT especializada: marítimo (AIS/cámaras de puerto), aéreo (Flightradar24/ADS-B), vehicular (reconocimiento de placas).
- Rastrear criptomonedas en wallets multi-cadena, DeFi, mixers y exchanges; perfilar actores de amenaza (flujo de 7 pasos, atribución, 20+ pivotes por país incluyendo MENA y África).
- Investigar la dark web (descubrimiento Tor, OSINT en Telegram, reconocimiento de Discord).
- Construir shortlists de factibilidad de phishing, ejecutar técnicas avanzadas (gRPC/WebSocket, serverless, WebRTC, fingerprinting de WAF) y analizar exposición de colaboración/SaaS.
- Generar reportes profesionales de bug-bounty con resumen ejecutivo, scoring CVSS 4.0 y persistencia de resultados.

> **Importante:** Esta skill hace cumplir una postura obligatoria de OPSEC y autorización. Rechaza apoyar recolección ilegal, acceso no autorizado, doxxing o stalking. Cada investigación comienza con una compuerta documentada de Postura de Autorización y Legalidad (§1) y registro de procedencia de fuentes (§2.2).

## 📦 Instalación

### Opción 1: Clonar en el directorio de skills del agente

```bash
# Para agentes Claude Code / OpenCode
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill

# Para otros agentes, colócalo en su directorio de skills
```

### Opción 2: Instalación global

```bash
# Clonar en cualquier ubicación
git clone https://github.com/DragonJAR/OSINT-Skill.git

# Añadir a la configuración de rutas de skills de tu agente
```

> **Carpeta vs nombre de la skill:** la carpeta en disco es `OSINT-Skill` (coincide exactamente con el campo `name:`; el linter lo exige). Algunas plataformas estrictas rechazan mayúsculas con un error `"Invalid skill name"` al subir; para esos casos, empaqueta la carpeta como `osint-skill` manteniendo el `name: OSINT-Skill` interno.

## ⚙️ Requisitos previos

La skill espera estas capacidades (no requiere binarios externos para los flujos principales):

| Capacidad Abstracta | Rol | Propósito |
|---|---|---|
| **Search** | Agente | Enviar consultas a motores de búsqueda; devuelve SERPs |
| **Page-Read** | Agente | Descargar y parsear el contenido de una URL |
| **HTTP-Request** (recomendable) | Agente | Llamadas crudas GET/POST/HEAD (validadores API, RDAP, bucket probes) |
| **DNS-Query** (recomendable) | Agente | Resolver registros DNS (A/AAAA/MX/TXT/NS) |
| **Code-Exec** (opcional) | Agente | Ejecutar Python o Bash en sandbox (regex scan, transformación de datos) |
| **File-Write** (opcional) | Agente | Guardar archivos (reportes, evidencia) |
| `python3` (solo stdlib) | Local | Ejecutar `scripts/secret_scan.py` (sin `pip install`) |
| `bash 3.2+` (macOS o Linux) | Local | Ejecutar `scripts/lint.sh` (sin utilidades GNU-only) |
| Acceso a internet | Local | Consultas en vivo, contenido archivado, fuentes verificadas TLP |

> **La skill es agent-agnostic.** Nunca asume un nombre de tool concreto — pide al agente **descubrir primero las capacidades de runtime** (SKILL.md §0.0, el *Agent Capability Registry*). Los nombres abstractos anteriores son **capacidades**, no tools. El mapeo varía según el agente:
>
> | Agente / Plataforma | Search | Page-Read |
> |---|---|---|
> | Claude Code / Anthropic API | `WebSearch` | `WebFetch` / `WebScrape` |
> | OpenAI GPT / ChatGPT | `web_search` (built-in) | `web_browser` / fetch de URL por archivo |
> | Gemini / Google AI Studio | `google_search_retrieval` | `url_context` |
> | Mistral / Llama (agente custom) | depende del harness | depende del harness |
> | MCP servers (cualquier agente) | `mcp::duckduckgo::search` | `mcp::fetch::fetch_html` |
> | Sin tools externas | devuelve el plan para ejecución manual (SKILL.md §0.0.E) |
>
> Si tu agente expone tools con nombres distintos, mapéalas a la capacidad abstracta que la skill necesita — la skill solo se ocupa del *qué* hace la tool, no de cómo se llama.

### Verificación

Ejecuta el linter para verificar integridad y cumplimiento de la spec:

```bash
# Bash portable (compatible con bash 3.2 de macOS; sin grep -P, sin rg, sin declare -A)
bash scripts/lint.sh

# Códigos de salida: 0 = LIMPIO, 1 = hallazgos, 2 = error interno
```

Ejecuta el scanner de patrones de secretos sobre un workspace para detectar credenciales filtradas:

```bash
# Python solo-stdlib; espejo byte-exacto de references/regex-catalog.md (58 patrones)
python3 scripts/secret_scan.py /ruta/al/workspace/

# Códigos de salida: 0 = sin hallazgos, 2 = argumentos inválidos
```

Verifica que la salida del linter permanezca LIMPIA tras tus ediciones:

```bash
bash scripts/lint.sh > /tmp/lint.out 2>&1; echo "exit: $?"; grep -E "HIGH|MEDIUM|LOW|Status" /tmp/lint.out
```

## 🛡️ Flujo Autorización → Descubrimiento → Reporte

El flujo de OSINT es intencionalmente DRY y con compuertas:

1. **Autoriza** cada investigación con §1 (Postura de Autorización y Legalidad) antes de cualquier consulta.
2. **Planifica** con §2 (Planificación de Investigación): objetivo, alcance, umbral (target-confirmado vs reconocimiento) y niveles de fiabilidad de fuentes.
3. **Enruta** la solicitud del usuario vía la tabla de enrutamiento (33 tipos de investigación, 8 grupos de prioridad).
4. **Descubre** usando el modelo de grafo de activos — 38 tipos de activo, 23 tipos de aristas, procedencia tipada.
5. **Enriquece** vía mapeo de tejido de identidad, correlación de brechas y pivotes de actores de amenaza.
6. **Verifica** cada hallazgo con al menos 2 fuentes independientes T1–T4 (escala de confianza: CONFIRMED / FIRM / TENTATIVE / UNCORROBORATED).
7. **Reporta** con el formato canónico de citación `[Nombre de Fuente | URL] → [hallazgo] (confianza: [nivel])` y persistencia de resultados (§50).

```bash
# 1) Lint de la skill (valida frontmatter de SKILL.md, namespace, cross-refs, DRY, espejo)
bash scripts/lint.sh

# 2) Caza secretos filtrados en un corpus
python3 scripts/secret_scan.py /ruta/al/workspace/

# 3) Usa la referencia Wordlists para listas de usernames/enumeración de activos
grep -E '^[A-Za-z0-9._-]+$' references/wordlists.md
```

La skill hace cumplir el **principio DRY** en tres niveles: (a) `scripts/secret_scan.py` es la fuente de verdad byte-exacta, espejada en `references/regex-catalog.md` (verificado por el Check 8 del linter si está habilitado); (b) las referencias cruzadas entre archivos apuntan siempre a secciones canónicas, nunca duplican contenido; (c) el formato canónico de citación aparece una vez en §2.2 y se referencia en todos los demás lugares.

## 🚀 Ejemplos de uso

### Ejemplo 1: Investigación de persona

**Solicitud del usuario:**
```
Busca a John Smith (john.smith@gmail.com) — encuentra perfiles sociales, exposición en brechas y ciudad actual.
```

**Respuesta del agente:**
```
[Step 0.0] Compuerta de autorización — solo fuentes públicas, sin bases de datos pagas, documentado en §1.
[Step 0.2] Spawning de 4 sub-agentes por §2.3 (recon, brecha, social, geolocalización).
[Phase 1] Enumeración de username en 640+ sitios (§34) → 4 confirmados (GitHub, LinkedIn, Twitter, Reddit).
[Phase 2] Correlación de brechas (§14) → 3 filtraciones (LinkedIn 2021, Adobe 2013, Collection #1).
[Phase 3] Reverse-search de imagen (§20) → 2 fotos geolocalizadas en Brooklyn, NY.
[Phase 4] Matriz de confianza de coincidencia: 92% (FIRM) — 4 fuentes corroboradas en 3 categorías.

Identidades confirmadas encontradas: 4
1. GitHub: github.com/johnsmith87 (último commit hace 2 días) — confianza: FIRM
2. LinkedIn: linkedin.com/in/johnsmith-seattle — confianza: CONFIRMED (email auto-declarado)
3. Última ubicación: Brooklyn, NY (IMG_4521.jpg, 2024-08-12) — confianza: TENTATIVE (1 fuente)
4. Brecha: LinkedIn 2021 (email expuesto) — confianza: FIRM (2 fuentes corroborantes)
```

### Ejemplo 2: Reconocimiento de dominio

**Solicitud del usuario:**
```
Mapea toda la superficie de ataque de example.com — subdominios, servicios expuestos y activos en la nube.
```

**Respuesta del agente:**
```
[Step 0.0] Compuerta de autorización — solo reconocimiento pasivo.
[Phase 1] Descubrimiento de semilla (crt.sh, HackerTarget, DNS-over-HTTPS) → 47 subdominios.
[Phase 2] Expansión de activos (modelo assetgraph) → 38 tipos de activo, 23 tipos de aristas descubiertos.
[Phase 3] Enriquecimiento (Shodan, Censys, DNSdumpster) → 12 servicios expuestos.
[Phase 4] Análisis de exposición (fingerprinting WAF/CDN) → 4 IPs de origen descubiertas (confianza de bypass: MEDIA).
[Phase 5] Reporte → findings.json con scoring CVSS 4.0.

Problemas encontrados: 6
1. [CRÍTICO] Redis expuesto sin auth (TCP/6379) — CVSS 9.8
2. [ALTO] Bucket S3 mal configurado (s3-bucket-prod-2023) — ACL listable
3. [MEDIO] nginx 1.14.0 desactualizado (CVE-2021-23017, EPSS 87%)
4. [MEDIO] Riesgo de takeover de subdominio en staging.example.com (CNAME → app Heroku colgante)
5. [BAJO] Registro SPF demasiado permisivo (include:all-spf)
6. [BAJO] DNSSEC ausente en example.com
```

### Ejemplo 3: Investigación de actor de amenaza

**Solicitud del usuario:**
```
Investiga al actor de amenaza "APT-29" — atribución, infraestructura y campañas recientes.
```

**Respuesta del agente:**
```
[Step 0.0] Compuerta de autorización — solo fuentes públicas, mapeo MITRE ATT&CK permitido.
[Phase 1] Extracción de perfil (MITRE, MISP, reportes de vendors) → 14 campañas mapeadas.
[Phase 2] Pivotes de infraestructura (ASN/IP/SSL/JARM) → 89 IoCs (38 IPs, 24 dominios, 12 ASNs, 15 hashes JARM).
[Phase 3] Disciplina de atribución (§22.2) — pivotes por país: RU, IR, CN (§22.4 Asia-Pacífico, §22.5 MENA, §22.6 África cubiertos).
[Phase 4] Correlación dark-web (§23) → 35 canales de Telegram, 12 handles en foros.
[Phase 5] Reporte → perfil del actor de amenaza con timeline de kill-chain.

Señales de atribución encontradas: 5
1. ASN AS12345 basado en RU aloja 38/89 IoCs (confianza: FIRM, 3 fuentes)
2. Reutilización de código del backdoor CozyBear 2020 (match YARA, 78% similitud)
3. Horario operativo: 09:00–18:00 MSK (correlación: 0.87)
4. Solapamiento de tooling: Mimikatz v2.2 + familia de malware WellMess
5. Señales financieras: uso de BTC mixer (ChipMixer, 2024-03)
```

### Ejemplo 4: Geolocalización de imagen

**Solicitud del usuario:**
```
Geolocaliza esta imagen — muestra una terraza de café con palmeras.
```

**Respuesta del agente:**
```
[Phase 0] Extracción EXIF → sin GPS, sin fingerprint de cámara (eliminado al subir a redes).
[Phase 1] Reverse-image search (§20) → matches de TinEye en Barcelona y Lisboa; Yandex → Mallorca.
[Phase 2] Análisis de vegetación (§19) → Phoenix canariensis (palmera canaria) — clima mediterráneo.
[Phase 3] Análisis de sombras → 14:23 hora solar local, azimut del sol 215°, altitud 52° → caja candidata: 35°N–42°N, 5°O–15°E.
[Phase 4] Cronolocalización (§19) → letrero de tienda "CaixaBank" (Cataluña/España), "padaria" (portugués) ausente → España.
[Phase 5] Geolocalización final: 41.3851° N, 2.1734° E (Barcelona, distrito El Born) — confianza: FIRM (5 señales corroborantes).
```

### Ejemplo 5: Caza de secretos

**Solicitud del usuario:**
```
Escanea este repositorio en busca de credenciales filtradas antes de publicarlo.
```

**Respuesta del agente:**
```
[Phase 0] Inicialización: bash scripts/lint.sh && python3 scripts/secret_scan.py ./
[Phase 1] Alineación de catálogo verificada (58 patrones × 58 entradas, espejo byte-exacto).
[Phase 2] Resultados del escaneo: 3 credenciales encontradas.

Filtraciones encontradas: 3
1. [CRÍTICO] AWS Access Key (AKIA...) — references/regex-catalog.md:142
2. [ALTO] Personal Access Token de GitHub (ghp_...) — scripts/build.sh:42
3. [MEDIO] Webhook de Slack (https://hooks.slack.com/...) — .env.example:8

Todos los hallazgos están documentados en references/regex-catalog.md y deben rotarse según references/reporting-bugbounty.md.
```

### Ejemplo 6: Generación de reporte de bug-bounty

**Solicitud del usuario:**
```
Encontré un XSS en https://example.com — genera un reporte profesional de bug-bounty.
```

**Respuesta del agente:**
```
[Step 0.0] Compuerta de autorización — alcance confirmado con el programa.
[Phase 1] Verificación (PoC, payload, impacto) — 2 confirmaciones independientes.
[Phase 2] Scoring CVSS 4.0: 6.1 (Medio) — XSS reflejado vía parámetro 'q'.
[Phase 3] Mapeo: CWE-79, OWASP A03:2021 Injection.
[Phase 4] Persistencia de resultado (§50) — findings.json guardado en /home/user/recon/.
[Phase 5] Generación de reporte (§53) — plantilla de references/reporting-bugbounty.md.

Secciones del reporte: Título, Resumen, Severidad, Pasos para Reproducir, Impacto, Remediación, Referencias.

Ejemplo de salida:
{
  "title": "XSS Reflejado en /search?q=",
  "severity": "MEDIUM",
  "cvss_v4": "CVSS:4.0/AV:N/AC:L/AT:P/PR:N/UI:P/VC:L/VI:L/VA:N/SC:L/SI:L/SA:N",
  "evidence": ["poc.html", "screenshot.png"],
  "queries_executed": 12,
  "fallback_used": "archive.today"
}
```

## 📖 Capacidades de la skill

### Reconocimiento (§0–§9)

| Capacidad | Descripción |
|---|---|
| Planificación de investigación | Compuerta de autorización, alcance, plantillas de threat-model, presupuesto de sub-agentes |
| Pipeline de cinco etapas | Descubrimiento de semilla → Expansión de activos → Enriquecimiento → Análisis de exposición → Reporte |
| Modelo de grafo de activos | 38 tipos de activo, 23 tipos de aristas, procedencia tipada, serialización JSON |
| Enumeración de subdominios | crt.sh, HackerTarget, DNS-over-HTTPS, enumerador Cloudflare, fallback RDAP |
| Tejido de identidad | Fingerprinting de SSO/IdP, RDAP, fingerprints de navegador, correlación WHOIS |
| Superficie de APIs | Descubrimiento Swagger/OpenAPI, introspección GraphQL, clasificación de endpoints |
| Análisis profundo JS | Rutas de bundlers, detección de sourcemaps, escaneo de catálogo de secretos |
| Móvil/Nube | Detección Android/iOS/RN/Flutter, enumeración de buckets, probing K8s |

### Brechas y vulnerabilidades (§14–§16)

| Capacidad | Descripción |
|---|---|
| Correlación de brechas | 10 fuentes (HudsonRock, HIBP, DeHashed, IntelX, Lighthouse, LeakCheck…) |
| Stealer-log intel | API HudsonRock Cavalier, pivotes de credenciales de infostealer |
| Evasión WAF/CDN | 8 técnicas de descubrimiento del origen (historial DNS, cert transparency, bypass SNI…) |
| Priorización de vulns | Boost CISA KEV +50, boost EPSS +30, tiers P0–P3 |

### Personas y email/teléfono (§17–§18)

| Capacidad | Descripción |
|---|---|
| Auditoría de email | Análisis profundo DMARC/SPF/DKIM, forensia de cabeceras, módulos 17.5/17.6/17.7 |
| Intel de teléfono | Cobertura de 220+ países, inferencia de operador consciente de MNP, lookup WhatsApp/Telegram |
| Enumeración de username | 640+ sitios, coordinación Maigret/Wilson/Holehe, filtrado de falsos positivos |
| Investigación de personas | Matriz de correlación, compuertas anti-alucinación, scoring de confianza |
| Intel corporativa | Registros empresariales de 220+ países (§22.3, §22.4 Asia-Pacífico, §22.5 MENA, §22.6 África) |

### GEOINT y forensia (§19–§20)

| Capacidad | Descripción |
|---|---|
| Geolocalización de imagen | Sombras/cronolocalización, vegetación, letreros, EXIF |
| Forensia de video | Extracción de keyframes, EXIFTool, InVID/WeVerify, OCR/letreros |
| Reverse image | 10+ motores (TinEye, Yandex, Bing, Google, Baidu, SauceNAO…) |
| Medios sintéticos | C2PA, artefactos GAN/propagación, lip-sync, dominio de frecuencia |
| Marítimo/Aéreo/Vehicular | AIS/cámaras de puerto, Flightradar24/ADS-B, reconocimiento de placas |

### Amenazas y dark web (§21–§23)

| Capacidad | Descripción |
|---|---|
| Trazabilidad cripto | Wallets multi-cadena, DeFi, trazado de mixers, perfilado de exchanges |
| Actor de amenaza | Flujo de 7 pasos, disciplina de atribución, 20+ pivotes por país |
| Dark web | Descubrimiento Tor, OSINT Telegram (50+ herramientas), reconocimiento Discord |
| OPSEC | Plantillas de threat-model, anti-correlación, higiene de identidad |

### Reportes y flujo (§24–§26, §32–§41)

| Capacidad | Descripción |
|---|---|
| Factibilidad de phishing | Metodología de shortlist, matriz SPF/DMARC, plantillas de pretexto |
| Técnicas avanzadas | gRPC/WebSocket, serverless, WebRTC, fingerprinting de WAF |
| Colaboración/SaaS | Descubrimiento en Notion, Confluence, Slack/Discord/Telegram |
| Reporte de bug-bounty | Resumen ejecutivo, CVSS 4.0, plantillas de hallazgo, persistencia |
| Protocolos de investigación | Compuertas anti-alucinación, freshness scoring, detección de contradicciones |
| Confianza de coincidencia | Taxonomía CONFIRMED / FIRM / TENTATIVE / UNCORROBORATED |

## 🔧 Estructura de la skill

```
OSINT-Skill/
├── SKILL.md                              # Definición de la skill (4.997 palabras / 5.000 de presupuesto)
├── references/                           # 15 archivos de referencia (~6.000 líneas total)
│   ├── recon-pipeline.md                 # Pipeline de 5 etapas + modelo de grafo de activos
│   ├── identity-api-cloud.md             # Tejido de identidad, superficie API, JS profundo, móvil/nube
│   ├── breach-waf-vuln.md                # Correlación de brechas, bypass WAF, priorización de vulns
│   ├── email-phone.md                    # Auditoría email, intel telefónica, lookup consciente de MNP
│   ├── people-investigation.md           # Enumeración de usernames, SOCMINT, persona/empresa
│   ├── geoint-forensics.md               # GEOINT, reverse image, detección de medios sintéticos
│   ├── crypto-threat-darkweb.md          # Trazabilidad cripto, actores de amenaza, dark web, Telegram
│   ├── phishing-advanced.md              # Factibilidad phishing, técnicas avanzadas, SaaS
│   ├── regex-catalog.md                  # 59 patrones etiquetados, espejo byte-exacto de secret_scan.py
│   ├── reporting-bugbounty.md            # Plantillas bug-bounty, persistencia de resultados
│   ├── investigation-protocols.md        # Compuertas anti-alucinación, freshness, contradicciones
│   ├── wordlists.md                      # 640+ usernames, prefijos de bucket, fingerprints CVE
│   ├── validators.md                     # 22 endpoints validadores de API, script de auditoría batch
│   └── sources.md                        # Catálogo de 76 fuentes con niveles de fiabilidad
├── scripts/                              # 2 scripts utilitarios (solo stdlib)
│   ├── lint.sh                           # Linter portable — 7 chequeos
│   └── secret_scan.py                    # Scanner byte-exacto — 58 patrones de secretos
└── README.md / README.es.md              # Este archivo (English / Español)
```

## 🎓 Frases disparadoras

La skill se activa cuando el usuario dice (o escribe en cualquier idioma — ver Regla de Adaptación de Idioma):

- "investiga a [persona / empresa / dominio]"
- "OSINT sobre [objetivo]"
- "encuentra perfiles sociales de [nombre]"
- "mapea la superficie de ataque de [dominio]"
- "verifica brechas para [email]"
- "geolocaliza esta imagen"
- "verifica si esta imagen es un deepfake"
- "rastrea esta dirección de wallet"
- "investiga al actor de amenaza [grupo]"
- "encuentra [buckets S3 / Redis / bases de datos] expuestos"
- "XSS en [dominio]"
- "genera un reporte de bug-bounty"
- "audita este endpoint de API"
- "recon de [dominio]"
- "qué está expuesto en [IP]"
- "enumeración de subdominios"
- "investigación en redes sociales"
- "buscando a [número de teléfono]"
- "WHOIS de [dominio]"
- "búsqueda en dark-web para [handle]"

## ⚠️ Limitaciones

1. **La autorización es obligatoria** — la skill rechaza cualquier investigación sin una compuerta documentada §1 de Postura de Autorización y Legalidad.
2. **Las consultas en vivo requieren acceso a red** — las fuentes offline incluidas se limitan a `references/wordlists.md` y `references/regex-catalog.md`.
3. **Algunas APIs de pago están referenciadas pero no incluidas** — HudsonRock Cavalier, DeHashed, IntelX requieren sus propias claves.
4. **La geolocalización es heurística, no forense** — los niveles de confianza (FIRM/TENTATIVE) reflejan corroboración de fuentes, no certeza legal.
5. **La detección de medios sintéticos está en evolución** — los chequeos GAN/propagación/lip-sync producen indicadores, no pruebas.
6. **La atribución de actores de amenaza es probabilística** — los pivotes por país son señales, no certezas; evita afirmaciones sensacionalistas.
7. **La superficie de ataque móvil es solo referencia** — el análisis dinámico real requiere Frida/Objection sobre un dispositivo real.
8. **Los reportes de bug-bounty son plantillas** — requieren revisión humana antes de enviarlos a un programa.
9. **El nombre de carpeta "OSINT-Skill"** dispara un error `"Invalid skill name"` al subir a plataformas estrictas; empaqueta como `osint-skill` para esos casos.

## 📚 Alineación con estándares

La skill se alinea con:

- **OWASP MASTG / MASVS** — Testing de Seguridad de Aplicaciones Móviles (referenciado en sección de superficie móvil)
- **MITRE ATT&CK** — Atribución de actores de amenaza y mapeo de kill-chain
- **NIST SP 800-86** — Guía de integración de técnicas forenses en respuesta a incidentes
- **CVSS 4.0** — Common Vulnerability Scoring System (usado en reportes de bug-bounty)
- **CISA KEV + EPSS** — Priorización de vulnerabilidades con evidencia de explotación
- **Anthropic Agent Skills spec** — Frontmatter de SKILL.md (name, description, metadata), identidad carpeta-nombre

## 🔐 OPSEC y ética

| Principio | Aplicación |
|---|---|
| Compuerta de autorización | §1 obligatoria antes de cualquier consulta; documentada en §1.1 |
| Solo fuentes públicas por defecto | §1.2; fuentes pagas/con credenciales requieren compuerta explícita |
| Compuerta anti-alucinación | §2.2 — 2+ fuentes independientes para FIRM; 3+ para CONFIRMED |
| Procedencia de fuentes | Cada hallazgo lleva `[Nombre de Fuente | URL] → [hallazgo] (confianza)` |
| Sin stalking/acoso | §1.3 — rechaza consultas que apunten a individuos privados sin consentimiento |
| Cumplimiento legal | §1.4 — respeta CFAA, GDPR, CCPA y leyes de jurisdicción local |
| Higiene de credenciales | Nunca loguear, almacenar o mostrar credenciales; rotar al detectar |

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas! Revisa el directorio [`references/`](references/) para áreas que necesitan expansión. Ejecuta `bash scripts/lint.sh` antes de cada commit — el suite exige integridad del namespace, resolución de cross-references, espejo byte-exacto del catálogo y presupuestos de tamaño.

## 📄 Licencia

Apache License 2.0 — Ver [LICENSE](LICENSE) para detalles.

## 👨‍💻 Autor

**Jaime Restrepo — DragonJAR** — [https://www.DragonJAR.org](https://www.DragonJAR.org)

[Expertos en servicios de seguridad informática, validación proactiva y seguridad ofensiva.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
