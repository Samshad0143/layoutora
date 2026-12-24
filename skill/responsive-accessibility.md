# Responsive and accessibility rules

A premium screen that breaks on a small phone or excludes a user with
large text is not premium; it is unfinished. These are design inputs at
Checkpoint A, not fixes at Checkpoint E.

## The two sizes you design for

- **360×740dp** — the small phone. Design here first. If it works at
  360dp wide, 390dp is breathing room; the reverse is not true.
- **390×844dp** — the common modern phone. Check here second for
  balance: hero proportions, whitespace distribution, sticky bar spacing.

Widths between and beyond these must degrade gracefully: content max
width ~560dp centred on tablets/foldables rather than stretching rows
edge to edge; landscape must not trap the primary CTA off-screen
(scrollable content + sticky or reachable action).

## Text scaling to 1.3× (minimum)

- The screen must survive **1.3× text scaling** with no overflow, no
  clipped primary content, and no overlapping text. Test it in QA
  (`screenshot-qa.md`); do not assume.
- Layouts flex: `Expanded`/`Flexible` around text in rows, `Wrap` for
  chip groups, columns that scroll instead of fixed-height boxes.
  Fixed heights are allowed only where content is genuinely fixed
  (avatar, thumbnail) — never around text.
- Ellipsis (`TextOverflow.ellipsis`, explicit `maxLines`) is acceptable
  for secondary text: captions, meta lines, long names in rows. It is
  not acceptable for prices, totals, CTA labels, error messages, or
  anything the user must act on. Those wrap or the layout reflows.
- Buttons grow with text: minimum height 48–52, padding-based sizing,
  label may wrap to two lines on the primary CTA rather than clipping.
  Icon+label buttons keep the icon; the label wraps.
- Do not defeat scaling with `textScaler: TextScaler.linear(1.0)`
  clamps on body content. A clamp on a hero numeral is permissible only
  if the full value remains available (semantics label, tap to expand)
  and you say so in the report.
- Longest realistic strings are the test data: longest name, longest
  city, largest price ("₹1,24,500"), longest CTA label. Design with
  those, not with "Item 1".

## Safe areas and reachability

- Respect `SafeArea` (or explicit `MediaQuery.paddingOf`) top and bottom:
  no content under the status bar, notch, or home indicator. Hero images
  may bleed to the top edge; text and controls on them may not.
- Sticky bottom bars: padding = 12–16 top, screen padding sides,
  safe-area bottom + 12. The bar must not cover scrollable content —
  add matching bottom padding to the scroll view.
- Primary CTA in the thumb zone: bottom third of the screen or sticky.
  A primary action at the top of a tall screen is a reachability bug.
- Keyboard: forms scroll the focused field into view; the primary CTA
  remains reachable above the keyboard or at the end of the form —
  never hidden behind it with no way to proceed.

## Tap targets

- Minimum **48×48dp** for every tappable, including icon buttons, chips,
  stepper +/−, close icons, and text links that act as buttons. Visual
  size may be smaller (a 20dp icon) only if the hit area is padded to 48.
- Adjacent targets need separation: at least 8dp between distinct
  actions so 48dp areas do not overlap ambiguously.
- Rows that navigate are tappable across their full width and height
  (minimum 56dp tall), not only on the chevron.

## Contrast

- Body and secondary text: **≥ 4.5:1** against its background.
- Large text (≥ 24, or ≥ 19 semibold), icons carrying meaning, selected
  borders, and focus indicators: **≥ 3:1**.
- Check the actual pairs from `tokens.md`: muted on base, muted on
  surface, onAccent on accent, ink on accentSoft, text over hero scrims
  (worst-case image area, not the average). Dark direction: muted
  grey-on-charcoal is the usual failure — measure it.
- Colour is never the only signal: selected = border/check/label plus
  colour; error = message plus colour; positive/negative delta = sign
  or arrow plus colour; required field = label marking, not red alone.

## Semantics and screen readers

- Every tappable has a semantics label describing outcome:
  "Book table for 2, Friday 7:30 PM", "Remove item", "Open settings".
  Icon-only buttons without labels are unfinished.
- Images that carry information get a label; decorative images are
  excluded (`excludeFromSemantics: true`) so they do not add noise.
- Hero numbers and totals read as full values ("Total balance,
  48,250 rupees"), not digit soup or compact abbreviations alone.
- State changes announce: selected option, total updates, saved,
  error arrival (`Semantics(liveRegion: true)` or platform equivalent
  for important changes; do not announce every keystroke).
- Loading skeletons are excluded from semantics with one "Loading"
  announcement; the loaded content then becomes reachable.

## Focus and reading order

- Reading/focus order follows visual order: title → hero → content →
  primary CTA. Use `Semantics` ordering/`OrdinalSortKey` only to fix a
  genuine mismatch (e.g. sticky bar declared early in the tree).
- Focus indicator visible for keyboard/switch navigation: accent outline
  ≥ 3:1, never removed for aesthetics.
- Dialogs/sheets trap focus while open and return it to the invoking
  control on close. Dismiss actions are reachable and labelled.

## Motion sensitivity

Reduced-motion behaviour is specified in `motion.md` and is part of
accessibility, not polish: honour `disableAnimations`, keep all
information available without animation, and include it in QA when the
screen has a sheet or ceremony.

## Pre-QA checklist

- [ ] 360dp wide: no overflow, no squeezed rows, CTA reachable.
- [ ] 1.3× text: no clipping of price/total/CTA/error; rows grow.
- [ ] Safe areas clear top and bottom; sticky bar pads correctly.
- [ ] Every target ≥ 48dp with ≥ 8dp separation.
- [ ] Text pairs measured ≥ 4.5:1 (≥ 3:1 large/icons/borders).
- [ ] Selected/error/delta states readable without colour.
- [ ] Semantics labels on all controls; decorative images excluded.
- [ ] Focus order = visual order; focus visible.
