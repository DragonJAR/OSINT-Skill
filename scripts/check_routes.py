#!/usr/bin/env python3
"""Validate that every advertised investigation route resolves to its owner."""
from pathlib import Path
import re
import sys

from markdown_utils import heading_lines, normalize_section


SECTION = re.compile(r"^§?\s*(\d+(?:\.\d+)*)(?:[.)]|\s|$)")
STAGE = re.compile(r"^Stages?\s+(\d+(?:\.\d+)*)(?:[.)]|\s|$)", re.I)


def version(value):
    return tuple(map(int, value.split(".")))


def compare(left, right):
    width = max(len(left), len(right))
    left = left + (0,) * (width - len(left))
    right = right + (0,) * (width - len(right))
    return (left > right) - (left < right)


def range_sections(first, last, available):
    start, end = version(first), version(last)
    if compare(start, end) > 0:
        raise ValueError(f"reversed route range: {first}-{last}")
    return sorted(
        (item for item in available if compare(version(item), start) >= 0 and compare(version(item), end) <= 0),
        key=version,
    )


def missing_range_siblings(first, last, available):
    """A same-depth numeric range promises every sibling between its endpoints."""
    start, end = version(first), version(last)
    if len(start) != len(end):
        return []
    ordered = range_sections(first, last, available)
    present = set(ordered)
    missing = []
    for number in range(start[-1] + 1, end[-1]):
        candidate = ".".join(map(str, (*start[:-1], number)))
        if candidate not in present:
            missing.append(candidate)
    return missing


def complete_range(first, last, available):
    """Return ordered endpoints, available sections, and missing siblings."""
    ordered = range_sections(first, last, available)
    candidates = set(ordered) | {first, last} | set(missing_range_siblings(first, last, available))
    return sorted(candidates, key=version)


def collect_headings(root):
    headings = {}
    for path in [root / "SKILL.md", *sorted((root / "references").glob("*.md"))]:
        for number, heading in heading_lines(path.read_text(encoding="utf-8")):
            for pattern, prefix in ((SECTION, ""), (STAGE, "stage ")):
                match = pattern.match(heading)
                if match:
                    headings.setdefault(prefix + match.group(1), []).append((path, number))
    return headings


class RouterError(ValueError):
    """Invalid router content, distinct from an unreadable skill tree."""


def route_targets(text):
    """Extract ordered section and Stage targets without duplicating slash lists."""
    targets = []
    patterns = (
        ("§", r"§\s*\d+(?:\.\d+)*(?:\s*[-–—]\s*§?\s*\d+(?:\.\d+)*)?"),
        ("Stage ", r"\bStages?\s+\d+(?:\.\d+)*(?:\s*[-–—]\s*(?:Stages?\s+)?\d+(?:\.\d+)*)?"),
    )
    for label, pattern in patterns:
        targets.extend((label, normalize_section(match.group(0))) for match in re.finditer(pattern, text, re.I))
    return targets


def validate(root):
    root = Path(root).resolve()
    refs = root / "references"
    headings = collect_headings(root)

    lines = (root / "SKILL.md").read_text(encoding="utf-8").splitlines()
    try:
        header_index = next(i for i, line in enumerate(lines) if line.startswith("| Priority | Type |"))
    except StopIteration:
        raise RouterError("router header is missing") from None
    headers = [cell.strip() for cell in lines[header_index].strip("|").split("|")]
    if "Skill Sections" not in headers:
        raise RouterError("router is missing the Skill Sections column")
    column = headers.index("Skill Sections")
    rows = []
    for number, line in enumerate(lines[header_index + 1:], header_index + 2):
        if not re.match(r"^\|\s*\d+\s*\|", line):
            break
        cells = [cell.strip() for cell in line.strip("|").split("|")]
        if len(cells) != len(headers):
            raise RouterError(f"router schema mismatch at line {number}")
        rows.append((int(cells[0]), cells[column]))
    if [priority for priority, _ in rows] != list(range(1, 19)):
        raise RouterError("router must advertise 18 ordered routes")

    errors = []
    for priority, route in rows:
        current = None
        for clause in route.split("; then"):
            clause = clause.strip()
            if not clause:
                errors.append(f"route {priority}: empty route clause")
                continue
            atoms = clause.split("→")
            if any(not atom.strip() for atom in atoms):
                errors.append(f"route {priority}: empty arrow operand in {clause!r}")
            for atom in atoms:
                atom = atom.strip()
                if not atom:
                    continue
                paths = re.findall(r"(?:references/[A-Za-z0-9._/-]+\.md|SKILL\.md)", atom)
                if paths:
                    current = root / paths[0]
                elif re.search(r"in the person file\b", atom, re.I):
                    current = refs / "people-investigation.md"
                if current is None:
                    errors.append(f"route {priority}: no owner file before {atom!r}")
                    continue
                local = re.sub(r"(?:references/[A-Za-z0-9._/-]+\.md|SKILL\.md)", "", atom)
                targets = route_targets(local)
                if not targets:
                    errors.append(f"route {priority}: no section or Stage target in {atom!r}")
                owned = {
                    section for section, locations in headings.items()
                    if any(path == current for path, _ in locations)
                }
                for label, target in targets:
                    first, separator, last = target.partition("-")
                    last = last if separator else first
                    for endpoint in dict.fromkeys((first, last)):
                        key = ("stage " if label == "Stage " else "") + endpoint
                        if key not in owned:
                            errors.append(
                                f"route {priority}: {label}{endpoint} missing in {current.relative_to(root)}"
                            )
                        if first == last:
                            continue
                        try:
                            prefix = "stage " if label == "Stage " else ""
                            comparable = {
                                section[len(prefix):] for section in owned
                                if (section.startswith("stage ") if prefix else not section.startswith("stage "))
                            }
                            sections = range_sections(first, last, comparable)
                            missing = missing_range_siblings(first, last, comparable)
                        except ValueError as error:
                            errors.append(f"route {priority}: {error}")
                            continue
                        if not sections:
                            errors.append(
                                f"route {priority}: empty range {label}{first}-{last} in {current.relative_to(root)}"
                            )
                        for section in missing:
                            errors.append(
                                f"route {priority}: {label}{section} missing inside range "
                                f"{label}{first}-{last} in {current.relative_to(root)}"
                            )
    return errors


def self_test():
    target_cases = (
        ("§18/§34/§33", [("§", "18"), ("§", "34"), ("§", "33")]),
        ("§40-§41", [("§", "40-41")]),
        ("§2.2–§3", [("§", "2.2-3")]),
        ("Stage 1–Stage 2", [("Stage ", "1-2")]),
    )
    for text, expected in target_cases:
        actual = route_targets(text)
        if actual != expected:
            raise RuntimeError(f"route target regression: {text!r}: {actual}")
    if list(heading_lines("```md\n## §999 Fake\n```\n## §1 Real")) != [(4, "§1 Real")]:
        raise RuntimeError("route heading fence regression")
    available = {"39", "40", "40.1", "40.2", "40.10", "41", "41.1", "42"}
    actual = range_sections("40", "41.1", available)
    expected = ["40", "40.1", "40.2", "40.10", "41", "41.1"]
    if actual != expected:
        raise RuntimeError(f"cross-depth range regression: {actual}")
    missing = missing_range_siblings("40.1", "40.4", available)
    if complete_range("40.1", "40.4", available) != ["40.1", "40.2", "40.3", "40.4"]:
        raise RuntimeError("shared range expansion regression")
    if complete_range("40.1", "40.4", {"40.1", "40.4"}) != ["40.1", "40.2", "40.3", "40.4"]:
        raise RuntimeError("shared range expansion dropped missing siblings")
    if complete_range("40.1", "40.3", {"40.1"}) != ["40.1", "40.2", "40.3"]:
        raise RuntimeError("shared range expansion dropped missing endpoints")
    if missing_range_siblings("40.1", "40.4", available) != ["40.3"]:
        raise RuntimeError("missing range sibling was accepted")
    if missing_range_siblings("40.1", "40.2", available):
        raise RuntimeError("complete range was rejected")
    if compare(version("40.10"), version("40.2")) <= 0:
        raise RuntimeError("numeric section comparison regression")
    try:
        range_sections("41.1", "40", available)
    except ValueError:
        pass
    else:
        raise RuntimeError("reversed range was accepted")
    print("route checker self-test passed")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        sys.exit(0)
    if len(sys.argv) != 2:
        print("Usage: check_routes.py [--self-test | skill-directory]", file=sys.stderr)
        sys.exit(2)
    try:
        errors = validate(sys.argv[1])
    except RouterError as error:
        print(error)
        sys.exit(1)
    except (OSError, UnicodeError, ValueError) as error:
        print(error, file=sys.stderr)
        sys.exit(2)
    if errors:
        print("\n".join(errors))
        sys.exit(1)
    print("All 18 routes resolve to existing owner sections and complete ranges")
