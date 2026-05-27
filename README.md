# Medicine Reminder 💊

A modern, user-friendly medication tracking and reminder application built with Flutter. Never miss a dose again, keep track of your pill inventory, and find nearby pharmacies with ease.

## Features ✨

- **Medication Tracking:** Add, edit, and monitor your medications with ease.
- **Smart Reminders:** Get local notifications for your scheduled doses. You can snooze, skip, or mark them as taken right from the notification.
- **Stock Tracking:** Set critical stock thresholds to be warned before you run out of pills.
- **AI-Powered Insights:** Integration with Google Gemini AI to provide quick 2-sentence medical briefings and safety conflict checks for your medications based on your health profile.
- **Pharmacy Map:** View nearby pharmacies directly on a map using location services (Includes specific Nöbetçi Eczane API support for Turkey).
- **History & Analytics:** Track your adherence rates, streaks, and view statistics over time.
- **Bilingual:** Fully supports both English and Turkish languages out of the box.
- **Dark/Light Themes:** Material 3 designed interface that adapts to your system theme.

## Architecture & Technologies 🛠

- **Framework:** Flutter (Dart)
- **Local Database:** `sqflite` for robust on-device storage.
- **Notifications:** `flutter_local_notifications` and `flutter_timezone`.
- **Maps:** `flutter_map` with OpenStreetMap and `geolocator`.
- **AI:** `google_generative_ai` for Gemini integration.
- **Localization:** Flutter's standard `flutter_localizations` (ARB files).

## Getting Started 🚀

1. Clone the repository to your local machine.
2. Navigate to the project directory and fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

### Important Configuration
- **Gemini AI:** To enable AI features, you must supply a valid Google Gemini API key inside `lib/main.dart` or `lib/services/ai_service.dart`.
- **Pharmacy Map (Turkey):** The application relies on `api.nobetecza.com`. The code comes with a key, but ensure you have an active API key if you plan to deploy it or use real-time pharmacy lookups extensively.

## License
MIT License
