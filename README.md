# Gym Management System

A gym management application built with Flutter and a C++ REST backend.

## Tech stack
- Flutter / Dart mobile application
- C++17 REST API
- cpp-httplib HTTP server
- nlohmann/json
- CMake

## Project structure
- `lib/` — Flutter application source
- `android/` — Android platform project
- `backend/` — C++ REST API and JSON storage
- `assets/` — application images and other assets
- `test/` — Flutter tests

## Flutter setup
Install Flutter stable and Android Studio / Android SDK. From the project root:

```bash
flutter pub get
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## C++ backend
The backend is in `backend/` and uses CMake. Open that folder as a CMake project in Visual Studio or configure it using CMake. Start the backend before using API-dependent features.

The API base URL is configured in `lib/config/api_config.dart`. For an Android emulator, the host computer is normally reachable through `10.0.2.2`. For a physical device, configure the computer's LAN IP address.

## Data and privacy
Runtime accounts are stored locally by the backend. No user accounts, password hashes, local SDK paths, signing keys, or credentials are included in this repository. Runtime user data should not be committed.

This repository represents the project in its current development state; some screens or integrations may still use demo or in-memory data.