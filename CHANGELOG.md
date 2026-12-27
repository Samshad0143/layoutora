# Changelog

All notable changes to Layoutora will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project aims to follow semantic versioning once it reaches a
public release.

## [0.1.0] - 2026-12-27

First public release. Private alpha completed 24–27 Dec 2026: external-agent testing (OpenCode, Gemini) rated the workflow 4/5 and would-use-in-real-project.

### Added

- **The skill** — `SKILL.md` with design principles and a
  brief → screen → QA report workflow for coding agents, plus
  reference files in `skill/`: design principles, tokens, six layout
  recipes, motion, responsive/accessibility, screenshot QA, and
  anti-patterns. Built on the open Agent Skills standard, so it works
  with Claude Code, Codex, Cursor, Gemini CLI, and any agent that
  supports the standard.
- **Examples app** — a runnable Flutter app in `examples/` with eight
  premium screens (wellness home, finance dashboard, food detail,
  food delivery home, ride booking, bike taxi, profile/settings,
  travel booking), intended as the visible quality bar and as copyable
  reference code under the MIT licence.
- **Installer** — `scripts/install.py`, a local, standard-library-only
  script that installs the skill into each agent's documented skills
  location (`--agent claude|codex|cursor|gemini`, project or personal
  scope, `--dry-run`, refuses overwrite without `--force`).
- **Gallery** — before/after images in `gallery/` showing basic screens
  beside their Layoutora-designed versions.
- **Documentation** — `docs/install.md` (per-agent install guidance),
  `docs/usage.md` (starter prompts and how to ask for fixes),
  `docs/faq.md`, and `docs/roadmap.md`, plus README, contributing
  guide, code of conduct, and security policy.
- **Check script** — `scripts/check_skill.py`, a local, read-only,
  standard-library-only Python script that validates the repository
  structure and prints Flutter analyze/test instructions for the
  examples.
- **Issue templates** — bug report, install blocker, screen request,
  and design feedback templates under `.github/ISSUE_TEMPLATE/`.

### Known limitations

- Example heroes are drawn illustrations, not photography.
- Eight example screens; new recipes and examples land based on real
  user requests.
