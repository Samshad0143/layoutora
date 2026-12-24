# Layoutora — premium Flutter design skill for coding agents

**Install the skill, ask your coding agent for a Flutter screen, and get a
premium, responsive UI that the agent visually checks and fixes before
calling it done** — not another basic Material template.

<img src="gallery/before-after/wellness_before-after.png" width="640" alt="Wellness screen before and after Layoutora">

Same prompt both sides. Left: agent with no skill. Right: agent following
this skill. Method and all three comparisons: [gallery](gallery/README.md).

## Install — under 2 minutes

No API key, no backend, no account. You need Python 3 for the installer
(manual copy needs nothing — see [docs/install.md](docs/install.md)) and
your coding agent. Flutter is only needed to run the examples.

**1. Get the files, check them, and install into your project:**

```bash
git clone <repo-url> layoutora
cd layoutora
python3 scripts/check_skill.py
python3 scripts/install.py --agent claude --target /path/to/your/flutter/project
```

Swap `claude` for `codex`, `cursor`, or `gemini`. `--target` is your
existing Flutter project's root folder; for all projects instead, use
`--scope personal` and drop `--target`. You should see `RESULT: PASS`,
then `Installed 8 file(s) to .../premium-flutter-design`.

**2. Start a fresh agent session in your project and paste your first
prompt:**

```text
Use the premium-flutter-design skill to build a premium Flutter finance
dashboard screen. Show the account balance, a spending overview, and
recent transactions, with a clear primary action. Design brief first,
then code, then a QA report.
```

**Works with all coding agents** — Claude Code, Codex, Cursor, Gemini
CLI, OpenCode, and any agent that supports the open Agent Skills standard. One
standard `SKILL.md`, progressive-disclosure reference files, and an
installer that places the skill in each agent's documented location.
Per-agent steps and troubleshooting: [docs/install.md](docs/install.md).
More prompts: [docs/usage.md](docs/usage.md).

## Why

Coding agents write working Flutter, but the screens usually look generic:
weak hierarchy, default styling, poor spacing, missing empty/loading/error
states, overflow on small phones — and the agent says "done" without ever
looking at the screen.

This skill fixes the process, not just the prompt:

- **Design brief first** — one job, one primary CTA, one visual direction,
  hierarchy, states, responsive risks. No brief, no code.
- **Exact tokens** — spacing, type, colour, radius, motion values, with
  copy-paste Dart theme code. Taste as decisions, not adjectives.
- **Layout recipes** — six screen anatomies with states and anti-patterns.
- **Screenshot QA loop** — the agent renders at phone sizes, lists flaws,
  fixes them, re-renders. This is the actual product.
- **Runnable examples** — eight original premium screens you can copy.

## Gallery

| Wellness | Finance | Food |
|---|---|---|
| ![Wellness](gallery/before-after/wellness_before-after.png) | ![Finance](gallery/before-after/finance_before-after.png) | ![Food](gallery/before-after/food_before-after.png) |

Before = same prompt, no skill. After = same prompt, with skill.
Full method, prompts, and limitations: [gallery/README.md](gallery/README.md).

## Examples (no agent needed)

Eight original screens, one self-contained Dart file each, MIT licensed:

- **Wellness home** — editorial list + progress hero
- **Finance dashboard** — dashboard summary
- **Food detail** — detail + sticky action, total always visible
- **Food delivery home** — search, categories, curated kitchens, sticky cart
- **Ride booking** — drawn map, upfront fares, driver-assigned state
- **Bike taxi** — bike/auto/cab selection, fare upfront, safety states
- **Profile and settings** — identity, grouped rows, working toggles
- **Travel booking** — hero + content sheet, date/guest selection

Run them: [examples/README.md](examples/README.md).

## How it works

1. You install the skill and ask for a screen.
2. The agent writes a design brief and picks tokens + a recipe.
3. It builds with reusable widgets, real states, 48dp targets.
4. It screenshots at 390x844 and 360x740 (1.3x text), lists flaws,
   fixes them, and screenshots again.
5. You get the screen plus a QA report: sizes checked, flaws fixed,
   honest limitations.

Reference detail lives in [`skill/`](skill/): design principles, tokens,
layout recipes, motion, responsive/accessibility, screenshot QA,
anti-patterns.

## Limitations, honestly

- This will not replace a designer. It gives a better first draft, fewer
  design iterations, and a visual self-check.
- Agents follow instructions unevenly. The QA loop reduces that risk;
  it does not remove it.
- Example heroes are drawn illustrations, not photography. Swap in real
  images at fixed aspect ratios for production.
- Flutter only, by design. No component-library API, no backend.

## Contributing

Recipes, install fixes, accessibility improvements, and new example
screens are welcome. Quality gate: examples must pass `flutter analyze` and the
golden screenshot tests, and all work must be original.
See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT — see [LICENSE](LICENSE). Built by Sam.
