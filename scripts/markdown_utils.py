#!/usr/bin/env python3
"""Shared, dependency-free Markdown scanning primitives for repository checks."""
from bisect import bisect_right
from html import unescape
from pathlib import Path
import re
import sys


FENCE = re.compile(r"^\s*(`{3,}|~{3,})(.*)$")
HEADING = re.compile(r"^\s{0,3}(#{1,6})[ \t]+(.+?)\s*$")
SETEXT = re.compile(r"^\s{0,3}(=+|-+)\s*$")
HTML_ANCHOR = re.compile(r"""\b(?:id|name)\s*=\s*["']([^"']+)["']""", re.I)
HTML_COMMENT = re.compile(r"<!--.*?(?:-->|\Z)", re.S)
AUTOLINK = re.compile(r"<[A-Za-z][A-Za-z0-9+.-]{1,31}:[^<>\s]*>|<[^<>\s@]+@[^<>\s@]+>")
DEFINITION_START = re.compile(r"(?m)^ {0,3}\[([^\]\n]+)\]:")


def visible_text(value):
    """Render the inline constructs relevant to heading text, without a browser."""
    value = re.sub(r"<[^>]*>", "", value)
    value = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"!?\[([^\]]*)\]\[[^\]]*\]", r"\1", value)
    return unescape(value)


def slug(value):
    value = visible_text(value).strip().lower()
    value = re.sub(r"\s+#+\s*$", "", value)
    value = re.sub(r"[^\w\s-]", "", value, flags=re.UNICODE)
    return re.sub(r"\s+", "-", value).strip("-")


def document_lines(text, mask_fences=True):
    """Mask comments and optionally fenced blocks, preserving offsets and endings."""
    characters = list(text)
    for match in HTML_COMMENT.finditer(text):
        _blank(characters, match.start(), match.end())
    if not mask_fences:
        return "".join(characters)
    masked = "".join(characters)
    characters = list(masked)
    fence = None
    offset = 0
    for line in masked.splitlines(keepends=True):
        content = line.rstrip("\r\n")
        marker = FENCE.match(content)
        if marker:
            token, info = marker.groups()
            if fence is None:
                fence = token
            elif token[0] == fence[0] and len(token) >= len(fence) and not info.strip():
                fence = None
            _blank(characters, offset, offset + len(content))
        elif fence is not None:
            _blank(characters, offset, offset + len(content))
        offset += len(line)
    return "".join(characters)


def heading_lines(text):
    """Yield (line_number, heading_text) outside fences, including Setext headings."""
    previous = None
    for number, line in enumerate(document_lines(text).splitlines(), 1):
        match = HEADING.match(line)
        if match:
            yield number, match.group(2)
            previous = None
            continue
        underline = SETEXT.match(line)
        if underline and previous and previous[1].strip():
            yield previous[0], previous[1]
        previous = (number, line) if line.strip() else None


def anchors(text):
    result = set()
    for _, heading in heading_lines(text):
        base = slug(heading)
        candidate, suffix = base, 1
        while candidate in result:
            candidate = f"{base}-{suffix}"
            suffix += 1
        result.add(candidate)
    visible = _mask_markdown(document_lines(text))
    result.update(unescape(match) for match in HTML_ANCHOR.findall(visible))
    return result


def _blank(characters, start, end):
    for index in range(start, end):
        if characters[index] not in "\r\n":
            characters[index] = " "


def _is_escaped(text, index):
    slashes = 0
    index -= 1
    while index >= 0 and text[index] == "\\":
        slashes += 1
        index -= 1
    return slashes % 2 == 1


def _mask_code_spans(text):
    characters = list(text)
    index = 0
    while index < len(text):
        if text[index] == "`" and not _is_escaped(text, index):
            end = index + 1
            while end < len(text) and text[end] == "`":
                end += 1
            width = end - index
            cursor = end
            closed = False
            while cursor < len(text):
                opening = text.find("`", cursor)
                if opening < 0:
                    break
                closing = opening + 1
                while closing < len(text) and text[closing] == "`":
                    closing += 1
                if closing - opening == width:
                    _blank(characters, index, closing)
                    index = closing
                    closed = True
                    break
                cursor = closing
            if not closed:
                # An unmatched delimiter is literal Markdown; always advance.
                index = end
            continue
        index += 1
    return "".join(characters)


def _mask_markdown(text):
    """Mask comments, fences, code spans, and autolinks, preserving offsets."""
    masked = _mask_code_spans(document_lines(text))
    characters = list(masked)
    index = 0
    while index < len(masked):
        if masked[index] == "<" and not _is_escaped(masked, index):
            match = AUTOLINK.match(masked, index)
            if match:
                _blank(characters, index, match.end())
                index = match.end()
                continue
        index += 1
    return "".join(characters)


def _skip_space(text, start):
    """Skip spaces/tabs and at most one line ending."""
    index = start
    line_endings = 0
    while index < len(text):
        char = text[index]
        if char in " \t":
            index += 1
        elif char in "\r\n":
            if line_endings:
                break
            if char == "\r" and index + 1 < len(text) and text[index + 1] == "\n":
                index += 2
            else:
                index += 1
            line_endings += 1
        else:
            break
    return index, index > start


def _parse_destination(text, start, inline):
    if start >= len(text):
        return None
    if text[start] == "<":
        index = start + 1
        while index < len(text):
            char = text[index]
            if char in "\r\n<":
                return None
            if char == "\\" and index + 1 < len(text):
                index += 2
                continue
            if char == ">":
                return text[start + 1:index], index + 1
            index += 1
        return None

    depth = 0
    index = start
    while index < len(text):
        char = text[index]
        if char == "\\" and index + 1 < len(text):
            index += 2
            continue
        if char.isspace():
            break
        if char == "(":
            depth += 1
        elif char == ")":
            if inline and depth == 0:
                break
            if depth == 0:
                return None
            depth -= 1
        index += 1
    if depth:
        return None
    return text[start:index], index


def _parse_title(text, start):
    if start >= len(text) or text[start] not in "\"'(":
        return None
    closing = ")" if text[start] == "(" else text[start]
    index = start + 1
    while index < len(text):
        char = text[index]
        if char == "\\" and index + 1 < len(text):
            index += 2
            continue
        if char == closing:
            return index + 1
        index += 1
    return None


def _parse_inline_link(text, start):
    index, _ = _skip_space(text, start + 1)
    destination = _parse_destination(text, index, inline=True)
    if destination is None:
        return None
    raw, index = destination
    index, has_space = _skip_space(text, index)
    if has_space:
        title_end = _parse_title(text, index)
        if title_end is not None:
            index, _ = _skip_space(text, title_end)
    if index < len(text) and text[index] == ")":
        return raw, index + 1
    return None


def _parse_label(text, start, allow_nested):
    if start >= len(text) or text[start] != "[":
        return None
    depth = 1
    index = start + 1
    while index < len(text):
        char = text[index]
        if char == "\\" and index + 1 < len(text):
            index += 2
            continue
        if char == "[":
            if not allow_nested:
                return None
            depth += 1
        elif char == "]":
            depth -= 1
            if depth == 0:
                return text[start + 1:index], index + 1
        index += 1
    return None


def _normalize_label(label):
    return " ".join(label.split()).casefold()


def _parse_definition(text, start):
    match = DEFINITION_START.match(text, start)
    if not match:
        return None
    destination_start = match.end()
    if destination_start >= len(text) or text[destination_start] in "\r\n":
        return None
    destination_start, _ = _skip_space(text, destination_start)
    destination = _parse_destination(text, destination_start, inline=False)
    if destination is None:
        return None
    raw, destination_end = destination
    if not raw and text[destination_start] != "<":
        return None

    title_start, has_space = _skip_space(text, destination_end)
    title_end = _parse_title(text, title_start) if has_space else None
    if title_end is not None:
        while title_end < len(text) and text[title_end] in " \t":
            title_end += 1
        if title_end == len(text) or text[title_end] in "\r\n":
            return _normalize_label(match.group(1)), raw, start, title_end

    # Without a title, only the remainder of the destination line may follow it.
    end = destination_end
    while end < len(text) and text[end] in " \t":
        end += 1
    if end == len(text) or text[end] in "\r\n":
        return _normalize_label(match.group(1)), raw, start, end
    return None


def local_links(text):
    """Yield (line, raw_destination) for inline and explicit-label reference links."""
    masked = _mask_markdown(text)
    line_starts = [0]
    line_starts.extend(match.end() for match in re.finditer("\n", masked))

    definitions = {}
    definition_spans = []
    covered_until = 0
    for start in line_starts:
        if start < covered_until:
            continue
        definition = _parse_definition(masked, start)
        if definition:
            label, raw, _, end = definition
            definitions[label] = (bisect_right(line_starts, start), raw)
            definition_spans.append((start, end))
            covered_until = end

    characters = list(masked)
    for start, end in definition_spans:
        _blank(characters, start, end)
    masked = "".join(characters)

    pending = []
    used_destinations = set()
    index = 0
    while index < len(masked):
        if masked[index] != "[" or _is_escaped(masked, index):
            index += 1
            continue
        label = _parse_label(masked, index, allow_nested=True)
        if label is None:
            index += 1
            continue
        raw_label, after_label = label
        number = bisect_right(line_starts, index)

        if after_label < len(masked) and masked[after_label] == "(":
            inline = _parse_inline_link(masked, after_label)
            if inline:
                raw, index = inline
                if raw not in used_destinations:
                    used_destinations.add(raw)
                    yield number, raw
                continue

        if after_label < len(masked) and masked[after_label] == "[":
            reference = _parse_label(masked, after_label, allow_nested=False)
            if reference:
                explicit_label, index = reference
                pending.append((number, _normalize_label(explicit_label or raw_label)))
                continue

        # A shortcut reference resolves only when its definition exists.
        normalized = _normalize_label(raw_label)
        if normalized in definitions:
            pending.append((number, normalized))
            index = after_label
            continue
        index += 1

    for number, label in pending:
        if label not in definitions:
            yield number, f"#undefined-reference:{label}"
        elif definitions[label][1] not in used_destinations:
            used_destinations.add(definitions[label][1])
            yield definitions[label][0], definitions[label][1]
    for _, raw in definitions.values():
        # Unused definitions still own a local target; used references already yielded it.
        if raw not in used_destinations:
            yield 0, raw


def prose_lines(text, prose_info=None):
    """Yield visible prose lines outside fences, including marked prose fences."""
    prose_info = {""} if prose_info is None else prose_info
    fence = None
    check = False
    visible_lines = document_lines(text, mask_fences=False).splitlines()
    for number, line in enumerate(text.splitlines(), 1):
        marker = FENCE.match(visible_lines[number - 1])
        if marker:
            token, info = marker.groups()
            info = info.strip().split()[0].lower() if info.strip() else ""
            if fence is None:
                fence = token
                check = info in prose_info
            elif token[0] == fence[0] and len(token) >= len(fence) and not info:
                fence = None
                check = False
            continue
        if fence is None or check:
            yield number, line


def read_text(path):
    return Path(path).read_text(encoding="utf-8")


def normalize_section(value):
    """Normalize a section or range token to the check_routes range contract."""
    value = re.sub(r"\s+", "", value).replace("–", "-").replace("—", "-")
    value = re.sub(r"^(?:§|sections?|stages?)", "", value, flags=re.I)
    value = re.sub(r"(?:§|sections?|stages?)(?=\d)", "", value, flags=re.I)
    return value.replace("§", "")


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if argv == ["--self-test"]:
        cases = (
            ("§40 - §41", "40-41"),
            ("Sections 2.1–§3", "2.1-3"),
            ("Stage 1—Stage 2", "1-2"),
        )
        for raw, expected in cases:
            if normalize_section(raw) != expected:
                raise RuntimeError(f"section normalization regression: {raw}")
        if list(local_links("<!-- [missing](missing.md) -->")):
            raise RuntimeError("comment masking regression")
        if list(heading_lines("```md\n## Fake\n```\n## Real")) != [(4, "Real")]:
            raise RuntimeError("heading fence regression")
        for malformed in ("`", "`` unmatched `"):
            if not _mask_code_spans(malformed):
                raise RuntimeError(f"unmatched code-span regression: {malformed!r}")
        if list(local_links("text ` [link](target.md)\n")) != [(1, "target.md")]:
            raise RuntimeError("unmatched code-span swallowed a following link")
        if _mask_code_spans("`closed` [link](target.md)") != " " * 9 + "[link](target.md)":
            raise RuntimeError("closed code-span masking regression")
        print("Markdown parser self-test passed")
        return 0
    if argv == ["--mask"] and len(argv) == 1:
        text = sys.stdin.read()
        sys.stdout.write(document_lines(text))
        return 0
    print("Usage: markdown_utils.py --self-test | --mask", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
