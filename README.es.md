# OSINT-Skill

[![Licencia](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Versión](https://img.shields.io/badge/versi%C3%B3n-2.6.0-green.svg)](SKILL.md)
[![Autor](https://img.shields.io/badge/autor-Jaime%20Restrepo%E2%80%94DragonJAR-orange.svg)](https://www.DragonJAR.org)
[![English](https://img.shields.io/badge/read%20in-English-blue.svg)](README.md)

> Skill de OSINT de clase mundial para agentes de IA. Pipelines de reconocimiento, tejido de identidad, inteligencia de brechas, caza de secretos, investigación de email/teléfono, SOCMINT, GEOINT/forensia, trazabilidad cripto, actores de amenaza, dark web, evasión de WAF, priorización de vulns, factibilidad de phishing, supply chain y reporte de bug-bounty — agent-agnostic, DRY, con compuertas anti-alucinación.

## Instalación

```bash
# Claude Code / OpenCode
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill
```

El campo `name:` es `osint-skill` (kebab-case, como exige la guía de Agent Skills de Anthropic). La carpeta del repo conserva su nombre histórico; la carpeta empaquetada coincide exactamente. Los README y los metadatos locales `.atl/` quedan excluidos.

## Requisitos

| Capacidad | ¿Obligatoria? | Propósito |
|---|---|---|
| **Search** (cualquier tool que devuelva SERPs) | sí | Consultas OSINT en vivo |
| **Page-Read** (obtener URL y devolver texto) | sí | Verificación de fuentes, recuperación de archivos |
| `python3` (solo stdlib) | para el scanner | `scripts/secret_scan.py` |
| `bash 3.2+` | para el linter | `scripts/lint.sh` (sin utilidades GNU-only) |
| Internet | sí | Datos en vivo, páginas archivadas |

Mapea tus tools a estas capacidades — Claude Code usa `WebSearch`/`WebFetch`, OpenAI usa `web_search`/`web_browser`, Gemini usa `google_search_retrieval`/`url_context`, los MCP servers exponen nombres `mcp::*`. Ver SKILL.md §0.0 para el Capability Registry agent-agnostic.

## Uso

Pide al agente investigar. La skill maneja autorización, enrutamiento y verificación:

```
Encuentra perfiles sociales y exposición en brechas para john.smith@gmail.com
Mapea la superficie de ataque de example.com
Geolocaliza esta imagen (Palma de Mallorca, junio 2024)
Rastrea el wallet 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
Investiga al actor de amenaza APT-29 — atribución y campañas recientes
Genera un reporte de bug-bounty para el XSS que encontré en https://example.com/search?q=
```

## Pruebas

**Tests de disparo** (¿la skill carga?):
- Debe dispararse: "investiga a esta persona", "mapea la superficie de ataque de example.com", "verifica si este correo fue filtrado", "geolocaliza esta foto", "rastrea este wallet", "busca todo de [persona]"
- NO debe dispararse: "escribe una regla Sigma para este log" (defensivo), "explota esta SQLi" (ofensivo — rechazado por la compuerta de autorización), "depurar mi script Python"

**Tests de humo** (¿el paquete está sano?):

```bash
bash scripts/smoke_test.sh
```

Cada hallazgo se documenta con **fuente, URL y nivel de confianza** (CONFIRMED / FIRM / TENTATIVE). Dos fuentes independientes = FIRM; tres o más corroboraciones independientes = CONFIRMED.

## Seguridad

Esta skill rechaza cualquier investigación sin compuerta de autorización documentada (§1). No ayuda con recolección ilegal, acceso no autorizado, doxxing ni stalking.

## Repo

```
OSINT-Skill/
├── SKILL.md                              # Definición de la skill (<5.000 palabras)
├── references/                           # 16 archivos de referencia
├── scripts/lint.sh                       # Linter portable — 10 chequeos
├── scripts/smoke_test.sh                 # Tests de humo (lint, scanner, presupuestos, sonda, empaquetado)
├── scripts/package_strict.sh             # Empaquetador kebab-case para plataformas estrictas (osint-skill-strict.zip)
├── scripts/check_sources.sh              # Sonda de endpoints en vivo (ALIVE/BLOCKED/FLAKY/DEAD/UNREACHABLE)
├── scripts/secret_scan.py                # Scanner byte-exacto — 62 patrones de secretos
├── README.md / README.es.md              # English / Español
└── LICENSE
```

## Licencia

Apache License 2.0.

**Jaime Restrepo — DragonJAR** — [DragonJAR.org](https://www.DragonJAR.org)

> **Sobre la organización:** DragonJAR ([dragonjar.org](https://www.DragonJAR.org)) es la comunidad de seguridad informática de la que es parte este proyecto; la persona detrás de la skill es Jaime Restrepo.

[Experts in IT security services, proactive validation, and offensive security.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
