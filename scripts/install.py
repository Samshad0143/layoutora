#!/usr/bin/env python3
"""Install this skill into a coding agent's documented skills directory.

Python standard library only. Local file copy only; no network access,
no accounts, no telemetry.

What it copies: SKILL.md plus the whole skill/ reference folder, into a
folder named exactly after the `name` field in SKILL.md frontmatter
(the Agent Skills specification requires the folder name to match).

Works with all coding agents that support the Agent Skills standard.
Install locations below follow each vendor's official documentation
(checked Dec 2026; see docs/install.md for sources).

  Agent   Project scope                     Personal scope
  claude  <target>/.claude/skills/<name>/   ~/.claude/skills/<name>/
  codex   <target>/.agents/skills/<name>/   ~/.agents/skills/<name>/
  cursor  <target>/.cursor/skills/<name>/   ~/.cursor/skills/<name>/
  gemini  <target>/.gemini/skills/<name>/   ~/.gemini/skills/<name>/
  opencode <target>/.opencode/skills/<name>/ ~/.config/opencode/skills/<name>/

Usage:
  python3 scripts/install.py --agent claude --target /path/to/project
  python3 scripts/install.py --agent codex --scope personal
  python3 scripts/install.py --agent cursor --target . --dry-run
  python3 scripts/install.py --agent gemini --target . --force

--target is the project directory for project scope, and the home
directory to install under for personal scope (default: your real home
directory). Refuses to overwrite an existing install unless --force.
"""

from __future__ import annotations

import argparse
import re
import shutil
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

# Vendor-documented skills roots, relative to the project dir (project
# scope) or the home dir (personal scope). See docs/install.md.
SKILLS_ROOT = {
    "claude": Path(".claude") / "skills",
    "codex": Path(".agents") / "skills",
    "cursor": Path(".cursor") / "skills",
    "gemini": Path(".gemini") / "skills",
    "opencode": Path(".opencode") / "skills",
}

# Personal-scope roots that differ from the project-scope layout.
PERSONAL_SKILLS_ROOT = {
    "opencode": Path(".config") / "opencode" / "skills",
}

# How a user invokes the skill once installed, per vendor docs.
INVOCATION = {
    "claude": "invoke with /{name}, or ask for a Flutter screen and let "
              "Claude Code match the description",
    "codex": "invoke with ${name} (or pick it via /skills), or ask for a "
             "Flutter screen and let Codex match the description",
    "cursor": "invoke with /{name} in Agent chat, or ask for a Flutter "
              "screen and let the agent match the description",
    "gemini": "ask for a Flutter screen; Gemini CLI matches the "
              "description and asks your consent to activate the skill "
              "(verify discovery with /skills list)",
    "opencode": "mention @{name} in your prompt, or ask for a Flutter "
                "screen and let OpenCode match the description",
}

NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def read_skill_name() -> str:
    """Read and validate the skill name from SKILL.md frontmatter."""
    skill_md = REPO_ROOT / "SKILL.md"
    if not skill_md.is_file():
        sys.exit(f"error: {skill_md} not found; run this from a complete "
                 "copy of the repository")
    text = skill_md.read_text(encoding="utf-8")
    match = re.match(r"\A---\s*\n(.*?)\n---\s*(?:\n|\Z)", text, re.DOTALL)
    if not match:
        sys.exit("error: SKILL.md has no YAML frontmatter block")
    frontmatter = match.group(1)
    fields = {}
    for key in ("name", "description"):
        key_match = re.search(rf"^{key}\s*:\s*(\S.*)$", frontmatter,
                              re.MULTILINE)
        if not key_match:
            sys.exit(f"error: SKILL.md frontmatter is missing '{key}'")
        fields[key] = key_match.group(1).strip().strip("'\"")
    name, description = fields["name"], fields["description"]
    if len(name) > 64 or not NAME_RE.match(name):
        sys.exit(f"error: skill name {name!r} violates the Agent Skills "
                 "spec (1-64 chars, lowercase letters/numbers/single "
                 "hyphens, no leading/trailing hyphen)")
    if not 1 <= len(description) <= 1024:
        sys.exit("error: skill description violates the Agent Skills "
                 "spec (must be 1-1024 characters)")
    return name


def source_files() -> list[Path]:
    """Files to install, relative to the repository root."""
    files = [Path("SKILL.md")]
    skill_dir = REPO_ROOT / "skill"
    if not skill_dir.is_dir():
        sys.exit(f"error: {skill_dir} not found; the reference files are "
                 "part of the skill, re-download the repository")
    files += sorted(
        p.relative_to(REPO_ROOT)
        for p in skill_dir.rglob("*") if p.is_file()
    )
    return files


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Install this skill into an agent's documented "
                    "skills directory (local copy only, no network).")
    parser.add_argument("--agent", required=True,
                        choices=sorted(SKILLS_ROOT),
                        help="which agent to install for")
    parser.add_argument("--scope", choices=("project", "personal"),
                        default="project",
                        help="project: install inside --target project; "
                             "personal: install under --target as the "
                             "home directory (default scope: project)")
    parser.add_argument("--target", default=None,
                        help="project directory (project scope, default: "
                             "current directory) or home directory "
                             "(personal scope, default: your home)")
    parser.add_argument("--dry-run", action="store_true",
                        help="print exactly what would happen, "
                             "write nothing")
    parser.add_argument("--force", action="store_true",
                        help="replace an existing install at the "
                             "destination")
    args = parser.parse_args()

    name = read_skill_name()
    files = source_files()

    if args.target is not None:
        base = Path(args.target).expanduser()
    elif args.scope == "personal":
        base = Path.home()
    else:
        base = Path.cwd()
    base = base.resolve()
    root = SKILLS_ROOT[args.agent]
    if args.scope == "personal":
        root = PERSONAL_SKILLS_ROOT.get(args.agent, root)
    dest = base / root / name

    # Safety: never install over the source tree itself, or into a
    # destination whose removal (--force) would delete the source.
    if dest == REPO_ROOT or dest in REPO_ROOT.parents:
        print(f"error: destination {dest} overlaps the source "
              f"repository {REPO_ROOT}; refusing", file=sys.stderr)
        return 2

    verb = "Would install" if args.dry_run else "Installing"
    print(f"{verb} skill '{name}' for {args.agent} ({args.scope} scope)")
    print(f"  source:      {REPO_ROOT}")
    print(f"  destination: {dest}")

    if (dest.exists() or dest.is_symlink()) and not args.force:
        print(f"error: {dest} already exists; refusing to overwrite "
              "without --force", file=sys.stderr)
        return 1

    for rel in files:
        print(f"  {'would copy' if args.dry_run else 'copy'}: "
              f"{rel} -> {dest / rel}")

    if dest.exists() or dest.is_symlink():
        print(f"  {'would remove' if args.dry_run else 'remove'} "
              f"existing install: {dest} (--force)")

    if args.dry_run:
        print("Dry run: nothing was written.")
        return 0

    if dest.is_symlink() or dest.is_file():
        dest.unlink()
    elif dest.is_dir():
        shutil.rmtree(dest)
    for rel in files:
        target_file = dest / rel
        target_file.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(REPO_ROOT / rel, target_file)

    print(f"Installed {len(files)} file(s) to {dest}")
    print(f"Next: {INVOCATION[args.agent].format(name=name)}.")
    print("Works with all coding agents that support the Agent Skills "
          "standard. Per-agent paths: docs/install.md.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
