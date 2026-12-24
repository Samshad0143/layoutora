# Screenshot QA — look at your own work

Compiling is not checking. This loop is the difference between a screen
that is probably fine and a screen you have seen. It is Checkpoint E in
`SKILL.md`; skipping it silently is the one unforgivable shortcut.

## What to capture

Every screen, every time, at minimum:

| Capture | Size | Text scaling |
|---|---|---|
| Standard phone | 390×844dp | 1.0× |
| Small phone | 360×740dp | 1.0× |
| Small phone, large text | 360×740dp | 1.3× |

Plus, when they exist: loading state, empty state, error state, success
state, selected state, sheet/dialog open, and one reduced-motion pass if
the screen has a ceremony or sheet. A state you did not capture is a
state you did not check — list it as unverified in the report.

## How to capture

Preferred, in order:

1. **Golden tests** — repeatable, size-exact, diffable in review.
   Example below.
2. **Running app screenshot** — emulator/simulator/device at the two
   sizes, with system text size raised for the 1.3× pass.
3. **Rendered preview** — any faithful render of the real widget tree.

Whichever route: capture the real screen with realistic data (longest
names, largest prices), not a demo variant with friendly strings.

### Golden test example

```dart
// test/golden/screen_golden_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import the screen and theme under test.
// import 'package:your_app/screens/example_screen.dart';
// import 'package:your_app/design_tokens.dart';

Future<void> pumpAt(
  WidgetTester tester, {
  required Size size,
  double textScale = 1.0,
  required Widget child,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      // theme: buildTheme(AppColors.light, Brightness.light),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const sizes = <String, Size>{
    '390x844': Size(390, 844),
    '360x740': Size(360, 740),
  };

  for (final entry in sizes.entries) {
    testWidgets('ExampleScreen ${entry.key}', (tester) async {
      await pumpAt(
        tester,
        size: entry.value,
        child: const Scaffold(body: SizedBox()), // <- your screen here
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/example_${entry.key}.png'),
      );
    });
  }

  testWidgets('ExampleScreen 360x740 text 1.3x', (tester) async {
    await pumpAt(
      tester,
      size: const Size(360, 740),
      textScale: 1.3,
      child: const Scaffold(body: SizedBox()), // <- your screen here
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/example_360x740_text13.png'),
    );
  });
}
```

Run with `flutter test --update-goldens` to create or refresh images,
then **open and look at the images**. A passing golden test only proves
the screen did not change; your eyes prove it is good. Notes:

- Freeze animations and clocks in golden tests (fixed data, no
  `DateTime.now()` in copy) or goldens will flake.
- Load real fonts in the test setup if the app bundles one; fallback
  font metrics hide overflow that real metrics cause, and vice versa.
- Network images do not load in tests: provide a local asset or a
  deliberate painted hero so the golden shows the intended design, and
  note the substitution in the report.

## The flaw checklist — inspect in this order

Look at each capture and answer honestly. "Probably fine" is not an
answer; zoom in.

1. **Hierarchy:** eye lands 1st/2nd/3rd where the brief said? One hero?
   Primary CTA obviously primary? Anything competing?
2. **Alignment and spacing:** one left edge? Section gaps larger than
   item gaps? Values on the spacing scale, or drifting by 2–4dp?
   Numbers aligned/tabular?
3. **Overflow and clipping:** any yellow/black overflow stripes, clipped
   text, ellipsised price/total/CTA, row squeezed at 360dp or 1.3×?
4. **Contrast:** muted text readable at arm's length? Label on accent
   legible? Text over image/scrim safe in the worst area? Selected
   state visible in the screenshot without squinting?
5. **Tap targets and safe areas:** controls ≥ 48dp, clear of notch and
   home indicator, sticky bar not covering content?
6. **State visibility:** selected/saved/paid/booked obvious? Total
   visible before commitment? Disabled controls look disabled, with a
   reason where needed?
7. **Dead-looking controls:** anything that looks tappable but is not, or
   works but looks inert? Button labels rendered at intended size,
   weight, and colour (see the `styleFrom` label gotcha in
   `anti-patterns.md` — verify in pixels, not in code)?
8. **Copy realism:** names, numbers, dates believable? Any lorem ipsum,
   "Item 1", placeholder grey box, broken image?
9. **Restraint:** one accent doing one job? Decoration budget respected?
   What can be removed without loss? Remove it, then re-capture.

Severity: overflow, clipping of primary content, illegible text, dead
controls, and invisible selected state are **critical** — the loop does
not end while one remains. Spacing drift, weak hierarchy, and excess
decoration are **major** — fix before delivery unless you report why
not. Minor polish is optional and must not delay critical fixes.

## Bounded repair loop

1. Capture all required sizes/states.
2. Write the flaw list, critical first, each flaw named precisely
   ("meta row overflows at 360dp", not "layout feels off").
3. Fix the named flaws — only those. Do not redesign mid-loop; if the
   structure itself is wrong, return to Checkpoint A/C and say so.
4. Re-capture the same sizes/states. Confirm each named flaw is gone
   and no new critical flaw appeared.
5. Repeat until no critical flaw remains. If three iterations pass with
   the same critical flaw unfixed, stop and report the blocker with the
   screenshot evidence instead of looping silently.

Each iteration must be traceable: flaw → fix → new capture. "Tweaked
some spacing" with no named flaw is not an iteration.

## When screenshots are impossible

Sometimes the environment genuinely cannot render: no device/emulator,
no golden setup, missing assets, restricted sandbox. Then:

- **Say so plainly in the report:** "Not screenshot-checked — <reason>."
- Give exact run steps the user can execute, e.g.:
  `flutter test --update-goldens test/golden/screen_golden_test.dart`
  then the golden paths to open; or `flutter run` plus the navigation
  path and the two sizes/text setting to check.
- List what remains visually unverified: hierarchy, overflow at 360dp,
  1.3× text, contrast in situ, button label rendering.
- Still do every non-visual check available: `flutter analyze`, widget
  tests for overflow exceptions at the two sizes, semantics checks.
  Overflow exceptions in tests are evidence; absence of a screenshot is
  not evidence of absence of flaws.
- Never describe, summarise, or praise a screenshot you did not see.
  Never write "visually verified" for code you only read.

## QA report template

Include in the final report (see `SKILL.md` for the full format):

```markdown
### Visual QA
- Captures: 390×844 / 360×740 / 360×740 @1.3× text
  (+ states captured: loading / empty / error / success / selected)
  (or: NOT screenshot-checked — <reason> — run: <exact steps>)
- Iterations: <n>
- Flaws found and fixed:
  - [critical] <flaw> → <fix>
  - [major] <flaw> → <fix>
- Remaining known flaws: <list, or "none">
- Unverified: <states/sizes/checks not done, or "none">
```

Flaws first, no self-praise, no numeric score. The report is how the
user trusts the screen without re-doing your job — make it checkable.
