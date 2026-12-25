<!-- Don't delete it -->
<div name="readme-top"></div>

<!-- Organization Logo -->
<div align="center" style="display: flex; align-items: center; justify-content: center; gap: 16px;">
  <img alt="AOSSIE" src="public/aossie-logo.svg" width="175">
  <img src="brand/logo.svg" width="175" />
</div>

&nbsp;

<!-- Organization Name -->
<div align="center">
</div>

<!-- Organization/Project Social Handles -->
<p align="center">
<!-- X (formerly Twitter) -->
<a href="https://x.com/aossie_org">
<img src="https://img.shields.io/twitter/follow/aossie_org" alt="X (formerly Twitter) Badge"/></a>
&nbsp;&nbsp;
<!-- Discord -->
<a href="https://discord.gg/hjUhu33uAn">
<img src="https://img.shields.io/discord/1022871757289422898?style=flat&logo=discord&logoColor=white&logoSize=auto&label=Discord&labelColor=5865F2&color=57F287" alt="Discord Badge"/></a>
&nbsp;&nbsp;
<!-- LinkedIn -->
<a href="https://www.linkedin.com/company/aossie/">
  <img src="https://img.shields.io/badge/LinkedIn-black?style=flat&logo=LinkedIn&logoColor=white&logoSize=auto&color=0A66C2" alt="LinkedIn Badge"></a>
&nbsp;&nbsp;
<!-- Youtube -->
<a href="https://www.youtube.com/@AOSSIE-Org">
  <img src="https://img.shields.io/youtube/channel/subscribers/UCKVVLbawY7Gej_3o2WKsoiA?style=flat&logo=youtube&logoColor=white%20&logoSize=auto&labelColor=FF0000&color=FF0000" alt="Youtube Badge"></a>
</p>

---

<div align="center">
<h1>CarbonTracker</h1>
</div>

CarbonTracker is a Flutter-based mobile application that helps users track their fitness activity
and understand its environmental impact.

The app follows a local-first and privacy-focused approach, keeping user, fitness, location, and
trip data on the user's device whenever possible. When location-based trip features are used,
coordinates and address queries are sent to OpenStreetMap / Nominatim for geocoding and route
rendering (see [PRIVACY.md](./PRIVACY.md)).

## Features

- Track fitness and activity data (via Health Connect, HealthKit, and Wear OS companion sync)
- Plan trips and select active transportation modes (`walk`, `run`, `bike`)
- Estimate carbon savings compared to car, bus, or electric car baseline trips
- View daily and weekly carbon savings insights
- Location search, reverse geocoding, and route visualization
- Wear OS companion bridge (`MethodChannel`)
- Export trip data as JSON
- Automatic monthly reset of stored trip history

## 💻 Tech Stack

### Mobile App

- **Framework & Language:** Flutter (`3.44.0`) / Dart (`^3.10.7`)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Navigation:** `go_router`
- **Local Storage:** SQLite (`sqflite`)
- **Health & Wearable:** `health` (Health Connect / HealthKit), Wear OS `MethodChannel` (`WatchService`)
- **Location, Maps & Geocoding:** `geolocator`, `flutter_osm_plugin`, `nominatim_flutter`
- **Charts & Export:** `fl_chart`, `share_plus`, `path_provider`

## ✅ Project Checklist

- [ ] **The mobile app** (if applicable):
    - [ ] has an _About_ page containing the Aossie's logo and pointing to the social media accounts
      of the Aossie.
    - [x] is available for download as a release in this repo.
    - [ ] is available in the relevant app stores.

## 🔗 Repository Links

1. [Main Repository](https://github.com/AOSSIE-Org/CarbonTracker.git)
2. [Report a Bug / Issue Tracker](https://github.com/AOSSIE-Org/CarbonTracker/issues)

## 🏗️ Architecture Diagram

```mermaid
flowchart TD
    A[Flutter UI] --> B[Riverpod State Management]
    B --> C[Device & External Integrations]
    B --> D[Local SQLite Database]

    C --> C1[Health Connect / HealthKit]
    C --> C2[Geolocator]
    C --> C3[Nominatim & OSM Maps]
    C --> C4[Wear OS Companion Bridge]

    A --> E[CarbonCalculator]
    E --> D
    D --> F[SummaryNotifier]
    F --> A

    D --> G[JSON Export via share_plus]
```

## 🌱 Carbon Calculation Methodology

Carbon savings are estimated in `CarbonCalculator.emissionSaved` (`lib/features/carbon/helpers/carbon_calculator.dart`):

- **Distance Input:** Straight-line distance in kilometers between the selected start and destination coordinates (`Geolocator.distanceBetween(...) / 1000`).
- **Formula:** `carbonSaved (g) = distanceKm × emissionFactor`, stored in SQLite in grams and divided by `1000` for display in `kg CO₂`.
- **Baseline Emission Factors (g CO₂/km):**
  - **Car:** `250` g CO₂/km
  - **Bus:** `90` g CO₂/km
  - **Electric Car:** `60` g CO₂/km *(approximate value based on ICCT 2025 EU life-cycle emissions estimate; actual EV emissions vary with electricity mix and vehicle efficiency)*
- **Assumptions:** Active modes (`walk`, `run`, `bike`) are treated as `0` g CO₂/km. Values represent estimated avoided emissions relative to the user's selected `ComparisonTransportMode`, not directly measured emissions.

## 🔄 User Flow

```mermaid
flowchart TD
    A[Open App] --> B{First time?}
    B -->|Yes| C[Onboarding: Name, Weight, Transport, Tracking Mode & Privacy Policy]
    B -->|No| D[Main Screen - Fitness Tab]
    C --> D

    D --> M[Map Tab]
    M --> E[Search Start & Destination via Nominatim]
    E --> F[Select Mode & View Estimated Savings]
    F --> G[Continue to Route: Save Trip & Render OSM Route]
    G --> H[Tap Trip Banner to Complete or Cancel]

    D --> J[Fitness Tab: Health Metrics & Watch Activities]

    D --> P[Profile Tab]
    P --> K[Export Trip History as JSON]
    P --> L[Clear Stored Trips: Deletes Trips Only]
    P --> O[Sign Out: Resets DB - Profile, Trips, Activity Data]

    D --> N[Carbon Tab: Daily & Weekly Savings]
```

### Key User Journeys

1. **Onboarding**
    - User opens the app for the first time
    - Enters name, weight, preferred transport modes, tracking mode, and accepts the Privacy Policy (with Android health/watch setup prompts)
    - Lands on the main screen (Fitness tab)

2. **Logging a Trip**
    - User navigates to the Map tab
    - Searches start and destination locations (via Nominatim) and selects an active transport mode (`walk`, `run`, or `bike`)
    - Views estimated carbon savings and travel time, then taps **Continue to route** to save the trip to SQLite and render the static OSM route
    - Taps the trip banner to mark the trip completed or cancel/delete it

3. **Reviewing Fitness Metrics**
    - User navigates to the Fitness tab
    - Views daily health metrics (steps, calories burned, distance covered, floors climbed, heart rate, blood pressure) and synced Wear OS activities

4. **Managing Data**
    - User navigates to the Profile tab
    - Can export trip history as JSON, clear stored trips, or sign out (which resets the local database, deleting the user profile, stored trips, and activity data)

5. **View Carbon Metrics**
    - User navigates to the Carbon tab
    - Views daily and weekly carbon savings (`kg CO₂`)

## 🍀 Getting Started

### Prerequisites

Before setting up CarbonTracker, make sure you have the following installed:

- Flutter (`3.44.0` per `pubspec.yaml` and CI)
- Dart SDK (`^3.10.7`, included with Flutter)
- Android Studio / Android SDK (`minSdk 26`, `compileSdk 37`, Java 17+) or Xcode (for iOS)
- An Android/iOS emulator or a physical device

You can verify your Flutter installation by running:

```bash
flutter doctor
```

Resolve any issues reported by `flutter doctor` before proceeding.

### Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/AOSSIE-Org/CarbonTracker.git
cd CarbonTracker
```

#### 2. Install Dependencies

```bash
flutter pub get
```

#### 3. Configure Android Signing (Required for Android)

Android builds currently require `android/key.properties` and a signing keystore configured for `android/app/build.gradle.kts`. Because `signingConfigs.create("release")` is evaluated during Gradle project configuration, even `flutter run` and debug builds (`flutter build apk --debug`) will fail before the app starts if `android/key.properties` is absent.

Create `android/key.properties` following the [Flutter Android signing guide](https://docs.flutter.dev/deployment/android#sign-the-app) with:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=<alias>
storeFile=<path-to-keystore.jks>
```

#### 4. Run the App

First, check that Flutter can detect your available devices:

```bash
flutter devices
```

Then run the application with:

```bash
flutter run
```

You can run the project directly from Android Studio or another IDE with Flutter support.

#### 5. Build the App

To create a release build, run the command for your target platform:

```bash
# Android APK
flutter build apk --release

# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires macOS and Xcode)
flutter build ios --release
```

### Testing

#### Unit and Widget Tests

```bash
flutter test
```

#### Integration Tests

Integration tests need a connected device or running emulator. Check that one is available with
`flutter devices`, then run:

```bash
flutter test integration_test
```

#### Testing Policy

All new functionality must include tests in the automated test suite. Pull requests that add or change
behavior without corresponding tests may be asked to add them before merging.

- Unit and widget tests go in `test/`
- Integration tests go in `integration_test/`
- Run `flutter test` before opening a PR and make sure all tests pass

### Code Style

CarbonTracker follows standard Dart and Flutter conventions.

- Follow the [Effective Dart](https://dart.dev/effective-dart) style guide
- Format your code with `dart format` before committing:
  ```bash
  dart format .
  ```
- Run static analysis and fix any issues before opening a PR:
  ```bash
  flutter analyze
  ```
- This project uses [`flutter_lints`](https://pub.dev/packages/flutter_lints) for linting, make sure your changes don't introduce new lint warnings
- Prefer `const` constructors where possible for widgets that don't change
- Use `final` for variables that aren't reassigned
- Follow the existing feature-based folder structure when adding new files
- Use Riverpod conventions consistent with the rest of the codebase for state management
- Keep widget build methods readable. Extract complex widgets into their own private widgets or methods when a `build()` method grows too large

### Community

Use the [CarbonTracker project channel](https://discord.com/channels/1022871757289422898/1500961382831755264) on Discord for project-specific discussion and to post your PR/issue updates.

## 📱 App Screenshots

|                                                          |                                                            |                                                            |
|----------------------------------------------------------|------------------------------------------------------------|------------------------------------------------------------|
| ![Onboarding](assets/screenshots/onboarding_screen.PNG)  | ![Dashboard](assets/screenshots/user_info_screen.PNG)      | ![Dashboard](assets/screenshots/user_info_screen_2.PNG)    |
| ![Fitness Screen](assets/screenshots/fitness_screen.PNG) | ![Fitness Screen](assets/screenshots/fitness_screen_2.PNG) | ![Map Screen](assets/screenshots/map_screen.PNG)           |
| ![Carbon Screen](assets/screenshots/carbon_screen.PNG)   | ![Profile Screen](assets/screenshots/profile_screen.PNG)   | ![Profile Screen](assets/screenshots/profile_screen_2.PNG) |

---

## 🙌 Contributing

⭐ Don't forget to star this repository if you find it useful! ⭐

Thank you for considering contributing to this project! Contributions are highly appreciated and
welcomed. To ensure smooth collaboration, please refer to
our [Contribution Guidelines](./CONTRIBUTING.md).

> [!IMPORTANT]
> **Discord communication is mandatory** for all project discussions and PR updates (join via the [Discord server](https://discord.gg/hjUhu33uAn)). Please also run `flutter analyze` and `dart format .`, follow Conventional Commits, and disclose any AI assistance in your PR description as described in [CONTRIBUTING.md](./CONTRIBUTING.md).

🐛 Found a bug? Please [open an issue](https://github.com/AOSSIE-Org/CarbonTracker/issues/new) with
steps to reproduce, expected vs. actual behavior, and your device/OS.

## ✨ Maintainers

- **Maintainer:** [Aneesa Fatima](https://github.com/aneesafatima)
- **Mentors:** [Bhavik Mangla](https://github.com/bhavik-mangla), [Bruno](https://github.com/Zahnentferner), [Madhav](https://github.com/M4dhav) (see [MAINTAINERS.MD](./MAINTAINERS.MD))

## 📍 License

This project is licensed under the GNU General Public License v3.0.
See the [LICENSE](LICENSE) file for details.

---

## 🔒 OpenSSF Scorecard

[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/AOSSIE-Org/CarbonTracker/badge)](https://scorecard.dev/viewer/?uri=github.com/AOSSIE-Org/CarbonTracker)

## 💪 Thanks To All Contributors

Thanks a lot for spending your time helping CarbonTracker grow. Keep rocking 🥂

[![Contributors](https://contrib.rocks/image?repo=AOSSIE-Org/CarbonTracker)](https://github.com/AOSSIE-Org/CarbonTracker/graphs/contributors)

© 2026 AOSSIE
