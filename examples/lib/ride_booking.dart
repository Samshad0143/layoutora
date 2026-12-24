import 'package:flutter/material.dart';

/// Ride-hailing booking screen — one trip, one confirmed fare.
///
/// Design brief
/// - One job: book a single city ride from a chosen pickup to a chosen
///   drop, with the full fare for each car class visible before the
///   rider commits — no estimate that changes after confirming.
/// - One primary CTA: "Confirm `<car class>` · `<fare>`" in a sticky bottom
///   bar, with the payment method directly above it. Everything else
///   (places, swap, car class, payment) is a quiet row tap.
/// - Visual direction: calm light editorial. A hand-drawn map (blocks,
///   streets, park, route, pins, car) fills the top of the screen; a
///   warm-ivory sheet overlaps it with the booking controls. One rust
///   accent; charcoal ink; hairlines instead of shadows.
/// - Hierarchy: map and route → pickup/drop → car classes with fares →
///   payment → confirm. After confirming: driver, car, plate and PIN
///   take over the sheet, with call / message / cancel.
/// - States: choosing (places, class and payment all visibly selected),
///   finding (inline progress on the CTA, controls locked), assigned
///   (success ceremony, driver card, contact actions), cancelled
///   (back to choosing, no-charge note). No empty or error state: the
///   place picker prevents the one invalid choice (pickup == drop)
///   instead of erroring after the fact.
/// - Responsive risks: 360dp width and 1.3x text scaling — option rows
///   grow instead of clipping, addresses ellipsise, the CTA keeps the
///   fare as its own text so the price can never be squeezed out, and
///   the sticky bar keeps payment + confirm reachable while the sheet
///   scrolls underneath.
///
/// Copy / adapt notes
/// - Swap the brand: "Rahi" is invented for this example. Rename it in
///   the top pill, the car-class names and the confirm label; nothing
///   else depends on the name.
/// - Swap the city: edit `_places` (name, detail, and x/y in kilometres
///   on a rough local grid). Distance, trip time and every fare
///   recompute from those coordinates, so the numbers stay consistent
///   whichever pair the rider picks. In production, replace the grid
///   with your routing service's distance and duration.
/// - Swap the fleet: edit `_rideOptions` (name, blurb, driver ETA,
///   seats, base fare, per-km rate). Fares are base + per-km ×
///   distance, rounded to the rupee; add taxes/tolls in `_fareFor` if
///   your market itemises them, and say so in the fare note.
/// - Swap the map: `_MapPainter` is self-contained — recolour the
///   blocks or redraw the street grid for another neighbourhood
///   without touching layout. No image asset or network call needed.
/// - Wire it up: replace `_confirmRide`'s timed delay with your
///   dispatch call (keep the finding state until a driver accepts),
///   fill the driver card from the assignment response, and point
///   call/message/cancel at your telephony, chat and cancellation
///   endpoints. The PIN should come from the server, never the client.
/// - The CTA label `Text` is styled directly (colour, size, weight)
///   rather than through `FilledButton.styleFrom(textStyle: ...)`, so
///   the label renders exactly as written in every theme.

/// Design tokens — the only colours, spacing, radii, type sizes below.
class _T {
  static const ivory = Color(0xFFF7F1E6);
  static const sheet = Color(0xFFFFFDF8);
  static const ink = Color(0xFF23201C);
  static const muted = Color(0xFF6B6257);
  static const accent = Color(0xFF9A3B26);
  static const accentSoft = Color(0xFFF6E3D8);
  static const hairline = Color(0xFFE7DCCB);
  static const success = Color(0xFF2E7D4F);
  static const successSoft = Color(0xFFE3F0E7);
  static const danger = Color(0xFFB3261E);

  // Map palette — quiet tints so the rust route stays the loudest thing.
  static const mapBase = Color(0xFFF1E8D8);
  static const mapBlockSand = Color(0xFFE9DCC4);
  static const mapBlockSage = Color(0xFFDCE3D2);
  static const mapBlockRose = Color(0xFFECD9CC);
  static const mapPark = Color(0xFFCBDCC0);
  static const mapStreet = Color(0xFFFFFDF8);
  static const mapStreetEdge = Color(0xFFE0D2B8);
  static const mapTree = Color(0xFF9DBE8E);
  static const mapShadow = Color(0x33000000);
  static const mapShadowSoft = Color(0x26000000);
  static const mapHeadlight = Color(0xFFF2C14E);

  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;

  static const rSmall = 12.0;
  static const rCard = 20.0;
  static const rLarge = 28.0;

  static const display = TextStyle(
    fontSize: 30,
    height: 1.15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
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

/// Indian digit grouping: 248 -> "₹248", 123456 -> "₹1,23,456".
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

class _Place {
  const _Place({
    required this.name,
    required this.detail,
    required this.xKm,
    required this.yKm,
  });

  final String name;
  final String detail;

  /// Rough position on a local kilometre grid, used only to derive a
  /// consistent distance and fare for whichever pair is chosen.
  final double xKm;
  final double yKm;
}

class _RideOption {
  const _RideOption({
    required this.name,
    required this.shortName,
    required this.blurb,
    required this.etaMins,
    required this.seats,
    required this.baseFare,
    required this.perKm,
    required this.icon,
    this.tag,
  });

  final String name;
  final String shortName;
  final String blurb;
  final int etaMins;
  final int seats;
  final int baseFare;
  final int perKm;
  final IconData icon;
  final String? tag;
}

class _PaymentMethod {
  const _PaymentMethod({
    required this.label,
    required this.detail,
    required this.icon,
  });

  final String label;
  final String detail;
  final IconData icon;
}

enum _Phase { choosing, finding, assigned }

class RideBookingScreen extends StatefulWidget {
  const RideBookingScreen({super.key});

  @override
  State<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends State<RideBookingScreen> {
  static const _places = [
    _Place(
      name: 'Indiranagar Metro Station',
      detail: '100 Ft Road entrance, Bengaluru',
      xKm: 0,
      yKm: 0,
    ),
    _Place(
      name: 'UB City, Vittal Mallya Road',
      detail: 'Main gate, opposite Cubbon Park',
      xKm: 4.2,
      yKm: 2.6,
    ),
    _Place(
      name: 'Koramangala 5th Block',
      detail: 'Jyoti Nivas College Road',
      xKm: 1.2,
      yKm: -4.0,
    ),
    _Place(
      name: 'MG Road Metro Station',
      detail: 'Gate 2, Church Street side',
      xKm: 3.4,
      yKm: 1.8,
    ),
    _Place(
      name: 'Cubbon Park, Kasturba Road',
      detail: 'Central Library gate',
      xKm: 3.9,
      yKm: 2.2,
    ),
    _Place(
      name: 'Lalbagh West Gate',
      detail: 'RV Road entrance',
      xKm: 2.8,
      yKm: -2.4,
    ),
  ];

  static const _rideOptions = [
    _RideOption(
      name: 'Rahi Go',
      shortName: 'Go',
      blurb: 'Everyday hatchbacks',
      etaMins: 3,
      seats: 4,
      baseFare: 49,
      perKm: 31,
      icon: Icons.directions_car_outlined,
    ),
    _RideOption(
      name: 'Rahi Comfort',
      shortName: 'Comfort',
      blurb: 'Newer sedans, extra legroom',
      etaMins: 5,
      seats: 4,
      baseFare: 79,
      perKm: 41,
      icon: Icons.local_taxi_outlined,
      tag: 'Most booked',
    ),
    _RideOption(
      name: 'Rahi XL',
      shortName: 'XL',
      blurb: 'Room for the whole group',
      etaMins: 7,
      seats: 6,
      baseFare: 109,
      perKm: 59,
      icon: Icons.airport_shuttle_outlined,
    ),
  ];

  static const _paymentMethods = [
    _PaymentMethod(
      label: 'UPI',
      detail: 'Pay after the ride',
      icon: Icons.qr_code_2_outlined,
    ),
    _PaymentMethod(
      label: 'Card ending 4821',
      detail: 'Charged after the ride',
      icon: Icons.credit_card_outlined,
    ),
    _PaymentMethod(
      label: 'Cash',
      detail: 'Pay the driver directly',
      icon: Icons.payments_outlined,
    ),
  ];

  // The assigned driver, as a dispatch response would deliver them.
  static const _driverName = 'Arjun Mehta';
  static const _driverRating = '4.92';
  static const _driverTrips = '3,140 trips';
  static const _carName = 'Maruti Suzuki Swift · White';
  static const _carPlate = 'KA 05 MN 4821';
  static const _pickupPin = '4829';

  final _scrollController = ScrollController();

  int _pickupIndex = 0;
  int _dropIndex = 1;
  // Default to the first (cheapest) class — the one visible in the
  // first viewport — so the selected card and the confirm CTA always
  // name the same ride and fare before the rider scrolls.
  int _optionIndex = 0;
  int _paymentIndex = 0;
  _Phase _phase = _Phase.choosing;

  _Place get _pickup => _places[_pickupIndex];
  _Place get _drop => _places[_dropIndex];
  _RideOption get _option => _rideOptions[_optionIndex];
  _PaymentMethod get _payment => _paymentMethods[_paymentIndex];

  /// Straight-line grid distance × a road factor, so fares stay
  /// plausible and consistent for any pair of places.
  double get _distanceKm =>
      Offset(_drop.xKm - _pickup.xKm, _drop.yKm - _pickup.yKm).distance * 1.3;

  int get _tripMins => (_distanceKm * 2.9 + 4).round();

  int _fareFor(_RideOption option) =>
      (option.baseFare + option.perKm * _distanceKm).round();

  int get _fare => _fareFor(_option);

  int get _driverEtaMins => _option.etaMins > 2 ? _option.etaMins - 1 : 2;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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

  Future<void> _choosePlace({required bool isPickup}) async {
    final otherIndex = isPickup ? _dropIndex : _pickupIndex;
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => _PlacePickerSheet(
        title: isPickup ? 'Choose pickup' : 'Choose drop',
        places: _places,
        selectedIndex: isPickup ? _pickupIndex : _dropIndex,
        blockedIndex: otherIndex,
        blockedReason: isPickup
            ? 'Already your drop'
            : 'Already your pickup',
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      if (isPickup) {
        _pickupIndex = chosen;
      } else {
        _dropIndex = chosen;
      }
    });
  }

  void _swapPlaces() {
    setState(() {
      final held = _pickupIndex;
      _pickupIndex = _dropIndex;
      _dropIndex = held;
    });
    _showMessage('Pickup and drop swapped');
  }

  Future<void> _choosePayment() async {
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => _PaymentPickerSheet(
        methods: _paymentMethods,
        selectedIndex: _paymentIndex,
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() => _paymentIndex = chosen);
  }

  Future<void> _confirmRide() async {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    setState(() => _phase = _Phase.finding);
    // Stands in for the dispatch call: the finding state holds until a
    // driver accepts, then the sheet becomes the driver card.
    await Future<void>.delayed(
      Duration(milliseconds: reduceMotion ? 300 : 1100),
    );
    if (!mounted) return;
    setState(() => _phase = _Phase.assigned);
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _cancelRide() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _T.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_T.rCard),
        ),
        title: const Text('Cancel this ride?', style: _T.title),
        content: const Text(
          'Your driver is already on the way. Cancelling now is free — '
          'no charge to your payment method.',
          style: _T.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(72, 48),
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
              minimumSize: const Size(72, 48),
            ),
            child: const Text(
              'Cancel ride',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _T.danger,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _phase = _Phase.choosing);
    _showMessage('Ride cancelled — no charge');
  }

  Future<void> _messageDriver() async {
    final message = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => const _MessageSheet(driverName: _driverName),
    );
    if (message == null || !mounted) return;
    _showMessage('Message sent to $_driverName');
  }

  Future<void> _showHelp() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rLarge)),
      ),
      builder: (sheetContext) => const _HelpSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final assigned = _phase == _Phase.assigned;
    return Scaffold(
      backgroundColor: _T.ivory,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 320,
                    child: _MapHero(
                      pickupName: _pickup.name,
                      dropName: _drop.name,
                      driverAssigned: assigned,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 240),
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
                        _T.s24,
                        _T.s20,
                        _T.s24,
                      ),
                      child: assigned
                          ? _AssignedContent(
                              driverName: _driverName,
                              driverRating: _driverRating,
                              driverTrips: _driverTrips,
                              carName: _carName,
                              carPlate: _carPlate,
                              pickupPin: _pickupPin,
                              etaMins: _driverEtaMins,
                              pickup: _pickup,
                              drop: _drop,
                              reduceMotion: reduceMotion,
                              onCall: () =>
                                  _showMessage('Calling $_driverName…'),
                              onMessage: _messageDriver,
                              onCancel: _cancelRide,
                            )
                          : _ChoosingContent(
                              pickup: _pickup,
                              drop: _drop,
                              distanceKm: _distanceKm,
                              tripMins: _tripMins,
                              options: _rideOptions,
                              optionIndex: _optionIndex,
                              fareFor: _fareFor,
                              locked: _phase == _Phase.finding,
                              onPickupTap: () =>
                                  _choosePlace(isPickup: true),
                              onDropTap: () =>
                                  _choosePlace(isPickup: false),
                              onSwap: _swapPlaces,
                              onOptionTap: (index) =>
                                  setState(() => _optionIndex = index),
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
                        children: [
                          _RoundButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Back',
                            onPressed: () async {
                              if (assigned) {
                                _showMessage(
                                  'Your driver is on the way — '
                                  'cancel below if plans changed',
                                );
                                return;
                              }
                              final popped =
                                  await Navigator.of(context).maybePop();
                              if (!popped && context.mounted) {
                                _showMessage('Already at ride booking');
                              }
                            },
                          ),
                          const SizedBox(width: _T.s12),
                          const Flexible(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _BrandPill(),
                            ),
                          ),
                          const SizedBox(width: _T.s12),
                          _RoundButton(
                            icon: Icons.help_outline_rounded,
                            tooltip: 'Ride help',
                            onPressed: _showHelp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (assigned)
            _AssignedBar(
              fare: _fare,
              paymentLabel: _payment.label,
              pickupPin: _pickupPin,
            )
          else
            _BookingBar(
              option: _option,
              fare: _fare,
              payment: _payment,
              finding: _phase == _Phase.finding,
              reduceMotion: reduceMotion,
              onPaymentTap: _choosePayment,
              onConfirm: _confirmRide,
            ),
        ],
      ),
    );
  }
}

/// The booking sheet before a driver is assigned: route, places, classes.
class _ChoosingContent extends StatelessWidget {
  const _ChoosingContent({
    required this.pickup,
    required this.drop,
    required this.distanceKm,
    required this.tripMins,
    required this.options,
    required this.optionIndex,
    required this.fareFor,
    required this.locked,
    required this.onPickupTap,
    required this.onDropTap,
    required this.onSwap,
    required this.onOptionTap,
  });

  final _Place pickup;
  final _Place drop;
  final double distanceKm;
  final int tripMins;
  final List<_RideOption> options;
  final int optionIndex;
  final int Function(_RideOption option) fareFor;
  final bool locked;
  final VoidCallback onPickupTap;
  final VoidCallback onDropTap;
  final VoidCallback onSwap;
  final ValueChanged<int> onOptionTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YOUR RIDE · ${distanceKm.toStringAsFixed(1)} KM · '
          'ABOUT $tripMins MIN',
          style: _T.label,
        ),
        const SizedBox(height: _T.s12),
        const Text('Where to?', style: _T.display),
        const SizedBox(height: _T.s20),
        _PlacesCard(
          pickup: pickup,
          drop: drop,
          locked: locked,
          onPickupTap: onPickupTap,
          onDropTap: onDropTap,
          onSwap: onSwap,
        ),
        const SizedBox(height: _T.s24),
        const Text('Choose a ride', style: _T.title),
        const SizedBox(height: _T.s4),
        const Text(
          'Fare is fixed when you confirm — taxes and tolls included.',
          style: _T.caption,
        ),
        const SizedBox(height: _T.s16),
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: _T.s12),
          _RideOptionRow(
            option: options[i],
            fare: fareFor(options[i]),
            selected: i == optionIndex,
            locked: locked,
            onTap: () => onOptionTap(i),
          ),
        ],
        const SizedBox(height: _T.s16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, size: 18, color: _T.accent),
            SizedBox(width: _T.s8),
            Expanded(
              child: Text(
                'Free cancellation for 2 minutes after booking. '
                'Share your trip PIN only with your driver.',
                style: _T.caption,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pickup and drop as two tappable fields joined by a route rail,
/// with a swap action. Tapping a field opens the place picker.
class _PlacesCard extends StatelessWidget {
  const _PlacesCard({
    required this.pickup,
    required this.drop,
    required this.locked,
    required this.onPickupTap,
    required this.onDropTap,
    required this.onSwap,
  });

  final _Place pickup;
  final _Place drop;
  final bool locked;
  final VoidCallback onPickupTap;
  final VoidCallback onDropTap;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _T.ivory,
        borderRadius: BorderRadius.circular(_T.rCard),
        border: Border.all(color: _T.hairline),
      ),
      padding: const EdgeInsets.fromLTRB(_T.s16, _T.s8, _T.s8, _T.s8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                _PlaceField(
                  kindLabel: 'PICKUP',
                  place: pickup,
                  isPickup: true,
                  locked: locked,
                  onTap: onPickupTap,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: _T.s20),
                  child: Divider(height: 1, color: _T.hairline),
                ),
                _PlaceField(
                  kindLabel: 'DROP',
                  place: drop,
                  isPickup: false,
                  locked: locked,
                  onTap: onDropTap,
                ),
              ],
            ),
          ),
          const SizedBox(width: _T.s4),
          Material(
            color: _T.sheet,
            shape: const CircleBorder(
              side: BorderSide(color: _T.hairline),
            ),
            child: IconButton(
              icon: Icon(
                Icons.swap_vert_rounded,
                size: 22,
                color: locked ? _T.muted : _T.accent,
              ),
              tooltip: 'Swap pickup and drop',
              onPressed: locked ? null : onSwap,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceField extends StatelessWidget {
  const _PlaceField({
    required this.kindLabel,
    required this.place,
    required this.isPickup,
    required this.locked,
    required this.onTap,
  });

  final String kindLabel;
  final _Place place;
  final bool isPickup;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !locked,
      label: '$kindLabel: ${place.name}, ${place.detail}. '
          'Tap to change ${kindLabel.toLowerCase()} place',
      onTap: locked ? null : onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: InkWell(
          onTap: locked ? null : onTap,
          borderRadius: BorderRadius.circular(_T.rSmall),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: _T.s8,
              vertical: _T.s8,
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  // Route rail marker: ring for pickup, filled pin for drop.
                  SizedBox(
                    width: 20,
                    child: Icon(
                      isPickup
                          ? Icons.radio_button_checked_rounded
                          : Icons.place_rounded,
                      size: 20,
                      color: _T.accent,
                    ),
                  ),
                  const SizedBox(width: _T.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kindLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                            color: _T.muted,
                          ),
                        ),
                        const SizedBox(height: _T.s4),
                        Text(
                          place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: _T.ink,
                          ),
                        ),
                        Text(
                          place.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _T.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _T.s8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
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

class _RideOptionRow extends StatelessWidget {
  const _RideOptionRow({
    required this.option,
    required this.fare,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final _RideOption option;
  final int fare;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: !locked,
      label: '${option.name}, ${option.blurb}. Driver ${option.etaMins} '
          'minutes away, ${option.seats} seats. Fare ${_rupees(fare)}'
          '${selected ? ', selected' : ''}',
      onTap: locked ? null : onTap,
      child: Material(
        color: selected ? _T.accentSoft : _T.sheet,
        borderRadius: BorderRadius.circular(_T.rCard),
        child: InkWell(
          onTap: locked ? null : onTap,
          borderRadius: BorderRadius.circular(_T.rCard),
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.all(_T.s16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_T.rCard),
              border: Border.all(
                color: selected ? _T.accent : _T.hairline,
                width: selected ? 2 : 1,
              ),
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: selected ? _T.sheet : _T.ivory,
                      borderRadius: BorderRadius.circular(_T.rSmall),
                    ),
                    child: Icon(option.icon, size: 26, color: _T.accent),
                  ),
                  const SizedBox(width: _T.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: _T.s8,
                          runSpacing: _T.s4,
                          children: [
                            Text(
                              option.name,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: _T.ink,
                              ),
                            ),
                            if (option.tag != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: _T.s8,
                                  vertical: _T.s4,
                                ),
                                decoration: BoxDecoration(
                                  color: _T.accent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  option.tag!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 1.3,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: _T.s4),
                        Text(
                          '${option.etaMins} min away · '
                          '${option.seats} seats · ${option.blurb}',
                          style: _T.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _T.s12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _rupees(fare),
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: _T.ink,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: _T.s4),
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                size: 20,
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

/// Sticky bar while choosing/finding: payment row over the confirm CTA,
/// so the fare and how it will be paid are never scrolled away.
class _BookingBar extends StatelessWidget {
  const _BookingBar({
    required this.option,
    required this.fare,
    required this.payment,
    required this.finding,
    required this.reduceMotion,
    required this.onPaymentTap,
    required this.onConfirm,
  });

  final _RideOption option;
  final int fare;
  final _PaymentMethod payment;
  final bool finding;
  final bool reduceMotion;
  final VoidCallback onPaymentTap;
  final VoidCallback onConfirm;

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
          padding: const EdgeInsets.fromLTRB(_T.s20, _T.s8, _T.s20, _T.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                enabled: !finding,
                label: 'Payment method: ${payment.label}, '
                    '${payment.detail}. Tap to change payment method',
                onTap: finding ? null : onPaymentTap,
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(_T.rSmall),
                  child: InkWell(
                    onTap: finding ? null : onPaymentTap,
                    borderRadius: BorderRadius.circular(_T.rSmall),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(
                        horizontal: _T.s8,
                        vertical: _T.s8,
                      ),
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            Icon(payment.icon, size: 24, color: _T.accent),
                            const SizedBox(width: _T.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    payment.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.3,
                                      fontWeight: FontWeight.w600,
                                      color: _T.ink,
                                    ),
                                  ),
                                  Text(
                                    payment.detail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _T.caption,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: _T.s8),
                            Text(
                              'Change',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: finding ? _T.muted : _T.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: _T.s8),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: finding ? null : onConfirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: _T.accent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: _T.accent,
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rCard - 4),
                    ),
                  ),
                  child: finding
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: _T.s12),
                            Flexible(
                              child: Text(
                                'Finding your driver…',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                // Label styled directly, never via
                                // styleFrom(textStyle:) — see header note.
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Confirm ${option.shortName}',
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
                            const SizedBox(width: _T.s8),
                            // The fare is its own text so large type can
                            // shrink the verb, never the price.
                            Text(
                              '· ${_rupees(fare)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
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

/// The sheet after a driver accepts: ceremony, driver card, contact, cancel.
class _AssignedContent extends StatelessWidget {
  const _AssignedContent({
    required this.driverName,
    required this.driverRating,
    required this.driverTrips,
    required this.carName,
    required this.carPlate,
    required this.pickupPin,
    required this.etaMins,
    required this.pickup,
    required this.drop,
    required this.reduceMotion,
    required this.onCall,
    required this.onMessage,
    required this.onCancel,
  });

  final String driverName;
  final String driverRating;
  final String driverTrips;
  final String carName;
  final String carPlate;
  final String pickupPin;
  final int etaMins;
  final _Place pickup;
  final _Place drop;
  final bool reduceMotion;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: _T.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 30,
                  color: _T.success,
                ),
              ),
            ),
            const SizedBox(width: _T.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DRIVER ASSIGNED', style: _T.label),
                  const SizedBox(height: _T.s4),
                  Text('Arriving in $etaMins min', style: _T.title),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: _T.s16),
        Text(
          'Meet $driverName at ${pickup.name}. '
          'Check the plate before you get in, then share your PIN.',
          style: _T.body,
        ),
        const SizedBox(height: _T.s20),
        Container(
          padding: const EdgeInsets.all(_T.s16),
          decoration: BoxDecoration(
            color: _T.ivory,
            borderRadius: BorderRadius.circular(_T.rCard),
            border: Border.all(color: _T.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: _T.accentSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      driverName
                          .split(' ')
                          .map((part) => part[0])
                          .take(2)
                          .join(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _T.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: _T.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driverName,
                          style: const TextStyle(
                            fontSize: 17,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: _T.ink,
                          ),
                        ),
                        const SizedBox(height: _T.s4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: _T.s4,
                          runSpacing: _T.s4,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: _T.accent,
                            ),
                            Text(
                              '$driverRating · $driverTrips',
                              style: _T.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: _T.s16),
              const Divider(height: 1, color: _T.hairline),
              const SizedBox(height: _T.s16),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: _T.s12,
                runSpacing: _T.s8,
                children: [
                  Text(
                    carName,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _T.s12,
                      vertical: _T.s8,
                    ),
                    decoration: BoxDecoration(
                      color: _T.sheet,
                      borderRadius: BorderRadius.circular(_T.rSmall),
                      border: Border.all(color: _T.ink),
                    ),
                    child: Text(
                      carPlate,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: _T.ink,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: _T.s16),
              Row(
                children: [
                  const Icon(
                    Icons.pin_outlined,
                    size: 20,
                    color: _T.accent,
                  ),
                  const SizedBox(width: _T.s8),
                  Expanded(
                    child: Text(
                      'Pickup PIN $pickupPin — share it only '
                      'once you are in the car.',
                      style: _T.caption,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: _T.s16),
        Row(
          children: [
            Expanded(
              child: _ContactButton(
                icon: Icons.call_outlined,
                label: 'Call driver',
                semanticsLabel: 'Call $driverName',
                onPressed: onCall,
              ),
            ),
            const SizedBox(width: _T.s12),
            Expanded(
              child: _ContactButton(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Message',
                semanticsLabel: 'Message $driverName',
                onPressed: onMessage,
              ),
            ),
          ],
        ),
        const SizedBox(height: _T.s20),
        _SummaryRow(
          icon: Icons.radio_button_checked_rounded,
          text: 'Pickup · ${pickup.name}',
        ),
        const SizedBox(height: _T.s12),
        _SummaryRow(
          icon: Icons.place_rounded,
          text: 'Drop · ${drop.name}',
        ),
        const SizedBox(height: _T.s24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: _T.danger,
              side: const BorderSide(color: _T.hairline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_T.rCard - 4),
              ),
            ),
            child: const Text(
              'Cancel ride',
              // Label styled directly, never via styleFrom(textStyle:).
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _T.danger,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      onTap: onPressed,
      child: SizedBox(
        height: 52,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: _T.ink,
            side: const BorderSide(color: _T.hairline),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_T.rCard - 4),
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: _T.accent),
                const SizedBox(width: _T.s8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // Label styled directly, never via
                    // styleFrom(textStyle:).
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _T.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky bar once assigned: the agreed fare and PIN stay in the thumb
/// zone; nothing here pretends to be tappable.
class _AssignedBar extends StatelessWidget {
  const _AssignedBar({
    required this.fare,
    required this.paymentLabel,
    required this.pickupPin,
  });

  final int fare;
  final String paymentLabel;
  final String pickupPin;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('FARE · FIXED', style: _T.label),
                    const SizedBox(height: _T.s4),
                    Text(
                      '${_rupees(fare)} · $paymentLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: _T.ink,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: _T.s16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: _T.s12,
                  vertical: _T.s8,
                ),
                decoration: BoxDecoration(
                  color: _T.accentSoft,
                  borderRadius: BorderRadius.circular(_T.rSmall),
                ),
                child: Text(
                  'PIN $pickupPin',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: _T.accent,
                    fontFeatures: [FontFeature.tabularFigures()],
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

class _BrandPill extends StatelessWidget {
  const _BrandPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _T.s16,
        vertical: _T.s12,
      ),
      decoration: BoxDecoration(
        color: _T.sheet,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _T.hairline),
      ),
      child: const Text(
        'RAHI · CITY RIDES',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          height: 1.3,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
          color: _T.ink,
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _T.sheet,
      shape: const CircleBorder(
        side: BorderSide(color: _T.hairline),
      ),
      child: IconButton(
        icon: Icon(icon, color: _T.ink, size: 22),
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }
}

/// Bottom-sheet place picker. The place already used at the other end
/// is shown disabled with its reason, rather than erroring on tap.
class _PlacePickerSheet extends StatelessWidget {
  const _PlacePickerSheet({
    required this.title,
    required this.places,
    required this.selectedIndex,
    required this.blockedIndex,
    required this.blockedReason,
  });

  final String title;
  final List<_Place> places;
  final int selectedIndex;
  final int blockedIndex;
  final String blockedReason;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s20, _T.s24, _T.s20, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _T.title),
            const SizedBox(height: _T.s4),
            const Text(
              'Saved and recent places. Distance and fare update '
              'as soon as you choose.',
              style: _T.caption,
            ),
            const SizedBox(height: _T.s16),
            for (var i = 0; i < places.length; i++) ...[
              if (i > 0)
                const Divider(height: 1, color: _T.hairline),
              _PickerRow(
                icon: Icons.place_outlined,
                title: places[i].name,
                subtitle: i == blockedIndex
                    ? blockedReason
                    : places[i].detail,
                selected: i == selectedIndex,
                enabled: i != blockedIndex,
                onTap: () => Navigator.of(context).pop(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentPickerSheet extends StatelessWidget {
  const _PaymentPickerSheet({
    required this.methods,
    required this.selectedIndex,
  });

  final List<_PaymentMethod> methods;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s20, _T.s24, _T.s20, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment method', style: _T.title),
            const SizedBox(height: _T.s4),
            const Text(
              'Nothing is charged until the ride ends.',
              style: _T.caption,
            ),
            const SizedBox(height: _T.s16),
            for (var i = 0; i < methods.length; i++) ...[
              if (i > 0)
                const Divider(height: 1, color: _T.hairline),
              _PickerRow(
                icon: methods[i].icon,
                title: methods[i].label,
                subtitle: methods[i].detail,
                selected: i == selectedIndex,
                enabled: true,
                onTap: () => Navigator.of(context).pop(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = enabled ? _T.ink : _T.muted;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: '$title, $subtitle${selected ? ', selected' : ''}',
      onTap: enabled ? onTap : null,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(_T.rSmall),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: _T.s8,
              vertical: _T.s8,
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: enabled ? _T.accent : _T.muted,
                  ),
                  const SizedBox(width: _T.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: titleColor,
                          ),
                        ),
                        Text(subtitle, style: _T.caption),
                      ],
                    ),
                  ),
                  const SizedBox(width: _T.s8),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            size: 22,
                            color: _T.accent,
                          )
                        : null,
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

class _MessageSheet extends StatelessWidget {
  const _MessageSheet({required this.driverName});

  final String driverName;

  static const _quickMessages = [
    'I am at the pickup point',
    'Coming down in 2 minutes',
    'Please wait near the main gate',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s20, _T.s24, _T.s20, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Message $driverName', style: _T.title),
            const SizedBox(height: _T.s4),
            const Text(
              'Quick messages keep both of you off the phone '
              'while driving.',
              style: _T.caption,
            ),
            const SizedBox(height: _T.s16),
            Wrap(
              spacing: _T.s8,
              runSpacing: _T.s8,
              children: [
                for (final message in _quickMessages)
                  Semantics(
                    button: true,
                    label: 'Send message: $message',
                    onTap: () => Navigator.of(context).pop(message),
                    child: Material(
                      color: _T.ivory,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(message),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: _T.s16,
                            vertical: _T.s12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _T.hairline),
                          ),
                          child: ExcludeSemantics(
                            child: Text(
                              message,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                                color: _T.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s20, _T.s24, _T.s20, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ride help', style: _T.title),
            const SizedBox(height: _T.s16),
            const _SummaryRow(
              icon: Icons.receipt_long_outlined,
              text: 'The fare you confirm is the fare you pay — '
                  'taxes and tolls are already included.',
            ),
            const SizedBox(height: _T.s12),
            const _SummaryRow(
              icon: Icons.pin_outlined,
              text: 'Check the number plate, then share your PIN '
                  'only once you are seated in the car.',
            ),
            const SizedBox(height: _T.s12),
            const _SummaryRow(
              icon: Icons.event_busy_outlined,
              text: 'Cancelling is free for 2 minutes after '
                  'booking, and nothing is charged before the '
                  'ride ends.',
            ),
            const SizedBox(height: _T.s24),
            SizedBox(
              width: double.infinity,
              height: 52,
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
                  // Label styled directly, never via
                  // styleFrom(textStyle:).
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

class _MapHero extends StatelessWidget {
  const _MapHero({
    required this.pickupName,
    required this.dropName,
    required this.driverAssigned,
  });

  final String pickupName;
  final String dropName;
  final bool driverAssigned;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Stylised map showing the route from $pickupName '
          'to $dropName${driverAssigned ? ', with your driver '
              'approaching the pickup point' : ''}',
      child: CustomPaint(
        painter: _MapPainter(driverAssigned: driverAssigned),
        size: Size.infinite,
      ),
    );
  }
}

/// The neighbourhood, drawn with intent: city blocks in quiet tints,
/// a park, streets, the route in the accent, pickup/drop pins and the
/// approaching car. No placeholder box, no network image.
class _MapPainter extends CustomPainter {
  const _MapPainter({required this.driverAssigned});

  final bool driverAssigned;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = _T.mapBase,
    );

    _paintBlocks(canvas, size);
    _paintPark(canvas, size);
    _paintStreets(canvas, size);

    final pickup = Offset(w * 0.24, h * 0.62);
    final drop = Offset(w * 0.78, h * 0.30);

    _paintRoute(canvas, pickup, drop);
    _paintCar(canvas, size, pickup);
    _paintPickupPin(canvas, pickup);
    _paintDropPin(canvas, drop);
  }

  void _paintBlocks(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // [left, top, width, height, tint index] as fractions of the hero.
    const blocks = [
      [0.03, 0.06, 0.20, 0.16, 0],
      [0.27, 0.04, 0.16, 0.20, 1],
      [0.47, 0.08, 0.14, 0.14, 2],
      [0.65, 0.04, 0.13, 0.18, 0],
      [0.82, 0.08, 0.15, 0.15, 1],
      [0.04, 0.30, 0.15, 0.18, 2],
      [0.38, 0.30, 0.17, 0.16, 0],
      [0.86, 0.32, 0.12, 0.20, 2],
      [0.05, 0.56, 0.12, 0.16, 1],
      [0.42, 0.54, 0.15, 0.18, 2],
      [0.62, 0.52, 0.16, 0.15, 1],
      [0.82, 0.58, 0.15, 0.16, 0],
      [0.16, 0.80, 0.18, 0.16, 0],
      [0.52, 0.78, 0.16, 0.18, 2],
      [0.76, 0.80, 0.18, 0.15, 1],
    ];
    const tints = [_T.mapBlockSand, _T.mapBlockSage, _T.mapBlockRose];
    for (final b in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * b[0], h * b[1], w * b[2], h * b[3]),
          const Radius.circular(10),
        ),
        Paint()..color = tints[b[4].toInt()],
      );
    }
  }

  void _paintPark(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final park = Path()
      ..moveTo(w * 0.55, h * 0.34)
      ..quadraticBezierTo(w * 0.68, h * 0.28, w * 0.72, h * 0.40)
      ..quadraticBezierTo(w * 0.75, h * 0.50, w * 0.63, h * 0.52)
      ..quadraticBezierTo(w * 0.53, h * 0.52, w * 0.52, h * 0.43)
      ..close();
    canvas.drawPath(park, Paint()..color = _T.mapPark);

    // Tree dots inside the park.
    final tree = Paint()..color = _T.mapTree;
    for (final t in const [
      [0.58, 0.38, 7.0],
      [0.64, 0.34, 5.0],
      [0.68, 0.43, 8.0],
      [0.60, 0.47, 6.0],
      [0.66, 0.49, 5.0],
    ]) {
      canvas.drawCircle(Offset(w * t[0], h * t[1]), t[2], tree);
    }
  }

  void _paintStreets(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void street(Offset from, Offset to, double width) {
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = _T.mapStreetEdge
          ..strokeWidth = width + 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = _T.mapStreet
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    // Two avenues crossing the grid on the diagonal.
    street(Offset(-w * 0.05, h * 0.88), Offset(w * 0.72, -h * 0.05), 15);
    street(Offset(w * 0.30, h * 1.05), Offset(w * 1.05, h * 0.38), 13);
    // Minor streets between the blocks.
    street(Offset(0, h * 0.27), Offset(w, h * 0.27), 8);
    street(Offset(0, h * 0.75), Offset(w, h * 0.75), 8);
    street(Offset(w * 0.34, 0), Offset(w * 0.34, h), 8);
    street(Offset(w * 0.80, 0), Offset(w * 0.80, h), 8);
  }

  void _paintRoute(Canvas canvas, Offset pickup, Offset drop) {
    final route = Path()
      ..moveTo(pickup.dx, pickup.dy)
      ..cubicTo(
        pickup.dx + 30,
        pickup.dy - 64,
        drop.dx - 92,
        drop.dy + 58,
        drop.dx,
        drop.dy,
      );
    // White casing first so the route reads over streets and blocks.
    canvas.drawPath(
      route,
      Paint()
        ..color = _T.mapStreet
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      route,
      Paint()
        ..color = _T.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintPickupPin(Canvas canvas, Offset centre) {
    canvas.drawCircle(
      centre,
      13,
      Paint()..color = _T.mapShadow,
    );
    canvas.drawCircle(
      Offset(centre.dx, centre.dy - 2),
      12,
      Paint()..color = _T.sheet,
    );
    canvas.drawCircle(
      Offset(centre.dx, centre.dy - 2),
      12,
      Paint()
        ..color = _T.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    canvas.drawCircle(
      Offset(centre.dx, centre.dy - 2),
      4.5,
      Paint()..color = _T.ink,
    );
  }

  void _paintDropPin(Canvas canvas, Offset tip) {
    final head = Offset(tip.dx, tip.dy - 18);
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        tip.dx - 15,
        tip.dy - 14,
        head.dx - 13,
        head.dy,
      )
      ..arcToPoint(
        Offset(head.dx + 13, head.dy),
        radius: const Radius.circular(13),
        clockwise: true,
      )
      ..quadraticBezierTo(tip.dx + 15, tip.dy - 14, tip.dx, tip.dy)
      ..close();
    canvas.drawCircle(
      Offset(tip.dx, tip.dy + 2),
      6,
      Paint()..color = _T.mapShadowSoft,
    );
    canvas.drawPath(pin, Paint()..color = _T.accent);
    canvas.drawCircle(head, 5.5, Paint()..color = _T.sheet);
  }

  void _paintCar(Canvas canvas, Size size, Offset pickup) {
    // Before assignment the car waits a street away; once assigned it
    // has pulled up close to the pickup pin.
    final carCentre = driverAssigned
        ? Offset(pickup.dx - size.width * 0.10, pickup.dy + 20)
        : Offset(pickup.dx - size.width * 0.17, pickup.dy + 34);

    // Dotted approach line from the car to the pickup point.
    final dot = Paint()..color = _T.muted;
    for (var i = 1; i <= 4; i++) {
      final t = i / 5;
      canvas.drawCircle(
        Offset(
          carCentre.dx + (pickup.dx - carCentre.dx) * t,
          carCentre.dy + (pickup.dy - carCentre.dy) * t,
        ),
        2.2,
        dot,
      );
    }

    canvas.save();
    canvas.translate(carCentre.dx, carCentre.dy);
    canvas.rotate(-0.45);
    // Body and cabin, seen from above like the rest of the map.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-19, -10, 38, 20),
        const Radius.circular(7),
      ),
      Paint()..color = _T.ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -7.5, 17, 15),
        const Radius.circular(5),
      ),
      Paint()..color = _T.sheet,
    );
    // Headlights.
    final light = Paint()..color = _T.mapHeadlight;
    canvas.drawCircle(const Offset(17, -6), 2.4, light);
    canvas.drawCircle(const Offset(17, 6), 2.4, light);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.driverAssigned != driverAssigned;
}
