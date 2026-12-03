#!/usr/bin/env python3
"""Parse the supported skill-frontmatter subset without third-party dependencies."""
import argparse
import json
from pathlib import Path
import re
import sys
import tempfile


SCALAR_KEYS = ("name", "description", "compatibility", "license")
JSON_ESCAPES = set('"\\/bfnrt')
HEX_DIGITS = set("0123456789abcdefABCDEF")
KEY = re.compile(r"([A-Za-z_][A-Za-z0-9_-]*):(?:[ \t]|$)")


class FrontmatterError(ValueError):
    """Raised when input does not conform to the supported frontmatter subset."""


def _decode_double_quoted(value, context):
    if len(value) < 2 or value[0] != '"' or value[-1] != '"':
        raise FrontmatterError(f"{context}: expected a double-quoted scalar")
    output = []
    index = 1
    end = len(value) - 1
    while index < end:
        char = value[index]
        if char == '"':
            raise FrontmatterError(f"{context}: unexpected content after quoted scalar")
        if char != "\\":
            if ord(char) < 0x20:
                raise FrontmatterError(f"{context}: unescaped control character")
            output.append(char)
            index += 1
            continue
        index += 1
        if index >= end:
            raise FrontmatterError(f"{context}: unterminated escape sequence")
        escape = value[index]
        if escape in JSON_ESCAPES:
            output.append(json.loads('"\\' + escape + '"'))
            index += 1
        elif escape == "u":
            digits = value[index + 1:index + 5]
            if len(digits) != 4 or any(digit not in HEX_DIGITS for digit in digits):
                raise FrontmatterError(f"{context}: malformed Unicode escape")
            codepoint = int(digits, 16)
            index += 5
            if 0xD800 <= codepoint <= 0xDBFF and value[index:index + 2] == "\\u":
                low_digits = value[index + 2:index + 6]
                if len(low_digits) == 4 and all(digit in HEX_DIGITS for digit in low_digits):
                    low = int(low_digits, 16)
                    if 0xDC00 <= low <= 0xDFFF:
                        codepoint = 0x10000 + ((codepoint - 0xD800) << 10) + low - 0xDC00
                        index += 6
            if 0xD800 <= codepoint <= 0xDFFF:
                raise FrontmatterError(f"{context}: unpaired Unicode surrogate")
            output.append(chr(codepoint))
        else:
            raise FrontmatterError(
                f"{context}: unsupported escape sequence \\{escape}; "
                "only JSON-compatible escapes are supported"
            )
    return "".join(output)


def _parse_scalar(value, context):
    value = value.strip(" \t")
    if not value:
        raise FrontmatterError(f"{context}: missing scalar value")
    if value.startswith('"'):
        return _decode_double_quoted(value, context)
    if value.startswith("'"):
        if len(value) < 2 or value[-1] != "'":
            raise FrontmatterError(f"{context}: unterminated single-quoted scalar")
        decoded = ""
        index = 1
        end = len(value) - 1
        while index < end:
            if value[index] == "'":
                if index + 1 < end and value[index + 1] == "'":
                    decoded += "'"
                    index += 2
                    continue
                raise FrontmatterError(f"{context}: unexpected content after quoted scalar")
            decoded += value[index]
            index += 1
        return decoded
    if value.startswith(("[", "{", "|", ">", "&", "*", "!")):
        raise FrontmatterError(f"{context}: unsupported YAML scalar form")
    if ": " in value or value.endswith(":") or " #" in value:
        raise FrontmatterError(f"{context}: unsupported unquoted scalar form")
    return value


def _parse_known_scalar(value, key, context):
    if key == "description" and not value.lstrip(" \t").startswith(('"', "'")):
        raise FrontmatterError(f"{context}: description must be a single-line quoted string")
    return _parse_scalar(value, context)


def _parse_mapping(lines, start, end, indent, path):
    values = {}
    index = start
    while index < end:
        number = index + 1
        line = lines[index]
        if not line.strip() or line.lstrip(" \t").startswith("#"):
            index += 1
            continue
        leading = line[:len(line) - len(line.lstrip(" \t"))]
        if "\t" in leading:
            raise FrontmatterError(f"{path}:{number}: tabs are not allowed for indentation")
        if len(leading) != indent:
            raise FrontmatterError(f"{path}:{number}: unexpected indentation")
        match = KEY.match(line[indent:])
        if not match:
            raise FrontmatterError(f"{path}:{number}: expected a key-value mapping entry")
        key = match.group(1)
        if key in values:
            raise FrontmatterError(f"{path}:{number}: duplicate key {key!r}")
        value = line[indent + match.end():]
        if key == "metadata" and not value.strip():
            metadata_indent = None
            metadata_end = index + 1
            while metadata_end < end:
                candidate = lines[metadata_end]
                if not candidate.strip() or candidate.lstrip(" \t").startswith("#"):
                    metadata_end += 1
                    continue
                candidate_leading = candidate[:len(candidate) - len(candidate.lstrip(" \t"))]
                if len(candidate_leading) <= indent:
                    break
                if "\t" in candidate_leading:
                    raise FrontmatterError(f"{path}:{metadata_end + 1}: tabs are not allowed for indentation")
                if metadata_indent is None:
                    metadata_indent = len(candidate_leading)
                elif len(candidate_leading) != metadata_indent:
                    raise FrontmatterError(f"{path}:{metadata_end + 1}: inconsistent mapping indentation")
                metadata_end += 1
            if metadata_indent is None:
                values[key] = {}
            else:
                values[key], _ = _parse_mapping(
                    lines, index + 1, metadata_end, metadata_indent, path
                )
            index = metadata_end
            continue
        if value.strip():
            if key in SCALAR_KEYS:
                values[key] = _parse_known_scalar(
                    value,
                    key,
                    f"{path}:{number}: {key}",
                )
            else:
                values[key] = {"raw": value.strip()}
        else:
            values[key] = {"raw": ""}
        index += 1
    return values, index


def parse_frontmatter(path):
    """Return scalar values and metadata.version, or None when frontmatter is absent."""
    path = Path(path)
    lines = path.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0].rstrip(" \t") != "---":
        return None
    for index in range(1, len(lines)):
        if lines[index].rstrip(" \t") == "---":
            values, _ = _parse_mapping(lines, 1, index, 0, str(path))
            metadata = values.get("metadata")
            version = metadata.get("version") if isinstance(metadata, dict) else None
            if "version" in values and isinstance(values["version"], dict):
                raise FrontmatterError(f"{path}: metadata.version must be a scalar")
            if isinstance(version, dict) and "raw" not in version:
                raise FrontmatterError(f"{path}: metadata.version must be a scalar")
            if isinstance(version, dict):
                version = _parse_scalar(
                    version["raw"],
                    f"{path}: metadata.version",
                )
            result = {key: values[key] for key in SCALAR_KEYS if key in values}
            result["version"] = version
            return result
    raise FrontmatterError(f"{path}: unclosed frontmatter block")


def description_length(path):
    """Return the decoded description length, or None when frontmatter/description is absent."""
    try:
        values = parse_frontmatter(path)
    except (FrontmatterError, OSError, UnicodeError):
        return None
    if not values or not isinstance(values.get("description"), str):
        return None
    return len(values["description"])


def _self_test():
    def parse(text):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "SKILL.md"
            path.write_text(text, encoding="utf-8", newline="")
            return parse_frontmatter(path)

    unicode_value = "é漢🙂"
    quoted_value = 'Use when "quoted" and \\ path\nnext'
    values = parse(
        "---\r\nname: 'self-test'  \r\n"
        "description: " + json.dumps(quoted_value, ensure_ascii=False) + "\r\n"
        "compatibility: \"Any agent\\u0020with reading\"\r\n"
        "license: Apache-2.0\r\nmetadata:\r\n  version: \"1.2.3\"\r\n---\r\n"
    )
    expected_values = {
        "name": "self-test",
        "description": quoted_value,
        "compatibility": "Any agent with reading",
        "license": "Apache-2.0",
        "version": "1.2.3",
    }
    if values != expected_values:
        raise RuntimeError(f"frontmatter value regression: {values!r}")
    unicode_actual = parse("---\nname: unicode-test\ndescription: \"" + unicode_value + "\"\n---\n")["description"]
    if unicode_actual != unicode_value:
        raise RuntimeError("frontmatter Unicode regression")
    emoji_actual = parse('---\ndescription: "\\ud83d\\ude42"\n---\n')["description"]
    if emoji_actual != "🙂":
        raise RuntimeError("frontmatter surrogate-pair regression")
    single_quoted = "'single '' quote'"
    quote_actual = parse("---\ndescription: " + single_quoted + "\n---\n")["description"]
    if quote_actual != "single " + chr(39) + " quote":
        raise RuntimeError("frontmatter single-quote regression")
    invalid = {
        "duplicate": "---\nname: first\nname: second\n---\n",
        "duplicate metadata version": "---\nmetadata:\n  version: one\n  version: two\n---\n",
        "unclosed": "---\nname: missing-end\n",
        "malformed quote": "---\ndescription: \"unterminated\n---\n",
        "malformed unicode": "---\ndescription: \"bad \\u12xz\"\n---\n",
        "unsupported escape": "---\ndescription: \"bad \\q\"\n---\n",
        "unpaired surrogate": '---\ndescription: "\\ud83d"\n---\n',
        "multiline description": "---\ndescription: |\n  folded\n---\n",
    }
    for label, text in invalid.items():
        try:
            parse(text)
        except FrontmatterError:
            continue
        raise AssertionError(f"self-test accepted {label}")
    print("frontmatter parser self-test passed")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--self-test", action="store_true", help="run parser regression cases")
    mode.add_argument("--name", action="store_true", help="print the decoded skill name")
    mode.add_argument("--summary", action="store_true", help="print name, description length, metadata.version, and compatibility length as TSV")
    parser.add_argument("path", nargs="?", help="SKILL.md to parse")
    args = parser.parse_args(argv)
    if args.self_test:
        if args.path:
            parser.error("--self-test does not accept a path")
        _self_test()
        return 0
    if not args.path:
        parser.error("a SKILL.md path is required unless --self-test is used")
    try:
        values = parse_frontmatter(args.path)
    except (FrontmatterError, OSError, UnicodeError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2
    if values is None:
        print(f"ERROR: {args.path}: missing frontmatter delimiters", file=sys.stderr)
        return 2
    if args.name:
        name = values.get("name")
        if not isinstance(name, str) or not name:
            print(f"ERROR: {args.path}: missing or invalid name", file=sys.stderr)
            return 2
        print(name)
    elif args.summary:
        name = values.get("name")
        description = values.get("description")
        compatibility = values.get("compatibility")
        version = values.get("version") or ""
        fields = (
            name if isinstance(name, str) else "",
            str(len(description)) if isinstance(description, str) else "",
            version,
            str(len(compatibility)) if isinstance(compatibility, str) else "",
        )
        if any(any(char in field for char in "\t\r\n") for field in fields):
            print(f"ERROR: {args.path}: summary fields must be single-line and tab-free", file=sys.stderr)
            return 2
        print("\t".join(fields))
    else:
        description = values.get("description")
        print(len(description) if isinstance(description, str) else "")
    return 0


if __name__ == "__main__":
    sys.exit(main())
