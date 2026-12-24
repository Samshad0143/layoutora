# Motion

Motion explains change; it does not decorate. Every animation answers
one question: what just happened, or what is about to? If an animation
answers neither, delete it. Durations and curves below are tokens
(`tokens.md`) — use them, do not invent per-widget timings.

## Duration and easing tokens

| Moment | Duration | Curve |
|---|---:|---|
| Press feedback (scale/colour) | 100–160ms | `Curves.easeOut` |
| Chip / toggle / selected change | 160–200ms | `Curves.easeOut` |
| Sheet or dialog enter | 240–300ms | `Curves.easeOutCubic` |
| Sheet or dialog exit | 180–220ms | `Curves.easeIn` |
| Screen enter | ~400ms | `Curves.easeOutCubic` |
| Success ceremony (total) | 400–700ms | `Curves.easeOutCubic` |
| Skeleton shimmer cycle | 1200–1600ms | `Curves.linear` |

Hard limits: nothing interactive waits longer than 300ms to respond
visibly. Nothing loops except skeleton shimmer and a genuine progress
indicator. Bounce/elastic curves are banned for routine UI; they read as
playful in a demo and cheap in daily use.

## Press feedback

- Every tappable shows feedback within ~100ms: ink ripple, surface
  darkening/lightening by one step, or scale to 0.98 — pick one language
  per app. Custom gesture detectors must implement feedback explicitly;
  a bare `GestureDetector` with no visual change is a dead-feeling button.
- Primary CTA press: slight darken/scale, label stays legible throughout.
  Disabled state: muted fill, muted label, no press response, and where
  the reason is not obvious, a caption explaining it ("Select a date").
- Selected state changes animate border/fill over 160–200ms so the eye
  can follow what changed — especially when a total updates at the same
  time (highlight the total briefly: accentSoft flash or weight change,
  200ms, then settle).

## Sheets, dialogs, page transitions

- **Bottom sheet:** slides up 240–300ms easeOutCubic, scrim fades in
  sync to 45–60% black. Drag handle visible when draggable. Dismiss:
  scrim tap, swipe down, and a visible close action for anything
  containing a form or commitment. Content inside does not animate
  separately — one moving object at a time.
- **Dialog:** fade + scale from 0.96, 200–240ms. Reserved for
  confirmations and destructive warnings; routine choices belong in a
  sheet or inline.
- **Page transition:** shared-axis or fade-through feel — new screen
  fades in with a small rise (8–16dp), ~400ms easeOutCubic on first
  enter; standard platform transition for push/pop afterwards. Hero
  elements (image, title) may carry across with a `Hero` only when the
  same element truly continues; mismatched heroes are worse than none.
- **List enter:** items fade/rise in a short stagger (30–50ms apart,
  first ~6 items only) on first load. Rebuilds, scroll, and refresh do
  not replay the stagger.

## Success ceremony

Completion is confirmed in 400–700ms, then stillness:

1. Check mark draws (stroke animation) or ring completes, 320–450ms.
2. Confirmation text fades/rises in: past tense + specifics
   ("Booked for 2 · Fri 7:30 PM", reference number if one exists).
3. Next-step primary CTA appears ("View booking", "Done").

Rules: one ceremony element, not three. No confetti for routine actions
(added to cart, saved, sent). Colour: success green for the check/ring,
ink for text — the whole screen does not turn green. If the action can
fail after the tap (payment, booking), show progress first and the
ceremony only on confirmed success; never celebrate optimistically and
then retract.

## Loading ladder

Loading is staged by expected duration, not a spinner for everything:

| Wait | Treatment |
|---|---|
| Under ~300ms | Nothing. Do not flash a skeleton for instant loads. |
| ~300ms–2s, content | Skeleton matching final layout: same blocks, radii, and positions as the loaded screen, `surfaceMuted` with subtle shimmer. Layout must not jump when content arrives. |
| Action in progress (pay, book, save) | Button shows inline progress + label change ("Paying…"), button disabled, rest of screen stable. Never a full-screen spinner hiding context. |
| Over ~2s or unknown | Skeleton or progress plus a plain label of what is happening ("Checking availability…"). After ~8s, offer cancel/retry. |
| Background refresh | Existing content stays; small inline indicator only. Content never blanks to reload. |

Skeleton rules: shapes mirror real content (hero block, title bar at
~60% width, row lines), radius matches tokens, shimmer contrast is low
(surfaceMuted → slightly lighter), and skeletons are excluded from
semantics with a single "Loading" announcement. A centred spinner alone
on an empty screen is an anti-pattern (see `anti-patterns.md`).

## Reduced motion

- Respect the platform setting: `MediaQuery.disableAnimationsOf(context)`
  (and `accessibleNavigation` where relevant). When reduced motion is on:
  press feedback becomes instant colour change (no scale), sheets/dialogs
  fade without travel, screen enter is a short fade or none, skeleton
  shimmer becomes a static muted fill, success check appears complete
  without drawing.
- Never gate information behind animation: anything an animation reveals
  must be present and readable in the reduced-motion path.
- Test it: QA includes one pass with animations disabled if the screen
  contains a ceremony or sheet (see `screenshot-qa.md`).

## Implementation notes

- Prefer implicit animations (`AnimatedContainer`, `AnimatedOpacity`,
  `AnimatedSwitcher`) for state changes; reach for explicit
  `AnimationController` only for the ceremony, shimmer, or orchestrated
  sequences. Dispose controllers; a leaked ticker is a bug, not a detail.
- Animate transform and opacity, not layout size, where possible —
  animating padding/height of large subtrees causes jank and overflow
  flashes mid-animation.
- Mid-animation states must not overflow: a sheet or card growing into
  place still respects 360dp width and 1.3× text at every frame.
