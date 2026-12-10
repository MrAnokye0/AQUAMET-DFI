# Aquamet DFI

Offline-first fisheries product for Ghana's artisanal canoe fishers.

This repository is a monorepo. All clients connect to the **same Firebase project** (Firebase Auth, Cloud Firestore, Cloud Messaging and Cloud Functions), with a separate Firebase app registration for each platform.

## Structure

| Folder | Purpose |
| --- | --- |
| `mobile/` | Flutter app for Android and iOS (fisher, agent and member roles). One codebase, two platform builds. |
| `dashboard/` | Web dashboard for admins and super admins (Next.js + TypeScript). |
| `functions/` | Firebase Cloud Functions (TypeScript, 2nd gen) for sync, SOS and scheduled jobs. |
| `docs/` | Product overview and design documentation. |

## Toolchain

- `mobile/` targets Dart `^3.10.9` / Flutter 3.38.10 (the newest pair that runs on macOS 12). Newer Flutter, including 3.44+, also satisfies the constraint and is recommended for CI/App Store builds (see `mobile/pubspec.yaml`).
- `dashboard/` requires Node.js and npm/pnpm/yarn.
- `functions/` requires Node.js and the Firebase CLI.

## Firebase

All clients use the same project: **`aquamet-dfi`**. Android and iOS apps are registered with application/bundle ID `com.aquamettechnologies.dfi`.

- Android config: `mobile/android/app/google-services.json` (Google Services Gradle plugin enabled)
- iOS config: `mobile/ios/Runner/GoogleService-Info.plist` (included in the Runner Resources build phase)
- Flutter init: `mobile/lib/firebase_options.dart` + `Firebase.initializeApp()` in `mobile/lib/main.dart`
- Web config + Firestore/Auth/Storage clients: `dashboard/src/lib/firebase.ts`
- Project config: root `.firebaserc` and `firebase.json`
  - Cloud Functions source = `functions/`
  - Firestore rules/indexes = `firestore.rules`, `firestore.indexes.json`
  - Storage rules = `storage.rules`
  - Hosting serves `dashboard/out` (Next.js static export)

**Database choice:** Firestore is the primary database (rich queries, offline cache, scales with the product). Realtime Database is not configured; add it later only if you need very high-frequency ephemeral data such as live canoe positions.

**Development only:** `firestore.rules` and `storage.rules` are open (`if true`). Replace them with role-based rules before any production data. Console steps for Auth, Android/iOS fingerprints and Google Sign-In are in `docs/firebase-setup.md`.
