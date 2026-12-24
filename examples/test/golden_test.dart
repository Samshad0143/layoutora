import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layoutora_examples/bike_taxi.dart';
import 'package:layoutora_examples/finance.dart';
import 'package:layoutora_examples/food_delivery.dart';
import 'package:layoutora_examples/profile.dart';
import 'package:layoutora_examples/ride_booking.dart';
import 'package:layoutora_examples/food.dart';
import 'package:layoutora_examples/main.dart';
import 'package:layoutora_examples/travel.dart';
import 'package:layoutora_examples/wellness.dart';

/// Golden tests render at phone sizes so overflow and clipped CTAs fail
/// loudly. Real fonts are loaded when available on the test machine;
/// without them the layout assertions still run (glyphs render as blocks).
Future<void> loadFontsIfAvailable() async {
  Future<ByteData?> bytes(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;
    final data = await file.readAsBytes();
    return ByteData.view(data.buffer);
  }

  final roboto = FontLoader('Roboto');
  var loaded = false;
  for (final path in const [
    '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
    '/usr/share/fonts/truetype/noto/NotoSans-Medium.ttf',
    '/usr/share/fonts/truetype/noto/NotoSans-SemiBold.ttf',
    '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf',
  ]) {
    final data = await bytes(path);
    if (data != null) {
      roboto.addFont(Future.value(data));
      loaded = true;
    }
  }
  if (loaded) await roboto.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final icons = await bytes(
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons != null) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(icons));
      await loader.load();
    }
  }
}

Widget wrap(Widget child, {double textScale = 1.0}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto'),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: child,
    ),
  );
}

void main() {
  setUpAll(loadFontsIfAvailable);

  final screens = <String, Widget>{
    'gallery_home': const GalleryHome(),
    'wellness': const WellnessScreen(),
    'finance': const FinanceScreen(),
    'food': const FoodScreen(),
    'travel': const TravelScreen(),
    'food_delivery': const FoodDeliveryScreen(),
    'ride_booking': const RideBookingScreen(),
    'bike_taxi': const BikeTaxiScreen(),
    'profile': const ProfileScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} 390x844', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(entry.value));
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entry.key}_390.png'),
      );
    });

    testWidgets('${entry.key} 360x740 large text', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(entry.value, textScale: 1.3));
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entry.key}_360_bigtext.png'),
      );
    });
  }
}
