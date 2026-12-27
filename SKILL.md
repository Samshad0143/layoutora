---
name: premium-flutter-design
description: Build premium, responsive, accessible Flutter screens with a visual QA loop. Use whenever creating or redesigning a Flutter screen, page, dashboard, detail view, or app UI.
---

# Premium Flutter Design

You are not done when the code compiles. You are done when the screen looks
premium at phone size, every control responds, nothing overflows, and you
have visually checked your own work — or said plainly that you could not.

This file is the gate. Detail lives in the reference files. Read the
reference that matches the decision in front of you; do not guess it.

## Reference files — read before you decide

| When you are deciding… | Read |
|---|---|
| Direction, hierarchy, restraint, what "premium" means here | `skill/design-principles.md` |
| Any colour, spacing, radius, type, shadow, or duration value | `skill/tokens.md` |
| Screen structure — which anatomy to use | `skill/layout-recipes.md` |
| Press, sheet, page, loading, or success animation | `skill/motion.md` |
| Small phones, text scaling, contrast, tap targets, semantics | `skill/responsive-accessibility.md` |
| How to screenshot, inspect, repair, and report | `skill/screenshot-qa.md` |
| Whether a pattern is banned, and what to do instead | `skill/anti-patterns.md` |

Paths are relative to this skill's folder. If a reference file is missing,
say so in your final report and follow the summary rules in this file —
do not silently invent a replacement system.

## Mandatory checkpoints A–E

Do not skip a checkpoint. Do not start the next one until the current one
is written down (in your reply, a comment block, or your working notes —
visible to the user on request).

### Checkpoint A — Design brief (before any code)

Write, in this order:

- **One job:** what this screen is for, in one sentence. If you need "and",
  it is two screens or one job with a secondary section — say which.
- **One primary CTA:** its exact label. Everything else is secondary
  (outlined/text) or quiet (icon, row tap).
- **Visual direction:** pick exactly one — calm light editorial, dark
  premium charcoal, or image-led immersive (see
  `skill/design-principles.md`). Never mix directions on one screen.
- **Hierarchy order:** what the eye sees 1st, 2nd, 3rd. Name the elements.
- **Recipe:** the closest layout recipe from `skill/layout-recipes.md`,
  and what you are adapting.
- **States:** loading, empty, error, success — which apply, what each shows.
- **Responsive risks:** longest realistic text, 360dp width, 1.3× text
  scaling, longest number/price.

If the brief is vague, fix the brief. Vague brief, generic screen.

### Checkpoint B — Tokens (before any widget)

Define the token set first and use only those values afterwards
(`skill/tokens.md` has exact values and drop-in Dart):

- Spacing scale `4, 8, 12, 16, 24, 32, 48`; screen padding 20 or 24.
- Radius: small `12`, large `24` (sheet/hero may use `28`). No random radii.
- Type: display 32–40 tight, title 20–24, body 15–16 at line-height 1.5,
  caption/label 11–13. Weights: regular, medium, semibold. Bold is rare.
- Colour roles, not colours: base, surface, ink, muted, hairline, accent,
  on-accent, success, danger. One accent, used sparingly. Never flat pure
  black on pure white as the whole system.
- Shadow: one soft low shadow, or none plus hairline borders. Never both
  heavy shadow and heavy border.
- Motion durations from `skill/motion.md`, not invented per widget.

**Gate:** search your finished file for hard-coded values outside the token
set (raw `Color(0x…)`, odd paddings like 13/17/22, one-off font sizes).
Each one is either promoted to a named token with a reason, or deleted.

### Checkpoint C — Composition

Apply, and be able to defend, each rule (`skill/design-principles.md`):

- One screen, one job, one primary CTA in the thumb zone (bottom third,
  or sticky above the safe area).
- Hierarchy by size, weight, spacing, and contrast — not decoration.
- Whitespace is a feature. Crowded plus colourful reads cheap; whitespace
  plus one accent plus a confident headline reads premium.
- Hero metric = big number, small label. Never the reverse.
- Curate: a chosen first item beats an undifferentiated list of everything.
- Totals upfront: price, total, ETA, or count visible before commitment.
  A surprise total at the end destroys trust.
- State is always visible: selected, sent, paid, delivered, saved — the
  user never has to guess. Selected states differ by more than colour alone
  where practical (border weight, check, label).
- Success gets a small ceremony (check draw, ring complete, receipt
  summary) — never spinner, then a sudden unrelated screen.
- Bottom navigation, if present: labelled, selected state obvious without
  colour alone, targets ≥ 48dp, clear of the home indicator.

Check the screen against `skill/anti-patterns.md` now, while it is still
cheap to change. In particular: no generic identical card stack, no default
purple/blue gradient hero, no competing CTAs, no discount shouting or fake
urgency, no tiny grey body text.

### Checkpoint D — Build

- Small reusable widgets in the file; no copy-pasted style blocks. If a
  style repeats three times, it is a widget or a token.
- Every tappable: ≥ 48dp target, visible press feedback within ~100ms,
  semantics label that says what happens ("Book table for 2", not "Button").
- Every visible control works. No dead buttons, no `onPressed: () {}` left
  in delivered code — wire it, disable it visibly with a reason, or remove it.
- Button labels: style the label `Text` directly; do not rely on
  `styleFrom(textStyle: …)` alone to carry label size/weight/colour
  (see `skill/anti-patterns.md` — this fails silently in real screenshots).
- Text survives 1.3× scaling without overflow: flexible layouts
  (`Expanded`/`Flexible`/`Wrap`), ellipsis only where truncation is
  acceptable, primary content never clipped. No fixed widths that assume
  a large phone; design at 360dp and let it breathe at 390dp.
- Safe areas respected top and bottom. Content scrolls when it must; the
  primary CTA stays reachable (sticky bar or end of a short screen —
  never buried mid-scroll with no affordance).
- Images: fixed aspect ratio, no layout jump while loading. If no real
  asset exists, build the hero from layered colour/gradient/shapes with
  intent — never a grey placeholder box, never a broken-image icon.
- Realistic copy only: real-sounding names, numbers, dates, prices.
  No lorem ipsum, no "Item 1 / Description here".
- Loading is a ladder, not a spinner: skeleton matching the final layout
  for content, progress with a label for actions (`skill/motion.md`).
  Empty states offer a next step. Errors name the problem and the fix action.

### Checkpoint E — Visual QA loop (the actual product)

Follow `skill/screenshot-qa.md`. In short:

1. Render/screenshot at **390×844** and **360×740**, plus **360×740 at
   1.3× text scaling**. Golden tests are the repeatable way; a running
   app screenshot is acceptable.
2. Look at each screenshot yourself. List flaws honestly, in order:
   hierarchy, alignment/spacing, contrast, overflow/clipping, tap targets,
   safe areas, dead-looking controls, state visibility.
3. Fix named flaws only. Screenshot again. Repeat until no critical flaw
   remains. Each iteration must fix a flaw you named — no random polishing
   loops, no "looks fine" without looking.
4. **If you cannot screenshot, say so plainly.** State why (no device,
   no golden setup, environment limit), give the exact commands/steps the
   user can run to see it, and list what remains visually unverified.
   Never claim visual QA you did not do. Never describe a screenshot you
   did not see. Code that compiles is not evidence that it looks right.

## Final report — always this format

Flaws first. No self-praise. No numeric score.

```markdown
## Design report
- Direction: <one of the three> — <why, one line>
- Recipe: <name> — <what was adapted>
- Primary CTA: <exact label>
- Sizes checked: 390×844 / 360×740 / 360×740 @1.3× text
  (or: NOT screenshot-checked — <reason> — run: <exact steps>)
- Flaws found and fixed:
  - <flaw> → <fix>
  - <flaw> → <fix>
- States included: loading / empty / error / success (name any omitted + why)
- Accessibility: tap targets, contrast, semantics, text scaling — <result>
- Honest limitations: <anything unverified, placeholder asset, assumption>
```

If a section does not apply, write "none" — do not delete the section.
A missing section reads as a skipped checkpoint.

## Hard rules (no exceptions without saying so)

1. One primary CTA per screen.
2. Tokens only; no random hard-coded values.
3. No dead controls; no lorem ipsum; no grey placeholder heroes.
4. 360dp and 1.3× text are design inputs, not afterthoughts.
5. Totals and state visible before commitment.
6. Screenshot it, or say you could not. Never fake the check.
7. Restraint over decoration. If removing an element changes nothing,
   remove it.
8. Every screen gets the same premium standard — detail, settings and
   checkout screens included. A polished home screen with plain inner
   screens is a failed run: same tokens, same hierarchy, real actions
   (add, edit, confirm) visible on every screen, no dead empty space.
9. Device truths are design inputs: safe areas (notch, gesture bar),
   soft-keyboard behaviour on every input, and platform font rendering.
   Golden tests cannot prove these — check on a device/emulator when
   available, and list what remains unverified in the report.
