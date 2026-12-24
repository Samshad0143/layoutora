# Tokens — exact values, no improvisation

Every visual value on the screen comes from this set. If a value you want
is not here, either it is wrong or it becomes a named token with a written
reason. Random hard-coded values are how premium screens quietly become
generic ones.

## Spacing

| Token | Value | Typical use |
|---|---:|---|
| `space4` | 4 | Icon-to-label gap, tight inline gaps |
| `space8` | 8 | Inside a group, chip padding, row internals |
| `space12` | 12 | Between related items, card internal gaps |
| `space16` | 16 | Card padding, between groups' items |
| `space20` | 20 | Screen padding (compact/editorial) |
| `space24` | 24 | Screen padding (default), section gaps |
| `space32` | 32 | Major section separation |
| `space48` | 48 | Hero breathing room, empty-state spacing |

Rules: screen horizontal padding is 20 **or** 24 for the whole screen —
pick one. Space above a section heading is larger than space below it
(e.g. 32 above, 12 below). No 13/17/22-style values anywhere.

## Radius

| Token | Value | Use |
|---|---:|---|
| `radiusSmall` | 12 | Inputs, chips, small cards, buttons (or pill, below) |
| `radiusLarge` | 24 | Cards, sheets' top corners, hero images |
| `radiusSheet` | 28 | Content sheet overlapping a hero (maximum) |
| `radiusPill` | 999 | Primary CTA and chips **only if** pill is the chosen style |

Pick button shape once per app: `radiusSmall` or pill. Never mix both on
one screen. Nested radii: inner radius ≈ outer radius − padding; a 24dp
card with 16dp padding holds 12dp-radius children, not 24dp ones.

## Type scale

Use the platform font or one bundled family with regular/medium/semibold.
Do not load a display font for body text.

| Role | Size | Weight | Line height | Letter spacing |
|---|---:|---|---:|---:|
| Display / hero headline | 32–40 | Semibold | 1.1 | −0.5 |
| Hero number | 40–56 | Semibold | 1.05 | −1 |
| Screen title | 24–28 | Semibold | 1.2 | −0.25 |
| Section title | 20–24 | Semibold | 1.25 | 0 |
| Card / row title | 16–17 | Medium–semibold | 1.35 | 0 |
| Body | 15–16 | Regular | 1.5 | 0 |
| Secondary body | 14 | Regular | 1.45 | 0 |
| Caption / meta | 12–13 | Regular–medium | 1.4 | 0 |
| Label / eyebrow | 11–12 | Semibold | 1.3 | +0.8, uppercase |
| Button label | 15–16 | Semibold | 1.2 | 0 |

Rules: body text is never below 14 for primary content and never light
grey on a light base (see contrast in `responsive-accessibility.md`).
Bold (700) is rare — hero numbers and rare emphasis only. Numbers in
lists and totals use tabular figures where the font supports them
(`fontFeatures: [FontFeature.tabularFigures()]`) so columns align.

## Colour roles

Colour is assigned by role, never picked per widget. One accent per app
direction. Success green is only for confirmation; danger red only for
destructive/error. Example values below are starting points — keep the
roles and contrast relationships if you change the hues.

### Light (calm editorial)

| Role | Example | Use |
|---|---|---|
| `base` | `#FAF7F2` warm ivory | Screen background |
| `surface` | `#FFFFFF` | Cards, sheets, inputs |
| `surfaceMuted` | `#F1ECE3` | Quiet fills, skeleton base, chips |
| `ink` | `#1C1A17` | Primary text, primary CTA fill (ink variant) |
| `muted` | `#6B655C` | Secondary text (check contrast ≥ 4.5:1 on base) |
| `hairline` | `#E5DFD3` | 1dp borders, separators |
| `accent` | `#1F5C4D` deep green (example) | Primary CTA, selected state, key emphasis |
| `onAccent` | `#FFFFFF` | Text/icons on accent |
| `accentSoft` | `#E3EFE9` | Selected chip/card fill, accent-tinted surfaces |
| `success` | `#1E7A46` | Confirmation only |
| `danger` | `#B3261E` | Destructive actions, errors |
| `scrim` | `#000000` at 45–60% | Behind sheets/dialogs, over hero images |

### Dark (premium charcoal)

| Role | Example | Use |
|---|---|---|
| `base` | `#141312` charcoal | Screen background (never `#000000` flat) |
| `surface` | `#1E1C1A` | Cards, sheets, inputs |
| `surfaceMuted` | `#292622` | Quiet fills, skeleton base, chips |
| `ink` | `#F4EFE7` warm off-white | Primary text |
| `muted` | `#A79E91` | Secondary text (check contrast ≥ 4.5:1 on base) |
| `hairline` | `#FFFFFF` at 10–12% | 1dp borders, separators |
| `accent` | `#E8B34B` warm amber (example) | Primary CTA, selected state, key emphasis |
| `onAccent` | `#1C1A17` | Text/icons on accent |
| `accentSoft` | accent at 14–18% over base | Selected chip/card fill |
| `success` | `#4CC38A` | Confirmation only |
| `danger` | `#F08A80` | Destructive actions, errors |
| `scrim` | `#000000` at 55–70% | Behind sheets/dialogs, over hero images |

Rules: never pure black text on pure white as the whole system; never a
purple/blue gradient as a default hero; gradient use is limited to image
scrims and deliberate hero art direction. Text on accent must pass
contrast — check it, do not eyeball it.

## Shadow and border

Pick one elevation language per screen:

- **Hairline language (default, editorial):** no shadow, 1dp `hairline`
  border, surface fill differs from base.
- **Soft shadow language:** one shadow only —
  `BoxShadow(color: ink at 6–8% opacity, blurRadius: 24, offset: (0, 8))`
  on cards/sheets; sticky bars get the mirrored version
  (`offset: (0, -8)`, blur 24, ink at 6%). No second shadow, no coloured
  shadows, no hard offset shadows.

## Motion tokens

Full rules in `motion.md`; values:

| Token | Duration | Curve |
|---|---:|---|
| Press feedback | 100–160ms | `easeOut` |
| Chip/selected toggle | 160–200ms | `easeOut` |
| Sheet / dialog | 240–300ms | `easeOutCubic` in, `easeIn` out |
| Screen enter | ~400ms | `easeOutCubic`, small rise/fade |
| Success ceremony | 400–700ms total | `easeOutCubic` |
| Skeleton shimmer cycle | 1200–1600ms | `linear`, subtle |

## Drop-in Dart

Paste into the app (e.g. `lib/design_tokens.dart`), adjust the accent to
the product, and reference tokens everywhere. Widgets never write raw
values that duplicate a token.

```dart
import 'package:flutter/material.dart';

abstract final class Space {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double screen = 24; // pick 20 or 24, then never mix
}

abstract final class RadiusTokens {
  static const double small = 12;
  static const double large = 24;
  static const double sheet = 28;
  static const double pill = 999;
}

abstract final class MotionTokens {
  static const Duration press = Duration(milliseconds: 140);
  static const Duration toggle = Duration(milliseconds: 180);
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration screenEnter = Duration(milliseconds: 400);
  static const Duration success = Duration(milliseconds: 560);
}

class AppColors {
  const AppColors({
    required this.base,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.success,
    required this.danger,
  });

  final Color base;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color muted;
  final Color hairline;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color success;
  final Color danger;

  static const light = AppColors(
    base: Color(0xFFFAF7F2),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1ECE3),
    ink: Color(0xFF1C1A17),
    muted: Color(0xFF6B655C),
    hairline: Color(0xFFE5DFD3),
    accent: Color(0xFF1F5C4D),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFE3EFE9),
    success: Color(0xFF1E7A46),
    danger: Color(0xFFB3261E),
  );

  static const dark = AppColors(
    base: Color(0xFF141312),
    surface: Color(0xFF1E1C1A),
    surfaceMuted: Color(0xFF292622),
    ink: Color(0xFFF4EFE7),
    muted: Color(0xFFA79E91),
    hairline: Color(0x1FFFFFFF), // white at ~12%
    accent: Color(0xFFE8B34B),
    onAccent: Color(0xFF1C1A17),
    accentSoft: Color(0xFF33291A),
    success: Color(0xFF4CC38A),
    danger: Color(0xFFF08A80),
  );
}

abstract final class AppText {
  static const display = TextStyle(
    fontSize: 36, fontWeight: FontWeight.w600, height: 1.1,
    letterSpacing: -0.5,
  );
  static const heroNumber = TextStyle(
    fontSize: 48, fontWeight: FontWeight.w600, height: 1.05,
    letterSpacing: -1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const screenTitle = TextStyle(
    fontSize: 26, fontWeight: FontWeight.w600, height: 1.2,
    letterSpacing: -0.25,
  );
  static const sectionTitle = TextStyle(
    fontSize: 21, fontWeight: FontWeight.w600, height: 1.25,
  );
  static const rowTitle = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w600, height: 1.35,
  );
  static const body = TextStyle(fontSize: 15.5, height: 1.5);
  static const secondary = TextStyle(fontSize: 14, height: 1.45);
  static const caption = TextStyle(fontSize: 12.5, height: 1.4);
  static const label = TextStyle(
    fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.3,
    letterSpacing: 0.8,
  );
  static const button = TextStyle(
    fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.2,
  );
}

ThemeData buildTheme(AppColors c, Brightness brightness) {
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: c.base,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: brightness,
    ).copyWith(
      surface: c.surface,
      onSurface: c.ink,
      primary: c.accent,
      onPrimary: c.onAccent,
      error: c.danger,
    ),
    dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: Space.s24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.small),
        ),
        // Note: still style the label Text directly at the call site.
        // See anti-patterns.md, "button label rendering".
        textStyle: AppText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: Space.s24),
        side: BorderSide(color: c.hairline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.small),
        ),
        textStyle: AppText.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.s16, vertical: Space.s16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.small),
        borderSide: BorderSide(color: c.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.small),
        borderSide: BorderSide(color: c.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.small),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
    ),
  );
}

/// The one soft shadow. Use it, or use hairlines — not both, heavily.
List<BoxShadow> softShadow(AppColors c) => [
      BoxShadow(
        color: c.ink.withValues(alpha: 0.07),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];
```

Button height: 52dp for the primary CTA (never below 48). Sticky action
bars pad `Space.s16` top, `Space.s24` sides, and safe-area bottom plus
`Space.s12`. Input height lands near 52–56 via padding, not fixed height,
so 1.3× text can grow it.
