# MUET Student Companion - Flutter Scaffold

This is a scaffolded Flutter project for the Mobile Application Development (SW-327) assignment.

## What's included
- Riverpod state management
- Hive local cache service
- Modular folder structure (models, data, repositories, features)
- Simple mock services so the app runs without Firebase by default
- Placeholders and instructions to add Firebase (if desired)

## How to run
1. Ensure Flutter is installed.
2. `git clone` or copy this project into your machine.
3. From project root: `flutter pub get`
4. Run: `flutter run`

To enable Firebase:
- Create Firebase project and add `google-services.json` / `GoogleService-Info.plist`
- Replace `lib/data/firestore_service.dart` mock with Firebase implementation and update README.

