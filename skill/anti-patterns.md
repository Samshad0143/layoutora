# Anti-patterns — banned, with the replacement

Each pattern below is banned in delivered screens. "Instead" is the
required move, not a suggestion. If a brief genuinely demands an exception,
name it in the design report with the reason — silent exceptions are how
standards die.

## 1. Generic identical card stack

**Pattern:** every item is the same card — icon in a tinted square, title,
subtitle, chevron — repeated down the screen with no hierarchy.
**Why it fails:** nothing is chosen, nothing is important; it reads as a
template because it is one.
**Instead:** curate. One featured item large, the rest as quiet rows with
hairline separators (editorial list recipe). Vary by importance, not by
random decoration. Icons only where they aid scanning; a row that needs
no icon gets none.

## 2. Default purple/blue gradient hero

**Pattern:** purple-to-blue gradient banner, white bold text, generic
shape blobs — the unmistakable "generated UI" tell.
**Why it fails:** it belongs to no brand and no category; users read it
as placeholder.
**Instead:** pick a direction (`design-principles.md`): warm ivory
editorial, charcoal, or a real image-led hero. Gradients only as image
scrims or deliberate art direction in the product's own accent family.

## 3. Competing CTAs

**Pattern:** three filled buttons of equal weight ("Book", "Call",
"Directions"), or a primary CTA plus a same-size accent banner plus a
floating action button all shouting.
**Why it fails:** equal emphasis is no emphasis; the user must do the
prioritisation the designer skipped.
**Instead:** one filled primary CTA with a verb+object label. Secondary
= outlined/text. Tertiary = quiet row/icon. Decide at Checkpoint A.

## 4. Discount shouting and fake urgency

**Pattern:** "50% OFF!!!", red badges on everything, countdown timers
that reset, "Only 2 left" with no inventory behind it, struck-through
prices never charged.
**Why it fails:** it trades trust for a tap, and premium positioning
cannot survive it.
**Instead:** price plainly, savings stated once in caption text if real,
genuine scarcity stated once with the actual fact ("2 tables left at
7:30 PM"). Totals upfront, fees included in the summary block.

## 5. Tiny grey text carrying real information

**Pattern:** 11–12dp light-grey body text, prices in muted caption style,
terms nobody can read.
**Why it fails:** illegible is illegible; contrast failures exclude
users and read as hiding something.
**Instead:** body 15–16 ink, secondary 14, captions 12–13 only for meta.
Muted colour still ≥ 4.5:1 on its background. Price/total at title
weight near the decision.

## 6. Random hard-coded values

**Pattern:** `Color(0xFF3A7BD5)` inline, padding 13/17/22, fontSize 14.5
here and 15.5 there, radius 9 on one card and 18 on its neighbour.
**Why it fails:** drift compounds; every screen becomes a slightly
different app, and no value can be changed globally.
**Instead:** tokens only (`tokens.md`). A new value becomes a named
token with a reason, or it does not ship. Grep the file before delivery.

## 7. Overflow rows and big-phone assumptions

**Pattern:** fixed-width rows, three text columns that fit at 430dp and
explode at 360dp, buttons whose labels clip at 1.3× text.
**Why it fails:** the small phone is a real user's phone; overflow
stripes and clipped prices are critical flaws.
**Instead:** design at 360dp, flex with `Expanded`/`Wrap`, stack the
sticky bar when squeezed, ellipsise only secondary text, and prove it
in QA captures at 360×740 and 1.3× text.

## 8. Spinner-only loading

**Pattern:** centred spinner on a blank screen for every load, or "₹0"
shown while the real balance loads.
**Why it fails:** blank + spinner says nothing about what is coming,
shifts layout when content lands, and fake zeroes read as real data.
**Instead:** the loading ladder (`motion.md`): skeleton matching final
layout for content, inline button progress for actions, labels for long
waits, existing content kept during refresh.

## 9. Empty state with no next step

**Pattern:** "No items found." centred on an empty screen. Error twin:
"Something went wrong." with no retry.
**Why it fails:** a dead end. The user cannot tell whether to wait, act,
or leave.
**Instead:** empty = one line of why + one next-step CTA ("Browse all
sessions", "Add your first item"). Error = what failed in plain words +
Retry (and keep the user's selections/input intact).

## 10. Lorem ipsum and fake-looking filler

**Pattern:** lorem ipsum, "Item 1 / Description here", "John Doe",
prices like "$99.99" everywhere, grey placeholder boxes for images.
**Why it fails:** filler hides overflow, hierarchy, and contrast problems
— exactly what QA exists to catch — and ships embarrassingly when missed.
**Instead:** realistic names, places, numbers, dates at longest plausible
length. No image asset? Build the hero from layered colour/gradient/
shapes with intent, fixed aspect ratio, no layout jump.

## 11. Dead buttons and inert-looking controls

**Pattern:** `onPressed: () {}`, rows that look tappable but do nothing,
icons with no feedback, a stepper that stops responding at the minimum
with no disabled styling.
**Why it fails:** one dead control teaches the user that nothing on the
screen can be trusted.
**Instead:** every visible control works with visible feedback within
~100ms, or is visibly disabled with a reason, or is removed. Tap-test
in QA; do not trust the code reading.

## 12. Decoration everywhere

**Pattern:** shadow + border + gradient + badge + icon + colour wash on
every element; five accent colours; animation on every row forever.
**Why it fails:** emphasis everywhere is emphasis nowhere; the screen
reads busy and cheap regardless of effort spent.
**Instead:** one decorative idea per screen, one accent, hairlines or
one soft shadow, motion that explains change. The removal test: delete
an element; if nothing is lost, it stays deleted.

## 13. Button label rendering — the `styleFrom(textStyle: …)` gotcha

**Pattern:** styling a button only through
`FilledButton.styleFrom(textStyle: …)` (or the theme's button
`textStyle`) and assuming the label renders at that size, weight, and
colour.
**Why it fails:** caught in real screenshot QA — the label did not render
as the code suggested. A `Text` child with its own `style` overrides the
button's `textStyle`; `textStyle` in `styleFrom` does not reliably carry
colour (foreground colour is a separate property), and inherited/default
styles can quietly win. The code looks right; the pixels are wrong —
small, light, or wrong-coloured labels on the most important control on
the screen.
**Instead:** style the label directly at the call site, and set
foreground colour explicitly:

```dart
FilledButton(
  onPressed: onBook,
  style: FilledButton.styleFrom(
    backgroundColor: colors.accent,
    foregroundColor: colors.onAccent, // icon + label colour source
    minimumSize: const Size(0, 52),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RadiusTokens.small),
    ),
  ),
  child: Text(
    'Book table · ₹1,240',
    style: AppText.button.copyWith(color: colors.onAccent),
  ),
)
```

Then verify the label in the QA screenshot — size, weight, colour,
contrast — not in the source. The same rule applies to outlined/text
buttons and chips: the label `Text` carries its own style, always.

## 14. Surprise totals and hidden state

**Pattern:** fees/taxes appearing only on the final screen; selected
option indistinguishable from unselected; "saved" with no visible
confirmation; status the user must tap to discover.
**Why it fails:** the user commits without the facts, then feels tricked
— the fastest way to lose a booking and a customer.
**Instead:** summary block with line items before confirm, CTA label
carrying the total, selected state = border + fill + check, success
ceremony naming what happened (`design-principles.md`, `motion.md`).
