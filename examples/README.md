# Examples

Eight original Flutter screens built by following the skill in this repo.
Each screen is one self-contained Dart file — copy it into your project,
adapt the data, keep the hierarchy. MIT licensed, same as the repo.

| Screen | File | Recipe | Copy/adapt notes |
|---|---|---|---|
| Wellness home | `lib/wellness.dart` | Editorial list + progress hero | Change greeting, plan items, session data at the top; swap the accent token to rebrand. |
| Finance dashboard | `lib/finance.dart` | Dashboard summary | Replace sample balance/transactions with your data; keep one primary CTA, quiet secondaries. |
| Food detail | `lib/food.dart` | Detail + sticky action | Replace the drawn plate with a real photo at fixed aspect ratio; keep total + CTA sticky. |
| Food delivery home | `lib/food_delivery.dart` | Editorial list + sticky cart | Invented brand and kitchens; enforce your single-restaurant cart rule where marked. |
| Ride booking | `lib/ride_booking.dart` | Hero + sheet, booking | Drawn map is static artwork; wire pickup/drop to your places API and fares to your pricing. |
| Bike taxi | `lib/bike_taxi.dart` | Booking / selection | Fare, safety and start-code states included; connect dispatch to your backend. |
| Profile and settings | `lib/profile.dart` | Profile / settings | Appearance selector rethemes this screen; lift the palette into your app theme. |
| Travel booking | `lib/travel.dart` | Hero + content sheet, booking | Replace the drawn hero scene with a real photo; date/guest selection updates the total live. |

## Run the gallery app

```bash
cd examples
flutter pub get
flutter run -d web-server   # or your usual device
```

No backend, no API key, no assets. Sample data is hard-coded in each file.

## Verify

```bash
flutter analyze
flutter test
```

Golden screenshot tests render every example at 390x844 and at 360x740
with 1.3x text scaling. If a change breaks overflow or a CTA, the test
fails — fix the screen, not the test.
