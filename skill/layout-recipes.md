# Layout recipes

Six anatomies cover most premium phone screens. Pick the closest one at
Checkpoint A, adapt it openly, and keep its hierarchy order. Inventing a
structure from scratch is allowed only when none of these fits — say why
in the brief. Values referenced below are from `tokens.md`.

Each recipe states: purpose, hierarchy order, anatomy, spacing/type/colour
decisions, actions, the four states, small-phone behaviour, and the
anti-patterns that most often ruin it. Example screens named here are the
reference implementations in this project; study their structure, not
their surface decoration.

---

## 1. Hero + content sheet

**Demonstrated by:** travel example (booking/hero+sheet).

**Purpose:** a sensory decision — a place, dish, stay, event — where the
image is the proof and the sheet carries the facts and the commitment.

**Hierarchy order:** 1) image/hero, 2) title + key fact (price, rating,
date), 3) supporting detail, 4) sticky total + primary CTA.

**Anatomy:**
- Hero: full-bleed, top 38–50% of screen height, fixed aspect ratio,
  scrim gradient (transparent → 55% black) only where text sits on it.
  Back/save actions float on the hero as 48dp targets with a soft
  surface or scrim chip behind each icon — never bare icons over busy art.
- Content sheet: overlaps hero by 24–32, top radius `radiusSheet` (28),
  `surface` fill, screen padding 24 inside.
- Title 24–28 semibold; meta row (rating · distance · time) 13–14 muted
  with one accent element maximum.
- Key facts row: 3–4 facts maximum, big value / small label, hairline
  separators, no boxes around each fact.
- Body copy short: 2–4 lines visible, "Read more" only if genuinely long.

**Actions:** primary CTA sticky in a bottom bar with the total on the
left ("₹4,850 total" + "incl. taxes" caption) and the CTA right, or
total above a full-width CTA. Secondary actions (share, save, call) are
quiet icon/text actions in the sheet — never competing filled buttons.

**States:** loading = hero-shaped skeleton block + sheet skeleton lines
(no spinner over a blank screen). Empty = not usually applicable; if
details are missing, show what exists and name what is unavailable.
Error = sheet shows the problem and a Retry; hero may still render.
Success = booking confirmation ceremony (see recipe 5).

**Small phone (360dp, 1.3× text):** hero shrinks to ~36% height, sheet
content scrolls, sticky bar never scrolls away. Title wraps to two lines
before it shrinks. Key facts row wraps 2×2 or scrolls horizontally with a
visible cut-off — it never overflows or squeezes text to fit.

**Anti-patterns:** grey placeholder hero; text directly on busy image
without scrim; five filled buttons in the sheet; total hidden until the
next screen; sheet radius small (12) so the overlap looks accidental.

---

## 2. Editorial list

**Demonstrated by:** wellness example (editorial/dashboard-ish).

**Purpose:** browsing chosen content — sessions, articles, classes,
products — where curation and calm matter more than density.

**Hierarchy order:** 1) screen title/greeting, 2) one featured item,
large, 3) quiet list of the rest, 4) one primary action if the screen
has a job beyond browsing (often none — the featured item is the action).

**Anatomy:**
- Eyebrow label (11–12, letterspaced, muted or accent) + display title
  32–36, tight, two lines maximum. Optional one-line subtitle 15 muted.
- Featured item: large card or full-width image block (radius `large`),
  title 20–24, one meta line, one quiet action ("Start · 12 min").
- Rest: rows, not cards — thumbnail 56–72dp (radius `small`) or none,
  row title 16 semibold, one caption line, hairline separator inset to
  the text edge. Selected/active row gets accent marker + semibold, not
  a full colour wash.
- Section labels between groups: label style, 32 above / 12 below.

**Actions:** featured item tap = primary. "See all" is a text action at
the section's right edge. Filter chips, if present, are one row,
scrollable, selected chip = accent fill or accentSoft + ink, others
surface + hairline.

**States:** loading = title skeleton + featured block + 3 row skeletons
in final positions. Empty = centred message, one line of why, one CTA
("Browse all sessions") — never a bare "No items". Error = inline banner
or full-screen message with Retry, keeping any cached content visible.
Success = completion tick on the finished row + quiet confirmation, not
a modal for routine completion.

**Small phone:** featured image aspect ratio holds (16:10 or 4:3); row
titles ellipsise after two lines; captions never wrap to three lines —
shorten the copy. Chips scroll; they do not wrap into a chip cloud.

**Anti-patterns:** every item an identical card with icon+title+subtitle;
featured item the same size as the rest; rainbow category colours; list
with no curation and no end; tiny grey captions carrying real information.

---

## 3. Dashboard summary

**Demonstrated by:** finance example (dashboard); wellness example shares
the greeting + hero-metric opening.

**Purpose:** "how am I doing, and what needs attention?" — balance,
progress, streak, health summary, orders status.

**Hierarchy order:** 1) hero number/metric, 2) one visual (chart, ring,
progress), 3) short attention list, 4) one primary action.

**Anatomy:**
- Small greeting/label row (14 muted) + avatar or settings as a quiet
  48dp target. No loud app bar.
- Hero block: label 12–13 muted above, hero number 40–56 semibold,
  delta/context line below ("+₹2,340 this month" with success colour only
  if genuinely positive). Tabular figures.
- One chart or progress visual maximum above the fold. Bars/rings use
  accent + surfaceMuted track; axis labels 11–12 muted; no chart junk,
  no legend for a single series.
- Attention list: 3–5 rows maximum (recent activity, due items), amount/
  value right-aligned tabular, hairline separators, "See all" text action.
- Quick actions, if any: one row of 3–4 labelled icon actions, quiet
  surface chips — secondary by design, never four filled buttons.

**Actions:** one primary CTA ("Add money", "Start today's session") as a
filled button below the hero or sticky if the list scrolls. Everything
else navigates.

**States:** loading = hero number skeleton bar + chart block + row
skeletons; never show "₹0" while loading (it reads as real data).
Empty (new user) = hero replaced by a welcome + first-step CTA; do not
show an empty chart. Error = last known values may stay, marked stale,
with Retry; never silently zero. Success = updated number animates or
highlights briefly after an action, with confirmation text.

**Small phone:** hero number may drop from 56 to 44 — it never wraps or
clips; long numbers use compact formatting with full value accessible
(semantics label / tap to expand). Chart height shrinks before labels do.
Quick actions stay one row; labels may shorten, targets stay ≥ 48dp.

**Anti-patterns:** six stat cards in a grid all shouting; two charts and
a pie above the fold; gradient hero card with white text as decoration;
numbers misaligned by proportional figures; red/green everywhere instead
of one meaningful delta.

---

## 4. Detail + sticky action

**Demonstrated by:** food example (detail+sticky).

**Purpose:** one item, fully understood, then committed — a dish, product,
service, listing. The decision screen.

**Hierarchy order:** 1) image or title hero, 2) name + price/rating,
3) options/quantity, 4) sticky total + primary CTA.

**Anatomy:**
- Hero image 4:3 or 16:10, radius `large` (inset by screen padding) or
  full-bleed with sheet (recipe 1). Fixed aspect ratio, no jump.
- Title 24–28 semibold; rating/meta row 13–14 muted with accent reserved
  for the rating star or selected state, not both.
- Price near the title, 18–20 semibold — never only in the sticky bar.
- Options as selectable chips/cards with unmistakable selected state
  (accent border 1.5–2dp + accentSoft fill + check where space allows).
  Quantity stepper: 48dp targets, value tabular, disabled state visible
  at minimum.
- Description 15/1.5, short. Ingredients/specs as quiet rows with
  hairlines, label left muted, value right ink.

**Actions:** sticky bottom bar: total left (updates visibly on every
option/quantity change, with a brief highlight), primary CTA right or
full-width below total — "Add · ₹340", "Book · ₹1,240". The CTA label
carrying the total is preferred. Secondary: save/share as quiet actions.

**States:** loading = image block + title/price skeletons + sticky bar
skeleton (bar present but disabled, so layout does not jump). Empty =
item unavailable: say so on the hero, CTA disabled with reason or
replaced by "Notify me". Error = options failed to load: inline message
+ Retry, base item still visible. Success = added/booked ceremony:
check + summary + next step ("View cart", "Done").

**Small phone:** sticky bar stacks total above full-width CTA if the row
would squeeze; option chips wrap to a second row; stepper never shrinks
below 48dp targets. Content scrolls under the bar with bottom padding so
nothing hides behind it.

**Anti-patterns:** total only after tapping; options that look selected
by colour alone with no border/check; dead stepper buttons; price in
tiny grey text; description wall of text pushing options off-screen.

---

## 5. Booking / selection

**Demonstrated by:** travel example (booking/hero+sheet).

**Purpose:** choose among dated/timed/priced options and confirm —
slots, rooms, seats, plans, dates.

**Hierarchy order:** 1) what is being booked + date/context, 2) options
with prices, 3) running total, 4) confirm CTA.

**Anatomy:**
- Context header: item name 20–24 semibold, date/guests/duration as
  editable quiet chips or rows (tap to change, visibly tappable).
- Options: selectable cards (radius `large`, surface, hairline) — name
  16 semibold, 1–2 fact lines 14 muted, price right-aligned 16–18
  semibold with "per night / total" caption. Selected: accent border
  2dp + accentSoft fill + check badge. Unavailable: muted, label
  "Sold out", not tappable, still readable.
- Date strip or calendar: selected day = accent fill + onAccent text;
  today marked distinctly from selected; disabled days muted but legible.
- Summary block before confirm: line items (base, taxes/fees, total),
  hairline above total, total 18–20 semibold. Nothing appears later
  that is not in this block.

**Actions:** one confirm CTA, sticky or after the summary, label carries
the commitment: "Confirm · ₹4,850". Changing options updates total and
CTA label immediately. Back/cancel is quiet.

**States:** loading = option card skeletons with price-shaped bars.
Empty = no options for chosen date: message + nearest available date as
a one-tap action. Error = availability check failed: keep selection,
show Retry, do not clear the user's choices. Success = ceremony:
check draw, booking reference, date/time summary, "Add to calendar" /
"View booking" as next primary.

**Small phone:** option cards stack full-width; price moves below facts
rather than squeezing them; date strip scrolls with selected day centred
or visible; summary labels wrap, amounts never clip.

**Anti-patterns:** fake urgency ("Hurry! 9 people viewing"), struck-through
invented prices, fees revealed after confirm, selected state invisible in
a screenshot, confirm button enabled with nothing selected, countdown
timers that reset.

---

## 6. Profile / settings

**Demonstrated by:** no dedicated example yet — follow this anatomy
directly and QA it the same way.

**Purpose:** identity, account state, and grouped preferences. Used
rarely, must be findable instantly.

**Hierarchy order:** 1) identity header, 2) account state (plan, status),
3) grouped setting rows, 4) sign out / destructive, separated.

**Anatomy:**
- Identity header: avatar 64–72dp or initials disc in accentSoft, name
  20–24 semibold, one muted line (email/plan/member since). Edit action
  quiet ("Edit" text button), 48dp target.
- Status block if relevant (plan, renewal date, usage) as one surface
  card, radius `large`, facts as label/value rows. Upgrade action, if
  present, is the screen's one primary CTA — otherwise there is none,
  and that is fine.
- Groups with label headings (Notifications, Privacy, Support): rows
  56dp minimum height, icon 20–24 in muted or ink (not rainbow), title
  16, optional value/caption right muted, chevron muted. Hairline
  separators inset to title edge. Switches: accent when on, and the row
  itself also tappable.
- Destructive group last, separated by 32: sign out quiet ink or danger
  text, delete account danger text with confirmation dialog naming the
  consequence. Never filled red as a resting state.

**Actions:** rows navigate or toggle with immediate visible feedback.
Changes that save instantly say so ("Saved" caption or snackbar with
undo where destructive). Changes needing confirmation get one primary
"Save" that appears/stickies only when dirty.

**States:** loading = identity skeleton + group row skeletons. Empty =
guest state: explain what signing in unlocks, one sign-in CTA. Error =
profile failed: Retry, settings that work offline still shown. Success =
saved confirmation per change; no modal for a toggle.

**Small phone:** long emails/names ellipsise on one line with full value
in semantics; row values move below titles rather than crushing them;
group spacing holds at 1.3× text by rows growing, not text shrinking.

**Anti-patterns:** rainbow icon tiles; every row a separate floating card;
sign out as the loudest element; settings that silently do nothing;
version number hidden (put it quietly at the bottom — support will ask).
