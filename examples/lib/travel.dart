import 'package:flutter/material.dart';

/// Travel booking / detail screen — one stay, one decision.
///
/// Design brief
/// - One job: help the guest decide and reserve this single lake-view stay,
///   with the full total (nights, extra guests, cleaning, taxes) visible
///   before they commit — no surprise at the end.
/// - One primary CTA: "Reserve" in a sticky bottom bar, total beside it.
///   Everything else (favourite, dates, guests) is secondary or quiet.
/// - Visual direction: image-led immersive. A painted dusk scene over the
///   lake (sky, sun, hills, haveli silhouette, boat, reflections) fills the
///   top third; a calm warm-ivory sheet overlaps it with the details.
/// - Hierarchy: hero scene → stay name → rating/location → price per night
///   → key facts → dates → guests → price breakdown → sticky total + CTA.
/// - States: date cards show a clear selected state, the guest stepper
///   explains its limits, favourite toggles, and reserving ends in a small
///   success ceremony (confirmation sheet), never a bare spinner.
/// - Responsive risks: 360dp width and 1.3x text scaling — rows wrap or
///   flex, the price badge drops to its own line, date cards grow taller
///   instead of clipping, and the bottom bar keeps total + CTA reachable.
///
/// Copy / adapt notes
/// - Swap the stay: change the name, rating, description, facts and the
///   `_nightlyRate` / `_cleaningFee` / `_extraGuestFee` constants; the
///   breakdown and total recompute from those numbers alone.
/// - Swap the dates: edit `_dateOptions` (label, weekday line, nights).
///   Any number of options works; three keeps the row readable at 360dp.
/// - Swap the scene: `_LakeScenePainter` is self-contained — recolour the
///   sky/hills/lake or redraw the silhouette for a beach, desert or city
///   stay without touching layout. No image asset or network call needed.
/// - Wire it up: replace `_reserve`'s confirmation sheet with your booking
///   call, and lift `_dateIndex` / `_guests` into your state management.
/// - The CTA label `Text` is styled directly (colour, size, weight) rather
///   than through `FilledButton.styleFrom(textStyle: ...)`, so the label
///   renders exactly as written in every theme.

/// Design tokens — the only colours, spacing, radii and type sizes used below.
class _T {
  static const ivory = Color(0xFFFBF6EE);
  static const sheet = Color(0xFFFFFDF8);
  static const ink = Color(0xFF1D2A28);
  static const muted = Color(0xFF5C6B66);
  static const accent = Color(0xFF14524C);
  static const accentSoft = Color(0xFFE1ECE8);
  static const gold = Color(0xFFB7791F);
  static const hairline = Color(0xFFE6DDCE);
  static const success = Color(0xFF2E7D4F);
  static const successSoft = Color(0xFFE3F0E7);

  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  static const rSmall = 12.0;
  static const rCard = 20.0;
  static const rLarge = 28.0;

  static const display = TextStyle(
    fontSize: 32,
    height: 1.12,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    color: ink,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const body = TextStyle(
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: muted,
  );
  static const label = TextStyle(
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: accent,
  );
  static const caption = TextStyle(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: muted,
  );
}

/// Indian digit grouping: 19768 -> "19,768", 123456 -> "1,23,456".
String _rupees(int amount) {
  final digits = amount.toString();
  if (digits.length <= 3) return '₹$digits';
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '₹${groups.join(',')},$lastThree';
}

class _DateOption {
  const _DateOption({
    required this.range,
    required this.weekdays,
    required this.nights,
    required this.summary,
    required this.semanticsLabel,
  });

  final String range;
  final String weekdays;
  final int nights;
  final String summary;
  final String semanticsLabel;
}

class TravelScreen extends StatefulWidget {
  const TravelScreen({super.key});

  @override
  State<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends State<TravelScreen> {
  static const _nightlyRate = 8450;
  static const _cleaningFee = 750;
  static const _extraGuestFee = 900;
  static const _includedGuests = 2;
  static const _maxGuests = 4;
  static const _taxRate = 0.12;

  static const _dateOptions = [
    _DateOption(
      range: '8–10 Jan',
      weekdays: 'Fri–Sun',
      nights: 2,
      summary: 'Fri 8 – Sun 10 Jan 2027',
      semanticsLabel: '8 to 10 January, Friday to Sunday, 2 nights',
    ),
    _DateOption(
      range: '15–18 Jan',
      weekdays: 'Fri–Mon',
      nights: 3,
      summary: 'Fri 15 – Mon 18 Jan 2027',
      semanticsLabel: '15 to 18 January, Friday to Monday, 3 nights',
    ),
    _DateOption(
      range: '22–24 Jan',
      weekdays: 'Fri–Sun',
      nights: 2,
      summary: 'Fri 22 – Sun 24 Jan 2027',
      semanticsLabel: '22 to 24 January, Friday to Sunday, 2 nights',
    ),
  ];

  int _dateIndex = 0;
  int _guests = 2;
  bool _favourite = false;
  bool _reserved = false;

  _DateOption get _dates => _dateOptions[_dateIndex];
  int get _staySubtotal => _nightlyRate * _dates.nights;
  int get _extraGuests =>
      _guests > _includedGuests ? _guests - _includedGuests : 0;
  int get _extraGuestTotal => _extraGuests * _extraGuestFee * _dates.nights;
  int get _taxes => ((_staySubtotal + _extraGuestTotal) * _taxRate).round();
  int get _total => _staySubtotal + _extraGuestTotal + _cleaningFee + _taxes;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _selectDates(int index) {
    if (index == _dateIndex) return;
    setState(() {
      _dateIndex = index;
      _reserved = false;
    });
  }

  void _changeGuests(int delta) {
    final next = _guests + delta;
    if (next < 1) {
      _showMessage('At least 1 guest is needed to book');
      return;
    }
    if (next > _maxGuests) {
      _showMessage('This suite sleeps up to $_maxGuests guests');
      return;
    }
    setState(() {
      _guests = next;
      _reserved = false;
    });
  }

  void _toggleFavourite() {
    setState(() => _favourite = !_favourite);
    _showMessage(
      _favourite ? 'Saved to your favourites' : 'Removed from favourites',
    );
  }

  Future<void> _reserve() async {
    setState(() => _reserved = true);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => _ConfirmationSheet(
        datesSummary: _dates.summary,
        nights: _dates.nights,
        guests: _guests,
        total: _total,
        reduceMotion: reduceMotion,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: _T.ivory,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 340,
                    child: _Hero(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 292),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: _T.sheet,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(_T.rLarge),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        _T.s20,
                        _T.s32,
                        _T.s20,
                        _T.s24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LAKE-VIEW SUITE · UDAIPUR',
                            style: _T.label,
                          ),
                          const SizedBox(height: _T.s12),
                          const Text('Neel Kamal Haveli', style: _T.display),
                          const SizedBox(height: _T.s12),
                          const _RatingRow(),
                          const SizedBox(height: _T.s24),
                          const _PriceRow(nightlyRate: _nightlyRate),
                          const SizedBox(height: _T.s16),
                          const Text(
                            'A quiet suite above Lake Pichola, with a '
                            'private balcony facing the City Palace. Wake '
                            'to mist on the water, breakfast on the '
                            'rooftop, and the old city a five-minute '
                            'walk away.',
                            style: _T.body,
                          ),
                          const SizedBox(height: _T.s24),
                          const _FactsRow(),
                          const SizedBox(height: _T.s24),
                          const Divider(height: 1, color: _T.hairline),
                          const SizedBox(height: _T.s24),
                          const Text('Your dates', style: _T.title),
                          const SizedBox(height: _T.s4),
                          const Text(
                            'Check-in from 2 pm · Check-out by 11 am',
                            style: _T.caption,
                          ),
                          const SizedBox(height: _T.s16),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < _dateOptions.length; i++)
                                  ...[
                                    if (i > 0) const SizedBox(width: _T.s8),
                                    Expanded(
                                      child: _DateCard(
                                        option: _dateOptions[i],
                                        selected: i == _dateIndex,
                                        onTap: () => _selectDates(i),
                                      ),
                                    ),
                                  ],
                              ],
                            ),
                          ),
                          const SizedBox(height: _T.s24),
                          _GuestsRow(
                            guests: _guests,
                            maxGuests: _maxGuests,
                            reduceMotion: reduceMotion,
                            onMinus: () => _changeGuests(-1),
                            onPlus: () => _changeGuests(1),
                          ),
                          const SizedBox(height: _T.s24),
                          _BreakdownCard(
                            nightlyRate: _nightlyRate,
                            nights: _dates.nights,
                            staySubtotal: _staySubtotal,
                            extraGuests: _extraGuests,
                            extraGuestFee: _extraGuestFee,
                            extraGuestTotal: _extraGuestTotal,
                            cleaningFee: _cleaningFee,
                            taxes: _taxes,
                            total: _total,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        _T.s16,
                        _T.s8,
                        _T.s16,
                        0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _RoundButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Back',
                            onPressed: () async {
                              final popped =
                                  await Navigator.of(context).maybePop();
                              if (!popped && context.mounted) {
                                _showMessage('Already at this stay');
                              }
                            },
                          ),
                          _RoundButton(
                            icon: _favourite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            tooltip: _favourite
                                ? 'Remove from favourites'
                                : 'Save to favourites',
                            iconColor: _favourite ? _T.gold : _T.ink,
                            onPressed: _toggleFavourite,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _BottomBar(
            total: _total,
            nights: _dates.nights,
            guests: _guests,
            reserved: _reserved,
            reduceMotion: reduceMotion,
            onReserve: _reserve,
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label:
          'Illustration of dusk over Lake Pichola in Udaipur: a haveli on '
          'the water, hills behind, and a small boat in the foreground',
      child: const CustomPaint(
        painter: _LakeScenePainter(),
        size: Size.infinite,
      ),
    );
  }
}

/// The stay's setting, drawn with intent: dusk sky, low sun, Aravalli
/// hills, a cream haveli silhouette on the lake, a boat, and reflections.
/// No placeholder box, no network image.
class _LakeScenePainter extends CustomPainter {
  const _LakeScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.62;

    // Sky.
    final skyRect = Rect.fromLTWH(0, 0, w, horizon);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC9DDD2),
            Color(0xFFF3D3A7),
            Color(0xFFF0AF7E),
          ],
          stops: [0, 0.55, 1],
        ).createShader(skyRect),
    );

    // Low sun with a soft glow, sitting just above the haveli roofline.
    final sunCentre = Offset(w * 0.66, h * 0.40);
    canvas.drawCircle(
      sunCentre,
      w * 0.17,
      Paint()
        ..color = const Color(0x66FFE3B3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawCircle(
      sunCentre,
      w * 0.072,
      Paint()..color = const Color(0xFFFFEFCB),
    );

    // Thin dusk clouds.
    final cloud = Paint()..color = const Color(0x59FFF6E6);
    for (final c in const [
      [0.08, 0.14, 0.30],
      [0.52, 0.09, 0.24],
      [0.72, 0.20, 0.20],
      [0.18, 0.27, 0.18],
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * c[0], h * c[1], w * c[2], 7),
          const Radius.circular(4),
        ),
        cloud,
      );
    }

    // Birds, small arcs high on the left.
    final bird = Paint()
      ..color = const Color(0x99334A45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (final b in const [
      [0.20, 0.16, 9.0],
      [0.28, 0.12, 7.0],
      [0.34, 0.19, 6.0],
    ]) {
      final centre = Offset(w * b[0], h * b[1]);
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: b[2]),
        3.6,
        2.2,
        false,
        bird,
      );
    }

    // Distant hills.
    final distant = Path()
      ..moveTo(0, horizon)
      ..lineTo(0, h * 0.50)
      ..quadraticBezierTo(w * 0.18, h * 0.40, w * 0.38, h * 0.49)
      ..quadraticBezierTo(w * 0.55, h * 0.56, w * 0.72, h * 0.47)
      ..quadraticBezierTo(w * 0.88, h * 0.40, w, h * 0.48)
      ..lineTo(w, horizon)
      ..close();
    canvas.drawPath(
      distant,
      Paint()..color = const Color(0xCC7D9C92),
    );

    // Nearer hills framing the lake on both sides.
    final leftHill = Path()
      ..moveTo(0, horizon)
      ..lineTo(0, h * 0.46)
      ..quadraticBezierTo(w * 0.16, h * 0.36, w * 0.30, h * 0.50)
      ..quadraticBezierTo(w * 0.38, h * 0.57, w * 0.44, horizon)
      ..close();
    canvas.drawPath(leftHill, Paint()..color = const Color(0xFF3E6B62));

    final rightHill = Path()
      ..moveTo(w, horizon)
      ..lineTo(w, h * 0.44)
      ..quadraticBezierTo(w * 0.88, h * 0.36, w * 0.80, h * 0.50)
      ..quadraticBezierTo(w * 0.76, h * 0.57, w * 0.74, horizon)
      ..close();
    canvas.drawPath(rightHill, Paint()..color = const Color(0xFF2C5A54));

    // Lake.
    final lakeRect = Rect.fromLTWH(0, horizon, w, h - horizon);
    canvas.drawRect(
      lakeRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2F6F68), Color(0xFF143C3A)],
        ).createShader(lakeRect),
    );

    _paintHaveli(canvas, size, horizon);
    _paintReflections(canvas, size, horizon);
    _paintBoat(canvas, size);
    _paintReeds(canvas, size);
  }

  void _paintHaveli(Canvas canvas, Size size, double horizon) {
    final w = size.width;
    final h = size.height;
    final cream = Paint()..color = const Color(0xFFF3E5CB);
    final creamShade = Paint()..color = const Color(0xFFE3CDA6);
    final window = Paint()..color = const Color(0xFF2C5A54);

    // Island the haveli sits on.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.66, horizon + 3),
        width: w * 0.46,
        height: h * 0.045,
      ),
      Paint()..color = const Color(0xFF1E4542),
    );

    // Main block and side wings.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.565, h * 0.505, w * 0.755, horizon),
      cream,
    );
    canvas.drawRect(
      Rect.fromLTRB(w * 0.515, h * 0.545, w * 0.575, horizon),
      creamShade,
    );
    canvas.drawRect(
      Rect.fromLTRB(w * 0.745, h * 0.545, w * 0.805, horizon),
      creamShade,
    );

    // Domes: one large over the main block, two smaller over the wings.
    void dome(double cx, double baseY, double radius) {
      final path = Path()
        ..moveTo(cx - radius, baseY)
        ..quadraticBezierTo(cx - radius, baseY - radius * 1.15, cx,
            baseY - radius * 1.3)
        ..quadraticBezierTo(
            cx + radius, baseY - radius * 1.15, cx + radius, baseY)
        ..close();
      canvas.drawPath(path, cream);
      canvas.drawCircle(
        Offset(cx, baseY - radius * 1.38),
        2.2,
        Paint()..color = const Color(0xFFB7791F),
      );
    }

    dome(w * 0.66, h * 0.505, w * 0.052);
    dome(w * 0.545, h * 0.545, w * 0.030);
    dome(w * 0.775, h * 0.545, w * 0.030);

    // Arched windows, two rows on the main block.
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < 5; col++) {
        final x = w * (0.585 + col * 0.036);
        final y = h * (0.525 + row * 0.045);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 6, 11),
            const Radius.circular(3),
          ),
          window,
        );
      }
    }
    // One lit window — someone is home.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.657, h * 0.57, 6, 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFF2B25C),
    );
  }

  void _paintReflections(Canvas canvas, Size size, double horizon) {
    final w = size.width;
    final h = size.height;

    // Sun path: warm streaks under the sun.
    final sunStreak = Paint()
      ..color = const Color(0x8CF7C873)
      ..strokeCap = StrokeCap.round;
    // Centre x jitters around the sun (0.66); half-width shrinks with depth.
    const sunRows = [
      [0.660, 0.070],
      [0.645, 0.052],
      [0.675, 0.058],
      [0.650, 0.042],
      [0.668, 0.046],
      [0.658, 0.034],
    ];
    for (var i = 0; i < sunRows.length; i++) {
      final y = horizon + h * (0.035 + i * 0.038);
      final halfWidth = w * sunRows[i][1];
      sunStreak.strokeWidth = 3.2 - i * 0.3;
      canvas.drawLine(
        Offset(w * sunRows[i][0] - halfWidth, y),
        Offset(w * sunRows[i][0] + halfWidth, y),
        sunStreak,
      );
    }

    // Haveli reflection: short cream dashes under the island.
    final creamStreak = Paint()
      ..color = const Color(0x59F3E5CB)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final y = horizon + h * (0.045 + i * 0.040);
      final inset = w * (0.02 + i * 0.018);
      canvas.drawLine(
        Offset(w * 0.545 + inset, y),
        Offset(w * 0.775 - inset, y),
        creamStreak,
      );
    }

    // Scattered light on the rest of the water.
    final glint = Paint()
      ..color = const Color(0x40FFF6E6)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    const glints = [
      [0.06, 0.68, 0.10],
      [0.30, 0.66, 0.07],
      [0.86, 0.70, 0.09],
      [0.12, 0.82, 0.08],
      [0.44, 0.78, 0.06],
      [0.90, 0.84, 0.07],
    ];
    for (final g in glints) {
      canvas.drawLine(
        Offset(w * g[0], h * g[1]),
        Offset(w * (g[0] + g[2]), h * g[1]),
        glint,
      );
    }
  }

  void _paintBoat(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = Paint()..color = const Color(0xFF102E2C);

    // Hull.
    final hull = Path()
      ..moveTo(w * 0.07, h * 0.745)
      ..quadraticBezierTo(w * 0.20, h * 0.795, w * 0.35, h * 0.745)
      ..quadraticBezierTo(w * 0.37, h * 0.72, w * 0.39, h * 0.715)
      ..lineTo(w * 0.36, h * 0.735)
      ..lineTo(w * 0.10, h * 0.735)
      ..quadraticBezierTo(w * 0.06, h * 0.73, w * 0.07, h * 0.745)
      ..close();
    canvas.drawPath(hull, dark);

    // Canopy on slim posts.
    final post = Paint()
      ..color = const Color(0xFF102E2C)
      ..strokeWidth = 2.4;
    canvas.drawLine(
      Offset(w * 0.15, h * 0.735),
      Offset(w * 0.15, h * 0.685),
      post,
    );
    canvas.drawLine(
      Offset(w * 0.29, h * 0.735),
      Offset(w * 0.29, h * 0.685),
      post,
    );
    final canopy = Path()
      ..moveTo(w * 0.115, h * 0.69)
      ..quadraticBezierTo(w * 0.22, h * 0.635, w * 0.325, h * 0.69)
      ..quadraticBezierTo(w * 0.22, h * 0.665, w * 0.115, h * 0.69)
      ..close();
    canvas.drawPath(canopy, Paint()..color = const Color(0xFFF3E5CB));

    // Boatman silhouette and oar.
    canvas.drawCircle(Offset(w * 0.335, h * 0.69), 5, dark);
    canvas.drawLine(
      Offset(w * 0.335, h * 0.70),
      Offset(w * 0.335, h * 0.74),
      Paint()
        ..color = const Color(0xFF102E2C)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(w * 0.345, h * 0.715),
      Offset(w * 0.42, h * 0.775),
      Paint()
        ..color = const Color(0xFF102E2C)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Reflection under the hull.
    canvas.drawLine(
      Offset(w * 0.11, h * 0.815),
      Offset(w * 0.33, h * 0.815),
      Paint()
        ..color = const Color(0x4D102E2C)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintReeds(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final reed = Paint()
      ..color = const Color(0xFF1E4542)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    // Foreground reeds framing the bottom corners, above the sheet edge.
    for (final r in const [
      [0.025, 0.78],
      [0.055, 0.83],
      [0.085, 0.80],
      [0.925, 0.81],
      [0.955, 0.77],
      [0.98, 0.84],
    ]) {
      canvas.drawLine(
        Offset(w * r[0], h * 0.90),
        Offset(w * (r[0] + 0.012), h * r[1]),
        reed,
      );
      canvas.drawCircle(
        Offset(w * (r[0] + 0.012), h * r[1]),
        3,
        Paint()..color = const Color(0xFF2C5A54),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor = _T.ink,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _T.sheet,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: const Color(0x33000000),
      child: IconButton(
        icon: Icon(icon, color: iconColor, size: 22),
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: _T.s8,
      runSpacing: _T.s4,
      children: [
        Icon(Icons.star_rounded, size: 18, color: _T.gold),
        Text(
          '4.92',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _T.ink,
          ),
        ),
        Text('(318 reviews)', style: _T.caption),
        Text('·', style: _T.caption),
        Icon(Icons.place_outlined, size: 16, color: _T.muted),
        Text('Lake Pichola, Old City', style: _T.caption),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.nightlyRate});

  final int nightlyRate;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: _T.s12,
      runSpacing: _T.s8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _rupees(nightlyRate),
              style: const TextStyle(
                fontSize: 28,
                height: 1.1,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                color: _T.ink,
              ),
            ),
            const SizedBox(width: _T.s4),
            const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Text('/ night', style: _T.caption),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: _T.s12,
            vertical: _T.s8,
          ),
          decoration: BoxDecoration(
            color: _T.accentSoft,
            borderRadius: BorderRadius.circular(_T.rSmall),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_available_outlined,
                size: 16,
                color: _T.accent,
              ),
              SizedBox(width: _T.s4),
              Text(
                'Free cancellation',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _T.accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FactsRow extends StatelessWidget {
  const _FactsRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _Fact(
            icon: Icons.king_bed_outlined,
            value: 'King bed',
            label: 'Sleeps up to 4',
          ),
        ),
        _FactDivider(),
        Expanded(
          child: _Fact(
            icon: Icons.balcony_outlined,
            value: 'Lake balcony',
            label: 'Private, palace view',
          ),
        ),
        _FactDivider(),
        Expanded(
          child: _Fact(
            icon: Icons.free_breakfast_outlined,
            value: 'Breakfast',
            label: 'Rooftop, included',
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: _T.accent),
        const SizedBox(height: _T.s8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _T.ink,
          ),
        ),
        const SizedBox(height: _T.s4),
        Text(label, textAlign: TextAlign.center, style: _T.caption),
      ],
    );
  }
}

class _FactDivider extends StatelessWidget {
  const _FactDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 56, color: _T.hairline);
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _DateOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: option.semanticsLabel,
      onTap: onTap,
      child: Material(
        color: selected ? _T.accentSoft : _T.sheet,
        borderRadius: BorderRadius.circular(_T.rCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_T.rCard),
          child: Container(
            constraints: const BoxConstraints(minHeight: 88),
            padding: const EdgeInsets.all(_T.s12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_T.rCard),
              border: Border.all(
                color: selected ? _T.accent : _T.hairline,
                width: selected ? 2 : 1,
              ),
            ),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sentence-case label (not letter-spaced caps) so it
                  // still fits one line at 360dp with 1.3x text.
                  Text(
                    '${option.nights} nights',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: selected ? _T.accent : _T.muted,
                    ),
                  ),
                  const SizedBox(height: _T.s8),
                  Text(
                    option.range,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                    ),
                  ),
                  const SizedBox(height: _T.s4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(option.weekdays, style: _T.caption),
                      ),
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: _T.accent,
                              )
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestsRow extends StatelessWidget {
  const _GuestsRow({
    required this.guests,
    required this.maxGuests,
    required this.reduceMotion,
    required this.onMinus,
    required this.onPlus,
  });

  final int guests;
  final int maxGuests;
  final bool reduceMotion;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Guests', style: _T.title),
              SizedBox(height: _T.s4),
              Text(
                '2 included · ₹900 a night per extra guest',
                style: _T.caption,
              ),
            ],
          ),
        ),
        const SizedBox(width: _T.s12),
        _StepperButton(
          icon: Icons.remove_rounded,
          tooltip: 'Remove a guest',
          filled: false,
          dimmed: guests <= 1,
          onPressed: onMinus,
        ),
        SizedBox(
          width: 44,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            child: Text(
              '$guests',
              key: ValueKey(guests),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: _T.ink,
              ),
            ),
          ),
        ),
        _StepperButton(
          icon: Icons.add_rounded,
          tooltip: 'Add a guest',
          filled: true,
          dimmed: guests >= maxGuests,
          onPressed: onPlus,
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.dimmed,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final bool dimmed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final background = filled
        ? (dimmed ? _T.accentSoft : _T.accent)
        : _T.sheet;
    final foreground = filled
        ? (dimmed ? _T.muted : _T.sheet)
        : (dimmed ? _T.muted : _T.ink);
    return Material(
      color: background,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: _T.hairline),
      ),
      child: IconButton(
        icon: Icon(icon, size: 22, color: foreground),
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.nightlyRate,
    required this.nights,
    required this.staySubtotal,
    required this.extraGuests,
    required this.extraGuestFee,
    required this.extraGuestTotal,
    required this.cleaningFee,
    required this.taxes,
    required this.total,
  });

  final int nightlyRate;
  final int nights;
  final int staySubtotal;
  final int extraGuests;
  final int extraGuestFee;
  final int extraGuestTotal;
  final int cleaningFee;
  final int taxes;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_T.s20),
      decoration: BoxDecoration(
        color: _T.ivory,
        borderRadius: BorderRadius.circular(_T.rCard),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Price details', style: _T.title),
          const SizedBox(height: _T.s16),
          _BreakdownRow(
            label: '${_rupees(nightlyRate)} × $nights nights',
            amount: staySubtotal,
          ),
          if (extraGuests > 0) ...[
            const SizedBox(height: _T.s12),
            _BreakdownRow(
              label:
                  'Extra guest${extraGuests > 1 ? 's' : ''} '
                  '(${_rupees(extraGuestFee)} × $extraGuests × '
                  '$nights nights)',
              amount: extraGuestTotal,
            ),
          ],
          const SizedBox(height: _T.s12),
          _BreakdownRow(label: 'Cleaning fee', amount: cleaningFee),
          const SizedBox(height: _T.s12),
          _BreakdownRow(label: 'Taxes (12%)', amount: taxes),
          const SizedBox(height: _T.s16),
          const Divider(height: 1, color: _T.hairline),
          const SizedBox(height: _T.s16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _T.ink,
                  ),
                ),
              ),
              const SizedBox(width: _T.s16),
              Text(
                _rupees(total),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _T.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: _T.s8),
          const Text(
            'No payment due today. Free cancellation until 5 days '
            'before check-in.',
            style: _T.caption,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: _T.body)),
        const SizedBox(width: _T.s16),
        Text(
          _rupees(amount),
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: _T.ink,
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.total,
    required this.nights,
    required this.guests,
    required this.reserved,
    required this.reduceMotion,
    required this.onReserve,
  });

  final int total;
  final int nights;
  final int guests;
  final bool reserved;
  final bool reduceMotion;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _T.sheet,
        border: Border(top: BorderSide(color: _T.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_T.s20, _T.s16, _T.s20, _T.s16),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('TOTAL', style: _T.label),
                  const SizedBox(height: _T.s4),
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 140),
                    child: Text(
                      _rupees(total),
                      key: ValueKey(total),
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.4,
                        color: _T.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: _T.s4),
                  // Capped so large text wraps this caption instead of
                  // squeezing the Reserve button beside it.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 136),
                    child: Text(
                      '$nights nights · $guests '
                      '${guests == 1 ? 'guest' : 'guests'}',
                      style: _T.caption,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: _T.s20),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: onReserve,
                    style: FilledButton.styleFrom(
                      backgroundColor: reserved ? _T.success : _T.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_T.rCard - 4),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      child: Row(
                        key: ValueKey(reserved),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            reserved
                                ? Icons.check_circle_rounded
                                : Icons.key_outlined,
                            size: 20,
                            color: Colors.white,
                          ),
                          const SizedBox(width: _T.s8),
                          Flexible(
                            child: Text(
                              reserved ? 'Reserved' : 'Reserve',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              // Label styled directly, never via
                              // styleFrom(textStyle:) — see header note.
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  const _ConfirmationSheet({
    required this.datesSummary,
    required this.nights,
    required this.guests,
    required this.total,
    required this.reduceMotion,
  });

  final String datesSummary;
  final int nights;
  final int guests;
  final int total;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s24, _T.s32, _T.s24, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 360),
              curve: Curves.easeOutBack,
              builder: (context, value, child) => Transform.scale(
                scale: value,
                child: child,
              ),
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: _T.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 34,
                  color: _T.success,
                ),
              ),
            ),
            const SizedBox(height: _T.s20),
            const Text('Reservation confirmed', style: _T.title),
            const SizedBox(height: _T.s8),
            Text(
              'Neel Kamal Haveli is held for you. '
              'No payment is due today — pay at check-in.',
              style: _T.body,
            ),
            const SizedBox(height: _T.s20),
            _SummaryRow(
              icon: Icons.calendar_month_outlined,
              text: '$datesSummary · $nights nights',
            ),
            const SizedBox(height: _T.s12),
            _SummaryRow(
              icon: Icons.people_alt_outlined,
              text: '$guests ${guests == 1 ? 'guest' : 'guests'}',
            ),
            const SizedBox(height: _T.s12),
            _SummaryRow(
              icon: Icons.receipt_long_outlined,
              text: 'Total ${_rupees(total)} · taxes and fees included',
            ),
            const SizedBox(height: _T.s24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: _T.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_T.rCard - 4),
                  ),
                ),
                child: const Text(
                  'Done',
                  // Label styled directly, never via styleFrom(textStyle:).
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: _T.accent),
        const SizedBox(width: _T.s12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: _T.ink,
            ),
          ),
        ),
      ],
    );
  }
}
