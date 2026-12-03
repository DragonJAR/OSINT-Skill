#!/usr/bin/env python3
"""Validate local Markdown file targets and their heading fragments."""
from functools import lru_cache
from pathlib import Path
import re
import sys
import tempfile
from urllib.parse import unquote

from markdown_utils import anchors, local_links


def validate(root):
    root = Path(root).resolve()
    paths = [path for path in (root / "SKILL.md", root / "README.md", root / "README.es.md") if path.is_file() and not path.is_symlink()]
    paths += sorted(
        path for path in (root / "references").rglob("*.md")
        if not path.is_symlink()
    )
    if not paths:
        raise ValueError("no canonical Markdown files found")

    @lru_cache(maxsize=None)
    def target_anchors(destination):
        return anchors(destination.read_text(encoding="utf-8"))

    errors = []
    for path in paths:
        for number, raw in local_links(path.read_text(encoding="utf-8")):
            if raw.startswith("#undefined-reference:"):
                errors.append(f"{path.relative_to(root)}:{number}: undefined Markdown reference '{raw.split(':', 1)[1]}'")
                continue
            target = raw.strip()
            if not target:
                continue
            if target.startswith("#"):
                destination = path
                fragment = target[1:]
            else:
                if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", target):
                    continue
                destination_text, _, fragment = target.partition("#")
                destination = path.parent / unquote(destination_text)
                try:
                    destination.resolve().relative_to(root)
                except ValueError:
                    errors.append(f"{path.relative_to(root)}:{number}: local Markdown link escapes skill root '{raw}'")
                    continue
            if destination.is_symlink():
                errors.append(f"{path.relative_to(root)}:{number}: symbolic Markdown link is not allowed '{raw}'")
            elif not destination.is_file():
                errors.append(f"{path.relative_to(root)}:{number}: broken local Markdown link '{raw}'")
            elif fragment and unquote(fragment) not in target_anchors(destination):
                errors.append(
                    f"{path.relative_to(root)}:{number}: missing Markdown fragment '{fragment}' in {destination.name}"
                )
    return errors


def self_test():
    cases = (
        ("Read [the guide](references/guide(v2).md)", ["references/guide(v2).md"]),
        ("[missing][target]\n\n[target]: references/missing.md", ["references/missing.md"]),
        ("[shortcut]\n\n[shortcut]: references/other.md", ["references/other.md"]),
        ("[missing][]\n\n[missing]: references/collapsed.md", ["references/collapsed.md"]),
        ("[missing][absent]", ["#undefined-reference:absent"]),
        ("```text\n[x]: references/missing.md\n```\n\n[x][]", ["#undefined-reference:x"]),
        ("`[CC][NDC][SN]`", []),
        ("`[CC][NDC][SN]`\n[NDC]\n\n[NDC]: references/ndc.md", ["references/ndc.md"]),
        ("```text\n[ignored](references/missing.md)\n```", []),
        ("<!-- [ignored](references/missing.md) -->", []),
        ("[ok](references/ok.md) <!-- [ignored](references/missing.md) -->", ["references/ok.md"]),
        (
            "[split](\n  references/guide(v2).md\n  \"A\n  title\"\n)",
            ["references/guide(v2).md"],
        ),
        ("`[x](\nreferences/missing.md\n)`", []),
        ("[one [two]](references/nested.md) [two](<references/space name.md>)", [
            "references/nested.md", "references/space name.md"
        ]),
        ("[x][target]\n\n[target]: <references/guide(v2).md>\n  \"A\n  title\"", [
            "references/guide(v2).md"
        ]),
        ("[first](references/shared.md) [second](references/shared.md)", ["references/shared.md"]),
        (
            "[split](\n references/guide(v2).md\n)\n\n[unused]: references/unused.md",
            ["references/guide(v2).md", "references/unused.md"],
        ),
    )
    for text, expected in cases:
        actual = [raw for _, raw in local_links(text)]
        if actual != expected:
            raise RuntimeError(f"Markdown link regression: {text!r}: {actual}")
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        (root / "references").mkdir()
        (root / "references" / "space name.md").write_text("# Space Heading\n", encoding="utf-8")
        (root / "SKILL.md").write_text(
            "[guide](<references/space name.md#space-heading>)\n\n[guide][]\n\n[guide]: <references/space name.md>\n",
            encoding="utf-8",
        )
        errors = validate(root)
        if errors:
            raise RuntimeError(f"Markdown space destination regression: {errors}")

    if anchors(
        '## C#\n\n## Read [the guide](guide.md)\n\n<a id="custom"></a>\n'
        '```html\n<a id="fenced"></a>\n```\n'
        '<!-- <a id="commented"></a> -->\n'
        '`<a id="code"></a>`\n'
        '<a id="encoded&amp;anchor"></a>'
    ) != {"c", "read-the-guide", "custom", "encoded&anchor"}:
        raise RuntimeError("Markdown anchor regression")
    print("link checker self-test passed")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        sys.exit(0)
    if len(sys.argv) != 2:
        print("Usage: check_links.py [--self-test | skill-directory]", file=sys.stderr)
        sys.exit(2)
    try:
        errors = validate(sys.argv[1])
    except (OSError, UnicodeError, ValueError) as error:
        print(error, file=sys.stderr)
        sys.exit(2)
    if errors:
        print("\n".join(errors))
        sys.exit(1)
    print("All local Markdown links and heading fragments resolve")
