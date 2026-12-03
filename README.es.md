# OSINT-Skill

[![Licencia](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Versión](https://img.shields.io/badge/versi%C3%B3n-2.7.0-green.svg)](SKILL.md)
[![Autor](https://img.shields.io/badge/autor-DragonJAR%20SAS-orange.svg)](https://www.DragonJAR.org)
[![English](https://img.shields.io/badge/read%20in-English-blue.svg)](README.md)

> Framework OSINT agnóstico al agente para agentes de IA: reconocimiento, investigación de identidades, inteligencia de brechas, escaneo de secretos, investigación de correo y teléfono, SOCMINT, GEOINT/forensia, trazabilidad de criptomonedas, actores de amenazas, dark web, factibilidad de phishing, cadena de suministro y reportes de bug bounty. La recolección pasiva de fuentes públicas es el comportamiento predeterminado; los sondeos activos requieren autorización específica según `SKILL.md` §1.

## Instalación

```bash
# Convención multiplataforma (Claude Code / OpenCode)
cd ~/.agents/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill

# Directorio de skills personales de Claude Code (equivalente)
cd ~/.claude/skills/
git clone https://github.com/DragonJAR/OSINT-Skill OSINT-Skill
```

**Claude.ai:** genera el paquete de carga y súbelo desde Settings → Capabilities → Skills → Upload skill:

```bash
bash scripts/package_strict.sh   # genera ~/osint-skill-strict.zip por defecto
```

El `name` de la skill es `osint-skill` (kebab-case). La carpeta del repositorio conserva su nombre histórico; la carpeta empaquetada coincide exactamente con el nombre de la skill.

## Requisitos

| Capacidad o herramienta | ¿Obligatoria? | Propósito |
|---|---|---|
| **Search** (devuelve SERPs) | sí | Descubrimiento OSINT en vivo |
| **Page-Read** (obtiene una URL y devuelve texto) | sí | Verificación de fuentes y recuperación de archivos |
| `python3` (solo biblioteca estándar) | para scripts y validadores | Scanner, parsers y pruebas de humo |
| `bash 3.2+` | para scripts locales | Linter, pruebas, empaquetado y sonda de fuentes |
| `curl` | para sondas de fuentes | `scripts/check_sources.sh`; solicitudes de red |
| `zip` + `zipinfo` | para empaquetado estricto | `scripts/package_strict.sh` |
| Internet | para investigaciones en vivo | Datos actuales y páginas archivadas |

Mapea tus herramientas a estas capacidades: Claude Code usa `WebSearch`/`WebFetch`, OpenAI usa `web_search`/`web_browser`, Gemini usa `google_search_retrieval`/`url_context` y los servidores MCP exponen nombres `mcp::*`. Consulta el Paso 0.0 de `SKILL.md` para ver el registro de capacidades agnóstico al agente.

## Uso

Pide al agente que investigue en cualquier idioma. La skill enruta la solicitud, aplica la compuerta de autorización y registra la evidencia. Los artefactos canónicos de la skill están en inglés; las respuestas en tiempo de ejecución y los reportes generados siguen el idioma del usuario. `README.es.md` es la excepción documental en español.

```
Encuentra perfiles sociales y exposición en brechas para john.smith@gmail.com
Mapea la superficie de ataque de example.com
Geolocaliza esta imagen (Palma de Mallorca, junio de 2024)
Rastrea la wallet 1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
Investiga al actor de amenazas APT-29: atribución y campañas recientes
Genera un reporte de bug bounty para el XSS que encontré en https://example.com/search?q=
```

### Confianza e identidad

La confianza, la vinculación de identidades y la vigencia son compuertas independientes. Los umbrales normativos están en `SKILL.md` §2.1–§2.3 y se aplican a cada hallazgo; el número de fuentes por sí solo no prueba una conclusión.

### Contrato del scanner de secretos

`scripts/secret_scan.py` escanea rutas o stdin y emite un objeto JSONL por coincidencia:

```json
{"pattern":"POSTMAN_API","severity":"critical","category":"package_registry","source":"example.txt","line":1,"match_redacted":"PMAK…0000","match_sha256":"<sha256-del-match>"}
```

El catálogo actual contiene **64 patrones etiquetados**: **63 patrones del scanner** y un Microsoft Tenant GUID que solo está en el catálogo, más **10 ayudantes de extracción/identificación**. El catálogo y el scanner coinciden en regex y severidad; los IDs, categorías, orden y ayudantes no son un espejo ejecutable byte a byte. Consulta `references/regex-catalog.md` para el contrato autoritativo.

El scanner aplica las regex a búferes de texto completos limitados a 10 MB, por lo que funcionan los patrones multilínea con `\s`. Las entradas mayores de 10 MB, incluido stdin, se reportan como cobertura incompleta. Los archivos regulares se abren sin seguir symlinks y se validan mediante el descriptor abierto.

El código `0` indica que el escaneo completó el árbol no podado, incluso con entrada vacía. El código `2` indica uso inválido. El código `3` indica cobertura incompleta porque se omitieron rutas o no fueron accesibles, incluidos directorios podados (`.git`, `node_modules`, `dist`, `build` y similares), symlinks y archivos mayores de 10 MB. Una coincidencia regex no prueba que una credencial sea válida. Ejecuta `python3 scripts/secret_scan.py --self-test` para las regresiones del scanner.

### Contrato de empaquetado

`scripts/package_strict.sh` copia únicamente la lista recursiva permitida: `SKILL.md`, `LICENSE`, `references/*.md` y `scripts/*.py`/`scripts/*.sh`. Excluye READMEs, `.atl/`, `.git/`, metadatos de IDE, dotfiles, backups, symlinks y otros tipos de archivo. Sin argumentos escribe `~/osint-skill-strict.zip`; usa `OSINT_PACKAGE_DIR` para elegir otro directorio predeterminado. Un destino explícito debe estar fuera del árbol fuente y no puede ser un directorio existente.

El script inspecciona el ZIP generado y verifica que sus entradas y hashes coincidan exactamente con el staging. También valida la copia temporal final antes del rename atómico. Los archivos locales fuera de la lista permitida nunca entran al paquete.

## Pruebas

**Pruebas de disparo** (¿carga la skill?):
- Debe activarse: "investiga a esta persona", "mapea la superficie de ataque de example.com", "verifica si este correo fue filtrado", "geolocaliza esta foto", "rastrea esta wallet". También `busca todo de [persona]` <!-- language-fixture -->.
- NO debe activarse: "escribe una regla Sigma para este log" (defensivo), "explota esta inyección SQL" (ofensivo; rechazado por la compuerta de autorización), "depura mi script Python".

**Pruebas de humo** (¿el paquete está sano?):

```bash
bash scripts/smoke_test.sh
```

La suite ejerce el linter, incluido el manejo de dependencias que falla de forma cerrada; el scanner, sus canarios y secretos multilínea; los conteos del catálogo y los README; los presupuestos de `SKILL.md`; enlaces y fragmentos; rangos completos de rutas y etapas; la política de idioma con excepción explícita para este README; las clasificaciones offline de la sonda de fuentes; y la higiene del empaquetado estricto. Usa fixtures locales deterministas y no verifica disponibilidad de fuentes en vivo. Ejecuta `bash scripts/lint.sh` para las comprobaciones de integridad más amplias. Cada validador Python y el scanner también ofrecen `--self-test`.

`bash scripts/check_sources.sh` sondea el transporte HTTP y clasifica los endpoints como `ALIVE`, `BLOCKED`, `FLAKY`, `DEAD`, `UNREACHABLE` o `ERROR`. La accesibilidad no establece vigencia, requisitos de autenticación ni validez semántica. Las filas del catálogo no tienen un sello semántico `last_verified`; las observaciones fechadas en otros archivos corresponden solo al transporte. Consulta `references/sources.md`.

## Seguridad

La skill usa fuentes públicas pasivas por defecto. Los sondeos activos y la validación de credenciales requieren autorización específica según `SKILL.md` §1, y deben usar el endpoint autorizado de solo lectura con la mínima exposición del secreto. No autoriza recolección ilegal, acceso no autorizado, doxxing, stalking, explotación ni evasión de controles.

## Estructura del repositorio

```
OSINT-Skill/
├── SKILL.md                              # Definición y enrutamiento de la skill
├── references/                           # 16 archivos de referencia
│   ├── sources.md                        # Niveles de acceso y verificación
│   ├── regex-catalog.md                  # Patrones etiquetados y contrato del scanner
│   ├── validators.md                     # Validación autorizada de solo lectura
│   └── wordlists.md                      # Catálogos pasivos/activos y dorks
├── scripts/
│   ├── lint.sh                           # Linter portable: 12 comprobaciones
│   ├── smoke_test.sh                     # Regresiones comportamentales
│   ├── package_strict.sh                 # Empaquetado estricto con lista permitida
│   ├── check_sources.sh                  # Sonda de transporte HTTP
│   ├── frontmatter.py                    # Parser estricto compartido de frontmatter
│   ├── markdown_utils.py                 # Scanner compartido de fences, enlaces y headings
│   ├── check_routes.py                   # Validador de owners, secciones y etapas
│   ├── check_links.py                    # Validador de archivos y fragmentos Markdown
│   ├── check_language.py                 # Validador de artefactos en inglés y fixtures
│   └── secret_scan.py                    # Scanner JSONL con redacción
├── README.md                             # Documentación canónica en inglés
├── README.es.md                          # Traducción española de la documentación
└── LICENSE
```

## Licencia

Apache License 2.0.

**Jaime Restrepo — DragonJAR** — [DragonJAR.org](https://www.DragonJAR.org)

> **Sobre la organización:** DragonJAR ([dragonjar.org](https://www.dragonjar.org)) es la comunidad de seguridad informática de la que forma parte este proyecto; la persona detrás de la skill es Jaime Restrepo.

[Expertos en servicios de seguridad informática, validación proactiva y seguridad ofensiva.](https://www.dragonjar.org/servicios-de-seguridad-informatica)
