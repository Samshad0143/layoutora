# Design principles — the taste decisions

Premium is not decoration added at the end. It is a small number of
decisions made early and defended everywhere: one job, one accent,
generous space, honest state, and nothing on screen that cannot justify
its place. This file is those decisions. Values live in `tokens.md`;
structures live in `layout-recipes.md`; bans live in `anti-patterns.md`.

## 1. One screen, one job, one CTA

- State the job in one sentence before coding. "Show today's plan and let
  the user start it" is a job. "Dashboard with stuff" is not.
- Exactly one primary CTA: filled, accent or ink, full-width or clearly
  dominant, in the thumb zone (bottom third or sticky above the safe area).
  Its label is a verb plus object: "Book table", "Start session",
  "Pay ₹1,240" — never "Submit", "Click here", or "OK" for a commitment.
- Secondary actions are outlined or text buttons. Tertiary actions are
  quiet rows, icons with labels, or menu items. If two actions look
  equally important, the brief is unfinished — decide, do not decorate
  around the indecision.
- Destructive actions (delete, cancel booking, sign out) are quiet,
  separated by space, and never the filled primary button on a screen
  whose job is something else.

Test: cover the screen except the primary CTA. Can a first-time user say
what happens when they tap it? If not, rename it or redesign around it.

## 2. Hierarchy is the design

The eye must land in a planned order: 1st, 2nd, 3rd. Build that order
with, in this sequence:

1. **Size** — the hero element is unmistakably largest (headline 32–40,
   hero number 40–56, or a full-bleed image).
2. **Weight and contrast** — ink for primary text, muted for supporting
   text, accent for exactly the thing that matters most after the hero.
3. **Space** — more space above a section than below its heading; groups
   separated by 24–32, items inside a group by 8–16. Space groups things
   more honestly than boxes do.
4. **Position** — top for identity/context, middle for content, bottom
   for action. Do not scatter actions through the scroll.

Rules that follow:

- One hero per screen. Two heroes = no hero.
- Big number, small label. "₹48,250" large, "Total balance" small above
  or below it. Never a small number with a loud label.
- Section headings are quiet (13–15, semibold, maybe letterspaced
  uppercase for labels) so content can be loud.
- If everything is bold, nothing is. Semibold is the ceiling for most
  text; bold is reserved for the hero number or a rare emphasis.
- Alignment is invisible when right and glaring when wrong: one left
  edge for text (screen padding 20–24), numbers right-aligned or tabular
  in lists, icons on a shared column. A 4dp drift reads as carelessness.

## 3. Whitespace and restraint

- Crowded plus colourful reads cheap. Whitespace plus one accent plus a
  confident headline reads premium. When in doubt, remove and enlarge.
- Screen padding 20–24. Vertical rhythm from the spacing scale only
  (4/8/12/16/24/32/48). Breathing room before the primary CTA: at least
  24 above it, safe-area clearance below it.
- One accent colour. It marks the primary CTA, the selected state, and
  at most one other emphasis. If the accent appears in six places, it
  emphasises nothing.
- Borders are hairlines (1dp, low-contrast) or absent. Shadows are one
  soft low shadow or absent. Never heavy border + heavy shadow + fill
  change on the same card.
- Decoration budget: one decorative idea per screen (a layered hero, a
  ring, a texture, an oversized numeral). Everything else is plain and
  precise. Decoration on every element is the fastest route to generic.
- Curation over completeness: "Today's pick", "Next up", "3 near you"
  beats showing everything the database holds. A short, chosen list with
  a "See all" is more premium than forty identical rows.

## 4. Honest, upfront, visible

- **Totals upfront.** Price, total, fees, ETA, duration, and count are
  visible before the commitment tap, and update visibly when options
  change. A total that only appears on the final screen is a trust bug,
  not a design choice.
- **State always visible.** Selected, saved, sent, seen, paid, delivered,
  booked, expired — shown with label + visual change, never colour alone
  where a check/border/label can help. The user should never tap to find
  out what state something is in.
- **No fake pressure.** No invented countdowns, "only 2 left" without a
  real inventory reason, struck-through prices that were never charged,
  or discount shouting. Urgency that is real (a hold expiring) is stated
  once, plainly, with the actual time.
- **Realistic content.** Real-sounding names, places, numbers, and copy
  in every state, including empty and error. Lorem ipsum hides exactly
  the overflow and hierarchy problems QA exists to catch.
- **Errors name the fix.** "Couldn't load bookings. Check your connection
  and try again." plus a Retry button — not "Something went wrong" alone.

## 5. Success gets a ceremony

Completion is a designed moment, not a navigation accident:

- Confirm what happened in past tense with the specifics: "Table booked
  for 2 · Fri 7:30 PM", "₹1,240 paid · Receipt #4821".
- One small motion: check draw, ring completing, receipt sliding up
  (see `motion.md`). 400–700ms total, then stillness. No confetti cannon
  for routine actions; reserve celebration for genuinely rare wins.
- Offer the obvious next step as the new primary CTA ("Add to calendar",
  "View booking", "Done"). Never spinner → sudden unrelated screen with
  no confirmation that anything worked.

## 6. The three visual directions

Pick exactly one per screen. Mixing directions (dark charcoal cards on a
cream editorial page with an immersive photo hero) is how screens end up
looking assembled rather than designed. A whole app may use one direction
as home and another for a single moment (e.g. immersive detail inside a
light app) — that is a deliberate, named exception, not drift.

### A. Calm light editorial

- **Look:** warm ivory/cream base, ink text, one deep accent, hairline
  separators, big tight headlines, quiet rows, photography used sparingly
  and large when used.
- **Use when:** wellness, reading, finance summaries that should feel
  trustworthy, booking flows, settings, anything used daily in daylight.
  The safest premium default; start here unless the category argues
  otherwise.
- **Watch out for:** washing out into bland. Fix with headline size,
  one confident accent moment, and precise spacing — not more colours.

### B. Dark premium charcoal

- **Look:** deep charcoal base (never flat pure black), slightly lifted
  surface, warm off-white ink, one accent that glows by restraint,
  hairlines at low opacity, hero number or artwork carrying the screen.
- **Use when:** media, music, fitness at night, premium tiers, dashboards
  meant to feel like an instrument, evening/ambient contexts.
- **Watch out for:** grey-on-grey mush. Muted text on charcoal still needs
  real contrast (see `responsive-accessibility.md`); surfaces must differ
  enough to read as layers; accent text on charcoal must be checked, not
  assumed.

### C. Image-led immersive

- **Look:** full-bleed photo/artwork top third to half, content sheet
  overlapping with large top radius, text as caption over a scrim,
  sticky action bar carrying total + CTA.
- **Use when:** food, travel, stays, events, products — categories where
  the picture *is* the proof and the decision is sensory.
- **Watch out for:** text over busy image areas (always a scrim or solid
  sheet behind text), layout jump while images load (fixed aspect ratio),
  and no-asset fallback: layered colour/gradient/shapes with intent,
  never a grey box.

## 7. Quick taste checks before QA

Ask of the finished screen, out loud in your report if any answer is no:

1. Can I name the job, the hero, and the primary CTA in one breath each?
2. Is there exactly one accent doing exactly one job?
3. What did I remove? (If nothing, I probably added too much.)
4. Is the total/state visible before the commitment tap?
5. Would this still look intentional at 360dp with 1.3× text?
6. Does every control visibly respond, and does success confirm itself?

Then screenshot it. Taste arguments end where pixels begin
(`screenshot-qa.md`).
