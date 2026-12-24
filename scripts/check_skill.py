#!/usr/bin/env python3
"""Local, read-only validation for the Layoutora repository.

Python standard library only. No network access. This script never
modifies files; it only reads them and reports PASS / FAIL.

Checks:
  1. SKILL.md exists and has YAML frontmatter with name + description,
     validated against the Agent Skills specification
     (https://agentskills.io/specification): name 1-64 chars, lowercase
     letters/numbers/single hyphens, no leading/trailing hyphen;
     description 1-1024 chars; only spec frontmatter fields; body
     under the recommended 500 lines. (The spec also requires the
     installed folder name to match `name`; that is enforced by
     scripts/install.py at install time, since this repository folder
     is not itself the installed skill folder.)
  2. Every skill/*.md file referenced from SKILL.md exists.
  3. Required repository files exist.
  4. Forbidden words are absent from text files (case-insensitive).
     NOTE: this script itself contains the forbidden words as data in
     FORBIDDEN_WORDS below, so scripts/check_skill.py is excluded from
     the forbidden-word scan on purpose.
  5. examples/lib contains the expected Dart files.

Exit code is non-zero if any check fails.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

# Repository root = parent of the scripts/ directory containing this file.
REPO_ROOT = Path(__file__).resolve().parent.parent

REQUIRED_FILES = [
    "README.md",
    "LICENSE",
    "SKILL.md",
    "docs/install.md",
    "docs/usage.md",
    "docs/faq.md",
    "docs/roadmap.md",
    "CONTRIBUTING.md",
    "scripts/install.py",
]

# Frontmatter fields defined by the Agent Skills specification. Keeping
# to these keeps the skill portable across agents; vendor-specific
# extension fields are deliberately not used.
SPEC_FRONTMATTER_FIELDS = {
    "name", "description", "license", "compatibility", "metadata",
    "allowed-tools",
}

SPEC_NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")

REQUIRED_EXAMPLES = [
    "examples/lib/main.dart",
    "examples/lib/wellness.dart",
    "examples/lib/finance.dart",
    "examples/lib/food.dart",
    "examples/lib/travel.dart",
]

# Words that must not appear in repository text files. This file is
# excluded from the scan because it necessarily lists them here.
FORBIDDEN_WORDS = [
    "harbor",
    "lexture",
    "leadleak",
    "saas",
    "broker",
    "funnel",
]

TEXT_SUFFIXES = {".md", ".txt", ".py", ".dart", ".yaml", ".yml", ".json", ".toml"}

# Directories never scanned (build output, VCS, dependencies).
SKIP_DIRS = {".git", "build", ".dart_tool", "node_modules", "__pycache__"}

failures: list[str] = []


def report(ok: bool, label: str, detail: str = "") -> None:
    status = "PASS" if ok else "FAIL"
    line = f"[{status}] {label}"
    if detail:
        line += f" — {detail}"
    print(line)
    if not ok:
        failures.append(label)


def check_required_files() -> None:
    for rel in REQUIRED_FILES:
        path = REPO_ROOT / rel
        report(path.is_file(), f"required file exists: {rel}")


def check_skill_frontmatter() -> str | None:
    """Return SKILL.md text if present, else None."""
    skill_path = REPO_ROOT / "SKILL.md"
    if not skill_path.is_file():
        report(False, "SKILL.md exists")
        return None
    report(True, "SKILL.md exists")
    text = skill_path.read_text(encoding="utf-8", errors="replace")

    match = re.match(r"\A---\s*\n(.*?)\n---\s*(?:\n|\Z)", text, re.DOTALL)
    if not match:
        report(False, "SKILL.md has YAML frontmatter",
               "file must start with a --- ... --- block")
        return text
    report(True, "SKILL.md has YAML frontmatter")

    frontmatter = match.group(1)
    values = {}
    for key in ("name", "description"):
        key_match = re.search(
            rf"^{re.escape(key)}\s*:\s*(\S.*)$", frontmatter, re.MULTILINE
        )
        report(bool(key_match), f"SKILL.md frontmatter has non-empty '{key}'")
        if key_match:
            values[key] = key_match.group(1).strip().strip("'\"")

    # Agent Skills specification constraints.
    name = values.get("name", "")
    report(
        1 <= len(name) <= 64 and bool(SPEC_NAME_RE.match(name)),
        "spec: name is 1-64 chars, lowercase/numbers/single hyphens",
        f"name={name!r} ({len(name)} chars); installed folder must "
        "use exactly this name",
    )
    description = values.get("description", "")
    report(
        1 <= len(description) <= 1024,
        "spec: description is 1-1024 chars",
        f"{len(description)} chars",
    )
    fields = set(re.findall(r"^([A-Za-z][\w-]*)\s*:", frontmatter,
                            re.MULTILINE))
    report(
        fields <= SPEC_FRONTMATTER_FIELDS,
        "spec: only Agent Skills frontmatter fields used",
        f"fields={sorted(fields)}",
    )
    line_count = len(text.splitlines())
    report(
        line_count < 500,
        "spec: SKILL.md under recommended 500 lines",
        f"{line_count} lines",
    )
    return text


def check_referenced_skill_files(skill_text: str | None) -> None:
    if skill_text is None:
        report(False, "referenced skill/*.md files exist",
               "SKILL.md missing, cannot check references")
        return
    # Find references like skill/foo.md or ./skill/foo.md, optionally
    # inside Markdown links, backticks, or plain text.
    refs = sorted(set(re.findall(r"(?:\./)?(skill/[\w\-./]+\.md)", skill_text)))
    if not refs:
        report(False, "SKILL.md references skill/*.md files",
               "no skill/*.md references found in SKILL.md")
        return
    for rel in refs:
        report((REPO_ROOT / rel).is_file(), f"referenced file exists: {rel}")


def check_forbidden_words() -> None:
    self_path = Path(__file__).resolve()
    patterns = {
        word: re.compile(rf"\b{re.escape(word)}\b", re.IGNORECASE)
        for word in FORBIDDEN_WORDS
    }
    hits: list[str] = []
    for path in sorted(REPO_ROOT.rglob("*")):
        if not path.is_file():
            continue
        if any(part in SKIP_DIRS for part in path.parts):
            continue
        if path.suffix.lower() not in TEXT_SUFFIXES:
            continue
        # Exclude this script: it contains the forbidden words as data.
        if path.resolve() == self_path:
            continue
        try:
            text = path.read_text(encoding="utf-8", errors="strict")
        except (OSError, UnicodeDecodeError):
            continue
        for word, pattern in patterns.items():
            if pattern.search(text):
                hits.append(f"{path.relative_to(REPO_ROOT)}: '{word}'")
    if hits:
        report(False, "forbidden words absent from text files",
               "; ".join(hits))
    else:
        report(True, "forbidden words absent from text files")


def check_examples() -> None:
    for rel in REQUIRED_EXAMPLES:
        report((REPO_ROOT / rel).is_file(), f"example file exists: {rel}")


def print_flutter_instructions() -> None:
    print()
    print("Examples app — verify it yourself (requires the Flutter SDK):")
    print("  cd examples")
    print("  flutter pub get")
    print("  flutter analyze")
    print("  flutter test")
    print("  flutter run        # optional: see the screens on a device/emulator")
    print("This script does not run Flutter for you; it only checks files.")


def main() -> int:
    print(f"Layoutora check — repository: {REPO_ROOT}")
    print()
    check_required_files()
    skill_text = check_skill_frontmatter()
    check_referenced_skill_files(skill_text)
    check_forbidden_words()
    check_examples()
    print_flutter_instructions()
    print()
    if failures:
        print(f"RESULT: FAIL — {len(failures)} check(s) failed:")
        for label in failures:
            print(f"  - {label}")
        return 1
    print("RESULT: PASS — all checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
