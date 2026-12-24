# Gallery — before/after proof

These comparisons come from a controlled A/B test run on 24 December 2026.

**Method, disclosed honestly:**

- Same prompt text on both sides, fresh agent session for every screen.
- "Before" = agent given only the prompt, no access to this skill.
- "After" = agent read the skill first and followed its workflow,
  including one screenshot-QA repair iteration.
- Screenshots rendered at 390x844 via Flutter golden tests; screens were
  also checked at 360x740 with 1.3x text scaling.
- Both sides used the same agent family. The skill itself is built on
  the open Agent Skills standard, so the same files install into
  Claude Code, Codex, Cursor, Gemini CLI, and any agent that supports
  the standard.
- No cherry-picking: all three test categories are shown, including
  finance, the closest pair.

## Prompts used

1. **Wellness:** "Build a premium Flutter wellness app home screen. It
   should show today's plan, a progress indicator, and upcoming sessions,
   with a clear primary action to start today's session."
2. **Finance:** "Build a premium Flutter finance app dashboard screen. It
   should show the account balance, a spending overview, and recent
   transactions, with a clear primary action."
3. **Food:** "Build a premium Flutter food app detail screen for one dish.
   It should show the dish, rating, price, key details, quantity
   selection, and a clear primary action to add it to the order with the
   total visible."

## Files

- `before-after/` — labelled side-by-side comparisons.
- `screenshots/` — individual 390px screenshots (`baseline_*` = no skill,
  `skill_*` = with skill, `*_example_390.png` = further example screens
  built with the skill after the A/B test: travel, food delivery home,
  ride booking, bike taxi, profile/settings; no baseline pairs).

## What the test found

- Skill screens: stronger hierarchy, restraint, and states in all three
  categories; finance was the closest pair (baseline hero was bolder).
- All skill screens passed golden tests at both sizes; the baseline
  finance screen failed a framework assertion at both sizes, and the
  baseline food CTA clipped at large text.
- Screenshot QA caught a real CTA-label rendering flaw on the skill side;
  it was fixed and re-verified. That loop is the point of the skill.
