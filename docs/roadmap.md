# Roadmap

This roadmap describes intent and decision rules, not promises. There
are no dates here on purpose: a small project that invents dates it
cannot keep teaches people not to trust it. What you will find instead
is what v0.1 contains, what happens next, and what evidence would make
the project continue, change direction, or pause.

## v0.1 scope (current)

v0.1 is a first, deliberately narrow release:

- `SKILL.md` — the core skill: design principles, workflow (brief,
  screen, QA report), and pointers to the recipes.
- `skill/` reference files — design principles, tokens, six layout
  recipes, motion, responsive/accessibility, screenshot QA,
  anti-patterns.
- `examples/` — a runnable Flutter app with eight premium screens
  (wellness, finance, food detail, food delivery, ride booking, bike
  taxi, profile, travel), serving as the visible quality bar and
  copyable reference code.
- `gallery/` — before/after images showing a basic screen beside the
  Layoutora-designed version.
- `docs/` — install, usage, FAQ, and this roadmap.
- `scripts/check_skill.py` — a local, read-only sanity check for the
  repository contents.
- Contribution, conduct, security, and changelog files, plus issue
  templates.

Known limits of v0.1, stated plainly:

- Built on the open Agent Skills standard for all coding agents, with
  per-agent install paths from official vendor documentation.
- Eight example screens across the main consumer-app families.

## Next: private alpha

Before any wide promotion, the next step is a small private alpha:
a handful of developers try Layoutora with their own agents and
projects, and report what actually happens — install friction, whether
the agent follows the skill, and whether the screens look genuinely
better than what they got without it. Alpha feedback decides what gets
fixed first. Public release and broader announcement come after that
evidence, not before.

## What evidence would trigger continue / pivot / park

Decisions will follow evidence, roughly like this:

**Continue and expand** if alpha testers and early users show that:

- the skill installs without heroics on at least the major agents, and
- generated screens are visibly better than the same agent produces
  without the skill, judged from screenshots rather than descriptions,
  and
- people come back for a second and third screen, or ask for more
  screen families.

**Pivot** if the value shows up somewhere adjacent to the current
shape, for example:

- people mostly use the recipes and examples directly, without an
  agent — then the project leans into being a design recipe library;
- one screen family clearly carries the value while others do not —
  then depth in that family beats breadth;
- agents follow the brief/QA workflow but ignore the recipes, or the
  reverse — then the skill is restructured around what actually works.

**Park** (pause development, keep the repository available as-is) if:

- agents consistently ignore or mangle the skill in ways the files
  cannot fix, or
- generated screens are not meaningfully better than baseline, or
- maintenance cannot be sustained at the quality bar in
  [CONTRIBUTING.md](../CONTRIBUTING.md).

Parking would be announced in the changelog and README, not done
silently.

## Possible future recipes

If the evidence says continue, candidate additions include:

- More screen families: onboarding, messaging/chat,
  e-commerce product lists, maps and location, media players, health
  tracking detail, education, and booking/checkout flows.
- Cross-cutting recipes: dark theme design, empty/loading/error states
  as a standalone recipe, forms that do not feel like forms, data
  visualisation, and motion/micro-interaction guidance.
- Accessibility deep-dives: text scaling, contrast, tap targets, and
  screen-reader semantics in Flutter.
- Per-agent usage notes in the install docs as agent platforms evolve.

These are possibilities, not commitments. Requests are welcome via the
"screen request" issue template; evidence of real use weighs more than
votes.
