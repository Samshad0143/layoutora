import 'package:flutter/material.dart';

import 'bike_taxi.dart';
import 'finance.dart';
import 'food_delivery.dart';
import 'profile.dart';
import 'ride_booking.dart';
import 'food.dart';
import 'travel.dart';
import 'wellness.dart';

void main() => runApp(const ExamplesApp());

class ExamplesApp extends StatelessWidget {
  const ExamplesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Premium Flutter Examples',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF6EF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E5B4A),
          surface: const Color(0xFFFAF6EF),
        ),
      ),
      home: const GalleryHome(),
    );
  }
}

class _Example {
  const _Example(this.title, this.recipe, this.detail, this.screen);
  final String title;
  final String recipe;
  final String detail;
  final Widget screen;
}

const _examples = <_Example>[
  _Example(
    'Wellness home',
    'Editorial list + progress hero',
    'Today\'s plan checklist, progress ring, sticky start CTA.',
    WellnessScreen(),
  ),
  _Example(
    'Finance dashboard',
    'Dashboard summary',
    'Hero balance, spending overview, recent activity.',
    FinanceScreen(),
  ),
  _Example(
    'Food detail',
    'Detail + sticky action',
    'Immersive hero, facts row, quantity, total always visible.',
    FoodScreen(),
  ),
  _Example(
    'Food delivery home',
    'Editorial list + sticky cart',
    'Search, categories, curated kitchens, cart total always visible.',
    FoodDeliveryScreen(),
  ),
  _Example(
    'Ride booking',
    'Hero + sheet, booking',
    'Drawn map, ride options with upfront fares, driver assigned.',
    RideBookingScreen(),
  ),
  _Example(
    'Bike taxi',
    'Booking / selection',
    'Bike, auto or cab with fare upfront and safety states.',
    BikeTaxiScreen(),
  ),
  _Example(
    'Profile and settings',
    'Profile / settings',
    'Identity, grouped rows, working toggles, destructive separated.',
    ProfileScreen(),
  ),
  _Example(
    'Travel booking',
    'Hero + content sheet, booking',
    'Stay hero, date and guest selection, reserve with total.',
    TravelScreen(),
  ),
];

class GalleryHome extends StatelessWidget {
  const GalleryHome({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1C2420);
    const muted = Color(0xFF5F6B63);
    const hairline = Color(0xFFE3DCCB);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            const Text(
              'EXAMPLE SCREENS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
                color: muted,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Premium Flutter,\nbuilt with the skill.',
              style: TextStyle(
                fontSize: 34,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Eight original screens. Tap one to open it — every control '
              'responds. Copy the file, adapt the data, keep the hierarchy.',
              style: TextStyle(fontSize: 15, height: 1.5, color: muted),
            ),
            const SizedBox(height: 32),
            for (var i = 0; i < _examples.length; i++) ...[
              _ExampleRow(example: _examples[i]),
              if (i < _examples.length - 1)
                const Divider(height: 1, color: hairline),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow({required this.example});
  final _Example example;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1C2420);
    const muted = Color(0xFF5F6B63);
    const accent = Color(0xFF1E5B4A);
    return Semantics(
      button: true,
      label: 'Open ${example.title} example',
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => example.screen),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      example.recipe.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      example.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      example.detail,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(Icons.arrow_forward_rounded, color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
