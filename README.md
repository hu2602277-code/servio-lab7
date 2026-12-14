# Servio

Individual TMA3084 Lab 7 Flutter app for Android and web. The cloud entry point is lib/main.dart. The separate preview uses disposable accounts in memory. Never enter a real password in preview mode.

## Local preview

Use Flutter 3.50.1 and Dart 3.14 or compatible versions.

    flutter pub get
    flutter run -d chrome -t lib/preview.dart

Choose New User Account and register with dummy values. Logout and login again before refreshing. Refreshing clears the preview.

## Firebase

Enable Email/Password in Authentication and create the default Cloud Firestore database. Publish firestore.rules in the Firestore Rules tab. The app stores title, description and icon in users/{uid}/services/{id}. The rules check ownership, allowed fields, lengths and icon index.

Create firebase.local.json in this folder with apiKey, appId, messagingSenderId and projectId from the Firebase web app configuration. Use only Firebase client configuration, never a service account. For Android register com.example.servio and use its corresponding client configuration.

    flutter run -d chrome --dart-define-from-file=firebase.local.json

## Verification

    flutter analyze
    flutter test
    flutter test --dart-define=capture=true

The widget test launches the preview entry point. For live verification, register a disposable lab account, check its UID in Authentication, create and edit a service and compare its document in Firestore. Check a second user has an empty catalog. Return to the original account, cancel deletion once, then confirm and verify removal. Leave a sample record for the report.
