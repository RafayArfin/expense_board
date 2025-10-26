# Expense Board (GitHub-ready)

This is a ready-to-upload Flutter project for **Expense Board**.
It includes:
- Modern UI with Dashboard, Accounts, Transactions, Ledger
- Local DB (sqflite) with DAO and migrations
- Firestore + Firebase placeholders (add your config files)
- Google Drive upload scaffold (google_sign_in + googleapis)
- WorkManager background scaffolding (Android)
- Dummy sample data auto-seeded on first run for demo

## How to use

1. Unzip and open the folder in your editor or upload to GitHub.
2. Add Firebase config files:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
   - Alternatively use `flutterfire configure` to generate `lib/firebase_options.dart`
3. Run `flutter pub get` then `flutter run -d chrome` to preview web UI (sqflite & WorkManager not available on web).
4. For full mobile features, build on Android/iOS devices (Android Studio + Xcode required).
5. To enable Google Drive upload, configure OAuth in Google Cloud Console and follow the DRIVE_INSTRUCTIONS.md.

## Notes
- This project auto-inserts dummy accounts and transactions on first app launch.
- Firebase & Drive must be configured with your credentials before using those services.
