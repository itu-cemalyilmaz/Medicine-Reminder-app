# Medicine Reminder 💊

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![SQLite](https://img.shields.io/badge/sqlite-%2307405e.svg?style=for-the-badge&logo=sqlite&logoColor=white)](https://sqlite.org)
[![Gemini](https://img.shields.io/badge/Gemini%20AI-blueviolet?style=for-the-badge&logo=google-gemini&logoColor=white)](https://deepmind.google/technologies/gemini/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

A modern, privacy-first, cross-platform medication tracking and reminder mobile application built with **Flutter**. Never miss a dose again, keep track of your pill inventory, and find nearby pharmacies with ease.

---

## 🌟 Key Features

- **💊 Comprehensive Medication Tracking:** Easily add, edit, and monitor your medications, dosages, and schedules.
- **⏰ Smart & Interactive Reminders:** Custom local notifications for scheduled doses. Actions to snooze, skip, or mark as taken directly from the notification.
- **📦 Inventory & Stock Management:** Keep track of your pill stock with configurable warning thresholds.
- **🤖 AI-Powered Health Assistant:** Integrates **Google Gemini AI** for custom safety conflict checks (interactions with existing conditions/medicines) and quick medical briefings.
- **🗺️ Nearby Pharmacy Map:** Displays local pharmacies in real-time on an interactive OpenStreetMap (with Nöbetçi Eczane API support for Turkey).
- **📊 Analytics & Adherence History:** Monitor statistics, adherence rates, and medication streaks over time.
- **🌍 Multi-language & Theming:** Fully localized in **English** and **Turkish** with beautiful Material 3 Light/Dark modes.

---

## 🏗️ Architecture System Model

The application follows a clean MVC/Service-oriented architecture designed to run seamlessly on both **iOS** and **Android** platforms:

```mermaid
graph TD
    UI[Flutter Mobile UI] --> Controllers[Theme & Locale Controllers]
    UI --> Services[App Services]
    Services --> DB[(Local SQLite Database)]
    Services --> Notifications[Local Notification Service]
    Services --> AI[Gemini Generative AI Service]
    Services --> Maps[OpenStreetMap / Pharmacy Service]
    
    style UI fill:#02569B,stroke:#fff,stroke-width:2px,color:#fff
    style DB fill:#07405E,stroke:#fff,stroke-width:2px,color:#fff
    style AI fill:#8A2BE2,stroke:#fff,stroke-width:2px,color:#fff
    style Notifications fill:#FF8C00,stroke:#fff,stroke-width:2px,color:#fff
```

---

## 🛠️ Technology Stack & Dependencies

- **Framework:** Flutter (Dart SDK `>=3.5.0 <4.0.0`)
- **Database:** `sqflite` (Robust on-device storage)
- **Time & Notifications:** `flutter_local_notifications` + `timezone` / `flutter_timezone`
- **Maps & Geolocation:** `flutter_map` (OpenStreetMap) + `geolocator`
- **GenAI Integration:** `google_generative_ai` (Gemini API)
- **State & Theming:** `AnimatedBuilder` with Material 3 Design
- **Local Env:** `flutter_dotenv`

---

## 🚀 Getting Started

### Prerequisites

Make sure you have Flutter installed and configured on your machine.

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/itu-cemalyilmaz/Medicine-Reminder-app.git
   cd Medicine-Reminder-app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Environment Variables:**
   Create a `.env` file in the root directory of the project:
   ```env
   GEMINI_API_KEY=your_google_gemini_api_key_here
   ```
   *(Note: The `.env` file is excluded from git for security)*

4. **Run the application:**
   ```bash
   flutter run
   ```

---

## ⚙️ Configuration Notes

- **Gemini AI API Key:** You must generate a Gemini API Key from Google AI Studio and place it in the `.env` file to enable AI checking features.
- **Turkey Pharmacy Map:** Real-time pharmacy mapping is configured to fetch data from `api.nobetecza.com`. Ensure you have an active key if you plan to extend maps usage.

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
