#!/usr/bin/env python3
"""Check English-authored prose while preserving marked source-language fixtures."""
from pathlib import Path
import re
import sys

from markdown_utils import prose_lines


SPANISH = re.compile(
    r"\b(?:el|la|los|las|del|unos|unas|archivo|archivos|documentación|instalación|"
    r"requisitos|seguridad|licencia|usuario|usuarios|resultados|investigación|"
    r"persona|personas|dominio|dominios|consulta|consultas|buscar|busca|encuentra|"
    r"investiga|rastrea|genera|reporte|informe|evidencia|confianza|hallazgo|hallazgos|"
    r"fuentes|también|puede|pueden|debe|deben|desde|hasta|sobre|entre|cuando|"
    r"dónde|quién|cuál|cómo|más|sólo|porque|aunque|mediante|según|esto)\b",
    re.I,
)
DOMAIN = re.compile(r"\b(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}\b")
URL = re.compile(r"https?://\S+")
COMMENT = re.compile(r"<!--.*?-->")

PROSE_INFO = {"", "text", "plaintext", "markdown", "md"}


def authored_prose(line):
    fixture = bool(re.search(r"<!--\s*language-fixture\s*-->|`language-fixture`", line))
    if fixture:
        return ""
    prose = COMMENT.sub("", line)
    prose = URL.sub("", prose)
    prose = DOMAIN.sub("", prose)
    return prose


def scan_text(text):
    errors = []
    for number, line in prose_lines(text, PROSE_INFO):
        match = SPANISH.search(authored_prose(line))
        if match:
            errors.append((number, match.group(0)))
    return errors


def scan(root):
    paths = [root / "SKILL.md", root / "README.md"]
    paths = [path for path in paths if path.is_file()]
    paths += sorted((root / "references").glob("*.md"))
    paths += sorted((root / "scripts").glob("*.sh"))
    paths += sorted((root / "scripts").glob("*.py"))
    errors = []
    for path in paths:
        if path.name == "check_language.py":
            continue
        for number, value in scan_text(path.read_text(encoding="utf-8")):
            label = value if value == "unterminated fenced block" else f"non-English authored prose: {value}"
            errors.append(f"{path.relative_to(root)}:{number}: {label}")
    return errors, len(paths)


def check_policy(root):
    errors, count = scan(root)
    skill = (root / "SKILL.md").read_text(encoding="utf-8")
    for phrase in (
        "Canonical artifacts are English-only",
        "Runtime replies follow the user",
        "Preserve source-language data",
    ):
        if phrase not in skill:
            errors.append(f"SKILL.md: missing language-policy rule: {phrase}")
    spanish_path = root / "README.es.md"
    if spanish_path.is_file():
        spanish = spanish_path.read_text(encoding="utf-8")
        if not re.search(r"\]\(README\.md(?:#[^)]*)?\)", spanish) or "## Instalación" not in spanish:
            errors.append("README.es.md must be Spanish documentation linking to README.md")
        if "This filename is retained for backward-compatible links" in spanish:
            errors.append("README.es.md must contain Spanish documentation, not an English pointer")
    return errors, count


def self_test():
    cases = (
        ("The resultados were fabricated.", True),
        ("See grr.la for details.", False),
        ("User asks `busca info rápida` <!-- language-fixture -->", False),
        ("User asks `busca info rápida` `language-fixture`", False),
        ("User asks `busca info rápida`", True),
        ("```text\nThe resultados were fabricated.\n```", True),
        ("```text\nThe resultados were fabricated. <!-- language-fixture -->\n```", False),
        ("```python\nresultados = 'source-language fixture'\n```", False),
        ("````text\nThe resultados were fabricated.\n```\n````", True),
        ("````text\nThe resultados were fabricated.\n```", True),
        ("```text\nThe resultados were fabricated.\n````", True),
        ("The resultados were fabricated. <!-- language-fixture-other -->", True),
        ("Use `web_search` for the consulta.", True),
    )
    for text, expected in cases:
        actual = bool(scan_text(text))
        if actual != expected:
            raise AssertionError(f"language fixture regression: {text!r}")
    if not scan_text("```text\nunterminated resultados\n"):
        raise AssertionError("unterminated fenced block was accepted")
    print("language checker self-test passed")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        sys.exit(0)
    if len(sys.argv) != 2:
        print("Usage: check_language.py [--self-test | skill-directory]", file=sys.stderr)
        sys.exit(2)
    root = Path(sys.argv[1]).resolve()
    try:
        errors, count = check_policy(root)
    except (OSError, UnicodeError) as error:
        print(error, file=sys.stderr)
        sys.exit(2)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    print(f"English canonical artifacts verified: {count} files; runtime policy present")
