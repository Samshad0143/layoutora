# Install Layoutora

> **Works with all coding agents** — Claude Code, Codex, Cursor, Gemini
> CLI, and any agent that supports the open
> [Agent Skills standard](https://agentskills.io/specification). The
> skill is built to the standard format: one `SKILL.md` with spec
> frontmatter, progressive-disclosure reference files, and per-agent
> install paths taken from each vendor's official documentation
> (sources linked below, checked 24 December 2026). The installer
> places the files exactly where each agent discovers skills.

Layoutora is a design skill for coding agents: a set of Markdown
instruction files (`SKILL.md` plus references in `skill/`) that teach an
agent to design premium Flutter screens, plus a runnable examples app.
There is no backend, no account, and **no API key needed for the skill
itself**. Your agent may need its own account or key, but Layoutora
adds none.

**Two-minute install:** one command (or one folder copy), no backend,
no account, and no API key for the skill itself.

## Prerequisites

- Your coding agent (Claude Code, Codex, Cursor, Gemini CLI, OpenCode, or any
  agent that supports the Agent Skills standard), with its own account
  already set up.
- Python 3, for the check and install scripts only. On Windows, if
  `python3` is not found, try `python` or `py` in its place. Copying
  the folder by hand (paths below) needs no Python at all.
- Flutter SDK only if you want to run the examples app — not needed to
  install or use the skill.

## Fast path (the whole install)

```bash
git clone <repo-url> layoutora
cd layoutora
python3 scripts/check_skill.py
python3 scripts/install.py --agent claude --target /path/to/your/flutter/project
```

Swap `claude` for `codex`, `cursor`, `gemini`, or `opencode`. `--target` is your
existing Flutter project's root folder. Expect `RESULT: PASS` from the
check, then `Installed 8 file(s) to .../premium-flutter-design` from
the installer. Then start a **fresh agent session** in your project —
agents discover skills when a session starts — and ask for a screen,
naming the skill: "Use the premium-flutter-design skill to build ..."
(starter prompts in [usage.md](usage.md)).

Everything below is the same install in detail: the one naming rule,
per-agent locations, manual copy, and troubleshooting.

## The one naming rule that matters

The skill's name is `premium-flutter-design` (the `name` field in
`SKILL.md`). The Agent Skills specification requires the installed
folder to be named **exactly** that — not `layoutora`, not anything
else. Every path below therefore ends in
`premium-flutter-design/SKILL.md`, with the `skill/` reference folder
copied alongside it, unchanged:

```text
<skills-dir>/premium-flutter-design/
├── SKILL.md
└── skill/
    ├── design-principles.md
    ├── tokens.md
    └── ... (all reference files)
```

A note on layout: the specification *recommends* putting reference
docs in a `references/` folder, but explicitly allows any additional
files and directories. Layoutora keeps its references in `skill/`,
and `SKILL.md` points at them with relative paths (`skill/tokens.md`
and so on), so the folder must be copied as-is, next to `SKILL.md`.
Do not rename it to `references/` — the links would break.

## Step 0 — Get the files

Clone the repository, or download and unzip it, then open a terminal
in the resulting folder — the one containing `SKILL.md` and `scripts/`:

```bash
git clone <repo-url> layoutora
cd layoutora
```

(`<repo-url>` is a placeholder for the repository address.) Keep the
whole folder together: `SKILL.md`, `skill/`, `examples/`, and `docs/`
are meant to travel as one unit. The references in `skill/` are part
of the skill, not optional extras. Every command below is run from
this folder unless it says otherwise.

## Step 1 — Doctor / check

Before wiring up any agent, confirm the download is complete:

From the repository folder (Step 0):

```bash
python3 scripts/check_skill.py
```

You should see `PASS` lines and finish with `RESULT: PASS`. The script
is local and read-only; it makes no network calls and changes nothing.
It also validates `SKILL.md` against the Agent Skills specification
(name/description limits and allowed frontmatter fields).

If the check script fails, the missing file it names is the problem —
re-download rather than editing around it.

Running the examples app is optional and not part of installing; see
"Optional: run the examples" after Step 2.

## Step 2 — Install into your agent

Two ways: the install script (recommended — it puts files in the
documented location for your agent and refuses to overwrite an
existing install), or copying by hand to the same paths. Run the
script from the repository folder (the one containing `scripts/`).
`--target` must be your existing Flutter project's root folder: the
installer creates the skills folders inside it, so check the
`destination:` line it prints — a mistyped target creates a new,
empty folder instead of installing into your project.

```bash
# Project scope: skill available in one Flutter project
python3 scripts/install.py --agent claude --target /path/to/your/flutter/project

# Personal scope: skill available in all your projects
python3 scripts/install.py --agent claude --scope personal

# See exactly what would happen, writing nothing
python3 scripts/install.py --agent claude --target /path/to/project --dry-run

# Replace an existing install
python3 scripts/install.py --agent claude --target /path/to/project --force
```

`--agent` is one of `claude`, `codex`, `cursor`, `gemini`, `opencode`. The script
is Python standard library only, copies files locally, and makes no
network calls. For personal scope, `--target` may be given as the home
directory to install under (default: your real home directory).

A successful install ends with `Installed 8 file(s) to
.../premium-flutter-design` and a `Next:` line saying how to invoke
the skill in your agent. Then start a **fresh agent session** in your
project so the agent discovers the new skill, and give it a prompt
from [usage.md](usage.md).

### Claude Code

Documented locations: personal `~/.claude/skills/`, project
`.claude/skills/` in the repository. Frontmatter `name` and
`description` are the fields that matter (`description` is what Claude
matches your request against; all fields are technically optional in
Claude Code, but the specification requires both, and this skill
provides both).

1. Install:
   ```bash
   python3 scripts/install.py --agent claude --target /path/to/project
   # or: --scope personal  ->  ~/.claude/skills/premium-flutter-design/
   ```
   By hand: copy `SKILL.md` and `skill/` into
   `.claude/skills/premium-flutter-design/` in your project (or
   `~/.claude/skills/premium-flutter-design/` for all projects).
2. Start Claude Code in your Flutter project and invoke it directly
   with `/premium-flutter-design`, or just ask for a screen and let
   Claude match the description, e.g. "Design a premium wellness home
   screen in Flutter."

Source: [Extend Claude with skills](https://code.claude.com/docs/en/skills)
(Anthropic docs, checked 24 Dec 2026).

### Codex

Documented locations: project `.agents/skills/` (Codex scans from your
working directory up to the repository root), personal
`$HOME/.agents/skills/`. Note the folder is `.agents/skills`, not
`.codex/skills`. `SKILL.md` must include `name` and `description`.

1. Install:
   ```bash
   python3 scripts/install.py --agent codex --target /path/to/project
   # or: --scope personal  ->  ~/.agents/skills/premium-flutter-design/
   ```
   By hand: copy `SKILL.md` and `skill/` into
   `.agents/skills/premium-flutter-design/` in your project (or
   `~/.agents/skills/premium-flutter-design/` for all projects).
2. In the Codex CLI or IDE extension, invoke it explicitly with
   `$premium-flutter-design` (or pick it via `/skills`), or ask for a
   screen and let Codex match it. One caveat from the docs: recent
   Codex CLI versions omit skill descriptions from the initial skill
   list by default, so explicit `$premium-flutter-design` invocation
   is the reliable route.

Source: [Build skills](https://learn.chatgpt.com/docs/build-skills)
(OpenAI docs, checked 24 Dec 2026).

### Cursor

Documented locations: project `.cursor/skills/` (the vendor-neutral
`.agents/skills/` also works), personal `~/.cursor/skills/` (or
`~/.agents/skills/`). Frontmatter `name` (must match the folder name)
and `description` are required.

1. Install:
   ```bash
   python3 scripts/install.py --agent cursor --target /path/to/project
   # or: --scope personal  ->  ~/.cursor/skills/premium-flutter-design/
   ```
   By hand: copy `SKILL.md` and `skill/` into
   `.cursor/skills/premium-flutter-design/` in your project (or
   `~/.cursor/skills/premium-flutter-design/` for all projects).
2. In Agent chat, invoke it with `/premium-flutter-design`, or ask for
   a screen and let the agent match the description. To confirm Cursor
   discovered it, open Customize in the sidebar and look under Skills.

Source: [Agent skills](https://cursor.com/docs/skills) (Cursor docs,
checked 24 Dec 2026).

### Gemini CLI

Documented locations: workspace `.gemini/skills/` (the
`.agents/skills/` alias also works and takes precedence within a
tier), user `~/.gemini/skills/` (or `~/.agents/skills/`). Frontmatter
must include both `name` and `description`, as the very first thing in
the file. Workspace skills only load when the folder is trusted.

1. Install:
   ```bash
   python3 scripts/install.py --agent gemini --target /path/to/project
   # or: --scope personal  ->  ~/.gemini/skills/premium-flutter-design/
   ```
   By hand: copy `SKILL.md` and `skill/` into
   `.gemini/skills/premium-flutter-design/` in your project (or
   `~/.gemini/skills/premium-flutter-design/` for all projects).
2. Verify discovery with `/skills list` in a session. There is no
   documented manual slash invocation for a skill: ask for a Flutter
   screen, Gemini matches the description, and it asks your consent
   before activating the skill.

Source: [Creating Agent Skills](https://geminicli.com/docs/cli/creating-skills/)
(Gemini CLI docs, checked 24 Dec 2026).

### OpenCode

Documented locations: project `.opencode/skills/` (searched from the
working directory up to the project root), global
`~/.config/opencode/skills/`. OpenCode also reads the
Claude-compatible `.claude/skills/` and agent-compatible
`.agents/skills/` folders, so an install for those agents works as-is.

1. Install:
   ```bash
   python3 scripts/install.py --agent opencode --target /path/to/project
   # or: --scope personal  ->  ~/.config/opencode/skills/premium-flutter-design/
   ```
   By hand: copy `SKILL.md` and `skill/` into
   `.opencode/skills/premium-flutter-design/` in your project (or
   `~/.config/opencode/skills/premium-flutter-design/` for all projects).
2. Mention `@premium-flutter-design` in your prompt to load it
   yourself, or ask for a Flutter screen and let OpenCode match the
   description.

Source: [Agent Skills](https://www.opencode.asia/skills/) (OpenCode
docs, checked 24 Dec 2026).

### Generic / other agents

Any agent that supports the Agent Skills format can use the same
folder: place `premium-flutter-design/` (containing `SKILL.md` and
`skill/`) wherever that agent discovers skills — `.agents/skills/` is
the widely adopted cross-client convention. For an agent with no skill
support, put the folder inside your project and point at it in your
first prompt: "Read `premium-flutter-design/SKILL.md` and the
reference files it links to in `premium-flutter-design/skill/`, then
follow them to design …" (finish with your screen request from
[usage.md](usage.md)). Check your agent's current docs for where its
persistent instructions live.


## Optional: run the examples

With the Flutter SDK installed, from the repository folder:

```bash
cd examples
flutter pub get
flutter analyze
flutter test
flutter run
cd ..
```

(`flutter run` needs a device, emulator, or web target; the last
`cd ..` returns you to the repository folder, where the install
commands above work.) This shows the quality bar the skill aims at;
it is not required to install or use the skill. Details:
[examples/README.md](../examples/README.md).

## No agent? Use the recipes directly

You do not need an agent at all. The files in `skill/` are written to
be readable by humans: open the recipe that matches your screen, copy
the patterns into your own Flutter code, and use the examples app as a
reference implementation. See
[usage.md](usage.md#copy-paste-recipes-without-an-agent).

## Troubleshooting

- **`check_skill.py` reports a missing file** — the download is
  incomplete or files were moved. Restore the original folder layout.
- **`python3: command not found`** — install Python 3, or on Windows
  try `python` / `py` instead of `python3`. Manual copy (per-agent
  paths above) needs no Python.
- **`can't open file .../scripts/install.py`** — you are not in the
  repository folder. `cd` to the folder containing `SKILL.md` and
  `scripts/` and re-run.
- **Installed, but into the wrong place** — `--target` was mistyped
  and the installer created a new folder there. Delete that stray
  folder and re-run with your real project root; check the
  `destination:` line before it copies.
- **`install.py` refuses to overwrite** — an install already exists at
  the destination. Re-run with `--force` to replace it, or delete the
  old `premium-flutter-design/` folder first.
- **The agent ignores the skill** — first start a fresh agent session
  (skills are discovered at session start). Then confirm the folder is named
  exactly `premium-flutter-design` and sits in the documented skills
  directory for your agent (above). Then invoke it explicitly
  (`/premium-flutter-design`, or `$premium-flutter-design` in Codex)
  instead of relying on description matching.
- **The agent reads `SKILL.md` but not the references** — ask it to
  read the specific `skill/*.md` file for your screen type before
  writing code.
- **Generated code does not compile** — run `flutter analyze`, paste
  the errors back to the agent, and ask it to fix them without
  changing the design. See [usage.md](usage.md#asking-for-fixes).

## Reporting an install issue

If a step does not work in your agent, that report shapes the project. Open an "install blocker" or "design feedback" issue
(templates are provided in `.github/ISSUE_TEMPLATE/`) and include:
your agent and version, your operating system, the exact prompt you
used, what happened, and a screenshot if a screen was produced. "It
just worked" reports are as useful as failure reports.
