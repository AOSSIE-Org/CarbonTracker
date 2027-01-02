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

<!-- [![Static Badge](https://img.shields.io/badge/aossie.org/TODO-228B22?style=for-the-badge&labelColor=FFC517)](https://TODO.aossie.org/) -->

<!-- Correct deployed url to be added -->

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
trip data on the user's device whenever possible.

## Features

Track fitness and activity data
Track trips and transportation modes
Calculate carbon emissions and carbon savings
View fitness and environmental insights
Location-based trip tracking
Wear OS support
Export trip data as JSON
Automatic cleanup of older trip history

## 💻 Tech Stack

### Frontend

- Flutter (3.44.0) / Dart
- SQLite (sqflite)
- Riverpod
- Health Connect / HealthKit
- Geolocation services
- Wear OS

## ✅ Project Checklist

- [x] **The mobile app** (if applicable):
    - [x] has an _About_ page containing the Aossie's logo and pointing to the social media accounts
      of the Aossie.
    - [x] is available for download as a release in this repo.
    - [x] is available in the relevant app stores.

## 🔗 Repository Links

1. [Main Repository](https://github.com/AOSSIE-Org/CarbonTracker.git)
2. [Report a Bug / Issue Tracker](https://github.com/AOSSIE-Org/CarbonTracker/issues)

## 🏗️ Architecture Diagram

```mermaid
flowchart TD
    A[Flutter UI] --> B[Riverpod State Management]
    B --> C[Device Integrations]
    B --> D[Local SQLite Database]

    C --> C1[Health Connect / HealthKit]
    C --> C2[Geolocation]

    D --> E[Carbon Calculation Engine]
    E --> A

    D --> F[JSON Export]
```

## 🔄 User Flow

```mermaid
flowchart TD
    A[Open App] --> B{First time?}
    B -->|Yes| C[Onboarding: Name, Weight, Transport Preferences]
    B -->|No| D[Dashboard]
    C --> D

    D --> M[Map Screen]
    M --> E[Start Trip Tracking]
    E --> F[App Records Location and Distance]
    F --> G[Trip Ends]
    G --> H[Carbon Savings Calculated]
    H --> D

    D --> J[Fitness Screen: View Fitness Metrics]

    D --> P[Profile Screen]
    P --> K[Export Trip History as JSON]
    P --> L[Clear Stored Data]
```

### Key User Journeys

1. **Onboarding**
    - User opens the app for the first time
    - Enters name, weight, and preferred transport modes
    - Lands on the main dashboard

2. **Logging a Trip**
    - User navigates to the Map screen
    - Starts trip tracking
    - App records location and distance
    - User ends the trip
    - App calculates carbon savings
    - Results appear back on the carbon screen

3. **Reviewing Fitness Metrics**
    - User navigates to the Fitness screen
    - Views fitness data such as steps, distance, blood pressure and activity insights

4. **Managing Data**
    - User navigates to the Profile screen
    - Can export trip history as JSON or clear stored data at any time

5. **View Carbon Metrics**
    - Reviewing Carbon Insights
    - User navigates to the Carbon screen
    - Views daily and weekly carbon savings

## 🍀 Getting Started

### Prerequisites

Before setting up CarbonTracker, make sure you have the following installed:

- Flutter 3.44.0 (strictly required by `pubspec.yaml` and CI)
- Dart (included with Flutter)
- Android Studio or another Flutter-supported development environment
- An Android/iOS emulator or a physical device

You can verify your Flutter installation by running:

```bash
flutter doctor
```

Resolve any issues reported by `flutter doctor` before proceeding.

> [!TIP]
> CarbonTracker strictly pins **Flutter 3.44.0**. If you have a different Flutter version installed globally, we recommend using [FVM (Flutter Version Management)](https://fvm.app/) so you don't need to change your system Flutter version. See [Flutter Version Management (FVM)](#flutter-version-management-fvm--recommended) and [IDE Configuration](#ide-configuration) below.

### Flutter Version Management (FVM) — Recommended

Because CarbonTracker strictly pins Flutter 3.44.0, we strongly recommend using [FVM (Flutter Version Management)](https://fvm.app/) to avoid conflicts with your system's global Flutter version.

1. **Install FVM** (if not already installed):
   ```bash
   dart pub global activate fvm
   ```
   > **Note:** Ensure your Dart SDK cache `bin` directory (e.g., `C:\Users\<User>\AppData\Local\Pub\Cache\bin` on Windows or `~/.pub-cache/bin` on macOS/Linux) is added to your system's `PATH` environment variable so the `fvm` command is globally accessible.

2. **Useful FVM Commands:**
   - `fvm install 3.44.0` — download and install Flutter 3.44.0.
   - `fvm use 3.44.0` — pin Flutter 3.44.0 to this project.
   - `fvm list` — view all installed Flutter versions on your system.
   - `fvm flutter <command>` — run any Flutter command with the pinned version.

### Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/AOSSIE-Org/CarbonTracker.git
cd CarbonTracker
```

#### 2. Pin Flutter Version & Install Dependencies

```bash
# With FVM (recommended)
fvm install 3.44.0
fvm use 3.44.0
fvm flutter pub get

# Or with global Flutter 3.44.0
flutter pub get
```

#### 3. Configure Android (`key.properties`)

Gradle requires `android/key.properties` during project configuration, even when building or debugging locally. If missing, Gradle will fail with a `NullPointerException`.

For **local debug builds**, create `android/key.properties` with dummy placeholder values:

```properties
keyAlias=dummyKey
keyPassword=dummyPassword
storeFile=dummyStore
storePassword=dummyPassword
```

For **release builds** (`flutter build apk --release` / `flutter build appbundle --release`), `dummyStore` will not work — you must point `storeFile` to a valid `.jks` or `.keystore` file and provide the matching `keyAlias`, `keyPassword`, and `storePassword`.

> **Security Warning:** `key.properties` and keystore files contain sensitive signing data and should **never** be committed to Git (they are already included in `.gitignore`).

#### 4. Run the App

First, check that Flutter can detect your available devices:

```bash
# With FVM
fvm flutter devices

# Or with global Flutter
flutter devices
```

Then run the application with:

```bash
# With FVM
fvm flutter run

# Or with global Flutter
flutter run
```

You can run the project directly from Android Studio or another IDE with Flutter support (see [IDE Configuration](#ide-configuration) below).

#### 5. Build the App

To create a release build, run the command for your target platform:

```bash
# Android APK
fvm flutter build apk --release       # With FVM
flutter build apk --release           # With global Flutter

# Android App Bundle (for Play Store)
fvm flutter build appbundle --release # With FVM
flutter build appbundle --release     # With global Flutter

# iOS (requires macOS and Xcode)
fvm flutter build ios --release       # With FVM
flutter build ios --release           # With global Flutter
```

### IDE Configuration

#### VS Code
- **If using FVM:** Create or edit `.vscode/settings.json` in the project root:
  ```json
  {
    "dart.flutterSdkPath": ".fvm/flutter_sdk",
    "search.exclude": {
      "**/.fvm": true
    },
    "files.watcherExclude": {
      "**/.fvm": true
    }
  }
  ```
- **If using global Flutter:** Omit `.vscode/settings.json` (or leave `dart.flutterSdkPath` unset so VS Code uses your system `PATH` Flutter SDK).

#### Android Studio
- **If using FVM:** Go to **Settings (Preferences)** > **Languages & Frameworks** > **Flutter**, and set the **Flutter SDK path** to `<project-directory>/.fvm/flutter_sdk`.
- **If using global Flutter:** Leave the **Flutter SDK path** set to your global Flutter installation directory.

### Testing

#### Unit and Widget Tests

```bash
# With FVM
fvm flutter test

# Or with global Flutter
flutter test
```

#### Integration Tests

Integration tests need a connected device or running emulator. Check that one is available with
`fvm flutter devices` (or `flutter devices`), then run:

```bash
# With FVM
fvm flutter test integration_test

# Or with global Flutter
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

🐛 Found a bug? Please [open an issue](https://github.com/AOSSIE-Org/CarbonTracker/issues/new) with
steps to reproduce, expected vs. actual behavior, and your device/OS.

## ✨ Maintainers

- [Aneesa Fatima](https://github.com/aneesafatima)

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
