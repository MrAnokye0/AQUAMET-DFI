# Firebase console setup

The repo-side configuration is done. These are the remaining steps that must be
performed in the [Firebase console](https://console.firebase.google.com/) for
project **`aquamet-dfi`**.

## Rules (development only)

`firestore.rules` and `storage.rules` are currently **open** (`if true`) so the
app can read and write during development. Deploy them with:

```bash
firebase deploy --only firestore:rules,storage
```

Replace both with role-based rules before any real user data is stored.

## Google Sign-In

### 1. Enable the provider

Authentication → Sign-in method → enable **Google** (and Email/Password if you
want a fallback). Save the support email.

### 2. Android

Project settings → Your apps → Android app `com.aquamettechnologies.dfi` →
**Add fingerprint**. Add both fingerprints from the local debug keystore:

```
SHA-1:   FA:BA:2F:3E:2B:77:C1:CA:BC:00:52:C7:C0:A6:D3:65:BD:EC:35:53
SHA-256: 27:83:8E:6C:A1:36:9C:EF:4C:93:29:FD:CD:8E:32:F7:29:96:0C:F7:46:C3:E0:5F:4A:A6:92:A1:0E:AE:CB:11
```

**Done:** the updated `google-services.json` is at
`mobile/android/app/google-services.json` and contains the Google OAuth client
(`client_type: 3`) used by Firebase Auth. For release builds, generate a release
keystore fingerprint, register it here, and re-download the file.

### 3. iOS

**Done:** the updated `GoogleService-Info.plist` is at
`mobile/ios/Runner/GoogleService-Info.plist` and contains `CLIENT_ID` and
`REVERSED_CLIENT_ID`. The matching entries were added to
`mobile/ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLName</key>
    <string>googlereversedclientid</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.746038435178-bi30s75isaf2im51tih7m4qolj4gqj9p</string>
    </array>
  </dict>
</array>
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>googlechrome</string>
</array>
```

### 4. App code

`mobile/lib/auth/auth_service.dart` implements the flow with `google_sign_in`
7.x and `firebase_auth` 7.x:

- `initialize()` → `GoogleSignIn.instance.initialize()`
- `signInWithGoogle()` → `authenticate()` → ID token → `GoogleAuthProvider`
  credential → `FirebaseAuth.signInWithCredential()`
- `authStateChanges` / `currentUser` / `signOut()` for session handling

Wire `AuthService` into the UI when the real app screens replace the Flutter
counter template.

## Web dashboard

`dashboard/src/lib/firebase.ts` already initializes `auth`, `db` and `storage`.
Enable Google as a sign-in provider in the console, then use
`signInWithPopup`/`signInWithRedirect` in the dashboard. Add the Hosting domain
(`aquamet-dfi.web.app`) to Firebase Auth → Settings → Authorized domains.
