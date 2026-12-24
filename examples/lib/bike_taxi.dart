// BikeTaxiScreen — example screen built with the premium Flutter design skill.
//
// Recipe: calm light editorial; booking / selection. An invented quick-ride
// brand ("tivra") — category grammar only (route summary, vehicle choice,
// upfront fare, safety, payment, rider assignment), original copy and art.
// Copy/adapt: swap the places, vehicles, fares and rider data at the top of
// the file; change the accent token to rebrand. Selection, payment sheet,
// searching state and the rider-assigned state are wired as-is.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; wire your own state/data where marked by usage.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Tokens — the only values used on this screen.
// ---------------------------------------------------------------------------
abstract final class _T {
  // Colour: warm ivory base, warm ink, ONE deep-petrol accent.
  static const base = Color(0xFFF7F3EC);
  static const surface = Color(0xFFFFFDF8);
  static const surfaceMuted = Color(0xFFF0E9DB);
  static const ink = Color(0xFF22271F);
  static const accent = Color(0xFF0F4C5C);
  static const accentSoft = Color(0xFFDEEBEC);
  static const muted = Color(0xFF5E6A62);
  static const hairline = Color(0xFFE2DACB);
  static const success = Color(0xFF2E7D4F);

  // Spacing scale.
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const screenPad = 24.0;

  // Radius: one small, one large.
  static const rSmall = 12.0;
  static const rLarge = 24.0;
}

// ---------------------------------------------------------------------------
// Data (realistic, in-file; a real app would inject this).
// ---------------------------------------------------------------------------
class _Place {
  const _Place(this.name, this.detail);
  final String name;
  final String detail;
}

const _home = _Place('Home · Lajpat Nagar II', 'Near Central Market, gate 2');
const _drop = _Place('Nehru Place Metro Station', 'Gate 4, Outer Ring Road');
const _distanceKm = '6.4 km';
const _rideMinutes = 18;
const _startCode = '4826';

class _Vehicle {
  const _Vehicle({
    required this.name,
    required this.detail,
    required this.etaMinutes,
    required this.fare,
    required this.icon,
    required this.riderName,
    required this.riderMeta,
    required this.vehicleDesc,
    required this.plate,
  });
  final String name;
  final String detail;
  final int etaMinutes;
  final int fare;
  final IconData icon;
  final String riderName;
  final String riderMeta;
  final String vehicleDesc;
  final String plate;
}

const _vehicles = <_Vehicle>[
  _Vehicle(
    name: 'Bike',
    detail: '1 seat · fastest in traffic',
    etaMinutes: 2,
    fare: 86,
    icon: Icons.two_wheeler_rounded,
    riderName: 'Rohan Verma',
    riderMeta: '4.92 rating · 3,180 rides',
    vehicleDesc: '125cc scooter',
    plate: 'DL 8S Q 4217',
  ),
  _Vehicle(
    name: 'Auto',
    detail: '3 seats · open and airy',
    etaMinutes: 4,
    fare: 124,
    icon: Icons.electric_rickshaw_rounded,
    riderName: 'Imran Sheikh',
    riderMeta: '4.89 rating · 5,640 rides',
    vehicleDesc: 'CNG auto rickshaw',
    plate: 'DL 1R T 9032',
  ),
  _Vehicle(
    name: 'Cab mini',
    detail: '4 seats · AC, extra room',
    etaMinutes: 6,
    fare: 189,
    icon: Icons.local_taxi_rounded,
    riderName: 'Priya Nair',
    riderMeta: '4.95 rating · 2,410 rides',
    vehicleDesc: 'Hatchback · AC',
    plate: 'DL 7C A 1185',
  ),
];

class _Payment {
  const _Payment(this.name, this.detail, this.icon);
  final String name;
  final String detail;
  final IconData icon;
}

const _payments = <_Payment>[
  _Payment('UPI', 'aarav@okbank', Icons.account_balance_wallet_rounded),
  _Payment('Card', 'Visa ···· 4821', Icons.credit_card_rounded),
  _Payment('Cash', 'Pay the rider directly', Icons.payments_rounded),
];

enum _Phase { choosing, searching, assigned }

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------
class BikeTaxiScreen extends StatefulWidget {
  const BikeTaxiScreen({super.key});

  @override
  State<BikeTaxiScreen> createState() => _BikeTaxiScreenState();
}

class _BikeTaxiScreenState extends State<BikeTaxiScreen> {
  _Phase _phase = _Phase.choosing;
  int _vehicleIndex = 0;
  int _paymentIndex = 0;
  bool _swapped = false;
  bool _sharing = false;
  bool _atPickup = false;
  bool _calling = false;

  _Vehicle get _vehicle => _vehicles[_vehicleIndex];
  _Place get _pickup => _swapped ? _drop : _home;
  _Place get _destination => _swapped ? _home : _drop;
  bool get _assigned => _phase == _Phase.assigned;

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _toggleSharing() {
    setState(() => _sharing = !_sharing);
    _snack(
      _sharing
          ? 'Trip sharing on. A live link is ready to send.'
          : 'Trip sharing off.',
    );
  }

  Future<void> _confirm() async {
    setState(() => _phase = _Phase.searching);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _phase = _Phase.assigned;
      _atPickup = false;
      _calling = false;
    });
  }

  Future<void> _cancelRide() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _T.surface,
        title: const Text(
          'Cancel this ride?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _T.ink,
          ),
        ),
        content: const Text(
          'Your rider is on the way. Cancelling now costs nothing.',
          style: TextStyle(fontSize: 15, height: 1.5, color: _T.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: _T.accent,
              minimumSize: const Size(64, 48),
            ),
            child: const Text(
              'Keep ride',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _T.accent,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: _T.ink,
              minimumSize: const Size(64, 48),
            ),
            child: const Text(
              'Cancel ride',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _T.ink,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _phase = _Phase.choosing;
        _atPickup = false;
        _calling = false;
      });
      _snack('Ride cancelled. No charge made.');
    }
  }

  void _toggleCall() {
    setState(() => _calling = !_calling);
    _snack(
      _calling
          ? 'Calling ${_vehicle.riderName}…'
          : 'Call ended. Your rider is still on the way.',
    );
  }

  Future<void> _pickPayment() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _T.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s24,
            _T.screenPad,
            _T.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pay with',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: _T.ink,
                ),
              ),
              const SizedBox(height: _T.s8),
              for (var i = 0; i < _payments.length; i++)
                _PaymentOption(
                  payment: _payments[i],
                  selected: i == _paymentIndex,
                  onTap: () => Navigator.of(sheetContext).pop(i),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _paymentIndex = picked);
      _snack('Payment set to ${_payments[picked].name}.');
    }
  }

  void _showHelp() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _T.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s24,
            _T.screenPad,
            _T.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Need a hand?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: _T.ink,
                ),
              ),
              const SizedBox(height: _T.s8),
              const Text(
                'Fares here include taxes and fees — the price you see is '
                'the price you pay. Every rider is ID-verified, and a '
                'helmet is carried on every bike ride.',
                style: TextStyle(fontSize: 15, height: 1.5, color: _T.muted),
              ),
              const SizedBox(height: _T.s24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: _T.accent,
                    foregroundColor: _T.surface,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rSmall),
                    ),
                  ),
                  child: const Text(
                    'Got it',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _T.surface,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.base,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s16,
            _T.screenPad,
            _T.s32,
          ),
          children: [
            _Header(onHelp: _showHelp),
            const SizedBox(height: _T.s24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              child: _assigned
                  ? _AssignedBody(
                      key: const ValueKey('assigned'),
                      vehicle: _vehicle,
                      pickup: _pickup,
                      sharing: _sharing,
                      calling: _calling,
                      onCall: _toggleCall,
                      onShare: _toggleSharing,
                      onCancel: _cancelRide,
                    )
                  : _ChoosingBody(
                      key: const ValueKey('choosing'),
                      pickup: _pickup,
                      destination: _destination,
                      vehicleIndex: _vehicleIndex,
                      payment: _payments[_paymentIndex],
                      sharing: _sharing,
                      onSwap: () => setState(() => _swapped = !_swapped),
                      onVehicle: (i) => setState(() => _vehicleIndex = i),
                      onPayment: _pickPayment,
                      onShare: _toggleSharing,
                      onInfo: _snack,
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _StickyBar(
        phase: _phase,
        vehicle: _vehicle,
        atPickup: _atPickup,
        onConfirm: _confirm,
        onAtPickup: () {
          setState(() => _atPickup = true);
          _snack('${_vehicle.riderName} knows you are at the pickup point.');
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  const _Header({required this.onHelp});
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _T.accent,
            borderRadius: BorderRadius.circular(_T.rSmall),
          ),
          child: const Icon(
            Icons.near_me_rounded,
            size: 22,
            color: _T.surface,
          ),
        ),
        const SizedBox(width: _T.s12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'tivra',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: _T.ink,
                ),
              ),
              Text(
                'Quick rides, calm fares',
                style: TextStyle(fontSize: 13, color: _T.muted),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Help and fare information',
          child: IconButton(
            onPressed: onHelp,
            iconSize: 24,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.help_outline_rounded, color: _T.ink),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Choosing state: route, vehicles, safety, payment.
// ---------------------------------------------------------------------------
class _ChoosingBody extends StatelessWidget {
  const _ChoosingBody({
    super.key,
    required this.pickup,
    required this.destination,
    required this.vehicleIndex,
    required this.payment,
    required this.sharing,
    required this.onSwap,
    required this.onVehicle,
    required this.onPayment,
    required this.onShare,
    required this.onInfo,
  });

  final _Place pickup;
  final _Place destination;
  final int vehicleIndex;
  final _Payment payment;
  final bool sharing;
  final VoidCallback onSwap;
  final ValueChanged<int> onVehicle;
  final VoidCallback onPayment;
  final VoidCallback onShare;
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUICK RIDE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: _T.muted,
          ),
        ),
        const SizedBox(height: _T.s8),
        const Text(
          'Where to, Aarav?',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            height: 1.2,
            letterSpacing: -0.25,
            color: _T.ink,
          ),
        ),
        const SizedBox(height: _T.s16),
        const _RouteMap(),
        const SizedBox(height: _T.s16),
        _RouteCard(pickup: pickup, destination: destination, onSwap: onSwap),
        const SizedBox(height: _T.s32),
        const _SectionTitle('Choose your ride'),
        const SizedBox(height: _T.s4),
        const Text(
          'Fare includes taxes and fees. No surge surprises later.',
          style: TextStyle(fontSize: 13, height: 1.4, color: _T.muted),
        ),
        const SizedBox(height: _T.s12),
        for (var i = 0; i < _vehicles.length; i++) ...[
          _VehicleCard(
            vehicle: _vehicles[i],
            selected: i == vehicleIndex,
            onTap: () => onVehicle(i),
          ),
          if (i < _vehicles.length - 1) const SizedBox(height: _T.s12),
        ],
        const SizedBox(height: _T.s24),
        _SafetyRow(sharing: sharing, onShare: onShare, onInfo: onInfo),
        const SizedBox(height: _T.s16),
        _PaymentRow(payment: payment, onTap: onPayment),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: _T.ink,
      ),
    );
  }
}

/// Drawn route map — original art, no map tiles or assets.
class _RouteMap extends StatelessWidget {
  const _RouteMap();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Route map: $_distanceKm, about $_rideMinutes minutes by road.',
      child: Container(
        height: 128,
        decoration: BoxDecoration(
          color: _T.surfaceMuted,
          borderRadius: BorderRadius.circular(_T.rLarge),
          border: Border.all(color: _T.hairline),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_T.rLarge),
          child: Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: _RouteMapPainter()),
              ),
              Positioned(
                left: _T.s12,
                bottom: _T.s12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _T.s12,
                    vertical: _T.s8,
                  ),
                  decoration: BoxDecoration(
                    color: _T.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _T.hairline),
                  ),
                  child: const Text(
                    '$_distanceKm · ~$_rideMinutes min ride',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                      fontFeatures: [FontFeature.tabularFigures()],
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

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // City blocks.
    final block = Paint()..color = _T.surface;
    for (final rect in <Rect>[
      Rect.fromLTWH(w * 0.04, h * 0.08, w * 0.2, h * 0.3),
      Rect.fromLTWH(w * 0.3, h * 0.55, w * 0.18, h * 0.34),
      Rect.fromLTWH(w * 0.55, h * 0.06, w * 0.22, h * 0.28),
      Rect.fromLTWH(w * 0.78, h * 0.5, w * 0.18, h * 0.36),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(_T.rSmall)),
        block,
      );
    }

    // Quiet streets.
    final street = Paint()
      ..color = _T.hairline
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, h * 0.46), Offset(w, h * 0.38), street);
    canvas.drawLine(Offset(w * 0.26, 0), Offset(w * 0.34, h), street);
    canvas.drawLine(Offset(w * 0.72, 0), Offset(w * 0.66, h), street);

    // The route itself.
    final start = Offset(w * 0.14, h * 0.78);
    final end = Offset(w * 0.86, h * 0.24);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(w * 0.36, h * 0.82, w * 0.42, h * 0.3, w * 0.62, h * 0.34)
      ..cubicTo(w * 0.74, h * 0.36, w * 0.8, h * 0.3, end.dx, end.dy);
    canvas.drawPath(
      route,
      Paint()
        ..color = _T.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Pickup dot, drop ring.
    canvas.drawCircle(start, 8, Paint()..color = _T.accent);
    canvas.drawCircle(start, 3.5, Paint()..color = _T.surface);
    canvas.drawCircle(end, 8, Paint()..color = _T.surface);
    canvas.drawCircle(
      end,
      8,
      Paint()
        ..color = _T.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(end, 2.5, Paint()..color = _T.ink);
  }

  @override
  bool shouldRepaint(_RouteMapPainter old) => false;
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.pickup,
    required this.destination,
    required this.onSwap,
  });

  final _Place pickup;
  final _Place destination;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_T.s16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: _T.s4),
                decoration: const BoxDecoration(
                  color: _T.accent,
                  shape: BoxShape.circle,
                ),
              ),
              for (var i = 0; i < 3; i++)
                Container(
                  width: 2,
                  height: 6,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  color: _T.hairline,
                ),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _T.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _T.ink, width: 2.5),
                ),
              ),
            ],
          ),
          const SizedBox(width: _T.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlaceText(label: 'PICKUP', place: pickup),
                const SizedBox(height: _T.s12),
                const Divider(height: 1, thickness: 1, color: _T.hairline),
                const SizedBox(height: _T.s12),
                _PlaceText(label: 'DROP', place: destination),
              ],
            ),
          ),
          const SizedBox(width: _T.s8),
          Semantics(
            button: true,
            label: 'Swap pickup and drop',
            child: IconButton(
              onPressed: onSwap,
              iconSize: 22,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              style: IconButton.styleFrom(
                backgroundColor: _T.accentSoft,
                foregroundColor: _T.accent,
              ),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceText extends StatelessWidget {
  const _PlaceText({required this.label, required this.place});
  final String label;
  final _Place place;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: _T.muted,
          ),
        ),
        const SizedBox(height: _T.s4),
        Text(
          place.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: _T.ink,
          ),
        ),
        Text(
          place.detail,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, height: 1.4, color: _T.muted),
        ),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  final _Vehicle vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      label:
          '${vehicle.name}, ${vehicle.detail}. '
          '${vehicle.etaMinutes} minutes away. Fare ${vehicle.fare} rupees, '
          'taxes included.${selected ? ' Selected.' : ''}',
      child: ExcludeSemantics(
        child: Material(
          color: selected ? _T.accentSoft : _T.surface,
          borderRadius: BorderRadius.circular(_T.rLarge),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(_T.rLarge),
            child: Container(
              constraints: const BoxConstraints(minHeight: 76),
              padding: const EdgeInsets.symmetric(
                horizontal: _T.s16,
                vertical: _T.s12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_T.rLarge),
                border: Border.all(
                  color: selected ? _T.accent : _T.hairline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? _T.surface : _T.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(vehicle.icon, size: 26, color: _T.accent),
                  ),
                  const SizedBox(width: _T.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                vehicle.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                  color: _T.ink,
                                ),
                              ),
                            ),
                            if (selected) ...[
                              const SizedBox(width: _T.s8),
                              Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: _T.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: _T.surface,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: _T.s4),
                        Text(
                          '${vehicle.detail} · ${vehicle.etaMinutes} min away',
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: _T.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _T.s12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${vehicle.fare}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: _T.ink,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const Text(
                        'incl. taxes',
                        style: TextStyle(fontSize: 12, color: _T.muted),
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

class _SafetyRow extends StatelessWidget {
  const _SafetyRow({
    required this.sharing,
    required this.onShare,
    required this.onInfo,
  });

  final bool sharing;
  final VoidCallback onShare;
  final ValueChanged<String> onInfo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _T.s8, vertical: _T.s8),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _SafetyItem(
              icon: Icons.sports_motorsports_rounded,
              label: 'Helmet provided',
              semanticsLabel:
                  'Helmet provided on every bike ride. Tap for details.',
              onTap: () => onInfo(
                'A clean helmet is carried on every bike ride. '
                'Ask your rider if it is not offered.',
              ),
            ),
          ),
          Expanded(
            child: _SafetyItem(
              icon: Icons.verified_user_rounded,
              label: 'Verified rider',
              semanticsLabel:
                  'Verified rider, ID and licence checked. Tap for details.',
              onTap: () => onInfo(
                'Every rider is ID and licence verified before '
                'their first trip.',
              ),
            ),
          ),
          Expanded(
            child: _SafetyItem(
              icon: sharing
                  ? Icons.share_location_rounded
                  : Icons.ios_share_rounded,
              label: sharing ? 'Sharing on' : 'Share trip',
              active: sharing,
              semanticsLabel: sharing
                  ? 'Trip sharing is on. Tap to turn off.'
                  : 'Share trip. Tap to turn on live trip sharing.',
              onTap: onShare,
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyItem extends StatelessWidget {
  const _SafetyItem({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      onTap: onTap,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_T.rSmall),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(_T.rSmall),
            child: Container(
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.symmetric(
                horizontal: _T.s4,
                vertical: _T.s8,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: active ? _T.success : _T.accent,
                  ),
                  const SizedBox(height: _T.s8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      height: 1.35,
                      color: active ? _T.success : _T.ink,
                    ),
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

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment, required this.onTap});
  final _Payment payment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      onTap: onTap,
      label:
          'Payment method: ${payment.name}, ${payment.detail}. '
          'Tap to change.',
      child: ExcludeSemantics(
        child: Material(
          color: _T.surface,
          borderRadius: BorderRadius.circular(_T.rLarge),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(_T.rLarge),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(
                horizontal: _T.s16,
                vertical: _T.s12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_T.rLarge),
                border: Border.all(color: _T.hairline),
              ),
              child: Row(
                children: [
                  Icon(payment.icon, size: 24, color: _T.accent),
                  const SizedBox(width: _T.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            color: _T.ink,
                          ),
                        ),
                        Text(
                          payment.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: _T.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _T.s8),
                  const Text(
                    'Change',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _T.accent,
                    ),
                  ),
                  const SizedBox(width: _T.s4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: _T.muted,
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

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.payment,
    required this.selected,
    required this.onTap,
  });

  final _Payment payment;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      label:
          '${payment.name}, ${payment.detail}'
          '${selected ? ', currently selected' : ''}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_T.rSmall),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: _T.s8),
            child: Row(
              children: [
                Icon(payment.icon, size: 24, color: _T.accent),
                const SizedBox(width: _T.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: _T.ink,
                        ),
                      ),
                      Text(
                        payment.detail,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: _T.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 24,
                  color: selected ? _T.accent : _T.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Assigned state: success ceremony, rider, start code, call/share/cancel.
// ---------------------------------------------------------------------------
class _AssignedBody extends StatelessWidget {
  const _AssignedBody({
    super.key,
    required this.vehicle,
    required this.pickup,
    required this.sharing,
    required this.calling,
    required this.onCall,
    required this.onShare,
    required this.onCancel,
  });

  final _Vehicle vehicle;
  final _Place pickup;
  final bool sharing;
  final bool calling;
  final VoidCallback onCall;
  final VoidCallback onShare;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final firstName = vehicle.riderName.split(' ').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _T.accentSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 30,
              color: _T.success,
            ),
          ),
        ),
        const SizedBox(height: _T.s16),
        const Text(
          'Rider assigned',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            height: 1.2,
            letterSpacing: -0.25,
            color: _T.ink,
          ),
        ),
        const SizedBox(height: _T.s8),
        Text(
          '$firstName is about ${vehicle.etaMinutes} min away. '
          'Meet at ${pickup.name}.',
          style: const TextStyle(fontSize: 15, height: 1.5, color: _T.muted),
        ),
        const SizedBox(height: _T.s24),
        _RiderCard(vehicle: vehicle),
        const SizedBox(height: _T.s16),
        _StartCodeCard(firstName: firstName),
        const SizedBox(height: _T.s16),
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCall,
                icon: Icon(
                  calling
                      ? Icons.phone_in_talk_rounded
                      : Icons.call_rounded,
                  size: 20,
                ),
                label: Text(
                  calling ? 'Calling…' : 'Call rider',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _T.ink,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _T.ink,
                  backgroundColor: _T.surface,
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: _T.hairline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                  ),
                ),
              ),
            ),
            const SizedBox(height: _T.s12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: Icon(
                  sharing
                      ? Icons.share_location_rounded
                      : Icons.ios_share_rounded,
                  size: 20,
                ),
                label: Text(
                  sharing ? 'Sharing on' : 'Share trip',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: sharing ? _T.success : _T.ink,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: sharing ? _T.success : _T.ink,
                  backgroundColor: _T.surface,
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(
                    color: sharing ? _T.success : _T.hairline,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: _T.s16),
        Center(
          child: TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              foregroundColor: _T.muted,
              minimumSize: const Size(64, 48),
            ),
            child: const Text(
              'Cancel ride',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _T.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({required this.vehicle});
  final _Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final initials = vehicle.riderName
        .split(' ')
        .map((part) => part[0])
        .join();
    return Container(
      padding: const EdgeInsets.all(_T.s16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _T.accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _T.surface,
                  ),
                ),
              ),
              const SizedBox(width: _T.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.riderName,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: _T.ink,
                      ),
                    ),
                    const SizedBox(height: _T.s4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: _T.accent,
                        ),
                        const SizedBox(width: _T.s4),
                        Flexible(
                          child: Text(
                            vehicle.riderMeta,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: _T.muted,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: _T.s16),
          const Divider(height: 1, thickness: 1, color: _T.hairline),
          const SizedBox(height: _T.s16),
          Row(
            children: [
              Icon(vehicle.icon, size: 26, color: _T.accent),
              const SizedBox(width: _T.s12),
              Expanded(
                child: Text(
                  vehicle.vehicleDesc,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: _T.ink,
                  ),
                ),
              ),
              const SizedBox(width: _T.s12),
              Semantics(
                label: 'Vehicle number ${vehicle.plate}',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _T.s12,
                    vertical: _T.s8,
                  ),
                  decoration: BoxDecoration(
                    color: _T.surfaceMuted,
                    borderRadius: BorderRadius.circular(_T.rSmall),
                    border: Border.all(color: _T.hairline),
                  ),
                  child: Text(
                    vehicle.plate,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: _T.ink,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StartCodeCard extends StatelessWidget {
  const _StartCodeCard({required this.firstName});
  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(_T.s16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'START CODE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: _T.muted,
            ),
          ),
          const SizedBox(height: _T.s12),
          Semantics(
            label: 'Start code ${_startCode.split('').join(' ')}',
            child: ExcludeSemantics(
              child: Wrap(
                spacing: _T.s8,
                runSpacing: _T.s8,
                children: [
                  for (var i = 0; i < _startCode.length; i++)
                    Container(
                      width: 44,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _T.accentSoft,
                        borderRadius: BorderRadius.circular(_T.rSmall),
                      ),
                      child: Text(
                        _startCode[i],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: _T.accent,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: _T.s12),
          Text(
            'Share this with $firstName when you meet. It starts the trip.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: _T.muted,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky bar: fare summary + the one primary CTA, per phase.
// ---------------------------------------------------------------------------
class _StickyBar extends StatelessWidget {
  const _StickyBar({
    required this.phase,
    required this.vehicle,
    required this.atPickup,
    required this.onConfirm,
    required this.onAtPickup,
  });

  final _Phase phase;
  final _Vehicle vehicle;
  final bool atPickup;
  final VoidCallback onConfirm;
  final VoidCallback onAtPickup;

  @override
  Widget build(BuildContext context) {
    final searching = phase == _Phase.searching;
    final assigned = phase == _Phase.assigned;
    return Container(
      decoration: const BoxDecoration(
        color: _T.base,
        border: Border(top: BorderSide(color: _T.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _T.screenPad,
            _T.s12,
            _T.screenPad,
            _T.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      assigned
                          ? '${vehicle.name} · fare locked, incl. taxes'
                          : searching
                              ? 'Matching you with a nearby rider…'
                              : '${vehicle.name} · $_distanceKm · '
                                  'incl. taxes & fees',
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: _T.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: _T.s12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                    child: Text(
                      '₹${vehicle.fare}',
                      key: ValueKey(vehicle.fare),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _T.ink,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: _T.s12),
              SizedBox(
                width: double.infinity,
                child: assigned
                    ? FilledButton.icon(
                        onPressed: atPickup ? null : onAtPickup,
                        icon: Icon(
                          atPickup
                              ? Icons.check_rounded
                              : Icons.location_on_rounded,
                          size: 20,
                        ),
                        label: Text(
                          atPickup
                              ? 'Rider notified'
                              : 'I am at the pickup point',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: atPickup ? _T.accent : _T.surface,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _T.accent,
                          foregroundColor: _T.surface,
                          disabledBackgroundColor: _T.accentSoft,
                          disabledForegroundColor: _T.accent,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(_T.rSmall),
                          ),
                        ),
                      )
                    : FilledButton(
                        onPressed: searching ? null : onConfirm,
                        style: FilledButton.styleFrom(
                          backgroundColor: _T.accent,
                          foregroundColor: _T.surface,
                          disabledBackgroundColor: _T.accent,
                          disabledForegroundColor: _T.surface,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(_T.rSmall),
                          ),
                        ),
                        child: searching
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: _T.surface,
                                    ),
                                  ),
                                  const SizedBox(width: _T.s12),
                                  Text(
                                    'Finding your '
                                    '${vehicle.name.toLowerCase()}…',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: _T.surface,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                'Confirm ${vehicle.name.toLowerCase()} '
                                '· ₹${vehicle.fare}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _T.surface,
                                  fontFeatures: [
                                    FontFeature.tabularFigures(),
                                  ],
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
