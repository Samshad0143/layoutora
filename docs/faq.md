# Frequently Asked Questions

Honest answers, including the unflattering ones.

## Is this just a prompt?

No — but it is made of text, and it is worth being precise about that.
Layoutora is a skill: a structured set of Markdown instruction files
(`SKILL.md` plus reference recipes in `skill/`) that a coding agent
loads and follows, together with a runnable Flutter examples app that
shows the target quality, before/after gallery images, and a local
check script. A single prompt says "make it pretty"; the skill instead
gives the agent a design process — brief first, then screen, then QA —
plus concrete recipes for layout, type, colour, spacing, and states.
There is no hidden model, backend, or service behind it. If you read
the files, you have seen the whole product.

## Which agents does it work with?

All of them. Layoutora is built on the open
[Agent Skills standard](https://agentskills.io/specification): one
standard `SKILL.md`, progressive-disclosure reference files, and an
installer (`scripts/install.py`) that places the skill in each agent's
documented skills location — Claude Code, Codex, Cursor, Gemini CLI, OpenCode,
and any other agent that supports the standard. Per-agent paths and
invocation styles are in [install.md](install.md), taken from each
vendor's official documentation.

## Does it replace a designer?

No. Layoutora raises the floor: it helps an agent (or a developer
reading the recipes directly) produce screens that follow sound design
principles instead of default-looking layouts. It does not do brand
strategy, user research, product thinking, or the judgement calls a
designer makes about what your product should feel like and why. For a
flagship product, hire or consult a designer. For a solo developer or a
small team shipping a Flutter app, this is meant to close the gap
between "functional" and "looks professionally designed".

## Why Flutter only?

Because depth beats breadth here. The recipes, examples, and QA checks
are all built around Flutter's widget model, layout system, and text
scaling behaviour. A version that tried to cover every framework at
once would give generic advice that fits none of them well. If the
Flutter version proves itself, other frameworks could be considered
later — see [roadmap.md](roadmap.md). No promises.

## What licence is this under?

MIT. See the `LICENSE` file in the repository root. In short: you can
use, copy, modify, and distribute the skill, recipes, and example code,
including in commercial products, as long as you keep the copyright and
licence notice. The software is provided "as is", without warranty.

## Can I copy the example code into my app?

Yes. The examples app is MIT-licensed like everything else here. Copy a
whole screen, lift a component, or adapt the patterns — that is what
the examples are for. Keeping the licence notice in your project (for
example in a third-party licences file) is the only requirement. A
credit is appreciated but not required.

## The result looks bad. How do I report it?

Please do — bad results are the most useful feedback this project can
get. Open a "design feedback" issue using the template in
`.github/ISSUE_TEMPLATE/` and include:

- a screenshot of the screen you got,
- which agent (and version) produced it,
- the exact prompt you used,
- what you expected versus what you got.

If the problem is installation rather than design, use the "install
blocker" template instead. If the generated code does not compile, the
"bug report" template fits, with the `flutter analyze` output attached.
Please remove anything private (keys, personal data, client material)
from screenshots and code before posting.

## How is this maintained? What should I expect?

Layoutora is maintained by Sam as a small open-source project. Expect
honest, evidence-led development rather than a fixed release cadence:
changes are driven by user reports, design feedback, and the quality
gate in [CONTRIBUTING.md](../CONTRIBUTING.md). There is no support SLA,
no guaranteed response time, and no promise that every requested screen
type will be added. What you can expect: issues are read, the
documentation says plainly what the skill does and does not do, and the
roadmap ([roadmap.md](roadmap.md)) states plainly what evidence would
make the project continue, change direction, or pause.

## Does Layoutora collect data or need an account?

No. The skill is local Markdown files. There is no backend, no
telemetry, no account, and no API key required by Layoutora itself.
The check script (`scripts/check_skill.py`) runs locally, is read-only,
and makes no network calls; the install script
(`scripts/install.py`) only copies files on your own machine. Your
coding agent is a separate product with its own account and data
policies — check those with its maker.

## Can I use it without a coding agent?

Yes. The recipes in `skill/` are written to be read by humans, and the
examples app is a runnable reference. See
[usage.md](usage.md#copy-paste-recipes-without-an-agent).
