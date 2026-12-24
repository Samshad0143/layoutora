// FoodScreen — example screen built with the premium Flutter design skill.
//
// Recipe: image-led immersive; detail + sticky action.
// Copy/adapt: Replace the drawn plate hero with a real photo (fixed aspect ratio), update price/facts data, keep total + CTA sticky; quantity and success states are wired.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; wire your own state/data where marked by usage.

import 'package:flutter/material.dart';

/// Design tokens — the only colours, spacing, radii and type sizes used below.
class _T {
  static const ivory = Color(0xFFFAF6EF);
  static const sheet = Color(0xFFFFFCF7);
  static const charcoal = Color(0xFF20241F);
  static const ink = Color(0xFF23201B);
  static const muted = Color(0xFF6E675C);
  static const accent = Color(0xFFA63D22);
  static const accentSoft = Color(0xFFF6E3D8);
  static const hairline = Color(0xFFE7DED2);
  static const success = Color(0xFF2E7D4F);

  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  static const rSmall = 12.0;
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

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  static const _unitPrice = 449;
  int _quantity = 1;
  bool _favourite = false;
  bool _added = false;

  int get _total => _unitPrice * _quantity;

  void _changeQuantity(int delta) {
    final next = _quantity + delta;
    if (next < 1 || next > 9) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              next < 1 ? 'Minimum quantity is 1' : 'Maximum 9 per order',
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      return;
    }
    setState(() {
      _quantity = next;
      _added = false;
    });
  }

  void _addToOrder() {
    setState(() => _added = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$_quantity × Charcoal Butter Chicken added · ₹$_total',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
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
                    height: 312,
                    child: _Hero(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 264),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: _T.sheet,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(_T.rLarge),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(
                        _T.s24,
                        _T.s32,
                        _T.s24,
                        _T.s24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "CHEF'S SIGNATURE · NORTH INDIAN",
                            style: _T.label,
                          ),
                          const SizedBox(height: _T.s12),
                          const Text(
                            'Charcoal Butter Chicken',
                            style: _T.display,
                          ),
                          const SizedBox(height: _T.s12),
                          const _RatingRow(),
                          const SizedBox(height: _T.s24),
                          const _PriceRow(),
                          const SizedBox(height: _T.s16),
                          const Text(
                            'Tandoor-charred chicken folded into a slow '
                            'tomato-butter makhani, finished with cream '
                            'and kasuri methi. Rich, smoky, never greasy.',
                            style: _T.body,
                          ),
                          const SizedBox(height: _T.s24),
                          const _FactsRow(),
                          const SizedBox(height: _T.s24),
                          const Divider(height: 1, color: _T.hairline),
                          const SizedBox(height: _T.s24),
                          _QuantityRow(
                            quantity: _quantity,
                            reduceMotion: reduceMotion,
                            onMinus: () => _changeQuantity(-1),
                            onPlus: () => _changeQuantity(1),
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
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Already at the dish'),
                                      behavior: SnackBarBehavior.floating,
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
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
                            iconColor:
                                _favourite ? _T.accent : _T.charcoal,
                            onPressed: () =>
                                setState(() => _favourite = !_favourite),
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
            added: _added,
            reduceMotion: reduceMotion,
            onAdd: _addToOrder,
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
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.15,
          colors: [Color(0xFF4A3A2C), _T.charcoal],
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(bottom: 40),
          child: SizedBox(
            width: 232,
            height: 232,
            child: CustomPaint(painter: _PlatePainter()),
          ),
        ),
      ),
    );
  }
}

/// The dish itself, drawn with intent: plate, makhani, charred pieces,
/// cream swirl and herbs. No placeholder box, no network image.
class _PlatePainter extends CustomPainter {
  const _PlatePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final plateR = size.width / 2;

    canvas.drawCircle(
      centre + const Offset(0, 10),
      plateR * 0.96,
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(centre, plateR, Paint()..color = const Color(0xFFF3EAD9));
    canvas.drawCircle(
      centre,
      plateR * 0.86,
      Paint()..color = const Color(0xFFE9DCC4),
    );
    canvas.drawCircle(
      centre,
      plateR * 0.78,
      Paint()..color = const Color(0xFFC2571F),
    );
    canvas.drawCircle(
      centre - Offset(plateR * 0.22, plateR * 0.26),
      plateR * 0.46,
      Paint()..color = const Color(0xFFD96F2E),
    );

    // Charred chicken pieces.
    final piece = Paint()..color = const Color(0xFF8A3B16);
    final char = Paint()..color = const Color(0xFF5E2A12);
    const pieces = [
      Offset(-0.34, -0.18),
      Offset(0.05, -0.38),
      Offset(0.38, -0.05),
      Offset(-0.12, 0.22),
      Offset(0.30, 0.34),
      Offset(-0.42, 0.30),
    ];
    for (var i = 0; i < pieces.length; i++) {
      final p = centre + pieces[i] * plateR;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(i * 0.7);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: plateR * 0.34,
          height: plateR * 0.24,
        ),
        Radius.circular(plateR * 0.10),
      );
      canvas.drawRRect(rect, piece);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(-plateR * 0.05, -plateR * 0.03),
            width: plateR * 0.16,
            height: plateR * 0.08,
          ),
          Radius.circular(plateR * 0.04),
        ),
        char,
      );
      canvas.restore();
    }

    // Cream swirl.
    final swirl = Paint()
      ..color = const Color(0xFFF7E8C9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = plateR * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: plateR * 0.52),
      0.4,
      4.4,
      false,
      swirl,
    );
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: plateR * 0.30),
      2.6,
      3.6,
      false,
      swirl,
    );

    // Herbs.
    final herb = Paint()..color = const Color(0xFF4C6B3C);
    const herbs = [
      Offset(-0.5, 0.05),
      Offset(0.18, -0.55),
      Offset(0.55, 0.22),
      Offset(-0.2, 0.52),
      Offset(0.02, 0.02),
      Offset(-0.58, -0.34),
    ];
    for (final h in herbs) {
      canvas.drawCircle(centre + h * plateR, plateR * 0.028, herb);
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
    this.iconColor = _T.charcoal,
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
        Icon(Icons.star_rounded, size: 18, color: _T.accent),
        Text(
          '4.8',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _T.ink,
          ),
        ),
        Text('(2,314 ratings)', style: _T.caption),
        Text('·', style: _T.caption),
        Icon(Icons.schedule_rounded, size: 16, color: _T.muted),
        Text('25–30 min', style: _T.caption),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          '₹449',
          style: TextStyle(
            fontSize: 28,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            color: _T.ink,
          ),
        ),
        const SizedBox(width: _T.s8),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: 3),
            child: Text(
              'serves 2 · taxes included',
              style: _T.caption,
              maxLines: 2,
            ),
          ),
        ),
        const SizedBox(width: _T.s12),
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
                Icons.local_fire_department_rounded,
                size: 16,
                color: _T.accent,
              ),
              SizedBox(width: _T.s4),
              Text(
                'Bestseller',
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
            icon: Icons.bolt_rounded,
            value: '640 kcal',
            label: 'Energy',
          ),
        ),
        _FactDivider(),
        Expanded(
          child: _Fact(
            icon: Icons.whatshot_rounded,
            value: 'Medium',
            label: 'Spice level',
          ),
        ),
        _FactDivider(),
        Expanded(
          child: _Fact(
            icon: Icons.people_alt_rounded,
            value: 'Serves 2',
            label: 'Portion',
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
    return Container(width: 1, height: 52, color: _T.hairline);
  }
}

class _QuantityRow extends StatelessWidget {
  const _QuantityRow({
    required this.quantity,
    required this.reduceMotion,
    required this.onMinus,
    required this.onPlus,
  });

  final int quantity;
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
              Text('Quantity', style: _T.title),
              SizedBox(height: _T.s4),
              Text('Total updates as you choose', style: _T.caption),
            ],
          ),
        ),
        _StepperButton(
          icon: Icons.remove_rounded,
          tooltip: 'Decrease quantity',
          filled: false,
          onPressed: onMinus,
        ),
        SizedBox(
          width: 48,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            child: Text(
              '$quantity',
              key: ValueKey(quantity),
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
          tooltip: 'Increase quantity',
          filled: true,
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
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? _T.charcoal : _T.sheet,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: _T.hairline),
      ),
      child: IconButton(
        icon: Icon(icon, size: 22, color: filled ? _T.sheet : _T.ink),
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.total,
    required this.added,
    required this.reduceMotion,
    required this.onAdd,
  });

  final int total;
  final bool added;
  final bool reduceMotion;
  final VoidCallback onAdd;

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
          padding: const EdgeInsets.fromLTRB(_T.s24, _T.s16, _T.s24, _T.s16),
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
                      '₹$total',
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
                ],
              ),
              const SizedBox(width: _T.s24),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: onAdd,
                    style: FilledButton.styleFrom(
                      backgroundColor: added ? _T.success : _T.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_T.rSmall + 4),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      child: Row(
                        key: ValueKey(added),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            added
                                ? Icons.check_circle_rounded
                                : Icons.shopping_bag_outlined,
                            size: 20,
                          ),
                          const SizedBox(width: _T.s8),
                          Flexible(
                            child: Text(
                              added ? 'Added to order' : 'Add to order',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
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
